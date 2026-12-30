extends SceneTree

var failures := 0

func _initialize() -> void:
	_run.call_deferred()


func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1


func _run() -> void:
	var gs = root.get_node("GameState")
	var dm = root.get_node("DialogueManager")
	var book = load("res://scripts/world/seasonal_sightings.gd")
	gs.reset_new_game("秋秋", "girl", "spring", "sunny")
	gs.set_flag("intro_seen")
	gs.auto_day_cycle = false
	root.get_node("AudioManager").set("_server_audio_disabled", true)
	for region in book.SPOTS:
		var world = load("res://scenes/world/%s.tscn" % region).instantiate()
		root.add_child(world)
		current_scene = world
		await physics_frame
		await physics_frame
		var spot = world.get_node("SeasonalSightings")
		spot.set_process(false)
		var actor = world.get_node("YSortRoot/Player")
		actor.position = Vector2(815, 469) if region == "mirror_lake" else spot.position
		dm.force_close()
		for season in book.PAGES[region]:
			gs.current_season = season
			gs.current_day = 1
			gs.current_weather = "sunny"
			gs.clock_minutes = 710
			var id = book.page_id(region)
			if season == "summer" or (season == "autumn" and region in ["mirror_lake","starlight_hill"]) or (season == "winter" and region in ["starlight_hill","station_path"]) or (region == "station_path" and season == "spring"):
				check(not book.active(region), "wrong time " + id)
			gs.current_day = gs.FESTIVALS[season].day
			gs.clock_minutes = 1100
			if region == "mirror_lake" and season == "autumn" or region in ["whispering_woods", "stream_valley", "station_path"] and season == "summer":
				gs.current_weather = "rainy"
			check(book.active(region), "missing " + id)
			dm.show_monologue("稍等")
			for i in 15:
				spot._process(0.08)
			check(not gs.is_story_event_completed(id), "interrupted dialogue " + id)
			dm.force_close()
			for i in 15:
				spot._process(0.08)
			check(gs.is_story_event_completed(id) and book.hint(region).contains(book.PAGES[region][season][1]), id)
			var original = gs.story_events.get(id, {}).duplicate()
			gs.current_day += 1
			for i in 15:
				spot._process(0.08)
			check(original == gs.story_events.get(id, {}), "rewritten " + id)
			if gs.current_weather == "rainy":
				gs.current_weather = "sunny"
				spot._process(0.1)
				check(not spot.visible, "rain ended " + id)
			await process_frame
		check(book.hint(region).contains("4/4"), region)
		current_scene = null
		world.queue_free()
		await process_frame
	var saves = root.get_node("SaveManager")
	var path := "user://sightings_%s.json" % Time.get_ticks_usec()
	check(saves.save_game(Vector2(815, 469), path), "save sightings")
	gs.reset_new_game("春春", "girl", "spring", "sunny")
	for region in book.SPOTS:
		check(book.hint(region).contains("0/4"), "new character " + region)
	saves.load_game(path)
	for region in book.SPOTS:
		check(book.hint(region).contains("4/4"), "restored " + region)
	saves.delete_save(path)
	print("Seasonal sightings failures=", failures)
	quit(int(failures > 0))
