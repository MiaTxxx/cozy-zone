extends CanvasLayer

signal closed

@onready var title_label: Label = $Root/Panel/Margin/VBox/TitleLabel
@onready var date_label: Label = $Root/Panel/Margin/VBox/DateLabel
@onready var items_label: RichTextLabel = $Root/Panel/Margin/VBox/ItemsLabel
@onready var total_label: Label = $Root/Panel/Margin/VBox/TotalLabel
@onready var energy_label: Label = $Root/Panel/Margin/VBox/EnergyLabel
@onready var pass_out_label: Label = $Root/Panel/Margin/VBox/PassOutLabel
@onready var continue_btn: Button = $Root/Panel/Margin/VBox/ContinueButton

# Only we may undo the pause we set: the morning report can be spawned while
# another overlay already holds the pause (2AM pass-out while casting, a stacked
# modal), and closing it there used to resume the world underneath.
var _paused_world := false
var _tree: SceneTree = null


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tree = get_tree()
	continue_btn.pressed.connect(_close)


func show_report(report: Dictionary, date_text: String, weekday: String) -> void:
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, true)
	elif not get_tree().paused:
		_paused_world = true
		get_tree().paused = true
	title_label.text = "新的一天"
	date_label.text = "%s · %s" % [date_text, weekday]
	var items: Array = report.get("items", [])
	var lines: Array[String] = []
	for raw_line in items:
		if typeof(raw_line) != TYPE_DICTIONARY:
			continue
		var line: Dictionary = raw_line
		lines.append("· %s ×%d   %d 金币" % [
			str(line.get("name", "物产")),
			int(line.get("count", 0)),
			int(line.get("total", 0)),
		])
	if lines.is_empty():
		lines.append("今天没有放入出货箱的物产。")
	var forecast := "今日：%s　明日：%s　%s" % [GameState.get_weather_name(), GameState.get_tomorrow_weather_name(), GameState.get_luck_badge()]
	items_label.text = "[color=#6b4a2b]%s[/color]\n[color=#3f2a1c]%s[/color]" % [forecast, "\n".join(lines)]
	var total := int(report.get("total", 0))
	total_label.text = "出货 %d 件 · 收入 %d 金币" % [int(report.get("count", 0)), total]
	energy_label.text = "体力已完全恢复 · %d / %d    进度已自动保存" % [int(GameState.energy), int(GameState.max_energy)]
	var lost := int(report.get("gold_lost", 0))
	if bool(report.get("pass_out", false)):
		pass_out_label.visible = true
		pass_out_label.text = "你在深夜累倒了…… 损失 %d 金币" % lost
	else:
		pass_out_label.visible = false
	continue_btn.grab_focus()


func _close() -> void:
	if not visible:
		return
	visible = false
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, false)
	elif _paused_world:
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false
	AudioManager.play_sfx("ui_click")
	closed.emit()
	queue_free()


func _exit_tree() -> void:
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, false)
	if _paused_world:
		# Freed without _close (scene swap, world teardown): never leave the
		# clock frozen behind a report that no longer exists.
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_accept"):
		_close()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ENTER:
		_close()
		get_viewport().set_input_as_handled()
