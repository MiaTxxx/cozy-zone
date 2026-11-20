extends CharacterBody2D

const TEX_STONE_CHIP := preload("res://assets/sprites/vfx/tools/stone_chip.png")
const TEX_SLIME_STRIP := preload("res://assets/sprites/characters/slime_idle_strip4.png")

@export var max_hp: int = 20
@export var move_speed: float = 24.0

var hp: int = 20
var node_id: String = ""
var _attack_cooldown: float = 0.0
var _hit_flash: float = 0.0
var _dead: bool = false
var _tint: Color = Color(1.0, 1.0, 1.0, 1.0)

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	add_to_group("monsters")
	hp = max_hp
	sprite.sprite_frames = _build_frames()
	sprite.play("idle")
	_tint = Color(0.82 + randf() * 0.18, 1.0, 0.84 + randf() * 0.14, 1.0)
	sprite.modulate = _tint


func _build_frames() -> SpriteFrames:
	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")
	sf.add_animation("idle")
	sf.set_animation_speed("idle", 5.0)
	sf.set_animation_loop("idle", true)
	var fw := maxi(1, int(TEX_SLIME_STRIP.get_width() / 4))
	var fh := TEX_SLIME_STRIP.get_height()
	for i in range(4):
		var at := AtlasTexture.new()
		at.atlas = TEX_SLIME_STRIP
		at.region = Rect2(i * fw, 0, fw, fh)
		sf.add_frame("idle", at)
	return sf


func _physics_process(delta: float) -> void:
	if _dead:
		return
	if _attack_cooldown > 0.0:
		_attack_cooldown -= delta
	if _hit_flash > 0.0:
		_hit_flash -= delta
		sprite.modulate = Color(1.6, 1.6, 1.6, 1.0)
	elif sprite.modulate != _tint:
		sprite.modulate = _tint
	if DialogueManager.is_active or SceneManager.is_transitioning or GameState.has_open_modal() or get_tree().paused:
		velocity = Vector2.ZERO
		# A modal (multiplayer never pauses the tree) freezes the player but not
		# this AI; without a recovery the burned-down cooldown can fire on the
		# first frame control comes back, which is an undodgeable hit.
		_attack_cooldown = maxf(_attack_cooldown, 0.5)
		return
	var target := _nearest_player()
	if target == null:
		velocity = Vector2.ZERO
		return
	var diff := target.global_position - global_position
	var dist := diff.length()
	if dist < 150.0 and dist > 10.0:
		velocity = diff.normalized() * move_speed
		sprite.flip_h = diff.x < 0.0
		move_and_slide()
	else:
		velocity = Vector2.ZERO
	if dist < 16.0 and _attack_cooldown <= 0.0:
		_attack_cooldown = 1.25
		if target.has_method("take_damage"):
			target.call("take_damage", 8.0, global_position)


func _nearest_player() -> Node2D:
	var best: Node2D = null
	var best_d := INF
	for raw in get_tree().get_nodes_in_group("player"):
		if not (raw is Node2D):
			continue
		var p := raw as Node2D
		var d := global_position.distance_squared_to(p.global_position)
		if d < best_d:
			best_d = d
			best = p
	return best


func take_damage(amount: int, from_pos: Vector2 = Vector2.ZERO) -> void:
	if _dead:
		return
	hp -= amount
	_hit_flash = 0.12
	AudioManager.play_sfx("step_wood_stone", 1.18, 1.3)
	var parent := get_parent()
	if parent != null:
		ToolVfxHelper.spawn_arc_debris(parent, TEX_STONE_CHIP, global_position + Vector2(0, -6), 4, 14.0, 10.0, 12.0, 0.34, Color(0.7, 1.0, 0.7, 1.0), 5.0)
	if from_pos != Vector2.ZERO:
		# A raw position write ignored collision: five hits from inside a chamber
		# teleported the slime 30 px through the mine wall (measured x 30 -> 24 ->
		# 18 -> 12 -> 6 -> 0, walkable interior starts at x=6). move_and_collide
		# stops at the wall like the chase movement already does.
		var push := global_position - from_pos
		if push.length_squared() > 0.01:
			move_and_collide(push.normalized() * 6.0)
	if hp <= 0:
		_die()


func _die() -> void:
	if _dead:
		return
	_dead = true
	var slime_idx := -1
	var nm := str(name)
	if nm.begins_with("Slime_"):
		slime_idx = int(nm.substr(6))
	if NetworkManager.is_client():
		if slime_idx >= 0:
			NetworkManager.send_mine_slime_kill(GameState.mine_floor, slime_idx, "rock", 1)
			# The server adds the kill XP to the record, but dialogue-end snapshots
			# treat the client's skills as authoritative (the merge only caps how
			# fast it may grow), so without the local award MP kills showed no XP
			# and the saved value was rewritten to the lower one. Rocks already
			# pay their mining XP locally before notifying the server.
			GameState.add_skill_xp("combat", 5)
		var parent_mp := get_parent()
		if parent_mp != null:
			ToolVfxHelper.spawn_arc_debris(parent_mp, TEX_STONE_CHIP, global_position + Vector2(0, -6), 9, 24.0, 16.0, 16.0, 0.5, Color(0.7, 1.0, 0.7, 1.0), 6.0)
		queue_free()
		return
	GameState.add_item("rock", 1)
	GameState.add_coins(2)
	GameState.add_skill_xp("combat", 5)
	# Mark this floor slot dead for the rest of the day: gather_cooldowns is the
	# same per-day channel the floor's rocks use, and mine_level skips a slime
	# whose id is still armed. Without it every re-entry paid rock + coins + XP
	# again (unlimited faucet) while the rocks stayed broken.
	var death_id := node_id
	if death_id.is_empty() and slime_idx >= 0:
		death_id = "mine_%d_slime_%d" % [GameState.mine_floor, slime_idx]
	if not death_id.is_empty():
		GameState.set_gather_cooldown(death_id, 9999.0)
	GameState.toast_requested.emit("击败了一只矿洞史莱姆：石材 (+1) · 金币 (+2)")
	var parent := get_parent()
	if parent != null:
		ToolVfxHelper.spawn_arc_debris(parent, TEX_STONE_CHIP, global_position + Vector2(0, -6), 9, 24.0, 16.0, 16.0, 0.5, Color(0.7, 1.0, 0.7, 1.0), 6.0)
	queue_free()
