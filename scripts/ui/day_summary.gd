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
# Which freeze we took: the tree pause (single player) or a modal key (online).
# Deciding by NetworkManager.is_multiplayer() at close time lost the key when the
# connection dropped while the report was open: the key stayed set, and every
# overlay after it refused to open for the rest of the visit.
var _modal_open := false
var _tree: SceneTree = null

# The panel is a fixed 420 px tall, so the item list gets ~166 px (≈18 px a line)
# and the forecast line already takes one. A one-key "ship everything" can put
# 30+ kinds in the bin; rows past this budget were simply clipped, and the only
# way to see them was a mouse wheel over the RichTextLabel — unreachable with a
# gamepad. Fold the tail into one summed row instead of hiding it.
const MAX_ITEM_ROWS := 7


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tree = get_tree()
	continue_btn.pressed.connect(_close)


func show_report(report: Dictionary, date_text: String, weekday: String) -> void:
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, true)
		_modal_open = true
	elif not get_tree().paused:
		_paused_world = true
		get_tree().paused = true
	title_label.text = "新的一天"
	date_label.text = "%s · %s" % [date_text, weekday]
	var items: Array = report.get("items", [])
	var rows: Array[Dictionary] = []
	for raw_line in items:
		if typeof(raw_line) == TYPE_DICTIONARY:
			rows.append(raw_line as Dictionary)
	var shown := rows.size()
	var folded := 0
	if rows.size() > MAX_ITEM_ROWS:
		# Leave one line for the folded summary so the list never needs scrolling.
		shown = MAX_ITEM_ROWS - 1
		folded = rows.size() - shown
	var lines: Array[String] = []
	for i in range(shown):
		var line: Dictionary = rows[i]
		lines.append("· %s ×%d   %d 金币" % [
			str(line.get("name", "物产")),
			int(line.get("count", 0)),
			int(line.get("total", 0)),
		])
	if folded > 0:
		var rest_count := 0
		var rest_gold := 0
		for i in range(shown, rows.size()):
			rest_count += int(rows[i].get("count", 0))
			rest_gold += int(rows[i].get("total", 0))
		lines.append("……以及其他 %d 种物产 ×%d   %d 金币" % [folded, rest_count, rest_gold])
	if lines.is_empty():
		lines.append("今天没有放入出货箱的物产。")
	var forecast := "今日：%s　明日：%s　%s" % [GameState.get_weather_name(), GameState.get_tomorrow_weather_name(), GameState.get_luck_badge()]
	var tomorrow_hint := preload("res://scripts/utils/story_event_catalog.gd").get_tomorrow_preview(GameState)
	items_label.text = "[color=#6b4a2b]%s\n%s[/color]\n[color=#3f2a1c]%s[/color]" % [forecast, tomorrow_hint, "\n".join(lines)]
	var total := int(report.get("total", 0))
	total_label.text = "出货 %d 件 · 收入 %d 金币" % [int(report.get("count", 0)), total]
	var cur_energy := int(round(GameState.energy))
	var cap_energy := int(round(GameState.max_energy))
	# Do not claim a full restore the numbers do not show: a networked day start
	# can hand back less than the local maximum.
	if cur_energy >= cap_energy:
		energy_label.text = "体力已完全恢复 · %d / %d    进度已自动保存" % [cur_energy, cap_energy]
	else:
		energy_label.text = "体力 %d / %d    进度已自动保存" % [cur_energy, cap_energy]
	var lost := maxi(0, int(report.get("gold_lost", 0)))
	if bool(report.get("pass_out", false)):
		pass_out_label.visible = true
		pass_out_label.text = ("你在深夜累倒了…… 损失 %d 金币" % lost) if lost > 0 else "你在深夜累倒了…… 金币没有损失"
	else:
		pass_out_label.visible = false
	continue_btn.grab_focus()


func _process(_delta: float) -> void:
	# This report may be shown while another overlay (a shop, the pause menu,
	# the fishing minigame) already owns the only single-player pause, so it did
	# not claim one. If that owner closes while the report is still on screen,
	# the tree resumes underneath it and the player can walk behind the panel.
	# Re-take the pause and own it from then on.
	if not visible or _modal_open or NetworkManager.is_multiplayer():
		return
	if not _tree.paused:
		_paused_world = true
		_tree.paused = true

func _close() -> void:
	if not visible:
		return
	visible = false
	if _modal_open:
		_modal_open = false
		GameState.set_modal_open(name, false)
	elif _paused_world:
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false
	AudioManager.play_sfx("ui_click")
	closed.emit()
	queue_free()


func _exit_tree() -> void:
	if _modal_open:
		_modal_open = false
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
	# ui_accept (A / Enter) pages past the report; ui_cancel adds the gamepad B
	# button, which otherwise read as a dead key on the one modal that blocks the
	# whole new day.
	if event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept"):
		_close()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ENTER:
		_close()
		get_viewport().set_input_as_handled()
