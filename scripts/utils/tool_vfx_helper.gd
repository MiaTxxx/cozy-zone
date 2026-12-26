class_name ToolVfxHelper
extends RefCounted

static var _slash_tex: Texture2D = null
static var _droplet_tex: Texture2D = null
static var _slime_gel_tex: Texture2D = null
static var _seed_tex: Texture2D = null


# VFX input can come from network/state driven call sites, so every scalar that
# feeds a Tween is clamped to a finite value: a NaN duration never finishes
# (the node would live forever), a NaN origin puts the sprite at an unusable
# position, and an infinite facing makes normalize() warn and emit NaN.
static func _finite_vec2(v: Vector2) -> Vector2:
	return v if v.is_finite() else Vector2.ZERO


static func _finite(value: float, fallback: float) -> float:
	return value if is_finite(value) else fallback


static func _get_slash_texture() -> Texture2D:
	if _slash_tex != null:
		return _slash_tex
	var img := Image.create(24, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var outer := Color(0.95, 0.88, 0.62, 0.9)
	var core := Color(1.0, 1.0, 0.95, 1.0)
	for deg_i in range(-65, 66, 4):
		var ang := deg_to_rad(float(deg_i))
		var r_mid := 8.5
		var cx := 11.0 + cos(ang) * r_mid
		var cy := 12.0 + sin(ang) * r_mid
		for ox in range(-1, 2):
			for oy in range(-1, 2):
				var px := int(round(cx)) + ox
				var py := int(round(cy)) + oy
				if px >= 0 and px < 24 and py >= 0 and py < 24:
					img.set_pixel(px, py, core if (ox == 0 and oy == 0) else outer)
	_slash_tex = ImageTexture.create_from_image(img)
	return _slash_tex


static func _get_droplet_texture() -> Texture2D:
	if _droplet_tex != null:
		return _droplet_tex
	var img := Image.create(6, 6, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var edge := Color(0.28, 0.62, 0.95, 0.95)
	var core := Color(0.74, 0.92, 1.0, 1.0)
	for pos in [Vector2i(2, 1), Vector2i(3, 1), Vector2i(1, 2), Vector2i(4, 2), Vector2i(1, 3), Vector2i(4, 3), Vector2i(2, 4), Vector2i(3, 4)]:
		img.set_pixel(pos.x, pos.y, edge)
	for pos in [Vector2i(2, 2), Vector2i(3, 2), Vector2i(2, 3), Vector2i(3, 3)]:
		img.set_pixel(pos.x, pos.y, core)
	_droplet_tex = ImageTexture.create_from_image(img)
	return _droplet_tex


static func _get_slime_droplet_texture() -> Texture2D:
	if _slime_gel_tex != null:
		return _slime_gel_tex
	var img := Image.create(6, 6, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var edge := Color(0.18, 0.56, 0.24, 0.96)
	var fill := Color(0.42, 0.88, 0.44, 1.0)
	var spec := Color(0.84, 1.0, 0.82, 1.0)
	for pos in [Vector2i(2, 1), Vector2i(3, 1), Vector2i(1, 2), Vector2i(4, 2), Vector2i(1, 3), Vector2i(4, 3), Vector2i(2, 4), Vector2i(3, 4)]:
		img.set_pixel(pos.x, pos.y, edge)
	for pos in [Vector2i(2, 2), Vector2i(3, 2), Vector2i(2, 3), Vector2i(3, 3)]:
		img.set_pixel(pos.x, pos.y, fill)
	img.set_pixel(2, 2, spec)
	_slime_gel_tex = ImageTexture.create_from_image(img)
	return _slime_gel_tex


static func _get_seed_texture() -> Texture2D:
	if _seed_tex != null:
		return _seed_tex
	var img := Image.create(5, 5, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var edge := Color(0.42, 0.28, 0.14, 1.0)
	var fill := Color(0.88, 0.72, 0.36, 1.0)
	for pos in [Vector2i(2, 0), Vector2i(1, 1), Vector2i(3, 1), Vector2i(1, 2), Vector2i(3, 2), Vector2i(2, 3)]:
		img.set_pixel(pos.x, pos.y, edge)
	img.set_pixel(2, 1, fill)
	img.set_pixel(2, 2, fill)
	_seed_tex = ImageTexture.create_from_image(img)
	return _seed_tex


static func spawn_floating_text(
	parent: Node,
	origin: Vector2,
	text: String,
	color: Color = Color(1.0, 0.96, 0.78, 1.0),
	font_size: int = 13
) -> void:
	if parent == null or not is_instance_valid(parent) or text.is_empty():
		return
	origin = _finite_vec2(origin)
	var lbl := Label.new()
	lbl.text = text
	lbl.z_index = 25
	lbl.top_level = true
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", Color(0.16, 0.09, 0.05, 0.95))
	lbl.add_theme_constant_override("outline_size", 3)
	parent.add_child(lbl)
	lbl.global_position = origin + Vector2(-36.0, -18.0)
	lbl.custom_minimum_size = Vector2(72.0, 18.0)
	var tw := lbl.create_tween().set_parallel(true)
	tw.tween_property(lbl, "global_position:y", origin.y - 42.0, 0.85).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.85).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(lbl.queue_free)


static func trigger_camera_shake(tree: SceneTree, intensity: float = 2.5, duration: float = 0.14) -> void:
	if tree == null or intensity <= 0.0 or duration <= 0.0:
		return
	var players := tree.get_nodes_in_group("player")
	if players.is_empty():
		return
	var p := players[0] as Node
	if p == null or not is_instance_valid(p):
		return
	var cam := p.get_node_or_null("Camera2D") as Camera2D
	if cam == null or not is_instance_valid(cam):
		return
	var tw := cam.create_tween()
	var steps := 4
	var step_d := duration / float(steps)
	for i in range(steps):
		var decay := 1.0 - float(i) / float(steps)
		var off := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * intensity * decay
		tw.tween_property(cam, "offset", off, step_d)
	tw.tween_property(cam, "offset", Vector2.ZERO, step_d * 0.8)


static func spawn_arc_debris(
	parent: Node,
	tex: Texture2D,
	origin: Vector2,
	count: int,
	spread_x: float,
	peak_y: float,
	fall_dist: float,
	duration: float,
	tint: Color = Color.WHITE,
	spin: float = 4.0
) -> void:
	if parent == null or tex == null or not is_instance_valid(parent) or count <= 0:
		return
	origin = _finite_vec2(origin)
	spread_x = _finite(spread_x, 0.0)
	peak_y = _finite(peak_y, 0.0)
	fall_dist = _finite(fall_dist, 0.0)
	spin = _finite(spin, 0.0)
	var base_dur := _finite(duration, 0.35)
	for i in range(count):
		var sp := Sprite2D.new()
		sp.texture = tex
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.z_index = 19
		sp.modulate = tint
		var s := randf_range(0.75, 1.1)
		sp.scale = Vector2(s, s)
		# global_position must be assigned after add_child: before that the node
		# has no parent transform and the sprite lands offset by the parent's
		# position/scale.
		parent.add_child(sp)
		sp.global_position = origin + Vector2(randf_range(-4.0, 4.0), randf_range(-3.0, 3.0))

		var dx := randf_range(-spread_x, spread_x)
		var up := randf_range(peak_y * 0.65, peak_y * 1.15)
		var drop := randf_range(fall_dist * 0.75, fall_dist * 1.15)
		var dur := maxf(0.18, base_dur * randf_range(0.85, 1.18))
		var start_pos := sp.global_position
		var peak_pos := start_pos + Vector2(dx * 0.42, -up)
		var end_pos := start_pos + Vector2(dx, drop)
		var rot_delta := randf_range(-spin, spin) * dur

		var tw := sp.create_tween()
		tw.set_parallel(true)
		tw.tween_property(sp, "global_position:x", end_pos.x, dur).set_trans(Tween.TRANS_LINEAR)
		tw.tween_property(sp, "rotation", rot_delta, dur)
		tw.tween_property(sp, "global_position:y", peak_pos.y, dur * 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.chain().tween_property(sp, "global_position:y", end_pos.y, dur * 0.64).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.chain().tween_property(sp, "modulate:a", 0.0, 0.20)
		tw.chain().tween_callback(sp.queue_free)


static func spawn_bouncing_pickup(
	parent: Node,
	tex: Texture2D,
	origin: Vector2,
	target_node: Node2D,
	tint: Color = Color.WHITE,
	icon_scale: float = 0.85
) -> void:
	if parent == null or tex == null or not is_instance_valid(parent):
		return
	origin = _finite_vec2(origin)
	var sp := Sprite2D.new()
	sp.texture = tex
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.z_index = 20
	sp.modulate = tint
	sp.scale = Vector2.ONE * icon_scale
	parent.add_child(sp)
	sp.global_position = origin

	var land_pos := origin + Vector2(randf_range(-16.0, 16.0), randf_range(5.0, 12.0))
	var peak_pos := Vector2(lerpf(origin.x, land_pos.x, 0.5), minf(origin.y, land_pos.y) - 16.0)

	# weakref: capturing the Node2D directly makes Godot print
	# "Lambda capture at index 1 was freed" whenever the collecting player
	# disconnects or its scene is freed while the pickup arc is still playing.
	var target_ref: WeakRef = weakref(target_node) if target_node != null else null
	var tw := sp.create_tween()
	tw.set_parallel(true)
	tw.tween_property(sp, "global_position:x", land_pos.x, 0.24)
	tw.tween_property(sp, "global_position:y", peak_pos.y, 0.11).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.chain().tween_property(sp, "global_position:y", land_pos.y, 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_property(sp, "global_position:y", land_pos.y - 6.0, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.chain().tween_property(sp, "global_position:y", land_pos.y, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_interval(0.06)
	tw.chain().tween_callback(func() -> void:
		if not is_instance_valid(sp):
			return
		var fly_tw := sp.create_tween().set_parallel(true)
		var tgt: Node2D = null
		if target_ref != null:
			tgt = target_ref.get_ref() as Node2D
		if tgt != null and is_instance_valid(tgt):
			var dest := tgt.global_position + Vector2(0, -8)
			fly_tw.tween_property(sp, "global_position", dest, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		fly_tw.tween_property(sp, "scale", Vector2(0.4, 0.4), 0.24)
		fly_tw.tween_property(sp, "modulate:a", 0.0, 0.24)
		fly_tw.chain().tween_callback(sp.queue_free)
	)


static func spawn_slash_arc(
	parent: Node,
	origin: Vector2,
	facing: Vector2,
	color: Color = Color(1.0, 0.96, 0.78, 0.95)
) -> void:
	if parent == null or not is_instance_valid(parent):
		return
	origin = _finite_vec2(origin)
	var dir := facing.normalized() if facing.is_finite() and facing.length() > 0.01 else Vector2.DOWN
	var sp := Sprite2D.new()
	sp.texture = _get_slash_texture()
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.z_index = 21
	sp.modulate = color
	sp.scale = Vector2(0.75, 0.75)
	parent.add_child(sp)
	sp.global_position = origin + dir * 10.0 + Vector2(0, -6)
	sp.rotation = dir.angle() - 0.55

	var tw := sp.create_tween().set_parallel(true)
	tw.tween_property(sp, "rotation", dir.angle() + 0.65, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(sp, "scale", Vector2(1.25, 1.25), 0.16)
	tw.tween_property(sp, "modulate:a", 0.0, 0.18)
	tw.chain().tween_callback(sp.queue_free)


static func spawn_water_droplets(parent: Node, origin: Vector2) -> void:
	spawn_arc_debris(parent, _get_droplet_texture(), origin + Vector2(0, -6), 7, 14.0, 12.0, 12.0, 0.34, Color(0.85, 0.96, 1.0, 0.95), 2.0)


static func spawn_seed_scatter(parent: Node, origin: Vector2) -> void:
	spawn_arc_debris(parent, _get_seed_texture(), origin + Vector2(0, -8), 6, 12.0, 11.0, 10.0, 0.32, Color(1.0, 0.96, 0.85, 0.98), 3.0)
