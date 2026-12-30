extends SceneTree

# A real Godot client. Local JSON files only coordinate the test barrier;
# avatars, plots and scene/farm snapshots use the production WebSocket path.
var nm: Node
var gs: Node
var folder := ""
var role := ""
var uid := ""
var token := ""
var host := ""
var connected := false
var last_seq := -1
var failures: Array[String] = []
var swings: Array[String] = []


func _on_swing(peer_id: int, tool: String, _facing: Vector2) -> void:
	# Run after the map's signal handler so we verify the rendered action too.
	var remote = current_scene._remote_players.get(peer_id)
	if remote == null or not remote._motion.visible or remote._motion.tool_id != tool:
		failures.append("remote avatar did not play " + tool)
		return
	swings.append(tool)


func _initialize() -> void:
	_run.call_deferred()


func _arg(key: String) -> String:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--" + key + "="):
			return arg.get_slice("=",1)
	return ""


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _snapshot() -> Dictionary:
	var peers: Array = []
	for peer in nm.remote_peers_in_zone.values():
		var p: Vector2 = peer.get("pos",Vector2.ZERO)
		peers.append({"uid":peer.get("player_uid",""),"x":p.x,"y":p.y})
	var count := 0
	var pos := Vector2.ZERO
	if current_scene != null and current_scene.has_node("YSortRoot/Player"):
		pos = current_scene.get_node("YSortRoot/Player").position
		count = current_scene._remote_players.size()
	return {"tea":gs.get_story_event_state("family_tea").get("choice", ""), "ribbon":gs.get_story_event_state("loft_ribbon").get("choice", ""), "planted":gs.is_story_event_completed("shop_seedling"), "taste":gs.get_story_event_state("bakery_first_taste").get("choice", ""), "connected":connected,"scene":gs.current_scene_id,"owner":gs.current_farm_owner_uid,"remote_count":count,"peers":peers,"x":pos.x,"y":pos.y,"coins":gs.coins,"inventory":gs.inventory,"plots":gs.farm_plots,"tilled":gs.tilled_plots,"fertilizers":gs.plot_fertilizers,"machines":gs.placed_machines,"flags":gs.story_flags,"failures":failures}


func _publish(seq: int) -> void:
	var path := folder.path_join("%s-%d.json" % [role,seq])
	var file := FileAccess.open(path + ".tmp",FileAccess.WRITE)
	var report := _snapshot()
	report["swings"] = swings
	file.store_string(JSON.stringify(report))
	file.close()
	DirAccess.rename_absolute(path + ".tmp",path)


func _connect() -> void:
	connected = false
	nm.connect_to_server(host,17778,"",{"player_name":"旧档"+role,"update_profile":false},{"player_uid":uid,"auth_token":token})
	for i in 150:
		if connected:
			return
		await _wait(0.1)
	failures.append("connection timeout")


func _walk_to(key: String, approach: Vector2, via: Array) -> void:
	var actor = current_scene.get_node("YSortRoot/Player")
	var target = current_scene.get_node("YSortRoot/" + key)
	for point in via + [target.position + approach]:
		for tick in 90:
			if actor.position.distance_to(point) < 0.2:
				break
			var motion: Vector2 = (point - actor.position).limit_length(2)
			actor.move_and_collide(motion)
			nm.send_player_state(actor.position, 0, 1, 0)
			await physics_frame
		if actor.position.distance_to(point) > 1:
			failures.append("walk to %s blocked at %s" % [key, actor.position])
			return
	actor._update_facing(-approach.normalized())
	actor._update_finder_position()
	for i in 4:
		await physics_frame
	actor._refresh_interactable()
	if actor._active_target != target:
		failures.append("cannot select " + key)
		return
	var event := InputEventAction.new()
	event.action = "interact"
	event.pressed = true
	actor._unhandled_input(event)


func _run() -> void:
	folder = _arg("control")
	role = _arg("role")
	uid = _arg("uid")
	token = _arg("token")
	host = _arg("host")
	nm = root.get_node("NetworkManager")
	gs = root.get_node("GameState")
	nm.connected_to_server_ok.connect(func(_welcome: Dictionary): connected = true)
	nm.connection_failed.connect(func(reason: String): failures.append(reason))
	nm.disconnected_from_server.connect(func(_reason: String): connected = false)
	nm.remote_peer_tool_swung.connect(_on_swing, CONNECT_DEFERRED)
	root.get_node("AudioManager").set("_server_audio_disabled",true)
	await _connect()
	_publish(0)
	var started := Time.get_ticks_msec()
	while Time.get_ticks_msec() - started < 300000:
		var path := folder.path_join("command.json")
		var command: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
		if command is Dictionary and int(command.get("seq",0)) > last_seq:
			var seq := int(command.seq)
			last_seq = seq
			var mine: Dictionary = command.get(role,{})
			var action := str(mine.get("action","inspect"))
			if action in ["scene", "door"]:
				if action == "scene":
					root.get_node("SceneManager").transition_to(mine.scene, mine.get("spawn", "DefaultSpawn"))
				else:
					var via: Array = {
					"MeiDoor": [Vector2(353, 380), Vector2(472, 375)],
					"BakeryDoor": [Vector2(856, 506)],
					"SmithDoor": [Vector2(826, 507), Vector2(760, 513), Vector2(760, 426)],
					"SeedsDoor": [Vector2(760, 426), Vector2(760, 523), Vector2(760, 591), Vector2(826, 591)]
					}.get(mine.key, [])
					var offset := Vector2(0, -15) if mine.key == "ExitDoor" else Vector2(0, 16)
					await _walk_to(mine.key, offset, via)
				for i in 200:
					await _wait(0.1)
					if not root.get_node("SceneManager").is_transitioning and current_scene != null and gs.current_scene_id == mine.scene:
						break
				if current_scene == null or gs.current_scene_id != mine.scene:
					failures.append("scene transition failed " + mine.scene)
				else:
					current_scene.get_node("YSortRoot/Player").set_physics_process(false)
			elif action == "tea":
				await _walk_to("FamilyTea", Vector2(0, 16), [])
				var dialogue = root.get_node("DialogueManager")
				if dialogue._current_story_id != "family_tea":
					failures.append("family supper not available at %s" % gs.clock_minutes)
				else:
					for i in 2:
						dialogue._on_box_advance_requested()
					dialogue._on_box_choice_selected(0 if role == "A" else 1)
					for i in 2:
						dialogue._on_box_advance_requested()
					await _wait(0.4)
			elif action == "ribbon":
				await _walk_to("Carving", Vector2(0, 16), [])
				var dialogue = root.get_node("DialogueManager")
				dialogue._on_box_advance_requested()
				dialogue._on_box_choice_selected(0 if role == "A" else 1)
				dialogue._on_box_advance_requested()
				await _wait(0.4)
			elif action == "plant":
				await _walk_to("Nursery", Vector2(0, 16), [])
				root.get_node("DialogueManager").force_close()
				await _wait(0.4)
			elif action == "taste":
				await _walk_to("Crust" if role == "A" else "Soup", Vector2(0, 16), [])
				root.get_node("DialogueManager").force_close()
				await _wait(0.3)
			elif action == "move":
				var actor = current_scene.get_node("YSortRoot/Player")
				var before: Vector2 = actor.position
				for i in 12:
					actor.move_and_collide(Vector2(0,1))
					nm.send_player_state(actor.position,0,1,0)
					await _wait(0.04)
				if actor.position.distance_to(before) < 6:
					failures.append("blocked spawn movement " + gs.current_scene_id)
			elif action == "visit":
				nm.send_visit_farm(mine.owner,mine.get("scene","cottage_yard"))
				for i in 200:
					await _wait(0.1)
					if gs.current_farm_owner_uid == mine.owner and gs.current_scene_id == mine.get("scene","cottage_yard") and not root.get_node("SceneManager").is_transitioning:
						break
				if gs.current_farm_owner_uid != mine.owner:
					failures.append("farm visit failed")
			elif action == "water":
				current_scene.get_node("YSortRoot/Player").play_tool_action("water")
				nm.send_private_farm_action(mine.owner,"yard_plot_carrot","")
			elif action == "disconnect":
				nm.disconnect_from_server()
				connected = false
			elif action == "reconnect":
				await _connect()
			elif action == "quit":
				nm.disconnect_from_server()
				_publish(seq)
				quit(int(not failures.is_empty()))
				return
			await _wait(0.6)
			_publish(seq)
		await _wait(0.05)
	quit(2)
