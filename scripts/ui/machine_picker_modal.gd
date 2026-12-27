extends CanvasLayer

const Harvest := preload("res://scripts/ui/harvest_skin.gd")

var _machine_uid: String = ""
var _paused_world: bool = false
var _modal_open: bool = false
var _tree: SceneTree = null
var _title_lbl: Label = null
var _list_box: VBoxContainer = null
var _status_lbl: Label = null
var _close_btn: Button = null


func _ready() -> void:
	layer = 62
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tree = get_tree()
	_build_ui()


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var dim := ColorRect.new()
	dim.color = Color(0.08, 0.05, 0.03, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -360.0
	panel.offset_right = 360.0
	panel.offset_top = -230.0
	panel.offset_bottom = 230.0
	var pst := StyleBoxFlat.new()
	pst.bg_color = Color(0.98, 0.94, 0.85, 1.0)
	pst.border_color = Color(0.68, 0.34, 0.16, 1.0)
	pst.set_border_width_all(3)
	pst.set_corner_radius_all(12)
	panel.add_theme_stylebox_override("panel", pst)
	root.add_child(panel)

	var margin := MarginContainer.new()
	for s in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + s, 16)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	vbox.add_child(header)

	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Harvest.font(_title_lbl, 20, Harvest.PINE)
	_title_lbl.text = "选择加工原料"
	header.add_child(_title_lbl)

	_close_btn = Button.new()
	_close_btn.text = "关闭"
	_close_btn.custom_minimum_size = Vector2(78, 32)
	Harvest.button(_close_btn, false, 14)
	_close_btn.pressed.connect(_close)
	header.add_child(_close_btn)

	_status_lbl = Label.new()
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Harvest.font(_status_lbl, 14, Harvest.PINE)
	_status_lbl.text = "确认后才会扣除原料。标记「已预留」的物品会在自动投入时跳过。"
	vbox.add_child(_status_lbl)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 8)
	scroll.add_child(_list_box)


func open_picker(uid: String) -> void:
	if visible:
		return
	var rec := GameState.get_machine(uid)
	if rec.is_empty():
		queue_free()
		return
	if get_tree().paused or GameState.has_open_modal():
		queue_free()
		return
	_machine_uid = uid
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open("MachinePickerModal", true)
		_modal_open = true
	else:
		_paused_world = true
		get_tree().paused = true
	_refresh()


func _refresh() -> void:
	var rec := GameState.get_machine(_machine_uid)
	var def := GameState.get_machine_def(str(rec.get("machine_id", "")))
	_title_lbl.text = "%s · 选择原料" % str(def.get("name", "加工设备"))
	for ch in _list_box.get_children():
		_list_box.remove_child(ch)
		ch.queue_free()
	var cands := GameState.get_machine_candidates(_machine_uid)
	if cands.is_empty():
		var empty_lbl := Label.new()
		Harvest.font(empty_lbl, 15, Harvest.PINE)
		empty_lbl.text = "行囊里暂时没有这台设备可用的原料。"
		_list_box.add_child(empty_lbl)
		if _close_btn != null:
			_close_btn.grab_focus()
		return
	var first_btn: Button = null
	for cand in cands:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		_list_box.add_child(row)

		var iid := str(cand.get("input_id", ""))
		var ex_txt := ""
		var ex_req := int(cand.get("extra_req_count", 0))
		if ex_req > 0:
			ex_txt = " + %s %d/%d" % [str(cand.get("extra_req_name", "")), int(cand.get("extra_owned", 0)), ex_req]
		var info := Label.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		Harvest.font(info, 14, Harvest.PINE)
		info.text = "%s (%d/%d%s)  →  [%s] %s ×%d · %d 天\n用途：%s" % [
			str(cand.get("input_name", iid)),
			int(cand.get("owned", 0)),
			int(cand.get("req_count", 1)),
			ex_txt,
			str(cand.get("output_category", "加工品")),
			str(cand.get("output_name", "")),
			int(cand.get("output_count", 1)),
			int(cand.get("days", 1)),
			str(cand.get("use_hint", "出货")),
		]
		row.add_child(info)

		var reserved := bool(cand.get("reserved", false))
		var rsv_btn := Button.new()
		rsv_btn.custom_minimum_size = Vector2(96, 36)
		rsv_btn.text = "★ 已预留" if reserved else "标记预留"
		Harvest.button(rsv_btn, false, 13)
		rsv_btn.pressed.connect(func() -> void:
			GameState.set_item_reserved(iid, not reserved)
			_refresh()
		)
		row.add_child(rsv_btn)

		var ok_btn := Button.new()
		ok_btn.custom_minimum_size = Vector2(92, 36)
		ok_btn.text = "确认投入"
		ok_btn.disabled = not bool(cand.get("can_start", false))
		Harvest.button(ok_btn, false, 13)
		ok_btn.pressed.connect(func() -> void:
			var res := GameState.start_machine(_machine_uid, iid)
			if bool(res.get("ok", false)):
				AudioManager.play_sfx("step_wood_stone", 0.95, 1.05)
				GameState.toast_requested.emit(str(res.get("message", "开始加工")))
				_close()
			else:
				_status_lbl.text = str(res.get("message", "无法投入"))
				_refresh()
		)
		row.add_child(ok_btn)
		if first_btn == null and not ok_btn.disabled:
			first_btn = ok_btn
	if first_btn != null:
		first_btn.grab_focus()
	elif _close_btn != null:
		_close_btn.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel")):
		_close()
		get_viewport().set_input_as_handled()


func _close() -> void:
	if not visible:
		return
	visible = false
	if _modal_open:
		_modal_open = false
		GameState.set_modal_open("MachinePickerModal", false)
	if _paused_world:
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false
	AudioManager.play_sfx("ui_cancel")
	queue_free()


func _exit_tree() -> void:
	if _modal_open:
		_modal_open = false
		GameState.set_modal_open("MachinePickerModal", false)
	if _paused_world:
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false
