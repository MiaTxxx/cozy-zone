class_name PublicEventsService
extends RefCounted

const MAX_SKI_LEADERBOARD := 20
const SKI_MIN_SEC := 5.0
const SKI_MAX_SEC := 3600.0
const FISHING_DERBY_DURATION_SEC := 180.0

# Array[Dictionary]: {uid, display_name, best_time, date_text}
var ski_leaderboard: Array[Dictionary] = []

# Active Mirror Lake fishing derby session
var fishing_derby_active: bool = false
var fishing_derby_end_unix: int = 0
# uid -> {display_name, best_cm, catch_count, score}
var fishing_derby_scores: Dictionary = {}

# Festival multiplayer scoreboard (keyed by "<year>_<season>")
# key -> {uid -> {display_name, score}}
var festival_board: Dictionary = {}


func reset() -> void:
	ski_leaderboard.clear()
	fishing_derby_active = false
	fishing_derby_end_unix = 0
	fishing_derby_scores.clear()
	festival_board.clear()


func record_ski_time(uid: String, display_name: String, time_sec: float, date_text: String) -> Dictionary:
	if uid.is_empty() or not is_finite(time_sec) or time_sec < SKI_MIN_SEC or time_sec > SKI_MAX_SEC:
		return {"ok": false, "improved": false}
	var improved := false
	var found := false
	for entry in ski_leaderboard:
		if str(entry.get("uid", "")) == uid:
			found = true
			entry["display_name"] = display_name
			if time_sec < float(entry.get("best_time", 9999.0)):
				entry["best_time"] = snappedf(time_sec, 0.01)
				entry["date_text"] = date_text
				improved = true
			break
	if not found:
		ski_leaderboard.append({
			"uid": uid,
			"display_name": display_name,
			"best_time": snappedf(time_sec, 0.01),
			"date_text": date_text,
		})
		improved = true
	ski_leaderboard.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a.get("best_time", 9999.0)) < float(b.get("best_time", 9999.0))
	)
	if ski_leaderboard.size() > MAX_SKI_LEADERBOARD:
		ski_leaderboard.resize(MAX_SKI_LEADERBOARD)
	var rank := -1
	for i in range(ski_leaderboard.size()):
		if str(ski_leaderboard[i].get("uid", "")) == uid:
			rank = i + 1
			break
	return {"ok": true, "improved": improved, "rank": rank, "leaderboard": ski_leaderboard.duplicate(true)}


func start_fishing_derby(duration_sec: float = FISHING_DERBY_DURATION_SEC) -> Dictionary:
	if fishing_derby_active:
		return {"ok": false, "message": "镜湖钓鱼比赛正在进行中"}
	fishing_derby_active = true
	fishing_derby_end_unix = int(Time.get_unix_time_from_system()) + int(duration_sec)
	fishing_derby_scores.clear()
	return {"ok": true, "end_unix": fishing_derby_end_unix}


func record_derby_catch(uid: String, display_name: String, fish_cm: int, is_legend: bool = false) -> void:
	if not fishing_derby_active or uid.is_empty():
		return
	var cur: Dictionary = fishing_derby_scores.get(uid, {"uid": uid, "display_name": display_name, "best_cm": 0, "catch_count": 0, "score": 0})
	cur["display_name"] = display_name
	cur["catch_count"] = int(cur["catch_count"]) + 1
	cur["best_cm"] = maxi(int(cur["best_cm"]), fish_cm)
	cur["score"] = int(cur["score"]) + fish_cm + (120 if is_legend else 20)
	fishing_derby_scores[uid] = cur


func get_derby_standings() -> Array[Dictionary]:
	var arr: Array[Dictionary] = []
	for raw in fishing_derby_scores.values():
		arr.append((raw as Dictionary).duplicate(true))
	arr.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("score", 0)) > int(b.get("score", 0))
	)
	return arr


func finish_fishing_derby_if_due(now_unix: int) -> Dictionary:
	if not fishing_derby_active or now_unix < fishing_derby_end_unix:
		return {"finished": false}
	return force_finish_fishing_derby()


func force_finish_fishing_derby() -> Dictionary:
	fishing_derby_active = false
	var standings := get_derby_standings()
	var rewards: Dictionary = {}
	for i in range(standings.size()):
		var uid := str(standings[i].get("uid", ""))
		var coins := 300 if i == 0 else (180 if i == 1 else (100 if i == 2 else 40))
		var items := {"festival_trophy": 1} if i == 0 else {"bait": 3}
		rewards[uid] = {"rank": i + 1, "coins": coins, "items": items}
	fishing_derby_scores.clear()
	return {"finished": true, "standings": standings, "rewards": rewards}


func submit_festival_score(fest_key: String, uid: String, display_name: String, score: int) -> Dictionary:
	if not festival_board.has(fest_key):
		festival_board[fest_key] = {}
	var board: Dictionary = festival_board[fest_key]
	var prev := int((board.get(uid, {}) as Dictionary).get("score", 0))
	board[uid] = {"uid": uid, "display_name": display_name, "score": maxi(prev, score)}
	festival_board[fest_key] = board
	var rows: Array[Dictionary] = []
	var collective := 0
	for raw in board.values():
		var d := (raw as Dictionary).duplicate(true)
		collective += int(d.get("score", 0))
		rows.append(d)
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("score", 0)) > int(b.get("score", 0))
	)
	return {"standings": rows, "collective_score": collective}


func serialize() -> Dictionary:
	return {
		"ski_leaderboard": ski_leaderboard.duplicate(true),
		"festival_board": festival_board.duplicate(true),
	}


func deserialize(data: Dictionary) -> void:
	reset()
	var raw_ski: Variant = data.get("ski_leaderboard", [])
	if typeof(raw_ski) == TYPE_ARRAY:
		for e in (raw_ski as Array):
			if typeof(e) == TYPE_DICTIONARY and not str((e as Dictionary).get("uid", "")).is_empty():
				ski_leaderboard.append((e as Dictionary).duplicate(true))
	var raw_fb: Variant = data.get("festival_board", {})
	if typeof(raw_fb) == TYPE_DICTIONARY:
		festival_board = (raw_fb as Dictionary).duplicate(true)
