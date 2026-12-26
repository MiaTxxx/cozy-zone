extends CanvasLayer

# Two-Sided Anti-Scam Face-to-Face Trade Modal (M5).
# Any edit by either player immediately resets BOTH sides' confirmation flags.

const MODAL_KEY := "face_trade"

var _session: Dictionary = {}
var _my_coins_spin: SpinBox = null
var _my_item_opt: OptionButton = null
var _my_item_qty: SpinBox = null
var _my_offer_lbl: Label = null
var _partner_offer_lbl: Label = null
var _my_status_lbl: Label = null
var _partner_status_lbl: Label = null
var _confirm_btn: Button = null
var _my_items_draft: Dictionary = {}


func _ready() -> void:
	layer = 66
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	if not NetworkManager.face_trade_synced.is_connected(_on_trade_synced):
		NetworkManager.face_trade_synced.connect(_on_trade_synced)


func _exit_tree() -> void:
	if visible:
		GameState.set_modal_open(MODAL_KEY, false)
	if NetworkManager.face_trade_synced.is_connected(_on_trade_synced):
		NetworkManager.face_trade_synced.disconnect(_on_trade_synced)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause_menu") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE):
		_cancel_trade()
		get_viewport().set_input_as_handled()


func open_trade(session: Dictionary) -> void:
	_session = session.duplicate(true)
	visible = true
	GameState.set_modal_open(MODAL_KEY, true)
	_populate_item_picker()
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
	dim.color = Color(0.08, 0.05, 0.03, 0.58)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -410.0
	panel.offset_right = 410.0
	panel.offset_top = -255.0
	panel.offset_bottom = 255.0
	panel.add_theme_stylebox_override("panel", _style(Color(0.98, 0.94, 0.85, 1.0), Color(0.46, 0.28, 0.14, 1.0)))
	root.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "面对面安全交易"
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", Color(0.28, 0.16, 0.08, 1.0))
	vbox.add_child(title)

	var warn := Label.new()
	warn.text = "安全提示：双方均可清楚查看对方提供的物品与金币；任意一方修改报价都会立即重置双方确认状态，双方均确认后由服务器原子交换。"
	warn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	warn.add_theme_font_size_override("font_size", 12)
	warn.add_theme_color_override("font_color", Color(0.58, 0.24, 0.10, 1.0))
	vbox.add_child(warn)

	var cols := HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 12)
	vbox.add_child(cols)

	# Left: My Offer
	var left := PanelContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_stylebox_override("panel", _style(Color(0.95, 0.90, 0.79, 1.0), Color(0.68, 0.52, 0.34, 1.0)))
	cols.add_child(left)
	var lvb := VBoxContainer.new()
	lvb.add_theme_constant_override("separation", 6)
	left.add_child(lvb)
	var lh := Label.new()
	lh.text = "我方出价"
	lh.add_theme_font_size_override("font_size", 15)
	lh.add_theme_color_override("font_color", Color(0.24, 0.14, 0.06, 1.0))
	lvb.add_child(lh)

	var coin_row := HBoxContainer.new()
	lvb.add_child(coin_row)
	_my_coins_spin = SpinBox.new()
	_my_coins_spin.min_value = 0
	_my_coins_spin.max_value = 999999
	_my_coins_spin.prefix = "金币 "
	_my_coins_spin.suffix = " G"
	_my_coins_spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coin_row.add_child(_my_coins_spin)

	var add_row := HBoxContainer.new()
	add_row.add_theme_constant_override("separation", 4)
	lvb.add_child(add_row)
	_my_item_opt = OptionButton.new()
	_my_item_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_row.add_child(_my_item_opt)
	_my_item_qty = SpinBox.new()
	_my_item_qty.min_value = 1
	_my_item_qty.max_value = 99
	add_row.add_child(_my_item_qty)
	var add_btn := Button.new()
	add_btn.text = "加入"
	add_btn.pressed.connect(func() -> void:
		if _my_item_opt.item_count == 0 or _my_item_opt.selected < 0:
			return
		var iid := str(_my_item_opt.get_item_metadata(_my_item_opt.selected))
		_my_items_draft[iid] = int(_my_item_qty.value)
		_send_offer()
	)
	add_row.add_child(add_btn)

	var upd_btn := Button.new()
	upd_btn.text = "更新报价（将重置双方确认）"
	upd_btn.pressed.connect(_send_offer)
	lvb.add_child(upd_btn)

	_my_offer_lbl = Label.new()
	_my_offer_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_my_offer_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_my_offer_lbl.add_theme_font_size_override("font_size", 13)
	_my_offer_lbl.add_theme_color_override("font_color", Color(0.22, 0.14, 0.06, 1.0))
	lvb.add_child(_my_offer_lbl)

	_my_status_lbl = Label.new()
	_my_status_lbl.add_theme_font_size_override("font_size", 14)
	lvb.add_child(_my_status_lbl)

	# Right: Partner Offer
	var right := PanelContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_stylebox_override("panel", _style(Color(0.95, 0.90, 0.79, 1.0), Color(0.68, 0.52, 0.34, 1.0)))
	cols.add_child(right)
	var rvb := VBoxContainer.new()
	rvb.add_theme_constant_override("separation", 6)
	right.add_child(rvb)
	var rh := Label.new()
	rh.text = "对方出价"
	rh.add_theme_font_size_override("font_size", 15)
	rh.add_theme_color_override("font_color", Color(0.24, 0.14, 0.06, 1.0))
	rvb.add_child(rh)

	_partner_offer_lbl = Label.new()
	_partner_offer_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_partner_offer_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_partner_offer_lbl.add_theme_font_size_override("font_size", 13)
	_partner_offer_lbl.add_theme_color_override("font_color", Color(0.22, 0.14, 0.06, 1.0))
	rvb.add_child(_partner_offer_lbl)

	_partner_status_lbl = Label.new()
	_partner_status_lbl.add_theme_font_size_override("font_size", 14)
	rvb.add_child(_partner_status_lbl)

	# Footer buttons
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 10)
	vbox.add_child(foot)
	var cancel_b := Button.new()
	cancel_b.text = "取消交易"
	cancel_b.custom_minimum_size = Vector2(110, 36)
	cancel_b.pressed.connect(_cancel_trade)
	foot.add_child(cancel_b)
	_confirm_btn = Button.new()
	_confirm_btn.text = "确认交易"
	_confirm_btn.custom_minimum_size = Vector2(130, 36)
	_confirm_btn.pressed.connect(func() -> void:
		NetworkManager.send_face_trade_action("confirm", {"trade_id": str(_session.get("trade_id", ""))})
	)
	foot.add_child(_confirm_btn)


func _populate_item_picker() -> void:
	if _my_item_opt == null:
		return
	_my_item_opt.clear()
	var idx := 0
	for k in GameState.inventory.keys():
		var cnt := int(GameState.inventory[k])
		if cnt <= 0:
			continue
		var iid := str(k)
		_my_item_opt.add_item("%s (×%d)" % [str(GameState.ITEM_NAMES.get(iid, iid)), cnt], idx)
		_my_item_opt.set_item_metadata(idx, iid)
		idx += 1


func _send_offer() -> void:
	NetworkManager.send_face_trade_action("offer", {
		"trade_id": str(_session.get("trade_id", "")),
		"coins": int(_my_coins_spin.value),
		"items": _my_items_draft.duplicate(true),
	})


func _cancel_trade() -> void:
	var tid := str(_session.get("trade_id", ""))
	if not tid.is_empty():
		NetworkManager.send_face_trade_action("cancel", {"trade_id": tid})
	close()


func _on_trade_synced(session: Dictionary) -> void:
	_session = session.duplicate(true)
	if bool(_session.get("closed", false)):
		close()
		return
	_refresh()


func _fmt_offer(coins: int, items: Dictionary) -> String:
	var parts: Array[String] = ["金币：%d G" % coins]
	if items.is_empty():
		parts.append("物品：（无）")
	else:
		for k in items.keys():
			parts.append("• %s ×%d" % [str(GameState.ITEM_NAMES.get(str(k), str(k))), int(items[k])])
	return "\n".join(parts)


func _refresh() -> void:
	var is_a := (str(_session.get("uid_a", "")) == GameState.local_player_uid) or (int(_session.get("peer_a", -1)) == NetworkManager.local_peer_id())
	var my_coins := int(_session.get("coins_a" if is_a else "coins_b", 0))
	var my_items: Dictionary = _session.get("items_a" if is_a else "items_b", {})
	var my_ok := bool(_session.get("confirmed_a" if is_a else "confirmed_b", false))
	var p_name := str(_session.get("name_b" if is_a else "name_a", "交易伙伴"))
	var p_coins := int(_session.get("coins_b" if is_a else "coins_a", 0))
	var p_items: Dictionary = _session.get("items_b" if is_a else "items_a", {})
	var p_ok := bool(_session.get("confirmed_b" if is_a else "confirmed_a", false))

	_my_offer_lbl.text = _fmt_offer(my_coins, my_items)
	_partner_offer_lbl.text = "对方（%s）：\n%s" % [p_name, _fmt_offer(p_coins, p_items)]
	_my_status_lbl.text = "状态：✔ 已确认" if my_ok else "状态：⏳ 等待确认"
	_my_status_lbl.add_theme_color_override("font_color", Color(0.18, 0.52, 0.22, 1.0) if my_ok else Color(0.55, 0.36, 0.12, 1.0))
	_partner_status_lbl.text = "对方状态：✔ 已确认" if p_ok else "对方状态：⏳ 尚未确认"
	_partner_status_lbl.add_theme_color_override("font_color", Color(0.18, 0.52, 0.22, 1.0) if p_ok else Color(0.55, 0.36, 0.12, 1.0))
	_confirm_btn.disabled = my_ok
