class_name MineCombatService
extends RefCounted

const TICK_INTERVAL := 0.10 # 10 Hz authoritative AI tick
const HIT_RANGE_SQ := 54.0 * 54.0

# floor_num (int) -> Dictionary of monster_id -> monster state dict
var floor_monsters: Dictionary = {}
# node_id (String) -> Dictionary of player_uid -> hit_count (for co-op rare ore nodes)
var ore_contributors: Dictionary = {}
var _tick_accum: float = 0.0
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	_rng.randomize()


func reset() -> void:
	floor_monsters.clear()
	ore_contributors.clear()
	_tick_accum = 0.0


func clear_day() -> void:
	floor_monsters.clear()
	ore_contributors.clear()


func biome_for_floor(fl: int) -> String:
	if fl >= 31:
		return "lava"
	if fl >= 16:
		return "frost"
	return "earth"


func ensure_floor_monsters(floor_num: int, seed_val: int) -> Dictionary:
	if floor_monsters.has(floor_num):
		return floor_monsters[floor_num] as Dictionary
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val ^ 0x5F3759DF
	var biome := biome_for_floor(floor_num)
	var pool: Array[String] = ["slime", "bat", "rock_crab"]
	if biome == "frost":
		pool = ["frost_slime", "bat", "ghost"]
	elif biome == "lava":
		pool = ["lava_slime", "ghost", "rock_crab"]
	var count := 2 + mini(4, int(floor_num / 2))
	var monsters: Dictionary = {}
	for i in range(count):
		var arch: String = pool[rng.randi_range(0, pool.size() - 1)]
		var hp := 30 + floor_num * 5
		var mx := rng.randf_range(80.0, 336.0)
		var my := rng.randf_range(128.0, 232.0)
		var mid := "m_%d_%d" % [floor_num, i]
		monsters[mid] = {
			"id": mid,
			"archetype": arch,
			"is_boss": false,
			"name": arch,
			"pos": Vector2(mx, my),
			"home": Vector2(mx, my),
			"hp": hp,
			"max_hp": hp,
			"alive": true,
			"damage_by_uid": {},
			"patrol_angle": rng.randf_range(0.0, TAU),
		}
	# Every 5th floor spawns a cooperative Mine Boss!
	if floor_num >= 5 and floor_num % 5 == 0:
		var boss_arch := "slime" if biome == "earth" else ("rock_crab" if biome == "frost" else "ghost")
		var boss_name := "翠岩史莱姆王" if biome == "earth" else ("冰霜巨蟹领主" if biome == "frost" else "熔岩深渊领主")
		var boss_hp := 160 + floor_num * 18
		var bid := "boss_%d" % floor_num
		monsters[bid] = {
			"id": bid,
			"archetype": boss_arch,
			"is_boss": true,
			"name": boss_name,
			"pos": Vector2(208.0, 176.0),
			"home": Vector2(208.0, 176.0),
			"hp": boss_hp,
			"max_hp": boss_hp,
			"alive": true,
			"damage_by_uid": {},
			"patrol_angle": 0.0,
		}
	floor_monsters[floor_num] = monsters
	return monsters


func serialize_floor_monsters(floor_num: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not floor_monsters.has(floor_num):
		return out
	var monsters: Dictionary = floor_monsters[floor_num]
	for raw_id in monsters.keys():
		var m: Dictionary = monsters[raw_id]
		out.append({
			"id": str(m["id"]),
			"archetype": str(m["archetype"]),
			"is_boss": bool(m["is_boss"]),
			"name": str(m["name"]),
			"pos": m["pos"],
			"hp": int(m["hp"]),
			"max_hp": int(m["max_hp"]),
			"alive": bool(m["alive"]),
		})
	return out


func tick(delta: float, players_by_floor: Dictionary) -> Array[int]:
	_tick_accum += delta
	if _tick_accum < TICK_INTERVAL:
		return []
	var step := _tick_accum
	_tick_accum = 0.0
	var dirty_floors: Array[int] = []
	for raw_fl in players_by_floor.keys():
		var fl := int(raw_fl)
		var plist: Array = players_by_floor[raw_fl]
		if plist.is_empty() or not floor_monsters.has(fl):
			continue
		var monsters: Dictionary = floor_monsters[fl]
		var any_alive := false
		for raw_id in monsters.keys():
			var m: Dictionary = monsters[raw_id]
			if not bool(m.get("alive", false)):
				continue
			any_alive = true
			var mpos: Vector2 = m["pos"]
			var target_pos: Vector2 = m["home"]
			var best_d := 96.0 * 96.0
			for pinfo in plist:
				var ppos: Vector2 = (pinfo as Dictionary).get("pos", Vector2.ZERO)
				var d2 := mpos.distance_squared_to(ppos)
				if d2 < best_d:
					best_d = d2
					target_pos = ppos
			if best_d >= 96.0 * 96.0:
				var ang := float(m.get("patrol_angle", 0.0)) + step * 0.9
				m["patrol_angle"] = ang
				target_pos = (m["home"] as Vector2) + Vector2(cos(ang), sin(ang)) * 22.0
			var speed := 32.0 if bool(m.get("is_boss", false)) else 26.0
			var diff := target_pos - mpos
			if diff.length() > 3.0:
				mpos += diff.normalized() * minf(diff.length(), speed * step)
			mpos.x = clampf(mpos.x, 48.0, 368.0)
			mpos.y = clampf(mpos.y, 48.0, 240.0)
			m["pos"] = mpos
		if any_alive:
			dirty_floors.append(fl)
	return dirty_floors


func apply_player_hit(floor_num: int, monster_id: String, attacker_uid: String, attacker_pos: Vector2, damage: int) -> Dictionary:
	if not floor_monsters.has(floor_num):
		return {"ok": false}
	var monsters: Dictionary = floor_monsters[floor_num]
	if not monsters.has(monster_id):
		return {"ok": false}
	var m: Dictionary = monsters[monster_id]
	if not bool(m.get("alive", false)):
		return {"ok": false, "reason": "dead"}
	var mpos: Vector2 = m["pos"]
	if attacker_pos.distance_squared_to(mpos) > HIT_RANGE_SQ * 2.5:
		return {"ok": false, "reason": "too_far"}
	var dmg := clampi(damage, 1, 250)
	var dmg_map: Dictionary = m["damage_by_uid"]
	dmg_map[attacker_uid] = int(dmg_map.get(attacker_uid, 0)) + dmg
	m["damage_by_uid"] = dmg_map
	m["hp"] = maxi(0, int(m["hp"]) - dmg)
	var killed := int(m["hp"]) <= 0
	var rewards_by_uid: Dictionary = {}
	if killed:
		m["alive"] = false
		var is_boss := bool(m.get("is_boss", false))
		var biome := biome_for_floor(floor_num)
		# Independent loot roll ONLY for players who actually dealt damage > 0!
		for raw_uid in dmg_map.keys():
			var uid := str(raw_uid)
			if int(dmg_map[raw_uid]) <= 0:
				continue
			var drops: Dictionary = {}
			var coins := 45 if is_boss else 4
			var xp := 40 if is_boss else 8
			if is_boss:
				drops["omni_geode"] = 1
				if biome == "earth":
					drops["iron_ore"] = 4
					drops["crystal_gem"] = 1
				elif biome == "frost":
					drops["gold_ore"] = 4
					drops["crystal_gem"] = 2
				else:
					drops["iridium_ore"] = 3
					drops["crystal_gem"] = 2
			else:
				var item_id := "copper_ore" if biome == "earth" else ("iron_ore" if biome == "frost" else "gold_ore")
				if _rng.randf() < 0.25:
					item_id = "geode" if biome != "lava" else "omni_geode"
				drops[item_id] = 1
			rewards_by_uid[uid] = {"items": drops, "coins": coins, "combat_xp": xp}
	return {
		"ok": true,
		"killed": killed,
		"is_boss": bool(m.get("is_boss", false)),
		"name": str(m.get("name", "")),
		"hp": int(m["hp"]),
		"max_hp": int(m["max_hp"]),
		"rewards_by_uid": rewards_by_uid,
	}


# ---------------------------------------------------------------------------
# Co-op Rare Ore Participation Tracking (bystanders receive 0!)
# ---------------------------------------------------------------------------

func record_ore_hit(node_id: String, player_uid: String) -> void:
	if node_id.is_empty() or player_uid.is_empty():
		return
	if not ore_contributors.has(node_id):
		ore_contributors[node_id] = {}
	var c: Dictionary = ore_contributors[node_id]
	c[player_uid] = int(c.get(player_uid, 0)) + 1
	ore_contributors[node_id] = c


func consume_ore_participants(node_id: String, breaker_uid: String) -> Array[String]:
	record_ore_hit(node_id, breaker_uid)
	var out: Array[String] = []
	if ore_contributors.has(node_id):
		var c: Dictionary = ore_contributors[node_id]
		for raw_uid in c.keys():
			if int(c[raw_uid]) > 0:
				out.append(str(raw_uid))
		ore_contributors.erase(node_id)
	return out
