class_name StatBar
extends Control

@export var fill_color: Color = Color(0.42, 0.78, 0.34, 1.0)
@export var low_color: Color = Color(0.86, 0.24, 0.2, 1.0)
@export var track_color: Color = Color(0.22, 0.16, 0.12, 0.92)
@export var border_color: Color = Color(0.96, 0.9, 0.76, 0.95)
@export var segment_count: int = 7
@export var low_threshold: float = 0.2
@export var vertical: bool = false
@export var emblem_text: String = ""

var value: float = 100.0
var max_value: float = 100.0
var _pulse: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)


func set_values(new_value: float, new_max: float) -> void:
	# clampf()/maxf() pass NaN straight through: one NaN made value/max_value NaN
	# for good, so get_ratio() returned NaN, the bar drew no liquid at all (a
	# dead-looking tube) and the low-bar pulse could never trigger. +INF still
	# reads as "full", every other non-finite input falls back to empty / 1.0.
	max_value = maxf(0.001, new_max) if is_finite(new_max) else 1.0
	var safe_value := 0.0
	if is_finite(new_value):
		safe_value = new_value
	elif is_inf(new_value) and new_value > 0.0:
		safe_value = max_value
	value = clampf(safe_value, 0.0, max_value)
	queue_redraw()


func get_ratio() -> float:
	# Also covers fields poisoned by a direct assignment (set_values is not the
	# only writer in a test or a debug tool).
	var cap := max_value if is_finite(max_value) and max_value > 0.001 else 0.001
	var cur := value if is_finite(value) else 0.0
	return clampf(cur / cap, 0.0, 1.0)


func _process(delta: float) -> void:
	if get_ratio() <= low_threshold and is_visible_in_tree():
		_pulse += delta * 22.0
		queue_redraw()


func _resolve_vertical_liquid_color(ratio: float) -> Color:
	var is_health := (emblem_text == "H" or fill_color.r > fill_color.g + 0.15)
	if is_health:
		if ratio <= low_threshold:
			var flash := 0.5 + 0.5 * sin(_pulse * 1.3)
			return Color(0.88, 0.18, 0.16, 1.0).lerp(Color(1.0, 0.36, 0.28, 1.0), flash)
		return Color(0.76, 0.22, 0.20, 1.0).lerp(Color(0.90, 0.32, 0.28, 1.0), ratio)
	# Stamina / Energy: emerald > 0.55 -> amber 0.25..0.55 -> crimson <= 0.25
	if ratio > 0.55:
		var t := (ratio - 0.55) / 0.45
		return Color(0.94, 0.73, 0.24, 1.0).lerp(Color(0.35, 0.78, 0.30, 1.0), clampf(t * 1.4, 0.0, 1.0))
	if ratio > 0.25:
		var t2 := (ratio - 0.25) / 0.30
		return Color(0.90, 0.24, 0.20, 1.0).lerp(Color(0.94, 0.73, 0.24, 1.0), t2)
	var flash_e := 0.5 + 0.5 * sin(_pulse * 1.3)
	return Color(0.86, 0.20, 0.16, 1.0).lerp(Color(1.0, 0.42, 0.24, 1.0), flash_e)


func _draw_cap_emblem(cx: float, cy: float) -> void:
	draw_circle(Vector2(cx, cy), 8.5, Color(0.24, 0.17, 0.15, 1.0))
	draw_circle(Vector2(cx, cy), 7.2, Color(0.88, 0.68, 0.28, 1.0))
	draw_circle(Vector2(cx, cy), 5.6, Color(0.32, 0.20, 0.14, 1.0))
	if emblem_text == "H":
		# Crisp pixel heart emblem
		var hc := Color(0.94, 0.26, 0.26, 1.0)
		draw_rect(Rect2(cx - 3.0, cy - 2.5, 2.5, 2.5), hc, true)
		draw_rect(Rect2(cx + 0.5, cy - 2.5, 2.5, 2.5), hc, true)
		draw_rect(Rect2(cx - 3.5, cy - 1.0, 7.0, 2.2), hc, true)
		draw_rect(Rect2(cx - 2.2, cy + 1.0, 4.4, 1.6), hc, true)
		draw_rect(Rect2(cx - 1.0, cy + 2.4, 2.0, 1.4), hc, true)
		draw_rect(Rect2(cx - 2.4, cy - 2.0, 1.2, 1.2), Color(1.0, 0.75, 0.75, 1.0), true)
	else:
		# Crisp vitality bolt / sprout gold-green crest
		var ec := Color(0.46, 0.88, 0.36, 1.0)
		var hi := Color(1.0, 0.93, 0.46, 1.0)
		draw_rect(Rect2(cx - 0.8, cy - 3.6, 2.6, 2.4), hi, true)
		draw_rect(Rect2(cx - 2.4, cy - 1.4, 4.8, 2.0), hi, true)
		draw_rect(Rect2(cx - 1.6, cy + 0.6, 2.8, 2.6), ec, true)
		draw_rect(Rect2(cx - 0.6, cy + 2.6, 1.6, 1.4), ec, true)


func _draw_vertical_tube(w: float, h: float, ratio: float) -> void:
	var shake := sin(_pulse) * 1.4 if ratio <= low_threshold else 0.0
	var x0 := floorf(shake)
	var cap_h := 20.0
	var tube_y := cap_h - 1.0
	var tube_h := maxf(24.0, h - tube_y - 1.0)
	var tube_margin := 3.0
	var tube_w := maxf(10.0, w - tube_margin * 2.0)
	var tx := x0 + tube_margin

	# Outer wooden tube casing + bottom brass foot
	draw_rect(Rect2(tx - 1.0, tube_y, tube_w + 2.0, tube_h), Color(0.24, 0.17, 0.15, 1.0), true)
	draw_rect(Rect2(tx, tube_y + 1.0, tube_w, tube_h - 2.0), Color(0.68, 0.43, 0.24, 1.0), true)
	draw_rect(Rect2(tx + 1.0, tube_y + 1.0, 2.0, tube_h - 2.0), Color(0.85, 0.60, 0.35, 1.0), true)
	draw_rect(Rect2(tx - 2.0, tube_y + tube_h - 4.0, tube_w + 4.0, 4.0), Color(0.24, 0.17, 0.15, 1.0), true)
	draw_rect(Rect2(tx - 1.0, tube_y + tube_h - 3.0, tube_w + 2.0, 2.0), Color(0.86, 0.66, 0.28, 1.0), true)

	# Dark glass inner channel
	var gx := tx + 3.0
	var gy := tube_y + 3.0
	var gw := maxf(4.0, tube_w - 6.0)
	var gh := maxf(8.0, tube_h - 7.0)
	draw_rect(Rect2(gx - 1.0, gy - 1.0, gw + 2.0, gh + 2.0), Color(0.18, 0.12, 0.10, 1.0), true)
	draw_rect(Rect2(gx, gy, gw, gh), Color(0.12, 0.11, 0.13, 0.95), true)

	# Rising liquid column from bottom
	var fill_h := 0.0
	if ratio > 0.0:
		# roundf() alone erased the last pixel of the tube (1/270 energy -> 0 px),
		# so a living-but-nearly-empty bar looked identical to a dead one.
		fill_h = maxf(1.0, roundf(gh * ratio))
	if fill_h > 0.0:
		var liq_col := _resolve_vertical_liquid_color(ratio)
		var fy := gy + gh - fill_h
		draw_rect(Rect2(gx, fy, gw, fill_h), liq_col, true)
		# Left highlight & right depth shade on liquid
		draw_rect(Rect2(gx + 1.0, fy, maxf(1.0, gw * 0.25), fill_h), Color(1.0, 1.0, 1.0, 0.28), true)
		draw_rect(Rect2(gx + gw - 2.0, fy, 2.0, fill_h), Color(0.0, 0.0, 0.0, 0.22), true)
		# Meniscus glow line at top of liquid
		draw_rect(Rect2(gx, fy, gw, minf(2.0, fill_h)), Color(1.0, 0.98, 0.86, 0.65), true)

	# Glass wall specular highlight & 8 horizontal graduation ticks
	draw_rect(Rect2(gx + 1.0, gy + 1.0, 1.5, gh - 2.0), Color(0.92, 0.97, 1.0, 0.20), true)
	var ticks := maxi(4, segment_count)
	for i in range(1, ticks):
		var ty_line := floorf(gy + gh * float(i) / float(ticks))
		var tick_w := gw if (i % 2 == 0) else floorf(gw * 0.6)
		draw_line(Vector2(gx + gw - tick_w, ty_line), Vector2(gx + gw, ty_line), Color(0.08, 0.06, 0.05, 0.42), 1.0)

	# Carved wooden cap & emblem medallion at top
	draw_rect(Rect2(x0 + 1.0, 2.0, w - 2.0, 14.0), Color(0.24, 0.17, 0.15, 1.0), true)
	draw_rect(Rect2(x0 + 2.0, 3.0, w - 4.0, 3.0), Color(0.88, 0.64, 0.38, 1.0), true)
	draw_rect(Rect2(x0 + 2.0, 6.0, w - 4.0, 9.0), Color(0.68, 0.43, 0.24, 1.0), true)
	if ratio <= low_threshold:
		var warn_a := 0.35 + 0.45 * (0.5 + 0.5 * sin(_pulse * 1.4))
		draw_rect(Rect2(x0 + 1.0, 2.0, w - 2.0, 14.0), Color(1.0, 0.32, 0.22, warn_a), false, 1.5)
	_draw_cap_emblem(x0 + w * 0.5, 10.5)


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w <= 2.0 or h <= 2.0:
		return
	var ratio := get_ratio()
	if vertical:
		_draw_vertical_tube(w, h, ratio)
		return
	var shake := 0.0
	if ratio <= low_threshold:
		shake = sin(_pulse) * 1.2
	var track := Rect2(1.0 + shake, 1.0, w - 2.0, h - 2.0)
	draw_rect(Rect2(0, 0, w, h), Color(0.1, 0.07, 0.05, 0.9), true)
	draw_rect(track, track_color, true)
	draw_rect(Rect2(0, 0, w, h), border_color, false, 1.0)

	var fill_w := 0.0
	if ratio > 0.0:
		fill_w = maxf(1.0, track.size.x * ratio)
	if fill_w > 0.0:
		var color := low_color if ratio <= low_threshold else fill_color
		var fill_rect := Rect2(track.position.x, track.position.y, fill_w, track.size.y)
		draw_rect(fill_rect, color, true)
		draw_rect(Rect2(fill_rect.position.x, fill_rect.position.y, fill_w, maxf(1.0, fill_rect.size.y * 0.28)), Color(1, 1, 1, 0.22), true)
		draw_rect(Rect2(fill_rect.position.x, fill_rect.position.y + fill_rect.size.y - 1.0, fill_w, 1.0), Color(0, 0, 0, 0.25), true)
		for i in range(1, segment_count):
			var sx := track.position.x + track.size.x * float(i) / float(segment_count)
			if sx <= track.position.x + fill_w:
				draw_line(Vector2(sx, track.position.y + 1.0), Vector2(sx, track.position.y + track.size.y - 1.0), Color(0.1, 0.07, 0.05, 0.28), 1.0)
