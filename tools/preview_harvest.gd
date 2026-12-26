extends SceneTree

func _initialize():
	run.call_deferred()

func shot(key):
	await create_timer(0.35).timeout
	await RenderingServer.frame_post_draw
	var folder="res://tools/_preview/harvest/"
	if root.size==Vector2i(1600,900):
		folder+="hd/"
	elif root.size.x>1280:
		folder+="wide/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	FileAccess.open(folder+".gdignore",FileAccess.WRITE)
	var frame = root.get_texture().get_image()
	print("SHOT ",key," ",frame.save_png(folder+key+".png"))
	if key=="hud" or key=="night":
		frame.get_region(Rect2i(0,0,frame.get_width(),roundi(258 * frame.get_height() / 720.0))).save_png(folder+"status_"+key+".png")
		frame.get_region(Rect2i((frame.get_width()-824)/2,frame.get_height()-108,824,108)).save_png(folder+"belt_"+key+".png")

func run():
	var gs=root.get_node("GameState")
	root.get_node("AudioManager").set("_server_audio_disabled",true)
	var title=load("res://scenes/ui/title_screen.tscn").instantiate()
	root.add_child(title)
	current_scene=title
	await shot("title")
	title.open_creation_modal()
	await shot("new")
	title.close_creation_modal()
	title._open_settings_modal()
	await shot("settings")
	title._close_settings_modal()
	title.open_multiplayer_modal()
	await shot("join")
	title._close_multiplayer_modal()
	current_scene=null
	title.queue_free()
	await process_frame
	gs.reset_new_game("春禾","girl","spring","sunny",true)
	gs.set_flag("intro_seen")
	gs.set_clock(600)
	var map=load("res://scenes/world/cottage_yard.tscn").instantiate()
	root.add_child(map)
	current_scene=map
	var hero=map.get_node("YSortRoot/Player")
	hero.global_position=Vector2(331,162)
	hero.camera.reset_smoothing()
	gs.spend_energy(90)
	await create_timer(2.5).timeout
	await shot("hud")
	gs.add_item("apple_berry",4)
	gs.add_item("mushroom_stew",1)
	map._backpack_modal.open_modal()
	map._backpack_modal._on_slot_selected("honey_pastry",true)
	await shot("bag")
	map._backpack_modal.close_modal()
	map.set_weather_immediate("heavy_snow")
	gs.fullness=15
	await shot("snow")
	gs.set_hotbar_slot(0,"honey_pastry")
	gs.set_hotbar_slot(1,"apple_berry")
	gs.set_hotbar_slot(2,"mushroom_stew")
	gs.set_active_tool("water")
	gs.set_clock(1290)
	map.set_weather_immediate("rainy")
	await create_timer(2.5).timeout
	await shot("night")
	map.queue_free()
	await process_frame
	quit()

