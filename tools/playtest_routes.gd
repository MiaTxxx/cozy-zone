extends SceneTree

# -- 0 repeats until stopped. Use portal destinations and actual spawn markers
# without fades or autosaves. Interactions call game logic, not walking input.
const ROUTE := ["station_path","stream_valley","windmill_market","cottage_yard","cottage_interior",
	"cottage_yard","windmill_market","mirror_lake","stream_valley","station_path",
	"tiny_city","windmill_market","cottage_yard","windmill_market","starlight_hill","tiny_ski",
	"whispering_woods","mine","whispering_woods","mine","whispering_woods","station_path"]
var gs
var dm
var player
var world
var cycle := 0
var failures := 0
var completed := 0
var ladder_pos: Vector2
var maps := {}

func _initialize():
	run.call_deferred()

func check(ok: bool, label: String):
	if not ok:
		failures += 1
		push_error("Route %d %s %s" % [cycle,world.name,label])

func at(id: String):
	var node = world.get_node("YSortRoot/"+id)
	player.global_position=node.global_position+Vector2(0,18)
	return node

func gift(id: String):
	var npc=at(id)
	gs.add_item("wildflower",1)
	var score=gs.get_npc_friendship(npc.get_npc_id())
	check(npc.receive_gift().get("ok",false),"gift "+id)
	check(gs.get_npc_friendship(npc.get_npc_id())>score,"friendship "+id)
	check(not npc.receive_gift().get("ok",false),"duplicate gift")

func break_rock(rock):
	var count=gs.get_item_count(rock.reward_item)
	for i in rock.max_hits:
		if gs.get_gather_cooldown(rock.node_id)>0:
			break
		rock.apply_tool_hit(player,"pickaxe")
	check(gs.get_item_count(rock.reward_item)>count,"loot "+rock.name)

func visit(id: String, repeat_visit: bool) -> bool:
	match id:
		"station_path":
			if not repeat_visit:
				gs.generate_daily_quests()
				for q in gs.available_quests.duplicate():
					if q.type in ["mine","gift"]:
						check(gs.accept_quest(q.id),"accept "+q.id)
				gift("VillagerStationMaster")
		"stream_valley":
			if not repeat_visit:
				gift("VillagerFlorist")
		"cottage_yard":
			if not repeat_visit:
				var bed=at("FarmPlotCarrot")
				gs.add_item("carrot_seed",1)
				bed.interact(player)
				bed.interact(player)
				check(gs.get_farm_plot(bed.plot_id).get("watered",false),"water")
			else:
				var plot=at("FarmPlotCarrot")
				check(gs.get_farm_plot(plot.plot_id).get("watered",false),"plot lost on return")
		"cottage_interior":
			for name in ["WoodChair_1","WoodChair_2"]:
				at(name).interact(player)
				check(player.is_sitting,name)
				player.exit_seat(true)
				check(not player.is_sitting,"stand")
		"windmill_market":
			if not dm.is_active and not gs.get_flag("route_market_visited",false):
				gs.set_flag("route_market_visited",true)
				at("MarketStall_1").interact(player)
				var pot=world.get_node_or_null("CookingPot")
				check(pot!=null and pot.visible,"bakery")
				if pot:
					pot._close()
				var fish=at("MarketStall_2")
				gs.add_item("fish",2)
				check(fish._catch_tip().contains("再带"),"missing wheat hint")
				gs.add_item("wheat",1)
				check(fish._catch_tip().contains("备齐"),"complete order hint")
				check(fish._catch_quote().ends_with("20 G"),"fish quote")
				fish.interact(player)
				check(dm.is_active,"fish market dialogue")
				dm.force_close()
				check(gs.get_item_count("fish")==2,"quote sold catch")
				var stock=gs.get_seed_shop_stock()[0]
				var money=gs.coins
				check(gs.buy_seed(stock.seed_id,stock.price) and gs.coins==money-stock.price,"seed price")
			elif gs.get_flag("route_delivered",false):
				check(at("MarketStall_2")._catch_tip().contains("已交单"),"delivery hint stale")
		"mirror_lake":
			var boat=at("CoracleBoat")
			boat.interact(player)
			check(player.is_boating,"board")
			player.global_position=boat.dock_pos
			boat.interact(player)
			check(not player.is_boating and boat.sprite.visible,"dock")
		"tiny_city":
			gift("CityCourierNPC")
			# Gifts may consume inventory, so top up the order ingredients as needed.
			for item in ["wheat","fish"]:
				if gs.get_item_count(item)==0:
					gs.add_item(item,1)
			var wheat=gs.get_item_count("wheat")
			var fish=gs.get_item_count("fish")
			var coins=gs.coins
			var courier=at("CityCourierNPC")
			courier.interact(player)
			var selected=false
			for index in dm._page_choices.size():
				if dm._page_choices[index].text.contains("鲜食单"):
					dm._on_box_choice_selected(index)
					selected=true
					break
			gs.set_flag("route_delivered",true)
			check(selected and gs.coins==coins+35,"delivery reward")
			check(gs.get_item_count("wheat")==wheat-1 and gs.get_item_count("fish")==fish-1,"delivery cost")
			dm.force_close()
			gs.add_item("wheat",1)
			gs.add_item("fish",1)
			courier.interact(player)
			check(dm._page_choices.size()==1 and not dm._page_choices[0].has("add_coins"),"duplicate delivery")
			dm.force_close()
		"starlight_hill":
			break_rock(at("HillCrystalVein"))
		"tiny_ski":
			var ski=at("SkiSlalomController")
			var money=gs.coins
			for trial in 2:
				ski.start_race(player)
				for gate in ski._gate_centers:
					player.global_position=gate
					ski._process(1.0)
				player.global_position.y=ski.finish_y
				ski._process(1.0)
				check(not ski.race_active and ski.gates_passed==ski._gate_centers.size(),"gates")
				check(gs.coins==money+18,"daily ski payout")
		"whispering_woods":
			var chest=at("WoodsMineChest")
			var money=gs.coins
			chest.interact(player)
			check(gs.coins==money+(0 if repeat_visit else 25),"chest payout")
		"mine":
			if not repeat_visit:
				for node in world.get_node("YSortRoot").get_children():
					if node.name.begins_with("MineRock_"):
						break_rock(at(node.name))
						if world._ladder_spawned:
							break
			var ladder=world.get_node_or_null("YSortRoot/MineLadder")
			check(ladder!=null,"ladder missing")
			if ladder:
				if repeat_visit:
					check(ladder.position==ladder_pos,"ladder moved")
				else:
					ladder_pos=ladder.position

	return true

func run():
	gs=root.get_node("GameState")
	dm=root.get_node("DialogueManager")
	var args=OS.get_cmdline_user_args()
	var limit=30 if args.is_empty() else int(args[0])
	if not args.is_empty() and (not args[0].is_valid_int() or limit<0):
		quit(2)
		return
	root.get_node("AudioManager").set("_server_audio_disabled", true)
	while limit==0 or cycle<limit:
		cycle+=1
		gs.reset_new_game("环游","girl" if cycle%2 else "boy","spring","sunny")
		gs.set_clock(590)
		gs.set_flag("intro_seen")
		var seen={}
		var spawn="DefaultSpawn"
		for i in ROUTE.size():
			var id=ROUTE[i]
			if id=="mine":
				gs.enter_mine_floor(1+(cycle-1)%30)
			gs.pending_spawn_name=spawn
			if not maps.has(id):
				maps[id]=load("res://scenes/world/"+id+".tscn")
			world=maps[id].instantiate()
			root.add_child(world)
			current_scene=world
			player=world.get_node("YSortRoot/Player")
			player.set_physics_process(false)
			var next=""
			for portal in world.get_node("Portals").get_children():
				portal.set_deferred("monitoring",false)
				if i+1<ROUTE.size() and portal.target_scene_id==ROUTE[i+1]:
					next=portal.target_spawn_name
			await process_frame
			dm.force_close()
			var marker=world.get_node_or_null("Spawns/"+spawn)
			check(marker!=null and player.global_position.distance_to(marker.global_position)<1,"spawn "+spawn)
			check(visit(id,seen.has(id)),"interaction interrupted")
			seen[id]=true
			if i+1<ROUTE.size():
				check(not next.is_empty(),"portal to "+ROUTE[i+1])
				spawn=next
			current_scene=null
			world.queue_free()
			await process_frame
		for quest in gs.active_quests:
			if quest.status!="completed":
				push_error("unfinished "+quest.id)
				failures+=1
			if quest.status=="completed":
				completed+=1
		print("ROUTE ",cycle," scenes=",seen.size()," floor=",gs.mine_floor," total quests=",completed," failures=",failures)
		if failures:
			break
	print("ROUTE END cycles=",cycle," failures=",failures)
	quit(1 if failures else 0)
