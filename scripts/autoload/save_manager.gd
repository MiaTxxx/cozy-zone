extends Node

const SAVE_PATH := "user://cozy_zone_save.json"
const SAVE_VERSION := 5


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

	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: failed to open for writing: %s" % path)
		return false

	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true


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
		"version", "player_name", "player_gender",
		"current_scene_id", "player_pos", "affection",
		"story_flags", "inventory", "picked_flower_ids"
	]
	for k in required_keys:
		if not data.has(k):
			return {"ok": false, "error": "Missing key: %s" % k}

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
		"affection": int(data["affection"]),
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
	GameState.pending_saved_pos = Vector2(float(pos_dict["x"]), float(pos_dict["y"]))
	GameState.use_saved_pos = true
	GameState.affection = maxi(0, int(data["affection"]))
	GameState.story_flags = (data["story_flags"] as Dictionary).duplicate(true)

	var inv: Dictionary = (data["inventory"] as Dictionary).duplicate(true)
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
		var stage := int(plots.get("stage", -1))
		if not GameState.FARM_CROPS.has(crop_id) or stage < 0 or stage > GameState.FARM_MAX_STAGE:
			GameState.farm_plots.erase(plot_key)
			continue
		plots["crop"] = crop_id
		plots["stage"] = stage
		plots["growth"] = maxf(0.0, float(plots.get("growth", 0.0)))
		plots["watered"] = bool(plots.get("watered", false))

	GameState.coins = maxi(0, int(data.get("coins", 20)))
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
		if int(GameState.inventory[inv_key]) > 0 and not (k in codex):
			codex.append(k)
	GameState.unlocked_codex = codex

	var cooldowns: Dictionary = {}
	if data.has("gather_cooldowns") and typeof(data["gather_cooldowns"]) == TYPE_DICTIONARY:
		var raw_cd := data["gather_cooldowns"] as Dictionary
		for cd_key in raw_cd.keys():
			var val := float(raw_cd[cd_key])
			if val > 0.0:
				cooldowns[str(cd_key)] = val
	GameState.gather_cooldowns = cooldowns

	var chests: Array[String] = []
	if data.has("opened_chests") and typeof(data["opened_chests"]) == TYPE_ARRAY:
		for c_entry in (data["opened_chests"] as Array):
			var c_id := str(c_entry)
			if not c_id.is_empty() and not (c_id in chests):
				chests.append(c_id)
	GameState.opened_chests = chests
	GameState.best_ski_time = maxf(0.0, float(data.get("best_ski_time", 0.0)))
	GameState.clock_minutes = clampi(int(data.get("clock_minutes", GameState.CLOCK_START_MINUTES)), GameState.CLOCK_START_MINUTES, GameState.CLOCK_END_MINUTES)
	GameState._clock_tick_accum = 0.0
	GameState.max_energy = maxf(50.0, float(data.get("max_energy", GameState.MAX_ENERGY)))
	GameState.energy = clampf(float(data.get("energy", GameState.max_energy)), 0.0, GameState.max_energy)
	GameState.times_passed_out = maxi(0, int(data.get("times_passed_out", 0)))
	GameState.total_shipped_gold = maxi(0, int(data.get("total_shipped_gold", 0)))
	GameState.auto_day_cycle = bool(data.get("auto_day_cycle", true))
	GameState.tool_levels = {"axe": 0, "pickaxe": 0, "water": 0, "rod": 0, "shovel": 0, "sword": 0}
	if data.has("tool_levels") and typeof(data["tool_levels"]) == TYPE_DICTIONARY:
		var raw_tools := data["tool_levels"] as Dictionary
		for tool_key in raw_tools.keys():
			var tid := str(tool_key)
			if GameState.tool_levels.has(tid):
				GameState.tool_levels[tid] = clampi(int(raw_tools[tool_key]), 0, GameState.TOOL_TIER_NAMES.size() - 1)
	GameState.skills = {"farming": 0, "mining": 0, "foraging": 0, "fishing": 0, "combat": 0}
	if data.has("skills") and typeof(data["skills"]) == TYPE_DICTIONARY:
		var raw_skills := data["skills"] as Dictionary
		for skill_key in raw_skills.keys():
			var sid := str(skill_key)
			if GameState.skills.has(sid):
				GameState.skills[sid] = maxi(0, int(raw_skills[skill_key]))
	GameState.npc_friendship = {}
	if data.has("npc_friendship") and typeof(data["npc_friendship"]) == TYPE_DICTIONARY:
		var raw_friends := data["npc_friendship"] as Dictionary
		for friend_key in raw_friends.keys():
			GameState.npc_friendship[str(friend_key)] = maxi(0, int(raw_friends[friend_key]))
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
	GameState.max_health = maxf(20.0, float(data.get("max_health", GameState.MAX_HEALTH)))
	GameState.health = clampf(float(data.get("health", GameState.max_health)), 0.0, GameState.max_health)
	GameState.mine_floor = maxi(1, int(data.get("mine_floor", 1)))
	GameState.mine_deepest = maxi(GameState.mine_floor, int(data.get("mine_deepest", GameState.mine_floor)))
	GameState.daily_luck = clampf(float(data.get("daily_luck", 0.0)), -0.1, 0.1)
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
	GameState.machine_counter = maxi(0, int(data.get("machine_counter", GameState.placed_machines.size())))
	GameState.shipping_bin = {}
	if data.has("shipping_bin") and typeof(data["shipping_bin"]) == TYPE_DICTIONARY:
		var raw_ship := data["shipping_bin"] as Dictionary
		for ship_key in raw_ship.keys():
			var ship_id := str(ship_key)
			var ship_cnt := int(raw_ship[ship_key])
			if ship_cnt > 0 and GameState.ITEM_SELL_PRICES.has(ship_id):
				GameState.shipping_bin[ship_id] = ship_cnt

	GameState.game_title = GameState.GAME_TITLE
	var saved_season := str(data.get("season", "spring"))
	GameState.auto_season_cycle = bool(data.get("auto_season_cycle", true))
	GameState.current_season = saved_season if (saved_season in GameState.SEASONS) else "spring"
	GameState._season_timer = 0.0
	GameState.current_year = maxi(1, int(data.get("year", 1)))
	GameState.current_day = clampi(int(data.get("day", 1)), 1, GameState.DAYS_PER_SEASON)
	GameState._day_timer = 0.0
	var saved_weather := str(data.get("weather", ""))
	GameState.auto_weather_cycle = bool(data.get("auto_weather_cycle", true))
	GameState.current_weather = saved_weather if (saved_weather in GameState.WEATHERS) else GameState.pick_random_weather(false)
	var saved_tomorrow := str(data.get("tomorrow_weather", ""))
	GameState.tomorrow_weather = saved_tomorrow if (saved_tomorrow in GameState.WEATHERS) else GameState.pick_random_weather(false)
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
