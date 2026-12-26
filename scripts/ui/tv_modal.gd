extends CanvasLayer

var _paused_world: bool = false
var _modal_open: bool = false
var _tree: SceneTree = null
var _screen_label: Label = null
var _channel_title: Label = null


func _ready() -> void:
	layer = 60
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tree = get_tree()
	_build_ui()


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var dim := ColorRect.new()
	dim.color = Color(0.06, 0.04, 0.03, 0.60)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)

	var frame := PanelContainer.new()
	frame.set_anchors_preset(Control.PRESET_CENTER)
	frame.offset_left = -280.0
	frame.offset_right = 280.0
	frame.offset_top = -195.0
	frame.offset_bottom = 195.0
	var fst := StyleBoxFlat.new()
	fst.bg_color = Color(0.48, 0.29, 0.15, 1.0)
	fst.border_color = Color(0.26, 0.15, 0.07, 1.0)
	fst.set_border_width_all(4)
	fst.set_corner_radius_all(14)
	frame.add_theme_stylebox_override("panel", fst)
	root.add_child(frame)

	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)
	frame.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)

	var title := Label.new()
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.text = "小屋复古电视机"
	title.add_theme_font_size_override("font_size", 19)
	title.add_theme_color_override("font_color", Color(1.0, 0.93, 0.78, 1.0))
	header.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "关闭"
	close_btn.custom_minimum_size = Vector2(74, 32)
	close_btn.pressed.connect(_close)
	header.add_child(close_btn)

	# CRT glowing screen
	var screen := PanelContainer.new()
	screen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var sst := StyleBoxFlat.new()
	sst.bg_color = Color(0.11, 0.26, 0.29, 1.0)
	sst.border_color = Color(0.18, 0.14, 0.12, 1.0)
	sst.set_border_width_all(5)
	sst.set_corner_radius_all(10)
	for side in ["left", "right", "top", "bottom"]:
		sst.set("content_margin_" + side, 16)
	screen.add_theme_stylebox_override("panel", sst)
	vbox.add_child(screen)

	var screen_vbox := VBoxContainer.new()
	screen_vbox.add_theme_constant_override("separation", 8)
	screen.add_child(screen_vbox)

	_channel_title = Label.new()
	_channel_title.add_theme_font_size_override("font_size", 16)
	_channel_title.add_theme_color_override("font_color", Color(0.98, 0.88, 0.48, 1.0))
	_channel_title.text = "欢迎收看山谷生活频道"
	screen_vbox.add_child(_channel_title)

	_screen_label = Label.new()
	_screen_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_screen_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_screen_label.add_theme_font_size_override("font_size", 15)
	_screen_label.add_theme_color_override("font_color", Color(0.88, 0.99, 0.96, 1.0))
	_screen_label.text = "请点击下方按钮切换频道：\n· 天气预报：提前了解明日晴雨\n· 星灵占卜：查看今日幸运指数\n· 酱料女皇：学习新料理食谱！"
	screen_vbox.add_child(_screen_label)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	vbox.add_child(btn_row)

	var weather_btn := Button.new()
	weather_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	weather_btn.custom_minimum_size = Vector2(0, 40)
	weather_btn.text = "天气预报"
	weather_btn.pressed.connect(_on_weather)
	btn_row.add_child(weather_btn)

	var fortune_btn := Button.new()
	fortune_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fortune_btn.custom_minimum_size = Vector2(0, 40)
	fortune_btn.text = "星灵占卜"
	fortune_btn.pressed.connect(_on_fortune)
	btn_row.add_child(fortune_btn)

	var sauce_btn := Button.new()
	sauce_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sauce_btn.custom_minimum_size = Vector2(0, 40)
	sauce_btn.text = "酱料女皇"
	sauce_btn.pressed.connect(_on_sauce)
	btn_row.add_child(sauce_btn)


func open_tv() -> void:
	if visible:
		return
	if get_tree().paused or GameState.has_open_modal():
		queue_free()
		return
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, true)
		_modal_open = true
	else:
		_paused_world = true
		get_tree().paused = true
	AudioManager.play_sfx("ui_click", 1.02, 1.08)


func _on_weather() -> void:
	AudioManager.play_sfx("ui_click", 1.0, 1.08, -3.0)
	_channel_title.text = "频道 1 · 天气预报"
	_screen_label.text = GameState.get_tv_weather_text()


func _on_fortune() -> void:
	AudioManager.play_sfx("ui_click", 0.96, 1.04, -3.0)
	_channel_title.text = "频道 2 · 星灵占卜"
	_screen_label.text = GameState.get_tv_fortune_text()


func _on_sauce() -> void:
	var res := GameState.get_tv_sauce_broadcast()
	_channel_title.text = "频道 3 · 酱料女皇烹饪秀"
	_screen_label.text = str(res.get("text", ""))
	if bool(res.get("unlocked", false)):
		AudioManager.play_sfx("affection_up", 1.0, 1.08)
		var rid := str(res.get("recipe_id", ""))
		GameState.toast_requested.emit("学会新料理食谱：%s！" % str(GameState.ITEM_NAMES.get(rid, rid)))
	else:
		AudioManager.play_sfx("ui_click", 1.0, 1.06, -3.0)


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
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	var key_b: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_B
	if event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel") or key_b:
		_close()
		get_viewport().set_input_as_handled()
