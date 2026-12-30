extends Node

signal audio_settings_changed

const SETTINGS_PATH := "user://cozy_zone_settings.json"
const SFX_POOL_SIZE := 8
const BLIP_MIN_INTERVAL_MSEC := 360

const BGM_PATHS := {
	"title": "res://assets/audio/bgm/bgm_title.wav",
	"meadow": "res://assets/audio/bgm/bgm_meadow.wav",
	"cottage": "res://assets/audio/bgm/bgm_cottage.wav",
	"spring": "res://assets/audio/bgm/bgm_spring.wav",
	"summer": "res://assets/audio/bgm/bgm_summer.wav",
	"autumn": "res://assets/audio/bgm/bgm_autumn.wav",
	"winter": "res://assets/audio/bgm/bgm_winter.wav",
	"mine": "res://assets/audio/bgm/bgm_mine.wav",
	"town": "res://assets/audio/bgm/bgm_town.wav",
	"ski": "res://assets/audio/bgm/bgm_ski.wav",
}

const AMBIENT_PATHS := {
	"birds_breeze": "res://assets/audio/ambient/amb_birds_breeze.wav",
	"stream_water": "res://assets/audio/ambient/amb_stream_water.wav",
	"winter_wind": "res://assets/audio/ambient/amb_winter_wind.wav",
	"rain_gentle": "res://assets/audio/ambient/amb_rain_gentle.wav",
	"rain_storm": "res://assets/audio/ambient/amb_rain_storm.wav",
}

const SFX_PATHS := {
	"step_grass": "res://assets/audio/sfx/sfx_step_grass.wav",
	"step_dirt": "res://assets/audio/sfx/sfx_step_dirt.wav",
	"step_wood_stone": "res://assets/audio/sfx/sfx_step_wood_stone.wav",
	"step_snow": "res://assets/audio/sfx/sfx_step_snow.wav",
	"ui_click": "res://assets/audio/sfx/sfx_ui_click.wav",
	"ui_cancel": "res://assets/audio/sfx/sfx_ui_cancel.wav",
	"dialogue_open": "res://assets/audio/sfx/sfx_dialogue_open.wav",
	"dialogue_blip": "res://assets/audio/sfx/sfx_dialogue_blip.wav",
	"choice_select": "res://assets/audio/sfx/sfx_choice_select.wav",
	"pickup_flower": "res://assets/audio/sfx/sfx_pickup_flower.wav",
	"affection_up": "res://assets/audio/sfx/sfx_affection_up.wav",
	"portal_transition": "res://assets/audio/sfx/sfx_portal_transition.wav",
	"thunder_rumble": "res://assets/audio/sfx/sfx_thunder_rumble.wav",
	"axe_chop": "res://assets/audio/sfx/sfx_axe_chop.wav",
	"tree_fall": "res://assets/audio/sfx/sfx_tree_fall.wav",
	"pickaxe_hit": "res://assets/audio/sfx/sfx_pickaxe_hit.wav",
	"rock_break": "res://assets/audio/sfx/sfx_rock_break.wav",
	"sword_swing": "res://assets/audio/sfx/sfx_sword_swing.wav",
	"slime_hit": "res://assets/audio/sfx/sfx_slime_hit.wav",
	"slime_die": "res://assets/audio/sfx/sfx_slime_die.wav",
	"water_splash": "res://assets/audio/sfx/sfx_water_splash.wav",
	"hoe_dig": "res://assets/audio/sfx/sfx_hoe_dig.wav",
	"seed_plant": "res://assets/audio/sfx/sfx_seed_plant.wav",
	"harvest_pop": "res://assets/audio/sfx/sfx_harvest_pop.wav",
	"fish_cast": "res://assets/audio/sfx/sfx_fish_cast.wav",
	"fish_bite": "res://assets/audio/sfx/sfx_fish_bite.wav",
	"fish_catch": "res://assets/audio/sfx/sfx_fish_catch.wav",
	"coin_clink": "res://assets/audio/sfx/sfx_coin_clink.wav",
	"eat_crunch": "res://assets/audio/sfx/sfx_eat_crunch.wav",
	"cook_sizzle": "res://assets/audio/sfx/sfx_cook_sizzle.wav",
	"animal_happy": "res://assets/audio/sfx/sfx_animal_happy.wav",
}

var bgm_volume: float = 0.8
var sfx_volume: float = 0.85
var muted: bool = false

var _bgm_streams: Dictionary = {}
var _ambient_streams: Dictionary = {}
var _sfx_streams: Dictionary = {}

var _bgm_a: AudioStreamPlayer
var _bgm_b: AudioStreamPlayer
var _bgm_active_is_a: bool = true
var _current_bgm_id: String = ""
var _bgm_tween: Tween = null

var _amb_breeze: AudioStreamPlayer
var _amb_water: AudioStreamPlayer
var _amb_winter: AudioStreamPlayer
var _amb_rain_gentle: AudioStreamPlayer
var _amb_rain_storm: AudioStreamPlayer
var _breeze_tween: Tween = null
var _water_tween: Tween = null
var _winter_tween: Tween = null
var _rain_gentle_tween: Tween = null
var _rain_storm_tween: Tween = null
var _amb_goal_db: Dictionary = {}   # ambient slot -> level its current fade targets
var _warned_missing: Dictionary = {}  # "bgm:title" style keys already reported
var _current_scene_audio_id: String = ""

var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_start_times: Array[int] = []
var _blip_player: AudioStreamPlayer
var _last_blip_msec: int = -1000
var _initialized: bool = false


var _server_audio_disabled: bool = false


func _is_dedicated_server_run() -> bool:
	if OS.has_feature("dedicated_server"):
		return true
	for a in OS.get_cmdline_args():
		if str(a) == "--dedicated-server":
			return true
	for a in OS.get_cmdline_user_args():
		if str(a) == "--dedicated-server":
			return true
	return false


func _ready() -> void:
	if _is_dedicated_server_run():
		# A 2C2G dedicated server never renders or plays audio: skip decoding every
		# BGM/ambient/SFX stream, which is pure wasted RSS and mixing CPU.
		_server_audio_disabled = true
		_initialized = true
		process_mode = Node.PROCESS_MODE_DISABLED
		return
	_ensure_initialized()


func _exit_tree() -> void:
	stop_all()
	for p in [_bgm_a, _bgm_b, _amb_breeze, _amb_water, _amb_winter, _amb_rain_gentle, _amb_rain_storm, _blip_player]:
		if p != null:
			p.stop()
			p.stream = null
	for p in _sfx_pool:
		if p != null:
			p.stop()
			p.stream = null
	_bgm_streams.clear()
	_ambient_streams.clear()
	_sfx_streams.clear()


func stop_all() -> void:
	_current_bgm_id = ""
	_current_scene_audio_id = ""
	_amb_goal_db.clear()
	for tw in [_bgm_tween, _breeze_tween, _water_tween, _winter_tween, _rain_gentle_tween, _rain_storm_tween]:
		if tw != null and tw.is_valid():
			tw.kill()
	for p in [_bgm_a, _bgm_b, _amb_breeze, _amb_water, _amb_winter, _amb_rain_gentle, _amb_rain_storm, _blip_player]:
		if p != null:
			p.stop()
			if p == _blip_player:
				p.stream = null
	for p in _sfx_pool:
		if p != null:
			p.stop()
			p.stream = null

func _ensure_initialized() -> void:
	if _initialized:
		return
	_initialized = true
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_buses()
	_load_all_streams()
	_setup_players()
	_apply_bus_volumes()
	load_settings()
	if not GameState.season_changed.is_connected(_on_season_changed):
		GameState.season_changed.connect(_on_season_changed)
	if not GameState.weather_changed.is_connected(_on_weather_changed):
		GameState.weather_changed.connect(_on_weather_changed)

func _ensure_buses() -> void:
	for bus_name in ["BGM", "Ambient", "SFX"]:
		var idx := AudioServer.get_bus_index(bus_name)
		if idx < 0:
			AudioServer.add_bus()
			idx = AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bus_name)
		AudioServer.set_bus_send(idx, "Master")


func _load_wav(path: String, looped: bool) -> AudioStreamWAV:
	if not ResourceLoader.exists(path):
		push_warning("AudioManager: audio asset not found at '%s'" % path)
		return null
	var loaded := load(path) as AudioStreamWAV
	if loaded == null:
		push_warning("AudioManager: failed to load AudioStreamWAV at '%s'" % path)
		return null
	if not looped:
		return loaded

	var wav := loaded.duplicate() as AudioStreamWAV
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	if wav.format == AudioStreamWAV.FORMAT_8_BITS or wav.format == AudioStreamWAV.FORMAT_16_BITS:
		var bytes_per_sample := 2 if wav.format == AudioStreamWAV.FORMAT_16_BITS else 1
		var channels := 2 if wav.stereo else 1
		wav.loop_end = int(wav.data.size() / (bytes_per_sample * channels))
	else:
		wav.loop_end = int(round(wav.get_length() * float(wav.mix_rate)))
	return wav


func _load_all_streams() -> void:
	_bgm_streams.clear()
	for k in BGM_PATHS.keys():
		var stream := _load_wav(str(BGM_PATHS[k]), true)
		if stream != null:
			_bgm_streams[k] = stream

	_ambient_streams.clear()
	for k in AMBIENT_PATHS.keys():
		var stream := _load_wav(str(AMBIENT_PATHS[k]), true)
		if stream != null:
			_ambient_streams[k] = stream

	_sfx_streams.clear()
	for k in SFX_PATHS.keys():
		var stream := _load_wav(str(SFX_PATHS[k]), false)
		if stream != null:
			_sfx_streams[k] = stream


func _setup_players() -> void:
	_bgm_a = AudioStreamPlayer.new()
	_bgm_a.name = "BGMPlayerA"
	_bgm_a.bus = "BGM"
	add_child(_bgm_a)

	_bgm_b = AudioStreamPlayer.new()
	_bgm_b.name = "BGMPlayerB"
	_bgm_b.bus = "BGM"
	add_child(_bgm_b)

	_amb_breeze = AudioStreamPlayer.new()
	_amb_breeze.name = "AmbientBreeze"
	_amb_breeze.bus = "Ambient"
	_amb_breeze.stream = _ambient_streams.get("birds_breeze") as AudioStream
	add_child(_amb_breeze)

	_amb_water = AudioStreamPlayer.new()
	_amb_water.name = "AmbientWater"
	_amb_water.bus = "Ambient"
	_amb_water.stream = _ambient_streams.get("stream_water") as AudioStream
	add_child(_amb_water)

	_amb_winter = AudioStreamPlayer.new()
	_amb_winter.name = "AmbientWinter"
	_amb_winter.bus = "Ambient"
	_amb_winter.stream = _ambient_streams.get("winter_wind") as AudioStream
	add_child(_amb_winter)

	_amb_rain_gentle = AudioStreamPlayer.new()
	_amb_rain_gentle.name = "AmbientRainGentle"
	_amb_rain_gentle.bus = "Ambient"
	_amb_rain_gentle.stream = _ambient_streams.get("rain_gentle") as AudioStream
	add_child(_amb_rain_gentle)

	_amb_rain_storm = AudioStreamPlayer.new()
	_amb_rain_storm.name = "AmbientRainStorm"
	_amb_rain_storm.bus = "Ambient"
	_amb_rain_storm.stream = _ambient_streams.get("rain_storm") as AudioStream
	add_child(_amb_rain_storm)

	_sfx_pool.clear()
	_sfx_start_times.clear()
	for i in range(SFX_POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.name = "SFXPlayer_%d" % i
		p.bus = "SFX"
		add_child(p)
		_sfx_pool.append(p)
		_sfx_start_times.append(0)

	_blip_player = AudioStreamPlayer.new()
	_blip_player.name = "DialogueBlipPlayer"
	_blip_player.bus = "SFX"
	_blip_player.stream = _sfx_streams.get("dialogue_blip") as AudioStream
	add_child(_blip_player)


func _get_active_bgm_player() -> AudioStreamPlayer:
	return _bgm_a if _bgm_active_is_a else _bgm_b


func _warn_missing(kind: String, id: String) -> void:
	# A gameplay loop with a typo'd id would otherwise flood stderr every frame;
	# one warning per id still makes the mistake loud without drowning the log.
	var key := kind + ":" + id
	if _warned_missing.has(key):
		return
	_warned_missing[key] = true
	if kind == "bgm":
		push_warning("AudioManager: unknown bgm track_id '%s'" % id)
	else:
		push_warning("AudioManager: unknown sfx_id '%s'" % id)


func get_current_bgm_id() -> String:
	_ensure_initialized()
	return _current_bgm_id


func is_stream_water_playing() -> bool:
	_ensure_initialized()
	return _amb_water != null and _amb_water.playing


func play_bgm(track_id: String, fade_sec: float = 0.6) -> void:
	if _server_audio_disabled:
		return
	_ensure_initialized()
	if not _bgm_streams.has(track_id):
		_warn_missing("bgm", track_id)
		return

	var current_player := _get_active_bgm_player()
	if _current_bgm_id == track_id and current_player.playing:
		return

	if _bgm_tween != null and _bgm_tween.is_valid():
		_bgm_tween.kill()

	var outgoing := current_player
	_bgm_active_is_a = not _bgm_active_is_a
	var incoming := _get_active_bgm_player()
	_current_bgm_id = track_id
	var wanted := _bgm_streams[track_id] as AudioStream
	# Stepping back to the previous track inside the fade window used to call
	# play() on a player that was still playing that very stream, rewinding the
	# music to 0:00. Keep the running playback and only re-target the volume.
	var keep_playback := incoming.playing and incoming.stream == wanted
	if not keep_playback:
		incoming.stream = wanted
	if not is_inside_tree():
		return

	if fade_sec <= 0.01:
		if outgoing.playing:
			outgoing.stop()
		incoming.volume_db = 0.0
		if not keep_playback:
			incoming.play()
		return

	var start_db := -24.0 if outgoing.playing else -16.0
	if not keep_playback:
		incoming.volume_db = start_db
		incoming.play()

	_bgm_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_parallel(true)
	_bgm_tween.tween_property(incoming, "volume_db", 0.0, fade_sec).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if outgoing.playing:
		_bgm_tween.tween_property(outgoing, "volume_db", -38.0, fade_sec).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		_bgm_tween.chain().tween_callback(outgoing.stop)


func _fade_ambient_slot(player: AudioStreamPlayer, slot: String, active: bool, target_db: float, fade_sec: float = 0.6) -> void:
	if player == null or player.stream == null or not player.is_inside_tree():
		return

	# set_scene_audio() runs on every map load *and* on every season/weather
	# change, so the same slot is often re-aimed at the level it is already
	# fading to. Rebuilding the tween every time restarted the fade from its
	# current level, which left beds short of their target while the caller kept
	# re-applying the scene, and churned five tweens per call.
	var goal_db := target_db if active else -40.0
	if _amb_goal_db.has(slot) and is_equal_approx(float(_amb_goal_db[slot]), goal_db):
		# Same destination: an in-flight fade is already heading there and a
		# stopped bed has nothing left to do. Only a bed that should be audible
		# but is not (active, stopped) still needs work here. Without the
		# fade-out half of this guard a caller that re-applies the scene while
		# the bed is still audible (season/weather handlers, the map's
		# set_weather_immediate, per-frame re-applies) rebuilt the -40 dB tween
		# every call, so the fade never reached its end and the outdoor bed kept
		# playing indoors at almost full volume.
		if not active or player.playing:
			return
	_amb_goal_db[slot] = goal_db

	var prev_tw: Tween = null
	match slot:
		"water":
			prev_tw = _water_tween
		"winter":
			prev_tw = _winter_tween
		"rain_gentle":
			prev_tw = _rain_gentle_tween
		"rain_storm":
			prev_tw = _rain_storm_tween
		_:
			prev_tw = _breeze_tween
	if prev_tw != null and prev_tw.is_valid():
		prev_tw.kill()

	var tw: Tween = null
	if active:
		if not player.playing:
			player.volume_db = -24.0
			player.play()
		tw = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(player, "volume_db", target_db, fade_sec).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	else:
		if not player.playing:
			return
		tw = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(player, "volume_db", -40.0, fade_sec).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		tw.tween_callback(player.stop)

	match slot:
		"water":
			_water_tween = tw
		"winter":
			_winter_tween = tw
		"rain_gentle":
			_rain_gentle_tween = tw
		"rain_storm":
			_rain_storm_tween = tw
		_:
			_breeze_tween = tw

func _on_season_changed(_new_season: String) -> void:
	if not _current_scene_audio_id.is_empty():
		set_scene_audio(_current_scene_audio_id)


func _on_weather_changed(_new_weather: String) -> void:
	if not _current_scene_audio_id.is_empty():
		set_scene_audio(_current_scene_audio_id)


func set_scene_audio(scene_id: String) -> void:
	if _server_audio_disabled:
		return
	_ensure_initialized()
	_current_scene_audio_id = scene_id
	var is_winter := (GameState.current_season == "winter")
	var is_light_snow := (GameState.current_weather == "light_snow")
	var is_heavy_snow := (GameState.current_weather == "heavy_snow")
	var is_snow_weather := is_light_snow or is_heavy_snow
	var is_snow_cold := is_winter or is_snow_weather
	var is_rainy := (GameState.current_weather == "rainy")
	var is_storm := (GameState.current_weather == "thunderstorm")
	var is_wet := is_rainy or is_storm
	var winter_db := -4.5 if (is_winter or is_heavy_snow) else -9.5
	var season_bgm: String = GameState.current_season if _bgm_streams.has(GameState.current_season) else "meadow"
	match scene_id:
		"title":
			play_bgm("title")
			_fade_ambient_slot(_amb_breeze, "breeze", not is_snow_cold, -10.0)
			_fade_ambient_slot(_amb_winter, "winter", is_snow_cold, -8.5 if (is_winter or is_heavy_snow) else -12.0)
			_fade_ambient_slot(_amb_water, "water", false, -40.0)
			_fade_ambient_slot(_amb_rain_gentle, "rain_gentle", false, -40.0)
			_fade_ambient_slot(_amb_rain_storm, "rain_storm", false, -40.0)
		"stream_valley", "mirror_lake":
			play_bgm(season_bgm)
			_fade_ambient_slot(_amb_breeze, "breeze", not is_snow_cold, -11.0 if is_wet else -5.0)
			_fade_ambient_slot(_amb_winter, "winter", is_snow_cold, winter_db)
			_fade_ambient_slot(_amb_water, "water", true, -5.5 if is_snow_cold else -2.0)
			_fade_ambient_slot(_amb_rain_gentle, "rain_gentle", is_rainy, -4.5)
			_fade_ambient_slot(_amb_rain_storm, "rain_storm", is_storm, -3.5)
		"mine":
			play_bgm("mine" if _bgm_streams.has("mine") else "cottage")
			_fade_ambient_slot(_amb_breeze, "breeze", false, -40.0)
			_fade_ambient_slot(_amb_winter, "winter", false, -40.0)
			_fade_ambient_slot(_amb_water, "water", false, -40.0)
			_fade_ambient_slot(_amb_rain_gentle, "rain_gentle", false, -40.0)
			_fade_ambient_slot(_amb_rain_storm, "rain_storm", false, -40.0)
		"cottage_interior", "market_mill", "market_bakery", "market_smithy", "market_seeds", "smith_loft", "mei_home", "xing_home":
			play_bgm("cottage")
			_fade_ambient_slot(_amb_breeze, "breeze", false, -40.0)
			_fade_ambient_slot(_amb_winter, "winter", false, -40.0)
			_fade_ambient_slot(_amb_water, "water", false, -40.0)
			_fade_ambient_slot(_amb_rain_gentle, "rain_gentle", false, -40.0)
			_fade_ambient_slot(_amb_rain_storm, "rain_storm", false, -40.0)
		"tiny_ski":
			play_bgm("ski" if _bgm_streams.has("ski") else "meadow")
			_fade_ambient_slot(_amb_breeze, "breeze", false, -40.0)
			_fade_ambient_slot(_amb_winter, "winter", true, -4.5)
			_fade_ambient_slot(_amb_water, "water", false, -40.0)
			_fade_ambient_slot(_amb_rain_gentle, "rain_gentle", false, -40.0)
			_fade_ambient_slot(_amb_rain_storm, "rain_storm", false, -40.0)
		"tiny_city":
			play_bgm("town" if _bgm_streams.has("town") else "cottage")
			_fade_ambient_slot(_amb_breeze, "breeze", not is_snow_cold, -11.0 if is_wet else -4.0)
			_fade_ambient_slot(_amb_winter, "winter", is_snow_cold, winter_db)
			_fade_ambient_slot(_amb_water, "water", false, -40.0)
			_fade_ambient_slot(_amb_rain_gentle, "rain_gentle", is_rainy, -4.5)
			_fade_ambient_slot(_amb_rain_storm, "rain_storm", is_storm, -3.5)
		"cottage_yard", "starlight_hill", "windmill_market", "station_path", "whispering_woods", _:
			play_bgm(season_bgm)
			_fade_ambient_slot(_amb_breeze, "breeze", not is_snow_cold, -11.0 if is_wet else -4.0)
			_fade_ambient_slot(_amb_winter, "winter", is_snow_cold, winter_db)
			_fade_ambient_slot(_amb_water, "water", false, -40.0)
			_fade_ambient_slot(_amb_rain_gentle, "rain_gentle", is_rainy, -4.5)
			_fade_ambient_slot(_amb_rain_storm, "rain_storm", is_storm, -3.5)
func play_sfx(sfx_id: String, pitch_min: float = 0.96, pitch_max: float = 1.04, volume_offset_db: float = 0.0) -> void:
	if _server_audio_disabled:
		return
	_ensure_initialized()
	if not _sfx_streams.has(sfx_id):
		_warn_missing("sfx", sfx_id)
		return
	if _sfx_pool.is_empty() or not is_inside_tree():
		return

	var chosen_idx := -1
	for i in range(_sfx_pool.size()):
		if not _sfx_pool[i].playing:
			chosen_idx = i
			break
	if chosen_idx < 0:
		chosen_idx = 0
		var oldest := _sfx_start_times[0]
		for i in range(1, _sfx_start_times.size()):
			if _sfx_start_times[i] < oldest:
				oldest = _sfx_start_times[i]
				chosen_idx = i

	var player := _sfx_pool[chosen_idx]
	_sfx_start_times[chosen_idx] = Time.get_ticks_usec()
	player.stream = _sfx_streams[sfx_id] as AudioStream
	# AudioStreamPlayer rejects pitch_scale <= 0 with an engine error and keeps
	# the voice's previous pitch, so a bad call would log per shot and play at
	# whatever pitch the stolen voice last used.
	var lo := clampf(minf(pitch_min, pitch_max), 0.01, 16.0)
	var hi := clampf(maxf(pitch_min, pitch_max), 0.01, 16.0)
	player.pitch_scale = lo if is_equal_approx(lo, hi) else randf_range(lo, hi)
	player.volume_db = volume_offset_db
	player.play()


func play_footstep(surface: String) -> void:
	if _server_audio_disabled:
		return
	_ensure_initialized()
	var sfx_id := "step_grass"
	if surface == "wood_stone":
		sfx_id = "step_wood_stone"
	elif surface == "dirt":
		sfx_id = "step_dirt"
	elif surface == "snow":
		sfx_id = "step_snow"
	play_sfx(sfx_id, 0.96, 1.04, -6.0)


func play_dialogue_blip(voice_kind: String = "narrator") -> void:
	if _server_audio_disabled:
		return
	_ensure_initialized()
	if _blip_player == null or _blip_player.stream == null or not _blip_player.is_inside_tree():
		return
	var now := Time.get_ticks_msec()
	if now - _last_blip_msec < BLIP_MIN_INTERVAL_MSEC:
		return
	_last_blip_msec = now

	var pitch := 1.0
	match voice_kind:
		"girl": pitch = 1.05
		"boy": pitch = 0.97
		"elder_m": pitch = 0.91
		"elder_f": pitch = 0.95
	_blip_player.pitch_scale = pitch
	_blip_player.volume_db = -6.0
	_blip_player.play()


func _apply_linear_to_bus(bus_name: String, linear: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	if linear <= 0.001:
		AudioServer.set_bus_mute(idx, true)
	else:
		AudioServer.set_bus_mute(idx, false)
		AudioServer.set_bus_volume_db(idx, linear_to_db(linear))


func _apply_bus_volumes() -> void:
	AudioServer.set_bus_mute(0, muted)
	_apply_linear_to_bus("BGM", bgm_volume)
	_apply_linear_to_bus("SFX", sfx_volume)
	_apply_linear_to_bus("Ambient", sfx_volume)


func set_bgm_volume(linear: float, persist: bool = true, path: String = SETTINGS_PATH) -> void:
	_ensure_initialized()
	bgm_volume = clampf(linear, 0.0, 1.0)
	_apply_bus_volumes()
	if persist:
		save_settings(path)
	audio_settings_changed.emit()


func set_sfx_volume(linear: float, persist: bool = true, path: String = SETTINGS_PATH) -> void:
	_ensure_initialized()
	sfx_volume = clampf(linear, 0.0, 1.0)
	_apply_bus_volumes()
	if persist:
		save_settings(path)
	audio_settings_changed.emit()


func set_muted(is_muted: bool, persist: bool = true, path: String = SETTINGS_PATH) -> void:
	_ensure_initialized()
	muted = is_muted
	_apply_bus_volumes()
	if persist:
		save_settings(path)
	audio_settings_changed.emit()


func save_settings(path: String = SETTINGS_PATH) -> bool:
	_ensure_initialized()
	var payload := {
		"bgm_volume": bgm_volume,
		"sfx_volume": sfx_volume,
		"muted": muted,
	}
	# The sliders persist on every value change, so an in-place write killed
	# mid-store would leave truncated JSON and silently reset the user's volume
	# and mute state on the next launch. Write a temp file and rename it into
	# place, the same way SaveManager saves (rename_absolute is atomic).
	var abs_path := ProjectSettings.globalize_path(path)
	var tmp_path := abs_path + ".tmp"
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		push_warning("AudioManager: failed to open settings path '%s' for writing" % tmp_path)
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	file.flush()
	file.close()
	var rename_err := DirAccess.rename_absolute(tmp_path, abs_path)
	if rename_err != OK:
		# Godot's rename replaces an existing target on every shipped platform
		# (verified on Windows), so a failure here means a locked or full disk,
		# not "cannot overwrite". Deleting the old file first would make the
		# transient failure destroy the only valid settings copy: keep it, leave
		# the payload in <path>.tmp and retry on the next change.
		push_warning("AudioManager: failed to rename settings file into place: %s (err=%d)" % [abs_path, rename_err])
		return false
	return true


func load_settings(path: String = SETTINGS_PATH) -> bool:
	_ensure_initialized()
	if not FileAccess.file_exists(path):
		_apply_bus_volumes()
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		_apply_bus_volumes()
		return false
	var text := file.get_as_text()
	file.close()

	# JSON.parse_string() logs a bare engine error on a truncated file; parse()
	# returns the code instead so the failure names the file and the caller keeps
	# its current values (the corrupt bytes stay on disk for inspection).
	var json := JSON.new()
	var parse_err := json.parse(text)
	var parsed: Variant = json.data if parse_err == OK else null
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("AudioManager: settings file '%s' is not valid JSON (err=%d); keeping current volumes" % [path, parse_err])
		_apply_bus_volumes()
		return false

	var d := parsed as Dictionary
	if d.has("bgm_volume") and (typeof(d["bgm_volume"]) == TYPE_FLOAT or typeof(d["bgm_volume"]) == TYPE_INT):
		bgm_volume = clampf(float(d["bgm_volume"]), 0.0, 1.0)
	if d.has("sfx_volume") and (typeof(d["sfx_volume"]) == TYPE_FLOAT or typeof(d["sfx_volume"]) == TYPE_INT):
		sfx_volume = clampf(float(d["sfx_volume"]), 0.0, 1.0)
	if d.has("muted") and typeof(d["muted"]) == TYPE_BOOL:
		muted = bool(d["muted"])

	_apply_bus_volumes()
	audio_settings_changed.emit()
	return true
