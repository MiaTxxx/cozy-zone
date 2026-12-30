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
	"market_smithy": {"path": "res://scenes/world/market_smithy.tscn", "title": "阿锻铁匠铺"},
	"market_seeds": {"path": "res://scenes/world/market_seeds.tscn", "title": "青苗种子铺"},
	"mei_home": {"path": "res://scenes/world/mei_home.tscn", "title": "梅婶的红瓦屋"},
	"xing_home": {"path": "res://scenes/world/xing_home.tscn", "title": "杏儿的花窗屋"},
	"smith_loft": {"path": "res://scenes/world/smith_loft.tscn", "title": "阿锻的阁楼"},
	"market_mill": {
		"path": "res://scenes/world/market_mill.tscn",
		"title": "风车磨坊",
	},
	"market_bakery": {
		"path": "res://scenes/world/market_bakery.tscn",
		"title": "麦香面包坊",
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
# A leave-to-title requested while a fade already owns the screen used to be
# dropped outright: the caller (a server drop, the pause menu) then sat in a map
# it had asked to leave, with the player frozen and every portal dead. Remember
# the request and run it as soon as that fade finishes.
var _pending_title_return: bool = false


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

	# Closing the window (X / Alt+F4) bypassed the game entirely: the last
	# sleep/手动保存 could be hours back. Save the live world position on a real
	# close request, then quit; the title screen has nothing to save.
	get_tree().auto_accept_quit = false
	var root_window := get_tree().root
	if root_window != null and not root_window.close_requested.is_connected(_on_window_close_requested):
		root_window.close_requested.connect(_on_window_close_requested)


func _on_window_close_requested() -> void:
	shutdown_for_quit()
	get_tree().quit()


# Clean shutdown for a real window close. A UDP client that just exits stays
# "online" on the server until its ENet timeout: friends see a ghost in the
# online count, and the sleep vote waits for a player who is gone. Closing the
# peer makes the server save and broadcast the leave immediately. A dedicated
# server flushes before stopping; single player saves its world.
func shutdown_for_quit() -> void:
	if NetworkManager.is_client():
		NetworkManager.disconnect_from_server()
		return
	if NetworkManager.is_dedicated_server():
		NetworkManager.stop_dedicated_server()
		return
	save_world_before_quit()


# Returns true when a running single-player world was saved. Multiplayer is
# server-owned (the server flushes on disconnect/30 s), and the title/menus have
# no world to save, so both are no-ops.
func save_world_before_quit(path: String = "") -> bool:
	if NetworkManager.is_multiplayer():
		return false
	var scene := get_tree().current_scene
	if scene == null or not scene.scene_file_path.begins_with("res://scenes/world/"):
		return false
	var player := scene.get_node_or_null("YSortRoot/Player") as Node2D
	if player == null:
		return false
	var target := path if not path.is_empty() else SaveManager.SAVE_PATH
	return SaveManager.save_game(player.global_position, target)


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
		_settle_transition()
		return

	await get_tree().process_frame
	await get_tree().process_frame
	scene_changed.emit(scene_id)
	var fade_in := create_tween()
	fade_in.tween_property(_fade_rect, "color:a", 0.0, 0.22)
	await fade_in.finished

	_settle_transition()


func _settle_transition() -> void:
	# Single exit point for every fade: restores input, clears the busy flag and
	# then honours a leave-to-title request that arrived while we were busy.
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	is_transitioning = false
	if not _pending_title_return:
		return
	_pending_title_return = false
	return_to_title()


func return_to_title() -> void:
	if is_transitioning:
		_pending_title_return = true
		return
	_pending_title_return = false
	# Already home: a leave request that arrives once the title is the live scene
	# (the MP drop timer firing after the pause menu's own return, or a second
	# owner asking for the same exit) used to fade the title to black, rebuild it
	# and drop whatever the player had open on it. Keep the screen they are on.
	var tree_scene := get_tree().current_scene
	if tree_scene != null and tree_scene.scene_file_path == TITLE_SCENE_PATH:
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

	_settle_transition()
