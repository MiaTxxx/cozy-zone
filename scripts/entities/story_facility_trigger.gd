extends Area2D

@export var story_id: String = "facility_communal_table"
@export var prompt_label: String = "公共长桌"


func get_interaction_prompt() -> String:
	return prompt_label


func interact(_player: Node2D) -> void:
	if not story_id.is_empty():
		DialogueManager.start_story(story_id)
