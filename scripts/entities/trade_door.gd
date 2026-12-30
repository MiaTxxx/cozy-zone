extends "res://scripts/entities/trade_service.gd"

const FACADES := preload("res://assets/sprites/interior/market/facades.png")
var smithy: bool
@onready var front := Sprite2D.new()


func _ready() -> void:
	super._ready()
	smithy = action == "market_smithy"
	front.texture = FACADES
	front.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	front.region_enabled = true
	var dims := FACADES.get_size()
	var crop := Rect2(0, 0.16, 0.49, 0.71) if smithy else Rect2(0.496, 0.22, 0.504, 0.65)
	front.region_rect = Rect2(crop.position * dims, crop.size * dims)
	front.scale = Vector2.ONE * ((82.0 if smithy else 60.0) / front.region_rect.size.x)
	front.position = Vector2(-1 if smithy else -14, -front.region_rect.size.y * front.scale.y / 2)
	add_child(front)
	var base := StaticBody2D.new()
	base.position = Vector2(front.position.x, -9)
	base.collision_mask = 0
	var hit := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(70 if smithy else 54, 18)
	hit.shape = shape
	base.add_child(hit)
	add_child(base)


func _process(delta: float) -> void:
	var player := get_node_or_null("../Player") as Node2D
	if player != null:
		var foot := front.to_local(player.global_position)
		var behind := front.get_rect().has_point(foot) and player.global_position.y < global_position.y
		front.modulate.a = move_toward(front.modulate.a, 0.32 if behind else 1.0, delta * 6)


func _open() -> bool:
	return GameState.clock_minutes >= 480 and GameState.clock_minutes < (1320 if smithy else 1020)


func get_interaction_prompt() -> String:
	if _open():
		return "推门进入阿锻铁匠铺" if smithy else "推门进入青苗种子铺"
	return "铁匠铺 · 08:00–22:00" if smithy else "种子铺 · 08:00–17:00"


func interact(player: Node2D) -> void:
	if GameState.has_open_modal() or get_tree().paused or DialogueManager.is_active or SceneManager.is_transitioning:
		return
	if player.is_sitting or player.is_lying_in_bed or player.is_boating or player.is_skiing:
		return
	if _open():
		SceneManager.transition_to(action)
	else:
		var note := "早八点开门，晚十点落锁。门外的铁砧随时可以用。" if smithy else "早八点开门，下午五点收摊。门外留了自助种子架，照常付钱取种就好。"
		DialogueManager.show_monologue(note, "营业牌")
