extends "res://scripts/world/world_map_base.gd"

const GATHERABLE_SCENE := preload("res://scenes/entities/gatherable_node.tscn")
const SLIME_SCENE := preload("res://scenes/entities/slime.tscn")
const LADDER_SCENE := preload("res://scenes/entities/mine_ladder.tscn")
const ELEVATOR_SCENE := preload("res://scenes/entities/mine_elevator.tscn")
const PORTAL_SCENE := preload("res://scenes/entities/portal_zone.tscn")
const TILESET := preload("res://assets/tilesets/pastoral_tileset.tres")
const FIRE_STRIP := preload("res://assets/sprites/vfx/fire_01_strip4.png")
# GameState.enter_mine_floor() clamps at 999 and mine_ladder.gd refuses to move
# past it, so the deepest floor has nowhere to go: a rock broken there must not
# drop a "further down" ladder (probe floor 999, 14/16 rocks broken: MineLadder
# spawned, mine_ladders[999] recorded for later visits, and pressing E only said
# "这已经是矿洞最深的一层了").
const MAX_MINE_FLOOR := 999

var _rng := RandomNumberGenerator.new()
# Inner-ring tiles already holding a rock/slime: without this two entities can be
# rolled onto the same tile (measured 13 stacked rock pairs over floors 1-30), so
# one rock is buried inside the other and a ladder revealed from it can land in
# a still-standing rock.
var _used_tiles: Dictionary = {}
var _rocks_total: int = 0
var _rocks_cleared: int = 0
# Rock ids already counted in _rocks_cleared. Without it one rock could be
# counted twice (the breaker counts its own break, then the server's echo of
# that same break arrives) and a floor sync could inflate the "已清理 n/m" line
# with ids that do not exist on this floor.
var _cleared_rock_ids: Dictionary = {}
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
		if not NetworkManager.mine_floor_synced.is_connected(_on_mp_mine_floor_synced):
			NetworkManager.mine_floor_synced.connect(_on_mp_mine_floor_synced)
		if not NetworkManager.mine_monsters_synced.is_connected(_on_mp_mine_monsters_synced):
			NetworkManager.mine_monsters_synced.connect(_on_mp_mine_monsters_synced)


func _biome_for_floor(f: int) -> String:
	if f >= 31:
		return "lava"
	if f >= 16:
		return "frost"
	return "earth"


func _biome_label(biome: String) -> String:
	match biome:
		"frost": return "冰晶矿层"
		"lava": return "熔岩深层"
		_: return "土岩矿层"


func _apply_clock_tint(_minutes: int) -> void:
	if _night_tint != null and is_instance_valid(_night_tint):
		match _biome_for_floor(GameState.mine_floor):
			"frost":
				_night_tint.color = Color(0.42, 0.54, 0.78, 1.0)
			"lava":
				_night_tint.color = Color(0.68, 0.36, 0.32, 1.0)
			_:
				_night_tint.color = Color(0.46, 0.50, 0.66, 1.0)


func _attach_player_lantern() -> void:
	if _player == null or _player.get_node_or_null("PlayerLanternGlow") != null:
		return
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	var glow := Sprite2D.new()
	glow.name = "PlayerLanternGlow"
	glow.texture = _get_warm_glow_texture()
	glow.material = mat
	glow.z_index = 19
	var bonus := GameState.get_equipped_stat("glow_bonus")
	if GameState.get_item_count("starlight_lantern") > 0:
		bonus += 0.55
	var sc := 2.4 + bonus * 2.2
	glow.scale = Vector2(sc, sc * 0.9)
	glow.modulate = Color(1.0, 0.85, 0.55, 0.42)
	_player.add_child(glow)


func _generate_floor() -> void:
	_floor_num = GameState.mine_floor
	_rng.seed = hash("mine_%d_%d_%d" % [_floor_num, GameState.current_year, GameState.current_day])
	_rocks_cleared = 0
	_rocks_total = 0
	_cleared_rock_ids.clear()
	_ladder_spawned = false
	_used_tiles.clear()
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

	var biome := _biome_for_floor(_floor_num)
	match biome:
		"frost":
			ground.modulate = Color(0.76, 0.90, 1.08, 1.0)
		"lava":
			ground.modulate = Color(1.08, 0.72, 0.62, 1.0)
		_:
			ground.modulate = Color(0.92, 0.86, 0.80, 1.0)
	_apply_clock_tint(GameState.clock_minutes)
	_attach_player_lantern()
	_add_wall_bounds(w, h)
	var torch_tiles := [
		Vector2(2, 2), Vector2(int(w * 0.33), 2), Vector2(int(w * 0.66), 2), Vector2(w - 3, 2),
		Vector2(2, h - 3), Vector2(int(w * 0.33), h - 3), Vector2(int(w * 0.66), h - 3), Vector2(w - 3, h - 3),
		Vector2(2, int(h * 0.33)), Vector2(2, int(h * 0.66)),
		Vector2(w - 3, int(h * 0.33)), Vector2(w - 3, int(h * 0.66)),
		Vector2(int(w * 0.3), int(h * 0.35)), Vector2(int(w * 0.7), int(h * 0.35)),
		Vector2(int(w * 0.3), int(h * 0.65)), Vector2(int(w * 0.7), int(h * 0.65)),
	]
	for torch_tile in torch_tiles:
		_add_torch(Vector2(torch_tile.x * 16.0 + 8.0, torch_tile.y * 16.0 + 8.0))

	var spawn := get_node_or_null("Spawns/DefaultSpawn") as Node2D
	var spawn_pos := spawn.global_position if spawn != null else Vector2(w * 8.0, h * 5.0)
	var elevator := ELEVATOR_SCENE.instantiate()
	elevator.name = "MineElevator"
	elevator.position = spawn_pos + Vector2(30, 0)
	ysort.add_child(elevator)

	# Entrance plaza props flanking the elevator (kept clear of spawn, elevator & rock ring)
	var cart_tex := load("res://assets/sprites/props/sunnyside/minecart.png") as Texture2D
	if cart_tex != null:
		var cart := Sprite2D.new()
		cart.name = "MineEntranceCart"
		cart.texture = cart_tex
		cart.position = spawn_pos + Vector2(56, -2)
		cart.offset = Vector2(0, -10)
		ysort.add_child(cart)
	var pillar_tex := load("res://assets/sprites/props/sunnyside/stone_ruin_pillar.png") as Texture2D
	if pillar_tex != null:
		for p_off in [Vector2(-52, -16), Vector2(78, -16)]:
			var pil := Sprite2D.new()
			pil.texture = pillar_tex
			pil.position = spawn_pos + p_off
			pil.offset = Vector2(0, -14)
			pil.modulate = Color(0.85, 0.85, 0.92, 1.0)
			ysort.add_child(pil)

	var exit_portal := PORTAL_SCENE.instantiate()
	exit_portal.name = "MineExitPortal"
	exit_portal.position = Vector2(w * 8.0, (h - 2) * 16.0)
	exit_portal.set("target_scene_id", "whispering_woods")
	exit_portal.set("target_spawn_name", "FromMine")
	exit_portal.set("portal_size", Vector2(32, 20))
	get_node("Portals").add_child(exit_portal)

	var rock_total := 24 + mini(24, int(_floor_num * 2))
	for i in range(rock_total):
		# Roll a position for every index, broken or not: the RNG stream has to
		# stay identical between visits so a ladder recorded earlier today is
		# restored onto the same tile it dropped from, not onto a reshuffled one.
		var pos := _random_floor_pos(spawn_pos, w, h)
		var rock_id := "mine_%d_rock_%d" % [_floor_num, i]
		# A rock broken earlier today is remembered only by its 9999s gather
		# cooldown. Re-spawning it put a dimmed "already broken" rock back on the
		# floor, with its obstacle still solid for ores, directly under the
		# restored ladder, and reset the "已清理 n/m" counter to zero.
		if not NetworkManager.is_multiplayer() and GameState.get_gather_cooldown(rock_id) > 0.0:
			_rocks_total += 1
			_mark_rock_cleared(rock_id)
			continue
		var is_ore := i < 5 + int(_floor_num / 4)
		_spawn_rock(pos, is_ore, i)
	for j in range(3 + mini(7, int(_floor_num / 4))):
		# Roll for every index, killed or not, for the same reason as the rocks
		# above: a skip must not shift the RNG stream of the entities after it.
		var slime_pos := _random_floor_pos(spawn_pos, w, h)
		var slime_id := "mine_%d_slime_%d" % [_floor_num, j]
		# A slime killed earlier today pays rock + coins + combat XP, while the
		# floor's rocks stay broken until tomorrow. Respawning it on every
		# re-entry made walk-in / walk-out an unlimited faucet, and disagreed
		# with the multiplayer server, which remembers dead slimes per floor.
		if not NetworkManager.is_multiplayer() and GameState.get_gather_cooldown(slime_id) > 0.0:
			continue
		var slime := SLIME_SCENE.instantiate()
		slime.name = "Slime_%d" % j
		slime.set("node_id", slime_id)
		var m_kind := "slime"
		match _biome_for_floor(_floor_num):
			"frost":
				m_kind = ["frost_slime", "rock_crab", "ghost"][j % 3]
			"lava":
				m_kind = ["lava_slime", "bat", "ghost"][j % 3]
			_:
				m_kind = "bat" if (j % 3 == 1 and _floor_num >= 3) else "slime"
		slime.set("monster_kind", m_kind)
		slime.set("max_hp", 18 + _floor_num * 2 + (8 if m_kind == "rock_crab" else 0))
		slime.position = slime_pos
		ysort.add_child(slime)
		slime.owner = null

	# Single-player floors regenerate rocks whose 9999s gather cooldown keeps them
	# broken all day, so a ladder dropped earlier today must be restored instead
	# of re-rolled. Multiplayer keeps using the server's mine_floor_synced state.
	if not NetworkManager.is_multiplayer():
		var saved_ladder: Variant = GameState.mine_ladders.get(_floor_num, null)
		if typeof(saved_ladder) == TYPE_VECTOR2:
			_spawn_ladder(saved_ladder, false)

	if _floor_num >= MAX_MINE_FLOOR:
		# No ladder can ever spawn here (see _spawn_ladder), so do not promise one.
		GameState.toast_requested.emit("矿洞第 %d 层（%s）：这里已是矿洞最深处" % [_floor_num, _biome_label(_biome_for_floor(_floor_num))])
	else:
		GameState.toast_requested.emit("矿洞第 %d 层（%s）：敲碎岩石寻找向下的木梯" % [_floor_num, _biome_label(_biome_for_floor(_floor_num))])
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
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	var glow := Sprite2D.new()
	glow.texture = _get_warm_glow_texture()
	glow.material = mat
	glow.position = pos + Vector2(0, -2)
	glow.z_index = 3
	glow.scale = Vector2(2.6, 2.2)
	glow.modulate = Color(1.0, 0.72, 0.34, 0.42)
	add_child(glow)
	var tw := glow.create_tween().set_loops()
	tw.tween_property(glow, "scale", Vector2(2.85, 2.40), 0.75).set_trans(Tween.TRANS_SINE)
	tw.tween_property(glow, "scale", Vector2(2.45, 2.10), 0.85).set_trans(Tween.TRANS_SINE)


func _random_floor_pos(avoid: Vector2, w: int, h: int) -> Vector2:
	for _try in range(24):
		var tx := _rng.randi_range(3, w - 4)
		var ty := _rng.randi_range(3, h - 4)
		var pos := Vector2(tx * 16.0 + 8.0, ty * 16.0 + 8.0)
		if _used_tiles.has(Vector2i(tx, ty)):
			continue
		if pos.distance_to(avoid) < 64.0:
			continue
		if pos.distance_to(Vector2(w * 8.0, (h - 2) * 16.0)) < 40.0:
			continue
		_used_tiles[Vector2i(tx, ty)] = true
		return pos
	# Fallback: the old constant here was Vector2((w / 2) * 16.0, 6 * 16.0), which
	# for the shipped 26x18 mine equals Spawns/DefaultSpawn (208, 96) exactly, so a
	# run of bad rolls could bury the player's own spawn point under a rock. Walk
	# the ring in a fixed order instead and take the first free tile that still
	# keeps the spawn/portal clearance.
	var tile := _first_free_ring_tile(avoid, w, h)
	_used_tiles[tile] = true
	return Vector2(tile.x * 16.0 + 8.0, tile.y * 16.0 + 8.0)


func _first_free_ring_tile(avoid: Vector2, w: int, h: int) -> Vector2i:
	for ty in range(3, h - 3):
		for tx in range(3, w - 3):
			var key := Vector2i(tx, ty)
			if _used_tiles.has(key):
				continue
			var pos := Vector2(tx * 16.0 + 8.0, ty * 16.0 + 8.0)
			if pos.distance_to(avoid) < 64.0:
				continue
			if pos.distance_to(Vector2(w * 8.0, (h - 2) * 16.0)) < 40.0:
				continue
			return key
	return Vector2i(w / 2, h / 2)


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
		var biome_o := _biome_for_floor(_floor_num)
		var variants: Array[String] = ["stone", "iron", "gold", "crystal"]
		var rewards: Array[String] = ["copper_ore", "iron_ore", "gold_ore", "crystal_gem"]
		var ore_tier := 0
		if biome_o == "lava":
			ore_tier = 3 if (idx % 3 == 0) else 2
			if idx % 4 == 0:
				rock.set("kind", "ore")
				rock.set("variant", "crystal")
				rock.set("reward_item", "iridium_ore")
				rock.set("reward_amount", 1)
				rock.connect("gathered", _on_rock_gathered.bind(rock_id))
				get_node("YSortRoot").add_child(rock)
				_rocks_total += 1
				return
		elif biome_o == "frost":
			ore_tier = 1 if (idx % 2 == 0) else 3
		else:
			ore_tier = 0 if _floor_num < 5 else 1
		rock.set("kind", "ore")
		rock.set("variant", variants[ore_tier])
		rock.set("reward_item", rewards[ore_tier])
		rock.set("reward_amount", 1)
	else:
		var boulder_variants := ["boulder_med", "rubble_stone", "iron_boulder"]
		if NetworkManager.is_multiplayer():
			# The server settles one mine rock as a single item (rock x2). The extra
			# iron_ore an iron boulder pays out locally would never be granted, so a
			# client that mined it saw the ore in the backpack and lost it on the next
			# full inventory delta. Keep that sprite for single player only.
			boulder_variants = ["boulder_med", "rubble_stone"]
		rock.set("kind", "boulder")
		# Derived from the rock id, NOT drawn from _rng: a rock skipped because it
		# was broken earlier today must not shift the placement stream, or every
		# later rock and slime reshuffles on re-entry (measured floor 1: breaking
		# rock 5 moved rocks 6, 7 and the slime).
		var variant_idx := absi(hash("mine_%d_rock_%d_variant" % [_floor_num, idx])) % boulder_variants.size()
		rock.set("variant", boulder_variants[variant_idx])
		rock.set("reward_item", "rock")
		rock.set("reward_amount", 2)
	rock.connect("gathered", _on_rock_gathered.bind(rock_id))
	get_node("YSortRoot").add_child(rock)
	_rocks_total += 1


func _on_rock_gathered(kind_arg: String, variant_arg: String, pos: Vector2, rock_id: String = "") -> void:
	_mark_rock_cleared(rock_id)
	if not NetworkManager.is_client():
		var geode_chance := 0.14 * (2.0 if GameState.has_profession("prospector") else 1.0)
		if _rng.randf() < geode_chance:
			var g_id := "omni_geode" if _floor_num >= 16 else "geode"
			GameState.add_item(g_id, 1)
			GameState.toast_requested.emit("发现 %s ×1！（可在铁匠铺砸开）" % str(GameState.ITEM_NAMES.get(g_id, g_id)))
		elif _rng.randf() < (0.20 * (2.0 if GameState.has_profession("prospector") else 1.0)):
			GameState.add_item("coal", 1)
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
		_spawn_ladder(pos, true, rock_id)


func _mark_rock_cleared(rock_id: String) -> void:
	if rock_id.is_empty() or _cleared_rock_ids.has(rock_id):
		return
	_cleared_rock_ids[rock_id] = true
	_rocks_cleared = mini(_rocks_total, _cleared_rock_ids.size())


func _is_floor_rock_id(rock_id: String) -> bool:
	var prefix := "mine_%d_rock_" % _floor_num
	if not rock_id.begins_with(prefix):
		return false
	var idx_txt := rock_id.substr(prefix.length())
	if not idx_txt.is_valid_int():
		return false
	var idx := int(idx_txt)
	return idx >= 0 and idx < maxi(_rocks_total, 1)


func _ladder_tile_blocked(pos: Vector2, ignore_rock_id: String) -> bool:
	var ysort := get_node_or_null("YSortRoot")
	if ysort == null:
		return false
	for child in ysort.get_children():
		if not (child is Node2D) or child.is_queued_for_deletion():
			continue
		var nm := str(child.name)
		if not (nm.begins_with("MineRock_") or nm.begins_with("Slime_")):
			continue
		if (child as Node2D).position.distance_to(pos) >= 6.0:
			continue
		if not ignore_rock_id.is_empty() and str(child.get("node_id")) == ignore_rock_id:
			continue
		return true
	return false


func _find_mine_rock(ysort: Node, rock_id: String) -> Node:
	if rock_id.is_empty():
		return null
	var direct := ysort.get_node_or_null(rock_id)
	if direct != null:
		return direct
	for child in ysort.get_children():
		if str(child.get("node_id")) == rock_id:
			return child
	return null


# A late joiner must rebuild the floor the server already knows about: rocks
# broken earlier today never come back, and the day's single ladder is the only
# way down (the server will not drop a second one). Without this the newcomer
# saw a fresh floor, got "刚被同伴敲碎了" for rocks that looked intact, and could
# never descend while the ladder stayed invisible.
func _on_mp_mine_floor_synced(floor_num: int, floor_state: Dictionary) -> void:
	if floor_num != _floor_num:
		return
	var ysort := get_node_or_null("YSortRoot")
	if ysort == null:
		return
	var broken_raw: Variant = floor_state.get("broken_rocks", {})
	var broken: Dictionary = broken_raw if typeof(broken_raw) == TYPE_DICTIONARY else {}
	for raw_id in broken.keys():
		var broken_id := str(raw_id)
		# Only ids that exist on this floor may count or be remembered: a floor
		# record left over from another day/floor (or a hand-edited one) used to
		# push "已清理 n/m" up to n=m while every rock was still standing.
		if not _is_floor_rock_id(broken_id):
			continue
		GameState.set_gather_cooldown(broken_id, 9999.0)
		var rock := _find_mine_rock(ysort, broken_id)
		if rock != null:
			rock.queue_free()
		_mark_rock_cleared(broken_id)
	var dead_raw: Variant = floor_state.get("dead_slimes", {})
	var dead: Dictionary = dead_raw if typeof(dead_raw) == TYPE_DICTIONARY else {}
	for raw_idx in dead.keys():
		var slime := ysort.get_node_or_null("Slime_%s" % str(raw_idx))
		if slime != null:
			slime.queue_free()
	if _ladder_spawned or not bool(floor_state.get("has_ladder", false)):
		return
	var ladder_pos := Vector2.ZERO
	var lp_raw: Variant = floor_state.get("ladder_pos", null)
	if typeof(lp_raw) == TYPE_VECTOR2:
		ladder_pos = lp_raw
	elif typeof(lp_raw) == TYPE_DICTIONARY:
		var lp: Dictionary = lp_raw
		ladder_pos = Vector2(float(lp.get("x", 0.0)), float(lp.get("y", 0.0)))
	if ladder_pos != Vector2.ZERO:
		_spawn_ladder(ladder_pos, false)


func _on_mp_mine_rock_broken(floor_num: int, rock_id: String, ladder_pos: Vector2) -> void:
	if floor_num != _floor_num:
		return
	if not rock_id.is_empty():
		GameState.set_gather_cooldown(rock_id, 9999.0)
	var ysort := get_node_or_null("YSortRoot")
	if ysort != null:
		var rock := _find_mine_rock(ysort, rock_id)
		if rock != null:
			# Count only a rock this client still had: the echo of the local
			# player's own break arrives after that rock is already gone, and a
			# duplicate message finds nothing, so one rock is never counted twice.
			rock.queue_free()
			_mark_rock_cleared(rock_id)
	if _ladder_spawned or ladder_pos == Vector2.ZERO:
		return
	_spawn_ladder(ladder_pos, true, rock_id)


func _on_mp_mine_slime_killed(floor_num: int, slime_idx: int) -> void:
	if floor_num != _floor_num:
		return
	var ysort := get_node_or_null("YSortRoot")
	if ysort == null:
		return
	var slime := ysort.get_node_or_null("Slime_%d" % slime_idx)
	if slime != null:
		slime.queue_free()


func _on_mp_mine_monsters_synced(floor_num: int, monsters: Array) -> void:
	if floor_num != _floor_num:
		return
	var ysort := get_node_or_null("YSortRoot")
	if ysort == null:
		return
	# Clear local client-spawned Slimes once authoritative server monsters arrive
	for ch in ysort.get_children():
		var nm := str(ch.name)
		if nm.begins_with("Slime_"):
			ch.queue_free()
	var seen: Dictionary = {}
	for raw in monsters:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var md := raw as Dictionary
		var mid := str(md.get("id", ""))
		if mid.is_empty():
			continue
		seen[mid] = true
		var node_name := "SrvMon_" + mid
		var mon := ysort.get_node_or_null(node_name)
		if mon == null:
			mon = SLIME_SCENE.instantiate()
			mon.name = node_name
			mon.set("monster_kind", str(md.get("kind", "slime")))
			var sp: Variant = md.get("pos", Vector2(208, 176))
			if typeof(sp) == TYPE_VECTOR2:
				mon.position = sp as Vector2
			ysort.add_child(mon)
		if mon.has_method("apply_server_state"):
			mon.call("apply_server_state", md)
	for ch in ysort.get_children():
		var nm := str(ch.name)
		if nm.begins_with("SrvMon_"):
			var mid := nm.substr(7)
			if not seen.has(mid):
				ch.queue_free()


func _safe_ladder_pos(pos: Vector2) -> Vector2:
	# In multiplayer the server takes the ladder position from the breaking
	# client's report, so a bad/malicious report could plant it outside the
	# chamber (only +-4096 is clamped server-side). Rocks only ever spawn in
	# the inner tile ring, so clamp there: a real rock position is unchanged and
	# a bogus one can no longer leave the ladder unreachable inside the walls.
	var lo_x := 3.0 * 16.0 + 8.0
	var hi_x := float(map_width_tiles - 4) * 16.0 + 8.0
	var lo_y := 3.0 * 16.0 + 8.0
	var hi_y := float(map_height_tiles - 4) * 16.0 + 8.0
	var clamped := Vector2(clampf(pos.x, lo_x, hi_x), clampf(pos.y, lo_y, hi_y))
	# Clamping alone still lets a report land on the spawn marker or on the exit
	# portal (measured: _safe_ladder_pos(DefaultSpawn) returned (208, 96) unchanged,
	# i.e. a ladder in the player's feet). Snap to the nearest ring tile that keeps
	# the same clearance _random_floor_pos already guarantees for rocks.
	if _ladder_spot_ok(clamped):
		return clamped
	return _nearest_ladder_spot(clamped)


func _ladder_spot_ok(pos: Vector2) -> bool:
	var spawn := get_node_or_null("Spawns/DefaultSpawn") as Node2D
	if spawn != null and pos.distance_to(spawn.global_position) < 64.0:
		return false
	if pos.distance_to(Vector2(map_width_tiles * 8.0, (map_height_tiles - 2) * 16.0)) < 40.0:
		return false
	return true


func _nearest_ladder_spot(target: Vector2) -> Vector2:
	var best := target
	var best_d := INF
	# Prefer a tile no rock/slime already stands on: a relocated ladder dropped
	# onto an occupied tile is buried under a rock the player has to break first
	# (measured on floor 12: _safe_ladder_pos(portal) snapped to (200, 216),
	# which held a rock). Legitimate positions never reach this path, so the
	# preference only ever rescues a forged/out-of-bounds report.
	for allow_used in [false, true]:
		for ty in range(3, map_height_tiles - 3):
			for tx in range(3, map_width_tiles - 3):
				var p := Vector2(tx * 16.0 + 8.0, ty * 16.0 + 8.0)
				if not _ladder_spot_ok(p):
					continue
				if not allow_used and _used_tiles.has(Vector2i(tx, ty)):
					continue
				var d := p.distance_squared_to(target)
				if d < best_d:
					best_d = d
					best = p
		if best_d != INF:
			return best
	return best


func _spawn_ladder(pos: Vector2, announce: bool = true, source_rock_id: String = "") -> void:
	# Single guard for every caller (rock break, MP floor sync, MP rock sync, the
	# single-player restore): one floor can only ever hold one ladder node.
	if _floor_num >= MAX_MINE_FLOOR:
		# Nowhere to descend to: the ladder here would be a dead prop that lies in
		# its own toast and gets saved into mine_ladders for every later visit.
		return
	if _ladder_spawned:
		return
	_ladder_spawned = true
	var ladder_pos := _safe_ladder_pos(pos)
	# A ladder restored from the save or rebuilt from a floor sync can name a tile
	# that now holds an intact rock (a floor record from an older layout, another
	# day, or a stale MP floor state): the ladder then sits invisible inside that
	# rock and the only way down looks gone. A rock that just broke keeps its own
	# tile, so pass its id and it is never relocated away from the drop.
	if _ladder_tile_blocked(ladder_pos, source_rock_id):
		ladder_pos = _nearest_ladder_spot(ladder_pos)
	if not NetworkManager.is_multiplayer():
		GameState.record_mine_ladder(_floor_num, ladder_pos)
	var ladder := LADDER_SCENE.instantiate()
	ladder.name = "MineLadder"
	ladder.position = ladder_pos
	get_node("YSortRoot").add_child(ladder)
	if not announce:
		return
	GameState.toast_requested.emit("岩石下露出一架木梯！走近按 E 下到更深一层")
	AudioManager.play_sfx("affection_up", 1.02, 1.1)
