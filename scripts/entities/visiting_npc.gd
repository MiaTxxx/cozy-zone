extends CharacterBody2D

const SpriteHelper := preload("res://scripts/utils/character_sprite_helper.gd")

var npc_id: String = "florist"
var activity: String = "散步"
var is_spouse: bool = false
var _sprite: AnimatedSprite2D = null
var _marker: Label = null
var _heart_tween: Tween = null
var _home_pos: Vector2 = Vector2.ZERO
var _stroll_timer: float = 1.8
var _stroll_target: Vector2 = Vector2.ZERO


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
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if npc_id == "companion":
		_sprite.sprite_frames = SpriteHelper.load_gender_frames(GameState.get_companion_gender())
		_sprite.play("idle_down")
	elif npc_id in ["blacksmith", "angler", "lumberjack", "goblin", "skeleton", "farmer"]:
		_sprite.scale = Vector2.ONE * 0.4
		_sprite.offset = Vector2(0, -24)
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
	_marker.position = Vector2(-6, -34)
	_marker.add_theme_font_size_override("font_size", 11)
	_marker.visible = false
	add_child(_marker)


func get_npc_id() -> String:
	return npc_id


func get_interaction_prompt() -> String:
	if is_spouse:
		return "与伴侣%s聊天 · %s" % [GameState.get_companion_name(), GameState.get_npc_heart_text("companion")]
	return "与%s聊天（%s）· %s" % [GameState.get_npc_name(npc_id), activity, GameState.get_npc_heart_text(npc_id)]


func _physics_process(delta: float) -> void:
	if DialogueManager.is_active or get_tree().paused:
		velocity = Vector2.ZERO
		return
	_stroll_timer -= delta
	if _stroll_timer <= 0.0:
		_stroll_timer = randf_range(3.2, 6.0)
		_stroll_target = _home_pos + Vector2(randf_range(-18.0, 18.0), randf_range(-10.0, 10.0))
	var delta_p := _stroll_target - position
	if delta_p.length() > 3.0:
		velocity = delta_p.normalized() * 18.0
		if _sprite != null and absf(delta_p.x) > 1.0:
			_sprite.flip_h = delta_p.x < 0.0
		move_and_slide()
	else:
		velocity = Vector2.ZERO


func interact(player_node: Node2D) -> void:
	if _sprite != null and player_node != null:
		var dx := player_node.global_position.x - global_position.x
		if absf(dx) > 2.0:
			_sprite.flip_h = dx < 0.0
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
		if _heart_tween != null and _heart_tween.is_valid():
			_heart_tween.kill()
		_heart_tween = create_tween()
		_heart_tween.tween_interval(1.5)
		_heart_tween.tween_callback(func() -> void:
			if _marker != null:
				_marker.visible = false
		)
	return res
