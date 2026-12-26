class_name TradeMarketService
extends RefCounted

const MAX_STALLS := 8
const MAX_LISTINGS_PER_SELLER := 16
const MAX_UNIT_PRICE := 99999

# listing_id -> {listing_id, seller_uid, seller_name, item_id, qty, unit_price, stall_id, created_unix}
var listings: Dictionary = {}
# stall_id ("stall_0".."stall_7") -> {stall_id, owner_uid, owner_name, title, banner_color}
var stalls: Dictionary = {}
# trade_id -> {id, peer_a, uid_a, peer_b, uid_b, offer_a, offer_b, confirmed_a, confirmed_b, active}
var face_trades: Dictionary = {}

var _listing_seq: int = 0
var _trade_seq: int = 0


func reset() -> void:
	listings.clear()
	stalls.clear()
	face_trades.clear()
	_listing_seq = 0
	_trade_seq = 0
	_init_stalls()


func _init() -> void:
	_init_stalls()


func _init_stalls() -> void:
	for i in range(MAX_STALLS):
		var sid := "stall_%d" % i
		if not stalls.has(sid):
			stalls[sid] = {"stall_id": sid, "owner_uid": "", "owner_name": "", "title": "空置摊位 #%d" % (i + 1)}


func get_reference_price(item_id: String) -> int:
	return int(GameState.ITEM_SELL_PRICES.get(item_id, 0))


func is_tradeable_item(item_id: String) -> bool:
	if item_id.is_empty() or not GameState.DEFAULT_INVENTORY.has(item_id):
		return false
	if item_id in GameState.KEEPSAKE_SHORT_NAMES:
		return false
	return true


func claim_stall(stall_id: String, owner_uid: String, owner_name: String, title: String = "") -> Dictionary:
	if not stalls.has(stall_id):
		return {"ok": false, "message": "无效的摊位编号"}
	var st: Dictionary = stalls[stall_id]
	var cur := str(st.get("owner_uid", ""))
	if not cur.is_empty() and cur != owner_uid:
		return {"ok": false, "message": "该摊位已被 %s 布置使用" % str(st.get("owner_name", "其他玩家"))}
	# Release any previous stall held by this owner (one stall per player)
	for k in stalls.keys():
		if k != stall_id and str((stalls[k] as Dictionary).get("owner_uid", "")) == owner_uid:
			(stalls[k] as Dictionary)["owner_uid"] = ""
			(stalls[k] as Dictionary)["owner_name"] = ""
			(stalls[k] as Dictionary)["title"] = "空置摊位"
	var clean_title := title.strip_edges().left(18)
	if clean_title.is_empty():
		clean_title = "%s的小摊" % owner_name
	st["owner_uid"] = owner_uid
	st["owner_name"] = owner_name
	st["title"] = clean_title
	stalls[stall_id] = st
	# Bind seller's existing listings to this stall automatically (shared inventory!)
	for lid in listings.keys():
		var l: Dictionary = listings[lid]
		if str(l.get("seller_uid", "")) == owner_uid:
			l["stall_id"] = stall_id
	return {"ok": true, "stall": st.duplicate(true)}


func get_player_stall_id(owner_uid: String) -> String:
	for sid in stalls.keys():
		if str((stalls[sid] as Dictionary).get("owner_uid", "")) == owner_uid:
			return str(sid)
	return ""


func create_listing(seller_rec: Dictionary, item_id: String, qty: int, unit_price: int, stall_id: String = "") -> Dictionary:
	var seller_uid := str(seller_rec.get("player_uid", ""))
	var seller_name := str(seller_rec.get("player_name", "旅人"))
	if not is_tradeable_item(item_id):
		return {"ok": false, "message": "该物品不可上架交易"}
	if qty <= 0:
		return {"ok": false, "message": "上架数量必须大于 0"}
	var price := clampi(unit_price, 1, MAX_UNIT_PRICE)
	var seller_count := 0
	for l in listings.values():
		if str((l as Dictionary).get("seller_uid", "")) == seller_uid:
			seller_count += 1
	if seller_count >= MAX_LISTINGS_PER_SELLER:
		return {"ok": false, "message": "最多同时上架 %d 笔商品" % MAX_LISTINGS_PER_SELLER}
	var inv: Dictionary = seller_rec.get("inventory", {})
	var have := int(inv.get(item_id, 0))
	if have < qty:
		return {"ok": false, "message": "背包数量不足"}
	# Escrow items atomically into server listing!
	inv[item_id] = have - qty
	seller_rec["inventory"] = inv
	var bound_stall := stall_id if (not stall_id.is_empty() and str((stalls.get(stall_id, {}) as Dictionary).get("owner_uid", "")) == seller_uid) else get_player_stall_id(seller_uid)
	_listing_seq += 1
	var lid := "lst_%d_%d" % [int(Time.get_unix_time_from_system()), _listing_seq]
	var rec := {
		"listing_id": lid,
		"seller_uid": seller_uid,
		"seller_name": seller_name,
		"item_id": item_id,
		"qty": qty,
		"unit_price": price,
		"ref_price": get_reference_price(item_id),
		"stall_id": bound_stall,
		"created_unix": int(Time.get_unix_time_from_system()),
	}
	listings[lid] = rec
	return {"ok": true, "listing": rec.duplicate(true), "remaining_inv": int(inv[item_id])}


# Atomic purchase: two concurrent buyers racing for the last 1 item -> only 1 succeeds, second pays 0!
func buy_listing(buyer_rec: Dictionary, listing_id: String, buy_qty: int) -> Dictionary:
	var buyer_uid := str(buyer_rec.get("player_uid", ""))
	if not listings.has(listing_id):
		return {"ok": false, "reason": "sold_out", "message": "手慢一步，这件商品已售罄或下架"}
	var l: Dictionary = listings[listing_id]
	var seller_uid := str(l.get("seller_uid", ""))
	if seller_uid == buyer_uid:
		return {"ok": false, "reason": "self_buy", "message": "不能购买自己上架的商品（可选择撤单）"}
	var avail := int(l.get("qty", 0))
	if buy_qty <= 0 or buy_qty > avail:
		return {"ok": false, "reason": "insufficient_stock", "message": "库存不足（仅剩 %d 件），未扣除金币" % avail}
	var unit_price := int(l.get("unit_price", 1))
	var total_cost := unit_price * buy_qty
	var buyer_coins := int(buyer_rec.get("coins", 0))
	if buyer_coins < total_cost:
		return {"ok": false, "reason": "insufficient_coins", "message": "金币不足，需要 %d 金币" % total_cost}
	# Atomic state mutation
	var item_id := str(l.get("item_id", ""))
	buyer_rec["coins"] = buyer_coins - total_cost
	var inv: Dictionary = buyer_rec.get("inventory", {})
	inv[item_id] = int(inv.get(item_id, 0)) + buy_qty
	buyer_rec["inventory"] = inv
	l["qty"] = avail - buy_qty
	var sold_out := int(l["qty"]) <= 0
	if sold_out:
		listings.erase(listing_id)
	return {
		"ok": true,
		"seller_uid": seller_uid,
		"buyer_name": str(buyer_rec.get("player_name", "旅人")),
		"item_id": item_id,
		"qty": buy_qty,
		"unit_price": unit_price,
		"total_cost": total_cost,
		"sold_out": sold_out,
		"buyer_coins": int(buyer_rec["coins"]),
		"buyer_item_count": int(inv[item_id]),
	}


func cancel_listing(seller_uid: String, listing_id: String) -> Dictionary:
	if not listings.has(listing_id):
		return {"ok": false, "message": "挂单不存在或已售罄"}
	var l: Dictionary = listings[listing_id]
	if str(l.get("seller_uid", "")) != seller_uid:
		return {"ok": false, "message": "只能撤销自己的挂单"}
	var item_id := str(l.get("item_id", ""))
	var qty := int(l.get("qty", 0))
	listings.erase(listing_id)
	return {"ok": true, "item_id": item_id, "qty": qty}


func search_listings(query: String = "", stall_filter: String = "", sort_by: String = "price_asc") -> Array[Dictionary]:
	var q := query.strip_edges().to_lower()
	var out: Array[Dictionary] = []
	for raw in listings.values():
		var l: Dictionary = raw
		if int(l.get("qty", 0)) <= 0:
			continue
		if not stall_filter.is_empty() and str(l.get("stall_id", "")) != stall_filter:
			continue
		var iid := str(l.get("item_id", ""))
		var nm := str(GameState.ITEM_NAMES.get(iid, iid)).to_lower()
		if not q.is_empty() and not nm.contains(q) and not iid.to_lower().contains(q):
			continue
		var copy := l.duplicate(true)
		copy["ref_price"] = get_reference_price(iid)
		copy["item_name"] = str(GameState.ITEM_NAMES.get(iid, iid))
		out.append(copy)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if sort_by == "price_desc":
			return int(a["unit_price"]) > int(b["unit_price"])
		if sort_by == "newest":
			return int(a["created_unix"]) > int(b["created_unix"])
		return int(a["unit_price"]) < int(b["unit_price"])
	)
	return out


func get_stalls_snapshot() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in range(MAX_STALLS):
		var sid := "stall_%d" % i
		var st: Dictionary = (stalls.get(sid, {"stall_id": sid, "owner_uid": "", "owner_name": "", "title": "空置摊位"}) as Dictionary).duplicate(true)
		var featured := ""
		var count := 0
		for l in listings.values():
			if str((l as Dictionary).get("stall_id", "")) == sid:
				count += 1
				if featured.is_empty():
					featured = str((l as Dictionary).get("item_id", ""))
		st["listing_count"] = count
		st["featured_item"] = featured
		out.append(st)
	return out


# ---------------------------------------------------------------------------
# Face-to-Face Trade Sessions (Anti-Scam: Any edit resets BOTH confirmations!)
# ---------------------------------------------------------------------------

func open_face_trade(peer_a: int, uid_a: String, name_a: String, peer_b: int, uid_b: String, name_b: String) -> Dictionary:
	if uid_a == uid_b or peer_a == peer_b:
		return {"ok": false, "message": "不能与自己发起面对面交易"}
	for t in face_trades.values():
		var td: Dictionary = t
		if int(td["peer_a"]) in [peer_a, peer_b] or int(td["peer_b"]) in [peer_a, peer_b]:
			return {"ok": false, "message": "有一方正在进行面对面交易中"}
	_trade_seq += 1
	var tid := "tr_%d_%d" % [int(Time.get_unix_time_from_system()), _trade_seq]
	var session := {
		"trade_id": tid,
		"peer_a": peer_a, "uid_a": uid_a, "name_a": name_a,
		"peer_b": peer_b, "uid_b": uid_b, "name_b": name_b,
		"offer_a": {"coins": 0, "items": {}},
		"offer_b": {"coins": 0, "items": {}},
		"confirmed_a": false,
		"confirmed_b": false,
	}
	face_trades[tid] = session
	return {"ok": true, "session": session.duplicate(true)}


func find_trade_for_peer(peer_id: int) -> Dictionary:
	for t in face_trades.values():
		var td: Dictionary = t
		if int(td["peer_a"]) == peer_id or int(td["peer_b"]) == peer_id:
			return td
	return {}


func update_face_offer(trade_id: String, peer_id: int, rec: Dictionary, coins: int, items: Dictionary) -> Dictionary:
	if not face_trades.has(trade_id):
		return {"ok": false, "message": "交易会话已结束"}
	var s: Dictionary = face_trades[trade_id]
	var side := "a" if int(s["peer_a"]) == peer_id else ("b" if int(s["peer_b"]) == peer_id else "")
	if side.is_empty():
		return {"ok": false, "message": "你不在该交易中"}
	var safe_coins := clampi(coins, 0, maxi(0, int(rec.get("coins", 0))))
	var inv: Dictionary = rec.get("inventory", {})
	var safe_items: Dictionary = {}
	for raw_k in items.keys():
		var k := str(raw_k)
		if not is_tradeable_item(k):
			continue
		var want := clampi(int(items[raw_k]), 0, maxi(0, int(inv.get(k, 0))))
		if want > 0:
			safe_items[k] = want
	s["offer_" + side] = {"coins": safe_coins, "items": safe_items}
	# Anti-scam rule: ANY change immediately resets BOTH confirmations!
	s["confirmed_a"] = false
	s["confirmed_b"] = false
	return {"ok": true, "session": s.duplicate(true)}


func confirm_face_trade(trade_id: String, peer_id: int, rec_a: Dictionary, rec_b: Dictionary) -> Dictionary:
	if not face_trades.has(trade_id):
		return {"ok": false, "message": "交易会话已结束"}
	var s: Dictionary = face_trades[trade_id]
	if int(s["peer_a"]) == peer_id:
		s["confirmed_a"] = true
	elif int(s["peer_b"]) == peer_id:
		s["confirmed_b"] = true
	else:
		return {"ok": false, "message": "你不在该交易中"}
	if not (bool(s["confirmed_a"]) and bool(s["confirmed_b"])):
		return {"ok": true, "committed": false, "session": s.duplicate(true)}
	# Both confirmed -> re-verify both inventories & coins atomically before swapping!
	var oa: Dictionary = s["offer_a"]
	var ob: Dictionary = s["offer_b"]
	if not _can_fulfill_offer(rec_a, oa) or not _can_fulfill_offer(rec_b, ob):
		s["confirmed_a"] = false
		s["confirmed_b"] = false
		return {"ok": false, "committed": false, "message": "一方物品或金币余额不足，已取消确认", "session": s.duplicate(true)}
	_execute_swap(rec_a, rec_b, oa, ob)
	face_trades.erase(trade_id)
	return {"ok": true, "committed": true, "session": s.duplicate(true)}


func cancel_face_trade(trade_id: String) -> Dictionary:
	if not face_trades.has(trade_id):
		return {}
	var s: Dictionary = face_trades[trade_id]
	face_trades.erase(trade_id)
	return s


func _can_fulfill_offer(rec: Dictionary, offer: Dictionary) -> bool:
	if int(rec.get("coins", 0)) < int(offer.get("coins", 0)):
		return false
	var inv: Dictionary = rec.get("inventory", {})
	var its: Dictionary = offer.get("items", {})
	for k in its.keys():
		if int(inv.get(str(k), 0)) < int(its[k]):
			return false
	return true


func _execute_swap(rec_a: Dictionary, rec_b: Dictionary, oa: Dictionary, ob: Dictionary) -> void:
	var ca := int(oa.get("coins", 0))
	var cb := int(ob.get("coins", 0))
	rec_a["coins"] = maxi(0, int(rec_a.get("coins", 0)) - ca + cb)
	rec_b["coins"] = maxi(0, int(rec_b.get("coins", 0)) - cb + ca)
	var inv_a: Dictionary = rec_a.get("inventory", {})
	var inv_b: Dictionary = rec_b.get("inventory", {})
	for k in (oa.get("items", {}) as Dictionary).keys():
		var cnt := int((oa["items"] as Dictionary)[k])
		inv_a[k] = maxi(0, int(inv_a.get(k, 0)) - cnt)
		inv_b[k] = int(inv_b.get(k, 0)) + cnt
	for k in (ob.get("items", {}) as Dictionary).keys():
		var cnt := int((ob["items"] as Dictionary)[k])
		inv_b[k] = maxi(0, int(inv_b.get(k, 0)) - cnt)
		inv_a[k] = int(inv_a.get(k, 0)) + cnt
	rec_a["inventory"] = inv_a
	rec_b["inventory"] = inv_b


func serialize() -> Dictionary:
	return {
		"listing_seq": _listing_seq,
		"listings": listings.duplicate(true),
		"stalls": stalls.duplicate(true),
	}


func deserialize(data: Dictionary) -> void:
	reset()
	_listing_seq = maxi(0, int(data.get("listing_seq", 0)))
	var raw_st: Variant = data.get("stalls", {})
	if typeof(raw_st) == TYPE_DICTIONARY:
		for k in (raw_st as Dictionary).keys():
			if stalls.has(str(k)) and typeof((raw_st as Dictionary)[k]) == TYPE_DICTIONARY:
				stalls[str(k)] = ((raw_st as Dictionary)[k] as Dictionary).duplicate(true)
	var raw_l: Variant = data.get("listings", {})
	if typeof(raw_l) == TYPE_DICTIONARY:
		for k in (raw_l as Dictionary).keys():
			if typeof((raw_l as Dictionary)[k]) == TYPE_DICTIONARY:
				var l := ((raw_l as Dictionary)[k] as Dictionary).duplicate(true)
				if int(l.get("qty", 0)) > 0:
					listings[str(k)] = l
