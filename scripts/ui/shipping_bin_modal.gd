class_name ShippingBinModal
extends CanvasLayer

var _paused_world: bool = false
var _modal_open: bool = false
var _tree: SceneTree = null
var _list_box: VBoxContainer = null
var _summary_lbl: Label = null
var _undo_btn: Button = null
var _history: Array[Dictionary] = []


func _ready() -> void:
	name = "ShippingBinModal"
	layer = 60
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tree = get_tree()
	_build_ui()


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
	panel.offset_left = -330.0
	panel.offset_right = 330.0
	panel.offset_top = -245.0
	panel.offset_bottom = 245.0
	preload("res://scripts/ui/harvest_skin.gd").paper(panel)
	root.add_child(panel)

	var margin := MarginContainer.new()
	for s in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + s, 18)
	panel.add_child(margin)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	margin.add_child(vb)

	var hdr := HBoxContainer.new()
	vb.add_child(hdr)

	var title := Label.new()
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.text = "田园出货箱 · 夜间自动结算"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.24, 0.13, 0.06, 1.0))
	hdr.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "关闭"
	close_btn.custom_minimum_size = Vector2(74, 34)
	close_btn.pressed.connect(_close)
	hdr.add_child(close_btn)

	_summary_lbl = Label.new()
	_summary_lbl.add_theme_font_size_override("font_size", 15)
	_summary_lbl.add_theme_color_override("font_color", Color(0.50, 0.30, 0.08, 1.0))
	vb.add_child(_summary_lbl)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(scroll)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 6)
	scroll.add_child(_list_box)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 8)
	vb.add_child(footer)

	_undo_btn = Button.new()
	_undo_btn.text = "取回上一笔"
	_undo_btn.custom_minimum_size = Vector2(118, 38)
	_undo_btn.pressed.connect(_on_undo)
	footer.add_child(_undo_btn)

	var ship_all_btn := Button.new()
	ship_all_btn.text = "全部投递出货"
	ship_all_btn.custom_minimum_size = Vector2(128, 38)
	ship_all_btn.pressed.connect(_on_ship_all)
	footer.add_child(ship_all_btn)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(spacer)

	var supply_btn := Button.new()
	supply_btn.text = "补给 / 急用即时出售"
	supply_btn.custom_minimum_size = Vector2(168, 38)
	supply_btn.pressed.connect(_on_open_supply_menu)
	footer.add_child(supply_btn)


func open_bin() -> void:
	if visible:
		return
	if get_tree().paused or GameState.has_open_modal():
		queue_free()
		return
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, true)
		_modal_open = true
	else:
		_paused_world = true
		get_tree().paused = true
	_refresh()
	AudioManager.play_sfx("dialogue_open", 0.96, 1.04, -3.0)


func _refresh() -> void:
	var pending_cnt := GameState.get_shipping_pending_count()
	var pending_val := GameState.get_shipping_pending_value()
	_summary_lbl.text = "今夜入睡后预计入账：%d 金币（箱内已放 %d 件） · 点击放入 1 件，右侧按钮整组投入" % [pending_val, pending_cnt]
	_undo_btn.disabled = _history.is_empty()

	for ch in _list_box.get_children():
		_list_box.remove_child(ch)
		ch.queue_free()

	var found := false
	for iid in GameState.inventory.keys():
		var cnt := int(GameState.inventory[iid])
		if cnt <= 0 or not GameState.ITEM_SELL_PRICES.has(iid):
			continue
		found = true
		var unit_p := int(GameState.ITEM_SELL_PRICES[iid])
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)

		var ipath := GameState.get_item_icon(str(iid))
		if not ipath.is_empty() and ResourceLoader.exists(ipath):
			var ic := TextureRect.new()
			ic.texture = load(ipath) as Texture2D
			ic.custom_minimum_size = Vector2(26, 26)
			ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			row.add_child(ic)

		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_size_override("font_size", 15)
		lbl.add_theme_color_override("font_color", Color(0.26, 0.16, 0.08, 1.0))
		lbl.text = "%s ×%d   （单价 %d G）" % [str(GameState.ITEM_NAMES.get(iid, iid)), cnt, unit_p]
		row.add_child(lbl)

		var b1 := Button.new()
		b1.text = "放 1 件"
		b1.custom_minimum_size = Vector2(82, 34)
		b1.pressed.connect(_deposit.bind(str(iid), 1))
		row.add_child(b1)

		var ba := Button.new()
		ba.text = "放全部 (%d)" % cnt
		ba.custom_minimum_size = Vector2(104, 34)
		ba.pressed.connect(_deposit.bind(str(iid), cnt))
		row.add_child(ba)

		_list_box.add_child(UiThemeHelper.wrap_row_card(row))

	if not found:
		var empty := Label.new()
		empty.text = "行囊里暂无可出货的农产、矿石或鱼获。去田园收获、垂钓或下矿试试吧！"
		empty.add_theme_font_size_override("font_size", 15)
		empty.add_theme_color_override("font_color", Color(0.46, 0.34, 0.22, 1.0))
		_list_box.add_child(empty)


func _deposit(item_id: String, amount: int) -> void:
	var moved := GameState.ship_item(item_id, amount)
	if moved > 0:
		_history.append({"id": item_id, "amount": moved})
		AudioManager.play_sfx("harvest_pop", 0.96, 1.08, -2.0)
	_refresh()


func _on_undo() -> void:
	if _history.is_empty():
		return
	var last := _history.pop_back() as Dictionary
	var iid := str(last.get("id", ""))
	var amt := int(last.get("amount", 0))
	var in_bin := int(GameState.shipping_bin.get(iid, 0))
	var take := mini(in_bin, amt)
	if take > 0:
		if take >= in_bin:
			GameState.shipping_bin.erase(iid)
		else:
			GameState.shipping_bin[iid] = in_bin - take
		GameState.add_item(iid, take)
		AudioManager.play_sfx("ui_cancel", 0.98, 1.05)
	_refresh()


func _on_ship_all() -> void:
	var total := 0
	for iid in GameState.inventory.keys():
		var cnt := int(GameState.inventory[iid])
		if cnt > 0 and GameState.ITEM_SELL_PRICES.has(iid):
			var moved := GameState.ship_item(str(iid), cnt)
			if moved > 0:
				_history.append({"id": str(iid), "amount": moved})
				total += moved
	if total > 0:
		AudioManager.play_sfx("coin_clink", 0.94, 1.06)
	_refresh()


func _on_open_supply_menu() -> void:
	_close()
	DialogueManager.start_story("facility_shipping_crate")


func _input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		_close()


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
	queue_free()


func _exit_tree() -> void:
	if _modal_open:
		_modal_open = false
		GameState.set_modal_open(name, false)
	if _paused_world and is_instance_valid(_tree):
		_paused_world = false
		_tree.paused = false
