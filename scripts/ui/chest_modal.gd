extends CanvasLayer

var _uid: String = ""
var _paused_world: bool = false
var _modal_open: bool = false
var _tree: SceneTree = null

var _title_lbl: Label = null
var _chest_grid: GridContainer = null
var _bag_grid: GridContainer = null
var _status_lbl: Label = null


func _ready() -> void:
	layer = 60
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tree = get_tree()
	_build_ui()
	GameState.state_changed.connect(_refresh_if_open)
	GameState.inventory_changed.connect(func(_i: String, _n: int) -> void: _refresh_if_open())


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
	panel.offset_left = -380.0
	panel.offset_right = 380.0
	panel.offset_top = -245.0
	panel.offset_bottom = 245.0
	panel.add_theme_stylebox_override("panel", _wood_panel_style())
	root.add_child(panel)

	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	vbox.add_child(header)

	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.add_theme_font_size_override("font_size", 19)
	_title_lbl.add_theme_color_override("font_color", Color(0.24, 0.13, 0.06, 1.0))
	_title_lbl.text = "储物木箱 · 24格"
	header.add_child(_title_lbl)

	var stack_btn := Button.new()
	stack_btn.text = "快速堆叠"
	stack_btn.custom_minimum_size = Vector2(104, 34)
	stack_btn.pressed.connect(_on_quick_stack)
	header.add_child(stack_btn)

	var close_btn := Button.new()
	close_btn.text = "关闭"
	close_btn.custom_minimum_size = Vector2(78, 34)
	close_btn.pressed.connect(_close)
	header.add_child(close_btn)

	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 14)
	vbox.add_child(columns)

	var left_box := _make_column("木箱物品（点击取出，Shift 全部取出）")
	_chest_grid = left_box.get_meta("grid") as GridContainer
	columns.add_child(left_box)

	var right_box := _make_column("行囊物品（点击存入，Shift 全部存入）")
	_bag_grid = right_box.get_meta("grid") as GridContainer
	columns.add_child(right_box)

	_status_lbl = Label.new()
	_status_lbl.add_theme_font_size_override("font_size", 12)
	_status_lbl.add_theme_color_override("font_color", Color(0.36, 0.24, 0.14, 1.0))
	_status_lbl.text = "提示：清空木箱后，使用采矿镐或伐木斧可将其回收进背包。"
	vbox.add_child(_status_lbl)


func _make_column(title: String) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 6)

	var lbl := Label.new()
	lbl.text = title
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", Color(0.30, 0.18, 0.09, 1.0))
	col.add_child(lbl)

	var card := PanelContainer.new()
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.95, 0.89, 0.77, 1.0)
	st.border_color = Color(0.60, 0.42, 0.24, 0.9)
	st.set_border_width_all(2)
	st.set_corner_radius_all(8)
	for side in ["left", "right", "top", "bottom"]:
		st.set("content_margin_" + side, 8)
	card.add_theme_stylebox_override("panel", st)
	col.add_child(card)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(grid)

	col.set_meta("grid", grid)
	return col


func _wood_panel_style() -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.98, 0.94, 0.85, 1.0)
	st.border_color = Color(0.46, 0.28, 0.14, 1.0)
	st.set_border_width_all(3)
	st.set_corner_radius_all(12)
	return st


func _slot_btn_style() -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = Color(1.0, 0.97, 0.90, 1.0)
	st.border_color = Color(0.66, 0.46, 0.26, 0.95)
	st.set_border_width_all(1)
	st.set_corner_radius_all(6)
	st.content_margin_left = 4
	st.content_margin_right = 4
	st.content_margin_top = 4
	st.content_margin_bottom = 4
	return st


func open_chest(uid: String) -> void:
	if visible:
		return
	if get_tree().paused or GameState.has_open_modal():
		queue_free()
		return
	_uid = uid
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, true)
		_modal_open = true
	else:
		_paused_world = true
		get_tree().paused = true
	_refresh()
	AudioManager.play_sfx("dialogue_open", 0.98, 1.04, -3.0)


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


func _refresh_if_open() -> void:
	if visible:
		_refresh()


func _populate_grid(grid: GridContainer, items: Dictionary, is_chest: bool) -> void:
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	var keys: Array[String] = []
	for k in items.keys():
		if int(items[k]) > 0:
			keys.append(str(k))
	keys.sort()
	for iid in keys:
		var cnt := int(items[iid])
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(78, 64)
		btn.clip_text = true
		btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		btn.expand_icon = true
		var ipath := GameState.get_item_icon(iid)
		if not ipath.is_empty() and ResourceLoader.exists(ipath):
			btn.icon = load(ipath) as Texture2D
		btn.add_theme_constant_override("icon_max_width", 26)
		btn.add_theme_font_size_override("font_size", 11)
		btn.add_theme_color_override("font_color", Color(0.24, 0.14, 0.08, 1.0))
		btn.add_theme_stylebox_override("normal", _slot_btn_style())
		var hv := _slot_btn_style()
		hv.border_color = Color(0.86, 0.56, 0.18, 1.0)
		hv.bg_color = Color(1.0, 0.99, 0.94, 1.0)
		btn.add_theme_stylebox_override("hover", hv)
		btn.add_theme_stylebox_override("focus", hv)
		var name_str := str(GameState.ITEM_NAMES.get(iid, iid))
		btn.text = "%s\n×%d" % [name_str, cnt]
		btn.tooltip_text = "%s（×%d）· %s" % [name_str, cnt, "点击取出1个，Shift+点击全部取出" if is_chest else "点击存入1个，Shift+点击全部存入"]
		if is_chest:
			btn.pressed.connect(_on_withdraw.bind(iid))
		else:
			btn.pressed.connect(_on_deposit.bind(iid))
		grid.add_child(btn)


func _refresh() -> void:
	if _chest_grid == null or _bag_grid == null:
		return
	var chest_items := GameState.get_chest_items(_uid)
	_title_lbl.text = "储物木箱 · %d / 24 格" % chest_items.size()
	_populate_grid(_chest_grid, chest_items, true)
	_populate_grid(_bag_grid, GameState.inventory, false)


func _on_withdraw(item_id: String) -> void:
	var count := 9999 if Input.is_key_pressed(KEY_SHIFT) else 1
	if GameState.chest_withdraw(_uid, item_id, count) > 0:
		AudioManager.play_sfx("ui_click", 1.0, 1.08, -3.0)


func _on_deposit(item_id: String) -> void:
	var count := 9999 if Input.is_key_pressed(KEY_SHIFT) else 1
	if GameState.chest_deposit(_uid, item_id, count) > 0:
		AudioManager.play_sfx("ui_click", 0.92, 1.0, -3.0)


func _on_quick_stack() -> void:
	var moved := GameState.chest_quick_stack(_uid)
	if moved > 0:
		AudioManager.play_sfx("pickup_flower", 1.0, 1.08)
		_status_lbl.text = "已快速堆叠 %d 件同类物品入箱！" % moved
	else:
		_status_lbl.text = "行囊里没有与木箱内同类的物品可堆叠。"


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	var key_b: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_B
	if event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel") or key_b:
		_close()
		get_viewport().set_input_as_handled()
