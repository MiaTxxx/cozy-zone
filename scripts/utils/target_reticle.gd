class_name TargetReticle
extends Node2D

# Intentionally invisible stub. This node used to be intended as a world-space
# target box, but nothing ever drew into it: player.gd only calls clear_target()
# and set_size_scale(), and verify_game.gd asserts the node stays hidden so the
# scene never shows box clutter. It is kept (instead of deleted) because the
# player scene and those assertions reference it by name.
var _size_scale: float = 1.0


func set_size_scale(value: float) -> void:
	# Fed from the map camera zoom so a future draw() can stay screen-sized.
	_size_scale = maxf(0.05, value)


func _ready() -> void:
	top_level = true
	z_index = 18
	visible = false


func clear_target() -> void:
	visible = false
