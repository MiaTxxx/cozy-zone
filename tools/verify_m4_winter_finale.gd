extends SceneTree

var _passed := 0
var _failed := 0

const TEST_SAVE := "user://test_m4_winter_finale.json"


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

	gs.reset_new_game("冬季终章测试", "girl", "winter", "light_snow")

	# 1. Catalog completeness (Ch1=17, Ch2=7, Ch3=7, Ch4=6, total=37, 11 short events)
	_check(catalog.get_events_by_chapter(1).size() == 17, "Chapter 1 has 17 events")
	_check(catalog.get_events_by_chapter(2).size() == 7, "Chapter 2 has 7 events")
	_check(catalog.get_events_by_chapter(3).size() == 7, "Chapter 3 has 7 events")
	_check(catalog.get_events_by_chapter(4).size() == 6, "Chapter 4 has 6 Winter events")
	_check(catalog.EVENTS.size() == 37, "Total catalog has 37 standalone events across all 4 seasons")
	_check(catalog.SHORT_EVENT_IDS.size() == 11, "All 11 supporting neighbors have short events")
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
	_check(all_ok, "All 37 events have valid dependencies and non-empty StoryData nodes")

	# Complete prerequisite main chain (Ch1-Ch3)
	for eid in catalog.ORDERED_MAIN_SPRING_IDS:
		gs.advance_story_event(eid, "done", "ok", true, true)
	for eid in catalog.ORDERED_MAIN_SUMMER_IDS:
		gs.advance_story_event(eid, "done", "ok", true, true)
	for eid in catalog.ORDERED_MAIN_AUTUMN_IDS:
		gs.advance_story_event(eid, "done", "ok", true, true)
	gs.set_public_facility("station_bench_style", "wood_repair")
	gs.set_public_facility("communal_table_stage", 2)
	gs.set_public_facility("communal_table_fixture", "tea_corner")
	gs.set_public_facility("summer_first_repair", "drainage_first")
	gs.set_public_facility("autumn_delivery_mode", "artisan_substitute")

	# 2. Chapter 4 progression & Zhou Bo tea-dayoff callback
	var c4_01: Dictionary = story_data.get_story("winter_c4_01_shuttle_prep")
	dm.apply_choice_effects((c4_01["choices"] as Array)[0]) # check_parts_aduan
	_check(str(gs.public_facilities.get("winter_shuttle_prep", "")) == "check_parts_aduan", "winter_shuttle_prep recorded")

	# Without arc_zhoubo_3_dayoff: shift trust still works
	var c4_02_no_tea: Dictionary = story_data.get_story("winter_c4_02_shift_trust")
	var txt_no_tea := str(((c4_02_no_tea["pages"] as Array)[0] as Dictionary).get("text", ""))
	_check(not txt_no_tea.contains("去溪流花谷喝了一下午茶"), "shift_trust omits tea callback when arc 3 skipped")
	# With arc_zhoubo_3_dayoff: recalls tea trust
	gs.set_public_facility("zhoubo_dayoff_active", true)
	var c4_02_tea: Dictionary = story_data.get_story("winter_c4_02_shift_trust")
	var txt_tea := str(((c4_02_tea["pages"] as Array)[0] as Dictionary).get("text", ""))
	_check(txt_tea.contains("去溪流花谷喝了一下午茶"), "shift_trust recalls Zhou Bo tea trust when arc 3 completed")
	dm.apply_choice_effects((c4_02_tea["choices"] as Array)[0])
	_check(bool(gs.public_facilities.get("zhoubo_duty_sign_rest", false)), "Zhou Bo duty sign flipped to rest side")

	# Starlight sendoff single-claim idempotency
	gs.current_season = "winter"
	gs.current_day = 10
	gs.inventory["hot_cocoa"] = 1
	var c4_03: Dictionary = story_data.get_story("winter_c4_03_starlight_sendoff")
	dm.apply_choice_effects((c4_03["choices"] as Array)[1])
	dm._current_root_id = "winter_c4_03_done"
	dm._current_story_id = "winter_c4_03_done"
	var before_cocoa: int = gs.get_item_count("hot_cocoa")
	dm._apply_effects_dict({"give_item": {"id": "hot_cocoa", "amount": 1}})
	dm._apply_effects_dict({"give_item": {"id": "hot_cocoa", "amount": 1}})
	_check(gs.get_item_count("hot_cocoa") == before_cocoa + 1, "winter_ event reward granted only once")
	dm._current_root_id = ""
	dm._current_story_id = ""

	# Trial train finale (unmarried, incomplete bundles still completes cleanly!)
	gs.companion_married = false
	gs.bundles_completed.clear()
	var c4_04: Dictionary = story_data.get_story("winter_c4_04_trial_train_finale")
	dm.apply_choice_effects((c4_04["choices"] as Array)[0]) # ride_along
	_check(bool(gs.public_facilities.get("chapter4_winter_completed", false)) and bool(gs.public_facilities.get("trial_train_running", false)) and bool(gs.public_facilities.get("year_epilogue_photo", false)), "Chapter 4 finale completes without forcing marriage or all bundles")

	# 3. Four Seasons Journal summary
	var summary: Dictionary = catalog.get_year_journal_summary(gs)
	_check(bool(summary.get("finale_done", false)) and int(summary.get("completed_chapters", 0)) == 4, "Journal summary reports 4 completed chapters")
	_check((summary.get("highlights", []) as Array).size() >= 5, "Journal summary lists real player choices")

	# 4. Last 2 short events & Kaka communal meal schedule
	gs.advance_story_event("short_kaka_safety_signs", "done", "neat_font", true, true)
	gs.set_public_facility("mine_safety_signs", "neat_font")
	gs.advance_story_event("short_baituan_beginner_slope", "done", "warm_soup_hut", true, true)
	gs.set_public_facility("ski_beginner_slope", "warm_soup_hut")
	gs.current_weather = "sunny"
	gs.clock_minutes = 1080 # 18:00
	var sk_loc: Dictionary = gs.get_npc_current_location("skeleton")
	_check(str(sk_loc.get("scene", "")) == "station_path", "Kaka visits station_path for evening communal meal after safety signs")

	# 5. State-aware dialogue gating (no leak of unchosen ride_along vs stay_greet_next)
	var leaked_stay := false
	for i in range(60):
		var ln: String = bank.get_context_daily_line("station_master", gs, i)
		if ln.contains("留在站台迎接下一位到站的人"):
			leaked_stay = true
	_check(not leaked_stay, "Context daily dialogue never leaks unchosen finale branch")

	# 6. Cross-map non-blocking visual markers
	for pair in [
		["res://scenes/world/station_path.tscn", ["ZhouboDutySignRest", "TrialTrainBanner"]],
		["res://scenes/world/whispering_woods.tscn", ["MineSafetySigns"]],
		["res://scenes/world/tiny_ski.tscn", ["SkiBeginnerSlopeRest"]],
	]:
		var ps := load(str(pair[0])) as PackedScene
		var inst := ps.instantiate()
		root.add_child(inst)
		await process_frame
		var ysort := inst.get_node_or_null("YSortRoot")
		for n_name in (pair[1] as Array):
			_check(ysort != null and ysort.get_node_or_null(str(n_name)) != null, "%s renders %s" % [str(pair[0]).get_file(), str(n_name)])
		inst.queue_free()

	# 7. Save/load roundtrip preserves Chapter 4 finale & epilogue photo
	_cleanup(TEST_SAVE)
	_check(sm.save_game(Vector2(100, 100), TEST_SAVE), "M4 save succeeds")
	gs.reset_new_game("清零", "boy", "spring", "sunny")
	_check(not bool(gs.public_facilities.get("year_epilogue_photo", false)), "reset clears year_epilogue_photo")
	_check(bool(sm.load_game(TEST_SAVE).get("ok", false)), "M4 load succeeds")
	_check(bool(gs.public_facilities.get("chapter4_winter_completed", false)) and bool(gs.public_facilities.get("year_epilogue_photo", false)), "Chapter 4 finale and epilogue photo restored")
	_cleanup(TEST_SAVE)

	print("=== M4 WINTER FINALE VERIFY: passed=%d failed=%d ===" % [_passed, _failed])
	root.get_node("AudioManager").stop_all()
	await process_frame
	await process_frame
	quit(0 if _failed == 0 else 1)
