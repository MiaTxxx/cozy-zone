extends CanvasLayer

# Windmill Market Physical Player Stall Modal (M5).
# Supports claiming/renaming a stall, listing items to the stall (shared escrow with Global Market),
# and buying from offline sellers (offline consignment).

const MODAL_KEY := "player_stall"

var _stall_id: String = "stall_0"
var _title_lbl: Label = null
var _owner_lbl: Label = null
var _stall_name_edit: LineEdit = null
var _claim_btn: Button = null
var _list_box: VBoxContainer = null
var _item_opt: OptionButton = null
var _qty_spin: SpinBox = null
var _price_spin: SpinBox = null
var _list_panel: PanelContainer = null
var _confirm_box: PanelContainer = null
var _confirm_lbl: Label = null
var _pending_req: Dictionary = {}
var _snapshot: Dictionary = {}


func _ready() -> void:
	layer = 64
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	if not NetworkManager.market_snapshot_received.is_connected(_on_market_snapshot):
		NetworkManager.market_snapshot_received.connect(_on_market_snapshot)


func _exit_tree() -> void:
	if visible:
		GameState.set_modal_open(MODAL_KEY, false)
	if NetworkManager.market_snapshot_received.is_connected(_on_market_snapshot):
		NetworkManager.market_snapshot_received.disconnect(_on_market_snapshot)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause_menu") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE):
		close()
		get_viewport().set_input_as_handled()


func open_stall(stall_id: String, initial_snapshot: Dictionary = {}) -> void:
	_stall_id = stall_id
	visible = true
	GameState.set_modal_open(MODAL_KEY, true)
	if not initial_snapshot.is_empty():
		_snapshot = initial_snapshot.duplicate(true)
	elif not NetworkManager.cached_market_snapshot.is_empty():
		_snapshot = NetworkManager.cached_market_snapshot.duplicate(true)
	_populate_picker()
	if NetworkManager.is_client():
		NetworkManager.send_market_query("", _stall_id, "price_asc")
	_refresh()


func close() -> void:
	visible = false
	GameState.set_modal_open(MODAL_KEY, false)
	queue_free()


func _style(bg: Color, border: Color) -> StyleBoxFlat:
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
	panel.offset_left = -410.0
	panel.offset_right = 410.0
	panel.offset_top = -275.0
	panel.offset_bottom = 275.0
	panel.add_theme_stylebox_override("panel", _style(Color(0.98, 0.94, 0.85, 1.0), Color(0.46, 0.28, 0.14, 1.0)))
	root.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)
	_title_lbl = Label.new()
	_title_lbl.text = "风车集市实体摊位"
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.add_theme_font_size_override("font_size", 20)
	_title_lbl.add_theme_color_override("font_color", Color(0.28, 0.16, 0.08, 1.0))
	header.add_child(_title_lbl)
	var close_btn := Button.new()
	close_btn.text = "关闭"
	close_btn.custom_minimum_size = Vector2(76, 32)
	close_btn.pressed.connect(close)
	header.add_child(close_btn)

	var orow := HBoxContainer.new()
	orow.add_theme_constant_override("separation", 8)
	vbox.add_child(orow)
	_owner_lbl = Label.new()
	_owner_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_owner_lbl.add_theme_font_size_override("font_size", 13)
	_owner_lbl.add_theme_color_override("font_color", Color(0.36, 0.22, 0.10, 1.0))
	orow.add_child(_owner_lbl)
	_stall_name_edit = LineEdit.new()
	_stall_name_edit.placeholder_text = "输入摊位招牌名…"
	_stall_name_edit.custom_minimum_size = Vector2(180, 30)
	orow.add_child(_stall_name_edit)
	_claim_btn = Button.new()
	_claim_btn.text = "布置/认领此摊位"
	_claim_btn.pressed.connect(func() -> void:
		NetworkManager.send_market_action("claim_stall", {
			"stall_id": _stall_id,
			"title": _stall_name_edit.text.strip_edges(),
			"stall_filter": _stall_id,
		})
	)
	orow.add_child(_claim_btn)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)
	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 6)
	scroll.add_child(_list_box)

	_list_panel = PanelContainer.new()
	_list_panel.add_theme_stylebox_override("panel", _style(Color(0.94, 0.89, 0.77, 1.0), Color(0.66, 0.50, 0.30, 1.0)))
	vbox.add_child(_list_panel)
	var lrow := HBoxContainer.new()
	lrow.add_theme_constant_override("separation", 8)
	_list_panel.add_child(lrow)
	_item_opt = OptionButton.new()
	_item_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lrow.add_child(_item_opt)
	_qty_spin = SpinBox.new()
	_qty_spin.min_value = 1
	_qty_spin.max_value = 99
	_qty_spin.prefix = "数量 "
	lrow.add_child(_qty_spin)
	_price_spin = SpinBox.new()
	_price_spin.min_value = 1
	_price_spin.max_value = 99999
	_price_spin.value = 18
	_price_spin.prefix = "单价 "
	_price_spin.suffix = " G"
	lrow.add_child(_price_spin)
	var lbtn := Button.new()
	lbtn.text = "摆上摊位"
	lbtn.pressed.connect(_on_list_pressed)
	lrow.add_child(lbtn)

	_confirm_box = PanelContainer.new()
	_confirm_box.visible = false
	_confirm_box.set_anchors_preset(Control.PRESET_CENTER)
	_confirm_box.offset_left = -230.0
	_confirm_box.offset_right = 230.0
	_confirm_box.offset_top = -100.0
	_confirm_box.offset_bottom = 100.0
	_confirm_box.add_theme_stylebox_override("panel", _style(Color(0.99, 0.96, 0.89, 1.0), Color(0.76, 0.34, 0.14, 1.0)))
	root.add_child(_confirm_box)
	var cvb := VBoxContainer.new()
	cvb.add_theme_constant_override("separation", 10)
	_confirm_box.add_child(cvb)
	_confirm_lbl = Label.new()
	_confirm_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_confirm_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_confirm_lbl.add_theme_color_override("font_color", Color(0.45, 0.18, 0.08, 1.0))
	cvb.add_child(_confirm_lbl)
	var crow := HBoxContainer.new()
	crow.alignment = BoxContainer.ALIGNMENT_END
	crow.add_theme_constant_override("separation", 8)
	cvb.add_child(crow)
	var c_no := Button.new()
	c_no.text = "改价"
	c_no.pressed.connect(func() -> void: _confirm_box.visible = false)
	crow.add_child(c_no)
	var c_yes := Button.new()
	c_yes.text = "确认上架"
	c_yes.pressed.connect(func() -> void:
		_confirm_box.visible = false
		if not _pending_req.is_empty():
			NetworkManager.send_market_action("list", _pending_req)
			_pending_req.clear()
	)
	crow.add_child(c_yes)


func _populate_picker() -> void:
	if _item_opt == null:
		return
	_item_opt.clear()
	var idx := 0
	for k in GameState.inventory.keys():
		var cnt := int(GameState.inventory[k])
		if cnt <= 0:
			continue
		var iid := str(k)
		var ref_p := int(GameState.ITEM_SELL_PRICES.get(iid, 5))
		_item_opt.add_item("%s (库存 %d · 参考 %dG)" % [str(GameState.ITEM_NAMES.get(iid, iid)), cnt, ref_p], idx)
		_item_opt.set_item_metadata(idx, iid)
		idx += 1


func _on_list_pressed() -> void:
	if _item_opt.item_count == 0 or _item_opt.selected < 0:
		return
	var iid := str(_item_opt.get_item_metadata(_item_opt.selected))
	var qty := int(_qty_spin.value)
	var price := int(_price_spin.value)
	var ref_p := int(GameState.ITEM_SELL_PRICES.get(iid, 5))
	var req := {"item_id": iid, "qty": qty, "unit_price": price, "stall_id": _stall_id, "stall_filter": _stall_id}
	if price < ref_p:
		_pending_req = req
		_confirm_lbl.text = "单价 %d G 低于基础出货价 %d G，确定以此价格摆摊？" % [price, ref_p]
		_confirm_box.visible = true
		return
	NetworkManager.send_market_action("list", req)


func _on_market_snapshot(snap: Dictionary) -> void:
	_snapshot = snap.duplicate(true)
	_populate_picker()
	_refresh()


func _refresh() -> void:
	if _list_box == null:
		return
	for ch in _list_box.get_children():
		ch.queue_free()
	var stalls_raw: Variant = _snapshot.get("stalls", [])
	var st: Dictionary = {}
	if typeof(stalls_raw) == TYPE_DICTIONARY:
		st = (stalls_raw as Dictionary).get(_stall_id, {})
	elif typeof(stalls_raw) == TYPE_ARRAY:
		for raw_s in (stalls_raw as Array):
			if typeof(raw_s) == TYPE_DICTIONARY and str((raw_s as Dictionary).get("stall_id", "")) == _stall_id:
				st = raw_s as Dictionary
				break
	var owner_uid := str(st.get("owner_uid", ""))
	var owner_name := str(st.get("owner_name", ""))
	var stall_title := str(st.get("title", "空闲摊位"))
	var is_mine := (not owner_uid.is_empty() and owner_uid == GameState.local_player_uid)
	_title_lbl.text = "风车集市摊位 · %s" % stall_title
	if owner_uid.is_empty():
		_owner_lbl.text = "状态：空摊位（你可以认领并布置自己的摊位，离开或下线后仍可离线寄售）"
		_claim_btn.visible = true
		_stall_name_edit.visible = true
		_list_panel.visible = false
	elif is_mine:
		_owner_lbl.text = "摊主：%s（你的摊位 · 离开后自动离线寄售，货款发往待领箱）" % owner_name
		_claim_btn.visible = true
		_claim_btn.text = "修改招牌"
		_stall_name_edit.visible = true
		_list_panel.visible = true
	else:
		_owner_lbl.text = "摊主：%s（离线寄售同步至全服交易市场）" % owner_name
		_claim_btn.visible = false
		_stall_name_edit.visible = false
		_list_panel.visible = false

	var listings: Array = _snapshot.get("listings", [])
	var shown := 0
	for raw in listings:
		var l: Dictionary = raw
		if str(l.get("stall_id", "")) != _stall_id:
			continue
		shown += 1
		var lid := str(l.get("listing_id", ""))
		var iid := str(l.get("item_id", ""))
		var qty := int(l.get("qty", 0))
		var price := int(l.get("unit_price", 0))
		var ref_p := int(l.get("ref_price", GameState.ITEM_SELL_PRICES.get(iid, 5)))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", Color(0.22, 0.14, 0.06, 1.0))
		lbl.text = "%s ×%d  ·  单价 %d G（出货参考 %d G）" % [str(GameState.ITEM_NAMES.get(iid, iid)), qty, price, ref_p]
		row.add_child(lbl)
		if is_mine:
			var cb := Button.new()
			cb.text = "下架退回"
			cb.pressed.connect(func() -> void:
				NetworkManager.send_market_action("cancel", {"listing_id": lid, "stall_filter": _stall_id})
			)
			row.add_child(cb)
		else:
			var bb := Button.new()
			bb.text = "购买 ×1 (%dG)" % price
			bb.pressed.connect(func() -> void:
				NetworkManager.send_market_action("buy", {"listing_id": lid, "qty": 1, "stall_filter": _stall_id})
			)
			row.add_child(bb)
		_list_box.add_child(row)
	if shown == 0:
		var e := Label.new()
		e.text = "该摊位当前没有陈列商品。"
		e.add_theme_color_override("font_color", Color(0.45, 0.34, 0.22, 1.0))
		_list_box.add_child(e)
