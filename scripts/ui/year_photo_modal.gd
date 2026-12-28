class_name YearPhotoModal
extends CanvasLayer

const PHOTO_TEX_PATH := "res://assets/sprites/cutscenes/story_year_group_photo.png"

var _caption_lbl: Label = null
var _title_lbl: Label = null
var _photo_rect: TextureRect = null
var _status_lbl: Label = null
var _paused_world: bool = false
var _tree: SceneTree = null


static func build_photo_caption(gs: Node) -> String:
	var cat := preload("res://scripts/utils/story_event_catalog.gd")
	var summary: Dictionary = cat.get_year_journal_summary(gs)
	var parts: Array[String] = []
	parts.append("%s 与 %s · 第 %d 年留念" % [str(gs.player_name), str(gs.get_companion_name()), int(gs.current_year)])
	parts.append("共同经历：%d/%d 件山谷小事" % [int(summary.get("events_done", 0)), int(summary.get("events_total", 37))])
	var hl: Array = summary.get("highlights", [])
	for item in hl:
		parts.append(str(item))
	return " · ".join(parts.slice(0, 6))


static func save_photo_png(target_path: String = "") -> String:
	if not ResourceLoader.exists(PHOTO_TEX_PATH):
		return ""
	var tex := load(PHOTO_TEX_PATH) as Texture2D
	if tex == null:
		return ""
	var img := tex.get_image()
	if img == null or img.is_empty():
		return ""
	var final_path := target_path
	if final_path.is_empty():
		final_path = "user://photos/cozy_zone_year_%d.png" % int(GameState.current_year)
	var abs_p := ProjectSettings.globalize_path(final_path)
	var dir_p := abs_p.get_base_dir()
	if not dir_p.is_empty():
		DirAccess.make_dir_recursive_absolute(dir_p)
	var err := img.save_png(abs_p)
	if err != OK:
		return ""
	return final_path


func _ready() -> void:
	layer = 97
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tree = get_tree()
	_build_ui()


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.06, 0.04, 0.03, 0.72)
	root.add_child(dim)

	var frame := PanelContainer.new()
	frame.anchor_left = 0.14
	frame.anchor_right = 0.86
	frame.anchor_top = 0.08
	frame.anchor_bottom = 0.92
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.99, 0.96, 0.90, 1.0)
	sb.border_color = Color(0.76, 0.58, 0.36, 1.0)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 18
	sb.content_margin_bottom = 18
	frame.add_theme_stylebox_override("panel", sb)
	root.add_child(frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	frame.add_child(vb)

	_title_lbl = Label.new()
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.add_theme_font_size_override("font_size", 22)
	_title_lbl.add_theme_color_override("font_color", Color(0.32, 0.20, 0.10, 1.0))
	_title_lbl.text = "微风山谷 · 年度合影（第 %d 年）" % int(GameState.current_year)
	vb.add_child(_title_lbl)

	_photo_rect = TextureRect.new()
	_photo_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_photo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_photo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(PHOTO_TEX_PATH):
		_photo_rect.texture = load(PHOTO_TEX_PATH) as Texture2D
	vb.add_child(_photo_rect)

	_caption_lbl = Label.new()
	_caption_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption_lbl.add_theme_font_size_override("font_size", 15)
	_caption_lbl.add_theme_color_override("font_color", Color(0.40, 0.26, 0.14, 1.0))
	_caption_lbl.text = build_photo_caption(GameState)
	vb.add_child(_caption_lbl)

	_status_lbl = Label.new()
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.add_theme_font_size_override("font_size", 13)
	_status_lbl.add_theme_color_override("font_color", Color(0.24, 0.46, 0.26, 1.0))
	vb.add_child(_status_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 18)
	vb.add_child(btn_row)

	var save_btn := Button.new()
	save_btn.text = "保存合影到相册 PNG"
	save_btn.custom_minimum_size = Vector2(180, 38)
	save_btn.pressed.connect(func() -> void:
		var saved := save_photo_png()
		if not saved.is_empty():
			_status_lbl.text = "已保存至：%s" % saved
			GameState.toast_requested.emit("年度合影已保存：%s" % saved)
		else:
			_status_lbl.text = "保存失败，请检查磁盘权限"
	)
	btn_row.add_child(save_btn)

	var close_btn := Button.new()
	close_btn.text = "关闭 (Esc)"
	close_btn.custom_minimum_size = Vector2(120, 38)
	close_btn.pressed.connect(_close)
	btn_row.add_child(close_btn)


func open_modal() -> void:
	if _caption_lbl != null:
		_caption_lbl.text = build_photo_caption(GameState)
	if not NetworkManager.is_multiplayer() and _tree != null and not _tree.paused:
		_paused_world = true
		_tree.paused = true


func _close() -> void:
	if _paused_world:
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false
	queue_free()


func _exit_tree() -> void:
	if _paused_world:
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause_menu"):
		_close()
		get_viewport().set_input_as_handled()
