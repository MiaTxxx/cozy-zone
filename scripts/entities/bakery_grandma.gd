extends "res://scripts/entities/villager_npc.gd"

const Route := preload("res://scripts/entities/workshop_route.gd")
const Decor := preload("res://scripts/world/market_carpentry.gd")
var route: Route
var tray := Sprite2D.new()


func _ready() -> void:
	super._ready()
	route = Route.new(self, sprite, Route.EARLY)
	tray.texture = Decor.PROPS
	tray.region_enabled = true
	tray.region_rect = Decor.region(Decor.CRUST)
	tray.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	tray.scale = Vector2.ONE * (10.0 / tray.region_rect.size.x)
	tray.position = Vector2(-5, -7)
	add_child(tray)
	_shift(GameState.clock_minutes, true)
	GameState.clock_changed.connect(_shift)


func _shift(_minutes: int, initial := false) -> void:
	match GameState.get_npc_current_location("grandma").get("post", ""):
		"oven":
			route.set_task(7, "up", initial)
		"shelf":
			route.set_task(3, "left", initial)
		"desk":
			route.set_task(4, "down", initial)
		"handover":
			route.set_task(4, "right", initial)
		_:
			route.set_task(0, "down", initial)
	_update_post()


func _physics_process(delta: float) -> void:
	route.advance(delta)
	_update_post()


func _update_post() -> void:
	# The customer can speak across the desk without having to enter the kitchen.
	var serving := position.y == 72 and position.x > 100 and position.x < 217
	interact_area.position.y = 34 if serving else 0
	tray.visible = route.direction < 0 and route.index >= 4 and route.goal == 4
	if collision_layer != (8 if visible else 0):
		collision_layer = 8 if visible else 0
	# Keep the door usable when the player and staff cross on the mat.
	interact_area.monitorable = visible and position.y < 133


func get_interaction_prompt() -> String:
	return "和梅婶道别" if route.goal == 0 else "和梅婶聊聊 · " + str(GameState.get_npc_current_location("grandma").activity)
