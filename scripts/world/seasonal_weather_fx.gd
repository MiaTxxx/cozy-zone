extends CanvasLayer

const VIEW_W := 1920.0
const VIEW_H := 1080.0
const MARGIN := 48.0

var _canvas: Control
var _time: float = 0.0
var _weights: Vector4 = Vector4(1.0, 0.0, 0.0, 0.0)
var _target_weights: Vector4 = Vector4(1.0, 0.0, 0.0, 0.0)
var _w_weather: Vector4 = Vector4(1.0, 0.0, 0.0, 0.0)
var _target_w_weather: Vector4 = Vector4(1.0, 0.0, 0.0, 0.0)
var _snow_weather: float = 0.0
var _target_snow_weather: float = 0.0

var _petals: Array[Dictionary] = []
var _fireflies: Array[Dictionary] = []
var _autumn_leaves: Array[Dictionary] = []
var _snowflakes: Array[Dictionary] = []
var _clouds: Array[Dictionary] = []
var _raindrops: Array[Dictionary] = []
var _splashes: Array[Dictionary] = []

var _fx_rng := RandomNumberGenerator.new()
var _thunder_timer: float = 9.5
var _lightning_flash: float = 0.0
var _lightning_elapsed: float = -1.0

class WeatherSurface extends Control:
	var owner_fx: Node = null

	func _draw() -> void:
		if owner_fx != null and owner_fx.has_method("_draw_weather"):
			owner_fx._draw_weather(self)


func _ready() -> void:
	layer = 15
	_canvas = WeatherSurface.new()
	_canvas.name = "WeatherCanvas"
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.owner_fx = self
	add_child(_canvas)

	_fx_rng.randomize()
	_thunder_timer = _fx_rng.randf_range(7.0, 14.5)
	_init_particles()
	_weights = GameState.get_season_weights(GameState.current_season)
	_target_weights = _weights
	_w_weather = GameState.get_weather_weights(GameState.current_weather)
	_target_w_weather = _w_weather
	_snow_weather = GameState.get_snow_weather_intensity(GameState.current_weather)
	_target_snow_weather = _snow_weather
	GameState.season_changed.connect(_on_season_changed)
	GameState.weather_changed.connect(_on_weather_changed)


func set_immediate_season(season_id: String) -> void:
	_weights = GameState.get_season_weights(season_id)
	_target_weights = _weights
	if _canvas != null:
		_canvas.queue_redraw()


func set_immediate_weather(weather_id: String) -> void:
	_w_weather = GameState.get_weather_weights(weather_id)
	_target_w_weather = _w_weather
	_snow_weather = GameState.get_snow_weather_intensity(weather_id)
	_target_snow_weather = _snow_weather
	if weather_id != "thunderstorm":
		_clear_lightning_flash()
	else:
		_thunder_timer = _fx_rng.randf_range(4.5, 9.5)
	if _canvas != null:
		_canvas.queue_redraw()


func trigger_lightning_flash() -> void:
	_lightning_flash = 1.0
	_lightning_elapsed = 0.0
	AudioManager.play_sfx("thunder_rumble", 0.86, 1.12, -2.5)
	if _canvas != null:
		_canvas.queue_redraw()


func _on_season_changed(new_season: String) -> void:
	_target_weights = GameState.get_season_weights(new_season)


func _on_weather_changed(new_weather: String) -> void:
	_target_w_weather = GameState.get_weather_weights(new_weather)
	_target_snow_weather = GameState.get_snow_weather_intensity(new_weather)
	if new_weather == "thunderstorm":
		_thunder_timer = _fx_rng.randf_range(4.5, 9.5)
	else:
		# A flash armed by the storm must not outlive it: the veil is drawn over the
		# world, so a leftover flash washes out a clear sky. It also stays frozen while
		# the pause menu has the tree paused, because _process stops queueing redraws.
		_clear_lightning_flash()
		if _canvas != null:
			_canvas.queue_redraw()


func _clear_lightning_flash() -> void:
	_lightning_flash = 0.0
	_lightning_elapsed = -1.0

func _init_particles() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261118

	var span_w := VIEW_W + MARGIN * 2.0
	var span_h := VIEW_H + MARGIN * 2.0

	# Spring sakura petals
	_petals.clear()
	for _i in range(42):
		var is_pale := rng.randf() < 0.4
		_petals.append({
			"x": rng.randf_range(0.0, span_w),
			"y": rng.randf_range(0.0, span_h),
			"vx": rng.randf_range(22.0, 44.0),
			"vy": rng.randf_range(34.0, 62.0),
			"sway": rng.randf_range(12.0, 26.0),
			"phase": rng.randf_range(0.0, TAU),
			"size": 4.0 if rng.randf() < 0.65 else 6.0,
			"color": Color(1.0, 0.86, 0.91, 0.9) if is_pale else Color(1.0, 0.68, 0.79, 0.9),
		})

	# Summer golden-emerald fireflies & sunlit motes
	_fireflies.clear()
	for _i in range(34):
		var warm_gold := rng.randf() < 0.55
		_fireflies.append({
			"x": rng.randf_range(0.0, span_w),
			"y": rng.randf_range(0.0, span_h),
			"vx": rng.randf_range(-14.0, 14.0),
			"vy": rng.randf_range(-12.0, 10.0),
			"phase": rng.randf_range(0.0, TAU),
			"pulse_spd": rng.randf_range(1.8, 3.6),
			"color": Color(1.0, 0.95, 0.52, 0.92) if warm_gold else Color(0.76, 1.0, 0.48, 0.90),
		})

	# Autumn swirling maple & oak leaves
	var leaf_palette: Array[Color] = [
		Color(0.90, 0.27, 0.19, 0.94),
		Color(0.95, 0.52, 0.18, 0.94),
		Color(0.94, 0.74, 0.24, 0.94),
		Color(0.72, 0.36, 0.18, 0.92),
	]
	_autumn_leaves.clear()
	for i in range(48):
		_autumn_leaves.append({
			"x": rng.randf_range(0.0, span_w),
			"y": rng.randf_range(0.0, span_h),
			"vx": rng.randf_range(34.0, 68.0),
			"vy": rng.randf_range(40.0, 74.0),
			"sway": rng.randf_range(18.0, 38.0),
			"phase": rng.randf_range(0.0, TAU),
			"color": leaf_palette[i % leaf_palette.size()],
		})

	# Winter 3-layer snowfall (150 snowflakes: far, mid, foreground crystals)
	_snowflakes.clear()
	for i in range(190):
		var depth_tier := 0
		if i >= 140:
			depth_tier = 2 # Foreground large crystal flakes
		elif i >= 65:
			depth_tier = 1 # Mid-ground medium flakes

		var vy := 42.0
		var vx := 10.0
		var sz := 3.0
		var parallax := 0.55
		var alpha := 0.68
		if depth_tier == 1:
			vy = rng.randf_range(58.0, 88.0)
			vx = rng.randf_range(-16.0, 22.0)
			sz = 4.0
			parallax = 0.85
			alpha = 0.86
		elif depth_tier == 2:
			vy = rng.randf_range(88.0, 128.0)
			vx = rng.randf_range(-24.0, 30.0)
			sz = 6.0
			parallax = 1.22
			alpha = 0.96
		else:
			vy = rng.randf_range(34.0, 56.0)
			vx = rng.randf_range(-10.0, 14.0)
			sz = 3.0
			parallax = 0.55
			alpha = 0.65

		_snowflakes.append({
			"x": rng.randf_range(0.0, span_w),
			"y": rng.randf_range(0.0, span_h),
			"vx": vx,
			"vy": vy,
			"sway": rng.randf_range(10.0, 26.0),
			"phase": rng.randf_range(0.0, TAU),
			"size": sz,
			"tier": depth_tier,
			"parallax": parallax,
			"alpha": alpha,
		})

	# Overcast / rain drifting soft cloud shadow bands (14 clusters)
	_clouds.clear()
	for _i in range(14):
		_clouds.append({
			"x": rng.randf_range(0.0, span_w),
			"y": rng.randf_range(0.0, span_h),
			"vx": rng.randf_range(16.0, 34.0),
			"vy": rng.randf_range(2.0, 8.0),
			"w": rng.randf_range(240.0, 410.0),
			"h": rng.randf_range(84.0, 142.0),
			"parallax": rng.randf_range(0.35, 0.58),
			"alpha": rng.randf_range(0.038, 0.068),
		})

	# 3-layer diagonal pixel rain streaks (220 total: 0..124 gentle+storm, 125..219 storm surge)
	_raindrops.clear()
	for i in range(220):
		var r_tier := 0
		if i >= 165 or (i >= 90 and i < 125):
			r_tier = 2
		elif i >= 125 or (i >= 42 and i < 90):
			r_tier = 1

		var r_vy := rng.randf_range(460.0, 560.0)
		var r_vx := -95.0
		var r_len := 14.0
		var r_par := 0.65
		var r_alpha := 0.42
		if r_tier == 1:
			r_vy = rng.randf_range(590.0, 720.0)
			r_vx = -132.0
			r_len = 20.0
			r_par = 0.92
			r_alpha = 0.58
		elif r_tier == 2:
			r_vy = rng.randf_range(740.0, 890.0)
			r_vx = -168.0
			r_len = 26.0
			r_par = 1.20
			r_alpha = 0.74

		_raindrops.append({
			"x": rng.randf_range(0.0, span_w),
			"y": rng.randf_range(0.0, span_h),
			"vx": r_vx,
			"vy": r_vy,
			"len": r_len,
			"tier": r_tier,
			"parallax": r_par,
			"alpha": r_alpha,
			"storm_only": i >= 125,
		})

	# Ground raindrop splash ripples (56 rings, 0.28s cycle)
	_splashes.clear()
	for _i in range(56):
		_splashes.append({
			"x": rng.randf_range(0.0, span_w),
			"y": rng.randf_range(0.0, span_h),
			"t": rng.randf_range(0.0, 0.28),
		})


func _process(delta: float) -> void:
	_time += delta
	_weights = _weights.lerp(_target_weights, clampf(delta * 1.8, 0.0, 1.0))
	_w_weather = _w_weather.lerp(_target_w_weather, clampf(delta * 2.0, 0.0, 1.0))
	_snow_weather = lerpf(_snow_weather, _target_snow_weather, clampf(delta * 2.0, 0.0, 1.0))

	var span_w := VIEW_W + MARGIN * 2.0
	var span_h := VIEW_H + MARGIN * 2.0
	var storm_boost := 1.0 + 0.38 * _w_weather.w

	if _weights.x > 0.01:
		for p in _petals:
			p["x"] = fposmod(float(p["x"]) + (float(p["vx"]) * storm_boost + sin(_time * 1.6 + float(p["phase"])) * float(p["sway"])) * delta, span_w)
			p["y"] = fposmod(float(p["y"]) + float(p["vy"]) * delta, span_h)

	if _weights.y > 0.01:
		for f in _fireflies:
			f["x"] = fposmod(float(f["x"]) + (float(f["vx"]) + sin(_time * 1.3 + float(f["phase"])) * 16.0) * delta, span_w)
			f["y"] = fposmod(float(f["y"]) + (float(f["vy"]) + cos(_time * 1.7 + float(f["phase"])) * 14.0) * delta, span_h)

	if _weights.z > 0.01:
		for lf in _autumn_leaves:
			lf["x"] = fposmod(float(lf["x"]) + (float(lf["vx"]) * storm_boost + sin(_time * 2.1 + float(lf["phase"])) * float(lf["sway"])) * delta, span_w)
			lf["y"] = fposmod(float(lf["y"]) + (float(lf["vy"]) + cos(_time * 2.8 + float(lf["phase"])) * 12.0) * delta, span_h)

	var effective_snow := clampf(maxf(_weights.w, _snow_weather), 0.0, 1.0)
	if effective_snow > 0.01:
		var wind_gust := sin(_time * 0.45) * 14.0 - 28.0 * _w_weather.w - 16.0 * maxf(0.0, _snow_weather - 0.5)
		for s in _snowflakes:
			var drift := float(s["vx"]) + wind_gust + sin(_time * 1.9 + float(s["phase"])) * float(s["sway"])
			s["x"] = fposmod(float(s["x"]) + drift * delta, span_w)
			s["y"] = fposmod(float(s["y"]) + float(s["vy"]) * delta, span_h)
	var cloud_weight := clampf(_w_weather.y + _w_weather.z + _w_weather.w, 0.0, 1.0)
	if cloud_weight > 0.01:
		var cloud_spd := 1.0 + 0.55 * _w_weather.w
		for cl in _clouds:
			cl["x"] = fposmod(float(cl["x"]) + float(cl["vx"]) * cloud_spd * delta, span_w)
			cl["y"] = fposmod(float(cl["y"]) + float(cl["vy"]) * delta, span_h)

	var rain_total := _w_weather.z + _w_weather.w
	if rain_total > 0.01:
		var wind_slant := 1.0 + 0.34 * _w_weather.w
		for rd in _raindrops:
			if bool(rd["storm_only"]) and _w_weather.w <= 0.01:
				continue
			rd["x"] = fposmod(float(rd["x"]) + float(rd["vx"]) * wind_slant * delta, span_w)
			rd["y"] = fposmod(float(rd["y"]) + float(rd["vy"]) * wind_slant * delta, span_h)

	if rain_total > 0.05:
		for sp in _splashes:
			var nt := float(sp["t"]) + delta
			if nt >= 0.28:
				nt = fposmod(nt, 0.28)
				sp["x"] = _fx_rng.randf_range(0.0, span_w)
				sp["y"] = _fx_rng.randf_range(0.0, span_h)
			sp["t"] = nt

	if _w_weather.w > 0.45:
		_thunder_timer -= delta
		if _thunder_timer <= 0.0:
			_thunder_timer = _fx_rng.randf_range(7.0, 14.5)
			trigger_lightning_flash()

	if _lightning_elapsed >= 0.0:
		_lightning_elapsed += delta
		if _lightning_elapsed >= 0.45:
			_lightning_flash = 0.0
			_lightning_elapsed = -1.0
		else:
			# Crisp double-peak decay curve within 0.45s
			var u := _lightning_elapsed / 0.45
			var p1 := exp(-pow((u - 0.06) / 0.14, 2.0))
			var p2 := 0.78 * exp(-pow((u - 0.42) / 0.16, 2.0))
			_lightning_flash = clampf(maxf(p1, p2) * (1.0 - u * 0.45), 0.0, 1.0)

	if _canvas != null:
		_canvas.queue_redraw()

func _project_pos(px: float, py: float, cam_pos: Vector2, parallax: float) -> Vector2:
	var span_w := VIEW_W + MARGIN * 2.0
	var span_h := VIEW_H + MARGIN * 2.0
	var sx := fposmod(px - cam_pos.x * 2.0 * parallax, span_w) - MARGIN
	var sy := fposmod(py - cam_pos.y * 2.0 * parallax, span_h) - MARGIN
	return Vector2(roundf(sx / 2.0) * 2.0, roundf(sy / 2.0) * 2.0)


func _draw_weather(ctrl: Control) -> void:
	var cam := get_viewport().get_camera_2d()
	var cam_pos := cam.get_screen_center_position() if cam != null else Vector2.ZERO
	var rect_size := ctrl.size if ctrl.size.x > 10.0 else Vector2(VIEW_W, VIEW_H)

	# Sunny warm golden sunlight halo in top-left corner
	if _w_weather.x > 0.02:
		var sun_pulse := 0.88 + 0.12 * sin(_time * 0.9)
		var sun_a := _w_weather.x * sun_pulse * (1.0 - 0.35 * _weights.w)
		ctrl.draw_rect(Rect2(Vector2.ZERO, Vector2(rect_size.x * 0.52, rect_size.y * 0.46)), Color(1.0, 0.94, 0.72, 0.032 * sun_a))
		ctrl.draw_rect(Rect2(Vector2.ZERO, Vector2(rect_size.x * 0.30, rect_size.y * 0.28)), Color(1.0, 0.95, 0.76, 0.045 * sun_a))
		ctrl.draw_rect(Rect2(Vector2.ZERO, Vector2(rect_size.x * 0.16, rect_size.y * 0.16)), Color(1.0, 0.97, 0.82, 0.052 * sun_a))

	# Overcast / rain / thunderstorm atmospheric veil & drifting soft cloud bands
	var cloud_w := clampf(_w_weather.y * 0.65 + _w_weather.z * 0.85 + _w_weather.w * 1.15, 0.0, 1.15)
	if cloud_w > 0.01:
		ctrl.draw_rect(Rect2(Vector2.ZERO, rect_size), Color(0.16, 0.22, 0.32, 0.10 * cloud_w))
		for cl in _clouds:
			var cpos := _project_pos(float(cl["x"]), float(cl["y"]), cam_pos, float(cl["parallax"]))
			var cw := float(cl["w"])
			var ch := float(cl["h"])
			var ca := float(cl["alpha"]) * clampf(_w_weather.y + _w_weather.z * 1.05 + _w_weather.w * 1.25, 0.0, 1.25)
			var c_soft := Color(0.12, 0.17, 0.26, ca * 0.45)
			var c_mid := Color(0.12, 0.17, 0.26, ca * 0.72)
			ctrl.draw_rect(Rect2(cpos - Vector2(cw * 0.50, ch * 0.18), Vector2(cw, ch * 0.36)), c_soft)
			ctrl.draw_rect(Rect2(cpos - Vector2(cw * 0.38, ch * 0.34), Vector2(cw * 0.76, ch * 0.68)), c_soft)
			ctrl.draw_rect(Rect2(cpos - Vector2(cw * 0.24, ch * 0.46), Vector2(cw * 0.48, ch * 0.92)), c_mid)

	# Subtle seasonal atmospheric veil
	if _weights.y > 0.02:
		ctrl.draw_rect(Rect2(Vector2.ZERO, rect_size), Color(1.0, 0.96, 0.78, 0.035 * _weights.y * (1.0 - 0.5 * cloud_w)))
	if _weights.z > 0.02:
		ctrl.draw_rect(Rect2(Vector2.ZERO, rect_size), Color(1.0, 0.78, 0.48, 0.045 * _weights.z * (1.0 - 0.4 * cloud_w)))
	var effective_snow := clampf(maxf(_weights.w, _snow_weather), 0.0, 1.0)
	if effective_snow > 0.02:
		var snow_veil_alpha := maxf(0.075 * _weights.w, 0.04 * clampf(_snow_weather / 0.48, 0.0, 1.0) + 0.035 * clampf((_snow_weather - 0.48) / 0.52, 0.0, 1.0))
		ctrl.draw_rect(Rect2(Vector2.ZERO, rect_size), Color(0.86, 0.93, 1.0, snow_veil_alpha))
	# 1. Spring sakura petals
	if _weights.x > 0.01:
		for p in _petals:
			var pos := _project_pos(float(p["x"]), float(p["y"]), cam_pos, 0.85)
			var c: Color = p["color"]
			c.a *= _weights.x
			var sz := float(p["size"])
			var flip := sin(_time * 4.5 + float(p["phase"])) > 0.0
			ctrl.draw_rect(Rect2(pos, Vector2(sz, sz * 0.65 if flip else sz)), c)
			ctrl.draw_rect(Rect2(pos + Vector2(2.0, 2.0), Vector2(sz * 0.65, sz * 0.65)), c)

	# 2. Summer glowing fireflies (softly sheltered during heavy rain)
	var firefly_vis := _weights.y * clampf(1.0 - (_w_weather.z * 0.55 + _w_weather.w * 0.80), 0.15, 1.0)
	if firefly_vis > 0.01:
		for f in _fireflies:
			var pos := _project_pos(float(f["x"]), float(f["y"]), cam_pos, 0.9)
			var pulse := 0.25 + 0.75 * (0.5 + 0.5 * sin(_time * float(f["pulse_spd"]) + float(f["phase"])))
			var core: Color = f["color"]
			core.a *= firefly_vis * pulse
			var glow := Color(core.r, core.g, core.b, core.a * 0.28)
			ctrl.draw_rect(Rect2(pos - Vector2(4.0, 4.0), Vector2(12.0, 12.0)), glow)
			ctrl.draw_rect(Rect2(pos, Vector2(4.0, 4.0)), core)
	# 3. Autumn maple & oak leaves
	if _weights.z > 0.01:
		for lf in _autumn_leaves:
			var pos := _project_pos(float(lf["x"]), float(lf["y"]), cam_pos, 0.9)
			var c: Color = lf["color"]
			c.a *= _weights.z
			var spin := int(floor((_time * 3.5 + float(lf["phase"])) * 2.0)) % 3
			if spin == 0:
				ctrl.draw_rect(Rect2(pos, Vector2(6.0, 4.0)), c)
				ctrl.draw_rect(Rect2(pos + Vector2(2.0, -2.0), Vector2(4.0, 8.0)), c)
			elif spin == 1:
				ctrl.draw_rect(Rect2(pos, Vector2(8.0, 4.0)), c)
				ctrl.draw_rect(Rect2(pos + Vector2(2.0, 4.0), Vector2(4.0, 2.0)), c)
			else:
				ctrl.draw_rect(Rect2(pos, Vector2(4.0, 6.0)), c)
				ctrl.draw_rect(Rect2(pos + Vector2(-2.0, 2.0), Vector2(8.0, 2.0)), c)

	# 4. Winter multi-layer snowfall
	if effective_snow > 0.01:
		var is_light_only := (_weights.w < 0.15 and _snow_weather > 0.01 and _snow_weather < 0.65)
		for idx in range(_snowflakes.size()):
			var s: Dictionary = _snowflakes[idx]
			var tier := int(s["tier"])
			if is_light_only and (tier == 2 or (idx % 2 == 1)):
				continue
			var pos := _project_pos(float(s["x"]), float(s["y"]), cam_pos, float(s["parallax"]))
			var flake_scale := clampf(effective_snow / 0.48, 0.0, 1.0) if is_light_only else effective_snow
			var a := float(s["alpha"]) * flake_scale
			var snow_col := Color(1.0, 1.0, 1.0, a)
			var frost_rim := Color(0.45, 0.62, 0.84, a * 0.72)
			var sz := float(s["size"])
			if tier == 2:
				ctrl.draw_rect(Rect2(pos + Vector2(-3.0, 1.0), Vector2(sz + 6.0, 2.0)), frost_rim)
				ctrl.draw_rect(Rect2(pos + Vector2(1.0, -3.0), Vector2(2.0, sz + 6.0)), frost_rim)
				ctrl.draw_rect(Rect2(pos - Vector2(1.0, 1.0), Vector2(sz + 2.0, sz + 2.0)), frost_rim)
				ctrl.draw_rect(Rect2(pos + Vector2(-2.0, 1.0), Vector2(sz + 4.0, 2.0)), snow_col)
				ctrl.draw_rect(Rect2(pos + Vector2(1.0, -2.0), Vector2(2.0, sz + 4.0)), snow_col)
				ctrl.draw_rect(Rect2(pos, Vector2(sz, sz)), snow_col)
			elif tier == 1:
				ctrl.draw_rect(Rect2(pos - Vector2(1.0, 1.0), Vector2(sz + 2.0, sz + 2.0)), frost_rim)
				ctrl.draw_rect(Rect2(pos, Vector2(sz, sz)), snow_col)
			else:
				ctrl.draw_rect(Rect2(pos + Vector2(0.0, 1.0), Vector2(sz, sz)), frost_rim)
				ctrl.draw_rect(Rect2(pos, Vector2(sz, sz)), snow_col)

	# 5. Ground raindrop splash pixel rings (active in rainy & thunderstorm)
	var rain_vis := clampf(_w_weather.z + _w_weather.w, 0.0, 1.0)
	if (_w_weather.z + _w_weather.w) > 0.05:
		for sp in _splashes:
			var spos := _project_pos(float(sp["x"]), float(sp["y"]), cam_pos, 1.0)
			var u := clampf(float(sp["t"]) / 0.28, 0.0, 1.0)
			var rad := roundf(lerpf(2.0, 9.0 + 3.0 * _w_weather.w, u))
			var sa := (1.0 - u) * (0.46 * _w_weather.z + 0.68 * _w_weather.w)
			var scol := Color(0.80, 0.91, 1.0, sa)
			var rw := rad * 2.0
			var rh := maxf(2.0, roundf(rad * 0.85))
			ctrl.draw_rect(Rect2(spos + Vector2(-rad, -rh * 0.5), Vector2(rw, 2.0)), scol)
			ctrl.draw_rect(Rect2(spos + Vector2(-rad, rh * 0.5), Vector2(rw, 2.0)), scol)
			ctrl.draw_rect(Rect2(spos + Vector2(-rad - 2.0, -rh * 0.25), Vector2(2.0, maxf(2.0, rh * 0.5))), scol)
			ctrl.draw_rect(Rect2(spos + Vector2(rad, -rh * 0.25), Vector2(2.0, maxf(2.0, rh * 0.5))), scol)

	# 6. Multi-layer parallax diagonal pixel rain streaks
	if rain_vis > 0.01:
		var slant_ratio := 0.22 + 0.08 * _w_weather.w
		for rd in _raindrops:
			var storm_only := bool(rd["storm_only"])
			var w_factor := _w_weather.w if storm_only else rain_vis
			if w_factor <= 0.01:
				continue
			var rpos := _project_pos(float(rd["x"]), float(rd["y"]), cam_pos, float(rd["parallax"]))
			var rlen := float(rd["len"]) * (1.0 + 0.22 * _w_weather.w)
			var rtier := int(rd["tier"])
			var ra := float(rd["alpha"]) * w_factor
			var rcol := Color(0.76, 0.89, 1.0, ra)
			var rhi := Color(0.92, 0.97, 1.0, ra * 0.85)
			var end_pt := rpos + Vector2(-rlen * slant_ratio, rlen)
			var width_px := 2.0 if rtier >= 1 else 1.5
			ctrl.draw_line(rpos, end_pt, rcol, width_px)
			if rtier == 2:
				ctrl.draw_line(rpos + Vector2(0.0, rlen * 0.45), end_pt, rhi, 2.0)

	# 7. Thunderstorm cool-white lightning veil (peaks up to alpha = 0.36)
	if _lightning_flash > 0.005:
		var flash_alpha := clampf(_lightning_flash * 0.36, 0.0, 0.36)
		ctrl.draw_rect(Rect2(Vector2.ZERO, rect_size), Color(0.90, 0.95, 1.0, flash_alpha))
