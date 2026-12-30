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
	if _is_home_gate():
		collision_layer = 4
		monitorable = true
		var gate := preload("res://scripts/world/village_gate.gd").new()
		gate.position.y = -6
		add_child(gate)
	else:
		body_entered.connect(_on_body_entered)
	_add_waymark()


func _add_waymark() -> void:
	var world := get_parent().get_parent()
	if not world.has_method("can_till_world_pos"):
		return
	var inward := Vector2.ZERO
	var arrow := ""
	if position.x <= 16:
		inward = Vector2(55, -18)
		arrow = "← "
	elif position.x >= world.map_width_tiles * 16 - 16:
		inward = Vector2(-55, -18)
		arrow = "→ "
	elif position.y <= 16:
		inward = Vector2(0, 53)
		arrow = "↑ "
	elif position.y >= world.map_height_tiles * 16 - 16:
		inward = Vector2(0, -56)
		arrow = "↓ "
	elif _is_home_gate():
		inward = Vector2(0, -47)
	else:
		return
	var label := Label.new()
	label.text = "我的庭院" if _is_home_gate() else arrow + SceneManager.get_scene_title(target_scene_id)
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_color", Color("fff2c4"))
	label.add_theme_color_override("font_outline_color", Color("573320"))
	label.add_theme_constant_override("outline_size", 7)
	label.scale = Vector2.ONE / 3.0
	label.position = inward - label.get_combined_minimum_size() / 6.0
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.z_index = 9
	add_child(label)


func _is_home_gate() -> bool:
	return target_scene_id == "cottage_yard" and target_spawn_name == "FromMarket"


func get_interaction_prompt() -> String:
	return "推开院门 · 回到自己的农场"


func interact(player: Node2D) -> void:
	if _is_home_gate() and player.is_in_group("player"):
		_trigger_transition(player)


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
