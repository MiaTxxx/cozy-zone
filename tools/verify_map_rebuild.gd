extends SceneTree

var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func check(ok: bool, what: String) -> void:
	if not ok:
		push_error(what)
		failures += 1

func _run() -> void:
	var gs = root.get_node("GameState")
	var dm = root.get_node("DialogueManager")
	var places = load("res://scripts/world/secret_places.gd")
	root.get_node("AudioManager").set("_server_audio_disabled", true)
	gs.reset_new_game("小满", "girl", "spring", "sunny")
	gs.set_flag("intro_seen")
	gs.set_clock(710)
	for key in gs.FACILITY_CHOICES:
		var opts = gs.FACILITY_CHOICES[key]
		for choice in [opts[0], opts[1], opts[0]]:
			gs.merge_facility(key, choice, true)
		check(gs.public_facilities[key] == "both", key)
	check(gs.has_table_service("seed_swap") and gs.has_table_service("tea_corner"), "table services")
	check(gs.mushroom_site() == "quiet_edge", "same day stall")
	gs.current_day = 6
	check(gs.mushroom_site() == "market_corner", "Saturday stall")
	gs.current_day = 7
	check(gs.mushroom_site() == "quiet_edge", "Sunday stall")
	gs.set_flag(places.key(6))
	check(places.trail_exit(6) == -1, "undiscovered exit")
	gs.set_flag(places.key(7))
	check(places.trail_exit(6) == 7, "link to woods")
	var old := "free_windmill_market_34_10"
	gs.tilled_plots[old] = {"scene_id": "windmill_market", "x": 1088, "y": 240}
	gs.farm_plots[old] = {"crop_id": "carrot", "watered": true, "days": 2}
	gs.plot_fertilizers[old] = "basic"
	gs.greenhouse_plots.append(old)
	var journal = load("res://scripts/world/valley_journal.gd")
	for room in places.STOPS:
		gs.set_flag(places.key(room))
	for room in journal.NOTES:
		journal.record(room, 0)
		journal.record(room, 2)
		check(journal.entry(room).get("choice") == "0" and not journal.reading(room).is_empty(), "personal note %d" % room)
	var pending = journal.reading(3)
	gs.current_season = "summer"
	check(journal.reading(3) != pending, "letter delivered next season")
	gs.current_season = "spring"
	gs.use_saved_pos = true
	gs.pending_saved_pos = Vector2(-300, 11000)
	var map = load("res://scenes/world/windmill_market.tscn").instantiate()
	root.add_child(map)
	current_scene = map
	await physics_frame
	await physics_frame
	dm.force_close()
	var actors = map.get_node("YSortRoot")
	check(actors.get_node("Player").position.distance_to(map.get_node("Spawns/DefaultSpawn").position) < 8, "old position recovery")
	check(not map.can_till_world_pos(Vector2(1088, 236)).ok, "protected road")
	var id = gs.greenhouse_plots.back()
	check(id != old and gs.tilled_plots.has(id) and gs.farm_plots[id].watered and gs.plot_fertilizers[id] == "basic", "plot migration")
	var layout = load("res://scripts/world/map_layout.gd")
	check(layout.recover_market(map) and gs.greenhouse_plots.back() == id, "repeat load")
	var stall = actors.get_node("AutumnFestivalStall")
	check(not stall.visible and not stall.monitorable and stall.get_node("ObstacleBody/CollisionShape2D").disabled, "closed stall")
	gs.set_clock(720)
	await process_frame
	check(actors.has_node("VisitingNPC_wenjing"), "noon arrival")
	dm.show_monologue("等等我")
	gs.set_clock(1020)
	check(actors.has_node("VisitingNPC_wenjing"), "finish conversation before leaving")
	dm.force_close()
	await process_frame
	await process_frame
	check(not actors.has_node("VisitingNPC_wenjing"), "evening departure")
	current_scene = null
	map.queue_free()
	await process_frame
	var sm = root.get_node("SceneManager")
	gs.set_clock(610)
	var lake = load(sm.SCENES.mirror_lake.path).instantiate()
	root.add_child(lake)
	current_scene = lake
	await physics_frame
	await physics_frame
	dm.force_close()
	var boat = lake.get_node("YSortRoot/CoracleBoat")
	var rower = lake.get_node("YSortRoot/Player")
	var chest = lake.get_node("YSortRoot/LakeIsletChest")
	rower.position = boat.dock_pos
	boat.interact(rower)
	check(rower.is_boating and rower.boat_water_bounds.has_point(chest.position), "chest inside lake")
	rower.position = chest.position - Vector2(18, 0)
	rower._update_facing(Vector2.RIGHT)
	rower._update_finder_position()
	await physics_frame
	await physics_frame
	rower._refresh_interactable()
	check(rower._active_target == chest, "can open submerged chest")
	rower.position = boat.dock_pos
	boat.interact(rower)
	check(not rower.is_boating and rower.collision_mask == 1, "boat returns to shore")
	for src in [6, 7, 5]:
		var door = current_scene.get_node("YSortRoot/SecretDoor%d" % src)
		var player = current_scene.get_node("YSortRoot/Player")
		door.interact(player)
		var room = door.get_node_or_null("SecretRoom")
		if not room:
			check(false, "missing secret room")
			break
		room.target = 1
		room._use()
		var row = places.ROOMS[places.trail_exit(src)]
		for frame in 160:
			await process_frame
			if not sm.is_transitioning:
				break
		if not current_scene or current_scene.scene_id != row[0]:
			check(false, "trail transition %d" % src)
			break
		var arrival = current_scene.get_node("YSortRoot/Player")
		check(arrival.position.distance_to(Vector2(row[1], row[2] + 24)) < 8, "trail landing %d" % src)
		check(not paused and not gs.has_open_modal(), "trail releases input")
		dm.force_close()
		if src == 6:
			var worker = current_scene.get_node("YSortRoot/GoblinNPC")
			var stand = current_scene.get_node("YSortRoot/GuluMushroomStall")
			check(worker.visible and stand.visible and worker.position.distance_to(stand.position) < 42, "woods market post")
	if current_scene:
		current_scene.queue_free()
		current_scene = null
	await process_frame
	var saves = root.get_node("SaveManager")
	var folder := "user://market_host_%s" % Time.get_ticks_usec()
	check(saves.save_mp_world(folder), "host saves migrated world")
	gs.greenhouse_plots.clear()
	check(saves.load_mp_world(folder) and id in gs.greenhouse_plots, "host reloads new greenhouse id")
	saves.apply_world_state({"greenhouse_plots": ["foreign_plot"]}, false)
	check(id in gs.greenhouse_plots and "foreign_plot" not in gs.greenhouse_plots, "shared snapshot preserves personal greenhouse")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(folder.path_join("world.json")))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(folder))
	print("MAP REBUILD failures=", failures)
	quit(1 if failures else 0)
