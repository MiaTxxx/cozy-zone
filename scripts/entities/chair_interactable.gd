extends StaticBody2D

@export var seat_facing: String = "down"
@export var seat_offset: Vector2 = Vector2(0, -1.0)
@export var prompt_label_text: String = "坐上木椅"


func _ready() -> void:
	var chair := $Sprite2D as Sprite2D
	chair.flip_h = seat_facing == "left"
	# Leave room for the knees on the open side of the cushion.
	chair.position.x = 1.5 if chair.flip_h else -1.5
	$Shadow.position.x = chair.position.x


func get_interaction_prompt() -> String:
	return prompt_label_text


func interact(player_node: Node2D) -> void:
	if player_node == null:
		return
	if bool(player_node.get("is_sitting")) or bool(player_node.get("is_lying_in_bed")):
		if player_node.has_method("exit_seat"):
			player_node.call("exit_seat")
		return
	if player_node.has_method("enter_seat"):
		player_node.call("enter_seat", global_position + seat_offset, seat_facing, self, false)
