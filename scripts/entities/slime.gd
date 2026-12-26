extends CharacterBody2D

const TEX_STONE_CHIP := preload("res://assets/sprites/vfx/tools/stone_chip.png")
const TEX_SLIME_STRIP := preload("res://assets/sprites/characters/slime_idle_strip4.png")
const TEX_BAT_STRIP := preload("res://assets/sprites/characters/bat_strip4.png")
const TEX_CRAB_STRIP := preload("res://assets/sprites/characters/rock_crab_strip4.png")
const TEX_GHOST_STRIP := preload("res://assets/sprites/characters/ghost_strip4.png")

@export var max_hp: int = 20
@export var move_speed: float = 24.0
@export var monster_kind: String = "slime"

var hp: int = 20
var node_id: String = ""
var server_monster_id: String = ""
var is_boss: bool = false
var boss_name: String = ""
var _server_target_pos: Vector2 = Vector2.ZERO
var _boss_lbl: Label = null
var _contact_damage: float = 8.0
var _attack_cooldown: float = 0.0
var _hit_flash: float = 0.0
var _dead: bool = false
var _tint: Color = Color(1.0, 1.0, 1.0, 1.0)
var _hp_bar_bg: ColorRect = null
var _hp_bar_fill: ColorRect = null

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	add_to_group("monsters")
	hp = max_hp
	sprite.sprite_frames = _build_frames()
	sprite.play("idle")
	match monster_kind:
		"frost_slime":
			_tint = Color(0.68, 0.90, 1.15, 1.0)
			_contact_damage = 11.0
		"lava_slime":
			_tint = Color(1.18, 0.48, 0.36, 1.0)
			_contact_damage = 15.0
		"bat":
			_tint = Color.WHITE
			move_speed = 38.0
			_contact_damage = 10.0
		"rock_crab":
			_tint = Color.WHITE
			move_speed = 20.0
			_contact_damage = 12.0
		"ghost":
			_tint = Color(1.0, 1.0, 1.0, 0.88)
			move_speed = 28.0
			_contact_damage = 14.0
		_:
			_tint = Color(0.82 + randf() * 0.18, 1.0, 0.84 + randf() * 0.14, 1.0)
	sprite.modulate = _tint
	_hp_bar_bg = ColorRect.new()
	_hp_bar_bg.color = Color(0.14, 0.08, 0.08, 0.85)
	_hp_bar_bg.position = Vector2(-9, -20)
	_hp_bar_bg.size = Vector2(18, 3)
	_hp_bar_bg.visible = false
	_hp_bar_bg.z_index = 10
	add_child(_hp_bar_bg)
	_hp_bar_fill = ColorRect.new()
	_hp_bar_fill.color = Color(0.94, 0.32, 0.28, 1.0)
	_hp_bar_fill.size = Vector2(18, 3)
	_hp_bar_bg.add_child(_hp_bar_fill)


func _build_frames() -> SpriteFrames:
	var strip := TEX_SLIME_STRIP
	match monster_kind:
		"bat": strip = TEX_BAT_STRIP
		"rock_crab": strip = TEX_CRAB_STRIP
		"ghost": strip = TEX_GHOST_STRIP
	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")
	sf.add_animation("idle")
	sf.set_animation_speed("idle", 7.0 if monster_kind == "bat" else 5.0)
	sf.set_animation_loop("idle", true)
	var fw := maxi(1, int(strip.get_width() / 4))
	var fh := strip.get_height()
	for i in range(4):
		var at := AtlasTexture.new()
		at.atlas = strip
		at.region = Rect2(i * fw, 0, fw, fh)
		sf.add_frame("idle", at)
	return sf


func apply_server_state(data: Dictionary) -> void:
	server_monster_id = str(data.get("id", server_monster_id))
	is_boss = bool(data.get("is_boss", false))
	boss_name = str(data.get("name", ""))
	max_hp = maxi(1, int(data.get("max_hp", max_hp)))
	hp = clampi(int(data.get("hp", hp)), 0, max_hp)
	var sp: Variant = data.get("pos", global_position)
	if typeof(sp) == TYPE_VECTOR2:
		_server_target_pos = sp as Vector2
		if global_position.distance_to(_server_target_pos) > 96.0:
			global_position = _server_target_pos
	if is_boss:
		scale = Vector2(1.55, 1.55)
		_tint = Color(1.18, 0.88, 0.42, 1.0)
		if sprite != null:
			sprite.modulate = _tint
		if _boss_lbl == null:
			_boss_lbl = Label.new()
			_boss_lbl.position = Vector2(-42, -32)
			_boss_lbl.add_theme_font_size_override("font_size", 10)
			_boss_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.45, 1.0))
			add_child(_boss_lbl)
		_boss_lbl.text = "👑 %s (%d/%d)" % [boss_name, hp, max_hp]
	if _hp_bar_bg != null and _hp_bar_fill != null:
		var ratio := clampf(float(hp) / float(maxi(1, max_hp)), 0.0, 1.0)
		_hp_bar_bg.visible = (hp < max_hp or is_boss) and hp > 0
		_hp_bar_fill.size.x = 18.0 * ratio
		_hp_bar_fill.color = Color(0.96, 0.72, 0.18, 1.0) if is_boss else (Color(0.32, 0.88, 0.42, 1.0) if ratio > 0.5 else Color(0.94, 0.32, 0.28, 1.0))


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
	if NetworkManager.is_client() and not server_monster_id.is_empty():
		if _server_target_pos != Vector2.ZERO:
			global_position = global_position.lerp(_server_target_pos, minf(1.0, delta * 10.0))
		return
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
			target.call("take_damage", _contact_damage, global_position)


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
	if NetworkManager.is_client() and not server_monster_id.is_empty():
		_hit_flash = 0.12
		AudioManager.play_sfx("slime_hit", 0.92, 1.14)
		var hit_p_mp := _nearest_player()
		if hit_p_mp != null and hit_p_mp.has_method("trigger_impact_juice"):
			hit_p_mp.trigger_impact_juice(2.1, 0.03)
		var p_mp := get_parent()
		if p_mp != null:
			ToolVfxHelper.spawn_floating_text(p_mp, global_position + Vector2(0, -12), "-%d" % amount, Color(1.0, 0.45, 0.38, 1.0), 13)
		NetworkManager.send_mine_hit_monster(GameState.mine_floor, server_monster_id, amount)
		return
	hp -= amount
	_hit_flash = 0.12
	if _hp_bar_bg != null and _hp_bar_fill != null:
		var ratio := clampf(float(hp) / float(maxi(1, max_hp)), 0.0, 1.0)
		_hp_bar_bg.visible = hp < max_hp and hp > 0
		_hp_bar_fill.size.x = 18.0 * ratio
		_hp_bar_fill.color = Color(0.32, 0.88, 0.42, 1.0) if ratio > 0.5 else Color(0.94, 0.32, 0.28, 1.0)
	AudioManager.play_sfx("slime_hit", 0.92, 1.14)
	var hit_p := _nearest_player()
	if hit_p != null and hit_p.has_method("trigger_impact_juice"):
		hit_p.trigger_impact_juice(2.1, 0.03)
	var parent := get_parent()
	if parent != null:
		ToolVfxHelper.spawn_arc_debris(parent, ToolVfxHelper._get_slime_droplet_texture(), global_position + Vector2(0, -6), 5, 14.0, 10.0, 12.0, 0.34, Color(1.0, 1.0, 1.0, 0.95), 3.0)
		ToolVfxHelper.spawn_floating_text(parent, global_position + Vector2(0, -12), "-%d" % amount, Color(1.0, 0.45, 0.38, 1.0), 13)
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
			ToolVfxHelper.spawn_arc_debris(parent_mp, ToolVfxHelper._get_slime_droplet_texture(), global_position + Vector2(0, -6), 10, 24.0, 16.0, 16.0, 0.5, Color(1.0, 1.0, 1.0, 0.95), 3.0)
		queue_free()
		return
	var drop_item := "rock"
	match monster_kind:
		"bat": drop_item = "coal"
		"rock_crab": drop_item = "copper_ore"
		"ghost": drop_item = "crystal_gem"
		"lava_slime": drop_item = "omni_geode"
		"frost_slime": drop_item = "geode"
	var coin_bonus := int(round(GameState.get_equipped_stat("coin_bonus")))
	var total_coins := (4 if monster_kind in ["ghost", "lava_slime"] else 2) + coin_bonus
	GameState.add_item(drop_item, 1)
	GameState.add_coins(total_coins)
	GameState.add_skill_xp("combat", 8 if monster_kind in ["ghost", "lava_slime", "rock_crab"] else 5)
	var vamp := GameState.get_equipped_stat("vampire_hp")
	if vamp > 0.0:
		GameState.heal_health(vamp)
	var death_id := node_id
	if death_id.is_empty() and slime_idx >= 0:
		death_id = "mine_%d_slime_%d" % [GameState.mine_floor, slime_idx]
	if not death_id.is_empty():
		GameState.set_gather_cooldown(death_id, 9999.0)
	GameState.toast_requested.emit("击败了矿洞怪物：%s (+1) · 金币 (+%d)" % [str(GameState.ITEM_NAMES.get(drop_item, drop_item)), total_coins])
	AudioManager.play_sfx("slime_die", 0.94, 1.08)
	var parent := get_parent()
	if parent != null:
		var gel_tex := ToolVfxHelper._get_slime_droplet_texture()
		ToolVfxHelper.spawn_arc_debris(parent, gel_tex, global_position + Vector2(0, -6), 10, 24.0, 16.0, 16.0, 0.5, Color(1.0, 1.0, 1.0, 0.95), 3.0)
		ToolVfxHelper.spawn_floating_text(parent, global_position + Vector2(0, -18), "+%dG" % total_coins, Color(1.0, 0.90, 0.34, 1.0), 13)
		ToolVfxHelper.trigger_camera_shake(get_tree(), 2.4, 0.12)
		var drop_tex := load(str(GameState.ITEM_ICONS.get(drop_item, ""))) as Texture2D
		if drop_tex != null:
			ToolVfxHelper.spawn_bouncing_pickup(parent, drop_tex, global_position + Vector2(0, -4), _nearest_player())
	queue_free()
