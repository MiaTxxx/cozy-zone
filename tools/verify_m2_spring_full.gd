extends SceneTree

var _passed := 0
var _failed := 0

const TEST_V6_SAVE := "user://test_m2_legacy_v6.json"
const TEST_ACC_PATH := "user://test_m2_accessibility.json"


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
		print("[PASS] ", label)
	else:
		_failed += 1
		printerr("[FAIL] ", label)


func _cleanup_file(path: String) -> void:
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

	# 1. Verify 17 standalone Spring events and references
	gs.reset_new_game("春季测试", "boy", "spring", "sunny")
	_check(catalog.get_events_by_chapter(1).size() == 17, "Catalog has exactly 17 standalone Spring events")
	var all_refs_ok := true
	for eid in catalog.EVENTS.keys():
		var ev: Dictionary = catalog.EVENTS[eid]
		if str(ev.get("id", "")) != str(eid):
			all_refs_ok = false
		for req in (ev.get("requires", []) as Array):
			if not catalog.EVENTS.has(str(req)):
				all_refs_ok = false
		var lookup_id := "spring_s03_bench_start" if str(eid) == "spring_s03_bench" else str(eid)
		var node: Dictionary = story_data.get_story(lookup_id)
		if node.is_empty() or (node.get("pages", []) as Array).is_empty():
			printerr("Missing story node for ", eid, " -> ", lookup_id)
			all_refs_ok = false
	_check(all_refs_ok, "All 17 Spring events have valid deps and non-empty StoryData nodes")

	# 2. Walk through S01-S08, 3 priority arcs, 3 short events & check state/idempotency
	_check(catalog.get_pending_event_for_npc("station_master", gs) == "spring_s01_arrival", "Zhou Bo initially offers S01")
	gs.advance_story_event("spring_s01_arrival", "done", "fixed_sign", true, true)
	gs.set_public_facility("station_sign_fixed", true)

	# S02 auto-completion via watering 3 plots
	gs.add_item("carrot_seed", 3)
	_check(gs.plant_crop("yard_plot_carrot", "carrot") and gs.water_crop("yard_plot_carrot"), "Water plot 1")
	_check(gs.plant_crop("yard_plot_cabbage", "carrot") and gs.water_crop("yard_plot_cabbage"), "Water plot 2")
	_check(not gs.is_story_event_completed("spring_s02_three_plots"), "S02 not done at 2 watered plots")
	_check(gs.plant_crop("yard_plot_pumpkin", "carrot") and gs.water_crop("yard_plot_pumpkin"), "Water plot 3")
	_check(gs.is_story_event_completed("spring_s02_three_plots"), "S02 auto-completes at 3 watered plots")

	# S03 bench wood_repair branch
	gs.add_item("wood", 10)
	var b1: Dictionary = gs.complete_spring_bench("wood_repair")
	_check(bool(b1.get("ok", false)) and str(gs.public_facilities.get("station_bench_style", "")) == "wood_repair", "S03 wood_repair succeeds")

	# S04-S06
	gs.advance_story_event("spring_s04_first_harvest", "done", "menu_ready", true, true)
	gs.advance_story_event("spring_s05_duty_roster", "done", "veggies", true, true)
	gs.advance_story_event("spring_s06_eaves_meal", "done", "dined_together", true, true)
	gs.set_public_facility("communal_table_stage", 2)

	# Optional goals capped at <= 2
	var opt_goals: Array = catalog.get_optional_goals(gs)
	_check(opt_goals.size() <= 2 and opt_goals.size() >= 1, "Optional goals capped at <= 2")

	# S07 festival seat (callbacks check)
	var s07_node: Dictionary = story_data.get_story("spring_s07_festival_seat")
	var s07_txt := str(((s07_node.get("pages", []) as Array)[0] as Dictionary).get("text", ""))
	_check(s07_txt.contains("新木接缝") and s07_txt.contains("时令鲜菜"), "S07 callbacks reflect S03 wood_repair and S05 veggies")
	gs.advance_story_event("spring_s07_festival_seat", "done", "painter", true, true)
	gs.set_public_facility("festival_seat_guest", "painter")
	_check(str(catalog.get_active_primary_goal(gs).get("id", "")) == "spring_s08_table_future", "Primary goal advances to S08")

	# S08 table future & hall porch
	gs.advance_story_event("spring_s08_table_future", "done", "tea_corner", true, true)
	gs.set_public_facility("communal_table_fixture", "tea_corner")
	gs.set_public_facility("hall_porch_repaired", true)
	_check(bool(gs.public_facilities.get("hall_porch_repaired", false)), "Hall porch repaired after S08")

	# Priority arcs & Zhou Bo schedule shift & Companion platonic safety
	gs.advance_story_event("arc_zhoubo_2_lostfound", "done", "display_shelf", true, true)
	gs.advance_story_event("arc_zhoubo_3_dayoff", "done", "tea_afternoon", true, true)
	gs.set_public_facility("zhoubo_dayoff_active", true)
	gs.current_weather = "sunny"
	gs.clock_minutes = 840 # 14:00
	var z_loc: Dictionary = gs.get_npc_current_location("station_master")
	_check(str(z_loc.get("scene", "")) == "stream_valley", "Zhou Bo visits stream_valley in afternoon after arc 3")

	gs.advance_story_event("arc_companion_2_notes", "done", "valley_notes", true, true)
	gs.advance_story_event("arc_companion_3_course", "done", "support", true, true)
	gs.set_public_facility("companion_study_notes_on_table", true)
	_check(not gs.companion_dating and not gs.companion_married, "Companion arc 3 never forces romance")
	var c3_done: Dictionary = story_data.get_story("arc_companion_3_done")
	_check((c3_done.get("pages", []) as Array).size() == 2, "Platonic companion arc 3 omits romantic epilogue")
	gs.companion_dating = true
	var c3_date: Dictionary = story_data.get_story("arc_companion_3_done")
	_check((c3_date.get("pages", []) as Array).size() == 3, "Dating companion arc 3 appends romantic epilogue")
	gs.companion_dating = false

	# Short events & A-He dual sign
	gs.advance_story_event("arc_ahe_2_trial_order", "done", "swap_recipe", true, true)
	gs.advance_story_event("arc_ahe_3_shared_sign", "done", "dual_sign", true, true)
	gs.set_public_facility("ahe_dual_sign", true)
	gs.advance_story_event("short_mei_letter", "done", "sent_letter", true, true)
	gs.set_public_facility("mei_guest_chair", true)
	gs.advance_story_event("short_amu_timber", "done", "keep_old_grain", true, true)
	gs.set_public_facility("amu_timber_seam", true)
	gs.advance_story_event("short_shenmo_album", "done", "shared_album", true, true)
	gs.set_public_facility("hall_shared_album", true)

	# 3. Verify single-claim reward idempotency on arc_/short_ events
	dm._current_root_id = "short_shenmo_album"
	dm._current_story_id = "short_shenmo_album"
	var before_wf: int = gs.get_item_count("wildflower")
	dm._apply_effects_dict({"give_item": {"id": "wildflower", "amount": 1}})
	dm._apply_effects_dict({"give_item": {"id": "wildflower", "amount": 1}})
	_check(gs.get_item_count("wildflower") == before_wf + 1, "short_ event reward granted only once")
	dm._current_root_id = ""
	dm._current_story_id = ""

	# 4. State-aware dialogue gating (no leak of unmade choices)
	var saw_cloth := false
	var saw_seed_swap := false
	for i in range(40):
		var ln: String = bank.get_context_daily_line("station_master", gs, i)
		if ln.contains("旧布坐垫"):
			saw_cloth = true
		if ln.contains("种子交换格"):
			saw_seed_swap = true
	_check(not saw_cloth and not saw_seed_swap, "State-aware dialogue never mentions unchosen bench/fixture")

	var fresh_gs := gs
	var saved_ev: Dictionary = fresh_gs.story_events.duplicate(true)
	var saved_pf: Dictionary = fresh_gs.public_facilities.duplicate(true)
	fresh_gs.story_events = {}
	fresh_gs.public_facilities = {}
	var leaked_early := false
	for i in range(40):
		var ln2: String = bank.get_context_daily_line("station_master", fresh_gs, i)
		if ln2.contains("新木接缝") or ln2.contains("旧布坐垫") or ln2.contains("公共茶角") or ln2.contains("旧礼堂能重新亮起来"):
			leaked_early = true
	_check(not leaked_early, "Fresh save daily dialogue never mentions unfinished repairs")
	fresh_gs.story_events = saved_ev
	fresh_gs.public_facilities = saved_pf

	# 5. Outdoor seasonal rules + 12-tile limited greenhouse + 3-day mature grace + v6->v7 lossless migration
	gs.reset_new_game("温室测试", "girl", "spring", "sunny")
	gs.farmhouse_level = 3
	gs.add_item("pumpkin_seed", 2)
	_check(not gs.is_greenhouse_plot("free_cottage_yard_1_1"), "farmhouse_level 3 no longer makes outdoor yard all-season")
	_check(not gs.plant_crop("free_cottage_yard_1_1", "pumpkin"), "Outdoor yard plot rejects autumn pumpkin in spring")
	_check(gs.is_greenhouse_plot("yard_plot_carrot"), "Starter yard corner bed is protected")
	_check(gs.is_greenhouse_plot("indoor_tray_1") and gs.is_greenhouse_plot("indoor_tray_3"), "3 winter indoor trays are protected")
	var reg_ok := 0
	for k in range(10):
		if gs.register_greenhouse_plot("free_cottage_yard_10_%d" % k):
			reg_ok += 1
	_check(reg_ok == 8, "Limited greenhouse caps extra registrations at 8 (4 starter + 8 = 12 total)")

	# Mature outdoor spring crop grace period (3 days) vs immature withering
	gs.current_season = "spring"
	gs.current_day = 28
	gs.farm_plots["free_cottage_yard_5_5"] = {"crop": "carrot", "stage": gs.FARM_MAX_STAGE, "growth": 0.0, "watered": false}
	gs.farm_plots["free_cottage_yard_6_6"] = {"crop": "carrot", "stage": 1, "growth": 0.0, "watered": false}
	gs.sleep_to_next_day() # -> summer 1
	_check(not gs.farm_plots.has("free_cottage_yard_6_6"), "Immature outdoor spring crop withers on summer 1")
	_check(gs.farm_plots.has("free_cottage_yard_5_5") and int(gs.farm_plots["free_cottage_yard_5_5"].get("grace_days_left", -1)) == 3, "Mature outdoor crop gets 3-day grace on summer 1")
	gs.sleep_to_next_day() # grace -> 2
	gs.sleep_to_next_day() # grace -> 1
	_check(gs.farm_plots.has("free_cottage_yard_5_5"), "Mature outdoor crop still protected during grace period")
	gs.sleep_to_next_day() # grace -> 0 -> wither
	_check(not gs.farm_plots.has("free_cottage_yard_5_5"), "Mature outdoor crop withers after 3-day grace expires")

	# Legacy v6 -> v7 save migration with pre-v7 backup
	_cleanup_file(TEST_V6_SAVE)
	_cleanup_file(TEST_V6_SAVE + ".pre_v7.bak")
	var v6 := {
		"version": 6,
		"player_name": "老玩家",
		"player_gender": "boy",
		"current_scene_id": "cottage_yard",
		"player_pos": {"x": 200, "y": 200},
		"affection": 2,
		"story_flags": {},
		"inventory": {"carrot": 1},
		"picked_flower_ids": [],
		"season": "spring",
		"day": 28,
		"farmhouse_level": 3,
		"farm_plots": {
			"free_cottage_yard_2_2": {"crop": "carrot", "stage": 1, "growth": 0.0, "watered": false},
		},
	}
	var wf := FileAccess.open(TEST_V6_SAVE, FileAccess.WRITE)
	wf.store_string(JSON.stringify(v6))
	wf.close()
	var load_res: Dictionary = sm.load_game(TEST_V6_SAVE)
	_check(bool(load_res.get("ok", false)), "Legacy v6 save loads cleanly")
	_check(FileAccess.file_exists(TEST_V6_SAVE + ".pre_v7.bak"), "Pre-v7 backup created automatically")
	_check(gs.greenhouse_bonus_slots >= 12, "Legacy greenhouse owner compensated with >= 12 bonus slots")
	_check(bool(gs.get_farm_plot("free_cottage_yard_2_2").get("legacy_protected", false)), "Existing outdoor yard crop marked legacy_protected")
	gs.sleep_to_next_day() # -> summer 1
	_check(gs.farm_plots.has("free_cottage_yard_2_2"), "Legacy-protected crop survives season flip without withering")
	_cleanup_file(TEST_V6_SAVE)
	_cleanup_file(TEST_V6_SAVE + ".pre_v7.bak")

	# 6. Machine raw-material picker & reserved-item skipping
	gs.reset_new_game("加工测试", "boy", "spring", "sunny")
	gs.placed_machines.clear()
	var keg_uid := "test_keg_m2"
	gs.placed_machines.append({"uid": keg_uid, "machine_id": "keg", "scene_id": "cottage_yard", "x": 100.0, "y": 100.0, "working": false, "days_left": 0, "output": "", "output_count": 0, "input": ""})
	gs.add_item("carrot", 2)
	gs.add_item("cabbage", 1)
	gs.set_item_reserved("carrot", true)
	var cands: Array = gs.get_machine_candidates(keg_uid)
	var found_rsv := false
	for c in cands:
		if str(c.get("input_id", "")) == "carrot" and bool(c.get("reserved", false)) and str(c.get("output_category", "")) == "发酵饮品":
			found_rsv = true
	_check(found_rsv, "get_machine_candidates reports reserved flag and output category")
	var auto_res: Dictionary = gs.start_machine(keg_uid)
	_check(bool(auto_res.get("ok", false)) and str(gs.get_machine(keg_uid).get("input", "")) == "cabbage", "Auto start_machine skips reserved carrot and uses cabbage")
	_check(gs.get_item_count("carrot") == 2, "Reserved carrot untouched by auto-start")
	# Reset machine and test all-reserved refusal + explicit manual override
	var km: Dictionary = gs.get_machine(keg_uid)
	km["working"] = false
	km["output"] = ""
	km["input"] = ""
	var refuse_res: Dictionary = gs.start_machine(keg_uid)
	_check(not bool(refuse_res.get("ok", true)), "Auto start_machine refuses when all available inputs are reserved")
	var manual_res: Dictionary = gs.start_machine(keg_uid, "carrot")
	_check(bool(manual_res.get("ok", false)) and gs.get_item_count("carrot") == 1, "Explicit chosen_input_id overrides reservation when confirmed")

	# 7. Accessibility settings persistence & DialogueBox font scale + instant mode
	_cleanup_file(TEST_ACC_PATH)
	gs.set_accessibility_setting("ui_font_scale", "xlarge", true, TEST_ACC_PATH)
	gs.set_accessibility_setting("text_speed_mode", "instant", true, TEST_ACC_PATH)
	gs.set_accessibility_setting("skip_read_dialogue", true, true, TEST_ACC_PATH)
	gs.set_accessibility_setting("reduce_motion", true, true, TEST_ACC_PATH)
	gs.set_accessibility_setting("ui_font_scale", "normal", false)
	gs.set_accessibility_setting("text_speed_mode", "normal", false)
	gs.set_accessibility_setting("skip_read_dialogue", false, false)
	gs.set_accessibility_setting("reduce_motion", false, false)
	_check(gs.load_accessibility_settings(TEST_ACC_PATH), "Accessibility settings load from disk")
	_check(gs.ui_font_scale == "xlarge" and is_equal_approx(gs.get_ui_font_scale_factor(), 1.30), "Font scale xlarge (1.30x) restored")
	_check(gs.text_speed_mode == "instant" and is_equal_approx(gs.get_dialogue_chars_per_sec(), 0.0), "Instant text speed restored")
	_check(gs.skip_read_dialogue and gs.reduce_motion, "Skip-read and reduce-motion restored")
	_cleanup_file(TEST_ACC_PATH)

	var box_scene := load("res://scenes/ui/dialogue_box.tscn") as PackedScene
	var box := box_scene.instantiate() as CanvasLayer
	root.add_child(box)
	await process_frame
	var body_lbl := box.get_node("RootControl/BottomMargin/Panel/Margin/HBox/ContentVBox/BodyLabel") as Label
	var empty_choices: Array[String] = []
	box.call("display_page", "测试", "", "这是一整句话立即显示测试。", empty_choices, "narrator")
	_check(body_lbl.visible_characters == -1, "DialogueBox instant mode reveals full line immediately")
	_check(body_lbl.get_theme_font_size("font_size") >= 24, "DialogueBox scales body font size for xlarge tier")
	box.queue_free()

	# Restore defaults so global user:// is clean
	gs.set_accessibility_setting("ui_font_scale", "normal", false)
	gs.set_accessibility_setting("text_speed_mode", "normal", false)
	gs.set_accessibility_setting("skip_read_dialogue", false, false)
	gs.set_accessibility_setting("reduce_motion", false, false)

	print("=== M2 SPRING FULL VERIFY: passed=%d failed=%d ===" % [_passed, _failed])
	root.get_node("AudioManager").stop_all()
	await create_timer(0.12).timeout
	await process_frame
	quit(0 if _failed == 0 else 1)
