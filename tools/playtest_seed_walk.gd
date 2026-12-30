extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var gs = root.get_node("GameState")
	var sm = root.get_node("SceneManager")
	root.get_node("AudioManager").set("_server_audio_disabled", true)
	for trial in 3:
		gs.reset_new_game("清晨", "girl", "spring", "sunny")
		gs.set_flag("intro_seen")
		gs.pending_spawn_name = "FromInterior"
		var yard = load(sm.SCENES.cottage_yard.path).instantiate()
		root.add_child(yard)
		current_scene = yard
		await physics_frame
		await physics_frame
		var actor = yard.get_node("YSortRoot/Player")
		var steps := 0
		var fade := 0
		var reached := false
		for frame in 1500:
			await physics_frame
			if sm.is_transitioning or not current_scene:
				fade += 1
				Input.action_release("move_down")
				continue
			actor = current_scene.get_node("YSortRoot/Player")
			var action := "move_down"
			if gs.current_scene_id == "windmill_market":
				if actor._active_target == current_scene.get_node("YSortRoot/MarketSeedShop"):
					reached = true
					break
				if actor.position.y < 576:
					action = "move_left" if actor.position.x > 766 else "move_down"
				else:
					action = "move_right"
			for key in ["move_down", "move_left", "move_right"]:
				if key == action:
					Input.action_press(key)
				else:
					Input.action_release(key)
			steps += 1
		for key in ["move_down", "move_left", "move_right"]:
			Input.action_release(key)
		var elapsed := steps / float(Engine.physics_ticks_per_second)
		if actor.get_slide_collision_count():
			print("BLOCKED ", actor.get_slide_collision(0).get_collider().get_path())
		print("WALK ", trial, " ", elapsed, "s transition=", fade / float(Engine.physics_ticks_per_second), "s end=", actor.position)
		if not reached or elapsed < 10 or elapsed > 15:
			quit(1)
			return
		current_scene.queue_free()
		current_scene = null
		await process_frame
	quit(0)
