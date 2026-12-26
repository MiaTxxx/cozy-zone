extends SceneTree

var failures := 0

func _check(cond: bool, msg: String) -> void:
	if not cond:
		failures += 1
		printerr("P4 FAIL: " + msg)
	else:
		print("P4 OK: " + msg)

func _wait_frames(n: int = 4) -> void:
	for _i in range(n):
		await process_frame

func _capture(path: String) -> void:
	await _wait_frames(6)
	var img := root.get_viewport().get_texture().get_image()
	if img != null:
		img.save_png(path)
		print("SAVED: " + path)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var gs: Node = root.get_node("GameState")
	gs.reset_new_game("星谷旅人", "boy", "spring", "sunny", true)
	DirAccess.make_dir_recursive_absolute("res://tools/_playtest")

	# 1. Cross-map NPC schedule & World Map tab screenshot
	gs.clock_minutes = 840 # 14:00 afternoon sunny -> florist & grandma visit windmill_market, painter visits mirror_lake
	var loc_florist: Dictionary = gs.get_npc_current_location("florist")
	_check(str(loc_florist.get("scene", "")) == "windmill_market", "florist visits windmill_market in sunny afternoon")
	var loc_painter: Dictionary = gs.get_npc_current_location("painter")
	_check(str(loc_painter.get("scene", "")) == "mirror_lake", "painter visits mirror_lake in sunny afternoon")

	var market := (load("res://scenes/world/windmill_market.tscn") as PackedScene).instantiate()
	root.add_child(market)
	await _wait_frames(8)
	_check(market.get_node_or_null("YSortRoot/VisitingNPC_florist") != null, "VisitingNPC_florist spawned in windmill_market")
	market.call("open_world_map")
	await _wait_frames(6)
	await _capture("res://tools/_playtest/p4_01_world_map_npcs.png")
	market.queue_free()
	await _wait_frames(4)
	gs.clear_open_modals()
	paused = false

	# 2. Deep social: Choose-Your-Own-Gift UI, romance dating & marriage
	gs.reset_new_game("星谷旅人", "boy", "spring", "sunny", false)
	gs.add_npc_friendship("companion", 1600) # 6 hearts
	gs.add_item("wildflower", 2)
	gs.add_item("flower_bouquet", 1)
	gs.add_item("rock", 2)
	gs.add_item("honey_pastry", 1)
	var yard := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard)
	await _wait_frames(6)
	var gm: Node = (load("res://scripts/ui/gift_modal.gd") as GDScript).new()
	yard.add_child(gm)
	gm.call("open_for_npc", null, "companion")
	await _wait_frames(5)
	gm.call("_on_pick_item", "wildflower")
	_check(gs.get_npc_friendship("companion") >= 1680, "Chosen wildflower gave loved +80 friendship")
	await _capture("res://tools/_playtest/p4_02_gift_modal.png")
	var date_res: Dictionary = gs.give_gift("companion", "伙伴", "flower_bouquet")
	_check(bool(date_res.get("ok", false)) and gs.companion_dating, "flower_bouquet unlocks dating")
	gs.add_npc_friendship("companion", 500)
	gs.add_item("starlight_ring", 1)
	var wed_res: Dictionary = gs.give_gift("companion", "伙伴", "starlight_ring")
	_check(bool(wed_res.get("ok", false)) and gs.companion_married, "starlight_ring unlocks marriage")
	gm.call("_close")
	yard.queue_free()
	await _wait_frames(4)
	gs.clear_open_modals()
	paused = false

	# 3. Community Center 6 rooms + item-by-item donation + unlocks
	gs.reset_new_game("星谷旅人", "boy", "spring", "sunny", false)
	gs.add_item("carrot", 1)
	gs.add_item("cabbage", 1)
	gs.add_item("mayonnaise", 1)
	gs.add_item("gold_bar", 2)
	_check(gs.BUNDLE_DEFS.size() == 6, "BUNDLE_DEFS expanded to 6 rooms")
	_check(gs.donate_bundle_item("spring_crops", "carrot"), "Partial donate carrot into spring_crops succeeds")
	_check(gs.get_bundle_donated("spring_crops", "carrot") == 1, "Donated count persisted in bundle_donations")
	var sp := (load("res://scenes/world/station_path.tscn") as PackedScene).instantiate()
	root.add_child(sp)
	await _wait_frames(6)
	var cc := (load("res://scenes/ui/community_center.tscn") as PackedScene).instantiate()
	sp.add_child(cc)
	cc.call("open_shop")
	await _wait_frames(6)
	await _capture("res://tools/_playtest/p4_03_community_center_6rooms.png")
	cc.call("_close")
	sp.queue_free()
	await _wait_frames(4)
	gs.clear_open_modals()
	paused = false

	# 4. Interactive Spring Festival with banners, guests & FestivalModal
	gs.reset_new_game("星谷旅人", "boy", "spring", "sunny", false)
	gs.current_day = 13 # Spring Flower Festival!
	gs.coins = 500
	var fest_sp := (load("res://scenes/world/station_path.tscn") as PackedScene).instantiate()
	root.add_child(fest_sp)
	await _wait_frames(8)
	_check(fest_sp.get_node_or_null("YSortRoot/FestivalBanner") != null, "FestivalBanner spawns on festival day")
	_check(fest_sp.get_node_or_null("YSortRoot/VisitingNPC_blacksmith") != null, "VisitingNPC_blacksmith attends spring festival")
	var fm: Node = (load("res://scripts/ui/festival_modal.gd") as GDScript).new()
	fest_sp.add_child(fm)
	fm.call("open_festival")
	await _wait_frames(6)
	await _capture("res://tools/_playtest/p4_04_festival_modal.png")
	fm.call("_close")
	fest_sp.queue_free()
	await _wait_frames(4)
	gs.clear_open_modals()
	paused = false

	# 5. Carpenter upgrades + Cottage interior furniture placement + married spouse
	gs.reset_new_game("星谷旅人", "boy", "spring", "sunny", false)
	gs.coins = 3000
	gs.add_item("wood", 100)
	gs.add_item("rock", 40)
	gs.add_item("iron_bar", 10)
	gs.companion_married = true
	gs.clock_minutes = 540 # 9:00 morning -> spouse inside cottage_interior
	_check(bool(gs.upgrade_farmhouse().get("ok", false)) and gs.farmhouse_level == 2, "Farmhouse upgraded to Lv2")
	_check(bool(gs.build_farm_building("silo").get("ok", false)), "Silo built")
	_check(bool(gs.buy_furniture("decor_fireplace").get("ok", false)), "Bought decor_fireplace")
	_check(bool(gs.buy_furniture("decor_bookshelf").get("ok", false)), "Bought decor_bookshelf")
	_check(bool(gs.buy_furniture("decor_aquarium").get("ok", false)), "Bought decor_aquarium")
	_check(bool(gs.buy_furniture("decor_plant_fern").get("ok", false)), "Bought decor_plant_fern")
	gs.place_machine("decor_fireplace", "cottage_interior", Vector2(384, 152))
	gs.place_machine("decor_bookshelf", "cottage_interior", Vector2(320, 152))
	gs.place_machine("decor_aquarium", "cottage_interior", Vector2(452, 152))
	gs.place_machine("decor_plant_fern", "cottage_interior", Vector2(300, 210))
	var cottage := (load("res://scenes/world/cottage_interior.tscn") as PackedScene).instantiate()
	root.add_child(cottage)
	await _wait_frames(8)
	_check(cottage.get_node_or_null("YSortRoot/SpouseCompanion") != null, "SpouseCompanion greets player in cottage_interior")
	var cm: Node = (load("res://scripts/ui/carpenter_modal.gd") as GDScript).new()
	cottage.add_child(cm)
	cm.call("open_shop", "furniture")
	await _wait_frames(6)
	await _capture("res://tools/_playtest/p4_05_carpenter_and_decor.png")
	cm.call("_close")
	cottage.queue_free()
	await _wait_frames(4)
	gs.clear_open_modals()
	paused = false

	print("P4 PLAYTEST COMPLETE: failures=%d" % failures)
	quit(0 if failures == 0 else 1)
