extends SceneTree

# Representative historical schemas, never the player's live save files.
const Layout := preload("res://scripts/world/map_composition.gd")
var failures := 0
var cases := 0


func _initialize() -> void:
	_run.call_deferred()


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)


func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))


func _run() -> void:
	var gs = root.get_node("GameState")
	var sm = root.get_node("SaveManager")
	root.get_node("AudioManager").set("_server_audio_disabled", true)
	gs.reset_new_game("旧档回归", "girl", "autumn", "rainy")
	gs.set_flag("intro_seen")
	gs.set_flag("secret_stamp_12")
	gs.auto_day_cycle = false
	gs.coins = 12345
	gs.farmhouse_level = 3
	gs.farm_buildings["greenhouse"] = true
	gs.inventory["wood"] = 93
	gs.public_facilities["communal_table_stage"] = 2
	gs.public_facilities["communal_table_fixture"] = "both"
	gs.mine_ladders[16] = Vector2(328, 280)
	gs.gather_cooldowns["mine_16_rock_0"] = 9999.0
	for scene in ["cottage_yard", "windmill_market"]:
		for x in range(9, 24):
			for y in range(34, 40):
				var pos: Vector2 = Vector2(x * 32, y * 24)
				var id: String = gs.make_free_plot_id(scene, pos)
				gs.tilled_plots[id] = {"scene_id": scene, "x": pos.x, "y": pos.y}
				gs.farm_plots[id] = {"crop": "carrot", "stage": 2, "growth": 0.5, "watered": true}
				gs.plot_fertilizers[id] = "quality_fertilizer"
				gs.greenhouse_plots.append(id)
	gs.placed_machines.append({"uid":"legacy_keg","machine_id":"keg","scene_id":"cottage_yard","x":832,"y":888,"working":true,"days_left":2,"input":"carrot","output":"carrot_juice","output_count":3})
	gs.placed_machines.append({"uid":"legacy_sprinkler","machine_id":"sprinkler","scene_id":"windmill_market","x":1280,"y":888,"working":false,"days_left":0,"input":"","output":"","output_count":0})
	check(sm.save_game(Vector2(944,592), "user://legacy-map/base.json"), "write representative legacy state")
	var base := _json("user://legacy-map/base.json")
	for version in range(1, 9):
		var scenes: Array = Layout.ALL_SCENES if version >= 7 else ["cottage_yard"]
		for id in scenes:
			var fixture: Dictionary = base.duplicate(true)
			fixture.version = version
			fixture.erase("map_layout_version")
			fixture.current_scene_id = id
			# Historical saves may contain a now-solid or off-map player position.
			fixture.player_pos = {"x": -300, "y": 11000}
			if version < 6:
				for name in ["season", "weather", "year", "day"]:
					fixture["current_" + name] = fixture[name]
					fixture.erase(name)
			var path := "user://legacy-map/v%d-%s.json" % [version,id]
			check(sm._atomic_write_json(path,fixture), "write fixture")
			var before := FileAccess.get_file_as_bytes(path)
			var result: Dictionary = sm.load_game(path)
			check(result.get("ok",false), "load legacy schema %d %s" % [version,id])
			if not result.get("ok",false):
				continue
			gs.auto_day_cycle = false
			gs.use_saved_pos = true
			gs.pending_saved_pos = Vector2(-300,11000)
			var world = load("res://scenes/world/%s.tscn" % id).instantiate()
			root.add_child(world)
			current_scene = world
			for portal in world.get_node("Portals").get_children():
				portal.set_deferred("monitoring",false)
			for i in 4:
				await physics_frame
			root.get_node("DialogueManager").force_close()
			var actor = world.get_node("YSortRoot/Player")
			actor.set_physics_process(false)
			check(actor.position.distance_to(world.get_node("Spawns/DefaultSpawn").position) < 20, "old landing recovered %s" % id)
			check(gs.coins == 12345 and gs.inventory.get("wood") == 93, "legacy wallet and inventory")
			check(gs.current_season == "autumn" and gs.current_weather == "rainy", "legacy season and weather")
			for key in fixture.tilled_plots:
				check(gs.tilled_plots.get(key) == fixture.tilled_plots[key], "legacy plot position " + key)
				check(gs.farm_plots.has(key), "legacy crop retained " + key)
				if gs.farm_plots.has(key):
					for field in fixture.farm_plots[key]:
						check(gs.farm_plots[key].get(field) == fixture.farm_plots[key][field], "legacy crop field " + field)
				check(gs.plot_fertilizers.get(key) == fixture.plot_fertilizers[key], "legacy fertilizer retained")
				check(key in gs.greenhouse_plots, "legacy greenhouse ownership retained")
			check(sm._normalize_json_ints(gs.placed_machines) == sm._normalize_json_ints(fixture.placed_machines), "legacy machine identities, input/output and timers retained")
			check(gs.get_flag("secret_stamp_12",false), "legacy personal story retained")
			for key in fixture.public_facilities:
				check(gs.public_facilities.get(key) == fixture.public_facilities[key], "legacy public choice retained " + key)
			check(gs.mine_ladders.get(16) == Vector2(328,280), "legacy mine ladder retained")
			check(FileAccess.get_file_as_bytes(path) == before, "source legacy save is not overwritten")
			if version < 7:
				check(FileAccess.file_exists(path + ".pre_v7.bak"), "pre-v7 migration makes a backup")
			var output := path + ".current.json"
			check(sm.save_game(actor.position,output), "save upgraded file")
			var next: Dictionary = sm.load_game(output)
			check(next.get("ok",false), "reload upgraded file")
			check(sm._normalize_json_ints(gs.placed_machines) == sm._normalize_json_ints(fixture.placed_machines) and gs.tilled_plots == fixture.tilled_plots, "repeat migration remains lossless")
			current_scene = null
			world.queue_free()
			await process_frame
			cases += 1
	print("Legacy map save cases=",cases," failures=",failures)
	quit(int(failures > 0))
