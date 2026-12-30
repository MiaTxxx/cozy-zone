extends CharacterBody2D

const SpriteHelper := preload("res://scripts/utils/character_sprite_helper.gd")
const TEX_CHAT := preload("res://assets/ui/sunnyside/emotes/expression_chat.png")
const TEX_ALERT := preload("res://assets/ui/sunnyside/emotes/expression_alerted.png")
const TEX_LOVE := preload("res://assets/ui/sunnyside/emotes/expression_love.png")
const TEX_SWORD := preload("res://assets/ui/tools/sword.png")
const TEX_REDBAR_06 := preload("res://assets/ui/sunnyside/bars/redbar_06.png")
const TEX_REDBAR_04 := preload("res://assets/ui/sunnyside/bars/redbar_04.png")
const TEX_REDBAR_02 := preload("res://assets/ui/sunnyside/bars/redbar_02.png")
const TEX_REDBAR_00 := preload("res://assets/ui/sunnyside/bars/redbar_00.png")

@export var actor_id: String = "blacksmith"
@export var story_id: String = "npc_blacksmith_hub"
@export var prompt_name: String = "交谈"
@export var flag_for_bang: String = ""
@export var schedule_enabled: bool = true

var sparring_hits_left: int = 0
var _work_timer: float = 7.0
var _home_position: Vector2 = Vector2.ZERO
var _emote_tween: Tween = null
var _target_cache: Dictionary = {}

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var marker_label: Label = $MarkerLabel
@onready var emote_sprite: Sprite2D = $EmoteSprite
@onready var spar_bar_sprite: Sprite2D = $SparBarSprite


func _ready() -> void:
	add_to_group("sunnyside_actors")
	add_to_group("giftable_npcs")
	# The authored body is layer 8 with an empty mask, so the schedule walk used to
	# glide straight through stalls, trees and map bounds. Collide with world statics
	# (layer 1) only: the player (layer 2) and other NPCs (layer 8) stay passable.
	collision_mask = 1
	_home_position = position
	sprite.scale = Vector2.ONE * float({"goblin":0.34, "yeti":0.51, "blacksmith":0.43}.get(actor_id,0.4))
	sprite.offset = Vector2(0,-24)
	sprite.sprite_frames = SpriteHelper.load_worker_frames(actor_id)
	sprite.play("idle")
	sprite.animation_finished.connect(_on_animation_finished)
	_work_timer = randf_range(6.0, 10.0)
	GameState.state_changed.connect(_refresh_marker)
	GameState.day_started.connect(_on_day_started)
	_refresh_marker()


func set_work_post(pos: Vector2) -> void:
	if _home_position.is_equal_approx(pos):
		return
	_home_position = pos
	_target_cache.clear()
	position = pos
	velocity = Vector2.ZERO


func get_schedule_target() -> Vector2:
	if has_meta("work_target"):
		return get_meta("work_target")
	if not schedule_enabled or actor_id == "skeleton":
		return _home_position
	var m := GameState.clock_minutes
	var phase := 0
	if m < 480:
		phase = 0
	elif m < 1080:
		phase = 1
	elif m < 1260:
		phase = 2
	else:
		phase = 0
	var raw := _home_position
	match actor_id:
		"blacksmith":
			# Keep the evening shop queue and north road clear.
			raw = _home_position + Vector2(-24, 0) if visible and phase == 1 else _home_position
		"angler":
			raw = [_home_position, _home_position + Vector2(0, 16), _home_position + Vector2(-24, 0), _home_position][phase]
		"lumberjack":
			raw = [_home_position, _home_position + Vector2(24, 0), _home_position + Vector2(-21, 23), _home_position][phase]
		"goblin":
			raw = [_home_position, _home_position, _home_position + Vector2(24, 4), _home_position][phase]
	return _walkable_target(raw)


# Props can block authored destinations. Fall back to the home post so the
# actor does not keep walking into a trunk or a stall.
func _walkable_target(target: Vector2) -> Vector2:
	if _target_cache.has(target):
		return _target_cache[target] as Vector2
	var resolved := target
	if not target.is_equal_approx(_home_position):
		if not is_inside_tree():
			return resolved
		if _is_blocked_at(target):
			resolved = _home_position
	_target_cache[target] = resolved
	return resolved


func _is_blocked_at(point: Vector2) -> bool:
	var world := get_world_2d()
	if world == null:
		return false
	var space := world.direct_space_state
	if space == null:
		return false
	var probe := CircleShape2D.new()
	probe.radius = 5.0
	var params := PhysicsShapeQueryParameters2D.new()
	params.shape = probe
	params.transform = Transform2D(0.0, point)
	params.collision_mask = 1
	params.collide_with_areas = false
	params.collide_with_bodies = true
	return not space.intersect_shape(params, 1).is_empty()


func _physics_process(delta: float) -> void:
	if not schedule_enabled or actor_id == "skeleton" or sparring_hits_left > 0:
		return
	if DialogueManager.is_active or SceneManager.is_transitioning or get_tree().paused:
		sprite.play("idle")
		velocity = Vector2.ZERO
		return
	var target := get_schedule_target()
	var diff := target - position
	if diff.length() <= 3.0:
		position = target
		if sprite.animation.begins_with("walk_"):
			sprite.play("idle")
		velocity = Vector2.ZERO
		return
	velocity = diff.normalized() * (38.0 if get_meta("walking_out", false) else 14.0)
	move_and_slide()
	var dir := "left" if diff.x < 0 else "right"
	if absf(diff.y)>absf(diff.x):
		dir = "up" if diff.y<0 else "down"
	sprite.play("walk_"+dir)


func _process(delta: float) -> void:
	if has_meta("resting_at_home") or sprite == null or sprite.sprite_frames == null:
		return
	if sparring_hits_left > 0 or sprite.animation != "idle":
		return
	if DialogueManager.is_active or SceneManager.is_transitioning:
		return
	_work_timer -= delta
	if _work_timer <= 0.0:
		_work_timer = randf_range(6.0, 10.0)
		sprite.play("work")


func _on_animation_finished() -> void:
	if sprite != null and sprite.animation != "idle":
		sprite.play("idle")


# A half-finished spar used to survive the night: the bar stayed on screen, the
# skeleton stayed frozen on its hobbled schedule, and the remaining hits counted
# toward a new day's win. Morning clears the bout like any other daily state.
func _on_day_started(_report: Dictionary) -> void:
	if sparring_hits_left <= 0:
		return
	sparring_hits_left = 0
	if spar_bar_sprite != null:
		spar_bar_sprite.visible = false
	if sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation("idle"):
		sprite.play("idle")


func _refresh_marker() -> void:
	if marker_label == null:
		return
	var catalog := preload("res://scripts/utils/story_event_catalog.gd")
	var has_story_ev := not catalog.get_pending_event_for_npc(actor_id, GameState).is_empty()
	if flag_for_bang.is_empty():
		marker_label.visible = has_story_ev
	else:
		marker_label.visible = (not bool(GameState.get_flag(flag_for_bang, false))) or has_story_ev


func begin_sparring() -> void:
	sparring_hits_left = 3
	_update_spar_bar()
	_pop_emote(TEX_ALERT)
	GameState.toast_requested.emit("友谊切磋开始！靠近咔咔按 E 挥木剑（剩余 3 次）")


func _update_spar_bar() -> void:
	if spar_bar_sprite == null:
		return
	if sparring_hits_left <= 0:
		spar_bar_sprite.visible = false
		return
	spar_bar_sprite.visible = true
	match sparring_hits_left:
		3:
			spar_bar_sprite.texture = TEX_REDBAR_06
		2:
			spar_bar_sprite.texture = TEX_REDBAR_04
		1:
			spar_bar_sprite.texture = TEX_REDBAR_02
		_:
			spar_bar_sprite.texture = TEX_REDBAR_00


func get_npc_id() -> String:
	return actor_id


func get_interaction_prompt() -> String:
	if actor_id == "skeleton" and sparring_hits_left > 0:
		return "挥木剑切磋 (%d/3)" % sparring_hits_left
	return "%s · %s" % [prompt_name, GameState.get_npc_heart_text(actor_id)]


func receive_gift(chosen_item_id: String = "") -> Dictionary:
	if NetworkManager.is_client():
		# The server settles gifts; a local one is clipped to +5 by the snapshot.
		NetworkManager.send_player_action("gift", {"npc_id": actor_id, "item_id": chosen_item_id})
		return {"ok": true, "pending": true}
	var result := GameState.give_gift(actor_id, GameState.get_npc_name(actor_id), chosen_item_id)
	if bool(result.get("ok", false)):
		_pop_emote(TEX_LOVE if bool(result.get("loved", false)) else TEX_CHAT)
		_refresh_marker()
	return result


func get_interaction_icon() -> Texture2D:
	if actor_id == "skeleton" and sparring_hits_left > 0:
		return TEX_SWORD
	return null


func interact(player_node: Node2D) -> void:
	velocity = Vector2.ZERO
	if actor_id == "skeleton" and sparring_hits_left > 0:
		if player_node != null and player_node.has_method("play_tool_action"):
			player_node.play_tool_action("sword")
		AudioManager.play_sfx("step_wood_stone", 1.15, 1.32)
		if sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation("hurt"):
			sprite.frame = 0
			sprite.play("hurt")
		_pop_emote(TEX_ALERT)
		sparring_hits_left = maxi(0, sparring_hits_left - GameState.get_tool_power("sword"))
		_update_spar_bar()
		if sparring_hits_left <= 0:
			sparring_hits_left = 0
			if spar_bar_sprite != null:
				spar_bar_sprite.visible = false
			DialogueManager.start_story("npc_skeleton_spar_win")
		else:
			GameState.toast_requested.emit("漂亮的一剑！再切磋 %d 次即可获胜" % sparring_hits_left)
		return

	_pop_emote(TEX_CHAT)
	if not story_id.is_empty():
		DialogueManager.start_story(story_id)


func _pop_emote(tex: Texture2D) -> void:
	if emote_sprite == null or tex == null:
		return
	if _emote_tween != null and _emote_tween.is_valid():
		_emote_tween.kill()
	emote_sprite.texture = tex
	var height := -41 if has_node("Umbrella") and $Umbrella.visible else -24
	emote_sprite.position = Vector2(0, height)
	emote_sprite.modulate.a = 1.0
	emote_sprite.visible = true
	_emote_tween = create_tween().set_parallel(true)
	_emote_tween.tween_property(emote_sprite, "position:y", height-7.0, 0.85)
	_emote_tween.tween_property(emote_sprite, "modulate:a", 0.0, 0.85)
	_emote_tween.chain().tween_callback(func() -> void:
		if emote_sprite != null:
			emote_sprite.visible = false
	)
