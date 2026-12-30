extends SceneTree

var errors := 0
var total := 0
var eaves := 0
var area: String

func _initialize():
	run.call_deferred()

func check(ok: bool, msg: String):
	if not ok:
		errors+=1
		push_error(area+" "+msg)

func run():
	var gs=root.get_node("GameState")
	root.get_node("AudioManager").set("_server_audio_disabled",true)
	gs.reset_new_game("天气巡检","boy","spring","sunny")
	gs.set_flag("intro_seen")
	gs.set_clock(600)
	for id in root.get_node("SceneManager").SCENES:
		area=id
		gs.set_weather("sunny",false)
		var map=load("res://scenes/world/"+id+".tscn").instantiate()
		root.add_child(map)
		current_scene=map
		var player=map.get_node("YSortRoot/Player")
		player.set_physics_process(false)
		await process_frame
		var fx=map.get_node_or_null("WeatherSurfaces")
		if map.indoor_scene:
			map.set_weather_immediate("thunderstorm")
			check(not fx,"indoor precipitation")
		else:
			check(fx.water==0 and fx.frost==0 and fx.roofs.size()>0,"dry baseline")
			total+=fx.pools.size()
			eaves+=fx.roofs.size()
			gs.set_weather("rainy",false)
			fx.update_weather(gs.current_weather,1.0)
			var umbrella=player.get_node("Umbrella")
			check(umbrella.visible and umbrella.raised==1,"open umbrella")
			for actor in map.get_node("YSortRoot").get_children():
				if actor.is_in_group("giftable_npcs") or actor.name=="CityStrollingBoy":
					check(actor.has_node("Umbrella"),"NPC "+str(actor.name))
					if actor.visible and actor.get_node("AnimatedSprite2D").visible and actor.get_node("AnimatedSprite2D").animation!="work":
						check(actor.get_node("Umbrella").visible,"NPC rain "+str(actor.name))
			player._is_performing_action=true
			fx.update_weather("rainy",0.01)
			check(not umbrella.visible,"hands free")
			player._is_performing_action=false
			fx.update_weather("rainy",0.1)
			check(umbrella.raised>0 and umbrella.raised<1,"opening")
			check(fx.water>0 and fx.water<0.68,"gradual rain")
			map.set_weather_immediate("thunderstorm")
			for pool in fx.pools:
				check(pool.visible and pool.material.get_shader_parameter("fill")==1.0,"storm")
				player.position=pool.position+pool.size*0.5
				fx.update_weather("thunderstorm",0.3)
				check(pool.get_meta("age",1)==0,"step "+str(player.position))
			gs.set_weather("sunny",false)
			fx.update_weather(gs.current_weather,1)
			check(fx.water>0 and fx.water<1,"drain")
			fx.update_weather(gs.current_weather,15)
			check(fx.water==0 and not fx.pools[0].visible,"dry")
			map.set_weather_immediate("light_snow")
			check(not umbrella.visible,"close umbrella")
			check(fx.season.get_shader_parameter("accumulation")>0,"ground")
			var thin=fx.roofs[0].depth
			map.set_weather_immediate("heavy_snow")
			for roof in fx.roofs:
				check(roof.visible and roof.depth>thin and thin>0,"snow depth")
			fx.tracks.marks.clear()
			player.position.x+=15
			fx.update_weather("heavy_snow",0.2)
			check(fx.tracks.marks.size()==2,"footsteps")
			if fx.tracks.marks.size()==2:
				check(fx.tracks.marks[0].y!=fx.tracks.marks[1].y,"left and right")
			player.position.x+=60
			fx.update_weather("heavy_snow",0.2)
			player.is_boating=true
			player.position.x+=9
			fx.update_weather("heavy_snow",0.2)
			player.is_boating=false
			check(fx.tracks.marks.size()==2,"skip teleport and boat")
			fx.update_weather("heavy_snow",15.0)
			check(fx.tracks.marks.is_empty(),"fade")
			fx.update_weather("sunny",11)
			check(not fx.roofs[0].visible,"melt")
			print(area," pools=",fx.pools.size()," roofs=",fx.roofs.size())
		current_scene=null
		map.queue_free()
		await process_frame
	print("SURFACE END pools=",total," roofs=",eaves," failures=",errors)
	quit(1 if errors else 0)
