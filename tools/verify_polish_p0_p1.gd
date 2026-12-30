@tool
extends SceneTree

var _passed := 0
var _failed := 0

func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		push_error("POLISH ASSERT FAILED: " + msg)

func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)

func _run() -> void:
	var gs := root.get_node("GameState")
	var sm := root.get_node("SaveManager")

	# 1. Starter Kit & Buffed Speed
	gs.reset_new_game("测试农夫", "boy", "spring", "sunny", true)
	_check(gs.coins == 100, "Day-1 starter kit grants 100G (got %d)" % gs.coins)
	_check(gs.has_tool("axe") and gs.has_tool("pickaxe") and gs.has_tool("shovel"), "Day-1 starter kit grants axe/pickaxe/shovel")
	_check(int(gs.get_item_count("parsnip_seed")) == 10 and int(gs.get_item_count("carrot_seed")) == 10, "Day-1 grants 10 parsnip + 10 carrot seeds")
	_check(is_equal_approx(float(gs.effort_cost(10.0, 0.0)), 10.0), "Zero fullness imposes no hidden stamina penalty")

	var player_script := load("res://scripts/entities/player.gd") as Script
	_check(float(player_script.get("MOVE_SPEED")) >= 100.0, "MOVE_SPEED buffed >= 100")

	# 2. 4-Act IntroCutscene
	var intro_cls := load("res://scripts/ui/intro_cutscene.gd") as Script
	var intro: Node = intro_cls.new()
	root.add_child(intro)
	await process_frame
	_check(int(intro.call("get_act_count")) == 4, "IntroCutscene has 4 acts")
	_check(bool(intro.call("has_all_cg_textures")), "IntroCutscene loaded all 4 Nano Banana CG textures")
	intro.queue_free()
	await process_frame

	# 3. Daily Mail System (MailCatalog >= 35, Day 1-5 milestones, save/load roundtrip)
	var mail_cat := load("res://scripts/utils/mail_catalog.gd") as Script
	_check((mail_cat.get("LETTERS") as Array).size() >= 35, "MailCatalog has >= 35 letters (got %d)" % (mail_cat.get("LETTERS") as Array).size())
	_check("mail_grandpa_welcome" in gs.received_mails, "Day 1 welcome letter delivered automatically")
	_check(gs.get_unread_mail_count() >= 1, "Unread mail count >= 1 on Day 1")
	var claim_res: Dictionary = gs.claim_mail_attachment("mail_grandpa_welcome")
	_check(bool(claim_res.get("ok", false)) and gs.coins == 150, "Claiming Day 1 letter adds 50G -> 150G")

	gs.advance_day(1, false) # Day 2 -> Angler rod
	_check("mail_angler_rod" in gs.received_mails, "Day 2 angler rod mail delivered")
	gs.claim_mail_attachment("mail_angler_rod")
	_check(gs.has_tool("rod"), "Claiming Day 2 mail unlocks rod tool")

	gs.advance_day(1, false) # Day 3 -> Grandma recipe
	_check("mail_grandma_pastry" in gs.received_mails, "Day 3 grandma recipe mail delivered")
	gs.claim_mail_attachment("mail_grandma_pastry")
	_check("glazed_carrot" in gs.unlocked_recipes, "Claiming Day 3 mail unlocks glazed_carrot recipe")

	gs.advance_day(2, false) # Day 5 -> Act 1 hall key
	_check("mail_hall_key" in gs.received_mails and bool(gs.get_flag("act1_hall_unlocked", false)), "Day 5 hall key mail unlocks Act 1")
	var act1: Dictionary = gs.get_story_act_info()
	_check(int(act1.get("act_num", 0)) == 1, "Story advances to Act 1 on Day 5")

	# Save/Load roundtrip for mail + discovered tastes
	gs.discover_npc_taste("companion", "wildflower")
	var tmp_save := "user://verify_polish_save.json"
	sm.save_game(Vector2.ZERO, tmp_save)
	gs.reset_new_game("临时", "girl", "winter", "sunny", false)
	sm.load_game(tmp_save)
	_check("mail_hall_key" in gs.received_mails, "Mail state persists through save/load")
	_check("wildflower" in gs.get_discovered_loved_gifts("companion"), "Discovered NPC tastes persist through save/load")

	# 4. MainStoryArcs Act 2 & Act 3
	gs.bundles_completed.assign(["spring_crops", "mining"])
	_check(int((gs.get_story_act_info() as Dictionary).get("act_num", 0)) == 2, "2 bundles trigger Act 2 crisis")
	gs.bundles_completed.assign(["spring_crops", "mining", "fishing", "forage", "artisan", "vault"])
	_check(int((gs.get_story_act_info() as Dictionary).get("act_num", 0)) == 3, "6 bundles trigger Act 3 finale")

	# 5. Mailbox free of out-of-place modern smartphone essay
	var sd := load("res://scripts/utils/story_data.gd") as Script
	var mb_story: Dictionary = sd.call("get_story", "facility_mailbox")
	var mb_str := JSON.stringify(mb_story)
	_check(not ("凌晨两点的晚安" in mb_str) and not ("手机" in mb_str), "facility_mailbox no longer references modern smartphone essay")

	# 6. NpcDialogueBank: 15 NPCs >= 8 unique lines + unique 4-tier gift reactions
	var bank := load("res://scripts/utils/npc_dialogue_bank.gd") as Script
	var all_npcs := ["companion", "station_master", "florist", "painter", "grandma", "farmer", "blacksmith", "angler", "lumberjack", "goblin", "skeleton", "city_grocer", "city_courier", "yeti", "wenjing"]
	var loved_lines := {}
	for nid in all_npcs:
		var lines: Array = (bank.get("DAILY_LINES") as Dictionary).get(nid, [])
		_check(lines.size() >= 8, "NPC %s has >= 8 daily lines (got %d)" % [nid, lines.size()])
		var r_love: String = bank.call("get_gift_line", nid, "loved")
		loved_lines[r_love] = true
	_check(loved_lines.size() == 15, "All 15 NPCs have unique loved gift reactions (got %d unique)" % loved_lines.size())

	# 7. Fast-grow crop cadence (parsnip gains +2 per watered day)
	gs.reset_new_game("作物测试", "boy", "spring", "sunny", true)
	gs.farm_plots["test_p"] = {"crop": "parsnip", "stage": 0, "growth": 0.0, "watered": true}
	gs._advance_watered_crops()
	_check(int(gs.farm_plots["test_p"]["stage"]) == 2, "Fast-grow parsnip advances +2 stages on watered day")

	# 8. ShippingBinModal & MinimapWidget & Minecart station
	var mm_cls := load("res://scripts/ui/minimap_widget.gd") as Script
	var mm: Node = mm_cls.new()
	root.add_child(mm)
	await process_frame
	mm.call("toggle_collapsed")
	_check(bool(mm.call("is_collapsed")), "MinimapWidget toggles collapsed")
	mm.queue_free()

	var sb_cls := load("res://scripts/ui/shipping_bin_modal.gd") as Script
	var sb: Node = sb_cls.new()
	root.add_child(sb)
	await process_frame
	sb.queue_free()

	var mc_cls := load("res://scripts/ui/minecart_modal.gd") as Script
	var stations: Array = mc_cls.get("STATIONS")
	var has_yard := false
	for st in stations:
		if str((st as Dictionary).get("scene", "")) == "cottage_yard":
			has_yard = true
	_check(has_yard and int(mc_cls.get("REPAIR_COST")) <= 150, "Minecart includes cottage_yard and reduced repair cost")

	print("POLISH P0+P1 VERIFY: passed=%d failed=%d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
