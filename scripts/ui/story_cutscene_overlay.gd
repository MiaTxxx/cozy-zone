class_name StoryCutsceneOverlay
extends CanvasLayer

signal finished(cutscene_id: String)

const CUTSCENES := {
	"spring_eaves_meal": {
		"cg": "res://assets/sprites/cutscenes/story_spring_eaves_meal.png",
		"title": "第一章 · 屋檐下第一顿饭",
		"bgm": "spring",
		"mood": "petals",
		"open_photo_after": false,
	},
	"summer_lanterns": {
		"cg": "res://assets/sprites/cutscenes/story_summer_lanterns.png",
		"title": "第二章 · 雨停以后的镜湖河灯",
		"bgm": "summer",
		"mood": "fireflies",
		"open_photo_after": false,
	},
	"autumn_harvest": {
		"cg": "res://assets/sprites/cutscenes/story_autumn_harvest_crates.png",
		"title": "第三章 · 把名字写在箱子上",
		"bgm": "autumn",
		"mood": "leaves",
		"open_photo_after": false,
	},
	"winter_trial_train": {
		"cg": "res://assets/sprites/cutscenes/story_winter_trial_train.png",
		"title": "第四章 · 这一站有人接",
		"bgm": "winter",
		"mood": "snow",
		"open_photo_after": true,
	},
	"wenjing_starlight": {
		"cg": "res://assets/sprites/cutscenes/story_wenjing_starlight.png",
		"title": "星光山丘 · 写给文静的那一页",
		"bgm": "winter",
		"mood": "fireflies",
		"open_photo_after": false,
		"open_wenjing_epilogue_after": true,
	},
}

var _cutscene_id: String = ""
var _lines: Array[String] = []
var _line_idx: int = 0
var _typed_chars: float = 0.0
var _typing_done: bool = false
var _elapsed: float = 0.0
var _open_photo_after: bool = false
var _open_wenjing_epilogue_after: bool = false
var _closing: bool = false
var _paused_world: bool = false
var _tree: SceneTree = null

var _cg_rect: TextureRect = null
var _title_lbl: Label = null
var _body_lbl: Label = null
var _hint_lbl: Label = null
var _skip_btn: Button = null
var _particles: Array[Dictionary] = []
var _fx_layer: Control = null


static func get_cutscene_meta(cutscene_id: String) -> Dictionary:
	return (CUTSCENES.get(cutscene_id, {}) as Dictionary).duplicate(true)


static func get_rendered_lines(cutscene_id: String, gs: Node = null) -> Array[String]:
	var g: Node = gs if gs != null else GameState
	var pf: Dictionary = g.public_facilities if "public_facilities" in g else {}
	var out: Array[String] = []
	match cutscene_id:
		"spring_eaves_meal":
			var bench_style := str(pf.get("station_bench_style", ""))
			var bench_line := "几张矮凳和那张修稳的长凳拼在一块儿，樱花瓣缓缓落进热汤里。"
			if bench_style == "wood_repair":
				bench_line = "阿木补好新木接缝的长凳稳稳靠在屋檐边，樱花瓣缓缓落进热汤里。"
			elif bench_style == "mei_bench":
				bench_line = "梅婶借来的碎花布坐垫被春阳晒得暖暖的，大家挨着坐下喝着热汤。"
			out.append("风轻轻掠过林间小站屋檐，这是微风山谷重聚后的第一顿长桌小饭。")
			out.append(bench_line)
			out.append("没有人催着赶路，大家都把碗放慢了一点，只为多坐这一会儿。")
		"summer_lanterns":
			var first_rep := str(pf.get("summer_first_repair", "drainage_first"))
			var rep_line := "排水渠畅通、屋檐不再漏雨，镜湖浅滩在雨后晴夜显得格外清亮。"
			if first_rep == "eaves_first":
				rep_line = "先修好的旧屋檐护住了等车的人，如今雨水也顺着石渠稳稳流回镜湖。"
			var guest := str(pf.get("summer_lantern_guest", ""))
			var guest_map := {"zhoubo": "周伯", "ahe": "阿禾", "liushu": "柳叔"}
			var g_name := str(guest_map.get(guest, "大家"))
			out.append("夏夜的风吹散了雨汽，流萤在芦苇荡上闪烁。")
			out.append(rep_line)
			out.append("你替%s放下的那盏河灯慢慢漂向湖心，把今天想做的事照得清清楚楚。" % g_name)
		"autumn_harvest":
			var mode := str(pf.get("autumn_delivery_mode", ""))
			var mode_line := "每一只丰收木箱角上，都多了工整的手写生产者名牌。"
			if mode == "reduce_order":
				mode_line = "数量不多、品质稳当，每只木箱角上都写着认真种下它的人的名字。"
			elif mode == "artisan_substitute":
				mode_line = "鲜菜与果酱并排摆在风车集市，每只木箱都写着山谷大伙儿的名字。"
			elif mode == "defer_shipment":
				mode_line = "不用熬夜抢收也能把味道守住，大家亲手把自己的名字贴上了木箱。"
			out.append("金黄的枫叶落在风车集市石板上，丰收祭如约开场。")
			out.append(mode_line)
			out.append("城里的客人第一次记住，这些好味道来自哪片土地、哪双手。")
		"winter_trial_train":
			var choice := str(g.get_story_event_state("winter_c4_04_trial_train_finale").get("choice", ""))
			out.append("雪夜的汽笛声穿过松林，久违的试行蒸汽班车亮着暖黄车灯缓缓靠站。")
			if choice == "stay_greet_next":
				out.append("你留在站台上替周伯挥手送行，准备迎接下一位踏上微风山谷的旅人。")
			else:
				out.append("周伯第一次提着小包袱以乘客身份登车，而你坐在他身旁一起看窗外的雪山。")
			out.append("有人安心出发，也有人愿意回来——这一站，往后一直有人接着呢。")
		"wenjing_starlight":
			out.append("晚风轻拂过星光山丘的草坡，裙摆微微扬起，手心里的桂花珍珠奶茶还留着刚刚好的温度。")
			out.append("山脚下的灯火连成一条温柔的河，让人忽然想起从前并肩走过的长长梧桐树荫，和傍晚微甜的风。")
			out.append("萤火虫绕着木长椅慢慢打转，她弯起眼睛笑着说：且行且珍惜。")
			out.append("整座微风山谷都替这一刻留了一盏灯，把所有没说出口的温柔，悄悄收进了星光里。")
	return out


func _ready() -> void:
	layer = 96
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tree = get_tree()
	_build_ui()


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.06, 0.05, 0.04, 1.0)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg)

	_cg_rect = TextureRect.new()
	_cg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_cg_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_cg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_cg_rect)

	_fx_layer = Control.new()
	_fx_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_fx_layer)

	var title_box := PanelContainer.new()
	title_box.position = Vector2(36, 26)
	var t_sb := StyleBoxFlat.new()
	t_sb.bg_color = Color(0.18, 0.12, 0.08, 0.78)
	t_sb.border_color = Color(0.92, 0.76, 0.46, 0.9)
	t_sb.set_border_width_all(2)
	t_sb.set_corner_radius_all(8)
	t_sb.content_margin_left = 14
	t_sb.content_margin_right = 14
	t_sb.content_margin_top = 6
	t_sb.content_margin_bottom = 6
	title_box.add_theme_stylebox_override("panel", t_sb)
	root.add_child(title_box)

	_title_lbl = Label.new()
	_title_lbl.add_theme_font_size_override("font_size", 20)
	_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.94, 0.78, 1.0))
	title_box.add_child(_title_lbl)

	var skip_btn := Button.new()
	skip_btn.text = "跳过演出 (Esc)"
	skip_btn.anchor_left = 1.0
	skip_btn.anchor_right = 1.0
	skip_btn.anchor_top = 0.0
	skip_btn.anchor_bottom = 0.0
	skip_btn.offset_left = -170.0
	skip_btn.offset_right = -36.0
	skip_btn.offset_top = 26.0
	skip_btn.offset_bottom = 62.0
	skip_btn.custom_minimum_size = Vector2(134, 36)
	skip_btn.pressed.connect(_finish)
	root.add_child(skip_btn)
	_skip_btn = skip_btn

	var cap_box := PanelContainer.new()
	cap_box.anchor_left = 0.08
	cap_box.anchor_right = 0.92
	cap_box.anchor_top = 0.74
	cap_box.anchor_bottom = 0.94
	var c_sb := StyleBoxFlat.new()
	c_sb.bg_color = Color(0.14, 0.10, 0.07, 0.86)
	c_sb.border_color = Color(0.90, 0.74, 0.44, 0.92)
	c_sb.set_border_width_all(2)
	c_sb.set_corner_radius_all(12)
	c_sb.content_margin_left = 24
	c_sb.content_margin_right = 24
	c_sb.content_margin_top = 14
	c_sb.content_margin_bottom = 12
	cap_box.add_theme_stylebox_override("panel", c_sb)
	root.add_child(cap_box)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	cap_box.add_child(vb)

	_body_lbl = Label.new()
	_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var fs_mul := GameState.get_ui_font_scale_factor() if GameState.has_method("get_ui_font_scale_factor") else 1.0
	_body_lbl.add_theme_font_size_override("font_size", int(round(20.0 * fs_mul)))
	_body_lbl.add_theme_color_override("font_color", Color(0.98, 0.94, 0.86, 1.0))
	vb.add_child(_body_lbl)

	_hint_lbl = Label.new()
	_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint_lbl.text = "点击或按 Enter / Space 继续"
	_hint_lbl.add_theme_font_size_override("font_size", 14)
	_hint_lbl.add_theme_color_override("font_color", Color(0.92, 0.80, 0.56, 0.9))
	vb.add_child(_hint_lbl)


func play_cutscene(cutscene_id: String, open_photo_override: Variant = null) -> bool:
	var meta: Dictionary = get_cutscene_meta(cutscene_id)
	if meta.is_empty():
		return false
	_cutscene_id = cutscene_id
	_open_photo_after = bool(meta.get("open_photo_after", false)) if open_photo_override == null else bool(open_photo_override)
	_open_wenjing_epilogue_after = bool(meta.get("open_wenjing_epilogue_after", false))
	_lines = get_rendered_lines(cutscene_id, GameState)
	_line_idx = 0
	_elapsed = 0.0
	_closing = false

	var cg_path := str(meta.get("cg", ""))
	if ResourceLoader.exists(cg_path) and _cg_rect != null:
		_cg_rect.texture = load(cg_path) as Texture2D
	if _title_lbl != null:
		_title_lbl.text = str(meta.get("title", "四季演出"))
	var bgm_id := str(meta.get("bgm", ""))
	if not bgm_id.is_empty() and DisplayServer.get_name() != "headless":
		AudioManager.play_bgm(bgm_id, 0.8)
	_spawn_mood_particles(str(meta.get("mood", "petals")))
	_show_line(0)
	if not NetworkManager.is_multiplayer() and _tree != null and not _tree.paused:
		_paused_world = true
		_tree.paused = true
	return true


func _spawn_mood_particles(mood: String) -> void:
	if _fx_layer == null:
		return
	for ch in _fx_layer.get_children():
		ch.queue_free()
	_particles.clear()
	if GameState.reduce_motion:
		return
	var col := Color(1.0, 0.80, 0.86, 0.78)
	match mood:
		"fireflies":
			col = Color(1.0, 0.94, 0.56, 0.85)
		"leaves":
			col = Color(0.92, 0.54, 0.24, 0.82)
		"snow":
			col = Color(0.96, 0.98, 1.0, 0.88)
	for i in range(18):
		var r := ColorRect.new()
		var sz := 6.0 if mood == "fireflies" else 5.0
		r.size = Vector2(sz, sz)
		r.color = col
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.position = Vector2(randf_range(0.0, 1280.0), randf_range(0.0, 720.0))
		_fx_layer.add_child(r)
		_particles.append({"node": r, "speed_x": randf_range(-18.0, 22.0), "speed_y": randf_range(-6.0, 28.0) if mood != "fireflies" else randf_range(-12.0, 12.0), "phase": randf_range(0.0, TAU)})


func _show_line(idx: int) -> void:
	if idx < 0 or idx >= _lines.size():
		_finish()
		return
	_line_idx = idx
	_body_lbl.text = _lines[idx]
	var cps := GameState.get_dialogue_chars_per_sec() if GameState.has_method("get_dialogue_chars_per_sec") else 42.0
	if cps <= 0.0:
		_body_lbl.visible_characters = -1
		_typing_done = true
	else:
		_typed_chars = 0.0
		_body_lbl.visible_characters = 0
		_typing_done = false
	_hint_lbl.text = ("点击或按 Enter / Space 继续 (%d/%d)" % [idx + 1, _lines.size()]) if idx < _lines.size() - 1 else "点击或按 Enter / Space 结束演出"


func _process(delta: float) -> void:
	if _closing:
		return
	_elapsed += delta
	if _cg_rect != null and not GameState.reduce_motion:
		var k := 1.0 + sin(_elapsed * 0.25) * 0.03 + 0.03
		_cg_rect.pivot_offset = _cg_rect.size * 0.5
		_cg_rect.scale = Vector2(k, k)
	if not _typing_done and _body_lbl != null:
		var cps := GameState.get_dialogue_chars_per_sec() if GameState.has_method("get_dialogue_chars_per_sec") else 42.0
		_typed_chars += maxf(1.0, cps) * delta
		var target := int(_typed_chars)
		if target >= _body_lbl.text.length():
			_body_lbl.visible_characters = -1
			_typing_done = true
		else:
			_body_lbl.visible_characters = target
	for p in _particles:
		var node := p["node"] as ColorRect
		if not is_instance_valid(node):
			continue
		node.position.x = fposmod(node.position.x + float(p["speed_x"]) * delta, 1280.0)
		node.position.y = fposmod(node.position.y + float(p["speed_y"]) * delta, 720.0)


func _advance() -> void:
	if _closing:
		return
	if not _typing_done:
		_body_lbl.visible_characters = -1
		_typing_done = true
		return
	_show_line(_line_idx + 1)


func _finish() -> void:
	if _closing:
		return
	_closing = true
	var cid := _cutscene_id
	var want_photo := _open_photo_after
	var want_wenjing := _open_wenjing_epilogue_after
	if _paused_world:
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false
	finished.emit(cid)
	if want_wenjing and DisplayServer.get_name() != "headless":
		var wm := preload("res://scripts/ui/wenjing_epilogue_modal.gd").new()
		get_tree().root.add_child(wm)
		wm.call("open_modal")
	elif want_photo and DisplayServer.get_name() != "headless":
		var pm := preload("res://scripts/ui/year_photo_modal.gd").new()
		get_tree().root.add_child(pm)
		pm.call("open_modal")
	queue_free()


func _exit_tree() -> void:
	if _paused_world:
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false


func _input(event: InputEvent) -> void:
	if _closing:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause_menu"):
		_finish()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("interact"):
		_advance()
		get_viewport().set_input_as_handled()
	elif event.is_action("move_up") or event.is_action("move_down") or event.is_action("move_left") or event.is_action("move_right"):
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _skip_btn != null and _skip_btn.visible and _skip_btn.get_global_rect().has_point(event.position):
			return
		_advance()
		get_viewport().set_input_as_handled()
