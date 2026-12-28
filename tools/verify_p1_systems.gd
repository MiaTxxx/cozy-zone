extends SceneTree

var _passed := 0
var _failed := 0

const TEST_SAVE := "user://test_p1_systems_save.json"
const TEST_V7 := "user://test_p1_v7_migrate.json"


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
	var cat := load("res://scripts/utils/story_event_catalog.gd")
	var vr := load("res://scripts/utils/valley_routines_service.gd")

	# 1. SAVE_VERSION == 8
	_check(int(sm.SAVE_VERSION) == 8, "SaveManager.SAVE_VERSION bumped to 8")

	# 2. Season gating (Year 1 Spring blocks Ch2/Ch3/Ch4; Year 2 unlocks all)
	gs.reset_new_game("P1测试", "boy", "spring", "sunny", false)
	for sid in cat.ORDERED_MAIN_SPRING_IDS:
		gs.advance_story_event(sid, "done", "ok", true, true)
	_check(not bool(cat.is_season_reached(2, gs)), "Year 1 Spring blocks Chapter 2")
	_check(not bool(cat.is_unlocked("summer_c2_01_storm_choice", gs)), "Summer C2_01 locked during Year 1 Spring")
	gs.current_season = "summer"
	_check(bool(cat.is_season_reached(2, gs)), "Year 1 Summer unlocks Chapter 2")
	_check(not bool(cat.is_season_reached(3, gs)), "Year 1 Summer still blocks Chapter 3")
	gs.current_year = 2
	gs.current_season = "spring"
	_check(bool(cat.is_season_reached(4, gs)), "Year 2 allows catching up any chapter")

	# 3. Gameplay-driven gates reject empty-handed & accept real progress
	gs.reset_new_game("P1门控", "girl", "spring", "sunny", false)
	var g_s02_bad: Dictionary = cat.evaluate_event_gate("spring_s02_three_plots", gs)
	_check(not bool(g_s02_bad.get("ok", false)), "S02 gate rejects 0 watered plots")
	var g_s08_bad: Dictionary = cat.evaluate_event_gate("spring_s08_table_future", gs)
	_check(not bool(g_s08_bad.get("ok", false)), "S08 gate rejects empty-handed player")
	gs.total_shipped_gold = 120
	var g_s08_ok: Dictionary = cat.evaluate_event_gate("spring_s08_table_future", gs)
	_check(bool(g_s08_ok.get("ok", false)), "S08 gate passes with 120G shipped")

	gs.current_season = "summer"
	gs.inventory["rock"] = 0
	gs.inventory["wood"] = 0
	_check(not bool((cat.evaluate_event_gate("summer_c2_01_storm_choice", gs) as Dictionary).get("ok", false)), "Summer C2_01 gate rejects 0 rock & 0 wood")
	gs.inventory["rock"] = 6
	_check(bool((cat.evaluate_event_gate("summer_c2_01_storm_choice", gs) as Dictionary).get("ok", false)), "Summer C2_01 gate passes with 6 rock")

	gs.current_season = "autumn"
	gs.total_shipped_gold = 50
	_check(not bool((cat.evaluate_event_gate("autumn_c3_01_trial_terms", gs) as Dictionary).get("ok", false)), "Autumn C3_01 gate rejects < 300G shipped")
	gs.total_shipped_gold = 350
	_check(bool((cat.evaluate_event_gate("autumn_c3_01_trial_terms", gs) as Dictionary).get("ok", false)), "Autumn C3_01 gate passes with >= 300G shipped")

	# 4. Weekly Communal Meal, Tea Corner, Seed Swap & Duty Roster
	gs.reset_new_game("日常测试", "boy", "spring", "sunny", false)
	gs.advance_story_event("spring_s05_duty_roster", "done", "veggies", true, true)
	gs.advance_story_event("spring_s06_eaves_meal", "done", "dined_together", true, true)
	gs.set_public_facility("communal_table_stage", 2)
	gs.set_public_facility("communal_table_fixture", "tea_corner")
	gs.current_day = 7 # Sunday
	gs.clock_minutes = 1080 # 18:00
	_check(bool(vr.is_communal_meal_time(gs)), "Sunday 18:00 recognized as communal meal time")
	var g_loc: Dictionary = gs.get_npc_current_location("farmer")
	_check(str(g_loc.get("scene", "")) == "station_path", "Farmer routed to station_path during Sunday communal meal")
	gs.energy = 50.0
	var zm_before: int = int(gs.npc_friendship.get("station_master", 0))
	var meal1: Dictionary = vr.join_weekly_meal(gs, false)
	_check(bool(meal1.get("ok", false)) and gs.energy >= gs.max_energy, "Joining weekly meal restores full energy")
	_check(int(gs.npc_friendship.get("station_master", 0)) == zm_before + 20, "Weekly meal grants +20 friendship")
	var meal2: Dictionary = vr.join_weekly_meal(gs, false)
	_check(not bool(meal2.get("ok", false)), "Weekly meal guarded once per week")

	# Tea corner once per day
	gs.energy = 100.0
	_check(bool((vr.use_tea_corner(gs) as Dictionary).get("ok", false)) and gs.energy == 135.0, "Tea corner grants +35 energy")
	_check(not bool((vr.use_tea_corner(gs) as Dictionary).get("ok", false)), "Tea corner guarded once per day")

	# Seed swap once per day
	gs.set_public_facility("communal_table_fixture", "seed_swap")
	gs.inventory["carrot"] = 2
	var sw1: Dictionary = vr.use_seed_swap(gs)
	_check(bool(sw1.get("ok", false)) and gs.get_item_count("carrot") == 1 and int(sw1.get("amount", 0)) == 2, "Seed swap trades 1 crop for 2 in-season seeds")
	_check(not bool((vr.use_seed_swap(gs) as Dictionary).get("ok", false)), "Seed swap guarded once per day")

	# Station duty roster
	gs.current_day = 3
	var d3: Dictionary = vr.get_today_station_duty(gs)
	_check(bool(d3.get("is_player_day", false)), "Day 3 rotates to player's station duty day")
	var coins_b: int = gs.coins
	_check(bool((vr.complete_duty_shift(gs, "tidy") as Dictionary).get("ok", false)) and gs.coins == coins_b + 35 and gs.duty_shifts_completed == 1, "Duty shift grants +35G and increments counter")
	_check(not bool((vr.complete_duty_shift(gs, "tea") as Dictionary).get("ok", false)), "Duty shift guarded once per week")

	# 5. Seasonal Standing Orders (1.35x payout, artisan substitute, 50% partial settlement)
	gs.set_public_facility("seasonal_rotation_orders", true)
	var order: Dictionary = vr.ensure_weekly_standing_order(gs)
	_check(not order.is_empty() and int(order.get("target_qty", 0)) == 3, "Weekly standing order generated")
	var want_item := str(order.get("primary_item", "carrot"))
	gs.inventory[want_item] = 1
	gs.inventory["wine"] = 1
	var coins_o: int = gs.coins
	var del1: Dictionary = vr.deliver_standing_order_item(gs, false)
	var del2: Dictionary = vr.deliver_standing_order_item(gs, true)
	_check(bool(del1.get("ok", false)) and bool(del2.get("ok", false)), "Standing order accepts primary item and artisan substitute")
	var partial: Dictionary = vr.settle_standing_order(gs)
	_check(bool(partial.get("ok", false)) and not bool(partial.get("full", true)) and gs.coins > coins_o and gs.standing_orders_completed == 1, "Standing order supports 50% partial settlement payout")

	# 6. SAVE_VERSION 8 roundtrip & v7 legacy migration
	_cleanup(TEST_SAVE)
	_check(sm.save_game(Vector2.ZERO, TEST_SAVE), "P1 v8 save succeeds")
	gs.reset_new_game("清零", "boy", "spring", "sunny", false)
	_check(bool(sm.load_game(TEST_SAVE).get("ok", false)), "P1 v8 load succeeds")
	_check(gs.duty_shifts_completed == 1 and gs.communal_meals_attended == 1 and gs.standing_orders_completed == 1 and gs.valley_reputation > 0, "All P1 counters & reputation restored from v8 save")
	_cleanup(TEST_SAVE)

	_cleanup(TEST_V7)
	var v7_data := {"version": 7, "player_name": "V7老玩家", "player_gender": "boy", "current_scene_id": "station_path", "player_pos": {"x": 100, "y": 100}, "affection": 2, "story_flags": {}, "inventory": {"carrot": 1}, "picked_flower_ids": [], "story_events": {"spring_s01_arrival": {"completed": true, "step": "done"}}, "public_facilities": {"station_sign_fixed": true}}
	var f7 := FileAccess.open(TEST_V7, FileAccess.WRITE)
	f7.store_string(JSON.stringify(v7_data))
	f7.close()
	_check(bool(sm.load_game(TEST_V7).get("ok", false)), "Legacy v7 save migrates cleanly to v8")
	_check(gs.is_story_event_completed("spring_s01_arrival") and bool(gs.public_facilities.get("station_sign_fixed", false)), "v7 story_events & public_facilities preserved")
	_cleanup(TEST_V7)

	# 7. ZERO ColorRect placeholders across ALL 5 world scenes + 4 interactive triggers!
	gs.public_facilities = {
		"station_sign_fixed": true,
		"station_bench_style": "wood_repair",
		"communal_table_stage": 2,
		"communal_table_fixture": "tea_corner",
		"mei_guest_chair": true,
		"hall_porch_repaired": true,
		"hall_shared_album": true,
		"summer_first_repair": "drainage_first",
		"summer_both_repaired": true,
		"station_pickup_cubbies": "station_eaves",
		"zhoubo_duty_sign_rest": true,
		"trial_train_running": true,
		"florist_trial_bed": "blue_bell",
		"river_fish_board": "upper_bend",
		"gulu_mushroom_stall": "quiet_edge",
		"mine_safety_signs": "big_arrow",
		"ski_beginner_slope": "warm_soup_hut",
		"aduan_repaired_hammer": "keep_old_handle",
		"autumn_harvest_showcase": "farm_and_artisan",
	}
	var checks_by_scene := {
		"res://scenes/world/station_path.tscn": ["StationCommunalTable", "HallPorchRestored", "HallSharedAlbum", "SummerRainShelter", "SummerDrainageChannel", "StationPickupCubbies", "ZhouboDutySignRest", "TrialTrainBanner"],
		"res://scenes/world/stream_valley.tscn": ["FloristTrialBed", "RiverFishBoard"],
		"res://scenes/world/whispering_woods.tscn": ["GuluMushroomStall", "MineSafetySigns"],
		"res://scenes/world/windmill_market.tscn": ["AduanHammerDisplay", "MarketProducerSign"],
		"res://scenes/world/tiny_ski.tscn": ["SkiBeginnerSlopeRest"],
	}
	var sd := load("res://scripts/utils/story_data.gd")
	var player_scene := (load("res://scenes/entities/player.tscn") as PackedScene).instantiate()
	var finder := player_scene.get_node_or_null("InteractionFinder") as Area2D
	var finder_mask: int = int(finder.collision_mask) if finder != null else 0
	player_scene.free()
	_check(finder_mask > 0, "Player InteractionFinder has non-zero collision_mask (%d)" % finder_mask)

	for spath in checks_by_scene.keys():
		var inst := (load(str(spath)) as PackedScene).instantiate()
		root.add_child(inst)
		await process_frame
		var ysort := inst.get_node_or_null("YSortRoot")
		for n_name in (checks_by_scene[spath] as Array):
			var node := ysort.get_node_or_null(str(n_name))
			_check(node is Sprite2D and (node as Sprite2D).texture != null, "%s -> %s is Sprite2D with texture" % [str(spath).get_file(), str(n_name)])
		if str(spath).ends_with("station_path.tscn"):
			var bench := ysort.get_node_or_null("StationParkBench_1")
			_check(bench != null and bench.get_node_or_null("StoryBenchPatch") is Sprite2D, "StoryBenchPatch is Sprite2D")
			var tbl := ysort.get_node_or_null("StationCommunalTable")
			_check(tbl != null and tbl.get_node_or_null("FixtureBadge") is Sprite2D and tbl.get_node_or_null("MeiGuestChair") is Sprite2D, "FixtureBadge & MeiGuestChair are Sprite2D")
			for trig_host in ["StationCommunalTable", "HallSharedAlbum", "StationPickupCubbies", "ZhouboDutySignRest"]:
				var h := ysort.get_node_or_null(trig_host)
				var tr := h.get_node_or_null("InteractTrigger") as Area2D if h != null else null
				_check(tr != null and (tr.collision_layer & finder_mask) != 0, "%s InteractTrigger layer (%d) overlaps player InteractionFinder mask (%d)" % [trig_host, tr.collision_layer if tr != null else 0, finder_mask])
		inst.queue_free()
		await process_frame

	# 8. Regression: empty-handed players are gated inside story_data.gd (not just journal text)
	gs.reset_new_game("门槛实测", "boy", "spring", "sunny", false)
	gs.advance_story_event("spring_s05_duty_roster", "done", "veggies", true, true)
	for cid in gs.get_all_crop_produce_ids():
		gs.inventory[cid] = 0
	var s06_blk: Dictionary = sd.get_story("spring_s06_eaves_meal")
	_check((s06_blk.get("choices", []) as Array).size() == 1 and str((s06_blk["choices"][0] as Dictionary).get("next_id", "")) == "", "story_data blocks spring_s06_eaves_meal empty-handed")
	gs.inventory["carrot"] = 1
	var s06_ok: Dictionary = sd.get_story("spring_s06_eaves_meal")
	_check((s06_ok.get("choices", []) as Array).size() >= 2 and (s06_ok["choices"][0] as Dictionary).has("consume_any_from"), "story_data allows spring_s06_eaves_meal with crop and consumes it")

	gs.total_shipped_gold = 0
	gs.total_cooked_dishes = 0
	gs.total_crafted_items = 0
	gs.bundles_completed.clear()
	var s08_blk: Dictionary = sd.get_story("spring_s08_table_future")
	_check((s08_blk.get("choices", []) as Array).size() == 1 and str((s08_blk["choices"][0] as Dictionary).get("next_id", "")) == "", "story_data blocks spring_s08_table_future empty-handed")
	gs.total_shipped_gold = 120
	var s08_ok: Dictionary = sd.get_story("spring_s08_table_future")
	_check((s08_ok.get("choices", []) as Array).size() == 2, "story_data allows spring_s08_table_future after 120G shipped")

	gs.current_season = "summer"
	gs.inventory["rock"] = 0
	gs.inventory["wood"] = 0
	var c21_blk: Dictionary = sd.get_story("summer_c2_01_storm_choice")
	_check((c21_blk.get("choices", []) as Array).size() == 1 and str((c21_blk["choices"][0] as Dictionary).get("next_id", "")) == "", "story_data blocks summer_c2_01_storm_choice empty-handed")
	gs.inventory["rock"] = 6
	var c21_ok: Dictionary = sd.get_story("summer_c2_01_storm_choice")
	_check((c21_ok.get("choices", []) as Array).size() == 2 and (c21_ok["choices"][0] as Dictionary).has("consume_item"), "story_data allows summer_c2_01_storm_choice with rock and consumes it")

	gs.current_season = "autumn"
	gs.total_shipped_gold = 0
	var c31_blk: Dictionary = sd.get_story("autumn_c3_01_trial_terms")
	_check((c31_blk.get("choices", []) as Array).size() == 1 and str((c31_blk["choices"][0] as Dictionary).get("next_id", "")) == "", "story_data blocks autumn_c3_01_trial_terms empty-handed")
	gs.total_shipped_gold = 300
	var c31_ok: Dictionary = sd.get_story("autumn_c3_01_trial_terms")
	_check((c31_ok.get("choices", []) as Array).size() == 3, "story_data allows autumn_c3_01_trial_terms after 300G shipped")

	gs.current_season = "winter"
	gs.current_day = 10
	var c44_blk: Dictionary = sd.get_story("winter_c4_04_trial_train_finale")
	_check((c44_blk.get("choices", []) as Array).size() == 1 and str((c44_blk["choices"][0] as Dictionary).get("next_id", "")) == "", "story_data blocks winter_c4_04_trial_train_finale before C4-03")
	gs.advance_story_event("winter_c4_03_starlight_sendoff", "done", "warm_cocoa_toast", true, true)
	var c44_ok: Dictionary = sd.get_story("winter_c4_04_trial_train_finale")
	_check((c44_ok.get("choices", []) as Array).size() == 2, "story_data allows winter_c4_04_trial_train_finale after C4-03")

	root.get_node("AudioManager").stop_all()
	await create_timer(0.12).timeout
	await process_frame
	print("=== P1 SYSTEMS VERIFY: passed=%d failed=%d ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
