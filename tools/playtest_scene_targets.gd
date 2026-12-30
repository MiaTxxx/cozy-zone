extends SceneTree

# Use the real physics mask, facing and interaction finder to sample approach
# positions. Require a connected walking route before testing local access.
const TARGETS := {
	"station_path":["MealSlip","DepotShelf","VillagerStationMaster","CommunityCenterChest","SpringFestivalStall"],
	"stream_valley":["WaterMark","ValleyFishSpot_2","ValleyFishSpot_3","ValleyFishSpot_4","ValleyFishSpot","VillagerPainter","VillagerFlorist","AnglerNPC"],
	"cottage_yard":["FarmCow","FarmSheep","YardShippingCrate","YardMailbox","GrandmaNote","FarmPlotCarrot","FarmPlotCabbage","FarmPlotPumpkin","FarmPlotSunflower","FarmerNPC","BenchInteractable"],
	"cottage_interior":["YSortRoot/KitchenRange/Cook","WoodChair_1","WoodChair_2","DiningTable","BedRed","Wardrobe","Bookshelf"],
	"market_mill":["Flour","ExitDoor"],
	"market_bakery":["Crust","Soup","Oven","ExitDoor","TeaBook","BakeryGrandma"],
	"market_smithy":["IndoorAnvil","LoftStairs","Firebox","Quench","ShopResident","ExitDoor"],
	"market_seeds":["SeedCounter","PriceList","Nursery","ExitDoor"],
	"smith_loft":["Carving","Quilt","Apron","ExitDoor"],
	"mei_home":["FamilyTea","Album","Hearth","Resident_grandma","ExitDoor"],
	"xing_home":["FamilyTea","Album","Cardigan","Resident_florist","ExitDoor"],
	"windmill_market":["MeiDoor","XingDoor","SmithDoor","SeedsDoor","BakeryDoor","YSortRoot/MarketStall_East1/TeaCounter","MarketStall_1","MarketStall_2","MarketQuestBoard","MarketSeedShop","AutumnFestivalStall","Anvil","MarketShippingCrate","MarketBench","RoofedWell","WaterTrough","BlacksmithNPC","MarketPlotBeetroot","MarketPlotCauliflower","MarketPlotKale","MarketPlotParsnip","MarketPlotPotato","MarketPlotRadish","MarketPlotWheat"],
	"whispering_woods":["WoodsBench","GoblinNPC","LumberjackNPC","SkeletonNPC","OreVeinGold","WoodsMineChest"],
	"mine":["MineElevator"],
	"mirror_lake":["CoracleBoat","LakeFishSpot_1","LakeFishSpot_2","LakeFishSpot_3","LakeFishSpot_4","LakeFishSpot_5","LakeFishSpot_6","LakeFishSpot_7","SummerFestivalStall","LakeBench"],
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
	gs.auto_day_cycle = false
	gs.set_clock(590)
	for id in TARGETS:
		# Include temporary fixtures on the actual festival day for each map.
		gs.current_season = "spring"
		gs.current_day = 1
		gs.set_clock(1110 if id in ["mei_home","xing_home"] else 590)
		for season in gs.FESTIVALS:
			if gs.FESTIVALS[season].scene == id:
				gs.current_season = season
				gs.current_day = gs.FESTIVALS[season].day
		if id == "station_path" and "--station-upgraded" in OS.get_cmdline_user_args():
			gs.public_facilities.merge({"communal_table_stage": 2, "communal_table_fixture": "both", "summer_both_repaired": true, "station_pickup_cubbies": "pickup", "zhoubo_duty_sign_rest": true}, true)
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
		if id == "station_path" and "--station-upgraded" in OS.get_cmdline_user_args():
			targets.append("YSortRoot/StationCommunalTable/InteractTrigger")
			targets.append("YSortRoot/StationPickupCubbies/InteractTrigger")
		var seats := 0
		for seat in map.get_node("YSortRoot").get_children():
			if seat.get_script() != load("res://scripts/entities/bench_interactable.gd") or not seat.visible:
				continue
			seats += 1
			if not targets.has(str(seat.name)):
				targets.append(str(seat.name))
			q.exclude = [player.get_rid(), seat.get_rid()]
			q.transform = Transform2D(0, seat.global_position + Vector2(0, 6.4) + shape.position)
			var hit = space.intersect_shape(q, 1)
			if not hit.is_empty():
				print("BLOCKED SEAT ", id, " ", seat.name, " ", hit[0].collider.get_path())
				failures += 1
			q.exclude = [player.get_rid()]
		print("SEATS ", id, " ", seats)
		for door in map.get_node("YSortRoot").get_children():
			if door.name.begins_with("SecretDoor") or door.get("kind")=="tree":
				targets.append(door.name)
		for target_name in targets:
			var target=map.get_node_or_null(target_name) if "/" in target_name else map.find_child(target_name,true,false)
			if not target:
				print("MISSING ",id," ",target_name)
				failures+=1
				continue
			var reachable=[]
			for dir in [Vector2.UP,Vector2.LEFT,Vector2.RIGHT,Vector2.DOWN]:
				for distance in ([44,48] if target_name == "BakeryGrandma" else [16,22,11,26,29,32]):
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

