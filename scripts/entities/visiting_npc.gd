extends CharacterBody2D

const SpriteHelper := preload("res://scripts/utils/character_sprite_helper.gd")

var npc_id: String = "florist"
var activity: String = "散步"
var is_spouse: bool = false
var _sprite: AnimatedSprite2D = null
var _marker: Label = null
var _heart_tween: Tween = null
var tea_stall: Node2D
var _home_pos: Vector2 = Vector2.ZERO
var _stroll_timer: float = 1.8
var _stroll_target: Vector2 = Vector2.ZERO
var _facing := "down"


func setup(p_npc_id: String, p_activity: String, p_spouse: bool = false) -> void:
	npc_id = p_npc_id
	activity = p_activity
	is_spouse = p_spouse


func _ready() -> void:
	add_to_group("giftable_npcs")
	_home_pos = position
	_stroll_target = position
	collision_layer = 8
	collision_mask = 1

	var col := CollisionShape2D.new()
	var sh := CircleShape2D.new()
	sh.radius = 6.0
	col.shape = sh
	add_child(col)

	_sprite = AnimatedSprite2D.new()
	_sprite.name = "AnimatedSprite2D"
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.scale = Vector2.ONE * 0.4
	_sprite.offset = Vector2(0, -24)
	if npc_id == "companion":
		_sprite.sprite_frames = SpriteHelper.load_gender_frames(GameState.get_companion_gender())
		_sprite.play("idle_down")
	elif npc_id in ["blacksmith", "angler", "lumberjack", "goblin", "skeleton", "farmer"]:
		_sprite.sprite_frames = SpriteHelper.load_worker_frames(npc_id)
		_sprite.play("idle")
	else:
		_sprite.sprite_frames = SpriteHelper.load_character_frames(npc_id)
		_sprite.play("idle_down")
	add_child(_sprite)

	var area := Area2D.new()
	area.collision_layer = 4
	area.collision_mask = 0
	var ash := CircleShape2D.new()
	ash.radius = 22.0
	var acol := CollisionShape2D.new()
	acol.shape = ash
	area.add_child(acol)
	add_child(area)

	_marker = Label.new()
	_marker.name = "MarkerLabel"
	_marker.position = Vector2(-6, -34)
	_marker.add_theme_font_size_override("font_size", 11)
	_marker.visible = false
	add_child(_marker)


func get_npc_id() -> String:
	return npc_id


func get_interaction_prompt() -> String:
	if is_spouse:
		return "与伴侣%s聊天 · %s" % [GameState.get_companion_name(), GameState.get_npc_heart_text("companion")]
	return "%s · %s" % [GameState.get_npc_name(npc_id), GameState.get_npc_heart_text(npc_id)]


func _face_direction(direction: Vector2, walking: bool) -> void:
	if _sprite == null:
		return
	if npc_id != "wenjing":
		if absf(direction.x) > 1.0:
			_sprite.flip_h = direction.x < 0.0
		return
	if not direction.is_zero_approx():
		if absf(direction.x) > absf(direction.y):
			_facing = "left" if direction.x < 0.0 else "right"
		else:
			_facing = "up" if direction.y < 0.0 else "down"
	var animation := ("walk_" if walking else "idle_") + _facing
	if _sprite.animation != animation:
		_sprite.play(animation)


func _physics_process(delta: float) -> void:
	if DialogueManager.is_active or get_tree().paused:
		velocity = Vector2.ZERO
		_face_direction(Vector2.ZERO, false)
		return
	if is_instance_valid(tea_stall):
		_follow_tea_queue(delta)
		return
	_stroll_timer -= delta
	if _stroll_timer <= 0.0:
		_stroll_timer = randf_range(3.2, 6.0)
		_stroll_target = _home_pos + Vector2(randf_range(-18.0, 18.0), randf_range(-10.0, 10.0))
	var delta_p := _stroll_target - position
	if delta_p.length() > 3.0:
		velocity = delta_p.normalized() * 18.0
		_face_direction(delta_p, true)
		move_and_slide()
	else:
		velocity = Vector2.ZERO
		_face_direction(Vector2.ZERO, false)


func _follow_tea_queue(delta: float) -> void:
	const Tea := preload("res://scripts/entities/market_tea_stall.gd")
	var wet := GameState.current_weather in ["rainy", "thunderstorm"]
	var goal := tea_stall.position + (Tea.SHELTER if wet else Tea.QUEUE)
	var gap := goal - position
	if gap.length() <= 0.5:
		velocity = Vector2.ZERO
		_face_direction(Vector2.DOWN if wet else Vector2.UP, false)
		return
	velocity = gap.limit_length((36.0 if wet else 21.0) * delta) / maxf(delta, 0.001)
	_face_direction(gap, true)
	move_and_slide()


func interact(player_node: Node2D) -> void:
	if player_node != null:
		var toward_player := player_node.global_position - global_position
		if npc_id == "wenjing" or absf(toward_player.x) > 2.0:
			_face_direction(toward_player, false)
	if npc_id == "companion":
		DialogueManager.start_story("companion_yard_greet")
	else:
		DialogueManager.start_story("npc_" + npc_id + "_hub")


func receive_gift(chosen_item_id: String = "") -> Dictionary:
	if NetworkManager.is_client():
		NetworkManager.send_player_action("gift", {"npc_id": npc_id, "item_id": chosen_item_id})
		return {"ok": true, "pending": true}
	var label := GameState.get_companion_name() if npc_id == "companion" else GameState.get_npc_name(npc_id)
	var res := GameState.give_gift(npc_id, label, chosen_item_id)
	if bool(res.get("ok", false)) and _marker != null:
		_marker.text = "♥"
		_marker.add_theme_color_override("font_color", Color(1.0, 0.56, 0.68, 1.0))
		_marker.visible = true
		if str(res.get("tier", "")) == "loved":
			var host: Node = get_parent() if get_parent() != null else self
			for i in range(4):
				var hl := Label.new()
				hl.text = "♥"
				hl.z_index = 45
				hl.top_level = true
				hl.global_position = global_position + Vector2(randf_range(-10.0, 10.0), -26.0)
				hl.scale = Vector2(0.45, 0.45)
				hl.add_theme_font_size_override("font_size", 18)
				hl.add_theme_color_override("font_color", Color(1.0, 0.56, 0.72, 1.0))
				host.add_child(hl)
				var htw := hl.create_tween()
				htw.set_parallel(true)
				htw.tween_property(hl, "global_position:y", hl.global_position.y - randf_range(16.0, 28.0), 1.1).set_delay(float(i) * 0.10)
				htw.tween_property(hl, "modulate:a", 0.0, 1.0).set_delay(0.2 + float(i) * 0.10)
				htw.chain().tween_callback(hl.queue_free)
		if _heart_tween != null and _heart_tween.is_valid():
			_heart_tween.kill()
		_heart_tween = create_tween()
		_heart_tween.tween_interval(1.5)
		_heart_tween.tween_callback(func() -> void:
			if _marker != null:
				_marker.visible = false
		)
	return res
