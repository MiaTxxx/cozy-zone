extends Node

signal scene_changed(scene_id: String)

const TITLE_SCENE_PATH := "res://scenes/ui/title_screen.tscn"

const SCENES := {
	"station_path": {
		"path": "res://scenes/world/station_path.tscn",
		"title": "林间小站",
	},
	"stream_valley": {
		"path": "res://scenes/world/stream_valley.tscn",
		"title": "溪流花谷",
	},
	"cottage_yard": {
		"path": "res://scenes/world/cottage_yard.tscn",
		"title": "橡树小屋庭院",
	},
	"whispering_woods": {
		"path": "res://scenes/world/whispering_woods.tscn",
		"title": "微风松林",
	},
	"starlight_hill": {
		"path": "res://scenes/world/starlight_hill.tscn",
		"title": "星光山丘",
	},
	"mirror_lake": {
		"path": "res://scenes/world/mirror_lake.tscn",
		"title": "镜湖浅滩",
	},
	"windmill_market": {
		"path": "res://scenes/world/windmill_market.tscn",
		"title": "风车集市",
	},
	"cottage_interior": {
		"path": "res://scenes/world/cottage_interior.tscn",
		"title": "橡树小屋室内",
	},
	"mine": {
		"path": "res://scenes/world/mine.tscn",
		"title": "松林矿洞",
	},
	"tiny_city": {
		"path": "res://scenes/world/tiny_city.tscn",
		"title": "晴空微缩小镇",
	},
	"tiny_ski": {
		"path": "res://scenes/world/tiny_ski.tscn",
		"title": "云顶滑雪场",
	},
}

var is_transitioning: bool = false
var _fade_layer: CanvasLayer
var _fade_rect: ColorRect


func _ready() -> void:
	# The fade tween is bound to this node: while the tree is paused it stops
	# ticking, the await never resumes and is_transitioning stays true for good
	# (the player is then frozen with every portal dead). Keep the transition
	# machinery running even when the scene it is replacing is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fade_layer = CanvasLayer.new()
	_fade_layer.layer = 100
	add_child(_fade_layer)

	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.08, 0.06, 0.05, 0.0)
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_layer.add_child(_fade_rect)


func get_scene_title(scene_id: String) -> String:
	if SCENES.has(scene_id):
		return str(SCENES[scene_id]["title"])
	return scene_id


func _release_ui_locks() -> void:
	# Every pause/modal/dialogue owner lives in the scene that is about to be
	# freed. Releasing them here is what keeps the new scene from being born
	# frozen (paused tree, or a modal key nobody is left to clear).
	if get_tree().paused:
		get_tree().paused = false
	GameState.clear_open_modals()
	if DialogueManager.is_active:
		DialogueManager.force_close()


func transition_to(scene_id: String, spawn_name: String = "DefaultSpawn", use_saved_position: bool = false) -> void:
	if is_transitioning:
		return
	if not SCENES.has(scene_id):
		push_error("SceneManager: unknown scene_id '%s'" % scene_id)
		return

	is_transitioning = true
	_release_ui_locks()
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	AudioManager.play_sfx("portal_transition", 0.98, 1.02, -2.0)

	var fade_out := create_tween()
	fade_out.tween_property(_fade_rect, "color:a", 1.0, 0.22)
	await fade_out.finished

	var prev_scene_id := GameState.current_scene_id
	var prev_spawn := GameState.pending_spawn_name
	var prev_saved := GameState.use_saved_pos
	GameState.current_scene_id = scene_id
	GameState.pending_spawn_name = spawn_name
	GameState.use_saved_pos = use_saved_position

	var scene_path := str(SCENES[scene_id]["path"])
	var err := get_tree().change_scene_to_file(scene_path)
	if err != OK:
		push_error("SceneManager: failed to load '%s' (err=%d)" % [scene_path, err])
		# Nothing was swapped: a scene_id left pointing at a map that never
		# loaded would make the next autosave record the player in the wrong map.
		GameState.current_scene_id = prev_scene_id
		GameState.pending_spawn_name = prev_spawn
		GameState.use_saved_pos = prev_saved
		_fade_rect.color.a = 0.0
		_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		is_transitioning = false
		return

	await get_tree().process_frame
	await get_tree().process_frame
	scene_changed.emit(scene_id)
	var fade_in := create_tween()
	fade_in.tween_property(_fade_rect, "color:a", 0.0, 0.22)
	await fade_in.finished

	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	is_transitioning = false


func return_to_title() -> void:
	if is_transitioning:
		return
	is_transitioning = true
	_release_ui_locks()
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	AudioManager.play_sfx("portal_transition", 0.98, 1.02, -2.0)

	var fade_out := create_tween()
	fade_out.tween_property(_fade_rect, "color:a", 1.0, 0.22)
	await fade_out.finished

	get_tree().change_scene_to_file(TITLE_SCENE_PATH)
	await get_tree().process_frame

	var fade_in := create_tween()
	fade_in.tween_property(_fade_rect, "color:a", 0.0, 0.22)
	await fade_in.finished

	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	is_transitioning = false
