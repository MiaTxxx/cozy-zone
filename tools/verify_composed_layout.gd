extends SceneTree

var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _run() -> void:
	var gs = root.get_node("GameState")
	gs.reset_new_game("小满", "girl", "spring", "sunny")
	gs.set_flag("intro_seen")
	gs.auto_day_cycle = false
	gs.public_facilities.merge({"communal_table_stage": 2, "communal_table_fixture": "both", "summer_both_repaired": true, "station_pickup_cubbies": "pickup"}, true)
	root.get_node("AudioManager").set("_server_audio_disabled", true)
	var world = load("res://scenes/world/station_path.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	for i in 4:
		await physics_frame
	root.get_node("DialogueManager").force_close()
	var actor = world.get_node("YSortRoot/Player")
	actor.set_physics_process(false)
	actor.position = Vector2(600, 405)
	actor.move_and_collide(Vector2(0, -35))
	check(actor.position.distance_to(Vector2(600, 370)) < 1, "veranda entrance is walkable")
	actor._update_facing(Vector2.UP)
	actor._update_finder_position()
	for i in 3:
		await physics_frame
	actor._refresh_interactable()
	check(actor._active_target == world.get_node("YSortRoot/SecretDoor0"), "visible station door remains selectable")
	actor.move_and_collide(Vector2(0, -80))
	check(actor.position.y > 343, "station facade blocks walking through walls")
	actor.position = Vector2(649, 385)
	actor.move_and_collide(Vector2(0, -30))
	check(actor.position.y > 367, "veranda corner post is solid")
	var shelter = world.get_node("YSortRoot/StationShelter")
	var count: int = shelter.get_child_count()
	load("res://scripts/world/map_composition.gd").configure(world)
	check(shelter.get_child_count() == count, "reapplying authored composition does not duplicate collision")
	actor.position = Vector2(699, 425)
	actor.move_and_collide(Vector2(0, -55))
	check(actor.position.y > 396, "communal table feet block walking through furniture")
	actor._update_facing(Vector2.UP)
	actor._update_finder_position()
	for i in 3:
		await physics_frame
	actor._refresh_interactable()
	check(actor._active_target == world.get_node("YSortRoot/StationCommunalTable/InteractTrigger"), "table remains usable with solid legs")
	gs.public_facilities.erase("communal_table_stage")
	gs.state_changed.emit()
	for i in 3:
		await physics_frame
	actor.position = Vector2(699, 425)
	actor.move_and_collide(Vector2(0, -55))
	check(actor.position.y < 385, "hidden story furniture leaves no invisible collider")
	current_scene = null
	world.queue_free()
	await process_frame
	print("Composed layout failures=", failures)
	quit(int(failures > 0))
