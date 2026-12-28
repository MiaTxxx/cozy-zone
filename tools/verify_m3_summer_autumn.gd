extends SceneTree

var _passed := 0
var _failed := 0

const TEST_SAVE := "user://test_m3_summer_autumn.json"


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
		print("[PASS] ", label)
	else:
		_failed += 1
		printerr("[FAIL] ", label)


func _cleanup(path: String) -> void:
	var abs_p := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_p):
		DirAccess.remove_absolute(abs_p)


func _initialize() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	var gs := root.get_node("GameState")
	var sm := root.get_node("SaveManager")
	var dm := root.get_node("DialogueManager")
	var catalog := load("res://scripts/utils/story_event_catalog.gd")
	var story_data := load("res://scripts/utils/story_data.gd")
	var bank := load("res://scripts/utils/npc_dialogue_bank.gd")

	gs.reset_new_game("夏秋测试", "boy", "summer", "sunny")

	# 1. Catalog completeness (Ch1=17, Ch2=7, Ch3=7, total=31)
	_check(catalog.get_events_by_chapter(1).size() == 17, "Chapter 1 has 17 events")
	_check(catalog.get_events_by_chapter(2).size() == 7, "Chapter 2 has 7 Summer events")
	_check(catalog.get_events_by_chapter(3).size() == 7, "Chapter 3 has 7 Autumn events")
	_check(catalog.EVENTS.size() >= 31, "Total catalog has >= 31 events")
	var all_ok := true
	for eid in catalog.EVENTS.keys():
		var ev: Dictionary = catalog.EVENTS[eid]
		for req in (ev.get("requires", []) as Array):
			if not catalog.EVENTS.has(str(req)):
				all_ok = false
		var lookup := "spring_s03_bench_start" if str(eid) == "spring_s03_bench" else str(eid)
		var node: Dictionary = story_data.get_story(lookup)
		if node.is_empty() or (node.get("pages", []) as Array).is_empty():
			printerr("Missing story node for ", eid)
			all_ok = false
	_check(all_ok, "All 31 events have valid dependencies and non-empty StoryData nodes")

	# Complete Spring main chain prerequisites
	for sid in catalog.ORDERED_MAIN_SPRING_IDS:
		gs.advance_story_event(sid, "done", "ok", true, true)
	gs.set_public_facility("communal_table_stage", 2)

	# 2. Chapter 2 dual-branch check (drainage_first vs eaves_first) + no crop/machine destruction
	gs.current_season = "summer"
	gs.current_day = 5
	gs.inventory["rock"] = 10
	gs.inventory["wood"] = 10
	gs.farm_plots["yard_plot_carrot"] = {"crop": "carrot", "stage": 2, "growth": 0.0, "watered": true}
	var c2_01: Dictionary = story_data.get_story("summer_c2_01_storm_choice")
	dm.apply_choice_effects((c2_01["choices"] as Array)[0]) # drainage_first
	_check(str(gs.public_facilities.get("summer_first_repair", "")) == "drainage_first", "drainage_first recorded")
	_check(str(gs.public_facilities.get("summer_temp_measure", "")) == "temp_awning", "temp_awning set for drainage_first")
	_check(gs.farm_plots.has("yard_plot_carrot"), "Storm choice never destroys farm crops")
	var c2_02_d: Dictionary = story_data.get_story("summer_c2_02_second_repair")
	var c2_02_d_txt := str(((c2_02_d["pages"] as Array)[0] as Dictionary).get("text", ""))
	_check(c2_02_d_txt.contains("先护住了水沟"), "Second repair references drainage_first")

	# Verify alternate eaves_first branch copy
	gs.set_public_facility("summer_first_repair", "eaves_first")
	var c2_02_e: Dictionary = story_data.get_story("summer_c2_02_second_repair")
	var c2_02_e_txt := str(((c2_02_e["pages"] as Array)[0] as Dictionary).get("text", ""))
	_check(c2_02_e_txt.contains("先护住了屋檐"), "Second repair references eaves_first")
	gs.set_public_facility("summer_first_repair", "drainage_first")

	dm.apply_choice_effects((c2_02_e["choices"] as Array)[0])
	_check(bool(gs.public_facilities.get("summer_both_repaired", false)) and bool(gs.public_facilities.get("rain_shortcut_open", false)), "Both repairs & rain shortcut active")

	# Lantern wish & Chapter 2 completion
	gs.current_day = 11
	gs.inventory["wildflower"] = 2
	gs.total_harvests = 4
	var c2_03: Dictionary = story_data.get_story("summer_c2_03_lantern_wish")
	dm.apply_choice_effects((c2_03["choices"] as Array)[2]) # liushu
	_check(str(gs.public_facilities.get("summer_lantern_guest", "")) == "liushu", "Lantern wish guest recorded")
	dm._current_root_id = "summer_c2_04_after_rain"
	dm._current_story_id = "summer_c2_04_after_rain"
	var coins_before: int = gs.coins
	var c2_04: Dictionary = story_data.get_story("summer_c2_04_after_rain")
	dm._apply_effects_dict(c2_04)
	_check(bool(gs.public_facilities.get("chapter2_summer_completed", false)) and gs.coins == coins_before + 80, "Chapter 2 completed with reward")

	# 3. Chapter 3 flexible trial delivery & Harvest showcase
	gs.current_season = "autumn"
	gs.current_day = 16
	gs.total_shipped_gold = 550
	gs.standing_orders_completed = 1
	var c3_01: Dictionary = story_data.get_story("autumn_c3_01_trial_terms")
	dm.apply_choice_effects((c3_01["choices"] as Array)[1]) # artisan_jar
	_check(str(gs.public_facilities.get("autumn_trial_contract", "")) == "artisan_jar", "Autumn contract recorded")
	var c3_02: Dictionary = story_data.get_story("autumn_c3_02_flexible_delivery")
	var c3_02_txt := str(((c3_02["pages"] as Array)[0] as Dictionary).get("text", ""))
	_check(c3_02_txt.contains("果酱腌制品"), "Flexible delivery references chosen contract")
	dm.apply_choice_effects((c3_02["choices"] as Array)[1]) # artisan_substitute
	_check(str(gs.public_facilities.get("autumn_delivery_mode", "")) == "artisan_substitute", "artisan_substitute recorded")
	var c3_03: Dictionary = story_data.get_story("autumn_c3_03_harvest_names")
	dm.apply_choice_effects((c3_03["choices"] as Array)[0])
	var c3_04: Dictionary = story_data.get_story("autumn_c3_04_crate_names_done")
	dm._apply_effects_dict(c3_04)
	_check(bool(gs.public_facilities.get("chapter3_autumn_completed", false)) and bool(gs.public_facilities.get("seasonal_rotation_orders", false)), "Chapter 3 completed with seasonal rotation orders")

	# 4. 6 short events & A-Su afternoon rest schedule & unique reward idempotency
	for pair in [
		["short_xinger_flower_bed", "florist_trial_bed", "blue_bell"],
		["short_liushu_fish_board", "river_fish_board", "upper_bend"],
		["short_gulu_mushroom_stall", "gulu_mushroom_stall", "quiet_edge"],
		["short_aduan_copper_hammer", "aduan_repaired_hammer", "keep_old_handle"],
		["short_xiaocheng_producer_shelf", "grocer_producer_shelf", true],
		["short_asu_pickup_cubbies", "station_pickup_cubbies", "station_eaves"],
	]:
		gs.advance_story_event(pair[0], "done", "ok", true, true)
		gs.set_public_facility(pair[1], pair[2])
	gs.current_weather = "sunny"
	gs.clock_minutes = 900 # 15:00
	var asu_loc: Dictionary = gs.get_npc_current_location("city_courier")
	_check(str(asu_loc.get("scene", "")) == "station_path", "A-Su rests at station_path in afternoon after pickup cubbies")

	dm._current_root_id = "autumn_c3_03_done"
	dm._current_story_id = "autumn_c3_03_done"
	var before_soup: int = gs.get_item_count("pumpkin_soup")
	dm._apply_effects_dict({"give_item": {"id": "pumpkin_soup", "amount": 1}})
	dm._apply_effects_dict({"give_item": {"id": "pumpkin_soup", "amount": 1}})
	_check(gs.get_item_count("pumpkin_soup") == before_soup + 1, "autumn_ event reward granted only once")
	dm._current_root_id = ""
	dm._current_story_id = ""

	# 5. State-aware dialogue gating (no leak of unchosen branches)
	var leaked_eaves := false
	var leaked_defer := false
	for i in range(60):
		var ls: String = bank.get_context_daily_line("station_master", gs, i)
		var lf: String = bank.get_context_daily_line("farmer", gs, i)
		if ls.contains("先补好了旧屋檐"):
			leaked_eaves = true
		if lf.contains("宽限顺延一班货"):
			leaked_defer = true
	_check(not leaked_eaves and not leaked_defer, "Context daily dialogue never leaks unchosen Summer/Autumn branches")

	# 6. Non-blocking cross-map visuals in station_path and stream_valley
	var sp_scene := load("res://scenes/world/station_path.tscn") as PackedScene
	var sp := sp_scene.instantiate()
	root.add_child(sp)
	await process_frame
	var sp_ysort := sp.get_node_or_null("YSortRoot")
	_check(sp_ysort != null and sp_ysort.get_node_or_null("SummerDrainageChannel") != null and sp_ysort.get_node_or_null("StationPickupCubbies") != null, "station_path renders Summer drainage & A-Su pickup cubbies")
	sp.queue_free()

	var sv_scene := load("res://scenes/world/stream_valley.tscn") as PackedScene
	var sv := sv_scene.instantiate()
	root.add_child(sv)
	await process_frame
	var sv_ysort := sv.get_node_or_null("YSortRoot")
	_check(sv_ysort != null and sv_ysort.get_node_or_null("FloristTrialBed") != null and sv_ysort.get_node_or_null("RiverFishBoard") != null, "stream_valley renders Florist trial bed & River fish board")
	sv.queue_free()

	# 7. Save/load roundtrip preserves Chapter 2 & 3 state
	_cleanup(TEST_SAVE)
	_check(sm.save_game(Vector2(100, 100), TEST_SAVE), "M3 save succeeds")
	gs.reset_new_game("清零", "girl", "spring", "sunny")
	_check(not bool(gs.public_facilities.get("chapter3_autumn_completed", false)), "reset clears Chapter 3 flag")
	_check(bool(sm.load_game(TEST_SAVE).get("ok", false)), "M3 load succeeds")
	_check(bool(gs.public_facilities.get("chapter2_summer_completed", false)) and bool(gs.public_facilities.get("chapter3_autumn_completed", false)), "Chapter 2 & 3 completion restored from save")
	_check(str(gs.public_facilities.get("station_pickup_cubbies", "")) == "station_eaves", "A-Su pickup cubbies choice restored from save")
	_cleanup(TEST_SAVE)

	print("=== M3 SUMMER & AUTUMN VERIFY: passed=%d failed=%d ===" % [_passed, _failed])
	root.get_node("AudioManager").stop_all()
	await process_frame
	await process_frame
	quit(0 if _failed == 0 else 1)
