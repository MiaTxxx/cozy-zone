extends CanvasLayer

const InventorySlotScript := preload("res://scripts/ui/inventory_slot.gd")

var _player: CharacterBody2D = null
var _selected_item_id: String = ""
var _outfit_buttons: Dictionary = {}
var _filter: String = "owned"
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


func bind_player(player_node: CharacterBody2D) -> void:
	_player = player_node


func toggle_modal() -> void:
	if visible:
		close_modal()
	else:
		open_modal()


func open_modal() -> void:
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
	_rebuild_grid()
	_refresh_outfit_buttons()
	# Opened from the bookshelf with a controller: put the cursor on a held stack
	# (or the close button) instead of leaving focus nowhere.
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
		friendship_label.tooltip_text = friendship_label.text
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
