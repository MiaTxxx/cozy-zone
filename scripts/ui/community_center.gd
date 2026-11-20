extends CanvasLayer

@onready var rows: VBoxContainer = $Root/Panel/Margin/VBox/Scroll/Rows
@onready var coin_label: Label = $Root/Panel/Margin/VBox/Header/CoinLabel
@onready var summary_label: Label = $Root/Panel/Margin/VBox/Header/SummaryLabel
@onready var close_btn: Button = $Root/Panel/Margin/VBox/Header/CloseButton
@onready var hint_label: Label = $Root/Panel/Margin/VBox/HintLabel


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	close_btn.pressed.connect(_close)
	GameState.state_changed.connect(func() -> void:
		if visible:
			_refresh()
	)


func open_shop() -> void:
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, true)
	else:
		get_tree().paused = true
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

func _refresh() -> void:
	if rows == null:
		return
	coin_label.text = "金币 %d" % GameState.coins
	summary_label.text = GameState.get_bundle_summary()
	for child in rows.get_children():
		# A submit button in these rows is still emitting "pressed" while
		# GameState replays its signals into this refresh.
		rows.remove_child(child)
		child.queue_free()
	for raw in GameState.BUNDLE_DEFS:
		var def: Dictionary = raw
		var bundle_id := str(def.get("id", ""))
		var completed := GameState.is_bundle_completed(bundle_id)
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 3)
		box.custom_minimum_size = Vector2(0, 82)
		var title := Label.new()
		title.add_theme_font_size_override("font_size", 17)
		title.add_theme_color_override("font_color", Color(0.26, 0.4, 0.2, 1) if completed else Color(0.34, 0.2, 0.12, 1))
		title.text = "%s · %s%s" % [
			str(def.get("name", "收集包")),
			str(def.get("room", "")),
			"   ✓ 已完成" if completed else "",
		]
		box.add_child(title)
		var req_parts: Array[String] = []
		for raw_req in GameState.get_bundle_requirements(bundle_id):
			var req: Dictionary = raw_req
			req_parts.append("%s %s %d/%d" % [
				"✓" if bool(req["ok"]) else "□",
				str(req["name"]), int(req["have"]), int(req["need"]),
			])
		var req_lbl := Label.new()
		req_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		req_lbl.add_theme_font_size_override("font_size", 13)
		req_lbl.add_theme_color_override("font_color", Color(0.36, 0.3, 0.22, 1))
		req_lbl.text = "   ".join(req_parts)
		box.add_child(req_lbl)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var reward := Label.new()
		reward.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		reward.add_theme_font_size_override("font_size", 13)
		reward.add_theme_color_override("font_color", Color(0.56, 0.34, 0.1, 1))
		reward.text = "奖励：%d 金币 + %s×%d" % [
			int(def.get("coins", 0)),
			str(GameState.ITEM_NAMES.get(str(def.get("item", "")), def.get("item", ""))),
			int(def.get("amount", 0)),
		]
		row.add_child(reward)
		var submit := Button.new()
		submit.custom_minimum_size = Vector2(108, 32)
		submit.focus_mode = Control.FOCUS_NONE
		submit.text = "已完成" if completed else "提交收集包"
		submit.disabled = completed or not GameState.is_bundle_ready(bundle_id)
		submit.pressed.connect(_on_submit.bind(bundle_id))
		row.add_child(submit)
		box.add_child(row)
		rows.add_child(UiThemeHelper.wrap_row_card(box))


func _on_submit(bundle_id: String) -> void:
	if NetworkManager.is_client():
		NetworkManager.send_submit_bundle(bundle_id)
	else:
		GameState.submit_bundle(bundle_id)
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause_menu") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_B):
		_close()
		get_viewport().set_input_as_handled()
