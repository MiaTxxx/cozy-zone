class_name IntroCutscene
extends CanvasLayer

signal finished

const ACTS := [
	{
		"cg": "res://assets/sprites/cutscenes/intro_stardew_grandpa.png",
		"title": "序 · 炉火旁的嘱托",
		"bgm": "cottage",
		"fx": "fireplace",
		"zoom_from": 1.05,
		"zoom_to": 1.15,
		"pan_from": Vector2(0.01, 0.01),
		"pan_to": Vector2(-0.02, -0.01),
		"beats": [
			{"speaker": "外公", "portrait": "", "text": "“{player_name}，乖孩子，再靠近一点……这只封着红火漆的橡木信封，是外公留给你的。”"},
			{"speaker": "外公", "portrait": "", "text": "“记住，现在先别急着拆开它。总有一天，当你被大城市的喧嚣压得喘不过气、觉得风不再温柔的时候……”"},
			{"speaker": "外公", "portrait": "", "text": "“……再亲手拆开它，去寻找真正属于你的那片山谷吧。”"},
		],
	},
	{
		"cg": "",
		"title": "多年以后……",
		"bgm": "cottage",
		"fx": "timeskip",
		"is_timeskip": true,
		"beats": [
			{"speaker": "", "portrait": "", "text": "多年以后……"},
		],
	},
	{
		"cg": "res://assets/sprites/cutscenes/intro_stardew_cubicle.png",
		"title": "第一章 · 灰冷的格子间",
		"bgm": "cottage",
		"fx": "cubicle",
		"zoom_from": 1.05,
		"zoom_to": 1.18,
		"pan_from": Vector2(0.0, 0.0),
		"pan_to": Vector2(-0.025, -0.015),
		"cta_text": "拆开外公的封蜡信封",
		"beats": [
			{"speaker": "{player_name}", "portrait": "player", "text": "……又是凌晨一点。头顶的日光灯管滋滋作响，表格里的数字永远填不完。"},
			{"speaker": "{player_name}", "portrait": "player", "text": "等等，抽屉最深处那道暖暖的光……是外公很多年前交到我手上的那封信！"},
		],
	},
	{
		"cg": "res://assets/sprites/cutscenes/intro_act1_letter.png",
		"title": "外公的亲笔信",
		"bgm": "cottage",
		"fx": "rain_letter",
		"is_letter": true,
		"zoom_from": 1.06,
		"zoom_to": 1.12,
		"pan_from": Vector2(0.0, 0.0),
		"pan_to": Vector2(-0.01, -0.01),
		"cta_text": "收好信纸，收拾行囊出发",
		"letter_body": "亲爱的 {player_name}：\n\n如果你读到这封信，说明你已经受够了冷冰冰的高楼与无休止的催促吧。\n\n我已经把自己在「微风山谷」的老橡树小屋、门前那片安静的田园，还有一本还没写完的《四季手账》都留给了你。\n\n去闻闻刚翻开的泥土香，去认认老站长周伯和院门前的樱花吧。只要土地被温柔对待，它一定会给你全新的答案。\n\n—— 永远爱你的外公",
		"beats": [
			{"speaker": "外公的信", "portrait": "", "text": "你小心翼翼地剥开红火漆，泛黄的信纸上仍带着淡淡的松木香气。"},
		],
	},
	{
		"cg": "res://assets/sprites/cutscenes/intro_act2_train.png",
		"title": "Cozy Zone · 微风山谷",
		"bgm": "meadow",
		"fx": "petals",
		"show_emblem": true,
		"zoom_from": 1.17,
		"zoom_to": 1.04,
		"pan_from": Vector2(-0.03, 0.01),
		"pan_to": Vector2(0.025, -0.01),
		"beats": [
			{"speaker": "旁白", "portrait": "", "text": "第二天清晨，你辞别了灰蒙蒙的城市，乘上了开往微风山谷的春季临时接驳车。"},
			{"speaker": "旁白", "portrait": "", "text": "普通客货班次早已停运，只有这趟接驳车仍沿着石桥驶入花谷——山谷里还有人正等着重新聚在一起。"},
		],
	},
	{
		"cg": "res://assets/sprites/cutscenes/intro_act4_morning.png",
		"title": "晨光 · 橡树小屋门前",
		"bgm": "spring",
		"fx": "sun_dust",
		"zoom_from": 1.14,
		"zoom_to": 1.04,
		"pan_from": Vector2(-0.01, 0.018),
		"pan_to": Vector2(0.015, -0.01),
		"beats": [
			{"speaker": "老站长·周伯", "portrait": "station_master", "text": "哈哈，欢迎回来，{player_name}！外公早就托我把这栋老橡树小屋打扫干净了。"},
			{"speaker": "{companion_name}", "portrait": "companion", "text": "门廊木箱里备好了 100 金币启动积蓄、基础农具和 20 袋春播种子，信箱红旗也竖起来啦——第一封来信正等着你呢！"},
		],
	},
]

const KB_DURATION := 9.0

var _act_idx: int = 0
var _line_idx: int = 0
var _typed_chars: float = 0.0
var _typing_done: bool = false
var _closing: bool = false
var _switching: bool = false
var _anim_t: float = 0.0
var _active_is_a: bool = true
var _kb_t: float = 0.0
var _timeskip_timer: float = 0.0

var _stage: Control = null
var _cg_a: TextureRect = null
var _cg_b: TextureRect = null
var _fx_overlay: Control = null
var _title_box: PanelContainer = null
var _title_lbl: Label = null
var _emblem_lbl: Label = null
var _timeskip_lbl: Label = null

var _letter_card: PanelContainer = null
var _letter_body_lbl: Label = null
var _letter_btn: Button = null

var _dialog_box: PanelContainer = null
var _portrait_frame: PanelContainer = null
var _portrait_rect: TextureRect = null
var _speaker_lbl: Label = null
var _text_lbl: Label = null
var _cta_btn: Button = null
var _next_arrow: Label = null
var _progress_lbl: Label = null
var _act_dots: Array[Panel] = []
var _skip_btn: Button = null
var _fade_rect: ColorRect = null
var _cg_cache: Dictionary = {}


func _ready() -> void:
	layer = 95
	process_mode = Node.PROCESS_MODE_ALWAYS
	_preload_cgs()
	_build_ui()
	_enter_act(0, true)


func _preload_cgs() -> void:
	for act in ACTS:
		var path := str(act.get("cg", ""))
		if not path.is_empty():
			_cg_cache[path] = _load_cg_texture(path)


static func _load_cg_texture(res_path: String) -> Texture2D:
	if ResourceLoader.exists(res_path):
		var tex := load(res_path) as Texture2D
		if tex != null:
			return tex
	var abs_path := ProjectSettings.globalize_path(res_path)
	if FileAccess.file_exists(abs_path):
		var img := Image.load_from_file(abs_path)
		if img != null and not img.is_empty():
			return ImageTexture.create_from_image(img)
	return null


func _resolve_portrait(key: String) -> Texture2D:
	if key.is_empty():
		return null
	var path := ""
	match key:
		"player":
			path = "res://assets/sprites/characters/%s_portrait.png" % GameState.player_gender
		"companion":
			path = "res://assets/sprites/characters/%s_portrait.png" % GameState.get_companion_gender()
		"station_master":
			path = "res://assets/sprites/characters/station_master_portrait.png"
	if not path.is_empty():
		return _load_cg_texture(path)
	return null


func _make_cg_rect() -> TextureRect:
	var tr := TextureRect.new()
	tr.anchor_left = 0.0
	tr.anchor_top = 0.0
	tr.anchor_right = 0.0
	tr.anchor_bottom = 0.0
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)

	var bg_base := ColorRect.new()
	bg_base.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_base.color = Color(0.05, 0.04, 0.03, 1.0)
	bg_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bg_base)

	_stage = Control.new()
	_stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stage.clip_contents = true
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_stage)

	_cg_a = _make_cg_rect()
	_cg_b = _make_cg_rect()
	_cg_b.modulate.a = 0.0
	_stage.add_child(_cg_a)
	_stage.add_child(_cg_b)

	_fx_overlay = Control.new()
	_fx_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fx_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx_overlay.draw.connect(_on_fx_draw)
	root.add_child(_fx_overlay)

	# Centered time-skip title card ("多年以后……")
	_timeskip_lbl = Label.new()
	_timeskip_lbl.set_anchors_preset(Control.PRESET_CENTER)
	_timeskip_lbl.offset_left = -300.0
	_timeskip_lbl.offset_right = 300.0
	_timeskip_lbl.offset_top = -40.0
	_timeskip_lbl.offset_bottom = 40.0
	_timeskip_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_timeskip_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_timeskip_lbl.add_theme_font_size_override("font_size", 42)
	_timeskip_lbl.add_theme_color_override("font_color", Color(0.98, 0.92, 0.78, 1.0))
	_timeskip_lbl.text = "多年以后……"
	_timeskip_lbl.visible = false
	root.add_child(_timeskip_lbl)

	# Train title emblem ("Cozy Zone · 微风山谷")
	_emblem_lbl = Label.new()
	_emblem_lbl.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_emblem_lbl.offset_left = -360.0
	_emblem_lbl.offset_right = 360.0
	_emblem_lbl.offset_top = 86.0
	_emblem_lbl.offset_bottom = 152.0
	_emblem_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_emblem_lbl.add_theme_font_size_override("font_size", 44)
	_emblem_lbl.add_theme_color_override("font_color", Color(1.0, 0.97, 0.84, 1.0))
	_emblem_lbl.add_theme_color_override("font_outline_color", Color(0.28, 0.16, 0.08, 0.92))
	_emblem_lbl.add_theme_constant_override("outline_size", 6)
	_emblem_lbl.text = "Cozy Zone · 微风山谷"
	_emblem_lbl.visible = false
	root.add_child(_emblem_lbl)

	# Top Act pill
	_title_box = PanelContainer.new()
	_title_box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_title_box.offset_left = -210.0
	_title_box.offset_right = 210.0
	_title_box.offset_top = 24.0
	_title_box.offset_bottom = 66.0
	_title_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tst := StyleBoxFlat.new()
	tst.bg_color = Color(0.11, 0.07, 0.05, 0.68)
	tst.border_color = Color(0.94, 0.80, 0.48, 0.82)
	tst.set_border_width_all(1)
	tst.set_corner_radius_all(20)
	_title_box.add_theme_stylebox_override("panel", tst)
	root.add_child(_title_box)

	_title_lbl = Label.new()
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title_lbl.add_theme_font_size_override("font_size", 19)
	_title_lbl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.84, 1.0))
	_title_box.add_child(_title_lbl)

	# Interactive Grandpa Parchment Letter card (Beat 3)
	_letter_card = PanelContainer.new()
	_letter_card.set_anchors_preset(Control.PRESET_CENTER)
	_letter_card.offset_left = -300.0
	_letter_card.offset_right = 300.0
	_letter_card.offset_top = -220.0
	_letter_card.offset_bottom = 220.0
	var lst := StyleBoxFlat.new()
	lst.bg_color = Color(0.98, 0.93, 0.82, 0.97)
	lst.border_color = Color(0.56, 0.36, 0.18, 1.0)
	lst.set_border_width_all(3)
	lst.set_corner_radius_all(12)
	_letter_card.add_theme_stylebox_override("panel", lst)
	_letter_card.visible = false
	root.add_child(_letter_card)

	var lm := MarginContainer.new()
	for s in ["left", "right"]:
		lm.add_theme_constant_override("margin_" + s, 32)
	for s in ["top", "bottom"]:
		lm.add_theme_constant_override("margin_" + s, 26)
	_letter_card.add_child(lm)

	var lvb := VBoxContainer.new()
	lvb.add_theme_constant_override("separation", 14)
	lm.add_child(lvb)

	var seal_lbl := Label.new()
	seal_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	seal_lbl.text = "❖  外公的橡木火漆信  ❖"
	seal_lbl.add_theme_font_size_override("font_size", 19)
	seal_lbl.add_theme_color_override("font_color", Color(0.58, 0.18, 0.14, 1.0))
	lvb.add_child(seal_lbl)

	_letter_body_lbl = Label.new()
	_letter_body_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_letter_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_letter_body_lbl.add_theme_font_size_override("font_size", 17)
	_letter_body_lbl.add_theme_color_override("font_color", Color(0.24, 0.16, 0.09, 1.0))
	lvb.add_child(_letter_body_lbl)

	_letter_btn = Button.new()
	_letter_btn.custom_minimum_size = Vector2(240, 42)
	_letter_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_letter_btn.pressed.connect(advance)
	var btn_gold := _make_gold_button_style()
	_letter_btn.add_theme_stylebox_override("normal", btn_gold)
	_letter_btn.add_theme_stylebox_override("hover", btn_gold)
	_letter_btn.add_theme_color_override("font_color", Color(0.24, 0.12, 0.04, 1.0))
	lvb.add_child(_letter_btn)

	# Dialogue box with optional real character portrait
	_dialog_box = PanelContainer.new()
	_dialog_box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_dialog_box.offset_left = 104.0
	_dialog_box.offset_right = -104.0
	_dialog_box.offset_top = -178.0
	_dialog_box.offset_bottom = -28.0
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.14, 0.09, 0.06, 0.86)
	st.border_color = Color(0.88, 0.72, 0.42, 0.94)
	st.set_border_width_all(2)
	st.set_corner_radius_all(12)
	_dialog_box.add_theme_stylebox_override("panel", st)
	root.add_child(_dialog_box)

	var dm := MarginContainer.new()
	for s in ["left", "right"]:
		dm.add_theme_constant_override("margin_" + s, 22)
	for s in ["top", "bottom"]:
		dm.add_theme_constant_override("margin_" + s, 16)
	_dialog_box.add_child(dm)

	var dhb := HBoxContainer.new()
	dhb.add_theme_constant_override("separation", 18)
	dm.add_child(dhb)

	_portrait_frame = PanelContainer.new()
	_portrait_frame.custom_minimum_size = Vector2(96, 96)
	_portrait_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var pfst := StyleBoxFlat.new()
	pfst.bg_color = Color(0.96, 0.90, 0.78, 1.0)
	pfst.border_color = Color(0.86, 0.68, 0.36, 1.0)
	pfst.set_border_width_all(2)
	pfst.set_corner_radius_all(8)
	_portrait_frame.add_theme_stylebox_override("panel", pfst)
	_portrait_frame.visible = false
	dhb.add_child(_portrait_frame)

	_portrait_rect = TextureRect.new()
	_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait_frame.add_child(_portrait_rect)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 6)
	dhb.add_child(vb)

	_speaker_lbl = Label.new()
	_speaker_lbl.add_theme_font_size_override("font_size", 15)
	_speaker_lbl.add_theme_color_override("font_color", Color(1.0, 0.84, 0.44, 1.0))
	vb.add_child(_speaker_lbl)

	_text_lbl = Label.new()
	_text_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_lbl.add_theme_font_size_override("font_size", 18)
	_text_lbl.add_theme_color_override("font_color", Color(0.99, 0.95, 0.87, 1.0))
	vb.add_child(_text_lbl)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 10)
	vb.add_child(footer)

	var dot_row := HBoxContainer.new()
	dot_row.add_theme_constant_override("separation", 5)
	dot_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	footer.add_child(dot_row)
	_act_dots.clear()
	for _i in range(ACTS.size()):
		var dot := Panel.new()
		dot.custom_minimum_size = Vector2(16, 5)
		dot_row.add_child(dot)
		_act_dots.append(dot)

	_progress_lbl = Label.new()
	_progress_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_progress_lbl.add_theme_font_size_override("font_size", 12)
	_progress_lbl.add_theme_color_override("font_color", Color(0.88, 0.76, 0.56, 0.9))
	footer.add_child(_progress_lbl)

	_cta_btn = Button.new()
	_cta_btn.custom_minimum_size = Vector2(190, 32)
	_cta_btn.visible = false
	_cta_btn.pressed.connect(advance)
	var cta_st := _make_gold_button_style()
	_cta_btn.add_theme_stylebox_override("normal", cta_st)
	_cta_btn.add_theme_stylebox_override("hover", cta_st)
	_cta_btn.add_theme_color_override("font_color", Color(0.24, 0.12, 0.04, 1.0))
	footer.add_child(_cta_btn)

	_next_arrow = Label.new()
	_next_arrow.text = "▼"
	_next_arrow.custom_minimum_size = Vector2(20, 0)
	_next_arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_next_arrow.add_theme_font_size_override("font_size", 14)
	_next_arrow.add_theme_color_override("font_color", Color(1.0, 0.86, 0.44, 1.0))
	_next_arrow.visible = false
	footer.add_child(_next_arrow)

	# Skip button
	_skip_btn = Button.new()
	_skip_btn.text = "跳过开场"
	_skip_btn.custom_minimum_size = Vector2(96, 32)
	_skip_btn.anchor_left = 1.0
	_skip_btn.anchor_right = 1.0
	_skip_btn.offset_left = -124.0
	_skip_btn.offset_right = -28.0
	_skip_btn.offset_top = 24.0
	_skip_btn.offset_bottom = 56.0
	var bstyle := StyleBoxFlat.new()
	bstyle.bg_color = Color(0.14, 0.09, 0.06, 0.76)
	bstyle.border_color = Color(0.88, 0.72, 0.42, 0.88)
	bstyle.set_border_width_all(1)
	bstyle.set_corner_radius_all(8)
	_skip_btn.add_theme_stylebox_override("normal", bstyle)
	_skip_btn.add_theme_stylebox_override("hover", bstyle)
	_skip_btn.add_theme_color_override("font_color", Color(1.0, 0.95, 0.84, 1.0))
	_skip_btn.pressed.connect(_finish_cutscene)
	root.add_child(_skip_btn)

	_fade_rect = ColorRect.new()
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.color = Color(0.05, 0.04, 0.03, 1.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_fade_rect)

	var tw := create_tween()
	tw.tween_property(_fade_rect, "color:a", 0.0, 0.75)


func _make_gold_button_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.96, 0.80, 0.42, 1.0)
	s.border_color = Color(0.62, 0.38, 0.14, 1.0)
	s.set_border_width_all(2)
	s.set_corner_radius_all(8)
	return s


func _refresh_act_dots() -> void:
	for i in range(_act_dots.size()):
		var dst := StyleBoxFlat.new()
		dst.set_corner_radius_all(3)
		if i == _act_idx:
			dst.bg_color = Color(0.98, 0.82, 0.42, 1.0)
		elif i < _act_idx:
			dst.bg_color = Color(0.84, 0.68, 0.40, 0.68)
		else:
			dst.bg_color = Color(1.0, 1.0, 1.0, 0.24)
		_act_dots[i].add_theme_stylebox_override("panel", dst)


func _apply_ken_burns(rect: TextureRect, act: Dictionary, elapsed_sec: float) -> void:
	if _stage == null or rect == null or rect.texture == null:
		return
	var sz := _stage.size
	if sz.x <= 1.0 or sz.y <= 1.0:
		return
	var z0 := float(act.get("zoom_from", 1.06))
	var z1 := float(act.get("zoom_to", 1.18))
	var p0: Vector2 = act.get("pan_from", Vector2.ZERO)
	var p1: Vector2 = act.get("pan_to", Vector2.ZERO)
	var t_norm := clampf(elapsed_sec / KB_DURATION, 0.0, 1.0)
	var eased := 0.5 - 0.5 * cos(t_norm * PI)
	var breath := Vector2(sin(_anim_t * 0.42) * 0.008, cos(_anim_t * 0.31) * 0.005)
	var z := lerpf(z0, z1, eased) + sin(_anim_t * 0.35) * 0.006
	var p := p0.lerp(p1, eased) + breath
	var target_sz := sz * z
	rect.size = target_sz
	var max_ox := maxf(0.0, (target_sz.x - sz.x) * 0.5)
	var max_oy := maxf(0.0, (target_sz.y - sz.y) * 0.5)
	rect.position = (sz - target_sz) * 0.5 + Vector2(clampf(p.x * sz.x, -max_ox, max_ox), clampf(p.y * sz.y, -max_oy, max_oy))


func _enter_act(idx: int, instant: bool = false) -> void:
	_act_idx = idx
	_line_idx = 0
	_kb_t = 0.0
	_timeskip_timer = 0.0
	var act: Dictionary = ACTS[_act_idx]
	var is_ts := bool(act.get("is_timeskip", false))
	var is_ltr := bool(act.get("is_letter", false))
	var show_emb := bool(act.get("show_emblem", false))

	_title_box.visible = not is_ts and not is_ltr
	_title_lbl.text = str(act.get("title", ""))
	_timeskip_lbl.visible = is_ts
	_emblem_lbl.visible = show_emb
	_letter_card.visible = is_ltr
	_dialog_box.visible = not is_ts and not is_ltr
	_cta_btn.visible = false
	_refresh_act_dots()

	if is_ltr:
		_letter_body_lbl.text = GameState.format_story_text(str(act.get("letter_body", "")))
		_letter_btn.text = str(act.get("cta_text", "继续"))
		_letter_card.modulate.a = 0.0
		var ltw := create_tween()
		ltw.tween_property(_letter_card, "modulate:a", 1.0, 0.55)
	if show_emb:
		_emblem_lbl.modulate.a = 0.0
		var etw := create_tween()
		etw.tween_interval(0.35)
		etw.tween_property(_emblem_lbl, "modulate:a", 1.0, 0.9)
	if is_ts:
		_timeskip_lbl.modulate.a = 0.0
		var ttw := create_tween()
		ttw.tween_property(_timeskip_lbl, "modulate:a", 1.0, 0.5)

	if DisplayServer.get_name() != "headless":
		AudioManager.play_bgm(str(act.get("bgm", "cottage")))

	var tex: Texture2D = _cg_cache.get(str(act.get("cg", "")), null) as Texture2D
	if instant:
		_active_is_a = true
		_cg_a.texture = tex
		_cg_a.modulate.a = 1.0 if tex != null else 0.0
		_cg_b.modulate.a = 0.0
		_apply_ken_burns(_cg_a, act, 0.0)
	else:
		var incoming := _cg_b if _active_is_a else _cg_a
		var outgoing := _cg_a if _active_is_a else _cg_b
		_active_is_a = not _active_is_a
		incoming.texture = tex
		incoming.modulate.a = 0.0
		_apply_ken_burns(incoming, act, 0.0)
		_switching = true
		var tw := create_tween().set_parallel(true)
		tw.tween_property(incoming, "modulate:a", 1.0 if tex != null else 0.0, 0.75).set_trans(Tween.TRANS_SINE)
		tw.tween_property(outgoing, "modulate:a", 0.0, 0.75).set_trans(Tween.TRANS_SINE)
		tw.chain().tween_callback(func() -> void:
			_switching = false
		)
	_show_current_line()


func _show_current_line() -> void:
	var beats: Array = ACTS[_act_idx]["beats"]
	var beat: Dictionary = beats[_line_idx]
	var spk := GameState.format_story_text(str(beat.get("speaker", "")))
	_speaker_lbl.text = spk
	_speaker_lbl.visible = not spk.is_empty()
	var ptex := _resolve_portrait(str(beat.get("portrait", "")))
	if ptex != null:
		_portrait_rect.texture = ptex
		_portrait_frame.visible = true
	else:
		_portrait_frame.visible = false
	_text_lbl.text = GameState.format_story_text(str(beat.get("text", "")))
	_text_lbl.visible_characters = 0
	_typed_chars = 0.0
	_typing_done = false
	_cta_btn.visible = false
	_next_arrow.visible = false
	_progress_lbl.text = "%d / %d" % [_act_idx + 1, ACTS.size()]


func _process(delta: float) -> void:
	_anim_t += delta
	_kb_t += delta
	var act: Dictionary = ACTS[_act_idx]
	if bool(act.get("is_timeskip", false)):
		_timeskip_timer += delta
		if _timeskip_timer >= 2.0 and not _switching and not _closing:
			_enter_act(_act_idx + 1, false)
		return
	var active_rect := _cg_a if _active_is_a else _cg_b
	_apply_ken_burns(active_rect, act, _kb_t)
	if _fx_overlay != null:
		_fx_overlay.queue_redraw()
	if bool(act.get("is_letter", false)):
		return
	if not _typing_done and _text_lbl != null:
		var total := _text_lbl.get_total_character_count()
		_typed_chars += delta * 36.0
		var show_n := int(_typed_chars)
		if show_n >= total:
			_text_lbl.visible_characters = -1
			_typing_done = true
		else:
			_text_lbl.visible_characters = show_n
	if _typing_done:
		var beats: Array = act["beats"]
		var is_last_line := (_line_idx + 1 >= beats.size())
		var cta := str(act.get("cta_text", ""))
		if is_last_line and not cta.is_empty():
			_cta_btn.text = cta
			_cta_btn.visible = true
			_next_arrow.visible = false
		else:
			_cta_btn.visible = false
			_next_arrow.visible = true
			_next_arrow.modulate.a = 0.45 + 0.55 * absf(sin(_anim_t * 3.8))


func _input(event: InputEvent) -> void:
	if _closing:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause_menu"):
		get_viewport().set_input_as_handled()
		_finish_cutscene()
		return
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("interact") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		if event is InputEventMouseButton:
			if _skip_btn != null and _skip_btn.get_global_rect().has_point(event.position):
				return
			if _letter_card != null and _letter_card.visible and _letter_btn.get_global_rect().has_point(event.position):
				return
			if _cta_btn != null and _cta_btn.visible and _cta_btn.get_global_rect().has_point(event.position):
				return
		get_viewport().set_input_as_handled()
		advance()


func advance() -> void:
	if _closing or _switching:
		return
	var act: Dictionary = ACTS[_act_idx]
	if bool(act.get("is_timeskip", false)) or bool(act.get("is_letter", false)):
		AudioManager.play_sfx("dialogue_open", 0.96, 1.04, -4.0)
		if _act_idx + 1 < ACTS.size():
			_enter_act(_act_idx + 1, false)
		else:
			_finish_cutscene()
		return
	if not _typing_done:
		_text_lbl.visible_characters = -1
		_typing_done = true
		return
	var beats: Array = act["beats"]
	if _line_idx + 1 < beats.size():
		_line_idx += 1
		AudioManager.play_sfx("ui_click", 0.96, 1.04, -5.0)
		_show_current_line()
		return
	if _act_idx + 1 < ACTS.size():
		AudioManager.play_sfx("dialogue_open", 0.95, 1.05, -4.0)
		_enter_act(_act_idx + 1, false)
		return
	_finish_cutscene()


func _finish_cutscene() -> void:
	if _closing:
		return
	_closing = true
	AudioManager.play_sfx("portal_transition", 0.96, 1.04, -4.0)
	var tw := create_tween()
	tw.tween_property(_fade_rect, "color:a", 1.0, 0.40)
	tw.tween_callback(func() -> void:
		finished.emit()
		queue_free()
	)


func get_act_count() -> int:
	return 4


func get_current_act_index() -> int:
	return _act_idx


func has_all_cg_textures() -> bool:
	for act in ACTS:
		var path := str(act.get("cg", ""))
		if not path.is_empty() and _cg_cache.get(path, null) == null:
			return false
	return true


func _draw_petal(cx: float, cy: float, radius: float, ang: float, col: Color) -> void:
	var c := cos(ang)
	var s := sin(ang)
	var pts := PackedVector2Array([
		Vector2(cx + c * radius * 1.4, cy + s * radius * 1.4),
		Vector2(cx - s * radius * 0.75, cy + c * radius * 0.75),
		Vector2(cx - c * radius * 1.1, cy - s * radius * 1.1),
		Vector2(cx + s * radius * 0.75, cy - c * radius * 0.75),
	])
	_fx_overlay.draw_colored_polygon(pts, col)


func _draw_sparkle(p: Vector2, r: float, col: Color) -> void:
	_fx_overlay.draw_line(p - Vector2(r, 0), p + Vector2(r, 0), col, 1.6)
	_fx_overlay.draw_line(p - Vector2(0, r), p + Vector2(0, r), col, 1.6)
	_fx_overlay.draw_circle(p, r * 0.25, col)


func _on_fx_draw() -> void:
	var sz := _fx_overlay.size
	var fx := str(ACTS[_act_idx].get("fx", ""))
	if fx == "timeskip":
		return
	for i in range(8):
		_fx_overlay.draw_rect(Rect2(0, float(i) * 14.0, sz.x, 15.0), Color(0.04, 0.03, 0.02, (1.0 - float(i) / 8.0) * 0.24))
	for i in range(10):
		_fx_overlay.draw_rect(Rect2(0, sz.y - 210.0 + float(i) * 21.0, sz.x, 22.0), Color(0.04, 0.03, 0.02, (float(i + 1) / 10.0) * 0.42))

	match fx:
		"fireplace":
			var fire := sz * Vector2(0.18, 0.56)
			var flick := 1.0 + sin(_anim_t * 7.8) * 0.06 + sin(_anim_t * 13.0) * 0.03
			_fx_overlay.draw_circle(fire, 180.0 * flick, Color(1.0, 0.58, 0.20, 0.11))
			_fx_overlay.draw_circle(fire, 78.0 * flick, Color(1.0, 0.78, 0.34, 0.14))
			for e in range(12):
				var age := fmod(_anim_t * 0.45 + float(e) / 12.0, 1.0)
				var ex := fire.x + sin(_anim_t * 3.0 + float(e)) * 22.0
				var ey := fire.y - age * 110.0
				_fx_overlay.draw_circle(Vector2(ex, ey), 2.5 * (1.0 - age * 0.5), Color(1.0, 0.80, 0.34, (1.0 - age) * 0.8))
			var candle := sz * Vector2(0.89, 0.58)
			_fx_overlay.draw_circle(candle, 56.0 * flick, Color(1.0, 0.84, 0.42, 0.14))
			_draw_sparkle(sz * Vector2(0.635, 0.72), 6.0 + 3.0 * absf(sin(_anim_t * 2.5)), Color(1.0, 0.92, 0.64, 0.45))

		"cubicle":
			# Cold fluorescent ceiling hum flicker
			if sin(_anim_t * 19.0) > 0.94:
				_fx_overlay.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.82, 0.90, 1.0, 0.035))
			# Window rain streaks on left
			for r in range(30):
				var rx := sz.x * (0.0 + fmod(float(r) * 0.052 - _anim_t * 0.08 + 10.0, 0.24))
				var ry := sz.y * fmod(float(r) * 0.11 + _anim_t * 0.72, 0.62)
				_fx_overlay.draw_line(Vector2(rx, ry), Vector2(rx - 3.5, ry + 15.0), Color(0.76, 0.88, 1.0, 0.22), 1.2)
			# Magical warm golden glow & sparkles rising out of the half-open desk drawer!
			var drw := sz * Vector2(0.825, 0.84)
			var pulse := 0.88 + 0.12 * sin(_anim_t * 3.0)
			_fx_overlay.draw_circle(drw, 120.0 * pulse, Color(1.0, 0.82, 0.36, 0.13))
			_fx_overlay.draw_circle(drw, 58.0 * pulse, Color(1.0, 0.90, 0.54, 0.18))
			for sp in range(10):
				var age := fmod(_anim_t * 0.5 + float(sp) / 10.0, 1.0)
				var sx := drw.x + sin(_anim_t * 2.2 + float(sp) * 1.3) * 38.0
				var sy := drw.y - age * 86.0
				_fx_overlay.draw_circle(Vector2(sx, sy), 2.5, Color(1.0, 0.94, 0.64, (1.0 - age) * 0.82))

		"rain_letter":
			for r in range(30):
				var rx := sz.x * (0.04 + fmod(float(r) * 0.068 - _anim_t * 0.08 + 10.0, 0.40))
				var ry := sz.y * fmod(float(r) * 0.13 + _anim_t * 0.70, 0.56)
				_fx_overlay.draw_line(Vector2(rx, ry), Vector2(rx - 4.0, ry + 16.0), Color(0.80, 0.90, 1.0, 0.18), 1.2)

		"petals":
			var sun := sz * Vector2(0.695, 0.29)
			for ray in range(8):
				var ang := _anim_t * 0.08 + float(ray) * TAU / 8.0
				var dir := Vector2(cos(ang), sin(ang))
				_fx_overlay.draw_line(sun + dir * 24.0, sun + dir * (220.0 + sin(_anim_t * 1.7 + float(ray)) * 35.0), Color(1.0, 0.94, 0.72, 0.11), 9.0)
			var stack := sz * Vector2(0.61, 0.43)
			for p in range(12):
				var age := fmod(_anim_t * 0.42 + float(p) / 12.0, 1.0)
				var sx := stack.x - age * sz.x * 0.24 + sin(_anim_t * 1.5 + float(p)) * 10.0
				var sy := stack.y - age * sz.y * 0.20 - sin(age * PI) * 18.0
				_fx_overlay.draw_circle(Vector2(sx, sy), 10.0 + age * 36.0, Color(1.0, 0.96, 0.92, (1.0 - age) * 0.30))
			for bd in range(3):
				var bx := fmod(_anim_t * (28.0 + float(bd) * 9.0) + float(bd) * 180.0, sz.x + 120.0) - 60.0
				var by := sz.y * (0.14 + float(bd) * 0.04) + sin(_anim_t * 2.1 + float(bd)) * 7.0
				var flap := sin(_anim_t * 8.5 + float(bd) * 2.0) * 5.0
				_fx_overlay.draw_line(Vector2(bx - 8.0, by + flap), Vector2(bx, by), Color(0.28, 0.24, 0.22, 0.65), 1.6)
				_fx_overlay.draw_line(Vector2(bx, by), Vector2(bx + 8.0, by + flap), Color(0.28, 0.24, 0.22, 0.65), 1.6)
			for fl in range(28):
				var fx_x := fmod(float(fl) * 0.071 - _anim_t * (0.045 + float(fl % 4) * 0.018) + 10.0, 1.0) * sz.x
				var fx_y := fmod(float(fl) * 0.13 + _anim_t * (0.04 + float(fl % 3) * 0.015), 1.0) * sz.y
				_draw_petal(fx_x + sin(_anim_t * 2.0 + float(fl)) * 18.0, fx_y, 3.2 + float(fl % 4) * 1.4, _anim_t * 1.8 + float(fl), Color(1.0, 0.80, 0.88, 0.72))

		"sun_dust":
			var sun_o := sz * Vector2(0.74, 0.16)
			for ray in range(7):
				var ang := PI * 0.52 + float(ray) * 0.14 + sin(_anim_t * 0.6 + float(ray)) * 0.03
				_fx_overlay.draw_line(sun_o, sun_o + Vector2(cos(ang), sin(ang)) * 420.0, Color(1.0, 0.96, 0.76, 0.09), 18.0)
			var chim := sz * Vector2(0.32, 0.21)
			for p in range(6):
				var age := fmod(_anim_t * 0.28 + float(p) / 6.0, 1.0)
				_fx_overlay.draw_circle(Vector2(chim.x + age * 28.0 + sin(_anim_t * 1.4 + float(p)) * 8.0, chim.y - age * 82.0), 8.0 + age * 18.0, Color(1.0, 0.99, 0.95, (1.0 - age) * 0.24))
			for fl in range(18):
				var fx_x := fmod(float(fl) * 0.089 - _anim_t * (0.04 + float(fl % 3) * 0.015) + 10.0, 1.0) * sz.x
				var fx_y := fmod(float(fl) * 0.14 + _anim_t * 0.045, 1.0) * sz.y
				_draw_petal(fx_x + sin(_anim_t * 2.2 + float(fl)) * 16.0, fx_y, 3.8 + float(fl % 2), _anim_t * 2.0 + float(fl), Color(1.0, 0.80, 0.88, 0.68))
			for bi in range(2):
				var base := Vector2(0.62, 0.66) if bi == 0 else Vector2(0.24, 0.70)
				var bp := sz * base + Vector2(sin(_anim_t * 1.5 + float(bi) * 2.0) * 32.0, cos(_anim_t * 2.3 + float(bi)) * 14.0)
				var wing := 3.0 + absf(sin(_anim_t * 14.0 + float(bi))) * 5.0
				var bcol := Color(1.0, 0.86, 0.42, 0.92) if bi == 0 else Color(0.98, 0.76, 0.90, 0.92)
				_fx_overlay.draw_circle(bp + Vector2(-wing * 0.6, -2.0), wing * 0.7, bcol)
				_fx_overlay.draw_circle(bp + Vector2(wing * 0.6, -2.0), wing * 0.7, bcol)
			var flag_a := 0.35 + 0.65 * maxf(0.0, sin(_anim_t * 3.1))
			_draw_sparkle(sz * Vector2(0.635, 0.682), 8.0 + flag_a * 4.0, Color(1.0, 0.96, 0.74, 0.65 * flag_a))
