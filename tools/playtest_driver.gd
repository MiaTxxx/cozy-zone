extends SceneTree

# GodotMCP-equivalent runtime driver: boots the real game, injects input,
# captures screenshots and telemetry. Never hangs: hard watchdog quits at 75s.

var player: CharacterBody2D = null
var _shot_dir := "res://tools/_playtest"
var _finished := false


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _key(code: int, pressed: bool) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = pressed
	Input.parse_input_event(ev)


func _tap(code: int) -> void:
	_key(code, true)
	await process_frame
	_key(code, false)


func _shot(name: String) -> void:
	await process_frame
	await process_frame
	var img := root.get_texture().get_image()
	if img != null:
		img.save_png("%s/%s.png" % [_shot_dir, name])
		print("SHOT %s %dx%d" % [name, img.get_width(), img.get_height()])


func _cam_reset() -> void:
	if player == null or not is_instance_valid(player):
		return
	var cam := player.get_node_or_null("Camera2D") as Camera2D
	if cam != null:
		cam.reset_smoothing()


func _log(tag: String) -> void:
	if player == null or not is_instance_valid(player):
		return
	var gs := root.get_node("GameState")
	print("PLAYTEST %s pos=%s tool=%s coins=%d wood=%d energy=%.0f clock=%s day=%d" % [
		tag, player.global_position, gs.active_tool, gs.coins, gs.get_item_count("wood"),
		gs.energy, gs.get_clock_text(), gs.current_day,
	])


func _clear_dialogue(max_pages: int = 12) -> void:
	var dm := root.get_node("DialogueManager")
	for i in range(max_pages):
		if not bool(dm.get("is_active")):
			return
		await _tap(KEY_E)
		await create_timer(0.20).timeout
	await create_timer(0.15).timeout


func _find_first_rock(node: Node) -> Node:
	if node is Area2D and str(node.get("kind")) in ["ore", "boulder"]:
		return node
	for child in node.get_children():
		var found := _find_first_rock(child)
		if found != null:
			return found
	return null


func _find_node_exact(node: Node, wanted: String) -> Node:
	if str(node.name) == wanted:
		return node
	for child in node.get_children():
		var found := _find_node_exact(child, wanted)
		if found != null:
			return found
	return null


func _find_node_named(node: Node, wanted: String) -> Node:
	if node == null or node.is_queued_for_deletion():
		return null
	if str(node.name).begins_with(wanted):
		return node
	for child in node.get_children():
		var found := _find_node_named(child, wanted)
		if found != null:
			return found
	return null


func _find_shop(node: Node, root_name: String) -> Node:
	if node is CanvasLayer and str(node.name).begins_with(root_name):
		return node
	for child in node.get_children():
		var found := _find_shop(child, root_name)
		if found != null:
			return found
	return null


func _find_summary(node: Node) -> Node:
	if node is CanvasLayer and str(node.name).begins_with("DaySummary"):
		return node
	for child in node.get_children():
		var found := _find_summary(child)
		if found != null:
			return found
	return null


func _dismiss_summary() -> void:
	var summary := _find_summary(root)
	if summary != null:
		if summary.has_method("_close"):
			summary.call("_close")
		else:
			summary.queue_free()
	if paused:
		paused = false
	await create_timer(0.3).timeout


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_shot_dir))
	create_timer(110.0).timeout.connect(func() -> void:
		print("PLAYTEST WATCHDOG")
		quit(2)
	)
	var gs := root.get_node("GameState")
	var am := root.get_node("AudioManager")
	gs.reset_new_game("林阳", "boy", "spring", "sunny")
	for t in gs.TOOL_ORDER:
		gs.unlock_tool(t)
	gs.set_player_appearance("sunnyside", "curlyhair")

	var title_scene := (load("res://scenes/ui/title_screen.tscn") as PackedScene).instantiate()
	root.add_child(title_scene)
	await create_timer(0.6).timeout
	await _shot("00_title_screen")
	title_scene.queue_free()
	await process_frame

	var station := (load("res://scenes/world/station_path.tscn") as PackedScene).instantiate()
	root.add_child(station)
	player = station.get_node("YSortRoot/Player")
	await create_timer(0.6).timeout
	await _clear_dialogue()
	await create_timer(0.4).timeout
	await _shot("01_station_spawn")
	_log("spawn")

	_key(KEY_D, true)
	await create_timer(1.0).timeout
	_key(KEY_D, false)
	await _shot("02_walk_right")
	_log("after_walk")

	await _tap(KEY_B)
	await create_timer(0.35).timeout
	await _shot("03_backpack")
	var bp_node := _find_node_named(station, "BackpackModal")
	if bp_node != null and bp_node.has_method("_switch_tab"):
		bp_node.call("_switch_tab", "skills")
		await create_timer(0.25).timeout
		await _shot("03b_backpack_skills")
		bp_node.call("_switch_tab", "social")
		await create_timer(0.25).timeout
		await _shot("03c_backpack_social")
		bp_node.call("_switch_tab", "map")
		await create_timer(0.25).timeout
		await _shot("03d_backpack_map")
	await _tap(KEY_B)
	await create_timer(0.35).timeout
	print("PLAYTEST paused_after_backpack=", paused)

	var tree := station.get_node("YSortRoot/StationSpruce_1")
	gs.set_active_tool("axe")
	player.global_position = tree.global_position + Vector2(0, 15)
	player.set("facing", Vector2.UP)
	player.set("facing_dir_name", "up")
	player.call("_update_finder_position")
	_cam_reset()
	await create_timer(0.35).timeout
	await _shot("04_tree_target")

	# Hold F to prove hold-to-repeat chopping and stamina drain.
	_key(KEY_F, true)
	await create_timer(1.55).timeout
	_key(KEY_F, false)
	await create_timer(0.55).timeout
	await _shot("05_chop_hold")
	_log("after_chop_hold")
	await create_timer(1.6).timeout
	await _shot("06_tree_falling_or_stump")
	_log("after_fall")

	var dig := station.get_node("YSortRoot/StationDigSpot")
	gs.set_active_tool("shovel")
	player.global_position = dig.global_position + Vector2(0, 12)
	player.set("facing", Vector2.UP)
	player.set("facing_dir_name", "up")
	player.call("_update_finder_position")
	_cam_reset()
	await create_timer(0.3).timeout
	await _tap(KEY_F)
	await create_timer(0.7).timeout
	await _shot("07_dig_result")
	_log("after_dig")

	station.queue_free()
	await process_frame

	var yard := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard)
	player = yard.get_node("YSortRoot/Player")
	await _clear_dialogue()
	await create_timer(0.5).timeout
	var plot := yard.get_node("YSortRoot/FarmPlotCarrot")
	gs.add_item("carrot_seed", 3)
	gs.set_active_tool("seed")
	player.global_position = plot.global_position + Vector2(0, 12)
	player.set("facing", Vector2.UP)
	player.set("facing_dir_name", "up")
	player.call("_update_finder_position")
	_cam_reset()
	await create_timer(0.3).timeout
	await _shot("08_farm_target")
	await _tap(KEY_F)
	await create_timer(0.55).timeout
	await _shot("09_planted")
	print("PLAYTEST planted=", gs.get_farm_plot("yard_plot_carrot"), " energy=", gs.energy)
	gs.set_active_tool("water")
	await _tap(KEY_F)
	await create_timer(0.55).timeout
	await _shot("10_watered")
	print("PLAYTEST watered=", gs.get_farm_plot("yard_plot_carrot"), " energy=", gs.energy)

	# Ship some produce, then sleep and inspect the mandatory morning summary.
	gs.add_item("carrot", 3)
	gs.add_item("wood", 2)
	gs.ship_all_sellable()
	gs.set_clock(22 * 60 + 30)
	await create_timer(0.3).timeout
	var tint_node := yard.get_node_or_null("DayNightTint") as CanvasModulate
	print("PLAYTEST tint=", str(tint_node.color) if tint_node != null else "NONE")
	await _shot("11_night_tint")
	gs.sleep_to_next_day()
	await create_timer(0.6).timeout
	await _shot("12_day_summary")
	print("PLAYTEST shipping=", gs.last_shipping_report)
	await _dismiss_summary()
	await create_timer(0.3).timeout
	await _shot("13_morning")

	yard.queue_free()
	await process_frame

	var lake := (load("res://scenes/world/mirror_lake.tscn") as PackedScene).instantiate()
	root.add_child(lake)
	player = lake.get_node("YSortRoot/Player")
	await _clear_dialogue()
	await create_timer(0.5).timeout
	var fish := lake.get_node("YSortRoot/LakeFishSpot_1")
	gs.set_active_tool("rod")
	player.global_position = fish.global_position + Vector2(0, -12)
	player.set("facing", Vector2.DOWN)
	player.set("facing_dir_name", "down")
	player.call("_update_finder_position")
	_cam_reset()
	await create_timer(0.35).timeout
	print("PLAYTEST fish_overlaps=", player.get_node("InteractionFinder").get_overlapping_areas(), " player=", player.global_position, " fish=", fish.global_position)
	await _tap(KEY_F)
	await create_timer(0.7).timeout
	await _shot("14_fishing_cast")
	await create_timer(1.0).timeout
	await _shot("15_fishing_minigame")
	var mini := _find_node_named(lake, "FishingMinigame")
	if mini != null:
		_key(KEY_F, true)
		await create_timer(1.1).timeout
		await _shot("16_fishing_reeling")
		_key(KEY_F, false)
		# The minigame can legitimately win during the 1.1 s hold and free itself.
		if is_instance_valid(mini) and not mini.is_queued_for_deletion():
			mini.call("force_resolve", true)
		await create_timer(0.45).timeout
	await _shot("17_fishing_caught")
	_log("after_fish")

	lake.queue_free()
	await process_frame

	# Market: seed shop + blacksmith tool upgrade.
	var market := (load("res://scenes/world/windmill_market.tscn") as PackedScene).instantiate()
	root.add_child(market)
	player = market.get_node("YSortRoot/Player")
	await _clear_dialogue()
	await create_timer(0.5).timeout
	var blacksmith := market.get_node("YSortRoot/BlacksmithNPC")
	gs.add_item("iron_ore", 2)
	player.global_position = blacksmith.global_position + Vector2(0, 16)
	player.set("facing", Vector2.UP)
	player.set("facing_dir_name", "up")
	player.call("_update_finder_position")
	_cam_reset()
	await create_timer(0.35).timeout
	await _tap(KEY_G)
	await create_timer(0.45).timeout
	await _shot("18_gift_blacksmith")
	print("PLAYTEST blacksmith_friendship=", gs.get_npc_friendship("blacksmith"), " hearts=", gs.get_npc_hearts("blacksmith"))
	await create_timer(0.6).timeout

	for stall in ["MarketStall_2","MarketStall_1"]:
		var booth := market.get_node("YSortRoot/"+stall)
		player.global_position = booth.global_position + Vector2(0, 16)
		player.call("_update_facing", Vector2.UP)
		player.call("_update_finder_position")
		_cam_reset()
		await create_timer(0.4).timeout
		await _tap(KEY_E)
		await create_timer(0.5).timeout
		if stall=="MarketStall_2":
			await create_timer(1.6).timeout
		await _shot("18_"+stall)
		if stall=="MarketStall_2":
			await _clear_dialogue()
		if stall=="MarketStall_1":
			var kitchen := _find_shop(market,"CookingPot")
			if kitchen != null:
				kitchen.call("_close")
			else:
				push_error("Bakery did not open")
			await create_timer(0.25).timeout

	var seed_shop_node := market.get_node("YSortRoot/MarketSeedShop")
	player.global_position = seed_shop_node.global_position + Vector2(0, 16)
	player.set("facing", Vector2.UP)
	player.set("facing_dir_name", "up")
	player.call("_update_finder_position")
	_cam_reset()
	await create_timer(0.3).timeout
	await _tap(KEY_E)
	await create_timer(0.5).timeout
	await _shot("19_seed_shop")
	var shop := _find_shop(market, "SeedShop")
	if shop != null:
		shop.call("_on_buy", "carrot_seed", 5)
		await create_timer(0.25).timeout
		await _shot("20_seed_bought")
		shop.call("_close")
	await create_timer(0.3).timeout

	var quest_board_node := market.get_node("YSortRoot/MarketQuestBoard")
	player.global_position = quest_board_node.global_position + Vector2(0, 16)
	player.set("facing", Vector2.UP)
	player.set("facing_dir_name", "up")
	player.call("_update_finder_position")
	_cam_reset()
	await create_timer(0.35).timeout
	await _tap(KEY_E)
	await create_timer(0.5).timeout
	await _shot("21_quest_board")
	var board := _find_shop(market, "QuestBoard")
	if board != null and gs.available_quests.size() > 0:
		board.call("_on_accept", str(gs.available_quests[0].get("id", "")))
		await create_timer(0.3).timeout
		await _shot("22_quest_accepted")
		board.call("_close")
	await create_timer(0.3).timeout
	await _tap(KEY_J)
	await create_timer(0.45).timeout
	await _shot("23_journal")
	var journal := _find_shop(market, "QuestBoard")
	if journal != null:
		journal.call("_close")
	await create_timer(0.3).timeout
	print("PLAYTEST quests_active=", gs.active_quests.size(), " available=", gs.available_quests.size())

	gs.coins = 1200
	gs.add_item("rock", 5)
	var anvil := market.get_node("YSortRoot/Anvil")
	player.global_position = anvil.global_position + Vector2(0, 16)
	player.set("facing", Vector2.UP)
	player.set("facing_dir_name", "up")
	player.call("_update_finder_position")
	_cam_reset()
	await create_timer(0.3).timeout
	await _tap(KEY_E)
	await create_timer(0.5).timeout
	await _shot("24_tool_shop")
	var tool_shop := _find_shop(market, "ToolShop")
	if tool_shop != null:
		tool_shop.call("_on_upgrade", "axe")
		await create_timer(0.3).timeout
		await _shot("25_axe_upgraded")
		print("PLAYTEST axe_level=", gs.get_tool_level("axe"), " name=", gs.get_tool_display_name("axe"), " coins=", gs.coins)
		tool_shop.call("_close")
	await create_timer(0.3).timeout
	market.queue_free()
	await process_frame

	# Mine: generated floor, slimes, sword combat and rock breaking.
	gs.enter_mine_floor(1)
	var mine := (load("res://scenes/world/mine.tscn") as PackedScene).instantiate()
	root.add_child(mine)
	player = mine.get_node("YSortRoot/Player")
	await create_timer(0.8).timeout
	_cam_reset()
	await _shot("26_mine_floor")
	print("PLAYTEST mine floor=", gs.mine_floor, " health=", gs.health)
	var slime_node := _find_node_named(mine, "Slime_0")
	gs.set_active_tool("sword")
	if slime_node != null:
		player.global_position = slime_node.global_position + Vector2(0, 22)
		player.set("facing", Vector2.UP)
		player.set("facing_dir_name", "up")
		player.call("_update_finder_position")
		_cam_reset()
		await create_timer(0.35).timeout
		await _shot("27_mine_slime")
		for _i in range(4):
			await _tap(KEY_F)
			await create_timer(0.35).timeout
		await _shot("28_sword_combat")
		print("PLAYTEST after_combat health=", gs.health, " slime_valid=", is_instance_valid(slime_node))
	var rock_node := _find_first_rock(mine)
	gs.set_active_tool("pickaxe")
	if rock_node != null:
		player.global_position = rock_node.global_position + Vector2(0, 18)
		player.set("facing", Vector2.UP)
		player.set("facing_dir_name", "up")
		player.call("_update_finder_position")
		_cam_reset()
		await create_timer(0.3).timeout
		_key(KEY_F, true)
		await create_timer(1.1).timeout
		_key(KEY_F, false)
		await create_timer(0.35).timeout
		await _shot("29_mine_rock_break")
		print("PLAYTEST mine rocks cleared=", mine.get("_rocks_cleared"), " ladder=", mine.get_node_or_null("YSortRoot/MineLadder") != null)
	var elevator := _find_node_named(mine, "MineElevator")
	if elevator != null:
		player.global_position = elevator.global_position + Vector2(0, 16)
		player.set("facing", Vector2.UP)
		player.set("facing_dir_name", "up")
		player.call("_update_finder_position")
		_cam_reset()
		await create_timer(0.3).timeout
		await _tap(KEY_E)
		await create_timer(0.45).timeout
		await _shot("30_mine_elevator")
		var elev_ui := _find_node_exact(mine, "MineElevatorUI")
		if elev_ui != null:
			elev_ui.call("_close")
		await create_timer(0.3).timeout
	mine.queue_free()
	await process_frame

	# Cottage kitchen cooking.
	var cottage := (load("res://scenes/world/cottage_interior.tscn") as PackedScene).instantiate()
	root.add_child(cottage)
	player = cottage.get_node("YSortRoot/Player")
	await _clear_dialogue()
	await create_timer(0.5).timeout
	var table := cottage.get_node("YSortRoot/DiningTable")
	gs.add_item("egg", 1)
	gs.add_item("milk", 1)
	player.global_position = table.global_position + Vector2(0, 16)
	player.set("facing", Vector2.UP)
	player.set("facing_dir_name", "up")
	player.call("_update_finder_position")
	_cam_reset()
	await create_timer(0.35).timeout
	await _tap(KEY_E)
	await create_timer(0.45).timeout
	await _shot("31_cooking_pot")
	var cook_ui := _find_node_named(cottage, "CookingPot")
	if cook_ui != null:
		cook_ui.call("_on_cook", "fried_egg")
		await create_timer(0.3).timeout
		await _shot("32_cooked")
		cook_ui.call("_close")
	await create_timer(0.3).timeout
	cottage.queue_free()
	await process_frame

	# Station community center bundles.
	var station2 := (load("res://scenes/world/station_path.tscn") as PackedScene).instantiate()
	root.add_child(station2)
	player = station2.get_node("YSortRoot/Player")
	await create_timer(0.5).timeout
	await _clear_dialogue()
	await create_timer(0.3).timeout
	var cc := station2.get_node("YSortRoot/CommunityCenterChest")
	player.global_position = cc.global_position + Vector2(0, 16)
	player.set("facing", Vector2.UP)
	player.set("facing_dir_name", "up")
	player.call("_update_finder_position")
	_cam_reset()
	await create_timer(0.35).timeout
	await _tap(KEY_E)
	await create_timer(0.45).timeout
	await _shot("33_community_center")
	var cc_ui := _find_node_exact(station2, "CommunityCenter")
	if cc_ui != null:
		cc_ui.call("_close")
	station2.queue_free()
	await process_frame
	print("PLAYTEST DONE")
	_finished = true
	am.stop_all()
	await create_timer(0.15).timeout
	am._exit_tree()
	quit(0)
