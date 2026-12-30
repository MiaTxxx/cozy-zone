extends SceneTree

var failures := 0
var samples := 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var gs = root.get_node("GameState")
	gs.reset_new_game("小满", "girl", "spring", "sunny")
	gs.set_flag("intro_seen")
	gs.auto_day_cycle = false
	gs.clock_minutes = 840
	root.get_node("AudioManager").set("_server_audio_disabled", true)
	var layout = load("res://scripts/world/map_composition.gd")
	for id in layout.ALL_SCENES:
		var world = load("res://scenes/world/%s.tscn" % id).instantiate()
		root.add_child(world)
		current_scene = world
		for portal in world.get_node("Portals").get_children():
			portal.set_deferred("monitoring", false)
		for i in 4:
			await physics_frame
		root.get_node("DialogueManager").force_close()
		var actor = world.get_node("YSortRoot/Player")
		actor.set_physics_process(false)
		var surface = world.get_node_or_null("ComposedSurface")
		if surface == null:
			surface = world.get_node("DistrictSurface")
		var safe := Rect2(Vector2(72, 72), Vector2(world.map_width_tiles * 16 - 144, world.map_height_tiles * 16 - 144))
		var index := 0
		for row in layout.paths(id):
			var curve: PackedVector2Array = surface._curve(layout.points(row[1]))
			for pass_index in 2:
				if pass_index == 1:
					curve.reverse()
				var started := false
				for point in curve:
					if not safe.has_point(point):
						started = false
						continue
					if not started:
						actor.position = point
						started = true
					else:
						var hit = actor.move_and_collide(point - actor.position)
						if hit != null and actor.position.distance_to(point) > 1:
							failures += 1
							print("BLOCKED PATH ", id, " route=", index, " at=", point, " by=", hit.get_collider().get_path())
							break
					samples += 1
					await physics_frame
			index += 1
		current_scene = null
		world.queue_free()
		await process_frame
	print("Composed walk samples=", samples, " failures=", failures)
	quit(int(failures > 0))
