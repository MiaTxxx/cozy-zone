extends CanvasLayer

const InventorySlotScript := preload("res://scripts/ui/inventory_slot.gd")

var _player: CharacterBody2D = null
var _selected_item_id: String = ""
var _outfit_buttons: Dictionary = {}
var _filter: String = "owned"
var _tab: String = "bag"
var _tab_buttons: Dictionary = {}
var _tab_row: HBoxContainer = null
var _equip_btn: Button = null
var _bag_nodes: Array[Control] = []
var _skills_panel: ScrollContainer = null
var _social_panel: ScrollContainer = null
var _map_panel: Control = null
var _map_info_label: Label = null
var _map_selected_id: String = ""
var _map_node_buttons: Dictionary = {}
var _skills_list: VBoxContainer = null
var _social_grid: GridContainer = null
# Grid slot position -> item id for the last _rebuild_grid(). The grid lists the
# ordered defaults (plus any extra held id), which is NOT the same sequence as
# GameState.inventory_order; drag/drop must resolve ids, never raw positions.
var _grid_item_ids: Array[String] = []
# What this modal actually took when it opened, so close/_exit_tree release only
# that and never unfreeze something else's pause or modal slot.
var _paused_tree: bool = false
var _registered_modal: bool = false

@onready var coin_summary_label: Label = $Root/CenterPanel/Margin/VBox/HeaderRow/CoinBox/CoinSummaryLabel
@onready var codex_summary_label: Label = $Root/CenterPanel/Margin/VBox/HeaderRow/CodexSummaryLabel
@onready var close_btn: Button = $Root/CenterPanel/Margin/VBox/HeaderRow/CloseButton
@onready var outfit_bar: HBoxContainer = $Root/CenterPanel/Margin/VBox/OutfitBoard/OutfitBar
@onready var item_grid: GridContainer = $Root/CenterPanel/Margin/VBox/GridBoard/Scroll/ItemGrid
@onready var hotbar_row: HBoxContainer = $Root/CenterPanel/Margin/VBox/HotbarBoard/HotbarRow
@onready var detail_label: Label = $Root/CenterPanel/Margin/VBox/DetailBoard/DetailLabel
@onready var skills_label: Label = $Root/CenterPanel/Margin/VBox/SkillsBoard/SkillsLabel
@onready var friendship_label: Label = $Root/CenterPanel/Margin/VBox/SkillsBoard/FriendshipLabel
@onready var eat_btn: Button = $Root/CenterPanel/Margin/VBox/ActionRow/EatButton
@onready var ship_btn: Button = $Root/CenterPanel/Margin/VBox/ActionRow/ShipButton
@onready var ship_all_btn: Button = $Root/CenterPanel/Margin/VBox/FilterRow/ShipAllButton
@onready var place_btn: Button = $Root/CenterPanel/Margin/VBox/ActionRow/PlaceButton
@onready var action_status_label: Label = $Root/CenterPanel/Margin/VBox/ActionRow/ActionStatusLabel
@onready var all_btn: Button = $Root/CenterPanel/Margin/VBox/FilterRow/AllButton
@onready var owned_btn: Button = $Root/CenterPanel/Margin/VBox/FilterRow/OwnedButton
@onready var codex_btn: Button = $Root/CenterPanel/Margin/VBox/FilterRow/CodexButton


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	close_btn.pressed.connect(close_modal)
	all_btn.pressed.connect(_set_filter.bind("all"))
	owned_btn.pressed.connect(_set_filter.bind("owned"))
	codex_btn.pressed.connect(_set_filter.bind("codex"))
	eat_btn.pressed.connect(_on_eat_selected)
	ship_btn.pressed.connect(_on_ship_selected)
	ship_all_btn.pressed.connect(_on_ship_all)
	place_btn.pressed.connect(_on_place_selected)
	_build_outfit_buttons()
	_style_bag()
	_build_tabs()
	_sync_filter_buttons()
	_rebuild_grid()
	GameState.state_changed.connect(_refresh_if_visible)
	GameState.coins_changed.connect(func(_c: int) -> void: _refresh_if_visible())
	GameState.codex_changed.connect(_refresh_if_visible)
	GameState.outfit_changed.connect(_refresh_outfit_buttons)
	GameState.skill_changed.connect(func(_s: String, _l: int, _x: int) -> void: _refresh_if_visible())
	GameState.friendship_changed.connect(func(_n: String, _p: int, _h: int) -> void: _refresh_if_visible())


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	# pause_menu is Esc / gamepad Start only; ui_cancel adds the gamepad B button
	# every sibling overlay accepts (pause menu, quest board, fishing minigame).
	# It was a dead key here: a controller player who opened the bag could only
	# walk back to 关闭 with the D-pad.
	if event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel"):
		close_modal()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_B:
		close_modal()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		if _tab == "map":
			close_modal()
		else:
			_switch_tab("map")
		get_viewport().set_input_as_handled()


func bind_player(player_node: CharacterBody2D) -> void:
	_player = player_node


func toggle_modal() -> void:
	if visible:
		close_modal()
	else:
		open_modal()


func open_modal(initial_tab: String = "bag") -> void:
	if not visible:
		if NetworkManager.is_multiplayer():
			GameState.set_modal_open(name, true)
			_registered_modal = true
		else:
			# Record only the pause this modal applies: a day summary or an
			# elevator/shop overlay may already own the freeze.
			_paused_tree = not get_tree().paused
			get_tree().paused = true
	visible = true
	_switch_tab(initial_tab if (initial_tab in ["bag", "skills", "social", "map"]) else "bag")
	_rebuild_grid()
	_refresh_outfit_buttons()
	# Opened from the bookshelf with a controller: put the cursor on a held stack
	# (or the close button) instead of leaving focus nowhere.
	if _tab == "bag":
		_focus_slot("")
	AudioManager.play_sfx("ui_click")
	if _player != null:
		_player.set("pause_open", true)


func close_modal() -> void:
	var was_visible := visible
	visible = false
	if was_visible:
		AudioManager.play_sfx("ui_cancel")
	if _player != null:
		_player.set("pause_open", false)
	if _paused_tree:
		_paused_tree = false
		get_tree().paused = false
	if _registered_modal:
		_registered_modal = false
		GameState.set_modal_open(name, false)


func _exit_tree() -> void:
	# Freed while open (scene change, MP seat reset, quit): hand back exactly
	# what open_modal() took, or the world stays frozen behind a modal key
	# nobody is left to clear.
	if _paused_tree:
		_paused_tree = false
		var tree := get_tree()
		if tree != null:
			tree.paused = false
	if _registered_modal:
		_registered_modal = false
		if is_instance_valid(GameState):
			GameState.set_modal_open(name, false)


func _refresh_if_visible() -> void:
	if visible:
		_rebuild_grid()
		_refresh_outfit_buttons()
		if _tab == "skills":
			_rebuild_skills_tab()
		elif _tab == "social":
			_rebuild_social_tab()
		elif _tab == "map":
			_refresh_map_tab()


# Where the keyboard/gamepad cursor sits, as a key that survives a rebuild: the
# grid and hotbar are thrown away and rebuilt on every state change, so the
# focused slot is freed under the cursor and a controller is stranded.
func _focused_slot_key() -> String:
	if not visible or not is_inside_tree():
		return ""
	var owner := get_viewport().gui_get_focus_owner()
	if owner == null or not is_ancestor_of(owner):
		return ""
	var slot := owner as Button
	if slot == null or slot.get_script() != InventorySlotScript:
		return ""
	if slot.slot_kind == "hotbar":
		return "hotbar:%d" % slot.slot_index
	return "item:%s" % slot.item_id


func _find_slot(key: String) -> Button:
	var parts := key.split(":", true, 1)
	if parts.size() != 2:
		return null
	var row: Node = item_grid if parts[0] == "item" else hotbar_row
	if row == null:
		return null
	for child in row.get_children():
		var slot := child as Button
		if slot == null or slot.get_script() != InventorySlotScript or not slot.visible:
			continue
		if slot.focus_mode == Control.FOCUS_NONE:
			continue
		if parts[0] == "item" and slot.item_id == parts[1]:
			return slot
		if parts[0] == "hotbar" and slot.slot_index == int(parts[1]):
			return slot
	return null


func _first_focusable_slot() -> Button:
	# Prefer a stack the player actually holds, then the close button, so a bag
	# with nothing in it still lets a controller leave.
	for row in [item_grid, hotbar_row]:
		if row == null:
			continue
		for child in row.get_children():
			var slot := child as Button
			if slot == null or slot.get_script() != InventorySlotScript or not slot.visible:
				continue
			if slot.focus_mode != Control.FOCUS_NONE and slot.item_count > 0:
				return slot
	if close_btn != null and close_btn.focus_mode != Control.FOCUS_NONE:
		return close_btn
	return null


func _focus_slot(key: String) -> void:
	if not visible or not is_inside_tree():
		return
	var target := _find_slot(key)
	if target == null:
		target = _first_focusable_slot()
	if target == null or target == get_viewport().gui_get_focus_owner():
		return
	target.grab_focus()


func _build_outfit_buttons() -> void:
	_outfit_buttons.clear()
	var classic_btn := Button.new()
	classic_btn.name = "ClassicOutfitButton"
	classic_btn.text = "绘本"
	classic_btn.toggle_mode = true
	classic_btn.focus_mode = Control.FOCUS_ALL
	classic_btn.add_theme_font_size_override("font_size", 13)
	classic_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		GameState.set_player_appearance("classic", GameState.player_hair_style)
	)
	outfit_bar.add_child(classic_btn)
	_outfit_buttons["classic"] = classic_btn

	var sun_btn := Button.new()
	sun_btn.name = "SunnysideOutfitButton"
	sun_btn.text = "像素"
	sun_btn.toggle_mode = true
	sun_btn.focus_mode = Control.FOCUS_ALL
	sun_btn.add_theme_font_size_override("font_size", 13)
	sun_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("ui_click")
		GameState.set_player_appearance("sunnyside", GameState.player_hair_style)
	)
	outfit_bar.add_child(sun_btn)
	_outfit_buttons["sunnyside"] = sun_btn

	for hair_id in GameState.SUNNYSIDE_HAIRS:
		var h_btn := Button.new()
		h_btn.name = "HairButton_%s" % hair_id
		h_btn.text = str(GameState.HAIR_NAMES.get(hair_id, hair_id))
		h_btn.toggle_mode = true
		h_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h_btn.focus_mode = Control.FOCUS_ALL
		h_btn.add_theme_font_size_override("font_size", 13)
		h_btn.pressed.connect(_on_hair_selected.bind(hair_id))
		outfit_bar.add_child(h_btn)
		_outfit_buttons[hair_id] = h_btn
	_refresh_outfit_buttons()


func _on_hair_selected(hair_id: String) -> void:
	AudioManager.play_sfx("ui_click")
	GameState.set_player_appearance(GameState.player_outfit_style, hair_id)


func _refresh_outfit_buttons() -> void:
	if _outfit_buttons.is_empty():
		return
	var is_classic := (GameState.player_outfit_style != "sunnyside")
	var c_btn := _outfit_buttons.get("classic") as Button
	if c_btn != null:
		c_btn.button_pressed = is_classic
	var s_btn := _outfit_buttons.get("sunnyside") as Button
	if s_btn != null:
		s_btn.button_pressed = not is_classic
	for hair_id in GameState.SUNNYSIDE_HAIRS:
		var h_btn := _outfit_buttons.get(hair_id) as Button
		if h_btn != null:
			h_btn.button_pressed = (GameState.player_hair_style == hair_id)

func _rebuild_hotbar() -> void:
	if hotbar_row == null:
		return
	for child in hotbar_row.get_children():
		# A hotbar slot is still emitting "pressed" while this rebuild runs:
		# free() is refused mid-signal and the row would grow every click.
		hotbar_row.remove_child(child)
		child.queue_free()
	var title := Label.new()
	title.text = "快捷栏\n拖入物品"
	title.custom_minimum_size = Vector2(86, 0)
	title.add_theme_font_size_override("font_size", 11)
	title.add_theme_color_override("font_color", Color(0.24, 0.13, 0.07, 1))
	hotbar_row.add_child(title)
	for i in range(GameState.HOTBAR_SIZE):
		var item_id := GameState.get_hotbar_id(i)
		var cnt := GameState.get_item_count(item_id) if not item_id.is_empty() else 0
		var slot := InventorySlotScript.new()
		slot.name = "HotbarSlot_%d" % i
		slot.custom_minimum_size = Vector2(38, 38)
		slot.flat = true
		# An empty slot has nothing to use, so the cursor skips it; an occupied
		# one must be reachable or the hotbar is mouse-only.
		slot.focus_mode = Control.FOCUS_ALL if cnt > 0 else Control.FOCUS_NONE
		slot.configure("hotbar", i, item_id, cnt)
		slot.tooltip_text = "点击使用/选中；可拖拽排序或拖入新物品"
		slot.pressed.connect(_on_hotbar_clicked.bind(i))
		slot.swap_requested.connect(_on_swap_requested)
		var disc := UiThemeHelper.make_slot_bg(cnt > 0)
		Harvest.slot(disc,cnt>0)
		if cnt <= 0:
			disc.modulate = Color(0.92, 0.88, 0.82, 0.65)
		slot.add_child(disc)
		if cnt > 0:
			var icon := TextureRect.new()
			icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			icon.set_anchors_preset(Control.PRESET_CENTER)
			icon.offset_left = -13.0
			icon.offset_top = -13.0
			icon.offset_right = 13.0
			icon.offset_bottom = 13.0
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var icon_path := GameState.get_item_icon(item_id)
			if ResourceLoader.exists(icon_path):
				icon.texture = load(icon_path) as Texture2D
			slot.add_child(icon)
			var count_lbl := Label.new()
			count_lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
			count_lbl.offset_top = -13.0
			count_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			count_lbl.text = str(cnt)
			count_lbl.add_theme_font_size_override("font_size", 10)
			count_lbl.add_theme_color_override("font_outline_color", Color(0.16, 0.1, 0.08, 1))
			count_lbl.add_theme_constant_override("outline_size", 2)
			count_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			slot.add_child(count_lbl)
		hotbar_row.add_child(slot)


func _grid_id_at(index: int) -> String:
	if index < 0 or index >= _grid_item_ids.size():
		return ""
	return _grid_item_ids[index]


func _on_swap_requested(from_kind: String, from_index: int, to_kind: String, to_index: int, dragged_item_id: String = "") -> void:
	if from_kind == "item" and to_kind == "item":
		# Both sides are grid positions, but the grid lists the ordered defaults
		# (and any extra held id) while inventory_order can hold ids the grid
		# skips. Swapping raw positions then moved a different pair, so resolve
		# both ends by item id.
		var from_id := dragged_item_id
		if from_id.is_empty():
			from_id = _grid_id_at(from_index)
		var a := GameState.inventory_order.find(from_id)
		var b := GameState.inventory_order.find(_grid_id_at(to_index))
		if a >= 0 and b >= 0:
			GameState.swap_inventory_order(a, b)
	elif from_kind == "item" and to_kind == "hotbar":
		# Assign the item that was actually dragged. `from_index` is a grid
		# position; the grid skips ids missing from DEFAULT_INVENTORY, so
		# looking the index up in inventory_order could hand the hotbar a
		# different item (or an empty id, which clears the slot).
		var item_id := dragged_item_id
		if item_id.is_empty():
			item_id = _grid_id_at(from_index)
		GameState.set_hotbar_slot(to_index, item_id)
	elif from_kind == "hotbar" and to_kind == "hotbar":
		GameState.swap_hotbar_slots(from_index, to_index)
	elif from_kind == "hotbar" and to_kind == "item":
		GameState.set_hotbar_slot(from_index, "")
	_rebuild_grid()


func _on_hotbar_clicked(index: int) -> void:
	GameState.use_hotbar_slot(index)
	_rebuild_grid()


func _set_filter(mode: String) -> void:
	_filter = mode
	_sync_filter_buttons()
	AudioManager.play_sfx("ui_click")
	_rebuild_grid()


func _sync_filter_buttons() -> void:
	if all_btn != null:
		all_btn.button_pressed = (_filter == "all")
	if owned_btn != null:
		owned_btn.button_pressed = (_filter == "owned")
	if codex_btn != null:
		codex_btn.button_pressed = (_filter == "codex")


func _matches_filter(unlocked: bool) -> bool:
	match _filter:
		"all":
			return true
		"codex":
			return not unlocked
		_:
			return unlocked


func _rebuild_grid() -> void:
	if item_grid == null:
		return
	# Remember the slot under the cursor: this rebuild frees it.
	var focus_key := _focused_slot_key()
	for child in item_grid.get_children():
		# Drag/drop swaps rebuild the grid from inside a slot's own signal.
		item_grid.remove_child(child)
		child.queue_free()

	var all_keys: Array = []
	for order_id in GameState.inventory_order:
		if GameState.DEFAULT_INVENTORY.has(order_id) and not (order_id in all_keys):
			all_keys.append(order_id)
	for default_key in GameState.DEFAULT_INVENTORY.keys():
		if not (str(default_key) in all_keys):
			all_keys.append(str(default_key))
	# A save or an MP snapshot can carry an id this build has no DEFAULT_INVENTORY
	# entry for (older item, server-side content). Without a slot it was invisible
	# and could never be sold, placed or eaten again.
	var held_extra: Array[String] = []
	for raw_id in GameState.inventory.keys():
		var extra_id := str(raw_id)
		if extra_id.is_empty() or extra_id in all_keys or held_extra.has(extra_id):
			continue
		if GameState.get_item_count(extra_id) > 0:
			held_extra.append(extra_id)
	held_extra.sort()
	for extra_id in held_extra:
		all_keys.append(extra_id)
	_grid_item_ids.clear()
	for key in all_keys:
		_grid_item_ids.append(str(key))
	var unlocked_total := 0
	for slot_index in range(all_keys.size()):
		var item_id := str(all_keys[slot_index])
		var cnt := GameState.get_item_count(item_id)
		var unlocked := (item_id in GameState.unlocked_codex) or cnt > 0
		if unlocked:
			unlocked_total += 1

		var slot := InventorySlotScript.new()
		slot.name = "ItemSlot_%s" % item_id
		slot.visible = _matches_filter(unlocked)
		slot.custom_minimum_size = Vector2(79, 66)
		slot.flat = true
		# Keyboard/gamepad: a focused slot selects on ui_accept, exactly like a
		# mouse click. With the button mouse-only the bag could not be used at all.
		slot.focus_mode = Control.FOCUS_ALL
		slot.configure("item", slot_index, item_id, cnt)
		slot.tooltip_text = _build_slot_tooltip(item_id, unlocked, cnt)
		slot.pressed.connect(_on_slot_selected.bind(item_id, unlocked))
		slot.swap_requested.connect(_on_swap_requested)

		var is_selected := unlocked and item_id == _selected_item_id
		var disc := UiThemeHelper.make_slot_bg(is_selected)
		Harvest.slot(disc,is_selected)
		if not unlocked:
			disc.modulate = Color(0.76, 0.72, 0.66, 0.72)
		slot.add_child(disc)

		var icon_rect := TextureRect.new()
		icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon_rect.set_anchors_preset(Control.PRESET_CENTER)
		icon_rect.offset_left = -16.0
		icon_rect.offset_top = -18.0
		icon_rect.offset_right = 16.0
		icon_rect.offset_bottom = 14.0
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var icon_path := GameState.get_item_icon(item_id)
		if ResourceLoader.exists(icon_path):
			icon_rect.texture = load(icon_path) as Texture2D
		icon_rect.modulate = Color(1, 1, 1, 1) if unlocked else Color(0.14, 0.12, 0.14, 0.42)
		slot.add_child(icon_rect)

		var badge_lbl := Label.new()
		badge_lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		badge_lbl.offset_top = -20.0
		badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge_lbl.add_theme_font_size_override("font_size", 12)
		badge_lbl.add_theme_color_override("font_outline_color", Color(0.18, 0.12, 0.08, 1.0))
		badge_lbl.add_theme_constant_override("outline_size", 0)
		if unlocked:
			badge_lbl.text = "%s ×%d" % [str(GameState.ITEM_NAMES.get(item_id, item_id)).left(4), cnt]
			badge_lbl.add_theme_color_override("font_color", Harvest.INK)
		else:
			badge_lbl.text = "?"
			badge_lbl.add_theme_color_override("font_color", Color(0.8, 0.78, 0.82, 0.85))
		slot.add_child(badge_lbl)

		item_grid.add_child(slot)

	_rebuild_hotbar()
	if skills_label != null:
		var skill_parts: Array[String] = []
		for skill_id in ["farming", "mining", "foraging", "fishing", "combat"]:
			skill_parts.append(GameState.get_skill_progress_text(skill_id))
		skills_label.text = "   ".join(skill_parts)
	if friendship_label != null:
		friendship_label.text = "友情：" + GameState.get_npc_friendship_summary()
		friendship_label.tooltip_text = "切换顶部「社交」页签查看 14 位邻居立绘、生日与最爱礼物\n" + friendship_label.text
		friendship_label.mouse_filter = Control.MOUSE_FILTER_PASS
	if coin_summary_label != null:
		coin_summary_label.text = "金币 %d" % GameState.coins
	if ship_all_btn != null:
		var ship_count := GameState.get_shipping_pending_count()
		ship_all_btn.text = "全部放入出货箱" if ship_count <= 0 else "出货箱待结算 %d 件" % ship_count
	if action_status_label != null:
		action_status_label.text = "当前显示：%s" % ("全部物品" if _filter == "all" else ("仅持有物品" if _filter == "owned" else "未收录图鉴"))
	if codex_summary_label != null:
		codex_summary_label.text = "物产图鉴：%d / %d" % [unlocked_total, all_keys.size()]
	if not _selected_item_id.is_empty():
		var sel_cnt := GameState.get_item_count(_selected_item_id)
		var sel_unlocked := (_selected_item_id in GameState.unlocked_codex) or sel_cnt > 0
		_update_detail_text(_selected_item_id, sel_unlocked)
	elif action_status_label != null:
		action_status_label.text = "选择物品查看用途"
	if not focus_key.is_empty():
		_focus_slot(focus_key)


func _on_eat_selected() -> void:
	if _selected_item_id.is_empty():
		return
	GameState.eat_item(_selected_item_id)
	_rebuild_grid()


func _on_ship_selected() -> void:
	if _selected_item_id.is_empty():
		return
	if NetworkManager.is_client():
		NetworkManager.send_ship_item(_selected_item_id, 0)
	else:
		GameState.ship_item(_selected_item_id, 0)
	_rebuild_grid()


func _on_place_selected() -> void:
	if _selected_item_id.is_empty() or _player == null:
		return
	var world: Node = _player
	while world != null and not world.has_method("place_machine_near_player"):
		world = world.get_parent()
	if world == null:
		action_status_label.text = "这里不能放置设备"
		return
	if bool(world.call("place_machine_near_player", _selected_item_id)):
		close_modal()


func _on_ship_all() -> void:
	if NetworkManager.is_client():
		NetworkManager.send_ship_all()
	else:
		GameState.ship_all_sellable()
	_rebuild_grid()


func _on_slot_selected(item_id: String, unlocked: bool) -> void:
	AudioManager.play_sfx("ui_click")
	_selected_item_id = item_id
	_refresh_slot_highlights()
	_update_detail_text(item_id, unlocked)


func _refresh_slot_highlights() -> void:
	if item_grid == null:
		return
	for child in item_grid.get_children():
		var slot := child as Button
		if slot == null:
			continue
		var disc := slot.get_node_or_null("Disc") as NinePatchRect
		if disc == null:
			continue
		var slot_item_id := slot.name.trim_prefix("ItemSlot_")
		var unlocked := (slot_item_id in GameState.unlocked_codex) or GameState.get_item_count(slot_item_id) > 0
		Harvest.slot(disc,unlocked and slot_item_id==_selected_item_id)
		disc.texture = UiThemeHelper.SLOT_ACTIVE_TEX if (unlocked and slot_item_id == _selected_item_id) else UiThemeHelper.SLOT_IDLE_TEX

func _update_detail_text(item_id: String, unlocked: bool) -> void:
	if detail_label == null:
		return
	if eat_btn != null:
		eat_btn.disabled = not unlocked or not GameState.ENERGY_FOOD_RESTORE.has(item_id) or GameState.get_item_count(item_id) <= 0
	if _equip_btn != null:
		var is_eq_item := unlocked and GameState.EQUIPMENT_DEFS.has(item_id) and GameState.get_item_count(item_id) > 0
		_equip_btn.visible = is_eq_item
		if is_eq_item:
			_equip_btn.text = "卸下" if GameState.is_item_equipped(item_id) else "装备"
			_equip_btn.disabled = false
	if ship_btn != null:
		ship_btn.disabled = not unlocked or item_id in GameState.KEEPSAKE_SHORT_NAMES or item_id.ends_with("_seed") or not GameState.ITEM_SELL_PRICES.has(item_id) or GameState.get_item_count(item_id) <= 0
	if place_btn != null:
		place_btn.disabled = not unlocked or not GameState.is_machine_item(item_id) or GameState.get_item_count(item_id) <= 0
	preview.texture = load(GameState.get_item_icon(item_id)) if unlocked and ResourceLoader.exists(GameState.get_item_icon(item_id)) else Harvest.icon(4)
	if not unlocked:
		detail_label.text = "尚未收录\n\n探索各地，发现新物产。"
		return
	var title := str(GameState.ITEM_NAMES.get(item_id,item_id))
	var lines := PackedStringArray([title, "持有  × %d" % GameState.get_item_count(item_id)])
	if item_id in GameState.FOOD_FULLNESS:
		lines.append("体力 +%d    饱腹 +%d" % [GameState.ENERGY_FOOD_RESTORE[item_id],GameState.FOOD_FULLNESS[item_id]])
	if item_id.ends_with("_seed"):
		lines.append("在苗床按 E 播种")
	elif item_id=="wildflower":
		lines.append("可交给花匠调茶")
	elif item_id in GameState.ITEM_SELL_PRICES:
		lines.append("出货单价  %d 金币" % GameState.ITEM_SELL_PRICES[item_id])
	elif not item_id in GameState.FOOD_FULLNESS:
		lines.append("纪念信物 · 珍藏")
	detail_label.text = "\n".join(lines)
	action_status_label.text = "可食用" if not eat_btn.disabled else ("可出货" if not ship_btn.disabled else "")

const Harvest = preload("res://scripts/ui/harvest_skin.gd")
var preview:TextureRect

func _style_bag() -> void:
	var panel := $Root/CenterPanel
	var v := panel.get_node("Margin/VBox")
	panel.offset_left=-490
	panel.offset_right=490
	Harvest.paper(panel)
	Harvest.skin_modal(panel)
	var layout := {
		"HeaderRow":[4,0,916,48], "FilterRow":[6,56,618,38],
		"GridBoard":[4,103,630,307], "DetailBoard":[647,56,273,354],
		"HotbarBoard":[4,418,312,60], "ActionRow":[334,426,586,42],
		"OutfitBoard":[4,486,916,49], "SkillsBoard":[4,542,916,62]
	}
	for key in layout:
		var dims:Array = layout[key]
		Harvest.place(v.get_node(key),dims[0],dims[1],dims[2],dims[3])
	var detail := v.get_node("DetailBoard")
	preview = Harvest.stamp(detail,3,91,39,92)
	preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	Harvest.place(detail_label,14,157,245,171)
	detail_label.text = "选择物品\n查看用途和数量"
	detail_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	detail_label.add_theme_font_size_override("font_size",19)
	detail_label.add_theme_constant_override("line_spacing",10)
	Harvest.stamp(v,7,16,6,36)
	v.get_node("HeaderRow/TitleBanner").size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	codex_summary_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.get_node("HeaderRow/CoinBox/CoinIcon").texture = preload("res://assets/ui/meal_coin.png")
	Harvest.font(v.get_node("HeaderRow/TitleBanner/TitleLabel"),22,Harvest.PINE)
	Harvest.font(action_status_label,14)
	for btn in [eat_btn,ship_btn,place_btn]:
		btn.custom_minimum_size.x=105
	for line in [skills_label,friendship_label]:
		Harvest.font(line,14)
		line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		line.autowrap_mode = TextServer.AUTOWRAP_OFF
		line.clip_text = true


const TAB_DEFS := [
	["bag", "行囊"],
	["skills", "技能"],
	["social", "社交"],
	["map", "世界地图"],
]

const SOCIAL_NPC_ORDER: Array[String] = [
	"companion", "farmer", "blacksmith", "florist", "grandma", "painter", "angler",
	"lumberjack", "goblin", "skeleton", "station_master", "city_grocer", "city_courier", "yeti",
]

const WORLD_MAP_NODES := {
	"whispering_woods": {"name": "微风松林", "pos": Vector2(244, 113), "desc": "砍伐木材、采集蘑菇 · 樵夫阿木 / 蘑菇商咕噜 / 守矿咔咔"},
	"mine": {"name": "松林矿洞", "pos": Vector2(76, 113), "desc": "多层矿洞探索 · 采掘矿脉与史莱姆战斗"},
	"tiny_ski": {"name": "云顶滑雪场", "pos": Vector2(426, 41), "desc": "四季雪坡 · 雪怪白团回转赛与山巅宝箱"},
	"starlight_hill": {"name": "星光山丘", "pos": Vector2(598, 113), "desc": "观景高地与天文小屋 · 冬 8 日星光夜会场"},
	"tiny_city": {"name": "晴空微缩小镇", "pos": Vector2(244, 321), "desc": "杂货店长小城 · 快递员阿速 · 市民公园"},
	"station_path": {"name": "林间小站", "pos": Vector2(244, 222), "desc": "启程站台 · 老站长周伯 · 社区中心修复区 · 春 13 花祭"},
	"stream_valley": {"name": "溪流花谷", "pos": Vector2(426, 222), "desc": "沿河垂钓点与花甸 · 钓客柳叔 / 花匠杏儿 / 画师沈墨"},
	"cottage_yard": {"name": "橡树小屋庭院", "pos": Vector2(776, 218), "desc": "家园温室、牧场动物与出货箱 · 阿禾 / 梅婶 / 同伴"},
	"cottage_interior": {"name": "小屋室内", "pos": Vector2(820, 116), "desc": "暖床休息存档 · 料理灶台 · 换装衣橱"},
	"mirror_lake": {"name": "镜湖浅滩", "pos": Vector2(426, 320), "desc": "湖畔垂钓、拾贝与圆舟探索 · 夏 11 灯会"},
	"windmill_market": {"name": "风车集市", "pos": Vector2(598, 264), "desc": "北侧村口通往庭院、花谷与山丘 · 铁匠铺、种子铺 · 秋 16 丰收祭"},
}

const WORLD_MAP_EDGES := [
	["whispering_woods", "mine"],
	["whispering_woods", "tiny_ski"],
	["whispering_woods", "starlight_hill"],
	["whispering_woods", "station_path"],
	["tiny_ski", "starlight_hill"],
	["starlight_hill", "windmill_market"],
	["tiny_city", "station_path"],
	["station_path", "stream_valley"],
	["stream_valley", "windmill_market"],
	["cottage_yard", "cottage_interior"],
	["stream_valley", "mirror_lake"],
	["mirror_lake", "windmill_market"],
	["cottage_yard", "windmill_market"],
	["tiny_city", "windmill_market"],
]


static func next_stop(origin: String, destination: String) -> String:
	var queue := [origin]
	var first := {origin: ""}
	while not queue.is_empty():
		var here: String = queue.pop_front()
		if here == destination:
			return first[here]
		for edge in WORLD_MAP_EDGES:
			if here not in edge:
				continue
			var other: String = edge[1] if edge[0] == here else edge[0]
			if not first.has(other):
				first[other] = other if here == origin else first[here]
				queue.append(other)
	return ""


func _build_slot_tooltip(item_id: String, unlocked: bool, cnt: int) -> String:
	if not unlocked:
		return "尚未收录"
	var parts: Array[String] = ["%s（持有 ×%d）" % [str(GameState.ITEM_NAMES.get(item_id, item_id)), cnt]]
	if item_id in GameState.FOOD_FULLNESS:
		parts.append("食用：体力 +%d · 饱腹 +%d" % [int(GameState.ENERGY_FOOD_RESTORE.get(item_id, 0)), int(GameState.FOOD_FULLNESS.get(item_id, 0))])
	if item_id.ends_with("_seed"):
		parts.append("可在苗床播种")
	elif item_id in GameState.ITEM_SELL_PRICES:
		parts.append("出货单价：%d 金币" % GameState.get_effective_sell_price(item_id))
	if GameState.EQUIPMENT_DEFS.has(item_id):
		var ed: Dictionary = GameState.EQUIPMENT_DEFS[item_id]
		var eq_tag := "（已装备）" if GameState.is_item_equipped(item_id) else ""
		parts.append("装备：%s %s" % [str(ed.get("desc", "")), eq_tag])
	if GameState.fish_records.has(item_id):
		var fr: Dictionary = GameState.fish_records[item_id]
		parts.append("垂钓记录：共 %d 条 · 最大 %d cm" % [int(fr.get("count", 0)), int(fr.get("max_cm", 0))])
	for raw_b in GameState.BUNDLE_DEFS:
		var bd: Dictionary = raw_b
		var bid := str(bd.get("id", ""))
		if GameState.is_bundle_completed(bid):
			continue
		var reqs: Dictionary = bd.get("requires", {})
		if reqs.has(item_id):
			parts.append("★ 社区中心「%s」需要 (%d/%d)" % [str(bd.get("name", "")), cnt, int(reqs[item_id])])
	return "\n".join(parts)


func _build_tabs() -> void:
	var v: Control = $Root/CenterPanel/Margin/VBox
	for k in ["FilterRow", "GridBoard", "DetailBoard", "HotbarBoard", "ActionRow", "OutfitBoard", "SkillsBoard"]:
		var n := v.get_node_or_null(k) as Control
		if n != null:
			_bag_nodes.append(n)
	# Add contextual Equip button inside ActionRow
	var act_row := v.get_node_or_null("ActionRow") as HBoxContainer
	if act_row != null and act_row.get_node_or_null("EquipButton") == null:
		_equip_btn = Button.new()
		_equip_btn.name = "EquipButton"
		_equip_btn.text = "装备"
		_equip_btn.visible = false
		_equip_btn.custom_minimum_size = Vector2(72, 34)
		_equip_btn.focus_mode = Control.FOCUS_ALL
		Harvest.button(_equip_btn, true)
		_equip_btn.pressed.connect(func() -> void:
			if _selected_item_id.is_empty():
				return
			if GameState.is_item_equipped(_selected_item_id):
				GameState.unequip_item(_selected_item_id)
			else:
				GameState.equip_item(_selected_item_id)
			_rebuild_grid()
		)
		act_row.add_child(_equip_btn)
		act_row.move_child(_equip_btn, 0)

	# Insert TabRow cleanly inside HeaderRow so HBox layout pushes CoinBox & CloseButton right with zero overlap
	var header_row := v.get_node_or_null("HeaderRow") as HBoxContainer
	_tab_row = HBoxContainer.new()
	_tab_row.name = "TabRow"
	_tab_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_tab_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_tab_row.add_theme_constant_override("separation", 6)
	_tab_buttons.clear()
	for td in TAB_DEFS:
		var tid: String = td[0]
		var tlabel: String = td[1]
		var b := Button.new()
		b.text = tlabel
		b.toggle_mode = true
		b.custom_minimum_size = Vector2(78, 32)
		b.focus_mode = Control.FOCUS_ALL
		b.add_theme_font_size_override("font_size", 14)
		Harvest.button(b, false)
		b.pressed.connect(_switch_tab.bind(tid))
		_tab_row.add_child(b)
		_tab_buttons[tid] = b
	if header_row != null:
		header_row.add_child(_tab_row)
		header_row.move_child(_tab_row, 1)
	else:
		Harvest.place(_tab_row, 238, 6, 368, 36)
		v.add_child(_tab_row)

	# Skills tab panel (occupies exact main content rectangle y=56..604)
	_skills_panel = ScrollContainer.new()
	_skills_panel.name = "SkillsTabPanel"
	_skills_panel.visible = false
	Harvest.place(_skills_panel, 4, 56, 916, 548)
	_skills_list = VBoxContainer.new()
	_skills_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_skills_list.add_theme_constant_override("separation", 12)
	_skills_panel.add_child(_skills_list)
	v.add_child(_skills_panel)

	# Social tab panel (14 NPC cards with portrait, hearts, birthday, loved gifts)
	_social_panel = ScrollContainer.new()
	_social_panel.name = "SocialTabPanel"
	_social_panel.visible = false
	Harvest.place(_social_panel, 4, 56, 916, 548)
	_social_grid = GridContainer.new()
	_social_grid.columns = 2
	_social_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_social_grid.add_theme_constant_override("h_separation", 12)
	_social_grid.add_theme_constant_override("v_separation", 10)
	_social_panel.add_child(_social_grid)
	v.add_child(_social_panel)

	# Interactive 11-region World Map tab panel
	_map_panel = Control.new()
	_map_panel.name = "WorldMapTabPanel"
	_map_panel.visible = false
	Harvest.place(_map_panel, 4, 56, 916, 548)
	var map_bg := Panel.new()
	Harvest.place(map_bg, 0, 0, 916, 446)
	var mb_st := StyleBoxFlat.new()
	mb_st.bg_color = Color(0.95, 0.89, 0.74, 1.0)
	mb_st.border_color = Color(0.58, 0.40, 0.24, 1.0)
	mb_st.set_border_width_all(3)
	mb_st.set_corner_radius_all(10)
	map_bg.add_theme_stylebox_override("panel", mb_st)
	_map_panel.add_child(map_bg)

	var edges_canvas := Control.new()
	edges_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edges_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	edges_canvas.draw.connect(func() -> void:
		for edge in WORLD_MAP_EDGES:
			var a: Vector2 = WORLD_MAP_NODES[edge[0]]["pos"]
			var b: Vector2 = WORLD_MAP_NODES[edge[1]]["pos"]
			if edge[0] == "tiny_city" and edge[1] == "windmill_market":
				var pts := PackedVector2Array([a, Vector2(a.x, 398), Vector2(b.x, 398), b])
				edges_canvas.draw_polyline(pts, Color(0.68, 0.50, 0.30, 0.72), 6.0, true)
				edges_canvas.draw_polyline(pts, Color(0.92, 0.79, 0.55, 0.90), 2.5, true)
			else:
				edges_canvas.draw_line(a, b, Color(0.68, 0.50, 0.30, 0.72), 6.0, true)
				edges_canvas.draw_line(a, b, Color(0.92, 0.79, 0.55, 0.90), 2.5, true)
	)
	map_bg.add_child(edges_canvas)

	_map_node_buttons.clear()
	for sid in WORLD_MAP_NODES.keys():
		var info: Dictionary = WORLD_MAP_NODES[sid]
		var pos: Vector2 = info["pos"]
		var mb := Button.new()
		mb.text = str(info["name"])
		mb.custom_minimum_size = Vector2(128, 42)
		mb.position = pos - Vector2(64, 21)
		mb.size = Vector2(128, 42)
		mb.focus_mode = Control.FOCUS_ALL
		mb.add_theme_font_size_override("font_size", 14)
		mb.pressed.connect(_on_select_map_region.bind(str(sid)))
		map_bg.add_child(mb)
		_map_node_buttons[sid] = mb

	var info_card := PanelContainer.new()
	Harvest.place(info_card, 0, 458, 916, 86)
	var ic_st := StyleBoxFlat.new()
	ic_st.bg_color = Color(0.98, 0.94, 0.84, 1.0)
	ic_st.border_color = Color(0.62, 0.44, 0.24, 1.0)
	ic_st.set_border_width_all(2)
	ic_st.set_corner_radius_all(8)
	ic_st.content_margin_left = 18
	ic_st.content_margin_right = 18
	ic_st.content_margin_top = 8
	ic_st.content_margin_bottom = 8
	info_card.add_theme_stylebox_override("panel", ic_st)
	_map_info_label = Label.new()
	_map_info_label.mouse_filter = Control.MOUSE_FILTER_PASS
	_map_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_map_info_label.add_theme_font_size_override("font_size", 15)
	_map_info_label.add_theme_color_override("font_color", Color(0.28, 0.16, 0.08, 1.0))
	info_card.add_child(_map_info_label)
	_map_panel.add_child(info_card)
	v.add_child(_map_panel)

	# Hide codex_summary_label slightly right so tab strip never collides
	if codex_summary_label != null:
		codex_summary_label.visible = false


func _switch_tab(tab_id: String) -> void:
	_tab = tab_id
	for k in _tab_buttons.keys():
		var tb := _tab_buttons[k] as Button
		var active: bool = (k == tab_id)
		tb.button_pressed = active
		Harvest.button(tb, active)
	var show_bag := (tab_id == "bag")
	for bn in _bag_nodes:
		bn.visible = show_bag
	if _skills_panel != null:
		_skills_panel.visible = (tab_id == "skills")
	if _social_panel != null:
		_social_panel.visible = (tab_id == "social")
	if _map_panel != null:
		_map_panel.visible = (tab_id == "map")
	if tab_id == "skills":
		_rebuild_skills_tab()
	elif tab_id == "social":
		_rebuild_social_tab()
	elif tab_id == "map":
		_map_selected_id = _map_location()
		_refresh_map_tab()


func _rebuild_skills_tab() -> void:
	if _skills_list == null:
		return
	for ch in _skills_list.get_children():
		_skills_list.remove_child(ch)
		ch.queue_free()
	var skill_defs := [
		["farming", "耕种", "water", "提升星级作物收益概率，降低浇水与播种体力消耗"],
		["mining", "采矿", "pickaxe", "降低挥镐体力消耗，更快深入矿洞高层"],
		["foraging", "采集", "axe", "降低伐木/挖掘体力消耗，提高林间劳作续航"],
		["fishing", "钓鱼", "rod", "拉长钓鱼绿色控条并降低目标鱼儿晃动难度"],
		["combat", "战斗", "sword", "提升武器伤害、防御与最大生命，Lv5/Lv10 可选战士/斥候职业分支"],
	]
	for sd in skill_defs:
		var sid: String = sd[0]
		var sname: String = sd[1]
		var tool_ic: String = sd[2]
		var desc: String = sd[3]
		var lv := GameState.get_skill_level(sid)
		var xp := GameState.get_skill_xp(sid)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		row.custom_minimum_size = Vector2(0, 74)
		var ip := "res://assets/ui/tools/%s.png" % tool_ic
		if ResourceLoader.exists(ip):
			var ic := TextureRect.new()
			ic.texture = load(ip) as Texture2D
			ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ic.custom_minimum_size = Vector2(40, 40)
			ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			row.add_child(ic)
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation", 4)
		var title := Label.new()
		title.add_theme_font_size_override("font_size", 17)
		title.add_theme_color_override("font_color", Color(0.28, 0.16, 0.08, 1.0))
		title.text = "%s   Lv %d / %d" % [sname, lv, GameState.SKILL_MAX_LEVEL]
		col.add_child(title)
		var pb := ProgressBar.new()
		pb.custom_minimum_size = Vector2(0, 14)
		pb.show_percentage = false
		if lv >= GameState.SKILL_MAX_LEVEL:
			pb.max_value = 100
			pb.value = 100
		else:
			var base_xp: int = GameState.SKILL_XP_THRESHOLDS[lv]
			var next_xp: int = GameState.SKILL_XP_THRESHOLDS[lv + 1]
			pb.max_value = maxf(1.0, float(next_xp - base_xp))
			pb.value = clampf(float(xp - base_xp), 0.0, pb.max_value)
		col.add_child(pb)
		var d_lbl := Label.new()
		d_lbl.add_theme_font_size_override("font_size", 13)
		d_lbl.add_theme_color_override("font_color", Color(0.42, 0.28, 0.18, 1.0))
		d_lbl.text = desc
		col.add_child(d_lbl)
		if GameState.SKILL_PROFESSIONS.has(sid):
			var p_tiers: Dictionary = GameState.SKILL_PROFESSIONS[sid]
			for tier in [5, 10]:
				if lv < tier:
					continue
				var pk := "%s_%d" % [sid, tier]
				var opts: Array = p_tiers.get(tier, [])
				if GameState.chosen_professions.has(pk):
					var chosen_id := str(GameState.chosen_professions[pk])
					var chosen_txt := chosen_id
					for raw_o in opts:
						var od: Dictionary = raw_o
						if str(od.get("id", "")) == chosen_id:
							chosen_txt = "★ Lv%d 专精：%s · %s" % [tier, str(od.get("name", "")), str(od.get("desc", ""))]
					var badge := Label.new()
					badge.add_theme_font_size_override("font_size", 12)
					badge.add_theme_color_override("font_color", Color(0.18, 0.44, 0.20, 1.0))
					badge.text = chosen_txt
					col.add_child(badge)
				elif opts.size() >= 2:
					var pick_row := HBoxContainer.new()
					pick_row.add_theme_constant_override("separation", 8)
					var lbl_p := Label.new()
					lbl_p.text = "Lv%d 专精：" % tier
					lbl_p.add_theme_font_size_override("font_size", 12)
					lbl_p.add_theme_color_override("font_color", Color(0.58, 0.30, 0.10, 1.0))
					pick_row.add_child(lbl_p)
					for raw_o in opts:
						var od: Dictionary = raw_o
						var oid := str(od.get("id", ""))
						var ob := Button.new()
						ob.text = "%s（%s）" % [str(od.get("name", "")), str(od.get("desc", ""))]
						ob.custom_minimum_size = Vector2(0, 28)
						ob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
						ob.add_theme_font_size_override("font_size", 11)
						ob.pressed.connect(func() -> void:
							GameState.choose_profession(sid, tier, oid)
							_rebuild_skills_tab()
						)
						pick_row.add_child(ob)
					col.add_child(pick_row)
		row.add_child(col)
		_skills_list.add_child(UiThemeHelper.wrap_row_card(row, 16, 10))


func _npc_portrait_path(npc_id: String) -> String:
	match npc_id:
		"companion":
			return "res://assets/sprites/characters/girl_portrait.png" if GameState.player_gender == "boy" else "res://assets/sprites/characters/boy_portrait.png"
		"city_grocer":
			return "res://assets/sprites/city/city_grocer_portrait.png"
		"city_courier":
			return "res://assets/sprites/city/city_courier_portrait.png"
		"yeti":
			return "res://assets/sprites/ski/ski_yeti_portrait.png"
		_:
			return "res://assets/sprites/characters/%s_portrait.png" % npc_id


func _rebuild_social_tab() -> void:
	if _social_grid == null:
		return
	for ch in _social_grid.get_children():
		_social_grid.remove_child(ch)
		ch.queue_free()
	for npc_id in SOCIAL_NPC_ORDER:
		var card := HBoxContainer.new()
		card.add_theme_constant_override("separation", 10)
		card.custom_minimum_size = Vector2(420, 74)
		var pp := _npc_portrait_path(npc_id)
		if ResourceLoader.exists(pp):
			var pr := TextureRect.new()
			pr.texture = load(pp) as Texture2D
			pr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			pr.custom_minimum_size = Vector2(48, 48)
			pr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			pr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			pr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			card.add_child(pr)
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation", 2)
		var hearts := GameState.get_npc_hearts(npc_id)
		var pts := GameState.get_npc_friendship(npc_id)
		var bday_txt := ""
		if GameState.NPC_BIRTHDAYS.has(npc_id):
			var bd: Array = GameState.NPC_BIRTHDAYS[npc_id]
			bday_txt = " · 生日 %s%d日" % [GameState.get_season_name(str(bd[0])).left(1), int(bd[1])]
		var gifted := bool(GameState.npc_gifts_today.get(npc_id, false))
		var hdr := Label.new()
		hdr.add_theme_font_size_override("font_size", 14)
		hdr.add_theme_color_override("font_color", Color(0.26, 0.14, 0.08, 1.0))
		var rom_tag := ""
		if npc_id == "companion":
			if GameState.companion_married:
				rom_tag = " [💍伴侣]"
			elif GameState.companion_dating:
				rom_tag = " [💕恋人]"
		hdr.text = "%s%s%s%s" % [GameState.get_npc_name(npc_id), rom_tag, bday_txt, ("  [今日已送]" if gifted else "")]
		col.add_child(hdr)
		var loc_info := GameState.get_npc_current_location(npc_id)
		var loc_sid := str(loc_info.get("scene", "station_path"))
		var loc_name := SceneManager.get_scene_title(loc_sid)
		var loc_lbl := Label.new()
		loc_lbl.add_theme_font_size_override("font_size", 11)
		loc_lbl.add_theme_color_override("font_color", Color(0.24, 0.44, 0.24, 1.0))
		loc_lbl.text = "当前：%s · %s" % [loc_name, str(loc_info.get("activity", "散步"))]
		col.add_child(loc_lbl)
		var hbar := Label.new()
		hbar.add_theme_font_size_override("font_size", 13)
		hbar.add_theme_color_override("font_color", Color(0.76, 0.18, 0.22, 1.0))
		var filled := "♥".repeat(clampi(hearts, 0, 10))
		var empty := "♡".repeat(clampi(10 - hearts, 0, 10))
		hbar.text = "%s%s  (%d/2500)" % [filled, empty, pts]
		col.add_child(hbar)
		var loved_row := HBoxContainer.new()
		loved_row.add_theme_constant_override("separation", 5)
		var l_tag := Label.new()
		l_tag.add_theme_font_size_override("font_size", 12)
		l_tag.add_theme_color_override("font_color", Color(0.46, 0.30, 0.18, 1.0))
		l_tag.text = "最爱："
		loved_row.add_child(l_tag)
		for gift_id in GameState.NPC_LOVED_GIFTS.get(npc_id, []):
			var g_path := GameState.get_item_icon(str(gift_id))
			if not g_path.is_empty() and ResourceLoader.exists(g_path):
				var gi := TextureRect.new()
				gi.texture = load(g_path) as Texture2D
				gi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				gi.custom_minimum_size = Vector2(18, 18)
				gi.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				gi.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				gi.tooltip_text = str(GameState.ITEM_NAMES.get(str(gift_id), gift_id))
				loved_row.add_child(gi)
		col.add_child(loved_row)
		card.add_child(col)
		_social_grid.add_child(UiThemeHelper.wrap_row_card(card, 10, 8))


func _on_select_map_region(scene_id: String) -> void:
	_map_selected_id = scene_id
	AudioManager.play_sfx("ui_click")
	_refresh_map_tab()


func _map_location() -> String:
	var id := GameState.current_scene_id
	if id in ["market_mill", "market_bakery", "market_smithy", "market_seeds", "smith_loft", "mei_home", "xing_home"]:
		return "windmill_market"
	return id if WORLD_MAP_NODES.has(id) else "station_path"


func _refresh_map_tab() -> void:
	var cur := _map_location()
	for sid in _map_node_buttons.keys():
		var mb := _map_node_buttons[sid] as Button
		var is_cur: bool = (sid == cur)
		var is_sel: bool = (sid == _map_selected_id)
		var nm := str(WORLD_MAP_NODES[sid]["name"])
		var here_npcs := GameState.get_npcs_in_scene(str(sid))
		var badge := (" (%d)" % here_npcs.size()) if not here_npcs.is_empty() else ""
		mb.text = (("★ " + nm) if is_cur else nm) + badge
		var st := StyleBoxFlat.new()
		st.set_border_width_all(3 if (is_cur or is_sel) else 2)
		st.set_corner_radius_all(8)
		if is_cur:
			st.bg_color = Color(0.24, 0.56, 0.34, 1.0)
			st.border_color = Color(1.0, 0.86, 0.34, 1.0)
			mb.add_theme_color_override("font_color", Color.WHITE)
		elif is_sel:
			st.bg_color = Color(0.96, 0.84, 0.56, 1.0)
			st.border_color = Color(0.68, 0.38, 0.14, 1.0)
			mb.add_theme_color_override("font_color", Color(0.24, 0.12, 0.06, 1.0))
		else:
			st.bg_color = Color(0.99, 0.96, 0.88, 1.0)
			st.border_color = Color(0.56, 0.38, 0.22, 1.0)
			mb.add_theme_color_override("font_color", Color(0.30, 0.18, 0.10, 1.0))
		mb.add_theme_stylebox_override("normal", st)
		mb.add_theme_stylebox_override("hover", st)
		mb.add_theme_stylebox_override("focus", st)
		mb.add_theme_stylebox_override("pressed", st)
	if _map_info_label != null and WORLD_MAP_NODES.has(_map_selected_id):
		var sel: Dictionary = WORLD_MAP_NODES[_map_selected_id]
		var loc_tag := "  （你目前在这里）" if _map_selected_id == cur else ""
		var via := next_stop(cur, _map_selected_id)
		if WORLD_MAP_NODES.has(via):
			loc_tag = "  ·  下一站 " + str(WORLD_MAP_NODES[via]["name"])
		loc_tag += preload("res://scripts/world/seasonal_sightings.gd").hint(_map_selected_id)
		var npcs_here := GameState.get_npcs_in_scene(_map_selected_id)
		var npc_txt := ""
		var activities := {}
		var names: Array[String] = []
		for ni in npcs_here:
			var activity := str(ni["activity"])
			var npc_name := GameState.get_npc_name(str(ni["npc_id"]))
			names.append(npc_name)
			if not activities.has(activity):
				activities[activity] = []
			activities[activity].append(npc_name)
		var parts: Array[String] = []
		for activity in activities:
			parts.append("%s（%s）" % ["、".join(activities[activity]), activity])
		_map_info_label.tooltip_text = "\n".join(parts)
		if not parts.is_empty():
			var details := " · ".join(parts)
			if details.length() > 48:
				details = "、".join(names)
			npc_txt = "\n在场村民：" + details
		_map_info_label.text = "%s%s\n%s%s" % [str(sel["name"]), loc_tag, str(sel["desc"]), npc_txt]
