class_name TargetReticle
extends Node2D

var _size_scale: float = 1.0
var _half_size: Vector2 = Vector2(15.0, 11.0)
var _color: Color = Color(1.0, 0.90, 0.45, 0.85)


func set_size_scale(value: float) -> void:
	_size_scale = maxf(0.05, value)


func _ready() -> void:
	top_level = true
	z_index = 18
	visible = false


func show_tile(world_pos: Vector2, color: Color = Color(1.0, 0.90, 0.45, 0.85)) -> void:
	global_position = world_pos
	_color = color
	visible = true
	queue_redraw()


func clear_target() -> void:
	visible = false


func _draw() -> void:
	var hx := _half_size.x
	var hy := _half_size.y
	var seg := 5.0
	var shadow := Color(0.10, 0.08, 0.06, _color.a * 0.65)
	var corners := [
		[Vector2(-hx, -hy), Vector2(1, 0), Vector2(0, 1)],
		[Vector2(hx, -hy), Vector2(-1, 0), Vector2(0, 1)],
		[Vector2(-hx, hy), Vector2(1, 0), Vector2(0, -1)],
		[Vector2(hx, hy), Vector2(-1, 0), Vector2(0, -1)],
	]
	for c in corners:
		var pt: Vector2 = c[0]
		var dx: Vector2 = c[1]
		var dy: Vector2 = c[2]
		draw_line(pt + Vector2(0, 1), pt + dx * seg + Vector2(0, 1), shadow, 2.0)
		draw_line(pt + Vector2(0, 1), pt + dy * seg + Vector2(0, 1), shadow, 2.0)
		draw_line(pt, pt + dx * seg, _color, 1.5)
		draw_line(pt, pt + dy * seg, _color, 1.5)
