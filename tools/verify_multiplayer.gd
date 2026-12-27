extends SceneTree

# Multi-process multiplayer integration test:
#   1 dedicated server + 2 headless clients, plus a restart-persistence pass.
# Ground truth is the server's split save files (world.json + players/<uid>.json).

const SAVE_DIR := "user://mp_test_world"
const REPORT_DIR := "user://mp_test"
const SERVER_PORT := 17777
const SERVER_PASSWORD := "testpass"

var _failures: Array[String] = []
var _server_pid: int = -1
var _exe: String = ""
var _project_dir: String = ""


func _assert_true(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("ASSERT FAILED: " + msg)


func _assert_eq(actual: Variant, expected: Variant, msg: String) -> void:
	if actual != expected:
		var detail := "%s (expected=%s, actual=%s)" % [msg, str(expected), str(actual)]
		_failures.append(detail)
		push_error("ASSERT FAILED: " + detail)


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _abs_user(path: String) -> String:
	return ProjectSettings.globalize_path(path)


func _reset_dirs() -> void:
	for dir in [SAVE_DIR, REPORT_DIR]:
		var abs_dir := _abs_user(dir)
		if DirAccess.dir_exists_absolute(abs_dir):
			_remove_tree(abs_dir)
		DirAccess.make_dir_recursive_absolute(abs_dir)


func _remove_tree(abs_dir: String) -> void:
	var d := DirAccess.open(abs_dir)
	if d == null:
		return
	d.list_dir_begin()
	var entry := d.get_next()
	while not entry.is_empty():
		var full := abs_dir.path_join(entry)
		if d.current_is_dir():
			_remove_tree(full)
		else:
			DirAccess.remove_absolute(full)
		entry = d.get_next()
	d.list_dir_end()
	DirAccess.remove_absolute(abs_dir)


func _spawn_server(max_players: int = 16) -> void:
	var args := PackedStringArray([
		"--headless", "--rendering-driver", "dummy",
		"--log-file", _abs_user(REPORT_DIR + "/server.log"),
		"--path", _project_dir,
		"--", "--dedicated-server",
		"--port=%d" % SERVER_PORT,
		"--max-players=%d" % max_players,
		"--password=%s" % SERVER_PASSWORD,
		"--save-dir=%s" % _abs_user(SAVE_DIR),
	])
	_server_pid = OS.create_process(_exe, args)


func _stop_and_check_server() -> void:
	OS.kill(_server_pid)
	await _wait_pid_gone(_server_pid)
	var log_path := REPORT_DIR + "/server.log"
	var log_text := FileAccess.get_file_as_string(log_path)
	_assert_true(not log_text.is_empty(), "dedicated server wrote its log")
	_assert_true(not log_text.contains("Unable to send packet on channel"), "disconnect broadcasts skip closed ENet channels")
	_assert_true(not log_text.contains("SCRIPT ERROR:"), "server completed without script errors")


func _spawn_client(role: String, uid: String, token: String, password: String, load_world: bool = false, display_name: String = "", update_profile: bool = true, hair: String = "", spam_hellos: bool = false, soak: int = 0, name_for_new_only: bool = false) -> int:
	var args := PackedStringArray([
		"--headless", "--rendering-driver", "dummy",
		"--path", _project_dir,
		"--script", "res://tools/mp_test_client.gd",
		"--", "--role=%s" % role,
		"--uid=%s" % uid,
		"--token=%s" % token,
		"--host=127.0.0.1",
		"--port=%d" % SERVER_PORT,
		"--password=%s" % password,
		"--load-world=%d" % (1 if load_world else 0),
		"--update-profile=%d" % (1 if update_profile else 0),
	])
	if not display_name.is_empty():
		args.append("--name=%s" % display_name)
	if not hair.is_empty():
		args.append("--hair=%s" % hair)
	if spam_hellos:
		args.append("--spam-hellos=1")
	if soak > 0:
		args.append("--soak=%d" % soak)
	if name_for_new_only:
		args.append("--name-for-new-only=1")
	return OS.create_process(_exe, args)


func _wait_pid_gone(pid: int, limit: float = 12.0) -> void:
	var waited := 0.0
	while pid > 0 and OS.is_process_running(pid) and waited < limit:
		await _wait(0.2)
		waited += 0.2


func _read_report(role: String) -> Dictionary:
	var path := _abs_user(REPORT_DIR.path_join("%s.json" % role))
	var waited := 0.0
	# A client may be mid-write, so keep polling until the payload parses.
	while waited < 60.0:
		if FileAccess.file_exists(path):
			var f := FileAccess.open(path, FileAccess.READ)
			if f != null:
				var parsed: Variant = JSON.parse_string(f.get_as_text())
				f.close()
				if typeof(parsed) == TYPE_DICTIONARY:
					var d := parsed as Dictionary
					if d.has("role"):
						return d
		await _wait(0.25)
		waited += 0.25
	return {}


func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	return parsed as Dictionary if typeof(parsed) == TYPE_DICTIONARY else {}


func _run() -> void:
	_exe = OS.get_executable_path()
	_project_dir = ProjectSettings.globalize_path("res://")
	_reset_dirs()

	# Keep the shared world empty: the yard belongs to this player only.
	var gs_mp := root.get_node("GameState")
	var sm_mp := root.get_node("SaveManager")
	gs_mp.call("reset_new_game", "洒水验收", "girl", "spring", "sunny")
	(gs_mp.farm_plots as Dictionary).clear()
	gs_mp.auto_weather_cycle = false
	(gs_mp.placed_machines as Array).clear()
	gs_mp.machine_counter = 0
	sm_mp.call("save_mp_world", _abs_user(SAVE_DIR))
	var uid_s1 := "bee33333000000000000000000000003"
	var tok_s1 := "b".repeat(64)
	var rec_s1: Dictionary = sm_mp.call("create_default_player_record", uid_s1, tok_s1, {"player_name": "洒水验收", "player_gender": "girl"})
	rec_s1["inventory"]["sprinkler"] = 1
	var farm: Dictionary = root.get_node("NetworkManager").farm_service.default_farm(uid_s1)
	farm["farm_plots"]["yard_plot_carrot"] = {"crop": "carrot", "stage": 0, "watered": false}
	farm["farm_plots"]["yard_plot_cabbage"] = {"crop": "cabbage", "stage": 0, "watered": false}
	sm_mp.save_mp_farm(_abs_user(SAVE_DIR), uid_s1, farm)
	sm_mp.call("save_mp_player", _abs_user(SAVE_DIR), rec_s1)

	# A leftover server from an interrupted run would silently answer the
	# clients below while writing to another save dir, which looks like missing
	# player records rather than a port clash.
	var probe := PacketPeerUDP.new()
	var bind_err := probe.bind(SERVER_PORT, "127.0.0.1")
	probe.close()
	if bind_err != OK:
		push_error("port %d is already in use; stop the other server before running this suite" % SERVER_PORT)
		quit(1)
		return

	# A parse error in the test client would otherwise show up as 20+ "client did
	# not connect" failures after minutes of 60 s waits.
	var client_script: Variant = load("res://tools/mp_test_client.gd")
	_assert_true(client_script != null, "tools/mp_test_client.gd compiles")
	if client_script == null:
		push_error("mp_test_client.gd failed to compile; fix it before running this suite")
		quit(1)
		return

	print("[VerifyMP] starting dedicated server on udp/%d" % SERVER_PORT)
	_spawn_server()
	await _wait(5.0)

	# Every client below connects with an explicit identity override; none of
	# them may touch the real player's cached identity file.
	var ident_path := ProjectSettings.globalize_path("user://player_identity.json")
	var ident_had_before := FileAccess.file_exists(ident_path)
	var ident_before := FileAccess.get_file_as_string(ident_path) if ident_had_before else ""

	# --- co-op sprinkler: client sees the bed, server waters it --------------
	print("[VerifyMP] testing the co-op sprinkler")
	_spawn_client("S1", uid_s1, tok_s1, SERVER_PASSWORD, true, "洒水验收", false)
	var s1_spr := await _read_report("S1")
	_assert_true(bool(s1_spr.get("connected", false)), "sprinkler client connected")
	_assert_true(bool(s1_spr.get("scene_loaded", false)), "sprinkler client loaded the world")
	_assert_true(bool(s1_spr.get("farm_present", false)), "the owner sees the private bed")
	_assert_eq(int(s1_spr.get("machines", 0)), 1, "the sprinkler was placed")
	_assert_eq(bool(s1_spr.get("farm_before", true)), false, "the seeded bed starts dry")
	_assert_true(bool(s1_spr.get("farm_after", false)), "the sprinkler waters the bed after the day roll")
	_assert_true(int(s1_spr.get("day", 0)) >= 2, "the sleep vote rolled the day")
	await _wait(1.0)
	var world_s1 := _read_json(_abs_user(SAVE_DIR).path_join("world.json"))
	var farm_s1: Dictionary = sm_mp.load_mp_farm(_abs_user(SAVE_DIR), uid_s1)
	var plot_s1: Dictionary = farm_s1.get("farm_plots", {}).get("yard_plot_carrot", {})
	_assert_true(not world_s1.get("farm_plots", {}).has("yard_plot_carrot"), "private plots stay out of world.json")
	_assert_eq(farm_s1.get("farm_plots", {}).get("yard_plot_cabbage", {}).get("watered"), false, "out-of-range bed stays dry")
	_assert_true(bool(plot_s1.get("watered", false)), "the server records the sprinkler watering")
	var shared_day_after_ab := int(s1_spr.get("day", 1)) + 1

	var uid_a := "aaaa1111bbbb2222cccc3333dddd4444"
	var uid_b := "bbbb1111cccc2222dddd3333eeee4444"
	var token_a := "1111111111111111111111111111111111111111111111111111111111111111"
	var token_b := "2222222222222222222222222222222222222222222222222222222222222222"

	# --- wrong password must be rejected -------------------------------------
	print("[VerifyMP] testing wrong password rejection")
	_spawn_client("W", "cccc1111dddd2222eeee3333ffff4444", token_b, "wrongpass", false)
	var w := await _read_report("W")
	_assert_true(not bool(w.get("connected", false)), "Wrong password client must not connect")
	_assert_true(not str(w.get("fail_reason", "")).is_empty(), "Wrong password reports a rejection reason")

	# --- two clients join, same map + cross-map isolation --------------------
	print("[VerifyMP] spawning clients A and B")
	_spawn_client("A", uid_a, token_a, SERVER_PASSWORD, true)
	await _wait(0.6)
	_spawn_client("B", uid_b, token_b, SERVER_PASSWORD, false)

	var a := await _read_report("A")
	var b := await _read_report("B")
	_assert_true(bool(a.get("connected", false)), "Client A connected")
	_assert_true(bool(b.get("connected", false)), "Client B connected")
	for visitor in [a, b]:
		_assert_eq(visitor.get("yard_machines"), 0, "The owner's sprinkler stays out of other yards")
		_assert_eq(visitor.get("yard_plots"), 0, "The owner's beds stay out of other yards")
	_assert_true(int(a.get("remote_count_initial", 0)) >= 1, "A spawned a RemotePlayer for B on the same map")
	_assert_eq(int(a.get("remote_count_after_mine", -1)), 0, "B leaving to the mine removes its RemotePlayer from A")
	_assert_true(bool(a.get("peer_left_seen", false)), "A received peer-left when B changed zone")
	_assert_true(bool(a.get("peer_rejoin_seen", false)), "A received peer-joined when B came back")

	# Personal trees have independent cooldowns. A shared vein has one winner.
	_assert_eq(a.get("wood"), 10, "A collected the tree exactly once")
	_assert_eq(b.get("wood"), 10, "B collected the same tree exactly once")
	var ore_gains := [int(a.get("ore_gain", -1)), int(b.get("ore_gain", -1))]
	ore_gains.sort()
	_assert_eq(ore_gains, [0, 2], "Only one concurrent completion collected the shared ore")

	# --- independent wallets + sleep vote -----------------------------------
	_assert_true(bool(a.get("solo_sleep_did_not_settle", false)), "One sleeper alone must not advance the day")
	_assert_true(bool(a.get("day_received", false)), "A received day-started after all players slept")
	_assert_true(bool(b.get("day_received", false)), "B received day-started after all players slept")
	var carrot_sale := 5 * int(gs_mp.ITEM_SELL_PRICES["carrot"])
	var pumpkin_sale := 3 * int(gs_mp.ITEM_SELL_PRICES["pumpkin"])
	_assert_eq(int(a.get("coins", 0)), 50 + carrot_sale, "A wallet got only its own carrot shipment")
	_assert_eq(int(b.get("coins", 0)), 50 + pumpkin_sale, "B wallet got only its own pumpkin shipment")
	_assert_eq(int(a.get("day", 0)), shared_day_after_ab, "Shared day advanced by the sleep vote")
	_assert_eq(int(b.get("day", 0)), shared_day_after_ab, "Both clients share the same day")

	# --- server split save files -------------------------------------------
	var world := _read_json(_abs_user(SAVE_DIR).path_join("world.json"))
	var rec_a := _read_json(_abs_user(SAVE_DIR).path_join("players").path_join("%s.json" % uid_a))
	var rec_b := _read_json(_abs_user(SAVE_DIR).path_join("players").path_join("%s.json" % uid_b))
	_assert_true(not world.is_empty(), "world.json exists on the server")
	_assert_true(not rec_a.is_empty(), "players/<A>.json exists on the server")
	_assert_true(not rec_b.is_empty(), "players/<B>.json exists on the server")
	_assert_eq(int(world.get("current_day", 0)), shared_day_after_ab, "world.json persisted the advanced day")
	_assert_true(typeof(world.get("gather_cooldowns", null)) == TYPE_DICTIONARY, "world.json persists gather_cooldowns")
	_assert_eq(int(rec_a.get("coins", 0)), 50 + carrot_sale, "A record persisted its own coins")
	_assert_eq(int(rec_b.get("coins", 0)), 50 + pumpkin_sale, "B record persisted its own coins")
	_assert_eq(int(rec_a.get("total_shipped_gold", 0)), carrot_sale, "A record only counts its own shipment")
	_assert_eq(int(rec_b.get("total_shipped_gold", 0)), pumpkin_sale, "B record only counts its own shipment")

	# --- restart persistence ------------------------------------------------
	print("[VerifyMP] restarting server to verify persistence")
	if _server_pid > 0:
		await _stop_and_check_server()
	_server_pid = -1
	await _wait(1.0)
	_spawn_server()
	await _wait(6.0)
	_spawn_client("C", uid_a, token_a, SERVER_PASSWORD, false)
	var c := await _read_report("C")
	_assert_true(bool(c.get("connected", false)), "Client reconnected after server restart")
	_assert_eq(int(c.get("coins", 0)), 50 + carrot_sale, "Restart restored A's coins")
	_assert_eq(int(c.get("day", 0)), shared_day_after_ab, "Restart restored the shared day")
	_assert_eq(int(c.get("carrot", 0)), 0, "Restart restored A's shipped inventory (carrots left the bag)")
	_spawn_client("FarmReconnect", uid_s1, tok_s1, SERVER_PASSWORD, false, "洒水验收", false)
	var returning_owner := await _read_report("FarmReconnect")
	_assert_true(bool(returning_owner.get("connected", false)), "The farm owner reconnected after restart")
	_assert_eq(returning_owner.get("yard_machines"), 1, "The private sprinkler survived the restart")
	_assert_eq(returning_owner.get("watered"), true, "The sprinkler watered the farm while the owner was offline")
	_assert_eq(returning_owner.get("stage"), 1, "The private crop grew once while its owner was offline")

	# --- duplicate display names + reconnect keeps the name -----------------
	print("[VerifyMP] testing duplicate display names")

	var uid_n1 := "1111aaaa2222bbbb3333cccc4444dddd"
	var uid_n2 := "2222bbbb3333cccc4444dddd5555eeee"
	var token_n1 := "3333333333333333333333333333333333333333333333333333333333333333"
	var token_n2 := "4444444444444444444444444444444444444444444444444444444444444444"
	var uid_n4 := "5555cccc6666dddd7777eeee8888ffff"

	_spawn_client("N1", uid_n1, token_n1, SERVER_PASSWORD, false, "小明", true)
	var n1 := await _read_report("N1")
	_assert_eq(str(n1.get("server_name", "")), "小明", "First player keeps the contested name 小明")

	# Let the server see N1 leave: the name must stay reserved for an OFFLINE
	# record (anti-impersonation), not just for a connected peer.
	await _wait(3.0)
	_spawn_client("N2", uid_n2, token_n2, SERVER_PASSWORD, false, "小明", true)
	var n2 := await _read_report("N2")
	_assert_eq(str(n2.get("server_name", "")), "小明#2", "Offline name stays reserved, newcomer gets #2")

	_spawn_client("N3", uid_n1, token_n1, SERVER_PASSWORD, false, "阿花", false)
	var n3 := await _read_report("N3")
	_assert_eq(str(n3.get("server_name", "")), "小明", "Reconnect without renaming keeps the server-side name")

	# Name index must rebuild from players/*.json, keeping 小明#2 reserved.
	print("[VerifyMP] restarting server to verify display-name index rebuild")
	if _server_pid > 0:
		await _stop_and_check_server()
	_server_pid = -1
	await _wait(1.0)
	_spawn_server()
	await _wait(6.0)
	_spawn_client("N4", uid_n4, token_n2, SERVER_PASSWORD, false, "小明", true)
	var n4 := await _read_report("N4")
	_assert_eq(str(n4.get("server_name", "")), "小明#3", "Rebuilt name index keeps 小明 and 小明#2 taken after restart")

	# Re-login with the same identity must not creep to 小明#4.
	_spawn_client("N5", uid_n1, token_n1, SERVER_PASSWORD, false, "小明", true)
	var n5 := await _read_report("N5")
	_assert_eq(str(n5.get("server_name", "")), "小明", "Relogin with the same identity keeps its own name")

	# --- a wrong token must not evict the legitimate owner ------------------
	# The duplicate-login kick used to run before the auth token was checked:
	# knowing a uid was enough to disconnect its owner, then get rejected.
	var uid_owner := "8888aaaa9999bbbb0000cccc1111dddd"
	var token_owner := "8".repeat(64)
	_spawn_client("S4", uid_owner, token_owner, SERVER_PASSWORD, false, "原主", true, "", false, 12)
	await _wait(2.5)
	_spawn_client("N12", uid_owner, "0".repeat(64), SERVER_PASSWORD, false, "冒充者", true)
	var n12 := await _read_report("N12")
	_assert_true(not bool(n12.get("connected", true)), "A wrong auth token is rejected")
	_assert_true(str(n12.get("fail_reason", "")).contains("身份令牌"), "The rejection names the token check")
	var s4 := await _read_report("S4")
	_assert_true(bool(s4.get("connected", false)), "A wrong-token hello leaves the owner connected")
	_assert_eq(str(s4.get("server_name", "")), "原主", "The owner keeps the reserved name")

	# --- zero-width characters must not bypass name uniqueness -------------
	# "零\u200b宽" renders as "零宽"; without stripping it, it would be a second,
	# visually identical name instead of a #2 collision.
	var uid_z1 := "aaaabbbbccccddddeeeeffff00001111"
	var uid_z2 := "bbbbccccddddeeeeffff000011112222"
	_spawn_client("N13", uid_z1, "9".repeat(64), SERVER_PASSWORD, false, "零宽", true)
	var n13 := await _read_report("N13")
	_assert_eq(str(n13.get("server_name", "")), "零宽", "The plain name is accepted first")
	_spawn_client("N14", uid_z2, "a".repeat(64), SERVER_PASSWORD, false, "零\u200b宽", true)
	var n14 := await _read_report("N14")
	_assert_eq(str(n14.get("server_name", "")), "零宽#2", "Zero-width chars are stripped before uniqueness")

	# --- a correct-token takeover keeps the old session's unsaved state ----
	# The new login used to load players/<uid>.json before kicking the old peer,
	# so progress since the last 30 s flush was overwritten by that stale copy.
	var uid_take := "ccccdddd1111eeee2222ffff3333aaaa"
	var token_take := "b".repeat(64)
	_spawn_client("S5", uid_take, token_take, SERVER_PASSWORD, false, "顶号主", true)
	await _wait(2.5)
	_spawn_client("N15", uid_take, token_take, SERVER_PASSWORD, false, "新设备", true)
	var n15 := await _read_report("N15")
	_assert_true(bool(n15.get("connected", false)), "The same uid with the right token takes over")
	_assert_eq(str(n15.get("server_name", "")), "新设备", "The takeover applies the requested name")
	_assert_true(int(n15.get("wood", 0)) >= 1, "The takeover sees the old session's unsaved gather")
	var s5 := await _read_report("S5")
	_assert_true(not bool(s5.get("connected", true)), "The old session is disconnected")
	_assert_true(str(s5.get("fail_reason", "")).contains("其他设备"), "The old session is told it was replaced")

	# --- a lobby name is a new-record hint on a legacy identity ------------
	# A pre-upgrade identity carries no cached name. The client still sends the
	# lobby name, flagged new-record-only, so a new server record gets it while
	# an appearance-only edit must not rename an existing record.
	var uid_hint := "dddd1111eeee2222ffff3333aaaa4444"
	var token_hint := "c".repeat(64)
	_spawn_client("N16", uid_hint, token_hint, SERVER_PASSWORD, false, "旧身份名", false, "", false, 0, true)
	var n16 := await _read_report("N16")
	_assert_eq(str(n16.get("server_name", "")), "旧身份名", "A new record uses the carried lobby name")
	_spawn_client("N17", uid_hint, token_hint, SERVER_PASSWORD, false, "别改名", true, "longhair", false, 0, true)
	var n17 := await _read_report("N17")
	_assert_eq(str(n17.get("server_name", "")), "旧身份名", "A new-record-only name does not rename an existing player")
	await _wait(0.8)
	var rec_hint := _read_json(_abs_user(SAVE_DIR).path_join("players").path_join(uid_hint + ".json"))
	_assert_eq(str(rec_hint.get("player_hair_style", "")), "longhair", "The appearance edit in that hello still applied")
	_spawn_client("N18", uid_hint, token_hint, SERVER_PASSWORD, false, "真改名", true)
	var n18 := await _read_report("N18")
	_assert_eq(str(n18.get("server_name", "")), "真改名", "An explicit name edit still renames")

	# --- one connection cannot mint records under fresh uids ----------------
	# Replaying hello with a different uid used to create another player file and
	# leave peer_by_uid pointing at this transport for both identities.
	var uid_bind := "eeee2222ffff3333aaaa4444bbbb5555"
	var token_bind := "d".repeat(64)
	_spawn_client("N19", uid_bind, token_bind, SERVER_PASSWORD, false, "原号", true)
	# The reject handler writes the post-attack fields itself; wait until that
	# report lands before asserting on connected_after/name_after.
	await _wait(2.2)
	var n19 := await _read_report("N19")
	_assert_true(bool(n19.get("connected_before", false)), "The uid-switch probe joined as 原号")
	_assert_true(not bool(n19.get("connected_after", true)), "Switching uid on one connection is rejected")
	_assert_true(str(n19.get("fail_reason", "")).contains("身份"), "The rejection names the identity switch")
	_assert_eq(str(n19.get("name_after", "")), "原号", "The rejected switch leaves the original identity in place")
	var alt_uid := str(n19.get("alt_uid", ""))
	var alt_path := _abs_user(SAVE_DIR).path_join("players").path_join(alt_uid + ".json")
	_assert_true(not FileAccess.file_exists(alt_path), "A rejected uid switch writes no new player record")

	# --- uid spellings that collapse to one filename are refused ------------
	# "bad.uid…" would be saved as "baduid….json"; a second spelling of the same
	# record could then bypass peer_by_uid's duplicate-login protection.
	var uid_alias := "bad.uid" + "0".repeat(24)
	_spawn_client("N20", uid_alias, "e".repeat(64), SERVER_PASSWORD, false, "别名", true)
	var n20 := await _read_report("N20")
	_assert_true(not bool(n20.get("connected", true)), "A non-canonical uid is refused")
	_assert_true(str(n20.get("fail_reason", "")).contains("身份"), "The refusal names the identity bounds")
	var alias_path := _abs_user(SAVE_DIR).path_join("players").path_join(uid_alias.replace(".", "") + ".json")
	_assert_true(not FileAccess.file_exists(alias_path), "A refused uid alias writes no record")

	# --- blank glyphs must not make a visual duplicate name ----------------
	# U+3164 HANGUL FILLER / U+2800 BRAILLE PATTERN BLANK render as blanks. If
	# they survive, "空白" and "\u3164空白" look alike while owning distinct keys.
	var uid_blank1 := "f1aaaa2222bbbb3333cccc4444dddd"
	var uid_blank2 := "f2aaaa2222bbbb3333cccc4444dddd"
	_spawn_client("N21", uid_blank1, "f".repeat(64), SERVER_PASSWORD, false, "空白", true)
	var n21 := await _read_report("N21")
	_assert_eq(str(n21.get("server_name", "")), "空白", "The plain 空白 name is accepted")
	_spawn_client("N22", uid_blank2, "a".repeat(64), SERVER_PASSWORD, false, "\u3164\u2800空白", true)
	var n22 := await _read_report("N22")
	_assert_eq(str(n22.get("server_name", "")), "空白#2", "Blank glyphs are stripped before uniqueness")

	# --- appearance RPC flood is bounded -----------------------------------
	# Every accepted call became a reliable broadcast to the whole zone; two
	# alternating looks were enough to send thirty packets per second.
	var uid_obs := "1212aaaa3434bbbb5656cccc7878dddd"
	var uid_flood := "1313aaaa3535bbbb5757cccc7979eeee"
	_spawn_client("H21", uid_obs, "1".repeat(64), SERVER_PASSWORD, false, "外观观察", true)
	await _wait(1.0)
	_spawn_client("H20", uid_flood, "2".repeat(64), SERVER_PASSWORD, false, "外观洪泛", true)
	var h20 := await _read_report("H20")
	_assert_eq(int(h20.get("sent_appearance", 0)), 30, "The flood client sent thirty appearance requests")
	var h21 := await _read_report("H21")
	var appearance_events := int(h21.get("appearance_events", -1))
	_assert_true(appearance_events >= 1 and appearance_events <= 10,
		"Appearance broadcasts are rate-limited (events=%d)" % appearance_events)

	# --- sleep votes are deduplicated and rate-limited ---------------------
	# Toggling ready true/false used to broadcast a reliable vote update to every
	# peer at packet rate.
	var uid_sleep_obs := "1414aaaa3636bbbb5858cccc7a7adddd"
	var uid_sleep_flood := "1515aaaa3737bbbb5959cccc7b7beeee"
	_spawn_client("H24", uid_sleep_obs, "3".repeat(64), SERVER_PASSWORD, false, "睡眠观察", true)
	await _wait(1.5)
	_spawn_client("H25", uid_sleep_flood, "4".repeat(64), SERVER_PASSWORD, false, "睡眠洪泛", true)
	var h25 := await _read_report("H25")
	_assert_eq(int(h25.get("sent_sleep_votes", 0)), 30, "The flood client sent thirty sleep votes")
	var h24 := await _read_report("H24")
	var sleep_events := int(h24.get("sleep_vote_events", -1))
	_assert_true(sleep_events >= 1 and sleep_events <= 15,
		"Sleep vote broadcasts are rate-limited (events=%d)" % sleep_events)

	# --- hello replay floods the zone with joins/world snapshots ------------
	# Every replayed hello resends the full welcome and rebroadcasts the join.
	var uid_hello_obs := "1616aaaa3838bbbb5a5acccc7c7cdddd"
	var uid_hello_flood := "1717aaaa3939bbbb5b5bcccc7d7deeee"
	_spawn_client("H26", uid_hello_obs, "5".repeat(64), SERVER_PASSWORD, false, "握手观察", true)
	await _wait(1.5)
	_spawn_client("H27", uid_hello_flood, "6".repeat(64), SERVER_PASSWORD, false, "握手洪泛", true)
	var h27 := await _read_report("H27")
	_assert_eq(int(h27.get("sent_hellos", 0)), 30, "The flood client sent thirty replayed hellos")
	var h26 := await _read_report("H26")
	var join_events := int(h26.get("join_events", -1))
	_assert_true(join_events >= 1 and join_events <= 10,
		"Hello replays are rate-limited (joins=%d)" % join_events)

	# --- tool swing floods are bounded -------------------------------------
	# A client could relay an arbitrary tool id to every nearby player at packet
	# rate, making each observer create/kill a swing tween.
	var uid_swing_obs := "1818aaaa3a3abbbb5c5ccccc7e7edddd"
	var uid_swing_flood := "1919aaaa3b3bbbbb5d5dcccc7f7feeee"
	_spawn_client("H28", uid_swing_obs, "7".repeat(64), SERVER_PASSWORD, false, "挥砍观察", true)
	await _wait(1.5)
	_spawn_client("H29", uid_swing_flood, "8".repeat(64), SERVER_PASSWORD, false, "挥砍洪泛", true)
	var h29 := await _read_report("H29")
	_assert_eq(int(h29.get("sent_tool_swings", 0)), 200, "The flood client sent two hundred swings")
	var h28 := await _read_report("H28")
	var swing_events := int(h28.get("tool_swing_events", -1))
	_assert_true(swing_events >= 1 and swing_events <= 45,
		"Tool swing relay is rate-limited (events=%d)" % swing_events)

	# --- two simultaneous joins claiming one name ---------------------------
	# Both handshakes land back to back; whichever wins, the pair must be
	# exactly {name, name#2} and never the same string twice.
	_spawn_client("N6", "6666dddd7777eeee8888ffff9999aaaa", "6666666666666666666666666666666666666666666666666666666666666666", SERVER_PASSWORD, false, "小红", true)
	_spawn_client("N7", "7777eeee8888ffff9999aaaa0000bbbb", "7777777777777777777777777777777777777777777777777777777777777777", SERVER_PASSWORD, false, "小红", true)
	var n6 := await _read_report("N6")
	var n7 := await _read_report("N7")
	var pair := [str(n6.get("server_name", "")), str(n7.get("server_name", ""))]
	pair.sort()
	_assert_eq(pair, ["小红", "小红#2"], "Simultaneous joins with one name get distinct names")

	# --- an appearance edit must not eat the "#2" suffix --------------------
	# The client re-sends its own name with a look change; the server must treat
	# that as a no-op instead of re-sanitizing "小红#2" into "小红2".
	# Which of the two joined first is arbitrary, so take the uid that actually
	# holds the suffix instead of assuming it was N7.
	var suffixed_uid := "7777eeee8888ffff9999aaaa0000bbbb"
	var suffixed_token := "7777777777777777777777777777777777777777777777777777777777777777"
	if str(n7.get("server_name", "")) != "小红#2":
		suffixed_uid = "6666dddd7777eeee8888ffff9999aaaa"
		suffixed_token = "6666666666666666666666666666666666666666666666666666666666666666"
	_spawn_client("N8", suffixed_uid, suffixed_token, SERVER_PASSWORD, false, "小红#2", true, "longhair")
	var n8 := await _read_report("N8")
	_assert_eq(str(n8.get("server_name", "")), "小红#2", "Appearance edit keeps the suffixed name")
	var rec_n7 := _read_json(_abs_user(SAVE_DIR).path_join("players").path_join("%s.json" % suffixed_uid))
	_assert_eq(str(rec_n7.get("player_name", "")), "小红#2", "Suffixed name is persisted verbatim")
	_assert_eq(str(rec_n7.get("player_hair_style", "")), "longhair", "Appearance edit still applied")

	# --- degenerate identity is refused, never turned into a file ----------
	_spawn_client("N9", "x".repeat(400), "9".repeat(64), SERVER_PASSWORD, false, "正常人", true)
	var n9 := await _read_report("N9")
	_assert_true(not bool(n9.get("connected", false)), "400-char uid is refused")
	_assert_true(not str(n9.get("fail_reason", "")).is_empty(), "refusal carries a reason")
	var longest := 0
	var players_abs := _abs_user(SAVE_DIR).path_join("players")
	var pdir := DirAccess.open(players_abs)
	if pdir != null:
		pdir.list_dir_begin()
		var entry := pdir.get_next()
		while not entry.is_empty():
			if not pdir.current_is_dir():
				longest = maxi(longest, entry.get_basename().length())
			entry = pdir.get_next()
		pdir.list_dir_end()
	_assert_true(longest <= 64, "no players/ filename exceeds the uid cap (longest=%d)" % longest)

	# --- replayed handshakes on one connection -----------------------------
	# Same uid re-announcing itself six times must keep one owner and release
	# every name it walked through.
	_spawn_client("N10", "aaaa2222bbbb3333cccc4444dddd5555", "1010101010101010101010101010101010101010101010101010101010101010", SERVER_PASSWORD, false, "甲", true, "", true)
	var n10 := await _read_report("N10")
	_assert_eq(str(n10.get("server_name", "")), "己", "Replayed handshake keeps the last name")
	# The client quits right after writing its report; let the disconnect save land.
	await _wait(0.8)
	var rec_n10 := _read_json(_abs_user(SAVE_DIR).path_join("players").path_join("aaaa2222bbbb3333cccc4444dddd5555.json"))
	_assert_eq(str(rec_n10.get("player_name", "")), "己", "Replayed handshake persisted the last name")
	_spawn_client("N11", "bbbb3333cccc4444dddd5555eeee6666", "2020202020202020202020202020202020202020202020202020202020202020", SERVER_PASSWORD, false, "甲", true)
	var n11 := await _read_report("N11")
	_assert_eq(str(n11.get("server_name", "")), "甲", "Name abandoned by a replay is free again")

	# --- client-reported rewards are bounded -------------------------------
	# A modified client may claim any gather reward and may upload a made-up
	# personal snapshot; the server must clip both.
	print("[VerifyMP] testing forged rewards")
	_spawn_client("G1", "beef11110000000000000000000000001", "3".repeat(64), SERVER_PASSWORD, false, "作弊者", true)
	var g1 := await _read_report("G1")
	_assert_true(bool(g1.get("connected", false)), "forged-gather client connected")
	await _wait(1.5)  # let the disconnect save land before reading the record
	var rec_g1 := _read_json(_abs_user(SAVE_DIR).path_join("players").path_join("beef11110000000000000000000000001.json"))
	var forged_gems := int((rec_g1.get("inventory", {}) as Dictionary).get("crystal_gem", 0))
	_assert_eq(forged_gems, 0, "forged node ids are refused outright (gems=%d)" % forged_gems)

	_spawn_client("F1", "beef22220000000000000000000000002", "4".repeat(64), SERVER_PASSWORD, false, "伪造者", true)
	var f1 := await _read_report("F1")
	_assert_true(bool(f1.get("connected", false)), "forged-snapshot client connected")
	await _wait(1.5)
	var rec_f1 := _read_json(_abs_user(SAVE_DIR).path_join("players").path_join("beef22220000000000000000000000002.json"))
	var snap_coins := int(rec_f1.get("coins", 0))
	var snap_gems := int((rec_f1.get("inventory", {}) as Dictionary).get("crystal_gem", 0))
	_assert_true(snap_coins <= 1000, "a snapshot cannot mint coins (coins=%d)" % snap_coins)
	_assert_true(snap_gems <= 8, "a snapshot cannot mint items (gems=%d)" % snap_gems)

	# --- reward deltas must not roll back XP -------------------------------
	print("[VerifyMP] testing XP delta monotonicity")
	_spawn_client("H1", "beef33330000000000000000000000003", "5".repeat(64), SERVER_PASSWORD, false, "经验者", true)
	var h1 := await _read_report("H1")
	_assert_true(bool(h1.get("connected", false)), "xp-delta client connected")
	_assert_eq(int(h1.get("xp_after_gather", -1)), 100, "a reward delta keeps the client's own XP")
	_assert_eq(int(h1.get("quest_progress_after_gather", -1)), 3, "a reward delta keeps local quest progress")
	var xp_clip := int(h1.get("xp_after_clip", -1))
	_assert_true(xp_clip < 999999, "the anti-cheat clip still lowers inflated XP (xp=%d)" % xp_clip)
	_assert_true(xp_clip <= 700, "the clip lands within one snapshot gain (xp=%d)" % xp_clip)

	# --- server bookkeeping decodes the real kinds -------------------------
	print("[VerifyMP] testing server-side gather kind mapping")
	_spawn_client("H2", "beef44440000000000000000000000004", "6".repeat(64), SERVER_PASSWORD, false, "矿工", true)
	var h2 := await _read_report("H2")
	_assert_true(bool(h2.get("connected", false)), "kind-mapping client connected")
	await _wait(1.5)
	var rec_h2 := _read_json(_abs_user(SAVE_DIR).path_join("players").path_join("beef44440000000000000000000000004.json"))
	var h2_gems := int((rec_h2.get("inventory", {}) as Dictionary).get("crystal_gem", 0))
	var h2_mining := int((rec_h2.get("skills", {}) as Dictionary).get("mining", 0))
	var h2_foraging := int((rec_h2.get("skills", {}) as Dictionary).get("foraging", 0))
	_assert_eq(h2_gems, 2, "an ore gather pays the mined item")
	_assert_true(h2_mining >= 1, "an ore gather books mining XP (mining=%d)" % h2_mining)
	_assert_eq(h2_foraging, 0, "an ore gather must not book foraging XP (foraging=%d)" % h2_foraging)

	# --- the reward item must fit the node kind -----------------------------
	print("[VerifyMP] testing kind/item consistency")
	_spawn_client("H3", "beef55550000000000000000000000005", "7".repeat(64), SERVER_PASSWORD, false, "混搭者", true)
	var h3 := await _read_report("H3")
	_assert_true(bool(h3.get("connected", false)), "kind/item client connected")
	await _wait(1.5)
	var rec_h3 := _read_json(_abs_user(SAVE_DIR).path_join("players").path_join("beef55550000000000000000000000005.json"))
	var h3_gems := int((rec_h3.get("inventory", {}) as Dictionary).get("crystal_gem", 0))
	var h3_wood := int((rec_h3.get("inventory", {}) as Dictionary).get("wood", 0))
	_assert_eq(h3_gems, 0, "a tree cannot yield a crystal gem (gems=%d)" % h3_gems)
	_assert_true(h3_wood >= 6, "a tree still yields its own wood (wood=%d)" % h3_wood)

	# --- a chest id must not work through the gather path -------------------
	print("[VerifyMP] testing chest ids on the gather path")
	_spawn_client("H4", "beef66660000000000000000000000006", "8".repeat(64), SERVER_PASSWORD, false, "宝箱贼", true)
	var h4 := await _read_report("H4")
	_assert_true(bool(h4.get("connected", false)), "chest-gather client connected")
	await _wait(1.5)
	var rec_h4 := _read_json(_abs_user(SAVE_DIR).path_join("players").path_join("beef66660000000000000000000000006.json"))
	var h4_gems := int((rec_h4.get("inventory", {}) as Dictionary).get("crystal_gem", 0))
	_assert_eq(h4_gems, 0, "a chest id cannot be harvested as a gather node (gems=%d)" % h4_gems)

	# --- a snapshot cannot bloat the record --------------------------------
	print("[VerifyMP] testing snapshot key caps")
	_spawn_client("H5", "beef77770000000000000000000000007", "9".repeat(64), SERVER_PASSWORD, false, "灌水者", true)
	var h5 := await _read_report("H5")
	_assert_true(bool(h5.get("connected", false)), "snapshot-flood client connected")
	await _wait(1.5)
	var rec_h5_raw := FileAccess.get_file_as_string(_abs_user(SAVE_DIR).path_join("players").path_join("beef77770000000000000000000000007.json"))
	var rec_h5: Variant = JSON.parse_string(rec_h5_raw)
	var h5_inv: Dictionary = (rec_h5 as Dictionary).get("inventory", {}) if typeof(rec_h5) == TYPE_DICTIONARY else {}
	var h5_junk := 0
	for k in h5_inv.keys():
		if str(k).begins_with("junk_"):
			h5_junk += 1
	var h5_gifts: Dictionary = (rec_h5 as Dictionary).get("npc_gifts_today", {}) if typeof(rec_h5) == TYPE_DICTIONARY else {}
	_assert_eq(h5_junk, 0, "junk inventory keys are dropped (junk=%d)" % h5_junk)
	_assert_true(h5_gifts.size() <= 64, "the gifts map is capped (keys=%d)" % h5_gifts.size())
	_assert_true(rec_h5_raw.length() < 200000, "the record stays small (%d bytes)" % rec_h5_raw.length())
	_assert_eq(int(h5_inv.get("wood", 0)), 6, "a real item still goes through")

	# --- relabelling a node must not change its loot ----------------------
	print("[VerifyMP] testing node relabelling")
	_spawn_client("H6", "beef88880000000000000000000000008", "1".repeat(64), SERVER_PASSWORD, false, "换皮者", true)
	var h6 := await _read_report("H6")
	_assert_true(bool(h6.get("connected", false)), "relabel client connected")
	await _wait(1.5)
	var rec_h6 := _read_json(_abs_user(SAVE_DIR).path_join("players").path_join("beef88880000000000000000000000008.json"))
	var h6_gems := int((rec_h6.get("inventory", {}) as Dictionary).get("crystal_gem", 0))
	var h6_gold := int((rec_h6.get("inventory", {}) as Dictionary).get("gold_ore", 0))
	_assert_eq(h6_gems, 0, "a tree relabelled as ore yields no gems (gems=%d)" % h6_gems)
	_assert_eq(h6_gold, 2, "an ore node relabelled as tree keeps its own loot (gold=%d)" % h6_gold)

	# --- farm plot ids must exist in the sender's scene --------------------
	print("[VerifyMP] testing farm plot ids")
	_spawn_client("H7", "beef99990000000000000000000000009", "2".repeat(64), SERVER_PASSWORD, false, "乱种者", true)
	var h7 := await _read_report("H7")
	_assert_true(bool(h7.get("connected", false)), "plot-id client connected")
	await _wait(1.5)
	var bogus_toasts: Array = h7.get("toasts_after_bogus", [])
	var real_toasts: Array = h7.get("toasts_after_real", [])
	_assert_eq(bogus_toasts.size(), 0, "an invented plot id is refused silently")
	var planted := false
	for t in real_toasts:
		if str(t).contains("播下"):
			planted = true
	_assert_true(planted, "a real plot accepts the plant (%s)" % str(real_toasts))
	_assert_eq(int(h7.get("carrot_seed", -1)), 14, "exactly one seed was spent (15 -> 14)")

	# --- mine rocks: ids, ore whitelist, ladder pacing ---------------------
	print("[VerifyMP] testing mine rock validation")
	_spawn_client("H8", "beefaaaa00000000000000000000000a", "3".repeat(64), SERVER_PASSWORD, false, "矿贼", true)
	var h8 := await _read_report("H8")
	_assert_true(bool(h8.get("connected", false)), "mine-rock client connected")
	_assert_eq(int(h8.get("ladders_early", -1)), 0, "remaining_rocks=1 no longer forces a ladder")
	_assert_eq(int(h8.get("carrot_count", -1)), 0, "a mine rock cannot yield carrots")
	_assert_true(int(h8.get("rock_count", 0)) >= 8, "four real rocks still pay stone (rock=%d)" % int(h8.get("rock_count", 0)))

	# --- machine loop: place, process, day roll, collect -------------------
	print("[VerifyMP] testing the machine loop")
	_spawn_client("H9", "beefbbbb00000000000000000000000b", "4".repeat(64), SERVER_PASSWORD, false, "工匠", true)
	var h9 := await _read_report("H9")
	_assert_true(bool(h9.get("connected", false)), "machine client connected")
	_assert_true(not str(h9.get("machine_uid", "")).is_empty(), "the placed machine was synced back")
	_assert_eq(int(h9.get("ore_after_start", -1)), 0, "starting the furnace consumed 5 iron ore")
	_assert_eq(int(h9.get("wood_after_start", -1)), 0, "starting the furnace consumed 1 wood")
	_assert_eq(int(h9.get("bar_after_collect", -1)), 1, "the finished bar can be collected after the day roll")

	# --- a client cannot pin a gather node with a huge cooldown ------------
	print("[VerifyMP] testing gather cooldown bounds")
	_spawn_client("H10", "beefcccc00000000000000000000000c", "5".repeat(64), SERVER_PASSWORD, false, "锁匠", true)
	var h10 := await _read_report("H10")
	_assert_true(bool(h10.get("connected", false)), "cooldown client connected")
	var seen_cd := float(h10.get("max_cooldown_seen", 1.0e9))
	_assert_true(seen_cd <= 120.0, "the broadcast cooldown is clamped (seen %.1f)" % seen_cd)
	_assert_true(float(h10.get("local_cooldown", 1.0e9)) <= 120.0, "the local cooldown is clamped")

	# --- the client's gather cooldown has to tick --------------------------
	print("[VerifyMP] testing client cooldown ticking")
	_spawn_client("H11", "beefdddd00000000000000000000000d", "6".repeat(64), SERVER_PASSWORD, true, "计时者", true)
	var h11 := await _read_report("H11")
	_assert_true(bool(h11.get("connected", false)), "cooldown-tick client connected")
	var cd0 := float(h11.get("cd_t0", 0.0))
	var cd1 := float(h11.get("cd_t1", -1.0))
	_assert_true(cd0 > 0.0, "the gather started a cooldown (%.1f)" % cd0)
	_assert_true(bool(h11.get("scene_loaded", false)), "the world scene drives the client tick")
	_assert_true(cd1 <= cd0 - 2.0, "the client cooldown ticks down (%.1f -> %.1f)" % [cd0, cd1])

	# --- the shared ski record survives the trip ---------------------------
	print("[VerifyMP] testing the ski record sync")
	_spawn_client("H12", "beefeeee00000000000000000000000e", "7".repeat(64), SERVER_PASSWORD, false, "滑雪者", true)
	var h12 := await _read_report("H12")
	_assert_true(bool(h12.get("connected", false)), "ski client connected")
	_assert_true(bool(h12.get("day_rolled", false)), "the sleep vote rolled the day")
	await _wait(1.0)
	var world_ski := _read_json(_abs_user(SAVE_DIR).path_join("world.json"))
	var best := float(world_ski.get("best_ski_time", -1.0))
	_assert_true(best > 0.0 and best <= 3600.0, "the client's ski record reached the server (%.2f)" % best)
	# Server-issued daily quests must be payable on the client: a template-key
	# mismatch used to make every co-op quest "1 unit for 40 coins".
	var q_summary: Array = h12.get("available_quest_summary", [])
	_assert_true(q_summary.size() == 3, "the day roll delivered three server quests (got %d)" % q_summary.size())
	var q_payable := true
	var q_server_authored := true
	for entry in q_summary:
		var row: Array = entry
		if row.size() < 5 or int(row[1]) < 1 or int(row[2]) <= 0 or str(row[3]).is_empty():
			q_payable = false
		# Local quests are "quest_<y>_<s>_<d>_<type>"; the server's are
		# "q_<year>_<season>_<day>_<index>" (unique per day).
		# so this proves the delivered list came from the server, not a local rebuild.
		if not str(row[0]).begins_with("q_"):
			q_server_authored = false
	_assert_true(q_server_authored, "the day roll delivered server-authored quests:%s" % str(q_summary))
	_assert_true(q_payable, "every server quest carries target/reward_coins/reward_item:%s" % str(q_summary))

	# --- festival gift is settled by the server, once per festival ----------
	print("[VerifyMP] testing the festival claim")
	_spawn_client("H13", "beefffff00000000000000000000000f", "8".repeat(64), SERVER_PASSWORD, false, "赶集者", true)
	var h13 := await _read_report("H13")
	_assert_true(bool(h13.get("connected", false)), "festival client connected")
	_assert_eq(str(h13.get("season", "")), "spring", "the day loop stayed in spring")
	_assert_eq(int(h13.get("day", 0)), 13, "the client walked the calendar to the festival")
	_assert_true(str(h13.get("festival", "")).contains("花祭"), "day 13 is the spring festival")
	var first: Array = h13.get("first_toasts", [])
	var second: Array = h13.get("second_toasts", [])
	var paid := false
	for t in first:
		if str(t).contains("祭典礼物"):
			paid = true
	_assert_true(paid, "the first claim pays the gift (%s)" % str(first))
	var refused := false
	for t in second:
		if str(t).contains("已经领过"):
			refused = true
	_assert_true(refused, "the second claim is refused (%s)" % str(second))
	_assert_eq(int(h13.get("gift_gained", -1)), 1, "exactly one gift entered the bag")

	# --- NPC gifts are settled by the server, once per NPC per day ---------
	print("[VerifyMP] testing NPC gifts are server-settled")
	var sm_gift := root.get_node("SaveManager")
	var uid_gf := "bee22222000000000000000000000002"
	var tok_gf := "a".repeat(64)
	var rec_seed: Dictionary = sm_gift.call("create_default_player_record", uid_gf, tok_gf, {"player_name": "送礼者"})
	(rec_seed["inventory"] as Dictionary)["wildflower"] = 3
	_assert_true(bool(sm_gift.call("save_mp_player", _abs_user(SAVE_DIR), rec_seed)), "the gift fixture record was written")
	_spawn_client("GF1", uid_gf, tok_gf, SERVER_PASSWORD, false, "送礼者", false)
	var gf_gift := await _read_report("GF1")
	_assert_true(bool(gf_gift.get("connected", false)), "gift client connected")
	_assert_true(bool(gf_gift.get("gift_applied", false)), "the server records the gift for the day")
	_assert_eq(int(gf_gift.get("gift_friendship", -1)), 80, "a loved gift pays its full 80 points")
	_assert_eq(int(gf_gift.get("gift_wildflower", -1)), 2, "the gift spent exactly one wildflower")
	_assert_eq(int(gf_gift.get("gift_friendship_after_second", -1)), 80, "a second gift on the same day pays nothing")
	await _wait(1.5)
	var rec_gf := _read_json(_abs_user(SAVE_DIR).path_join("players").path_join("%s.json" % uid_gf))
	_assert_eq(int((rec_gf.get("inventory", {}) as Dictionary).get("wildflower", -1)), 2, "the server record saved the spent flower")
	_assert_eq(int((rec_gf.get("npc_friendship", {}) as Dictionary).get("florist", -1)), 80, "the server record saved the friendship")

	# --- a disconnecting sleeper must neither block nor roll the day --------
	# Two players online; the one who voted for bed is killed abruptly without
	# the other ever voting. The survivor's bar must fall back to 0/1 (the
	# departed vote is withdrawn) and the day must NOT advance on its own: a
	# stale ready flag would satisfy the 1-player barrier and silently roll the
	# day under the survivor. Then the survivor must be able to end the day
	# alone, proving the departed peer no longer counts towards the barrier.
	print("[VerifyMP] testing a sleeping player disconnecting")
	var day_before_dc := int(_read_json(_abs_user(SAVE_DIR).path_join("world.json")).get("current_day", 0))
	var uid_dc_leave := "dc111111222233334444555566667777"
	var tok_dc_leave := "d".repeat(64)
	var uid_dc_stay := "dc222222333344445555666677778888"
	var tok_dc_stay := "e".repeat(64)
	# The survivor never votes; it only soaks long enough to observe the server
	# drop the departed peer from the online set.
	_spawn_client("S2", uid_dc_stay, tok_dc_stay, SERVER_PASSWORD, false, "幸存者", true, "", false, 15)
	await _wait(0.8)
	# H12 votes ~1.5 s after its welcome; killing it at 4 s leaves the vote in
	# (server has 1/2) and then removes the peer without a clean disconnect.
	var sleeper_pid := _spawn_client("H12", uid_dc_leave, tok_dc_leave, SERVER_PASSWORD, false, "先睡者", true)
	await _wait(4.0)
	if sleeper_pid > 0:
		OS.kill(sleeper_pid)
	var survivor := await _read_report("S2")
	_assert_true(bool(survivor.get("connected", false)), "the surviving client stayed connected")
	_assert_eq(int(survivor.get("total_online", -1)), 1, "the departed sleeper left the online set")
	_assert_eq(int(survivor.get("sleep_ready_count", -1)), 0, "the departed sleeper's ready vote was withdrawn")
	_assert_true(not bool(survivor.get("day_received", true)), "a sleeping player who disconnects does not roll the day alone")
	var world_dc := _read_json(_abs_user(SAVE_DIR).path_join("world.json"))
	_assert_eq(int(world_dc.get("current_day", 0)), day_before_dc, "world.json did not advance on the disconnect")

	# The reconnected/departed identity now stands alone; its vote must settle
	# the day exactly once, with no ghost peer left in the denominator.
	_spawn_client("H12", uid_dc_leave, tok_dc_leave, SERVER_PASSWORD, false, "先睡者", true)
	var solo_day := await _read_report("H12")
	_assert_true(bool(solo_day.get("day_rolled", false)), "a lone remaining player can still roll the day")
	_assert_eq(int(solo_day.get("day", 0)), day_before_dc + 1, "the lone vote advanced the day exactly once")
	var world_dc_after := _read_json(_abs_user(SAVE_DIR).path_join("world.json"))
	_assert_eq(int(world_dc_after.get("current_day", 0)), day_before_dc + 1, "world.json records exactly one day roll")

	# --- co-op defeat settles on the server wallet --------------------------
	# The client used to deduct coins locally and toast a loss the server never
	# applied; the next delta restored the wallet. Now the server pays the 10%%
	# capped loss, revives at 60% health and echoes both.
	print("[VerifyMP] testing co-op defeat settlement")
	var uid_k := "defeat000000000000000000000000001"
	var tok_k := "f".repeat(64)
	_spawn_client("K1", uid_k, tok_k, SERVER_PASSWORD, false, "阵亡者", true)
	var k1 := await _read_report("K1")
	_assert_true(bool(k1.get("connected", false)), "the defeat client connected")
	_assert_eq(int(k1.get("coins_before", -1)), 50, "a fresh co-op wallet starts at 50 coins")
	_assert_eq(int(k1.get("coins_after", -1)), 45, "the server deducts the 10% capped defeat loss")
	_assert_eq(int(round(float(k1.get("health_after", 0.0)))), 60, "the server revives at 60% health")
	await _wait(0.8)
	var rec_k := _read_json(_abs_user(SAVE_DIR).path_join("players").path_join(uid_k + ".json"))
	_assert_eq(int(rec_k.get("coins", -1)), 45, "the defeat loss is persisted on the server record")

	# --- closing the window removes the peer immediately --------------------
	# The survivor soaks long enough to see the online count after Q1 disconnects.
	print("[VerifyMP] testing clean window-close disconnect")
	var uid_q := "quit00000000000000000000000000001"
	var tok_q := "a".repeat(64)
	var uid_s := "quit00000000000000000000000000002"
	var tok_s := "b".repeat(64)
	_spawn_client("S3", uid_s, tok_s, SERVER_PASSWORD, false, "幸存者", true, "", false, 4)
	await _wait(0.8)
	_spawn_client("Q1", uid_q, tok_q, SERVER_PASSWORD, false, "退出者", true)
	var q1 := await _read_report("Q1")
	_assert_true(bool(q1.get("connected", false)), "the closing client connected")
	_assert_true(bool(q1.get("clean_quit", false)), "the closing client left client mode")
	var s3 := await _read_report("S3")
	_assert_eq(int(s3.get("total_online", -1)), 1,
		"the server removes a cleanly closed client immediately (no ghost)")

	# --- a server-completed quest pays its reward once ----------------------
	# Co-op completion used to be paid only by the client, so a shipping/gather
	# quest completed by a server action paid nothing. Seed an active chop quest
	# into the player's record; one gather should complete it, pay 80 coins and
	# grant the item through the server's full delta.
	print("[VerifyMP] testing server-side quest payout")
	var uid_r := "quest00000000000000000000000000001"
	var tok_r := "c".repeat(64)
	var q_rec := {
		"player_uid": uid_r, "auth_token": tok_r, "player_name": "任务付款",
		"coins": 50, "times_passed_out": 0, "total_shipped_gold": 0,
		"shipping_bin": {}, "inventory": {"wood": 0},
		"max_energy": 270.0, "max_health": 100.0,
		"current_scene_id": "whispering_woods", "player_pos": {"x": 240.0, "y": 190.0},
		"active_quests": [{
			"id": "q_seed_chop", "title": "木料补给", "type": "chop",
			"status": "active", "target": 2, "goal": 2, "progress": 0,
			"reward_coins": 80, "reward": 80,
			"reward_item": "wood", "reward_amount": 5,
		}],
	}
	var q_dir := _abs_user(SAVE_DIR).path_join("players")
	DirAccess.make_dir_recursive_absolute(q_dir)
	var q_file := FileAccess.open(q_dir.path_join(uid_r + ".json"), FileAccess.WRITE)
	if q_file != null:
		q_file.store_string(JSON.stringify(q_rec))
		q_file.close()
	_spawn_client("R1", uid_r, tok_r, SERVER_PASSWORD, false, "任务付款", true)
	var r1 := await _read_report("R1")
	_assert_true(bool(r1.get("connected", false)), "the quest-payout client connected")
	_assert_eq(str(r1.get("quest_before", "")), "active", "the seeded quest starts active")
	_assert_eq(int(r1.get("coins_before", -1)), 50, "the seeded wallet starts at 50")
	_assert_eq(int(r1.get("quest_progress_mid", -1)), 1, "the server echoes in-progress quest progress")
	_assert_eq(str(r1.get("quest_after", "")), "completed", "the second gather completes the server quest")
	_assert_eq(int(r1.get("coins_after", -1)), 130, "the server pays the 80-coin quest reward once")
	_assert_eq(int(r1.get("wood_after", -1)), 7, "the two gathers plus the 5-wood reward reached the client")
	await _wait(0.8)
	var q_rec_after := _read_json(q_dir.path_join(uid_r + ".json"))
	_assert_eq(int(q_rec_after.get("coins", -1)), 130, "the paid wallet is persisted on the server")

	# --- a co-op ski run persists its reward immediately --------------------
	# finish_race() used to rely on a later dialogue/quest snapshot to upload the
	# 18 coins and the shared best time; quitting right after a run lost both.
	print("[VerifyMP] testing immediate ski reward sync")
	var uid_t := "ski000000000000000000000000000001"
	var tok_t := "d".repeat(64)
	_spawn_client("T1", uid_t, tok_t, SERVER_PASSWORD, false, "滑雪者", true)
	var t1 := await _read_report("T1")
	_assert_true(bool(t1.get("connected", false)), "the ski client connected")
	_assert_eq(int(t1.get("coins_after", -1)), 68, "the ski run paid its 18 coins")
	_assert_true(float(t1.get("best_time", 0.0)) > 5.0, "the ski run recorded a plausible best time")
	await _wait(0.8)
	var t_rec := _read_json(_abs_user(SAVE_DIR).path_join("players").path_join(uid_t + ".json"))
	_assert_eq(int(t_rec.get("coins", -1)), 68, "the ski reward reached the server record")
	var t_world := _read_json(_abs_user(SAVE_DIR).path_join("world.json"))
	_assert_true(float(t_world.get("best_ski_time", 0.0)) > 5.0, "the ski best time reached world.json")

	# --- a full server answers with a reason -------------------------------
	# Without headroom the transport would drop the extra client silently and it
	# would sit in a ~30 s timeout with a vague error.
	print("[VerifyMP] testing a full server")
	if _server_pid > 0:
		await _stop_and_check_server()
	_server_pid = -1
	await _wait(1.0)
	_spawn_server(4)
	await _wait(6.0)
	for i in range(1, 5):
		_spawn_client("S%d" % i, "cap%04d00000000000000000000000000" % i, ("%d" % i).repeat(64), SERVER_PASSWORD, false, "满员%d" % i, true, "", false, 18)
	await _wait(1.0)
	_spawn_client("X1", "cap00050000000000000000000000000", "9999999999999999999999999999999999999999999999999999999999999999", SERVER_PASSWORD, false, "多余的人", true)
	var x1 := await _read_report("X1")
	_assert_true(not bool(x1.get("connected", false)), "the extra client of a full server is refused")
	_assert_true(str(x1.get("fail_reason", "")).contains("服务器已满"), "refusal names the reason (got %s)" % str(x1.get("fail_reason", "")))
	_assert_true(_read_json(_abs_user(SAVE_DIR).path_join("players").path_join("cap00050000000000000000000000000.json")).is_empty(),
		"the refused uid left no player record")

	if _server_pid > 0:
		await _stop_and_check_server()

	# The identity file must be exactly as found: probes may not rename the player.
	var ident_had_after := FileAccess.file_exists(ident_path)
	var ident_after := FileAccess.get_file_as_string(ident_path) if ident_had_after else ""
	_assert_eq(ident_had_after, ident_had_before, "override clients do not create player_identity.json")
	_assert_eq(ident_after, ident_before, "override clients leave player_identity.json untouched")

	if _failures.is_empty():
		print("ALL MULTIPLAYER VERIFICATION CHECKS PASSED!")
		quit(0)
	else:
		push_error("MULTIPLAYER VERIFICATION FAILED with %d error(s)." % _failures.size())
		for f in _failures:
			push_error(" - " + f)
		quit(1)
