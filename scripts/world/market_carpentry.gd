extends Node2D

const Service := preload("res://scripts/entities/market_service.gd")
const Places := preload("res://scripts/world/secret_places.gd")
const MILL := preload("res://assets/sprites/interior/market/mill.png")
const BAKERY := preload("res://assets/sprites/interior/market/bakery.png")
const PROPS := preload("res://assets/sprites/interior/market/service.png")
# Normalized atlas bounds omit the transparent gutters between objects.
const CRUST := Rect2(0.03, 0.09, 0.43, 0.31)
const SOUP := Rect2(0.51, 0.09, 0.43, 0.31)
const SACKS := Rect2(0.03, 0.46, 0.44, 0.48)
const DAISIES := Rect2(0.53, 0.46, 0.41, 0.48)
const ROOM := Vector2(320, 192)
const DESK := Rect2(96, 69, 124, 37)
var mill := false
var seconds := 0.0
var turn := 0.0
var light := ShaderMaterial.new()
var counter: Node2D


static func region(rect: Rect2) -> Rect2:
	return Rect2(rect.position * PROPS.get_size(), rect.size * PROPS.get_size())


func _ready() -> void:
	var background := Sprite2D.new()
	background.centered = false
	background.texture = MILL if mill else BAKERY
	background.scale = ROOM / background.texture.get_size()
	background.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	light.shader = preload("res://resources/shaders/workshop.gdshader")
	light.set_shader_parameter("mill", mill)
	background.material = light
	background.show_behind_parent = true
	add_child(background)
	GameState.state_changed.connect(_refresh)
	GameState.clock_changed.connect(_refresh)
	GameState.weather_changed.connect(_refresh)
	_refresh()


func attach_counter(body: StaticBody2D) -> void:
	counter = Node2D.new()
	counter.position = -body.position
	counter.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	body.add_child(counter)
	counter.draw.connect(_draw_counter)


func _refresh(_value = null) -> void:
	var weather := GameState.current_weather
	var wet := weather in ["rainy", "thunderstorm"]
	var night := smoothstep(990.0, 1170.0, GameState.clock_minutes)
	if counter != null:
		counter.modulate = (Color(0.84, 0.86, 0.94) if wet else Color.WHITE) * Color.WHITE.lerp(Color(0.47, 0.46, 0.59), night)
	light.set_shader_parameter("wet", 1.0 if wet else 0.0)
	light.set_shader_parameter("night", night)
	light.set_shader_parameter("open", Service.open_now())
	if counter != null:
		counter.queue_redraw()
	queue_redraw()


func _process(delta: float) -> void:
	if GameState.reduce_motion:
		return
	var last := int(seconds * 12)
	seconds += delta
	if mill and (Service.open_now() or Places.stamped(2)):
		turn = fmod(turn + delta * 0.42, TAU)
		light.set_shader_parameter("turn", turn)
	if last != int(seconds * 12):
		light.set_shader_parameter("seconds", seconds)
		queue_redraw()
		if counter != null:
			counter.queue_redraw()


func _draw() -> void:
	# Motes cross the light from the two windows, flour settles near the millstone.
	if GameState.clock_minutes < 1080 and GameState.current_weather not in ["rainy", "thunderstorm"]:
		for i in 30:
			var t := fmod(seconds * (0.06 + 0.01 * (i % 5)) + i * 0.381, 1.0)
			var x := (i * 13 % 39) + (25 if i % 2 == 0 else 232) - t * 18.0 + sin(t * TAU + i) * 2.0
			draw_circle(Vector2(x, 53 + t * 61), 0.35, Color(1, 0.94, 0.67, sin(t * PI) * 0.8))
	if mill and Places.stamped(2):
		for i in 18:
			var t := fmod(seconds * 0.58 + i * 0.29, 1.0)
			var x := (18 + 16 * t + sin(i * 13.0) * 3) * (-1 if i % 2 else 1)
			draw_circle(Vector2(160 + x, 73 + 17 * t * t), 0.45, Color(1, 0.94, 0.8, 1.0 - t))
	elif not mill and Service.open_now():
		for i in 7:
			var t := fmod(seconds * 0.9 + i * 0.31, 1.0)
			draw_circle(Vector2(278 + sin(i * 23 + t * 3) * 7, 54 - t * 11), 0.5, Color(1, 0.91, 0.4, 1 - t))


func _draw_counter() -> void:
	# Draw the actual front of the desk at its floor Y, over the cook's legs.
	var density := BAKERY.get_size() / ROOM
	counter.draw_texture_rect_region(BAKERY, DESK, Rect2(DESK.position * density, DESK.size * density))
	if not Service.open_now():
		return
	var reserved := Service.reserved()
	for x in [116, 201]:
		var crisp: bool = x == 116
		var held: bool = reserved == ("crust" if crisp else "soup")
		var dish := CRUST if crisp else SOUP
		counter.draw_texture_rect_region(PROPS, Rect2(x - 10, 64, 20, 14), region(dish))
		if held:
			var at := Vector2(x + (12 if crisp else -21), 71)
			counter.draw_rect(Rect2(at + Vector2(0, 1), Vector2(10, 7)), Color("8e4d36"))
			counter.draw_rect(Rect2(at, Vector2(10, 7)), Color("fff2c7"))
			for j in 2:
				counter.draw_rect(Rect2(at + Vector2(1, 2 + j * 2), Vector2(5 - j, 0.6)), Color("915234"))
			counter.draw_circle(at + Vector2(8, 5), 1.5, Color("bc4135"))
		if not crisp:
			for i in 3:
				for j in 12:
					var t := fmod(seconds * 0.69 + j / 24.0 + i / 3.0, 1.0)
					var p := Vector2(x - 4 + i * 4 + sin(t * 7 + i) * 1.1, 67 - 12 * t)
					counter.draw_circle(p, 0.6, Color(1, 0.99, 0.89, sin(t * PI) * 0.36))
