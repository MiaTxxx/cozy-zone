extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var layout = load("res://scripts/world/map_composition.gd")
	for id in layout.ALL_SCENES:
		var path := "res://scenes/world/%s.tscn" % id
		var world = load(path).instantiate()
		layout.configure(world)
		var scene := PackedScene.new()
		var result := scene.pack(world)
		if result == OK:
			result = ResourceSaver.save(scene, path)
		world.free()
		if result != OK:
			push_error("Cannot save composition: " + path)
			quit(1)
			return
		print("Configured authored scene ", id)
	quit()
