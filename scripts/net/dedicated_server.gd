extends Node

# SIGTERM is not delivered as a close request in a headless build (verified: a
# `systemctl restart` leaves world.json untouched), so the timed flush is the only
# safety net. Keep it short so a restart/deploy can never lose minutes of progress.
const AUTO_SAVE_INTERVAL := 30.0

# Fields the day settle type-casts on the authoritative record. load_mp_player()
# only validates player_uid/auth_token, so a hand-edited players/<uid>.json can
# still carry a wrong-typed value here. A GDScript runtime error aborts the whole
# settle/save loop, which would silently swallow the day boundary for every peer
# that sorts after the bad record while nothing is written to disk.
const SETTLE_INT_FIELDS := ["coins", "times_passed_out", "total_shipped_gold"]
const SETTLE_FLOAT_FIELDS := ["max_energy", "max_health"]

var _auto_save_accum: float = 0.0
var _last_broadcast_clock: int = -1
var _clock_accum: float = 0.0
var _shutdown_flushed: bool = false
var _last_settled_day: int = -1
var _was_online: bool = false
var _last_peer_count: int = -1
var _offline_check_accum: float = 0.0


func _ready() -> void:
	set_process(true)
	_last_broadcast_clock = GameState.clock_minutes
	_last_settled_day = GameState.current_day
	print("[DedicatedServer] Pure state-authoritative scene ready (no world TileMaps loaded).")


func _process(delta: float) -> void:
	if not NetworkManager.is_dedicated_server():
		# A stopped server must not carry an "online" flag or a partial tick into
		# the next start_dedicated_server() session.
		_was_online = false
		_auto_save_accum = 0.0
		_clock_accum = 0.0
		_last_peer_count = -1
		return

	# A player file is read once at handshake. Repair the records as soon as the
	# peer set changes: a sleep-vote settle runs from an RPC, outside this loop,
	# and would otherwise hit a malformed record before the next save does.
	var peer_count := NetworkManager.peers_by_id.size()
	if peer_count != _last_peer_count:
		_sanitize_peer_records()
		_last_peer_count = NetworkManager.peers_by_id.size()

	# Auto-pause clock when nobody is online, and advance slow offline time
	# (1 real hour = 1 game day, max 3 days continuous empty, pausing public
	# calendar on festivals while continuing private-farm checks up to 3 days).
	var online := NetworkManager.get_online_player_count()
	if online > 0:
		if GameState.server_empty_since_unix > 0:
			NetworkManager.server_catchup_empty_offline_time(int(Time.get_unix_time_from_system()), true)
		_tick_server_clock(delta)
		GameState.tick_gatherables(delta)
		NetworkManager.server_tick_hybrid_services(delta)

	# server_trigger_new_day() (2 AM timeout or a sleep vote) already wrote the
	# world and every record, so flushing again a moment later would write the
	# exact same bytes twice per day boundary. Reset both accumulators instead.
	var just_settled := false
	if GameState.current_day != _last_settled_day:
		_last_settled_day = GameState.current_day
		_auto_save_accum = 0.0
		_clock_accum = 0.0
		just_settled = true

	if online <= 0:
		if _was_online:
			_was_online = false
			_auto_save_accum = 0.0
			_offline_check_accum = 0.0
			NetworkManager.server_mark_empty_now(int(Time.get_unix_time_from_system()))
			if not just_settled:
				_save_all()
				print("[DedicatedServer] Server empty, flushed final world state.")
		else:
			_offline_check_accum += delta
			if _offline_check_accum >= 60.0:
				_offline_check_accum = 0.0
				NetworkManager.server_catchup_empty_offline_time(int(Time.get_unix_time_from_system()), false)
		return
	_was_online = true

	_auto_save_accum += delta
	if _auto_save_accum >= AUTO_SAVE_INTERVAL:
		_auto_save_accum -= AUTO_SAVE_INTERVAL
		_save_all()
		# Read the count after the save: sanitizing can drop an unusable record,
		# and the log must not claim a player file that was never written.
		print("[DedicatedServer] Auto-saved world & %d online player(s)." % NetworkManager.get_online_player_count())


func _tick_server_clock(delta: float) -> void:
	if not GameState.auto_day_cycle or delta <= 0.0:
		return
	_clock_accum += delta
	while _clock_accum >= GameState.REAL_SECONDS_PER_CLOCK_TICK:
		_clock_accum -= GameState.REAL_SECONDS_PER_CLOCK_TICK
		GameState.clock_minutes += GameState.CLOCK_TICK_MINUTES
		NetworkManager.tick_online_fullness()
		if GameState.clock_minutes >= GameState.CLOCK_END_MINUTES:
			GameState.clock_minutes = GameState.CLOCK_END_MINUTES
			_last_broadcast_clock = GameState.clock_minutes
			NetworkManager.broadcast_server_clock(GameState.clock_minutes)
			# Repair before settling: the date advances and the clock resets before
			# the per-player loop, so an abort there would consume a day without
			# saving it or telling any client.
			_sanitize_peer_records()
			NetworkManager.server_trigger_new_day(true)
			return
		if GameState.clock_minutes != _last_broadcast_clock:
			_last_broadcast_clock = GameState.clock_minutes
			NetworkManager.broadcast_server_clock(GameState.clock_minutes)


func _save_all() -> void:
	_sanitize_peer_records()
	NetworkManager.save_all_server_state()


func _flush_shutdown_state() -> void:
	# A windowed close request saves once and then quits; EXIT_TREE fires right
	# after during teardown, so without this guard the same world.json and every
	# player file were written twice on every graceful shutdown.
	if _shutdown_flushed:
		return
	_shutdown_flushed = true
	_save_all()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		print("[DedicatedServer] Shutdown signal received, flushing saves...")
		_flush_shutdown_state()
		get_tree().quit(0)
	elif what == NOTIFICATION_EXIT_TREE:
		if NetworkManager.is_dedicated_server():
			_flush_shutdown_state()


# Makes every record safe for NetworkManager.server_trigger_new_day() and
# save_all_server_state(): those type-cast fields on the record and a single
# mismatch raises a runtime error that aborts the rest of the peer loop.
func _sanitize_peer_records() -> int:
	var repaired := 0
	for raw_id in NetworkManager.peers_by_id.keys():
		var peer_id := int(raw_id)
		var raw: Variant = NetworkManager.peers_by_id[raw_id]
		if typeof(raw) != TYPE_DICTIONARY:
			_drop_peer_record(peer_id)
			repaired += 1
			continue
		var rec: Dictionary = raw

		for key in SETTLE_INT_FIELDS:
			if not _is_numeric(rec.get(key, 0)):
				rec[key] = 0
				repaired += 1
		for key in SETTLE_FLOAT_FIELDS:
			if not _is_numeric(rec.get(key, 0.0)):
				rec[key] = GameState.MAX_ENERGY if key == "max_energy" else GameState.MAX_HEALTH
				repaired += 1
		if rec.has("shipping_bin"):
			if typeof(rec["shipping_bin"]) != TYPE_DICTIONARY:
				rec["shipping_bin"] = {}
				repaired += 1
			else:
				# int() on a nested Array/Dictionary value raises inside the settle.
				var sbin: Dictionary = rec["shipping_bin"]
				for item_id in sbin.keys():
					if not _is_numeric(sbin[item_id]):
						sbin.erase(item_id)
						repaired += 1
		if rec.has("active_quests") and typeof(rec["active_quests"]) != TYPE_ARRAY:
			rec["active_quests"] = []
			repaired += 1

		# _sync_live_pos_into_record() type-casts this entry and its "pos".
		var live_raw: Variant = NetworkManager.peer_live_state.get(peer_id, null)
		if live_raw != null:
			var live_pos: Variant = null
			if typeof(live_raw) == TYPE_DICTIONARY:
				live_pos = (live_raw as Dictionary).get("pos", Vector2.ZERO)
			if typeof(live_pos) != TYPE_VECTOR2:
				# Keep the record's own saved position rather than writing (0, 0).
				NetworkManager.peer_live_state.erase(peer_id)
				repaired += 1
	if repaired > 0:
		push_warning("[DedicatedServer] Repaired %d malformed player field(s)." % repaired)
	return repaired


func _drop_peer_record(peer_id: int) -> void:
	push_warning("[DedicatedServer] Dropping peer %d: player record is not a Dictionary." % peer_id)
	NetworkManager.peers_by_id.erase(peer_id)
	NetworkManager.peer_zones.erase(peer_id)
	NetworkManager.peer_live_state.erase(peer_id)
	NetworkManager.sleep_ready_peers.erase(peer_id)
	for uid in NetworkManager.peer_by_uid.keys():
		if int(NetworkManager.peer_by_uid[uid]) == peer_id:
			NetworkManager.peer_by_uid.erase(uid)


# int()/float() accept these types without raising; String.to_float() returns 0
# for garbage and +inf for "1e400", which int() refuses, so non-finite is unsafe.
func _is_numeric(value: Variant) -> bool:
	match typeof(value):
		TYPE_INT, TYPE_BOOL:
			return true
		TYPE_FLOAT:
			return is_finite(float(value))
		TYPE_STRING:
			return is_finite(str(value).strip_edges().to_float())
		_:
			return false
