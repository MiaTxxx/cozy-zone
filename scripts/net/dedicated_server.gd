extends Node

# SIGTERM is not delivered as a close request in a headless build (verified: a
# `systemctl restart` leaves world.json untouched), so the timed flush is the only
# safety net. Keep it short so a restart/deploy can never lose minutes of progress.
const AUTO_SAVE_INTERVAL := 30.0

var _auto_save_accum: float = 0.0
var _last_broadcast_clock: int = -1
var _clock_accum: float = 0.0


func _ready() -> void:
	set_process(true)
	_last_broadcast_clock = GameState.clock_minutes
	print("[DedicatedServer] Pure state-authoritative scene ready (no world TileMaps loaded).")


func _process(delta: float) -> void:
	if not NetworkManager.is_dedicated_server():
		return

	# Auto-pause clock when nobody is online so crops don't wither on an empty server
	if NetworkManager.get_online_player_count() > 0:
		_tick_server_clock(delta)
		GameState.tick_gatherables(delta)

	_auto_save_accum += delta
	if _auto_save_accum >= AUTO_SAVE_INTERVAL:
		_auto_save_accum = 0.0
		NetworkManager.save_all_server_state()
		print("[DedicatedServer] Auto-saved world & %d online player(s)." % NetworkManager.get_online_player_count())


func _tick_server_clock(delta: float) -> void:
	if not GameState.auto_day_cycle or delta <= 0.0:
		return
	_clock_accum += delta
	while _clock_accum >= GameState.REAL_SECONDS_PER_CLOCK_TICK:
		_clock_accum -= GameState.REAL_SECONDS_PER_CLOCK_TICK
		GameState.clock_minutes += GameState.CLOCK_TICK_MINUTES
		if GameState.clock_minutes >= GameState.CLOCK_END_MINUTES:
			GameState.clock_minutes = GameState.CLOCK_END_MINUTES
			_last_broadcast_clock = GameState.clock_minutes
			NetworkManager.broadcast_server_clock(GameState.clock_minutes)
			NetworkManager.server_trigger_new_day(true)
			return
		if GameState.clock_minutes != _last_broadcast_clock:
			_last_broadcast_clock = GameState.clock_minutes
			NetworkManager.broadcast_server_clock(GameState.clock_minutes)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		print("[DedicatedServer] Shutdown signal received, flushing saves...")
		NetworkManager.save_all_server_state()
		get_tree().quit(0)
	elif what == NOTIFICATION_EXIT_TREE:
		if NetworkManager.is_dedicated_server():
			NetworkManager.save_all_server_state()
