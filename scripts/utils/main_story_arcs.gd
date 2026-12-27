class_name MainStoryArcs
extends RefCounted

# 3-Act Valley Revival Story Arc wrapping the 6 Community Hall Heart Stones (bundles)
# and the village's return of the old steam train.
static func get_act_info(gs: Node) -> Dictionary:
	var bcount: int = (gs.bundles_completed as Array).size()
	var act1_open: bool = bool(gs.get_flag("act1_hall_unlocked", false)) or bcount >= 1
	if bcount >= 6:
		var eval_stars := compute_grandpa_rating(gs)
		return {
			"act_num": 3,
			"act_title": "终章纪念 · 蒸汽汽笛再响",
			"objective": "六枚四季心石全部点亮！已收录《四季手账》可选纪念页（%d/4 盏纪念烛）" % eval_stars["candles"],
			"detail": str(eval_stars["summary"]),
			"progress": bcount,
			"target": 6,
		}
	if bcount >= 2 or bool(gs.get_flag("act2_crisis_started", false)):
		var friend_3h := _count_friends_at_hearts(gs, 3)
		return {
			"act_num": 2,
			"act_title": "第二幕 · 晴空收购团的考验",
			"objective": "已点亮 %d/6 枚心石（可选：3心好友 %d/3 位）" % [bcount, friend_3h],
			"detail": "晴空小镇商行想收购旧礼堂改建货运仓！继续点亮全部 6 枚四季心石即可推进终章；结交邻里好友可额外提升手账评定。",
			"progress": bcount,
			"target": 6,
		}
	if act1_open:
		return {
			"act_num": 1,
			"act_title": "第一幕 · 星谷灵与四季心石",
			"objective": "修复林间旧礼堂：已点亮 %d/6 枚四季心石" % bcount,
			"detail": "前往「林间小站」旧礼堂贡献春耕、深矿、镜湖、林间、手作、星辉收集包，每枚心石都会唤醒实用设施！",
			"progress": bcount,
			"target": 6,
		}
	return {
		"act_num": 0,
		"act_title": "序章 · 外公的橡木信封",
		"objective": gs.get_current_wish_hint(),
		"detail": "认识山谷邻里、打理庭院、每天拆阅门前信箱。第 5 天周伯将寄来旧礼堂铜钥匙，开启山谷复兴主线！",
		"progress": 0,
		"target": 6,
	}


static func _count_friends_at_hearts(gs: Node, min_hearts: int) -> int:
	var n := 0
	for nid in ["companion", "station_master", "florist", "painter", "grandma", "farmer", "blacksmith", "angler", "lumberjack", "goblin", "skeleton", "city_grocer", "city_courier", "yeti"]:
		if int(gs.get_npc_hearts(nid)) >= min_hearts:
			n += 1
	return n


static func compute_grandpa_rating(gs: Node) -> Dictionary:
	var score := 0
	if int(gs.total_shipped_gold) >= 1500:
		score += 1
	if int(gs.total_shipped_gold) >= 5000:
		score += 1
	if _count_friends_at_hearts(gs, 3) >= 4:
		score += 1
	if (gs.bundles_completed as Array).size() >= 6:
		score += 1
	if bool(gs.companion_married):
		score += 1
	var candles := clampi(1 + int(score >= 2) + int(score >= 3) + int(score >= 4), 1, 4)
	var summary := "你与大家一起点亮了微风山谷的灯火！蒸汽试行班车已重返林间小站，手账随时欢迎继续添页。"
	if candles == 4:
		summary = "外公的《四季手账》添上了崭新的一页与本年度合影——所有经历都值得珍藏（可选纪念，不计道德分数）。"
	elif candles == 3:
		summary = "微风山谷在你的双手下生机勃勃，邻居们每晚都笑着提起你的名字，往后的日子依然可以按自己的节奏过。"
	return {"candles": candles, "score": score, "summary": summary}
