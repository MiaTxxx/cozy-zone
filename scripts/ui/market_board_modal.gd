extends CanvasLayer

# Global Server Trade Market Modal (M5).
# Shares the exact same server-escrowed inventory as Windmill Market physical stalls.

const MODAL_KEY := "market_board"

var _search_edit: LineEdit = null
var _sort_opt: OptionButton = null
var _list_box: VBoxContainer = null
var _item_opt: OptionButton = null
var _qty_spin: SpinBox = null
var _price_spin: SpinBox = null
var _ref_lbl: Label = null
var _confirm_box: PanelContainer = null
var _confirm_lbl: Label = null
var _pending_list_req: Dictionary = {}
var _listings: Array = []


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


func open_market(initial_snapshot: Dictionary = {}) -> void:
	visible = true
	GameState.set_modal_open(MODAL_KEY, true)
	_populate_inventory_picker()
	if not initial_snapshot.is_empty():
		_listings = (initial_snapshot.get("listings", []) as Array).duplicate(true)
	elif not NetworkManager.cached_market_snapshot.is_empty():
		_listings = (NetworkManager.cached_market_snapshot.get("listings", []) as Array).duplicate(true)
	if NetworkManager.is_client():
		_do_query()
	_refresh_listings()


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
	panel.offset_left = -460.0
	panel.offset_right = 460.0
	panel.offset_top = -300.0
	panel.offset_bottom = 300.0
	panel.add_theme_stylebox_override("panel", _style(Color(0.98, 0.94, 0.85, 1.0), Color(0.46, 0.28, 0.14, 1.0)))
	root.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	vbox.add_child(header)
	var title := Label.new()
	title.text = "全服交易市场（与风车集市摊位共用寄售库存）"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.28, 0.16, 0.08, 1.0))
	header.add_child(title)
	var claim_btn := Button.new()
	claim_btn.text = "领货款/撤单（待领箱）"
	claim_btn.pressed.connect(func() -> void:
		var cb = preload("res://scripts/ui/claim_box_modal.gd").new()
		get_parent().add_child(cb)
		cb.open_modal()
	)
	header.add_child(claim_btn)
	var close_btn := Button.new()
	close_btn.text = "关闭"
	close_btn.custom_minimum_size = Vector2(76, 32)
	close_btn.pressed.connect(close)
	header.add_child(close_btn)

	# Search & sort bar
	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 8)
	vbox.add_child(srow)
	_search_edit = LineEdit.new()
	_search_edit.placeholder_text = "搜索商品名称或卖家昵称…"
	_search_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search_edit.text_submitted.connect(func(_t: String) -> void: _do_query())
	srow.add_child(_search_edit)
	_sort_opt = OptionButton.new()
	_sort_opt.add_item("单价从低到高", 0)
	_sort_opt.add_item("单价从高到低", 1)
	_sort_opt.add_item("最新上架", 2)
	_sort_opt.item_selected.connect(func(_i: int) -> void: _do_query())
	srow.add_child(_sort_opt)
	var qbtn := Button.new()
	qbtn.text = "搜索/刷新"
	qbtn.pressed.connect(_do_query)
	srow.add_child(qbtn)

	# Listings scroll
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)
	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 6)
	scroll.add_child(_list_box)

	# Quick listing bar at bottom
	var lpanel := PanelContainer.new()
	lpanel.add_theme_stylebox_override("panel", _style(Color(0.94, 0.89, 0.77, 1.0), Color(0.66, 0.50, 0.30, 1.0)))
	vbox.add_child(lpanel)
	var lvb := VBoxContainer.new()
	lvb.add_theme_constant_override("separation", 6)
	lpanel.add_child(lvb)
	var lrow := HBoxContainer.new()
	lrow.add_theme_constant_override("separation", 8)
	lvb.add_child(lrow)
	_item_opt = OptionButton.new()
	_item_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_item_opt.item_selected.connect(_on_item_selected)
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
	var list_btn := Button.new()
	list_btn.text = "托管上架"
	list_btn.custom_minimum_size = Vector2(104, 32)
	list_btn.pressed.connect(_on_list_pressed)
	lrow.add_child(list_btn)

	_ref_lbl = Label.new()
	_ref_lbl.add_theme_font_size_override("font_size", 12)
	_ref_lbl.add_theme_color_override("font_color", Color(0.42, 0.28, 0.12, 1.0))
	lvb.add_child(_ref_lbl)

	# Low-price warning confirmation overlay
	_confirm_box = PanelContainer.new()
	_confirm_box.visible = false
	_confirm_box.set_anchors_preset(Control.PRESET_CENTER)
	_confirm_box.offset_left = -240.0
	_confirm_box.offset_right = 240.0
	_confirm_box.offset_top = -110.0
	_confirm_box.offset_bottom = 110.0
	_confirm_box.add_theme_stylebox_override("panel", _style(Color(0.99, 0.96, 0.89, 1.0), Color(0.76, 0.34, 0.14, 1.0)))
	root.add_child(_confirm_box)
	var cvb := VBoxContainer.new()
	cvb.add_theme_constant_override("separation", 10)
	_confirm_box.add_child(cvb)
	_confirm_lbl = Label.new()
	_confirm_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_confirm_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_confirm_lbl.add_theme_font_size_override("font_size", 14)
	_confirm_lbl.add_theme_color_override("font_color", Color(0.45, 0.18, 0.08, 1.0))
	cvb.add_child(_confirm_lbl)
	var crow := HBoxContainer.new()
	crow.alignment = BoxContainer.ALIGNMENT_END
	crow.add_theme_constant_override("separation", 10)
	cvb.add_child(crow)
	var c_no := Button.new()
	c_no.text = "返回改价"
	c_no.pressed.connect(func() -> void: _confirm_box.visible = false)
	crow.add_child(c_no)
	var c_yes := Button.new()
	c_yes.text = "确认低价上架"
	c_yes.pressed.connect(func() -> void:
		_confirm_box.visible = false
		if not _pending_list_req.is_empty():
			NetworkManager.send_market_action("list", _pending_list_req)
			_pending_list_req.clear()
	)
	crow.add_child(c_yes)


func _populate_inventory_picker() -> void:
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
		_item_opt.add_item("%s (库存 %d · 出货参考 %dG)" % [str(GameState.ITEM_NAMES.get(iid, iid)), cnt, ref_p], idx)
		_item_opt.set_item_metadata(idx, iid)
		idx += 1
	if idx > 0:
		_item_opt.select(0)
		_on_item_selected(0)
	else:
		_ref_lbl.text = "背包中暂无可上架的物品"


func _on_item_selected(idx: int) -> void:
	if idx < 0 or idx >= _item_opt.item_count:
		return
	var iid := str(_item_opt.get_item_metadata(idx))
	var ref_p := int(GameState.ITEM_SELL_PRICES.get(iid, 5))
	var have := GameState.get_item_count(iid)
	_qty_spin.max_value = maxi(1, have)
	_price_spin.value = maxi(1, int(round(float(ref_p) * 1.5)))
	_ref_lbl.text = "选中：%s  ·  出货箱基础参考价：%d G（低于 %d G 上架前会弹出确认提醒；下线后依然支持离线寄售）" % [
		str(GameState.ITEM_NAMES.get(iid, iid)), ref_p, ref_p
	]


func _on_list_pressed() -> void:
	if _item_opt.item_count == 0 or _item_opt.selected < 0:
		return
	var iid := str(_item_opt.get_item_metadata(_item_opt.selected))
	var qty := int(_qty_spin.value)
	var price := int(_price_spin.value)
	var ref_p := int(GameState.ITEM_SELL_PRICES.get(iid, 5))
	var req := {"item_id": iid, "qty": qty, "unit_price": price, "stall_id": ""}
	if price < ref_p:
		_pending_list_req = req
		_confirm_lbl.text = "提醒：你设置的单价 %d G 低于「%s」的基础出货箱价格 %d G。\n确定仍以此价格上架寄售吗？" % [
			price, str(GameState.ITEM_NAMES.get(iid, iid)), ref_p
		]
		_confirm_box.visible = true
		return
	NetworkManager.send_market_action("list", req)


func _do_query() -> void:
	var sort_key := "price_asc"
	if _sort_opt.selected == 1:
		sort_key = "price_desc"
	elif _sort_opt.selected == 2:
		sort_key = "newest"
	NetworkManager.send_market_query(_search_edit.text.strip_edges(), "", sort_key)


func _on_market_snapshot(snap: Dictionary) -> void:
	_listings = (snap.get("listings", []) as Array).duplicate(true)
	_populate_inventory_picker()
	_refresh_listings()


func _refresh_listings() -> void:
	if _list_box == null:
		return
	for ch in _list_box.get_children():
		ch.queue_free()
	if _listings.is_empty():
		var e := Label.new()
		e.text = "当前全服交易市场暂无匹配的商品挂单。"
		e.add_theme_font_size_override("font_size", 14)
		e.add_theme_color_override("font_color", Color(0.45, 0.34, 0.22, 1.0))
		_list_box.add_child(e)
		return
	for raw in _listings:
		var l: Dictionary = raw
		var lid := str(l.get("listing_id", ""))
		var iid := str(l.get("item_id", ""))
		var qty := int(l.get("qty", 0))
		var price := int(l.get("unit_price", 0))
		var ref_p := int(l.get("ref_price", GameState.ITEM_SELL_PRICES.get(iid, 5)))
		var seller_uid := str(l.get("seller_uid", ""))
		var seller_name := str(l.get("seller_name", "旅人"))
		var stall_id := str(l.get("stall_id", ""))
		var is_mine := (not GameState.local_player_uid.is_empty() and seller_uid == GameState.local_player_uid)

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _style(Color(0.95, 0.91, 0.82, 1.0), Color(0.68, 0.52, 0.34, 1.0)))
		_list_box.add_child(card)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)

		var info := Label.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_font_size_override("font_size", 13)
		info.add_theme_color_override("font_color", Color(0.22, 0.14, 0.06, 1.0))
		var stall_tag := "" if stall_id.is_empty() else " · 集市摊位 %s" % stall_id
		info.text = "%s ×%d   |   单价 %d G（出货参考价 %d G）\n卖家：%s%s" % [
			str(GameState.ITEM_NAMES.get(iid, iid)), qty, price, ref_p, seller_name, stall_tag
		]
		row.add_child(info)

		if is_mine:
			var cancel_b := Button.new()
			cancel_b.text = "撤单（退回待领箱）"
			cancel_b.pressed.connect(func() -> void:
				NetworkManager.send_market_action("cancel", {"listing_id": lid})
			)
			row.add_child(cancel_b)
		else:
			var buy1 := Button.new()
			buy1.text = "买1 (%dG)" % price
			buy1.pressed.connect(func() -> void:
				NetworkManager.send_market_action("buy", {"listing_id": lid, "qty": 1})
			)
			row.add_child(buy1)
			if qty > 1:
				var buy_all := Button.new()
				buy_all.text = "全买 (%dG)" % (price * qty)
				buy_all.pressed.connect(func() -> void:
					NetworkManager.send_market_action("buy", {"listing_id": lid, "qty": qty})
				)
				row.add_child(buy_all)
