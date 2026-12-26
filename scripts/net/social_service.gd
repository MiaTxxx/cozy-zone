class_name SocialService
extends RefCounted

# Crockford Base32 alphabet (no 0/O/1/I to avoid visual confusion in friend codes).
const CODE_ALPHABET := "23456789ABCDEFGHJKLMNPQRSTUVWXYZ"
const MAX_SEARCH_RESULTS := 20
const MAX_FRIENDS := 100
const MAX_PENDING_REQUESTS := 50

# player_uid -> {player_uid, friend_code, display_name, gender, outfit_style, hair_style, last_seen_unix}
var directory: Dictionary = {}
# friend_code -> player_uid
var code_to_uid: Dictionary = {}
# player_uid -> Array[String] of friend player_uids
var friends: Dictionary = {}
# target_uid -> Array[Dictionary] of {from_uid, created_unix}
var pending_requests: Dictionary = {}

var _rng := RandomNumberGenerator.new()


func _init() -> void:
	_rng.randomize()


func reset() -> void:
	directory.clear()
	code_to_uid.clear()
	friends.clear()
	pending_requests.clear()


func _generate_unique_code() -> String:
	for _attempt in range(64):
		var a := ""
		var b := ""
		for _i in range(4):
			a += CODE_ALPHABET[_rng.randi_range(0, CODE_ALPHABET.length() - 1)]
			b += CODE_ALPHABET[_rng.randi_range(0, CODE_ALPHABET.length() - 1)]
		var code := "CZ-%s-%s" % [a, b]
		if not code_to_uid.has(code):
			return code
	return "CZ-%04X-%04X" % [_rng.randi() & 0xFFFF, _rng.randi() & 0xFFFF]


func normalize_code(raw: String) -> String:
	var cleaned := raw.strip_edges().to_upper().replace(" ", "")
	if cleaned.length() == 8 and not cleaned.begins_with("CZ-"):
		cleaned = "CZ-%s-%s" % [cleaned.substr(0, 4), cleaned.substr(4, 4)]
	elif cleaned.length() == 10 and cleaned.begins_with("CZ") and not cleaned.begins_with("CZ-"):
		cleaned = "CZ-%s-%s" % [cleaned.substr(2, 4), cleaned.substr(6, 4)]
	return cleaned


func register_or_update_profile(rec: Dictionary) -> String:
	var uid := str(rec.get("player_uid", "")).strip_edges()
	if uid.is_empty():
		return ""
	var existing: Dictionary = directory.get(uid, {})
	var code := str(rec.get("friend_code", "")).strip_edges()
	if code.is_empty():
		code = str(existing.get("friend_code", "")).strip_edges()
	if code.is_empty() or (code_to_uid.has(code) and str(code_to_uid[code]) != uid):
		code = _generate_unique_code()
	rec["friend_code"] = code
	code_to_uid[code] = uid
	directory[uid] = {
		"player_uid": uid,
		"friend_code": code,
		"display_name": str(rec.get("player_name", existing.get("display_name", "旅人"))),
		"gender": str(rec.get("player_gender", existing.get("gender", "boy"))),
		"outfit_style": str(rec.get("player_outfit_style", existing.get("outfit_style", "classic"))),
		"hair_style": str(rec.get("player_hair_style", existing.get("hair_style", "curlyhair"))),
		"last_seen_unix": int(Time.get_unix_time_from_system()),
	}
	if not friends.has(uid):
		friends[uid] = []
	if not pending_requests.has(uid):
		pending_requests[uid] = []
	return code


func get_friend_code(uid: String) -> String:
	if directory.has(uid):
		return str((directory[uid] as Dictionary).get("friend_code", ""))
	return ""


func get_display_name(uid: String) -> String:
	if directory.has(uid):
		return str((directory[uid] as Dictionary).get("display_name", uid.left(8)))
	return uid.left(8)


func are_friends(uid_a: String, uid_b: String) -> bool:
	if uid_a.is_empty() or uid_b.is_empty() or uid_a == uid_b:
		return false
	var list_a: Array = friends.get(uid_a, [])
	return uid_b in list_a


func get_friend_uids(uid: String) -> Array[String]:
	var out: Array[String] = []
	for raw in (friends.get(uid, []) as Array):
		var s := str(raw)
		if not s.is_empty() and not (s in out):
			out.append(s)
	return out


func _relation_state(viewer_uid: String, target_uid: String) -> String:
	if viewer_uid == target_uid:
		return "self"
	if are_friends(viewer_uid, target_uid):
		return "friend"
	for req in (pending_requests.get(target_uid, []) as Array):
		if typeof(req) == TYPE_DICTIONARY and str((req as Dictionary).get("from_uid", "")) == viewer_uid:
			return "outgoing"
	for req in (pending_requests.get(viewer_uid, []) as Array):
		if typeof(req) == TYPE_DICTIONARY and str((req as Dictionary).get("from_uid", "")) == target_uid:
			return "incoming"
	return "none"


func build_profile_card(target_uid: String, viewer_uid: String, online_uids: Dictionary) -> Dictionary:
	if not directory.has(target_uid):
		return {}
	var p: Dictionary = directory[target_uid]
	return {
		"player_uid": target_uid,
		"friend_code": str(p.get("friend_code", "")),
		"display_name": str(p.get("display_name", "旅人")),
		"gender": str(p.get("gender", "boy")),
		"outfit_style": str(p.get("outfit_style", "classic")),
		"hair_style": str(p.get("hair_style", "curlyhair")),
		"online": online_uids.has(target_uid),
		"relation": _relation_state(viewer_uid, target_uid),
	}


func lookup_players(viewer_uid: String, query_type: String, query_value: String, online_uids: Dictionary) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	var q := query_value.strip_edges()
	if q.is_empty():
		return results
	if query_type == "code":
		var norm := normalize_code(q)
		if code_to_uid.has(norm):
			var uid := str(code_to_uid[norm])
			var card := build_profile_card(uid, viewer_uid, online_uids)
			if not card.is_empty():
				results.append(card)
		return results
	if query_type == "uid":
		var card := build_profile_card(q, viewer_uid, online_uids)
		if not card.is_empty():
			results.append(card)
		return results
	# Name search (case-insensitive substring match, online players first)
	var needle := q.to_lower()
	var matched_uids: Array[String] = []
	for raw_uid in directory.keys():
		var uid := str(raw_uid)
		var nm := str((directory[raw_uid] as Dictionary).get("display_name", "")).to_lower()
		if nm.contains(needle):
			matched_uids.append(uid)
	matched_uids.sort_custom(func(a: String, b: String) -> bool:
		var oa := online_uids.has(a)
		var ob := online_uids.has(b)
		if oa != ob:
			return oa
		return get_display_name(a) < get_display_name(b)
	)
	for uid in matched_uids:
		if results.size() >= MAX_SEARCH_RESULTS:
			break
		var card := build_profile_card(uid, viewer_uid, online_uids)
		if not card.is_empty():
			results.append(card)
	return results


func send_friend_request(from_uid: String, target_uid: String) -> Dictionary:
	if from_uid.is_empty() or target_uid.is_empty() or from_uid == target_uid:
		return {"ok": false, "message": "不能添加自己为好友"}
	if not directory.has(target_uid):
		return {"ok": false, "message": "未找到该玩家"}
	if are_friends(from_uid, target_uid):
		return {"ok": false, "message": "你们已经是好友了"}
	if get_friend_uids(from_uid).size() >= MAX_FRIENDS:
		return {"ok": false, "message": "好友数量已达上限"}
	# If target already requested us, auto-accept!
	var my_in: Array = pending_requests.get(from_uid, [])
	for i in range(my_in.size()):
		if typeof(my_in[i]) == TYPE_DICTIONARY and str((my_in[i] as Dictionary).get("from_uid", "")) == target_uid:
			return respond_friend_request(from_uid, target_uid, true)
	var target_in: Array = pending_requests.get(target_uid, [])
	for req in target_in:
		if typeof(req) == TYPE_DICTIONARY and str((req as Dictionary).get("from_uid", "")) == from_uid:
			return {"ok": false, "message": "已发出过好友申请，请等待对方确认"}
	if target_in.size() >= MAX_PENDING_REQUESTS:
		target_in.remove_at(0)
	target_in.append({"from_uid": from_uid, "created_unix": int(Time.get_unix_time_from_system())})
	pending_requests[target_uid] = target_in
	return {"ok": true, "auto_accepted": false, "message": "已向 %s 发送好友申请" % get_display_name(target_uid)}


func respond_friend_request(target_uid: String, from_uid: String, accept: bool) -> Dictionary:
	var target_in: Array = pending_requests.get(target_uid, [])
	var found_idx := -1
	for i in range(target_in.size()):
		if typeof(target_in[i]) == TYPE_DICTIONARY and str((target_in[i] as Dictionary).get("from_uid", "")) == from_uid:
			found_idx = i
			break
	if found_idx < 0:
		return {"ok": false, "message": "该好友申请已失效"}
	target_in.remove_at(found_idx)
	pending_requests[target_uid] = target_in
	if not accept:
		return {"ok": true, "accepted": false, "message": "已拒绝 %s 的好友申请" % get_display_name(from_uid)}
	var fa: Array = friends.get(target_uid, [])
	var fb: Array = friends.get(from_uid, [])
	if not (from_uid in fa):
		fa.append(from_uid)
	if not (target_uid in fb):
		fb.append(target_uid)
	friends[target_uid] = fa
	friends[from_uid] = fb
	return {"ok": true, "accepted": true, "message": "已与 %s 成为好友！" % get_display_name(from_uid)}


func remove_friend(uid_a: String, uid_b: String) -> Dictionary:
	if not are_friends(uid_a, uid_b):
		return {"ok": false, "message": "对方不是你的好友"}
	var fa: Array = friends.get(uid_a, [])
	var fb: Array = friends.get(uid_b, [])
	fa.erase(uid_b)
	fb.erase(uid_a)
	friends[uid_a] = fa
	friends[uid_b] = fb
	return {"ok": true, "message": "已解除与 %s 的好友关系" % get_display_name(uid_b)}


func build_social_snapshot(uid: String, online_uids: Dictionary) -> Dictionary:
	var friend_cards: Array[Dictionary] = []
	for fid in get_friend_uids(uid):
		var c := build_profile_card(fid, uid, online_uids)
		if not c.is_empty():
			friend_cards.append(c)
	var req_cards: Array[Dictionary] = []
	for req in (pending_requests.get(uid, []) as Array):
		if typeof(req) == TYPE_DICTIONARY:
			var from_u := str((req as Dictionary).get("from_uid", ""))
			var c := build_profile_card(from_u, uid, online_uids)
			if not c.is_empty():
				c["created_unix"] = int((req as Dictionary).get("created_unix", 0))
				req_cards.append(c)
	return {
		"my_uid": uid,
		"my_code": get_friend_code(uid),
		"my_name": get_display_name(uid),
		"friends": friend_cards,
		"incoming_requests": req_cards,
	}


func serialize() -> Dictionary:
	return {
		"directory": directory.duplicate(true),
		"friends": friends.duplicate(true),
		"pending_requests": pending_requests.duplicate(true),
	}


func deserialize(data: Dictionary) -> void:
	reset()
	var raw_dir: Variant = data.get("directory", {})
	if typeof(raw_dir) == TYPE_DICTIONARY:
		for raw_uid in (raw_dir as Dictionary).keys():
			var uid := str(raw_uid)
			var entry: Variant = (raw_dir as Dictionary)[raw_uid]
			if uid.is_empty() or typeof(entry) != TYPE_DICTIONARY:
				continue
			var ed := (entry as Dictionary).duplicate(true)
			var code := str(ed.get("friend_code", "")).strip_edges()
			if code.is_empty():
				code = _generate_unique_code()
				ed["friend_code"] = code
			ed["player_uid"] = uid
			directory[uid] = ed
			code_to_uid[code] = uid
	var raw_fr: Variant = data.get("friends", {})
	if typeof(raw_fr) == TYPE_DICTIONARY:
		for raw_uid in (raw_fr as Dictionary).keys():
			var uid := str(raw_uid)
			var arr: Variant = (raw_fr as Dictionary)[raw_uid]
			if typeof(arr) == TYPE_ARRAY:
				var clean: Array = []
				for fid in (arr as Array):
					var sf := str(fid)
					if not sf.is_empty() and sf != uid and not (sf in clean):
						clean.append(sf)
				friends[uid] = clean
	var raw_pr: Variant = data.get("pending_requests", {})
	if typeof(raw_pr) == TYPE_DICTIONARY:
		for raw_uid in (raw_pr as Dictionary).keys():
			var uid := str(raw_uid)
			var arr: Variant = (raw_pr as Dictionary)[raw_uid]
			if typeof(arr) == TYPE_ARRAY:
				var clean: Array = []
				for r in (arr as Array):
					if typeof(r) == TYPE_DICTIONARY and not str((r as Dictionary).get("from_uid", "")).is_empty():
						clean.append((r as Dictionary).duplicate(true))
				pending_requests[uid] = clean
