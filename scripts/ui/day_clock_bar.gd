class_name DayClockBar
extends Control

const HAND_LEN_SCALE := 0.72
const HAND_MARKER_RADIUS := 4.6

var ratio: float = 0.0
var phase: String = "清晨"


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	tooltip_text = "06:00 → 次日 02:00"


func set_clock(new_ratio: float, new_phase: String) -> void:
	# clampf() lets NaN straight through, and a NaN ratio reached _draw() as a
	# non-finite needle tip: every frame then spammed "Vector2 cannot be
	# normalized" and drew no hand at all. Treat a non-finite clock as 06:00.
	ratio = clampf(new_ratio if is_finite(new_ratio) else 0.0, 0.0, 1.0)
	phase = new_phase
	queue_redraw()


func _sky_color_for_ratio(r: float) -> Color:
	if r < 0.20:
		return Color(0.95, 0.73, 0.76, 1.0).lerp(Color(0.52, 0.79, 0.96, 1.0), r / 0.20)
	var noon := Color(0.52, 0.79, 0.96, 1.0)
	var dusk_blue := Color(0.38, 0.72, 0.95, 1.0)
	if r < 0.60:
		return noon.lerp(dusk_blue, (r - 0.20) / 0.40)
	# Dusk has to leave the daytime blue and land exactly on the night navy at
	# 0.75. The old palette cut blue -> orange in a single clock tick at 0.60
	# (rgb delta 0.86) and lavender -> navy in one tick at 0.75 (delta 0.34).
	var sunset := Color(0.96, 0.60, 0.32, 1.0)
	var lavender := Color(0.48, 0.34, 0.62, 1.0)
	var night := Color(0.20, 0.23, 0.46, 1.0)
	if r < 0.68:
		return dusk_blue.lerp(sunset, (r - 0.60) / 0.08)
	if r < 0.72:
		return sunset.lerp(lavender, (r - 0.68) / 0.04)
	if r < 0.75:
		return lavender.lerp(night, (r - 0.72) / 0.03)
	return night.lerp(Color(0.11, 0.13, 0.28, 1.0), clampf((r - 0.75) / 0.25, 0.0, 1.0))


func _draw_semicircle_poly(center: Vector2, radius: float, col: Color, steps: int = 24) -> void:
	var pts := PackedVector2Array()
	pts.append(center)
	for i in range(steps + 1):
		var a := PI + PI * float(i) / float(steps)
		pts.append(center + Vector2(cos(a), sin(a)) * radius)
	draw_colored_polygon(pts, col)
	draw_arc(center, radius, PI, TAU, 64, col, 1.0, true)


func dome_center() -> Vector2:
	return Vector2(floorf(size.x * 0.5), floorf(size.y - 9.0))


func dome_sky_radius() -> float:
	return minf(size.x * 0.47, size.y - 11.0) - 5.0


func hand_marker_radius() -> float:
	# The sun/moon disc at the tip shrinks with the dome so a squeezed clock
	# keeps it inside the sky instead of spilling over the rim.
	return minf(HAND_MARKER_RADIUS, maxf(1.0, dome_sky_radius() * 0.25))


func hand_tip() -> Vector2:
	# The dial's two ends (06:00 and 02:00) sit exactly on the dome diameter,
	# where the rim and the wooden plinth are painted: mapping ratio 0.0/1.0
	# straight onto it laid the hand flat and cut the sun/moon marker in half
	# with the base. Both ends are reachable every day (get_clock_ratio() is
	# exactly 0.0 at 06:00 and exactly 1.0 at 02:00), so inset the sweep by
	# asin(marker / len) at both ends: the whole marker then stays in the dome
	# for every ratio.
	var sky_r := dome_sky_radius()
	var marker := hand_marker_radius()
	var hand_len := minf(maxf(0.0, sky_r) * HAND_LEN_SCALE, maxf(1.0, sky_r - marker - 1.0))
	var inset := asin(clampf(marker / maxf(hand_len, 0.001), 0.0, 1.0))
	var angle := PI + inset + clampf(ratio, 0.0, 1.0) * (PI - 2.0 * inset)
	return dome_center() + Vector2(cos(angle), sin(angle)) * hand_len


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w <= 8.0 or h <= 8.0:
		return

	var center := dome_center()
	var outer_r := minf(w * 0.47, h - 11.0)
	if outer_r <= 8.0:
		return
	var brass_r := outer_r - 2.5
	var sky_r := dome_sky_radius()

	# Outer dark walnut rim + warm oak bevel + brass inner ring
	_draw_semicircle_poly(center, outer_r + 1.0, Color(0.24, 0.17, 0.15, 1.0), 28)
	_draw_semicircle_poly(center, outer_r - 0.5, Color(0.62, 0.38, 0.21, 1.0), 28)
	_draw_semicircle_poly(center, brass_r, Color(0.88, 0.68, 0.28, 1.0), 28)

	# Sky dome
	var sky_col := _sky_color_for_ratio(ratio)
	_draw_semicircle_poly(center, sky_r, sky_col, 28)
	# Soft upper horizon sheen
	var horizon_col := sky_col.lightened(0.18 if ratio < 0.72 else 0.08)
	_draw_semicircle_poly(center, sky_r * 0.62, horizon_col, 20)

	# Twinkling pixel stars at night
	if ratio >= 0.72:
		var star_alpha := clampf((ratio - 0.72) / 0.12, 0.0, 1.0)
		var star_offsets := [
			Vector2(-sky_r * 0.52, -sky_r * 0.42),
			Vector2(-sky_r * 0.18, -sky_r * 0.68),
			Vector2(sky_r * 0.26, -sky_r * 0.62),
			Vector2(sky_r * 0.55, -sky_r * 0.34),
		]
		for st in star_offsets:
			draw_rect(Rect2(center + st, Vector2(2, 2)), Color(1.0, 0.97, 0.82, star_alpha), true)

	# Subtle pastoral meadow silhouette along base of dome
	var hill_col := Color(0.32, 0.56, 0.28, 0.85) if ratio < 0.72 else Color(0.16, 0.26, 0.28, 0.90)
	draw_rect(Rect2(center.x - sky_r + 1.0, center.y - 4.0, (sky_r - 1.0) * 2.0, 4.0), hill_col, true)

	# 5 brass hour studs along arc (06:00, 11:00, 16:00, 21:00, 02:00)
	for i in range(5):
		var tick_a := PI + PI * float(i) / 4.0
		var tick_pos := center + Vector2(cos(tick_a), sin(tick_a)) * (sky_r - 2.0)
		draw_circle(tick_pos, 1.4, Color(0.98, 0.88, 0.52, 0.95))

	# Carved wooden base plinth
	var base_rect := Rect2(center.x - outer_r - 1.0, center.y, (outer_r + 1.0) * 2.0, 7.0)
	draw_rect(base_rect, Color(0.24, 0.17, 0.15, 1.0), true)
	draw_rect(Rect2(base_rect.position.x + 1.0, base_rect.position.y + 1.0, base_rect.size.x - 2.0, 2.0), Color(0.85, 0.61, 0.36, 1.0), true)
	draw_rect(Rect2(base_rect.position.x + 1.0, base_rect.position.y + 3.0, base_rect.size.x - 2.0, 3.0), Color(0.58, 0.35, 0.20, 1.0), true)

	# Rotating brass clock hand + sun/moon tip
	var marker := hand_marker_radius()
	var tip := hand_tip()
	draw_line(center, tip, Color(0.24, 0.16, 0.12, 0.95), 3.0, true)
	draw_line(center, tip, Color(0.98, 0.84, 0.42, 1.0), 1.6, true)

	if ratio < 0.72:
		draw_circle(tip, marker, Color(0.24, 0.16, 0.12, 0.95))
		draw_circle(tip, marker - 1.0, Color(0.98, 0.74, 0.24, 1.0))
		draw_circle(tip, maxf(1.0, marker - 2.6), Color(1.0, 0.97, 0.76, 1.0))
	else:
		draw_circle(tip, marker, Color(0.20, 0.18, 0.28, 0.95))
		draw_circle(tip, marker - 1.0, Color(0.94, 0.96, 1.0, 1.0))
		draw_circle(tip + Vector2(1.4, -0.9), maxf(1.0, marker - 2.0), sky_col)

	# Brass center pivot cap
	draw_circle(center, 4.2, Color(0.24, 0.17, 0.15, 1.0))
	draw_circle(center, 2.8, Color(0.92, 0.72, 0.30, 1.0))
	draw_circle(center + Vector2(-0.6, -0.6), 1.1, Color(1.0, 0.95, 0.72, 1.0))
