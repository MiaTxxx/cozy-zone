extends StaticBody2D

const CUP := preload("res://assets/ui/meal_milk_tea.png")
const QUEUE := Vector2(2, 42)
const SHELTER := Vector2(13, 17)
const DRY := Rect2(-19, 8, 39, 16)
var canopy: Node2D


func _ready() -> void:
	var counter := preload("res://scripts/entities/market_service.gd").new()
	counter.name = "TeaCounter"
	counter.action = "tea"
	counter.position = Vector2(-9, 8)
	add_child(counter)
	var sign := Sprite2D.new()
	sign.name = "TeaSign"
	sign.texture = CUP
	sign.position = Vector2(-12, -12)
	sign.z_index = 2
	canopy = Node2D.new()
	canopy.name = "RainAwning"
	canopy.z_index = 1
	canopy.draw.connect(_draw_awning)
	add_child(canopy)
	sign.scale = Vector2.ONE * 14.0 / CUP.get_height()
	sign.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sign)
	GameState.weather_changed.connect(_update_awning)
	_update_awning(GameState.current_weather)


func _update_awning(weather: String) -> void:
	var wet := weather in ["rainy", "thunderstorm"]
	$TeaSign.position.y = -1 if wet else -12
	canopy.visible = wet
	queue_redraw()


func _draw() -> void:
	if GameState.current_weather not in ["rainy", "thunderstorm"]:
		return
	draw_rect(DRY, Color("432f452f"))


func _draw_awning() -> void:
	# The folded cloth follows the same diagonal as the old stall roof.
	for x in range(-22, 25):
		var rise := floori(float(x + 22) * 0.14)
		var stripe := Color("ffdeac") if ((x + 22) / 5) % 2 else Color("b84a34")
		var y := -17 - rise
		var hem := 2 if (x + 22) % 5 in [0, 4] else 3
		canopy.draw_rect(Rect2(x, y, 1, 12 + hem), Color("622b20"))
		if x in [-22, 24]:
			continue
		canopy.draw_rect(Rect2(x, y + 1, 1, 9), stripe)
		canopy.draw_rect(Rect2(x, y + 2, 1, 1), stripe.lightened(0.22))
		canopy.draw_rect(Rect2(x, y + 10, 1, hem + 1), stripe.darkened(0.23))
