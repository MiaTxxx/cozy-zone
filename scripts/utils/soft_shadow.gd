extends Node2D

@export var radius: Vector2 = Vector2(9, 3.5)
@export var shadow_color: Color = Color(0.12, 0.08, 0.10, 0.22)


func _ready() -> void:
	z_index = -2
	queue_redraw()


func _draw() -> void:
	for layer in range(3):
		var shrink := 1.0 - float(layer) * 0.24
		var points := PackedVector2Array()
		for i in range(20):
			var angle := TAU * float(i) / 20.0
			points.append(Vector2(cos(angle) * radius.x, sin(angle) * radius.y) * shrink)
		var color := shadow_color
		color.a = shadow_color.a * (0.34 + float(layer) * 0.12)
		draw_colored_polygon(points, color)
