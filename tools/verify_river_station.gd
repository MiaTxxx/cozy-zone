extends SceneTree

var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func mount(id: String) -> Node:
	var world = load("res://scenes/world/%s.tscn" % id).instantiate()
	root.add_child(world)
	current_scene = world
	await physics_frame
	await physics_frame
	root.get_node("DialogueManager").force_close()
	world.get_node("YSortRoot/Player").set_physics_process(false)
	return world

func unmount(world: Node) -> void:
	current_scene = null
	world.queue_free()
	await process_frame

func _run() -> void:
	var gs = root.get_node("GameState")
	var dm = root.get_node("DialogueManager")
	var journal = load("res://scripts/world/valley_journal.gd")
	var places = load("res://scripts/world/secret_places.gd")
	gs.reset_new_game("小满", "girl", "summer", "sunny")
	gs.set_flag("intro_seen")
	gs.auto_day_cycle = false
	gs.clock_minutes = 840
	root.get_node("AudioManager").set("_server_audio_disabled", true)
	var world = await mount("stream_valley")
	var p = world.get_node("YSortRoot/Player")
	var crossing = world.get_node("RiverCrossing")
	p.position = Vector2(785, 432)
	p.move_and_collide(Vector2(40, 0))
	check(p.position.x > 808, "sunny steps accessible")
	gs.current_weather = "rainy"
	check(gs.get_npc_current_location("painter").scene == "stream_valley", "rainy daytime painter visits valley")
	var painter = world.get_node("YSortRoot/VillagerPainter")
	check(painter.get_schedule_target() == painter._origin + Vector2(22, -18), "painter moves away from rising water")
	var story = load("res://scripts/utils/story_data.gd").get_story("npc_painter_hub")
	check(str(story.pages).contains("青石阶"), "rainy painter shares engraving clue")
	for i in 140:
		await physics_frame
	check(not crossing.flooded and crossing.level > 0.8, "rising water preserves occupied steps")
	p.move_and_collide(Vector2(-60, 0))
	for i in 3:
		await physics_frame
	check(crossing.flooded, "water closes after retreat")
	p.position = Vector2(785, 432)
	p.move_and_collide(Vector2(40, 0))
	check(p.position.x < 800, "flooded steps block entry")
	for y in [208, 512, 832]:
		p.position = Vector2(785, y)
		p.move_and_collide(Vector2(112, 0))
		check(p.position.x > 880, "bridge accessible in rain at %s" % y)
		p.move_and_collide(Vector2(-112, 0))
		check(p.position.x < 800, "bridge return in rain at %s" % y)
	gs.current_weather = "sunny"
	for i in 140:
		await physics_frame
	check(not crossing.flooded and crossing.engraving.monitorable, "steps reopen after water falls")
	await unmount(world)
	for side in [0, 2]:
		gs.reset_new_game("小满", "girl", "summer", "rainy")
		gs.set_flag("intro_seen")
		gs.auto_day_cycle = false
		gs.clock_minutes = 840
		gs.set_flag(places.key(0))
		journal.record(0, side)
		check(not journal.entry(0).is_empty(), "optional choice recorded")
		gs.current_day += 1
		check(journal.reading(0).contains("取走"), "uncollected meal never receives premature thanks")
		world = await mount("station_path")
		p = world.get_node("YSortRoot/Player")
		var slip = world.get_node("YSortRoot/MealSlip")
		var depot = world.get_node("YSortRoot/DepotShelf")
		depot.interact(p)
		dm.force_close()
		check(gs.get_story_event_state("station_late_delivery").is_empty(), "cannot deliver before pickup")
		slip.interact(p)
		dm.force_close()
		check(gs.get_story_event_state("station_late_delivery").get("step") == "carrying", "pickup persists")
		var saves = root.get_node("SaveManager")
		var path := "user://river_station_%s.json" % Time.get_ticks_usec()
		check(saves.save_game(p.position, path), "save carried delivery")
		gs.story_events.erase("station_late_delivery")
		saves.load_game(path)
		check(gs.get_story_event_state("station_late_delivery").get("step") == "carrying", "reload carried delivery")
		saves.delete_save(path)
		depot.interact(p)
		dm.force_close()
		check(gs.is_story_event_completed("station_late_delivery"), "delivery completed")
		var receipt: Dictionary = gs.get_story_event_state("station_late_delivery").duplicate(true)
		check(not slip._reply_ready(), "reply waits until next day")
		gs.current_day += 1
		check(slip._reply_ready(), "next day reply available")
		slip.interact(p)
		dm.force_close()
		check(str(gs.get_story_event_state("station_late_delivery").get("step")).ends_with("|read"), "read reply clears attention marker")
		receipt = gs.get_story_event_state("station_late_delivery").duplicate(true)
		slip.interact(p)
		dm.force_close()
		depot.interact(p)
		dm.force_close()
		check(gs.get_story_event_state("station_late_delivery") == receipt, "repeated interactions preserve delivery")
		check(receipt.get("choice") == ("soup" if side == 0 else "ticket"), "both player choices survive delivery")
		await unmount(world)
	print("River and station failures=", failures)
	quit(int(failures > 0))
