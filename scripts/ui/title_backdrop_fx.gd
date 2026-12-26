extends Control

const PIXEL_SNAP := 3.0
const CHIMNEY_WORLD_UV := Vector2(0.821, 0.135)

var backdrop_node: TextureRect = null
var petals_node: GPUParticles2D = null

var _time: float = 0.0
var _season_weights: Vector4 = Vector4(1.0, 0.0, 0.0, 0.0)

var _clouds: Array[Dictionary] = []
var _birds: Array[Dictionary] = []
var _butterflies: Array[Dictionary] = []
var _smoke_puffs: Array[Dictionary] = []
var _motes: Array[Dictionary] = []
var _snowflakes: Array[Dictionary] = []
var _autumn_leaves: Array[Dictionary] = []
var _smoke_spawn_accum: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_init_elements()
	_season_weights = GameState.get_season_weights(GameState.current_season)


func _init_elements() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261117

	_clouds = [
		{"x": 140.0, "y": 54.0, "speed": 11.0, "scale": 1.0, "alpha": 0.42},
		{"x": 540.0, "y": 38.0, "speed": 8.5, "scale": 1.25, "alpha": 0.36},
		{"x": 960.0, "y": 68.0, "speed": 13.0, "scale": 0.9, "alpha": 0.38},
	]

	_birds = [
		{"x": 220.0, "y": 148.0, "vx": 26.0, "vy": -2.2, "phase": 0.0},
		{"x": 196.0, "y": 160.0, "vx": 26.0, "vy": -2.2, "phase": 1.1},
		{"x": 176.0, "y": 152.0, "vx": 26.0, "vy": -2.2, "phase": 2.2},
		{"x": 760.0, "y": 118.0, "vx": -21.0, "vy": 1.5, "phase": 0.7},
		{"x": 784.0, "y": 127.0, "vx": -21.0, "vy": 1.5, "phase": 1.9},
	]

	_butterflies = [
		{"cx": 210.0, "cy": 565.0, "rx": 68.0, "ry": 26.0, "spd": 0.75, "phase": 0.3, "color": Color(1.0, 0.92, 0.48, 0.95)},
		{"cx": 420.0, "cy": 615.0, "rx": 82.0, "ry": 30.0, "spd": 0.62, "phase": 2.1, "color": Color(1.0, 0.76, 0.84, 0.95)},
		{"cx": 980.0, "cy": 540.0, "rx": 74.0, "ry": 28.0, "spd": 0.68, "phase": 4.0, "color": Color(0.98, 0.96, 0.86, 0.95)},
		{"cx": 1110.0, "cy": 610.0, "rx": 58.0, "ry": 24.0, "spd": 0.82, "phase": 1.4, "color": Color(1.0, 0.82, 0.56, 0.95)},
	]

	_smoke_puffs.clear()
	for i in range(7):
		_smoke_puffs.append({
			"age": float(i) * 0.75,
			"life": 5.2,
			"drift_seed": rng.randf_range(0.0, TAU),
		})

	_motes.clear()
	for _i in range(22):
		_motes.append({
			"x": rng.randf_range(40.0, 1240.0),
			"y": rng.randf_range(80.0, 680.0),
			"vx": rng.randf_range(6.0, 15.0),
			"vy": rng.randf_range(-6.0, 5.0),
			"phase": rng.randf_range(0.0, TAU),
			"size": PIXEL_SNAP if rng.randf() < 0.7 else PIXEL_SNAP * 2.0,
		})

	_snowflakes.clear()
	for i in range(95):
		_snowflakes.append({
			"x": rng.randf_range(0.0, 1280.0),
			"y": rng.randf_range(0.0, 720.0),
			"vx": rng.randf_range(-18.0, 22.0),
			"vy": rng.randf_range(44.0, 96.0),
			"phase": rng.randf_range(0.0, TAU),
			"big": (i % 4 == 0),
		})

	var lcols: Array[Color] = [
		Color(0.90, 0.27, 0.19, 0.92),
		Color(0.95, 0.52, 0.18, 0.92),
		Color(0.94, 0.74, 0.24, 0.92),
	]
	_autumn_leaves.clear()
	for i in range(32):
		_autumn_leaves.append({
			"x": rng.randf_range(0.0, 1280.0),
			"y": rng.randf_range(0.0, 720.0),
			"vx": rng.randf_range(28.0, 56.0),
			"vy": rng.randf_range(38.0, 68.0),
			"phase": rng.randf_range(0.0, TAU),
			"color": lcols[i % lcols.size()],
		})


func _world_uv_to_screen(world_uv: Vector2, view_size: Vector2) -> Vector2:
	var center := Vector2(0.5, 0.5)
	var zoom := 0.962 - 0.010 * sin(_time * 0.35)
	var pan := Vector2(sin(_time * 0.28) * 0.013, cos(_time * 0.21) * 0.008)
	var screen_uv := (world_uv - pan - center) / zoom + center
	var full := Vector2(1672,941)*maxf(view_size.x/1672.0,view_size.y/941.0)
	return (screen_uv-Vector2(0.5,0.5))*full + view_size*0.5


func _snap(v: Vector2) -> Vector2:
	return Vector2(roundf(v.x / PIXEL_SNAP) * PIXEL_SNAP, roundf(v.y / PIXEL_SNAP) * PIXEL_SNAP)


# This Control is authored 853x244 larger than the screen (offset_right/offset_bottom
# on a full-rect anchor), so using `size` as the scenery bounds made motes, snow,
# leaves and birds wrap hundreds of pixels past the right/bottom edge: most of
# them sat invisible for tens of seconds, and the chimney smoke was anchored off
# screen entirely. What matters is the viewport the player actually sees.
func _canvas_size() -> Vector2:
	var vp_size := get_viewport_rect().size
	if vp_size.x > 10.0 and vp_size.y > 10.0:
		return vp_size
	return size if size.x > 10.0 else Vector2(1280.0, 720.0)


func _process(delta: float) -> void:
	_time += delta

	var target_sw := GameState.get_season_weights(GameState.current_season)
	_season_weights = _season_weights.lerp(target_sw, clampf(delta * 2.2, 0.0, 1.0))
	if backdrop_node != null and backdrop_node.material is ShaderMaterial:
		var sm := backdrop_node.material as ShaderMaterial
		sm.set_shader_parameter("anim_time", _time)
		sm.set_shader_parameter("w_spring", _season_weights.x)
		sm.set_shader_parameter("w_summer", _season_weights.y)
		sm.set_shader_parameter("w_autumn", _season_weights.z)
		sm.set_shader_parameter("w_winter", _season_weights.w)
	if petals_node != null:
		petals_node.visible = (_season_weights.x > 0.25)
	var view_size := _canvas_size()
	var w := view_size.x
	var h := view_size.y

	for c in _clouds:
		c["x"] = float(c["x"]) + float(c["speed"]) * delta
		if float(c["x"]) > w + 160.0:
			c["x"] = -160.0

	for b in _birds:
		b["x"] = float(b["x"]) + float(b["vx"]) * delta
		b["y"] = float(b["y"]) + float(b["vy"]) * delta + sin(_time * 1.3 + float(b["phase"])) * 4.0 * delta
		var vx := float(b["vx"])
		if vx > 0.0 and float(b["x"]) > w + 80.0:
			b["x"] = -60.0
			b["y"] = 156.0 + float(b["phase"]) * 8.0
		elif vx < 0.0 and float(b["x"]) < -80.0:
			b["x"] = w + 60.0
			b["y"] = 118.0 + float(b["phase"]) * 6.0

	_smoke_spawn_accum += delta
	if _smoke_spawn_accum >= 0.72:
		_smoke_spawn_accum -= 0.72
		_smoke_puffs.append({
			"age": 0.0,
			"life": 5.2,
			"drift_seed": fmod(_time * 1.7, TAU),
		})

	for i in range(_smoke_puffs.size() - 1, -1, -1):
		var p: Dictionary = _smoke_puffs[i]
		p["age"] = float(p["age"]) + delta
		if float(p["age"]) >= float(p["life"]):
			_smoke_puffs.remove_at(i)

	for m in _motes:
		m["x"] = float(m["x"]) + float(m["vx"]) * delta
		m["y"] = float(m["y"]) + (float(m["vy"]) + sin(_time * 1.5 + float(m["phase"])) * 5.0) * delta
		if float(m["x"]) > w + 20.0:
			m["x"] = -20.0
		if float(m["y"]) < 30.0:
			m["y"] = h - 40.0
		elif float(m["y"]) > h - 20.0:
			m["y"] = 50.0

	if _season_weights.z > 0.02:
		for lf in _autumn_leaves:
			lf["x"] = fposmod(float(lf["x"]) + (float(lf["vx"]) + sin(_time * 2.0 + float(lf["phase"])) * 22.0) * delta, w)
			lf["y"] = fposmod(float(lf["y"]) + float(lf["vy"]) * delta, h)
	if _season_weights.w > 0.02:
		for sf in _snowflakes:
			sf["x"] = fposmod(float(sf["x"]) + (float(sf["vx"]) + sin(_time * 1.8 + float(sf["phase"])) * 18.0) * delta, w)
			sf["y"] = fposmod(float(sf["y"]) + float(sf["vy"]) * delta, h)
	queue_redraw()


func _draw() -> void:
	var view_size := _canvas_size()

	var hub := _world_uv_to_screen(Vector2(1106.0/1672,222.0/941),view_size)
	var sca := maxf(view_size.x/1672.0,view_size.y/941.0)/(0.962-0.010*sin(_time*0.35))
	for arm in 4:
		draw_set_transform(hub,_time*0.29+arm*PI/2.0+0.4,Vector2.ONE*sca)
		draw_rect(Rect2(-4,-147,8,149),Color("522c20"))
		draw_rect(Rect2(-2,-146,3,147),Color("cf8550"))
		draw_colored_polygon(PackedVector2Array([Vector2(2,-143),Vector2(31,-143),Vector2(19,-43),Vector2(2,-43)]),Color("ffe4ac"))
		draw_line(Vector2(31,-144),Vector2(19,-42),Color("713d27"),3.0,true)
		for step in 6:
			draw_line(Vector2(2,-143+step*20),Vector2(32-step*2.4,-143+step*20),Color("904826"),3.0,true)
	draw_set_transform(hub,0,Vector2.ONE*sca)
	draw_circle(Vector2.ZERO,16,Color("4a261b"))
	draw_circle(Vector2.ZERO,11,Color("b36b37"))
	draw_circle(Vector2(-2,-2),6,Color("ffda78"))
	draw_set_transform(Vector2.ZERO)
	# 1. Soft pixel clouds in upper sky
	for c in _clouds:
		var cp := _snap(Vector2(float(c["x"]), float(c["y"])))
		var sc := float(c["scale"])
		var col := Color(1.0, 0.97, 0.91, float(c["alpha"]))
		var shadow := Color(0.92, 0.84, 0.78, float(c["alpha"]) * 0.65)
		var u := roundf(PIXEL_SNAP * sc)
		draw_rect(Rect2(cp + Vector2(-8 * u, 0), Vector2(16 * u, 3 * u)), col)
		draw_rect(Rect2(cp + Vector2(-5 * u, -2 * u), Vector2(10 * u, 2 * u)), col)
		draw_rect(Rect2(cp + Vector2(-2 * u, -3 * u), Vector2(5 * u, u)), col)
		draw_rect(Rect2(cp + Vector2(-7 * u, 3 * u), Vector2(14 * u, u)), shadow)

	# 2. Cozy chimney smoke puffs anchored to cottage chimney
	var chimney_origin := _world_uv_to_screen(CHIMNEY_WORLD_UV, view_size)
	for p in _smoke_puffs:
		var age := float(p["age"])
		var life := float(p["life"])
		var t := clampf(age / life, 0.0, 1.0)
		var seed_v := float(p["drift_seed"])
		var offset := Vector2(
			age * 11.0 + sin(age * 1.8 + seed_v) * 7.0,
			-age * 21.0
		)
		var pos := _snap(chimney_origin + offset)
		var radius_px := roundf(lerpf(2.0, 5.0, t)) * PIXEL_SNAP
		var alpha := sin(t * PI) * 0.42
		var scol := Color(0.99, 0.96, 0.92, alpha)
		draw_rect(Rect2(pos - Vector2(radius_px, radius_px * 0.5), Vector2(radius_px * 2.0, radius_px)), scol)
		draw_rect(Rect2(pos - Vector2(radius_px * 0.5, radius_px), Vector2(radius_px, radius_px * 2.0)), scol)

	# 3. Distant flying birds across mountain valley
	var warm_season := clampf(_season_weights.x + _season_weights.y, 0.0, 1.0)
	if warm_season > 0.05:
		var bird_col := Color(0.36, 0.28, 0.26, 0.78 * warm_season)
		for b in _birds:
			var bp := _snap(Vector2(float(b["x"]), float(b["y"])))
			var flap := sin(_time * 8.5 + float(b["phase"]))
			var wing_y := -PIXEL_SNAP if flap > 0.15 else (PIXEL_SNAP if flap < -0.35 else 0.0)
			draw_rect(Rect2(bp, Vector2(PIXEL_SNAP, PIXEL_SNAP)), bird_col)
			draw_rect(Rect2(bp + Vector2(-PIXEL_SNAP, wing_y), Vector2(PIXEL_SNAP, PIXEL_SNAP)), bird_col)
			draw_rect(Rect2(bp + Vector2(PIXEL_SNAP, wing_y), Vector2(PIXEL_SNAP, PIXEL_SNAP)), bird_col)

		for bf in _butterflies:
			var spd := float(bf["spd"])
			var ph := float(bf["phase"])
			var bx := float(bf["cx"]) + sin(_time * spd + ph) * float(bf["rx"]) + cos(_time * spd * 1.7 + ph) * 14.0
			var by := float(bf["cy"]) + cos(_time * spd * 1.3 + ph) * float(bf["ry"]) + sin(_time * 4.2 + ph) * 4.0
			var pos := _snap(Vector2(bx, by))
			var bcol: Color = bf["color"]
			bcol.a *= warm_season
			var body_col := Color(0.32, 0.22, 0.18, 0.85 * warm_season)
			var wing_open := absf(sin(_time * 12.0 + ph)) > 0.42
			draw_rect(Rect2(pos, Vector2(PIXEL_SNAP, PIXEL_SNAP * 2.0)), body_col)
			if wing_open:
				draw_rect(Rect2(pos + Vector2(-PIXEL_SNAP * 2.0, -PIXEL_SNAP), Vector2(PIXEL_SNAP * 2.0, PIXEL_SNAP * 2.0)), bcol)
				draw_rect(Rect2(pos + Vector2(PIXEL_SNAP, -PIXEL_SNAP), Vector2(PIXEL_SNAP * 2.0, PIXEL_SNAP * 2.0)), bcol)
			else:
				draw_rect(Rect2(pos + Vector2(-PIXEL_SNAP, -PIXEL_SNAP), Vector2(PIXEL_SNAP, PIXEL_SNAP * 2.0)), bcol)
				draw_rect(Rect2(pos + Vector2(PIXEL_SNAP, -PIXEL_SNAP), Vector2(PIXEL_SNAP, PIXEL_SNAP * 2.0)), bcol)

	if _season_weights.x + _season_weights.y + _season_weights.z > 0.05:
		var mote_w := clampf(_season_weights.x + _season_weights.y * 1.3 + _season_weights.z * 0.6, 0.0, 1.0)
		for m in _motes:
			var twinkle := 0.35 + 0.65 * (0.5 + 0.5 * sin(_time * 2.6 + float(m["phase"])))
			var mcol := Color(1.0, 0.96, 0.68, 0.62 * twinkle * mote_w)
			var mp := _snap(Vector2(float(m["x"]), float(m["y"])))
			var sz := float(m["size"])
			draw_rect(Rect2(mp, Vector2(sz, sz)), mcol)

	if _season_weights.z > 0.02:
		for lf in _autumn_leaves:
			var lp := _snap(Vector2(float(lf["x"]), float(lf["y"])))
			var lc: Color = lf["color"]
			lc.a *= _season_weights.z
			draw_rect(Rect2(lp, Vector2(PIXEL_SNAP * 2.0, PIXEL_SNAP)), lc)
			draw_rect(Rect2(lp + Vector2(PIXEL_SNAP, -PIXEL_SNAP), Vector2(PIXEL_SNAP, PIXEL_SNAP * 3.0)), lc)

	if _season_weights.w > 0.02:
		for sf in _snowflakes:
			var sp := _snap(Vector2(float(sf["x"]), float(sf["y"])))
			var sc := Color(0.98, 0.99, 1.0, 0.90 * _season_weights.w)
			if bool(sf["big"]):
				draw_rect(Rect2(sp + Vector2(-PIXEL_SNAP, 0), Vector2(PIXEL_SNAP * 3.0, PIXEL_SNAP)), sc)
				draw_rect(Rect2(sp + Vector2(0, -PIXEL_SNAP), Vector2(PIXEL_SNAP, PIXEL_SNAP * 3.0)), sc)
			else:
				draw_rect(Rect2(sp, Vector2(PIXEL_SNAP, PIXEL_SNAP)), sc)
