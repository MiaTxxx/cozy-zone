extends Node2D

@export var radius: Vector2 = Vector2(9, 3.5)
@export var shadow_color: Color = Color(0.12, 0.08, 0.10, 0.22)


func _ready() -> void:
	# Every world scene draws its opaque ground TileMapLayer at z_index 0, and
	# these shadows are children of the actor/prop (player root, tree root,
	# cottage root), all of which are z_index 0. Forcing -2 therefore put the
	# ellipse *behind* the ground tiles on every map: the node existed and was
	# visible, but nothing ever rendered. Stay in the ground bucket instead --
	# z_index is relative, so a shadow authored at -2 in a .tscn is lifted here,
	# while a deliberately higher z is kept. The parent's y-sort already draws
	# the ellipse under the actor's body, which is all a contact shadow needs.
	z_index = maxi(z_index, 0)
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
