extends Area2D

@export var target_scene_id: String = "stream_valley"
@export var target_spawn_name: String = "DefaultSpawn"
@export var portal_size: Vector2 = Vector2(16, 48)


func _ready() -> void:
	var col := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col != null:
		var rect := RectangleShape2D.new()
		rect.size = portal_size
		col.shape = rect
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	if SceneManager.is_transitioning or DialogueManager.is_active:
		return
	call_deferred("_trigger_transition")


func _trigger_transition() -> void:
	# body_entered defers one frame. A menu opened in that window owns the whole
	# screen (and its modal/pause dies with this scene), so starting the scene
	# change there used to drop the player into the next map with a frozen tree.
	if SceneManager.is_transitioning or DialogueManager.is_active:
		return
	if get_tree().paused or GameState.has_open_modal():
		return
	SceneManager.transition_to(target_scene_id, target_spawn_name)
