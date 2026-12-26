extends Node2D

var clock := 0.0

func _ready() -> void:
	z_index = 9
	GameState.state_changed.connect(_sync)
	_sync()

func _sync() -> void:
	visible = GameState.get_flag("secret_stamp_11",false) == true and GameState.get_flag("travel_star",true) == true
	set_process(visible)

func _process(delta: float) -> void:
	clock += delta
	position = Vector2(12 + 2*sin(clock*2),-20 + 3*cos(clock*3))
	rotation = sin(clock*2)*0.25

func _draw() -> void:
	draw_circle(Vector2.ZERO,6,Color(1,0.7,0.1,0.22))
	var points := PackedVector2Array()
	for i in 10:
		points.append(Vector2.UP.rotated(i*PI/5.0)*(4.5 if i%2==0 else 2.3))
	draw_colored_polygon(points,Color("ffe464"))
	points.append(points[0])
	draw_polyline(points,Color("9e5016"),0.7)
	for side in [-1,1]:
		draw_circle(Vector2(side*0.9,0),0.42,Color("58230f"))

