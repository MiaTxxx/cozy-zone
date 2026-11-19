extends "res://scripts/world/world_map_base.gd"

const GATHERABLE_SCENE := preload("res://scenes/entities/gatherable_node.tscn")
const SLIME_SCENE := preload("res://scenes/entities/slime.tscn")
const LADDER_SCENE := preload("res://scenes/entities/mine_ladder.tscn")
const ELEVATOR_SCENE := preload("res://scenes/entities/mine_elevator.tscn")
const PORTAL_SCENE := preload("res://scenes/entities/portal_zone.tscn")
const TILESET := preload("res://assets/tilesets/pastoral_tileset.tres")
const FIRE_STRIP := preload("res://assets/sprites/vfx/fire_01_strip4.png")

var _rng := RandomNumberGenerator.new()
var _rocks_total: int = 0
var _rocks_cleared: int = 0
var _ladder_spawned: bool = false
var _floor_num: int = 1


func _ready() -> void:
	super._ready()
	_generate_floor()
	if NetworkManager.is_client():
		if not NetworkManager.mine_rock_broken_synced.is_connected(_on_mp_mine_rock_broken):
			NetworkManager.mine_rock_broken_synced.connect(_on_mp_mine_rock_broken)
		if not NetworkManager.mine_slime_killed_synced.is_connected(_on_mp_mine_slime_killed):
			NetworkManager.mine_slime_killed_synced.connect(_on_mp_mine_slime_killed)


func _apply_clock_tint(_minutes: int) -> void:
	if _night_tint != null:
		_night_tint.color = Color(0.46, 0.5, 0.66, 1.0)


func _generate_floor() -> void:
	_floor_num = GameState.mine_floor
	_rng.seed = hash("mine_%d_%d_%d" % [_floor_num, GameState.current_year, GameState.current_day])
	_rocks_cleared = 0
	_rocks_total = 0
	_ladder_spawned = false
	var ground := get_node("GroundLayer") as TileMapLayer
	var ysort := get_node("YSortRoot") as Node2D
	var w := map_width_tiles
	var h := map_height_tiles
	var floor_tiles: Array[Vector2i] = [Vector2i(0, 1), Vector2i(0, 1), Vector2i(0, 1), Vector2i(7, 1)]
	for y in range(h):
		for x in range(w):
			var is_edge := x == 0 or y == 0 or x == w - 1 or y == h - 1
			var tile := Vector2i(6, 0) if is_edge else floor_tiles[_rng.randi_range(0, floor_tiles.size() - 1)]
			ground.set_cell(Vector2i(x, y), 0, tile)

	_add_wall_bounds(w, h)
	for torch_tile in [Vector2(2, 2), Vector2(w - 3, 2), Vector2(2, h - 3), Vector2(w - 3, h - 3)]:
		_add_torch(Vector2(torch_tile.x * 16.0 + 8.0, torch_tile.y * 16.0 + 8.0))

	var spawn := get_node_or_null("Spawns/DefaultSpawn") as Node2D
	var spawn_pos := spawn.global_position if spawn != null else Vector2(w * 8.0, h * 5.0)
	var elevator := ELEVATOR_SCENE.instantiate()
	elevator.name = "MineElevator"
	elevator.position = spawn_pos + Vector2(30, 0)
	ysort.add_child(elevator)

	var exit_portal := PORTAL_SCENE.instantiate()
	exit_portal.name = "MineExitPortal"
	exit_portal.position = Vector2(w * 8.0, (h - 2) * 16.0)
	exit_portal.set("target_scene_id", "whispering_woods")
	exit_portal.set("target_spawn_name", "FromMine")
	exit_portal.set("portal_size", Vector2(32, 20))
	get_node("Portals").add_child(exit_portal)

	var rock_total := 8 + mini(8, int(_floor_num / 3))
	for i in range(rock_total):
		var pos := _random_floor_pos(spawn_pos, w, h)
		var is_ore := i < 2 + int(_floor_num / 8)
		_spawn_rock(pos, is_ore, i)
	for j in range(1 + mini(3, int(_floor_num / 8))):
		var slime := SLIME_SCENE.instantiate()
		slime.name = "Slime_%d" % j
		slime.position = _random_floor_pos(spawn_pos, w, h)
		ysort.add_child(slime)
		slime.owner = null

	GameState.toast_requested.emit("矿洞第 %d 层：敲碎岩石寻找向下的木梯" % _floor_num)
	AudioManager.play_sfx("dialogue_open", 0.92, 1.0, -4.0)


func _add_wall_bounds(w: int, h: int) -> void:
	var body := StaticBody2D.new()
	body.name = "MineWalls"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	var edges := [
		[Vector2(w * 8.0, -8.0), Vector2(w * 16.0 + 32.0, 16.0)],
		[Vector2(w * 8.0, h * 16.0 + 8.0), Vector2(w * 16.0 + 32.0, 16.0)],
		[Vector2(-8.0, h * 8.0), Vector2(16.0, h * 16.0 + 32.0)],
		[Vector2(w * 16.0 + 8.0, h * 8.0), Vector2(16.0, h * 16.0 + 32.0)],
	]
	for i in range(edges.size()):
		var col := CollisionShape2D.new()
		col.name = "Wall_%d" % i
		var rect := RectangleShape2D.new()
		rect.size = edges[i][1]
		col.shape = rect
		col.position = edges[i][0]
		body.add_child(col)


func _add_torch(pos: Vector2) -> void:
	var fire := AnimatedSprite2D.new()
	fire.name = "Torch_%d_%d" % [int(pos.x), int(pos.y)]
	fire.position = pos
	fire.z_index = 4
	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")
	sf.add_animation("default")
	sf.set_animation_speed("default", 8.0)
	sf.set_animation_loop("default", true)
	var fw := maxi(1, int(FIRE_STRIP.get_width() / 4))
	for i in range(4):
		var at := AtlasTexture.new()
		at.atlas = FIRE_STRIP
		at.region = Rect2(i * fw, 0, fw, FIRE_STRIP.get_height())
		sf.add_frame("default", at)
	fire.sprite_frames = sf
	fire.play("default")
	add_child(fire)


func _random_floor_pos(avoid: Vector2, w: int, h: int) -> Vector2:
	for _try in range(24):
		var tx := _rng.randi_range(3, w - 4)
		var ty := _rng.randi_range(3, h - 4)
		var pos := Vector2(tx * 16.0 + 8.0, ty * 16.0 + 8.0)
		if pos.distance_to(avoid) < 64.0:
			continue
		if pos.distance_to(Vector2(w * 8.0, (h - 2) * 16.0)) < 40.0:
			continue
		return pos
	return Vector2((w / 2) * 16.0, 6 * 16.0)


func _spawn_rock(pos: Vector2, is_ore: bool, idx: int) -> void:
	var rock := GATHERABLE_SCENE.instantiate()
	rock.name = "MineRock_%02d" % idx
	rock.position = pos
	var rock_id := "mine_%d_rock_%d" % [_floor_num, idx]
	rock.set("node_id", rock_id)
	rock.set("cooldown_sec", 9999.0)
	rock.set("custom_scale", Vector2(0.85, 0.85))
	rock.set("one_shot", true)
	if is_ore:
		var ore_tier := 0
		if _floor_num >= 16:
			ore_tier = 3
		elif _floor_num >= 11:
			ore_tier = 2
		elif _floor_num >= 5:
			ore_tier = 1
		var variants := ["stone", "iron", "gold", "crystal"]
		var rewards := ["rock", "iron_ore", "gold_ore", "crystal_gem"]
		rock.set("kind", "ore")
		rock.set("variant", variants[ore_tier])
		rock.set("reward_item", rewards[ore_tier])
		rock.set("reward_amount", 1 if ore_tier < 2 else 1)
	else:
		var boulder_variants := ["boulder_med", "rubble_stone", "iron_boulder"]
		rock.set("kind", "boulder")
		rock.set("variant", boulder_variants[_rng.randi_range(0, boulder_variants.size() - 1)])
		rock.set("reward_item", "rock")
		rock.set("reward_amount", 2)
	rock.connect("gathered", _on_rock_gathered.bind(rock_id))
	get_node("YSortRoot").add_child(rock)
	_rocks_total += 1


func _on_rock_gathered(kind_arg: String, variant_arg: String, pos: Vector2, rock_id: String = "") -> void:
	_rocks_cleared += 1
	GameState.toast_requested.emit("矿洞第 %d 层：已清理 %d/%d 块岩石" % [_floor_num, _rocks_cleared, _rocks_total])
	if NetworkManager.is_client():
		var remaining_mp := _rocks_total - _rocks_cleared
		var ore_id_mp := "rock"
		var ore_amt_mp := 2
		if kind_arg == "ore":
			ore_amt_mp = 1
			match variant_arg:
				"iron":
					ore_id_mp = "iron_ore"
				"gold":
					ore_id_mp = "gold_ore"
				"crystal":
					ore_id_mp = "crystal_gem"
				_:
					ore_id_mp = "rock"
		NetworkManager.send_mine_break_rock(_floor_num, rock_id, pos, ore_id_mp, ore_amt_mp, remaining_mp)
		return
	if _ladder_spawned:
		return
	var remaining := _rocks_total - _rocks_cleared
	if _rocks_cleared >= 4 and (_rng.randf() < 0.30 or remaining <= 2):
		_spawn_ladder(pos)


func _on_mp_mine_rock_broken(floor_num: int, rock_id: String, ladder_pos: Vector2) -> void:
	if floor_num != _floor_num:
		return
	if not rock_id.is_empty():
		GameState.set_gather_cooldown(rock_id, 9999.0)
	var ysort := get_node_or_null("YSortRoot")
	if ysort != null:
		var rock := ysort.get_node_or_null(rock_id)
		if rock == null:
			for child in ysort.get_children():
				if str(child.get("node_id")) == rock_id:
					rock = child
					break
		if rock != null:
			rock.queue_free()
	if _ladder_spawned or ladder_pos == Vector2.ZERO:
		return
	_spawn_ladder(ladder_pos)


func _on_mp_mine_slime_killed(floor_num: int, slime_idx: int) -> void:
	if floor_num != _floor_num:
		return
	var ysort := get_node_or_null("YSortRoot")
	if ysort == null:
		return
	var slime := ysort.get_node_or_null("Slime_%d" % slime_idx)
	if slime != null:
		slime.queue_free()


func _spawn_ladder(pos: Vector2) -> void:
	_ladder_spawned = true
	var ladder := LADDER_SCENE.instantiate()
	ladder.name = "MineLadder"
	ladder.position = pos
	get_node("YSortRoot").add_child(ladder)
	GameState.toast_requested.emit("岩石下露出一架木梯！走近按 E 下到更深一层")
	AudioManager.play_sfx("affection_up", 1.02, 1.1)
