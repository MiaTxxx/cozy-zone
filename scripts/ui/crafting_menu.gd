extends CanvasLayer

# Every craft rebuilds the rows in place, so the second click of a double click
# lands on the fresh button and pays for a second item the player never asked
# for. One gesture must cost exactly one recipe.
# The lock is keyed to the recipe under the cursor: every row keeps its recipe
# for the whole session, so a fast click on another recipe used to be swallowed
# (no materials spent, no toast, nothing happened).
const CRAFT_LOCK_MSEC := 300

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


func _refresh() -> void:
	if rows == null:
		return
	coin_label.text = "金币 %d" % GameState.coins
	for child in rows.get_children():
		# The craft button is still emitting "pressed" when GameState's signals
		# land back here; free() would be refused mid-signal and leak rows.
		rows.remove_child(child)
		child.queue_free()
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
		lbl.text = "%s\n%s   ·   %s   已造 x%d" % [
			str(recipe.get("name", recipe_id)),
			str(recipe.get("desc", "")),
			_cost_text(recipe),
			GameState.get_item_count(recipe_id),
		]
		row.add_child(lbl)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(104, 40)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		btn.focus_mode = Control.FOCUS_NONE
		btn.text = "制作"
		btn.disabled = not GameState.can_craft_recipe(recipe_id)
		btn.pressed.connect(_on_craft.bind(recipe_id))
		row.add_child(btn)
		rows.add_child(UiThemeHelper.wrap_row_card(row))
	status_label.text = "制作出的设备与礼盒会进入背包；设备选中后点“放置设备”摆到庭院里。"


func _on_craft(recipe_id: String) -> void:
	if recipe_id == _last_craft_id and Time.get_ticks_msec() - _last_craft_msec < CRAFT_LOCK_MSEC:
		# Second click of the same gesture on the same recipe: the row was
		# rebuilt under the cursor and must not charge a second set of材料.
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
	if event.is_action_pressed("pause_menu") or (event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_B or event.keycode == KEY_C)):
		_close()
		get_viewport().set_input_as_handled()
