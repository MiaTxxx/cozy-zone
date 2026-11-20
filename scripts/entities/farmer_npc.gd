extends CharacterBody2D

const TEX_IDLE := preload("res://assets/sprites/characters/farmer_idle.png")
const TEX_WATERING := preload("res://assets/sprites/characters/farmer_watering.png")
const FRAME_SIZE := 48
const IDLE_FRAME_COUNT := 9
const WATERING_FRAME_COUNT := 5
const FPS := 6.0
const WATER_INTERVAL_MIN := 6.0
const WATER_INTERVAL_MAX := 10.0

var _water_timer: float = 0.0
var _heart_tween: Tween = null

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var marker_label: Label = $MarkerLabel


func _ready() -> void:
	# Her hearts show in the journal and in the interaction prompt, and every other
	# hearts NPC answers the gift key. Without the group (and receive_gift) pressing
	# G next to the farm girl, the only NPC standing in the starting yard, answered
	# "附近没有可以互赠礼物的人" and her friendship could never grow from gifts.
	add_to_group("giftable_npcs")
	sprite.sprite_frames = _build_sprite_frames()
	sprite.play("idle")
	sprite.animation_finished.connect(_on_animation_finished)
	GameState.state_changed.connect(_refresh_marker)
	DialogueManager.dialogue_finished.connect(_on_dialogue_finished)
	_water_timer = randf_range(WATER_INTERVAL_MIN, WATER_INTERVAL_MAX)
	_refresh_marker()


func _build_sprite_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	frames.add_animation("idle")
	frames.set_animation_speed("idle", FPS)
	frames.set_animation_loop("idle", true)
	for i in range(IDLE_FRAME_COUNT):
		frames.add_frame("idle", _atlas_frame(TEX_IDLE, i))
	frames.add_animation("water")
	frames.set_animation_speed("water", FPS)
	frames.set_animation_loop("water", false)
	for i in range(WATERING_FRAME_COUNT):
		frames.add_frame("water", _atlas_frame(TEX_WATERING, i))
	return frames


func _atlas_frame(texture: Texture2D, index: int) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = Rect2(index * FRAME_SIZE, 0, FRAME_SIZE, FRAME_SIZE)
	return atlas


func _process(delta: float) -> void:
	var blocked := DialogueManager.is_active or SceneManager.is_transitioning or get_tree().paused
	if sprite.animation == "water":
		# Talking to (or loading away from) the farmer used to leave her watering
		# the empty air behind the dialogue box.
		if blocked:
			sprite.play("idle")
			_water_timer = randf_range(WATER_INTERVAL_MIN, WATER_INTERVAL_MAX)
		return
	if blocked:
		return
	_water_timer -= delta
	if _water_timer <= 0.0:
		_water_timer = randf_range(WATER_INTERVAL_MIN, WATER_INTERVAL_MAX)
		sprite.play("water")


func _on_animation_finished() -> void:
	if sprite.animation == "water":
		sprite.play("idle")
		_water_timer = randf_range(WATER_INTERVAL_MIN, WATER_INTERVAL_MAX)


func _on_dialogue_finished(_story_id: String) -> void:
	_refresh_marker()


func _refresh_marker() -> void:
	if marker_label == null:
		return
	# Reset the pulse left by receive_gift: the label is shared between the "!"
	# hint and the temporary "♥" thank-you, so the restore has to own both the
	# glyph and its colour or the yard keeps a pink heart over a plain farmer.
	marker_label.text = "!"
	marker_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3, 1.0))
	var needs_seeds := not bool(GameState.get_flag("got_farm_seeds", false))
	var needs_harvest := (
		GameState.is_farm_bundle_ready()
		and not bool(GameState.get_flag("farm_bundle_done", false))
	)
	marker_label.visible = needs_seeds or needs_harvest


func interact(_player_node: Node2D) -> void:
	velocity = Vector2.ZERO
	DialogueManager.start_story("npc_farmer_hub")


func get_npc_id() -> String:
	return "farmer"


func _pulse_heart() -> void:
	marker_label.text = "♥"
	marker_label.add_theme_color_override("font_color", Color(1.0, 0.58, 0.68, 1.0))
	marker_label.visible = true
	# Only one pulse may be pending: a leftover tween from the previous gift would
	# fire its restore in the middle of the next one and cut that heart short.
	if _heart_tween != null and _heart_tween.is_valid():
		_heart_tween.kill()
	_heart_tween = create_tween()
	_heart_tween.tween_interval(1.5)
	_heart_tween.tween_callback(_refresh_marker)


func receive_gift() -> Dictionary:
	if NetworkManager.is_client():
		# The server settles gifts; a local one is clipped to +5 by the snapshot.
		NetworkManager.send_player_action("gift", {"npc_id": "farmer"})
		return {"ok": true, "pending": true}
	var result := GameState.give_gift("farmer", GameState.get_npc_name("farmer"))
	if not bool(result.get("ok", false)):
		# A refused gift (already given today / nothing giftable in the bag) used to
		# leave the heart from the previous gift glowing while the game said "no",
		# so the marker claimed an accepted gift that never happened.
		if _heart_tween != null and _heart_tween.is_valid():
			_heart_tween.kill()
		_heart_tween = null
		_refresh_marker()
		return result
	if marker_label != null:
		_pulse_heart()
	return result


func get_interaction_prompt() -> String:
	# Farmstead NPCs live outside the villager id table, so name her as the story
	# does instead of falling back to the generic "互动" prompt.
	return "与阿禾聊天 · %s" % GameState.get_npc_heart_text("farmer")
