extends CharacterBody2D

const SpriteHelper := preload("res://scripts/utils/character_sprite_helper.gd")

@export var npc_id: String = "station_master"
@export var stroll_offset: Vector2 = Vector2(24, 0)
@export var stroll_speed: float = 18.0

var _origin: Vector2 = Vector2.ZERO
var _facing_dir: String = "down"
var _heart_tween: Tween = null

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var interact_area: Area2D = $InteractArea
@onready var marker_label: Label = $MarkerLabel


func _ready() -> void:
	add_to_group("giftable_npcs")
	# Authored body is layer 8 with an empty mask, so the stroll walked through
	# fences, bushes and map bounds. Collide with world statics only; the player
	# (layer 2) and other NPCs (layer 8) stay passable.
	collision_mask = 1
	_origin = position
	sprite.sprite_frames = SpriteHelper.load_character_frames(npc_id)
	sprite.play("idle_down")
	GameState.state_changed.connect(_refresh_marker)
	DialogueManager.dialogue_finished.connect(_on_dialogue_finished)
	_refresh_marker()


func _on_dialogue_finished(_story_id: String) -> void:
	_refresh_marker()


func _physics_process(delta: float) -> void:
	if _should_pause_movement():
		velocity = Vector2.ZERO
		sprite.speed_scale = 1.0
		sprite.play("idle_" + _facing_dir)
		return

	var target := get_schedule_target()
	var diff := target - position
	if diff.length() <= 1.5:
		if has_meta("family_visit"):
			_facing_dir = get_meta("family_visit")
		position = target
		velocity = Vector2.ZERO
		sprite.speed_scale = 1.0
		sprite.play("idle_" + _facing_dir)
		return

	var speed := 38.0 if get_meta("walking_out", false) else stroll_speed
	var step := speed * delta
	if diff.length() <= maxf(1.2, step):
		position = target
		velocity = Vector2.ZERO
		_facing_dir = "down"
		sprite.speed_scale = 1.0
		sprite.play("idle_down")
		return

	var dir := diff.normalized()
	_facing_dir = _vec_to_dir_name(dir)
	velocity = dir * speed
	move_and_slide()
	sprite.speed_scale = 0.65
	sprite.play("walk_" + _facing_dir)

func _is_daytime() -> bool:
	return GameState.clock_minutes >= 480 and GameState.clock_minutes < 1140


func _is_bad_weather() -> bool:
	return GameState.current_weather in ["rainy", "thunderstorm", "light_snow", "heavy_snow"]


func get_schedule_target() -> Vector2:
	if has_meta("work_target"):
		return get_meta("work_target")
	# Three visible stops per day so villagers read as people with a routine:
	# morning at their post, afternoon at their stroll spot, evening back near home.
	# Bad weather sends them home (under shelter) instead of standing in the rain.
	if npc_id == "painter" and GameState.current_weather == "rainy" and GameState.get_npc_current_location(npc_id).scene == "stream_valley":
		return _origin + Vector2(22, -18)
	if _is_bad_weather() or not _is_daytime():
		return _origin
	if stroll_offset.length_squared() < 1.0:
		return _origin
	var minutes := GameState.clock_minutes
	if minutes < 720:
		return _origin
	if minutes < 1080:
		return _origin + stroll_offset
	return _origin + stroll_offset * 0.35


func _should_pause_movement() -> bool:
	if DialogueManager.is_active or SceneManager.is_transitioning or get_tree().paused:
		return true
	if get_meta("walking_out", false) or has_meta("family_visit"):
		return false
	var players := get_tree().get_nodes_in_group("player")
	for p in players:
		if p is Node2D and global_position.distance_to((p as Node2D).global_position) < 26.0:
			return true
	return false


func _vec_to_dir_name(v: Vector2) -> String:
	if absf(v.x) >= absf(v.y):
		return "right" if v.x >= 0.0 else "left"
	return "down" if v.y >= 0.0 else "up"


func _refresh_marker() -> void:
	if marker_label == null:
		return
	var show_bang := false
	match npc_id:
		"station_master":
			show_bang = not bool(GameState.get_flag("got_postcard", false))
		"florist":
			show_bang = not bool(GameState.get_flag("got_floral_tea", false))
		"grandma":
			show_bang = bool(GameState.get_flag("got_floral_tea", false)) and not bool(GameState.get_flag("got_pastry", false))
		"painter":
			show_bang = bool(GameState.get_flag("got_postcard", false)) and not bool(GameState.get_flag("got_sketch", false))
		_:
			show_bang = false

	var catalog := preload("res://scripts/utils/story_event_catalog.gd")
	var has_spring_ev := not catalog.get_pending_event_for_npc(npc_id, GameState).is_empty()
	marker_label.text = "!"
	marker_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3, 1.0))
	marker_label.visible = show_bang or has_spring_ev


func get_npc_id() -> String:
	return npc_id


func get_interaction_prompt() -> String:
	return "与%s聊天 · %s" % [GameState.get_npc_name(npc_id), GameState.get_npc_heart_text(npc_id)]


func _pulse_heart() -> void:
	marker_label.text = "♥"
	marker_label.add_theme_color_override("font_color", Color(1.0, 0.58, 0.68, 1.0))
	marker_label.visible = true
	# One pulse at a time: a leftover tween would restore the marker in the middle
	# of the next gift's heart and cut it short.
	if _heart_tween != null and _heart_tween.is_valid():
		_heart_tween.kill()
	_heart_tween = create_tween()
	_heart_tween.tween_interval(1.5)
	_heart_tween.tween_callback(_refresh_marker)


func receive_gift(chosen_item_id: String = "") -> Dictionary:
	if NetworkManager.is_client():
		# Gifts are settled by the server: a locally computed 45/80-point gift is
		# clipped to +5 by the personal snapshot, and the player is then told it was
		# clipped. The server picks the item from the record and pays in full.
		NetworkManager.send_player_action("gift", {"npc_id": npc_id, "item_id": chosen_item_id})
		return {"ok": true, "pending": true}
	var result := GameState.give_gift(npc_id, GameState.get_npc_name(npc_id), chosen_item_id)
	if not bool(result.get("ok", false)):
		# A refused gift (already given today / nothing giftable) must not leave the
		# previous gift's heart on screen claiming this one was accepted.
		if _heart_tween != null and _heart_tween.is_valid():
			_heart_tween.kill()
		_heart_tween = null
		_refresh_marker()
		return result
	if marker_label != null:
		_pulse_heart()
	return result


func interact(player_node: Node2D) -> void:
	if not visible:
		return
	velocity = Vector2.ZERO
	var diff := player_node.global_position - global_position
	_facing_dir = _vec_to_dir_name(diff)
	sprite.play("idle_" + _facing_dir)
	DialogueManager.start_story("npc_" + npc_id + "_hub")
