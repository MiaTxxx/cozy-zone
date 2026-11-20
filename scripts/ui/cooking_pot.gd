extends CanvasLayer

# Cooking rebuilds the rows in place, so the second click of a double click
# lands on the fresh button and cooks (and eats up ingredients for) a second
# dish the player never asked for. One gesture must cost exactly one recipe.
# The lock is keyed to the dish under the cursor: every row keeps its recipe for
# the whole session, so a fast click on another dish used to be swallowed (no
# ingredients consumed, no toast, nothing happened).
const COOK_LOCK_MSEC := 300
# Focus key for the header's close button; every other key is a dish id.
const FOCUS_CLOSE := "#close"

@onready var rows: VBoxContainer = $Root/Panel/Margin/VBox/Scroll/Rows
@onready var close_btn: Button = $Root/Panel/Margin/VBox/Header/CloseButton
@onready var coin_label: Label = $Root/Panel/Margin/VBox/Header/CoinLabel
@onready var status_label: Label = $Root/Panel/Margin/VBox/StatusLabel

var _last_cook_id := ""
var _last_cook_msec := -COOK_LOCK_MSEC
# Every row was FOCUS_NONE and nothing grabbed focus on open, so a keyboard or
# gamepad player could open the pot and cook nothing at all.
var _cook_buttons: Dictionary = {}   # recipe_id -> Button
# Only we may undo the pause we set: closing a stacked pot must never resume
# the world behind another overlay.
var _paused_world := false
# What open_*() actually took: a server drop flips the client to single player
# while the panel is open, and a close that asks the mode now then leaks the
# modal key, blocking every overlay for the rest of the session.
var _modal_open := false
var _tree: SceneTree = null


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tree = get_tree()
	close_btn.pressed.connect(_close)
	GameState.state_changed.connect(_refresh_if_open)
	# Offline cooking spends ingredients locally and raises state_changed, but
	# online the dedicated server answers with an inventory delta, and the client
	# applier only raises inventory_changed. Without this the pot kept the
	# pre-cook "持有 x0" and left the "烹饪" button clickable with an empty bag,
	# so every further click bounced off the server with 食材不足.
	GameState.inventory_changed.connect(func(_item_id: String, _count: int) -> void: _refresh_if_open())


func open_shop() -> void:
	if visible:
		return
	if get_tree().paused or GameState.has_open_modal():
		# Another overlay (shop, board, fishing, chat) already owns the screen.
		# Stacking here used to leave the world paused behind the second pot
		# once the first one closed. Callers instantiate us per trigger, so a
		# refused pot frees itself instead of lingering invisible.
		queue_free()
		return
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, true)
		_modal_open = true
	else:
		_paused_world = true
		get_tree().paused = true
	_last_cook_id = ""
	_last_cook_msec = Time.get_ticks_msec() - COOK_LOCK_MSEC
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
		# clock frozen behind a pot that no longer exists.
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false

func _refresh_if_open() -> void:
	if visible:
		_refresh()


func _refresh() -> void:
	if rows == null:
		return
	var focused_action := _focused_action()
	coin_label.text = "金币 %d" % GameState.coins
	for child in rows.get_children():
		# The cook button is still emitting "pressed" when GameState's signals
		# land back here; free() would be refused mid-signal and leak rows.
		rows.remove_child(child)
		child.queue_free()
	_cook_buttons.clear()
	for raw in GameState.COOK_RECIPES:
		var recipe: Dictionary = raw
		var recipe_id := str(recipe.get("id", ""))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.custom_minimum_size = Vector2(0, 56)
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.add_theme_color_override("font_color", Color(0.3, 0.22, 0.14, 1))
		lbl.text = "%s\n%s   ·   食用恢复 %d 体力   持有 x%d" % [
			str(recipe.get("name", recipe_id)),
			GameState.get_cook_cost_text(recipe_id),
			int(recipe.get("energy", 0)),
			GameState.get_item_count(recipe_id),
		]
		row.add_child(lbl)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(96, 40)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		btn.text = "烹饪"
		btn.disabled = not GameState.can_cook_recipe(recipe_id)
		btn.focus_mode = Control.FOCUS_NONE if btn.disabled else Control.FOCUS_ALL
		btn.pressed.connect(_on_cook.bind(recipe_id))
		_cook_buttons[recipe_id] = btn
		row.add_child(btn)
		rows.add_child(UiThemeHelper.wrap_row_card(row))
	status_label.text = "料理可在背包中选中食用，恢复体力后继续干活。按 B / Esc 关闭。"
	if not focused_action.is_empty():
		_focus_action(focused_action)


# Which actionable control owns focus right now, so the rebuild that a cook
# (or a synced inventory delta) triggers can hand focus to its replacement
# instead of dropping a keyboard/gamepad player on a freed button.
func _focused_action() -> String:
	if not visible or not is_inside_tree():
		return ""
	var owner := get_viewport().gui_get_focus_owner()
	if owner == null or not is_ancestor_of(owner):
		return ""
	if owner == close_btn:
		return FOCUS_CLOSE
	for raw_id in _cook_buttons.keys():
		if _cook_buttons[raw_id] == owner:
			return str(raw_id)
	return ""


func _focus_action(preferred: String) -> void:
	if not visible or not is_inside_tree():
		return
	var target: Button = null
	if preferred == FOCUS_CLOSE:
		target = close_btn
	elif not preferred.is_empty():
		target = _cook_buttons.get(preferred, null) as Button
	if target == null or target.disabled or target.focus_mode == Control.FOCUS_NONE:
		target = null
		for raw in GameState.COOK_RECIPES:
			var recipe: Dictionary = raw
			var cand: Button = _cook_buttons.get(str(recipe.get("id", "")), null) as Button
			if cand != null and not cand.disabled and cand.focus_mode != Control.FOCUS_NONE:
				target = cand
				break
	if target == null and close_btn.focus_mode != Control.FOCUS_NONE:
		target = close_btn
	if target == null or target == get_viewport().gui_get_focus_owner():
		return
	target.grab_focus()


func _on_cook(recipe_id: String) -> void:
	if recipe_id == _last_cook_id and Time.get_ticks_msec() - _last_cook_msec < COOK_LOCK_MSEC:
		# Second click of the same gesture on the same dish: the row was rebuilt
		# under the cursor and must not eat a second set of ingredients.
		return
	var acted := false
	if NetworkManager.is_client():
		acted = GameState.can_cook_recipe(recipe_id)
		if acted:
			NetworkManager.send_player_action("cook_recipe", {"recipe_id": recipe_id})
	else:
		acted = GameState.cook_recipe(recipe_id)
	if acted:
		_last_cook_id = recipe_id
		_last_cook_msec = Time.get_ticks_msec()
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	# pause_menu is Esc / gamepad Start only; ui_cancel adds the gamepad B
	# button (button_index 1) that every sibling overlay — pause menu, quest
	# board, backpack, fishing — already accepts. The hint says "按 B / Esc 关闭"
	# and a controller B was a dead key here: the raw KEY_B check below only
	# matches a keyboard B, so pad players had to reach for Start.
	if event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel"):
		_close()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_B:
		# Physical B stays a shortcut; it is not the pad's B (that is ui_cancel).
		_close()
		get_viewport().set_input_as_handled()
