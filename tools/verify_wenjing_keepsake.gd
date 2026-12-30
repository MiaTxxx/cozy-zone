extends SceneTree

var _passed := 0
var _failed := 0

const TEST_SAVE := "user://test_wenjing_keepsake_save.json"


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
	var mc := load("res://scripts/utils/mail_catalog.gd")
	var ov_script := load("res://scripts/ui/story_cutscene_overlay.gd")
	var ep_script := load("res://scripts/ui/wenjing_epilogue_modal.gd")

	# 1. All custom Wenjing assets load at exact expected dimensions
	var port := load("res://assets/sprites/characters/wenjing_portrait.png") as Texture2D
	_check(port != null and port.get_width() == 128 and port.get_height() == 128, "wenjing_portrait.png is 128x128")
	var sheet := load("res://assets/sprites/characters/wenjing_sheet.png") as Texture2D
	_check(sheet != null and sheet.get_width() == 192 and sheet.get_height() == 256, "wenjing_sheet.png is 192x256")
	var cg := load("res://assets/sprites/cutscenes/story_wenjing_starlight.png") as Texture2D
	_check(cg != null and cg.get_width() == 1280 and cg.get_height() == 720, "story_wenjing_starlight.png is 1280x720")
	for icon_p in [
		"res://assets/ui/meal_milk_tea.png",
		"res://assets/ui/items/wutong_bookmark.png",
		"res://assets/ui/items/starlight_musicbox.png",
		"res://assets/sprites/props/story/wenjing_wildflower_patch.png",
		"res://assets/sprites/props/story/wenjing_starlight_lantern.png",
		"res://assets/sprites/props/story/wenjing_memory_plaque.png",
	]:
		_check(ResourceLoader.exists(icon_p) and load(icon_p) != null, "Asset loads: %s" % icon_p.get_file())

	# 2. Milk tea cooking & loved gift reaction
	gs.reset_new_game("文静测试", "boy", "spring", "sunny", false)
	gs.inventory["milk"] = 2
	gs.inventory["wildflower"] = 2
	_check(gs.is_recipe_unlocked("milk_tea") and gs.can_cook_recipe("milk_tea"), "milk_tea starter recipe unlocked and craftable")
	_check(gs.cook_recipe("milk_tea") and gs.get_item_count("milk_tea") == 1, "Cooking milk_tea yields 1 cup")
	var gres: Dictionary = gs.give_gift("wenjing", "文静", "milk_tea")
	_check(bool(gres.get("ok", false)) and str(gres.get("tier", "")) == "loved", "milk_tea triggers loved gift reaction for wenjing")

	# 3. Schedule routing across time & weather (curated core mode & full mode)
	gs.curated_core_mode = true
	gs.current_weather = "sunny"
	gs.clock_minutes = 540 # 09:00
	_check(str(gs.get_npc_current_location("wenjing").get("scene", "")) == "mirror_lake", "Curated morning wenjing at mirror_lake")
	var ml := (load("res://scenes/world/mirror_lake.tscn") as PackedScene).instantiate()
	root.add_child(ml)
	await process_frame
	var w_node := ml.get_node_or_null("YSortRoot/VisitingNPC_wenjing")
	var w_sp := w_node.get("_sprite") as AnimatedSprite2D if w_node != null else null
	_check(w_node != null and w_sp != null and w_sp.scale.is_equal_approx(Vector2(0.4, 0.4)), "mirror_lake spawns VisitingNPC_wenjing at scale (0.4, 0.4)")
	if w_sp != null:
		var directions := {"down": Vector2.DOWN, "up": Vector2.UP, "left": Vector2.LEFT, "right": Vector2.RIGHT}
		for direction in directions:
			w_node.call("_face_direction", directions[direction] * 10.0, true)
			_check(w_sp.animation == "walk_" + direction and not w_sp.flip_h, "Walk " + direction)
			w_node.call("_face_direction", Vector2.ZERO, false)
			_check(w_sp.animation == "idle_" + direction, "Rest facing " + direction)
	ml.queue_free()
	await process_frame
	gs.clock_minutes = 840 # 14:00
	gs.current_weather = "sunny"
	_check(str(gs.get_npc_current_location("wenjing").get("scene", "")) == "windmill_market", "Curated afternoon wenjing stays in windmill_market")
	gs.current_weather = "rainy"
	_check(str(gs.get_npc_current_location("wenjing").get("scene", "")) == "windmill_market", "Curated rainy afternoon wenjing stays in windmill_market")
	gs.curated_core_mode = false
	gs.current_weather = "sunny"
	gs.current_day = 2
	_check(str(gs.get_npc_current_location("wenjing").get("scene", "")) == "windmill_market", "Full even-day sunny afternoon wenjing at windmill_market")
	gs.current_day = 3
	_check(str(gs.get_npc_current_location("wenjing").get("scene", "")) == "stream_valley", "Full odd-day sunny afternoon wenjing at stream_valley")
	gs.current_weather = "rainy"
	_check(str(gs.get_npc_current_location("wenjing").get("scene", "")) == "station_path", "Full rainy afternoon wenjing under station_path eaves")
	gs.curated_core_mode = true
	gs.current_weather = "sunny"
	gs.clock_minutes = 1140 # 19:00
	_check(str(gs.get_npc_current_location("wenjing").get("scene", "")) == "starlight_hill", "Evening wenjing at starlight_hill")

	# 4. sit_beside_wenjing: +25 energy, no time advance, friendship once per day
	gs.energy = 100.0
	gs.clock_minutes = 1140
	var f_before: int = int(gs.npc_friendship.get("wenjing", 0))
	var s1: Dictionary = gs.sit_beside_wenjing()
	_check(bool(s1.get("first_today", false)) and gs.energy == 125.0 and gs.clock_minutes == 1140, "First sit grants +25 energy and keeps clock still")
	_check(int(gs.npc_friendship.get("wenjing", 0)) == f_before + 25, "First sit grants +25 friendship")
	var s2: Dictionary = gs.sit_beside_wenjing()
	_check(not bool(s2.get("first_today", true)) and int(gs.npc_friendship.get("wenjing", 0)) == f_before + 25, "Second sit same day gives no extra friendship")

	# 5. Four heart-driven memory beats (m1 -> m2 -> m3 -> m4)
	dm._apply_effects_dict(sd.get_story("wenjing_m1_mirror_lake"))
	_check(bool(gs.get_flag("wenjing_m1_done", false)) and gs.get_item_count("milk_tea") == 1, "m1 sets flag and gifts milk_tea")

	gs.npc_friendship["wenjing"] = 2 * gs.FRIENDSHIP_PER_HEART # 2 hearts
	var m2_node: Dictionary = sd.get_story("wenjing_m2_nanjing_wutong")
	_check(JSON.stringify(m2_node).contains("梧桐树荫"), "m2 recalls Nanjing sycamore shade")
	dm._apply_effects_dict(m2_node)
	_check(bool(gs.get_flag("wenjing_m2_done", false)) and gs.get_item_count("wutong_bookmark") == 1, "m2 gifts wutong_bookmark")

	gs.npc_friendship["wenjing"] = 4 * gs.FRIENDSHIP_PER_HEART # 4 hearts
	var hub_m3: Dictionary = sd.get_story("npc_wenjing_hub")
	var m3_choice: Dictionary = (hub_m3["choices"] as Array)[0] as Dictionary
	_check(m3_choice.has("consume_item") and str(m3_choice.get("next_id", "")) == "wenjing_m3_milk_tea_cherish", "m3 offers milk_tea delivery choice")
	dm.apply_choice_effects(m3_choice)
	_check(gs.get_item_count("milk_tea") == 0, "m3 consumes 1 milk_tea")
	var m3_node: Dictionary = sd.get_story("wenjing_m3_milk_tea_cherish")
	_check(JSON.stringify(m3_node).contains("且行且珍惜"), "m3 includes 且行且珍惜")
	dm._apply_effects_dict(m3_node)
	_check(bool(gs.get_flag("wenjing_m3_done", false)), "m3 sets wenjing_m3_done")

	gs.npc_friendship["wenjing"] = 6 * gs.FRIENDSHIP_PER_HEART # 6 hearts
	gs.current_scene_id = "starlight_hill"
	var m4_node: Dictionary = sd.get_story("wenjing_m4_starlight_page")
	dm._apply_effects_dict(m4_node)
	_check(bool(gs.get_flag("wenjing_m4_done", false)) and gs.get_item_count("starlight_musicbox") == 1, "m4 gifts starlight_musicbox and sets flag")

	# 6. Four letters unlock cleanly in MailCatalog
	gs.current_day = 2
	for mid in ["mail_wenjing_1", "mail_wenjing_2", "mail_wenjing_3", "mail_wenjing_4"]:
		var ltr: Dictionary = mc.get_letter(mid)
		_check(not ltr.is_empty() and bool(mc.is_eligible(ltr, gs)), "Letter %s exists and unlocks" % mid)

	# 7. Cutscene & Epilogue Modal copy + pause lifecycle
	var cg_lines: Array = ov_script.get_rendered_lines("wenjing_starlight", gs)
	_check(cg_lines.size() == 4 and "\n".join(cg_lines).contains("且行且珍惜"), "wenjing_starlight cutscene renders 4 keepsake lines")
	var ep_txt: String = ep_script.get_epilogue_text()
	_check(ep_txt.contains("且行且珍惜") and ep_txt.contains("Я тебя люблю."), "Epilogue contains 且行且珍惜 and Я тебя люблю.")
	var ep: Node = ep_script.new()
	root.add_child(ep)
	await process_frame
	ep.call("open_modal")
	_check(paused, "WenjingEpilogueModal pauses single-player tree")
	ep.call("_close")
	await process_frame
	_check(not paused, "WenjingEpilogueModal restores tree pause on close")

	# 8. Starlight Hill progressive world props & plaque trigger layer 4
	var player_sc := (load("res://scenes/entities/player.tscn") as PackedScene).instantiate()
	var finder := player_sc.get_node_or_null("InteractionFinder") as Area2D
	var finder_mask: int = int(finder.collision_mask) if finder != null else 0
	player_sc.free()
	var sh := (load("res://scenes/world/starlight_hill.tscn") as PackedScene).instantiate()
	root.add_child(sh)
	await process_frame
	var ysort := sh.get_node_or_null("YSortRoot")
	for pname in ["WenjingWildflowerPatch", "WenjingStarlightLantern", "WenjingMemoryPlaque"]:
		var pn := ysort.get_node_or_null(pname) as Sprite2D
		_check(pn != null and pn.visible and pn.texture != null, "starlight_hill renders %s" % pname)
	var plaque := ysort.get_node_or_null("WenjingMemoryPlaque")
	var ptr := plaque.get_node_or_null("InteractTrigger") as Area2D if plaque != null else null
	_check(ptr != null and (ptr.collision_layer & finder_mask) != 0, "WenjingMemoryPlaque trigger overlaps player InteractionFinder mask (%d)" % finder_mask)
	sh.queue_free()
	await process_frame

	# 9. Save / load roundtrip
	_cleanup(TEST_SAVE)
	_check(sm.save_game(Vector2.ZERO, TEST_SAVE), "Wenjing save succeeds")
	gs.reset_new_game("清零", "boy", "spring", "sunny", false)
	_check(bool(sm.load_game(TEST_SAVE).get("ok", false)), "Wenjing load succeeds")
	_check(bool(gs.get_flag("wenjing_m4_done", false)) and gs.get_item_count("wutong_bookmark") == 1 and gs.get_item_count("starlight_musicbox") == 1, "Wenjing flags & keepsakes persist across save/load")
	_cleanup(TEST_SAVE)

	dm.force_close()
	# The audio thread uses real time, even during a fixed-FPS test.
	var audio := root.get_node("AudioManager")
	var playbacks: Array[WeakRef] = []
	for child in audio.get_children():
		if child is AudioStreamPlayer and child.has_stream_playback():
			playbacks.append(weakref(child.get_stream_playback()))
	audio.stop_all()
	var deadline := Time.get_ticks_msec() + 2000
	while not playbacks.is_empty() and Time.get_ticks_msec() < deadline:
		await process_frame
		for i in range(playbacks.size() - 1, -1, -1):
			if playbacks[i].get_ref() == null:
				playbacks.remove_at(i)
	_check(playbacks.is_empty(), "audio playbacks released on exit")
	print("=== WENJING KEEPSAKE VERIFY: passed=%d failed=%d ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
