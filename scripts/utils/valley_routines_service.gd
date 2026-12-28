class_name ValleyRoutinesService
extends RefCounted

# Periodic Cozy Zone valley routines unlocked across the 4 seasons:
# 1. Weekly Communal Meal (Sundays 17:00-20:00 at station_path eaves table)
# 2. Daily Communal Table Fixture (Tea Corner free refill / Seed Swap 1:1)
# 3. Station Duty Roster (rotating weekly NPC duty; Wed is player's day)
# 4. Seasonal Standing Orders (weekly crate order after Autumn Ch3 with
#    artisan/cooked substitution & >=50% partial settlement at 1.35x sell price)

const MEAL_ATTENDEES_BASE: Array[String] = ["station_master", "grandma", "farmer", "companion"]
const SEASON_ORDER_POOLS := {
	"spring": ["carrot", "cabbage", "parsnip", "potato", "radish", "cauliflower"],
	"summer": ["sunflower", "beetroot", "kale", "wheat", "blueberry", "melon", "tomato", "corn"],
	"autumn": ["pumpkin", "cranberry", "eggplant", "yam"],
	"winter": ["carrot", "parsnip", "potato", "radish"],
}
const SEASON_SEED_POOLS := {
	"spring": ["carrot_seed", "cabbage_seed", "parsnip_seed", "potato_seed", "radish_seed"],
	"summer": ["sunflower_seed", "beetroot_seed", "kale_seed", "wheat_seed", "tomato_seed"],
	"autumn": ["pumpkin_seed", "cranberry_seed", "eggplant_seed", "yam_seed"],
	"winter": ["parsnip_seed", "carrot_seed", "potato_seed"],
}


static func get_abs_day(gs: Node) -> int:
	var s_idx := maxi(0, (gs.SEASONS as Array).find(str(gs.current_season)))
	return (int(gs.current_year) - 1) * 112 + s_idx * int(gs.DAYS_PER_SEASON) + int(gs.current_day)


static func get_week_index(gs: Node) -> int:
	return int((get_abs_day(gs) - 1) / 7)


# ---------------- Weekly Communal Meal ----------------

static func is_communal_meal_unlocked(gs: Node) -> bool:
	return gs.is_story_event_completed("spring_s06_eaves_meal") or int(gs.public_facilities.get("communal_table_stage", 0)) >= 2


static func is_communal_meal_day(gs: Node) -> bool:
	return int(gs.current_day) % 7 == 0


static func is_communal_meal_time(gs: Node) -> bool:
	var m := int(gs.clock_minutes)
	return is_communal_meal_unlocked(gs) and is_communal_meal_day(gs) and m >= 1020 and m < 1200


static func can_join_weekly_meal(gs: Node) -> bool:
	return is_communal_meal_unlocked(gs) and int(gs.last_communal_meal_week) != get_week_index(gs)


static func get_meal_attendees(gs: Node) -> Array[String]:
	var out: Array[String] = []
	for nid in MEAL_ATTENDEES_BASE:
		out.append(nid)
	if not str(gs.public_facilities.get("mine_safety_signs", "")).is_empty():
		out.append("skeleton")
	if not str(gs.public_facilities.get("station_pickup_cubbies", "")).is_empty():
		out.append("city_courier")
	return out


static func join_weekly_meal(gs: Node, donate_crop_or_dish: bool = false) -> Dictionary:
	if not is_communal_meal_unlocked(gs):
		return {"ok": false, "reason": "locked"}
	var wk := get_week_index(gs)
	if int(gs.last_communal_meal_week) == wk:
		gs.toast_requested.emit("这周的屋檐聚餐已经吃过啦，下周日再来凑热闹吧！")
		return {"ok": false, "reason": "already_joined"}
	var bonus := 0
	var donated: String = ""
	if donate_crop_or_dish:
		donated = str(gs.consume_first_unreserved_in_category("cooked"))
		if donated.is_empty():
			donated = str(gs.consume_first_unreserved_in_category("crop"))
		if not donated.is_empty():
			bonus = 15
	gs.last_communal_meal_week = wk
	gs.communal_meals_attended += 1
	gs.energy = gs.max_energy
	gs.fullness = 100.0
	gs.energy_changed.emit(gs.energy, gs.max_energy)
	var guests := get_meal_attendees(gs)
	for nid in guests:
		gs.add_npc_friendship(nid, 20 + bonus)
	gs.valley_reputation += 3
	gs.state_changed.emit()
	var msg := "屋檐下热闹开饭！体力饱腹全满，在场 %d 位邻居友情 +%d" % [guests.size(), 20 + bonus]
	if not donated.is_empty():
		msg = "带上「%s」加入屋檐聚餐！在场 %d 位邻居友情 +%d" % [str(gs.ITEM_NAMES.get(donated, donated)), guests.size(), 20 + bonus]
	gs.toast_requested.emit(msg)
	return {"ok": true, "guests": guests, "donated": donated, "bonus": bonus}


# ---------------- Daily Table Fixtures ----------------

static func use_tea_corner(gs: Node) -> Dictionary:
	if str(gs.public_facilities.get("communal_table_fixture", "")) != "tea_corner":
		return {"ok": false, "reason": "not_tea_corner"}
	var today := get_abs_day(gs)
	if int(gs.last_tea_corner_day) == today:
		gs.toast_requested.emit("今天的免费热茶已经喝过啦，明天再来歇脚吧")
		return {"ok": false, "reason": "already_used"}
	gs.last_tea_corner_day = today
	gs.energy = minf(gs.max_energy, gs.energy + 35.0)
	gs.fullness = minf(100.0, gs.fullness + 10.0)
	gs.energy_changed.emit(gs.energy, gs.max_energy)
	gs.state_changed.emit()
	gs.toast_requested.emit("在公共茶角喝了杯热茶：体力 +35 · 饱腹 +10")
	return {"ok": true}


static func use_seed_swap(gs: Node) -> Dictionary:
	if str(gs.public_facilities.get("communal_table_fixture", "")) != "seed_swap":
		return {"ok": false, "reason": "not_seed_swap"}
	var today := get_abs_day(gs)
	if int(gs.last_seed_swap_day) == today:
		gs.toast_requested.emit("今天已经在种子交换格换过啦，明天再来看看")
		return {"ok": false, "reason": "already_used"}
	var give_id: String = str(gs.consume_first_unreserved_in_category("crop"))
	if give_id.is_empty():
		var all_seeds: Array = gs.SEED_PRICES.keys()
		for raw_s in all_seeds:
			var sid := str(raw_s)
			if gs.get_item_count(sid) > 0 and not gs.is_item_reserved(sid):
				gs.consume_item(sid, 1)
				give_id = sid
				break
	if give_id.is_empty():
		gs.toast_requested.emit("种子交换格需要 1 份未保留的作物或种子才能互换")
		return {"ok": false, "reason": "no_item"}
	var pool: Array = SEASON_SEED_POOLS.get(str(gs.current_season), SEASON_SEED_POOLS["spring"])
	var pick := str(pool[posmod(today + gs.current_day, pool.size())])
	gs.add_item(pick, 2)
	gs.last_seed_swap_day = today
	gs.state_changed.emit()
	gs.toast_requested.emit("种子交换格：以 %s ×1 换得 %s ×2！" % [str(gs.ITEM_NAMES.get(give_id, give_id)), str(gs.ITEM_NAMES.get(pick, pick))])
	return {"ok": true, "gave": give_id, "received": pick, "amount": 2}


# ---------------- Station Duty Roster ----------------

static func is_duty_roster_unlocked(gs: Node) -> bool:
	return gs.is_story_event_completed("spring_s05_duty_roster") or bool(gs.public_facilities.get("zhoubo_dayoff_active", false))


static func get_today_station_duty(gs: Node) -> Dictionary:
	var slot := posmod(int(gs.current_day), 7)
	match slot:
		0:
			return {"npc_id": "grandma", "label": "梅婶", "is_player_day": false}
		1:
			return {"npc_id": "grandma", "label": "梅婶", "is_player_day": false}
		2:
			return {"npc_id": "farmer", "label": "阿禾", "is_player_day": false}
		3:
			return {"npc_id": "player", "label": str(gs.player_name), "is_player_day": true}
		4:
			return {"npc_id": "farmer", "label": "阿禾", "is_player_day": false}
		5:
			return {"npc_id": "companion", "label": str(gs.get_companion_name()), "is_player_day": false}
		_:
			return {"npc_id": "lumberjack", "label": "阿木", "is_player_day": false}


static func can_do_duty_shift(gs: Node) -> bool:
	return is_duty_roster_unlocked(gs) and int(gs.last_duty_shift_week) != get_week_index(gs)


static func complete_duty_shift(gs: Node, task_kind: String = "tidy") -> Dictionary:
	if not is_duty_roster_unlocked(gs):
		return {"ok": false, "reason": "locked"}
	var wk := get_week_index(gs)
	if int(gs.last_duty_shift_week) == wk:
		gs.toast_requested.emit("本周站台轮值已完成啦，周伯这周能放心歇脚！")
		return {"ok": false, "reason": "already_done"}
	gs.last_duty_shift_week = wk
	gs.duty_shifts_completed += 1
	gs.add_coins(35)
	gs.add_npc_friendship("station_master", 25)
	gs.valley_reputation += 2
	gs.state_changed.emit()
	var task_label := "擦拭站牌与失物格" if task_kind == "tidy" else "泡迎客热茶看守站台"
	gs.toast_requested.emit("完成本周站台轮值（%s）：+35G · 周伯友情 +25" % task_label)
	return {"ok": true, "task": task_kind, "coins": 35}


# ---------------- Seasonal Standing Orders ----------------

static func is_standing_orders_unlocked(gs: Node) -> bool:
	return bool(gs.public_facilities.get("seasonal_rotation_orders", false)) or gs.is_story_event_completed("autumn_c3_04_crate_names_done") or gs.is_story_event_completed("autumn_c3_01_trial_terms")


static func ensure_weekly_standing_order(gs: Node) -> Dictionary:
	if not is_standing_orders_unlocked(gs):
		return {}
	var wk := get_week_index(gs)
	var cur: Dictionary = gs.current_standing_order if typeof(gs.current_standing_order) == TYPE_DICTIONARY else {}
	if not cur.is_empty() and int(cur.get("week", -999)) == wk:
		return cur
	var season := str(gs.current_season)
	var pool: Array = SEASON_ORDER_POOLS.get(season, SEASON_ORDER_POOLS["spring"])
	var primary_id := str(pool[posmod(wk, pool.size())])
	var base_price := int(gs.ITEM_SELL_PRICES.get(primary_id, 12))
	var unit_price := maxi(10, int(round(float(base_price) * 1.35)))
	var target_qty := 3
	cur = {
		"week": wk,
		"season": season,
		"title": "%s署名鲜货箱" % str(gs.get_season_name()),
		"primary_item": primary_id,
		"primary_name": str(gs.ITEM_NAMES.get(primary_id, primary_id)),
		"substitute_cat": "artisan",
		"target_qty": target_qty,
		"delivered_qty": 0,
		"unit_price": unit_price,
		"settled": false,
	}
	gs.current_standing_order = cur
	return cur


static func deliver_standing_order_item(gs: Node, use_substitute: bool = false) -> Dictionary:
	var order := ensure_weekly_standing_order(gs)
	if order.is_empty():
		return {"ok": false, "reason": "locked"}
	if bool(order.get("settled", false)):
		gs.toast_requested.emit("本周署名箱订单已经结算啦，下周会刷新新订单")
		return {"ok": false, "reason": "settled"}
	var target_qty := int(order.get("target_qty", 3))
	var delivered := int(order.get("delivered_qty", 0))
	if delivered >= target_qty:
		return settle_standing_order(gs)
	var item_id: String = ""
	if use_substitute:
		item_id = str(gs.consume_first_unreserved_in_category("artisan"))
		if item_id.is_empty():
			item_id = str(gs.consume_first_unreserved_in_category("cooked"))
	else:
		var want := str(order.get("primary_item", "carrot"))
		if int(gs.get_item_count(want)) > 0 and not bool(gs.is_item_reserved(want)):
			if bool(gs.consume_item(want, 1)):
				item_id = want
	if item_id.is_empty():
		gs.toast_requested.emit("背包里没有符合本周订单且未保留的货物")
		return {"ok": false, "reason": "missing_item"}
	delivered += 1
	order["delivered_qty"] = delivered
	gs.current_standing_order = order
	if delivered >= target_qty:
		return settle_standing_order(gs)
	gs.state_changed.emit()
	gs.toast_requested.emit("署名箱装入：%s ×1（进度 %d/%d）" % [str(gs.ITEM_NAMES.get(item_id, item_id)), delivered, target_qty])
	return {"ok": true, "item_id": item_id, "delivered": delivered, "target": target_qty, "settled": false}


static func settle_standing_order(gs: Node) -> Dictionary:
	var order := ensure_weekly_standing_order(gs)
	if order.is_empty() or bool(order.get("settled", false)):
		return {"ok": false, "reason": "not_ready"}
	var target_qty := int(order.get("target_qty", 3))
	var delivered := int(order.get("delivered_qty", 0))
	var min_partial := int(ceil(float(target_qty) * 0.5))
	if delivered < min_partial:
		gs.toast_requested.emit("至少装入 %d/%d 件货物才能协商减量结算" % [min_partial, target_qty])
		return {"ok": false, "reason": "below_partial"}
	var payout := delivered * int(order.get("unit_price", 15))
	if delivered >= target_qty:
		payout += 25
	order["settled"] = true
	gs.current_standing_order = order
	gs.add_coins(payout)
	gs.standing_orders_completed += 1
	gs.valley_reputation += 10 if delivered >= target_qty else 5
	gs.add_npc_friendship("city_grocer", 20)
	gs.state_changed.emit()
	var tag := "完整履约" if delivered >= target_qty else "协商减量结算"
	gs.toast_requested.emit("「%s」%s：入账 +%dG（1.35×溢价）" % [str(order.get("title", "署名箱")), tag, payout])
	return {"ok": true, "settled": true, "payout": payout, "full": delivered >= target_qty}


static func get_order_status_line(gs: Node) -> String:
	if not is_standing_orders_unlocked(gs):
		return ""
	var o := ensure_weekly_standing_order(gs)
	if o.is_empty():
		return ""
	if bool(o.get("settled", false)):
		return "本周持续订单：%s ✓ 已结算" % str(o.get("title", "署名箱"))
	return "本周持续订单：%s（%s 或加工品替代） %d/%d · 单价 %dG" % [
		str(o.get("title", "署名箱")),
		str(o.get("primary_name", "")),
		int(o.get("delivered_qty", 0)),
		int(o.get("target_qty", 3)),
		int(o.get("unit_price", 15)),
	]
