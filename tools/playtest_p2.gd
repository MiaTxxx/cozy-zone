extends SceneTree

var failures := 0
var out_dir := "res://tools/_playtest"


func _initialize() -> void:
	call_deferred("_run")


func _check(ok: bool, msg: String) -> void:
	if not ok:
		failures += 1
		push_error("P2 FAIL: " + msg)
	else:
		print("P2 OK: " + msg)


func _capture(filename: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	for _i in range(4):
		await process_frame
	var img := root.get_texture().get_image()
	if img != null and not img.is_empty():
		img.save_png(out_dir + "/" + filename)
		print("SHOT: " + out_dir + "/" + filename)


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
	var gs = root.get_node("GameState")
	var sm = root.get_node("SaveManager")
	var am = root.get_node("AudioManager")
	am.set("_server_audio_disabled", true)

	# 1. Free-tilling sandbox farming + AoE watering + fertilizer + TargetReticle
	gs.reset_new_game("P2验收", "boy", "spring", "sunny", true)
	gs.set_flag("intro_seen", true)
	gs.unlock_tool("shovel")
	gs.unlock_tool("pickaxe")
	gs.tool_levels["water"] = 3 # Gold 3x3
	gs.add_item("pumpkin_seed", 4)
	gs.add_item("speed_gro", 2)
	gs.add_item("wood_chest", 1)
	gs.add_item("carrot", 5)

	var yard = (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard)
	current_scene = yard
	await physics_frame
	await process_frame

	var player: CharacterBody2D = yard.get_node("YSortRoot/Player")
	# Move to open grass south-east of cottage yard entrance (clear of fences/props)
	var farm_center: Vector2 = gs.snap_farm_pos(Vector2(66.0 * 16.0, 42.0 * 16.0))
	player.global_position = farm_center + Vector2(-48.0, 26.0)
	player.set("facing", Vector2.UP)
	player.set("facing_dir_name", "up")
	player.call("_update_finder_position")
	gs.set_active_tool("shovel")
	await physics_frame
	player.call("_refresh_interactable")
	var reticle: Node2D = player.get_node("TargetReticle")
	_check(reticle != null and reticle.visible, "TargetReticle visible on tillable grass with shovel")

	# Till a 3x1 row of free sandbox plots
	var till_pts := [farm_center + Vector2(-32, 0), farm_center, farm_center + Vector2(32, 0)]
	var free_ids: Array[String] = []
	for pt in till_pts:
		_check(bool(yard.call("try_till_at", pt, player)), "try_till_at succeeded at " + str(pt))
		free_ids.append(gs.make_free_plot_id("cottage_yard", pt))
	await physics_frame

	# Plant pumpkin on ALL 3 free plots (no crop-lock!)
	gs.set_active_seed("pumpkin_seed")
	gs.set_active_tool("seed")
	for fid in free_ids:
		var pn: Node2D = yard.get_node("YSortRoot/FreePlot_" + fid)
		pn.call("interact", player)
		_check(str(gs.get_farm_plot(fid).get("crop", "")) == "pumpkin", "Planted pumpkin on free plot " + fid)

	# Apply speed_gro fertilizer to center plot
	gs.active_fertilizer_id = "speed_gro"
	var center_plot: Node2D = yard.get_node("YSortRoot/FreePlot_" + free_ids[1])
	_check(bool(gs.apply_fertilizer(free_ids[1], "speed_gro")), "Applied speed_gro to center plot")
	gs.active_fertilizer_id = ""
	center_plot.call("_refresh_visual")

	# Also test Gold AoE watering from center plot -> waters all 3!
	gs.set_active_tool("water")
	gs.water_can_charges = 50
	player.global_position = farm_center + Vector2(0, 22)
	player.set("facing", Vector2.UP)
	player.set("facing_dir_name", "up")
	player.call("_update_finder_position")
	await physics_frame
	player.call("_refresh_interactable")
	center_plot.call("interact", player)
	var watered_cnt := 0
	for fid in free_ids:
		if bool(gs.get_farm_plot(fid).get("watered", false)):
			watered_cnt += 1
	_check(watered_cnt == 3, "Gold watering can AoE watered all 3 adjacent plots (got %d)" % watered_cnt)
	await _capture("p2_01_free_farm_aoe.png")

	# 2. Place & open wood_chest, deposit, quick stack, withdraw, save/load, reclaim
	player.global_position = farm_center + Vector2(0, 46)
	player.set("facing", Vector2.RIGHT)
	player.set("facing_dir_name", "right")
	_check(bool(yard.call("place_machine_near_player", "wood_chest")), "Placed wood_chest")
	var chest_uid := ""
	for m in gs.placed_machines:
		if str(m.get("machine_id", "")) == "wood_chest":
			chest_uid = str(m.get("uid", ""))
	_check(not chest_uid.is_empty(), "Found placed wood_chest uid")
	var moved := int(gs.chest_deposit(chest_uid, "carrot", 3))
	_check(moved == 3, "Deposited 3 carrots into chest")
	var qs := int(gs.chest_quick_stack(chest_uid))
	_check(qs == 2, "Quick-stacked remaining 2 carrots into chest")

	var chest_node: Node = yard.get_node("YSortRoot/Machine_" + chest_uid)
	chest_node.call("interact", player)
	await _capture("p2_02_chest_modal.png")
	for c in yard.get_children():
		if c.has_method("open_chest"):
			c.call("_close")
	await process_frame

	# Refuse reclaiming non-empty chest, succeed after emptying
	_check(not bool(gs.remove_machine(chest_uid).get("ok", true)), "Cannot reclaim non-empty wood_chest")
	_check(int(gs.chest_withdraw(chest_uid, "carrot", 5)) == 5, "Withdrew all carrots from chest")
	chest_node.call("apply_tool_hit", player, "pickaxe")
	_check(gs.get_item_count("wood_chest") == 1, "Reclaimed empty wood_chest with pickaxe")

	# Save/load roundtrip preserves tilled_plots & plot_fertilizers
	var p2_save := "user://p2_verify_save.json"
	_check(bool(sm.save_game(player.global_position, p2_save)), "P2 save ok")
	gs.tilled_plots.clear()
	gs.plot_fertilizers.clear()
	_check(bool(sm.load_game(p2_save).get("ok", false)), "P2 load ok")
	_check(gs.tilled_plots.size() == 3, "Restored 3 free tilled plots")
	_check(str(gs.plot_fertilizers.get(free_ids[1], "")) == "speed_gro", "Restored plot fertilizer")
	sm.delete_save(p2_save)

	current_scene = null
	yard.queue_free()
	await process_frame

	# 3. Retro TV + Queen of Sauce recipe unlock + Cooking Pot
	var interior = (load("res://scenes/world/cottage_interior.tscn") as PackedScene).instantiate()
	root.add_child(interior)
	current_scene = interior
	await process_frame
	var tv_node: Node = interior.get_node_or_null("YSortRoot/RetroTV")
	_check(tv_node != null, "cottage_interior has RetroTV")
	if tv_node != null:
		tv_node.call("interact", interior.get_node("YSortRoot/Player"))
		await process_frame
		for c in interior.get_children():
			if c.has_method("open_tv"):
				c.call("_on_sauce")
				await _capture("p2_03_retro_tv.png")
				c.call("_close")
	await process_frame
	_check(gs.unlocked_recipes.size() == gs.STARTER_COOK_RECIPES.size() + 1, "Queen of Sauce unlocked 1st new TV recipe (got %d)" % gs.unlocked_recipes.size())
	_check(gs.is_recipe_unlocked("pumpkin_soup"), "pumpkin_soup is now unlocked")
	current_scene = null
	interior.queue_free()
	await process_frame

	# 4. Minecart Fast Travel modal
	var stn = (load("res://scenes/world/station_path.tscn") as PackedScene).instantiate()
	root.add_child(stn)
	current_scene = stn
	await process_frame
	var mc_node: Node = stn.get_node_or_null("YSortRoot/MinecartStation")
	_check(mc_node != null, "station_path has MinecartStation")
	gs.set_flag("minecart_unlocked", true)
	if mc_node != null:
		mc_node.call("interact", stn.get_node("YSortRoot/Player"))
		await _capture("p2_04_minecart_modal.png")
		for c in stn.get_children():
			if c.has_method("open_minecart"):
				c.call("_close")
	current_scene = null
	stn.queue_free()
	await process_frame

	# 5. Seed Shop shows fertilizers too
	var shop := (load("res://scenes/ui/seed_shop.tscn") as PackedScene).instantiate()
	root.add_child(shop)
	shop.call("open_shop")
	await process_frame
	var grid: GridContainer = shop.get_node("Root/Panel/Margin/VBox/Scroll/Grid")
	_check(grid.get_child_count() == gs.SEED_PRICES.size() + gs.FERTILIZER_DEFS.size(), "SeedShop displays seeds + fertilizers (%d)" % grid.get_child_count())
	await _capture("p2_05_seed_shop_fert.png")
	shop.call("_close")
	await process_frame

	print("P2 PLAYTEST COMPLETE: failures=%d" % failures)
	quit(1 if failures else 0)
