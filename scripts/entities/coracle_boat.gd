extends Area2D

const TEX_ROD := preload("res://assets/ui/tools/rod.png")

@export var dock_pos: Vector2 = Vector2(18.5 * 16.0, 14.2 * 16.0)
@export var land_exit_pos: Vector2 = Vector2(17.5 * 16.0, 14.5 * 16.0)
@export var water_bounds: Rect2 = Rect2(10.8 * 16.0, 10.8 * 16.0, 17.4 * 16.0, 9.4 * 16.0)

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	if dock_pos == Vector2.ZERO:
		dock_pos = global_position
	global_position = dock_pos


func _process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player != null and bool(player.get("is_boating")):
		if sprite != null:
			sprite.visible = false
		if player.global_position.distance_to(dock_pos) <= 42.0:
			var f_vec: Variant = player.get("facing")
			var offset := (f_vec as Vector2) * 10.0 if typeof(f_vec) == TYPE_VECTOR2 else Vector2(0, 10)
			global_position = player.global_position + offset
			monitorable = true
		else:
			monitorable = false
	else:
		global_position = dock_pos
		if sprite != null:
			sprite.visible = true
		monitorable = true


func get_interaction_prompt() -> String:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player != null and bool(player.get("is_boating")):
		return "靠岸下船"
	return "乘圆舟游湖"


func get_interaction_icon() -> Texture2D:
	return TEX_ROD


func interact(player_node: Node2D) -> void:
	if player_node == null:
		return
	if bool(player_node.get("is_boating")):
		if player_node.has_method("exit_boat"):
			player_node.call("exit_boat", land_exit_pos)
		global_position = dock_pos
		if sprite != null:
			sprite.visible = true
		monitorable = true
		AudioManager.play_sfx("step_wood_stone", 0.95, 1.05)
		GameState.toast_requested.emit("圆舟稳稳停靠在镜湖栈桥边")
	else:
		if sprite != null:
			sprite.visible = false
		if player_node.has_method("enter_boat"):
			player_node.call("enter_boat", water_bounds)
		AudioManager.play_sfx("step_wood_stone", 1.05, 1.15)
		GameState.toast_requested.emit("乘上圆舟！划向湖心宝藏或栈桥边按 E 靠岸")
