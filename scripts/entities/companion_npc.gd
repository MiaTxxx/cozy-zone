extends CharacterBody2D

const SpriteHelper := preload("res://scripts/utils/character_sprite_helper.gd")

@export var location_role: String = "station"
@export var visible_when_met: bool = false
@export var hide_when_met: bool = false

var _heart_tween: Tween = null

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var body_shape: CollisionShape2D = $CollisionShape2D
@onready var interact_area: Area2D = $InteractArea
@onready var marker_label: Label = $MarkerLabel


func _ready() -> void:
	add_to_group("giftable_npcs")
	sprite.sprite_frames = SpriteHelper.load_gender_frames(GameState.get_companion_gender())
	sprite.play("idle_down")
	GameState.state_changed.connect(_refresh_state)
	DialogueManager.dialogue_finished.connect(_on_dialogue_finished)
	_refresh_state()


func _on_dialogue_finished(_story_id: String) -> void:
	_refresh_state()


func _refresh_state() -> void:
	var met := bool(GameState.get_flag("met_companion", false))
	# Heart events are gated on hearts, not on the station greeting, and gifting
	# her at the station earns friendship before met_companion is set. Gating the
	# yard on met_companion alone then played companion_heart_2/4/6 with nobody at
	# the fence: two hearts also put her in the yard so her story has a speaker.
	var yard_present := met or GameState.get_npc_hearts("companion") >= 2
	var should_show := true
	if hide_when_met and met:
		should_show = false
	elif visible_when_met and not yard_present:
		should_show = false

	# The station intro sets met_companion from a dialogue choice; hiding her at
	# that instant pops the sprite out of the world while the player is still
	# reading her lines. Keep her on screen but non-interactive until the story
	# finishes, then _on_dialogue_finished applies the hide.
	if not should_show and visible and DialogueManager.is_active:
		body_shape.disabled = true
		interact_area.monitorable = false
		marker_label.visible = false
		return

	visible = should_show
	body_shape.disabled = not should_show
	interact_area.monitorable = should_show

	if not should_show:
		marker_label.visible = false
		return

	if location_role == "station":
		marker_label.text = "!"
		marker_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3, 1.0))
		marker_label.visible = not met
	else:
		var has_flower_gift := GameState.get_item_count("wildflower") > 0 and not bool(GameState.get_flag("gave_flower", false))
		var has_tea_party := GameState.get_item_count("honey_pastry") > 0 and not bool(GameState.get_flag("tea_party_done", false))
		var has_sketch_gift := GameState.get_item_count("season_sketch") > 0 and not bool(GameState.get_flag("gave_sketch", false))
		var catalog := preload("res://scripts/utils/story_event_catalog.gd")
		var has_spring_ev := not catalog.get_pending_event_for_npc("companion", GameState).is_empty()
		if yard_present and (has_flower_gift or has_tea_party or has_sketch_gift or has_spring_ev):
			marker_label.text = "!" if has_spring_ev else "♥"
			marker_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3, 1.0) if has_spring_ev else Color(1.0, 0.58, 0.68, 1.0))
			marker_label.visible = true
		else:
			marker_label.visible = false


func get_npc_id() -> String:
	return "companion"


func get_interaction_prompt() -> String:
	return "与%s聊天 · %s" % [GameState.get_companion_name(), GameState.get_npc_heart_text("companion")]


func receive_gift(chosen_item_id: String = "") -> Dictionary:
	if NetworkManager.is_client():
		# The server settles gifts; a local one is clipped to +5 by the snapshot.
		NetworkManager.send_player_action("gift", {"npc_id": "companion", "item_id": chosen_item_id})
		return {"ok": true, "pending": true}
	var result := GameState.give_gift("companion", GameState.get_companion_name(), chosen_item_id)
	if not bool(result.get("ok", false)):
		# A refused gift (already given today / nothing giftable) must not leave a
		# heart pulse behind; _refresh_state re-derives what she still wants.
		if _heart_tween != null and _heart_tween.is_valid():
			_heart_tween.kill()
		_heart_tween = null
		_refresh_state()
		return result
	if marker_label != null:
		marker_label.text = "♥"
		marker_label.add_theme_color_override("font_color", Color(1.0, 0.58, 0.68, 1.0))
		marker_label.visible = true
		if _heart_tween != null and _heart_tween.is_valid():
			_heart_tween.kill()
		_heart_tween = create_tween()
		_heart_tween.tween_interval(1.5)
		_heart_tween.tween_callback(_refresh_state)
	return result


func interact(player_node: Node2D) -> void:
	if not visible:
		return

	var diff := player_node.global_position - global_position
	if absf(diff.x) > absf(diff.y):
		sprite.play("idle_right" if diff.x >= 0.0 else "idle_left")
	else:
		sprite.play("idle_down" if diff.y >= 0.0 else "idle_up")

	if location_role == "station":
		if not bool(GameState.get_flag("met_companion", false)):
			DialogueManager.start_story("companion_station_first")
		else:
			DialogueManager.start_story("companion_station_repeat")
	else:
		DialogueManager.start_story("companion_yard_greet")
