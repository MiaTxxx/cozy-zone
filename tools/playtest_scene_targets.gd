extends SceneTree

# Use the real physics mask, facing and interaction finder to sample approach
# positions. Require a connected walking route before testing local access.
const TARGETS := {
	"station_path":["VillagerStationMaster","CommunityCenterChest","SpringFestivalStall"],
	"stream_valley":["ValleyFishSpot","VillagerPainter","VillagerFlorist","AnglerNPC"],
	"cottage_yard":["YardShippingCrate","YardMailbox","VillagerGrandma","FarmPlotCarrot","FarmPlotCabbage","FarmPlotPumpkin","FarmPlotSunflower","FarmerNPC","BenchInteractable"],
	"cottage_interior":["WoodChair_1","WoodChair_2","DiningTable","BedRed","Wardrobe","Bookshelf"],
	"windmill_market":["MarketStall_1","MarketStall_2","MarketQuestBoard","MarketSeedShop","AutumnFestivalStall","Anvil","MarketShippingCrate","MarketBench","RoofedWell","WaterTrough","BlacksmithNPC","MarketPlotBeetroot","MarketPlotCauliflower","MarketPlotKale","MarketPlotParsnip","MarketPlotPotato","MarketPlotRadish","MarketPlotWheat"],
	"whispering_woods":["WoodsBench","GoblinNPC","LumberjackNPC","SkeletonNPC","OreVeinGold","WoodsMineChest"],
	"mine":["MineElevator"],
	"mirror_lake":["CoracleBoat","LakeFishSpot_1","LakeFishSpot_2","LakeFishSpot_3","SummerFestivalStall","LakeBench"],
	"starlight_hill":["HillCrystalVein","HillBench","WinterFestivalStall"],
	"tiny_city":["CityGrocerNPC","CityCourierNPC","CityBench"],
	"tiny_ski":["YetiCoachNPC","SkiSummitChest","SkiBench"]
}
var failures := 0

func _initialize():
	run.call_deferred()

# Sample at less than the player's minimum body dimension. Stop the search
# at a portal so a doorway cannot act as a shortcut around a wall.
const STEP := 4

func near_path(pos: Vector2, path: Dictionary) -> bool:
	var v=pos.snapped(Vector2.ONE*STEP)
	for delta in [Vector2.ZERO,Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
		var point=v+delta*STEP
		if path.has(point) and point.distance_to(pos)<=STEP:
			return true
	return false

func in_door(map,body,pos: Vector2) -> bool:
	for portal in map.get_node("Portals").get_children():
		var size=portal.portal_size+body.shape.size
		if Rect2(portal.global_position-size/2-body.position,size).has_point(pos):
			return true
	return false

func connected_area(map,space,q,body):
	var bounds=Rect2(0,0,map.map_width_tiles*16,map.map_height_tiles*16)
	var start=map.get_node("Spawns/DefaultSpawn").global_position.snapped(Vector2.ONE*STEP)
	var path={}
	var seen={}
	var exits={}
	var reached={}
	for portal in map.get_node("Portals").get_children():
		var size=portal.portal_size+body.shape.size
		exits[portal.name]=Rect2(portal.global_position-size/2-body.position,size)
	var queue=[start]
	while not queue.is_empty():
		var pos=queue.pop_back()
		if seen.has(pos) or not bounds.has_point(pos):
			continue
		seen[pos]=true
		q.transform=Transform2D(0.0,pos+body.position)
		if not space.intersect_shape(q,1).is_empty():
			continue
		var leaving=false
		for door in exits:
			if exits[door].grow(-0.01).has_point(pos):
				reached[door]=true
				leaving=true
		if leaving:
			continue
		path[pos]=true
		for dir in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
			queue.append(pos+dir*STEP)
	for door in exits:
		if not reached.has(door):
			print("MISSING EXIT ",map.name," ",door)
			failures+=1
	for marker in map.get_node("Spawns").get_children():
		q.transform=Transform2D(0.0,marker.global_position+body.position)
		if in_door(map,body,marker.global_position) or not near_path(marker.global_position,path) or not space.intersect_shape(q,1).is_empty():
			print("MISSING SPAWN ",map.name," ",marker.name," ",marker.global_position," ",space.intersect_shape(q,1))
			failures+=1
	print("PATH ",map.name," cells=",path.size()," portals=",reached.size()," spawns=",map.get_node("Spawns").get_child_count())
	return path

func run():
	root.get_node("AudioManager").set("_server_audio_disabled", true)
	var gs = root.get_node("GameState")
	var dm = root.get_node("DialogueManager")
	gs.reset_new_game("路线巡检","boy","spring","sunny")
	gs.set_flag("intro_seen")
	gs.set_clock(590)
	for id in TARGETS:
		var map=load("res://scenes/world/"+id+".tscn").instantiate()
		root.add_child(map)
		current_scene=map
		# A probe near the mine door must not transfer the test actor to another map.
		for portal in map.get_node("Portals").get_children():
			if portal is Area2D:
				portal.set_deferred("monitoring",false)
		for i in 4:
			await physics_frame
		dm.force_close()
		var player=map.get_node("YSortRoot/Player")
		player.set_physics_process(false)
		var shape=player.get_node("CollisionShape2D")
		var q=PhysicsShapeQueryParameters2D.new()
		q.shape=shape.shape
		q.collision_mask=1
		q.exclude=[player.get_rid()]
		var space=player.get_world_2d().direct_space_state
		var path=connected_area(map,space,q,shape)
		var targets=TARGETS[id].duplicate()
		for door in map.get_node("YSortRoot").get_children():
			if door.name.begins_with("SecretDoor") or door.get("kind")=="tree":
				targets.append(door.name)
		for target_name in targets:
			var target=map.find_child(target_name,true,false)
			if not target:
				print("MISSING ",id," ",target_name)
				failures+=1
				continue
			var reachable=[]
			for dir in [Vector2.UP,Vector2.LEFT,Vector2.RIGHT,Vector2.DOWN]:
				for distance in [16,22,11,26,29,32]:
					var loc=target.global_position-dir*distance
					q.transform=Transform2D(0.0,loc+shape.position)
					if in_door(map,shape,loc) or not near_path(loc,path) or not space.intersect_shape(q,1).is_empty():
						continue
					player.global_position=loc
					player._update_facing(dir)
					player._update_finder_position()
					await physics_frame
					await physics_frame
					if not is_instance_valid(player) or not is_instance_valid(target):
						push_error("Scene changed while probing "+target_name)
						quit(2)
						return
					player._refresh_interactable()
					if player._active_target==target:
						reachable.append(player.facing_dir_name)
						break
			if reachable.is_empty():
				failures+=1
			print("ACCESS ",id," ",target_name," ",reachable)
		current_scene=null
		map.queue_free()
		await process_frame
	print("SCENE ACCESS failures=",failures)
	quit(0 if failures==0 else 1)

