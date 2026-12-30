extends Area2D

var table: Node


func _ready() -> void:
	name = "Cook"
	collision_layer = 4
	collision_mask = 0
	monitoring = false
	var reach := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(34, 12)
	reach.shape = shape
	add_child(reach)


func get_interaction_prompt() -> String:
	return "灶台 · 做一道料理"


func interact(player: Node2D) -> void:
	table.interact(player)
