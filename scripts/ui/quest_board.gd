extends CanvasLayer

@onready var title_label: Label = $Root/Panel/Margin/VBox/Header/TitleLabel
@onready var coin_label: Label = $Root/Panel/Margin/VBox/Header/CoinLabel
@onready var available_rows: VBoxContainer = $Root/Panel/Margin/VBox/AvailableTitle/AvailableRows
@onready var active_rows: VBoxContainer = $Root/Panel/Margin/VBox/ActiveScroll/ActiveRows
@onready var hint_label: Label = $Root/Panel/Margin/VBox/HintLabel
@onready var close_btn: Button = $Root/Panel/Margin/VBox/Header/CloseButton

const SCRIPTS := {}


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	close_btn.pressed.connect(_close)
	GameState.state_changed.connect(func() -> void:
		if visible:
			_refresh()
	)


func open_shop() -> void:
	open_board("board")


func open_board(mode: String = "board") -> void:
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, true)
	else:
		get_tree().paused = true
	title_label.text = "风车集市 · 委托板" if mode == "board" else "任务日志 · 委托与进度"
	_refresh()
	AudioManager.play_sfx("dialogue_open", 1.0, 1.06, -3.0)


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

func _clear(node: Node) -> void:
	for child in node.get_children():
		# The button that opened this refresh is still emitting "pressed" inside
		# this subtree: free() is refused/mid-signal there ("Object is locked"),
		# leaving duplicated rows. Detach now, delete at frame end.
		node.remove_child(child)
		child.queue_free()


func _quest_line(q: Dictionary) -> String:
	var status := str(q.get("status", "active"))
	var prefix := "进行中"
	if status == "completed":
		prefix = "已完成"
	return "%s%s\n%s   进度 %d/%d   奖励 %s" % [
		"✓ " if status == "completed" else "",
		str(q.get("title", "委托")),
		str(q.get("desc", "")),
		int(q.get("progress", 0)),
		int(q.get("target", 1)),
		GameState.get_quest_reward_text(q),
	]


func _refresh() -> void:
	if available_rows == null:
		return
	coin_label.text = "金币 %d" % GameState.coins
	_clear(available_rows)
	_clear(active_rows)
	var avail: Array = GameState.available_quests
	if avail.is_empty():
		var none_lbl := Label.new()
		none_lbl.text = "今日的委托已经全部接下或完成，明天再来看看吧。"
		none_lbl.add_theme_font_size_override("font_size", 14)
		none_lbl.add_theme_color_override("font_color", Color(0.42, 0.32, 0.24, 1))
		available_rows.add_child(none_lbl)
	for raw in avail:
		var q: Dictionary = raw
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.custom_minimum_size = Vector2(0, 58)
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.add_theme_color_override("font_color", Color(0.3, 0.22, 0.14, 1))
		lbl.text = _quest_line(q)
		row.add_child(lbl)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(96, 40)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		btn.focus_mode = Control.FOCUS_NONE
		btn.text = "接受"
		btn.pressed.connect(_on_accept.bind(str(q.get("id", ""))))
		row.add_child(btn)
		available_rows.add_child(UiThemeHelper.wrap_row_card(row))
	if GameState.active_quests.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "还没有接受任何委托。"
		empty_lbl.add_theme_font_size_override("font_size", 14)
		empty_lbl.add_theme_color_override("font_color", Color(0.42, 0.32, 0.24, 1))
		active_rows.add_child(empty_lbl)
	for raw in GameState.active_quests:
		var q: Dictionary = raw
		var lbl := Label.new()
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", Color(0.26, 0.4, 0.2, 1) if str(q.get("status", "")) == "completed" else Color(0.34, 0.24, 0.16, 1))
		lbl.text = _quest_line(q)
		active_rows.add_child(UiThemeHelper.wrap_row_card(lbl))
	hint_label.text = "完成委托会立即发放金币与物品奖励。按 J 随时查看任务日志，按 B / Esc 关闭。"


func _on_accept(quest_id: String) -> void:
	if GameState.accept_quest(quest_id):
		_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause_menu"):
		_close()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_B or event.keycode == KEY_J):
		_close()
		get_viewport().set_input_as_handled()
