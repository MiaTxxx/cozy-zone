class_name ClaimBoxService
extends RefCounted

const MAX_CLAIM_ENTRIES := 200
var _seq: int = 0


func ensure_claim_box(rec: Dictionary) -> Array:
	if not rec.has("claim_box") or typeof(rec["claim_box"]) != TYPE_ARRAY:
		rec["claim_box"] = []
	return rec["claim_box"] as Array


func make_entry(source: String, title: String, coins: int = 0, items: Dictionary = {}) -> Dictionary:
	_seq += 1
	var clean_items: Dictionary = {}
	for raw_k in items.keys():
		var k := str(raw_k)
		var v := int(items[raw_k])
		if not k.is_empty() and v > 0 and GameState.DEFAULT_INVENTORY.has(k):
			clean_items[k] = v
	return {
		"id": "cb_%d_%d" % [int(Time.get_unix_time_from_system()), _seq],
		"source": source,
		"title": title,
		"created_unix": int(Time.get_unix_time_from_system()),
		"coins": maxi(0, coins),
		"items": clean_items,
	}


func append_to_record(rec: Dictionary, source: String, title: String, coins: int = 0, items: Dictionary = {}) -> Dictionary:
	var entry := make_entry(source, title, coins, items)
	if int(entry["coins"]) <= 0 and (entry["items"] as Dictionary).is_empty():
		return {}
	var box := ensure_claim_box(rec)
	if box.size() >= MAX_CLAIM_ENTRIES:
		# Merge oldest two entries into a single consolidated entry instead of dropping items!
		var oldest: Dictionary = box[0] as Dictionary
		var merged_coins := int(oldest.get("coins", 0)) + int(entry["coins"])
		var merged_items: Dictionary = (oldest.get("items", {}) as Dictionary).duplicate(true)
		for k in (entry["items"] as Dictionary).keys():
			merged_items[k] = int(merged_items.get(k, 0)) + int((entry["items"] as Dictionary)[k])
		oldest["coins"] = merged_coins
		oldest["items"] = merged_items
		oldest["title"] = "待领箱汇总（含多笔收入与退回物品）"
		box[0] = oldest
		return oldest
	box.append(entry)
	return entry


func deposit_for_uid(save_dir: String, target_uid: String, peers_by_id: Dictionary, peer_by_uid: Dictionary, source: String, title: String, coins: int = 0, items: Dictionary = {}) -> Dictionary:
	if target_uid.is_empty():
		return {"ok": false, "online_peer": -1}
	if peer_by_uid.has(target_uid):
		var pid := int(peer_by_uid[target_uid])
		if peers_by_id.has(pid):
			var rec: Dictionary = peers_by_id[pid]
			var entry := append_to_record(rec, source, title, coins, items)
			return {"ok": not entry.is_empty(), "online_peer": pid, "entry": entry}
	# Offline player: atomically load -> append -> save
	var off_rec := SaveManager.load_mp_player(save_dir, target_uid)
	if off_rec.is_empty():
		return {"ok": false, "online_peer": -1}
	var entry := append_to_record(off_rec, source, title, coins, items)
	if not entry.is_empty():
		SaveManager.save_mp_player(save_dir, off_rec)
	return {"ok": not entry.is_empty(), "online_peer": -1, "entry": entry}


func claim_from_record(rec: Dictionary, entry_id: String = "__all__") -> Dictionary:
	var box := ensure_claim_box(rec)
	if box.is_empty():
		return {"ok": false, "coins": 0, "items": {}, "claimed_count": 0}
	var total_coins := 0
	var total_items: Dictionary = {}
	var claimed := 0
	var remaining: Array = []
	for raw in box:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var e := raw as Dictionary
		var eid := str(e.get("id", ""))
		if entry_id == "__all__" or eid == entry_id:
			var c := maxi(0, int(e.get("coins", 0)))
			total_coins += c
			var its: Variant = e.get("items", {})
			if typeof(its) == TYPE_DICTIONARY:
				for raw_k in (its as Dictionary).keys():
					var k := str(raw_k)
					var v := maxi(0, int((its as Dictionary)[raw_k]))
					if v > 0 and GameState.DEFAULT_INVENTORY.has(k):
						total_items[k] = int(total_items.get(k, 0)) + v
			claimed += 1
		else:
			remaining.append(e)
	if claimed <= 0:
		return {"ok": false, "coins": 0, "items": {}, "claimed_count": 0}
	rec["claim_box"] = remaining
	if total_coins > 0:
		rec["coins"] = maxi(0, int(rec.get("coins", 0)) + total_coins)
	var inv: Dictionary = rec.get("inventory", {})
	var inv_delta: Dictionary = {}
	for k in total_items.keys():
		inv[k] = int(inv.get(k, 0)) + int(total_items[k])
		inv_delta[k] = int(inv[k])
	rec["inventory"] = inv
	return {
		"ok": true,
		"coins": total_coins,
		"items": total_items,
		"inv_delta": inv_delta,
		"claimed_count": claimed,
		"remaining": remaining.duplicate(true),
	}
