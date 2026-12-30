class_name WenjingEpilogueModal
extends CanvasLayer

const CG_PATH := "res://assets/sprites/cutscenes/story_wenjing_starlight.png"

var _paused_world: bool = false
var _tree: SceneTree = null


static func get_epilogue_text() -> String:
	return (
		"写给文静：\n\n"
		+ "这座微风山谷里，风总是轻轻的。\n"
		+ "有镜湖上午亮晶晶的水光，有裙摆被晚风吹起的小小弧度，\n"
		+ "有半糖温热、带着桂花香的珍珠奶茶，\n"
		+ "也有我们一起走过的梧桐树荫与河畔灯火。\n\n"
		+ "很多平平淡淡的日子，因为有你在身边，\n"
		+ "都变成了值得被反复翻看的手账页。\n\n"
		+ "且行且珍惜。\n"
		+ "Я тебя люблю."
	)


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
	dim.color = Color(0.05, 0.04, 0.09, 0.78)
	root.add_child(dim)

	var frame := PanelContainer.new()
	frame.anchor_left = 0.16
	frame.anchor_right = 0.84
	frame.anchor_top = 0.07
	frame.anchor_bottom = 0.93
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.99, 0.96, 0.91, 1.0)
	sb.border_color = Color(0.84, 0.66, 0.42, 1.0)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 26
	sb.content_margin_right = 26
	sb.content_margin_top = 20
	sb.content_margin_bottom = 20
	frame.add_theme_stylebox_override("panel", sb)
	root.add_child(frame)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	frame.add_child(vb)

	var title_lbl := Label.new()
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.text = "星光山丘 · 藏在山谷里的那一页"
	title_lbl.add_theme_font_size_override("font_size", 22)
	title_lbl.add_theme_color_override("font_color", Color(0.30, 0.19, 0.14, 1.0))
	vb.add_child(title_lbl)

	var cg_rect := TextureRect.new()
	cg_rect.custom_minimum_size = Vector2(0, 220)
	cg_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(CG_PATH):
		cg_rect.texture = load(CG_PATH) as Texture2D
	vb.add_child(cg_rect)

	var body_lbl := Label.new()
	body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_lbl.text = get_epilogue_text()
	body_lbl.add_theme_font_size_override("font_size", 16)
	body_lbl.add_theme_color_override("font_color", Color(0.34, 0.22, 0.16, 1.0))
	vb.add_child(body_lbl)

	var close_row := HBoxContainer.new()
	close_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_child(close_row)

	var close_btn := Button.new()
	close_btn.text = "合上手账 (Esc)"
	close_btn.custom_minimum_size = Vector2(150, 38)
	close_btn.pressed.connect(_close)
	close_row.add_child(close_btn)


func open_modal() -> void:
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
