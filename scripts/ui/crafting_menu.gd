extends CanvasLayer

# A double click on 制作 fires "pressed" twice; one gesture must cost exactly one
# recipe. The lock is keyed to the recipe under the cursor: every row keeps its
# recipe for the whole session, so a fast click on another recipe is not
# swallowed (no materials spent, no toast, nothing happened).
const CRAFT_LOCK_MSEC := 300
# Focus key for the header's close button; every other key is a recipe id.
const FOCUS_CLOSE := "#close"

@onready var rows: VBoxContainer = $Root/Panel/Margin/VBox/Scroll/Rows
@onready var close_btn: Button = $Root/Panel/Margin/VBox/Header/CloseButton
@onready var coin_label: Label = $Root/Panel/Margin/VBox/Header/CoinLabel
@onready var status_label: Label = $Root/Panel/Margin/VBox/StatusLabel

var _last_craft_id := ""
var _last_craft_msec := -CRAFT_LOCK_MSEC
# Only we may undo the pause we set: closing a stacked menu must never resume
# the world behind another overlay.
var _paused_world := false
# What open_*() actually took: a server drop flips the client to single player
# while the panel is open, and a close that asks the mode now then leaks the
# modal key, blocking every overlay for the rest of the session.
var _modal_open := false
var _tree: SceneTree = null
# One row per recipe, built once and then updated in place. Rebuilding the list
# on every GameState.state_changed destroyed the button under a mouse that was
# already down — online the server pushes deltas (another player's flower,
# crop, machine) while you click — so the release hit a freed node and the
# press was silently lost. It also threw away the scroll position on each sync.
var _row_labels: Array[Label] = []
var _row_buttons: Array[Button] = []


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tree = get_tree()
	close_btn.pressed.connect(_close)
	GameState.state_changed.connect(func() -> void:
		if visible:
			_refresh()
	)


func open_shop() -> void:
	if visible:
		return
	if get_tree().paused or GameState.has_open_modal():
		# Another overlay (shop, board, fishing, chat) already owns the screen.
		# Stacking here used to leave the world paused behind the second menu
		# once the first one closed. Callers instantiate us per trigger, so a
		# refused menu frees itself instead of lingering invisible.
		queue_free()
		return
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, true)
		_modal_open = true
	else:
		_paused_world = true
		get_tree().paused = true
	_last_craft_id = ""
	_last_craft_msec = Time.get_ticks_msec() - CRAFT_LOCK_MSEC
	_refresh()
	_focus_action("")
	AudioManager.play_sfx("dialogue_open", 1.0, 1.06, -3.0)


func _close() -> void:
	if not visible:
		return
	visible = false
	if _modal_open:
		_modal_open = false
		GameState.set_modal_open(name, false)
	if _paused_world:
		_paused_world = false
		get_tree().paused = false
	AudioManager.play_sfx("ui_cancel")
	queue_free()


func _exit_tree() -> void:
	if _modal_open:
		_modal_open = false
		GameState.set_modal_open(name, false)
	if _paused_world:
		# Freed without _close (scene swap, world teardown): never leave the
		# clock frozen behind a menu that no longer exists.
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false

func _cost_text(recipe: Dictionary) -> String:
	var cost: Dictionary = recipe.get("cost", {})
	var parts: Array[String] = []
	for raw_id in cost.keys():
		var need := int(cost[raw_id])
		var have := GameState.get_item_count(str(raw_id))
		parts.append("%s %d/%d" % [str(GameState.ITEM_NAMES.get(str(raw_id), raw_id)), have, need])
	return "  ".join(parts)


func _row_text(recipe: Dictionary, recipe_id: String) -> String:
	# Three explicit lines: the old two-part text wrapped the longest recipe
	# mid-label ("已" at the end of the cost line, "造 x0" alone on the next),
	# leaving a broken fragment on the card border. Keeping the made-count
	# first on its own line makes every row read the same way.
	var costs := _cost_text(recipe)
	var made_line := "已造 x%d" % GameState.get_item_count(recipe_id)
	if not costs.is_empty():
		made_line += " · " + costs
	return "%s\n%s\n%s" % [
		str(recipe.get("name", recipe_id)),
		str(recipe.get("desc", "")),
		made_line,
	]


func _build_rows() -> void:
	_row_labels.clear()
	_row_buttons.clear()
	for raw in GameState.CRAFT_RECIPES:
		var recipe: Dictionary = raw
		var recipe_id := str(recipe.get("id", ""))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.custom_minimum_size = Vector2(0, 68)
		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(42, 42)
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var icon_path := GameState.get_item_icon(recipe_id)
		if ResourceLoader.exists(icon_path):
			icon.texture = load(icon_path) as Texture2D
		row.add_child(icon)
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.add_theme_color_override("font_color", Color(0.3, 0.22, 0.14, 1))
		lbl.text = _row_text(recipe, recipe_id)
		row.add_child(lbl)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(104, 40)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		btn.text = "制作"
		btn.disabled = not GameState.can_craft_recipe(recipe_id)
		# Every row used to be FOCUS_NONE with no focus grab on open, so a
		# keyboard/gamepad player could open the workshop and craft nothing.
		btn.focus_mode = Control.FOCUS_NONE if btn.disabled else Control.FOCUS_ALL
		btn.pressed.connect(_on_craft.bind(recipe_id))
		row.add_child(btn)
		rows.add_child(UiThemeHelper.wrap_row_card(row))
		_row_labels.append(lbl)
		_row_buttons.append(btn)


func _refresh() -> void:
	if rows == null:
		return
	var focused_action := _focused_action()
	if _row_buttons.size() != GameState.CRAFT_RECIPES.size():
		for child in rows.get_children():
			rows.remove_child(child)
			child.queue_free()
		_build_rows()
	coin_label.text = "金币 %d" % GameState.coins
	for i in range(GameState.CRAFT_RECIPES.size()):
		var recipe: Dictionary = GameState.CRAFT_RECIPES[i]
		var recipe_id := str(recipe.get("id", ""))
		_row_labels[i].text = _row_text(recipe, recipe_id)
		_row_buttons[i].disabled = not GameState.can_craft_recipe(recipe_id)
		_row_buttons[i].focus_mode = Control.FOCUS_NONE if _row_buttons[i].disabled else Control.FOCUS_ALL
	status_label.text = "制作出的设备与礼盒会进入背包；设备选中后点“放置设备”摆到庭院里。"
	# The focused row may just have become unaffordable (focus_mode NONE drops
	# the focus owner): hand focus to another row or the close button so the
	# keyboard/gamepad player is never stranded without a cursor.
	_focus_action(focused_action)


# Which actionable control owns focus right now, so a refresh that disables the
# row under the cursor can move focus instead of dropping it.
func _focused_action() -> String:
	if not visible or not is_inside_tree():
		return ""
	var owner := get_viewport().gui_get_focus_owner()
	if owner == null or not is_ancestor_of(owner):
		return ""
	if owner == close_btn:
		return FOCUS_CLOSE
	for i in range(mini(_row_buttons.size(), GameState.CRAFT_RECIPES.size())):
		if _row_buttons[i] == owner:
			return str((GameState.CRAFT_RECIPES[i] as Dictionary).get("id", ""))
	return ""


func _focus_action(preferred: String) -> void:
	if not visible or not is_inside_tree():
		return
	var target: Button = null
	if preferred == FOCUS_CLOSE:
		target = close_btn
	elif not preferred.is_empty():
		for i in range(mini(_row_buttons.size(), GameState.CRAFT_RECIPES.size())):
			if str((GameState.CRAFT_RECIPES[i] as Dictionary).get("id", "")) == preferred:
				target = _row_buttons[i]
				break
	if target == null or target.disabled or target.focus_mode == Control.FOCUS_NONE:
		target = null
		for cand in _row_buttons:
			if cand != null and is_instance_valid(cand) and not cand.disabled and cand.focus_mode != Control.FOCUS_NONE:
				target = cand
				break
	if target == null and close_btn.focus_mode != Control.FOCUS_NONE:
		target = close_btn
	if target == null or target == get_viewport().gui_get_focus_owner():
		return
	target.grab_focus()


func _on_craft(recipe_id: String) -> void:
	if recipe_id == _last_craft_id and Time.get_ticks_msec() - _last_craft_msec < CRAFT_LOCK_MSEC:
		# Second press of the same gesture on the same recipe: one click must
		# not charge a second set of 材料.
		return
	var acted := false
	if NetworkManager.is_client():
		acted = GameState.can_craft_recipe(recipe_id)
		if acted:
			NetworkManager.send_player_action("craft_item", {"recipe_id": recipe_id})
	else:
		acted = GameState.craft_item(recipe_id)
	if acted:
		_last_craft_id = recipe_id
		_last_craft_msec = Time.get_ticks_msec()
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	# pause_menu is Esc / gamepad Start only; ui_cancel adds the gamepad B
	# button (button_index 1) every sibling overlay already accepts. The hint
	# says "按 C / B / Esc 关闭" and pad B was a dead key here — the raw KEY_B
	# below only matches a keyboard B, so controller players had to use Start.
	if event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel"):
		_close()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_B or event.keycode == KEY_C):
		# Keyboard B/C stay shortcuts (C also opens the workshop); they are not
		# the pad's B, which arrives as ui_cancel.
		_close()
		get_viewport().set_input_as_handled()
