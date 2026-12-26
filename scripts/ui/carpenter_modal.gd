extends CanvasLayer

var _paused_world: bool = false
var _modal_open: bool = false
var _tree: SceneTree = null
var _tab: String = "house"

var _coin_lbl: Label = null
var _body: VBoxContainer = null
var _tab_btns: Dictionary = {}


func _ready() -> void:
	layer = 62
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tree = get_tree()
	_build_ui()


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
	panel.offset_left = -410.0
	panel.offset_right = 410.0
	panel.offset_top = -275.0
	panel.offset_bottom = 275.0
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
	title.text = "阿木木匠工坊 · 扩建与家居"
	header.add_child(title)

	_coin_lbl = Label.new()
	_coin_lbl.add_theme_font_size_override("font_size", 15)
	_coin_lbl.add_theme_color_override("font_color", Color(0.58, 0.34, 0.10, 1.0))
	header.add_child(_coin_lbl)

	var close_btn := Button.new()
	close_btn.text = "关闭"
	close_btn.custom_minimum_size = Vector2(78, 34)
	close_btn.pressed.connect(_close)
	header.add_child(close_btn)

	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	vbox.add_child(tabs)
	for td in [["house", "农舍扩建"], ["build", "农场建筑"], ["furniture", "家居软装店"]]:
		var b := Button.new()
		b.text = td[1]
		b.custom_minimum_size = Vector2(140, 34)
		b.pressed.connect(_switch_tab.bind(td[0]))
		tabs.add_child(b)
		_tab_btns[td[0]] = b

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 8)
	scroll.add_child(_body)

	var foot := Label.new()
	foot.add_theme_font_size_override("font_size", 12)
	foot.add_theme_color_override("font_color", Color(0.44, 0.28, 0.16, 1.0))
	foot.text = "提示：购买的家具会进入行囊，回到橡树小屋打开行囊选择「摆放」即可自由装点你的家！"
	vbox.add_child(foot)


func open_shop(initial_tab: String = "house") -> void:
	if visible:
		return
	if get_tree().paused or GameState.has_open_modal():
		queue_free()
		return
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open("CarpenterModal", true)
		_modal_open = true
	else:
		_paused_world = true
		get_tree().paused = true
	_switch_tab(initial_tab)
	AudioManager.play_sfx("dialogue_open", 1.0, 1.04, -3.0)


func _close() -> void:
	if not visible:
		return
	visible = false
	if _modal_open:
		_modal_open = false
		GameState.set_modal_open("CarpenterModal", false)
	if _paused_world:
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false
	AudioManager.play_sfx("ui_cancel")
	queue_free()


func _exit_tree() -> void:
	if _modal_open:
		_modal_open = false
		GameState.set_modal_open("CarpenterModal", false)
	if _paused_world:
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false


func _switch_tab(tab_id: String) -> void:
	_tab = tab_id
	for k in _tab_btns.keys():
		var tb := _tab_btns[k] as Button
		var active: bool = (k == tab_id)
		tb.disabled = active
		if active:
			var ast := StyleBoxFlat.new()
			ast.bg_color = Color(0.24, 0.50, 0.30, 1.0)
			ast.border_color = Color(0.96, 0.80, 0.36, 1.0)
			ast.set_border_width_all(2)
			ast.set_corner_radius_all(6)
			tb.add_theme_stylebox_override("disabled", ast)
			tb.add_theme_color_override("font_disabled_color", Color.WHITE)
		else:
			tb.remove_theme_stylebox_override("disabled")
			tb.remove_theme_color_override("font_disabled_color")
	_refresh()


func _cost_text(cost: Dictionary) -> String:
	var parts: Array[String] = []
	for k in cost.keys():
		var iid := str(k)
		var need := int(cost[k])
		parts.append("%s %d/%d" % [str(GameState.ITEM_NAMES.get(iid, iid)), GameState.get_item_count(iid), need])
	return " · ".join(parts)


func _can_afford_cost(coins_need: int, cost: Dictionary) -> bool:
	if GameState.coins < coins_need:
		return false
	for k in cost.keys():
		if GameState.get_item_count(str(k)) < int(cost[k]):
			return false
	return true


func _refresh() -> void:
	_coin_lbl.text = "金币 %d" % GameState.coins
	for ch in _body.get_children():
		_body.remove_child(ch)
		ch.queue_free()
	if _tab == "house":
		_build_house_tab()
	elif _tab == "build":
		_build_buildings_tab()
	else:
		_build_furniture_tab()


func _build_house_tab() -> void:
	var cur := Label.new()
	cur.add_theme_font_size_override("font_size", 15)
	cur.add_theme_color_override("font_color", Color(0.24, 0.42, 0.22, 1.0))
	cur.text = "当前农舍等级：Lv %d / 3" % GameState.farmhouse_level
	_body.add_child(cur)
	for raw_lv in [2, 3]:
		var lv: int = int(raw_lv)
		var def: Dictionary = GameState.FARMHOUSE_UPGRADES[lv]
		var done: bool = GameState.farmhouse_level >= lv
		var unlocked: bool = GameState.farmhouse_level == lv - 1
		var price := int(def["coins"])
		var cost: Dictionary = def["cost"]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var nm := Label.new()
		nm.text = "Lv%d %s%s" % [lv, str(def["name"]), "  ✓ 已扩建" if done else ""]
		nm.add_theme_font_size_override("font_size", 16)
		nm.add_theme_color_override("font_color", Color(0.24, 0.14, 0.06, 1.0))
		info.add_child(nm)
		var pk := Label.new()
		pk.text = "效果：%s\n需求：%d 金币 · %s" % [str(def["perk"]), price, _cost_text(cost)]
		pk.add_theme_font_size_override("font_size", 12)
		pk.add_theme_color_override("font_color", Color(0.42, 0.28, 0.16, 1.0))
		info.add_child(pk)
		row.add_child(info)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(124, 40)
		btn.text = "已完工" if done else ("扩建" if unlocked else "需先升Lv%d" % (lv - 1))
		btn.disabled = done or not unlocked or not _can_afford_cost(price, cost)
		btn.pressed.connect(func() -> void:
			GameState.upgrade_farmhouse()
			_refresh()
		)
		row.add_child(btn)
		_body.add_child(UiThemeHelper.wrap_row_card(row, 14, 10))


func _build_buildings_tab() -> void:
	for bid in ["silo", "greenhouse", "coop_deluxe"]:
		var def: Dictionary = GameState.FARM_BUILDING_DEFS[bid]
		var built := bool(GameState.farm_buildings.get(bid, false))
		var price := int(def["coins"])
		var cost: Dictionary = def["cost"]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var nm := Label.new()
		nm.text = "%s%s" % [str(def["name"]), "  ✓ 已建成" if built else ""]
		nm.add_theme_font_size_override("font_size", 16)
		nm.add_theme_color_override("font_color", Color(0.24, 0.14, 0.06, 1.0))
		info.add_child(nm)
		var pk := Label.new()
		pk.text = "效果：%s\n需求：%d 金币 · %s" % [str(def["perk"]), price, _cost_text(cost)]
		pk.add_theme_font_size_override("font_size", 12)
		pk.add_theme_color_override("font_color", Color(0.42, 0.28, 0.16, 1.0))
		info.add_child(pk)
		row.add_child(info)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(124, 40)
		btn.text = "已建成" if built else "建造"
		btn.disabled = built or not _can_afford_cost(price, cost)
		btn.pressed.connect(func() -> void:
			GameState.build_farm_building(bid)
			_refresh()
		)
		row.add_child(btn)
		_body.add_child(UiThemeHelper.wrap_row_card(row, 14, 10))


func _build_furniture_tab() -> void:
	if GameState.has_cc_unlock("deluxe_valley"):
		var disc := Label.new()
		disc.add_theme_font_size_override("font_size", 13)
		disc.add_theme_color_override("font_color", Color(0.18, 0.48, 0.20, 1.0))
		disc.text = "★ 已激活社区中心金库室祝福：全系家具享受 8 折优惠！"
		_body.add_child(disc)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	_body.add_child(grid)
	for raw in GameState.FURNITURE_CATALOG:
		var entry: Dictionary = raw
		var iid := str(entry["id"])
		var price := GameState.get_furniture_price(iid)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.custom_minimum_size = Vector2(360, 58)
		var ip := GameState.get_item_icon(iid)
		if not ip.is_empty() and ResourceLoader.exists(ip):
			var ic := TextureRect.new()
			ic.texture = load(ip) as Texture2D
			ic.custom_minimum_size = Vector2(38, 38)
			ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			row.add_child(ic)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var nm := Label.new()
		nm.text = "%s（持有 ×%d）" % [str(GameState.ITEM_NAMES.get(iid, iid)), GameState.get_item_count(iid)]
		nm.add_theme_font_size_override("font_size", 14)
		nm.add_theme_color_override("font_color", Color(0.24, 0.14, 0.06, 1.0))
		info.add_child(nm)
		var ds := Label.new()
		ds.text = str(entry["desc"])
		ds.add_theme_font_size_override("font_size", 11)
		ds.add_theme_color_override("font_color", Color(0.46, 0.30, 0.18, 1.0))
		info.add_child(ds)
		row.add_child(info)
		var buy := Button.new()
		buy.custom_minimum_size = Vector2(92, 36)
		buy.text = "%dG 购买" % price
		buy.disabled = GameState.coins < price
		buy.pressed.connect(func() -> void:
			GameState.buy_furniture(iid)
			_refresh()
		)
		row.add_child(buy)
		grid.add_child(UiThemeHelper.wrap_row_card(row, 10, 8))
