@tool
extends SceneTree

var _passed := 0
var _failed := 0

func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		push_error("M0 ASSERT FAILED: " + msg)

func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)

func _run() -> void:
	var gs := root.get_node("GameState")
	var sm := root.get_node("SaveManager")
	var mail_cat := load("res://scripts/utils/mail_catalog.gd") as Script
	var fest_cls := load("res://scripts/ui/festival_modal.gd") as Script
	var sd := load("res://scripts/utils/story_data.gd") as Script

	# 1. Unified festival calendar & mail eve dates
	for s in ["spring", "summer", "autumn", "winter"]:
		var f_day: int = gs.get_festival_day(s)
		var m_id: String = "mail_fest_%s_eve" % s
		var m: Dictionary = mail_cat.call("get_letter", m_id)
		_check(int(m.get("min_day", -1)) == f_day - 1, "%s min_day matches festival day - 1 (%d vs %d)" % [m_id, int(m.get("min_day", -1)), f_day - 1])
		_check(str(m.get("body", "")).contains("%d 日" % f_day), "%s body contains true festival date %d 日" % [m_id, f_day])

	# 2. Festival reward uniqueness (no infinite gold/trophy/friendship farming!)
	gs.reset_new_game("节庆验收", "boy", "autumn", "sunny", true)
	gs.current_day = 16
	gs.coins = 100
	gs.inventory["pumpkin"] = 3
	gs.inventory["festival_trophy"] = 0
	var fm := fest_cls.new() as Node
	root.add_child(fm)
	fm.set("_season", "autumn")
	fm.call("_run_autumn_showcase")
	var after_first_coins: int = gs.coins
	var after_first_trophies: int = gs.get_item_count("festival_trophy")
	_check(after_first_coins == 500, "First autumn champion showcase grants +400G (got %d)" % after_first_coins)
	_check(after_first_trophies == 1, "First autumn champion showcase grants 1 trophy (got %d)" % after_first_trophies)
	# Repeat showcase -> 0 extra coins, 0 extra trophies!
	fm.call("_run_autumn_showcase")
	_check(gs.coins == after_first_coins, "Repeated autumn showcase gives 0 duplicate coins")
	_check(gs.get_item_count("festival_trophy") == after_first_trophies, "Repeated autumn showcase gives 0 duplicate trophies")

	# Trophy alone cannot win showcase
	gs.inventory["pumpkin"] = 0
	gs.inventory["wine"] = 0
	gs.inventory["jelly"] = 0
	gs.inventory["festival_trophy"] = 3
	fm.call("_run_autumn_showcase")
	_check(int(fm.get("_game_score")) == 0, "festival_trophy cannot be entered as showcase produce (score=%d)" % int(fm.get("_game_score")))

	# Spring minigame: win twice -> rewards gold & friendship only once
	gs.set_season("spring")
	gs.current_day = 13
	gs.coins = 100
	var f_before: int = gs.get_npc_friendship("companion")
	fm.set("_season", "spring")
	fm.set("_game_score", 9)
	fm.call("_finish_minigame")
	var f_after1: int = gs.get_npc_friendship("companion")
	_check(gs.coins == 280 and f_after1 == f_before + 30, "First spring minigame win awards 180G + 30 friendship")
	fm.set("_game_score", 12)
	fm.call("_finish_minigame")
	_check(gs.coins == 280 and gs.get_npc_friendship("companion") == f_after1, "Repeated spring minigame win grants no duplicate gold/friendship")
	fm.queue_free()

	# 3. Heart events carry explicit _seen flags & save roundtrip preserves claims/rewards
	for ev_id in ["companion_heart_8", "blacksmith_heart_4", "florist_heart_4", "angler_heart_4", "farmer_heart_4"]:
		var ev: Dictionary = sd.call("get_story", ev_id)
		var sf: Dictionary = ev.get("set_flags", {})
		_check(bool(sf.get(ev_id + "_seen", false)), "Event %s defines set_flags.%s_seen" % [ev_id, ev_id])

	gs.rewarded_events["blacksmith_heart_4"] = true
	var tmp := "user://verify_m0_save.json"
	sm.save_game(Vector2.ZERO, tmp)
	gs.reset_new_game("临时", "girl", "winter", "sunny", false)
	sm.load_game(tmp)
	_check(bool(gs.rewarded_events.get("blacksmith_heart_4", false)), "rewarded_events persists across save/load")
	_check(gs.festival_reward_claims.size() >= 1, "festival_reward_claims persists across save/load")

	# 4. Story copy consistency
	_check(gs.food_message("honey_pastry", 10, 5).contains("增益饱腹"), "Fullness message no longer claims fake stamina reduction")

	# 5. Pause menu keeps sandbox toggles collapsed by default
	var pm := (load("res://scenes/ui/pause_menu.tscn") as PackedScene).instantiate()
	root.add_child(pm)
	pm.call("open_menu")
	var season_row := pm.get_node_or_null("Root/CenterPanel/Margin/VBox/SeasonRow") as CanvasItem
	_check(season_row != null and not season_row.visible, "Pause menu hides sandbox SeasonRow by default")
	pm.call("close_menu")
	pm.queue_free()

	print("M0 RULES VERIFY: passed=%d failed=%d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
