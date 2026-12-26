class_name MinimapWidget
extends PanelContainer

const COMPACT_W := 146.0
const COMPACT_H := 100.0
const EXPAND_W := 420.0
const EXPAND_H := 276.0

var _header_row: HBoxContainer = null
var _title_lbl: Label = null
var _expand_btn: Button = null
var _map_frame: PanelContainer = null
var _draw_area: Control = null
var _legend_lbl: Label = null

var _collapsed: bool = false
var _expanded: bool = false
var _user_hidden: bool = false
var _accum: float = 0.0
var _anim_t: float = 0.0

var _map_tex_cache: Dictionary = {}
var _current_scene: String = ""
var _bounds: Rect2 = Rect2(0, 0, 1280, 720)
var _player_pos: Vector2 = Vector2.ZERO
var _player_facing: Vector2 = Vector2.DOWN
var _npcs: Array[Dictionary] = []
var _portals: Array[Dictionary] = []
var _facilities: Array[Dictionary] = []


func _ready() -> void:
	name = "MinimapWidget"
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_apply_layout()
	_refresh_data()


func _build_ui() -> void:
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.24, 0.16, 0.10, 0.94)
	st.border_color = Color(0.84, 0.64, 0.34, 0.98)
	st.set_border_width_all(2)
	st.set_corner_radius_all(10)
	st.content_margin_left = 7
	st.content_margin_right = 7
	st.content_margin_top = 5
	st.content_margin_bottom = 5
	add_theme_stylebox_override("panel", st)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	add_child(vb)

	_header_row = HBoxContainer.new()
	_header_row.add_theme_constant_override("separation", 4)
	vb.add_child(_header_row)

	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.add_theme_font_size_override("font_size", 12)
	_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.94, 0.78, 1.0))
	_title_lbl.text = "实景小地图"
	_header_row.add_child(_title_lbl)

	_expand_btn = Button.new()
	_expand_btn.focus_mode = Control.FOCUS_NONE
	_expand_btn.custom_minimum_size = Vector2(46, 20)
	_expand_btn.add_theme_font_size_override("font_size", 11)
	_expand_btn.text = "放大"
	var bst := StyleBoxFlat.new()
	bst.bg_color = Color(0.36, 0.24, 0.14, 0.92)
	bst.border_color = Color(0.82, 0.62, 0.32, 0.85)
	bst.set_border_width_all(1)
	bst.set_corner_radius_all(5)
	_expand_btn.add_theme_stylebox_override("normal", bst)
	_expand_btn.add_theme_stylebox_override("hover", bst)
	_expand_btn.add_theme_color_override("font_color", Color(1.0, 0.94, 0.78, 1.0))
	_expand_btn.pressed.connect(toggle_expanded)
	_header_row.add_child(_expand_btn)

	_map_frame = PanelContainer.new()
	_map_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_map_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var fst := StyleBoxFlat.new()
	fst.bg_color = Color(0.11, 0.08, 0.06, 1.0)
	fst.border_color = Color(0.56, 0.38, 0.20, 1.0)
	fst.set_border_width_all(2)
	fst.set_corner_radius_all(6)
	fst.content_margin_left = 2
	fst.content_margin_right = 2
	fst.content_margin_top = 2
	fst.content_margin_bottom = 2
	_map_frame.add_theme_stylebox_override("panel", fst)
	vb.add_child(_map_frame)

	_draw_area = Control.new()
	_draw_area.clip_contents = true
	_draw_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_draw_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_draw_area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_draw_area.draw.connect(_on_draw_map)
	_map_frame.add_child(_draw_area)

	_legend_lbl = Label.new()
	_legend_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_legend_lbl.add_theme_font_size_override("font_size", 10)
	_legend_lbl.add_theme_color_override("font_color", Color(0.90, 0.80, 0.62, 0.94))
	_legend_lbl.text = "▲你  ●村民  ◆出口  [Tab]放大"
	vb.add_child(_legend_lbl)


func _apply_layout() -> void:
	if _collapsed:
		anchor_left = 1.0
		anchor_right = 1.0
		anchor_top = 0.0
		anchor_bottom = 0.0
		offset_left = -126.0
		offset_right = -14.0
		offset_top = 202.0
		offset_bottom = 232.0
		_header_row.visible = true
		_map_frame.visible = false
		_legend_lbl.visible = false
		_expand_btn.text = "展开"
		_title_lbl.text = "小地图"
		return
	if _expanded:
		anchor_left = 0.5
		anchor_right = 0.5
		anchor_top = 0.5
		anchor_bottom = 0.5
		offset_left = -EXPAND_W * 0.5
		offset_right = EXPAND_W * 0.5
		offset_top = -EXPAND_H * 0.5
		offset_bottom = EXPAND_H * 0.5
		_header_row.visible = true
		_map_frame.visible = true
		_legend_lbl.visible = true
		_legend_lbl.add_theme_font_size_override("font_size", 10)
		_legend_lbl.text = "红箭:你 · 金/粉点:村民 · 青标:出口 · [Tab/Esc]收回"
		_title_lbl.add_theme_font_size_override("font_size", 13)
		_expand_btn.text = "收回"
		_refresh_data()
	else:
		anchor_left = 1.0
		anchor_right = 1.0
		anchor_top = 0.0
		anchor_bottom = 0.0
		offset_left = -COMPACT_W - 14.0
		offset_right = -14.0
		offset_top = 202.0
		offset_bottom = 202.0 + COMPACT_H
		_header_row.visible = false
		_map_frame.visible = true
		_legend_lbl.visible = false
		_refresh_data()


func toggle_collapsed() -> void:
	_expanded = false
	_collapsed = not _collapsed
	_apply_layout()


func toggle_expanded() -> void:
	if _collapsed:
		_collapsed = false
		_expanded = false
	else:
		_expanded = not _expanded
	AudioManager.play_sfx("ui_click", 0.96, 1.05, -5.0)
	_apply_layout()


func close_expanded() -> bool:
	if _expanded:
		_expanded = false
		_apply_layout()
		return true
	return false


func is_collapsed() -> bool:
	return _collapsed


func is_expanded() -> bool:
	return _expanded


func toggle_hidden() -> void:
	_user_hidden = not _user_hidden
	if _user_hidden:
		_expanded = false
	visible = not _user_hidden
	AudioManager.play_sfx("ui_click", 0.96, 1.04, -5.0)
	if not _user_hidden:
		_apply_layout()


func is_user_hidden() -> bool:
	return _user_hidden


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not _collapsed:
			toggle_expanded()
			accept_event()


func _get_map_texture(scene_id: String) -> Texture2D:
	if _map_tex_cache.has(scene_id):
		return _map_tex_cache[scene_id] as Texture2D
	var res_path := "res://assets/maps/%s.png" % scene_id
	var tex: Texture2D = null
	if ResourceLoader.exists(res_path):
		tex = load(res_path) as Texture2D
	if tex == null:
		var abs_path := ProjectSettings.globalize_path(res_path)
		if FileAccess.file_exists(abs_path):
			var img := Image.load_from_file(abs_path)
			if img != null and not img.is_empty():
				tex = ImageTexture.create_from_image(img)
	_map_tex_cache[scene_id] = tex
	return tex


func _process(delta: float) -> void:
	if _collapsed or not visible:
		return
	_anim_t += delta
	_accum += delta
	if _accum >= 0.14:
		_accum = 0.0
		_refresh_data()
	elif _draw_area != null:
		_draw_area.queue_redraw()


func _refresh_data() -> void:
	_current_scene = GameState.current_scene_id
	var title := SceneManager.get_scene_title(_current_scene)
	_title_lbl.text = ("区域实景地图 · %s" % title) if _expanded else title

	var tree := get_tree()
	if tree == null:
		return
	var players := tree.get_nodes_in_group("player")
	if players.is_empty():
		return
	var p := players[0] as Node2D
	if p == null:
		return
	_player_pos = p.global_position
	var fv: Variant = p.get("facing")
	if typeof(fv) == TYPE_VECTOR2 and (fv as Vector2).length_squared() > 0.01:
		_player_facing = (fv as Vector2).normalized()

	var ysort := p.get_parent()
	if ysort != null and ysort.get_parent() != null:
		var root_world := ysort.get_parent()
		_resolve_world_bounds(root_world, p)

		_npcs.clear()
		_facilities.clear()
		for ch in ysort.get_children():
			if not (ch is Node2D) or not (ch as Node2D).visible:
				continue
			var n2 := ch as Node2D
			if n2 == p:
				continue
			if n2.is_in_group("giftable_npcs") or n2.is_in_group("sunnyside_actors") or n2.has_method("get_npc_id"):
				var nid := str(n2.call("get_npc_id")) if n2.has_method("get_npc_id") else str(n2.name)
				var is_comp := (nid == "companion" or "Companion" in str(n2.name))
				var nlabel := GameState.get_companion_name() if is_comp else GameState.get_npc_name(nid)
				_npcs.append({"pos": n2.global_position, "name": nlabel, "is_comp": is_comp})
			elif n2.get("facility_story_id") != null:
				var fid := str(n2.get("facility_story_id"))
				var flabel := _facility_short_name(fid)
				if not flabel.is_empty():
					_facilities.append({"pos": n2.global_position, "id": fid, "label": flabel})

		_portals.clear()
		for gnode in root_world.get_children():
			if gnode.name == "Portals" or "Portal" in gnode.name:
				var pts := gnode.get_children() if gnode.name == "Portals" else [gnode]
				for pt in pts:
					if pt is Node2D:
						var tid := str(pt.get("target_scene_id")) if pt.get("target_scene_id") != null else ""
						var dname := SceneManager.get_scene_title(tid) if not tid.is_empty() else "出口"
						_portals.append({"pos": (pt as Node2D).global_position, "label": _short_zone(dname)})

	if _draw_area != null:
		_draw_area.queue_redraw()


func _resolve_world_bounds(root_world: Node, p: Node2D) -> void:
	for bg_name in ["Background", "TerrainArt", "MapBg"]:
		var bg := root_world.get_node_or_null(bg_name) as Control
		if bg != null and bg.size.x > 64.0 and bg.size.y > 64.0:
			_bounds = Rect2(bg.position, bg.size)
			return
	var cam := p.get_node_or_null("Camera2D") as Camera2D
	if cam != null and cam.limit_right > cam.limit_left and cam.limit_bottom > cam.limit_top:
		_bounds = Rect2(cam.limit_left, cam.limit_top, cam.limit_right - cam.limit_left, cam.limit_bottom - cam.limit_top)
		return
	var tex := _get_map_texture(_current_scene)
	if tex != null:
		_bounds = Rect2(Vector2.ZERO, tex.get_size())


func _facility_short_name(fid: String) -> String:
	match fid:
		"facility_mailbox":
			return "信箱"
		"facility_community_center":
			return "礼堂"
		"facility_minecart":
			return "矿车"
		"facility_seed_shop":
			return "种子"
		"facility_anvil":
			return "铁匠"
		"facility_quest_board":
			return "委托"
		"facility_festival_stall":
			return "祭典"
		"facility_shipping_crate":
			return "出货"
	return ""


func _short_zone(title: String) -> String:
	if title.length() <= 4:
		return title
	return title.right(2) if title.ends_with("湖") or title.ends_with("林") or title.ends_with("镇") or title.ends_with("场") or title.ends_with("洞") else title.left(4)


func _compute_map_rect() -> Rect2:
	var sz := _draw_area.size
	var aspect := maxf(0.25, _bounds.size.x / maxf(1.0, _bounds.size.y))
	var draw_w := sz.x
	var draw_h := draw_w / aspect
	if draw_h > sz.y:
		draw_h = sz.y
		draw_w = draw_h * aspect
	return Rect2((sz.x - draw_w) * 0.5, (sz.y - draw_h) * 0.5, draw_w, draw_h)


func _world_to_map(world_pos: Vector2, map_rect: Rect2) -> Vector2:
	var nx := clampf((world_pos.x - _bounds.position.x) / maxf(1.0, _bounds.size.x), 0.0, 1.0)
	var ny := clampf((world_pos.y - _bounds.position.y) / maxf(1.0, _bounds.size.y), 0.0, 1.0)
	return map_rect.position + Vector2(nx * map_rect.size.x, ny * map_rect.size.y)


func _on_draw_map() -> void:
	var sz := _draw_area.size
	_draw_area.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.11, 0.09, 0.07, 1.0))

	var map_rect := _compute_map_rect()
	var tex := _get_map_texture(_current_scene)
	if tex != null:
		_draw_area.draw_texture_rect(tex, map_rect, false, Color(0.96, 0.94, 0.90, 1.0))
	else:
		_draw_area.draw_rect(map_rect, Color(0.22, 0.34, 0.22, 1.0))
	# Crisp parchment-gold inner frame border
	_draw_area.draw_rect(map_rect, Color(0.92, 0.78, 0.48, 0.55), false, 1.0)

	var font := ThemeDB.fallback_font
	var unread_mail := GameState.get_unread_mail_count()

	# Facilities (distinct sky-blue / pulsing crimson-gold mailbox markers)
	for fac in _facilities:
		var fp := _world_to_map(fac["pos"] as Vector2, map_rect)
		var is_mb := (str(fac["id"]) == "facility_mailbox")
		if is_mb and unread_mail > 0:
			var pr := 5.0 + 3.0 * absf(sin(_anim_t * 4.0))
			_draw_area.draw_circle(fp, pr, Color(1.0, 0.32, 0.26, 0.45))
			_draw_area.draw_rect(Rect2(fp - Vector2(3.5, 3.0), Vector2(7, 6)), Color(1.0, 0.94, 0.62, 1.0))
			_draw_area.draw_rect(Rect2(fp - Vector2(3.5, 3.0), Vector2(7, 6)), Color(0.55, 0.14, 0.10, 1.0), false, 1.2)
		else:
			var r := 4.5 if _expanded else 3.0
			_draw_area.draw_rect(Rect2(fp - Vector2(r, r), Vector2(r * 2.0, r * 2.0)), Color(0.32, 0.74, 0.96, 0.95))
			_draw_area.draw_rect(Rect2(fp - Vector2(r, r), Vector2(r * 2.0, r * 2.0)), Color(0.10, 0.18, 0.26, 1.0), false, 1.0)
		if _expanded and font != null:
			_draw_label_pill(font, fp + Vector2(0, -13), str(fac["label"]), 10, Color(0.12, 0.20, 0.28, 0.84), Color(0.86, 0.96, 1.0, 1.0))

	# Portals (crisp emerald diamond pins + short destination pills)
	for pt in _portals:
		var pp := _world_to_map(pt["pos"] as Vector2, map_rect)
		var dr := 5.5 if _expanded else 3.8
		var dpts := PackedVector2Array([
			pp + Vector2(0, -dr), pp + Vector2(dr, 0), pp + Vector2(0, dr), pp + Vector2(-dr, 0),
		])
		_draw_area.draw_colored_polygon(dpts, Color(0.24, 0.90, 0.62, 0.98))
		_draw_area.draw_polyline(PackedVector2Array([dpts[0], dpts[1], dpts[2], dpts[3], dpts[0]]), Color(0.08, 0.24, 0.16, 1.0), 1.2, true)
		if _expanded and font != null:
			var lx := clampf(pp.x, map_rect.position.x + 28.0, map_rect.end.x - 28.0)
			var ly := clampf(pp.y - 14.0, map_rect.position.y + 12.0, map_rect.end.y - 10.0)
			_draw_label_pill(font, Vector2(lx, ly), str(pt["label"]), 10, Color(0.08, 0.28, 0.18, 0.88), Color(0.86, 1.0, 0.90, 1.0))

	# NPCs (gold / sakura-pink bordered pins)
	for npc in _npcs:
		var np := _world_to_map(npc["pos"] as Vector2, map_rect)
		var is_c := bool(npc["is_comp"])
		var fill := Color(1.0, 0.56, 0.72, 1.0) if is_c else Color(1.0, 0.84, 0.28, 1.0)
		var nr := 5.0 if _expanded else 3.4
		_draw_area.draw_circle(np, nr + 1.2, Color(0.22, 0.12, 0.06, 0.95))
		_draw_area.draw_circle(np, nr, fill)
		if _expanded and font != null:
			_draw_label_pill(font, np + Vector2(0, 14), str(npc["name"]), 10, Color(0.22, 0.14, 0.08, 0.84), Color(1.0, 0.95, 0.82, 1.0))

	# Player directional radar chevron
	var plp := _world_to_map(_player_pos, map_rect)
	var pulse := fmod(_anim_t * 1.1, 1.0)
	_draw_area.draw_circle(plp, 5.0 + pulse * (14.0 if _expanded else 9.0), Color(1.0, 0.36, 0.28, (1.0 - pulse) * 0.42))
	var fwd := _player_facing
	var right := Vector2(-fwd.y, fwd.x)
	var sz_a := 8.5 if _expanded else 6.0
	var tri := PackedVector2Array([
		plp + fwd * sz_a,
		plp - fwd * (sz_a * 0.55) + right * (sz_a * 0.65),
		plp - fwd * (sz_a * 0.20),
		plp - fwd * (sz_a * 0.55) - right * (sz_a * 0.65),
	])
	_draw_area.draw_colored_polygon(tri, Color(0.96, 0.24, 0.20, 1.0))
	var outline := PackedVector2Array([tri[0], tri[1], tri[2], tri[3], tri[0]])
	_draw_area.draw_polyline(outline, Color(1.0, 1.0, 1.0, 1.0), 1.5, true)

	# Compass "N" badge in top-right corner of map + compact translucent tags
	if font != null:
		var comp_pos := Vector2(map_rect.end.x - 10.0, map_rect.position.y + 10.0)
		_draw_area.draw_circle(comp_pos, 7.5, Color(0.16, 0.11, 0.07, 0.82))
		_draw_area.draw_circle(comp_pos, 7.5, Color(0.90, 0.74, 0.42, 0.78), false, 1.0)
		_draw_area.draw_string(font, comp_pos + Vector2(-3.5, 3.5), "N", HORIZONTAL_ALIGNMENT_CENTER, 7, 9, Color(1.0, 0.94, 0.76, 1.0))
		if not _expanded:
			var sc_title := SceneManager.get_scene_title(_current_scene)
			var tsz := font.get_string_size(sc_title, HORIZONTAL_ALIGNMENT_LEFT, -1, 9)
			var tr := Rect2(map_rect.position + Vector2(3, 3), Vector2(tsz.x + 6, 13))
			_draw_area.draw_rect(tr, Color(0.12, 0.08, 0.05, 0.72))
			_draw_area.draw_string(font, tr.position + Vector2(3, 10), sc_title, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(1.0, 0.94, 0.78, 0.96))
			var tab_r := Rect2(map_rect.end - Vector2(36, 15), Vector2(33, 12))
			_draw_area.draw_rect(tab_r, Color(0.12, 0.08, 0.05, 0.72))
			_draw_area.draw_string(font, tab_r.position + Vector2(3, 9), "Tab隐", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.98, 0.86, 0.56, 0.96))


func _draw_label_pill(font: Font, center: Vector2, text: String, font_size: int, bg: Color, fg: Color) -> void:
	var tsz := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var rect := Rect2(center - Vector2(tsz.x * 0.5 + 4.0, tsz.y * 0.5 + 2.0), Vector2(tsz.x + 8.0, tsz.y + 4.0))
	_draw_area.draw_rect(rect, bg)
	_draw_area.draw_string(font, Vector2(rect.position.x + 4.0, rect.end.y - 3.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, fg)
