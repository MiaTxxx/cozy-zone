extends SceneTree

const SCENES := ["cottage_interior", "cottage_yard", "station_path", "windmill_market", "stream_valley", "whispering_woods", "mirror_lake", "starlight_hill", "tiny_city", "mine", "tiny_ski"]
var full_progress := false
var season := "spring"
var weather := "sunny"
var clock := 840
var layout := false
var only := ""
var detail := false
var output := "res://.godot/world-quality/baseline"

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg == "--full-progress":
			full_progress = true
		if arg.begins_with("--season="):
			season = arg.trim_prefix("--season=")
		if arg.begins_with("--weather="):
			weather = arg.trim_prefix("--weather=")
		if arg.begins_with("--clock="):
			clock = int(arg.trim_prefix("--clock="))
		if arg == "--layout":
			layout = true
		if arg.begins_with("--only="):
			only = arg.trim_prefix("--only=")
		if arg == "--detail":
			detail = true
		if arg.begins_with("--output="):
			output = arg.trim_prefix("--output=")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	var gs = root.get_node("GameState")
	gs.reset_new_game("小满", "girl", season, weather)
	gs.set_flag("intro_seen")
	gs.auto_day_cycle = false
	gs.clock_minutes = clock
	if full_progress:
		gs.public_facilities.merge({"communal_table_stage":2,"communal_table_fixture":"both","summer_both_repaired":true,"station_pickup_cubbies":"pickup","zhoubo_duty_sign_rest":true},true)
	root.get_node("AudioManager").set("_server_audio_disabled", true)
	var records: Array = []
	for id in SCENES:
		if not only.is_empty() and id != only:
			continue
		var world = load("res://scenes/world/%s.tscn" % id).instantiate()
		root.add_child(world)
		current_scene = world
		for i in 8:
			await physics_frame
		root.get_node("DialogueManager").force_close()
		var actor = world.get_node("YSortRoot/Player")
		actor.set_physics_process(false)
		var record := {"scene": id, "size": [world.map_width_tiles * 16, world.map_height_tiles * 16], "camera_zoom": world.camera_zoom, "portals": [], "spawns": [], "objects": []}
		for portal in world.get_node("Portals").get_children():
			record.portals.append({"name": str(portal.name), "position": [portal.position.x, portal.position.y], "target": portal.get("target_scene_id"), "spawn": portal.get("target_spawn_name")})
		for spawn in world.get_node("Spawns").get_children():
			record.spawns.append({"name": str(spawn.name), "position": [spawn.position.x, spawn.position.y]})
		for object in world.get_node("YSortRoot").get_children():
			if object is Node2D and object != actor:
				record.objects.append({"name": str(object.name), "position": [object.position.x, object.position.y], "visible": object.visible, "interactive": object.has_method("interact")})
		records.append(record)
		if layout:
			world.get_node("TerrainArt").hide()
			world.get_node("GroundLayer").show()
			world.get_node("DecorLayer").show()
			world.get_node("YSortRoot").hide()
			for name in ["SeasonalSightings", "RiverCrossing", "WorldDressing", "WeatherSurfaces"]:
				var layer := world.get_node_or_null(name) as CanvasItem
				if layer != null:
					layer.hide()
		if DisplayServer.get_name() != "headless" and not detail:
			for child in world.get_children():
				if child is CanvasLayer:
					child.hide()
			var camera = actor.get_node("Camera2D")
			camera.top_level = true
			camera.position_smoothing_enabled = false
			camera.limit_left = -100000
			camera.limit_top = -100000
			camera.limit_right = 100000
			camera.limit_bottom = 100000
			camera.position = Vector2(record.size[0], record.size[1]) * 0.5
			camera.zoom = Vector2.ONE * minf(1200.0 / record.size[0], 660.0 / record.size[1])
			for i in 3:
				await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(output.path_join(id + ".png"))
		if detail and DisplayServer.get_name() != "headless":
			var points := {"station_path": Vector2(610, 407), "stream_valley": Vector2(765, 498), "cottage_interior": Vector2(328, 117), "cottage_yard": Vector2(1135, 558), "windmill_market": Vector2(832, 550), "whispering_woods": Vector2(923, 489), "mirror_lake": Vector2(815, 503), "starlight_hill": Vector2(1210, 614), "tiny_city": Vector2(800, 435), "mine": Vector2(544, 650), "tiny_ski": Vector2(592, 947)}
			actor.position = points[id]
			actor.get_node("Camera2D").reset_smoothing()
			for i in 3:
				await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(output.path_join(id + ".png"))
		current_scene = null
		world.queue_free()
		for i in 3:
			await process_frame
	var file := FileAccess.open(output.path_join("world.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(records, "\t") + "\n")
	file.close()
	root.get_node("AudioManager").stop_all()
	for i in 30:
		await process_frame
	print("World quality capture maps=", records.size())
	quit()
