class_name StoryEventCatalog
extends RefCounted

# Lightweight declarative catalog for Chapter 1 (S01-S08, 3 priority NPC arcs,
# and 3 supporting neighbor short events = 17 standalone Spring events).
# Keeps stable event IDs, prerequisites, choices, world changes, and player-facing
# tracking copy in one place.

const BENCH_WOOD_COST := 8

const EVENTS := {
	"spring_s01_arrival": {
		"id": "spring_s01_arrival",
		"code": "S01",
		"category": "main",
		"chapter": 1,
		"scope": "personal",
		"title": "临时停靠 · 摆正旧站牌",
		"location": "林间小站",
		"scene_id": "station_path",
		"hint": "和老站长周伯打声招呼，顺手帮他把斜放的旧站牌摆回屋檐下",
		"npc": "station_master",
		"requires": [],
		"facility_key": "station_sign_fixed",
	},
	"spring_s02_three_plots": {
		"id": "spring_s02_three_plots",
		"code": "S02",
		"category": "main",
		"chapter": 1,
		"scope": "personal",
		"title": "留下三格田",
		"location": "橡树小屋庭院",
		"scene_id": "cottage_yard",
		"hint": "在庭院种下并浇水 3 格春季种子；要是种子不够，可向阿禾一次性补领",
		"npc": "companion",
		"requires": ["spring_s01_arrival"],
	},
	"spring_s03_bench": {
		"id": "spring_s03_bench",
		"code": "S03",
		"category": "main",
		"chapter": 1,
		"scope": "public_facility",
		"title": "借来的长凳",
		"location": "林间小站",
		"scene_id": "station_path",
		"hint": "二选一：带 8 份木材请阿木修好凳脚，或找梅婶搬来一张闲置旧凳",
		"npc": "station_master",
		"requires": ["spring_s02_three_plots"],
		"branches": ["wood_repair", "mei_bench"],
		"facility_key": "station_bench_style",
	},
	"spring_s04_first_harvest": {
		"id": "spring_s04_first_harvest",
		"code": "S04",
		"category": "main",
		"chapter": 1,
		"scope": "personal",
		"title": "第一份收成",
		"location": "橡树小屋庭院",
		"scene_id": "cottage_yard",
		"hint": "收获任意一株作物，决定留 1 份蔬菜共餐，其余放进出货箱",
		"npc": "farmer",
		"requires": ["spring_s03_bench"],
	},
	"spring_s05_duty_roster": {
		"id": "spring_s05_duty_roster",
		"code": "S05",
		"category": "main",
		"chapter": 1,
		"scope": "personal",
		"title": "一张轮值表",
		"location": "林间小站",
		"scene_id": "station_path",
		"hint": "和周伯、伙伴、阿禾商量分工，你只需认领一项（供菜 / 修整 / 备鲜）",
		"npc": "station_master",
		"requires": ["spring_s04_first_harvest"],
		"branches": ["veggies", "timber", "river_fresh"],
	},
	"spring_s06_eaves_meal": {
		"id": "spring_s06_eaves_meal",
		"code": "S06",
		"category": "main",
		"chapter": 1,
		"scope": "public_facility",
		"title": "屋檐下开饭",
		"location": "林间小站",
		"scene_id": "station_path",
		"hint": "随时回到林间小站屋檐下，选择「今天开饭」或「另约一天」",
		"npc": "grandma",
		"requires": ["spring_s05_duty_roster"],
		"facility_key": "communal_table_stage",
	},
	"spring_s07_festival_seat": {
		"id": "spring_s07_festival_seat",
		"code": "S07",
		"category": "main",
		"chapter": 1,
		"scope": "public_facility",
		"title": "花祭的空位",
		"location": "林间小站",
		"scene_id": "station_path",
		"hint": "春 13 日花祭或随时找周伯补办，为一位不常来的邻居留一个座位",
		"npc": "station_master",
		"requires": ["spring_s06_eaves_meal"],
		"branches": ["painter", "lumberjack", "skeleton"],
		"facility_key": "festival_seat_guest",
	},
	"spring_s08_table_future": {
		"id": "spring_s08_table_future",
		"code": "S08",
		"category": "main",
		"chapter": 1,
		"scope": "public_facility",
		"title": "下周还开吗",
		"location": "林间小站",
		"scene_id": "station_path",
		"hint": "与周伯商量固定公共长桌的常设用途（茶角 / 种子交换格），修缮礼堂门廊",
		"npc": "station_master",
		"requires": ["spring_s07_festival_seat"],
		"branches": ["tea_corner", "seed_swap"],
		"facility_key": "communal_table_fixture",
	},
	"arc_zhoubo_2_lostfound": {
		"id": "arc_zhoubo_2_lostfound",
		"code": "周伯·二",
		"category": "arc",
		"chapter": 1,
		"scope": "personal",
		"title": "失物招领的归处",
		"location": "林间小站",
		"scene_id": "station_path",
		"hint": "帮周伯把两件旧失物整理好，决定无人认领的旧物放展格还是留值班桌",
		"npc": "station_master",
		"requires": ["spring_s05_duty_roster"],
		"branches": ["display_shelf", "keep_desk"],
		"facility_key": "station_lostfound_display",
	},
	"arc_zhoubo_3_dayoff": {
		"id": "arc_zhoubo_3_dayoff",
		"code": "周伯·三",
		"category": "arc",
		"chapter": 1,
		"scope": "public_facility",
		"title": "把钥匙交出去",
		"location": "林间小站",
		"scene_id": "station_path",
		"hint": "和周伯确认轮值表，让他第一次放心去溪流花谷喝茶歇脚",
		"npc": "station_master",
		"requires": ["arc_zhoubo_2_lostfound", "spring_s06_eaves_meal"],
		"facility_key": "zhoubo_dayoff_active",
	},
	"arc_companion_2_notes": {
		"id": "arc_companion_2_notes",
		"code": "伙伴·二",
		"category": "arc",
		"chapter": 1,
		"scope": "personal",
		"title": "植物观察记录",
		"location": "橡树小屋庭院",
		"scene_id": "cottage_yard",
		"hint": "帮伙伴准备短期园艺课程的观察页（花谷笔记 / 庭院样本 / 速写图页任选）",
		"npc": "companion",
		"requires": ["spring_s04_first_harvest"],
		"branches": ["valley_notes", "farm_sample", "painter_sketch"],
	},
	"arc_companion_3_course": {
		"id": "arc_companion_3_course",
		"code": "伙伴·三",
		"category": "arc",
		"chapter": 1,
		"scope": "personal",
		"title": "自己的那一页",
		"location": "橡树小屋庭院",
		"scene_id": "cottage_yard",
		"hint": "听伙伴说出外出短期学习的打算，给出你的回应（友情与恋爱各自完整）",
		"npc": "companion",
		"requires": ["arc_companion_2_notes", "spring_s06_eaves_meal"],
		"branches": ["support", "miss_you", "keep_writing"],
		"facility_key": "companion_study_notes_on_table",
	},
	"arc_ahe_2_trial_order": {
		"id": "arc_ahe_2_trial_order",
		"code": "阿禾·二",
		"category": "arc",
		"chapter": 1,
		"scope": "personal",
		"title": "三筐蔬菜的小试单",
		"location": "橡树小屋庭院",
		"scene_id": "cottage_yard",
		"hint": "和阿禾分工试单（交一份蔬菜 / 改菜单 / 请梅婶搭把手均可）",
		"npc": "farmer",
		"requires": ["spring_s04_first_harvest"],
		"branches": ["deliver_crop", "swap_recipe", "ask_neighbor"],
	},
	"arc_ahe_3_shared_sign": {
		"id": "arc_ahe_3_shared_sign",
		"code": "阿禾·三",
		"category": "arc",
		"chapter": 1,
		"scope": "personal",
		"title": "写着两个名字的木牌",
		"location": "橡树小屋庭院",
		"scene_id": "cottage_yard",
		"hint": "回访阿禾，聊聊约定好的有限互助与集市双名牌",
		"npc": "farmer",
		"requires": ["arc_ahe_2_trial_order", "spring_s06_eaves_meal"],
		"facility_key": "ahe_dual_sign",
	},
	"short_mei_letter": {
		"id": "short_mei_letter",
		"code": "梅婶",
		"category": "short",
		"chapter": 1,
		"scope": "public_facility",
		"title": "没有催促的家常信",
		"location": "橡树小屋庭院",
		"scene_id": "cottage_yard",
		"hint": "帮梅婶整理寄给远方孙子的家常信，为长桌多添一把可借用的椅子",
		"npc": "grandma",
		"requires": ["spring_s03_bench"],
		"facility_key": "mei_guest_chair",
	},
	"short_amu_timber": {
		"id": "short_amu_timber",
		"code": "阿木",
		"category": "short",
		"chapter": 1,
		"scope": "public_facility",
		"title": "留一段旧木纹",
		"location": "微风松林",
		"scene_id": "whispering_woods",
		"hint": "帮阿木比较两段木料，决定站台长凳保留旧木纹还是换新板",
		"npc": "lumberjack",
		"requires": ["spring_s03_bench"],
		"branches": ["keep_old_grain", "fresh_plank"],
		"facility_key": "amu_timber_seam",
	},
	"short_shenmo_album": {
		"id": "short_shenmo_album",
		"code": "沈墨",
		"category": "short",
		"chapter": 1,
		"scope": "public_facility",
		"title": "保留修改痕迹的画册",
		"location": "溪流花谷",
		"scene_id": "stream_valley",
		"hint": "和沈墨聊旧照片的三种说法，把共同画册挂进小站礼堂",
		"npc": "painter",
		"requires": ["spring_s05_duty_roster"],
		"facility_key": "hall_shared_album",
	},
}

const ORDERED_PILOT_IDS: Array[String] = [
	"spring_s01_arrival",
	"spring_s02_three_plots",
	"spring_s03_bench",
	"spring_s04_first_harvest",
	"spring_s05_duty_roster",
	"spring_s06_eaves_meal",
]

const ORDERED_MAIN_SPRING_IDS: Array[String] = [
	"spring_s01_arrival",
	"spring_s02_three_plots",
	"spring_s03_bench",
	"spring_s04_first_harvest",
	"spring_s05_duty_roster",
	"spring_s06_eaves_meal",
	"spring_s07_festival_seat",
	"spring_s08_table_future",
]

const PRIORITY_ARC_IDS: Array[String] = [
	"arc_zhoubo_2_lostfound",
	"arc_zhoubo_3_dayoff",
	"arc_companion_2_notes",
	"arc_companion_3_course",
	"arc_ahe_2_trial_order",
	"arc_ahe_3_shared_sign",
]

const SHORT_EVENT_IDS: Array[String] = [
	"short_mei_letter",
	"short_amu_timber",
	"short_shenmo_album",
]


static func get_event(event_id: String) -> Dictionary:
	return (EVENTS.get(event_id, {}) as Dictionary).duplicate(true)


static func is_unlocked(event_id: String, gs: Node) -> bool:
	var ev: Dictionary = EVENTS.get(event_id, {})
	if ev.is_empty():
		return false
	for req in (ev.get("requires", []) as Array):
		if not gs.is_story_event_completed(str(req)):
			return false
	return true


static func get_pending_event_for_npc(npc_id: String, gs: Node) -> String:
	# Priority: current main beat -> priority character arcs -> supporting short events.
	for eid in ORDERED_MAIN_SPRING_IDS:
		var ev: Dictionary = EVENTS.get(eid, {})
		if str(ev.get("npc", "")) == npc_id and is_unlocked(eid, gs) and not gs.is_story_event_completed(eid):
			return eid
		# S03 bench can also be advanced at Grandma (mei_bench) or Lumberjack (wood_repair).
		if eid == "spring_s03_bench" and npc_id in ["grandma", "lumberjack"] and is_unlocked(eid, gs) and not gs.is_story_event_completed(eid):
			return eid
	for eid in PRIORITY_ARC_IDS:
		var ev: Dictionary = EVENTS.get(eid, {})
		if str(ev.get("npc", "")) == npc_id and is_unlocked(eid, gs) and not gs.is_story_event_completed(eid):
			return eid
	for eid in SHORT_EVENT_IDS:
		var ev: Dictionary = EVENTS.get(eid, {})
		if str(ev.get("npc", "")) == npc_id and is_unlocked(eid, gs) and not gs.is_story_event_completed(eid):
			return eid
	return ""


static func get_active_primary_goal(gs: Node) -> Dictionary:
	for eid in ORDERED_MAIN_SPRING_IDS:
		if not gs.is_story_event_completed(eid):
			var ev: Dictionary = EVENTS[eid]
			return {
				"id": eid,
				"code": str(ev.get("code", "")),
				"title": str(ev.get("title", "")),
				"location": str(ev.get("location", "")),
				"hint": str(ev.get("hint", "")),
			}
	var act_info: Dictionary = gs.get_story_act_info()
	return {
		"id": "main_act_%d" % int(act_info.get("act_num", 1)),
		"code": "主线",
		"title": str(act_info.get("act_title", "山谷日常")),
		"location": "林间小站",
		"hint": str(act_info.get("objective", "")),
	}


static func get_optional_goals(gs: Node) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for eid in PRIORITY_ARC_IDS:
		if out.size() >= 2:
			return out
		if is_unlocked(eid, gs) and not gs.is_story_event_completed(eid):
			var ev: Dictionary = EVENTS[eid]
			out.append({
				"id": eid,
				"title": "%s · %s" % [str(ev.get("code", "人物")), str(ev.get("title", ""))],
				"hint": str(ev.get("hint", "")),
			})
	for eid in SHORT_EVENT_IDS:
		if out.size() >= 2:
			return out
		if is_unlocked(eid, gs) and not gs.is_story_event_completed(eid):
			var ev: Dictionary = EVENTS[eid]
			out.append({
				"id": eid,
				"title": "%s · %s" % [str(ev.get("code", "邻里")), str(ev.get("title", ""))],
				"hint": str(ev.get("hint", "")),
			})
	var unread: int = gs.get_unread_mail_count() if gs.has_method("get_unread_mail_count") else 0
	if unread > 0 and out.size() < 2:
		out.append({
			"id": "opt_mail",
			"title": "拆阅门前信箱",
			"hint": "有 %d 封未读来信" % unread,
		})
	var act_q: Array = gs.active_quests if "active_quests" in gs else []
	if act_q.size() > 0 and out.size() < 2:
		var q0: Dictionary = act_q[0]
		out.append({
			"id": "opt_quest",
			"title": str(q0.get("title", "集市委托")),
			"hint": "进度 %d/%d" % [int(q0.get("progress", 0)), int(q0.get("target", 1))],
		})
	elif out.size() < 2:
		out.append({
			"id": "opt_explore",
			"title": "去周边散步",
			"hint": "溪流花谷可垂钓，微风松林可采集木材",
		})
	return out.slice(0, 2)


static func get_tomorrow_preview(gs: Node) -> String:
	var next_day: int = int(gs.current_day)
	var days_left: int = int(gs.DAYS_PER_SEASON) - next_day
	var season_warn := ""
	if days_left >= 0 and days_left <= 2:
		season_warn = " ｜ 换季提醒：距离换季还剩 %d 天（户外未熟作物将枯萎，已成熟作物享有 3 天收尾期）" % (days_left + 1)
	var f_day: int = gs.get_festival_day(str(gs.current_season))
	if f_day > 0 and next_day == f_day:
		var f_info: Dictionary = gs.get_festival_info(str(gs.current_season))
		return "明天期待：今日正是「%s」庆典，记得前往指定会场！%s" % [str(f_info.get("name", "季节庆典")), season_warn]
	if f_day > 0 and next_day == f_day - 1:
		var f_info2: Dictionary = gs.get_festival_info(str(gs.current_season))
		return "明日期待：明天将迎来「%s」，今晚记得早些休息！%s" % [str(f_info2.get("name", "季节庆典")), season_warn]
	var table_stage := int(gs.public_facilities.get("communal_table_stage", 0))
	if gs.is_story_event_completed("spring_s04_first_harvest") and table_stage >= 1 and not gs.is_story_event_completed("spring_s06_eaves_meal"):
		return "明日期待：梅婶已在林间小站屋檐下摆好备餐用品，随时可以约大家开饭。%s" % season_warn
	if gs.is_story_event_completed("spring_s02_three_plots") and not gs.is_story_event_completed("spring_s03_bench"):
		return "明日期待：周伯还在屋檐下惦记那张缺腿长凳，去林间小站帮他想想办法吧。%s" % season_warn
	var watered_cnt := 0
	for k in gs.farm_plots.keys():
		var p: Variant = gs.farm_plots[k]
		if typeof(p) == TYPE_DICTIONARY and not str((p as Dictionary).get("crop", "")).is_empty() and int((p as Dictionary).get("stage", 0)) < 4:
			watered_cnt += 1
	if watered_cnt > 0:
		return "明日期待：庭院里有 %d 株作物正在成长，记得清晨去照料与看看门前信箱。%s" % [watered_cnt, season_warn]
	var goal := get_active_primary_goal(gs)
	return "明日期待：%s —— %s%s" % [str(goal.get("title", "")), str(goal.get("location", "山谷")), season_warn]
