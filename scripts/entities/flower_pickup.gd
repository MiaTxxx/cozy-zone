extends Area2D

@export var flower_id: String = "flower_1"

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	if GameState.is_flower_picked(flower_id):
		queue_free()
		return

	var tw := create_tween().set_loops()
	tw.tween_property(sprite, "position:y", -1.5, 0.9).set_trans(Tween.TRANS_SINE)
	tw.tween_property(sprite, "position:y", 0.5, 0.9).set_trans(Tween.TRANS_SINE)


func get_interaction_prompt() -> String:
	return "采摘山野花"


func interact(_player: Node2D) -> void:
	if NetworkManager.is_client():
		NetworkManager.send_pick_flower(flower_id)
	else:
		GameState.mark_flower_picked(flower_id)
	AudioManager.play_sfx("pickup_flower", 0.98, 1.03)
	queue_free()
