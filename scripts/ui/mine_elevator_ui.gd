extends CanvasLayer

# GameState.enter_mine_floor() clamps at 999. Listing (or offering) floors past
# it put dead buttons in the grid: a save with mine_deepest = 5000 built 1001
# buttons and "第 5000 层" actually landed on 999.
const MAX_MINE_FLOOR := 999
# Focus key for the header's close button; every other key is a floor number.
const FOCUS_CLOSE := "#close"

@onready var grid: GridContainer = $Root/Panel/Margin/VBox/Scroll/Grid
@onready var close_btn: Button = $Root/Panel/Margin/VBox/Header/CloseButton
@onready var info_label: Label = $Root/Panel/Margin/VBox/InfoLabel

var _tree: SceneTree = null
var _picked: bool = false
# The floor buttons were authored FOCUS_NONE and nothing grabbed focus on open,
# so a keyboard/gamepad player could open the elevator and travel nowhere.
var _floor_buttons: Dictionary = {}   # floor number -> Button
# Only restore the pause we set ourselves; never release a pause owned elsewhere.
var _paused_tree: bool = false
# Same for the modal key: a server drop flips the client to single player while
# the panel is open, and asking "am I in MP now?" on close then leaks the key,
# which blocks the backpack, quest journal and every interaction for good.
var _modal_open: bool = false


func _ready() -> void:
	_tree = get_tree()
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	close_btn.pressed.connect(_close)


func open_shop() -> void:
	if visible:
		return
	if get_tree().paused or GameState.has_open_modal():
		# Another overlay already owns the screen: stacking here used to leave the
		# world unpaused behind the first one when this panel closed.
		queue_free()
		return
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, true)
		_modal_open = true
	else:
		_paused_tree = true
		get_tree().paused = true
	info_label.text = "已探索到矿洞第 %d 层。升降梯可直达每 5 层的检查点。" % GameState.mine_deepest
	for child in grid.get_children():
		child.free()
	var deepest := mini(GameState.mine_deepest, MAX_MINE_FLOOR)
	var floors: Array[int] = [1]
	var f := 5
	while f <= deepest:
		floors.append(f)
		f += 5
	if not floors.has(deepest):
		floors.append(deepest)
	_floor_buttons.clear()
	for floor_num in floors:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(120, 46)
		btn.focus_mode = Control.FOCUS_ALL
		btn.text = "第 %d 层" % floor_num
		btn.pressed.connect(_on_pick.bind(floor_num))
		_floor_buttons[floor_num] = btn
		grid.add_child(btn)
	_focus_action("")


# Which actionable control owns focus right now: the close button or a floor.
func _focused_action() -> String:
	if not visible or not is_inside_tree():
		return ""
	var owner := get_viewport().gui_get_focus_owner()
	if owner == null or not is_ancestor_of(owner):
		return ""
	if owner == close_btn:
		return FOCUS_CLOSE
	for raw_floor in _floor_buttons.keys():
		if _floor_buttons[raw_floor] == owner:
			return str(raw_floor)
	return ""


func _focus_action(preferred: String) -> void:
	if not visible or not is_inside_tree():
		return
	var target: Button = null
	if preferred == FOCUS_CLOSE:
		target = close_btn
	elif not preferred.is_empty():
		target = _floor_buttons.get(int(preferred), null) as Button
	if target == null or target.disabled or target.focus_mode == Control.FOCUS_NONE:
		target = null
		for raw_floor in _floor_buttons.keys():
			var cand: Button = _floor_buttons[raw_floor] as Button
			if cand != null and not cand.disabled and cand.focus_mode != Control.FOCUS_NONE:
				target = cand
				break
	if target == null and close_btn.focus_mode != Control.FOCUS_NONE:
		target = close_btn
	if target == null or target == get_viewport().gui_get_focus_owner():
		return
	target.grab_focus()


func _release_modal() -> void:
	if _modal_open:
		_modal_open = false
		GameState.set_modal_open(name, false)
	elif _paused_tree:
		_paused_tree = false
		if _tree != null:
			_tree.paused = false


func _close() -> void:
	if not visible:
		return
	visible = false
	_release_modal()
	AudioManager.play_sfx("ui_cancel")
	queue_free()


func _exit_tree() -> void:
	# Frees the modal/pause if this overlay is torn down by a scene change while
	# still open (single player would otherwise stay frozen with no UI left).
	_release_modal()


func _on_pick(floor_num: int) -> void:
	# A second pick (or a pick while a fade/cutscene already owns the scene change)
	# used to move GameState.mine_floor without loading that floor, so the elevator
	# re-locked/shuffled progress the player never reached.
	if _picked or not visible or SceneManager.is_transitioning:
		return
	# The grid is built from mine_deepest, so this only rejects a stale/duplicated
	# button: the elevator must never unlock (or clamp onto) a floor the world has
	# not reached, or one past GameState.enter_mine_floor()'s 999 floor ceiling.
	if floor_num < 1 or floor_num > mini(GameState.mine_deepest, MAX_MINE_FLOOR):
		return
	_picked = true
	visible = false
	_release_modal()
	GameState.enter_mine_floor(floor_num)
	GameState.toast_requested.emit("升降梯抵达矿洞第 %d 层" % GameState.mine_floor)
	AudioManager.play_sfx("step_wood_stone", 0.9, 1.0)
	SceneManager.transition_to("mine", "DefaultSpawn")
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	# pause_menu is Esc / Start only: without ui_cancel the gamepad B button did
	# nothing on the one panel a controller player opens from inside the mine.
	if event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel"):
		_close()
		get_viewport().set_input_as_handled()
