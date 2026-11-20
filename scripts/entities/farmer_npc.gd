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

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var marker_label: Label = $MarkerLabel


func _ready() -> void:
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
	var needs_seeds := not bool(GameState.get_flag("got_farm_seeds", false))
	var needs_harvest := (
		GameState.is_farm_bundle_ready()
		and not bool(GameState.get_flag("farm_bundle_done", false))
	)
	marker_label.visible = needs_seeds or needs_harvest


func interact(_player_node: Node2D) -> void:
	velocity = Vector2.ZERO
	DialogueManager.start_story("npc_farmer_hub")


func get_interaction_prompt() -> String:
	# Farmstead NPCs live outside the villager id table, so name her as the story
	# does instead of falling back to the generic "互动" prompt.
	return "与阿禾聊天 · %s" % GameState.get_npc_heart_text("farmer")
