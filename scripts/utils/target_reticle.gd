class_name TargetReticle
extends Node2D

var reticle_color: Color = Color(0.30, 0.92, 0.48, 0.0)
var box_half_size: Vector2 = Vector2.ZERO
var _size_scale: float = 1.0


func set_size_scale(value: float) -> void:
	_size_scale = maxf(0.05, value)


func _ready() -> void:
	top_level = true
	z_index = 18
	visible = false


func set_target(_target_pos: Vector2, _is_matched: bool, _half_extents: Vector2 = Vector2(10.0, 7.0)) -> void:
	visible = false


func clear_target() -> void:
	visible = false
