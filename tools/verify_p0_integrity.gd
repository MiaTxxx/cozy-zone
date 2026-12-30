extends SceneTree

var _passed := 0
var _failed := 0

const TEST_SAVE := "user://test_p0_integrity_save.json"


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
	var dm := root.get_node("DialogueManager")
	var sm := root.get_node("SaveManager")
	var sd := load("res://scripts/utils/story_data.gd")

	# 1. Version parity across project.godot, export_presets.cfg, cozyzone.iss, and Go server.go
	var proj_ver := str(ProjectSettings.get_setting("application/config/version", ""))
	var cfg := FileAccess.get_file_as_string("res://export_presets.cfg")
	var iss := FileAccess.get_file_as_string("res://tools/installer/cozyzone.iss")
	var go_srv := FileAccess.get_file_as_string("res://server/go/internal/server/server.go")
	_check(proj_ver == "0.7.1", "project.godot config/version is 0.7.1 (got %s)" % proj_ver)
	_check(cfg.contains('application/file_version="%s.0"' % proj_ver) and cfg.contains('application/product_version="%s.0"' % proj_ver), "export_presets.cfg matches %s.0" % proj_ver)
	_check(iss.contains('#define AppVersion "%s"' % proj_ver), "cozyzone.iss AppVersion matches %s" % proj_ver)
	_check(go_srv.contains('ServerVersion        = "%s"' % proj_ver), "Go server ServerVersion matches %s" % proj_ver)

	# 2. S02 cannot be bypassed empty-handed via dialogue choices
	gs.reset_new_game("P0校验", "boy", "spring", "sunny", false)
	gs.advance_story_event("spring_s01_arrival", "done", "fixed_sign", true, true)
	var s02_node: Dictionary = sd.get_story("spring_s02_three_plots")
	var s02_choices: Array = s02_node.get("choices", [])
	_check(s02_choices.size() >= 2, "S02 offers starter choices when < 3 watered plots")
	dm.apply_choice_effects(s02_choices[0] as Dictionary)
	_check(not gs.is_story_event_completed("spring_s02_three_plots"), "S02 dialogue choice does NOT complete S02 with 0 watered plots")
	dm.apply_choice_effects(s02_choices[1] as Dictionary)
	_check(not gs.is_story_event_completed("spring_s02_three_plots"), "S02 backup seed choice does NOT complete S02 with 0 watered plots")
	# Water 3 real plots -> S02 completes automatically
	gs.farm_plots["yard_plot_carrot"] = {"crop": "carrot", "stage": 0, "growth": 0.0, "watered": false}
	gs.farm_plots["yard_plot_cabbage"] = {"crop": "cabbage", "stage": 0, "growth": 0.0, "watered": false}
	gs.farm_plots["yard_plot_parsnip"] = {"crop": "parsnip", "stage": 0, "growth": 0.0, "watered": false}
	gs.water_crop("yard_plot_carrot")
	gs.water_crop("yard_plot_cabbage")
	_check(not gs.is_story_event_completed("spring_s02_three_plots"), "S02 still incomplete at 2 watered plots")
	gs.water_crop("yard_plot_parsnip")
	_check(gs.is_story_event_completed("spring_s02_three_plots"), "S02 auto-completes at 3 watered plots")

	# 3. S03 bench task: requires_item enforced + failed wood_repair NEVER advances next_id
	gs.inventory["wood"] = 0
	var s03_empty: Dictionary = sd.get_story("spring_s03_bench_start")
	var has_wood_repair_when_broke := false
	var ask_mei_choice: Dictionary = {}
	for ch in (s03_empty.get("choices", []) as Array):
		var cd := ch as Dictionary
		if str(cd.get("spring_bench_action", "")) == "wood_repair":
			has_wood_repair_when_broke = true
		if str(cd.get("next_id", "")) == "spring_s03_bench_ask_mei":
			ask_mei_choice = cd
	_check(not has_wood_repair_when_broke, "S03 hides wood_repair when wood == 0")
	_check(not bool(dm._is_choice_affordable({"requires_item": {"id": "wood", "amount": 8}})), "DialogueManager._is_choice_affordable rejects requires_item when wood == 0")
	_check(not ask_mei_choice.is_empty(), "S03 Zhou Bo offers ask_mei referral instead of remote completion")
	dm.apply_choice_effects(ask_mei_choice)
	_check(not gs.is_story_event_completed("spring_s03_bench"), "Asking Zhou Bo about Mei does NOT remotely complete S03")
	_check(str(gs.get_story_event_state("spring_s03_bench").get("step", "")) == "ask_mei", "S03 step records ask_mei")

	# Direct DialogueManager choice failure guard: wood_repair with 0 wood sets _last_choice_action_ok = false
	dm._last_choice_action_ok = true
	dm.apply_choice_effects({"spring_bench_action": "wood_repair"})
	_check(not bool(dm._last_choice_action_ok), "Failed spring_bench_action sets _last_choice_action_ok = false")
	_check(not gs.is_story_event_completed("spring_s03_bench"), "Failed wood_repair leaves S03 incomplete")

	# Visiting Grandma Mei completes mei_bench cleanly
	var mei_deliver: Dictionary = sd.get_story("spring_s03_bench_mei_deliver")
	dm._last_choice_action_ok = true
	dm.apply_choice_effects((mei_deliver["choices"] as Array)[0] as Dictionary)
	_check(bool(dm._last_choice_action_ok) and gs.is_story_event_completed("spring_s03_bench"), "Grandma Mei delivers bench and completes S03")
	_check(str(gs.public_facilities.get("station_bench_style", "")) == "mei_bench", "Bench facility records mei_bench")
	_check(gs.story_event_days.has("spring_s03_bench"), "complete_spring_bench records story_event_days")

	# Verify wood_repair works cleanly with >= 8 wood on a fresh state
	gs.reset_new_game("木材验证", "girl", "spring", "sunny", false)
	gs.inventory["wood"] = 12
	_check(bool(dm._is_choice_affordable({"requires_item": {"id": "wood", "amount": 8}})), "DialogueManager._is_choice_affordable accepts requires_item when wood == 12")
	var s03_rich: Dictionary = sd.get_story("spring_s03_bench_start")
	dm._last_choice_action_ok = true
	dm.apply_choice_effects((s03_rich["choices"] as Array)[0] as Dictionary)
	_check(bool(dm._last_choice_action_ok) and gs.get_item_count("wood") == 4, "S03 wood_repair consumes 8 wood (12->4)")
	_check(gs.story_event_days.has("spring_s03_bench") and str(gs.public_facilities.get("station_bench_style", "")) == "wood_repair", "S03 wood_repair records story_event_days & bench style")

	# Verify SaveManager.apply_world_state updates date/season/year/weather from canonical keys
	sm.apply_world_state({
		"current_year": 2,
		"current_season": "autumn",
		"current_day": 14,
		"current_weather": "rainy",
		"clock_minutes": 420,
	}, false)
	_check(gs.current_year == 2 and gs.current_season == "autumn" and gs.current_day == 14 and gs.current_weather == "rainy" and gs.clock_minutes == 420, "apply_world_state updates year/season/day/weather/clock from canonical keys")

	# 4. S04 cannot be bypassed empty-handed; consumes 1 unreserved crop when completed
	gs.total_harvests = 0
	for cid in gs.get_all_crop_produce_ids():
		gs.inventory[cid] = 0
	var s04_empty: Dictionary = sd.get_story("spring_s04_first_harvest")
	_check((s04_empty.get("choices", []) as Array).is_empty(), "S04 empty-handed node has no completion choice")
	dm._apply_effects_dict(s04_empty)
	_check(not gs.is_story_event_completed("spring_s04_first_harvest"), "S04 does NOT complete empty-handed")
	gs.inventory["carrot"] = 2
	gs.total_harvests = 1
	var s04_ready: Dictionary = sd.get_story("spring_s04_first_harvest")
	dm._last_choice_action_ok = true
	dm.apply_choice_effects((s04_ready["choices"] as Array)[0] as Dictionary)
	_check(bool(dm._last_choice_action_ok) and gs.is_story_event_completed("spring_s04_first_harvest"), "S04 completes after harvest + crop delivery")
	_check(gs.get_item_count("carrot") == 1, "S04 consumes exactly 1 unreserved carrot (2->1)")

	# 5. total_harvests persists through save/load
	_cleanup(TEST_SAVE)
	_check(sm.save_game(Vector2.ZERO, TEST_SAVE), "P0 save succeeds")
	gs.reset_new_game("清零", "boy", "spring", "sunny", false)
	_check(gs.total_harvests == 0, "reset clears total_harvests")
	_check(bool(sm.load_game(TEST_SAVE).get("ok", false)), "P0 load succeeds")
	_check(gs.total_harvests == 1, "total_harvests restored from save")
	_cleanup(TEST_SAVE)

	# 6. Gift RPC passes explicit item_id in all 5 NPC scripts
	for npc_script in [
		"res://scripts/entities/companion_npc.gd",
		"res://scripts/entities/farmer_npc.gd",
		"res://scripts/entities/villager_npc.gd",
		"res://scripts/entities/sunnyside_actor_npc.gd",
		"res://scripts/entities/visiting_npc.gd",
	]:
		var src := FileAccess.get_file_as_string(npc_script)
		_check(src.contains('"item_id": chosen_item_id'), "%s passes item_id on MP gift" % npc_script.get_file())

	# 7. Regression: trigger_impact_juice preserves player BASE_SPRITE_SCALE (0.4, 0.4)
	var test_player := (load("res://scenes/entities/player.tscn") as PackedScene).instantiate()
	root.add_child(test_player)
	await process_frame
	var p_sp := test_player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	_check(p_sp != null and p_sp.scale.is_equal_approx(Vector2(0.4, 0.4)), "Player starts at BASE_SPRITE_SCALE (0.4, 0.4)")
	test_player.call("trigger_impact_juice", 2.0, 0.0)
	test_player.call("trigger_impact_juice", 2.0, 0.0)
	await create_timer(0.18).timeout
	_check(p_sp != null and p_sp.scale.is_equal_approx(Vector2(0.4, 0.4)), "trigger_impact_juice preserves (0.4, 0.4) instead of scaling to (1, 1)")
	test_player.queue_free()
	await process_frame

	# Clean exit with zero resource/ObjectDB leaks
	dm.force_close()
	root.get_node("AudioManager").stop_all()
	await process_frame
	await process_frame
	print("=== P0 INTEGRITY VERIFY: passed=%d failed=%d ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
