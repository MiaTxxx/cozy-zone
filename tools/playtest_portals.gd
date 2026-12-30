extends SceneTree

# Walk the directed edges of the entire world graph once each. Position the
# body at each trigger, then let physics and SceneManager perform the transfer.
const TOUR := [
	"station_path", "tiny_city", "windmill_market", "cottage_yard",
	"cottage_interior", "cottage_yard", "cottage_interior", "cottage_yard",
	"windmill_market", "starlight_hill", "tiny_ski", "whispering_woods",
	"mine", "whispering_woods", "tiny_ski", "starlight_hill",
	"whispering_woods", "starlight_hill", "windmill_market", "stream_valley",
	"mirror_lake", "windmill_market", "tiny_city", "station_path",
	"whispering_woods", "station_path", "stream_valley", "windmill_market",
	"mirror_lake", "stream_valley", "station_path",
]
var used := {}
var all := {}

func _initialize():
	run.call_deferred()

func run():
	var gs=root.get_node("GameState")
	var sm=root.get_node("SceneManager")
	var dm=root.get_node("DialogueManager")
	root.get_node("AudioManager").set("_server_audio_disabled",true)
	gs.reset_new_game("路线","boy","spring","sunny")
	gs.set_flag("intro_seen")
	gs.set_clock(590)
	var first=load(sm.SCENES[TOUR[0]].path).instantiate()
	root.add_child(first)
	current_scene=first
	for i in TOUR.size()-1:
		await physics_frame
		await physics_frame
		dm.force_close()
		var world=current_scene
		var portal
		for p in world.get_node("Portals").get_children():
			var key=TOUR[i]+"/"+str(p.name)
			all[key]=true
			if not used.has(key) and p.target_scene_id==TOUR[i+1]:
				portal=p
		if not portal:
			push_error("Route missing at "+str(i))
			quit(1)
			return
		var edge=TOUR[i]+"/"+str(portal.name)
		used[edge]=true
		var spawn=portal.target_spawn_name
		var walker = world.get_node("YSortRoot/Player")
		if portal._is_home_gate():
			walker.global_position = portal.global_position + Vector2.LEFT * 27
			walker._update_facing(Vector2.RIGHT)
			walker._update_finder_position()
			await physics_frame
			await physics_frame
			walker._refresh_interactable()
			if walker._active_target != portal or sm.is_transitioning:
				push_error("Home gate should require an explicit interaction")
				quit(1)
				return
			portal.interact(walker)
		else:
			walker.global_position = portal.global_position
		var deadline=Time.get_ticks_msec()+12000
		while (is_instance_valid(world) or sm.is_transitioning or current_scene==null) and Time.get_ticks_msec()<deadline:
			await process_frame
		if not current_scene or is_instance_valid(world) or sm.is_transitioning or gs.current_scene_id!=TOUR[i+1]:
			push_error("Transfer failed "+edge)
			quit(1)
			return
		var marker=current_scene.get_node_or_null("Spawns/"+spawn)
		var player=current_scene.get_node("YSortRoot/Player")
		if not marker or player.global_position.distance_to(marker.global_position)>2 or player._is_control_blocked():
			push_error("Bad arrival "+edge+" at "+str(player.global_position)+" expected "+str(marker.global_position if marker else spawn))
			quit(1)
			return
		print("PORTAL ",edge," -> ",gs.current_scene_id," ",spawn)
	print("TOUR END ",used.size(),"/",all.size())
	quit(0 if used.size()==all.size() and used.size()==30 else 1)
