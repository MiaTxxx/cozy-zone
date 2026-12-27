extends SceneTree

var _passed := 0
var _failed := 0

const TEST_V6 := "user://test_m5_rc_v6.json"
const TEST_V6_BAK := "user://test_m5_rc_v6.json.pre_v7.bak"


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
		print("[PASS] ", label)
	else:
		_failed += 1
		printerr("[FAIL] ", label)


func _cleanup(path: String) -> void:
	var abs_p := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_p):
		DirAccess.remove_absolute(abs_p)


func _initialize() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	# 1. Installer save-safety checks
	var iss := FileAccess.get_file_as_string("res://tools/installer/cozyzone.iss")
	_check(iss.contains('#define AppVersion "0.6.0"'), "Installer AppVersion is 0.6.0")
	_check(not iss.contains("[UninstallDelete]"), "Installer no longer deletes shared save folder on uninstall")
	_check(not iss.contains("checkedonce") and iss.contains('Name: "wipedata"; Description: "{cm:WipeDataTask}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked'), "Installer wipe-data task defaults to unchecked")

	# 2. Export preset version checks
	var cfg := FileAccess.get_file_as_string("res://export_presets.cfg")
	_check(cfg.contains('application/file_version="0.6.0.0"') and cfg.contains('application/product_version="0.6.0.0"'), "export_presets.cfg versions are 0.6.0.0")

	# 3. Default multiplayer endpoint check (ENet=7777, Go WebSocket public server=7778)
	var nm := root.get_node("NetworkManager")
	var host := str(nm.get("DEFAULT_SERVER_HOST")) if "DEFAULT_SERVER_HOST" in nm else str(nm.get("client_host"))
	var ws_port := int(nm.get("DEFAULT_CLIENT_PORT"))
	_check(host == "8.139.5.28" and ws_port == 7778, "Default Go WS public server is 8.139.5.28:7778 (%s:%d)" % [host, ws_port])

	# 4. Upgrade & rollback backup verification on isolated v6 save
	var sm := root.get_node("SaveManager")
	var gs := root.get_node("GameState")
	_cleanup(TEST_V6)
	_cleanup(TEST_V6_BAK)
	var legacy := {
		"version": 6,
		"player_name": "回退测试员",
		"player_gender": "boy",
		"current_scene_id": "cottage_yard",
		"player_pos": {"x": 220, "y": 240},
		"affection": 3,
		"story_flags": {},
		"inventory": {"carrot": 4},
		"picked_flower_ids": [],
		"season": "autumn",
		"day": 15,
		"farmhouse_level": 3,
		"farm_plots": {
			"free_cottage_yard_3_3": {"crop": "pumpkin", "stage": 2, "growth": 0.0, "watered": false},
		},
	}
	var wf := FileAccess.open(TEST_V6, FileAccess.WRITE)
	wf.store_string(JSON.stringify(legacy))
	wf.close()
	var load_res: Dictionary = sm.load_game(TEST_V6)
	_check(bool(load_res.get("ok", false)), "v6 save upgrades and loads cleanly")
	_check(FileAccess.file_exists(TEST_V6_BAK), "Pre-v7 backup file is created for rollback")
	_check(bool(gs.get_farm_plot("free_cottage_yard_3_3").get("legacy_protected", false)), "Legacy crop protected on upgrade")
	# Simulate rollback restore from .pre_v7.bak
	var bak_bytes := FileAccess.get_file_as_bytes(TEST_V6_BAK)
	var rf := FileAccess.open(TEST_V6, FileAccess.WRITE)
	rf.store_buffer(bak_bytes)
	rf.close()
	var prev: Dictionary = sm.get_save_preview(TEST_V6)
	_check(bool(prev.get("ok", false)) and str(prev.get("player_name", "")) == "回退测试员", "Rolled-back backup save previews cleanly")
	_cleanup(TEST_V6)
	_cleanup(TEST_V6_BAK)

	# 5. Complete 4-season story & accessibility constants ready
	var catalog := load("res://scripts/utils/story_event_catalog.gd")
	_check(catalog.EVENTS.size() == 37 and catalog.SHORT_EVENT_IDS.size() == 11, "All 4 chapters (37 events, 11 short neighbor events) present")
	_check(str(gs.ACCESSIBILITY_SETTINGS_PATH) == "user://cozy_zone_accessibility.json", "Accessibility settings use isolated file")

	print("=== M5 RELEASE CANDIDATE VERIFY: passed=%d failed=%d ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
