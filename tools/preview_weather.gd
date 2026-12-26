extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var gs=root.get_node("GameState")
	root.get_node("AudioManager").set("_server_audio_disabled",true)
	var dir="res://tools/_preview/weather/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	FileAccess.open(dir+".gdignore",FileAccess.WRITE)
	for shot in [["tiny_city","heavy_snow",190,134],["windmill_market","thunderstorm",302,195],
			["cottage_yard","heavy_snow",258,191],["station_path","rainy",167,191],["tiny_city","rainy",237,206],["stream_valley","light_snow",303,187],["cottage_yard","rainy",344,190]]:
		gs.reset_new_game("小雨","girl","spring",shot[1])
		gs.set_flag("intro_seen")
		gs.set_clock(605)
		var map=load("res://scenes/world/"+shot[0]+".tscn").instantiate()
		root.add_child(map)
		current_scene=map
		var player=map.get_node("YSortRoot/Player")
		player.global_position=Vector2(shot[2],shot[3])
		player.camera.reset_smoothing()
		map._hud.hide()
		if shot[0]=="cottage_yard" and shot[1]=="heavy_snow":
			Input.action_press("move_right")
			await create_timer(1.35).timeout
			Input.action_release("move_right")
		await create_timer(1.0).timeout
		await RenderingServer.frame_post_draw
		var result=root.get_texture().get_image().save_png(dir+shot[0]+("_rain" if shot[0] in ["cottage_yard","tiny_city"] and shot[1]=="rainy" else "")+".png")
		if result!=OK:
			quit(1)
			return
		print("SHOT ",shot[0]," ",gs.current_weather)
		current_scene=null
		map.queue_free()
		await process_frame
	quit()
