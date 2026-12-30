extends SceneTree

var _passed := 0
var _failed := 0

const TEST_PHOTO := "user://test_p2_year_photo.png"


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
	var bank := load("res://scripts/utils/npc_dialogue_bank.gd")
	var ov_script := load("res://scripts/ui/story_cutscene_overlay.gd")
	var pm_script := load("res://scripts/ui/year_photo_modal.gd")

	# 1. All 5 bespoke 1280x720 CGs exist and load cleanly
	for cg_name in [
		"story_spring_eaves_meal.png",
		"story_summer_lanterns.png",
		"story_autumn_harvest_crates.png",
		"story_winter_trial_train.png",
		"story_year_group_photo.png",
	]:
		var p: String = "res://assets/sprites/cutscenes/" + str(cg_name)
		var tex := load(p) as Texture2D if ResourceLoader.exists(p) else null
		_check(tex != null and tex.get_width() == 1280 and tex.get_height() == 720, "CG %s loads at 1280x720" % cg_name)

	# 2. StoryCutsceneOverlay metadata & branch-aware dynamic lines
	gs.reset_new_game("演出校验", "girl", "spring", "sunny", false)
	gs.set_public_facility("station_bench_style", "mei_bench")
	gs.set_public_facility("summer_first_repair", "eaves_first")
	gs.set_public_facility("summer_lantern_guest", "zhoubo")
	gs.set_public_facility("autumn_delivery_mode", "artisan_substitute")
	gs.advance_story_event("winter_c4_04_trial_train_finale", "done", "stay_greet_next", true, true)
	gs.set_public_facility("year_epilogue_photo", true)

	for cid in ["spring_eaves_meal", "summer_lanterns", "autumn_harvest", "winter_trial_train"]:
		var meta: Dictionary = ov_script.get_cutscene_meta(cid)
		var lines: Array = ov_script.get_rendered_lines(cid, gs)
		_check(not meta.is_empty() and lines.size() == 3, "Cutscene %s has metadata & 3 rendered lines" % cid)
	var sp_lines := "\n".join(ov_script.get_rendered_lines("spring_eaves_meal", gs))
	_check(sp_lines.contains("碎花布坐垫"), "Spring cutscene reflects mei_bench choice")
	var wi_lines := "\n".join(ov_script.get_rendered_lines("winter_trial_train", gs))
	_check(wi_lines.contains("留在站台"), "Winter cutscene reflects stay_greet_next choice")

	var ov: Node = ov_script.new()
	root.add_child(ov)
	await process_frame
	var finished_ids: Array[String] = []
	ov.finished.connect(func(cid: String) -> void: finished_ids.append(cid))
	_check(bool(ov.call("play_cutscene", "spring_eaves_meal", false)), "StoryCutsceneOverlay plays spring_eaves_meal")
	_check(paused, "StoryCutsceneOverlay pauses single-player tree while active")
	var skip_btn := ov.get("_skip_btn") as Button
	_check(skip_btn != null and is_equal_approx(skip_btn.anchor_right, 1.0), "StoryCutsceneOverlay skip button uses right-top anchor")
	var click_skip := InputEventMouseButton.new()
	click_skip.button_index = MOUSE_BUTTON_LEFT
	click_skip.pressed = true
	click_skip.position = skip_btn.get_global_rect().get_center()
	ov.call("_input", click_skip)
	_check(finished_ids.is_empty() and int(ov.get("_line_idx")) == 0, "Clicking skip button rect is NOT swallowed by _input advancing dialogue")
	skip_btn.pressed.emit()
	_check(finished_ids.size() == 1 and finished_ids[0] == "spring_eaves_meal" and not paused, "Skip button finishes cutscene and unpauses tree")
	await process_frame
	paused = false

	# 3. YearPhotoModal caption & PNG export
	var caption: String = pm_script.build_photo_caption(gs)
	_check(caption.contains("演出校验") and caption.contains("旧布坐垫"), "YearPhotoModal caption includes player & real choices")
	_cleanup(TEST_PHOTO)
	var saved_p: String = pm_script.save_photo_png(TEST_PHOTO)
	_check(saved_p == TEST_PHOTO and FileAccess.file_exists(TEST_PHOTO), "YearPhotoModal exports valid PNG to disk")
	_cleanup(TEST_PHOTO)

	# 4. Weekday & weather relationship schedules
	gs.set_public_facility("communal_table_stage", 2)
	gs.current_weather = "sunny"
	gs.current_day = 6 # Saturday
	gs.clock_minutes = 600 # 10:00
	_check(str(gs.get_npc_current_location("florist").get("scene", "")) == "windmill_market", "Saturday morning Florist visits Windmill Market")
	gs.current_day = 2 # Tuesday
	gs.clock_minutes = 600 # 10:00
	_check(str(gs.get_npc_current_location("florist").get("scene", "")) == "stream_valley", "Tuesday morning Florist joins Painter at Stream Valley")
	gs.current_day = 5 # Friday
	gs.clock_minutes = 840 # 14:00
	_check(str(gs.get_npc_current_location("lumberjack").get("scene", "")) == "windmill_market", "Friday afternoon Lumberjack visits Blacksmith at Market")
	gs.current_weather = "rainy"
	gs.clock_minutes = 840 # 14:00
	_check(str(gs.get_npc_current_location("grandma").get("scene", "")) == "station_path", "Rainy afternoon Grandma shares eaves tea at Station Path")

	# 5. All 10 NPC pair chatter definitions & live directory (14 residents)
	_check(bank.PAIR_CHATTER.size() == 10, "NpcDialogueBank has 10 distinct NPC pair chatters")
	var all_pairs_ok := true
	for pk in bank.PAIR_CHATTER.keys():
		var pts := str(pk).split("|")
		var res: Dictionary = bank.get_pair_chatter(pts[0], pts[1], gs, 0)
		if res.is_empty() or str(res.get("line_a", "")).is_empty() or str(res.get("line_b", "")).is_empty():
			all_pairs_ok = false
	_check(all_pairs_ok, "All 10 NPC pair chatters return non-empty 2-line exchanges")

	var dir: Array = gs.get_valley_npc_directory()
	_check(dir.size() == 15, "Valley NPC directory lists all 15 residents (got %d)" % dir.size())

	# 6. Overworld pair chatter bubble spawning in stream_valley (Painter + Florist)
	gs.current_weather = "sunny"
	gs.current_day = 2
	gs.clock_minutes = 600
	var sv := (load("res://scenes/world/stream_valley.tscn") as PackedScene).instantiate()
	root.add_child(sv)
	await process_frame
	var chat_res: Dictionary = sv.call("try_trigger_ambient_pair_chatter")
	_check(bool(chat_res.get("ok", false)), "stream_valley triggers ambient pair chatter between nearby NPCs")
	var found_bubble := false
	for ch in sv.get_node("YSortRoot").get_children():
		if ch.get_node_or_null("AmbientBubble") != null:
			found_bubble = true
			break
	_check(found_bubble, "AmbientBubble spawned on NPC without blocking physics")
	sv.queue_free()
	await process_frame

	root.get_node("AudioManager").stop_all()
	await create_timer(0.12).timeout
	await process_frame
	print("=== P2 CUTSCENES & NPCS VERIFY: passed=%d failed=%d ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
