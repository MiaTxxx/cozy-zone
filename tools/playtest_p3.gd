extends SceneTree

var failures := 0
var out_dir := "res://tools/_playtest"


func _initialize() -> void:
	call_deferred("_run")


func _check(ok: bool, msg: String) -> void:
	if not ok:
		failures += 1
		push_error("P3 FAIL: " + msg)
	else:
		print("P3 OK: " + msg)


func _capture(filename: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	for _i in range(5):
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

	# 1. Frost Mine (Floor 20) with lantern glow, new enemies (Rock Crab/Ghost/Frost Slime), combat crit & HP bar
	gs.reset_new_game("P3验收", "girl", "spring", "sunny", true)
	gs.set_flag("intro_seen", true)
	gs.unlock_tool("sword")
	gs.unlock_tool("pickaxe")
	gs.add_item("glow_ring", 1)
	gs.add_item("ruby_ring", 1)
	gs.add_item("space_boots", 1)
	gs.add_item("starlight_lantern", 1)
	gs.add_item("triple_espresso", 1)
	gs.add_item("geode", 2)
	gs.add_item("omni_geode", 2)
	gs.coins = 500
	_check(bool(gs.equip_item("glow_ring")), "Equipped glow_ring")
	_check(bool(gs.equip_item("ruby_ring")), "Equipped ruby_ring")
	_check(bool(gs.equip_item("space_boots")), "Equipped space_boots")
	_check(gs.get_player_defense() >= 5, "Defense reflects space_boots (+5)")
	gs.energy = 100.0
	gs.eat_item("triple_espresso")
	_check(gs.get_move_speed_multiplier() > 1.25, "Speed buff + boots stack (>1.25)")

	gs.enter_mine_floor(20)
	var mine_frost = (load("res://scenes/world/mine.tscn") as PackedScene).instantiate()
	root.add_child(mine_frost)
	current_scene = mine_frost
	await physics_frame
	await process_frame
	var f_player: Node2D = mine_frost.get_node("YSortRoot/Player")
	_check(f_player.get_node_or_null("PlayerLanternGlow") != null, "Mine attaches PlayerLanternGlow")
	var first_slime: Node2D = mine_frost.get_node_or_null("YSortRoot/Slime_1")
	if first_slime != null:
		first_slime.global_position = f_player.global_position + Vector2(20, 0)
		first_slime.call("take_damage", 10, f_player.global_position)
		_check(first_slime.get_node_or_null("ColorRect") != null or int(first_slime.get("hp")) < int(first_slime.get("max_hp")), "Frost enemy damaged cleanly")
	await _capture("p3_01_frost_mine.png")
	current_scene = null
	mine_frost.queue_free()
	await process_frame

	# 2. Lava Mine (Floor 35)
	gs.enter_mine_floor(35)
	var mine_lava = (load("res://scenes/world/mine.tscn") as PackedScene).instantiate()
	root.add_child(mine_lava)
	current_scene = mine_lava
	await physics_frame
	await process_frame
	await _capture("p3_02_lava_mine.png")
	current_scene = null
	mine_lava.queue_free()
	await process_frame

	# 3. Deep Fishing + Treasure Chest + Size Record
	var catch_info: Dictionary = gs.roll_fish_catch("mirror_lake", true)
	_check(gs.FISH_CATALOG.has(str(catch_info.get("id", ""))), "roll_fish_catch returns valid catalog fish: " + str(catch_info.get("id", "")))
	_check(bool(gs.record_fish_catch(str(catch_info["id"]), int(catch_info["cm"]))), "First catch sets fish size record")

	var mini = (load("res://scenes/ui/fishing_minigame.tscn") as PackedScene).instantiate()
	root.add_child(mini)
	mini.set("_rng", RandomNumberGenerator.new())
	mini.call("start", "golden_koi", "黄金锦鲤", 0.65)
	mini.set("_has_treasure", true)
	mini.call("_setup_treasure_node")
	await _capture("p3_03_fishing_treasure.png")
	mini.call("force_resolve", true)
	await process_frame

	# 4. Blacksmith Geode Cracking
	var tshop = (load("res://scenes/ui/tool_shop.tscn") as PackedScene).instantiate()
	root.add_child(tshop)
	tshop.call("open_shop")
	await process_frame
	var crack_res: Dictionary = gs.crack_geode("omni_geode")
	_check(bool(crack_res.get("ok", false)), "Blacksmith cracked omni_geode -> " + str(crack_res.get("name", "")))
	await _capture("p3_04_tool_shop_geode.png")
	tshop.call("_close")
	await process_frame

	# 5. Backpack Skills tab with Lv5/Lv10 Profession choices
	gs.add_skill_xp("farming", 10500)
	gs.add_skill_xp("combat", 2500)
	gs.add_skill_xp("fishing", 2500)
	_check(bool(gs.choose_profession("farming", 5, "tiller")), "Chose Tiller profession")
	_check(gs.get_effective_sell_price("melon") > int(gs.ITEM_SELL_PRICES["melon"]), "Tiller boosts crop sell price")
	var bp = (load("res://scenes/ui/backpack_modal.tscn") as PackedScene).instantiate()
	root.add_child(bp)
	bp.call("open_modal", "skills")
	await _capture("p3_05_skills_professions.png")
	bp.call("close_modal")
	await process_frame

	# 6. Artisan machines (mayo_machine, cheese_press, loom, seed_maker, bee_house)
	gs.add_item("egg", 2)
	gs.add_item("milk", 2)
	gs.add_item("wool", 2)
	gs.add_item("strawberry", 2)
	var mayo_uid: String = gs.place_machine("mayo_machine", "cottage_yard", Vector2(100, 100))
	var cheese_uid: String = gs.place_machine("cheese_press", "cottage_yard", Vector2(140, 100))
	var seed_uid: String = gs.place_machine("seed_maker", "cottage_yard", Vector2(180, 100))
	var bee_uid: String = gs.place_machine("bee_house", "cottage_yard", Vector2(220, 100))
	_check(bool(gs.start_machine(mayo_uid).get("ok", false)), "mayo_machine started egg->mayonnaise")
	_check(bool(gs.start_machine(cheese_uid).get("ok", false)), "cheese_press started milk->cheese")
	_check(bool(gs.start_machine(seed_uid).get("ok", false)), "seed_maker started crop->2 seeds")
	gs._tick_machines()
	_check(str(gs.get_machine(mayo_uid).get("output", "")) == "mayonnaise", "mayo_machine finished mayonnaise")
	_check(str(gs.get_machine(cheese_uid).get("output", "")) == "cheese", "cheese_press finished cheese")
	_check(int(gs.get_machine(seed_uid).get("output_count", 0)) == 2, "seed_maker outputs 2 seeds")
	_check(bool(gs.get_machine(bee_uid).get("working", false)), "bee_house auto-started wild_honey")

	# 7. Save/Load roundtrip for P3 state
	var p3_save := "user://p3_verify_save.json"
	_check(bool(sm.save_game(Vector2.ZERO, p3_save)), "P3 save ok")
	gs.fish_records.clear()
	gs.equipped_ring_1 = ""
	gs.chosen_professions.clear()
	gs.active_buffs.clear()
	_check(bool(sm.load_game(p3_save).get("ok", false)), "P3 load ok")
	_check(not gs.fish_records.is_empty(), "Restored fish_records")
	_check(gs.equipped_ring_1 == "glow_ring", "Restored equipped_ring_1")
	_check(gs.has_profession("tiller"), "Restored chosen_professions")
	_check(gs.active_buffs.has("speed"), "Restored active_buffs")
	sm.delete_save(p3_save)

	print("P3 PLAYTEST COMPLETE: failures=%d" % failures)
	quit(1 if failures else 0)
