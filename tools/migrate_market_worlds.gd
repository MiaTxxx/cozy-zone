extends SceneTree

# Offline ENet world copies only. Pass one or more directories containing
# world.json after --. Never replace an input, existing output or private farm.
const OUTPUT := "world.market-v2.json"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var dirs := OS.get_cmdline_user_args()
	if dirs.is_empty():
		push_error("Expected -- <world directory> [other world directories ...]")
		quit(2)
		return
	var gs = root.get_node("GameState")
	root.get_node("AudioManager").set("_server_audio_disabled", true)
	gs.reset_new_game("迁移", "girl", "spring", "sunny")
	gs.set_flag("intro_seen")
	gs.auto_day_cycle = false
	var market = load("res://scenes/world/windmill_market.tscn").instantiate()
	root.add_child(market)
	current_scene = market
	await physics_frame
	await physics_frame
	var failed := 0
	for folder in dirs:
		var source := folder.path_join("world.json")
		var target := folder.path_join(OUTPUT)
		if not FileAccess.file_exists(source) or FileAccess.file_exists(target) or FileAccess.file_exists(target + ".tmp"):
			push_error("Missing input or output already exists in " + folder)
			failed += 1
			continue
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(source))
		if not data is Dictionary or not _convert_world(data, market):
			push_error("Unsupported or crowded world, skipped " + folder)
			failed += 1
			continue
		if not root.get_node("SaveManager")._atomic_write_json(target, data):
			failed += 1
			continue
		print("Converted ", source, " -> ", target)
	print("Market migration copies=", dirs.size() - failed, " failures=", failed)
	quit(int(failed > 0))


func _convert_world(data: Dictionary, market: Node2D) -> bool:
	var gs = root.get_node("GameState")
	var layout = load("res://scripts/world/map_layout.gd")
	if not data.has_all(["current_year", "current_season", "current_day", "tilled_plots", "farm_plots"]):
		return false
	var version: Variant = data.get("version")
	if not _number(version) or version < 1 or version > root.get_node("SaveManager").SAVE_VERSION:
		return false
	var revision: Variant = data.get("map_layout_version", 1)
	if not _number(revision) or revision > layout.VERSION:
		return false
	for key in ["tilled_plots", "farm_plots", "plot_fertilizers"]:
		if not data.get(key, {}) is Dictionary:
			return false
	if not data.get("greenhouse_plots", []) is Array or not data.get("placed_machines", []) is Array:
		return false
	for id in data.get("greenhouse_plots", []):
		if not id is String:
			return false
	for entry in data.tilled_plots.values() + data.get("placed_machines", []):
		if not entry is Dictionary or not entry.get("scene_id") is String:
			return false
		if not _number(entry.get("x")) or not _number(entry.get("y")):
			return false
	# Hydrate only spatial fields. Preserve custom keys, timers and narrative
	# state verbatim instead of rebuilding the snapshot from a fresh game.
	gs.tilled_plots = data.tilled_plots.duplicate(true)
	gs.farm_plots = data.farm_plots.duplicate(true)
	gs.plot_fertilizers = data.get("plot_fertilizers", {}).duplicate(true)
	gs.greenhouse_plots.assign(data.get("greenhouse_plots", []))
	gs.placed_machines.assign(data.get("placed_machines", []).duplicate(true))
	if not layout.recover_market(market):
		return false
	for key in ["tilled_plots", "farm_plots", "plot_fertilizers", "greenhouse_plots", "placed_machines"]:
		if data.has(key):
			data[key] = gs.get(key).duplicate(true)
	data.map_layout_version = layout.VERSION
	return true


func _number(value: Variant) -> bool:
	return (value is float or value is int) and is_finite(value)
