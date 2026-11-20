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
	# A seated, lying or rowing player cannot walk: they arrived in the doorway
	# because a seat/boat tween put them there, not because they asked to travel.
	# Moving them also skipped exit_seat()/exit_boat(), which is what restores
	# collision_mask and (in multiplayer) clears the server-side sleep-ready vote,
	# so the player turned up in the next map still resting.
	if _player_is_busy(body):
		return
	call_deferred("_trigger_transition", body)


func _player_is_busy(body: Node) -> bool:
	if body == null or not is_instance_valid(body):
		return false
	return bool(body.get("is_sitting")) or bool(body.get("is_lying_in_bed")) or bool(body.get("is_boating"))


func _trigger_transition(body: Node = null) -> void:
	# body_entered defers one frame. A menu opened in that window owns the whole
	# screen (and its modal/pause dies with this scene), so starting the scene
	# change there used to drop the player into the next map with a frozen tree.
	if SceneManager.is_transitioning or DialogueManager.is_active:
		return
	if get_tree().paused or GameState.has_open_modal():
		return
	if _player_is_busy(body):
		return
	SceneManager.transition_to(target_scene_id, target_spawn_name)
