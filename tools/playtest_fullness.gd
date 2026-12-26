extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run_tests")

func check(ok: bool, note: String) -> void:
	if not ok:
		failures += 1
		push_error("ASSERT FAILED: " + note)

func run_tests() -> void:
	var gs = root.get_node("GameState")
	var saves = root.get_node("SaveManager")
	var net = root.get_node("NetworkManager")
	gs.reset_new_game("小满","female","spring","sunny",true)
	check(gs.get_item_count("honey_pastry")==3,"starter food")
	gs.eat_item("honey_pastry")
	check(gs.get_item_count("honey_pastry")==3,"avoid waste")
	gs.auto_day_cycle = true
	gs.tick_clock(gs.REAL_SECONDS_PER_CLOCK_TICK)
	check(is_equal_approx(gs.fullness,100.0-gs.HUNGER_PER_TICK),"clock")
	gs.fullness = 60
	gs.spend_energy(20.0)
	check(gs.fullness==55,"effort")
	gs.energy = gs.max_energy
	gs.eat_item("honey_pastry")
	check(gs.get_item_count("honey_pastry")==2 and gs.fullness>55,"full energy snack")
	gs.fullness = 0
	var hp: float = gs.health
	gs.spend_energy(10.0)
	check(gs.energy==gs.max_energy-12 and gs.health==hp,"mild penalty")
	gs.sleep_to_next_day()
	check(gs.fullness==60,"morning minimum")
	gs.fullness = 81.25
	gs.sleep_to_next_day()
	check(gs.fullness==81.25,"morning keeps surplus")
	var file := "user://fullness_check.json"
	check(saves.save_game(Vector2.ZERO,file),"save")
	gs.fullness = 0
	saves.load_game(file)
	check(gs.fullness==81.25 and gs.get_item_count("honey_pastry")==2,"reload")
	gs.energy = gs.max_energy
	gs.fullness = 90
	gs.add_item("apple_berry",1)
	gs.set_hotbar_slot(0,"apple_berry")
	check(gs.use_hotbar_slot(0) and gs.fullness==100 and gs.get_item_count("apple_berry")==0,"hotbar partial recovery")
	gs.fullness = 70
	check(not gs.eat_best_food().is_empty() and gs.fullness==100,"quick food")
	gs.auto_day_cycle = false
	gs.tick_clock(600.0)
	check(gs.fullness==100,"paused clock")
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(file))
	old.erase("fullness")
	var stream := FileAccess.open(file,FileAccess.WRITE)
	stream.store_string(JSON.stringify(old))
	stream.close()
	gs.fullness = 1
	saves.load_game(file)
	check(gs.fullness==100 and gs.get_item_count("honey_pastry")==2,"legacy solo save")
	for work in [false,true]:
		gs.reset_new_game("小满","female","spring","sunny",true)
		gs.auto_day_cycle = true
		for hour in 16:
			gs.tick_clock(gs.REAL_SECONDS_PER_CLOCK_TICK*6.0)
			if work:
				for hit in 5:
					gs.spend_energy(3.0)
		print("22:00 work=",work," fullness=",gs.fullness)
		check(gs.fullness==(0.0 if work else 52.0),"activity dependent day")
	var rec: Dictionary = saves.create_default_player_record("one","test")
	rec.erase("fullness")
	saves.apply_player_record_to_local(rec,false)
	check(gs.fullness==100,"legacy player")
	net.mode = 2
	rec.fullness = 15
	net.peers_by_id[21] = rec
	net.peers_by_id[22] = rec.duplicate(true)
	net._apply_player_action(21,"eat_item",{"item_id":"honey_pastry"})
	check(rec.fullness>15 and rec.inventory.honey_pastry==2,"online meal")
	check(net.peers_by_id[22].fullness==15 and net.peers_by_id[22].inventory.honey_pastry==3,"isolated records")
	net._apply_player_action(21,"effort",{"base":8})
	check(rec.energy==262 and rec.fullness==43,"online work before disconnect")
	var machine := {"scene_id":"cottage_yard","x":1288.0,"y":552.0}
	check(net._sprinkler_reaches(machine,"yard_plot_cabbage"),"nearby bed")
	check(net._sprinkler_reaches(machine,"yard_plot_carrot"),"inherited bed id")
	machine.x = 10
	check(not net._sprinkler_reaches(machine,"yard_plot_cabbage"),"distant bed")
	net.peers_by_id.clear()
	net.mode = 0
	print("END fullness checks: ",failures)
	quit(1 if failures else 0)
