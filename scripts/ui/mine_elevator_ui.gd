extends CanvasLayer

@onready var grid: GridContainer = $Root/Panel/Margin/VBox/Scroll/Grid
@onready var close_btn: Button = $Root/Panel/Margin/VBox/Header/CloseButton
@onready var info_label: Label = $Root/Panel/Margin/VBox/InfoLabel


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	close_btn.pressed.connect(_close)


func open_shop() -> void:
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, true)
	else:
		get_tree().paused = true
	info_label.text = "已探索到矿洞第 %d 层。升降梯可直达每 5 层的检查点。" % GameState.mine_deepest
	for child in grid.get_children():
		child.free()
	var floors: Array[int] = [1]
	var f := 5
	while f <= GameState.mine_deepest:
		floors.append(f)
		f += 5
	if not floors.has(GameState.mine_deepest):
		floors.append(GameState.mine_deepest)
	for floor_num in floors:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(120, 46)
		btn.focus_mode = Control.FOCUS_NONE
		btn.text = "第 %d 层" % floor_num
		btn.pressed.connect(_on_pick.bind(floor_num))
		grid.add_child(btn)


func _close() -> void:
	if not visible:
		return
	visible = false
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, false)
	else:
		get_tree().paused = false
	AudioManager.play_sfx("ui_cancel")
	queue_free()


func _exit_tree() -> void:
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, false)


func _on_pick(floor_num: int) -> void:
	visible = false
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, false)
	else:
		get_tree().paused = false
	GameState.enter_mine_floor(floor_num)
	GameState.toast_requested.emit("升降梯抵达矿洞第 %d 层" % floor_num)
	AudioManager.play_sfx("step_wood_stone", 0.9, 1.0)
	SceneManager.transition_to("mine", "DefaultSpawn")

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause_menu"):
		_close()
		get_viewport().set_input_as_handled()
