extends CharacterBody2D

const SpriteHelper := preload("res://scripts/utils/character_sprite_helper.gd")

var npc_id: String = "florist"
var activity: String = "散步"
var is_spouse: bool = false
var _sprite: AnimatedSprite2D = null
var _marker: Label = null
var _heart_tween: Tween = null


func setup(p_npc_id: String, p_activity: String, p_spouse: bool = false) -> void:
	npc_id = p_npc_id
	activity = p_activity
	is_spouse = p_spouse


func _ready() -> void:
	add_to_group("giftable_npcs")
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


func interact(_player_node: Node2D) -> void:
	if npc_id == "companion":
		DialogueManager.start_story("companion_yard_greet")
	else:
		DialogueManager.start_story("npc_" + npc_id + "_hub")


func receive_gift(chosen_item_id: String = "") -> Dictionary:
	if NetworkManager.is_client():
		NetworkManager.send_player_action("gift", {"npc_id": npc_id})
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
