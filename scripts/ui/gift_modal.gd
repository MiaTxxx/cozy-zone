extends CanvasLayer

signal gift_given(result: Dictionary)

var _npc_node: Node = null
var _npc_id: String = ""
var _paused_world: bool = false
var _modal_open: bool = false
var _tree: SceneTree = null

var _portrait: TextureRect = null
var _title_lbl: Label = null
var _sub_lbl: Label = null
var _loved_lbl: Label = null
var _grid: GridContainer = null
var _reaction_lbl: Label = null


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
	panel.offset_left = -360.0
	panel.offset_right = 360.0
	panel.offset_top = -255.0
	panel.offset_bottom = 255.0
	var pst := StyleBoxFlat.new()
	pst.bg_color = Color(0.98, 0.94, 0.85, 1.0)
	pst.border_color = Color(0.48, 0.28, 0.14, 1.0)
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

	# Header with portrait, NPC info, close button
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	vbox.add_child(header)

	var p_frame := PanelContainer.new()
	var pfs := StyleBoxFlat.new()
	pfs.bg_color = Color(0.93, 0.85, 0.72, 1.0)
	pfs.border_color = Color(0.58, 0.38, 0.20, 1.0)
	pfs.set_border_width_all(2)
	pfs.set_corner_radius_all(8)
	for s in ["left", "right", "top", "bottom"]:
		pfs.set("content_margin_" + s, 4)
	p_frame.add_theme_stylebox_override("panel", pfs)
	_portrait = TextureRect.new()
	_portrait.custom_minimum_size = Vector2(56, 56)
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	p_frame.add_child(_portrait)
	header.add_child(p_frame)

	var info_col := VBoxContainer.new()
	info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_col.add_theme_constant_override("separation", 2)
	_title_lbl = Label.new()
	_title_lbl.add_theme_font_size_override("font_size", 20)
	_title_lbl.add_theme_color_override("font_color", Color(0.24, 0.13, 0.06, 1.0))
	info_col.add_child(_title_lbl)
	_sub_lbl = Label.new()
	_sub_lbl.add_theme_font_size_override("font_size", 13)
	_sub_lbl.add_theme_color_override("font_color", Color(0.68, 0.18, 0.22, 1.0))
	info_col.add_child(_sub_lbl)
	_loved_lbl = Label.new()
	_loved_lbl.add_theme_font_size_override("font_size", 12)
	_loved_lbl.add_theme_color_override("font_color", Color(0.42, 0.26, 0.14, 1.0))
	info_col.add_child(_loved_lbl)
	header.add_child(info_col)

	var close_btn := Button.new()
	close_btn.text = "关闭"
	close_btn.custom_minimum_size = Vector2(78, 34)
	close_btn.pressed.connect(_close)
	header.add_child(close_btn)

	# Giftable items scroll grid
	var card := PanelContainer.new()
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var cs := StyleBoxFlat.new()
	cs.bg_color = Color(0.95, 0.89, 0.77, 1.0)
	cs.border_color = Color(0.62, 0.44, 0.26, 0.9)
	cs.set_border_width_all(2)
	cs.set_corner_radius_all(8)
	for s in ["left", "right", "top", "bottom"]:
		cs.set("content_margin_" + s, 10)
	card.add_theme_stylebox_override("panel", cs)
	vbox.add_child(card)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_child(scroll)

	_grid = GridContainer.new()
	_grid.columns = 3
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(_grid)

	# Reaction footer
	var rcard := PanelContainer.new()
	var rs := StyleBoxFlat.new()
	rs.bg_color = Color(1.0, 0.97, 0.90, 1.0)
	rs.border_color = Color(0.72, 0.52, 0.30, 1.0)
	rs.set_border_width_all(1)
	rs.set_corner_radius_all(6)
	rs.content_margin_left = 12
	rs.content_margin_right = 12
	rs.content_margin_top = 8
	rs.content_margin_bottom = 8
	rcard.add_theme_stylebox_override("panel", rs)
	_reaction_lbl = Label.new()
	_reaction_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_reaction_lbl.add_theme_font_size_override("font_size", 14)
	_reaction_lbl.add_theme_color_override("font_color", Color(0.30, 0.18, 0.08, 1.0))
	_reaction_lbl.text = "点击任意物品送出礼物。最爱礼物 +80，喜欢 +45，生日当天 ×3！"
	rcard.add_child(_reaction_lbl)
	vbox.add_child(rcard)


func _portrait_path(npc_id: String) -> String:
	match npc_id:
		"companion":
			return "res://assets/sprites/characters/girl_portrait.png" if GameState.player_gender == "boy" else "res://assets/sprites/characters/boy_portrait.png"
		"city_grocer":
			return "res://assets/sprites/city/city_grocer_portrait.png"
		"city_courier":
			return "res://assets/sprites/city/city_courier_portrait.png"
		"yeti":
			return "res://assets/sprites/ski/ski_yeti_portrait.png"
		_:
			return "res://assets/sprites/characters/%s_portrait.png" % npc_id


func open_for_npc(npc_node: Node, npc_id: String) -> void:
	if visible:
		return
	if get_tree().paused or GameState.has_open_modal():
		queue_free()
		return
	_npc_node = npc_node
	_npc_id = npc_id
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open("GiftModal", true)
		_modal_open = true
	else:
		_paused_world = true
		get_tree().paused = true
	_refresh()
	AudioManager.play_sfx("dialogue_open", 1.0, 1.06, -3.0)


func _close() -> void:
	if not visible:
		return
	visible = false
	if _modal_open:
		_modal_open = false
		GameState.set_modal_open("GiftModal", false)
	if _paused_world:
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false
	AudioManager.play_sfx("ui_cancel")
	queue_free()


func _exit_tree() -> void:
	if _modal_open:
		_modal_open = false
		GameState.set_modal_open("GiftModal", false)
	if _paused_world:
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false


func _refresh() -> void:
	var nm := GameState.get_npc_name(_npc_id)
	var hearts := GameState.get_npc_hearts(_npc_id)
	var bday := "  🎂 今日生日 ×3！" if GameState.is_npc_birthday(_npc_id) else ""
	var gifted := "  [今日已送]" if not GameState.can_gift_npc(_npc_id) else ""
	_title_lbl.text = "赠送礼物 · %s%s%s" % [nm, bday, gifted]
	var status := ""
	if _npc_id == "companion":
		if GameState.companion_married:
			status = " · 💍 相守伴侣"
		elif GameState.companion_dating:
			status = " · 💕 恋人"
	_sub_lbl.text = "%s%s  (%d/2500)%s" % ["♥".repeat(clampi(hearts, 0, 10)), "♡".repeat(clampi(10 - hearts, 0, 10)), GameState.get_npc_friendship(_npc_id), status]
	var loved_names: Array[String] = []
	for lid in GameState.get_discovered_loved_gifts(_npc_id):
		loved_names.append(str(GameState.ITEM_NAMES.get(str(lid), str(lid))))
	_loved_lbl.text = "已知最爱：" + ("、".join(loved_names) if not loved_names.is_empty() else "???（送礼或阅读来信探索）")
	var pp := _portrait_path(_npc_id)
	if ResourceLoader.exists(pp):
		_portrait.texture = load(pp) as Texture2D

	for ch in _grid.get_children():
		_grid.remove_child(ch)
		ch.queue_free()

	var items: Array[Dictionary] = []
	var loved_list: Array = GameState.NPC_LOVED_GIFTS.get(_npc_id, [])
	var disliked_list: Array = GameState.NPC_DISLIKED_GIFTS.get(_npc_id, [])
	for raw_id in GameState.inventory.keys():
		var iid := str(raw_id)
		var cnt := GameState.get_item_count(iid)
		if cnt <= 0:
			continue
		if iid.ends_with("_seed") or (iid in GameState.MACHINE_ITEMS) or (iid in GameState.EQUIPMENT_DEFS.keys()):
			continue
		var is_romance := (_npc_id == "companion" and iid in ["flower_bouquet", "starlight_ring"])
		var rank := 0
		var badge := ""
		if is_romance:
			rank = 0
			badge = "♥定情"
		elif iid in loved_list:
			rank = 1
			badge = "★最爱"
		elif iid in disliked_list:
			rank = 4
			badge = "略拒"
		elif iid in GameState.GIFT_CANDIDATES or GameState.ENERGY_FOOD_RESTORE.has(iid) or GameState.FARM_CROPS.has(iid) or GameState.FISH_CATALOG.has(iid):
			rank = 2
			badge = "喜欢"
		else:
			rank = 3
			badge = "普通"
		items.append({"id": iid, "count": cnt, "rank": rank, "badge": badge, "romance": is_romance})

	items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["rank"]) != int(b["rank"]):
			return int(a["rank"]) < int(b["rank"])
		return str(a["id"]) < str(b["id"])
	)

	if items.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "行囊里暂时没有适合赠送的物品（野花、作物、料理、矿石或定情信物都可以）。"
		empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_lbl.custom_minimum_size = Vector2(620, 40)
		empty_lbl.add_theme_color_override("font_color", Color(0.45, 0.30, 0.18, 1.0))
		_grid.add_child(empty_lbl)
		return

	var already_gifted := not GameState.can_gift_npc(_npc_id)
	for entry in items:
		var iid := str(entry["id"])
		var cnt := int(entry["count"])
		var badge := str(entry["badge"])
		var is_romance := bool(entry["romance"])
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(210, 56)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.expand_icon = true
		var ip := GameState.get_item_icon(iid)
		if not ip.is_empty() and ResourceLoader.exists(ip):
			btn.icon = load(ip) as Texture2D
		btn.add_theme_constant_override("icon_max_width", 30)
		btn.add_theme_constant_override("h_separation", 8)
		btn.add_theme_font_size_override("font_size", 12)
		var st := StyleBoxFlat.new()
		st.bg_color = Color(1.0, 0.94, 0.94, 1.0) if is_romance else (Color(1.0, 0.96, 0.84, 1.0) if int(entry["rank"]) == 1 else Color(1.0, 0.98, 0.92, 1.0))
		st.border_color = Color(0.84, 0.28, 0.40, 1.0) if is_romance else (Color(0.86, 0.56, 0.16, 1.0) if int(entry["rank"]) == 1 else Color(0.64, 0.46, 0.28, 0.9))
		st.set_border_width_all(2)
		st.set_corner_radius_all(6)
		st.content_margin_left = 8
		st.content_margin_right = 8
		btn.add_theme_stylebox_override("normal", st)
		btn.add_theme_stylebox_override("hover", st)
		btn.add_theme_stylebox_override("focus", st)
		btn.add_theme_stylebox_override("pressed", st)
		var st_dis := st.duplicate() as StyleBoxFlat
		st_dis.bg_color = Color(0.90, 0.85, 0.76, 0.90)
		st_dis.border_color = Color(0.68, 0.58, 0.46, 0.75)
		btn.add_theme_stylebox_override("disabled", st_dis)
		btn.add_theme_color_override("font_color", Color(0.24, 0.14, 0.08, 1.0))
		btn.add_theme_color_override("font_hover_color", Color(0.16, 0.08, 0.02, 1.0))
		btn.add_theme_color_override("font_disabled_color", Color(0.48, 0.38, 0.28, 0.90))
		btn.text = "%s ×%d\n[%s]" % [str(GameState.ITEM_NAMES.get(iid, iid)), cnt, badge]
		btn.disabled = already_gifted and not is_romance
		btn.pressed.connect(_on_pick_item.bind(iid))
		_grid.add_child(btn)


func _on_pick_item(item_id: String) -> void:
	var res: Dictionary = {}
	if _npc_node != null and is_instance_valid(_npc_node) and _npc_node.has_method("receive_gift"):
		res = _npc_node.call("receive_gift", item_id)
	else:
		res = GameState.give_gift(_npc_id, GameState.get_npc_name(_npc_id), item_id)
	gift_given.emit(res)
	var line := str(res.get("line", ""))
	if bool(res.get("ok", false)):
		var pts := int(res.get("points", 0))
		var p_txt := "+%d" % pts if pts >= 0 else "%d" % pts
		_reaction_lbl.text = "%s：「%s」（友情 %s）" % [GameState.get_npc_name(_npc_id), line, p_txt]
		_reaction_lbl.add_theme_color_override("font_color", Color(0.18, 0.42, 0.20, 1.0) if pts >= 0 else Color(0.58, 0.24, 0.16, 1.0))
		if str(res.get("romance", "")) == "married":
			_close()
			DialogueManager.start_story("companion_wedding")
			return
	else:
		_reaction_lbl.text = line if not line.is_empty() else "今天已经送过礼物了，明天再来吧。"
		_reaction_lbl.add_theme_color_override("font_color", Color(0.58, 0.24, 0.16, 1.0))
	_refresh()
