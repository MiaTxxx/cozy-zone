extends Node

const SAVE_PATH := "user://cozy_zone_save.json"
const SAVE_VERSION := 6

const GLOBAL_STORY_FLAG_KEYS: Array[String] = [
	"community_center_restored",
]

func has_save(path: String = SAVE_PATH) -> bool:
	if not FileAccess.file_exists(path):
		return false
	return bool(get_save_preview(path).get("ok", false))


func delete_save(path: String = SAVE_PATH) -> bool:
	# Remove the save so a freshly installed build cannot silently resume old data.
	if not FileAccess.file_exists(path):
		return false
	var absolute := ProjectSettings.globalize_path(path)
	var err := DirAccess.remove_absolute(absolute)
	if err == OK:
		print("SaveManager: removed ", absolute)
	return err == OK


func save_game(player_pos: Vector2, path: String = SAVE_PATH) -> bool:
	var data := {
		"version": SAVE_VERSION,
		"game_title": GameState.GAME_TITLE,
		"player_name": GameState.player_name,
		"player_gender": GameState.player_gender,
		"current_scene_id": GameState.current_scene_id,
		"player_pos": {
			"x": player_pos.x,
			"y": player_pos.y,
		},
		"affection": GameState.affection,
		"story_flags": GameState.story_flags.duplicate(true),
		"inventory": GameState.inventory.duplicate(true),
		"picked_flower_ids": GameState.picked_flower_ids.duplicate(),
		"farm_plots": GameState.farm_plots.duplicate(true),
		"season": GameState.current_season,
		"auto_season_cycle": GameState.auto_season_cycle,
		"year": GameState.current_year,
		"day": GameState.current_day,
		"weather": GameState.current_weather,
		"tomorrow_weather": GameState.tomorrow_weather,
		"auto_weather_cycle": GameState.auto_weather_cycle,
		"coins": GameState.coins,
		"active_tool": GameState.active_tool,
		"owned_tools": GameState.owned_tools.duplicate(),
		"player_outfit_style": GameState.player_outfit_style,
		"player_hair_style": GameState.player_hair_style,
		"unlocked_codex": GameState.unlocked_codex.duplicate(),
		"gather_cooldowns": GameState.gather_cooldowns.duplicate(true),
		"mine_ladders": _serialize_mine_ladders(),
		"opened_chests": GameState.opened_chests.duplicate(),
		"best_ski_time": GameState.best_ski_time,
		"clock_minutes": GameState.clock_minutes,
		"energy": GameState.energy,
		"max_energy": GameState.max_energy,
		"shipping_bin": GameState.shipping_bin.duplicate(true),
		"times_passed_out": GameState.times_passed_out,
		"total_shipped_gold": GameState.total_shipped_gold,
		"auto_day_cycle": GameState.auto_day_cycle,
		"tool_levels": GameState.tool_levels.duplicate(true),
		"skills": GameState.skills.duplicate(true),
		"npc_friendship": GameState.npc_friendship.duplicate(true),
		"npc_gifts_today": GameState.npc_gifts_today.duplicate(true),
		"animals_cared_today": GameState.animals_cared_today.duplicate(true),
		"available_quests": GameState.available_quests.duplicate(true),
		"active_quests": GameState.active_quests.duplicate(true),
		"health": GameState.health,
		"max_health": GameState.max_health,
		"mine_floor": GameState.mine_floor,
		"mine_deepest": GameState.mine_deepest,
		"bundles_completed": GameState.bundles_completed.duplicate(),
		"daily_luck": GameState.daily_luck,
		"festival_claims": GameState.festival_claims.duplicate(true),
		"inventory_order": GameState.inventory_order.duplicate(),
		"hotbar_ids": GameState.hotbar_ids.duplicate(),
		"placed_machines": GameState.placed_machines.duplicate(true),
		"machine_counter": GameState.machine_counter,
		"heart_events_seen": GameState.heart_events_seen.duplicate(),
	}
	return _atomic_write_json(path, data)


func _atomic_write_json(path: String, data: Dictionary) -> bool:
	var abs_path := ProjectSettings.globalize_path(path)
	var parent_dir := abs_path.get_base_dir()
	if not parent_dir.is_empty():
		DirAccess.make_dir_recursive_absolute(parent_dir)
	var tmp_path := abs_path + ".tmp"
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: failed to open for writing: %s" % tmp_path)
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.flush()
	file.close()
	var rename_err := DirAccess.rename_absolute(tmp_path, abs_path)
	if rename_err != OK:
		# On Windows rename_absolute can fail if target exists; remove then rename.
		if FileAccess.file_exists(abs_path):
			DirAccess.remove_absolute(abs_path)
			rename_err = DirAccess.rename_absolute(tmp_path, abs_path)
	if rename_err != OK:
		push_error("SaveManager: atomic rename failed %s -> %s (err=%d)" % [tmp_path, abs_path, rename_err])
		return false
	return true


func _safe_int(value: Variant) -> int:
	match typeof(value):
		TYPE_INT:
			return int(value)
		TYPE_FLOAT:
			return int(float(value))
		TYPE_STRING:
			var s := str(value).strip_edges()
			return int(s) if s.is_valid_int() else 0
		TYPE_BOOL:
			return 1 if bool(value) else 0
		_:
			return 0


func _safe_float(value: Variant) -> float:
	match typeof(value):
		TYPE_INT:
			return float(value)
		TYPE_FLOAT:
			return float(value)
		TYPE_STRING:
			var s := str(value).strip_edges()
			return float(s) if s.is_valid_float() else 0.0
		TYPE_BOOL:
			return 1.0 if bool(value) else 0.0
		_:
			return 0.0


# JSON has no Vector2: store the dropped-ladder positions as {floor: {x, y}} so
# both the save file and the RPC world sync stay plain-dictionary shaped.
func _serialize_mine_ladders() -> Dictionary:
	var out: Dictionary = {}
	for raw_key in GameState.mine_ladders.keys():
		var floor_num := _safe_int(raw_key)
		var pos_val: Variant = GameState.mine_ladders[raw_key]
		if floor_num < 1 or typeof(pos_val) != TYPE_VECTOR2:
			continue
		var pos := pos_val as Vector2
		if not pos.is_finite():
			continue
		out[str(floor_num)] = {
			"x": clampf(pos.x, -100000.0, 100000.0),
			"y": clampf(pos.y, -100000.0, 100000.0),
		}
	return out


func _parse_mine_ladders(raw: Variant) -> Dictionary:
	var out: Dictionary = {}
	if typeof(raw) != TYPE_DICTIONARY:
		return out
	var src := raw as Dictionary
	var keys: Array[String] = []
	for raw_key in src.keys():
		keys.append(str(raw_key))
	keys.sort()
	for key in keys:
		if out.size() >= GameState.MAX_TRACKED_MINE_FLOORS:
			break
		var floor_num := _safe_int(key)
		if floor_num < 1:
			continue
		var pos_val: Variant = src[key]
		var pos := Vector2.ZERO
		var ok := false
		if typeof(pos_val) == TYPE_VECTOR2:
			pos = pos_val
			ok = true
		elif typeof(pos_val) == TYPE_DICTIONARY:
			var pd := pos_val as Dictionary
			if pd.has("x") and pd.has("y"):
				pos = Vector2(_safe_float(pd["x"]), _safe_float(pd["y"]))
				ok = true
		if not ok or not pos.is_finite():
			continue
		out[floor_num] = Vector2(
			clampf(pos.x, -100000.0, 100000.0),
			clampf(pos.y, -100000.0, 100000.0)
		)
	return out


func _migrate_save_data(data: Dictionary) -> Dictionary:
	var ver := int(data.get("version", 1))
	if ver < 6:
		# Version 1 stored the clock under current_* names. Without this rename
		# the loader silently resets an old save to spring, year 1, sunny.
		for legacy_pair in [
			["season", "current_season"],
			["weather", "current_weather"],
			["year", "current_year"],
			["day", "current_day"],
		]:
			var new_key := str(legacy_pair[0])
			var old_key := str(legacy_pair[1])
			if not data.has(new_key) and data.has(old_key):
				data[new_key] = data[old_key]
		if not data.has("global_story_flags"):
			var g_flags: Dictionary = {}
			var raw_flags: Variant = data.get("story_flags", {})
			if typeof(raw_flags) == TYPE_DICTIONARY:
				for gk in GLOBAL_STORY_FLAG_KEYS:
					if (raw_flags as Dictionary).has(gk):
						g_flags[gk] = (raw_flags as Dictionary)[gk]
			data["global_story_flags"] = g_flags
		data["version"] = SAVE_VERSION
	return data

func _parse_and_validate(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "error": "Save file does not exist"}

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "error": "Failed to open save file"}
	var text := file.get_as_text()
	file.close()

	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "error": "Corrupted save JSON"}

	var data := parsed as Dictionary
	var required_keys := [
		"player_name", "player_gender",
		"current_scene_id", "player_pos", "affection",
		"story_flags", "inventory", "picked_flower_ids"
	]
	for k in required_keys:
		if not data.has(k):
			return {"ok": false, "error": "Missing key: %s" % k}

	# The first shipped build predates the version key; its files are version 1.
	var ver := 1
	if data.has("version"):
		if typeof(data["version"]) != TYPE_INT and typeof(data["version"]) != TYPE_FLOAT:
			return {"ok": false, "error": "Invalid version"}
		ver = int(data["version"])
	if ver < 1 or ver > SAVE_VERSION:
		return {"ok": false, "error": "Unsupported save version: %d" % ver}
	data = _migrate_save_data(data)

	if typeof(data["player_name"]) != TYPE_STRING:
		return {"ok": false, "error": "Invalid string fields"}
	var gender := str(data["player_gender"])
	if gender != "boy" and gender != "girl":
		return {"ok": false, "error": "Invalid gender"}
	var scene_id := str(data["current_scene_id"])
	if not SceneManager.SCENES.has(scene_id):
		return {"ok": false, "error": "Unknown scene_id: %s" % scene_id}

	var pos_val: Variant = data["player_pos"]
	if typeof(pos_val) != TYPE_DICTIONARY:
		return {"ok": false, "error": "Invalid player_pos"}
	var pos_dict := pos_val as Dictionary
	if not (pos_dict.has("x") and pos_dict.has("y")):
		return {"ok": false, "error": "Incomplete player_pos"}

	if typeof(data["story_flags"]) != TYPE_DICTIONARY or typeof(data["inventory"]) != TYPE_DICTIONARY:
		return {"ok": false, "error": "Invalid dictionary fields"}
	if typeof(data["picked_flower_ids"]) != TYPE_ARRAY:
		return {"ok": false, "error": "Invalid picked_flower_ids"}
	if data.has("farm_plots") and typeof(data["farm_plots"]) != TYPE_DICTIONARY:
		return {"ok": false, "error": "Invalid farm_plots"}
	if data.has("coins") and typeof(data["coins"]) != TYPE_INT and typeof(data["coins"]) != TYPE_FLOAT:
		return {"ok": false, "error": "Invalid coins"}
	if data.has("active_tool") and typeof(data["active_tool"]) != TYPE_STRING:
		return {"ok": false, "error": "Invalid active_tool"}
	if data.has("player_outfit_style") and typeof(data["player_outfit_style"]) != TYPE_STRING:
		return {"ok": false, "error": "Invalid player_outfit_style"}
	if data.has("player_hair_style") and typeof(data["player_hair_style"]) != TYPE_STRING:
		return {"ok": false, "error": "Invalid player_hair_style"}
	if data.has("unlocked_codex") and typeof(data["unlocked_codex"]) != TYPE_ARRAY:
		return {"ok": false, "error": "Invalid unlocked_codex"}
	if data.has("gather_cooldowns") and typeof(data["gather_cooldowns"]) != TYPE_DICTIONARY:
		return {"ok": false, "error": "Invalid gather_cooldowns"}
	if data.has("opened_chests") and typeof(data["opened_chests"]) != TYPE_ARRAY:
		return {"ok": false, "error": "Invalid opened_chests"}
	if data.has("best_ski_time") and typeof(data["best_ski_time"]) != TYPE_INT and typeof(data["best_ski_time"]) != TYPE_FLOAT:
		return {"ok": false, "error": "Invalid best_ski_time"}
	if data.has("year") and typeof(data["year"]) != TYPE_INT and typeof(data["year"]) != TYPE_FLOAT:
		return {"ok": false, "error": "Invalid year"}
	if data.has("day") and typeof(data["day"]) != TYPE_INT and typeof(data["day"]) != TYPE_FLOAT:
		return {"ok": false, "error": "Invalid day"}

	return {"ok": true, "data": data}


func get_save_preview(path: String = SAVE_PATH) -> Dictionary:
	var res := _parse_and_validate(path)
	if not bool(res.get("ok", false)):
		return res
	var data: Dictionary = res["data"]
	return {
		"ok": true,
		"game_title": GameState.GAME_TITLE,
		"player_name": str(data["player_name"]),
		"player_gender": str(data["player_gender"]),
		"current_scene_id": str(data["current_scene_id"]),
		"affection": _safe_int(data["affection"]),
		"season": str(data.get("season", "spring")),
		"year": int(data.get("year", 1)),
		"day": int(data.get("day", 1)),
		"weather": str(data.get("weather", "sunny")),
	}


func load_game(path: String = SAVE_PATH) -> Dictionary:
	var res := _parse_and_validate(path)
	if not bool(res.get("ok", false)):
		return res

	var data: Dictionary = res["data"]
	var pos_dict: Dictionary = data["player_pos"]

	GameState.player_gender = str(data["player_gender"])
	var clean_name := str(data["player_name"]).strip_edges()
	GameState.player_name = clean_name if not clean_name.is_empty() else (
		GameState.DEFAULT_BOY_NAME if GameState.player_gender == "boy" else GameState.DEFAULT_GIRL_NAME
	)
	GameState.current_scene_id = str(data["current_scene_id"])
	GameState.pending_spawn_name = "DefaultSpawn"
	GameState.pending_saved_pos = Vector2(
		clampf(_safe_float(pos_dict["x"]), -100000.0, 100000.0),
		clampf(_safe_float(pos_dict["y"]), -100000.0, 100000.0)
	)
	GameState.use_saved_pos = true
	GameState.affection = maxi(0, _safe_int(data["affection"]))
	GameState.story_flags = (data["story_flags"] as Dictionary).duplicate(true)

	var inv: Dictionary = {}
	var raw_inv: Dictionary = data["inventory"]
	for raw_key in raw_inv.keys():
		inv[str(raw_key)] = maxi(0, _safe_int(raw_inv[raw_key]))
	for item_key in GameState.DEFAULT_INVENTORY.keys():
		if not inv.has(item_key):
			inv[item_key] = GameState.DEFAULT_INVENTORY[item_key]
	GameState.inventory = inv
	GameState.inventory_order.clear()
	if data.has("inventory_order") and typeof(data["inventory_order"]) == TYPE_ARRAY:
		for raw_order in (data["inventory_order"] as Array):
			var order_id := str(raw_order)
			if GameState.DEFAULT_INVENTORY.has(order_id) and not (order_id in GameState.inventory_order):
				GameState.inventory_order.append(order_id)
	for order_key in GameState.DEFAULT_INVENTORY.keys():
		if not (str(order_key) in GameState.inventory_order):
			GameState.inventory_order.append(str(order_key))
	GameState.hotbar_ids.clear()
	if data.has("hotbar_ids") and typeof(data["hotbar_ids"]) == TYPE_ARRAY:
		for raw_hot in (data["hotbar_ids"] as Array):
			GameState.hotbar_ids.append(str(raw_hot))
	while GameState.hotbar_ids.size() < GameState.HOTBAR_SIZE:
		GameState.hotbar_ids.append("")
	if GameState.hotbar_ids.size() > GameState.HOTBAR_SIZE:
		GameState.hotbar_ids.resize(GameState.HOTBAR_SIZE)

	var flowers: Array[String] = []
	for item in (data["picked_flower_ids"] as Array):
		flowers.append(str(item))
	GameState.picked_flower_ids = flowers

	var plots_variant: Variant = data.get("farm_plots", {})
	GameState.farm_plots = (
		(plots_variant as Dictionary).duplicate(true)
		if typeof(plots_variant) == TYPE_DICTIONARY
		else {}
	)
	for plot_key in GameState.farm_plots.keys():
		var entry: Variant = GameState.farm_plots[plot_key]
		if typeof(entry) != TYPE_DICTIONARY:
			GameState.farm_plots.erase(plot_key)
			continue
		var plots: Dictionary = entry as Dictionary
		var crop_id := str(plots.get("crop", ""))
		var stage := _safe_int(plots.get("stage", -1))
		if not GameState.FARM_CROPS.has(crop_id) or stage < 0 or stage > GameState.FARM_MAX_STAGE:
			GameState.farm_plots.erase(plot_key)
			continue
		plots["crop"] = crop_id
		plots["stage"] = stage
		plots["growth"] = maxf(0.0, _safe_float(plots.get("growth", 0.0)))
		plots["watered"] = bool(plots.get("watered", false))

	GameState.coins = maxi(0, _safe_int(data.get("coins", 20)))
	var saved_tool := str(data.get("active_tool", "seed"))
	GameState.active_tool = saved_tool if (saved_tool in GameState.TOOL_ORDER) else "seed"
	var restored_tools: Array[String] = []
	if data.has("owned_tools") and typeof(data["owned_tools"]) == TYPE_ARRAY:
		for raw_tool in (data["owned_tools"] as Array):
			var tid := str(raw_tool)
			if tid in GameState.TOOL_ORDER and not (tid in restored_tools):
				restored_tools.append(tid)
		GameState.owned_tools = restored_tools if not restored_tools.is_empty() else GameState.STARTER_TOOLS.duplicate()
	else:
		# Pre-v0.3 saves predate tool ownership: keep every tool so old players lose nothing.
		GameState.owned_tools = GameState.TOOL_ORDER.duplicate()
	if not GameState.has_tool(GameState.active_tool):
		GameState.active_tool = "seed"
	var saved_style := str(data.get("player_outfit_style", "classic"))
	GameState.player_outfit_style = "sunnyside" if saved_style == "sunnyside" else "classic"
	var saved_hair := str(data.get("player_hair_style", "curlyhair"))
	GameState.player_hair_style = saved_hair if (saved_hair in GameState.SUNNYSIDE_HAIRS) else "curlyhair"

	var codex: Array[String] = []
	if data.has("unlocked_codex") and typeof(data["unlocked_codex"]) == TYPE_ARRAY:
		for entry in (data["unlocked_codex"] as Array):
			var key := str(entry)
			if not (key in codex):
				codex.append(key)
	for inv_key in GameState.inventory.keys():
		var k := str(inv_key)
		if _safe_int(GameState.inventory[inv_key]) > 0 and not (k in codex):
			codex.append(k)
	GameState.unlocked_codex = codex

	var cooldowns: Dictionary = {}
	if data.has("gather_cooldowns") and typeof(data["gather_cooldowns"]) == TYPE_DICTIONARY:
		var raw_cd := data["gather_cooldowns"] as Dictionary
		for cd_key in raw_cd.keys():
			var val := _safe_float(raw_cd[cd_key])
			if val > 0.0:
				cooldowns[str(cd_key)] = val
	GameState.gather_cooldowns = cooldowns
	GameState.mine_ladders = _parse_mine_ladders(data.get("mine_ladders", {}))

	var chests: Array[String] = []
	if data.has("opened_chests") and typeof(data["opened_chests"]) == TYPE_ARRAY:
		for c_entry in (data["opened_chests"] as Array):
			var c_id := str(c_entry)
			if not c_id.is_empty() and not (c_id in chests):
				chests.append(c_id)
	GameState.opened_chests = chests
	GameState.best_ski_time = maxf(0.0, _safe_float(data.get("best_ski_time", 0.0)))
	GameState.clock_minutes = clampi(_safe_int(data.get("clock_minutes", GameState.CLOCK_START_MINUTES)), GameState.CLOCK_START_MINUTES, GameState.CLOCK_END_MINUTES)
	GameState._clock_tick_accum = 0.0
	GameState.max_energy = clampf(_safe_float(data.get("max_energy", GameState.MAX_ENERGY)), 50.0, 9999.0)
	GameState.energy = clampf(_safe_float(data.get("energy", GameState.max_energy)), 0.0, GameState.max_energy)
	GameState.times_passed_out = maxi(0, _safe_int(data.get("times_passed_out", 0)))
	GameState.total_shipped_gold = maxi(0, _safe_int(data.get("total_shipped_gold", 0)))
	GameState.auto_day_cycle = bool(data.get("auto_day_cycle", true))
	GameState.tool_levels = {"axe": 0, "pickaxe": 0, "water": 0, "rod": 0, "shovel": 0, "sword": 0}
	if data.has("tool_levels") and typeof(data["tool_levels"]) == TYPE_DICTIONARY:
		var raw_tools := data["tool_levels"] as Dictionary
		for tool_key in raw_tools.keys():
			var tid := str(tool_key)
			if GameState.tool_levels.has(tid):
				GameState.tool_levels[tid] = clampi(_safe_int(raw_tools[tool_key]), 0, GameState.TOOL_TIER_NAMES.size() - 1)
	GameState.skills = {"farming": 0, "mining": 0, "foraging": 0, "fishing": 0, "combat": 0}
	if data.has("skills") and typeof(data["skills"]) == TYPE_DICTIONARY:
		var raw_skills := data["skills"] as Dictionary
		for skill_key in raw_skills.keys():
			var sid := str(skill_key)
			if GameState.skills.has(sid):
				GameState.skills[sid] = maxi(0, _safe_int(raw_skills[skill_key]))
	GameState.npc_friendship = {}
	if data.has("npc_friendship") and typeof(data["npc_friendship"]) == TYPE_DICTIONARY:
		var raw_friends := data["npc_friendship"] as Dictionary
		for friend_key in raw_friends.keys():
			GameState.npc_friendship[str(friend_key)] = maxi(0, _safe_int(raw_friends[friend_key]))
	GameState.npc_gifts_today = {}
	if data.has("npc_gifts_today") and typeof(data["npc_gifts_today"]) == TYPE_DICTIONARY:
		var raw_gifts := data["npc_gifts_today"] as Dictionary
		for gift_key in raw_gifts.keys():
			GameState.npc_gifts_today[str(gift_key)] = bool(raw_gifts[gift_key])
	GameState.animals_cared_today = {}
	if data.has("animals_cared_today") and typeof(data["animals_cared_today"]) == TYPE_DICTIONARY:
		var raw_cared := data["animals_cared_today"] as Dictionary
		for care_key in raw_cared.keys():
			GameState.animals_cared_today[str(care_key)] = bool(raw_cared[care_key])
	GameState.available_quests.clear()
	if data.has("available_quests") and typeof(data["available_quests"]) == TYPE_ARRAY:
		for raw_q in (data["available_quests"] as Array):
			if typeof(raw_q) == TYPE_DICTIONARY:
				GameState.available_quests.append((raw_q as Dictionary).duplicate(true))
	GameState.active_quests.clear()
	if data.has("active_quests") and typeof(data["active_quests"]) == TYPE_ARRAY:
		for raw_q in (data["active_quests"] as Array):
			if typeof(raw_q) == TYPE_DICTIONARY:
				GameState.active_quests.append((raw_q as Dictionary).duplicate(true))
	GameState.max_health = clampf(_safe_float(data.get("max_health", GameState.MAX_HEALTH)), 20.0, 9999.0)
	GameState.health = clampf(_safe_float(data.get("health", GameState.max_health)), 0.0, GameState.max_health)
	GameState.mine_floor = maxi(1, _safe_int(data.get("mine_floor", 1)))
	GameState.mine_deepest = maxi(GameState.mine_floor, _safe_int(data.get("mine_deepest", GameState.mine_floor)))
	GameState.daily_luck = clampf(_safe_float(data.get("daily_luck", 0.0)), -0.1, 0.1)
	GameState.festival_claims = {}
	if data.has("festival_claims") and typeof(data["festival_claims"]) == TYPE_DICTIONARY:
		var raw_fest := data["festival_claims"] as Dictionary
		for fest_key in raw_fest.keys():
			GameState.festival_claims[str(fest_key)] = bool(raw_fest[fest_key])
	GameState.bundles_completed.clear()
	if data.has("bundles_completed") and typeof(data["bundles_completed"]) == TYPE_ARRAY:
		for raw_bundle in (data["bundles_completed"] as Array):
			var bid := str(raw_bundle)
			if not GameState.get_bundle_def(bid).is_empty() and not (bid in GameState.bundles_completed):
				GameState.bundles_completed.append(bid)
	GameState.heart_events_seen.clear()
	if data.has("heart_events_seen") and typeof(data["heart_events_seen"]) == TYPE_ARRAY:
		for raw_event in (data["heart_events_seen"] as Array):
			GameState.heart_events_seen.append(str(raw_event))
	GameState.placed_machines.clear()
	if data.has("placed_machines") and typeof(data["placed_machines"]) == TYPE_ARRAY:
		for raw_machine in (data["placed_machines"] as Array):
			if typeof(raw_machine) != TYPE_DICTIONARY:
				continue
			var machine: Dictionary = (raw_machine as Dictionary).duplicate(true)
			if str(machine.get("uid", "")).is_empty() or not GameState.is_machine_item(str(machine.get("machine_id", ""))):
				continue
			GameState.placed_machines.append(machine)
	GameState.machine_counter = maxi(0, _safe_int(data.get("machine_counter", GameState.placed_machines.size())))
	GameState.shipping_bin = {}
	if data.has("shipping_bin") and typeof(data["shipping_bin"]) == TYPE_DICTIONARY:
		var raw_ship := data["shipping_bin"] as Dictionary
		for ship_key in raw_ship.keys():
			var ship_id := str(ship_key)
			var ship_cnt := _safe_int(raw_ship[ship_key])
			if ship_cnt > 0 and GameState.ITEM_SELL_PRICES.has(ship_id):
				GameState.shipping_bin[ship_id] = ship_cnt

	GameState.game_title = GameState.GAME_TITLE
	var saved_season := str(data.get("season", "spring"))
	GameState.auto_season_cycle = bool(data.get("auto_season_cycle", true))
	GameState.current_season = saved_season if (saved_season in GameState.SEASONS) else "spring"
	GameState._season_timer = 0.0
	GameState.current_year = maxi(1, _safe_int(data.get("year", 1)))
	GameState.current_day = clampi(_safe_int(data.get("day", 1)), 1, GameState.DAYS_PER_SEASON)
	GameState._day_timer = 0.0
	var saved_weather := str(data.get("weather", ""))
	GameState.auto_weather_cycle = bool(data.get("auto_weather_cycle", true))
	GameState.current_weather = saved_weather if (saved_weather in GameState.WEATHERS) else "sunny"
	var saved_tomorrow := str(data.get("tomorrow_weather", ""))
	GameState.tomorrow_weather = saved_tomorrow if (saved_tomorrow in GameState.WEATHERS) else GameState.current_weather
	GameState.season_changed.emit(GameState.current_season)
	GameState.weather_changed.emit(GameState.current_weather)
	GameState.date_changed.emit(GameState.current_year, GameState.current_season, GameState.current_day)
	GameState.clock_changed.emit(GameState.clock_minutes)
	GameState.energy_changed.emit(GameState.energy, GameState.max_energy)
	GameState.health_changed.emit(GameState.health, GameState.max_health)
	GameState.coins_changed.emit(GameState.coins)
	GameState.tool_changed.emit(GameState.active_tool)
	GameState.tools_changed.emit()
	GameState.outfit_changed.emit()
	GameState.codex_changed.emit()
	GameState.state_changed.emit()
	GameState.affection_changed.emit(GameState.affection)
	GameState.inventory_changed.emit("wildflower", GameState.get_item_count("wildflower"))
	return {
		"ok": true,
		"scene_id": GameState.current_scene_id,
		"data": data,
	}


# ---------------------------------------------------------------------------
# Multiplayer split persistence: world.json + players/<player_uid>.json
# ---------------------------------------------------------------------------

func _sanitize_uid(player_uid: String) -> String:
	var out := ""
	for i in range(player_uid.length()):
		var ch := player_uid.unicode_at(i)
		var is_alnum := (ch >= 48 and ch <= 57) or (ch >= 65 and ch <= 90) or (ch >= 97 and ch <= 122) or ch == 95 or ch == 45
		if is_alnum:
			out += player_uid[i]
	return out


func serialize_world_state() -> Dictionary:
	var global_flags: Dictionary = {}
	for gk in GLOBAL_STORY_FLAG_KEYS:
		if GameState.story_flags.has(gk):
			global_flags[gk] = GameState.story_flags[gk]
	return {
		"version": SAVE_VERSION,
		"current_year": GameState.current_year,
		"current_season": GameState.current_season,
		"current_day": GameState.current_day,
		"current_weather": GameState.current_weather,
		"tomorrow_weather": GameState.tomorrow_weather,
		"auto_season_cycle": GameState.auto_season_cycle,
		"auto_weather_cycle": GameState.auto_weather_cycle,
		"auto_day_cycle": GameState.auto_day_cycle,
		"clock_minutes": GameState.clock_minutes,
		"daily_luck": GameState.daily_luck,
		"farm_plots": GameState.farm_plots.duplicate(true),
		"placed_machines": GameState.placed_machines.duplicate(true),
		"machine_counter": GameState.machine_counter,
		"gather_cooldowns": GameState.gather_cooldowns.duplicate(true),
		"mine_ladders": _serialize_mine_ladders(),
		"picked_flower_ids": GameState.picked_flower_ids.duplicate(),
		"opened_chests": GameState.opened_chests.duplicate(),
		"bundles_completed": GameState.bundles_completed.duplicate(),
		"festival_claims": GameState.festival_claims.duplicate(true),
		"best_ski_time": GameState.best_ski_time,
		"mine_deepest": GameState.mine_deepest,
		"global_story_flags": global_flags,
	}


func apply_world_state(data: Dictionary, emit_signals: bool = true) -> void:
	GameState.current_year = maxi(1, _safe_int(data.get("current_year", 1)))
	var saved_season := str(data.get("current_season", "spring"))
	GameState.current_season = saved_season if (saved_season in GameState.SEASONS) else "spring"
	GameState.current_day = clampi(_safe_int(data.get("current_day", 1)), 1, GameState.DAYS_PER_SEASON)
	GameState._season_timer = 0.0
	GameState._day_timer = 0.0
	var saved_weather := str(data.get("current_weather", "sunny"))
	GameState.current_weather = saved_weather if (saved_weather in GameState.WEATHERS) else "sunny"
	var saved_tomorrow := str(data.get("tomorrow_weather", "sunny"))
	GameState.tomorrow_weather = saved_tomorrow if (saved_tomorrow in GameState.WEATHERS) else "sunny"
	GameState.auto_season_cycle = bool(data.get("auto_season_cycle", true))
	GameState.auto_weather_cycle = bool(data.get("auto_weather_cycle", true))
	GameState.auto_day_cycle = bool(data.get("auto_day_cycle", true))
	GameState.clock_minutes = clampi(
		_safe_int(data.get("clock_minutes", GameState.CLOCK_START_MINUTES)),
		GameState.CLOCK_START_MINUTES,
		GameState.CLOCK_END_MINUTES
	)
	GameState._clock_tick_accum = 0.0
	GameState.daily_luck = clampf(_safe_float(data.get("daily_luck", 0.0)), -0.1, 0.1)

	var plots_variant: Variant = data.get("farm_plots", {})
	GameState.farm_plots = (plots_variant as Dictionary).duplicate(true) if typeof(plots_variant) == TYPE_DICTIONARY else {}
	for plot_key in GameState.farm_plots.keys():
		var entry: Variant = GameState.farm_plots[plot_key]
		if typeof(entry) != TYPE_DICTIONARY:
			GameState.farm_plots.erase(plot_key)
			continue
		var p := entry as Dictionary
		var crop_id := str(p.get("crop", ""))
		var stage := _safe_int(p.get("stage", -1))
		if not GameState.FARM_CROPS.has(crop_id) or stage < 0 or stage > GameState.FARM_MAX_STAGE:
			GameState.farm_plots.erase(plot_key)
			continue
		p["crop"] = crop_id
		p["stage"] = stage
		p["growth"] = maxf(0.0, _safe_float(p.get("growth", 0.0)))
		p["watered"] = bool(p.get("watered", false))

	GameState.placed_machines.clear()
	if data.has("placed_machines") and typeof(data["placed_machines"]) == TYPE_ARRAY:
		for raw_m in (data["placed_machines"] as Array):
			if typeof(raw_m) != TYPE_DICTIONARY:
				continue
			var m := (raw_m as Dictionary).duplicate(true)
			if str(m.get("uid", "")).is_empty() or not GameState.is_machine_item(str(m.get("machine_id", ""))):
				continue
			GameState.placed_machines.append(m)
	GameState.machine_counter = maxi(0, _safe_int(data.get("machine_counter", GameState.placed_machines.size())))

	var cooldowns: Dictionary = {}
	if data.has("gather_cooldowns") and typeof(data["gather_cooldowns"]) == TYPE_DICTIONARY:
		var raw_cd := data["gather_cooldowns"] as Dictionary
		for cd_k in raw_cd.keys():
			var val := _safe_float(raw_cd[cd_k])
			if val > 0.0:
				cooldowns[str(cd_k)] = val
	GameState.gather_cooldowns = cooldowns
	GameState.mine_ladders = _parse_mine_ladders(data.get("mine_ladders", {}))

	var flowers: Array[String] = []
	if data.has("picked_flower_ids") and typeof(data["picked_flower_ids"]) == TYPE_ARRAY:
		for item in (data["picked_flower_ids"] as Array):
			var fid := str(item)
			if not fid.is_empty() and not (fid in flowers):
				flowers.append(fid)
	GameState.picked_flower_ids = flowers

	var chests: Array[String] = []
	if data.has("opened_chests") and typeof(data["opened_chests"]) == TYPE_ARRAY:
		for c_entry in (data["opened_chests"] as Array):
			var cid := str(c_entry)
			if not cid.is_empty() and not (cid in chests):
				chests.append(cid)
	GameState.opened_chests = chests

	GameState.bundles_completed.clear()
	if data.has("bundles_completed") and typeof(data["bundles_completed"]) == TYPE_ARRAY:
		for raw_b in (data["bundles_completed"] as Array):
			var bid := str(raw_b)
			if not GameState.get_bundle_def(bid).is_empty() and not (bid in GameState.bundles_completed):
				GameState.bundles_completed.append(bid)

	GameState.festival_claims = {}
	if data.has("festival_claims") and typeof(data["festival_claims"]) == TYPE_DICTIONARY:
		var raw_f := data["festival_claims"] as Dictionary
		for fk in raw_f.keys():
			GameState.festival_claims[str(fk)] = bool(raw_f[fk])

	GameState.best_ski_time = maxf(0.0, _safe_float(data.get("best_ski_time", 0.0)))
	GameState.mine_deepest = maxi(1, _safe_int(data.get("mine_deepest", 1)))

	if data.has("global_story_flags") and typeof(data["global_story_flags"]) == TYPE_DICTIONARY:
		# World-owned flags are authoritative: drop the ones this world no longer
		# reports so a client that switched servers cannot keep the old world's story.
		for gk in GLOBAL_STORY_FLAG_KEYS:
			GameState.story_flags.erase(gk)
		var gf := data["global_story_flags"] as Dictionary
		for gk in gf.keys():
			GameState.story_flags[str(gk)] = gf[gk]

	if emit_signals:
		GameState.season_changed.emit(GameState.current_season)
		GameState.weather_changed.emit(GameState.current_weather)
		GameState.date_changed.emit(GameState.current_year, GameState.current_season, GameState.current_day)
		GameState.clock_changed.emit(GameState.clock_minutes)
		GameState.farm_changed.emit()
		GameState.state_changed.emit()


func create_default_player_record(player_uid: String, auth_token: String, profile: Dictionary = {}) -> Dictionary:
	var gender := "girl" if str(profile.get("player_gender", "boy")) == "girl" else "boy"
	var clean_name := str(profile.get("player_name", "")).strip_edges()
	if clean_name.is_empty():
		clean_name = GameState.DEFAULT_BOY_NAME if gender == "boy" else GameState.DEFAULT_GIRL_NAME
	var style := "sunnyside" if str(profile.get("player_outfit_style", "classic")) == "sunnyside" else "classic"
	var hair_raw := str(profile.get("player_hair_style", "curlyhair"))
	var hair := hair_raw if (hair_raw in GameState.SUNNYSIDE_HAIRS) else "curlyhair"
	var inv := GameState.DEFAULT_INVENTORY.duplicate(true)
	inv["carrot_seed"] = 15
	inv["wood"] = 5
	var inv_order: Array[String] = []
	for k in GameState.DEFAULT_INVENTORY.keys():
		inv_order.append(str(k))
	var hotbar: Array[String] = []
	for _i in range(GameState.HOTBAR_SIZE):
		hotbar.append("")
	var codex: Array[String] = []
	for k in inv.keys():
		if int(inv[k]) > 0:
			codex.append(str(k))
	return {
		"version": SAVE_VERSION,
		"player_uid": player_uid,
		"auth_token": auth_token,
		"player_name": clean_name,
		"player_gender": gender,
		"player_outfit_style": style,
		"player_hair_style": hair,
		"current_scene_id": "cottage_yard",
		"player_pos": {"x": 240.0, "y": 190.0},
		"use_saved_pos": false,
		"mine_floor": 1,
		"coins": 50,
		"inventory": inv,
		"inventory_order": inv_order,
		"hotbar_ids": hotbar,
		"owned_tools": GameState.STARTER_TOOLS.duplicate(),
		"active_tool": "seed",
		"tool_levels": {"axe": 0, "pickaxe": 0, "water": 0, "rod": 0, "shovel": 0, "sword": 0},
		"energy": GameState.MAX_ENERGY,
		"max_energy": GameState.MAX_ENERGY,
		"health": GameState.MAX_HEALTH,
		"max_health": GameState.MAX_HEALTH,
		"skills": {"farming": 0, "mining": 0, "foraging": 0, "fishing": 0, "combat": 0},
		"npc_friendship": {},
		"affection": 0,
		"npc_gifts_today": {},
		"animals_cared_today": {},
		"active_quests": [],
		"available_quests": [],
		"unlocked_codex": codex,
		"shipping_bin": {},
		"total_shipped_gold": 0,
		"times_passed_out": 0,
		"heart_events_seen": [],
		"personal_story_flags": {"intro_seen": true},
	}


func serialize_local_player_record(player_uid: String, auth_token: String, player_pos: Vector2) -> Dictionary:
	var personal_flags: Dictionary = {}
	for k in GameState.story_flags.keys():
		var sk := str(k)
		if not (sk in GLOBAL_STORY_FLAG_KEYS):
			personal_flags[sk] = GameState.story_flags[k]
	return {
		"version": SAVE_VERSION,
		"player_uid": player_uid,
		"auth_token": auth_token,
		"player_name": GameState.player_name,
		"player_gender": GameState.player_gender,
		"player_outfit_style": GameState.player_outfit_style,
		"player_hair_style": GameState.player_hair_style,
		"current_scene_id": GameState.current_scene_id,
		"player_pos": {"x": player_pos.x, "y": player_pos.y},
		"use_saved_pos": true,
		"mine_floor": GameState.mine_floor,
		"coins": GameState.coins,
		"inventory": GameState.inventory.duplicate(true),
		"inventory_order": GameState.inventory_order.duplicate(),
		"hotbar_ids": GameState.hotbar_ids.duplicate(),
		"owned_tools": GameState.owned_tools.duplicate(),
		"active_tool": GameState.active_tool,
		"tool_levels": GameState.tool_levels.duplicate(true),
		"energy": GameState.energy,
		"max_energy": GameState.max_energy,
		"health": GameState.health,
		"max_health": GameState.max_health,
		"skills": GameState.skills.duplicate(true),
		"npc_friendship": GameState.npc_friendship.duplicate(true),
		"affection": GameState.affection,
		"npc_gifts_today": GameState.npc_gifts_today.duplicate(true),
		"animals_cared_today": GameState.animals_cared_today.duplicate(true),
		"active_quests": GameState.active_quests.duplicate(true),
		"available_quests": GameState.available_quests.duplicate(true),
		"unlocked_codex": GameState.unlocked_codex.duplicate(),
		"shipping_bin": GameState.shipping_bin.duplicate(true),
		"total_shipped_gold": GameState.total_shipped_gold,
		"times_passed_out": GameState.times_passed_out,
		"heart_events_seen": GameState.heart_events_seen.duplicate(),
		"personal_story_flags": personal_flags,
	}


func apply_player_record_to_local(record: Dictionary, emit_signals: bool = true) -> void:
	GameState.player_gender = "girl" if str(record.get("player_gender", "boy")) == "girl" else "boy"
	var clean_name := str(record.get("player_name", "")).strip_edges()
	GameState.player_name = clean_name if not clean_name.is_empty() else (
		GameState.DEFAULT_BOY_NAME if GameState.player_gender == "boy" else GameState.DEFAULT_GIRL_NAME
	)
	var style := str(record.get("player_outfit_style", "classic"))
	GameState.player_outfit_style = "sunnyside" if style == "sunnyside" else "classic"
	var hair := str(record.get("player_hair_style", "curlyhair"))
	GameState.player_hair_style = hair if (hair in GameState.SUNNYSIDE_HAIRS) else "curlyhair"

	var scene_id := str(record.get("current_scene_id", "cottage_yard"))
	GameState.current_scene_id = scene_id if SceneManager.SCENES.has(scene_id) else "cottage_yard"
	var pos_val: Variant = record.get("player_pos", {})
	if typeof(pos_val) == TYPE_DICTIONARY and (pos_val as Dictionary).has("x") and (pos_val as Dictionary).has("y"):
		var pd := pos_val as Dictionary
		GameState.pending_saved_pos = Vector2(
		clampf(_safe_float(pd["x"]), -100000.0, 100000.0),
		clampf(_safe_float(pd["y"]), -100000.0, 100000.0)
	)
		GameState.use_saved_pos = bool(record.get("use_saved_pos", false))
	else:
		GameState.pending_saved_pos = Vector2.ZERO
		GameState.use_saved_pos = false
	GameState.pending_spawn_name = "DefaultSpawn"
	GameState.mine_floor = maxi(1, _safe_int(record.get("mine_floor", 1)))

	GameState.coins = maxi(0, _safe_int(record.get("coins", 50)))
	var inv: Dictionary = {}
	if typeof(record.get("inventory", null)) == TYPE_DICTIONARY:
		var raw_rec_inv: Dictionary = record["inventory"]
		for raw_key in raw_rec_inv.keys():
			inv[str(raw_key)] = maxi(0, _safe_int(raw_rec_inv[raw_key]))
	for item_key in GameState.DEFAULT_INVENTORY.keys():
		if not inv.has(item_key):
			inv[item_key] = GameState.DEFAULT_INVENTORY[item_key]
	GameState.inventory = inv

	GameState.inventory_order.clear()
	if typeof(record.get("inventory_order", null)) == TYPE_ARRAY:
		for raw_o in (record["inventory_order"] as Array):
			var oid := str(raw_o)
			if GameState.DEFAULT_INVENTORY.has(oid) and not (oid in GameState.inventory_order):
				GameState.inventory_order.append(oid)
	for order_key in GameState.DEFAULT_INVENTORY.keys():
		if not (str(order_key) in GameState.inventory_order):
			GameState.inventory_order.append(str(order_key))

	GameState.hotbar_ids.clear()
	if typeof(record.get("hotbar_ids", null)) == TYPE_ARRAY:
		for raw_h in (record["hotbar_ids"] as Array):
			GameState.hotbar_ids.append(str(raw_h))
	while GameState.hotbar_ids.size() < GameState.HOTBAR_SIZE:
		GameState.hotbar_ids.append("")
	if GameState.hotbar_ids.size() > GameState.HOTBAR_SIZE:
		GameState.hotbar_ids.resize(GameState.HOTBAR_SIZE)

	var restored_tools: Array[String] = []
	if typeof(record.get("owned_tools", null)) == TYPE_ARRAY:
		for raw_t in (record["owned_tools"] as Array):
			var tid := str(raw_t)
			if tid in GameState.TOOL_ORDER and not (tid in restored_tools):
				restored_tools.append(tid)
	GameState.owned_tools = restored_tools if not restored_tools.is_empty() else GameState.STARTER_TOOLS.duplicate()
	var saved_tool := str(record.get("active_tool", "seed"))
	GameState.active_tool = saved_tool if (saved_tool in GameState.owned_tools) else "seed"

	GameState.tool_levels = {"axe": 0, "pickaxe": 0, "water": 0, "rod": 0, "shovel": 0, "sword": 0}
	if typeof(record.get("tool_levels", null)) == TYPE_DICTIONARY:
		var raw_tl := record["tool_levels"] as Dictionary
		for tk in raw_tl.keys():
			var tid := str(tk)
			if GameState.tool_levels.has(tid):
				GameState.tool_levels[tid] = clampi(_safe_int(raw_tl[tk]), 0, GameState.TOOL_TIER_NAMES.size() - 1)

	GameState.max_energy = clampf(_safe_float(record.get("max_energy", GameState.MAX_ENERGY)), 50.0, 9999.0)
	GameState.energy = clampf(_safe_float(record.get("energy", GameState.max_energy)), 0.0, GameState.max_energy)
	GameState.max_health = clampf(_safe_float(record.get("max_health", GameState.MAX_HEALTH)), 20.0, 9999.0)
	GameState.health = clampf(_safe_float(record.get("health", GameState.max_health)), 0.0, GameState.max_health)

	GameState.skills = {"farming": 0, "mining": 0, "foraging": 0, "fishing": 0, "combat": 0}
	if typeof(record.get("skills", null)) == TYPE_DICTIONARY:
		var raw_s := record["skills"] as Dictionary
		for sk in raw_s.keys():
			var sid := str(sk)
			if GameState.skills.has(sid):
				GameState.skills[sid] = maxi(0, _safe_int(raw_s[sk]))

	GameState.npc_friendship = {}
	if typeof(record.get("npc_friendship", null)) == TYPE_DICTIONARY:
		var raw_nf := record["npc_friendship"] as Dictionary
		for nk in raw_nf.keys():
			GameState.npc_friendship[str(nk)] = maxi(0, _safe_int(raw_nf[nk]))
	GameState.affection = maxi(0, _safe_int(record.get("affection", 0)))

	GameState.npc_gifts_today = {}
	if typeof(record.get("npc_gifts_today", null)) == TYPE_DICTIONARY:
		var raw_ng := record["npc_gifts_today"] as Dictionary
		for gk in raw_ng.keys():
			GameState.npc_gifts_today[str(gk)] = bool(raw_ng[gk])

	GameState.animals_cared_today = {}
	if typeof(record.get("animals_cared_today", null)) == TYPE_DICTIONARY:
		var raw_ac := record["animals_cared_today"] as Dictionary
		for ak in raw_ac.keys():
			GameState.animals_cared_today[str(ak)] = bool(raw_ac[ak])

	GameState.active_quests.clear()
	if typeof(record.get("active_quests", null)) == TYPE_ARRAY:
		for rq in (record["active_quests"] as Array):
			if typeof(rq) == TYPE_DICTIONARY:
				GameState.active_quests.append((rq as Dictionary).duplicate(true))

	GameState.available_quests.clear()
	if typeof(record.get("available_quests", null)) == TYPE_ARRAY:
		for rq in (record["available_quests"] as Array):
			if typeof(rq) == TYPE_DICTIONARY:
				GameState.available_quests.append((rq as Dictionary).duplicate(true))

	var codex: Array[String] = []
	if typeof(record.get("unlocked_codex", null)) == TYPE_ARRAY:
		for ce in (record["unlocked_codex"] as Array):
			var k := str(ce)
			if not k.is_empty() and not (k in codex):
				codex.append(k)
	for inv_key in GameState.inventory.keys():
		var k := str(inv_key)
		if _safe_int(GameState.inventory[inv_key]) > 0 and not (k in codex):
			codex.append(k)
	GameState.unlocked_codex = codex

	GameState.shipping_bin = {}
	if typeof(record.get("shipping_bin", null)) == TYPE_DICTIONARY:
		var raw_sb := record["shipping_bin"] as Dictionary
		for sbk in raw_sb.keys():
			var sid := str(sbk)
			var cnt := _safe_int(raw_sb[sbk])
			if cnt > 0 and GameState.ITEM_SELL_PRICES.has(sid):
				GameState.shipping_bin[sid] = cnt
	GameState.total_shipped_gold = maxi(0, _safe_int(record.get("total_shipped_gold", 0)))
	GameState.times_passed_out = maxi(0, _safe_int(record.get("times_passed_out", 0)))

	GameState.heart_events_seen.clear()
	if typeof(record.get("heart_events_seen", null)) == TYPE_ARRAY:
		for he in (record["heart_events_seen"] as Array):
			GameState.heart_events_seen.append(str(he))

	# Merge personal flags while keeping global flags intact
	var preserved_global: Dictionary = {}
	for gk in GLOBAL_STORY_FLAG_KEYS:
		if GameState.story_flags.has(gk):
			preserved_global[gk] = GameState.story_flags[gk]
	GameState.story_flags = preserved_global
	var personal_flags: Variant = record.get("personal_story_flags", null)
	if typeof(personal_flags) != TYPE_DICTIONARY:
		# Records written before the world/personal flag split kept every flag under
		# "story_flags"; without this fallback a returning player loses that progress.
		personal_flags = record.get("story_flags", null)
	if typeof(personal_flags) == TYPE_DICTIONARY:
		var pf := personal_flags as Dictionary
		for pk in pf.keys():
			GameState.story_flags[str(pk)] = pf[pk]

	if emit_signals:
		GameState.energy_changed.emit(GameState.energy, GameState.max_energy)
		GameState.health_changed.emit(GameState.health, GameState.max_health)
		GameState.coins_changed.emit(GameState.coins)
		GameState.tool_changed.emit(GameState.active_tool)
		GameState.tools_changed.emit()
		GameState.outfit_changed.emit()
		GameState.codex_changed.emit()
		GameState.affection_changed.emit(GameState.affection)
		GameState.inventory_changed.emit("wildflower", GameState.get_item_count("wildflower"))
		GameState.state_changed.emit()


func save_mp_world(save_dir: String) -> bool:
	var path := save_dir.path_join("world.json")
	return _atomic_write_json(path, serialize_world_state())


func load_mp_world(save_dir: String) -> bool:
	var path := save_dir.path_join("world.json")
	if not FileAccess.file_exists(path):
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("SaveManager: corrupted world.json at %s" % path)
		_quarantine_corrupt(path)
		return false
	var world := parsed as Dictionary
	# A dict that parsed is not necessarily a world: a truncated write, a hand-made
	# file or a save from a newer build would apply every default and then be
	# overwritten by the next flush. Keep the bytes and let the caller seed a new world.
	var ver := _safe_int(world.get("version", 0))
	var schema_ok := world.has("current_year") and world.has("current_season") and world.has("current_day")
	if not schema_ok or ver < 1 or ver > SAVE_VERSION:
		push_warning("SaveManager: world.json at %s is incomplete or unsupported (version=%d)" % [path, ver])
		_quarantine_corrupt(path)
		return false
	apply_world_state(world, true)
	return true


# A corrupt file must never be silently replaced by a fresh world/character: the
# bytes are moved aside first so an operator can still recover the progress.
func _quarantine_corrupt(path: String) -> void:
	var abs_path := ProjectSettings.globalize_path(path)
	var backup := "%s.corrupt-%d" % [abs_path, int(Time.get_unix_time_from_system())]
	if DirAccess.rename_absolute(abs_path, backup) == OK:
		push_warning("SaveManager: corrupt save kept for recovery at %s" % backup)
	else:
		push_error("SaveManager: corrupt save could not be quarantined: %s" % abs_path)


func save_mp_player(save_dir: String, record: Dictionary) -> bool:
	var safe_uid := _sanitize_uid(str(record.get("player_uid", "")))
	if safe_uid.is_empty():
		return false
	var path := save_dir.path_join("players").path_join("%s.json" % safe_uid)
	return _atomic_write_json(path, record)


func load_mp_player(save_dir: String, player_uid: String) -> Dictionary:
	var safe_uid := _sanitize_uid(player_uid)
	if safe_uid.is_empty():
		return {}
	var path := save_dir.path_join("players").path_join("%s.json" % safe_uid)
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		_quarantine_corrupt(path)
		return {}
	var record := parsed as Dictionary
	if str(record.get("player_uid", "")).is_empty() or str(record.get("auth_token", "")).is_empty():
		# "{}" parses fine but carries no identity. Returning {} would make rpc_hello
		# mint a default record and save over the file; quarantine first so the bytes
		# survive, exactly like a JSON parse failure.
		push_warning("SaveManager: player record at %s has no identity fields" % path)
		_quarantine_corrupt(path)
		return {}
	return record


func list_mp_player_uids(save_dir: String) -> Array[String]:
	var out: Array[String] = []
	var dir := DirAccess.open(save_dir.path_join("players"))
	if dir == null:
		return out
	dir.list_dir_begin()
	var entry := dir.get_next()
	while not entry.is_empty():
		if not dir.current_is_dir() and entry.ends_with(".json"):
			var uid := _sanitize_uid(entry.get_basename())
			if not uid.is_empty() and not (uid in out):
				out.append(uid)
		entry = dir.get_next()
	dir.list_dir_end()
	out.sort()
	return out
