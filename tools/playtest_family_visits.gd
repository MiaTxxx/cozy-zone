extends "res://tools/playtest_trade_rooms.gd"

const Family := preload("res://scripts/utils/family_visits.gd")


func _choose(index: int) -> void:
	check(dialogue._current_story_id == "family_tea", "tea invitation opens")
	for i in 2:
		dialogue._on_box_advance_requested()
	dialogue._on_box_choice_selected(index)
	if index != 2:
		for i in 2:
			dialogue._on_box_advance_requested()


func _run() -> void:
	var spoon := "--spoon" in OS.get_cmdline_user_args()
	gs = root.get_node("GameState")
	manager = root.get_node("SceneManager")
	dialogue = root.get_node("DialogueManager")
	var save = root.get_node("SaveManager")
	root.get_node("AudioManager").set("_server_audio_disabled", true)
	gs.reset_new_game("小满", "girl", "spring", "sunny")
	gs.set_flag("intro_seen")
	gs.auto_day_cycle = false
	gs.set_clock(1070)
	manager.transition_to("windmill_market", "FromMei")
	if not await _arrive("windmill_market"):
		return
	# Both doorways used to be walkable grass. Simulate a character saved
	# inside each new foundation and require a nearby, usable recovery spot.
	var actor = current_scene.get_node("YSortRoot/Player")
	for key in ["MeiDoor", "XingDoor"]:
		var spot: Vector2 = current_scene.get_node("YSortRoot/" + key).position - Vector2(0, 12)
		actor.position = spot
		current_scene._unstuck_player_if_embedded()
		var moved: float = actor.position.distance_to(spot)
		check(moved >= 12 and moved <= 56, key + " recovers an old position locally")
		check(not actor.test_move(actor.global_transform, Vector2.ZERO, null, 0.08, true), key + " recovered position is walkable")
	await _use("MeiDoor")
	check(dialogue.is_active and not manager.is_transitioning, "daytime locked")
	dialogue.force_close()
	gs.set_clock(1080)
	check(current_scene.get_node("YSortRoot/MeiDoor").lamps == 1, "one lamp at home")
	await _use("MeiDoor")
	if not await _arrive("mei_home"):
		return
	var mei := current_scene.get_node("YSortRoot/Resident_grandma")
	var xing := current_scene.get_node("YSortRoot/Resident_florist")
	check(mei.visible and not xing.visible, "home alone before tea")
	gs.advance_story_event("bakery_first_taste", "1", "crust", true)
	gs.advance_story_event("shop_seedling", "1", "sunflower", true)
	await _use("Hearth")
	check(str(dialogue._current_node).contains("面包边"), "hearth remembers bakery choice")
	dialogue.force_close()
	await _use("Album")
	check(str(dialogue._current_node).contains("裙子"), "patchwork")
	dialogue.force_close()
	await _use("Resident_grandma")
	check(dialogue._current_story_id == "npc_grandma_hub" and str(dialogue._current_node).contains("我家杏儿"), "home greeting with quests intact")
	dialogue.force_close()
	await _use("FamilyTea")
	check(str(dialogue._current_node).contains("八点"), "host clue")
	dialogue.force_close()
	gs.set_clock(1200)
	current_scene.get_node("YSortRoot/Player").position = Vector2(160, 145)
	await create_timer(3.9).timeout
	check(mei.position.distance_to(Vector2(209,121)) < 2 and xing.visible and xing.position.distance_to(Vector2(111,121)) < 2, "both walk to tea")
	check(mei.sprite.animation == "idle_left" and xing.sprite.animation == "idle_right", "pair face one another")
	check(current_scene.try_trigger_ambient_pair_chatter().ok, "family chatter")
	await _use("FamilyTea")
	_choose(2)
	check(not gs.is_story_event_completed("family_tea"), "defer for later")
	await _use("FamilyTea")
	_choose(0 if spoon else 1)
	check(gs.get_story_event_state("family_tea").get("choice") == ("spoon" if spoon else "petals"), "family tea choice")
	await _use("FamilyTea")
	check(not gs.is_story_event_completed("family_return") and str(dialogue._current_node).contains("改天"), "no same-night completion")
	dialogue.force_close()
	await _view("mei", Vector2(169, 146))
	var file := "user://family_%d.json" % Time.get_ticks_usec()
	check(save.save_game(Vector2(160, 142), file), "save in house")
	gs.reset_new_game("白", "boy", "winter", "rainy")
	save.load_game(file)
	save.delete_save(file)
	gs.auto_day_cycle = false
	check(gs.current_scene_id == "mei_home" and gs.get_story_event_state("family_tea").get("choice") == ("spoon" if spoon else "petals"), "recipe persisted")
	gs.set_clock(1260)
	await create_timer(2.1).timeout
	check(mei.visible and not xing.visible, "visitor went home")
	await _use("ExitDoor", Vector2(0, -15))
	if not await _arrive("windmill_market"):
		return
	check(current_scene.get_node("YSortRoot/Player").position == Vector2(498,370), "east return")
	gs.current_day = 2
	gs.set_clock(1200)
	check(current_scene.get_node("YSortRoot/XingDoor").lamps == 2 and current_scene.get_node("YSortRoot/MeiDoor").lamps == 0, "hosting switches")
	await _view("cherry-lane", Vector2(376, 369))
	await _use("MeiDoor")
	check(dialogue.is_active and str(dialogue._current_node).contains("花窗屋"), "empty home redirects")
	dialogue.force_close()
	await _use("XingDoor")
	if not await _arrive("xing_home"):
		return
	await _use("Album")
	check(str(dialogue._current_node).contains("向日葵嫩叶"), "herbarium remembers nursery after reload")
	dialogue.force_close()
	await _use("Resident_florist")
	check(dialogue._current_story_id == "npc_florist_hub" and str(dialogue._current_node).contains("茶桌"), "florist remembers the recipe")
	dialogue.force_close()
	await _use("FamilyTea")
	check(dialogue._current_story_id == "family_return" and str(dialogue._current_node).contains("还你" if spoon else "多画了一瓣"), "return scene recalls tea")
	for i in 3:
		dialogue._on_box_advance_requested()
	check(gs.is_story_event_completed("family_return"), "third cup")
	await _view("xing", Vector2(154, 146))
	await _use("FamilyTea")
	check(str(dialogue._current_node).contains("小勺" if spoon else "杯垫"), "recurring tea")
	dialogue.force_close()
	var second_file := "user://cup_%d.json" % Time.get_ticks_usec()
	check(save.save_game(Vector2(160, 142), second_file), "save third cup")
	gs.story_events.clear()
	save.load_game(second_file)
	save.delete_save(second_file)
	check(gs.get_story_event_state("family_return").get("choice") == ("spoon" if spoon else "petals"), "cup survives reload")
	gs.set_clock(1320)
	await create_timer(2.3).timeout
	check(not current_scene.get_node("YSortRoot/Resident_florist").visible, "lights out")
	await _use("ExitDoor", Vector2(0, -15))
	if not await _arrive("windmill_market"):
		return
	check(current_scene.get_node("YSortRoot/Player").position == Vector2(254,366), "west return after hours")
	gs.current_day = 7
	gs.public_facilities["communal_table_stage"] = 2
	gs.set_clock(1170)
	check(gs.get_npc_current_location("grandma").scene == "station_path" and gs.get_npc_current_location("florist").scene == "station_path", "weekly meal wins")
	gs.set_weather("rainy")
	gs.set_clock(1200)
	check(Family.together(gs, "mei_home"), "supper after communal meal, even on a rainy night")
	gs.current_day = gs.FESTIVALS.spring.day
	gs.set_clock(1200)
	check(not Family.together(gs, "mei_home") and not Family.together(gs, "xing_home"), "festival overrides")
	print("Family visits failures=", failures)
	quit(int(failures > 0))
