extends StaticBody2D

@export_multiline var sign_text: String = "前方：田园小径"


func get_interaction_prompt() -> String:
	return "阅读告示牌"


func interact(_player: Node2D) -> void:
	DialogueManager.show_monologue(sign_text, "木路牌")
