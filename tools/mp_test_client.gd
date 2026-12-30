extends SceneTree

# Headless multiplayer test client used by tools/verify_multiplayer.gd.
# Connects to a dedicated server, plays one scripted role, and writes a JSON
# report to user://mp_test/<role>.json so the parent process can assert on it.
#
# NOTE: a --script SceneTree does not resolve autoload *identifiers* at compile
# time, so every autoload is fetched as a node instead.

var _role: String = "A"
var _uid: String = ""
var _token: String = ""
var _host: String = "127.0.0.1"
var _port: int = 17777
var _password: String = ""
var _load_world: bool = false
var _display_name: String = ""
var _update_profile: bool = true
var _name_for_new_only: bool = false
var _hair_style: String = "curlyhair"
var _soak_seconds: float = 20.0
# Real scene node ids: the server validates ids against res://resources/valid_nodes.json.
const SOAK_NODE_IDS: Array[String] = [
	"yard_tree_1", "yard_tree_2", "yard_sapling_1", "yard_spruce_1",
	"cottage_yard_oak_1", "cottage_yard_oak_2", "cottage_yard_cherry_1", "cottage_yard_cherry_2",
]
var _spam_hellos: bool = false
# What the server made of the requested display name. Reported verbatim so a
# failed "小明#2" assertion shows whether the server saw a collision or the
# client never asked for the name at all.
var _name_collided: bool = false
var _name_adjusted_from: String = ""
var _report: Dictionary = {}
var _gs: Node = null
var _nm: Node = null
var _finished: bool = false
var _connected: bool = false
var _day_before: int = 0
var _day_received: bool = false
var _peer_left_seen: bool = false
var _peer_rejoin_seen: bool = false
var _remote_count_initial: int = 0
var _remote_count_after_mine: int = -1


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _forged_quests() -> Array:
	var out: Array = []
	for i in range(40):
		out.append({"id": "q%d" % i, "type": "harvest", "goal": 1, "progress": 99, "reward": 99999})
	return out


func _arg(name: String, fallback: String = "") -> String:
	for a in OS.get_cmdline_user_args():
		var s := str(a)
		if s.begins_with("--" + name + "="):
			return s.substr(name.length() + 3)
	return fallback


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _report_path() -> String:
	return "user://mp_test/%s.json" % _role


func _write_report() -> void:
	if _finished:
		return
	_finished = true
	_report["role"] = _role
	_report["uid"] = _uid
	_report["requested_name"] = _display_name
	_report["name_collided"] = _name_collided
	_report["name_adjusted_from"] = _name_adjusted_from
	_report["connected"] = _connected
	# GameState.player_name holds the local creation-screen default until the
	# welcome is applied, so a failed connection must not report "林阳" as if the
	# server had named us that.
	_report["server_name"] = str(_gs.get("player_name")) if _connected and _gs != null else ""
	_report["server_name_known"] = _connected and _gs != null and not str(_gs.get("player_name")).is_empty()
	_report["day_received"] = _day_received
	_report["peer_left_seen"] = _peer_left_seen
	_report["peer_rejoin_seen"] = _peer_rejoin_seen
	_report["remote_count_initial"] = _remote_count_initial
	_report["remote_count_after_mine"] = _remote_count_after_mine
	if _gs != null:
		var inv: Dictionary = _gs.get("inventory")
		_report["coins"] = int(_gs.get("coins"))
		_report["wood"] = int(inv.get("wood", 0))
		_report["carrot"] = int(inv.get("carrot", 0))
		_report["pumpkin"] = int(inv.get("pumpkin", 0))
		_report["day"] = int(_gs.get("current_day"))
		_report["season"] = str(_gs.get("current_season"))
		_report["year"] = int(_gs.get("current_year"))
		_report["scene_id"] = str(_gs.get("current_scene_id"))
		_report["energy"] = float(_gs.get("energy"))
		_report["total_shipped_gold"] = int(_gs.get("total_shipped_gold"))
		# Server-issued daily quests must carry the keys the client settles with.
		var quest_summary: Array = []
		for raw_q in (_gs.get("available_quests") as Array):
			if typeof(raw_q) == TYPE_DICTIONARY:
				var q: Dictionary = raw_q
				quest_summary.append([
					str(q.get("id", "")),
					int(q.get("target", -1)),
					int(q.get("reward_coins", -1)),
					str(q.get("reward_item", "")),
					str(q.get("status", "")),
				])
		_report["available_quest_summary"] = quest_summary
	if _nm != null:
		_report["sleep_ready_count"] = int(_nm.get("sleep_ready_count"))
		_report["total_online"] = int(_nm.get("online_player_count"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://mp_test"))
	# Publish only a complete JSON file to the polling test runner.
	var path := ProjectSettings.globalize_path(_report_path())
	var temp := path + ".tmp"
	var f := FileAccess.open(temp, FileAccess.WRITE)
	if f == null:
		push_error("Cannot write %s (error %d)" % [temp, FileAccess.get_open_error()])
		quit(1)
		return
	var written := f.store_string(JSON.stringify(_report, "\t"))
	f.close()
	if not written or DirAccess.rename_absolute(temp, path) != OK:
		push_error("Cannot publish %s" % path)
		quit(1)
		return
	print("[MPClient:%s] report written -> %s" % [_role, path])
	quit(0)


func _run() -> void:
	_role = _arg("role", "A")
	_uid = _arg("uid", "")
	_token = _arg("token", "")
	_host = _arg("host", "127.0.0.1")
	_port = int(_arg("port", "17777"))
	_password = _arg("password", "")
	_load_world = _arg("load-world", "0") == "1"
	_display_name = _arg("name", "测试%s" % _role)
	_update_profile = _arg("update-profile", "1") == "1"
	_name_for_new_only = _arg("name-for-new-only", "0") == "1"
	_hair_style = _arg("hair", "curlyhair")
	_soak_seconds = float(_arg("soak", "20"))
	_spam_hellos = _arg("spam-hellos", "0") == "1"

	# A report left by an earlier spawn of this role would be read back by
	# _read_report() as if it described this run. Drop it before connecting so
	# the parent can only ever observe the report this process writes.
	var stale := ProjectSettings.globalize_path(_report_path())
	if FileAccess.file_exists(stale):
		DirAccess.remove_absolute(stale)

	_gs = root.get_node("GameState")
	_nm = root.get_node("NetworkManager")
	_nm.connected_to_server_ok.connect(_on_connected)
	_nm.connection_failed.connect(_on_failed)
	_nm.disconnected_from_server.connect(_on_failed)
	_nm.remote_peer_left.connect(_on_peer_left)
	_nm.remote_peer_joined.connect(_on_peer_joined)
	_nm.mp_day_started_synced.connect(_on_day_started)

	var identity := {"player_uid": _uid, "auth_token": _token}
	var profile := {
		"player_name": _display_name,
		"player_name_for_new_only": _name_for_new_only,
		"player_gender": "boy" if _role == "A" else "girl",
		"player_outfit_style": "classic",
		"player_hair_style": _hair_style,
		"update_profile": _update_profile,
	}
	var err: int = _nm.connect_to_server(_host, _port, _password, profile, identity)
	if err != OK:
		_report["connect_error"] = err
		_write_report()
		return

	var waited := 0.0
	while not _connected and not _finished and waited < 10.0:
		await _wait(0.1)
		waited += 0.1
	if not _connected:
		_write_report()
		return

	_day_before = int(_gs.get("current_day"))
	if _role in ["A", "B", "FarmReconnect"]:
		_report["yard_machines"] = _gs.placed_machines.size()
		_report["yard_plots"] = _gs.farm_plots.size()
	if _role == "FarmReconnect":
		var bed: Dictionary = _gs.get_farm_plot("yard_plot_carrot")
		_report["watered"] = bed.get("watered", false)
		_report["stage"] = bed.get("stage", -1)
		_write_report()
		return

	# The two peers spawn in different private yards. Relay probes need a
	# public zone, just like real players meeting outside their farms.
	if _role in ["H20", "H21", "H26", "H27", "H28", "H29"]:
		_nm.notify_zone_entered("whispering_woods", Vector2(240, 190))

	if _spam_hellos:
		# Replay the handshake several times on this one connection: a server
		# must keep exactly one owner per uid and release every abandoned name.
		var consts: Dictionary = _nm.get_script().get_script_constant_map()
		var proto := int(consts.get("PROTOCOL_VERSION", 1))
		for spam_name in ["甲", "乙", "丙", "丁", "戊", "己"]:
			_nm.rpc_id(1, "rpc_hello", proto, _password, _uid, _token, {
				"player_name": spam_name,
				"player_gender": "boy",
				"player_outfit_style": "classic",
				"player_hair_style": "curlyhair",
				"update_profile": true,
			})
			await _wait(0.15)
		await _wait(0.8)
		_report["spam_hellos"] = true

	if _role == "S1":
		# Place a real sprinkler beside the private bed, then wait for settlement.
		change_scene_to_file("res://scenes/world/cottage_yard.tscn")
		await _wait(1.8)
		_report["scene_loaded"] = current_scene != null
		var s1_plot: Dictionary = _gs.get_farm_plot("yard_plot_carrot")
		_report["farm_present"] = not s1_plot.is_empty()
		_report["farm_before"] = bool(s1_plot.get("watered", false))
		var bed := current_scene.get_node("YSortRoot/FarmPlotCarrot") as Node2D
		_nm.send_place_machine("sprinkler", "cottage_yard", bed.position + Vector2.LEFT * 32.0)
		await _wait(0.8)
		_report["machines"] = (_gs.placed_machines as Array).size()
		_nm.request_sleep_ready(true)
		# Scene loading can delay a network frame. Observe the day-start event
		# rather than sampling an arbitrary 3.5-second instant before settlement.
		var settle_wait := 0.0
		while not _day_received and settle_wait < 15.0:
			await _wait(0.1)
			settle_wait += 0.1
		var s1_after: Dictionary = _gs.get_farm_plot("yard_plot_carrot")
		_report["day"] = int(_gs.get("current_day"))
		_report["farm_after"] = bool(s1_after.get("watered", false))
		_report["farm_stage"] = int(s1_after.get("stage", -1))
		_write_report()
		return

	if _role == "GF1":
		# End-to-end gift settlement: the server picks the item from the record,
		# pays the full loved value and marks the day; a second gift is refused.
		var toasts: Array[String] = []
		var on_toast := func(msg: String) -> void: toasts.append(msg)
		_gs.toast_requested.connect(on_toast)
		_report["gift_before_wildflower"] = int((_gs.inventory as Dictionary).get("wildflower", 0))
		_nm.send_player_action("gift", {"npc_id": "florist"})
		await _wait(1.2)
		_gs.toast_requested.disconnect(on_toast)
		_report["gift_applied"] = bool((_gs.npc_gifts_today as Dictionary).get("florist", false))
		_report["gift_friendship"] = int((_gs.npc_friendship as Dictionary).get("florist", 0))
		_report["gift_wildflower"] = int((_gs.inventory as Dictionary).get("wildflower", 0))
		_report["gift_toasts"] = toasts
		_nm.send_player_action("gift", {"npc_id": "florist"})
		await _wait(0.8)
		_report["gift_friendship_after_second"] = int((_gs.npc_friendship as Dictionary).get("florist", 0))
		_write_report()
		return

	if _role == "H1":
		# Regression: a reward delta must not roll client XP back to the server's
		# lagging record, and the strict anti-cheat clip must still pull it down.
		_gs.skills["foraging"] = 100
		var probe_quests: Array[Dictionary] = [{"id": "probe_q", "progress": 3, "goal": 10}]
		_gs.active_quests = probe_quests
		_report["xp_before_gather"] = 100
		_nm.send_gather_complete("yard_tree_1", "tree", "tree_01", "wood", 1, 30.0)
		await _wait(1.2)
		_report["xp_after_gather"] = int(_gs.skills["foraging"])
		_report["quest_progress_after_gather"] = int((_gs.active_quests as Array)[0].get("progress", -1)) if (_gs.active_quests as Array).size() == 1 else -2
		_gs.skills["foraging"] = 999999
		_nm.push_local_personal_snapshot()
		await _wait(1.5)
		_report["xp_after_clip"] = int(_gs.skills["foraging"])
		_write_report()
		return

	if _role == "H2":
		# Server bookkeeping must decode the real kinds: an ore gather books
		# mining XP (not foraging) and pays the mined item.
		_nm.notify_zone_entered("whispering_woods", Vector2(120, 120), -1)
		await _wait(0.6)
		_nm.send_gather_complete("woods_ore_crystal", "ore", "", "crystal_gem", 2, 30.0)
		await _wait(1.0)
		_write_report()
		return

	if _role == "H3":
		# The item must fit the node kind: a gem cannot be harvested from a tree,
		# while the real reward still lands.
		_nm.send_gather_complete("cottage_yard_cherry_1", "tree", "", "crystal_gem", 5, 30.0)
		await _wait(1.0)
		_nm.send_gather_complete("cottage_yard_cherry_2", "tree", "", "wood", 1, 30.0)
		await _wait(1.0)
		_write_report()
		return

	if _role == "H4":
		# A chest id must not be usable through the plain gather path: its loot is
		# settled only by req_chest_open.
		_nm.notify_zone_entered("whispering_woods", Vector2(120, 120), -1)
		await _wait(0.6)
		_nm.send_gather_complete("woods_mine_chest", "chest", "", "crystal_gem", 5, 30.0)
		await _wait(1.0)
		_write_report()
		return

	if _role == "H5":
		# A snapshot must not be able to bloat the record or spam script errors:
		# junk inventory keys, huge "today" maps and wrong-typed numbers.
		var junk_inv := {}
		for i in range(3000):
			junk_inv["junk_%d" % i] = 999
		junk_inv["wood"] = 6
		var junk_gifts := {}
		for i in range(3000):
			junk_gifts["npc_%d" % i] = true
		_nm.send_player_action("sync_personal_snapshot", {
			"inventory": junk_inv,
			"npc_gifts_today": junk_gifts,
			"animals_cared_today": junk_gifts,
			"coins": {"bad": 1},
			"energy": "lol",
			"health": [],
			"affection": {"x": 1},
			"skills": "not-a-dict",
			"active_quests": {"nope": true},
		})
		await _wait(1.2)
		_report["junk_sent"] = true
		_write_report()
		return

	if _role == "H6":
		# Relabelling a node must not change what it drops: a tree id claimed as
		# "ore" still cannot produce a crystal gem, and a real ore id still pays.
		_nm.send_gather_complete("cottage_yard_oak_2", "ore", "", "crystal_gem", 3, 30.0)
		await _wait(0.8)
		_nm.notify_zone_entered("whispering_woods", Vector2(120, 120), -1)
		await _wait(0.4)
		_nm.send_gather_complete("woods_ore_gold", "tree", "", "gold_ore", 2, 30.0)
		await _wait(1.0)
		_write_report()
		return

	if _role == "H7":
		# Farm plot ids are scene content: an invented id must be refused while a
		# real plot still accepts a plant. Evidence is the seed count (exactly one
		# seed may be spent) plus the server-authored toast.
		var toasts: Array[String] = []
		_gs.toast_requested.connect(func(t: String) -> void: toasts.append(t))
		_nm.send_farm_action("bogus_plot_x", "carrot")
		await _wait(0.8)
		_report["toasts_after_bogus"] = toasts.duplicate()
		toasts.clear()
		_nm.send_farm_action("yard_plot_cabbage", "carrot")
		await _wait(1.0)
		_report["toasts_after_real"] = toasts.duplicate()
		_report["carrot_seed"] = int(_gs.get_item_count("carrot_seed"))
		_write_report()
		return

	if _role == "H8":
		# Mine rocks: the id must exist on the sender's floor, the ore must be a
		# real mine ore, and the client's remaining_rocks claim must not force a
		# ladder before four rocks are cleared.
		var ladders: int = 0
		_nm.mine_rock_broken_synced.connect(func(_f: int, _r: String, lp: Vector2) -> void:
			if lp != Vector2.ZERO:
				ladders += 1)
		_nm.notify_zone_entered("mine", Vector2(120, 120), 1)
		await _wait(0.6)
		_nm.send_mine_break_rock(1, "mine_1_rock_999", Vector2(100, 100), "rock", 2, 1)
		await _wait(0.5)
		_nm.send_mine_break_rock(2, "mine_2_rock_0", Vector2(100, 100), "rock", 2, 1)
		await _wait(0.5)
		for i in range(4):
			_nm.send_mine_break_rock(1, "mine_1_rock_%d" % i, Vector2(1e30, 1e30), "carrot", 2, 1)
			await _wait(0.4)
		await _wait(0.6)
		_report["ladders_early"] = ladders
		_report["rock_count"] = int(_gs.get_item_count("rock"))
		_report["carrot_count"] = int(_gs.get_item_count("carrot"))
		_write_report()
		return

	if _role == "H9":
		# Full machine loop over the network: place -> process -> day -> collect.
		var give := {"furnace": 1, "iron_ore": 5, "wood": 1}
		_nm.send_player_action("sync_personal_snapshot", {"inventory": give})
		await _wait(1.0)
		_nm.send_place_machine("furnace", "cottage_yard", Vector2(300, 300))
		await _wait(1.2)
		var uid := ""
		for raw in _gs.placed_machines:
			var m: Dictionary = raw
			if str(m.get("machine_id", "")) == "furnace":
				uid = str(m.get("uid", ""))
		_report["machine_uid"] = uid
		if not uid.is_empty():
			_nm.send_machine_interact(uid)
			await _wait(1.2)
			_report["ore_after_start"] = int(_gs.get_item_count("iron_ore"))
			_report["wood_after_start"] = int(_gs.get_item_count("wood"))
			_nm.request_sleep_ready(true)
			await _wait(4.5)
			_nm.send_machine_interact(uid)
			await _wait(1.2)
			_report["bar_after_collect"] = int(_gs.get_item_count("iron_bar"))
		_write_report()
		return

	if _role == "H10":
		# A client-supplied gather cooldown is relayed to everyone and persisted:
		# 1e9 must be clamped, or one player locks the node for good.
		var seen: Array[float] = []
		_nm.gather_cooldown_synced.connect(func(_id: String, sec: float) -> void:
			seen.append(sec))
		_nm.send_gather_complete("yard_tree_1", "tree", "tree_01", "wood", 1, 1.0e9)
		await _wait(1.2)
		var max_seen := 0.0
		for v in seen:
			max_seen = maxf(max_seen, v)
		_report["max_cooldown_seen"] = max_seen
		_report["local_cooldown"] = float(_gs.get_gather_cooldown("yard_tree_1"))
		_write_report()
		return

	if _role == "H11":
		# The client must tick its own gather cooldowns, or a node stays
		# "harvested" for the whole session (the server would allow it again).
		# The world scene drives that tick, so load it first.
		change_scene_to_file("res://scenes/world/cottage_yard.tscn")
		await _wait(1.5)
		_nm.send_gather_complete("yard_tree_2", "tree", "tree_01", "wood", 1, 45.0)
		await _wait(1.2)
		var cd0: float = float(_gs.get_gather_cooldown("yard_tree_2"))
		var anim0: float = float(current_scene.get("_anim_time")) if current_scene != null else -1.0
		await _wait(3.0)
		var cd1: float = float(_gs.get_gather_cooldown("yard_tree_2"))
		var anim1: float = float(current_scene.get("_anim_time")) if current_scene != null else -1.0
		_report["cd_t0"] = cd0
		_report["cd_t1"] = cd1
		_report["scene_loaded"] = current_scene != null
		_report["anim_delta"] = anim1 - anim0
		_report["is_client"] = bool(_nm.is_client())
		_report["is_mp"] = bool(_nm.is_multiplayer())
		_report["transitioning"] = bool(_gs.get_node("/root/SceneManager").is_transitioning)
		_write_report()
		return

	if _role == "H12":
		# The ski record is shared world state: a client's run must reach the
		# server (it used to live only in the client's memory until a day roll
		# wiped it). The day roll also flushes world.json, so the suite can read it.
		_gs.record_ski_time(12.5)
		_nm.push_local_personal_snapshot()
		await _wait(1.0)
		_report["local_best"] = float(_gs.get("best_ski_time"))
		_nm.request_sleep_ready(true)
		var ski_waited := 0.0
		while not _day_received and ski_waited < 12.0:
			await _wait(0.2)
			ski_waited += 0.2
		_report["day_rolled"] = _day_received
		await _wait(1.5)
		_write_report()
		return

	if _role == "H13":
		# Advance to the spring festival (day 13), then claim twice: the first
		# must pay and the second must be refused by the server.
		var guard := 0
		while int(_gs.get("current_day")) < 13 and guard < 20:
			guard += 1
			_nm.request_sleep_ready(true)
			var w := 0.0
			while w < 4.0:
				await _wait(0.2)
				w += 0.2
				if int(_gs.get("current_day")) >= 13:
					break
		_report["day"] = int(_gs.get("current_day"))
		_report["season"] = str(_gs.get("current_season"))
		_report["festival"] = str(_gs.get_today_festival().get("name", ""))
		var toasts: Array[String] = []
		_gs.toast_requested.connect(func(t: String) -> void: toasts.append(t))
		var gift_before: int = int(_gs.get_item_count("floral_tea"))
		_nm.send_player_action("claim_festival", {})
		await _wait(1.0)
		_report["first_toasts"] = toasts.duplicate()
		toasts.clear()
		_nm.send_player_action("claim_festival", {})
		await _wait(1.0)
		_report["second_toasts"] = toasts.duplicate()
		_report["gift_gained"] = int(_gs.get_item_count("floral_tea")) - gift_before
		_write_report()
		return

	if _role == "H20":
		# Toggle two complete looks at packet rate; the server must not relay all
		# thirty reliable appearance broadcasts to the zone.
		await _wait(0.5)
		for i in range(30):
			if i % 2 == 0:
				_nm.send_appearance_change("girl", "sunnyside", "longhair")
			else:
				_nm.send_appearance_change("boy", "classic", "curlyhair")
			await _wait(0.03)
		await _wait(0.8)
		_report["sent_appearance"] = 30
		_write_report()
		return

	if _role == "H21":
		var appearance_events: Array[int] = [0]
		_nm.remote_peer_appearance_changed.connect(func(_pid: int, _g: String, _o: String, _h: String) -> void:
			appearance_events[0] += 1)
		await _wait(4.0)
		_report["appearance_events"] = appearance_events[0]
		_write_report()
		return

	if _role == "H24":
		var sleep_votes: Array[int] = [0]
		_nm.sleep_votes_changed.connect(func(_ready: int, _total: int) -> void:
			sleep_votes[0] += 1)
		await _wait(4.5)
		_report["sleep_vote_events"] = sleep_votes[0]
		_write_report()
		return

	if _role == "H25":
		await _wait(0.5)
		for i in range(30):
			_nm.request_sleep_ready(i % 2 == 0)
			await _wait(0.03)
		await _wait(0.8)
		_report["sent_sleep_votes"] = 30
		_write_report()
		return

	if _role == "H26":
		var joins: Array[int] = [0]
		_nm.remote_peer_joined.connect(func(_pid: int, _state: Dictionary) -> void:
			joins[0] += 1)
		await _wait(4.0)
		_report["join_events"] = joins[0]
		_write_report()
		return

	if _role == "H27":
		await _wait(0.5)
		var consts: Dictionary = _nm.get_script().get_script_constant_map()
		var proto := int(consts.get("PROTOCOL_VERSION", 1))
		for i in range(30):
			_nm.rpc_id(1, "rpc_hello", proto, _password, _uid, _token, {
				"player_name": "重放%d" % i,
				"player_gender": "girl",
				"player_outfit_style": "classic",
				"player_hair_style": "curlyhair",
				"update_profile": true,
			})
			await _wait(0.03)
		await _wait(0.8)
		_report["sent_hellos"] = 30
		_write_report()
		return

	if _role == "H28":
		var swings: Array[int] = [0]
		_nm.remote_peer_tool_swung.connect(func(_pid: int, _tool: String, _facing: Vector2) -> void:
			swings[0] += 1)
		await _wait(4.0)
		_report["tool_swing_events"] = swings[0]
		_write_report()
		return

	if _role == "H29":
		await _wait(0.5)
		for i in range(200):
			_nm.send_tool_swing("axe", Vector2.RIGHT)
			await _wait(0.01)
		await _wait(0.8)
		_report["sent_tool_swings"] = 200
		_write_report()
		return

	if _role.begins_with("K"):
		# Co-op defeat: the server must settle the 10%% loss on its wallet and
		# echo the revived health, instead of the client deducting locally.
		await _wait(0.5)
		_report["coins_before"] = int(_gs.coins)
		_report["health_before"] = float(_gs.health)
		_nm.send_player_action("player_died", {})
		await _wait(1.0)
		_report["coins_after"] = int(_gs.coins)
		_report["health_after"] = float(_gs.health)
		_write_report()
		return

	if _role == "R1":
		# A pre-seeded active chop quest (reward 80) must be paid by the server
		# when this gather completes it. The client only sends the gather; the
		# reward must arrive in the server's full delta.
		var welcome_wait := 0.0
		while not bool(_nm.get("client_welcome_received")) and welcome_wait < 5.0:
			await _wait(0.1)
			welcome_wait += 0.1
		await _wait(0.2)
		_report["coins_before"] = int(_gs.coins)
		var q_before: Array = _gs.get("active_quests")
		_report["quest_before"] = str((q_before[0] as Dictionary).get("status", "")) if not q_before.is_empty() else ""
		_nm.send_gather_complete("whispering_woods_cherry_1", "tree", "tree_01", "wood", 1, 30.0)
		await _wait(0.6)
		var q_mid: Array = _gs.get("active_quests")
		_report["quest_progress_mid"] = int((q_mid[0] as Dictionary).get("progress", -1)) if not q_mid.is_empty() else -1
		_nm.send_gather_complete("whispering_woods_cherry_2", "tree", "tree_01", "wood", 1, 30.0)
		await _wait(1.4)
		_report["coins_after"] = int(_gs.coins)
		var q_after: Array = _gs.get("active_quests")
		_report["quest_after"] = str((q_after[0] as Dictionary).get("status", "")) if not q_after.is_empty() else ""
		_report["wood_after"] = int((_gs.get("inventory") as Dictionary).get("wood", 0))
		_write_report()
		return

	if _role == "T1":
		# A co-op ski run must upload its coins/best immediately: it used to wait
		# for some later dialogue/quest snapshot, losing both on a disconnect.
		change_scene_to_file("res://scenes/world/tiny_ski.tscn")
		await _wait(1.5)
		var ctrl = current_scene.get_node("YSortRoot/SkiSlalomController")
		var p = current_scene.get_node("YSortRoot/Player")
		ctrl.call("start_race", p)
		await _wait(0.3)
		ctrl.call("finish_race", p)
		await _wait(1.2)
		_report["coins_after"] = int(_gs.coins)
		_report["best_time"] = float(_gs.get("best_ski_time"))
		_write_report()
		return

	if _role == "Q1":
		# Clean window-close path: SceneManager.shutdown_for_quit() must close the
		# peer so the server removes this player immediately instead of waiting
		# for the ENet timeout (a ghost that also blocks the sleep vote).
		await _wait(0.5)
		var sm := root.get_node("SceneManager")
		sm.call("shutdown_for_quit")
		await _wait(1.0)
		_report["clean_quit"] = not bool(_nm.call("is_client"))
		_write_report()
		return

	if _role == "N19":
		# A connected peer may replay hello for its own uid but must not switch
		# to a fresh uid, which would mint another players/<uid>.json per call.
		await _wait(0.3)
		_report["connected_before"] = _connected
		_report["original_name"] = str(_gs.get("player_name"))
		var consts: Dictionary = _nm.get_script().get_script_constant_map()
		var proto := int(consts.get("PROTOCOL_VERSION", 1))
		var alt_uid: String = ("d" if not _uid.begins_with("d") else "e") + _uid.substr(1)
		_report["alt_uid"] = alt_uid
		_nm.rpc_id(1, "rpc_hello", proto, _password, alt_uid, _token, {
			"player_name": "换号",
			"player_gender": "girl",
			"player_outfit_style": "classic",
			"player_hair_style": "curlyhair",
			"update_profile": true,
		})
		await _wait(1.5)
		_report["connected_after"] = _connected
		_report["name_after"] = str(_gs.get("player_name"))
		_write_report()
		return

	if _role == "C" or _role.begins_with("N"):
		# Restart-persistence / duplicate-name probe: just load the record and report.
		await _wait(0.8)
		_write_report()
		return

	if _role.begins_with("P"):
		# Flower-spam probe: freshly invented ids, one RPC each.
		for i in range(1, 101):
			_nm.rpc_id(1, "req_pick_flower", "forged_flower_%d" % i)
			await _wait(0.02)
		await _wait(2.0)
		_report["picked_ids"] = int((_gs.get("picked_flower_ids") as Array).size())
		_report["wildflowers"] = int((_gs.get("inventory") as Dictionary).get("wildflower", 0))
		_write_report()
		return

	if _role.begins_with("F"):
		# Forged-snapshot probe: upload a made-up wallet and bag wholesale.
		_nm.call("send_player_action", "sync_personal_snapshot", {
			"coins": 99999999,
			"inventory": {"crystal_gem": 999},
			"skills": {"farming": 999999, "mining": 999999, "foraging": 999999},
			"owned_tools": ["axe", "pickaxe", "water", "rod", "shovel", "sword", "seed"],
			"active_tool": "artisan_toolset",
			"npc_friendship": {"florist": 99999},
			"personal_story_flags": {"cheat": true},
			"active_quests": _forged_quests(),
		})
		await _wait(1.5)
		_report["forged_coins"] = int(_gs.get("coins"))
		_report["forged_gems"] = int((_gs.get("inventory") as Dictionary).get("crystal_gem", 0))
		_report["skills"] = (_gs.get("skills") as Dictionary).duplicate(true)
		_report["quests"] = (_gs.get("active_quests") as Array).size()
		_write_report()
		return

	if _role.begins_with("G"):
		# Forged-reward probe: claim a high-value gather the server never verified.
		var forged := 0
		for i in range(1, 31):
			_nm.rpc_id(1, "req_gather_complete", "forged_node_%d" % i, "tree", "", "crystal_gem", 20, 5.0)
			await _wait(0.05)
			forged += 1
		await _wait(1.5)
		_report["forged_gathers"] = forged
		_report["inventory_crystal_gem"] = int((_gs.get("inventory") as Dictionary).get("crystal_gem", 0))
		_write_report()
		return

	if _role.begins_with("V"):
		# Move-trust probe: one accepted step, then a candidate jump.
		var jump := _arg("jump", "300,200")
		var parts := jump.split(",")
		var target := Vector2(float(parts[0]), float(parts[1])) if parts.size() == 2 else Vector2(300, 200)
		await _wait(0.3)
		_nm.send_player_state(Vector2(250.0, 190.0), 0, 1, 0)
		await _wait(0.35)
		_nm.send_player_state(target, 0, 1, 0)
		await _wait(0.4)
		_report["sent_target"] = [target.x, target.y]
		_write_report()
		return

	if _role.begins_with("Q"):
		# Mine-floor probe: announce a floor, then report and disconnect.
		await _wait(0.5)
		_nm.notify_zone_entered("mine", Vector2(120.0, 120.0), int(_arg("mine-floor", "3")))
		await _wait(1.5)
		_report["mine_floor_local"] = int(_gs.get("mine_floor"))
		_report["zone"] = str(_nm.get("current_zone_key"))
		_write_report()
		return

	if _role.begins_with("M"):
		# Mine-zone probe: hop to a floor and report who was visible there.
		# Names are accumulated (joined signal + polling) so a peer that leaves
		# while we finish our window does not erase the observation.
		var floor_num := maxi(1, int(_arg("floor", "3")))
		var seen_mine := {}
		var on_mine_peer := func(pid: int, state: Dictionary) -> void:
			seen_mine[int(pid)] = str(state.get("player_name", ""))
		_nm.remote_peer_joined.connect(on_mine_peer)
		await _wait(1.0)
		_nm.notify_zone_entered("mine", Vector2(120.0, 120.0), floor_num)
		var mine_waited := 0.0
		while mine_waited < 12.0:
			var peers_now: Dictionary = _nm.get("remote_peers_in_zone")
			for pid in peers_now.keys():
				seen_mine[int(pid)] = str((peers_now[pid] as Dictionary).get("player_name", ""))
			if peers_now.size() > 0:
				break
			await _wait(0.2)
			mine_waited += 0.2
		await _wait(1.5)
		var mine_names: Array[String] = []
		for k in seen_mine.keys():
			mine_names.append(str(seen_mine[k]))
		mine_names.sort()
		_report["mine_zone"] = str(_nm.get("current_zone_key"))
		_report["mine_peers"] = mine_names
		_write_report()
		return

	if _role.begins_with("Z"):
		# Zone soak: same 15 Hz stream as S, but the client reports a real zone so
		# the server's per-zone fan-out paths (state/swing/cooldown) are exercised.
		_nm.notify_zone_entered("cottage_yard", Vector2(240.0, 190.0), -1)
		await _wait(0.3)
		var z_elapsed := 0.0
		var z_req := 0
		var z_swing := 0
		while z_elapsed < _soak_seconds:
			var tz := z_elapsed
			var pz := Vector2(240.0 + sin(tz * 2.0) * 40.0, 190.0 + cos(tz * 1.7) * 30.0)
			_nm.send_player_state(pz, 0, 1, 0)
			if int(tz * 2.0) != z_req:
				z_req = int(tz * 2.0)
				_nm.send_gather_complete(SOAK_NODE_IDS[z_req % SOAK_NODE_IDS.size()], "tree", "tree_01", "wood", 1, 5.0)
			if int(tz * 4.0) != z_swing:
				z_swing = int(tz * 4.0)
				_nm.send_tool_swing("axe", Vector2.RIGHT)
			await _wait(1.0 / 15.0)
			z_elapsed += 1.0 / 15.0
		_report["soak_seconds"] = z_elapsed
		_report["zone"] = str(_nm.current_zone_key)
		_write_report()
		return

	if _role == "S5":
		# Hold one connection with a known unsaved change, so a same-uid login
		# can prove it took over the live record rather than a stale disk copy.
		_nm.notify_zone_entered("whispering_woods", Vector2(120, 120), -1)
		await _wait(0.6)
		_nm.send_gather_complete("whispering_woods_cherry_1", "tree", "tree_01", "wood", 1, 30.0)
		await _wait(1.0)
		_report["wood_before_kick"] = int((_gs.get("inventory") as Dictionary).get("wood", 0))
		await _wait(10.0)
		_write_report()
		return

	if _role.begins_with("S"):
		# Soak role: keep streaming 15 Hz movement + periodic shared-state requests
		# so the parent can sample the dedicated server's RSS/CPU under load.
		var soak_elapsed := 0.0
		var soak_req := 0
		while soak_elapsed < _soak_seconds:
			var t := soak_elapsed
			var pos := Vector2(240.0 + sin(t * 2.0) * 40.0, 190.0 + cos(t * 1.7) * 30.0)
			_nm.send_player_state(pos, 0, 1, 0)
			if int(t * 2.0) != soak_req:
				soak_req = int(t * 2.0)
				_nm.send_gather_complete(SOAK_NODE_IDS[soak_req % SOAK_NODE_IDS.size()], "tree", "tree_01", "wood", 1, 5.0)
			await _wait(1.0 / 15.0)
			soak_elapsed += 1.0 / 15.0
		_report["soak_seconds"] = soak_elapsed
		_write_report()
		return

	if _load_world:
		change_scene_to_file("res://scenes/world/whispering_woods.tscn")
		await _wait(1.2)
		var ysort := current_scene.get_node_or_null("YSortRoot") if current_scene != null else null
		var rp_root := ysort.get_node_or_null("RemotePlayers") if ysort != null else null
		# Wait for the other client to appear on this map (same-zone visibility).
		var join_poll := 0.0
		while rp_root != null and rp_root.get_child_count() < 1 and join_poll < 10.0:
			await _wait(0.15)
			join_poll += 0.15
		_report["scene_loaded"] = current_scene != null
		_report["zone_peers_seen"] = (_nm.get("remote_peers_in_zone") as Dictionary).size()
		_report["current_zone_key"] = str(_nm.get("current_zone_key"))
		_report["ysort_found"] = ysort != null
		_report["rp_root_found"] = rp_root != null
		_remote_count_initial = rp_root.get_child_count() if rp_root != null else 0

	if _role == "B":
		# Cross-zone isolation: B dives into the mine, then comes back.
		_nm.notify_zone_entered("whispering_woods", Vector2(240, 190))
		var wait_for_a := 0.0
		while _nm.remote_peers_in_zone.is_empty() and wait_for_a < 10.0:
			await _wait(0.1)
			wait_for_a += 0.1
		await _wait(2.0)
		_nm.notify_zone_entered("mine", Vector2(120, 120), 1)
		await _wait(1.5)
		_nm.notify_zone_entered("whispering_woods", Vector2(240, 190))
		await _wait(0.8)
	else:
		# Sample the remote-player count right after B leaves the zone.
		var polled := 0.0
		while not _peer_left_seen and polled < 8.0:
			await _wait(0.1)
			polled += 0.1
		await _wait(0.35)
		if _load_world and current_scene != null:
			var ysort_a := current_scene.get_node_or_null("YSortRoot")
			var rp_root_a := ysort_a.get_node_or_null("RemotePlayers") if ysort_a != null else null
			_remote_count_after_mine = rp_root_a.get_child_count() if rp_root_a != null else 0
		await _wait(1.2)

	# Personal trees grant once per player, while a shared ore node settles once.
	for i in 2:
		_nm.send_gather_complete("whispering_woods_cherry_1", "tree", "", "wood", 5, 30.0)
	var gems_before := int(_gs.get_item_count("crystal_gem"))
	_nm.send_gather_complete("woods_ore_crystal", "ore", "", "crystal_gem", 2, 30.0)

	# Independent wallets: A ships carrots, B ships pumpkins.
	await _wait(1.2)
	_report["ore_gain"] = int(_gs.get_item_count("crystal_gem")) - gems_before
	var inv: Dictionary = _gs.get("inventory")
	if _role == "A":
		inv["carrot"] = 5
	else:
		inv["pumpkin"] = 3
	_nm.push_local_personal_snapshot()
	await _wait(0.6)
	if _role == "A":
		_nm.send_ship_item("carrot", 0)
	else:
		_nm.send_ship_item("pumpkin", 0)

	# Sleep vote barrier: A goes to bed first and must not advance the day alone.
	if _role == "A":
		await _wait(1.0)
		_nm.request_sleep_ready(true)
		await _wait(1.6)
		_report["solo_sleep_did_not_settle"] = (not _day_received and int(_gs.get("current_day")) == _day_before)
	else:
		await _wait(5.0)
		_nm.request_sleep_ready(true)

	var waited_day := 0.0
	while not _day_received and waited_day < 12.0:
		await _wait(0.1)
		waited_day += 0.1

	await _wait(0.4)
	_write_report()


func _on_connected(welcome: Dictionary) -> void:
	_connected = true
	_name_collided = bool(welcome.get("name_collided", false))
	_name_adjusted_from = str(welcome.get("name_adjusted_from", ""))


func _on_failed(reason: String) -> void:
	_report["fail_reason"] = reason
	_connected = false
	# The reject path quits before a role coroutine can append its post-attack
	# fields, so the uid-switch probe records them here.
	if _role == "N19":
		_report["connected_after"] = false
		_report["name_after"] = str(_gs.get("player_name")) if _gs != null else ""
	_write_report()


func _on_peer_left(_peer_id: int) -> void:
	_peer_left_seen = true


func _on_peer_joined(_peer_id: int, _state: Dictionary) -> void:
	if _peer_left_seen:
		_peer_rejoin_seen = true


func _on_day_started(_report: Dictionary) -> void:
	_day_received = true
