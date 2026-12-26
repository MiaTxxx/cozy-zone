class_name PrivateFarmService
extends RefCounted

const EVICTION_DURATION_MS := 10000
const ACCESS_MODES := ["apply", "open_friends", "invite_only", "closed"]
const HARVEST_MODES := ["proxy", "split", "shared"]

# owner_uid -> farm Dictionary (cached in memory on server; persisted to farms/<owner_uid>.json)
var farms: Dictionary = {}
# peer_id -> {owner_uid, visitor_uid, deadline_ms}
var evicting_peers: Dictionary = {}
# owner_uid -> Dictionary of visitor_uid -> {mode: "apply"|"invite", expires_ms: int}
var entry_tickets: Dictionary = {}
# owner_uid -> Array[Dictionary] of {visitor_uid, created_unix}
var visit_applications: Dictionary = {}


func reset() -> void:
	farms.clear()
	evicting_peers.clear()
	entry_tickets.clear()
	visit_applications.clear()


func default_farm(owner_uid: String) -> Dictionary:
	return {
		"owner_uid": owner_uid,
		"farm_plots": {},
		"tilled_plots": {},
		"plot_fertilizers": {},
		"placed_machines": [],
		"machine_counter": 0,
		"farmhouse_level": 1,
		"farm_buildings": {},
		"access": {
			"mode": "apply",
			"permanent_passes": [],
		},
		"friend_perms": {},
		"harvest_rules": {},
		"split_remainders": {},
		"shared_chests": {},
		"offline_days_settled": 0,
	}


func default_friend_perms() -> Dictionary:
	return {
		"can_visit": false,
		"can_water": false,
		"can_plant": false,
		"can_harvest": false,
		"can_decorate": false,
		"allow_offline": false,
	}


func get_or_load_farm(save_dir: String, owner_uid: String) -> Dictionary:
	if owner_uid.is_empty():
		return {}
	if farms.has(owner_uid):
		return farms[owner_uid] as Dictionary
	var loaded := SaveManager.load_mp_farm(save_dir, owner_uid)
	if loaded.is_empty():
		loaded = default_farm(owner_uid)
	else:
		_normalize_farm(loaded, owner_uid)
	farms[owner_uid] = loaded
	return loaded


func _normalize_farm(f: Dictionary, owner_uid: String) -> void:
	f["owner_uid"] = owner_uid
	for dkey in ["farm_plots", "tilled_plots", "plot_fertilizers", "farm_buildings", "friend_perms", "harvest_rules", "split_remainders", "shared_chests"]:
		if not f.has(dkey) or typeof(f[dkey]) != TYPE_DICTIONARY:
			f[dkey] = {}
	if not f.has("placed_machines") or typeof(f["placed_machines"]) != TYPE_ARRAY:
		f["placed_machines"] = []
	f["machine_counter"] = maxi(0, int(f.get("machine_counter", (f["placed_machines"] as Array).size())))
	f["farmhouse_level"] = clampi(int(f.get("farmhouse_level", 1)), 1, 3)
	if not f.has("access") or typeof(f["access"]) != TYPE_DICTIONARY:
		f["access"] = {"mode": "apply", "permanent_passes": []}
	var acc: Dictionary = f["access"]
	if not (str(acc.get("mode", "apply")) in ACCESS_MODES):
		acc["mode"] = "apply"
	if not acc.has("permanent_passes") or typeof(acc["permanent_passes"]) != TYPE_ARRAY:
		acc["permanent_passes"] = []
	f["offline_days_settled"] = maxi(0, int(f.get("offline_days_settled", 0)))


func save_farm(save_dir: String, owner_uid: String) -> bool:
	if not farms.has(owner_uid):
		return false
	return SaveManager.save_mp_farm(save_dir, owner_uid, farms[owner_uid] as Dictionary)


func save_all_loaded_farms(save_dir: String) -> void:
	for raw_uid in farms.keys():
		SaveManager.save_mp_farm(save_dir, str(raw_uid), farms[raw_uid] as Dictionary)


func get_friend_perms(farm: Dictionary, friend_uid: String) -> Dictionary:
	var fp: Dictionary = farm.get("friend_perms", {})
	var cur: Dictionary = default_friend_perms()
	if fp.has(friend_uid) and typeof(fp[friend_uid]) == TYPE_DICTIONARY:
		var raw: Dictionary = fp[friend_uid]
		for k in cur.keys():
			cur[k] = bool(raw.get(k, false))
	return cur


func get_harvest_rule(farm: Dictionary, friend_uid: String) -> Dictionary:
	var hr: Dictionary = farm.get("harvest_rules", {})
	if hr.has(friend_uid) and typeof(hr[friend_uid]) == TYPE_DICTIONARY:
		var raw: Dictionary = hr[friend_uid]
		var m := str(raw.get("mode", "proxy"))
		if not (m in HARVEST_MODES):
			m = "proxy"
		return {"mode": m, "visitor_pct": clampi(int(raw.get("visitor_pct", 30)), 0, 100)}
	return {"mode": "proxy", "visitor_pct": 0}


func set_access_mode(farm: Dictionary, mode_str: String) -> bool:
	if not (mode_str in ACCESS_MODES):
		return false
	var acc: Dictionary = farm["access"]
	acc["mode"] = mode_str
	farm["access"] = acc
	return true


func set_permanent_pass(farm: Dictionary, friend_uid: String, granted: bool) -> void:
	var acc: Dictionary = farm["access"]
	var passes: Array = acc.get("permanent_passes", [])
	if granted:
		if not (friend_uid in passes):
			passes.append(friend_uid)
	else:
		passes.erase(friend_uid)
	acc["permanent_passes"] = passes
	farm["access"] = acc


func set_friend_perms(farm: Dictionary, friend_uid: String, patch: Dictionary) -> Dictionary:
	var cur := get_friend_perms(farm, friend_uid)
	for k in cur.keys():
		if patch.has(k):
			cur[k] = bool(patch[k])
	(farm["friend_perms"] as Dictionary)[friend_uid] = cur
	return cur


func set_harvest_rule(farm: Dictionary, friend_uid: String, mode_str: String, visitor_pct: int = 30) -> Dictionary:
	if not (mode_str in HARVEST_MODES):
		mode_str = "proxy"
	var rule := {"mode": mode_str, "visitor_pct": clampi(visitor_pct, 0, 100)}
	(farm["harvest_rules"] as Dictionary)[friend_uid] = rule
	return rule


func grant_entry_ticket(owner_uid: String, visitor_uid: String, kind: String = "apply", ttl_ms: int = 600000) -> void:
	if not entry_tickets.has(owner_uid):
		entry_tickets[owner_uid] = {}
	(entry_tickets[owner_uid] as Dictionary)[visitor_uid] = {
		"kind": kind,
		"expires_ms": Time.get_ticks_msec() + ttl_ms,
	}


func revoke_entry_ticket(owner_uid: String, visitor_uid: String) -> void:
	if entry_tickets.has(owner_uid):
		(entry_tickets[owner_uid] as Dictionary).erase(visitor_uid)


func _has_valid_ticket(owner_uid: String, visitor_uid: String) -> bool:
	if not entry_tickets.has(owner_uid):
		return false
	var d: Dictionary = entry_tickets[owner_uid]
	if not d.has(visitor_uid):
		return false
	var t: Dictionary = d[visitor_uid]
	if Time.get_ticks_msec() > int(t.get("expires_ms", 0)):
		d.erase(visitor_uid)
		return false
	return true


func add_visit_application(owner_uid: String, visitor_uid: String) -> bool:
	if not visit_applications.has(owner_uid):
		visit_applications[owner_uid] = []
	var arr: Array = visit_applications[owner_uid]
	for raw in arr:
		if typeof(raw) == TYPE_DICTIONARY and str((raw as Dictionary).get("visitor_uid", "")) == visitor_uid:
			return false
	arr.append({"visitor_uid": visitor_uid, "created_unix": int(Time.get_unix_time_from_system())})
	visit_applications[owner_uid] = arr
	return true


func consume_visit_application(owner_uid: String, visitor_uid: String) -> bool:
	if not visit_applications.has(owner_uid):
		return false
	var arr: Array = visit_applications[owner_uid]
	for i in range(arr.size()):
		if typeof(arr[i]) == TYPE_DICTIONARY and str((arr[i] as Dictionary).get("visitor_uid", "")) == visitor_uid:
			arr.remove_at(i)
			return true
	return false


func can_enter_farm(farm: Dictionary, visitor_uid: String, is_friend: bool, owner_online: bool) -> Dictionary:
	var owner_uid := str(farm.get("owner_uid", ""))
	if visitor_uid == owner_uid:
		return {"ok": true, "reason": "owner"}
	if not is_friend:
		return {"ok": false, "reason": "not_friend", "message": "只有好友才能拜访该私人农场"}
	var acc: Dictionary = farm.get("access", {})
	var mode_str := str(acc.get("mode", "apply"))
	if mode_str == "closed":
		return {"ok": false, "reason": "closed", "message": "农场主人当前已暂停一切访客通行"}
	var perms := get_friend_perms(farm, visitor_uid)
	if not owner_online:
		if not bool(perms.get("allow_offline", false)):
			return {"ok": false, "reason": "offline_denied", "message": "农场主人当前离线，未对你开放离线访问权限"}
		# Offline access also requires entry permission (pass / open_friends / can_visit)
		var passes_off: Array = acc.get("permanent_passes", [])
		if mode_str == "open_friends" or (visitor_uid in passes_off) or bool(perms.get("can_visit", false)):
			return {"ok": true, "reason": "offline_allowed"}
		return {"ok": false, "reason": "entry_denied", "message": "你还没有该农场的进门通行权"}
	# Owner is online
	var passes: Array = acc.get("permanent_passes", [])
	if visitor_uid in passes:
		return {"ok": true, "reason": "permanent_pass"}
	if mode_str == "open_friends":
		return {"ok": true, "reason": "open_friends"}
	if bool(perms.get("can_visit", false)) or _has_valid_ticket(owner_uid, visitor_uid):
		return {"ok": true, "reason": "approved"}
	if mode_str == "invite_only":
		return {"ok": false, "reason": "invite_only", "message": "该农场仅限主人邀请进入"}
	return {"ok": false, "reason": "need_apply", "message": "需要向农场主人发送串门申请"}


func is_peer_evicting(peer_id: int) -> bool:
	return evicting_peers.has(peer_id)


func start_eviction(peer_id: int, owner_uid: String, visitor_uid: String, duration_ms: int = EVICTION_DURATION_MS) -> int:
	var deadline := Time.get_ticks_msec() + maxi(100, duration_ms)
	evicting_peers[peer_id] = {
		"owner_uid": owner_uid,
		"visitor_uid": visitor_uid,
		"deadline_ms": deadline,
	}
	return deadline


func cancel_eviction(peer_id: int) -> void:
	evicting_peers.erase(peer_id)


func poll_expired_evictions(now_ms: int) -> Array[Dictionary]:
	var expired: Array[Dictionary] = []
	for raw_pid in evicting_peers.keys():
		var pid := int(raw_pid)
		var info: Dictionary = evicting_peers[raw_pid]
		if now_ms >= int(info.get("deadline_ms", 0)):
			expired.append({"peer_id": pid, "owner_uid": str(info["owner_uid"]), "visitor_uid": str(info["visitor_uid"])})
	for e in expired:
		evicting_peers.erase(int(e["peer_id"]))
	return expired


func can_perform_action(farm: Dictionary, visitor_uid: String, peer_id: int, perm_key: String, is_friend: bool) -> Dictionary:
	var owner_uid := str(farm.get("owner_uid", ""))
	if visitor_uid == owner_uid:
		return {"ok": true}
	if is_peer_evicting(peer_id):
		return {"ok": false, "message": "你的进门权限已被撤销，无法继续操作"}
	if not is_friend:
		return {"ok": false, "message": "你不是该农场主的好友"}
	var perms := get_friend_perms(farm, visitor_uid)
	if not bool(perms.get(perm_key, false)):
		var cn_map := {
			"can_water": "浇水",
			"can_plant": "种植",
			"can_harvest": "收获",
			"can_decorate": "装修",
		}
		var cn := str(cn_map.get(perm_key, perm_key))
		return {"ok": false, "message": "农场主人未向你开放「%s」权限" % cn}
	return {"ok": true}


# ---------------------------------------------------------------------------
# Exact Remainder Harvest Distribution (Proxy / Split / Shared)
# ---------------------------------------------------------------------------

func settle_friend_harvest(farm: Dictionary, friend_uid: String, produce_item: String, seed_item: String, produce_qty: int, quality_coins: int) -> Dictionary:
	var rule := get_harvest_rule(farm, friend_uid)
	var mode_str := str(rule.get("mode", "proxy"))
	var out := {
		"mode": mode_str,
		"visitor_items": {},
		"visitor_coins": 0,
		"owner_items": {},
		"owner_coins": 0,
		"shared_items": {},
	}
	# Seeds ALWAYS belong 100% to the farm owner!
	if not seed_item.is_empty():
		(out["owner_items"] as Dictionary)[seed_item] = produce_qty

	if mode_str == "proxy":
		(out["owner_items"] as Dictionary)[produce_item] = int((out["owner_items"] as Dictionary).get(produce_item, 0)) + produce_qty
		out["owner_coins"] = quality_coins
		return out

	if mode_str == "shared":
		deposit_shared_harvest(farm, friend_uid, produce_item, produce_qty)
		(out["shared_items"] as Dictionary)[produce_item] = produce_qty
		out["owner_coins"] = quality_coins
		return out

	# mode_str == "split": exact integer remainder accumulation per (friend_uid, item_id) & "__quality_coins"
	var pct := clampi(int(rule.get("visitor_pct", 30)), 0, 100)
	var all_rem: Dictionary = farm["split_remainders"]
	if not all_rem.has(friend_uid) or typeof(all_rem[friend_uid]) != TYPE_DICTIONARY:
		all_rem[friend_uid] = {}
	var rem: Dictionary = all_rem[friend_uid]

	var crop_acc := int(rem.get(produce_item, 0)) + produce_qty * pct
	var v_crop := int(crop_acc / 100)
	rem[produce_item] = crop_acc % 100
	var o_crop := produce_qty - v_crop
	if v_crop > 0:
		(out["visitor_items"] as Dictionary)[produce_item] = v_crop
	if o_crop > 0:
		(out["owner_items"] as Dictionary)[produce_item] = int((out["owner_items"] as Dictionary).get(produce_item, 0)) + o_crop

	if quality_coins > 0:
		var coin_acc := int(rem.get("__quality_coins", 0)) + quality_coins * pct
		var v_coin := int(coin_acc / 100)
		rem["__quality_coins"] = coin_acc % 100
		var o_coin := quality_coins - v_coin
		out["visitor_coins"] = v_coin
		out["owner_coins"] = o_coin

	all_rem[friend_uid] = rem
	return out


# ---------------------------------------------------------------------------
# Isolated Dual Shared Chest (owner_uid <-> friend_uid) & Liquidation
# ---------------------------------------------------------------------------

func _ensure_shared_chest(farm: Dictionary, friend_uid: String) -> Dictionary:
	var chests: Dictionary = farm["shared_chests"]
	if not chests.has(friend_uid) or typeof(chests[friend_uid]) != TYPE_DICTIONARY:
		chests[friend_uid] = {"items": {}}
	var ch: Dictionary = chests[friend_uid]
	if not ch.has("items") or typeof(ch["items"]) != TYPE_DICTIONARY:
		ch["items"] = {}
	return ch


func get_shared_chest_view(farm: Dictionary, actor_uid: String, friend_uid: String) -> Dictionary:
	var owner_uid := str(farm.get("owner_uid", ""))
	if actor_uid != owner_uid and actor_uid != friend_uid:
		return {"ok": false, "message": "无权查看他人的双人共享仓库"}
	var ch := _ensure_shared_chest(farm, friend_uid)
	var items: Dictionary = ch["items"]
	var list: Array[Dictionary] = []
	for raw_k in items.keys():
		var iid := str(raw_k)
		var b: Dictionary = items[raw_k]
		var od := maxi(0, int(b.get("owner_dep", 0)))
		var fd := maxi(0, int(b.get("friend_dep", 0)))
		var sh := maxi(0, int(b.get("shared_harvest", 0)))
		var total := od + fd + sh
		if total <= 0:
			continue
		list.append({
			"item_id": iid,
			"total": total,
			"owner_dep": od,
			"friend_dep": fd,
			"shared_harvest": sh,
		})
	return {"ok": true, "owner_uid": owner_uid, "friend_uid": friend_uid, "items": list}


func deposit_shared_harvest(farm: Dictionary, friend_uid: String, item_id: String, amount: int) -> void:
	if amount <= 0 or item_id.is_empty():
		return
	var ch := _ensure_shared_chest(farm, friend_uid)
	var items: Dictionary = ch["items"]
	var b: Dictionary = items.get(item_id, {"owner_dep": 0, "friend_dep": 0, "shared_harvest": 0})
	b["shared_harvest"] = int(b.get("shared_harvest", 0)) + amount
	items[item_id] = b


func deposit_to_shared_chest(farm: Dictionary, actor_uid: String, friend_uid: String, item_id: String, amount: int) -> Dictionary:
	var owner_uid := str(farm.get("owner_uid", ""))
	if actor_uid != owner_uid and actor_uid != friend_uid:
		return {"ok": false, "message": "你无权存取此双人共享仓库"}
	if amount <= 0 or not GameState.DEFAULT_INVENTORY.has(item_id):
		return {"ok": false, "message": "无效的物品或数量"}
	var ch := _ensure_shared_chest(farm, friend_uid)
	var items: Dictionary = ch["items"]
	var b: Dictionary = items.get(item_id, {"owner_dep": 0, "friend_dep": 0, "shared_harvest": 0})
	if actor_uid == owner_uid:
		b["owner_dep"] = int(b.get("owner_dep", 0)) + amount
	else:
		b["friend_dep"] = int(b.get("friend_dep", 0)) + amount
	items[item_id] = b
	return {"ok": true, "deposited": amount}


func withdraw_from_shared_chest(farm: Dictionary, actor_uid: String, friend_uid: String, item_id: String, amount: int) -> Dictionary:
	var owner_uid := str(farm.get("owner_uid", ""))
	if actor_uid != owner_uid and actor_uid != friend_uid:
		return {"ok": false, "message": "你无权存取此双人共享仓库"}
	if amount <= 0:
		return {"ok": false, "message": "数量无效"}
	var ch := _ensure_shared_chest(farm, friend_uid)
	var items: Dictionary = ch["items"]
	if not items.has(item_id):
		return {"ok": false, "message": "仓库中没有该物品"}
	var b: Dictionary = items[item_id]
	var own_key := "owner_dep" if actor_uid == owner_uid else "friend_dep"
	var sh := maxi(0, int(b.get("shared_harvest", 0)))
	var own_dep := maxi(0, int(b.get(own_key, 0)))
	var available := sh + own_dep
	if available <= 0:
		return {"ok": false, "message": "该格剩余为对方个人存入物品，无法取走"}
	var take := mini(amount, available)
	# Approved withdrawal order: deduct shared_harvest first, then withdrawer's own deposit.
	var from_sh := mini(take, sh)
	var from_own := take - from_sh
	b["shared_harvest"] = sh - from_sh
	b[own_key] = own_dep - from_own
	if int(b.get("owner_dep", 0)) + int(b.get("friend_dep", 0)) + int(b.get("shared_harvest", 0)) <= 0:
		items.erase(item_id)
	else:
		items[item_id] = b
	return {"ok": true, "withdrawn": take}


func preview_chest_liquidation(farm: Dictionary, friend_uid: String) -> Dictionary:
	var owner_items: Dictionary = {}
	var friend_items: Dictionary = {}
	var chests: Dictionary = farm.get("shared_chests", {})
	if not chests.has(friend_uid) or typeof(chests[friend_uid]) != TYPE_DICTIONARY:
		return {"has_items": false, "owner_items": owner_items, "friend_items": friend_items}
	var items: Dictionary = (chests[friend_uid] as Dictionary).get("items", {})
	for raw_k in items.keys():
		var iid := str(raw_k)
		var b: Dictionary = items[raw_k]
		var od := maxi(0, int(b.get("owner_dep", 0)))
		var fd := maxi(0, int(b.get("friend_dep", 0)))
		var sh := maxi(0, int(b.get("shared_harvest", 0)))
		# Personal deposits return 100% to original depositor; shared harvest splits 50/50 (odd +1 to owner).
		var sh_friend := int(sh / 2)
		var sh_owner := sh - sh_friend
		var o_tot := od + sh_owner
		var f_tot := fd + sh_friend
		if o_tot > 0:
			owner_items[iid] = o_tot
		if f_tot > 0:
			friend_items[iid] = f_tot
	return {
		"has_items": (not owner_items.is_empty() or not friend_items.is_empty()),
		"owner_items": owner_items,
		"friend_items": friend_items,
	}


func execute_chest_liquidation(farm: Dictionary, friend_uid: String) -> Dictionary:
	var preview := preview_chest_liquidation(farm, friend_uid)
	var chests: Dictionary = farm.get("shared_chests", {})
	chests.erase(friend_uid)
	return preview
