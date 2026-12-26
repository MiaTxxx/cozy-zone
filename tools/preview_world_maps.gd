extends SceneTree

# Render each map at 32 px per tile. Pass -- --layout to export just the
# original tiles as spatial references for a new set of terrain paintings.
const OUTPUT := "res://tools/_preview/maps"


func _initialize() -> void:
	process_frame.connect(_capture, CONNECT_ONE_SHOT)


func _capture() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Map previews need a rendering driver. Use --minimized instead of --headless.")
		quit(1)
		return
	var layout := OS.get_cmdline_user_args().has("--layout")
	var weather := "sunny"
	for candidate in ["rainy","thunderstorm","light_snow","heavy_snow"]:
		if OS.get_cmdline_user_args().has(candidate):
			weather = candidate
	var folder := OUTPUT + "/layout" if layout else OUTPUT
	if not layout and weather!="sunny":
		folder += "/"+weather
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder)) != OK:
		push_error("Cannot create " + folder)
		quit(1)
		return
	var ignore := FileAccess.open(OUTPUT + "/.gdignore", FileAccess.WRITE)
	if ignore != null:
		ignore.close()
	# Avoid starting a separate music crossfade for every offscreen scene.
	root.get_node("AudioManager").set("_server_audio_disabled", true)
	var state := root.get_node("GameState")
	state.reset_new_game("林阳", "boy", "spring", weather)
	state.set_flag("intro_seen")
	state.set_clock(570)
	for file in DirAccess.get_files_at("res://scenes/world"):
		if not file.ends_with(".tscn"):
			continue
		var map := (load("res://scenes/world/" + file) as PackedScene).instantiate()
		var view := SubViewport.new()
		view.size = Vector2i(map.map_width_tiles, map.map_height_tiles) * 32
		view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(view)
		view.add_child(map)
		map.get_node("YSortRoot/Player/Camera2D").enabled = false
		map.get_node("YSortRoot/Player").set_physics_process(false)
		view.canvas_transform = Transform2D.IDENTITY.scaled(Vector2(2, 2))
		for node in map.get_children():
			if layout and node is CanvasItem:
				node.visible = node.name in ["GroundLayer", "DecorLayer"]
				if node.visible:
					node.material = null
		for layer in map.find_children("*", "CanvasLayer", true, false):
			if layout or layer.name != "WorldGradeLayer":
				layer.hide()
		await process_frame
		await RenderingServer.frame_post_draw
		var path := "%s/%s.png" % [folder, file.get_basename()]
		var result := view.get_texture().get_image().save_png(path)
		view.queue_free()
		await process_frame
		if result != OK:
			push_error("Failed to save " + path)
			quit(1)
			return
		print(path)
	quit()
