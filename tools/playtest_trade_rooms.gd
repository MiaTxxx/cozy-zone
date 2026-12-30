extends "res://tools/playtest_market_life.gd"


func _view(key: String, pos: Vector2) -> void:
	var player = current_scene.get_node("YSortRoot/Player")
	player.position = pos
	player.camera.reset_smoothing()
	player.prompt_label.hide()
	if DisplayServer.get_name() != "headless":
		await create_timer(2.4).timeout
		await _shot(key)


func _run() -> void:
	gs = root.get_node("GameState")
	manager = root.get_node("SceneManager")
	dialogue = root.get_node("DialogueManager")
	var save = root.get_node("SaveManager")
	root.get_node("AudioManager").set("_server_audio_disabled", true)
	gs.reset_new_game("阿竹", "girl", "spring", "sunny")
	gs.set_flag("intro_seen")
	gs.auto_day_cycle = false
	gs.set_clock(479)
	manager.transition_to("windmill_market")
	if not await _arrive("windmill_market"):
		return
	await _use("SmithDoor")
	check(dialogue.is_active and not manager.is_transitioning, "smithy locked before opening")
	dialogue.force_close()
	gs.set_clock(540)
	check(not current_scene.get_node("YSortRoot/BlacksmithNPC").visible, "no duplicate outside")
	await _view("shops", Vector2(760, 468))
	await _use("SmithDoor")
	if not await _arrive("market_smithy"):
		return
	var smith = current_scene.get_node("YSortRoot/ShopResident")
	check(smith.visible and smith.get_npc_id() == "blacksmith", "smith at work")
	await _view("smithy", Vector2(160, 144))
	await _use("LoftStairs")
	check(dialogue.is_active and not manager.is_transitioning, "private loft before supper")
	dialogue.force_close()
	var info: Dictionary = gs.get_tool_upgrade_info("water")
	gs.coins = 5000
	gs.add_item(info.ore_id, info.ore_count)
	await _use("IndoorAnvil")
	var tool = current_scene.get_node_or_null("ToolShop")
	check(tool != null and tool.visible, "upgrade menu")
	if tool != null:
		tool._on_upgrade("water")
		tool._close()
	check(gs.get_tool_level("water") == info.next_level and gs.coins == 5000 - info.coin_cost, "one upgrade charged")
	# Let the real player physics clear the hammer swing lock after closing.
	var actor := current_scene.get_node("YSortRoot/Player")
	actor.set_physics_process(true)
	await create_timer(0.5).timeout
	actor.set_physics_process(false)
	gs.set_clock(720)
	await create_timer(2.6).timeout
	check(not smith.visible, "lunch break")
	gs.set_clock(780)
	check(smith.visible, "afternoon shift")
	gs.set_clock(1140)
	await create_timer(2.6).timeout
	check(not smith.visible, "smith upstairs")
	await _use("LoftStairs")
	if not await _arrive("smith_loft"):
		return
	check(current_scene.get_node("YSortRoot/ShopResident").visible, "home for visiting hours")
	await _use("Carving")
	dialogue._on_box_advance_requested()
	dialogue._on_box_choice_selected(1)
	dialogue._on_box_advance_requested()
	check(gs.get_story_event_state("loft_ribbon").get("choice") == "blue", "ribbon dialogue branch")
	await _view("loft", Vector2(176, 140))
	gs.set_clock(1320)
	await _use("ExitDoor", Vector2(0, -14))
	if not await _arrive("market_smithy"):
		return
	check(current_scene.get_node("YSortRoot/Player").position == Vector2(296, 129), "back at stairs")
	await _use("ExitDoor", Vector2(0, -14))
	if not await _arrive("windmill_market"):
		return
	check(current_scene.get_node("YSortRoot/Player").position == Vector2(690, 426), "smithy return")
	await _use("SeedsDoor")
	check(dialogue.is_active and not manager.is_transitioning, "seed shop closed")
	dialogue.force_close()
	gs.set_clock(900)
	check(not current_scene.has_node("YSortRoot/VisitingNPC_florist"), "florist no longer in street")
	await _use("SeedsDoor")
	if not await _arrive("market_seeds"):
		return
	check(current_scene.get_node("YSortRoot/ShopResident").visible, "florist at her trays")
	await _view("seeds", Vector2(156, 140))
	await _use("SeedCounter")
	var shop = current_scene.get_node_or_null("SeedShop")
	check(shop != null and shop.visible, "seed purchase menu")
	if shop != null:
		var crop = gs.get_seed_shop_stock()[0]
		var before: int = gs.get_item_count(crop.seed_id)
		var coins: int = gs.coins
		shop._on_buy(crop.seed_id, crop.price)
		shop._close()
		check(gs.get_item_count(crop.seed_id) == before + 1 and gs.coins == coins - crop.price, "one seed charged")
	await _use("Nursery")
	dialogue.force_close()
	var day := int(gs.get_story_event_state("shop_seedling").get("step", 0))
	check(day == gs.get_absolute_day(), "tray planted today")
	var file := "user://trade_visit_%d.json" % Time.get_ticks_usec()
	check(save.save_game(Vector2(160, 142), file), "save in shop")
	gs.reset_new_game("空", "boy", "summer", "rainy")
	save.load_game(file)
	save.delete_save(file)
	check(gs.current_scene_id == "market_seeds" and gs.get_story_event_state("loft_ribbon").get("choice") == "blue", "personal keepsake reloaded")
	gs.current_day += 1
	gs.set_clock(930)
	await _use("Nursery")
	check(str(dialogue._current_node).contains("新叶") and int(gs.get_story_event_state("shop_seedling").step) == day, "sprouts on next visit without reset")
	dialogue.force_close()
	gs.set_clock(1020)
	await create_timer(3.3).timeout
	check(not current_scene.get_node("YSortRoot/ShopResident").visible, "closing shift")
	await _use("ExitDoor", Vector2(0, -14))
	if not await _arrive("windmill_market"):
		return
	check(current_scene.get_node("YSortRoot/Player").position == Vector2(826, 581), "seed shop return")
	manager.transition_to("station_path")
	if not await _arrive("station_path"):
		return
	var keepsake = current_scene.get_node("YSortRoot/WindowHorse")
	check(keepsake.visible and keepsake.ribbon == "blue", "chosen horse reaches station after reload and dawn")
	await _view("window-horse", Vector2(593, 383))
	await _use("WindowHorse")
	check(str(dialogue._current_node).contains("星夜蓝"), "station visit recalls the choice")
	dialogue.force_close()
	gs.current_day = gs.FESTIVALS.spring.day
	gs.set_clock(900)
	check(gs.get_npc_current_location("blacksmith").is_festival and gs.get_npc_current_location("florist").is_festival, "festival overrides work")
	print("Trade room failures=", failures)
	quit(int(failures > 0))
