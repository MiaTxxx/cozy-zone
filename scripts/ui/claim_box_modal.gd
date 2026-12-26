extends CanvasLayer

var _paused_world: bool = false
var _modal_open: bool = false
var _tree: SceneTree = null

var _body: VBoxContainer = null
var _summary_lbl: Label = null
var _claim_all_btn: Button = null


func _ready() -> void:
	layer = 62
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tree = get_tree()
	_build_ui()
	if NetworkManager.has_signal("claim_box_synced"):
		NetworkManager.claim_box_synced.connect(_on_synced)


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("pause_menu") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE)):
		_close()
		get_viewport().set_input_as_handled()


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var dim := ColorRect.new()
	dim.color = Color(0.08, 0.05, 0.03, 0.56)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -390.0
	panel.offset_right = 390.0
	panel.offset_top = -265.0
	panel.offset_bottom = 265.0
	var pst := StyleBoxFlat.new()
	pst.bg_color = Color(0.98, 0.94, 0.85, 1.0)
	pst.border_color = Color(0.46, 0.28, 0.14, 1.0)
	pst.set_border_width_all(3)
	pst.set_corner_radius_all(12)
	panel.add_theme_stylebox_override("panel", pst)
	root.add_child(panel)

	var margin := MarginContainer.new()
	for s in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + s, 18)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	vbox.add_child(header)

	var title := Label.new()
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", Color(0.24, 0.13, 0.06, 1.0))
	title.text = "个人待领箱 · 货款与结算"
	header.add_child(title)

	_claim_all_btn = Button.new()
	_claim_all_btn.text = "一键全部领取"
	_claim_all_btn.custom_minimum_size = Vector2(126, 34)
	_claim_all_btn.pressed.connect(func() -> void:
		NetworkManager.send_claim_box_take("__all__")
	)
	header.add_child(_claim_all_btn)

	var close_btn := Button.new()
	close_btn.text = "关闭"
	close_btn.custom_minimum_size = Vector2(78, 34)
	close_btn.pressed.connect(_close)
	header.add_child(close_btn)

	_summary_lbl = Label.new()
	_summary_lbl.add_theme_font_size_override("font_size", 13)
	_summary_lbl.add_theme_color_override("font_color", Color(0.42, 0.28, 0.16, 1.0))
	vbox.add_child(_summary_lbl)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 8)
	scroll.add_child(_body)


func open_modal() -> void:
	open_claim_box()


func close() -> void:
	_close()


func open_claim_box() -> void:
	if visible:
		return
	if GameState.has_open_modal():
		queue_free()
		return
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open("ClaimBoxModal", true)
		_modal_open = true
	else:
		_paused_world = true
		get_tree().paused = true
	_refresh()
	AudioManager.play_sfx("dialogue_open", 1.0, 1.05, -3.0)


func _close() -> void:
	if not visible:
		return
	visible = false
	if _modal_open:
		_modal_open = false
		GameState.set_modal_open("ClaimBoxModal", false)
	if _paused_world:
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false
	AudioManager.play_sfx("ui_cancel")
	queue_free()


func _exit_tree() -> void:
	if _modal_open:
		_modal_open = false
		GameState.set_modal_open("ClaimBoxModal", false)
	if _paused_world:
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false


func _on_synced(_entries: Array) -> void:
	if visible:
		_refresh()


func _refresh() -> void:
	var entries: Array = GameState.local_claim_box
	_summary_lbl.text = "共 %d 条待领取结算记录（包含离线寄售货款、撤单余货、代收/分成收成与共享仓库清算）" % entries.size()
	_claim_all_btn.disabled = entries.is_empty()
	for ch in _body.get_children():
		_body.remove_child(ch)
		ch.queue_free()
	if entries.is_empty():
		var empty := Label.new()
		empty.text = "待领箱空空如也～所有离线收益和交易货款都会安全暂存在这里。"
		empty.add_theme_color_override("font_color", Color(0.45, 0.30, 0.18, 1.0))
		_body.add_child(empty)
		return
	for raw in entries:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var e: Dictionary = raw
		var eid := str(e.get("id", ""))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var t := Label.new()
		t.text = str(e.get("title", "待领包裹"))
		t.add_theme_font_size_override("font_size", 14)
		t.add_theme_color_override("font_color", Color(0.24, 0.14, 0.06, 1.0))
		col.add_child(t)
		var parts: Array[String] = []
		var c_amt := int(e.get("coins", 0))
		if c_amt > 0:
			parts.append("金币 +%d" % c_amt)
		var its: Dictionary = e.get("items", {})
		for k in its.keys():
			parts.append("%s ×%d" % [str(GameState.ITEM_NAMES.get(str(k), str(k))), int(its[k])])
		var d := Label.new()
		d.text = " · ".join(parts)
		d.add_theme_font_size_override("font_size", 12)
		d.add_theme_color_override("font_color", Color(0.18, 0.44, 0.22, 1.0))
		col.add_child(d)
		row.add_child(col)
		var btn := Button.new()
		btn.text = "领取"
		btn.custom_minimum_size = Vector2(78, 34)
		btn.pressed.connect(func() -> void:
			NetworkManager.send_claim_box_take(eid)
		)
		row.add_child(btn)
		_body.add_child(UiThemeHelper.wrap_row_card(row, 12, 8))
