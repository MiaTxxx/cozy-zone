extends Node

enum NetMode { SINGLEPLAYER, CLIENT, DEDICATED_SERVER }

const PROTOCOL_VERSION := 1
const DEFAULT_PORT := 7777
# Ship-time default lobby so players never have to type an IP. Override per user
# in user://mp_client.cfg, and per launch from the title-screen modal.
const DEFAULT_HOST := "8.139.5.28"
const DEFAULT_MAX_PLAYERS := 16
# Extra transport slots so a full server can still answer with "满员" instead of
# letting the client sit in a ~30 s ENet timeout with a vague error.
const SERVER_SLOT_HEADROOM := 4
# Mine floors are announced by the client, so both the floor number and the
# number of floors the server keeps state for are bounded: otherwise a hostile
# client grows mine_floors without limit.
const MAX_MINE_FLOOR_NUM := 9999
const MAX_TRACKED_MINE_FLOORS := 64
# World collections that grow from client-supplied ids keep a hard ceiling so a
# spam client cannot inflate world.json / server memory without limit.
const MAX_PICKED_FLOWERS := 4000
const MAX_OPENED_CHESTS := 4000
const MAX_PLACED_MACHINES := 400
const MAX_FLOOR_ENTRIES := 2000
# Movement is client-reported; the fastest legitimate speed is the ski slope
# (~124 px/s) plus downhill, so anything far beyond that is a teleport.
const MAX_TRUSTED_SPEED := 260.0
const MOVE_CHECK_SLACK := 1.8
const MOVE_CHECK_MIN_DT := 0.2
const IDENTITY_PATH := "user://player_identity.json"
const CLIENT_CFG_PATH := "user://mp_client.cfg"
const DEDICATED_SCENE_PATH := "res://scenes/net/dedicated_server.tscn"
const MAX_CHAT_LEN := 120
const CHAT_COOLDOWN_SEC := 0.5
# '#' is reserved as the duplicate-name suffix separator, so it is stripped from
# player input before the uniqueness pass.
# Client-reported rewards are bounded rather than trusted: the headless server
# never loads the world scenes, so it cannot know what a node id legitimately
# yields. These caps plus a per-peer grant rate keep a modified client from
# minting items (or coins) in bulk.
const GRANT_WINDOW_SEC := 10.0
const MAX_GRANTS_PER_WINDOW := 12
# Flowers give one item each and are dense in the world, so they get a roomier
# budget than node gathers while still being bounded.
const MAX_FLOWER_PICKS_PER_WINDOW := 30
const MAX_GATHER_AMOUNT := 5
const MAX_MINE_AMOUNT := 3
const MAX_CHEST_ITEM_AMOUNT := 5
const MAX_CHEST_COINS := 300
# A dialogue-end personal snapshot is client-authored, so a single upload may
# only move each value by a small amount (bigger jumps are clipped and echoed
# back as a correction). Without this a modified client just rewrites its own
# wallet and bag.
const MAX_SNAPSHOT_COIN_GAIN := 300
const MAX_SNAPSHOT_ITEM_GAIN := 8
const MAX_SNAPSHOT_AFFECTION_GAIN := 5
const MAX_DISPLAY_NAME_LEN := 16
const FALLBACK_DISPLAY_NAME := "旅人"
const NAME_SUFFIX_LIMIT := 99

signal mode_changed(new_mode: int)
signal connected_to_server_ok(welcome_payload: Dictionary)
signal connection_failed(reason: String)
signal disconnected_from_server(reason: String)
signal online_count_changed(count: int)

signal remote_peer_joined(peer_id: int, peer_state: Dictionary)
signal remote_peer_updated(peer_id: int, state: Dictionary)
signal remote_peer_left(peer_id: int)
signal remote_peer_tool_swung(peer_id: int, tool_id: String, facing: Vector2)
signal remote_peer_appearance_changed(peer_id: int, gender: String, outfit: String, hair: String)
signal chat_message_received(sender_peer_id: int, sender_name: String, text: String, zone_key: String)
signal sleep_votes_changed(ready_count: int, total_online: int)

signal farm_plot_synced(plot_id: String, plot_dict: Dictionary)
signal gather_cooldown_synced(node_id: String, cooldown_sec: float)
signal flower_picked_synced(flower_id: String)
signal chest_opened_synced(chest_id: String)
signal machine_added_synced(record: Dictionary)
signal machine_updated_synced(uid: String, record: Dictionary)
signal bundle_completed_synced(bundle_id: String, submitter_name: String)
signal mine_floor_synced(floor_num: int, floor_state: Dictionary)
signal mine_rock_broken_synced(floor_num: int, rock_id: String, ladder_pos: Vector2)
signal mine_slime_killed_synced(floor_num: int, slime_idx: int)
signal mp_day_started_synced(personal_report: Dictionary)

var mode: int = NetMode.SINGLEPLAYER
var server_port: int = DEFAULT_PORT
var server_max_players: int = DEFAULT_MAX_PLAYERS
var server_password: String = ""
var server_save_dir: String = "user://mp_world"

# Client connection state
var client_host: String = DEFAULT_HOST
var client_port: int = DEFAULT_PORT
var client_password: String = ""
var client_profile: Dictionary = {}
var client_identity: Dictionary = {}
var client_connected: bool = false
var client_welcome_received: bool = false
var current_zone_key: String = ""
var remote_peers_in_zone: Dictionary = {} # peer_id -> Dictionary
var sleep_ready_count: int = 0
var sleep_total_online: int = 0
var local_sleep_ready: bool = false
var online_player_count: int = 0
var _last_client_chat_ms: int = 0
var pending_join_notice: String = ""
# Why the last session ended, shown in the lobby the next time it opens.
var pending_lobby_notice: String = ""

# Server authoritative state
var peers_by_id: Dictionary = {}          # peer_id -> PlayerRecord Dictionary
var peer_by_uid: Dictionary = {}          # player_uid -> peer_id
var name_owner: Dictionary = {}           # display_name.to_lower() -> player_uid
var _grant_times: Dictionary = {}         # peer_id -> Array[int] msec of recent grants
var _last_state_ms: Dictionary = {}       # peer_id -> msec of the last accepted state packet
var _speed_warn_ms: Dictionary = {}       # peer_id -> msec of the last movement warning
var peer_zones: Dictionary = {}           # peer_id -> zone_key
var peer_live_state: Dictionary = {}      # peer_id -> {pos, dir_idx, anim_idx, state_bits}
var peer_last_chat_ms: Dictionary = {}    # peer_id -> int msec
var sleep_ready_peers: Dictionary = {}    # peer_id -> true
var mine_floors: Dictionary = {}          # floor_num -> {seed, broken_rocks: {}, ladder_pos: Vector2, dead_slimes: {}}
var _rejected_peers: Dictionary = {}      # peer_id -> true
var _alive_peers: Dictionary = {}         # peer_id -> true (transport-connected)
var _mine_rng := RandomNumberGenerator.new()
var _server_cli_config: Dictionary = {}


func _init() -> void:
	# Runs while autoloads are being added, i.e. BEFORE the engine instantiates
	# the configured main scene. Swapping it here keeps the 2C2G server from
	# ever loading the title screen, its shaders, particles or textures.
	var early := _parse_cli_args()
	if bool(early.get("dedicated_server", false)):
		_server_cli_config = early
		ProjectSettings.set_setting("application/run/main_scene", DEDICATED_SCENE_PATH)


func _ready() -> void:
	_mine_rng.randomize()
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

	var cli := _parse_cli_args()
	if bool(cli.get("dedicated_server", false)):
		_server_cli_config = cli
		call_deferred("_boot_dedicated_server_scene")

func _parse_cli_args() -> Dictionary:
	var cfg := {
		"dedicated_server": OS.has_feature("dedicated_server"),
		"port": DEFAULT_PORT,
		"max_players": DEFAULT_MAX_PLAYERS,
		"password": "",
		"save_dir": "user://mp_world",
	}
	var all_args: PackedStringArray = PackedStringArray()
	for a in OS.get_cmdline_args():
		all_args.append(a)
	for a in OS.get_cmdline_user_args():
		all_args.append(a)
	var i := 0
	while i < all_args.size():
		var arg := str(all_args[i])
		if arg == "--dedicated-server":
			cfg["dedicated_server"] = true
		elif arg.begins_with("--port="):
			cfg["port"] = clampi(int(arg.substr(7)), 1024, 65535)
		elif arg == "--port" and i + 1 < all_args.size():
			i += 1
			cfg["port"] = clampi(int(all_args[i]), 1024, 65535)
		elif arg.begins_with("--max-players="):
			cfg["max_players"] = clampi(int(arg.substr(14)), 1, 64)
		elif arg == "--max-players" and i + 1 < all_args.size():
			i += 1
			cfg["max_players"] = clampi(int(all_args[i]), 1, 64)
		elif arg.begins_with("--password="):
			cfg["password"] = arg.substr(11)
		elif arg == "--password" and i + 1 < all_args.size():
			i += 1
			cfg["password"] = str(all_args[i])
		elif arg.begins_with("--save-dir="):
			cfg["save_dir"] = arg.substr(11)
		elif arg == "--save-dir" and i + 1 < all_args.size():
			i += 1
			cfg["save_dir"] = str(all_args[i])
		i += 1
	return cfg


func _boot_dedicated_server_scene() -> void:
	var err := start_dedicated_server(
		int(_server_cli_config.get("port", DEFAULT_PORT)),
		int(_server_cli_config.get("max_players", DEFAULT_MAX_PLAYERS)),
		str(_server_cli_config.get("password", "")),
		str(_server_cli_config.get("save_dir", "user://mp_world"))
	)
	if err != OK:
		push_error("NetworkManager: failed to start dedicated server (err=%d)" % err)
		get_tree().quit(1)
		return
	var cur := get_tree().current_scene
	if cur == null or cur.scene_file_path != DEDICATED_SCENE_PATH:
		get_tree().change_scene_to_file(DEDICATED_SCENE_PATH)


# ---------------------------------------------------------------------------
# Public mode & query helpers
# ---------------------------------------------------------------------------

func is_multiplayer() -> bool:
	return mode != NetMode.SINGLEPLAYER


func is_server_authority() -> bool:
	return mode != NetMode.CLIENT


func is_dedicated_server() -> bool:
	return mode == NetMode.DEDICATED_SERVER


func is_client() -> bool:
	return mode == NetMode.CLIENT


func local_peer_id() -> int:
	if mode == NetMode.SINGLEPLAYER:
		return 1
	return multiplayer.get_unique_id()


func get_online_player_count() -> int:
	if mode == NetMode.DEDICATED_SERVER:
		return peers_by_id.size()
	if mode == NetMode.CLIENT:
		return online_player_count
	return 1


func get_zone_key(scene_id: String, floor_num: int = -1) -> String:
	if scene_id == "mine":
		var fl := floor_num if floor_num > 0 else maxi(1, GameState.mine_floor)
		return "mine:%d" % fl
	return scene_id


# ---------------------------------------------------------------------------
# Client identity & config persistence
# ---------------------------------------------------------------------------

func _random_hex(byte_count: int) -> String:
	var crypto := Crypto.new()
	var bytes := crypto.generate_random_bytes(byte_count)
	return bytes.hex_encode()


# Returns the local identity plus a cache of what the server last said this
# player looks like. `legacy` marks files written before that cache existed: the
# server state is unknown for them, so the client must not push defaults over it.
func get_or_create_identity(override_path: String = IDENTITY_PATH) -> Dictionary:
	if FileAccess.file_exists(override_path):
		var f := FileAccess.open(override_path, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			f.close()
			if typeof(parsed) == TYPE_DICTIONARY:
				var d := parsed as Dictionary
				var uid := str(d.get("player_uid", "")).strip_edges()
				var tok := str(d.get("auth_token", "")).strip_edges()
				if uid.length() >= 8 and tok.length() >= 16:
					return {
						"player_uid": uid,
						"auth_token": tok,
						"display_name": str(d.get("display_name", "")).strip_edges(),
						"display_gender": str(d.get("display_gender", "")),
						"display_outfit_style": str(d.get("display_outfit_style", "")),
						"display_hair_style": str(d.get("display_hair_style", "")),
						"legacy": not d.has("display_name"),
					}
	var fresh := {
		"player_uid": _random_hex(16),
		"auth_token": _random_hex(32),
		"display_name": "",
		"display_gender": "",
		"display_outfit_style": "",
		"display_hair_style": "",
	}
	var wf := FileAccess.open(override_path, FileAccess.WRITE)
	if wf != null:
		wf.store_string(JSON.stringify(fresh, "\t"))
		wf.close()
	fresh["legacy"] = false
	return fresh


# Remembers what the server actually accepted (name may carry a "#2" suffix and
# the appearance is authoritative), so reconnecting sends nothing and changes
# nothing unless the player edits the lobby form.
func set_identity_profile(display_name: String, gender: String, outfit_style: String, hair_style: String, override_path: String = IDENTITY_PATH) -> void:
	var ident := get_or_create_identity(override_path)
	ident.erase("legacy")
	ident["display_name"] = display_name.strip_edges()
	ident["display_gender"] = gender
	ident["display_outfit_style"] = outfit_style
	ident["display_hair_style"] = hair_style
	var f := FileAccess.open(override_path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(ident, "\t"))
	f.close()


func load_client_connect_prefs() -> Dictionary:
	var cfg := ConfigFile.new()
	if cfg.load(CLIENT_CFG_PATH) != OK:
		return {"host": DEFAULT_HOST, "port": DEFAULT_PORT, "password": ""}
	return {
		"host": str(cfg.get_value("connection", "host", DEFAULT_HOST)),
		"port": int(cfg.get_value("connection", "port", DEFAULT_PORT)),
		"password": str(cfg.get_value("connection", "password", "")),
	}


func save_client_connect_prefs(host: String, port: int, password: String) -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("connection", "host", host)
	cfg.set_value("connection", "port", port)
	cfg.set_value("connection", "password", password)
	cfg.save(CLIENT_CFG_PATH)


# ---------------------------------------------------------------------------
# Dedicated Server start / stop / save
# ---------------------------------------------------------------------------

func start_dedicated_server(port: int = DEFAULT_PORT, max_players: int = DEFAULT_MAX_PLAYERS, password: String = "", save_dir: String = "user://mp_world") -> Error:
	if mode != NetMode.SINGLEPLAYER:
		disconnect_from_server()

	server_port = clampi(port, 1024, 65535)
	server_max_players = clampi(max_players, 1, 64)
	server_password = password
	server_save_dir = save_dir

	# Initialize world state from disk if present, else fresh world
	GameState.reset_new_game("Server", "boy", "spring", "sunny", false)
	if SaveManager.load_mp_world(server_save_dir):
		print("[Server] Loaded existing world from %s (Year %d %s Day %d)" % [
			server_save_dir, GameState.current_year, GameState.current_season, GameState.current_day
		])
	else:
		SaveManager.save_mp_world(server_save_dir)
		print("[Server] Created new world at %s" % server_save_dir)

	_rebuild_name_index()

	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_server(server_port, server_max_players + SERVER_SLOT_HEADROOM)
	if err != OK:
		push_error("[Server] ENet create_server failed on UDP %d (err=%d)" % [server_port, err])
		return err

	multiplayer.multiplayer_peer = peer
	mode = NetMode.DEDICATED_SERVER
	# Headless Godot otherwise spins the main loop as fast as the CPU allows,
	# which on a 2C2G box burns a full core for no reason. 60 Hz is plenty for
	# a 15 Hz state relay and keeps idle CPU near zero.
	Engine.max_fps = 60
	peers_by_id.clear()
	peer_by_uid.clear()
	peer_zones.clear()
	peer_live_state.clear()
	peer_last_chat_ms.clear()
	sleep_ready_peers.clear()
	mine_floors.clear()
	_rejected_peers.clear()
	_alive_peers.clear()
	mode_changed.emit(mode)
	print("[Server] Cozy Zone Dedicated Server listening on UDP %d (max=%d, password=%s)" % [
		server_port, server_max_players, "yes" if not server_password.is_empty() else "no"
	])
	return OK


func save_all_server_state() -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	SaveManager.save_mp_world(server_save_dir)
	for pid in peers_by_id.keys():
		var rec: Dictionary = peers_by_id[pid]
		_sync_live_pos_into_record(int(pid), rec)
		SaveManager.save_mp_player(server_save_dir, rec)


func _sync_live_pos_into_record(peer_id: int, rec: Dictionary) -> void:
	if peer_live_state.has(peer_id):
		var live: Dictionary = peer_live_state[peer_id]
		var pos: Vector2 = live.get("pos", Vector2.ZERO)
		rec["player_pos"] = {"x": pos.x, "y": pos.y}
		rec["use_saved_pos"] = true



func _sanitize_display_name(raw: String) -> String:
	var cleaned := raw.replace("\n", " ").replace("\r", " ").replace("\t", " ").replace("#", "")
	cleaned = cleaned.strip_edges()
	if cleaned.length() > MAX_DISPLAY_NAME_LEN:
		cleaned = cleaned.substr(0, MAX_DISPLAY_NAME_LEN)
	if cleaned.is_empty():
		return FALLBACK_DISPLAY_NAME
	return cleaned


func _release_name_for_uid(uid: String) -> void:
	for key in name_owner.keys():
		if str(name_owner[key]) == uid:
			name_owner.erase(key)


# Reserves `candidate` for `uid`; false when another player already owns it.
func _claim_name(candidate: String, uid: String) -> bool:
	var key := candidate.to_lower()
	var owner := str(name_owner.get(key, ""))
	if not owner.is_empty() and owner != uid:
		return false
	name_owner[key] = uid
	return true


# Guarantees a display name maps to exactly one uid. Never rejects: on a clash
# the newcomer gets "#2", "#3", ... so joining a friend's server always works.
# Suffixes are fitted inside MAX_DISPLAY_NAME_LEN by trimming the base, so the
# final name still matches the lobby field's max_length.
func _allocate_unique_name(desired: String, uid: String) -> Dictionary:
	_release_name_for_uid(uid)
	var base := desired.substr(0, MAX_DISPLAY_NAME_LEN)
	if _claim_name(base, uid):
		return {"name": base, "collided": false}
	for i in range(2, NAME_SUFFIX_LIMIT + 1):
		var suffix := "#%d" % i
		var cand := base.substr(0, MAX_DISPLAY_NAME_LEN - suffix.length()) + suffix
		if _claim_name(cand, uid):
			return {"name": cand, "collided": true}
	# ~100 players sharing one base name: fall back to the uid rather than ever
	# handing out a name another player already owns.
	var tag := "#" + uid.substr(0, mini(8, uid.length()))
	var head := base.substr(0, maxi(1, MAX_DISPLAY_NAME_LEN - tag.length()))
	var probe := ""
	var n := 2
	while not _claim_name(head + tag + probe, uid):
		probe = str(n)
		n += 1
	return {"name": head + tag + probe, "collided": true}


# Offline profiles keep their name reserved so a stranger cannot impersonate a
# friend who is currently logged out.
func _rebuild_name_index() -> void:
	name_owner.clear()
	for uid in SaveManager.list_mp_player_uids(server_save_dir):
		var rec := SaveManager.load_mp_player(server_save_dir, uid)
		if rec.is_empty():
			continue
		# Stored names are already final (they may legitimately end in "#2"), so
		# they are indexed verbatim instead of going through _sanitize_display_name.
		var stored_name := str(rec.get("player_name", "")).strip_edges()
		if stored_name.is_empty():
			stored_name = FALLBACK_DISPLAY_NAME
		var key := stored_name.to_lower()
		if name_owner.has(key):
			continue
		name_owner[key] = uid


func stop_dedicated_server() -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	save_all_server_state()
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
	peers_by_id.clear()
	peer_by_uid.clear()
	peer_zones.clear()
	peer_live_state.clear()
	peer_last_chat_ms.clear()
	sleep_ready_peers.clear()
	mine_floors.clear()
	_rejected_peers.clear()
	name_owner.clear()
	_grant_times.clear()
	_last_state_ms.clear()
	_speed_warn_ms.clear()
	_alive_peers.clear()
	mode = NetMode.SINGLEPLAYER
	Engine.max_fps = 0
	mode_changed.emit(mode)


# ---------------------------------------------------------------------------
# Client connect / disconnect
# ---------------------------------------------------------------------------

func connect_to_server(host: String, port: int, password: String, profile: Dictionary, identity_override: Dictionary = {}) -> Error:
	if mode != NetMode.SINGLEPLAYER:
		disconnect_from_server()

	client_host = host.strip_edges()
	if client_host.is_empty():
		client_host = DEFAULT_HOST
	client_port = clampi(port, 1, 65535)
	client_password = password
	client_profile = profile.duplicate(true)
	client_identity = identity_override.duplicate(true) if not identity_override.is_empty() else get_or_create_identity()
	client_connected = false
	client_welcome_received = false
	remote_peers_in_zone.clear()
	sleep_ready_count = 0
	sleep_total_online = 0
	local_sleep_ready = false
	online_player_count = 0
	current_zone_key = ""

	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_client(client_host, client_port)
	if err != OK:
		connection_failed.emit("无法创建网络连接（错误码 %d）" % err)
		return err

	multiplayer.multiplayer_peer = peer
	mode = NetMode.CLIENT
	mode_changed.emit(mode)
	return OK


func disconnect_from_server(reason: String = "") -> void:
	var was_mode := mode
	if was_mode == NetMode.DEDICATED_SERVER:
		stop_dedicated_server()
		return
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
	mode = NetMode.SINGLEPLAYER
	client_connected = false
	client_welcome_received = false
	remote_peers_in_zone.clear()
	sleep_ready_count = 0
	sleep_total_online = 0
	local_sleep_ready = false
	online_player_count = 0
	current_zone_key = ""
	pending_join_notice = ""
	pending_lobby_notice = ""
	if was_mode != NetMode.SINGLEPLAYER:
		mode_changed.emit(mode)
		if not reason.is_empty():
			disconnected_from_server.emit(reason)


# ---------------------------------------------------------------------------
# ENet MultiplayerAPI signal callbacks
# ---------------------------------------------------------------------------

func _on_peer_connected(peer_id: int) -> void:
	if mode == NetMode.DEDICATED_SERVER:
		_alive_peers[peer_id] = true
		print("[Server] Peer %d transport connected, awaiting handshake" % peer_id)


func _on_peer_disconnected(peer_id: int) -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	_alive_peers.erase(peer_id)
	_rejected_peers.erase(peer_id)
	peer_last_chat_ms.erase(peer_id)
	_last_state_ms.erase(peer_id)
	_speed_warn_ms.erase(peer_id)
	var peer_prefix := "%d:" % peer_id
	for bucket_key in _grant_times.keys():
		if str(bucket_key).begins_with(peer_prefix):
			_grant_times.erase(bucket_key)
	var was_registered := peers_by_id.has(peer_id)
	if was_registered:
		var rec: Dictionary = peers_by_id[peer_id]
		var uid := str(rec.get("player_uid", ""))
		var old_zone := str(peer_zones.get(peer_id, ""))
		_sync_live_pos_into_record(peer_id, rec)
		SaveManager.save_mp_player(server_save_dir, rec)
		peers_by_id.erase(peer_id)
		if int(peer_by_uid.get(uid, -1)) == peer_id:
			peer_by_uid.erase(uid)
		peer_zones.erase(peer_id)
		peer_live_state.erase(peer_id)
		sleep_ready_peers.erase(peer_id)
		if not old_zone.is_empty():
			_broadcast_zone_peer_left(old_zone, peer_id)
		_broadcast_online_count()
		_broadcast_sleep_votes()
		_check_sleep_vote_barrier()
		print("[Server] Peer %d (%s) disconnected & saved (online=%d)" % [
			peer_id, str(rec.get("player_name", "?")), peers_by_id.size()
		])


func _on_connected_to_server() -> void:
	if mode != NetMode.CLIENT:
		return
	client_connected = true
	rpc_hello.rpc_id(
		1,
		PROTOCOL_VERSION,
		client_password,
		str(client_identity.get("player_uid", "")),
		str(client_identity.get("auth_token", "")),
		client_profile
	)


func _on_connection_failed() -> void:
	if mode != NetMode.CLIENT:
		return
	disconnect_from_server()
	connection_failed.emit("连接服务器超时或地址不可达")


func _on_server_disconnected() -> void:
	if mode != NetMode.CLIENT:
		return
	var had_welcome := client_welcome_received
	disconnect_from_server()
	if had_welcome:
		disconnected_from_server.emit("与服务器断开连接")
	else:
		connection_failed.emit("服务器拒绝连接或已断开")


# ---------------------------------------------------------------------------
# Handshake RPCs
# ---------------------------------------------------------------------------

func _schedule_disconnect_peer(peer_id: int) -> void:
	_rejected_peers[peer_id] = true
	var tree := get_tree()
	if tree == null:
		return
	await tree.create_timer(0.15).timeout
	if mode == NetMode.DEDICATED_SERVER and multiplayer.multiplayer_peer != null:
		if multiplayer.multiplayer_peer is ENetMultiplayerPeer:
			var enet := multiplayer.multiplayer_peer as ENetMultiplayerPeer
			if enet.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
				enet.disconnect_peer(peer_id, true)


# Sliding-window limit for reward RPCs (gather / chest / rock / slime).
func _allow_grant(peer_id: int, what: String, limit: int = MAX_GRANTS_PER_WINDOW) -> bool:
	var now := Time.get_ticks_msec()
	var window_ms := int(GRANT_WINDOW_SEC * 1000.0)
	var bucket := "%d:%s" % [peer_id, what]
	var stamps: Array = _grant_times.get(bucket, [])
	var kept: Array = []
	for raw in stamps:
		if now - int(raw) < window_ms:
			kept.append(int(raw))
	if kept.size() >= limit:
		_grant_times[bucket] = kept
		print("[Server] Reward rate limit hit by peer %d (%s)" % [peer_id, what])
		return false
	kept.append(now)
	_grant_times[bucket] = kept
	return true


@rpc("any_peer", "reliable")
func rpc_hello(protocol_version: int, password: String, player_uid: String, auth_token: String, profile: Dictionary) -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if protocol_version != PROTOCOL_VERSION:
		rpc_reject.rpc_id(sender_id, "协议版本不匹配（服务端 v%d，客户端 v%d）" % [PROTOCOL_VERSION, protocol_version])
		_schedule_disconnect_peer(sender_id)
		return
	if not server_password.is_empty() and password != server_password:
		rpc_reject.rpc_id(sender_id, "房间口令错误")
		_schedule_disconnect_peer(sender_id)
		return
	var clean_uid := player_uid.strip_edges()
	var clean_token := auth_token.strip_edges()
	# Bounds keep a malformed client from minting 400-char filenames under players/.
	if clean_uid.length() < 8 or clean_uid.length() > 64 or clean_token.length() < 16 or clean_token.length() > 128:
		rpc_reject.rpc_id(sender_id, "玩家身份凭证无效")
		_schedule_disconnect_peer(sender_id)
		return

	# Duplicate login protection (顶号保护): gracefully save & kick old peer
	if peer_by_uid.has(clean_uid):
		var old_pid := int(peer_by_uid[clean_uid])
		if old_pid != sender_id and peers_by_id.has(old_pid):
			var old_rec: Dictionary = peers_by_id[old_pid]
			_sync_live_pos_into_record(old_pid, old_rec)
			SaveManager.save_mp_player(server_save_dir, old_rec)
			var old_zone := str(peer_zones.get(old_pid, ""))
			peers_by_id.erase(old_pid)
			peer_zones.erase(old_pid)
			peer_live_state.erase(old_pid)
			sleep_ready_peers.erase(old_pid)
			if not old_zone.is_empty():
				_broadcast_zone_peer_left(old_zone, old_pid)
			rpc_reject.rpc_id(old_pid, "账号已在其他设备登录")
			_schedule_disconnect_peer(old_pid)

	# Full server: answer immediately with a reason. The transport allowed this
	# peer in via SERVER_SLOT_HEADROOM, so a returning player (already kicked
	# above, freeing a seat) still gets in.
	if peers_by_id.size() >= server_max_players:
		rpc_reject.rpc_id(sender_id, "服务器已满（%d/%d），请稍后再试" % [peers_by_id.size(), server_max_players])
		_schedule_disconnect_peer(sender_id)
		return

	# Load or create PlayerRecord
	var record := SaveManager.load_mp_player(server_save_dir, clean_uid)
	var profile_changed := false
	if record.is_empty():
		record = SaveManager.create_default_player_record(clean_uid, clean_token, profile)
		record["player_name"] = _sanitize_display_name(str(record.get("player_name", "")))
		SaveManager.save_mp_player(server_save_dir, record)
	else:
		var stored_token := str(record.get("auth_token", ""))
		if not stored_token.is_empty() and stored_token != clean_token:
			rpc_reject.rpc_id(sender_id, "身份令牌校验失败，无法使用此存档")
			_schedule_disconnect_peer(sender_id)
			return
		# Allow updating display name/appearance from login form if provided explicitly
		if profile.has("update_profile") and bool(profile["update_profile"]):
			var stored_display_name := str(record.get("player_name", "")).strip_edges()
			var req_name := str(profile.get("player_name", "")).strip_edges()
			# Re-sending the name the record already has is a no-op: sanitizing it
			# would turn a legitimate "小明#2" back into "小明2".
			if not req_name.is_empty() and req_name != stored_display_name:
				var sanitized_name := _sanitize_display_name(req_name)
				if sanitized_name != stored_display_name:
					record["player_name"] = sanitized_name
					profile_changed = true
			if profile.has("player_gender"):
				var g := "girl" if str(profile["player_gender"]) == "girl" else "boy"
				if g != str(record.get("player_gender", "")):
					record["player_gender"] = g
					profile_changed = true
			if profile.has("player_outfit_style"):
				var o := "sunnyside" if str(profile["player_outfit_style"]) == "sunnyside" else "classic"
				if o != str(record.get("player_outfit_style", "")):
					record["player_outfit_style"] = o
					profile_changed = true
			if profile.has("player_hair_style"):
				var h := str(profile["player_hair_style"])
				if h in GameState.SUNNYSIDE_HAIRS and h != str(record.get("player_hair_style", "")):
					record["player_hair_style"] = h
					profile_changed = true

	# Display names are unique across the whole save dir: a clash yields "#2",
	# "#3", ... and the adjusted name is persisted immediately so a crash still
	# rebuilds a correct index from players/*.json. A stored name is final as-is
	# (it may legitimately end in "#2"), so it is never re-sanitized here.
	var stored_name := str(record.get("player_name", ""))
	var requested_name := stored_name.strip_edges()
	var desired_name := requested_name if not requested_name.is_empty() else FALLBACK_DISPLAY_NAME
	var alloc := _allocate_unique_name(desired_name, clean_uid)
	var final_name := str(alloc["name"])
	var name_collided := bool(alloc["collided"])
	if final_name != stored_name:
		profile_changed = true
	record["player_name"] = final_name
	if profile_changed:
		# A look change alone must survive a crash too, not just the next clean
		# shutdown or the 5-minute flush.
		SaveManager.save_mp_player(server_save_dir, record)

	peers_by_id[sender_id] = record
	peer_by_uid[clean_uid] = sender_id
	var init_scene := str(record.get("current_scene_id", "cottage_yard"))
	if not SceneManager.SCENES.has(init_scene):
		init_scene = "cottage_yard"
		record["current_scene_id"] = init_scene
	if init_scene == "mine":
		# Same one-ladder-at-a-time rule as rpc_enter_zone: a record that claims a
		# deeper floor than this world has reached (world reset, hand-edited save)
		# is pulled back instead of spawning into a non-existent zone.
		var rec_floor := clampi(int(record.get("mine_floor", 1)), 1, MAX_MINE_FLOOR_NUM)
		var allowed_floor := mini(rec_floor, GameState.mine_deepest + 1)
		if allowed_floor != rec_floor:
			record["mine_floor"] = allowed_floor
			profile_changed = true
	var init_zone := get_zone_key(init_scene, int(record.get("mine_floor", 1)))
	peer_zones[sender_id] = init_zone
	var pd: Dictionary = record.get("player_pos", {"x": 240.0, "y": 190.0})
	var init_pos := Vector2(float(pd.get("x", 240.0)), float(pd.get("y", 190.0)))
	peer_live_state[sender_id] = {
		"pos": init_pos,
		"dir_idx": 0,
		"anim_idx": 0,
		"state_bits": 0,
	}

	var welcome := {
		"peer_id": sender_id,
		"world": SaveManager.serialize_world_state(),
		"player": record.duplicate(true),
		"zone_key": init_zone,
		"zone_peers": _collect_zone_peers_snapshot(init_zone, sender_id),
		"online_count": peers_by_id.size(),
		"sleep_ready": sleep_ready_peers.size(),
		"name_collided": name_collided,
		"name_adjusted_from": requested_name if final_name != requested_name else "",
	}
	if init_scene == "mine":
		var fl := int(record.get("mine_floor", 1))
		welcome["mine_floor_state"] = _get_or_create_mine_floor(fl)

	rpc_welcome.rpc_id(sender_id, welcome)
	_broadcast_zone_peer_joined(init_zone, sender_id)
	_broadcast_online_count()
	_broadcast_sleep_votes()
	print("[Server] Player '%s' (uid=%s, peer=%d) joined zone %s (online=%d)" % [
		str(record["player_name"]), clean_uid.substr(0, 8), sender_id, init_zone, peers_by_id.size()
	])


@rpc("authority", "reliable")
func rpc_reject(reason: String) -> void:
	if mode != NetMode.CLIENT:
		return
	var was_welcomed := client_welcome_received
	disconnect_from_server()
	if was_welcomed:
		disconnected_from_server.emit(reason)
	else:
		connection_failed.emit(reason)


@rpc("authority", "reliable")
func rpc_welcome(welcome: Dictionary) -> void:
	if mode != NetMode.CLIENT:
		return
	client_welcome_received = true
	var world_data: Dictionary = welcome.get("world", {})
	var player_data: Dictionary = welcome.get("player", {})
	SaveManager.apply_world_state(world_data, true)
	SaveManager.apply_player_record_to_local(player_data, true)
	current_zone_key = str(welcome.get("zone_key", get_zone_key(GameState.current_scene_id, GameState.mine_floor)))
	online_player_count = int(welcome.get("online_count", 1))
	sleep_ready_count = int(welcome.get("sleep_ready", 0))
	sleep_total_online = online_player_count
	remote_peers_in_zone.clear()
	var zp: Array = welcome.get("zone_peers", [])
	for raw in zp:
		if typeof(raw) == TYPE_DICTIONARY:
			var ps: Dictionary = raw
			var pid := int(ps.get("peer_id", -1))
			if pid > 0 and pid != local_peer_id():
				remote_peers_in_zone[pid] = ps
	online_count_changed.emit(online_player_count)
	sleep_votes_changed.emit(sleep_ready_count, sleep_total_online)
	if welcome.has("mine_floor_state"):
		mine_floor_synced.emit(GameState.mine_floor, welcome["mine_floor_state"])
	connected_to_server_ok.emit(welcome)


# ---------------------------------------------------------------------------
# Zone Interest Management & 15 Hz Player State Sync
# ---------------------------------------------------------------------------

func _build_avatar_state(peer_id: int) -> Dictionary:
	var rec: Dictionary = peers_by_id.get(peer_id, {})
	var live: Dictionary = peer_live_state.get(peer_id, {})
	return {
		"peer_id": peer_id,
		"player_name": str(rec.get("player_name", "旅人")),
		"player_gender": str(rec.get("player_gender", "boy")),
		"player_outfit_style": str(rec.get("player_outfit_style", "classic")),
		"player_hair_style": str(rec.get("player_hair_style", "curlyhair")),
		"pos": live.get("pos", Vector2(240.0, 190.0)),
		"dir_idx": int(live.get("dir_idx", 0)),
		"anim_idx": int(live.get("anim_idx", 0)),
		"state_bits": int(live.get("state_bits", 0)),
	}


func _collect_zone_peers_snapshot(zone_key: String, exclude_peer_id: int) -> Array:
	var out: Array = []
	for pid in peer_zones.keys():
		if int(pid) == exclude_peer_id:
			continue
		if str(peer_zones[pid]) == zone_key and peers_by_id.has(pid):
			out.append(_build_avatar_state(int(pid)))
	return out


func _broadcast_zone_peer_joined(zone_key: String, joined_peer_id: int) -> void:
	var avatar := _build_avatar_state(joined_peer_id)
	var alive := _alive_peer_set()
	for pid in peer_zones.keys():
		if int(pid) != joined_peer_id and str(peer_zones[pid]) == zone_key and alive.has(int(pid)):
			rpc_peer_joined.rpc_id(int(pid), joined_peer_id, avatar)


func _alive_peer_set() -> Dictionary:
	return _alive_peers


func _broadcast_zone_peer_left(zone_key: String, left_peer_id: int) -> void:
	var alive := _alive_peer_set()
	for pid in peer_zones.keys():
		if int(pid) != left_peer_id and str(peer_zones[pid]) == zone_key and alive.has(int(pid)):
			rpc_peer_left.rpc_id(int(pid), left_peer_id)


func _broadcast_online_count() -> void:
	var count := peers_by_id.size()
	var alive := _alive_peer_set()
	for pid in peers_by_id.keys():
		if alive.has(int(pid)):
			rpc_sync_online_count.rpc_id(int(pid), count)


func notify_zone_entered(scene_id: String, spawn_pos: Vector2, floor_num: int = -1) -> void:
	if mode != NetMode.CLIENT or not client_welcome_received:
		return
	var zkey := get_zone_key(scene_id, floor_num)
	current_zone_key = zkey
	remote_peers_in_zone.clear()
	rpc_enter_zone.rpc_id(1, scene_id, zkey, spawn_pos, floor_num)


@rpc("any_peer", "reliable")
func rpc_enter_zone(scene_id: String, zone_key: String, spawn_pos: Vector2, floor_num: int = -1) -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if not peers_by_id.has(sender_id) or _rejected_peers.has(sender_id):
		return
	if not SceneManager.SCENES.has(scene_id):
		return
	var old_zone := str(peer_zones.get(sender_id, ""))
	var rec: Dictionary = peers_by_id[sender_id]
	rec["current_scene_id"] = scene_id
	rec["player_pos"] = {"x": spawn_pos.x, "y": spawn_pos.y}
	rec["use_saved_pos"] = true
	var mine_fl := -1
	if scene_id == "mine":
		# One ladder at a time: a floor may only be entered if it is at most one
		# below the deepest floor reached so far, which blocks "jump to 999".
		mine_fl = clampi(floor_num, 1, MAX_MINE_FLOOR_NUM)
		var allowed := mini(mine_fl, GameState.mine_deepest + 1)
		if allowed != mine_fl:
			print("[Server] Mine floor %d clamped to %d for peer %d" % [mine_fl, allowed, sender_id])
			mine_fl = allowed
			zone_key = get_zone_key("mine", mine_fl)
		rec["mine_floor"] = mine_fl
		if mine_fl > GameState.mine_deepest:
			GameState.mine_deepest = mine_fl
	var live: Dictionary = peer_live_state.get(sender_id, {})
	live["pos"] = spawn_pos
	peer_live_state[sender_id] = live
	# A zone change legitimately moves the player; restart the teleport baseline.
	_last_state_ms[sender_id] = Time.get_ticks_msec()

	if old_zone != zone_key and not old_zone.is_empty():
		_broadcast_zone_peer_left(old_zone, sender_id)
	peer_zones[sender_id] = zone_key
	var snapshot := _collect_zone_peers_snapshot(zone_key, sender_id)
	rpc_zone_snapshot.rpc_id(sender_id, zone_key, snapshot)
	_broadcast_zone_peer_joined(zone_key, sender_id)
	if scene_id == "mine" and mine_fl > 0:
		rpc_sync_mine_floor.rpc_id(sender_id, mine_fl, _get_or_create_mine_floor(mine_fl))


@rpc("authority", "reliable")
func rpc_zone_snapshot(zone_key: String, peers: Array) -> void:
	if mode != NetMode.CLIENT:
		return
	if zone_key != current_zone_key:
		current_zone_key = zone_key
	remote_peers_in_zone.clear()
	for raw in peers:
		if typeof(raw) == TYPE_DICTIONARY:
			var ps: Dictionary = raw
			var pid := int(ps.get("peer_id", -1))
			if pid > 0 and pid != local_peer_id():
				remote_peers_in_zone[pid] = ps
				remote_peer_joined.emit(pid, ps)


@rpc("authority", "reliable")
func rpc_peer_joined(peer_id: int, avatar_state: Dictionary) -> void:
	if mode != NetMode.CLIENT or peer_id == local_peer_id():
		return
	remote_peers_in_zone[peer_id] = avatar_state
	remote_peer_joined.emit(peer_id, avatar_state)


@rpc("authority", "reliable")
func rpc_peer_left(peer_id: int) -> void:
	if mode != NetMode.CLIENT:
		return
	remote_peers_in_zone.erase(peer_id)
	remote_peer_left.emit(peer_id)


@rpc("authority", "reliable")
func rpc_sync_online_count(count: int) -> void:
	if mode != NetMode.CLIENT:
		return
	online_player_count = count
	online_count_changed.emit(count)


func send_player_state(pos: Vector2, dir_idx: int, anim_idx: int, state_bits: int) -> void:
	if mode != NetMode.CLIENT or not client_welcome_received:
		return
	rpc_player_state.rpc_id(1, pos, dir_idx, anim_idx, state_bits)


@rpc("any_peer", "unreliable_ordered")
func rpc_player_state(pos: Vector2, dir_idx: int, anim_idx: int, state_bits: int) -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if not peers_by_id.has(sender_id) or _rejected_peers.has(sender_id):
		return
	# Teleport guard: keep the last trusted position when a packet jumps further
	# than any legitimate speed allows. Direction/animation still update, so the
	# peer keeps animating where the server believes it stands.
	var now_ms := Time.get_ticks_msec()
	var prev_ms := int(_last_state_ms.get(sender_id, 0))
	_last_state_ms[sender_id] = now_ms
	var prev_state: Dictionary = peer_live_state.get(sender_id, {})
	if not prev_state.is_empty() and prev_ms > 0:
		var prev_pos: Vector2 = prev_state.get("pos", pos)
		var dt := maxf(float(now_ms - prev_ms) / 1000.0, MOVE_CHECK_MIN_DT)
		var max_step := MAX_TRUSTED_SPEED * dt * MOVE_CHECK_SLACK
		var jumped := prev_pos.distance_to(pos)
		if jumped > max_step:
			if now_ms - int(_speed_warn_ms.get(sender_id, 0)) > 1000:
				_speed_warn_ms[sender_id] = now_ms
				print("[Server] Movement rejected for peer %d (%.0f px in %.2fs, limit %.0f)" % [sender_id, jumped, dt, max_step])
			pos = prev_pos
	peer_live_state[sender_id] = {
		"pos": pos,
		"dir_idx": dir_idx,
		"anim_idx": anim_idx,
		"state_bits": state_bits,
	}
	var zkey := str(peer_zones.get(sender_id, ""))
	if zkey.is_empty():
		return
	var alive := _alive_peer_set()
	for pid in peer_zones.keys():
		if int(pid) != sender_id and str(peer_zones[pid]) == zkey and alive.has(int(pid)):
			rpc_remote_player_state.rpc_id(int(pid), sender_id, pos, dir_idx, anim_idx, state_bits)


@rpc("authority", "unreliable_ordered")
func rpc_remote_player_state(peer_id: int, pos: Vector2, dir_idx: int, anim_idx: int, state_bits: int) -> void:
	if mode != NetMode.CLIENT or peer_id == local_peer_id():
		return
	if remote_peers_in_zone.has(peer_id):
		var st: Dictionary = remote_peers_in_zone[peer_id]
		st["pos"] = pos
		st["dir_idx"] = dir_idx
		st["anim_idx"] = anim_idx
		st["state_bits"] = state_bits
	remote_peer_updated.emit(peer_id, {
		"pos": pos,
		"dir_idx": dir_idx,
		"anim_idx": anim_idx,
		"state_bits": state_bits,
	})


func send_tool_swing(tool_id: String, facing: Vector2) -> void:
	if mode != NetMode.CLIENT or not client_welcome_received:
		return
	rpc_tool_swing.rpc_id(1, tool_id, facing)


@rpc("any_peer", "unreliable")
func rpc_tool_swing(tool_id: String, facing: Vector2) -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if not peers_by_id.has(sender_id):
		return
	var zkey := str(peer_zones.get(sender_id, ""))
	for pid in peer_zones.keys():
		if int(pid) != sender_id and str(peer_zones[pid]) == zkey:
			rpc_remote_tool_swing.rpc_id(int(pid), sender_id, tool_id, facing)


@rpc("authority", "unreliable")
func rpc_remote_tool_swing(peer_id: int, tool_id: String, facing: Vector2) -> void:
	if mode != NetMode.CLIENT or peer_id == local_peer_id():
		return
	remote_peer_tool_swung.emit(peer_id, tool_id, facing)


func send_appearance_change(gender: String, outfit: String, hair: String) -> void:
	if mode != NetMode.CLIENT or not client_welcome_received:
		return
	rpc_change_appearance.rpc_id(1, gender, outfit, hair)


@rpc("any_peer", "reliable")
func rpc_change_appearance(gender: String, outfit: String, hair: String) -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if not peers_by_id.has(sender_id):
		return
	var rec: Dictionary = peers_by_id[sender_id]
	var g := "girl" if gender == "girl" else "boy"
	var o := "sunnyside" if outfit == "sunnyside" else "classic"
	var h := hair if (hair in GameState.SUNNYSIDE_HAIRS) else str(rec.get("player_hair_style", "curlyhair"))
	rec["player_gender"] = g
	rec["player_outfit_style"] = o
	rec["player_hair_style"] = h
	var zkey := str(peer_zones.get(sender_id, ""))
	for pid in peer_zones.keys():
		if int(pid) != sender_id and str(peer_zones[pid]) == zkey:
			rpc_peer_appearance.rpc_id(int(pid), sender_id, g, o, h)


@rpc("authority", "reliable")
func rpc_peer_appearance(peer_id: int, gender: String, outfit: String, hair: String) -> void:
	if mode != NetMode.CLIENT or peer_id == local_peer_id():
		return
	if remote_peers_in_zone.has(peer_id):
		var st: Dictionary = remote_peers_in_zone[peer_id]
		st["player_gender"] = gender
		st["player_outfit_style"] = outfit
		st["player_hair_style"] = hair
	remote_peer_appearance_changed.emit(peer_id, gender, outfit, hair)


# ---------------------------------------------------------------------------
# Chat RPCs (120-char limit + 0.5s rate limit)
# ---------------------------------------------------------------------------

func send_chat_message(raw_text: String) -> bool:
	if mode != NetMode.CLIENT or not client_welcome_received:
		return false
	var text := raw_text.strip_edges()
	if text.is_empty():
		return false
	if text.length() > MAX_CHAT_LEN:
		text = text.substr(0, MAX_CHAT_LEN)
	var now_ms := Time.get_ticks_msec()
	if now_ms - _last_client_chat_ms < int(CHAT_COOLDOWN_SEC * 1000.0):
		return false
	_last_client_chat_ms = now_ms
	rpc_send_chat.rpc_id(1, text)
	return true


@rpc("any_peer", "reliable")
func rpc_send_chat(raw_text: String) -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if not peers_by_id.has(sender_id):
		return
	var now_ms := Time.get_ticks_msec()
	var prev_ms := int(peer_last_chat_ms.get(sender_id, 0))
	if now_ms - prev_ms < int(CHAT_COOLDOWN_SEC * 1000.0):
		return
	var text := raw_text.strip_edges()
	if text.is_empty():
		return
	if text.length() > MAX_CHAT_LEN:
		text = text.substr(0, MAX_CHAT_LEN)
	peer_last_chat_ms[sender_id] = now_ms
	var sender_name := str(peers_by_id[sender_id].get("player_name", "旅人"))
	var zkey := str(peer_zones.get(sender_id, ""))
	for pid in peers_by_id.keys():
		rpc_chat_broadcast.rpc_id(int(pid), sender_id, sender_name, text, zkey)


@rpc("authority", "reliable")
func rpc_chat_broadcast(sender_peer_id: int, sender_name: String, text: String, zone_key: String) -> void:
	if mode != NetMode.CLIENT:
		return
	chat_message_received.emit(sender_peer_id, sender_name, text, zone_key)


# ---------------------------------------------------------------------------
# Authoritative Clock Sync
# ---------------------------------------------------------------------------

func broadcast_server_clock(clock_minutes: int) -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	for pid in peers_by_id.keys():
		rpc_sync_clock.rpc_id(int(pid), clock_minutes)


@rpc("authority", "unreliable_ordered")
func rpc_sync_clock(clock_minutes: int) -> void:
	if mode != NetMode.CLIENT:
		return
	var clamped := clampi(clock_minutes, GameState.CLOCK_START_MINUTES, GameState.CLOCK_END_MINUTES)
	if GameState.clock_minutes != clamped:
		GameState.clock_minutes = clamped
		GameState.clock_changed.emit(clamped)


# ---------------------------------------------------------------------------
# Server-side PlayerRecord helpers & delta sync
# ---------------------------------------------------------------------------

func _rec_get_item(rec: Dictionary, item_id: String) -> int:
	var inv: Dictionary = rec.get("inventory", {})
	return maxi(0, int(inv.get(item_id, 0)))


func _rec_add_item(rec: Dictionary, item_id: String, amount: int) -> void:
	if item_id.is_empty() or amount <= 0:
		return
	var inv: Dictionary = rec.get("inventory", {})
	inv[item_id] = maxi(0, int(inv.get(item_id, 0))) + amount
	rec["inventory"] = inv
	var codex: Array = rec.get("unlocked_codex", [])
	if not (item_id in codex):
		codex.append(item_id)
		rec["unlocked_codex"] = codex


func _rec_consume_item(rec: Dictionary, item_id: String, amount: int) -> bool:
	if amount <= 0:
		return true
	var inv: Dictionary = rec.get("inventory", {})
	var have := maxi(0, int(inv.get(item_id, 0)))
	if have < amount:
		return false
	inv[item_id] = have - amount
	rec["inventory"] = inv
	return true


func _rec_add_coins(rec: Dictionary, amount: int) -> void:
	if amount <= 0:
		return
	rec["coins"] = maxi(0, int(rec.get("coins", 0)) + amount)


func _rec_spend_coins(rec: Dictionary, amount: int) -> bool:
	if amount <= 0:
		return true
	var cur := int(rec.get("coins", 0))
	if cur < amount:
		return false
	rec["coins"] = cur - amount
	return true


func _rec_spend_energy(rec: Dictionary, amount: float) -> bool:
	if amount <= 0.0:
		return true
	var cur := float(rec.get("energy", GameState.MAX_ENERGY))
	if cur <= 0.0:
		return false
	rec["energy"] = maxf(0.0, cur - amount)
	return true


func _rec_get_skill_level(rec: Dictionary, skill_id: String) -> int:
	var skills_d: Dictionary = rec.get("skills", {})
	var xp := int(skills_d.get(skill_id, 0))
	var lv := 0
	for i in range(GameState.SKILL_XP_THRESHOLDS.size()):
		if xp >= GameState.SKILL_XP_THRESHOLDS[i]:
			lv = i
	return mini(lv, GameState.SKILL_MAX_LEVEL)


func _rec_add_skill_xp(rec: Dictionary, skill_id: String, amount: int) -> void:
	if amount <= 0:
		return
	var skills_d: Dictionary = rec.get("skills", {})
	if not skills_d.has(skill_id):
		return
	skills_d[skill_id] = maxi(0, int(skills_d.get(skill_id, 0))) + amount
	rec["skills"] = skills_d


func _rec_advance_quests(rec: Dictionary, qtype: String, amount: int = 1) -> void:
	if amount <= 0:
		return
	var active: Array = rec.get("active_quests", [])
	for raw in active:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var q := raw as Dictionary
		if str(q.get("status", "active")) != "active":
			continue
		if str(q.get("type", "")) != qtype:
			continue
		q["progress"] = mini(int(q.get("goal", 1)), int(q.get("progress", 0)) + amount)
		if int(q["progress"]) >= int(q.get("goal", 1)):
			q["status"] = "ready"


func _rec_full_delta(rec: Dictionary) -> Dictionary:
	return {
		"coins": int(rec.get("coins", 0)),
		"inventory": (rec.get("inventory", {}) as Dictionary).duplicate(true),
		"energy": float(rec.get("energy", GameState.MAX_ENERGY)),
		"health": float(rec.get("health", GameState.MAX_HEALTH)),
		"skills": (rec.get("skills", {}) as Dictionary).duplicate(true),
		"shipping_bin": (rec.get("shipping_bin", {}) as Dictionary).duplicate(true),
		"active_quests": (rec.get("active_quests", []) as Array).duplicate(true),
		"owned_tools": (rec.get("owned_tools", []) as Array).duplicate(),
		"tool_levels": (rec.get("tool_levels", {}) as Dictionary).duplicate(true),
	}


func _send_player_delta(peer_id: int, delta: Dictionary, toast: String = "") -> void:
	if mode != NetMode.DEDICATED_SERVER or not peers_by_id.has(peer_id):
		return
	var payload := delta.duplicate(true)
	if not toast.is_empty():
		payload["_toast"] = toast
	rpc_sync_player_delta.rpc_id(peer_id, payload)


@rpc("authority", "reliable")
func rpc_sync_player_delta(delta: Dictionary) -> void:
	if mode != NetMode.CLIENT:
		return
	var toast_msg := str(delta.get("_toast", ""))
	if delta.has("coins"):
		GameState.coins = maxi(0, int(delta["coins"]))
		GameState.coins_changed.emit(GameState.coins)
	if delta.has("energy"):
		GameState.energy = clampf(float(delta["energy"]), 0.0, GameState.max_energy)
		GameState.energy_changed.emit(GameState.energy, GameState.max_energy)
	if delta.has("health"):
		GameState.health = clampf(float(delta["health"]), 0.0, GameState.max_health)
		GameState.health_changed.emit(GameState.health, GameState.max_health)
	if delta.has("inventory_items") and typeof(delta["inventory_items"]) == TYPE_DICTIONARY:
		var items_d := delta["inventory_items"] as Dictionary
		for raw_id in items_d.keys():
			var iid := str(raw_id)
			var cnt := maxi(0, int(items_d[raw_id]))
			GameState.inventory[iid] = cnt
			if cnt > 0 and not (iid in GameState.unlocked_codex):
				GameState.unlocked_codex.append(iid)
				GameState.codex_changed.emit()
			GameState.inventory_changed.emit(iid, cnt)
	elif delta.has("inventory") and typeof(delta["inventory"]) == TYPE_DICTIONARY:
		var full_inv := (delta["inventory"] as Dictionary).duplicate(true)
		for k in GameState.DEFAULT_INVENTORY.keys():
			if not full_inv.has(k):
				full_inv[k] = GameState.DEFAULT_INVENTORY[k]
		GameState.inventory = full_inv
		GameState.inventory_changed.emit("wildflower", GameState.get_item_count("wildflower"))
	if delta.has("shipping_bin") and typeof(delta["shipping_bin"]) == TYPE_DICTIONARY:
		GameState.shipping_bin = (delta["shipping_bin"] as Dictionary).duplicate(true)
	if delta.has("skills") and typeof(delta["skills"]) == TYPE_DICTIONARY:
		var sd := delta["skills"] as Dictionary
		for sk in sd.keys():
			var sid := str(sk)
			if GameState.skills.has(sid):
				GameState.skills[sid] = maxi(0, int(sd[sk]))
				GameState.skill_changed.emit(sid, GameState.get_skill_level(sid), int(GameState.skills[sid]))
	if delta.has("owned_tools") and typeof(delta["owned_tools"]) == TYPE_ARRAY:
		var ot: Array[String] = []
		for t in (delta["owned_tools"] as Array):
			ot.append(str(t))
		GameState.owned_tools = ot
		GameState.tools_changed.emit()
	if delta.has("tool_levels") and typeof(delta["tool_levels"]) == TYPE_DICTIONARY:
		var tl := delta["tool_levels"] as Dictionary
		for tk in tl.keys():
			var tid := str(tk)
			if GameState.tool_levels.has(tid):
				GameState.tool_levels[tid] = int(tl[tk])
		GameState.tool_changed.emit(GameState.active_tool)
	if delta.has("active_quests") and typeof(delta["active_quests"]) == TYPE_ARRAY:
		GameState.active_quests.clear()
		for q in (delta["active_quests"] as Array):
			if typeof(q) == TYPE_DICTIONARY:
				GameState.active_quests.append((q as Dictionary).duplicate(true))
	if delta.has("available_quests") and typeof(delta["available_quests"]) == TYPE_ARRAY:
		GameState.available_quests.clear()
		for q in (delta["available_quests"] as Array):
			if typeof(q) == TYPE_DICTIONARY:
				GameState.available_quests.append((q as Dictionary).duplicate(true))
	if delta.has("npc_friendship") and typeof(delta["npc_friendship"]) == TYPE_DICTIONARY:
		GameState.npc_friendship = (delta["npc_friendship"] as Dictionary).duplicate(true)
	if delta.has("npc_gifts_today") and typeof(delta["npc_gifts_today"]) == TYPE_DICTIONARY:
		GameState.npc_gifts_today = (delta["npc_gifts_today"] as Dictionary).duplicate(true)
	if delta.has("animals_cared_today") and typeof(delta["animals_cared_today"]) == TYPE_DICTIONARY:
		GameState.animals_cared_today = (delta["animals_cared_today"] as Dictionary).duplicate(true)
	if delta.has("affection"):
		GameState.affection = maxi(0, int(delta["affection"]))
		GameState.affection_changed.emit(GameState.affection)
	if delta.has("hotbar_ids") and typeof(delta["hotbar_ids"]) == TYPE_ARRAY:
		GameState.hotbar_ids.clear()
		for h in (delta["hotbar_ids"] as Array):
			GameState.hotbar_ids.append(str(h))
	if delta.has("personal_story_flags") and typeof(delta["personal_story_flags"]) == TYPE_DICTIONARY:
		var pf := delta["personal_story_flags"] as Dictionary
		for pk in pf.keys():
			GameState.story_flags[str(pk)] = pf[pk]
	if not toast_msg.is_empty():
		GameState.toast_requested.emit(toast_msg)
	GameState.state_changed.emit()


# ---------------------------------------------------------------------------
# Authoritative Farm RPCs
# ---------------------------------------------------------------------------

func send_farm_action(plot_id: String, crop_id: String) -> void:
	if mode != NetMode.CLIENT or not client_welcome_received:
		return
	req_farm_action.rpc_id(1, plot_id, crop_id)


@rpc("any_peer", "reliable")
func req_farm_action(plot_id: String, crop_id: String) -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if not peers_by_id.has(sender_id) or plot_id.strip_edges().is_empty():
		return
	var rec: Dictionary = peers_by_id[sender_id]
	var existing: Variant = GameState.farm_plots.get(plot_id, null)

	if existing == null or typeof(existing) != TYPE_DICTIONARY:
		# Plant
		if not GameState.FARM_CROPS.has(crop_id):
			return
		var crop: Dictionary = GameState.FARM_CROPS[crop_id]
		var crop_name := str(crop["name"])
		var crop_season := str(crop.get("season", "spring"))
		if crop_season != GameState.current_season and not GameState.is_greenhouse_plot(plot_id):
			_send_player_delta(sender_id, {}, "%s只能在%s播种，现在是%s" % [crop_name, GameState.get_season_name(crop_season), GameState.get_season_name()])
			return
		var seed_item := str(crop["seed_item"])
		if not _rec_consume_item(rec, seed_item, 1):
			_send_player_delta(sender_id, {}, "没有%s种子了，去找阿禾领取吧" % crop_name)
			return
		var plot_dict := {"crop": crop_id, "stage": 0, "growth": 0.0, "watered": false}
		GameState.farm_plots[plot_id] = plot_dict
		_broadcast_farm_plot(plot_id, plot_dict)
		_send_player_delta(sender_id, {
			"inventory_items": {seed_item: _rec_get_item(rec, seed_item)},
		}, "播下了%s种子，再按 E/F 浇水" % crop_name)
		return

	var plot := existing as Dictionary
	var stage := int(plot.get("stage", 0))
	if stage >= GameState.FARM_MAX_STAGE:
		# Harvest
		var harvested_crop_id := str(plot.get("crop", ""))
		var crop: Dictionary = GameState.FARM_CROPS.get(harvested_crop_id, {})
		if crop.is_empty():
			return
		var crop_name := str(crop["name"])
		var regrow_days := int(crop.get("regrow", 0))
		var next_plot: Dictionary = {}
		if regrow_days > 0:
			next_plot = {
				"crop": harvested_crop_id,
				"stage": maxi(0, GameState.FARM_MAX_STAGE - regrow_days),
				"growth": 0.0,
				"watered": false,
			}
			GameState.farm_plots[plot_id] = next_plot
		else:
			GameState.farm_plots.erase(plot_id)
		var produce_item := str(crop["produce_item"])
		var seed_item := str(crop["seed_item"])
		var quality_bonus := 0
		var quality_tag := ""
		var farming_lv := _rec_get_skill_level(rec, "farming")
		var quality_roll := clampf(_mine_rng.randf() - GameState.daily_luck, 0.0, 1.0)
		if quality_roll < 0.02 * float(farming_lv):
			quality_bonus = 8
			quality_tag = "（金质 +8金币）"
		elif quality_roll < 0.08 + 0.02 * float(farming_lv):
			quality_bonus = 3
			quality_tag = "（银质 +3金币）"
		_rec_add_item(rec, produce_item, 1)
		_rec_add_item(rec, seed_item, 1)
		if quality_bonus > 0:
			_rec_add_coins(rec, quality_bonus)
		_rec_add_skill_xp(rec, "farming", 2)
		_rec_advance_quests(rec, "harvest", 1)
		_broadcast_farm_plot(plot_id, next_plot)
		_send_player_delta(sender_id, {
			"coins": int(rec["coins"]),
			"inventory_items": {
				produce_item: _rec_get_item(rec, produce_item),
				seed_item: _rec_get_item(rec, seed_item),
			},
			"skills": rec["skills"],
			"active_quests": rec["active_quests"],
		}, "收获：%s ×1%s（留种 ×1）" % [crop_name, quality_tag])
		return

	# Water
	if bool(plot.get("watered", false)):
		_send_player_delta(sender_id, {}, "这株作物今天已经浇过水了")
		return
	var water_cost := maxf(0.5, 2.0 - 0.35 * float(int((rec.get("tool_levels", {}) as Dictionary).get("water", 0))) - 0.1 * float(_rec_get_skill_level(rec, "farming")))
	if not _rec_spend_energy(rec, water_cost):
		_send_player_delta(sender_id, {}, "体力耗尽了……按 [X] 吃点东西恢复体力")
		return
	plot["watered"] = true
	_rec_add_skill_xp(rec, "farming", 1)
	var crop_d: Dictionary = GameState.FARM_CROPS.get(str(plot.get("crop", "")), {})
	_broadcast_farm_plot(plot_id, plot)
	_send_player_delta(sender_id, {
		"energy": float(rec["energy"]),
		"skills": rec["skills"],
	}, "给%s浇了水" % str(crop_d.get("name", "作物")))


func _broadcast_farm_plot(plot_id: String, plot_dict: Dictionary) -> void:
	for pid in peers_by_id.keys():
		sync_farm_plot.rpc_id(int(pid), plot_id, plot_dict.duplicate(true))


@rpc("authority", "reliable")
func sync_farm_plot(plot_id: String, plot_dict: Dictionary) -> void:
	if mode != NetMode.CLIENT:
		return
	if plot_dict.is_empty():
		GameState.farm_plots.erase(plot_id)
	else:
		GameState.farm_plots[plot_id] = plot_dict.duplicate(true)
	GameState.farm_changed.emit()
	farm_plot_synced.emit(plot_id, plot_dict)


# ---------------------------------------------------------------------------
# Authoritative Gatherables / Flowers / Chests RPCs
# ---------------------------------------------------------------------------

func send_gather_complete(node_id: String, kind: String, variant: String, reward_item: String, reward_amount: int, cooldown_sec: float) -> void:
	if mode != NetMode.CLIENT or not client_welcome_received:
		return
	req_gather_complete.rpc_id(1, node_id, kind, variant, reward_item, reward_amount, cooldown_sec)


@rpc("any_peer", "reliable")
func req_gather_complete(node_id: String, kind: String, _variant: String, reward_item: String, reward_amount: int, cooldown_sec: float) -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if not peers_by_id.has(sender_id) or node_id.is_empty():
		return
	# Atomic cooldown guard prevents duplicate resource farming by two players on the same frame
	if GameState.get_gather_cooldown(node_id) > 0.0:
		_send_player_delta(sender_id, _rec_full_delta(peers_by_id[sender_id]), "这处资源刚被同伴采集了")
		return
	if not _allow_grant(sender_id, "gather"):
		_send_player_delta(sender_id, _rec_full_delta(peers_by_id[sender_id]), "操作太频繁了，稍后再试")
		return
	var cd := maxf(5.0, cooldown_sec)
	GameState.set_gather_cooldown(node_id, cd)
	var rec: Dictionary = peers_by_id[sender_id]
	var amt := clampi(reward_amount, 1, MAX_GATHER_AMOUNT)
	var item_id := reward_item if GameState.DEFAULT_INVENTORY.has(reward_item) else "wood"
	_rec_add_item(rec, item_id, amt)
	var skill_id := "mining" if kind == "rock" else ("farming" if kind == "dig_spot" else "foraging")
	_rec_add_skill_xp(rec, skill_id, 2 if kind in ["tree", "rock"] else 1)
	if kind == "tree":
		_rec_advance_quests(rec, "gather_wood", amt)
	elif kind == "rock":
		_rec_advance_quests(rec, "gather_rock", amt)
	for pid in peers_by_id.keys():
		sync_gather_cooldown.rpc_id(int(pid), node_id, cd)
	_send_player_delta(sender_id, {
		"inventory_items": {item_id: _rec_get_item(rec, item_id)},
		"skills": rec["skills"],
		"active_quests": rec["active_quests"],
	}, "获得 %s ×%d" % [str(GameState.ITEM_NAMES.get(item_id, item_id)), amt])


@rpc("authority", "reliable")
func sync_gather_cooldown(node_id: String, cooldown_sec: float) -> void:
	if mode != NetMode.CLIENT:
		return
	GameState.set_gather_cooldown(node_id, cooldown_sec)
	gather_cooldown_synced.emit(node_id, cooldown_sec)


func send_pick_flower(flower_id: String) -> void:
	if mode != NetMode.CLIENT or not client_welcome_received:
		return
	req_pick_flower.rpc_id(1, flower_id)


@rpc("any_peer", "reliable")
func req_pick_flower(flower_id: String) -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if not peers_by_id.has(sender_id) or flower_id.is_empty():
		return
	if GameState.is_flower_picked(flower_id):
		_send_player_delta(sender_id, _rec_full_delta(peers_by_id[sender_id]), "这朵花刚被同伴采走了")
		return
	if GameState.picked_flower_ids.size() >= MAX_PICKED_FLOWERS:
		_send_player_delta(sender_id, {}, "这片山谷的花已经采满了")
		return
	if not _allow_grant(sender_id, "flower", MAX_FLOWER_PICKS_PER_WINDOW):
		_send_player_delta(sender_id, _rec_full_delta(peers_by_id[sender_id]), "操作太频繁了，稍后再试")
		return
	GameState.picked_flower_ids.append(flower_id)
	var rec: Dictionary = peers_by_id[sender_id]
	_rec_add_item(rec, "wildflower", 1)
	_rec_add_skill_xp(rec, "foraging", 1)
	for pid in peers_by_id.keys():
		sync_flower_picked.rpc_id(int(pid), flower_id)
	_send_player_delta(sender_id, {
		"inventory_items": {"wildflower": _rec_get_item(rec, "wildflower")},
		"skills": rec["skills"],
	}, "采摘了山野花 (+1)")


@rpc("authority", "reliable")
func sync_flower_picked(flower_id: String) -> void:
	if mode != NetMode.CLIENT:
		return
	if not (flower_id in GameState.picked_flower_ids):
		GameState.picked_flower_ids.append(flower_id)
	flower_picked_synced.emit(flower_id)
	GameState.state_changed.emit()


func send_open_chest(chest_id: String, reward_item: String, reward_amount: int, reward_coins: int) -> void:
	if mode != NetMode.CLIENT or not client_welcome_received:
		return
	req_open_chest.rpc_id(1, chest_id, reward_item, reward_amount, reward_coins)


@rpc("any_peer", "reliable")
func req_open_chest(chest_id: String, reward_item: String, reward_amount: int, reward_coins: int) -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if not peers_by_id.has(sender_id) or chest_id.is_empty():
		return
	if GameState.is_chest_opened(chest_id):
		_send_player_delta(sender_id, _rec_full_delta(peers_by_id[sender_id]), "这个宝箱已经被同伴开启过了")
		return
	if GameState.opened_chests.size() >= MAX_OPENED_CHESTS:
		_send_player_delta(sender_id, {}, "宝箱已经全部打开了")
		return
	if not _allow_grant(sender_id, "chest"):
		_send_player_delta(sender_id, _rec_full_delta(peers_by_id[sender_id]), "操作太频繁了，稍后再试")
		return
	GameState.mark_chest_opened(chest_id)
	var rec: Dictionary = peers_by_id[sender_id]
	var delta: Dictionary = {}
	var parts: Array[String] = []
	if not reward_item.is_empty() and reward_amount > 0 and GameState.DEFAULT_INVENTORY.has(reward_item):
		var amt := clampi(reward_amount, 1, MAX_CHEST_ITEM_AMOUNT)
		_rec_add_item(rec, reward_item, amt)
		delta["inventory_items"] = {reward_item: _rec_get_item(rec, reward_item)}
		parts.append("%s×%d" % [str(GameState.ITEM_NAMES.get(reward_item, reward_item)), amt])
	if reward_coins > 0:
		var c := clampi(reward_coins, 1, MAX_CHEST_COINS)
		_rec_add_coins(rec, c)
		delta["coins"] = int(rec["coins"])
		parts.append("%d金币" % c)
	for pid in peers_by_id.keys():
		sync_chest_opened.rpc_id(int(pid), chest_id)
	_send_player_delta(sender_id, delta, "开启宝箱获得：%s" % " + ".join(parts) if not parts.is_empty() else "宝箱已开启")


@rpc("authority", "reliable")
func sync_chest_opened(chest_id: String) -> void:
	if mode != NetMode.CLIENT:
		return
	GameState.mark_chest_opened(chest_id)
	chest_opened_synced.emit(chest_id)


# ---------------------------------------------------------------------------
# Authoritative Machine RPCs
# ---------------------------------------------------------------------------

func send_place_machine(machine_id: String, scene_id: String, pos: Vector2) -> void:
	if mode != NetMode.CLIENT or not client_welcome_received:
		return
	req_place_machine.rpc_id(1, machine_id, scene_id, pos)


@rpc("any_peer", "reliable")
func req_place_machine(machine_id: String, scene_id: String, pos: Vector2) -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if not peers_by_id.has(sender_id):
		return
	if not GameState.is_machine_item(machine_id) or not SceneManager.SCENES.has(scene_id):
		return
	if GameState.placed_machines.size() >= MAX_PLACED_MACHINES:
		_send_player_delta(sender_id, {}, "这片田园的设备已经摆满了")
		return
	var rec: Dictionary = peers_by_id[sender_id]
	if not _rec_consume_item(rec, machine_id, 1):
		_send_player_delta(sender_id, {}, "背包里没有这台设备了")
		return
	var uid := GameState.place_machine(machine_id, scene_id, pos)
	if uid.is_empty():
		return
	var m_rec := GameState.get_machine(uid).duplicate(true)
	for pid in peers_by_id.keys():
		sync_machine_added.rpc_id(int(pid), m_rec)
	_send_player_delta(sender_id, {
		"inventory_items": {machine_id: _rec_get_item(rec, machine_id)},
	}, "已放置%s！" % str(GameState.get_machine_def(machine_id).get("name", machine_id)))


@rpc("authority", "reliable")
func sync_machine_added(record: Dictionary) -> void:
	if mode != NetMode.CLIENT:
		return
	var uid := str(record.get("uid", ""))
	if uid.is_empty():
		return
	if GameState.get_machine(uid).is_empty():
		GameState.placed_machines.append(record.duplicate(true))
	GameState.state_changed.emit()
	machine_added_synced.emit(record)


func send_machine_interact(uid: String) -> void:
	if mode != NetMode.CLIENT or not client_welcome_received:
		return
	req_machine_interact.rpc_id(1, uid)


@rpc("any_peer", "reliable")
func req_machine_interact(uid: String) -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if not peers_by_id.has(sender_id):
		return
	var m := GameState.get_machine(uid)
	if m.is_empty():
		return
	var rec: Dictionary = peers_by_id[sender_id]
	if bool(m.get("working", false)):
		_send_player_delta(sender_id, {}, GameState.machine_prompt(uid))
		return
	var output_id := str(m.get("output", ""))
	var output_count := int(m.get("output_count", 0))
	if not output_id.is_empty() and output_count > 0:
		# Collect finished output atomically
		_rec_add_item(rec, output_id, output_count)
		m["output"] = ""
		m["output_count"] = 0
		m["input"] = ""
		for pid in peers_by_id.keys():
			sync_machine_updated.rpc_id(int(pid), uid, m.duplicate(true))
		_send_player_delta(sender_id, {
			"inventory_items": {output_id: _rec_get_item(rec, output_id)},
		}, "收取成品：%s ×%d" % [str(GameState.ITEM_NAMES.get(output_id, output_id)), output_count])
		return

	# Start processing
	var machine_id := str(m.get("machine_id", ""))
	var input_id := ""
	var next_output := ""
	var days := 1
	var inv_delta: Dictionary = {}
	match machine_id:
		"furnace":
			if _rec_get_item(rec, "iron_ore") >= 5 and _rec_get_item(rec, "wood") >= 1:
				input_id = "iron_ore"
				_rec_consume_item(rec, "iron_ore", 5)
				_rec_consume_item(rec, "wood", 1)
				inv_delta["iron_ore"] = _rec_get_item(rec, "iron_ore")
				inv_delta["wood"] = _rec_get_item(rec, "wood")
				next_output = "iron_bar"
				days = 1
			elif _rec_get_item(rec, "gold_ore") >= 5 and _rec_get_item(rec, "wood") >= 1:
				input_id = "gold_ore"
				_rec_consume_item(rec, "gold_ore", 5)
				_rec_consume_item(rec, "wood", 1)
				inv_delta["gold_ore"] = _rec_get_item(rec, "gold_ore")
				inv_delta["wood"] = _rec_get_item(rec, "wood")
				next_output = "gold_bar"
				days = 2
			else:
				_send_player_delta(sender_id, {}, "熔炉需要 铁矿石×5 + 木材×1（或金矿石×5）")
				return
		"keg", "preserves_jar":
			for cid in GameState.ARTISAN_CROPS:
				if _rec_get_item(rec, cid) > 0:
					input_id = cid
					break
			if input_id.is_empty():
				_send_player_delta(sender_id, {}, "需要放入任意一种作物")
				return
			_rec_consume_item(rec, input_id, 1)
			inv_delta[input_id] = _rec_get_item(rec, input_id)
			next_output = "wine" if machine_id == "keg" else "jelly"
			days = 3 if machine_id == "keg" else 2
		_:
			_send_player_delta(sender_id, {}, GameState.machine_prompt(uid))
			return

	m["working"] = true
	m["days_left"] = days
	m["output"] = next_output
	m["output_count"] = 1
	m["input"] = input_id
	for pid in peers_by_id.keys():
		sync_machine_updated.rpc_id(int(pid), uid, m.duplicate(true))
	_send_player_delta(sender_id, {
		"inventory_items": inv_delta,
	}, "开始加工：%s → %s（%d天）" % [
		str(GameState.ITEM_NAMES.get(input_id, input_id)),
		str(GameState.ITEM_NAMES.get(next_output, next_output)),
		days,
	])


@rpc("authority", "reliable")
func sync_machine_updated(uid: String, record: Dictionary) -> void:
	if mode != NetMode.CLIENT:
		return
	for i in range(GameState.placed_machines.size()):
		if str(GameState.placed_machines[i].get("uid", "")) == uid:
			GameState.placed_machines[i] = record.duplicate(true)
			break
	GameState.state_changed.emit()
	machine_updated_synced.emit(uid, record)


# ---------------------------------------------------------------------------
# Authoritative Community Center Bundle RPCs
# ---------------------------------------------------------------------------

func send_submit_bundle(bundle_id: String) -> void:
	if mode != NetMode.CLIENT or not client_welcome_received:
		return
	req_submit_bundle.rpc_id(1, bundle_id)


@rpc("any_peer", "reliable")
func req_submit_bundle(bundle_id: String) -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if not peers_by_id.has(sender_id):
		return
	var def := GameState.get_bundle_def(bundle_id)
	if def.is_empty() or GameState.is_bundle_completed(bundle_id):
		_send_player_delta(sender_id, {}, "这个收集包已经完成了")
		return
	var rec: Dictionary = peers_by_id[sender_id]
	var requires: Dictionary = def.get("requires", {})
	for raw_id in requires.keys():
		if _rec_get_item(rec, str(raw_id)) < int(requires[raw_id]):
			_send_player_delta(sender_id, {}, "这个收集包还没有凑齐")
			return
	var inv_delta: Dictionary = {}
	for raw_id in requires.keys():
		var iid := str(raw_id)
		_rec_consume_item(rec, iid, int(requires[raw_id]))
		inv_delta[iid] = _rec_get_item(rec, iid)
	GameState.bundles_completed.append(bundle_id)
	var coins_reward := int(def.get("coins", 0))
	if coins_reward > 0:
		_rec_add_coins(rec, coins_reward)
	var reward_item := str(def.get("item", ""))
	var reward_amount := int(def.get("amount", 0))
	if not reward_item.is_empty() and reward_amount > 0:
		_rec_add_item(rec, reward_item, reward_amount)
		inv_delta[reward_item] = _rec_get_item(rec, reward_item)
	if GameState.bundles_completed.size() == GameState.BUNDLE_DEFS.size():
		_rec_add_coins(rec, 2000)
		_rec_add_item(rec, "artisan_toolset", 1)
		inv_delta["artisan_toolset"] = _rec_get_item(rec, "artisan_toolset")
	var submitter_name := str(rec.get("player_name", "旅人"))
	for pid in peers_by_id.keys():
		sync_bundle_completed.rpc_id(int(pid), bundle_id, submitter_name)
	_send_player_delta(sender_id, {
		"coins": int(rec["coins"]),
		"inventory_items": inv_delta,
	}, "收集包完成：%s！" % str(def.get("name", bundle_id)))


@rpc("authority", "reliable")
func sync_bundle_completed(bundle_id: String, submitter_name: String) -> void:
	if mode != NetMode.CLIENT:
		return
	if not (bundle_id in GameState.bundles_completed):
		GameState.bundles_completed.append(bundle_id)
	GameState.bundle_completed.emit(bundle_id)
	var def := GameState.get_bundle_def(bundle_id)
	GameState.toast_requested.emit("%s 完成了社区收集包：%s！" % [submitter_name, str(def.get("name", bundle_id))])
	bundle_completed_synced.emit(bundle_id, submitter_name)
	GameState.state_changed.emit()


# ---------------------------------------------------------------------------
# Authoritative Independent Shipping RPCs
# ---------------------------------------------------------------------------

func send_ship_item(item_id: String, count: int = 0) -> void:
	if mode != NetMode.CLIENT or not client_welcome_received:
		return
	req_ship_item.rpc_id(1, item_id, count)


func send_ship_all() -> void:
	if mode != NetMode.CLIENT or not client_welcome_received:
		return
	req_ship_all.rpc_id(1)


@rpc("any_peer", "reliable")
func req_ship_item(item_id: String, count: int) -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if not peers_by_id.has(sender_id):
		return
	if item_id in GameState.KEEPSAKE_SHORT_NAMES or item_id.ends_with("_seed") or not GameState.ITEM_SELL_PRICES.has(item_id):
		_send_player_delta(sender_id, {}, "这件物品不能出货")
		return
	var rec: Dictionary = peers_by_id[sender_id]
	var have := _rec_get_item(rec, item_id)
	var move_count := have if count <= 0 else mini(count, have)
	if move_count <= 0:
		return
	_rec_consume_item(rec, item_id, move_count)
	var sbin: Dictionary = rec.get("shipping_bin", {})
	sbin[item_id] = int(sbin.get(item_id, 0)) + move_count
	rec["shipping_bin"] = sbin
	_rec_advance_quests(rec, "ship", move_count)
	_send_player_delta(sender_id, {
		"inventory_items": {item_id: _rec_get_item(rec, item_id)},
		"shipping_bin": sbin,
		"active_quests": rec["active_quests"],
	}, "已将 %s ×%d 放入你的出货箱，明早结算" % [str(GameState.ITEM_NAMES.get(item_id, item_id)), move_count])


@rpc("any_peer", "reliable")
func req_ship_all() -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if not peers_by_id.has(sender_id):
		return
	var rec: Dictionary = peers_by_id[sender_id]
	var inv: Dictionary = rec.get("inventory", {})
	var sbin: Dictionary = rec.get("shipping_bin", {})
	var inv_delta: Dictionary = {}
	var moved := 0
	for raw_id in inv.keys():
		var item_id := str(raw_id)
		if item_id in GameState.KEEPSAKE_SHORT_NAMES or item_id.ends_with("_seed"):
			continue
		if int(GameState.ITEM_SELL_PRICES.get(item_id, 0)) <= 0:
			continue
		var cnt := int(inv.get(item_id, 0))
		if cnt <= 0:
			continue
		sbin[item_id] = int(sbin.get(item_id, 0)) + cnt
		inv[item_id] = 0
		inv_delta[item_id] = 0
		moved += cnt
	rec["inventory"] = inv
	rec["shipping_bin"] = sbin
	if moved > 0:
		_rec_advance_quests(rec, "ship", moved)
		var est := 0
		for sk in sbin.keys():
			est += int(sbin[sk]) * int(GameState.ITEM_SELL_PRICES.get(str(sk), 0))
		_send_player_delta(sender_id, {
			"inventory_items": inv_delta,
			"shipping_bin": sbin,
			"active_quests": rec["active_quests"],
		}, "已将 %d 件物产放入你的出货箱，明早结算（预计 %d 金币）" % [moved, est])
	else:
		_send_player_delta(sender_id, {}, "背包里没有可出货的农产、矿石或山货")


# ---------------------------------------------------------------------------
# Authoritative Mine Floor Co-op RPCs
# ---------------------------------------------------------------------------

func _get_or_create_mine_floor(floor_num: int) -> Dictionary:
	var fl := clampi(floor_num, 1, MAX_MINE_FLOOR_NUM)
	if not mine_floors.has(fl):
		while mine_floors.size() >= MAX_TRACKED_MINE_FLOORS:
			mine_floors.erase(mine_floors.keys()[0])
		mine_floors[fl] = {
			"seed": hash("%d_%s_%d_floor_%d" % [GameState.current_year, GameState.current_season, GameState.current_day, fl]),
			"broken_rocks": {},
			"ladder_pos": Vector2.ZERO,
			"has_ladder": false,
			"dead_slimes": {},
		}
	return mine_floors[fl]


@rpc("authority", "reliable")
func rpc_sync_mine_floor(floor_num: int, floor_state: Dictionary) -> void:
	if mode != NetMode.CLIENT:
		return
	mine_floor_synced.emit(floor_num, floor_state)


func send_mine_break_rock(floor_num: int, rock_id: String, rock_pos: Vector2, ore_id: String, ore_amount: int, remaining_rocks: int) -> void:
	if mode != NetMode.CLIENT or not client_welcome_received:
		return
	req_mine_break_rock.rpc_id(1, floor_num, rock_id, rock_pos, ore_id, ore_amount, remaining_rocks)


@rpc("any_peer", "reliable")
func req_mine_break_rock(floor_num: int, rock_id: String, rock_pos: Vector2, ore_id: String, ore_amount: int, remaining_rocks: int) -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if not peers_by_id.has(sender_id) or rock_id.is_empty():
		return
	var fl := maxi(1, floor_num)
	var fstate := _get_or_create_mine_floor(fl)
	var broken: Dictionary = fstate["broken_rocks"]
	if broken.has(rock_id):
		_send_player_delta(sender_id, _rec_full_delta(peers_by_id[sender_id]), "这块岩石刚被同伴敲碎了")
		return
	if not _allow_grant(sender_id, "rock"):
		_send_player_delta(sender_id, _rec_full_delta(peers_by_id[sender_id]), "操作太频繁了，稍后再试")
		return
	if broken.size() >= MAX_FLOOR_ENTRIES:
		_send_player_delta(sender_id, {}, "这一层的岩石记录已满")
		return
	broken[rock_id] = true
	var rec: Dictionary = peers_by_id[sender_id]
	var reward_id := ore_id if GameState.DEFAULT_INVENTORY.has(ore_id) else "rock"
	var amt := clampi(ore_amount, 1, MAX_MINE_AMOUNT)
	_rec_add_item(rec, reward_id, amt)
	_rec_add_skill_xp(rec, "mining", 2)
	if reward_id == "rock":
		_rec_advance_quests(rec, "gather_rock", amt)

	var ladder_pos := Vector2.ZERO
	if not bool(fstate.get("has_ladder", false)):
		var chance := 0.25 + clampf(GameState.daily_luck, -0.1, 0.1)
		if remaining_rocks <= 1 or _mine_rng.randf() < chance:
			fstate["has_ladder"] = true
			fstate["ladder_pos"] = rock_pos
			ladder_pos = rock_pos

	var zkey := get_zone_key("mine", fl)
	for pid in peer_zones.keys():
		if str(peer_zones[pid]) == zkey:
			sync_mine_rock_broken.rpc_id(int(pid), fl, rock_id, ladder_pos)
	_send_player_delta(sender_id, {
		"inventory_items": {reward_id: _rec_get_item(rec, reward_id)},
		"skills": rec["skills"],
		"active_quests": rec["active_quests"],
	}, "采矿获得 %s ×%d" % [str(GameState.ITEM_NAMES.get(reward_id, reward_id)), amt])


@rpc("authority", "reliable")
func sync_mine_rock_broken(floor_num: int, rock_id: String, ladder_pos: Vector2) -> void:
	if mode != NetMode.CLIENT:
		return
	mine_rock_broken_synced.emit(floor_num, rock_id, ladder_pos)


func send_mine_slime_kill(floor_num: int, slime_idx: int, drop_item: String, drop_amount: int) -> void:
	if mode != NetMode.CLIENT or not client_welcome_received:
		return
	req_mine_slime_kill.rpc_id(1, floor_num, slime_idx, drop_item, drop_amount)


@rpc("any_peer", "reliable")
func req_mine_slime_kill(floor_num: int, slime_idx: int, drop_item: String, drop_amount: int) -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if not peers_by_id.has(sender_id):
		return
	var fl := maxi(1, floor_num)
	var fstate := _get_or_create_mine_floor(fl)
	var dead: Dictionary = fstate["dead_slimes"]
	var skey := str(slime_idx)
	if dead.has(skey):
		_send_player_delta(sender_id, _rec_full_delta(peers_by_id[sender_id]), "这只史莱姆已经被同伴击败了")
		return
	if not _allow_grant(sender_id, "slime"):
		_send_player_delta(sender_id, _rec_full_delta(peers_by_id[sender_id]), "操作太频繁了，稍后再试")
		return
	if dead.size() >= MAX_FLOOR_ENTRIES:
		_send_player_delta(sender_id, {}, "这一层的史莱姆记录已满")
		return
	dead[skey] = true
	var rec: Dictionary = peers_by_id[sender_id]
	var reward_id := drop_item if GameState.DEFAULT_INVENTORY.has(drop_item) else "iron_ore"
	var amt := clampi(drop_amount, 1, MAX_MINE_AMOUNT)
	_rec_add_item(rec, reward_id, amt)
	_rec_add_coins(rec, 2)
	_rec_add_skill_xp(rec, "combat", 5)
	var zkey := get_zone_key("mine", fl)
	for pid in peer_zones.keys():
		if str(peer_zones[pid]) == zkey:
			sync_mine_slime_killed.rpc_id(int(pid), fl, slime_idx)
	_send_player_delta(sender_id, {
		"inventory_items": {reward_id: _rec_get_item(rec, reward_id)},
		"coins": int(rec["coins"]),
		"skills": rec["skills"],
	}, "击败矿洞史莱姆！获得 %s ×%d · 金币 +2" % [str(GameState.ITEM_NAMES.get(reward_id, reward_id)), amt])


@rpc("authority", "reliable")
func sync_mine_slime_killed(floor_num: int, slime_idx: int) -> void:
	if mode != NetMode.CLIENT:
		return
	mine_slime_killed_synced.emit(floor_num, slime_idx)


# ---------------------------------------------------------------------------
# Personal Player Actions Sync (shop, craft, cook, eat, gift, quests, tools)
# ---------------------------------------------------------------------------

func send_player_action(action_type: String, payload: Dictionary = {}) -> void:
	if mode != NetMode.CLIENT or not client_welcome_received:
		return
	req_player_action.rpc_id(1, action_type, payload)


@rpc("any_peer", "reliable")
func req_player_action(action_type: String, payload: Dictionary) -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if not peers_by_id.has(sender_id):
		return
	var rec: Dictionary = peers_by_id[sender_id]
	match action_type:
		"buy_seed":
			var seed_id := str(payload.get("seed_id", ""))
			if not GameState.SEED_PRICES.has(seed_id):
				return
			var price := int(GameState.SEED_PRICES[seed_id])
			if not _rec_spend_coins(rec, price):
				_send_player_delta(sender_id, {}, "金币不足，还需 %d 金币" % (price - int(rec["coins"])))
				return
			_rec_add_item(rec, seed_id, 1)
			_send_player_delta(sender_id, {
				"coins": int(rec["coins"]),
				"inventory_items": {seed_id: _rec_get_item(rec, seed_id)},
			}, "购买了 %s ×1（-%d 金币）" % [str(GameState.ITEM_NAMES.get(seed_id, seed_id)), price])
		"buy_tool":
			var tool_id := str(payload.get("tool_id", ""))
			var owned: Array = rec.get("owned_tools", [])
			if tool_id in owned or not GameState.TOOL_PURCHASE_PRICES.has(tool_id):
				return
			var price := int(GameState.TOOL_PURCHASE_PRICES[tool_id])
			if not _rec_spend_coins(rec, price):
				_send_player_delta(sender_id, {}, "金币不足")
				return
			owned.append(tool_id)
			rec["owned_tools"] = owned
			_send_player_delta(sender_id, {
				"coins": int(rec["coins"]),
				"owned_tools": owned,
			}, "获得%s！" % str(GameState.TOOL_META.get(tool_id, {}).get("name", tool_id)))
		"upgrade_tool":
			var tool_id := str(payload.get("tool_id", ""))
			var tlevels: Dictionary = rec.get("tool_levels", {})
			if not tlevels.has(tool_id):
				return
			var lv := int(tlevels[tool_id])
			if lv >= GameState.TOOL_TIER_NAMES.size() - 1:
				return
			var ore_id := GameState.TOOL_UPGRADE_ORES[lv]
			var ore_cnt := GameState.TOOL_UPGRADE_ORE_COUNT[lv]
			var coin_cost := GameState.TOOL_UPGRADE_COINS[lv]
			if int(rec["coins"]) < coin_cost or _rec_get_item(rec, ore_id) < ore_cnt:
				_send_player_delta(sender_id, {}, "金币或矿石不足，无法升级")
				return
			_rec_spend_coins(rec, coin_cost)
			_rec_consume_item(rec, ore_id, ore_cnt)
			tlevels[tool_id] = lv + 1
			rec["tool_levels"] = tlevels
			_send_player_delta(sender_id, {
				"coins": int(rec["coins"]),
				"inventory_items": {ore_id: _rec_get_item(rec, ore_id)},
				"tool_levels": tlevels,
			}, "升级成功：%s%s！" % [GameState.TOOL_TIER_NAMES[lv + 1], str(GameState.TOOL_META.get(tool_id, {}).get("name", tool_id))])
		"craft_artisan_toolset":
			if _rec_get_item(rec, "wood") < 2 or _rec_get_item(rec, "iron_ore") < 2:
				_send_player_delta(sender_id, {}, "材料不足：需要木材2 + 黑铁矿2")
				return
			_rec_consume_item(rec, "wood", 2)
			_rec_consume_item(rec, "iron_ore", 2)
			_rec_add_item(rec, "artisan_toolset", 1)
			var pf_art: Dictionary = rec.get("personal_story_flags", {})
			pf_art["crafted_artisan_toolset"] = true
			rec["personal_story_flags"] = pf_art
			_send_player_delta(sender_id, {
				"inventory_items": {
					"wood": _rec_get_item(rec, "wood"),
					"iron_ore": _rec_get_item(rec, "iron_ore"),
					"artisan_toolset": _rec_get_item(rec, "artisan_toolset"),
				},
				"personal_story_flags": pf_art,
			}, "锻造成功：精锻工匠徽章 ×1")
		"craft_item":
			var recipe_id := str(payload.get("recipe_id", ""))
			var recipe := GameState.get_craft_recipe(recipe_id)
			if recipe.is_empty():
				return
			var cost: Dictionary = recipe.get("cost", {})
			for raw_id in cost.keys():
				if _rec_get_item(rec, str(raw_id)) < int(cost[raw_id]):
					_send_player_delta(sender_id, {}, "材料不足，无法制作")
					return
			var inv_d: Dictionary = {}
			for raw_id in cost.keys():
				var iid := str(raw_id)
				_rec_consume_item(rec, iid, int(cost[raw_id]))
				inv_d[iid] = _rec_get_item(rec, iid)
			_rec_add_item(rec, recipe_id, 1)
			inv_d[recipe_id] = _rec_get_item(rec, recipe_id)
			_rec_add_skill_xp(rec, "farming", 2)
			var hotbar: Array = rec.get("hotbar_ids", [])
			if GameState.is_machine_item(recipe_id):
				for i in range(hotbar.size()):
					if str(hotbar[i]).is_empty():
						hotbar[i] = recipe_id
						break
				rec["hotbar_ids"] = hotbar
			_send_player_delta(sender_id, {
				"inventory_items": inv_d,
				"skills": rec["skills"],
				"hotbar_ids": hotbar,
			}, "制作完成：%s ×1" % str(recipe.get("name", recipe_id)))
		"cook_recipe":
			var recipe_id := str(payload.get("recipe_id", ""))
			var recipe := GameState.get_cook_recipe(recipe_id)
			if recipe.is_empty():
				return
			var cost: Dictionary = recipe.get("cost", {})
			for raw_id in cost.keys():
				if _rec_get_item(rec, str(raw_id)) < int(cost[raw_id]):
					_send_player_delta(sender_id, {}, "食材不足，无法烹饪")
					return
			var inv_d: Dictionary = {}
			for raw_id in cost.keys():
				var iid := str(raw_id)
				_rec_consume_item(rec, iid, int(cost[raw_id]))
				inv_d[iid] = _rec_get_item(rec, iid)
			_rec_add_item(rec, recipe_id, 1)
			inv_d[recipe_id] = _rec_get_item(rec, recipe_id)
			_rec_add_skill_xp(rec, "farming", 1)
			_send_player_delta(sender_id, {
				"inventory_items": inv_d,
				"skills": rec["skills"],
			}, "烹饪完成：%s ×1" % str(recipe.get("name", recipe_id)))
		"eat_item":
			var item_id := str(payload.get("item_id", ""))
			if not GameState.ENERGY_FOOD_RESTORE.has(item_id):
				return
			if not _rec_consume_item(rec, item_id, 1):
				return
			var max_e := float(rec.get("max_energy", GameState.MAX_ENERGY))
			var cur_e := float(rec.get("energy", max_e))
			var restore := float(GameState.ENERGY_FOOD_RESTORE[item_id])
			var next_e := clampf(cur_e + restore, 0.0, max_e)
			rec["energy"] = next_e
			_send_player_delta(sender_id, {
				"energy": next_e,
				"inventory_items": {item_id: _rec_get_item(rec, item_id)},
			}, "吃下%s，体力 +%d" % [str(GameState.ITEM_NAMES.get(item_id, item_id)), int(round(next_e - cur_e))])
		"sync_personal_snapshot":
			# Syncs lightweight personal-only state (hotbar order, quest progress,
			# friendship, flags, fish/animal loot). Money and items are bounded:
			# the upload is client-authored, so it may only nudge a value, never
			# rewrite the wallet or the bag, and a clipped value is echoed back.
			if not _allow_grant(sender_id, "snapshot"):
				return
			var correction: Dictionary = {}
			if payload.has("coins"):
				var cur_coins := int(rec.get("coins", 0))
				var want_coins := maxi(0, int(payload["coins"]))
				var allowed_coins := mini(want_coins, cur_coins + MAX_SNAPSHOT_COIN_GAIN)
				if allowed_coins != want_coins:
					correction["coins"] = allowed_coins
				rec["coins"] = allowed_coins
			if payload.has("inventory") and typeof(payload["inventory"]) == TYPE_DICTIONARY:
				var old_inv: Dictionary = rec.get("inventory", {})
				var new_inv: Dictionary = (payload["inventory"] as Dictionary).duplicate(true)
				var clipped: Dictionary = {}
				for raw_key in new_inv.keys():
					var iid := str(raw_key)
					var have := int(old_inv.get(iid, 0))
					var want := int(new_inv[raw_key])
					var allowed := clampi(want, 0, have + MAX_SNAPSHOT_ITEM_GAIN)
					if allowed != want:
						clipped[iid] = allowed
					new_inv[raw_key] = allowed
				rec["inventory"] = new_inv
				if not clipped.is_empty():
					correction["inventory_items"] = clipped
			if payload.has("energy"):
				rec["energy"] = clampf(float(payload["energy"]), 0.0, float(rec.get("max_energy", GameState.MAX_ENERGY)))
			if payload.has("health"):
				rec["health"] = clampf(float(payload["health"]), 0.0, float(rec.get("max_health", GameState.MAX_HEALTH)))
			if payload.has("hotbar_ids") and typeof(payload["hotbar_ids"]) == TYPE_ARRAY:
				rec["hotbar_ids"] = (payload["hotbar_ids"] as Array).duplicate()
			if payload.has("owned_tools") and typeof(payload["owned_tools"]) == TYPE_ARRAY:
				rec["owned_tools"] = (payload["owned_tools"] as Array).duplicate()
			if payload.has("active_tool"):
				rec["active_tool"] = str(payload["active_tool"])
			if payload.has("skills") and typeof(payload["skills"]) == TYPE_DICTIONARY:
				rec["skills"] = (payload["skills"] as Dictionary).duplicate(true)
			if payload.has("npc_friendship") and typeof(payload["npc_friendship"]) == TYPE_DICTIONARY:
				rec["npc_friendship"] = (payload["npc_friendship"] as Dictionary).duplicate(true)
			if payload.has("npc_gifts_today") and typeof(payload["npc_gifts_today"]) == TYPE_DICTIONARY:
				rec["npc_gifts_today"] = (payload["npc_gifts_today"] as Dictionary).duplicate(true)
			if payload.has("animals_cared_today") and typeof(payload["animals_cared_today"]) == TYPE_DICTIONARY:
				rec["animals_cared_today"] = (payload["animals_cared_today"] as Dictionary).duplicate(true)
			if payload.has("active_quests") and typeof(payload["active_quests"]) == TYPE_ARRAY:
				rec["active_quests"] = (payload["active_quests"] as Array).duplicate(true)
			if payload.has("available_quests") and typeof(payload["available_quests"]) == TYPE_ARRAY:
				rec["available_quests"] = (payload["available_quests"] as Array).duplicate(true)
			if payload.has("affection"):
				var cur_aff := int(rec.get("affection", 0))
				var want_aff := maxi(0, int(payload["affection"]))
				rec["affection"] = mini(want_aff, cur_aff + MAX_SNAPSHOT_AFFECTION_GAIN)
			if payload.has("personal_story_flags") and typeof(payload["personal_story_flags"]) == TYPE_DICTIONARY:
				rec["personal_story_flags"] = (payload["personal_story_flags"] as Dictionary).duplicate(true)
			if not correction.is_empty():
				_send_player_delta(sender_id, correction, "部分进度超出单次同步上限，已按服务器数值为准")


func push_local_personal_snapshot() -> void:
	if mode != NetMode.CLIENT or not client_welcome_received:
		return
	var personal_flags: Dictionary = {}
	for k in GameState.story_flags.keys():
		var sk := str(k)
		if not (sk in SaveManager.GLOBAL_STORY_FLAG_KEYS):
			personal_flags[sk] = GameState.story_flags[k]
	send_player_action("sync_personal_snapshot", {
		"coins": GameState.coins,
		"inventory": GameState.inventory.duplicate(true),
		"energy": GameState.energy,
		"health": GameState.health,
		"hotbar_ids": GameState.hotbar_ids.duplicate(),
		"owned_tools": GameState.owned_tools.duplicate(),
		"active_tool": GameState.active_tool,
		"skills": GameState.skills.duplicate(true),
		"npc_friendship": GameState.npc_friendship.duplicate(true),
		"npc_gifts_today": GameState.npc_gifts_today.duplicate(true),
		"animals_cared_today": GameState.animals_cared_today.duplicate(true),
		"active_quests": GameState.active_quests.duplicate(true),
		"available_quests": GameState.available_quests.duplicate(true),
		"affection": GameState.affection,
		"personal_story_flags": personal_flags,
	})


# ---------------------------------------------------------------------------
# Sleep Vote Barrier & Per-Player Independent Day Settlement
# ---------------------------------------------------------------------------

func request_sleep_ready(is_ready: bool) -> void:
	if mode != NetMode.CLIENT or not client_welcome_received:
		return
	local_sleep_ready = is_ready
	rpc_set_sleep_ready.rpc_id(1, is_ready)


@rpc("any_peer", "reliable")
func rpc_set_sleep_ready(is_ready: bool) -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if not peers_by_id.has(sender_id):
		return
	if is_ready:
		sleep_ready_peers[sender_id] = true
	else:
		sleep_ready_peers.erase(sender_id)
	_broadcast_sleep_votes()
	_check_sleep_vote_barrier()


func _broadcast_sleep_votes() -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	var ready_cnt := sleep_ready_peers.size()
	var total_cnt := peers_by_id.size()
	var alive := _alive_peer_set()
	for pid in peers_by_id.keys():
		if alive.has(int(pid)):
			rpc_sync_sleep_votes.rpc_id(int(pid), ready_cnt, total_cnt)


@rpc("authority", "reliable")
func rpc_sync_sleep_votes(ready_count: int, total_online: int) -> void:
	if mode != NetMode.CLIENT:
		return
	sleep_ready_count = ready_count
	sleep_total_online = total_online
	sleep_votes_changed.emit(ready_count, total_online)


func _check_sleep_vote_barrier() -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	if peers_by_id.is_empty():
		return
	if sleep_ready_peers.size() >= peers_by_id.size():
		server_trigger_new_day(false)


func server_trigger_new_day(is_two_am_timeout: bool) -> void:
	if mode != NetMode.DEDICATED_SERVER:
		return
	var date_label := GameState.get_date_text()
	var ready_snapshot := sleep_ready_peers.duplicate()
	sleep_ready_peers.clear()

	# 1. Advance shared world day state once
	GameState.clock_minutes = GameState.CLOCK_START_MINUTES
	GameState._clock_tick_accum = 0.0
	GameState.gather_cooldowns.clear()
	mine_floors.clear()
	GameState.daily_luck = GameState._roll_daily_luck()
	GameState._day_timer = 0.0
	GameState.advance_day(1, false)
	GameState.advance_farm_day()
	if GameState.auto_weather_cycle:
		GameState.apply_tomorrow_weather()
	GameState._tick_machines()

	var world_sync := SaveManager.serialize_world_state()

	# 2. Settle each online player independently (separate wallets & shipping bins)
	var per_peer_reports: Dictionary = {}
	for pid in peers_by_id.keys():
		var rec: Dictionary = peers_by_id[pid]
		var was_in_bed := bool(ready_snapshot.get(pid, false))
		var passed_out := is_two_am_timeout and not was_in_bed
		var gold_lost := 0
		if passed_out:
			rec["times_passed_out"] = int(rec.get("times_passed_out", 0)) + 1
			gold_lost = mini(GameState.PASS_OUT_GOLD_CAP, int(round(float(int(rec.get("coins", 0))) * 0.10)))
			rec["coins"] = maxi(0, int(rec.get("coins", 0)) - gold_lost)

		var report := _settle_player_shipping(rec, date_label)
		report["slept"] = was_in_bed
		report["pass_out"] = passed_out
		report["gold_lost"] = gold_lost

		rec["energy"] = float(rec.get("max_energy", GameState.MAX_ENERGY))
		rec["health"] = float(rec.get("max_health", GameState.MAX_HEALTH))
		rec["npc_gifts_today"] = {}
		rec["animals_cared_today"] = {}
		_refresh_player_daily_quests(rec)
		per_peer_reports[pid] = report

	# 3. Atomic save world + all online players
	save_all_server_state()

	# 4. Send targeted rpc_day_started to each client
	for pid in peers_by_id.keys():
		var rec: Dictionary = peers_by_id[pid]
		var report: Dictionary = per_peer_reports[pid]
		var personal_sync := {
			"coins": int(rec["coins"]),
			"total_shipped_gold": int(rec.get("total_shipped_gold", 0)),
			"times_passed_out": int(rec.get("times_passed_out", 0)),
			"shipping_bin": {},
			"energy": float(rec["energy"]),
			"health": float(rec["health"]),
			"npc_gifts_today": {},
			"animals_cared_today": {},
			"available_quests": rec.get("available_quests", []),
		}
		rpc_day_started.rpc_id(int(pid), world_sync, personal_sync, report)
	_broadcast_sleep_votes()
	print("[Server] New day settled -> %s (timeout=%s, players=%d)" % [
		GameState.get_date_text(), str(is_two_am_timeout), peers_by_id.size()
	])


func _settle_player_shipping(rec: Dictionary, date_label: String) -> Dictionary:
	var report := {
		"day": date_label,
		"items": [],
		"total": 0,
		"count": 0,
		"slept": false,
		"pass_out": false,
		"gold_lost": 0,
	}
	var sbin: Dictionary = rec.get("shipping_bin", {})
	if sbin.is_empty():
		return report
	var total := 0
	var count := 0
	var sorted_ids: Array[String] = []
	for raw_id in sbin.keys():
		sorted_ids.append(str(raw_id))
	sorted_ids.sort()
	for item_id in sorted_ids:
		# A corrupt record can hold absurd counts; clamp so the line total cannot
		# overflow into a negative and so the report never shows garbage numbers.
		var cnt := clampi(int(sbin.get(item_id, 0)), 0, 99999)
		var price := clampi(int(GameState.ITEM_SELL_PRICES.get(item_id, 0)), 0, 9999)
		if cnt <= 0 or price <= 0:
			continue
		var line_total := price * cnt
		report["items"].append({
			"id": item_id,
			"name": str(GameState.ITEM_NAMES.get(item_id, item_id)),
			"count": cnt,
			"price": price,
			"total": line_total,
		})
		total += line_total
		count += cnt
	report["total"] = total
	report["count"] = count
	rec["shipping_bin"] = {}
	if total > 0:
		rec["coins"] = int(rec.get("coins", 0)) + total
		rec["total_shipped_gold"] = int(rec.get("total_shipped_gold", 0)) + total
	return report


func _refresh_player_daily_quests(rec: Dictionary) -> void:
	var rng := GameState._quest_rng()
	var pool: Array = GameState.QUEST_TEMPLATES.duplicate(true)
	pool.shuffle()
	var active_types: Dictionary = {}
	for q in (rec.get("active_quests", []) as Array):
		if typeof(q) == TYPE_DICTIONARY and str((q as Dictionary).get("status", "active")) == "active":
			active_types[str((q as Dictionary).get("type", ""))] = true
	var avail: Array = []
	var day_scale := int((GameState.current_day - 1) / 7)
	for entry in pool:
		if avail.size() >= 3:
			break
		var tmpl: Dictionary = entry
		if active_types.has(str(tmpl.get("type", ""))):
			continue
		var goal := int(tmpl.get("goal", 1)) + (day_scale if int(tmpl.get("goal", 1)) >= 2 else 0)
		var reward := int(tmpl.get("reward", 40)) + day_scale * 15
		avail.append({
			"id": "%s_%d_%d" % [str(tmpl.get("id", "q")), GameState.current_day, rng.randi_range(10, 99)],
			"title": str(tmpl.get("title", "小镇委托")),
			"giver": str(tmpl.get("giver", "companion")),
			"type": str(tmpl.get("type", "harvest")),
			"goal": goal,
			"progress": 0,
			"reward": reward,
			"desc": str(tmpl.get("desc", "")),
			"status": "available",
		})
	rec["available_quests"] = avail


@rpc("authority", "reliable")
func rpc_day_started(world_sync: Dictionary, personal_sync: Dictionary, report: Dictionary) -> void:
	if mode != NetMode.CLIENT:
		return
	local_sleep_ready = false
	sleep_ready_count = 0
	SaveManager.apply_world_state(world_sync, true)
	GameState.coins = maxi(0, int(personal_sync.get("coins", GameState.coins)))
	GameState.total_shipped_gold = maxi(0, int(personal_sync.get("total_shipped_gold", GameState.total_shipped_gold)))
	GameState.times_passed_out = maxi(0, int(personal_sync.get("times_passed_out", GameState.times_passed_out)))
	GameState.shipping_bin = {}
	GameState.energy = float(personal_sync.get("energy", GameState.max_energy))
	GameState.health = float(personal_sync.get("health", GameState.max_health))
	GameState.npc_gifts_today = {}
	GameState.animals_cared_today = {}
	if personal_sync.has("available_quests") and typeof(personal_sync["available_quests"]) == TYPE_ARRAY:
		GameState.available_quests.clear()
		for q in (personal_sync["available_quests"] as Array):
			if typeof(q) == TYPE_DICTIONARY:
				GameState.available_quests.append((q as Dictionary).duplicate(true))
	GameState.last_shipping_report = report.duplicate(true)
	GameState.coins_changed.emit(GameState.coins)
	GameState.energy_changed.emit(GameState.energy, GameState.max_energy)
	GameState.health_changed.emit(GameState.health, GameState.max_health)
	GameState.state_changed.emit()
	GameState.day_started.emit(report)
	mp_day_started_synced.emit(report)
	var festival := GameState.get_today_festival()
	if not festival.is_empty():
		GameState.toast_requested.emit("今天是%s！去%s参加祭典吧" % [str(festival["name"]), str(festival["desc"])])
	else:
		GameState.toast_requested.emit("清晨 6:00 · %s" % GameState.get_date_text())
