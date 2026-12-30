extends Area2D

const Characters := preload("res://scripts/utils/character_sprite_helper.gd")
const Places := preload("res://scripts/world/secret_places.gd")
const Service := preload("res://scripts/entities/market_service.gd")
const Route := preload("res://scripts/entities/workshop_route.gd")
var mill := false
var sprite := AnimatedSprite2D.new()
var route: Route
var direction: int:
	get: return route.direction
var reach := Area2D.new()


func _ready() -> void:
	collision_layer = 0
	reach.collision_layer = 4
	reach.collision_mask = 0
	reach.monitoring = false
	add_child(reach)
	collision_mask = 0
	monitoring = false
	var hit := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 9
	hit.shape = circle
	reach.add_child(hit)
	sprite.sprite_frames = Characters.load_player_frames("boy", "classic", "mophair")
	sprite.scale = Vector2.ONE * 0.4
	sprite.offset = Vector2(0, -24)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)
	route = Route.new(self, sprite, Route.MILL if mill else Route.LATE)
	_shift(GameState.clock_minutes, true)
	GameState.clock_changed.connect(_shift)


func _shift(minutes: int, initial := false) -> void:
	if mill and minutes >= 480 and minutes < 590:
		var grain := minutes < 510 or minutes >= 550 and minutes < 570
		route.set_task(3 if grain else 2, "up" if grain else "right", initial)
	elif not mill and minutes >= 610 and minutes < 1020:
		var tending := minutes >= 650 and (minutes - 650) % 90 < 20
		var handover: bool = minutes < 620 and GameState.get_npc_current_location("grandma").scene == "market_bakery"
		var look := "left" if handover else "down"
		route.set_task(3 if tending else 5, "right" if tending else look, initial)
	else:
		route.set_task(0, "down", initial)
	_update_reach()


func _update_reach() -> void:
	reach.monitorable = visible and position.y < 133
	reach.position.y = 34 if position.y == 72 and position.x < 217 else 0


func _process(delta: float) -> void:
	var last := position
	route.advance(delta)
	if position != last:
		_update_reach()


func get_interaction_prompt() -> String:
	return "和磨坊掌柜打招呼"


func interact(_player: Node2D) -> void:
	if not visible or GameState.has_open_modal() or DialogueManager.is_active or SceneManager.is_transitioning:
		return
	sprite.play("idle_down")
	var line := "我去面包坊接班。顺着粉印走，面包摊右手的小门就是。"
	if route.goal == 0 and not mill:
		line = "明早八点，我在风车下等你。"
	elif route.goal > 0 and mill:
		line = "第一次来？借你一把麦子。先开风闸，带动磨盘，再用布袋接住粉。"
		if Places.stamped(2):
			line = "这袋粉我替你送去。面包坊里，你想尝脆边还是蘸汤？"
	elif route.goal == 3:
		line = "烤到这儿得把盘子转半圈。靠里那一排，火比门口旺。"
	elif route.goal > 0:
		match Service.reserved():
			"crust":
				line = "梅婶特意嘱咐我，那头别切薄了。最酥的两片在左边。"
			"soup":
				line = "右边那碗是你的。梅婶说汤得趁热喝。"
			_:
				line = "左边是脆边，右边有热汤。试磨过的小师傅，挑一样尝尝吧。"
	DialogueManager.show_monologue(line, "磨坊掌柜")


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.32))
	draw_circle(Vector2.ZERO, 7, Color("30171c66"))
