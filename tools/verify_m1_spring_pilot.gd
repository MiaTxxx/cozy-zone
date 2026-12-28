@tool
extends SceneTree

var _passed := 0
var _failed := 0

func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		push_error("M1 ASSERT FAILED: " + msg)

func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)

func _run() -> void:
	var gs := root.get_node("GameState")
	var sm := root.get_node("SaveManager")
	var cat := load("res://scripts/utils/story_event_catalog.gd") as Script
	var sd := load("res://scripts/utils/story_data.gd") as Script

	# 1. Story event catalog & all S01-S06 dialogues present
	gs.reset_new_game("试点玩家", "boy", "spring", "sunny", true)
	var g0: Dictionary = cat.call("get_active_primary_goal", gs)
	_check(str(g0.get("id", "")) == "spring_s01_arrival", "Initial primary goal is S01 (got %s)" % str(g0.get("id", "")))
	for key in [
		"spring_s01_arrival", "spring_s02_three_plots",
		"spring_s03_bench_start", "spring_s03_bench_wood", "spring_s03_bench_mei", "spring_s03_bench_maintain",
		"spring_s04_first_harvest", "spring_s05_duty_roster", "spring_s06_eaves_meal", "spring_s06_eaves_meal_done",
	]:
		var d: Dictionary = sd.call("get_story", key)
		_check(d.has("pages") and (d["pages"] as Array).size() > 0, "Dialogue %s exists with pages" % key)

	# 2. S01 -> sign fixed
	gs.advance_story_event("spring_s01_arrival", "done", "fixed_sign", true, true)
	gs.set_public_facility("station_sign_fixed", true)
	_check(str((cat.call("get_active_primary_goal", gs) as Dictionary).get("id", "")) == "spring_s02_three_plots", "After S01 primary goal advances to S02")

	# 3. S02 -> A-He one-time starter seed backup cannot be farmed
	var seeds_before: int = gs.get_item_count("parsnip_seed")
	_check(bool(gs.claim_ahe_starter_seeds_once()) and gs.get_item_count("parsnip_seed") == seeds_before + 4, "First A-He starter seed backup grants +4 seeds")
	_check(not bool(gs.claim_ahe_starter_seeds_once()) and gs.get_item_count("parsnip_seed") == seeds_before + 4, "Second A-He starter seed backup rejected")
	gs.advance_story_event("spring_s02_three_plots", "done", "planted", true, false)

	# 4. S03 wood_repair branch: deducts 8 wood EXACTLY ONCE even if retried
	gs.inventory["wood"] = 12
	var r1: Dictionary = gs.complete_spring_bench("wood_repair")
	_check(bool(r1.get("ok", false)) and gs.get_item_count("wood") == 4, "S03 wood_repair deducts 8 wood (12->4)")
	_check(str(gs.public_facilities.get("station_bench_style", "")) == "wood_repair", "Bench public facility records wood_repair")
	var r2: Dictionary = gs.complete_spring_bench("wood_repair")
	_check(bool(r2.get("already_done", false)) and gs.get_item_count("wood") == 4, "S03 retry is idempotent (no double wood deduction)")

	# 5. S03 mei_bench branch works with 0 wood on fresh state
	gs.reset_new_game("梅婶路线", "girl", "spring", "sunny", false)
	gs.inventory["wood"] = 0
	var rm: Dictionary = gs.complete_spring_bench("mei_bench")
	_check(bool(rm.get("ok", false)) and str(gs.public_facilities.get("station_bench_style", "")) == "mei_bench", "S03 mei_bench completes cleanly with 0 wood")

	# 6. S04 -> S05 -> S06 (reschedule keeps open, then dining sets communal_table_stage=2)
	gs.advance_story_event("spring_s01_arrival", "done", "fixed_sign", true, true)
	gs.advance_story_event("spring_s02_three_plots", "done", "planted", true, false)
	gs.advance_story_event("spring_s04_first_harvest", "done", "menu_ready", true, false)
	gs.set_public_facility("communal_table_stage", 1)
	_check(not str(cat.call("get_tomorrow_preview", gs)).is_empty(), "Tomorrow preview returns non-empty hint")
	gs.advance_story_event("spring_s05_duty_roster", "done", "veggies", true, false)
	gs.advance_story_event("spring_s06_eaves_meal", "rescheduled", "", false, false)
	_check(not gs.is_story_event_completed("spring_s06_eaves_meal"), "Rescheduling S06 does not lock out the meal")
	gs.advance_story_event("spring_s06_eaves_meal", "done", "dined_together", true, true)
	gs.set_public_facility("communal_table_stage", 2)

	# 7. Save/Load roundtrip preserves story_events & public_facilities
	var tmp := "user://verify_m1_save.json"
	sm.save_game(Vector2.ZERO, tmp)
	gs.reset_new_game("临时", "boy", "winter", "sunny", false)
	sm.load_game(tmp)
	_check(gs.is_story_event_completed("spring_s06_eaves_meal"), "story_events persists through save/load")
	_check(int(gs.public_facilities.get("communal_table_stage", 0)) == 2, "public_facilities persists through save/load")

	# 8. Optional goals capped at 2
	var opts: Array = cat.call("get_optional_goals", gs)
	_check(opts.size() <= 2, "Optional goals capped at <= 2 (got %d)" % opts.size())

	# 9. Station visual patch responds to facility state without altering collisions
	var st_scene := (load("res://scenes/world/station_path.tscn") as PackedScene).instantiate()
	root.add_child(st_scene)
	await process_frame
	var bench := st_scene.get_node_or_null("YSortRoot/StationParkBench_1") as Node2D
	_check(bench != null and bench.get_node_or_null("StoryBenchPatch") != null, "Station bench displays StoryBenchPatch when repaired")
	var tbl := st_scene.get_node_or_null("YSortRoot/StationCommunalTable") as Node2D
	_check(tbl != null and tbl.visible, "Station communal table appears after S04/S06")
	st_scene.queue_free()
	root.get_node("AudioManager").stop_all()
	await process_frame
	await process_frame

	print("M1 SPRING PILOT VERIFY: passed=%d failed=%d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
