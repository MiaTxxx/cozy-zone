extends SceneTree

const OUT := "res://.godot/map-check/secrets/"
var gs
var places
var failures := 0
var room
var pictures := false

func _initialize():
	run.call_deferred()

func check(ok: bool, label: String):
	if not ok:
		push_error("ROOM FAILED "+label)
		failures+=1

func shot(id: String):
	if pictures:
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png(OUT+id+".png")==OK,"capture "+id)

func press(key):
	for value in [true,false]:
		var event=InputEventKey.new()
		event.keycode=key
		event.physical_keycode=key
		event.pressed=value
		Input.parse_input_event(event)
		await process_frame

func walk(n: int):
	var goal=room.POINTS[n]
	for axis in [0,1]:
		var gap=goal[axis]-room.feet.position[axis]
		if abs(gap)<1:
			continue
		var action=("move_right" if gap>0 else "move_left") if axis==0 else ("move_down" if gap>0 else "move_up")
		Input.action_press(action)
		room._process(abs(gap)/310.0)
		Input.action_release(action)
	check(room.target==n,"walk to "+str(n))
	await press(KEY_E)

func solve(id: int):
	check(room.index==id and room.step==0,"fresh "+str(id))
	var order=places.ROOMS[id][6]
	await walk((int(order[0])+1)%3)
	check(room.step==0 and not places.stamped(id),"wrong answer "+str(id))
	for j in 3:
		if j==0:
			var tag=room.tags[int(order[j])]
			var click=InputEventMouseButton.new()
			click.button_index=MOUSE_BUTTON_LEFT
			click.position=tag.get_global_transform_with_canvas()*(tag.size*0.5)
			click.pressed=true
			root.push_input(click, true)
			await process_frame
			click.pressed=false
			root.push_input(click, true)
			await process_frame
			for k in 26:
				if room.destination<0:
					break
				room._process(0.1)
			if id==1:
				var door=room.get_parent()
				await press(KEY_ESCAPE)
				await process_frame
				await press(KEY_E)
				room=door.get_node("SecretRoom")
				check(room.step==1,"partial progress")
		else:
			await walk(int(order[j]))
		check(room.step==j+1,"step "+str(j)+" in "+str(id))
	check(places.stamped(id),"stamp "+str(id))
	await shot("stamp_"+str(id))

func run():
	pictures=DisplayServer.get_name()!="headless"
	if pictures:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
		FileAccess.open(OUT+".gdignore",FileAccess.WRITE)
	gs=root.get_node("GameState")
	places=load("res://scripts/world/secret_places.gd")
	var sm=root.get_node("SaveManager")
	root.get_node("AudioManager").set("_server_audio_disabled",true)
	gs.reset_new_game("星旅","girl","spring","sunny")
	gs.set_flag("intro_seen")
	gs.set_clock(590)
	var route=places.STOPS.duplicate()
	route.append(0)
	for id in route:
		var area="market_mill" if id == 2 else places.ROOMS[id][0]
		var world=load("res://scenes/world/"+area+".tscn").instantiate()
		root.add_child(world)
		current_scene=world
		var player=world.get_node("YSortRoot/Player")
		var door=world.get_node("YSortRoot/SecretDoor"+str(id))
		for portal in world.get_node("Portals").get_children():
			portal.set_deferred("monitoring",false)
		await physics_frame
		root.get_node("DialogueManager").force_close()
		player.global_position=door.global_position+Vector2(0,16)
		player._update_facing(Vector2.UP)
		player._update_finder_position()
		player.camera.reset_smoothing()
		await create_timer(0.23).timeout
		player._refresh_interactable()
		check(player._active_target==door,"target "+str(id))
		var home=player.global_position
		await shot("door_"+str(id))
		await press(KEY_E)
		room=door.get_node_or_null("SecretRoom")
		if not room:
			push_error("Did not enter "+str(id))
			quit(2)
			return
		check(paused and gs.has_open_modal(),"modal")
		check(room.tally.get_line_count()==1,"count wraps")
		check(room.frames==player.sprite.sprite_frames,"appearance")
		if not places.stamped(id):
			check(places.bonus(id)==-1,"premature bonus")
		await shot("room_"+str(id))
		if not places.stamped(id):
			await solve(id)
		else:
			check(room.step==3,"remember room")
		var journal=load("res://scripts/world/valley_journal.gd")
		if journal.available(id) and journal.entry(id).is_empty():
			await walk(0)
			check(journal.entry(id).get("choice") == "0", "journal " + str(id))
			check(room.story.get_line_count() <= 6, "journal overflow " + str(id))
		var bonus=places.bonus(id)
		if bonus>=0:
			await walk(1)
			check(room.index==bonus,"bonus")
			await solve(bonus)
			if bonus==places.TRAIN:
				await walk(1)
				check(not gs.get_flag("travel_star",true),"star off")
				await walk(1)
				check(gs.get_flag("travel_star",false),"star on")
			await press(KEY_ESCAPE)
			check(room.index==id,"bonus return")
		await walk(3)
		await process_frame
		check(not paused and not gs.has_open_modal() and not is_instance_valid(room),"exit")
		check(player.global_position.distance_to(home)<1,"return point")
		print("ROOM ",id," ",area," bonus=",bonus," failures=",failures)
		current_scene=null
		world.queue_free()
		await process_frame
	var file="user://room_test_"+str(Time.get_ticks_usec())+".json"
	check(sm.save_game(Vector2(128,152),file),"save")
	gs.reset_new_game("重置","boy","spring","sunny")
	check(places.count()==0,"new game clear")
	sm.load_game(file)
	check(places.count()==14 and places.stamped(places.TEA) and places.stamped(places.TRAIN),"reload collection")
	check(gs.story_events.has("valley_note_6"), "reload boat note")
	sm.delete_save(file)
	print("SECRET END stamps=",places.count()," bonus=",places.count([11,15])," failures=",failures)
	quit(1 if failures else 0)
