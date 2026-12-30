extends Node

const SAVE_PATH := "user://cozy_zone_save.json"
const SAVE_VERSION := 8
const MAX_SLOTS := 3

var active_slot: int = 1


func get_slot_path(slot: int) -> String:
	var s := clampi(slot, 1, MAX_SLOTS)
	if s == 1:
		return SAVE_PATH
	return "user://cozy_zone_save_slot%d.json" % s


func get_active_save_path() -> String:
	return get_slot_path(active_slot)


func set_active_slot(slot: int) -> void:
	active_slot = clampi(slot, 1, MAX_SLOTS)


func _resolve_path(path: String) -> String:
	return get_active_save_path() if path.is_empty() else path

const GLOBAL_STORY_FLAG_KEYS: Array[String] = [
	"community_center_restored",
]

func has_save(path: String = "") -> bool:
	var p := _resolve_path(path)
	if not FileAccess.file_exists(p):
		return false
	return bool(get_save_preview(p).get("ok", false))


func delete_save(path: String = "") -> bool:
	# Remove the save so a freshly installed build cannot silently resume old data.
	var p := _resolve_path(path)
	if not FileAccess.file_exists(p):
		return false
	var absolute := ProjectSettings.globalize_path(p)
	var err := DirAccess.remove_absolute(absolute)
	if err == OK:
		print("SaveManager: removed ", absolute)
	return err == OK


func save_game(player_pos: Vector2, path: String = "") -> bool:
	path = _resolve_path(path)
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
		"tilled_plots": GameState.tilled_plots.duplicate(true),
		"plot_fertilizers": GameState.plot_fertilizers.duplicate(true),
		"active_seed_id": GameState.active_seed_id,
		"water_can_charges": GameState.water_can_charges,
		"chest_inventories": GameState.chest_inventories.duplicate(true),
		"unlocked_recipes": GameState.unlocked_recipes.duplicate(),
		"tv_watched_day": GameState.tv_watched_day,
		"fish_records": GameState.fish_records.duplicate(true),
		"equipped_ring_1": GameState.equipped_ring_1,
		"equipped_ring_2": GameState.equipped_ring_2,
		"equipped_boots": GameState.equipped_boots,
		"chosen_professions": GameState.chosen_professions.duplicate(true),
		"active_buffs": GameState.active_buffs.duplicate(true),
		"bundle_donations": GameState.bundle_donations.duplicate(true),
		"companion_dating": GameState.companion_dating,
		"companion_married": GameState.companion_married,
		"farmhouse_level": GameState.farmhouse_level,
		"farm_buildings": GameState.farm_buildings.duplicate(true),
		"festival_scores": GameState.festival_scores.duplicate(true),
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
		"fullness": GameState.fullness,
		"max_energy": GameState.max_energy,
		"shipping_bin": GameState.shipping_bin.duplicate(true),
		"times_passed_out": GameState.times_passed_out,
		"total_shipped_gold": GameState.total_shipped_gold,
		"total_harvests": GameState.total_harvests,
		"total_fish_caught": GameState.total_fish_caught,
		"total_cooked_dishes": GameState.total_cooked_dishes,
		"total_crafted_items": GameState.total_crafted_items,
		"duty_shifts_completed": GameState.duty_shifts_completed,
		"communal_meals_attended": GameState.communal_meals_attended,
		"standing_orders_completed": GameState.standing_orders_completed,
		"story_event_days": GameState.story_event_days.duplicate(true),
		"last_communal_meal_week": GameState.last_communal_meal_week,
		"last_tea_corner_day": GameState.last_tea_corner_day,
		"last_seed_swap_day": GameState.last_seed_swap_day,
		"last_duty_shift_week": GameState.last_duty_shift_week,
		"current_standing_order": GameState.current_standing_order.duplicate(true),
		"valley_reputation": GameState.valley_reputation,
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
		"festival_reward_claims": GameState.festival_reward_claims.duplicate(true),
		"rewarded_events": GameState.rewarded_events.duplicate(true),
		"story_events": GameState.story_events.duplicate(true),
		"map_layout_version": preload("res://scripts/world/map_layout.gd").VERSION,
		"public_facilities": GameState.public_facilities.duplicate(true),
		"greenhouse_plots": GameState.greenhouse_plots.duplicate(),
		"greenhouse_bonus_slots": GameState.greenhouse_bonus_slots,
		"reserved_items": GameState.reserved_items.duplicate(true),
		"seen_dialogue_ids": GameState.seen_dialogue_ids.duplicate(true),
		"inventory_order": GameState.inventory_order.duplicate(),
		"hotbar_ids": GameState.hotbar_ids.duplicate(),
		"placed_machines": GameState.placed_machines.duplicate(true),
		"machine_counter": GameState.machine_counter,
		"heart_events_seen": GameState.heart_events_seen.duplicate(),
		"received_mails": GameState.received_mails.duplicate(),
		"read_mails": GameState.read_mails.duplicate(true),
		"claimed_mails": GameState.claimed_mails.duplicate(true),
		"discovered_npc_tastes": GameState.discovered_npc_tastes.duplicate(true),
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
	var write_err := file.get_error()
	file.close()
	if write_err != OK:
		push_error("SaveManager: write failed for %s (err=%d)" % [tmp_path, write_err])
		DirAccess.remove_absolute(tmp_path)
		return false
	var rename_err := DirAccess.rename_absolute(tmp_path, abs_path)
	if rename_err != OK:
		# Windows can refuse to replace an existing file. Move the old save aside
		# first and put it back if the swap still fails: deleting the previous save
		# before the new one is in place turns a failed write into lost progress.
		var backup_path := abs_path + ".bak"
		if FileAccess.file_exists(abs_path):
			DirAccess.remove_absolute(backup_path)
			if DirAccess.rename_absolute(abs_path, backup_path) == OK:
				rename_err = DirAccess.rename_absolute(tmp_path, abs_path)
				if rename_err != OK:
					DirAccess.rename_absolute(backup_path, abs_path)
				else:
					DirAccess.remove_absolute(backup_path)
	if rename_err != OK:
		push_error("SaveManager: atomic rename failed %s -> %s (err=%d)" % [tmp_path, abs_path, rename_err])
		# Never leave a half-written .tmp next to the real save: the next wipe,
		# backup or operator inspection would read it as a second save.
		DirAccess.remove_absolute(tmp_path)
		return false
	return true


func _safe_int(value: Variant) -> int:
	match typeof(value):
		TYPE_INT:
			return int(value)
		TYPE_FLOAT:
			var f := float(value)
			# int(inf)/int(1e30) make Variant log "Cannot represent ... as a
			# 64-bit signed integer"; clamp before converting instead.
			if not is_finite(f):
				return 0
			return int(clampf(f, -9000000000000000000.0, 9000000000000000000.0))
		TYPE_STRING:
			var s := str(value).strip_edges()
			if not s.is_valid_int():
				return 0
			# is_valid_int() accepts values that overflow int64; int(s) then logs
			# "Cannot represent ... as a 64-bit signed integer" and clamps.
			return int(clampf(s.to_float(), -9000000000000000000.0, 9000000000000000000.0))
		TYPE_BOOL:
			return 1 if bool(value) else 0
		_:
			return 0


func _safe_bool(value: Variant, default_value: bool = false) -> bool:
	# bool(v) is a variant *constructor*: bool(null), bool(Vector2) and friends make
	# GDScript raise "Nonexistent 'bool' constructor" mid-load, which aborts
	# load_game() and leaves GameState half-applied. A save file is untrusted data.
	match typeof(value):
		TYPE_BOOL:
			return bool(value)
		TYPE_INT:
			return int(value) != 0
		TYPE_FLOAT:
			return float(value) != 0.0
		TYPE_STRING:
			var s := str(value).strip_edges().to_lower()
			return s == "true" or s == "1"
		_:
			return default_value


# JSON has no integer type: Godot's parser hands back every number as a float, so
# a saved `3` re-reads as `3.0` and the next save writes `3.0`. Whole numbers are
# converted back to int so save -> load -> save is byte-identical and nested
# dictionaries (quests, machines, story flags) keep the ints the game writes.
func _normalize_json_ints(value: Variant, depth: int = 0) -> Variant:
	match typeof(value):
		TYPE_FLOAT:
			var f := float(value)
			if not is_finite(f):
				# JSON.parse turns 1e400 into +inf; kept as-is it poisons a stat
				# (an unbeatable ski record, a cooldown that never expires).
				return 0.0
			if f == floorf(f) and absf(f) <= 9007199254740992.0:
				return int(f)
			return f
		TYPE_DICTIONARY:
			if depth >= 32:
				# Deeper than any real save field. Keep the rest of the file usable
				# and drop the branch: str()/JSON.stringify on a 1000-deep array make
				# the engine log "Maximum array recursion reached" and write a
				# truncated payload on the next save.
				return null
			var src := value as Dictionary
			var dict_out: Dictionary = {}
			for raw_key in src.keys():
				dict_out[raw_key] = _normalize_json_ints(src[raw_key], depth + 1)
			return dict_out
		TYPE_ARRAY:
			if depth >= 32:
				return null
			var src_arr := value as Array
			var arr_out: Array = []
			arr_out.resize(src_arr.size())
			for i in range(src_arr.size()):
				arr_out[i] = _normalize_json_ints(src_arr[i], depth + 1)
			return arr_out
		_:
			return value


# A placed machine is the one save-time dictionary with real floats (x/y); JSON
# hands them back as floats only when they are not whole, so coerce every field
# to its canonical type or save -> load -> save rewrites 100.0 as 100.
func _normalize_machine_record(raw: Dictionary) -> Dictionary:
	return {
		"uid": _safe_text(raw.get("uid", "")),
		"machine_id": _safe_text(raw.get("machine_id", "")),
		"scene_id": _safe_text(raw.get("scene_id", "")),
		"x": _safe_float(raw.get("x", 0.0)),
		"y": _safe_float(raw.get("y", 0.0)),
		"working": _safe_bool(raw.get("working", false)),
		"days_left": maxi(0, _safe_int(raw.get("days_left", 0))),
		"output": _safe_text(raw.get("output", "")),
		"output_count": maxi(0, _safe_int(raw.get("output_count", 0))),
		"input": _safe_text(raw.get("input", "")),
	}


func _safe_float(value: Variant) -> float:
	match typeof(value):
		TYPE_INT:
			return float(value)
		TYPE_FLOAT:
			var f := float(value)
			# RPC/JSON can hand back inf or nan (JSON accepts 1e400). Left alone
			# they poison a stat: an unbeatable ski record, a machine at x=inf
			# that JSON.stringify later writes as 1e99999.
			return f if is_finite(f) else 0.0
		TYPE_STRING:
			var s := str(value).strip_edges()
			if not s.is_valid_float():
				return 0.0
			var sf := s.to_float()
			return sf if is_finite(sf) else 0.0
		TYPE_BOOL:
			return 1.0 if bool(value) else 0.0
		_:
			return 0.0


# Untrusted records carry Variant values: a dictionary or a deeply nested array in
# a text field makes str() log "Maximum array recursion reached" and returns a
# value that is never a real id anyway. Scalar conversion matches str(); containers
# fall back to the default.
func _safe_text(value: Variant, default_value: String = "") -> String:
	match typeof(value):
		TYPE_STRING:
			return str(value)
		TYPE_INT:
			return str(int(value))
		TYPE_FLOAT:
			var f := float(value)
			return str(f) if is_finite(f) else default_value
		TYPE_BOOL:
			return "true" if bool(value) else "false"
		_:
			return default_value


# _safe_float() turns inf/nan into 0.0 so one bad stat cannot poison a save, but
# a ladder/position needs to be *skipped* when its stored coordinate was corrupt,
# not silently moved to the world origin.
func _is_finite_coord(value: Variant) -> bool:
	match typeof(value):
		TYPE_INT:
			return true
		TYPE_FLOAT:
			return is_finite(float(value))
		TYPE_STRING:
			var s := str(value).strip_edges()
			return s.is_valid_float() and is_finite(s.to_float())
		TYPE_BOOL:
			return true
		_:
			return false


# JSON has no Vector2: store the dropped-ladder positions as {floor: {x, y}} so
# both the save file and the RPC world sync stay plain-dictionary shaped.
func _serialize_mine_ladders() -> Dictionary:
	var entries: Array[Array] = []
	for raw_key in GameState.mine_ladders.keys():
		var floor_num := _safe_int(raw_key)
		var pos_val: Variant = GameState.mine_ladders[raw_key]
		if floor_num < 1 or typeof(pos_val) != TYPE_VECTOR2:
			continue
		if not (pos_val as Vector2).is_finite():
			continue
		entries.append([floor_num, raw_key])
	# Emit floors in numeric order: _parse_mine_ladders sorts its string keys
	# lexicographically ("1", "10", "2"), so an unsorted write made every
	# save -> load -> save rewrite the ladder block in a different order.
	entries.sort_custom(_floor_entry_before)
	var out: Dictionary = {}
	for entry in entries:
		var pos := GameState.mine_ladders[entry[1]] as Vector2
		out[str(entry[0])] = {
			"x": clampf(pos.x, -100000.0, 100000.0),
			"y": clampf(pos.y, -100000.0, 100000.0),
		}
	return out


func _floor_entry_before(a: Array, b: Array) -> bool:
	return int(a[0]) < int(b[0])


func _parse_mine_ladders(raw: Variant) -> Dictionary:
	var out: Dictionary = {}
	if typeof(raw) != TYPE_DICTIONARY:
		return out
	var src := raw as Dictionary
	var keys: Array[String] = []
	var key_source: Dictionary = {}
	for raw_key in src.keys():
		var key_type := typeof(raw_key)
		if key_type != TYPE_STRING and key_type != TYPE_INT and key_type != TYPE_FLOAT:
			# A container key (possible over RPC) makes str() log "Maximum array
			# recursion reached"; no real floor key is a dictionary.
			continue
		var key := str(raw_key)
		if key_source.has(key):
			continue
		keys.append(key)
		key_source[key] = raw_key
	keys.sort()
	for key in keys:
		if out.size() >= GameState.MAX_TRACKED_MINE_FLOORS:
			break
		var floor_num := _safe_int(key)
		if floor_num < 1:
			continue
		# Look the value up with the original key: a dictionary built in GDScript
		# (world sync, tests) can key floors with ints, and src["3"] is null then.
		var pos_val: Variant = src[key_source[key]]
		var pos := Vector2.ZERO
		var ok := false
		if typeof(pos_val) == TYPE_VECTOR2:
			pos = pos_val
			ok = true
		elif typeof(pos_val) == TYPE_DICTIONARY:
			var pd := pos_val as Dictionary
			if pd.has("x") and pd.has("y"):
				if _is_finite_coord(pd["x"]) and _is_finite_coord(pd["y"]):
					pos = Vector2(_safe_float(pd["x"]), _safe_float(pd["y"]))
					ok = true
		if not ok or not pos.is_finite():
			continue
		out[floor_num] = Vector2(
			clampf(pos.x, -100000.0, 100000.0),
			clampf(pos.y, -100000.0, 100000.0)
		)
	return out


func _backup_legacy_save_before_v7(path: String) -> void:
	var abs_path := ProjectSettings.globalize_path(path)
	var bak_path := abs_path + ".pre_v7.bak"
	if not FileAccess.file_exists(abs_path) or FileAccess.file_exists(bak_path):
		return
	var src := FileAccess.open(abs_path, FileAccess.READ)
	if src == null:
		return
	var raw_bytes := src.get_buffer(src.get_length())
	src.close()
	var dst := FileAccess.open(bak_path, FileAccess.WRITE)
	if dst == null:
		return
	dst.store_buffer(raw_bytes)
	dst.flush()
	dst.close()


func _migrate_save_data(data: Dictionary) -> Dictionary:
	var ver := _safe_int(data.get("version", 1))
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
	if ver < 7:
		# Lossless greenhouse migration: protect already-planted outdoor yard plots
		# until harvested, and compensate legacy greenhouse rights with bonus slots.
		var raw_plots: Variant = data.get("farm_plots", {})
		if typeof(raw_plots) == TYPE_DICTIONARY:
			var pd := raw_plots as Dictionary
			for raw_pid in pd.keys():
				var pid := _safe_text(raw_pid)
				if pid.begins_with("free_cottage_yard_") and typeof(pd[raw_pid]) == TYPE_DICTIONARY:
					(pd[raw_pid] as Dictionary)["legacy_protected"] = true
		var fh_lv := _safe_int(data.get("farmhouse_level", 1))
		var raw_fb: Variant = data.get("farm_buildings", {})
		var has_gh_b := typeof(raw_fb) == TYPE_DICTIONARY and _safe_bool((raw_fb as Dictionary).get("greenhouse", false))
		var raw_bc: Variant = data.get("bundles_completed", [])
		var has_sc := typeof(raw_bc) == TYPE_ARRAY and ("spring_crops" in (raw_bc as Array))
		if fh_lv >= 3 or has_gh_b or has_sc:
			var old_bonus := _safe_int(data.get("greenhouse_bonus_slots", 0))
			data["greenhouse_bonus_slots"] = maxi(old_bonus, 12)
			if typeof(data.get("story_flags", null)) == TYPE_DICTIONARY:
				(data["story_flags"] as Dictionary)["greenhouse_migrated_v7"] = true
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

	var json := JSON.new()
	if json.parse(text) != OK:
		# JSON.new().parse() reports the error code; JSON.parse_string() also
		# pushes an engine ERROR, which the title screen printed on every refresh
		# while a corrupt save sat on disk.
		return {"ok": false, "error": "存档文件已损坏（无法解析）"}
	var parsed: Variant = json.data
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "error": "存档文件已损坏（无法解析）"}

	var data := _normalize_json_ints(parsed) as Dictionary
	var required_keys := [
		"player_name", "player_gender",
		"current_scene_id", "player_pos", "affection",
		"story_flags", "inventory", "picked_flower_ids"
	]
	for k in required_keys:
		if not data.has(k):
			return {"ok": false, "error": "存档缺少必需字段：%s" % k}

	# The first shipped build predates the version key; its files are version 1.
	var ver := 1
	if data.has("version"):
		if typeof(data["version"]) != TYPE_INT and typeof(data["version"]) != TYPE_FLOAT:
			return {"ok": false, "error": "存档版本无法识别"}
		# int(1e30) clamps to INT64_MIN, which then printed as the version in the
		# rejection message; _safe_int clamps to the int range first.
		ver = _safe_int(data["version"])
	if ver < 1 or ver > SAVE_VERSION:
		return {"ok": false, "error": "Unsupported save version: %d" % ver}
	var original_ver := ver
	data = _migrate_save_data(data)
	data["_original_version"] = original_ver

	if typeof(data["player_name"]) != TYPE_STRING:
		return {"ok": false, "error": "存档的文本字段格式不正确"}
	var gender := str(data["player_gender"])
	if gender != "boy" and gender != "girl":
		return {"ok": false, "error": "存档的角色性别字段不正确"}
	var scene_id := str(data["current_scene_id"])
	if not SceneManager.SCENES.has(scene_id):
		return {"ok": false, "error": "Unknown scene_id: %s" % scene_id}

	var pos_val: Variant = data["player_pos"]
	if typeof(pos_val) != TYPE_DICTIONARY:
		return {"ok": false, "error": "存档的坐标字段不正确"}
	var pos_dict := pos_val as Dictionary
	if not (pos_dict.has("x") and pos_dict.has("y")):
		return {"ok": false, "error": "Incomplete player_pos"}

	if typeof(data["story_flags"]) != TYPE_DICTIONARY or typeof(data["inventory"]) != TYPE_DICTIONARY:
		return {"ok": false, "error": "存档的字典字段格式不正确"}
	if typeof(data["picked_flower_ids"]) != TYPE_ARRAY:
		return {"ok": false, "error": "存档的采花记录格式不正确"}
	if data.has("farm_plots") and typeof(data["farm_plots"]) != TYPE_DICTIONARY:
		return {"ok": false, "error": "存档的农田数据格式不正确"}
	if data.has("coins") and typeof(data["coins"]) != TYPE_INT and typeof(data["coins"]) != TYPE_FLOAT:
		return {"ok": false, "error": "存档的金币字段不正确"}
	if data.has("active_tool") and typeof(data["active_tool"]) != TYPE_STRING:
		return {"ok": false, "error": "存档的当前工具字段不正确"}
	if data.has("player_outfit_style") and typeof(data["player_outfit_style"]) != TYPE_STRING:
		return {"ok": false, "error": "存档的服装字段不正确"}
	if data.has("player_hair_style") and typeof(data["player_hair_style"]) != TYPE_STRING:
		return {"ok": false, "error": "存档字段格式不正确：player_hair_style"}
	if data.has("unlocked_codex") and typeof(data["unlocked_codex"]) != TYPE_ARRAY:
		return {"ok": false, "error": "存档字段格式不正确：unlocked_codex"}
	if data.has("gather_cooldowns") and typeof(data["gather_cooldowns"]) != TYPE_DICTIONARY:
		return {"ok": false, "error": "存档字段格式不正确：gather_cooldowns"}
	if data.has("opened_chests") and typeof(data["opened_chests"]) != TYPE_ARRAY:
		return {"ok": false, "error": "存档字段格式不正确：opened_chests"}
	if data.has("best_ski_time") and typeof(data["best_ski_time"]) != TYPE_INT and typeof(data["best_ski_time"]) != TYPE_FLOAT:
		return {"ok": false, "error": "存档字段格式不正确：best_ski_time"}
	if data.has("year") and typeof(data["year"]) != TYPE_INT and typeof(data["year"]) != TYPE_FLOAT:
		return {"ok": false, "error": "存档字段格式不正确：year"}
	if data.has("day") and typeof(data["day"]) != TYPE_INT and typeof(data["day"]) != TYPE_FLOAT:
		return {"ok": false, "error": "存档字段格式不正确：day"}

	return {"ok": true, "data": data}


func get_save_preview(path: String = "") -> Dictionary:
	path = _resolve_path(path)
	var res := _parse_and_validate(path)
	if not bool(res.get("ok", false)):
		return res
	var data: Dictionary = res["data"]
	# The title badge must show what load_game() will actually restore: a save
	# whose calendar fields are out of range used to preview Day 99 / "not_a_season"
	# and then load as Day 28 / spring.
	var gender := _safe_text(data["player_gender"], "boy")
	var clean_name := _safe_text(data["player_name"]).strip_edges()
	if clean_name.is_empty():
		clean_name = GameState.DEFAULT_BOY_NAME if gender == "boy" else GameState.DEFAULT_GIRL_NAME
	var saved_season := _safe_text(data.get("season", "spring"))
	var saved_weather := _safe_text(data.get("weather", "sunny"))
	return {
		"ok": true,
		"game_title": GameState.GAME_TITLE,
		"player_name": clean_name,
		"player_gender": gender,
		"current_scene_id": _safe_text(data["current_scene_id"]),
		"affection": maxi(0, _safe_int(data["affection"])),
		"season": saved_season if (saved_season in GameState.SEASONS) else "spring",
		"year": maxi(1, _safe_int(data.get("year", 1))),
		"day": clampi(_safe_int(data.get("day", 1)), 1, GameState.DAYS_PER_SEASON),
		"weather": saved_weather if (saved_weather in GameState.WEATHERS) else "sunny",
	}


func load_game(path: String = "") -> Dictionary:
	path = _resolve_path(path)
	var res := _parse_and_validate(path)
	if not bool(res.get("ok", false)):
		return res

	var data: Dictionary = res["data"]
	var orig_ver := _safe_int(data.get("_original_version", SAVE_VERSION))
	if orig_ver < 7:
		_backup_legacy_save_before_v7(path)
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
			# A hand-edited/corrupt entry can be any JSON value; str() of a deep
			# array makes the engine log "Maximum array recursion reached".
			if typeof(raw_order) != TYPE_STRING:
				continue
			var order_id := str(raw_order)
			if GameState.DEFAULT_INVENTORY.has(order_id) and not (order_id in GameState.inventory_order):
				GameState.inventory_order.append(order_id)
	for order_key in GameState.DEFAULT_INVENTORY.keys():
		if not (str(order_key) in GameState.inventory_order):
			GameState.inventory_order.append(str(order_key))
	GameState.hotbar_ids.clear()
	if data.has("hotbar_ids") and typeof(data["hotbar_ids"]) == TYPE_ARRAY:
		for raw_hot in (data["hotbar_ids"] as Array):
			GameState.hotbar_ids.append(str(raw_hot) if typeof(raw_hot) == TYPE_STRING else "")
	while GameState.hotbar_ids.size() < GameState.HOTBAR_SIZE:
		GameState.hotbar_ids.append("")
	if GameState.hotbar_ids.size() > GameState.HOTBAR_SIZE:
		GameState.hotbar_ids.resize(GameState.HOTBAR_SIZE)
	for slot_index in range(GameState.hotbar_ids.size()):
		var hot_id := str(GameState.hotbar_ids[slot_index])
		# Keep slots bound to an item the player merely ran out of (the count is 0
		# but the inventory key exists) and drop ids that are not items at all.
		if not hot_id.is_empty() and not GameState.inventory.has(hot_id):
			GameState.hotbar_ids[slot_index] = ""

	var flowers: Array[String] = []
	for item in (data["picked_flower_ids"] as Array):
		if typeof(item) == TYPE_STRING:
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
		plots["watered"] = _safe_bool(plots.get("watered", false))
		var fert_id := _safe_text(plots.get("fertilizer", ""))
		if GameState.FERTILIZER_DEFS.has(fert_id):
			plots["fertilizer"] = fert_id
		else:
			plots.erase("fertilizer")
		if plots.has("legacy_protected"):
			plots["legacy_protected"] = _safe_bool(plots.get("legacy_protected", false))
		if plots.has("grace_days_left"):
			plots["grace_days_left"] = _safe_int(plots.get("grace_days_left", -1))

	GameState.tilled_plots = {}
	if data.has("tilled_plots") and typeof(data["tilled_plots"]) == TYPE_DICTIONARY:
		var raw_tp := data["tilled_plots"] as Dictionary
		for raw_k in raw_tp.keys():
			var pid := _safe_text(raw_k)
			var entry: Variant = raw_tp[raw_k]
			if pid.is_empty() or typeof(entry) != TYPE_DICTIONARY:
				continue
			var ed := entry as Dictionary
			var sc := _safe_text(ed.get("scene_id", ""))
			if sc in ["cottage_yard", "windmill_market"]:
				GameState.tilled_plots[pid] = {
					"scene_id": sc,
					"x": _safe_float(ed.get("x", 0.0)),
					"y": _safe_float(ed.get("y", 0.0)),
				}

	GameState.plot_fertilizers = {}
	if data.has("plot_fertilizers") and typeof(data["plot_fertilizers"]) == TYPE_DICTIONARY:
		var raw_pf := data["plot_fertilizers"] as Dictionary
		for raw_k in raw_pf.keys():
			var pid := _safe_text(raw_k)
			var fid := _safe_text(raw_pf[raw_k])
			if not pid.is_empty() and GameState.FERTILIZER_DEFS.has(fid):
				GameState.plot_fertilizers[pid] = fid

	var saved_seed := _safe_text(data.get("active_seed_id", ""))
	GameState.active_seed_id = saved_seed if (saved_seed.ends_with("_seed") and GameState.FARM_CROPS.has(saved_seed.trim_suffix("_seed"))) else ""
	GameState.active_fertilizer_id = ""

	GameState.chest_inventories = {}
	if data.has("chest_inventories") and typeof(data["chest_inventories"]) == TYPE_DICTIONARY:
		var raw_ci := data["chest_inventories"] as Dictionary
		for raw_uid in raw_ci.keys():
			var uid_str := _safe_text(raw_uid)
			var contents: Variant = raw_ci[raw_uid]
			if uid_str.is_empty() or typeof(contents) != TYPE_DICTIONARY:
				continue
			var cleaned: Dictionary = {}
			for raw_item in (contents as Dictionary).keys():
				var iid := _safe_text(raw_item)
				var cnt := maxi(0, _safe_int((contents as Dictionary)[raw_item]))
				if not iid.is_empty() and cnt > 0:
					cleaned[iid] = cnt
			if not cleaned.is_empty():
				GameState.chest_inventories[uid_str] = cleaned

	GameState.unlocked_recipes = GameState.STARTER_COOK_RECIPES.duplicate()
	if data.has("unlocked_recipes") and typeof(data["unlocked_recipes"]) == TYPE_ARRAY:
		for raw_r in (data["unlocked_recipes"] as Array):
			if typeof(raw_r) != TYPE_STRING:
				continue
			var rid := str(raw_r)
			if not rid.is_empty() and not (rid in GameState.unlocked_recipes):
				GameState.unlocked_recipes.append(rid)

	GameState.tv_watched_day = _safe_text(data.get("tv_watched_day", ""))

	GameState.fish_records = {}
	if data.has("fish_records") and typeof(data["fish_records"]) == TYPE_DICTIONARY:
		var raw_fr := data["fish_records"] as Dictionary
		for rk in raw_fr.keys():
			if typeof(raw_fr[rk]) == TYPE_DICTIONARY:
				var fd := raw_fr[rk] as Dictionary
				GameState.fish_records[_safe_text(rk)] = {
					"count": maxi(0, _safe_int(fd.get("count", 0))),
					"max_cm": maxi(0, _safe_int(fd.get("max_cm", 0))),
				}

	var eq_r1 := _safe_text(data.get("equipped_ring_1", ""))
	var eq_r2 := _safe_text(data.get("equipped_ring_2", ""))
	var eq_b := _safe_text(data.get("equipped_boots", ""))
	GameState.equipped_ring_1 = eq_r1 if GameState.EQUIPMENT_DEFS.has(eq_r1) else ""
	GameState.equipped_ring_2 = eq_r2 if GameState.EQUIPMENT_DEFS.has(eq_r2) else ""
	GameState.equipped_boots = eq_b if GameState.EQUIPMENT_DEFS.has(eq_b) else ""

	GameState.chosen_professions = {}
	if data.has("chosen_professions") and typeof(data["chosen_professions"]) == TYPE_DICTIONARY:
		var raw_cp := data["chosen_professions"] as Dictionary
		for pk in raw_cp.keys():
			GameState.chosen_professions[_safe_text(pk)] = _safe_text(raw_cp[pk])

	GameState.active_buffs = {}
	if data.has("active_buffs") and typeof(data["active_buffs"]) == TYPE_DICTIONARY:
		var raw_ab := data["active_buffs"] as Dictionary
		for bk in raw_ab.keys():
			if typeof(raw_ab[bk]) == TYPE_DICTIONARY:
				var bd := raw_ab[bk] as Dictionary
				var rem := _safe_float(bd.get("remaining", 0.0))
				if rem > 0.0:
					GameState.active_buffs[_safe_text(bk)] = {
						"value": _safe_float(bd.get("value", 0.0)),
						"remaining": rem,
						"label": _safe_text(bd.get("label", "")),
					}
	GameState.bundle_donations = {}
	if data.has("bundle_donations") and typeof(data["bundle_donations"]) == TYPE_DICTIONARY:
		var raw_bd := data["bundle_donations"] as Dictionary
		for b_id in raw_bd.keys():
			if typeof(raw_bd[b_id]) == TYPE_DICTIONARY:
				var inner := {}
				for i_id in (raw_bd[b_id] as Dictionary).keys():
					inner[_safe_text(i_id)] = maxi(0, _safe_int((raw_bd[b_id] as Dictionary)[i_id]))
				GameState.bundle_donations[_safe_text(b_id)] = inner
	GameState.companion_dating = _safe_bool(data.get("companion_dating", false))
	GameState.companion_married = _safe_bool(data.get("companion_married", false))
	GameState.farmhouse_level = clampi(_safe_int(data.get("farmhouse_level", 1)), 1, 3)
	GameState.farm_buildings = {}
	if data.has("farm_buildings") and typeof(data["farm_buildings"]) == TYPE_DICTIONARY:
		var raw_fb := data["farm_buildings"] as Dictionary
		for fk in raw_fb.keys():
			GameState.farm_buildings[_safe_text(fk)] = _safe_bool(raw_fb[fk])
	GameState.festival_scores = {}
	if data.has("festival_scores") and typeof(data["festival_scores"]) == TYPE_DICTIONARY:
		var raw_fs := data["festival_scores"] as Dictionary
		for sk in raw_fs.keys():
			GameState.festival_scores[_safe_text(sk)] = maxi(0, _safe_int(raw_fs[sk]))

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
			if typeof(entry) != TYPE_STRING:
				continue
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
			if typeof(c_entry) != TYPE_STRING:
				continue
			var c_id := str(c_entry)
			if not c_id.is_empty() and not (c_id in chests):
				chests.append(c_id)
	GameState.opened_chests = chests
	GameState.best_ski_time = maxf(0.0, _safe_float(data.get("best_ski_time", 0.0)))
	GameState.clock_minutes = clampi(_safe_int(data.get("clock_minutes", GameState.CLOCK_START_MINUTES)), GameState.CLOCK_START_MINUTES, GameState.CLOCK_END_MINUTES)
	GameState._clock_tick_accum = 0.0
	GameState.max_energy = clampf(_safe_float(data.get("max_energy", GameState.MAX_ENERGY)), 50.0, 9999.0)
	GameState.energy = clampf(_safe_float(data.get("energy", GameState.max_energy)), 0.0, GameState.max_energy)
	GameState.fullness = _safe_float(data.get("fullness",100.0))
	GameState.times_passed_out = maxi(0, _safe_int(data.get("times_passed_out", 0)))
	GameState.total_shipped_gold = maxi(0, _safe_int(data.get("total_shipped_gold", 0)))
	GameState.total_harvests = maxi(0, _safe_int(data.get("total_harvests", 0)))
	GameState.total_fish_caught = maxi(0, _safe_int(data.get("total_fish_caught", 0)))
	GameState.total_cooked_dishes = maxi(0, _safe_int(data.get("total_cooked_dishes", 0)))
	GameState.total_crafted_items = maxi(0, _safe_int(data.get("total_crafted_items", 0)))
	GameState.duty_shifts_completed = maxi(0, _safe_int(data.get("duty_shifts_completed", 0)))
	GameState.communal_meals_attended = maxi(0, _safe_int(data.get("communal_meals_attended", 0)))
	GameState.standing_orders_completed = maxi(0, _safe_int(data.get("standing_orders_completed", 0)))
	GameState.story_event_days = (data["story_event_days"] as Dictionary).duplicate(true) if typeof(data.get("story_event_days", null)) == TYPE_DICTIONARY else {}
	GameState.last_communal_meal_week = _safe_int(data.get("last_communal_meal_week", -1))
	GameState.last_tea_corner_day = _safe_int(data.get("last_tea_corner_day", -1))
	GameState.last_seed_swap_day = _safe_int(data.get("last_seed_swap_day", -1))
	GameState.last_duty_shift_week = _safe_int(data.get("last_duty_shift_week", -1))
	GameState.current_standing_order = (data["current_standing_order"] as Dictionary).duplicate(true) if typeof(data.get("current_standing_order", null)) == TYPE_DICTIONARY else {}
	GameState.valley_reputation = maxi(0, _safe_int(data.get("valley_reputation", 0)))
	GameState.auto_day_cycle = _safe_bool(data.get("auto_day_cycle", true), true)
	GameState.tool_levels = {"axe": 0, "pickaxe": 0, "water": 0, "rod": 0, "shovel": 0, "sword": 0}
	if data.has("tool_levels") and typeof(data["tool_levels"]) == TYPE_DICTIONARY:
		var raw_tools := data["tool_levels"] as Dictionary
		for tool_key in raw_tools.keys():
			var tid := str(tool_key)
			if GameState.tool_levels.has(tid):
				GameState.tool_levels[tid] = clampi(_safe_int(raw_tools[tool_key]), 0, GameState.TOOL_TIER_NAMES.size() - 1)
	var max_water := GameState.get_water_can_max()
	GameState.water_can_charges = clampi(_safe_int(data.get("water_can_charges", max_water)), 0, max_water)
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
			GameState.npc_gifts_today[str(gift_key)] = _safe_bool(raw_gifts[gift_key])
	GameState.animals_cared_today = {}
	if data.has("animals_cared_today") and typeof(data["animals_cared_today"]) == TYPE_DICTIONARY:
		var raw_cared := data["animals_cared_today"] as Dictionary
		for care_key in raw_cared.keys():
			GameState.animals_cared_today[str(care_key)] = _safe_bool(raw_cared[care_key])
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
			GameState.festival_claims[str(fest_key)] = _safe_bool(raw_fest[fest_key])
	GameState.festival_reward_claims = {}
	if data.has("festival_reward_claims") and typeof(data["festival_reward_claims"]) == TYPE_DICTIONARY:
		GameState.festival_reward_claims = (data["festival_reward_claims"] as Dictionary).duplicate(true)
	GameState.rewarded_events = {}
	if data.has("rewarded_events") and typeof(data["rewarded_events"]) == TYPE_DICTIONARY:
		for rk in (data["rewarded_events"] as Dictionary).keys():
			GameState.rewarded_events[str(rk)] = _safe_bool((data["rewarded_events"] as Dictionary)[rk])
	GameState.story_events = {}
	if data.has("story_events") and typeof(data["story_events"]) == TYPE_DICTIONARY:
		GameState.story_events = (data["story_events"] as Dictionary).duplicate(true)
	GameState.public_facilities = {}
	if data.has("public_facilities") and typeof(data["public_facilities"]) == TYPE_DICTIONARY:
		GameState.public_facilities = (data["public_facilities"] as Dictionary).duplicate(true)
	GameState.greenhouse_plots.clear()
	if data.has("greenhouse_plots") and typeof(data["greenhouse_plots"]) == TYPE_ARRAY:
		for raw_gp in (data["greenhouse_plots"] as Array):
			if typeof(raw_gp) == TYPE_STRING:
				var gpid := str(raw_gp)
				if not gpid.is_empty() and not (gpid in GameState.greenhouse_plots):
					GameState.greenhouse_plots.append(gpid)
	GameState.greenhouse_bonus_slots = maxi(0, _safe_int(data.get("greenhouse_bonus_slots", 0)))
	GameState.reserved_items = {}
	if data.has("reserved_items") and typeof(data["reserved_items"]) == TYPE_DICTIONARY:
		for r_id in (data["reserved_items"] as Dictionary).keys():
			if _safe_bool((data["reserved_items"] as Dictionary)[r_id]):
				GameState.reserved_items[str(r_id)] = true
	GameState.seen_dialogue_ids = {}
	if data.has("seen_dialogue_ids") and typeof(data["seen_dialogue_ids"]) == TYPE_DICTIONARY:
		for sd_id in (data["seen_dialogue_ids"] as Dictionary).keys():
			if _safe_bool((data["seen_dialogue_ids"] as Dictionary)[sd_id]):
				GameState.seen_dialogue_ids[str(sd_id)] = true
	GameState.bundles_completed.clear()
	if data.has("bundles_completed") and typeof(data["bundles_completed"]) == TYPE_ARRAY:
		for raw_bundle in (data["bundles_completed"] as Array):
			if typeof(raw_bundle) != TYPE_STRING:
				continue
			var bid := str(raw_bundle)
			if not GameState.get_bundle_def(bid).is_empty() and not (bid in GameState.bundles_completed):
				GameState.bundles_completed.append(bid)
	GameState.heart_events_seen.clear()
	if data.has("heart_events_seen") and typeof(data["heart_events_seen"]) == TYPE_ARRAY:
		for raw_event in (data["heart_events_seen"] as Array):
			if typeof(raw_event) == TYPE_STRING:
				GameState.heart_events_seen.append(str(raw_event))
	GameState.received_mails.clear()
	if data.has("received_mails") and typeof(data["received_mails"]) == TYPE_ARRAY:
		for rm in (data["received_mails"] as Array):
			if typeof(rm) == TYPE_STRING and not (str(rm) in GameState.received_mails):
				GameState.received_mails.append(str(rm))
	GameState.read_mails = {}
	if data.has("read_mails") and typeof(data["read_mails"]) == TYPE_DICTIONARY:
		for mk in (data["read_mails"] as Dictionary).keys():
			GameState.read_mails[str(mk)] = bool(data["read_mails"][mk])
	GameState.claimed_mails = {}
	if data.has("claimed_mails") and typeof(data["claimed_mails"]) == TYPE_DICTIONARY:
		for ck in (data["claimed_mails"] as Dictionary).keys():
			GameState.claimed_mails[str(ck)] = bool(data["claimed_mails"][ck])
	GameState.discovered_npc_tastes = {}
	if data.has("discovered_npc_tastes") and typeof(data["discovered_npc_tastes"]) == TYPE_DICTIONARY:
		for nk in (data["discovered_npc_tastes"] as Dictionary).keys():
			var raw_list: Variant = data["discovered_npc_tastes"][nk]
			if typeof(raw_list) == TYPE_ARRAY:
				var cleaned: Array[String] = []
				for ri in (raw_list as Array):
					cleaned.append(str(ri))
				GameState.discovered_npc_tastes[str(nk)] = cleaned
	GameState.placed_machines.clear()
	if data.has("placed_machines") and typeof(data["placed_machines"]) == TYPE_ARRAY:
		for raw_machine in (data["placed_machines"] as Array):
			if typeof(raw_machine) != TYPE_DICTIONARY:
				continue
			var machine := _normalize_machine_record(raw_machine as Dictionary)
			if str(machine["uid"]).is_empty() or not GameState.is_machine_item(str(machine["machine_id"])):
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
	GameState.auto_season_cycle = _safe_bool(data.get("auto_season_cycle", true), true)
	GameState.current_season = saved_season if (saved_season in GameState.SEASONS) else "spring"
	GameState._season_timer = 0.0
	GameState.current_year = maxi(1, _safe_int(data.get("year", 1)))
	GameState.current_day = clampi(_safe_int(data.get("day", 1)), 1, GameState.DAYS_PER_SEASON)
	GameState._day_timer = 0.0
	var saved_weather := str(data.get("weather", ""))
	GameState.auto_weather_cycle = _safe_bool(data.get("auto_weather_cycle", true), true)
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
		"tilled_plots": GameState.tilled_plots.duplicate(true),
		"plot_fertilizers": GameState.plot_fertilizers.duplicate(true),
		"placed_machines": GameState.placed_machines.duplicate(true),
		"machine_counter": GameState.machine_counter,
		"gather_cooldowns": GameState.gather_cooldowns.duplicate(true),
		"mine_ladders": _serialize_mine_ladders(),
		"picked_flower_ids": GameState.picked_flower_ids.duplicate(),
		"opened_chests": GameState.opened_chests.duplicate(),
		"bundles_completed": GameState.bundles_completed.duplicate(),
		"festival_claims": GameState.festival_claims.duplicate(true),
		"festival_reward_claims": GameState.festival_reward_claims.duplicate(true),
		"rewarded_events": GameState.rewarded_events.duplicate(true),
		"story_events": GameState.story_events.duplicate(true),
		"map_layout_version": preload("res://scripts/world/map_layout.gd").VERSION,
		"public_facilities": GameState.public_facilities.duplicate(true),
		"greenhouse_plots": GameState.greenhouse_plots.duplicate(),
		"greenhouse_bonus_slots": GameState.greenhouse_bonus_slots,
		"reserved_items": GameState.reserved_items.duplicate(true),
		"seen_dialogue_ids": GameState.seen_dialogue_ids.duplicate(true),
		"best_ski_time": GameState.best_ski_time,
		"mine_deepest": GameState.mine_deepest,
		"global_story_flags": global_flags,
		"server_empty_since_unix": GameState.server_empty_since_unix,
		"server_offline_days_settled": GameState.server_offline_days_settled,
		"server_festival_paused": GameState.server_festival_paused,
	}


func apply_world_state(data: Dictionary, emit_signals: bool = true) -> void:
	# Callers normally pass a full serialize_world_state(). A partial payload (an
	# older build, a hand-edited world.json, a truncated RPC) used to reset every
	# key it did not carry: chests reappeared, crops/machines/flowers and the
	# revealed ladders vanished, and the next save persisted the wipe. Only the
	# fields a snapshot actually carries are replaced now.
	if data.has("current_year"):
		GameState.current_year = maxi(1, _safe_int(data["current_year"]))
	if data.has("current_season"):
		var saved_season := _safe_text(data["current_season"], "spring")
		GameState.current_season = saved_season if (saved_season in GameState.SEASONS) else "spring"
	if data.has("current_day"):
		GameState.current_day = clampi(_safe_int(data["current_day"]), 1, GameState.DAYS_PER_SEASON)
	GameState._season_timer = 0.0
	GameState._day_timer = 0.0
	if data.has("current_weather"):
		var saved_weather := _safe_text(data["current_weather"], "sunny")
		GameState.current_weather = saved_weather if (saved_weather in GameState.WEATHERS) else "sunny"
	if data.has("tomorrow_weather"):
		var saved_tomorrow := _safe_text(data["tomorrow_weather"], "")
		GameState.tomorrow_weather = saved_tomorrow if (saved_tomorrow in GameState.WEATHERS) else GameState.current_weather
	if data.has("auto_season_cycle"):
		GameState.auto_season_cycle = _safe_bool(data["auto_season_cycle"], true)
	if data.has("auto_weather_cycle"):
		GameState.auto_weather_cycle = _safe_bool(data["auto_weather_cycle"], true)
	if data.has("auto_day_cycle"):
		GameState.auto_day_cycle = _safe_bool(data["auto_day_cycle"], true)
	if data.has("clock_minutes"):
		GameState.clock_minutes = clampi(
			_safe_int(data["clock_minutes"]),
			GameState.CLOCK_START_MINUTES,
			GameState.CLOCK_END_MINUTES
		)
	GameState._clock_tick_accum = 0.0
	if data.has("daily_luck"):
		GameState.daily_luck = clampf(_safe_float(data["daily_luck"]), -0.1, 0.1)

	var plots_variant: Variant = data.get("farm_plots", null)
	if typeof(plots_variant) == TYPE_DICTIONARY:
		GameState.farm_plots = (plots_variant as Dictionary).duplicate(true)
		for plot_key in GameState.farm_plots.keys():
			var entry: Variant = GameState.farm_plots[plot_key]
			if typeof(entry) != TYPE_DICTIONARY:
				GameState.farm_plots.erase(plot_key)
				continue
			var p := entry as Dictionary
			var crop_id := _safe_text(p.get("crop", ""))
			var stage := _safe_int(p.get("stage", -1))
			if not GameState.FARM_CROPS.has(crop_id) or stage < 0 or stage > GameState.FARM_MAX_STAGE:
				GameState.farm_plots.erase(plot_key)
				continue
			p["crop"] = crop_id
			p["stage"] = stage
			p["growth"] = maxf(0.0, _safe_float(p.get("growth", 0.0)))
			p["watered"] = _safe_bool(p.get("watered", false))
			var pf_w := _safe_text(p.get("fertilizer", ""))
			if GameState.FERTILIZER_DEFS.has(pf_w):
				p["fertilizer"] = pf_w
			else:
				p.erase("fertilizer")

	var tp_variant: Variant = data.get("tilled_plots", null)
	if typeof(tp_variant) == TYPE_DICTIONARY:
		GameState.tilled_plots = {}
		var raw_tp := tp_variant as Dictionary
		for raw_k in raw_tp.keys():
			var pid := _safe_text(raw_k)
			var entry: Variant = raw_tp[raw_k]
			if pid.is_empty() or typeof(entry) != TYPE_DICTIONARY:
				continue
			var ed := entry as Dictionary
			var sc := _safe_text(ed.get("scene_id", ""))
			if sc in ["cottage_yard", "windmill_market"]:
				GameState.tilled_plots[pid] = {
					"scene_id": sc,
					"x": _safe_float(ed.get("x", 0.0)),
					"y": _safe_float(ed.get("y", 0.0)),
				}

	var pf_variant: Variant = data.get("plot_fertilizers", null)
	if typeof(pf_variant) == TYPE_DICTIONARY:
		GameState.plot_fertilizers = {}
		var raw_pf := pf_variant as Dictionary
		for raw_k in raw_pf.keys():
			var pid := _safe_text(raw_k)
			var fid := _safe_text(raw_pf[raw_k])
			if not pid.is_empty() and GameState.FERTILIZER_DEFS.has(fid):
				GameState.plot_fertilizers[pid] = fid

	var machines_variant: Variant = data.get("placed_machines", null)
	if typeof(machines_variant) == TYPE_ARRAY:
		GameState.placed_machines.clear()
		for raw_m in (machines_variant as Array):
			if typeof(raw_m) != TYPE_DICTIONARY:
				continue
			var m := _normalize_machine_record(raw_m as Dictionary)
			if str(m["uid"]).is_empty() or not GameState.is_machine_item(str(m["machine_id"])):
				continue
			GameState.placed_machines.append(m)
		if not data.has("machine_counter"):
			# Without the saved counter the next placement would mint a uid that
			# already exists in the list the snapshot just replaced.
			GameState.machine_counter = maxi(GameState.machine_counter, GameState.placed_machines.size())
	if data.has("machine_counter"):
		GameState.machine_counter = maxi(0, _safe_int(data["machine_counter"]))

	var cooldowns_variant: Variant = data.get("gather_cooldowns", null)
	if typeof(cooldowns_variant) == TYPE_DICTIONARY:
		var cooldowns: Dictionary = {}
		var raw_cd := cooldowns_variant as Dictionary
		for cd_k in raw_cd.keys():
			var cd_key := _safe_text(cd_k)
			if cd_key.is_empty():
				continue
			var val := _safe_float(raw_cd[cd_k])
			if val > 0.0:
				cooldowns[cd_key] = val
		GameState.gather_cooldowns = cooldowns
	if typeof(data.get("mine_ladders", null)) == TYPE_DICTIONARY:
		GameState.mine_ladders = _parse_mine_ladders(data["mine_ladders"])

	var flowers_variant: Variant = data.get("picked_flower_ids", null)
	if typeof(flowers_variant) == TYPE_ARRAY:
		var flowers: Array[String] = []
		for item in (flowers_variant as Array):
			if typeof(item) != TYPE_STRING:
				continue
			var fid := str(item)
			if not fid.is_empty() and not (fid in flowers):
				flowers.append(fid)
		GameState.picked_flower_ids = flowers

	var chests_variant: Variant = data.get("opened_chests", null)
	if typeof(chests_variant) == TYPE_ARRAY:
		var chests: Array[String] = []
		for c_entry in (chests_variant as Array):
			if typeof(c_entry) != TYPE_STRING:
				continue
			var cid := str(c_entry)
			if not cid.is_empty() and not (cid in chests):
				chests.append(cid)
		GameState.opened_chests = chests

	var bundles_variant: Variant = data.get("bundles_completed", null)
	if typeof(bundles_variant) == TYPE_ARRAY:
		GameState.bundles_completed.clear()
		for raw_b in (bundles_variant as Array):
			if typeof(raw_b) != TYPE_STRING:
				continue
			var bid := str(raw_b)
			if not GameState.get_bundle_def(bid).is_empty() and not (bid in GameState.bundles_completed):
				GameState.bundles_completed.append(bid)

	var festival_variant: Variant = data.get("festival_claims", null)
	if typeof(festival_variant) == TYPE_DICTIONARY:
		GameState.festival_claims = {}
		var raw_f := festival_variant as Dictionary
		for fk in raw_f.keys():
			var fest_key := _safe_text(fk)
			if not fest_key.is_empty():
				GameState.festival_claims[fest_key] = _safe_bool(raw_f[fk])

	if data.has("best_ski_time"):
		GameState.best_ski_time = maxf(0.0, _safe_float(data["best_ski_time"]))
	if data.has("mine_deepest"):
		GameState.mine_deepest = maxi(1, _safe_int(data["mine_deepest"]))
	if data.has("server_empty_since_unix"):
		GameState.server_empty_since_unix = maxi(0, _safe_int(data["server_empty_since_unix"]))
	if data.has("server_offline_days_settled"):
		GameState.server_offline_days_settled = maxi(0, _safe_int(data["server_offline_days_settled"]))
	if data.has("server_festival_paused"):
		GameState.server_festival_paused = _safe_bool(data["server_festival_paused"], false)

	if data.has("public_facilities") and typeof(data["public_facilities"]) == TYPE_DICTIONARY:
		GameState._applying_remote_story_sync = true
		GameState.public_facilities = (data["public_facilities"] as Dictionary).duplicate(true)
		GameState._applying_remote_story_sync = false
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
	var gender := "girl" if _safe_text(profile.get("player_gender", "boy")) == "girl" else "boy"
	var clean_name := _safe_text(profile.get("player_name", "")).strip_edges()
	if clean_name.is_empty():
		clean_name = GameState.DEFAULT_BOY_NAME if gender == "boy" else GameState.DEFAULT_GIRL_NAME
	var style := "sunnyside" if _safe_text(profile.get("player_outfit_style", "classic")) == "sunnyside" else "classic"
	var hair_raw := _safe_text(profile.get("player_hair_style", "curlyhair"))
	var hair := hair_raw if (hair_raw in GameState.SUNNYSIDE_HAIRS) else "curlyhair"
	var inv := GameState.DEFAULT_INVENTORY.duplicate(true)
	inv["carrot_seed"] = 15
	inv["wood"] = 5
	inv["honey_pastry"] = 3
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
		"fullness": 100.0,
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
		"friend_code": "",
		"claim_box": [],
		"personal_gather_cooldowns": {},
		"personal_picked_flowers": [],
		"personal_opened_chests": [],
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
		"fullness": GameState.fullness,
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
		"received_mails": GameState.received_mails.duplicate(),
		"read_mails": GameState.read_mails.duplicate(true),
		"claimed_mails": GameState.claimed_mails.duplicate(true),
		"discovered_npc_tastes": GameState.discovered_npc_tastes.duplicate(true),
		"personal_story_flags": personal_flags,
	}


func apply_player_record_to_local(record: Dictionary, emit_signals: bool = true) -> void:
	GameState.player_gender = "girl" if _safe_text(record.get("player_gender", "boy")) == "girl" else "boy"
	if record.has("player_uid"):
		GameState.local_player_uid = _safe_text(record.get("player_uid", ""))
	if record.has("friend_code"):
		GameState.local_friend_code = _safe_text(record.get("friend_code", ""))
	if typeof(record.get("claim_box", null)) == TYPE_ARRAY:
		GameState.local_claim_box = (record["claim_box"] as Array).duplicate(true)
	if record.has("current_farm_owner_uid"):
		GameState.current_farm_owner_uid = _safe_text(record.get("current_farm_owner_uid", GameState.local_player_uid))
	var clean_name := _safe_text(record.get("player_name", "")).strip_edges()
	GameState.player_name = clean_name if not clean_name.is_empty() else (
		GameState.DEFAULT_BOY_NAME if GameState.player_gender == "boy" else GameState.DEFAULT_GIRL_NAME
	)
	var style := _safe_text(record.get("player_outfit_style", "classic"))
	GameState.player_outfit_style = "sunnyside" if style == "sunnyside" else "classic"
	var hair := _safe_text(record.get("player_hair_style", "curlyhair"))
	GameState.player_hair_style = hair if (hair in GameState.SUNNYSIDE_HAIRS) else "curlyhair"

	var scene_id := _safe_text(record.get("current_scene_id", "cottage_yard"))
	GameState.current_scene_id = scene_id if SceneManager.SCENES.has(scene_id) else "cottage_yard"
	var pos_val: Variant = record.get("player_pos", {})
	if typeof(pos_val) == TYPE_DICTIONARY and (pos_val as Dictionary).has("x") and (pos_val as Dictionary).has("y"):
		var pd := pos_val as Dictionary
		GameState.pending_saved_pos = Vector2(
		clampf(_safe_float(pd["x"]), -100000.0, 100000.0),
		clampf(_safe_float(pd["y"]), -100000.0, 100000.0)
	)
		GameState.use_saved_pos = _safe_bool(record.get("use_saved_pos", false))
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
			var inv_key := _safe_text(raw_key)
			if inv_key.is_empty():
				continue
			inv[inv_key] = maxi(0, _safe_int(raw_rec_inv[raw_key]))
	for item_key in GameState.DEFAULT_INVENTORY.keys():
		if not inv.has(item_key):
			inv[item_key] = GameState.DEFAULT_INVENTORY[item_key]
	GameState.inventory = inv

	GameState.inventory_order.clear()
	if typeof(record.get("inventory_order", null)) == TYPE_ARRAY:
		for raw_o in (record["inventory_order"] as Array):
			if typeof(raw_o) != TYPE_STRING:
				continue
			var oid := str(raw_o)
			if GameState.DEFAULT_INVENTORY.has(oid) and not (oid in GameState.inventory_order):
				GameState.inventory_order.append(oid)
	for order_key in GameState.DEFAULT_INVENTORY.keys():
		if not (str(order_key) in GameState.inventory_order):
			GameState.inventory_order.append(str(order_key))

	GameState.hotbar_ids.clear()
	if typeof(record.get("hotbar_ids", null)) == TYPE_ARRAY:
		for raw_h in (record["hotbar_ids"] as Array):
			GameState.hotbar_ids.append(str(raw_h) if typeof(raw_h) == TYPE_STRING else "")
	while GameState.hotbar_ids.size() < GameState.HOTBAR_SIZE:
		GameState.hotbar_ids.append("")
	if GameState.hotbar_ids.size() > GameState.HOTBAR_SIZE:
		GameState.hotbar_ids.resize(GameState.HOTBAR_SIZE)
	for slot_index in range(GameState.hotbar_ids.size()):
		var hot_id := str(GameState.hotbar_ids[slot_index])
		if not hot_id.is_empty() and not GameState.inventory.has(hot_id):
			GameState.hotbar_ids[slot_index] = ""

	var restored_tools: Array[String] = []
	if typeof(record.get("owned_tools", null)) == TYPE_ARRAY:
		for raw_t in (record["owned_tools"] as Array):
			var tid := _safe_text(raw_t)
			if tid in GameState.TOOL_ORDER and not (tid in restored_tools):
				restored_tools.append(tid)
	GameState.owned_tools = restored_tools if not restored_tools.is_empty() else GameState.STARTER_TOOLS.duplicate()
	var saved_tool := _safe_text(record.get("active_tool", "seed"))
	GameState.active_tool = saved_tool if (saved_tool in GameState.owned_tools) else "seed"

	GameState.tool_levels = {"axe": 0, "pickaxe": 0, "water": 0, "rod": 0, "shovel": 0, "sword": 0}
	if typeof(record.get("tool_levels", null)) == TYPE_DICTIONARY:
		var raw_tl := record["tool_levels"] as Dictionary
		for tk in raw_tl.keys():
			var tid := _safe_text(tk)
			if GameState.tool_levels.has(tid):
				GameState.tool_levels[tid] = clampi(_safe_int(raw_tl[tk]), 0, GameState.TOOL_TIER_NAMES.size() - 1)

	GameState.max_energy = clampf(_safe_float(record.get("max_energy", GameState.MAX_ENERGY)), 50.0, 9999.0)
	GameState.energy = clampf(_safe_float(record.get("energy", GameState.max_energy)), 0.0, GameState.max_energy)
	GameState.fullness = _safe_float(record.get("fullness",100.0))
	GameState.max_health = clampf(_safe_float(record.get("max_health", GameState.MAX_HEALTH)), 20.0, 9999.0)
	GameState.health = clampf(_safe_float(record.get("health", GameState.max_health)), 0.0, GameState.max_health)

	GameState.skills = {"farming": 0, "mining": 0, "foraging": 0, "fishing": 0, "combat": 0}
	if typeof(record.get("skills", null)) == TYPE_DICTIONARY:
		var raw_s := record["skills"] as Dictionary
		for sk in raw_s.keys():
			var sid := _safe_text(sk)
			if GameState.skills.has(sid):
				GameState.skills[sid] = maxi(0, _safe_int(raw_s[sk]))

	GameState.npc_friendship = {}
	if typeof(record.get("npc_friendship", null)) == TYPE_DICTIONARY:
		var raw_nf := record["npc_friendship"] as Dictionary
		for nk in raw_nf.keys():
			var npc_id := _safe_text(nk)
			if not npc_id.is_empty():
				GameState.npc_friendship[npc_id] = maxi(0, _safe_int(raw_nf[nk]))
	GameState.affection = maxi(0, _safe_int(record.get("affection", 0)))

	GameState.npc_gifts_today = {}
	if typeof(record.get("npc_gifts_today", null)) == TYPE_DICTIONARY:
		var raw_ng := record["npc_gifts_today"] as Dictionary
		for gk in raw_ng.keys():
			var gift_npc := _safe_text(gk)
			if not gift_npc.is_empty():
				GameState.npc_gifts_today[gift_npc] = _safe_bool(raw_ng[gk])

	GameState.animals_cared_today = {}
	if typeof(record.get("animals_cared_today", null)) == TYPE_DICTIONARY:
		var raw_ac := record["animals_cared_today"] as Dictionary
		for ak in raw_ac.keys():
			var animal_id := _safe_text(ak)
			if not animal_id.is_empty():
				GameState.animals_cared_today[animal_id] = _safe_bool(raw_ac[ak])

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
			# Same guard as load_game(): str(null) is "<null>" and str({}) is
			# "{ ... }", which used to become junk entries in the codex panel.
			if typeof(ce) != TYPE_STRING:
				continue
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
			var sid := _safe_text(sbk)
			var cnt := _safe_int(raw_sb[sbk])
			if not sid.is_empty() and cnt > 0 and GameState.ITEM_SELL_PRICES.has(sid):
				GameState.shipping_bin[sid] = cnt
	GameState.total_shipped_gold = maxi(0, _safe_int(record.get("total_shipped_gold", 0)))
	GameState.total_harvests = maxi(0, _safe_int(record.get("total_harvests", 0)))
	GameState.times_passed_out = maxi(0, _safe_int(record.get("times_passed_out", 0)))
	if typeof(record.get("story_events", null)) == TYPE_DICTIONARY:
		GameState.story_events = (record["story_events"] as Dictionary).duplicate(true)
	if typeof(record.get("rewarded_events", null)) == TYPE_DICTIONARY:
		GameState.rewarded_events = {}
		for rk in (record["rewarded_events"] as Dictionary).keys():
			GameState.rewarded_events[str(rk)] = _safe_bool((record["rewarded_events"] as Dictionary)[rk])
	if typeof(record.get("reserved_items", null)) == TYPE_DICTIONARY:
		GameState.reserved_items = {}
		for ri in (record["reserved_items"] as Dictionary).keys():
			if _safe_bool((record["reserved_items"] as Dictionary)[ri]):
				GameState.reserved_items[str(ri)] = true
	if typeof(record.get("greenhouse_plots", null)) == TYPE_ARRAY:
		GameState.greenhouse_plots.clear()
		for raw_gp in (record["greenhouse_plots"] as Array):
			if typeof(raw_gp) == TYPE_STRING:
				var gpid := str(raw_gp)
				if not gpid.is_empty() and not (gpid in GameState.greenhouse_plots):
					GameState.greenhouse_plots.append(gpid)
	if record.has("greenhouse_bonus_slots"):
		GameState.greenhouse_bonus_slots = maxi(0, _safe_int(record.get("greenhouse_bonus_slots", 0)))
	if typeof(record.get("unlocked_recipes", null)) == TYPE_ARRAY:
		var ur: Array[String] = []
		for raw_ur in (record["unlocked_recipes"] as Array):
			if typeof(raw_ur) == TYPE_STRING:
				var urid := str(raw_ur)
				if not urid.is_empty() and not (urid in ur):
					ur.append(urid)
		if not ur.is_empty():
			GameState.unlocked_recipes = ur

	GameState.heart_events_seen.clear()
	if typeof(record.get("heart_events_seen", null)) == TYPE_ARRAY:
		for he in (record["heart_events_seen"] as Array):
			if typeof(he) == TYPE_STRING:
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
			var flag_key := _safe_text(pk)
			if not flag_key.is_empty():
				GameState.story_flags[flag_key] = pf[pk]

	if record.has("friend_code"):
		GameState.local_friend_code = _safe_text(record.get("friend_code", ""))
	if record.has("player_uid"):
		GameState.local_player_uid = _safe_text(record.get("player_uid", ""))
	if typeof(record.get("claim_box", null)) == TYPE_ARRAY:
		GameState.local_claim_box = (record["claim_box"] as Array).duplicate(true)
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
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK:
		push_warning("SaveManager: corrupted world.json at %s" % path)
		_quarantine_corrupt(path)
		return false
	var parsed: Variant = json.data
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("SaveManager: corrupted world.json at %s" % path)
		_quarantine_corrupt(path)
		return false
	var world := _normalize_json_ints(parsed) as Dictionary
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
	# Only the dedicated host loads the world file. Do not replace a client's
	# personal greenhouse list when it receives a shared world snapshot.
	if world.get("greenhouse_plots") is Array:
		GameState.greenhouse_plots.clear()
		for id in world.greenhouse_plots:
			if id is String and not id.is_empty() and id not in GameState.greenhouse_plots:
				GameState.greenhouse_plots.append(id)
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
	var safe_uid := _sanitize_uid(_safe_text(record.get("player_uid", "")))
	if safe_uid.is_empty():
		return false
	var path := save_dir.path_join("players").path_join("%s.json" % safe_uid)
	return _atomic_write_json(path, record)


# A parsed players/<uid>.json is untrusted: it can be hand-edited, restored from
# a backup under another name, or written by a build that shaped one field
# differently. Server consumers read it with plain typed assignments and casts
# (`var inv: Dictionary = rec.get("inventory", {})`, `int(rec["coins"])`), so a
# single array-valued "inventory" or dictionary-valued "coins" makes a GDScript
# runtime error abort that player's whole action handler — harvest, chest, shop,
# skill xp all silently do nothing while every other peer keeps working. Coerce
# the known fields once, here, where every record passes through. Keys this
# build does not know are kept untouched so a newer build's data survives.
func _normalize_player_record(record: Dictionary) -> Dictionary:
	var out := record.duplicate(true)
	for key in [
		"player_uid", "auth_token", "player_name", "player_gender",
		"player_outfit_style", "player_hair_style", "current_scene_id", "active_tool",
	]:
		if out.has(key):
			out[key] = _safe_text(out[key])
	for key in ["version", "coins", "mine_floor", "affection", "total_shipped_gold", "times_passed_out"]:
		if out.has(key):
			out[key] = _safe_int(out[key])
	for key in ["energy", "fullness", "max_energy", "health", "max_health"]:
		if out.has(key):
			out[key] = _safe_float(out[key])
	if out.has("use_saved_pos"):
		out["use_saved_pos"] = _safe_bool(out["use_saved_pos"])
	if out.has("player_pos"):
		# A junk position is dropped rather than moved to the origin: the caller
		# then spawns at the scene's default spawn, exactly like a legacy record.
		var clean_pos: Dictionary = {}
		var pos_val: Variant = out["player_pos"]
		if typeof(pos_val) == TYPE_DICTIONARY:
			var pd := pos_val as Dictionary
			if _is_finite_coord(pd.get("x", null)) and _is_finite_coord(pd.get("y", null)):
				clean_pos = {
					"x": clampf(_safe_float(pd["x"]), -100000.0, 100000.0),
					"y": clampf(_safe_float(pd["y"]), -100000.0, 100000.0),
				}
		out["player_pos"] = clean_pos
	for key in ["inventory", "shipping_bin", "tool_levels", "skills", "npc_friendship"]:
		if out.has(key):
			out[key] = _coerce_int_map(out[key])
	for key in ["npc_gifts_today", "animals_cared_today", "festival_claims"]:
		if out.has(key):
			out[key] = _coerce_bool_map(out[key])
	for key in ["personal_story_flags", "story_flags"]:
		if out.has(key):
			out[key] = (out[key] as Dictionary).duplicate(true) if typeof(out[key]) == TYPE_DICTIONARY else {}
	for key in ["inventory_order", "owned_tools", "unlocked_codex", "heart_events_seen"]:
		if out.has(key):
			out[key] = _coerce_text_list(out[key])
	if out.has("hotbar_ids"):
		# Positional: an empty slot is meaningful, so this must not reuse the
		# de-duplicating text-list coercion (["", "carrot"] would collapse to
		# ["carrot"] and move the carrot into slot 0). Pad/truncate to the HUD size.
		var slots: Array[String] = []
		if typeof(out["hotbar_ids"]) == TYPE_ARRAY:
			for entry in (out["hotbar_ids"] as Array):
				slots.append(str(entry) if typeof(entry) == TYPE_STRING else "")
		slots.resize(GameState.HOTBAR_SIZE)
		out["hotbar_ids"] = slots
	for key in ["active_quests", "available_quests"]:
		if out.has(key):
			out[key] = _coerce_dict_list(out[key])
	return out


func _coerce_int_map(raw: Variant) -> Dictionary:
	var out: Dictionary = {}
	if typeof(raw) != TYPE_DICTIONARY:
		return out
	var src := raw as Dictionary
	for raw_key in src.keys():
		var key := _safe_text(raw_key)
		if key.is_empty():
			continue
		out[key] = _safe_int(src[raw_key])
	return out


func _coerce_bool_map(raw: Variant) -> Dictionary:
	var out: Dictionary = {}
	if typeof(raw) != TYPE_DICTIONARY:
		return out
	var src := raw as Dictionary
	for raw_key in src.keys():
		var key := _safe_text(raw_key)
		if key.is_empty():
			continue
		out[key] = _safe_bool(src[raw_key])
	return out


func _coerce_text_list(raw: Variant) -> Array[String]:
	var out: Array[String] = []
	if typeof(raw) != TYPE_ARRAY:
		return out
	for entry in (raw as Array):
		# str(null) is "<null>" and str({}) is "{ ... }": neither is a real id.
		if typeof(entry) != TYPE_STRING:
			continue
		var text := str(entry)
		if not text.is_empty() and not (text in out):
			out.append(text)
	return out


func _coerce_dict_list(raw: Variant) -> Array:
	var out: Array = []
	if typeof(raw) != TYPE_ARRAY:
		return out
	for entry in (raw as Array):
		if typeof(entry) == TYPE_DICTIONARY:
			out.append((entry as Dictionary).duplicate(true))
	return out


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
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK:
		_quarantine_corrupt(path)
		return {}
	var parsed: Variant = json.data
	if typeof(parsed) != TYPE_DICTIONARY:
		_quarantine_corrupt(path)
		return {}
	var record := _normalize_player_record(_normalize_json_ints(parsed) as Dictionary)
	if _safe_text(record.get("player_uid", "")).is_empty() or _safe_text(record.get("auth_token", "")).is_empty():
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


func save_mp_farm(save_dir: String, owner_uid: String, farm: Dictionary) -> bool:
	var safe_uid := _sanitize_uid(owner_uid)
	if safe_uid.is_empty():
		return false
	var path := save_dir.path_join("farms").path_join("%s.json" % safe_uid)
	return _atomic_write_json(path, farm)


func load_mp_farm(save_dir: String, owner_uid: String) -> Dictionary:
	var safe_uid := _sanitize_uid(owner_uid)
	if safe_uid.is_empty():
		return {}
	var path := save_dir.path_join("farms").path_join("%s.json" % safe_uid)
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK or typeof(json.data) != TYPE_DICTIONARY:
		_quarantine_corrupt(path)
		return {}
	return _normalize_json_ints(json.data) as Dictionary


func list_mp_farm_uids(save_dir: String) -> Array[String]:
	var out: Array[String] = []
	var dir := DirAccess.open(save_dir.path_join("farms"))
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


func save_mp_social(save_dir: String, data: Dictionary) -> bool:
	return _atomic_write_json(save_dir.path_join("social.json"), data)


func load_mp_social(save_dir: String) -> Dictionary:
	var path := save_dir.path_join("social.json")
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK or typeof(json.data) != TYPE_DICTIONARY:
		_quarantine_corrupt(path)
		return {}
	return _normalize_json_ints(json.data) as Dictionary


func save_mp_market(save_dir: String, data: Dictionary) -> bool:
	return _atomic_write_json(save_dir.path_join("market.json"), data)


func load_mp_market(save_dir: String) -> Dictionary:
	var path := save_dir.path_join("market.json")
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK or typeof(json.data) != TYPE_DICTIONARY:
		_quarantine_corrupt(path)
		return {}
	return _normalize_json_ints(json.data) as Dictionary


func save_mp_events(save_dir: String, data: Dictionary) -> bool:
	return _atomic_write_json(save_dir.path_join("events.json"), data)


func load_mp_events(save_dir: String) -> Dictionary:
	var path := save_dir.path_join("events.json")
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK or typeof(json.data) != TYPE_DICTIONARY:
		_quarantine_corrupt(path)
		return {}
	return _normalize_json_ints(json.data) as Dictionary
