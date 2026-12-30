extends SceneTree

var failures := 0
var gs: Node


func _initialize() -> void:
	_run.call_deferred()


func check(ok: bool, text: String) -> void:
	if not ok:
		failures += 1
		push_error(text)


func _world(id: String) -> Node2D:
	var map: Node2D = load("res://scenes/world/%s.tscn" % id).instantiate()
	root.add_child(map)
	current_scene = map
	for portal in map.get_node("Portals").get_children():
		portal.set_deferred("monitoring",false)
	for i in 5:
		await physics_frame
	root.get_node("DialogueManager").force_close()
	map.get_node("YSortRoot/Player").set_physics_process(false)
	return map


func _close(map: Node) -> void:
	current_scene = null
	map.queue_free()
	await process_frame


func _select(actor: CharacterBody2D, target: Node2D, positions: Array) -> bool:
	for pos: Vector2 in positions:
		actor.position = pos
		actor._update_facing(pos.direction_to(target.position))
		actor._update_finder_position()
		for i in 3:
			await physics_frame
		actor._refresh_interactable()
		if actor._active_target == target:
			return true
	return false


func _rocks(map: Node2D) -> Dictionary:
	var result := {}
	for node in map.get_node("YSortRoot").get_children():
		if str(node.name).begins_with("MineRock_"):
			result[node.node_id] = node.position
		if node is CharacterBody2D:
			node.set_physics_process(false)
	return result


func _run() -> void:
	gs = root.get_node("GameState")
	root.get_node("AudioManager").set("_server_audio_disabled",true)
	gs.reset_new_game("布置回归","girl","spring","sunny")
	gs.set_flag("intro_seen")
	gs.auto_day_cycle = false
	var house := await _world("cottage_interior")
	var actor: CharacterBody2D = house.get_node("YSortRoot/Player")
	var bed := house.get_node("YSortRoot/BedRed") as Node2D
	check(await _select(actor,bed,[bed.position+Vector2(20,0),bed.position+Vector2(0,20)]),"new bed remains reachable and selectable")
	bed.interact(actor)
	check(actor.is_lying_in_bed,"new bed keeps lying interaction")
	root.get_node("DialogueManager").force_close()
	actor.exit_seat(true)
	check(not actor.is_lying_in_bed and actor.collision_mask != 0,"bed exit restores movement")
	var stove := house.get_node("YSortRoot/KitchenRange") as StaticBody2D
	check(stove.has_node("FurnitureArt") and stove.get_child(1) is CollisionShape2D, "solid, visible stove")
	var cook := stove.get_node("Cook") as Area2D
	check(await _select(actor, cook, [stove.position + Vector2(0, 16)]), "stove is selectable from the floor")
	cook.interact(actor)
	var pot := house.get_node_or_null("CookingPot")
	check(pot != null and pot.visible, "stove opens the original cooking interface")
	if pot != null:
		pot._close()
	await _close(house)
	gs.use_saved_pos = true
	gs.pending_saved_pos = Vector2(110,74)
	house = await _world("cottage_interior")
	actor = house.get_node("YSortRoot/Player")
	var query := PhysicsShapeQueryParameters2D.new()
	var shape := actor.get_node("CollisionShape2D") as CollisionShape2D
	query.shape = shape.shape
	query.transform = Transform2D(0,actor.position+shape.position)
	query.collision_mask = 1
	query.exclude = [actor.get_rid()]
	check(actor.get_world_2d().direct_space_state.intersect_shape(query,1).is_empty(),"old bed-edge landing recovers outside new furniture")
	await _close(house)
	var city := await _world("tiny_city")
	actor = city.get_node("YSortRoot/Player")
	for index in [12,13,3,14]:
		var door := city.get_node("YSortRoot/SecretDoor%d" % index) as Node2D
		check(await _select(actor,door,[door.position+Vector2(0,20),door.position+Vector2(0,26)]),"city facade door %d selects correct room" % index)
		actor.position = door.position+Vector2(0,22)
		actor.move_and_collide(Vector2(0,-55))
		check(actor.position.y > door.position.y-6,"city shop facade is solid")
	await _close(city)
	var lake := await _world("mirror_lake")
	var boat := lake.get_node("YSortRoot/CoracleBoat")
	var bounds: Rect2 = boat.water_bounds
	for point in [bounds.position,bounds.end,Vector2(bounds.position.x,bounds.end.y),Vector2(bounds.end.x,bounds.position.y)]:
		check(Geometry2D.is_point_in_polygon(point,preload("res://scripts/world/district_composition.gd").lake_shapes()[0]),"shore contains every legacy rowing corner")
	var space := lake.get_world_2d().direct_space_state
	for row in [[Vector2(920,568),false],[Vector2(920,552),true],[Vector2(920,600),true],[Vector2(272,620),false],[Vector2(200,620),true],[Vector2(1200,750),true],[Vector2(690,482),false]]:
		var point := PhysicsPointQueryParameters2D.new()
		point.position = row[0]
		point.collision_mask = 1
		var wet := false
		for hit in space.intersect_point(point):
			wet = wet or hit.collider == lake.get_node("LakeWaterCollision")
		check(wet == row[1],"shore collision matches water or deck at %s" % row[0])
	await _close(lake)
	var market := await _world("windmill_market")
	actor = market.get_node("YSortRoot/Player")
	actor.position = Vector2(400,236)
	check(actor._detect_surface()=="dirt","new route uses dirt footsteps")
	actor.position = Vector2(850,560)
	check(actor._detect_surface()=="wood_stone","new square uses stone footsteps")
	gs.current_season = "winter"
	actor.position = Vector2(400,236)
	check(actor._detect_surface()=="snow","winter road uses snow footsteps")
	await _close(market)
	var sm := root.get_node("SaveManager")
	for floor_number in [1,16,31,999]:
		gs.reset_new_game("矿层旧档","boy","autumn","rainy")
		gs.set_flag("intro_seen")
		gs.mine_floor = floor_number
		gs.auto_day_cycle = false
		var mine := await _world("mine")
		var before := _rocks(mine)
		var broken: String = before.keys()[1]
		gs.set_gather_cooldown(broken,9999.0)
		if floor_number < 999:
			gs.mine_ladders[floor_number] = before[broken]
		var path := "user://mine-layout-legacy-%d.json" % floor_number
		check(sm.save_game(mine.get_node("YSortRoot/Player").position,path),"save mined floor")
		await _close(mine)
		check(sm.load_game(path).get("ok",false),"load mined floor")
		mine = await _world("mine")
		var after := _rocks(mine)
		check(not after.has(broken),"mined rock stays absent on floor %d" % floor_number)
		before.erase(broken)
		check(before == after,"remaining rock IDs and positions stay stable on floor %d" % floor_number)
		check(mine._ladder_spawned == (floor_number < 999),"saved ladder and deepest floor rule on floor %d" % floor_number)
		var door := mine.get_node("YSortRoot/SecretDoor8") as Node2D
		check(await _select(mine.get_node("YSortRoot/Player"),door,[Vector2(508,158),Vector2(508,164)]),"echo cave is reachable below new supports")
		await _close(mine)
	print("District polish checks failures=",failures)
	quit(int(failures > 0))
