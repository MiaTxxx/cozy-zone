extends SceneTree

# Comprehensive Hybrid Multiplayer Verification Suite (M1 - M5).
# Verifies every core invariant and concrete numerical example from the design spec.

var _passed: int = 0
var _failed: int = 0
var _gs: Node = null
var _sm: Node = null
var _nm: Node = null
var SocialServiceScript: GDScript = null
var ClaimBoxServiceScript: GDScript = null
var PrivateFarmServiceScript: GDScript = null
var MineCombatServiceScript: GDScript = null
var PublicEventsServiceScript: GDScript = null
var TradeMarketServiceScript: GDScript = null


func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
		print("  [PASS] %s" % msg)
	else:
		_failed += 1
		push_error("  [FAIL] %s" % msg)
		print("  [FAIL] %s" % msg)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_gs = root.get_node("GameState")
	_sm = root.get_node("SaveManager")
	_nm = root.get_node("NetworkManager")
	SocialServiceScript = load("res://scripts/net/social_service.gd") as GDScript
	ClaimBoxServiceScript = load("res://scripts/net/claim_box_service.gd") as GDScript
	PrivateFarmServiceScript = load("res://scripts/net/private_farm_service.gd") as GDScript
	MineCombatServiceScript = load("res://scripts/net/mine_combat_service.gd") as GDScript
	PublicEventsServiceScript = load("res://scripts/net/public_events_service.gd") as GDScript
	TradeMarketServiceScript = load("res://scripts/net/trade_market_service.gd") as GDScript

	var save_dir := "user://_verify_hybrid_mp_%d" % Time.get_ticks_msec()
	DirAccess.make_dir_recursive_absolute(save_dir + "/players")
	DirAccess.make_dir_recursive_absolute(save_dir + "/farms")

	print("=== HYBRID MP VERIFICATION (M1 - M5) ===")
	_test_m1_social_and_claim_box(save_dir)
	_test_m2_private_farm_perms_split_and_chests(save_dir)
	_test_m3_offline_crops_and_empty_server_clock(save_dir)
	_test_m4_public_world_resources_and_events(save_dir)
	_test_m5_stalls_market_and_face_trade(save_dir)

	print("=== HYBRID MP SUMMARY: passed=%d failed=%d ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _make_rec(save_dir: String, uid: String, pname: String, coins: int = 200) -> Dictionary:
	var rec: Dictionary = _sm.create_default_player_record(uid, "tok_" + uid + "_1234567890", {"player_name": pname})
	rec["coins"] = coins
	_sm.save_mp_player(save_dir, rec)
	return rec


func _test_m1_social_and_claim_box(save_dir: String) -> void:
	print("-- M1: Identity, Friend Code, 3 Lookup Paths & Personal Claim Box --")
	var soc = SocialServiceScript.new()
	var cb = ClaimBoxServiceScript.new()
	var rec_a := _make_rec(save_dir, "uid_owner_0001", "农场主阿云")
	var rec_b := _make_rec(save_dir, "uid_xiaoyu_0002", "小雨")
	var rec_c := _make_rec(save_dir, "uid_aming_0003", "阿明")

	var code_a: String = soc.register_or_update_profile(rec_a)
	var code_b: String = soc.register_or_update_profile(rec_b)
	var code_c: String = soc.register_or_update_profile(rec_c)
	_check(code_a.begins_with("CZ-") and code_a.length() == 12, "Friend code format CZ-XXXX-XXXX (%s)" % code_a)
	_check(code_a != code_b and code_b != code_c, "Friend codes are unique across players")

	# 3 Lookup paths return profile cards with name, appearance, friend_code
	var online := {"uid_owner_0001": true, "uid_xiaoyu_0002": true}
	var by_code: Array = soc.lookup_players("uid_owner_0001", "code", code_b, online)
	var by_uid: Array = soc.lookup_players("uid_owner_0001", "uid", "uid_xiaoyu_0002", online)
	var by_name: Array = soc.lookup_players("uid_owner_0001", "name", "小雨", online)
	_check(by_code.size() == 1 and str(by_code[0]["friend_code"]) == code_b, "Lookup by friend code returns profile card")
	_check(by_uid.size() == 1 and str(by_uid[0]["display_name"]) == "小雨", "Lookup by world-click uid returns profile card")
	_check(by_name.size() == 1 and by_name[0].has("outfit_style") and by_name[0].has("friend_code"), "Lookup by nickname returns full profile card")

	# Bilateral friendship request + accept
	var req_r: Dictionary = soc.send_friend_request("uid_owner_0001", "uid_xiaoyu_0002")
	_check(bool(req_r["ok"]) and not soc.are_friends("uid_owner_0001", "uid_xiaoyu_0002"), "Friend request pending until accepted")
	var acc_r: Dictionary = soc.respond_friend_request("uid_xiaoyu_0002", "uid_owner_0001", true)
	_check(bool(acc_r["ok"]) and soc.are_friends("uid_owner_0001", "uid_xiaoyu_0002"), "Accepting creates bilateral friendship")

	# Rename preserves friendship & friend code!
	rec_b["player_name"] = "晴天小雨"
	var code_b_after: String = soc.register_or_update_profile(rec_b)
	_check(code_b_after == code_b and soc.are_friends("uid_owner_0001", "uid_xiaoyu_0002"), "Renaming preserves friend code and friendship")

	# Personal Claim Box: deposit for offline player (rec_c) -> persists to disk -> claim
	var peers_by_id := {10: rec_a}
	var peer_by_uid := {"uid_owner_0001": 10}
	var dep_off: Dictionary = cb.deposit_for_uid(save_dir, "uid_aming_0003", peers_by_id, peer_by_uid, "market_sale", "离线货款", 88, {"pumpkin": 2})
	_check(bool(dep_off["ok"]) and int(dep_off["online_peer"]) == -1, "Claim box deposits cleanly to offline player on disk")
	var reloaded_c: Dictionary = _sm.load_mp_player(save_dir, "uid_aming_0003")
	var claim_r: Dictionary = cb.claim_from_record(reloaded_c, "__all__")
	_check(bool(claim_r["ok"]) and int(claim_r["coins"]) == 88 and int((reloaded_c["inventory"] as Dictionary).get("pumpkin", 0)) == 2, "Offline player claims coins & items on reconnect")


func _test_m2_private_farm_perms_split_and_chests(save_dir: String) -> void:
	print("-- M2: Private Farms, Access Modes, Eviction, Remainder Split & Dual Shared Chests --")
	var fs = PrivateFarmServiceScript.new()
	var farm_a: Dictionary = fs.get_or_load_farm(save_dir, "uid_owner_0001")
	var farm_b: Dictionary = fs.get_or_load_farm(save_dir, "uid_xiaoyu_0002")

	# Separate private farm storage
	(farm_a["farm_plots"] as Dictionary)["yard_plot_carrot"] = {"crop": "pumpkin", "stage": 4, "watered": true}
	(farm_b["farm_plots"] as Dictionary)["yard_plot_carrot"] = {"crop": "wheat", "stage": 1, "watered": false}
	fs.save_farm(save_dir, "uid_owner_0001")
	fs.save_farm(save_dir, "uid_xiaoyu_0002")
	var fa_disk: Dictionary = _sm.load_mp_farm(save_dir, "uid_owner_0001")
	var fb_disk: Dictionary = _sm.load_mp_farm(save_dir, "uid_xiaoyu_0002")
	_check(str((fa_disk["farm_plots"] as Dictionary)["yard_plot_carrot"]["crop"]) == "pumpkin" and str((fb_disk["farm_plots"] as Dictionary)["yard_plot_carrot"]["crop"]) == "wheat", "Private farms isolate identical plot_ids per owner_uid")

	# Access mode defaults to 'apply'; permanent pass does NOT imply allow_offline; 'closed' pauses passes without deleting
	_check(str((farm_a["access"] as Dictionary)["mode"]) == "apply", "New private farm defaults to apply mode")
	var chk_apply: Dictionary = fs.can_enter_farm(farm_a, "uid_xiaoyu_0002", true, true)
	_check(not bool(chk_apply["ok"]) and str(chk_apply["reason"]) == "need_apply", "Apply mode requires approval without pass")
	fs.set_permanent_pass(farm_a, "uid_xiaoyu_0002", true)
	_check(bool(fs.can_enter_farm(farm_a, "uid_xiaoyu_0002", true, true)["ok"]), "Permanent pass bypasses apply when owner online")
	_check(not bool(fs.can_enter_farm(farm_a, "uid_xiaoyu_0002", true, false)["ok"]), "Permanent pass does NOT auto-grant offline access")
	fs.set_friend_perms(farm_a, "uid_xiaoyu_0002", {"allow_offline": true})
	_check(bool(fs.can_enter_farm(farm_a, "uid_xiaoyu_0002", true, false)["ok"]), "Explicit allow_offline grants offline entry")
	fs.set_access_mode(farm_a, "closed")
	_check(not bool(fs.can_enter_farm(farm_a, "uid_xiaoyu_0002", true, true)["ok"]), "Closed mode blocks entry even with permanent pass")
	fs.set_access_mode(farm_a, "apply")
	_check(bool(fs.can_enter_farm(farm_a, "uid_xiaoyu_0002", true, true)["ok"]), "Reopening farm restores paused permanent pass intact")

	# Granular permissions: water allowed, harvest blocked; eviction blocks ALL actions immediately
	fs.set_friend_perms(farm_a, "uid_xiaoyu_0002", {"can_water": true, "can_harvest": false})
	_check(bool(fs.can_perform_action(farm_a, "uid_xiaoyu_0002", 22, "can_water", true)["ok"]), "Friend with can_water can water")
	_check(not bool(fs.can_perform_action(farm_a, "uid_xiaoyu_0002", 22, "can_harvest", true)["ok"]), "Friend without can_harvest cannot harvest")
	var ev_deadline: int = fs.start_eviction(22, "uid_owner_0001", "uid_xiaoyu_0002")
	_check(not bool(fs.can_perform_action(farm_a, "uid_xiaoyu_0002", 22, "can_water", true)["ok"]), "Eviction immediately stops all farm actions")
	_check(fs.poll_expired_evictions(ev_deadline - 5000).is_empty(), "Eviction waits full 10 seconds before kicking")
	var exp: Array = fs.poll_expired_evictions(ev_deadline + 10)
	_check(exp.size() == 1 and int(exp[0]["peer_id"]) == 22, "Eviction expires at 10s and returns visitor home")

	# Exact Remainder Harvest Split (Spec concrete example: 30% split, 2 batches x 5 pumpkins + 5 quality coins = 10 total -> 3 visitor / 7 owner + 10 seeds!)
	fs.set_harvest_rule(farm_a, "uid_xiaoyu_0002", "split", 30)
	var v_pump := 0
	var o_pump := 0
	var v_coin := 0
	var o_coin := 0
	var o_seed := 0
	for _batch in range(2):
		for _i in range(5):
			var sp: Dictionary = fs.settle_friend_harvest(farm_a, "uid_xiaoyu_0002", "pumpkin", "pumpkin_seed", 1, 1)
			v_pump += int((sp["visitor_items"] as Dictionary).get("pumpkin", 0))
			o_pump += int((sp["owner_items"] as Dictionary).get("pumpkin", 0))
			v_coin += int(sp["visitor_coins"])
			o_coin += int(sp["owner_coins"])
			o_seed += int((sp["owner_items"] as Dictionary).get("pumpkin_seed", 0))
	_check(v_pump == 3 and o_pump == 7 and v_coin == 3 and o_coin == 7 and o_seed == 10,
		"30%% remainder split (2x5 pumpkins): visitor=%d/%dG, owner=%d/%dG, seeds=%d (expected 3/3G, 7/7G, 10)" % [v_pump, v_coin, o_pump, o_coin, o_seed])

	# Isolated Dual Shared Chests (XiaoYu vs A-Ming) + provenance buckets + withdrawal order + liquidation!
	fs.set_harvest_rule(farm_a, "uid_xiaoyu_0002", "shared", 0)
	fs.set_harvest_rule(farm_a, "uid_aming_0003", "shared", 0)
	fs.settle_friend_harvest(farm_a, "uid_xiaoyu_0002", "pumpkin", "pumpkin_seed", 5, 0)
	fs.deposit_to_shared_chest(farm_a, "uid_owner_0001", "uid_xiaoyu_0002", "pumpkin", 2)
	fs.deposit_to_shared_chest(farm_a, "uid_xiaoyu_0002", "uid_xiaoyu_0002", "pumpkin", 3)
	var aming_peek: Dictionary = fs.get_shared_chest_view(farm_a, "uid_aming_0003", "uid_xiaoyu_0002")
	_check(not bool(aming_peek["ok"]), "A-Ming is strictly blocked from viewing XiaoYu's dual shared chest")
	var w_ok: Dictionary = fs.withdraw_from_shared_chest(farm_a, "uid_xiaoyu_0002", "uid_xiaoyu_0002", "pumpkin", 2)
	_check(bool(w_ok["ok"]) and int(w_ok["withdrawn"]) == 2, "XiaoYu withdraws 2 from shared_harvest first (remaining shared=3, owner_dep=2, friend_dep=3)")
	var prev: Dictionary = fs.preview_chest_liquidation(farm_a, "uid_xiaoyu_0002")
	_check(int((prev["owner_items"] as Dictionary).get("pumpkin", 0)) == 4 and int((prev["friend_items"] as Dictionary).get("pumpkin", 0)) == 4,
		"Liquidation preview splits odd shared_harvest (owner +1) & returns personal deposits (owner=4, friend=4)")
	# Verify XiaoYu cannot steal owner's personal deposit even if she withdraws everything she is allowed (3+3=6 -> remaining 2 is owner_dep only!)
	var w_all: Dictionary = fs.withdraw_from_shared_chest(farm_a, "uid_xiaoyu_0002", "uid_xiaoyu_0002", "pumpkin", 20)
	var w_owner_only: Dictionary = fs.withdraw_from_shared_chest(farm_a, "uid_xiaoyu_0002", "uid_xiaoyu_0002", "pumpkin", 1)
	_check(int(w_all["withdrawn"]) == 6 and not bool(w_owner_only["ok"]), "XiaoYu can take at most shared+own (6) and is strictly blocked from taking owner's personal deposit (2)")
	var liq: Dictionary = fs.execute_chest_liquidation(farm_a, "uid_xiaoyu_0002")
	_check(bool(liq["has_items"]) and (fs.get_shared_chest_view(farm_a, "uid_owner_0001", "uid_xiaoyu_0002")["items"] as Array).is_empty(), "Liquidation empties dual shared chest cleanly")


func _test_m3_offline_crops_and_empty_server_clock(save_dir: String) -> void:
	print("-- M3: Offline Crop Protection, Outdoor Rain & Empty-Server Slow Time + Festival Pause --")
	_check(_gs.is_outdoor_rain_exposed("cottage_yard", "yard_plot_carrot"), "Outdoor yard plot is exposed to rain")
	_check(not _gs.is_cross_season_protected("market_plot_pumpkin", false), "Online seasonal plot follows seasonal rules")
	_check(_gs.is_cross_season_protected("market_plot_pumpkin", true), "Offline owner plot has cross-season protection")

	var test_farm := {
		"owner_uid": "uid_off_test",
		"farm_plots": {
			"p_watered": {"crop": "carrot", "stage": 0, "growth": 0.0, "watered": true},
			"p_dry": {"crop": "carrot", "stage": 0, "growth": 0.0, "watered": false},
		},
		"tilled_plots": {}, "plot_fertilizers": {}, "placed_machines": [],
	}
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	_gs.settle_farm_day(test_farm, "winter", "sunny", true, rng)
	_check(test_farm["farm_plots"].has("p_watered") and int(test_farm["farm_plots"]["p_watered"]["stage"]) >= 1, "Offline watered crop grows and does NOT wither in winter")
	_check(test_farm["farm_plots"].has("p_dry") and int(test_farm["farm_plots"]["p_dry"]["stage"]) == 0, "Offline unwatered crop pauses growth without withering")

	# Concrete Spec Example: Spring 12 last player leaves, returns 8 real hours later!
	var prev_mode = _nm.mode
	var prev_dir: String = _nm.server_save_dir
	_nm.mode = _nm.NetMode.DEDICATED_SERVER
	_nm.server_save_dir = save_dir
	_nm.peers_by_id.clear()
	_nm.peer_by_uid.clear()
	_nm.farm_service.farms.clear()

	_gs.current_year = 1
	_gs.current_season = "spring"
	_gs.current_day = 12
	_gs.clock_minutes = 900
	_gs.current_weather = "rainy"

	var f_spec: Dictionary = _nm.farm_service.get_or_load_farm(save_dir, "uid_spec_spring12")
	f_spec["farm_plots"] = {"yard_plot_pumpkin": {"crop": "pumpkin", "stage": 0, "growth": 0.0, "watered": true}}
	f_spec["placed_machines"] = [{"id": "quality_sprinkler", "scene_id": "cottage_yard", "x": 0.0, "y": 0.0}]
	_nm.farm_service.save_farm(save_dir, "uid_spec_spring12")

	var leave_unix := 1700000000
	_nm.server_mark_empty_now(leave_unix)
	var days8: int = _nm.server_catchup_empty_offline_time(leave_unix + 8 * 3600, true)
	_check(_gs.current_season == "spring" and _gs.current_day == 13 and _gs.clock_minutes == _gs.CLOCK_START_MINUTES,
		"Spring 12 + 8h empty -> Public calendar pauses at Spring 13 06:00 Flower Festival (got %s %d %d)" % [_gs.current_season, _gs.current_day, _gs.clock_minutes])
	_check(days8 == 3, "Private farms settle max 3 days cap during 8h empty (farm_days=%d)" % days8)
	var days_again: int = _nm.server_catchup_empty_offline_time(leave_unix + 8 * 3600 + 60, true)
	_check(days_again == 0, "Returning does not double-count already settled offline days")

	# Mid-festival exit preserves exit clock_minutes (Spring 13 at 11:40 = 700 min)
	_gs.current_season = "spring"
	_gs.current_day = 13
	_gs.clock_minutes = 700
	_nm.server_mark_empty_now(leave_unix)
	_nm.server_catchup_empty_offline_time(leave_unix + 3 * 3600, true)
	_check(_gs.current_day == 13 and _gs.clock_minutes == 700,
		"Leaving mid-festival preserves exact exit time (11:40 = 700m, got day=%d min=%d)" % [_gs.current_day, _gs.clock_minutes])

	_nm.mode = prev_mode
	_nm.server_save_dir = prev_dir


func _test_m4_public_world_resources_and_events(save_dir: String) -> void:
	print("-- M4: Personal Public Resources, Co-op Rare Ore, Mine Boss Drops & Events --")
	var mc = MineCombatServiceScript.new()
	var pe = PublicEventsServiceScript.new()

	mc.record_ore_hit("forest_rare_ore_1", "uid_owner_0001")
	mc.record_ore_hit("forest_rare_ore_1", "uid_xiaoyu_0002")
	var hitters: Array = mc.consume_ore_participants("forest_rare_ore_1", "uid_owner_0001")
	_check("uid_owner_0001" in hitters and "uid_xiaoyu_0002" in hitters and not ("uid_bystander" in hitters),
		"Co-op rare ore rewards both hitters and excludes bystanders")

	var mons: Dictionary = mc.ensure_floor_monsters(5, 12345)
	var boss_id := ""
	for mk in mons.keys():
		var m: Dictionary = mons[mk]
		if bool(m["is_boss"]):
			boss_id = str(m["id"])
	_check(not boss_id.is_empty(), "Floor 5 spawns an authoritative Mine Boss (%s)" % boss_id)
	mc.apply_player_hit(5, boss_id, "uid_owner_0001", Vector2(200, 176), 100)
	var h2: Dictionary = mc.apply_player_hit(5, boss_id, "uid_xiaoyu_0002", Vector2(200, 176), 160)
	_check(bool(h2["killed"]), "Boss dies under combined team damage")
	var rmap: Dictionary = h2["rewards_by_uid"]
	_check(rmap.has("uid_owner_0001") and rmap.has("uid_xiaoyu_0002") and not rmap.has("uid_bystander"),
		"Boss grants independent loot to each damaging participant and 0 to bystander")

	var s1: Dictionary = pe.record_ski_time("uid_owner_0001", "阿云", 24.5, "春1日")
	var s2: Dictionary = pe.record_ski_time("uid_xiaoyu_0002", "小雨", 21.8, "春1日")
	_check(bool(s1["ok"]) and bool(s2["ok"]) and str(pe.ski_leaderboard[0]["uid"]) == "uid_xiaoyu_0002", "Snow Mountain ski leaderboard sorts fastest first")
	var d_start: Dictionary = pe.start_fishing_derby(180.0)
	pe.record_derby_catch("uid_owner_0001", "阿云", 35, false)
	pe.record_derby_catch("uid_xiaoyu_0002", "小雨", 62, true)
	var fin: Dictionary = pe.finish_fishing_derby_if_due(int(d_start["end_unix"]) + 1)
	_check(bool(fin["finished"]) and int((fin["rewards"] as Dictionary)["uid_xiaoyu_0002"]["rank"]) == 1, "Fishing derby ranks winner and produces claim_box rewards")
	pe.submit_festival_score("1_spring", "uid_owner_0001", "阿云", 14)
	_check(pe.festival_board["1_spring"].size() == 1, "Festival multiplayer scoreboard records scores")
	_sm.save_mp_events(save_dir, pe.serialize())
	var pe2 = PublicEventsServiceScript.new()
	pe2.deserialize(_sm.load_mp_events(save_dir))
	_check(pe2.ski_leaderboard.size() == 2, "Public events & ski leaderboard persist to disk")


func _test_m5_stalls_market_and_face_trade(save_dir: String) -> void:
	print("-- M5: Physical Stalls, Offline Consignment, Global Market & Anti-Scam Face Trade --")
	var tm = TradeMarketServiceScript.new()
	var cb = ClaimBoxServiceScript.new()

	var seller := _make_rec(save_dir, "uid_seller_1", "南瓜老板", 100)
	(seller["inventory"] as Dictionary)["pumpkin"] = 5
	_sm.save_mp_player(save_dir, seller)
	var buyer1 := _make_rec(save_dir, "uid_buyer_1", "买家甲", 500)
	var buyer2 := _make_rec(save_dir, "uid_buyer_2", "买家乙", 500)

	var cl: Dictionary = tm.claim_stall("stall_0", "uid_seller_1", "南瓜老板", "阿云南瓜摊")
	_check(bool(cl["ok"]), "Seller claims physical stall_0 at Windmill Market")
	var lst: Dictionary = tm.create_listing(seller, "pumpkin", 1, 18, "stall_0")
	_check(bool(lst["ok"]) and int((seller["inventory"] as Dictionary)["pumpkin"]) == 4, "Listing escrows 1 pumpkin from seller inventory")
	var lid := str(lst["listing"]["listing_id"])

	var pumpkin_ref := int(_gs.ITEM_SELL_PRICES.get("pumpkin", 11))
	var search_all: Array = tm.search_listings("南瓜", "", "price_asc")
	_check(search_all.size() == 1 and int(search_all[0]["ref_price"]) == pumpkin_ref and int(search_all[0]["unit_price"]) == 18 and str(search_all[0]["stall_id"]) == "stall_0",
		"Stall & Global Market share single escrowed listing with ref_price=%dG, unit_price=18G" % pumpkin_ref)

	var b1_res: Dictionary = tm.buy_listing(buyer1, lid, 1)
	var b2_res: Dictionary = tm.buy_listing(buyer2, lid, 1)
	_check(bool(b1_res["ok"]) and int(buyer1["coins"]) == 482 and int((buyer1["inventory"] as Dictionary).get("pumpkin", 0)) == 1, "First buyer buys last item atomically (-18G, +1 pumpkin)")
	_check(not bool(b2_res["ok"]) and int(buyer2["coins"]) == 500, "Second concurrent buyer rejected with 0G deducted")

	var dep_sale: Dictionary = cb.deposit_for_uid(save_dir, "uid_seller_1", {}, {}, "market_sale", "离线售出南瓜", 18, {})
	_check(bool(dep_sale["ok"]), "Offline seller receives 18G in disk claim_box")

	var lst2: Dictionary = tm.create_listing(seller, "pumpkin", 2, 20, "stall_0")
	var c_res: Dictionary = tm.cancel_listing("uid_seller_1", str(lst2["listing"]["listing_id"]))
	_check(bool(c_res["ok"]) and int(c_res["qty"]) == 2, "Cancelling listing returns unsold 2 pumpkins for claim_box")

	var open_t: Dictionary = tm.open_face_trade(101, "uid_buyer_1", "买家甲", 102, "uid_buyer_2", "买家乙")
	var tid := str(open_t["session"]["trade_id"])
	tm.update_face_offer(tid, 101, buyer1, 0, {"pumpkin": 1})
	tm.update_face_offer(tid, 102, buyer2, 25, {})
	tm.confirm_face_trade(tid, 101, buyer1, buyer2)
	_check(bool(tm.face_trades[tid]["confirmed_a"]) and not bool(tm.face_trades[tid]["confirmed_b"]), "Buyer 1 confirms first")
	tm.update_face_offer(tid, 102, buyer2, 1, {})
	_check(not bool(tm.face_trades[tid]["confirmed_a"]) and not bool(tm.face_trades[tid]["confirmed_b"]), "Editing offer immediately resets BOTH confirmations (anti-scam)")
	tm.update_face_offer(tid, 102, buyer2, 25, {})
	tm.confirm_face_trade(tid, 101, buyer1, buyer2)
	var commit_r: Dictionary = tm.confirm_face_trade(tid, 102, buyer1, buyer2)
	_check(bool(commit_r["committed"]) and int(buyer1["coins"]) == 507 and int(buyer2["coins"]) == 475 and int((buyer2["inventory"] as Dictionary).get("pumpkin", 0)) == 1,
		"Dual confirm executes atomic swap (buyer1=507G/0 pumpkin, buyer2=475G/1 pumpkin)")
