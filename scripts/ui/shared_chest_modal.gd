extends CanvasLayer

# Isolated Dual-Player Shared Chest Modal (M2).
# Auto-closes immediately if the owner revokes visitor entry permission!

const MODAL_KEY := "shared_chest"

var _owner_uid: String = ""
var _friend_uid: String = ""
var _partner_name: String = ""
var _title_lbl: Label = null
var _chest_list: VBoxContainer = null
var _bag_list: VBoxContainer = null
var _view: Dictionary = {}


func _ready() -> void:
	layer = 66
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	if not NetworkManager.shared_chest_synced.is_connected(_on_chest_synced):
		NetworkManager.shared_chest_synced.connect(_on_chest_synced)
	if not NetworkManager.farm_eviction_started.is_connected(_on_eviction_started):
		NetworkManager.farm_eviction_started.connect(_on_eviction_started)


func _exit_tree() -> void:
	if visible:
		GameState.set_modal_open(MODAL_KEY, false)
	if NetworkManager.shared_chest_synced.is_connected(_on_chest_synced):
		NetworkManager.shared_chest_synced.disconnect(_on_chest_synced)
	if NetworkManager.farm_eviction_started.is_connected(_on_eviction_started):
		NetworkManager.farm_eviction_started.disconnect(_on_eviction_started)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause_menu") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE):
		close()
		get_viewport().set_input_as_handled()


func open_chest(owner_uid: String, friend_uid: String, partner_name: String = "", initial_view: Dictionary = {}) -> void:
	_owner_uid = owner_uid
	_friend_uid = friend_uid
	_partner_name = partner_name
	visible = true
	GameState.set_modal_open(MODAL_KEY, true)
	if _title_lbl != null:
		_title_lbl.text = "独立双人共享仓库%s" % ("" if partner_name.is_empty() else " · 与 %s" % partner_name)
	if not initial_view.is_empty():
		_view = initial_view.duplicate(true)
	elif NetworkManager.is_client():
		NetworkManager.send_shared_chest_op(_owner_uid, _friend_uid, "view")
	_refresh()


func close() -> void:
	visible = false
	GameState.set_modal_open(MODAL_KEY, false)
	queue_free()


func _on_eviction_started(_owner_uid_ev: String, _seconds: float) -> void:
	if visible:
		GameState.toast_requested.emit("进门权限已撤销，共享仓库已自动关闭")
		close()


func _on_chest_synced(view: Dictionary) -> void:
	_view = view.duplicate(true)
	_refresh()


func _box_style(bg: Color, border: Color) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(2)
	st.set_corner_radius_all(10)
	st.content_margin_left = 12
	st.content_margin_right = 12
	st.content_margin_top = 8
	st.content_margin_bottom = 8
	return st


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
	panel.offset_left = -430.0
	panel.offset_right = 430.0
	panel.offset_top = -275.0
	panel.offset_bottom = 275.0
	panel.add_theme_stylebox_override("panel", _box_style(Color(0.98, 0.94, 0.85, 1.0), Color(0.46, 0.28, 0.14, 1.0)))
	root.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)
	_title_lbl = Label.new()
	_title_lbl.text = "独立双人共享仓库"
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.add_theme_font_size_override("font_size", 20)
	_title_lbl.add_theme_color_override("font_color", Color(0.28, 0.16, 0.08, 1.0))
	header.add_child(_title_lbl)
	var close_btn := Button.new()
	close_btn.text = "关闭"
	close_btn.custom_minimum_size = Vector2(76, 32)
	close_btn.pressed.connect(close)
	header.add_child(close_btn)

	var tip := Label.new()
	tip.text = "该仓库仅农场主人与当前好友两人可见。同种物品自动记录「共同收成 / 主人存入 / 好友存入」，取出优先消耗共同收成与本人存入，保护对方个人物品。"
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip.add_theme_font_size_override("font_size", 12)
	tip.add_theme_color_override("font_color", Color(0.42, 0.28, 0.14, 1.0))
	vbox.add_child(tip)

	var cols := HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 12)
	vbox.add_child(cols)

	# Left: Shared chest contents
	var left_box := PanelContainer.new()
	left_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_box.add_theme_stylebox_override("panel", _box_style(Color(0.95, 0.90, 0.79, 1.0), Color(0.68, 0.52, 0.34, 1.0)))
	cols.add_child(left_box)
	var lvb := VBoxContainer.new()
	left_box.add_child(lvb)
	var lhdr := Label.new()
	lhdr.text = "共享仓库库存（点击取出）"
	lhdr.add_theme_font_size_override("font_size", 15)
	lhdr.add_theme_color_override("font_color", Color(0.28, 0.16, 0.08, 1.0))
	lvb.add_child(lhdr)
	var lsc := ScrollContainer.new()
	lsc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lvb.add_child(lsc)
	_chest_list = VBoxContainer.new()
	_chest_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chest_list.add_theme_constant_override("separation", 6)
	lsc.add_child(_chest_list)

	# Right: Player inventory to deposit
	var right_box := PanelContainer.new()
	right_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_box.add_theme_stylebox_override("panel", _box_style(Color(0.95, 0.90, 0.79, 1.0), Color(0.68, 0.52, 0.34, 1.0)))
	cols.add_child(right_box)
	var rvb := VBoxContainer.new()
	right_box.add_child(rvb)
	var rhdr := Label.new()
	rhdr.text = "我的背包（点击存入）"
	rhdr.add_theme_font_size_override("font_size", 15)
	rhdr.add_theme_color_override("font_color", Color(0.28, 0.16, 0.08, 1.0))
	rvb.add_child(rhdr)
	var rsc := ScrollContainer.new()
	rsc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rvb.add_child(rsc)
	_bag_list = VBoxContainer.new()
	_bag_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bag_list.add_theme_constant_override("separation", 6)
	rsc.add_child(_bag_list)


func _refresh() -> void:
	if _chest_list == null or _bag_list == null:
		return
	for ch in _chest_list.get_children():
		ch.queue_free()
	for ch in _bag_list.get_children():
		ch.queue_free()

	var items: Array = _view.get("items", [])
	if items.is_empty():
		var e := Label.new()
		e.text = "仓库暂无物品"
		e.add_theme_color_override("font_color", Color(0.45, 0.34, 0.22, 1.0))
		_chest_list.add_child(e)
	else:
		for raw in items:
			var it: Dictionary = raw
			var iid := str(it.get("item_id", ""))
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 6)
			var info := Label.new()
			info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			info.add_theme_font_size_override("font_size", 12)
			info.add_theme_color_override("font_color", Color(0.22, 0.14, 0.06, 1.0))
			info.text = "%s ×%d\n共同:%d · 主人存:%d · 好友存:%d" % [
				str(GameState.ITEM_NAMES.get(iid, iid)),
				int(it.get("total", 0)),
				int(it.get("shared_harvest", 0)),
				int(it.get("owner_dep", 0)),
				int(it.get("friend_dep", 0)),
			]
			row.add_child(info)
			var take1 := Button.new()
			take1.text = "取1"
			take1.pressed.connect(func() -> void:
				NetworkManager.send_shared_chest_op(_owner_uid, _friend_uid, "withdraw", iid, 1)
			)
			row.add_child(take1)
			var take5 := Button.new()
			take5.text = "取5"
			take5.pressed.connect(func() -> void:
				NetworkManager.send_shared_chest_op(_owner_uid, _friend_uid, "withdraw", iid, 5)
			)
			row.add_child(take5)
			_chest_list.add_child(row)

	var any_bag := false
	for iid in GameState.inventory.keys():
		var cnt := int(GameState.inventory[iid])
		if cnt <= 0:
			continue
		any_bag = true
		var item_key := str(iid)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", Color(0.24, 0.14, 0.06, 1.0))
		lbl.text = "%s ×%d" % [str(GameState.ITEM_NAMES.get(item_key, item_key)), cnt]
		row.add_child(lbl)
		var dep1 := Button.new()
		dep1.text = "存1"
		dep1.pressed.connect(func() -> void:
			NetworkManager.send_shared_chest_op(_owner_uid, _friend_uid, "deposit", item_key, 1)
		)
		row.add_child(dep1)
		if cnt >= 5:
			var dep5 := Button.new()
			dep5.text = "存5"
			dep5.pressed.connect(func() -> void:
				NetworkManager.send_shared_chest_op(_owner_uid, _friend_uid, "deposit", item_key, 5)
			)
			row.add_child(dep5)
		_bag_list.add_child(row)
	if not any_bag:
		var eb := Label.new()
		eb.text = "背包中没有可存入的物品"
		eb.add_theme_color_override("font_color", Color(0.45, 0.34, 0.22, 1.0))
		_bag_list.add_child(eb)
