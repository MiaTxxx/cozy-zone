extends SceneTree

var gs: Node
var manager: Node
var dialogue: Node
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)


func _arrive(id: String) -> bool:
	for i in 240:
		await physics_frame
		if current_scene != null and current_scene.scene_id == id and not manager.is_transitioning:
			dialogue.force_close()
			current_scene.get_node("YSortRoot/Player").set_physics_process(false)
			return true
	check(false, "failed to enter " + id)
	quit(1)
	return false


func _use(key: String, offset := Vector2(0, 16)) -> void:
	var player = current_scene.get_node("YSortRoot/Player")
	var target = current_scene.get_node("YSortRoot/" + key)
	player.global_position = target.global_position + offset
	player._update_facing(-offset.normalized())
	player._update_finder_position()
	player.camera.reset_smoothing()
	for frame in 4:
		await physics_frame
	# Closing dialogue debounces E for 160 ms of wall time, even at fixed FPS.
	while Time.get_ticks_msec() - player._last_dialogue_end_msec < 165:
		await create_timer(0.04).timeout
	player._refresh_interactable()
	check(player._active_target == target, key + " near player selected " + str(player._active_target))
	if player._active_target == target:
		var event := InputEventAction.new()
		event.action = "interact"
		event.pressed = true
		player._unhandled_input(event)
	await process_frame


func _shot(key: String) -> void:
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.godot/living-" + key + ".png")


func _run() -> void:
	gs = root.get_node("GameState")
	manager = root.get_node("SceneManager")
	dialogue = root.get_node("DialogueManager")
	var save = root.get_node("SaveManager")
	root.get_node("AudioManager").set("_server_audio_disabled", true)
	gs.reset_new_game("小满", "girl", "spring", "sunny")
	gs.set_flag("intro_seen")
	gs.auto_day_cycle = false
	gs.set_clock(540)
	var service = load("res://scripts/entities/market_service.gd")
	var stock: Dictionary = gs.inventory.duplicate(true)
	manager.transition_to("windmill_market")
	if not await _arrive("windmill_market"):
		return
	await _use("SecretDoor2")
	if not await _arrive("market_mill"):
		return
	check(not paused and not gs.has_open_modal(), "working mill is a live map")
	var keeper := current_scene.get_node("YSortRoot/MillKeeper")
	check(keeper.visible, "keeper takes the morning shift")
	var floor_art = current_scene.get_node("WorkshopFloor")
	await create_timer(2.6).timeout
	check(floor_art.turn > 0.0, "mill wheel turns")
	gs.reduce_motion = true
	var still: float = floor_art.turn
	await create_timer(0.2).timeout
	check(floor_art.turn == still, "reduced motion stops wheel")
	gs.reduce_motion = false
	await _shot("mill")
	gs.set_clock(550)
	await create_timer(0.95).timeout
	check(keeper.position == Vector2(78, 99), "keeper checks the wheat")
	gs.set_clock(580)
	await create_timer(0.95).timeout
	gs.set_clock(590)
	await create_timer(3.2).timeout
	check(not keeper.visible, "keeper walks out of mill before the shop shift")
	await _use("SecretDoor2")
	var puzzle = current_scene.get_node_or_null("YSortRoot/SecretDoor2/SecretRoom")
	if puzzle == null:
		push_error("millstone could not open stamp puzzle")
		quit(1)
		return
	for item in [0, 2, 1]:
		puzzle.target = item
		puzzle._use()
	check(gs.get_flag("secret_stamp_2", false), "borrowed wheat earns original stamp")
	check(puzzle.hint.text.contains("试吃"), "stamp leads to tasting")
	puzzle._close()
	await process_frame
	await _use("ExitDoor", Vector2(0, -14))
	if not await _arrive("windmill_market"):
		return
	check(current_scene.get_node("YSortRoot/Player").position.distance_to(Vector2(856, 478)) < 2, "mill return point")
	await _shot("street")
	var baker_door := current_scene.get_node("YSortRoot/BakeryDoor")
	var street_player = current_scene.get_node("YSortRoot/Player")
	street_player.position = baker_door.position + Vector2(-4,-25)
	await create_timer(0.3).timeout
	check(baker_door.self_modulate.a < 0.4, "bakery roof fades behind its wall")
	street_player.position = baker_door.position + Vector2(0,18)
	street_player.move_and_collide(Vector2(0,-40))
	check(street_player.position.y >= baker_door.position.y - 2, "bakery door blocks walking through")
	await create_timer(0.3).timeout
	check(is_equal_approx(baker_door.self_modulate.a, 1.0), "front view restored")
	gs.public_facilities.gulu_mushroom_stall = "quiet_edge"
	gs.story_events.valley_note_2 = {"step":"1|春|晴", "choice":"2", "completed":true}
	gs.current_day = 2
	var post = current_scene.find_child("NightShift", true, false)
	post.get_parent()._update_post()
	check(post.visible and post.text.contains("栗子") and post.get_parent().post.text.contains("咕噜"), "two independent notices")
	gs.story_events.valley_note_2.choice = "0"
	post.get_parent()._update_post()
	check(post.text.contains("面包"), "bread note follows original choice")
	gs.set_clock(479)
	await _use("BakeryDoor")
	check(dialogue.is_active and not manager.is_transitioning, "closed before eight")
	dialogue.force_close()
	gs.set_clock(480)
	await _use("BakeryDoor")
	if not await _arrive("market_bakery"):
		return
	keeper = current_scene.get_node("YSortRoot/MillKeeper")
	check(not keeper.visible, "keeper cannot work both rooms at eight")
	var grandma = current_scene.get_node("YSortRoot/BakeryGrandma")
	check(grandma.visible and grandma.is_in_group("giftable_npcs"), "grandma on early shift can accept gifts")
	check(gs.get_npc_current_location("grandma").scene == "market_bakery", "friends list points inside")
	await _use("BakeryGrandma", Vector2(0, 48))
	check(dialogue.is_active, "customer speaks across the desk")
	dialogue.force_close()
	gs.set_clock(500)
	await create_timer(3.0).timeout
	check(grandma.position == Vector2(260, 90), "checks the oven")
	gs.set_clock(520)
	await create_timer(0.3).timeout
	check(grandma.tray.visible, "carries a tray back from the oven")
	await create_timer(2.6).timeout
	check(grandma.position == Vector2(142, 72) and not grandma.tray.visible, "puts the tray down")
	gs.set_clock(550)
	await create_timer(1.2).timeout
	check(grandma.position == Vector2(92, 72), "sorts the bread shelf")
	gs.set_clock(590)
	await create_timer(1.2).timeout
	var customer = current_scene.get_node("YSortRoot/Player")
	customer.position = Vector2(158, 140)
	customer._update_facing(Vector2.UP)
	customer._update_finder_position()
	await physics_frame
	await physics_frame
	customer._refresh_interactable()
	gs.set_clock(610)
	await create_timer(5.0).timeout
	check(keeper.visible and keeper.direction == 0, "keeper reaches bakery counter")
	check(grandma.visible and grandma.sprite.animation == "idle_right", "overlap during handover")
	check(keeper.has_node("AmbientBubble"), "handover has a spoken reply")
	await _shot("bakery")
	await _use("MillKeeper", Vector2(0, 48))
	check(dialogue.is_active, "keeper answers from behind desk")
	dialogue.force_close()
	gs.set_clock(620)
	await create_timer(4.5).timeout
	check(not grandma.visible and not grandma.interact_area.monitorable, "morning shift walks out")
	check(gs.get_npc_current_location("grandma").scene == "cottage_yard", "returns to courtyard")
	await _use("TeaBook")
	check(dialogue.is_active, "tea table has a note")
	dialogue.force_close()
	check(service.reserved().is_empty(), "no gift before a choice")
	await _use("Oven")
	var pot := current_scene.get_node_or_null("CookingPot")
	check(pot != null and pot.visible, "indoor oven opens cooking")
	if pot != null:
		pot._close()
	await process_frame
	await _use("Crust")
	dialogue.force_close()
	await _use("Soup")
	dialogue.force_close()
	check(gs.get_story_event_state(service.TASTE).get("choice") == "crust", "first taste is stable")
	check(gs.inventory == stock and service.reserved().is_empty(), "free taste has no economic effects or early callback")
	var file := "user://market_life_%d.json" % Time.get_ticks_usec()
	check(save.save_game(Vector2(160,142), file), "save inside bakery")
	gs.reset_new_game("清空", "boy", "summer", "rainy")
	save.load_game(file)
	save.delete_save(file)
	check(gs.current_scene_id == "market_bakery", "room survives reload")
	gs.current_day += 1
	gs.set_clock(590)
	await _use("ExitDoor", Vector2(0, -14))
	if not await _arrive("windmill_market"):
		return
	await _use("BakeryDoor")
	if not await _arrive("market_bakery"):
		return
	check(service.reserved() == "crust", "next-day crust after reload")
	gs.set_weather("rainy", false)
	await create_timer(2.7).timeout
	check(current_scene.get_node("YSortRoot/BakeryGrandma").visible, "first shift opens in the rain")
	var hub = load("res://scripts/utils/story_data.gd").get_story("npc_grandma_hub")
	check(str(hub.pages).contains("左边那包"), "grandma remembers the crisp edge")
	await _shot("next-day")
	gs.add_item("floral_tea", 1)
	var worker = current_scene.get_node("YSortRoot/BakeryGrandma")
	var before_gift: int = gs.get_npc_friendship("grandma")
	var offered: Dictionary = worker.receive_gift("floral_tea")
	check(offered.ok and gs.get_npc_friendship("grandma") > before_gift, "bakery gift uses original friendship record")
	check(not worker.receive_gift("floral_tea").ok, "daily gift cap applies in bakery")
	await _use("Crust")
	check(dialogue.is_active, "breakfast note readable on return")
	dialogue.force_close()
	gs.set_weather("sunny", false)
	gs.story_events.erase(service.TASTE)
	await _use("Soup")
	dialogue.force_close()
	gs.current_day += 1
	check(service.reserved() == "soup", "alternate breakfast")
	gs.set_clock(1020)
	await _use("ExitDoor", Vector2(0,-14))
	if not await _arrive("windmill_market"):
		return
	check(current_scene.get_node("YSortRoot/Player").position.distance_to(Vector2(826,507)) < 2, "can still exit at closing")
	await _use("BakeryDoor")
	check(dialogue.is_active and not manager.is_transitioning, "closed at five")
	dialogue.force_close()
	gs.curated_core_mode = true
	gs.set_clock(840)
	current_scene._refresh_visitors()
	var tea := current_scene.get_node("YSortRoot/MarketStall_East1")
	var wen := current_scene.get_node("YSortRoot/VisitingNPC_wenjing")
	var actor = current_scene.get_node("YSortRoot/Player")
	actor.position = tea.position + Vector2(-13, 46)
	actor.camera.reset_smoothing()
	actor.prompt_label.hide()
	await create_timer(0.4).timeout
	var before: Vector2 = wen.position
	await _shot("sun")
	gs.set_weather("rainy", false)
	check(wen.position == before, "cloudburst does not teleport Wenjing")
	await create_timer(2.0).timeout
	check(current_scene.get_node("YSortRoot/VisitingNPC_wenjing") == wen, "same actor after weather change")
	check(wen.position.distance_to(before) > 20 and tea.DRY.has_point(tea.to_local(wen.position)), "walk under awning")
	check(not wen.get_node("Umbrella").visible and actor.get_node("Umbrella").visible, "only sheltered walker folds umbrella")
	await _shot("rain")
	await _use("MarketStall_East1/TeaCounter")
	pot = current_scene.get_node_or_null("CookingPot")
	check(pot != null and pot._cook_buttons.keys() == ["milk_tea"], "tea counter uses single real recipe")
	if pot != null:
		pot._close()
	gs.set_weather("sunny", false)
	await create_timer(1.8).timeout
	check(wen.position.distance_to(before) < 1, "returns to the queue")
	manager.transition_to("cottage_yard")
	if not await _arrive("cottage_yard"):
		return
	gs.set_clock(540)
	await physics_frame
	var home = current_scene.get_node("YSortRoot/VillagerGrandma")
	var note = current_scene.get_node("YSortRoot/GrandmaNote")
	check(not home.visible and note.visible, "absence note replaces grandma")
	await _use("GrandmaNote")
	check(dialogue.is_active, "can read the directions in the yard")
	dialogue.force_close()
	gs.set_clock(620)
	await physics_frame
	check(home.visible and not note.visible, "yard handover leaves no duplicate")
	await _use("VillagerGrandma")
	check(dialogue.is_active, "grandma still talks after returning")
	dialogue.force_close()
	gs.current_day = gs.FESTIVALS.spring.day
	gs.set_clock(540)
	check(gs.get_npc_current_location("grandma").is_festival and not home.visible, "festival takes priority over early shift")
	var ids := {}
	for child in current_scene.get_node("YSortRoot").get_children():
		if child.get("animal_id") != null and not child.name.begins_with("AmbientBird_"):
			check(not child.animal_id.is_empty() and not ids.has(child.animal_id), "no ornamental duplicates")
			ids[child.animal_id] = true
	check(ids.size() == 6 and ids.has("yard_cow") and ids.has("yard_sheep"), "six productive animals")
	print("Market life failures=", failures)
	quit(int(failures > 0))
