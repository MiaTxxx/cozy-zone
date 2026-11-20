extends SceneTree
# Sweep every world scene: instantiate, add a player, run a few frames, free it.
# Any runtime error in a scene's _ready/_process shows up in the log.


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var dir := DirAccess.open("res://scenes/world")
	if dir == null:
		print("SCENESWEEP: no world dir")
		quit(1)
		return
	var files := dir.get_files()
	files.sort()
	var player_scene := load("res://scenes/entities/player.tscn") as PackedScene
	for f in files:
		if not f.ends_with(".tscn"):
			continue
		var packed := load("res://scenes/world/" + f) as PackedScene
		if packed == null:
			print("SCENESWEEP %s LOAD_FAIL" % f)
			continue
		var world := packed.instantiate()
		root.add_child(world)
		var player := player_scene.instantiate()
		world.add_child(player)
		player.position = Vector2(200, 200)
		for i in range(60):
			await process_frame
		print("SCENESWEEP %s nodes=%d" % [f, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))])
		world.queue_free()
		await process_frame
		await process_frame
	print("SCENESWEEP done")
	quit()
