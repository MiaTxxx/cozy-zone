extends "res://scripts/world/market_room.gd"

const Service := preload("res://scripts/entities/trade_service.gd")
const SMITH := preload("res://scenes/entities/sunnyside_actor_npc.tscn")
const FLORIST := preload("res://scenes/entities/villager_npc.tscn")
const ART := {
	"market_smithy": preload("res://assets/sprites/interior/market/smithy.png"),
	"market_seeds": preload("res://assets/sprites/interior/market/seed.png"),
	"smith_loft": preload("res://assets/sprites/interior/market/loft.png"),
}
var staff: CharacterBody2D
var elapsed := 0.0
var leaving := false
@onready var room := Sprite2D.new()
@onready var effects := Node2D.new()


func _ready() -> void:
	room.texture = ART[scene_id]
	room.centered = false
	room.scale = Vector2(320, 192) / room.texture.get_size()
	room.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	room.z_index = -5
	add_child(room)
	effects.z_index = -4
	effects.draw.connect(_draw_effects)
	add_child(effects)
	_solid("West", Rect2(0, 0, 6, 192))
	_solid("East", Rect2(314, 0, 6, 192))
	_solid("South", Rect2(0, 177, 320, 15))
	_point("ExitDoor", 160, 172, "down" if scene_id == "smith_loft" else "street")
	match scene_id:
		"market_smithy":
			_solid("Forge", Rect2(0, 0, 320, 102))
			_solid("Bench", Rect2(6, 102, 97, 9))
			_solid("Stairs", Rect2(280, 102, 34, 6))
			_point("IndoorAnvil", 86, 112, "tools")
			_point("Firebox", 158, 103, "fire")
			_point("Quench", 228, 104, "hopper")
			_point("LoftStairs", 296, 109, "up")
		"market_seeds":
			_solid("Shelves", Rect2(0, 0, 320, 103))
			_solid("SeedDesk", Rect2(97, 103, 123, 5))
			_point("SeedCounter", 159, 109, "seeds")
			_point("Nursery", 52, 104, "tray")
			_point("PriceList", 263, 104, "stock")
		"smith_loft":
			_solid("Wall", Rect2(0, 0, 320, 95))
			_solid("Bed", Rect2(6, 95, 51, 15))
			_solid("WritingDesk", Rect2(98, 95, 125, 11))
			_point("Carving", 192, 106, "horse")
			_point("Quilt", 33, 111, "bed")
			_point("Apron", 298, 96, "apron")
	if scene_id == "market_seeds":
		staff = FLORIST.instantiate()
		staff.npc_id = "florist"
	else:
		staff = SMITH.instantiate()
		staff.prompt_name = "和阿锻聊聊"
		staff.flag_for_bang = "met_blacksmith"
		if scene_id == "smith_loft":
			staff.set_meta("resting_at_home", true)
	staff.name = "ShopResident"
	staff.position = _work_target()
	$YSortRoot.add_child(staff)
	super._ready()
	GameState.clock_changed.connect(_refresh_shop)
	GameState.weather_changed.connect(_refresh_shop)
	GameState.state_changed.connect(effects.queue_redraw)
	GameState.day_started.connect(_refresh_shop)
	_refresh_shop(null, true)


func _point(key: String, x: int, y: int, action: String) -> void:
	var point := Service.new()
	point.name = key
	point.position = Vector2(x, y)
	point.action = action
	$YSortRoot.add_child(point)


func _work_target() -> Vector2:
	var t := GameState.clock_minutes
	match scene_id:
		"market_smithy":
			# Stay beside the interactables to leave the front of each station clear.
			return Vector2(120 if floori(t / 30.0) % 2 == 0 else 197, 115)
		"market_seeds":
			return Vector2(89 if t < 960 else 206, 119)
		_:
			return Vector2(136 if t < 1260 else 73, 119)


func _refresh_shop(_change = null, initial := false) -> void:
	var here: bool = GameState.get_npc_current_location(staff.get_npc_id()).scene == scene_id
	var working := here and (scene_id != "smith_loft" or Service.home_visit())
	if working and not staff.visible:
		staff.position = Vector2(160, 159)
	leaving = not working and staff.visible and not initial
	staff.visible = working or leaving
	staff.process_mode = Node.PROCESS_MODE_INHERIT if staff.visible else Node.PROCESS_MODE_DISABLED
	staff.set_meta("walking_out", leaving)
	staff.set_meta("work_target", Vector2(160, 164) if leaving else _work_target())
	staff.get_node("InteractArea").monitorable = working
	var rain := GameState.current_weather in ["rainy", "thunderstorm", "light_snow", "heavy_snow"]
	var dusk := GameState.clock_minutes >= 1080 or GameState.clock_minutes < 420
	room.modulate = Color.WHITE
	if scene_id != "smith_loft":
		if dusk:
			room.modulate = Color("bdadbc")
		elif rain:
			room.modulate = Color("d5dfed")
	effects.queue_redraw()


func _process(delta: float) -> void:
	super._process(delta)
	if leaving and not DialogueManager.is_active:
		if staff.position.distance_to(Vector2(160, 164)) < 3.0:
			leaving = false
			staff.hide()
			staff.process_mode = Node.PROCESS_MODE_DISABLED
	if GameState.reduce_motion:
		return
	var frame := int(elapsed * 15)
	elapsed += delta
	if frame != int(elapsed * 15):
		effects.queue_redraw()


func _draw_effects() -> void:
	match scene_id:
		"market_smithy":
			for i in 14:
				var t := fmod(elapsed * (0.6 + i % 4 * 0.1) + 0.618 * i, 1.0)
				var x := 156 + sin(float(i) * 18.0 + t * 2.0) * 17.0
				effects.draw_circle(Vector2(x, 79 - t * 23), 0.6, Color(1, 0.79, 0.23, 1 - t))
			for i in 3:
				var wave := Vector2(216 + i * 9 + 2 * sin(elapsed * 2 + i), 79 + i * 2)
				effects.draw_line(wave, wave + Vector2(5, 0), Color("c7f0ffab"), 0.45)
			_glow(Vector2(157, 74), 28)
		"market_seeds":
			var visit := GameState.get_story_event_state("shop_seedling")
			if not visit.is_empty():
				effects.draw_line(Vector2(48, 67), Vector2(48, 56), Color("955936"), 1)
				effects.draw_rect(Rect2(44, 53, 8, 5), Color("fff2c3"))
				effects.draw_circle(Vector2(48, 55), 1.4, Color("d37c21"))
				if GameState.get_absolute_day() > int(visit.step):
					var tip := Vector2(53 + 0.4 * sin(elapsed * 2.0), 59)
					effects.draw_line(Vector2(53, 69), tip, Color("518130"), 1.3)
					for side in [-1, 1]:
						var end := tip + Vector2(side * 5, -3)
						effects.draw_line(tip, end, Color("305f25"), 3.5)
						effects.draw_line(tip, end, Color("a4d74a"), 2.3)
		"smith_loft":
			_glow(Vector2(128, 50), 18)
			var memory := GameState.get_story_event_state("loft_ribbon")
			if not memory.is_empty() and int(memory.step) == GameState.get_absolute_day():
				var hue := Color("ffbe2f") if memory.get("choice") == "gold" else Color("5472db")
				effects.draw_line(Vector2(189, 53), Vector2(193, 51), hue, 1.5)
				for i in 2:
					effects.draw_line(Vector2(190, 53), Vector2(185 + i * 3, 58 + i), hue, 1.2)


func _glow(center: Vector2, radius: float) -> void:
	for ring in 9:
		effects.draw_circle(center, radius * (1.0 - ring * 0.1), Color(1, 0.73, 0.17, 0.025 + 0.009 * sin(elapsed * 6)))
