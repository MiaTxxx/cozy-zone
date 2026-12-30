extends Node2D

# Open timber gate. The threshold stays clear for players passing on the road.
func _ready() -> void:
	var fence := StaticBody2D.new()
	for side in [-1, 1]:
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(31, 4)
		col.position = Vector2(side * 26.5, -2)
		col.shape = shape
		fence.add_child(col)
	add_child(fence)


func _draw() -> void:
	for side in [-1, 1]:
		draw_set_transform(Vector2.ZERO, 0, Vector2(side, 1))
		draw_rect(Rect2(11, -2, 32, 4), Color(0.24, 0.14, 0.08, 0.32))
		for y in [-10, -5]:
			_board(15, y, 26, 4)
		for x in [21, 29, 37]:
			_board(x, -13, 5, 14)
		_board(11, -24, 7, 25)
		_board(10, -25, 9, 4)
		draw_rect(Rect2(12, -20, 5, 7), Color("583222"))
		draw_rect(Rect2(13, -19, 3, 5), Color("ffb345"))
		draw_rect(Rect2(14, -19, 2, 4), Color("fff4bc"))
		for x in [18, 26, 34, 40]:
			draw_rect(Rect2(x, -3, 4, 4), Color("4b7338"))
			draw_rect(Rect2(x + 1, -5, 3, 3), Color("91b846"))
			draw_rect(Rect2(x, -5, 2, 2), Color("ffdf97"))
	_board(-18, -30, 36, 6)
	_board(-14, -33, 28, 4)
	draw_rect(Rect2(-4, -29, 8, 6), Color("63351e"))
	draw_rect(Rect2(-2, -27, 4, 3), Color("ffe3a0"))
	draw_line(Vector2(-3, -26), Vector2(0, -29), Color("ffe3a0"), 1)
	draw_line(Vector2(0, -29), Vector2(3, -26), Color("ffe3a0"), 1)

func _board(x: int, y: int, w: int, h: int) -> void:
	draw_rect(Rect2(x, y, w, h), Color("512c21"))
	draw_rect(Rect2(x + 1, y + 1, w - 2, h - 2), Color("a85a33"))
	draw_rect(Rect2(x + 1, y + 1, w - 2, 1), Color("f6bc70"))
	draw_rect(Rect2(x + 1, y + 1, 1, h - 2), Color("d98a4e"))
