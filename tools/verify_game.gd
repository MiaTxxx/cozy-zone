@tool
extends SceneTree

const TEST_SAVE_PATH := "user://verify_test_save.json"
const TEST_AUDIO_SETTINGS_PATH := "user://verify_test_audio_settings.json"
var _failures: Array[String] = []
var gs: Node
var sm: Node
var dm: Node
var am: Node


class _SlimeStubPlayer extends Node2D:
	var hits: int = 0
	var amounts: Array[float] = []

	func take_damage(amount: float, _from_pos: Vector2 = Vector2.ZERO) -> void:
		hits += 1
		amounts.append(float(amount))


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
	process_frame.connect(_run_verification, CONNECT_ONE_SHOT)


func _run_verification() -> void:
	gs = root.get_node("GameState")
	am = root.get_node("AudioManager")
	sm = root.get_node("SaveManager")
	dm = root.get_node("DialogueManager")
	_test_game_state_and_story_formatting()
	_test_scenes_structure()
	_test_story_loop_and_affection()
	_test_save_and_load_roundtrip()
	_test_save_hardening()
	_test_save_persistence_guards()
	await _test_hud_guards()
	await _test_hud_surface_guards()
	await _test_ui_layout_guards()
	await _test_slime_guards()
	await _test_vfx_lifecycle()
	await _test_dedicated_server_guards()
	await _test_animal_crate_guards()
	_test_save_migration_legacy_calendar()
	_test_mine_ladder_save_and_new_day()
	_test_input_map_gamepad_coverage()
	_test_content_invariants()
	_test_story_data_guards()
	_test_economy_faucet_guards()
	_test_inventory_guards()
	_test_ski_reward_cap()
	await _test_backpack_hotbar_guards()
	await _test_backpack_modal_guards()
	await _test_machine_guards()
	await _test_farm_plot_guards()
	await _test_farm_harvest_repeat_guard()
	await _test_quest_schema_fallbacks()
	_test_economy_quest_guards()
	await _test_quest_journal_guards()
	_test_recipe_data_guards()
	await _test_mine_floor_reentry()
	await _test_mine_floor_guards()
	await _test_spawn_clearance()
	await _test_player_tool_guards()
	await _test_player_body_guards()
	await _test_player_interaction_camera_guards()
	await _test_gather_node_guards()
	await _test_gatherable_facility_and_fishing_guards()
	await _test_npc_actor_guards()
	await _test_npc_schedule_targets()
	await _test_boat_guards()
	await _test_day_summary_guards()
	await _test_day_ui_guards()
	await _test_overlay_invariants()
	await _test_shop_modal_ownership()
	await _test_shop_flow_guards()
	await _test_pause_menu_guards()
	await _test_elevator_modal_ownership()
	await _test_pause_menu_modal_guard()
	await _test_portal_transition_guards()
	await _test_scene_soak_guards()
	await _test_flower_request_retry()
	await _test_arrival_story_hooks()
	await _test_title_continue_error()
	await _test_title_frontend_guards()
	await _test_mp_new_day_ladder_guards()
	await _test_cooking_guards()
	await _test_community_center_guards()
	await _test_crafting_guards()
	await _test_shop_focus_guards()
	await _test_craft_panel_focus_guards()
	await _test_vehicle_portal_guards()
	await _test_sit_and_sign_guards()
	await _test_quest_board_guards()
	await _test_backpack_focus_guards()
	await _test_villager_gift_guards()
	await _test_mp_gift_guards()
	await _test_fishing_input_guards()
	await _test_hotbar_access_guards()
	await _test_pause_overlay_entries_guards()
	await _test_panel_scroll_focus_guards()
	await _test_tool_visual_guards()
	await _test_day_flow_guards()
	await _test_chest_forage_guards()
	await _test_slime_mine_combat_guards()
	await _test_audio_settings_guards()
	await _test_hud_chat_clock_guards()
	await _test_scene_fade_guards()
	await _test_companion_hooks_guards()
	await _test_fishing_payout_guards()
	await _test_gather_payout_guards()
	await _test_machine_node_guards()
	await _test_machine_server_interact_guards()
	await _test_story_effect_guards()
	await _test_farm_plot_mp_guards()
	await _test_rpc_payload_fuzz_guards()
	await _test_overlay_priority_guards()
	await _test_remote_player_state_guards()
	await _test_bag_outfit_guards()
	await _test_tree_wood_accounting_guards()
	await _test_chair_seat_guards()
	await _test_animal_care_guards()
	await _test_boat_row_guards()
	await _test_quest_history_guards()
	await _test_vfx_lifecycle_guards2()
	await _test_weather_particle_guards()
	await _test_ski_race_guards()
	await _test_hud_layout_720_guards()
	await _test_bars_guards()
	await _test_drag_preview_guards()
	await _test_shop_mp_guards()
	await _test_mine_ladder_floor_guards()
	await _test_portal_elevator_guards()
	await _test_creation_overwrite_guards()
	await _test_daily_reset_guards()
	await _test_exit_cleanup_guards()
	await _test_save_record_edges_guards()
	await _test_dialogue_ui_guards()
	await _test_quest_board_mp_guards()
	await _test_community_mp_guards()
	await _test_npc_schedule_sweep_guards()
	await _test_camera_bounds_guards()
	await _test_ui_resolutions_guards()
	await _test_craft_cook_input_guards()
	await _test_overlay_close_parity_guards()
	await _test_title_modal_back_guards()
	await _test_overlay_churn_guards()
	await _test_stacked_overlays_guards()
	await _test_day_summary_disconnect_guards()
	await _test_world_input_fuzz_guards()
	await _test_keypad_enter_interact_guards()
	await _test_disabled_button_contrast_guard()
	await _test_slider_focus_affordance_guard()
	await _test_mp_chat_bubble_guards()
	await _test_mp_death_settle_guard()
	await _test_long_season_cycle_guards()
	await _test_overlay_layer_guards()
	await _test_close_save_guards()
	await _test_mp_quest_payout_guard()
	await _test_lobby_guards()
	await _test_dialogue_exits()
	await _test_dialogue_runtime_walk()
	await _test_story_credit_guards()
	_test_ui_instantiation()
	_test_remote_player_poses()
	await _test_character_sprite_guards()
	await _test_remote_and_slime_guards()
	await _test_tool_ownership()
	_test_audio_system()
	await _test_audio_regressions()
	await _test_audio_lifecycle_guards()
	await _test_weather_fx_guards()
	await _test_world_daynight_guards()
	_test_shader_guards()
	_test_four_seasons_system()
	_test_villagers_and_story_arc()
	_test_seven_maps_and_weather_system()
	_test_sunnyside_farmstead()
	await _test_full_asset_pack_expansion()
	await _test_calendar_snow_and_ecology()
	await _test_visual_polish()
	await _test_stardew_hud_title_walk_and_map_polish()
	await _test_farm_plot_seeding_visuals()
	await _test_fishing_pauses()
	await _test_fishing_minigame_guards()
	_test_security_limits_match_docs()
	_test_network_snapshot_guards()
	_test_mp_day_transition_guards()
	_test_project_bootable()
	_test_valid_node_table()
	for temp_path in [TEST_SAVE_PATH, TEST_AUDIO_SETTINGS_PATH]:
		if FileAccess.file_exists(temp_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_path))
	await _stop_and_verify_audio()
	_assert_eq(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), 0.0,
		"No orphan controls or scene nodes survive the regression suite")
	if _failures.is_empty():
		print("ALL VERIFICATION CHECKS PASSED!")
		quit(0)
	else:
		push_error("VERIFICATION FAILED with %d error(s)." % _failures.size())
		quit(1)


func _stop_and_verify_audio() -> void:
	# The mixer releases playbacks asynchronously. Wait for the actual objects
	# instead of assuming that a fixed number of headless frames is enough.
	var playbacks: Array[WeakRef] = []
	for player in am.get_children():
		if player is AudioStreamPlayer and player.has_stream_playback():
			playbacks.append(weakref(player.get_stream_playback()))
	am.stop_all()
	var deadline := Time.get_ticks_msec() + 2000
	while not playbacks.is_empty() and Time.get_ticks_msec() < deadline:
		await process_frame
		for i in range(playbacks.size() - 1, -1, -1):
			if playbacks[i].get_ref() == null:
				playbacks.remove_at(i)
	_assert_eq(playbacks.size(), 0, "The mixer releases stopped audio playbacks")


func _reset_ui_state() -> void:
	# Overlay sections must not inherit another section's pause or modal key: the
	# product guards read both, and a leftover makes a correct refusal look like a
	# broken panel (or vice versa).
	paused = false
	gs.clear_open_modals()


func _test_game_state_and_story_formatting() -> void:
	gs.reset_new_game("阿哲", "boy")
	_assert_eq(gs.game_title, "Cozy Zone", "Fixed game title is Cozy Zone")
	_assert_eq(gs.player_name, "阿哲", "Custom player name stored")
	_assert_eq(gs.get_companion_name(), "苏晴", "Boy player gets companion 苏晴")
	_assert_eq(gs.get_companion_gender(), "girl", "Boy player gets girl companion")

	var story_data_script := load("res://scripts/utils/story_data.gd")
	var intro: Dictionary = story_data_script.get_story("intro_arrival")
	var pages: Array = intro.get("pages", [])
	_assert_true(pages.size() >= 2, "intro_arrival has >=2 pages")
	var p0 := str(gs.format_story_text(str(pages[0]["text"])))
	var p1 := str(gs.format_story_text(str(pages[1]["text"])))
	_assert_true("Cozy Zone" in p0, "Intro page 0 includes Cozy Zone game title")
	_assert_true("阿哲" in p1, "Intro page 1 includes custom player name")

	# Girl fallback test
	gs.reset_new_game("", "girl")
	_assert_eq(gs.game_title, "Cozy Zone", "Game title stays Cozy Zone")
	_assert_eq(gs.player_name, "苏晴", "Empty girl name falls back to 苏晴")
	_assert_eq(gs.get_companion_name(), "林阳", "Girl player gets companion 林阳")
func _test_scenes_structure() -> void:
	# 1. station_path
	var stn_packed := load("res://scenes/world/station_path.tscn") as PackedScene
	_assert_true(stn_packed != null, "station_path.tscn loads")
	var stn := stn_packed.instantiate()
	_assert_true(stn.get_node_or_null("Spawns/DefaultSpawn") != null, "station_path has DefaultSpawn")
	_assert_true(stn.get_node_or_null("Spawns/FromValley") != null, "station_path has FromValley")
	var stn_portal := stn.get_node_or_null("Portals/ToStreamValley")
	_assert_true(stn_portal != null, "station_path has ToStreamValley portal")
	_assert_eq(stn_portal.get("target_scene_id"), "stream_valley", "station portal targets stream_valley")
	_assert_true(stn.get_node_or_null("YSortRoot/CompanionNPC") != null, "station_path has CompanionNPC")
	stn.free()

	# 2. stream_valley
	var val_packed := load("res://scenes/world/stream_valley.tscn") as PackedScene
	_assert_true(val_packed != null, "stream_valley.tscn loads")
	var val := val_packed.instantiate()
	var ground := val.get_node_or_null("GroundLayer") as TileMapLayer
	_assert_true(ground != null, "stream_valley has GroundLayer")
	var bridge_atlas := ground.get_cell_atlas_coords(Vector2i(52, 31))
	_assert_eq(bridge_atlas, Vector2i(0, 3), "stream_valley bridge tile (0,3) placed at stream crossing")
	var flowers_found := 0
	var ysort_val := val.get_node_or_null("YSortRoot")
	for c in ysort_val.get_children():
		if str(c.name).begins_with("valley_flower_"):
			flowers_found += 1
	_assert_true(flowers_found >= 3, "stream_valley has >= 3 FlowerPickup nodes")
	val.free()

	# 3. cottage_yard
	var yard_packed := load("res://scenes/world/cottage_yard.tscn") as PackedScene
	_assert_true(yard_packed != null, "cottage_yard.tscn loads")
	var yard := yard_packed.instantiate()
	_assert_true(yard.get_node_or_null("YSortRoot/BenchInteractable") != null, "cottage_yard has BenchInteractable")
	_assert_true(yard.get_node_or_null("YSortRoot/CompanionNPC") != null, "cottage_yard has CompanionNPC")
	yard.free()


func _test_story_loop_and_affection() -> void:
	gs.reset_new_game("阿哲", "boy")
	var story_data_script := load("res://scripts/utils/story_data.gd")

	# First station meeting choice
	var stn_story: Dictionary = story_data_script.get_story("companion_station_first")
	var stn_choices: Array = stn_story.get("choices", [])
	_assert_eq(stn_choices.size(), 2, "Station meeting has 2 choices")
	dm.apply_choice_effects(stn_choices[0])
	_assert_true(bool(gs.get_flag("met_companion", false)), "met_companion flag set")
	_assert_true(gs.affection > 0, "affection increased after first meeting")

	# Pick flower in valley
	gs.mark_flower_picked("valley_flower_1")
	_assert_eq(gs.get_item_count("wildflower"), 1, "Wildflower collected")
	_assert_true(gs.is_flower_picked("valley_flower_1"), "Picked flower id recorded")

	# Gift flower in yard
	var yard_story: Dictionary = story_data_script.get_story("companion_yard_greet")
	var yard_choices: Array = yard_story.get("choices", [])
	_assert_eq(yard_choices.size(), 3, "Yard greet includes flower gift, seasonal chat, and daily chat")
	var prev_aff := int(gs.affection)
	dm.apply_choice_effects(yard_choices[0])
	_assert_eq(gs.get_item_count("wildflower"), 0, "Wildflower consumed on gift")
	_assert_true(bool(gs.get_flag("gave_flower", false)), "gave_flower flag set")
	_assert_eq(gs.affection, prev_aff + 3, "Affection +3 on flower gift")


func _test_dialogue_exits() -> void:
	_reset_ui_state()
	# A. One dialogue = one dialogue_finished, however many exits run.
	var dlg_fin: Array = []
	var dlg_on_fin := func(id: String) -> void: dlg_fin.append(id)
	dm.dialogue_finished.connect(dlg_on_fin)
	dm.force_close()
	dm.start_story("intro_arrival")
	dm.force_close()
	var dlg_after_abort := dlg_fin.size()
	dm.call("_close_dialogue")
	dm.force_close()
	dm.dialogue_finished.disconnect(dlg_on_fin)
	_assert_eq(dlg_after_abort, 1, "aborting a dialogue emits dialogue_finished once")
	_assert_eq(dlg_fin.size(), 1, "closing an already-finished dialogue emits nothing (no empty story id)")
	_assert_eq(str(dlg_fin[0]), "intro_arrival", "abort reports the aborted story id")

	# B. A monologue requested while a modal pauses the tree must wait for unpause.
	paused = true
	dm.show_monologue("暂停时的独白")
	var dlg_hidden: bool = not dm._box.visible
	paused = false
	await process_frame
	await process_frame
	var dlg_shown: bool = dm._box.visible
	dm.force_close()
	_assert_true(dlg_hidden, "monologue requested while paused stays hidden behind the modal")
	_assert_true(dlg_shown, "queued monologue appears once the tree unpauses")
	_assert_true(not dm.is_active, "queued monologue closes cleanly")

	# C. Esc on a page that owns choices ends the dialogue exactly once.
	var dlg_esc := [0]
	var dlg_on_esc := func(_id: String) -> void: dlg_esc[0] += 1
	dm.dialogue_finished.connect(dlg_on_esc)
	dm.start_story("companion_station_first")
	dm._box.call("_finish_typing")
	dm.call("_on_box_advance_requested")
	dm._box.call("_finish_typing")
	_assert_eq(dm._page_choices.size(), 2, "choice page exposes both choices")
	var dlg_cancel := InputEventAction.new()
	dlg_cancel.action = "ui_cancel"
	dlg_cancel.pressed = true
	dm._box.call("_input", dlg_cancel)
	dm.call("_close_dialogue")
	dm.dialogue_finished.disconnect(dlg_on_esc)
	_assert_eq(dlg_esc[0], 1, "Esc on a choice page emits dialogue_finished exactly once")
	_assert_true(not dm.is_active, "Esc clears DialogueManager.is_active")


func _test_save_and_load_roundtrip() -> void:
	gs.current_scene_id = "cottage_yard"
	var ok_save := bool(sm.save_game(Vector2(210, 140), TEST_SAVE_PATH))
	_assert_true(ok_save, "SaveManager.save_game returns true")
	_assert_true(bool(sm.has_save(TEST_SAVE_PATH)), "SaveManager.has_save returns true")

	# Wipe current state completely
	gs.reset_new_game("路人", "girl")
	_assert_eq(gs.player_name, "路人", "State wiped before load")

	var loaded: Dictionary = sm.load_game(TEST_SAVE_PATH)
	_assert_true(bool(loaded.get("ok", false)), "SaveManager.load_game succeeds")
	_assert_eq(gs.game_title, "Cozy Zone", "Game title strictly Cozy Zone after load")
	_assert_eq(gs.player_name, "阿哲", "Restored custom player name")
	_assert_eq(gs.player_gender, "boy", "Restored player gender")
	_assert_eq(gs.current_scene_id, "cottage_yard", "Restored scene_id")
	_assert_eq(gs.pending_saved_pos, Vector2(210, 140), "Restored saved player_pos")
	_assert_true(gs.use_saved_pos, "use_saved_pos enabled on load")
	_assert_true("valley_flower_1" in gs.picked_flower_ids, "Restored picked_flower_ids")
	_assert_true(bool(gs.get_flag("gave_flower", false)), "Restored story_flags")


func _write_json_fixture(path: String, data: Dictionary) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data))
	file.close()
	return true


func _legacy_save_fixture(extra: Dictionary) -> Dictionary:
	var data := {
		"game_title": "Cozy Zone",
		"player_name": "旧档",
		"player_gender": "girl",
		"current_scene_id": "station_path",
		"player_pos": {"x": 96.0, "y": 152.0},
		"affection": 0,
		"story_flags": {},
		"inventory": {},
		"picked_flower_ids": [],
	}
	data.merge(extra, true)
	return data


func _test_save_migration_legacy_calendar() -> void:
	# Version 1 predates the "version" key and stores the calendar under
	# current_* names. Without the migration the loader silently resets old
	# saves to spring/year 1/day 1/sunny.
	var v1 := _legacy_save_fixture({
		"current_season": "autumn",
		"current_weather": "rainy",
		"current_year": 2,
		"current_day": 17,
	})
	_assert_true(_write_json_fixture(TEST_SAVE_PATH, v1), "Legacy v1 fixture written")
	var v1_res: Dictionary = sm.load_game(TEST_SAVE_PATH)
	_assert_true(bool(v1_res.get("ok", false)), "Legacy v1 save without version key loads")
	_assert_eq(gs.current_season, "autumn", "v1 save migrates current_season -> season")
	_assert_eq(gs.current_year, 2, "v1 save migrates current_year -> year")
	_assert_eq(gs.current_day, 17, "v1 save migrates current_day -> day")
	_assert_eq(gs.current_weather, "rainy", "v1 save migrates current_weather -> weather")

	# Version 5 still uses the current_* calendar keys and must migrate too.
	var v5 := _legacy_save_fixture({
		"version": 5,
		"current_season": "winter",
		"current_weather": "light_snow",
		"current_year": 4,
		"current_day": 9,
	})
	_assert_true(_write_json_fixture(TEST_SAVE_PATH, v5), "Legacy v5 fixture written")
	var v5_res: Dictionary = sm.load_game(TEST_SAVE_PATH)
	_assert_true(bool(v5_res.get("ok", false)), "Legacy v5 save loads")
	_assert_eq(gs.current_season, "winter", "v5 save restores season")
	_assert_eq(gs.current_year, 4, "v5 save restores year")
	_assert_eq(gs.current_day, 9, "v5 save restores day")
	_assert_eq(gs.current_weather, "light_snow", "v5 save restores weather")


func _test_mine_ladder_save_and_new_day() -> void:
	gs.reset_new_game("梯子测试", "boy", "spring")
	_assert_true(gs.mine_ladders.is_empty(), "New game starts with no recorded ladders")
	gs.record_mine_ladder(3, Vector2(123.5, 456.25))
	gs.record_mine_ladder(7, Vector2(-8.0, 64.0))
	_assert_true(sm.save_game(Vector2(210, 140), TEST_SAVE_PATH), "Save with mine ladders succeeds")
	gs.reset_new_game("清空", "girl", "spring")
	_assert_true(gs.mine_ladders.is_empty(), "Reset clears mine ladders before reload")
	_assert_true(bool(sm.load_game(TEST_SAVE_PATH).get("ok", false)), "Load with mine ladders succeeds")
	_assert_eq(gs.mine_ladders.get(3), Vector2(123.5, 456.25), "Floor 3 ladder position survives reload")
	_assert_eq(gs.mine_ladders.get(7), Vector2(-8.0, 64.0), "Floor 7 ladder position survives reload")
	gs.sleep_to_next_day()
	_assert_true(gs.mine_ladders.is_empty(), "Starting a new day clears the revealed ladders")


func _test_input_map_gamepad_coverage() -> void:
	for action in ["move_up", "move_down", "move_left", "move_right", "interact", "pause_menu"]:
		_assert_true(InputMap.has_action(action), "InputMap defines action '%s'" % action)
	for button_action in ["interact", "pause_menu", "ui_accept", "ui_cancel"]:
		var has_joy_button := false
		for ev in InputMap.action_get_events(button_action):
			if ev is InputEventJoypadButton:
				has_joy_button = true
				break
		_assert_true(has_joy_button, "Action '%s' has a joypad button event" % button_action)
	for axis_action in ["move_up", "move_down", "move_left", "move_right"]:
		var has_joy_axis := false
		for ev in InputMap.action_get_events(axis_action):
			if ev is InputEventJoypadMotion:
				has_joy_axis = true
				break
		_assert_true(has_joy_axis, "Movement action '%s' has a joypad axis event" % axis_action)


func _test_content_invariants() -> void:
	var story_data_script := load("res://scripts/utils/story_data.gd")

	# The two-heart companion event must hand over a real item, not just text.
	gs.reset_new_game("内容测试", "boy", "spring")
	var heart: Dictionary = story_data_script.get_story("companion_heart_2")
	var heart_choices: Array = heart.get("choices", [])
	_assert_true(not heart_choices.is_empty(), "companion_heart_2 offers a choice")
	if not heart_choices.is_empty():
		var gift: Dictionary = (heart_choices[0] as Dictionary).get("give_item", {})
		var gift_id := str(gift.get("id", ""))
		var gift_amount := int(gift.get("amount", 0))
		_assert_true(not gift_id.is_empty() and gift_amount > 0, "companion_heart_2 choice declares an item grant")
		var count_before := int(gs.get_item_count(gift_id))
		dm.apply_choice_effects(heart_choices[0])
		_assert_eq(int(gs.get_item_count(gift_id)), count_before + gift_amount, "companion_heart_2 actually grants its item")

	# The skeleton sparring reward must only pay out once; setting the flag in a
	# save must not let a replay farm coins.
	gs.reset_new_game("骷髅测试", "boy", "spring")
	gs.set_flag("won_skeleton_spar", true)
	gs.coins = 100
	var spar_win: Dictionary = story_data_script.get_story("npc_skeleton_spar_win")
	var coins_before := int(gs.coins)
	dm._apply_node_effects(spar_win)
	_assert_eq(int(gs.coins), coins_before, "Replaying npc_skeleton_spar_win grants no coins")

	var recipe_ids: Array[String] = []
	for raw_recipe in gs.CRAFT_RECIPES:
		recipe_ids.append(str((raw_recipe as Dictionary).get("id", "")))
	_assert_true("town_crate_gift" in recipe_ids, "CRAFT_RECIPES contains town_crate_gift")
	_assert_true(not gs.ITEM_SELL_PRICES.has("well_water"), "ITEM_SELL_PRICES has no well_water entry")


func _test_boat_guards() -> void:
	_reset_ui_state()
	gs.reset_new_game("划船测试", "girl", "spring", "summer")
	var boat_lake := (load("res://scenes/world/mirror_lake.tscn") as PackedScene).instantiate()
	root.add_child(boat_lake)
	await process_frame
	var pier_boat := boat_lake.get_node("YSortRoot/CoracleBoat")
	var pier_player := boat_lake.get_node("YSortRoot/Player")

	# The whole wooden pier must be a landing spot, not just a 42 px circle.
	pier_player.global_position = Vector2(824.0, 567.2)
	await physics_frame
	pier_boat.call("interact", pier_player)
	_assert_true(bool(pier_player.get("is_boating")), "CoracleBoat boards from the pier")
	pier_player.global_position = Vector2(728.0, 568.0)
	for _i in range(3):
		await physics_frame
	_assert_true(pier_boat.monitorable, "Boat is reachable anywhere on the wooden pier")
	pier_boat.call("interact", pier_player)
	_assert_true(not bool(pier_player.get("is_boating")), "Player can leave the boat anywhere on the pier")
	_assert_true(pier_player.global_position.distance_to(Vector2(728.0, 568.0)) < 1.0, "Leaving on the pier does not teleport the rower")

	# A cleared water_bounds export must fall back to the lake rect.
	var lake_rect := Rect2(43.8 * 16.0, 30.8 * 16.0, 17.4 * 16.0, 9.4 * 16.0)
	pier_player.global_position = Vector2(776.0, 440.0)
	pier_boat.set("water_bounds", Rect2())
	pier_boat.call("interact", pier_player)
	await physics_frame
	var fallback: Rect2 = pier_player.get("boat_water_bounds")
	_assert_eq(fallback, lake_rect, "Zero-size water_bounds falls back to the lake rect")
	_assert_true(fallback.has_point(pier_player.global_position), "Boarding with unset bounds still puts the rower inside the fallback rect")
	pier_boat.call("interact", pier_player)
	pier_boat.set("water_bounds", lake_rect)

	# Boarding must never stack a seat state on top of boating.
	pier_player.call("enter_seat", Vector2(307.2, 96.0), "down", null, false)
	await physics_frame
	pier_boat.call("interact", pier_player)
	await physics_frame
	_assert_true(not bool(pier_player.get("is_sitting")), "Boarding clears the bench seat instead of stacking states")
	_assert_true(bool(pier_player.get("is_boating")), "Boarding from a seat still boards")
	pier_boat.call("interact", pier_player)
	await process_frame
	boat_lake.queue_free()
	await process_frame
	_reset_ui_state()


func _test_npc_actor_guards() -> void:
	_reset_ui_state()
	# A half-finished spar must not survive the night.
	var woods_spar := (load("res://scenes/world/whispering_woods.tscn") as PackedScene).instantiate()
	root.add_child(woods_spar)
	await process_frame
	await process_frame
	var spar_skel := woods_spar.get_node("YSortRoot/SkeletonNPC")
	var spar_player := woods_spar.get_node("YSortRoot/Player")
	gs.set_flag("won_skeleton_spar", false)
	spar_skel.call("begin_sparring")
	spar_skel.call("interact", spar_player)
	_assert_eq(int(spar_skel.get("sparring_hits_left")), 2, "One wooden-sword hit leaves 2 sparring hits")
	dm.force_close()
	gs.sleep_to_next_day()
	await process_frame
	_assert_eq(int(spar_skel.get("sparring_hits_left")), 0, "A new day clears the half-finished spar")
	_assert_true(not (spar_skel.get_node("SparBarSprite") as Sprite2D).visible, "A new day hides the spar bar")
	woods_spar.queue_free()
	await process_frame

	# Authored stroll spots inside props fall back to the NPC's post.
	var market_sched := (load("res://scenes/world/windmill_market.tscn") as PackedScene).instantiate()
	root.add_child(market_sched)
	await process_frame
	await physics_frame
	var smith_npc := market_sched.get_node("YSortRoot/BlacksmithNPC")
	gs.set_clock(19 * 60)
	await physics_frame
	var smith_eve: Vector2 = smith_npc.call("get_schedule_target")
	_assert_true(smith_eve.distance_to(Vector2(768, 495.2)) > 1.0, "Blacksmith evening spot avoids the market stall body")
	_assert_true(smith_eve.distance_to(Vector2(728, 467.2)) < 0.5, "Blacksmith falls back to his post when the stroll spot is blocked")
	market_sched.queue_free()
	await process_frame
	var woods_sched := (load("res://scenes/world/whispering_woods.tscn") as PackedScene).instantiate()
	root.add_child(woods_sched)
	await process_frame
	await physics_frame
	var lumber_npc := woods_sched.get_node("YSortRoot/LumberjackNPC")
	gs.set_clock(19 * 60)
	await physics_frame
	_assert_true(lumber_npc.call("get_schedule_target").distance_to(Vector2(1000, 552)) > 1.0, "Lumberjack evening spot avoids the tree trunk")
	woods_sched.queue_free()
	await process_frame

	# The companion must not pop out of the world while her story is open.
	gs.reset_new_game("阿哲", "boy", "spring")
	gs.set_flag("intro_seen", true)
	dm.force_close()
	var station_comp := (load("res://scenes/world/station_path.tscn") as PackedScene).instantiate()
	root.add_child(station_comp)
	await process_frame
	await process_frame
	var comp_npc := station_comp.get_node("YSortRoot/CompanionNPC")
	var comp_player := station_comp.get_node("YSortRoot/Player")
	comp_npc.call("interact", comp_player)
	await process_frame
	if dm._box != null:
		dm._box.call("_finish_typing")
	dm.call("_on_box_advance_requested")
	await process_frame
	if dm._box != null:
		dm._box.call("_finish_typing")
	dm.call("_on_box_choice_selected", 0)
	await process_frame
	_assert_true(dm.is_active, "Companion intro is still running after the greeting choice")
	_assert_true(bool(gs.get_flag("met_companion", false)), "Greeting choice sets met_companion")
	_assert_true(comp_npc.visible, "Companion stays on screen while her story is still open")
	dm.force_close()
	await process_frame
	_assert_true(not comp_npc.visible, "Companion leaves the platform once the story ends")
	station_comp.queue_free()
	await process_frame
	_reset_ui_state()


func _test_player_body_guards() -> void:
	_reset_ui_state()
	if bool(dm.get("is_active")):
		dm.call("_close_dialogue")
	gs.reset_new_game("玩家身体测试", "girl", "spring", "sunny")
	var body_world := Node2D.new()
	root.add_child(body_world)
	var body_player := (load("res://scenes/entities/player.tscn") as PackedScene).instantiate() as CharacterBody2D
	body_world.add_child(body_player)
	await process_frame
	await physics_frame

	# Diagonal movement must not exceed MOVE_SPEED.
	Input.action_press("move_right")
	Input.action_press("move_down")
	for _i in range(6):
		await physics_frame
	var diag: Vector2 = body_player.velocity
	Input.action_release("move_right")
	Input.action_release("move_down")
	await physics_frame
	_assert_true(absf(diag.length() - float(body_player.MOVE_SPEED)) < 0.6, "Player diagonal speed stays at MOVE_SPEED (got %.2f)" % diag.length())
	_assert_true(absf(absf(diag.x) - absf(diag.y)) < 0.5, "Player diagonal components stay equal")
	_assert_true(body_player.velocity == Vector2.ZERO, "Player stops when movement input is released")

	# Knockback must not shove the body inside a solid world body.
	var kb_wall := StaticBody2D.new()
	kb_wall.collision_layer = 1
	kb_wall.collision_mask = 0
	var kb_shape := CollisionShape2D.new()
	var kb_rect := RectangleShape2D.new()
	kb_rect.size = Vector2(240.0, 16.0)
	kb_shape.shape = kb_rect
	kb_wall.add_child(kb_shape)
	kb_wall.global_position = Vector2(0.0, 96.0)
	body_world.add_child(kb_wall)
	body_player.global_position = Vector2(0.0, 83.0)
	await physics_frame
	gs.health = 100.0
	body_player.call("take_damage", 8.0, body_player.global_position + Vector2(0.0, -20.0))
	await create_timer(0.25).timeout
	_assert_true(body_player.global_position.y + 4.0 <= 88.5, "Player knockback never enters the wall (y=%.2f)" % body_player.global_position.y)
	kb_wall.queue_free()
	await physics_frame

	# I-frames: overlapping enemies in one frame hurt once; damage resumes later.
	body_player.set("_invincible_timer", 0.0)
	gs.health = 100.0
	body_player.call("take_damage", 8.0, Vector2.ZERO)
	body_player.call("take_damage", 8.0, Vector2.ZERO)
	_assert_eq(gs.health, 92.0, "Two same-frame hits deal damage once")
	await create_timer(1.1).timeout
	body_player.call("take_damage", 8.0, Vector2.ZERO)
	_assert_eq(gs.health, 84.0, "Damage lands again after invulnerability expires")

	# Seat / boat exclusivity and collision-mask round trip.
	body_player.call("enter_seat", Vector2(30.0, 30.0), "down", null, false)
	_assert_true(bool(body_player.get("is_sitting")) and not bool(body_player.get("is_lying_in_bed")), "Sitting sets only is_sitting")
	_assert_eq(int(body_player.get("collision_mask")), 0, "Sitting disables world collision")
	body_player.call("enter_boat", Rect2(-2000.0, -2000.0, 4000.0, 4000.0))
	await physics_frame
	_assert_true(not (bool(body_player.get("is_sitting")) and bool(body_player.get("is_boating"))), "Sitting and boating are mutually exclusive")
	_assert_true(bool(body_player.get("is_boating")), "Boarding from a seat still boards")
	body_player.call("exit_boat", Vector2(40.0, 40.0))
	_assert_eq(int(body_player.get("collision_mask")), 1, "Leaving the boat restores world collision")
	_assert_true(not bool(body_player.get("is_boating")) and not bool(body_player.get("is_sitting")), "Boat exit clears every ride flag")

	# A swing interrupted by sitting must not leave the held-tool animation stuck.
	gs.unlock_tool("axe")
	gs.set_active_tool("axe")
	body_player.call("release_action_lock")
	body_player.call("play_tool_action", "axe", 0.36)
	await physics_frame
	body_player.call("enter_seat", Vector2(60.0, 60.0), "down", null, false)
	await create_timer(0.5).timeout
	var held := body_player.get_node("HeldToolSprite") as Sprite2D
	_assert_true(not bool(body_player.get("_is_swinging_tool")), "Interrupted swing does not leave is_swinging stuck")
	_assert_true(held != null and not held.visible, "Held tool stays hidden while seated")
	body_player.call("exit_seat", true)
	await physics_frame
	_assert_true(held != null and held.visible, "Held tool returns after standing up")

	# Sword line-of-sight: no killing monsters through solid obstacles, but open hits land.
	gs.unlock_tool("sword")
	gs.set_active_tool("sword")
	body_player.global_position = Vector2(100.0, 100.0)
	body_player.set("facing", Vector2.RIGHT)
	body_player.set("facing_dir_name", "right")
	var los_slime := (load("res://scenes/entities/slime.tscn") as PackedScene).instantiate() as CharacterBody2D
	body_world.add_child(los_slime)
	await process_frame
	los_slime.set_physics_process(false)
	los_slime.global_position = Vector2(126.0, 100.0)
	los_slime.set("hp", 9999)
	var los_wall := StaticBody2D.new()
	los_wall.collision_layer = 1
	los_wall.collision_mask = 0
	var los_shape := CollisionShape2D.new()
	var los_rect := RectangleShape2D.new()
	los_rect.size = Vector2(8.0, 40.0)
	los_shape.shape = los_rect
	los_wall.add_child(los_shape)
	los_wall.global_position = Vector2(112.0, 100.0)
	body_world.add_child(los_wall)
	await physics_frame
	body_player.call("_hit_monsters_in_front")
	_assert_eq(int(los_slime.get("hp")), 9999, "Sword cannot hit a monster through a solid obstacle")
	los_wall.queue_free()
	await physics_frame
	await physics_frame
	body_player.call("_hit_monsters_in_front")
	_assert_true(int(los_slime.get("hp")) < 9999, "Sword still hits a monster in the open")
	body_world.queue_free()
	await process_frame

	# Bed: lying state, day-start wake, collision restore and camera map limits.
	var bed_room := (load("res://scenes/world/cottage_interior.tscn") as PackedScene).instantiate()
	root.add_child(bed_room)
	await process_frame
	await physics_frame
	var bed_player := bed_room.get_node("YSortRoot/Player") as CharacterBody2D
	var bed := bed_room.get_node("YSortRoot/BedRed") as Node2D
	var bed_stand := bed.global_position + Vector2(0.0, 14.0)
	bed_player.global_position = bed_stand
	await physics_frame
	bed_player.call("enter_seat", bed.global_position + Vector2(0.0, 1.0), "down", bed, true)
	await create_timer(0.3).timeout
	_assert_true(bool(bed_player.get("is_lying_in_bed")) and not bool(bed_player.get("is_sitting")), "Bed sets only is_lying_in_bed")
	_assert_eq(int(bed_player.get("collision_mask")), 0, "Lying in bed disables world collision")
	bed_player.call("_on_day_started_wake", {})
	await physics_frame
	_assert_true(not bool(bed_player.get("is_lying_in_bed")), "Day start wakes the player out of bed")
	_assert_eq(int(bed_player.get("collision_mask")), 1, "Waking restores world collision")
	_assert_true(bed_player.global_position.distance_to(bed_stand) < 1.5, "Waking returns the player to the pre-bed spot")
	var bed_cam := bed_player.get_node("Camera2D") as Camera2D
	_assert_eq(bed_cam.limit_right, 48 * 16, "Interior camera limit_right matches the map width")
	_assert_eq(bed_cam.limit_bottom, 34 * 16, "Interior camera limit_bottom matches the map height")
	bed_room.queue_free()
	await process_frame
	_reset_ui_state()


func _test_gatherable_facility_and_fishing_guards() -> void:
	_reset_ui_state()
	gs.reset_new_game("采集节点守卫", "boy", "spring")
	gs.energy = 200.0
	var nm := root.get_node("NetworkManager")
	var scene_mgr := root.get_node("SceneManager")

	# A held interact key is one facility activation, not one per call: the
	# hold-to-repeat tool path used to repeat the festival toast every 400 ms.
	var stall := (load("res://scenes/entities/gatherable_node.tscn") as PackedScene).instantiate()
	stall.set("kind", "facility")
	stall.set("variant", "festival_stall")
	stall.set("facility_story_id", "facility_festival_stall")
	stall.set("node_id", "verify_festival_stall")
	root.add_child(stall)
	await process_frame
	var stall_toasts: Array[String] = []
	var stall_spy := func(text: String) -> void:
		stall_toasts.append(text)
	gs.toast_requested.connect(stall_spy)
	for _i in range(5):
		stall.call("interact", null)
	_assert_eq(stall_toasts.size(), 1, "Five interacts on the festival stall make one toast")
	while Time.get_ticks_msec() - int(stall.get("_last_facility_use_msec")) < 300:
		await process_frame
	stall.call("interact", null)
	_assert_eq(stall_toasts.size(), 2, "A fresh press after the throttle window still reaches the stall")
	gs.toast_requested.disconnect(stall_spy)
	stall.queue_free()
	await process_frame
	_reset_ui_state()

	# A facility must not build its shop during a scene transition: the fade
	# cleared the pause/modal locks, so the shop landed over it and paused the
	# map that was being swapped in.
	var board := (load("res://scenes/entities/gatherable_node.tscn") as PackedScene).instantiate()
	board.set("kind", "facility")
	board.set("variant", "quest_board")
	board.set("facility_story_id", "facility_quest_board")
	board.set("node_id", "verify_quest_board")
	root.add_child(board)
	await process_frame
	scene_mgr.set("is_transitioning", true)
	board.call("interact", null)
	await process_frame
	var shops_during := 0
	for child in board.get_children():
		if child is CanvasLayer:
			shops_during += 1
	_assert_eq(shops_during, 0, "A facility refuses to open its shop during a scene transition")
	_assert_true(not paused, "A refused facility leaves the world clock running")
	scene_mgr.set("is_transitioning", false)
	while Time.get_ticks_msec() - int(board.get("_last_facility_use_msec")) < 300:
		await process_frame
	board.call("interact", null)
	await process_frame
	var shops_after := 0
	for child in board.get_children():
		if child is CanvasLayer:
			shops_after += 1
	_assert_eq(shops_after, 1, "The same press opens the board once the transition ends")
	for child in board.get_children():
		if child is CanvasLayer and child.has_method("_close"):
			child.call("_close")
	paused = false
	gs.clear_open_modals()
	await process_frame

	# A shop scene without open_shop() used to be added and left invisible.
	var leak_before := board.get_child_count()
	board.call("_open_shop", "res://scenes/ui/backpack_modal.tscn")
	_assert_eq(board.get_child_count(), leak_before, "A shop without open_shop() is not left behind")
	board.queue_free()
	await process_frame
	_reset_ui_state()

	# An overlay torn down without emitting `finished` stranded the fishing spot:
	# is_busy stayed true, the prompt kept offering the cast and every press was
	# swallowed for the rest of the session.
	var spot := (load("res://scenes/entities/gatherable_node.tscn") as PackedScene).instantiate()
	spot.set("kind", "fish_spot")
	spot.set("variant", "lake_fish")
	spot.set("node_id", "verify_fish_spot")
	spot.set("cooldown_sec", 12.0)
	root.add_child(spot)
	await process_frame
	var spot_id := str(spot.call("_effective_id"))
	gs.set_gather_cooldown(spot_id, 0.0)
	spot.call("interact", null)
	_assert_true(bool(spot.get("is_busy")), "Casting locks the fishing spot")
	var mini: Node = null
	var wait_until := Time.get_ticks_msec() + 5000
	while mini == null and Time.get_ticks_msec() < wait_until:
		await process_frame
		for child in spot.get_children():
			if child.get_script() != null and str(child.get_script().resource_path).ends_with("fishing_minigame.gd"):
				mini = child
	_assert_true(mini != null, "The cast builds the fishing minigame")
	if mini != null:
		mini.free()
		await process_frame
		await process_frame
	_assert_true(not bool(spot.get("is_busy")), "A torn-down minigame releases the spot")
	_assert_true(gs.get_gather_cooldown(spot_id) > 0.0, "A torn-down cast arms a short cooldown")
	_assert_true(not bool(gs.has_open_modal()), "A torn-down minigame clears its modal key")

	gs.set_gather_cooldown(spot_id, 0.0)
	spot.call("interact", null)
	mini = null
	wait_until = Time.get_ticks_msec() + 5000
	while mini == null and Time.get_ticks_msec() < wait_until:
		await process_frame
		for child in spot.get_children():
			if child.get_script() != null and str(child.get_script().resource_path).ends_with("fishing_minigame.gd"):
				mini = child
	var caught_id: String = str(mini.get("fish_id")) if mini != null else "fish"
	var fish_before: int = gs.get_item_count(caught_id)
	if mini != null:
		mini.call("force_resolve", true)
		await process_frame
		await process_frame
	_assert_eq(gs.get_item_count(caught_id), fish_before + 1, "A finished cast still pays the catch")
	_assert_true(gs.get_gather_cooldown(spot_id) > 0.2, "A finished cast arms its short recast cooldown")
	_assert_true(not bool(spot.get("is_busy")), "A finished cast releases the spot")
	spot.queue_free()
	await process_frame
	_reset_ui_state()

	# Online, one gesture must send one chest open: the extra RPC came back as
	# "这个宝箱已经被同伴开启过了" about the player's own chest, plus a pickup.
	nm.call("disconnect_from_server")
	var chest := (load("res://scenes/entities/gatherable_node.tscn") as PackedScene).instantiate()
	chest.set("kind", "chest")
	chest.set("variant", "water_chest")
	chest.set("node_id", "verify_chest_pending")
	chest.set("reward_item", "crystal_gem")
	chest.set("reward_amount", 1)
	root.add_child(chest)
	await process_frame
	nm.set("mode", 1) # NetworkManager.NetMode.CLIENT: no welcome yet, so the RPC is a no-op
	var sprites_before := 0
	for child in root.get_children():
		if child is Sprite2D:
			sprites_before += 1
	chest.call("interact", null)
	var sprites_first := 0
	for child in root.get_children():
		if child is Sprite2D:
			sprites_first += 1
	chest.call("interact", null)
	var sprites_second := 0
	for child in root.get_children():
		if child is Sprite2D:
			sprites_second += 1
	_assert_eq(sprites_first, sprites_before + 1, "The first online chest tap plays its pickup")
	_assert_eq(sprites_second, sprites_first, "A second tap sends no second open and plays no second pickup")
	gs.mark_chest_opened("verify_chest_pending")
	await process_frame
	_assert_true(int(chest.get("_chest_open_sent_msec")) < 0, "The server's chest sync clears the pending window")
	nm.set("mode", 0)
	nm.call("disconnect_from_server")
	chest.queue_free()
	await process_frame
	_reset_ui_state()


func _test_gather_node_guards() -> void:
	_reset_ui_state()
	# One felled tree = one chop, even when the map unloads during the fade.
	gs.reset_new_game("砍树计数", "boy", "spring")
	gs.energy = 60.0
	var saved_quests: Array = gs.active_quests.duplicate(true)
	gs.active_quests.clear()
	gs.active_quests.append({"id": "verify_chop", "type": "chop", "target": 99, "progress": 0, "status": "active"})
	var fade_tree := (load("res://scenes/entities/gatherable_node.tscn") as PackedScene).instantiate()
	fade_tree.set("kind", "tree")
	fade_tree.set("variant", "tall_oak")
	fade_tree.set("node_id", "verify_fade_tree")
	fade_tree.set("cooldown_sec", 5.0)
	root.add_child(fade_tree)
	await process_frame
	for _i in range(4):
		fade_tree.call("interact", null)
	await create_timer(0.95).timeout
	var wood_paid: int = gs.get_item_count("wood")
	_assert_true(bool(fade_tree.get("is_felling")), "Tree is still fading when the map unloads")
	root.remove_child(fade_tree)
	fade_tree.free()
	_assert_eq(gs.get_item_count("wood"), wood_paid, "Unloading during the fade pays no extra wood")
	_assert_eq(int(gs.active_quests[0].get("progress", 0)), 1, "Unloading during the fade counts one chop, not two")
	gs.active_quests.clear()
	for q in saved_quests:
		gs.active_quests.append(q)

	# A felled vein keeps its spent hits and pays once for a burst of hits.
	gs.reset_new_game("矿脉计数", "boy", "spring")
	gs.energy = 60.0
	var rock0: int = gs.get_item_count("rock")
	var vein := (load("res://scenes/entities/gatherable_node.tscn") as PackedScene).instantiate()
	vein.set("kind", "ore")
	vein.set("variant", "stone")
	vein.set("node_id", "verify_vein")
	vein.set("reward_item", "rock")
	vein.set("reward_amount", 2)
	vein.set("cooldown_sec", 5.0)
	root.add_child(vein)
	await process_frame
	for _i in range(8):
		vein.call("interact", null)
	_assert_eq(gs.get_item_count("rock"), rock0 + 2, "Eight same-frame hits on a vein pay exactly one bundle")
	_assert_eq(int(vein.get("hits_left")), 0, "Felled vein keeps 0 hits through its cooldown")
	_assert_true(bool(vein.call("is_on_cooldown")), "is_on_cooldown agrees with the cooldown table")
	vein.call("interact", null)
	_assert_eq(gs.get_item_count("rock"), rock0 + 2, "The interact path cannot harvest a cooling vein")
	vein.queue_free()
	await process_frame

	# A cleared bramble counts its hits and regrows consistently.
	gs.reset_new_game("荆棘计数", "girl", "spring")
	gs.energy = 60.0
	var flower0: int = gs.get_item_count("wildflower")
	var bramble := (load("res://scenes/entities/gatherable_node.tscn") as PackedScene).instantiate()
	bramble.set("kind", "bramble")
	bramble.set("variant", "bramble_bush")
	bramble.set("node_id", "verify_bramble")
	bramble.set("cooldown_sec", 5.0)
	root.add_child(bramble)
	await process_frame
	for _i in range(5):
		bramble.call("interact", null)
	_assert_eq(gs.get_item_count("wildflower"), flower0 + 1, "Five same-frame slashes clear one bramble for one drop")
	_assert_eq(int(bramble.get("hits_left")), 0, "Cleared bramble keeps 0 hits through its cooldown")
	_assert_true(not bool(bramble.get("visible")), "Cleared bramble is hidden during cooldown")
	gs.tick_gatherables(999.0)
	await process_frame
	_assert_true(not bool(bramble.call("is_on_cooldown")), "Bramble regrows when the cooldown ends")
	_assert_true(bool(bramble.get("visible")) and bool(bramble.get("monitorable")), "Regrown bramble is visible and harvestable again")
	_assert_eq(int(bramble.get("hits_left")), int(bramble.get("max_hits")), "Regrown bramble restores its hit bar")
	bramble.queue_free()
	await process_frame
	_reset_ui_state()


func _test_spawn_clearance() -> void:
	# A spawn point or placed actor inside a solid prop strands the player: the
	# mine exit used to land inside the crystal ore vein. Test the real player
	# footprint (10x6 at +1y) against world-layer static bodies on every map.
	var maps := [
		"res://scenes/world/cottage_interior.tscn",
		"res://scenes/world/cottage_yard.tscn",
		"res://scenes/world/mine.tscn",
		"res://scenes/world/mirror_lake.tscn",
		"res://scenes/world/starlight_hill.tscn",
		"res://scenes/world/station_path.tscn",
		"res://scenes/world/stream_valley.tscn",
		"res://scenes/world/tiny_city.tscn",
		"res://scenes/world/tiny_ski.tscn",
		"res://scenes/world/whispering_woods.tscn",
		"res://scenes/world/windmill_market.tscn",
	]
	_reset_ui_state()
	for path in maps:
		var map := (load(path) as PackedScene).instantiate()
		root.add_child(map)
		await process_frame
		await physics_frame
		var space: PhysicsDirectSpaceState2D = map.get_world_2d().direct_space_state
		var label := str(path).get_file().get_basename()
		_check_terrain_art(map, label, space)
		var spawns := map.get_node_or_null("Spawns")
		if spawns != null:
			for child in spawns.get_children():
				var sp := child as Node2D
				if sp == null:
					continue
				var blocked := _static_blocks_at(space, sp.global_position)
				_assert_true(blocked.is_empty(), "%s spawn %s is clear of solid props (%s)" % [label, sp.name, str(blocked)])
		var ysort := map.get_node_or_null("YSortRoot")
		if ysort != null:
			for child in ysort.get_children():
				if not (child is CharacterBody2D) or str(child.name) == "Player":
					continue
				var blocked_actor := _static_blocks_at(space, (child as Node2D).global_position)
				_assert_true(blocked_actor.is_empty(), "%s actor %s is clear of solid props (%s)" % [label, child.name, str(blocked_actor)])
		map.queue_free()
		await process_frame
	await process_frame


func _check_terrain_art(map: Node, id: String, space: PhysicsDirectSpaceState2D) -> void:
	var art := map.get_node_or_null("TerrainArt") as TextureRect
	_assert_true(art != null and art.texture != null, id + " loads painted terrain")
	if art == null or art.texture == null:
		return
	var ground := map.get_node("GroundLayer") as TileMapLayer
	var bounds := Vector2(map.get("map_width_tiles"), map.get("map_height_tiles")) * 16
	var composition = load("res://scripts/world/map_composition.gd")
	var district: bool = id in composition.District.SCENES
	if district:
		_assert_true(map.has_node("DistrictSurface"), id + " uses layered district geometry")
		_assert_eq(art.visible, id in ["tiny_city", "tiny_ski"], id + " shows only the retained architectural backdrop")
		if id == "cottage_interior":
			_assert_true(map.has_node("VisibleArchitecture"), id + " displays authored walls and openings")
	elif id in composition.SCENES:
		_assert_eq(art.texture, composition.GROUND, id + " uses shared meadow material")
		var surface := map.get_node_or_null("ComposedSurface")
		_assert_true(surface != null and not surface.routes.is_empty(), id + " has authored path geometry")
		if id == "stream_valley" and surface != null:
			_assert_true(surface.get_instance_shader_parameter("flowing_water") == true, "Composed river retains flowing water")
	else:
		_assert_eq(art.texture.resource_path, "res://assets/maps/%s.png" % id, id + " uses its own terrain")
	_assert_eq(art.get_rect(), Rect2(Vector2.ZERO, bounds), id + " terrain covers the map")
	_assert_true((district or art.visible) and art.mouse_filter == Control.MOUSE_FILTER_IGNORE, id + " terrain leaves input to players")
	_assert_true(not ground.visible, id + " avoids drawing duplicate floor tiles")
	if map.get("_season_shader_live"):
		_assert_true(art.material != null and art.material == ground.material, id + " terrain follows the seasons")
	if id == "cottage_yard":
		var mailbox := map.get_node("YSortRoot/YardMailbox") as Area2D
		_assert_true(mailbox.visible and mailbox.get_node("MainSprite").visible, "The yard mailbox is a single live sprite")
		_assert_true(mailbox.monitorable and not mailbox.get_node("CollisionShape2D").disabled, "Mailbox remains interactive")
	if id in ["stream_valley", "mirror_lake"]:
		# A hidden TileMapLayer must still block water and leave the crossing open.
		var query := PhysicsPointQueryParameters2D.new()
		query.collision_mask = 1
		var crossing := Vector2i(52, 31) if id == "stream_valley" else Vector2i(57, 35)
		for cell in [crossing, crossing + Vector2i.UP, crossing + Vector2i.DOWN * 2]:
			query.position = ground.to_global(ground.map_to_local(cell))
			var blocked := false
			for hit in space.intersect_point(query):
				if hit.collider == ground or hit.collider == map.get_node_or_null("LakeWaterCollision"):
					blocked = true
			_assert_eq(blocked, cell != crossing, "%s water collision at %s" % [id, cell])


func _static_blocks_at(space: PhysicsDirectSpaceState2D, pos: Vector2) -> Array[String]:
	var out: Array[String] = []
	var q := PhysicsShapeQueryParameters2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(10.0, 6.0)
	q.shape = shape
	q.transform = Transform2D(0.0, pos + Vector2(0, 1))
	q.collision_mask = 1
	q.collide_with_areas = false
	for h in space.intersect_shape(q, 8):
		var collider := h["collider"] as Node
		if collider == null or not (collider is StaticBody2D):
			continue
		var parent := collider.get_parent()
		out.append((str(parent.name) if parent != null else str(collider.name)))
	return out


func _test_mine_floor_guards() -> void:
	_reset_ui_state()
	var mine_scene := load("res://scenes/world/mine.tscn") as PackedScene
	var deepest_before := int(gs.mine_deepest)
	gs.gather_cooldowns.clear()
	gs.mine_ladders.clear()

	# Re-entering a floor must not reshuffle it: a rock broken earlier today is
	# skipped during generation, and skipping it used to cost one RNG draw less,
	# moving every later rock and slime.
	gs.enter_mine_floor(1)
	var first := mine_scene.instantiate()
	root.add_child(first)
	var first_pos := {}
	for child in first.get_node("YSortRoot").get_children():
		var nm := str(child.name)
		if not (nm.begins_with("MineRock_") or nm.begins_with("Slime_")):
			continue
		var nid := str(child.get("node_id"))
		if nid == "<null>":
			nid = ""
		first_pos[nid if not nid.is_empty() else nm] = (child as Node2D).position
	_assert_true(first_pos.has("mine_1_rock_5"), "Floor 1 generates rock 5")
	# Sampling happens first: slimes wander once physics runs, and their positions
	# are what the no-reshuffle comparison below measures.
	# Procedural rocks/slimes must never bury the spawn: the generator keeps a
	# 64 px clearance, and a regression there would eject the player through the
	# chamber wall before they see the floor.
	for _i in range(3):
		await physics_frame
	var mine_player := first.get_node("YSortRoot/Player") as Node2D
	_assert_true(mine_player.global_position.distance_to(Vector2(544, 144)) < 2.0,
		"Floor 1 leaves the player at DefaultSpawn (got %s)" % str(mine_player.global_position))
	_assert_true(mine_player.global_position.x >= 0.0 and mine_player.global_position.y >= 0.0
		and mine_player.global_position.x <= 68 * 16 and mine_player.global_position.y <= 48 * 16,
		"Floor 1 keeps the player inside the chamber (got %s)" % str(mine_player.global_position))
	gs.set_gather_cooldown("mine_1_rock_5", 9999.0)
	first.queue_free()
	await process_frame

	gs.enter_mine_floor(1)
	var second := mine_scene.instantiate()
	root.add_child(second)
	var moved: Array[String] = []
	for child in second.get_node("YSortRoot").get_children():
		var nm := str(child.name)
		if not (nm.begins_with("MineRock_") or nm.begins_with("Slime_")):
			continue
		var nid := str(child.get("node_id"))
		if nid == "<null>":
			nid = ""
		var key := nid if not nid.is_empty() else nm
		if not first_pos.has(key):
			continue
		if (child as Node2D).position.distance_to(first_pos[key]) > 0.5:
			moved.append(key)
	_assert_eq(moved.size(), 0, "A rock broken earlier today does not reshuffle the floor (%s)" % str(moved))
	_assert_eq(int(second.get("_rocks_cleared")), 1, "The rock skipped on re-entry counts as cleared once")

	# Floor-sync bookkeeping may only trust ids that exist on this floor, and a
	# companion's break may only be counted once.
	var forged := {"mine_1_rock_0": true, "mine_9_rock_0": true, "mine_1_rock_x": true, "": true}
	second.call("_on_mp_mine_floor_synced", 1, {"broken_rocks": forged, "has_ladder": false})
	_assert_eq(int(second.get("_rocks_cleared")), 2, "A floor sync counts only ids that exist on this floor")
	_assert_eq(gs.get_gather_cooldown("mine_9_rock_0"), 0.0, "A foreign rock id from a floor sync arms no cooldown")
	second.call("_on_mp_mine_rock_broken", 1, "mine_1_rock_2", Vector2.ZERO)
	_assert_eq(int(second.get("_rocks_cleared")), 3, "A companion's break advances the cleared counter")
	second.call("_on_mp_mine_rock_broken", 1, "mine_1_rock_2", Vector2.ZERO)
	_assert_eq(int(second.get("_rocks_cleared")), 3, "A duplicate break message is counted once")
	second.queue_free()
	await process_frame

	# A rock that just broke keeps its own tile; a ladder restored from the save
	# (or from a stale floor sync) must never end up inside an intact rock.
	gs.gather_cooldowns.clear()
	gs.mine_ladders.clear()
	gs.enter_mine_floor(1)
	var probe := mine_scene.instantiate()
	root.add_child(probe)
	var rock_pos := Vector2.ZERO
	for child in probe.get_node("YSortRoot").get_children():
		if str(child.get("node_id")) == "mine_1_rock_2":
			rock_pos = (child as Node2D).position
	_assert_true(rock_pos != Vector2.ZERO, "Floor 1 generates rock 2")
	probe.call("_spawn_ladder", rock_pos, false, "mine_1_rock_2")
	var dropped := probe.get_node_or_null("YSortRoot/MineLadder") as Node2D
	_assert_true(dropped != null, "A broken rock reveals a ladder")
	if dropped != null:
		_assert_true(dropped.position.distance_to(rock_pos) < 1.0, "The ladder dropped by a rock keeps that rock's tile")
	probe.queue_free()
	await process_frame

	gs.mine_ladders.clear()
	gs.record_mine_ladder(1, rock_pos)
	var restored := mine_scene.instantiate()
	root.add_child(restored)
	var rl := restored.get_node_or_null("YSortRoot/MineLadder") as Node2D
	_assert_true(rl != null, "A ladder recorded earlier today is restored on re-entry")
	if rl != null:
		var buried := false
		for child in restored.get_node("YSortRoot").get_children():
			var nm := str(child.name)
			if not (nm.begins_with("MineRock_") or nm.begins_with("Slime_")):
				continue
			if (child as Node2D).position.distance_to(rl.position) < 6.0:
				buried = true
		_assert_true(not buried, "A restored ladder is never buried inside an intact rock")
		var mw: int = restored.get("map_width_tiles")
		var mh: int = restored.get("map_height_tiles")
		var lo_x := 3.0 * 16.0 - 1.0
		var hi_x := float(mw - 4) * 16.0 + 9.0
		var lo_y := 3.0 * 16.0 - 1.0
		var hi_y := float(mh - 4) * 16.0 + 9.0
		_assert_true(
			rl.position.x >= lo_x and rl.position.x <= hi_x and rl.position.y >= lo_y and rl.position.y <= hi_y,
			"The restored ladder stays inside the mine's inner ring (%s)" % str(rl.position)
		)
	restored.queue_free()
	await process_frame

	# A late joiner must rebuild what the server already knows: the broken rock
	# and its ladder both arrive through the floor sync, on the reported tile.
	gs.gather_cooldowns.clear()
	gs.mine_ladders.clear()
	gs.enter_mine_floor(1)
	var late := mine_scene.instantiate()
	root.add_child(late)
	var late_rock_pos := Vector2.ZERO
	for child in late.get_node("YSortRoot").get_children():
		if str(child.get("node_id")) == "mine_1_rock_3":
			late_rock_pos = (child as Node2D).position
	_assert_true(late_rock_pos != Vector2.ZERO, "Floor 1 generates rock 3")
	late.call("_on_mp_mine_floor_synced", 1, {
		"broken_rocks": {"mine_1_rock_3": true},
		"has_ladder": true,
		"ladder_pos": late_rock_pos,
		"dead_slimes": {"0": true},
	})
	await process_frame
	var late_ladder := late.get_node_or_null("YSortRoot/MineLadder") as Node2D
	_assert_true(late_ladder != null, "A late joiner receives the floor's ladder from the sync")
	if late_ladder != null:
		_assert_true(late_ladder.position.distance_to(late_rock_pos) < 1.0, "The synced ladder stays on the tile the server reported")
	_assert_true(late.get_node_or_null("YSortRoot/Slime_0") == null, "A late joiner drops slimes already killed on the floor")
	_assert_eq(int(late.get("_rocks_cleared")), 1, "A late joiner counts the rocks the server already broke")
	late.queue_free()
	await process_frame

	# The deepest floor still generates its own floor number for rock ids.
	gs.gather_cooldowns.clear()
	gs.mine_ladders.clear()
	gs.enter_mine_floor(999)
	var deep := mine_scene.instantiate()
	root.add_child(deep)
	_assert_eq(int(deep.get("_floor_num")), 999, "Floor 999 generates as floor 999")
	var deep_id_rocks := 0
	for child in deep.get_node("YSortRoot").get_children():
		if str(child.get("node_id")) == "mine_999_rock_0":
			deep_id_rocks += 1
	_assert_eq(deep_id_rocks, 1, "Floor 999 rock ids use the deepest floor number")
	deep.queue_free()
	await process_frame

	gs.mine_floor = 1
	gs.mine_deepest = deepest_before
	gs.gather_cooldowns.clear()
	gs.mine_ladders.clear()
	_reset_ui_state()


func _test_player_tool_guards() -> void:
	_reset_ui_state()
	# 0 energy must not start a swing (it used to lock 0.36 s and swing forever).
	var e_woods := (load("res://scenes/world/whispering_woods.tscn") as PackedScene).instantiate()
	root.add_child(e_woods)
	await process_frame
	var e_player := e_woods.get_node("YSortRoot/Player")
	var e_tree := e_woods.get_node("YSortRoot/OakTree_1")
	gs.unlock_tool("axe")
	gs.set_active_tool("axe")
	gs.energy = 0.0
	e_player.global_position = e_tree.global_position + Vector2(0, 12)
	e_player.set("facing", Vector2.UP)
	e_player.set("facing_dir_name", "up")
	e_player.call("_update_finder_position")
	gs.set_gather_cooldown(str(e_tree.call("_effective_id")), 0.0)
	await physics_frame
	await physics_frame
	e_player.call("use_active_tool_in_front")
	_assert_true(not bool(e_player.get("_is_performing_action")), "0 energy does not start a tool action")
	_assert_eq(float(e_player.get("_action_lock_timer")), 0.0, "0 energy produces no action lock")
	_assert_eq(gs.energy, 0.0, "0 energy never goes negative")
	e_woods.queue_free()
	await process_frame

	# A backwards swing must not chop the tree behind the player.
	var b_woods := (load("res://scenes/world/whispering_woods.tscn") as PackedScene).instantiate()
	root.add_child(b_woods)
	await process_frame
	var b_player := b_woods.get_node("YSortRoot/Player")
	var b_tree := b_woods.get_node("YSortRoot/OakTree_2")
	gs.unlock_tool("axe")
	gs.set_active_tool("axe")
	gs.energy = 50.0
	b_player.global_position = b_tree.global_position + Vector2(0, 12)
	b_player.set("facing", Vector2.DOWN)
	b_player.set("facing_dir_name", "down")
	b_player.call("_update_finder_position")
	b_player.call("release_action_lock")
	gs.set_gather_cooldown(str(b_tree.call("_effective_id")), 0.0)
	await physics_frame
	await physics_frame
	b_player.call("use_active_tool_in_front")
	await create_timer(0.5).timeout
	_assert_eq(int(b_tree.get("hits_left")), 4, "A backwards swing does not chop the tree behind the player")
	_assert_eq(gs.energy, 50.0, "A backwards swing spends no energy")
	b_woods.queue_free()
	await process_frame

	# Holding the tool by an opened chest must not toast every physics frame.
	var c_woods := (load("res://scenes/world/whispering_woods.tscn") as PackedScene).instantiate()
	root.add_child(c_woods)
	await process_frame
	var c_player := c_woods.get_node("YSortRoot/Player")
	var c_chest := c_woods.get_node("YSortRoot/WoodsMineChest")
	gs.set_active_tool("axe")
	c_player.global_position = c_chest.global_position + Vector2(0, 14)
	c_player.set("facing", Vector2.UP)
	c_player.set("facing_dir_name", "up")
	c_player.call("_update_finder_position")
	c_player.call("release_action_lock")
	await physics_frame
	await physics_frame
	c_chest.call("interact", c_player)
	var chest_toasts: Array[String] = []
	var chest_spy := func(text: String) -> void: chest_toasts.append(text)
	gs.toast_requested.connect(chest_spy)
	for _i in range(20):
		c_player.call("use_active_tool_in_front")
		await physics_frame
	gs.toast_requested.disconnect(chest_spy)
	_assert_true(chest_toasts.size() <= 3, "Holding the tool by an opened chest does not toast every frame")
	c_woods.queue_free()
	await process_frame
	_reset_ui_state()


func _test_economy_quest_guards() -> void:
	_reset_ui_state()
	gs.reset_new_game("经济守卫", "boy", "spring", "sunny")

	# --- coins ---
	gs.coins = 10
	gs.add_coins(-4)
	_assert_eq(gs.coins, 6, "add_coins(-4) subtracts from the wallet")
	gs.add_coins(-100)
	_assert_eq(gs.coins, 0, "add_coins clamps at zero instead of going negative")
	_assert_true(not gs.spend_coins(-5), "Negative spend is refused")
	_assert_eq(gs.coins, 0, "Refused negative spend leaves coins untouched")
	gs.coins = 5
	_assert_true(gs.spend_coins(0), "Zero spend succeeds without charging")
	_assert_eq(gs.coins, 5, "Zero spend keeps coins")
	_assert_true(not gs.spend_coins(6), "Spending more than held is refused")
	_assert_eq(gs.coins, 5, "Failed spend leaves coins untouched")

	# --- items ---
	gs.inventory.clear()
	gs.inventory_order.clear()
	gs.add_item("wood", 0)
	_assert_eq(gs.get_item_count("wood"), 0, "Zero add leaves the stack at zero")
	gs.add_item("wood", -3)
	_assert_eq(gs.get_item_count("wood"), 0, "Negative add clamps at zero")
	_assert_true(gs.consume_item("wood", 0), "Zero consume is a no-op success")
	_assert_true(gs.consume_item("wood", -2), "Negative consume is a no-op success")
	_assert_eq(gs.get_item_count("wood"), 0, "Negative consume does not mint items")
	gs.add_item("wood", 3)
	_assert_true(not gs.consume_item("wood", 4), "Consuming more than held is refused")
	_assert_eq(gs.get_item_count("wood"), 3, "Refused over-consume keeps the stack")
	_assert_true(gs.consume_item("wood", 3), "Exact consume succeeds")
	_assert_eq(gs.get_item_count("wood"), 0, "Exact consume empties the stack")

	# --- skills ---
	gs.skills["farming"] = 99
	_assert_eq(gs.get_skill_level("farming"), 0, "99 XP is still level 0")
	gs.skills["farming"] = 100
	_assert_eq(gs.get_skill_level("farming"), 1, "100 XP reaches level 1")
	gs.skills["farming"] = 15000
	_assert_eq(gs.get_skill_level("farming"), gs.SKILL_MAX_LEVEL, "15000 XP reaches the max level")
	_assert_true("满级" in gs.get_skill_progress_text("farming"), "Max level shows 满级")
	gs.skills["farming"] = 0
	gs.add_skill_xp("farming", -10)
	_assert_eq(gs.get_skill_xp("farming"), 0, "Negative XP is ignored")
	gs.add_skill_xp("ghost_skill", 10)
	_assert_true(not gs.skills.has("ghost_skill"), "Unknown skills are ignored")
	gs.add_skill_xp("farming", 20000)
	_assert_eq(gs.get_skill_level("farming"), gs.SKILL_MAX_LEVEL, "XP past the last threshold stays at max level")

	# --- tools ---
	gs.reset_new_game("工具守卫", "boy", "spring", "sunny")
	gs.coins = 1000
	gs.add_item("rock", 5)
	_assert_true(not gs.unlock_tool("ghost_tool"), "Unknown tool ids cannot be unlocked")
	gs.unlock_tool("axe")
	_assert_true(bool(gs.get_tool_upgrade_info("axe").get("ok", false)), "An owned axe is upgradable")
	gs.upgrade_tool("axe")
	_assert_eq(gs.get_tool_level("axe"), 1, "Owned axe upgrades to copper")
	gs.tool_levels["axe"] = 4
	_assert_true(bool(gs.get_tool_upgrade_info("axe").get("maxed", false)), "Iridium is the max tier")
	_assert_eq(gs.get_tool_power("axe"), 5, "Max-tier axe power is 5")
	_assert_eq(gs.get_tool_power("ghost_tool"), 1, "Unknown tool falls back to base power")
	_assert_true(is_equal_approx(gs.get_tool_energy_cost("ghost_tool"), 0.0), "Unknown tool has no energy cost")
	_assert_true(gs.get_tool_energy_cost("water") >= 0.5, "Water cost never underflows its floor")

	# --- quests ---
	gs.reset_new_game("委托守卫", "boy", "spring", "sunny")
	gs.active_quests.clear()
	gs.available_quests.clear()
	gs.coins = 0
	var q0: Dictionary = {"id": "verify_zero_target", "type": "harvest", "title": "零目标", "target": 0,
		"progress": 0, "status": "active", "reward_coins": 10}
	gs.active_quests.append(q0)
	gs.advance_quests("harvest", 1)
	_assert_eq(str(q0.get("status", "")), "completed", "A zero-target quest completes after one action")
	_assert_eq(int(q0.get("progress", 0)), 1, "A zero-target quest never completes at 0/0")
	_assert_eq(int(gs.coins), 10, "A zero-target quest pays once")
	gs.advance_quests("harvest", 99)
	_assert_eq(int(gs.coins), 10, "A completed quest never pays again")

	gs.active_quests.clear()
	gs.coins = 0
	var q1: Dictionary = {"id": "verify_overshoot", "type": "harvest", "title": "超量", "target": 5,
		"progress": 0, "status": "active", "reward_coins": 50,
		"reward_item": "carrot_seed", "reward_amount": 2}
	gs.active_quests.append(q1)
	gs.advance_quests("harvest", -5)
	_assert_eq(int(q1.get("progress", 0)), 0, "A non-positive advance is a no-op")
	gs.advance_quests("harvest", 999)
	_assert_eq(int(q1.get("progress", 0)), 5, "Progress clamps at the target")
	_assert_eq(str(q1.get("status", "")), "completed", "Overshoot completes the quest")
	_assert_eq(int(gs.coins), 50, "Overshoot pays the exact coin reward")
	_assert_eq(gs.get_item_count("carrot_seed"), 2, "Overshoot pays the exact item reward")
	gs.advance_quests("harvest", 999)
	_assert_eq(int(gs.coins), 50, "A completed quest pays exactly once")
	_assert_eq(gs.get_item_count("carrot_seed"), 2, "A completed quest grants its item exactly once")

	# Every newly generated quest carries both the local and co-op key sets.
	gs.active_quests.clear()
	gs.available_quests.clear()
	var multi: Dictionary = {}
	for _attempt in range(30):
		gs.generate_daily_quests(true)
		for raw in gs.available_quests:
			var cand: Dictionary = raw
			if int(cand.get("target", 0)) > 1:
				multi = cand
				break
		if not multi.is_empty():
			break
	_assert_true(not multi.is_empty(), "The board offers at least one multi-unit quest")
	if not multi.is_empty():
		_assert_true(multi.has("goal") and multi.has("reward"), "Local quests carry the co-op goal/reward schema")
		_assert_eq(int(multi["goal"]), int(multi["target"]), "A local quest's goal matches its target")
		_assert_eq(int(multi["reward"]), int(multi["reward_coins"]), "A local quest's reward matches reward_coins")
		var nm := root.get_node("NetworkManager")
		nm.call("disconnect_from_server")
		_assert_true(gs.accept_quest(str(multi["id"])), "The multi-unit quest can be accepted")
		var sanitized: Array = nm.call("_sanitize_quest_list", gs.active_quests.duplicate(true))
		_assert_eq((sanitized[0] as Dictionary).get("goal", -1), int(multi["target"]),
			"The co-op sanitizer keeps a local quest's goal instead of clipping it to 1")
		var rec := {"active_quests": sanitized, "coins": 0, "inventory": {}}
		nm.call("_rec_advance_quests", rec, str(multi["type"]), 1)
		_assert_eq(str((rec["active_quests"] as Array)[0].get("status", "")), "active",
			"One action no longer finishes a multi-unit co-op quest")
	# A quest saved before this schema existed gets the co-op keys on accept.
	gs.available_quests.clear()
	gs.active_quests.clear()
	gs.available_quests.append({"id": "legacy_q", "type": "mine", "title": "旧委托",
		"target": 4, "progress": 0, "status": "available", "reward_coins": 55,
		"reward_item": "iron_ore", "reward_amount": 2})
	_assert_true(gs.accept_quest("legacy_q"), "A legacy quest can still be accepted")
	_assert_eq(gs.active_quests[0].get("goal", -1), 4, "A legacy quest gains goal on accept")
	_assert_eq(gs.active_quests[0].get("reward", -1), 55, "A legacy quest gains reward on accept")

	# Two concurrently active quests of one type each count the same action and
	# pay their own reward exactly once.
	gs.active_quests.clear()
	gs.coins = 0
	var qa: Dictionary = {"id": "same_a", "type": "ship", "title": "甲", "target": 2,
		"progress": 0, "status": "active", "reward_coins": 10}
	var qb: Dictionary = {"id": "same_b", "type": "ship", "title": "乙", "target": 2,
		"progress": 0, "status": "active", "reward_coins": 20}
	gs.active_quests.append(qa)
	gs.active_quests.append(qb)
	gs.advance_quests("ship", 2)
	_assert_eq(int(gs.coins), 30, "Two same-type quests each pay their own reward")
	_assert_eq(str(qa.get("status", "")), "completed", "First same-type quest completes")
	_assert_eq(str(qb.get("status", "")), "completed", "Second same-type quest completes")
	gs.advance_quests("ship", 2)
	_assert_eq(int(gs.coins), 30, "A repeat action does not repay same-type quests")

	# Completed quests must not replay their reward after a day rollover.
	gs.active_quests.clear()
	gs.available_quests.clear()
	gs.coins = 0
	var qd: Dictionary = {"id": "rollover_q", "type": "harvest", "title": "过夜", "target": 1,
		"progress": 0, "status": "active", "reward_coins": 25}
	gs.active_quests.append(qd)
	gs.advance_quests("harvest", 1)
	var rolled_coins := int(gs.coins)
	gs.sleep_to_next_day()
	gs.advance_quests("harvest", 1)
	_assert_eq(int(gs.coins), rolled_coins, "A completed quest is not repaid after the day rolls")

	# Completed history must not push today's quests out of the 10-entry co-op
	# snapshot window.
	gs.active_quests.clear()
	gs.available_quests.clear()
	for i in range(10):
		gs.active_quests.append({"id": "hist_%d" % i, "type": "harvest", "title": "旧",
			"target": 2, "goal": 2, "progress": 2, "status": "completed", "reward_coins": 40, "reward": 40})
	gs.generate_daily_quests(true)
	var fresh_id := str(gs.available_quests[0].get("id", ""))
	_assert_true(gs.accept_quest(fresh_id), "A quest can be accepted on top of completed history")
	_assert_eq(str(gs.active_quests[0].get("status", "")), "active", "New work sits in front of completed history")
	var seen_done := false
	var ordered_ok := true
	for raw in gs.active_quests:
		if str((raw as Dictionary).get("status", "")) == "active":
			if seen_done:
				ordered_ok = false
		else:
			seen_done = true
	_assert_true(ordered_ok, "Unfinished quests always precede completed history")
	var cap_nm := root.get_node("NetworkManager")
	var sent: Array = cap_nm.call("_sanitize_quest_list", gs.active_quests.duplicate(true))
	var fresh_kept := false
	for raw in sent:
		if str((raw as Dictionary).get("id", "")) == fresh_id:
			fresh_kept = true
	_assert_true(fresh_kept, "The co-op snapshot cap still carries today's accepted quest")

	# --- day report / shipment ---
	gs.reset_new_game("日结守卫", "boy", "spring", "sunny")
	gs.inventory.clear()
	gs.inventory_order.clear()
	gs.add_item("carrot", 3)
	gs.coins = 0
	gs.ship_item("carrot", 3)
	var expected := 3 * int(gs.ITEM_SELL_PRICES["carrot"])
	var report: Dictionary = gs.process_shipping()
	_assert_eq(int(gs.coins), expected, "Shipping pays exactly the pending value")
	_assert_eq(int(report.get("total", 0)), expected, "The shipping report matches the payout")
	_assert_eq(gs.shipping_bin.size(), 0, "A settled shipping bin is cleared")
	var report2: Dictionary = gs.process_shipping()
	_assert_eq(int(gs.coins), expected, "A second settlement pays nothing")
	_assert_eq(int(report2.get("total", 0)), 0, "A second settlement reports zero")

	gs.npc_gifts_today["companion"] = true
	gs.animals_cared_today["yard_chicken_a"] = true
	gs.max_energy = 500.0
	gs.energy = 3.0
	gs.sleep_to_next_day()
	_assert_true(gs.npc_gifts_today.is_empty(), "A new day clears gift flags")
	_assert_true(gs.animals_cared_today.is_empty(), "A new day clears animal-care flags")
	_assert_true(is_equal_approx(gs.energy, 500.0), "A new day restores energy to max_energy")
	_assert_eq(gs.add_npc_friendship("companion", 999999), gs.FRIENDSHIP_PER_HEART * gs.FRIENDSHIP_MAX_HEARTS,
		"Friendship caps at ten hearts")
	_assert_eq(gs.get_npc_hearts("companion"), gs.FRIENDSHIP_MAX_HEARTS, "Capped friendship reads ten hearts")
	_assert_eq(gs.add_npc_friendship("companion", -999999), 0, "Friendship floors at zero")
	gs.affection = 5
	gs.add_affection(-99)
	_assert_eq(gs.affection, 0, "Affection floors at zero")

	# --- inventory order invariants ---
	var seen := {}
	for order_id in gs.inventory_order:
		_assert_true(not seen.has(order_id), "Inventory order has no duplicate ids")
		seen[order_id] = true
	for raw_key in gs.inventory.keys():
		_assert_true(int(gs.inventory[raw_key]) >= 0, "Inventory counts never go negative")
	_reset_ui_state()


func _test_mine_floor_reentry() -> void:
	_reset_ui_state()
	gs.gather_cooldowns.clear()
	gs.mine_ladders.clear()
	gs.enter_mine_floor(1)
	var first := (load("res://scenes/world/mine.tscn") as PackedScene).instantiate()
	root.add_child(first)
	var ladder_tile := Vector2.ZERO
	for child in first.get_node("YSortRoot").get_children():
		if str(child.get("node_id")) == "mine_1_rock_3":
			ladder_tile = (child as Node2D).position
	_assert_true(ladder_tile != Vector2.ZERO, "Floor 1 generates mine_1_rock_3")
	gs.set_gather_cooldown("mine_1_rock_3", 9999.0)
	gs.record_mine_ladder(1, ladder_tile)
	first.queue_free()
	await process_frame

	gs.enter_mine_floor(1)
	var again := (load("res://scenes/world/mine.tscn") as PackedScene).instantiate()
	root.add_child(again)
	var ghost: Node = null
	var ladder: Node2D = null
	for child in again.get_node("YSortRoot").get_children():
		if str(child.get("node_id")) == "mine_1_rock_3":
			ghost = child
		if str(child.name) == "MineLadder":
			ladder = child as Node2D
	_assert_true(ghost == null, "A rock broken earlier today does not respawn as a ghost on re-entry")
	_assert_eq(int(again.get("_rocks_cleared")), 1, "Re-entry counts the rock already broken today")
	_assert_true(ladder != null, "Re-entering a floor restores the ladder revealed earlier today")
	if ladder != null:
		_assert_true(ladder.position.distance_to(ladder_tile) < 1.0, "Restored ladder keeps its recorded tile")
	again.queue_free()
	await process_frame
	gs.gather_cooldowns.clear()
	gs.mine_ladders.clear()

	gs.enter_mine_floor(200)
	var deep := (load("res://scenes/world/mine.tscn") as PackedScene).instantiate()
	root.add_child(deep)
	var used := {}
	for child in deep.get_node("YSortRoot").get_children():
		var nm := str(child.name)
		if nm.begins_with("MineRock_") or nm.begins_with("Slime_"):
			used[(child as Node2D).position] = true
	var portal := (deep.get_node("Portals/MineExitPortal") as Node2D).global_position
	var relocated: Vector2 = deep.call("_safe_ladder_pos", portal)
	_assert_true(not used.has(relocated), "Relocated ladder avoids a tile that already holds a rock or slime")
	var mw: int = deep.get("map_width_tiles")
	var mh: int = deep.get("map_height_tiles")
	var bad := 0
	for ty in range(3, mh - 3):
		for tx in range(3, mw - 3):
			var tile := Vector2(tx * 16.0 + 8.0, ty * 16.0 + 8.0)
			if bool(deep.call("_ladder_spot_ok", tile)):
				continue
			if used.has(deep.call("_safe_ladder_pos", tile)):
				bad += 1
	_assert_eq(bad, 0, "No out-of-bounds ladder report relocates onto an occupied tile")
	_assert_eq(used.size(), 58, "Floor 200 caps at 48 rocks + 10 slimes")
	deep.queue_free()
	await process_frame
	_reset_ui_state()


func _test_quest_schema_fallbacks() -> void:
	_reset_ui_state()
	gs.reset_new_game("联机旧档委托", "boy", "spring", "sunny")
	gs.active_quests.clear()
	gs.coins = 0
	var q_srv: Dictionary = {"id": "verify_goal_only", "title": "小镇委托", "type": "harvest",
		"goal": 4, "progress": 2, "reward": 60, "status": "active"}
	gs.active_quests.append(q_srv)
	_assert_true("（2/4）" in gs.get_active_quest_hint(), "HUD hint reads a server record's goal, not its missing target")
	gs.advance_quests("harvest", 1)
	_assert_eq(int(q_srv.get("progress", 0)), 3, "Goal-only quest advances one step, not straight to done")
	_assert_eq(str(q_srv.get("status", "")), "active", "Goal-only quest is still active at 3/4")
	_assert_eq(int(gs.coins), 0, "Goal-only quest pays nothing before 4/4")
	gs.advance_quests("harvest", 1)
	_assert_eq(int(gs.coins), 60, "Goal-only quest pays its server reward at 4/4")
	gs.advance_quests("harvest", 99)
	_assert_eq(int(gs.coins), 60, "Goal-only quest pays exactly once")
	gs.active_quests.clear()
	_assert_eq(gs.get_quest_reward_text({"reward": 60}), "60金币", "Server-schema reward text shows the coin reward, not 0金币")
	_assert_eq(gs.get_quest_reward_text({"reward_coins": 70, "reward_item": "cabbage_seed", "reward_amount": 2}),
		"70金币 + 卷心菜种子×2", "Local quest reward text keeps coin + item")
	_reset_ui_state()


func _test_farm_plot_guards() -> void:
	_reset_ui_state()
	gs.reset_new_game("苗床换日", "boy", "spring", "sunny")
	gs.add_item("carrot_seed", 1)
	var dry_yard := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(dry_yard)
	await process_frame
	var dry_plot := dry_yard.get_node("YSortRoot/FarmPlotCarrot") as Node2D
	var dry_soil := dry_plot.get_node("SoilSprite") as Sprite2D
	_assert_true(gs.plant_crop("yard_plot_carrot", "carrot"), "Dry-out bed is planted")
	_assert_true(gs.water_crop("yard_plot_carrot"), "Dry-out bed is watered")
	_assert_true(str(dry_soil.texture.resource_path).ends_with("soil_wet.png"), "Watered bed shows soil_wet")
	gs.advance_farm_day()
	await process_frame
	_assert_true(not bool(gs.get_farm_plot("yard_plot_carrot").get("watered", true)), "Bed is dry after the day rolls")
	_assert_true(str(dry_soil.texture.resource_path).ends_with("soil_planted.png"), "Dry bed drops the wet soil sprite after the day rolls")
	dry_yard.queue_free()
	await process_frame

	gs.reset_new_game("苗床模态", "boy", "spring", "sunny")
	gs.add_item("carrot_seed", 1)
	var gate_yard := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(gate_yard)
	await process_frame
	var gate_plot := gate_yard.get_node("YSortRoot/FarmPlotCarrot") as Node2D
	gs.set_modal_open("verify_modal", true)
	gate_plot.call("interact", null)
	_assert_true(gs.get_farm_plot("yard_plot_carrot").is_empty(), "Bed interaction while a modal is open must not plant")
	_assert_eq(gs.get_item_count("carrot_seed"), 1, "Blocked bed interaction must keep the seed")
	gs.clear_open_modals()
	paused = true
	gate_plot.call("interact", null)
	paused = false
	_assert_true(gs.get_farm_plot("yard_plot_carrot").is_empty(), "Bed interaction while paused must not plant")
	gate_yard.queue_free()
	await process_frame

	gs.reset_new_game("苗床动画", "boy", "spring", "sunny")
	gs.add_item("carrot_seed", 1)
	var fade_yard := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(fade_yard)
	await process_frame
	var fade_plot := fade_yard.get_node("YSortRoot/FarmPlotCarrot") as Node2D
	var fade_crop := fade_plot.get_node("CropSprite") as Sprite2D
	fade_plot.call("interact", null)
	gs.water_crop("yard_plot_carrot")
	gs.advance_farm_day()
	await process_frame
	await process_frame
	_assert_eq(int(gs.get_farm_plot("yard_plot_carrot").get("stage", -1)), 1, "Fast-grown bed reached stage 1")
	_assert_true(fade_crop.visible and fade_crop.modulate.a >= 0.99, "Crop is opaque after a grow tick lands in the plant fade")
	fade_yard.queue_free()
	await process_frame

	# Watering must charge the advertised tool cost, not a flat 2.0.
	gs.reset_new_game("水费", "boy", "spring", "sunny")
	gs.add_item("carrot_seed", 1)
	gs.tool_levels["water"] = 4
	gs.skills["farming"] = 15000
	var cost_yard := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(cost_yard)
	await process_frame
	var cost_plot := cost_yard.get_node("YSortRoot/FarmPlotCarrot") as Node2D
	gs.energy = 100.0
	cost_plot.call("interact", null)
	gs.energy = 100.0
	cost_plot.call("interact", null)
	_assert_true(is_equal_approx(gs.energy, 100.0 - gs.get_tool_energy_cost("water")),
		"Watering charges the advertised tool cost (%.2f), not a flat 2.0 (energy %.2f)" % [gs.get_tool_energy_cost("water"), gs.energy])
	cost_yard.queue_free()
	await process_frame
	_reset_ui_state()


func _test_animal_crate_guards() -> void:
	_reset_ui_state()
	# One product per animal per day, unaffected by a scene reload.
	gs.reset_new_game("动物测试", "boy", "spring")
	var yard_a := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard_a)
	await process_frame
	for p in ["FarmChickenA", "FarmChickenB", "FarmDuck"]:
		yard_a.get_node("YSortRoot/" + p).call("interact", null)
	_assert_eq(gs.get_item_count("egg"), 3, "Three chickens yield exactly three eggs per day")
	yard_a.queue_free()
	await process_frame
	var yard_b := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard_b)
	await process_frame
	for p in ["FarmChickenA", "FarmChickenB", "FarmDuck"]:
		yard_b.get_node("YSortRoot/" + p).call("interact", null)
	_assert_eq(gs.get_item_count("egg"), 3, "Reloading the scene does not re-arm animal care")
	_assert_true(not gs.can_care_animal("yard_chicken_a"), "Cared chicken stays cared across a reload")
	yard_b.queue_free()
	await process_frame

	# A second care in the same day and the day rollover each grant exactly once.
	gs.reset_new_game("动物测试2", "boy", "spring")
	var yard_c := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard_c)
	await process_frame
	var chick := yard_c.get_node("YSortRoot/FarmChickenA")
	chick.call("interact", null)
	chick.call("interact", null)
	_assert_eq(gs.get_item_count("egg"), 1, "Two interactions in one day yield one egg")
	gs.call("_begin_new_day", {"items": [], "total": 0, "count": 0})
	chick.call("interact", null)
	chick.call("interact", null)
	_assert_eq(gs.get_item_count("egg"), 2, "A day rollover re-arms care exactly once")
	_assert_true(not gs.can_care_animal("yard_chicken_a"), "Care is consumed again after the new-day yield")
	yard_c.queue_free()
	await process_frame

	# The crate rejects keepsakes/seeds and moves each stack once.
	gs.reset_new_game("出货测试", "boy", "spring")
	gs.add_item("carrot", 2)
	gs.add_item("valley_postcard", 1)
	gs.add_item("carrot_seed", 2)
	_assert_eq(gs.ship_item("valley_postcard", 0), 0, "Crate rejects keepsakes")
	_assert_eq(gs.ship_item("carrot_seed", 0), 0, "Crate rejects seeds")
	_assert_eq(gs.ship_item("carrot", 0), 2, "Crate accepts sellable produce")
	_assert_eq(gs.ship_item("carrot", 0), 0, "Shipping the same stack twice moves it once")
	var crate := (load("res://scenes/entities/shipping_crate.tscn") as PackedScene).instantiate()
	root.add_child(crate)
	await process_frame
	gs.add_item("egg", 1)
	crate.call("interact", null)
	await process_frame
	_assert_eq(str(dm.get("_current_root_id")), "facility_shipping_crate",
		"The crate opens its authored supply menu instead of shipping silently")
	_assert_eq((dm.get("_page_choices") as Array).size(), 4, "The crate menu offers instant sell, overnight ship, the 7-seed bundle and cancel")
	var coins_before := int(gs.coins)
	dm.call("_on_box_choice_selected", 0)
	await process_frame
	_assert_eq(gs.get_item_count("egg"), 0, "The menu's sell choice empties the egg stack")
	_assert_eq(int(gs.coins) - coins_before, int(gs.ITEM_SELL_PRICES.get("egg", 0)), "The menu's sell choice pays the egg's sell price")
	_assert_eq(int(gs.shipping_bin.get("egg", 0)), 0, "The instant-sell menu does not also queue the egg in the bin")
	dm.force_close()
	await process_frame
	crate.queue_free()
	await process_frame
	_reset_ui_state()


func _ds_wipe(abs_dir: String) -> void:
	if not DirAccess.dir_exists_absolute(abs_dir):
		return
	var d := DirAccess.open(abs_dir)
	if d == null:
		return
	d.list_dir_begin()
	var entry := d.get_next()
	while not entry.is_empty():
		var full := abs_dir.path_join(entry)
		if d.current_is_dir():
			_ds_wipe(full)
		else:
			DirAccess.remove_absolute(full)
		entry = d.get_next()
	d.list_dir_end()
	DirAccess.remove_absolute(abs_dir)


func _test_dedicated_server_guards() -> void:
	_reset_ui_state()
	var nm := root.get_node("NetworkManager")
	var old_mode: int = nm.get("mode")
	var old_dir: String = nm.get("server_save_dir")
	var old_peers: Dictionary = (nm.get("peers_by_id") as Dictionary).duplicate()

	# A. An idle server must not rewrite world.json every 30 s.
	var tmp := "user://verify_ds_idle"
	_ds_wipe(ProjectSettings.globalize_path(tmp))
	nm.set("server_save_dir", tmp)
	(nm.get("peers_by_id") as Dictionary).clear()
	nm.set("mode", 2)
	var srv := (load("res://scenes/net/dedicated_server.tscn") as PackedScene).instantiate()
	root.add_child(srv)
	srv.call("_process", 30.0)
	srv.call("_process", 30.0)
	_assert_true(not FileAccess.file_exists(tmp.path_join("world.json")), "An empty dedicated server does not flush world.json")
	# An empty server must also freeze the clock and the beds: with no peers the
	# tick is gated, so a week of idle time cannot dry crops or roll days.
	var idle_day: int = gs.current_day
	var idle_clock: int = gs.clock_minutes
	gs.farm_plots["verify_idle_plot"] = {"crop": "carrot", "stage": 1, "growth": 0.0, "watered": true}
	srv.call("_process", 780.0)
	_assert_eq(gs.current_day, idle_day, "An empty dedicated server does not advance the day")
	_assert_eq(gs.clock_minutes, idle_clock, "An empty dedicated server does not advance the clock")
	var idle_plot: Dictionary = gs.farm_plots.get("verify_idle_plot", {})
	_assert_eq(int(idle_plot.get("stage", -1)), 1, "An empty dedicated server does not grow crops")
	_assert_true(bool(idle_plot.get("watered", false)), "An empty dedicated server does not dry the beds")
	gs.farm_plots.erase("verify_idle_plot")
	root.remove_child(srv)
	srv.free()
	_ds_wipe(ProjectSettings.globalize_path(tmp))

	# B. One non-Dictionary record must not starve the players after it.
	tmp = "user://verify_ds_bad"
	_ds_wipe(ProjectSettings.globalize_path(tmp))
	nm.set("server_save_dir", tmp)
	nm.set("mode", 2)
	nm.set("peers_by_id", {91: "corrupt", 92: {
		"player_uid": "abc12345000000000000000000000001",
		"auth_token": "0123456789abcdef0123456789abcdef",
		"player_name": "好档", "coins": 100, "times_passed_out": 0,
		"total_shipped_gold": 0, "shipping_bin": {}, "max_energy": 100.0, "max_health": 100.0,
	}})
	srv = (load("res://scenes/net/dedicated_server.tscn") as PackedScene).instantiate()
	root.add_child(srv)
	srv.set("_auto_save_accum", 29.9)
	srv.call("_process", 0.2)
	_assert_true(FileAccess.file_exists(tmp.path_join("players").path_join("abc12345000000000000000000000001.json")),
		"A corrupt record must not stop later peers from being saved")
	_assert_true(not (nm.get("peers_by_id") as Dictionary).has(91), "A corrupt non-Dictionary record is dropped")
	_assert_true(FileAccess.file_exists(tmp.path_join("world.json")), "The 30 s flush writes world.json")
	root.remove_child(srv)
	srv.free()
	_ds_wipe(ProjectSettings.globalize_path(tmp))

	# C. A corrupt bin line must not block paying the valid lines.
	var sm_ds := root.get_node("SaveManager")
	var uid := "feedface000000000000000000000001"
	tmp = "user://verify_ds_settle"
	_ds_wipe(ProjectSettings.globalize_path(tmp))
	nm.set("server_save_dir", tmp)
	nm.set("mode", 2)
	nm.set("peers_by_id", {93: {
		"player_uid": uid, "auth_token": "0123456789abcdef0123456789abcdef",
		"player_name": "坏档", "coins": 100, "times_passed_out": 0, "total_shipped_gold": 0,
		"shipping_bin": {"carrot": 3, "turnip": [1]},
		"active_quests": [], "max_energy": 100.0, "max_health": 100.0,
	}})
	var world_before: Dictionary = sm_ds.call("serialize_world_state")
	var day_before: int = gs.current_day
	srv = (load("res://scenes/net/dedicated_server.tscn") as PackedScene).instantiate()
	root.add_child(srv)
	gs.clock_minutes = gs.CLOCK_END_MINUTES - gs.CLOCK_TICK_MINUTES
	srv.set("_auto_save_accum", 0.0)
	srv.set("_clock_accum", 0.0)
	srv.call("_process", 6.0)
	_assert_eq(gs.current_day, day_before + 1, "2 AM advances exactly one day")
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(tmp.path_join("players").path_join(uid + ".json")))
	var drec: Dictionary = saved if typeof(saved) == TYPE_DICTIONARY else {}
	var pass_loss := mini(int(gs.PASS_OUT_GOLD_CAP), int(round(100.0 * 0.10)))
	var expected_coins := maxi(0, 100 - pass_loss) + 3 * int(gs.ITEM_SELL_PRICES.get("carrot", 8))
	_assert_eq(int(drec.get("coins", -1)), expected_coins,
		"A corrupt bin line does not block payment for the valid line (pass-out loss %d)" % pass_loss)
	_assert_eq((drec.get("shipping_bin", {}) as Dictionary).size(), 0, "The settled bin is cleared")
	root.remove_child(srv)
	srv.free()
	sm_ds.call("apply_world_state", world_before, false)
	nm.set("mode", old_mode)
	nm.set("peers_by_id", old_peers)
	nm.set("server_save_dir", old_dir)
	_ds_wipe(ProjectSettings.globalize_path(tmp))
	_reset_ui_state()


func _test_vfx_lifecycle() -> void:
	_reset_ui_state()
	var vfx_script := load("res://scripts/utils/tool_vfx_helper.gd")
	var vfx_probe := Node2D.new()
	root.add_child(vfx_probe)
	var vfx_tex := ImageTexture.create_from_image(Image.create(2, 2, false, Image.FORMAT_RGBA8))
	# An infinite tween duration used to never finish, leaking the sprite forever.
	vfx_script.call("spawn_arc_debris", vfx_probe, vfx_tex, Vector2(10, 10), 2, 10.0, 10.0, 10.0, INF)
	_assert_eq(vfx_probe.get_child_count(), 2, "VFX debris spawns 2 sprites for an infinite duration")
	await create_timer(2.5).timeout
	_assert_eq(vfx_probe.get_child_count(), 0, "VFX debris with an infinite duration frees itself")

	# global_position set before add_child lands offset by the parent transform.
	var vfx_parent := Node2D.new()
	vfx_parent.position = Vector2(100, 50)
	vfx_parent.scale = Vector2(2, 2)
	root.add_child(vfx_parent)
	vfx_script.call("spawn_arc_debris", vfx_parent, vfx_tex, Vector2(10, 10), 1, 0.0, 0.0, 0.0, 0.30)
	var vfx_spawned := vfx_parent.get_child(0) as Sprite2D
	_assert_true(vfx_spawned != null, "VFX debris sprite exists under a transformed parent")
	if vfx_spawned != null:
		_assert_true(
			absf(vfx_spawned.global_position.x - 10.0) <= 4.01 and absf(vfx_spawned.global_position.y - 10.0) <= 3.01,
			"VFX debris spawns at the world origin under a transformed parent (was %s)" % str(vfx_spawned.global_position))
	vfx_parent.queue_free()
	await process_frame

	# A NaN origin must land on a finite position; a freed pickup target must not
	# produce a freed-lambda-capture engine error.
	vfx_script.call("spawn_arc_debris", vfx_probe, vfx_tex, Vector2(NAN, NAN), 1, 0.0, 0.0, 0.0, 0.30)
	var nan_sp := vfx_probe.get_child(0) as Sprite2D
	_assert_true(nan_sp != null and nan_sp.global_position.is_finite(), "VFX debris with a NaN origin lands on a finite position")
	var vfx_target := Node2D.new()
	root.add_child(vfx_target)
	vfx_script.call("spawn_bouncing_pickup", vfx_probe, vfx_tex, Vector2(20, 20), vfx_target)
	vfx_target.queue_free()
	_assert_eq(vfx_probe.get_child_count(), 2, "VFX pickup and NaN-origin debris are alive")
	await create_timer(1.3).timeout
	_assert_eq(vfx_probe.get_child_count(), 0, "VFX pickup frees itself after its target is freed")
	vfx_probe.queue_free()
	await process_frame
	_reset_ui_state()


func _test_slime_guards() -> void:
	_reset_ui_state()
	gs.reset_new_game("史莱姆", "boy", "spring")
	var slime_mine := (load("res://scenes/world/mine.tscn") as PackedScene).instantiate()
	root.add_child(slime_mine)
	await process_frame
	await physics_frame
	var kb_slime := (load("res://scenes/entities/slime.tscn") as PackedScene).instantiate()
	slime_mine.get_node("YSortRoot").add_child(kb_slime)
	await physics_frame
	kb_slime.set("hp", 9999)
	kb_slime.set("max_hp", 9999)
	kb_slime.global_position = Vector2(30, 96)
	await physics_frame
	for _k in range(5):
		kb_slime.call("take_damage", 1, kb_slime.global_position + Vector2(30, 0))
		await physics_frame
	_assert_true(kb_slime.global_position.x >= 5.9, "Slime knockback stops at the mine wall (x=%.1f)" % kb_slime.global_position.x)

	var modal_anchor := (slime_mine.get_node("YSortRoot/Player") as Node2D).global_position
	kb_slime.global_position = modal_anchor + Vector2(80, 0)
	await physics_frame
	kb_slime.set("_attack_cooldown", 1.0)
	var modal_start: Vector2 = kb_slime.global_position
	gs.set_modal_open("verify_slime_modal", true)
	for _i in range(60):
		await physics_frame
	var modal_moved: float = kb_slime.global_position.distance_to(modal_start)
	var modal_cd := float(kb_slime.get("_attack_cooldown"))
	gs.set_modal_open("verify_slime_modal", false)
	_assert_true(modal_moved < 1.0, "An open modal freezes slime movement (moved=%.2f px)" % modal_moved)
	_assert_true(modal_cd >= 0.49, "An open modal freezes the slime attack timer (got %.2f)" % modal_cd)
	kb_slime.queue_free()
	await physics_frame
	slime_mine.queue_free()
	await process_frame
	_reset_ui_state()


func _test_hud_surface_guards() -> void:
	_reset_ui_state()
	gs.reset_new_game("HUD外壳", "boy")
	gs.current_scene_id = "station_path"
	var nm_hud := root.get_node("NetworkManager")
	nm_hud.call("disconnect_from_server")

	# 1. Arrival banner: the map shows it and SceneManager reports the same
	#    arrival two frames later; the repeat must not restart the fade.
	var hud := (load("res://scenes/ui/hud.tscn") as PackedScene).instantiate()
	root.add_child(hud)
	await process_frame
	var banner := hud.get_node("Root/AreaBanner") as NinePatchRect
	var banner_label := hud.get_node("Root/AreaBanner/AreaBannerLabel") as Label
	hud.call("show_area_banner", "林间小站")
	await create_timer(0.30).timeout
	var alpha_mid := banner.modulate.a
	hud.call("show_area_banner", banner_label.text)
	await process_frame
	_assert_true(banner.modulate.a >= alpha_mid - 0.01, "A repeated arrival banner keeps its fade instead of restarting")
	hud.call("show_area_banner", "溪流花谷")
	await process_frame
	_assert_true(banner.modulate.a < 0.1 and banner_label.text == "溪流花谷", "A different area restarts the arrival banner")

	# 2. Quest button: completed quests are the payout ledger, not a to-do.
	var quest_btn := hud.get_node("Root/TopRightBar/QuestButton") as Button
	gs.active_quests.clear()
	gs.available_quests.clear()
	gs.active_quests.append({"id": "hud_done", "title": "旧委托", "type": "harvest", "target": 1, "progress": 1, "status": "completed"})
	gs.state_changed.emit()
	var done_colours := {}
	for _i in range(12):
		await process_frame
		done_colours[str(quest_btn.modulate)] = true
	_assert_eq(done_colours.size(), 1, "A completed quest alone leaves the quest button still")
	_assert_eq(quest_btn.modulate, Color.WHITE, "The quest button is untinted when nothing is actionable")
	gs.active_quests.append({"id": "hud_open", "title": "新委托", "type": "ship", "target": 3, "progress": 0, "status": "active"})
	gs.state_changed.emit()
	var open_colours := {}
	for _i in range(12):
		await process_frame
		open_colours[str(quest_btn.modulate)] = true
	_assert_true(open_colours.size() > 1, "An active quest pulses the quest button")
	gs.active_quests.clear()
	gs.state_changed.emit()

	# 3. A hotbar id from an old save (renamed item) must not paint seed art.
	var hotbar_row := hud.get_node("Root/ActionRow/HotbarRow") as HBoxContainer
	gs.set_hotbar_slot(1, "legacy_ghost_item")
	gs.inventory["legacy_ghost_item"] = 3
	gs.inventory_changed.emit("legacy_ghost_item", 3)
	await process_frame
	var ghost_slot := hotbar_row.get_node("HotbarSlot_1") as Button
	_assert_true(not (ghost_slot.get_node("Icon") as TextureRect).visible, "A renamed item in the hotbar draws no icon")
	_assert_eq((ghost_slot.get_node("Count") as Label).text, "", "A renamed item in the hotbar shows no count")
	_assert_eq(str(ghost_slot.get("item_id")), "", "A renamed hotbar entry is not draggable")
	gs.inventory.erase("legacy_ghost_item")
	gs.set_hotbar_slot(1, "")
	var slot_nodes := _count_hud_nodes(hud)
	for _i in range(20):
		hud.call("_refresh")
	await process_frame
	_assert_eq(_count_hud_nodes(hud), slot_nodes, "HUD refreshes do not leak hotbar/tool-belt nodes")
	hud.free()
	await process_frame

	# 4. Client chat: click-through while idle, and it yields to a dialogue.
	nm_hud.set("mode", 1) # NetworkManager.NetMode.CLIENT
	var dirty_chat := "a\u202Eb\u200bc\td\n"
	var clean_chat := str(nm_hud.call("_sanitize_chat_text", dirty_chat))
	_assert_eq(clean_chat, "abc d", "Chat strips bidi/zero-width controls and keeps one line")
	_assert_eq(str(nm_hud.call("_sanitize_chat_text", "a\u2028b\u2029c")), "a b c", "Unicode line separators do not forge chat lines")
	_assert_eq(str(nm_hud.call("_sanitize_chat_text", "\u3164a\u2800")), "a", "Blank glyphs are stripped from chat")
	var sep_name := str(nm_hud.call("_sanitize_display_name", "小\u2028明"))
	_assert_true(not ("\u2028" in sep_name) and not ("\u2029" in sep_name), "Names also drop Unicode line separators")
	var chat_consts: Dictionary = (nm_hud.get_script() as GDScript).get_script_constant_map()
	var chat_cap := int(chat_consts.get("MAX_CHAT_LEN", 120))
	_assert_eq(str(nm_hud.call("_sanitize_chat_text", "y".repeat(300))).length(), chat_cap, "Chat still caps its length")
	_assert_eq(str(nm_hud.call("_sanitize_chat_text", "\u200b".repeat(100000) + "hi")), "", "A wall of invisible chat chars is bounded")
	var chat_hud := (load("res://scenes/ui/hud.tscn") as PackedScene).instantiate()
	root.add_child(chat_hud)
	await process_frame
	var chat_panel := chat_hud.get("_mp_chat_panel") as PanelContainer
	_assert_true(chat_panel != null, "A client HUD builds the chat panel")
	if chat_panel != null:
		_assert_eq(chat_panel.mouse_filter, Control.MOUSE_FILTER_IGNORE, "The faded chat log lets world clicks through")
		var enter := InputEventKey.new()
		enter.keycode = KEY_ENTER
		enter.pressed = true
		chat_hud.call("_unhandled_input", enter)
		await process_frame
		_assert_true(bool(chat_hud.get("_mp_chat_typing")) and gs.has_open_modal(), "Enter opens the chat box and its modal")
		dm.dialogue_started.emit("hud_probe_story")
		await process_frame
		_assert_true(not bool(chat_hud.get("_mp_chat_typing")) and not gs.has_open_modal(), "A story starting over the chat box closes it and releases the modal")
		_assert_true(not chat_panel.visible, "The chat log yields the dialogue area")
		dm.dialogue_finished.emit("hud_probe_story")
		await process_frame
		_assert_true(chat_panel.visible, "The chat log comes back when the story ends")
		_assert_true(not (chat_hud.get("_mp_chat_input") as LineEdit).visible, "The chat box does not re-open itself after a story")
	chat_hud.free()
	await process_frame
	nm_hud.call("disconnect_from_server")
	_reset_ui_state()


func _count_hud_nodes(node: Node) -> int:
	var total := 1
	for child in node.get_children():
		total += _count_hud_nodes(child)
	return total


func _test_hud_guards() -> void:
	_reset_ui_state()
	# Scene inspections instantiate the HUD without ever entering the tree.
	var hud_scene := load("res://scenes/ui/hud.tscn") as PackedScene
	var orphans_before := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	hud_scene.instantiate().free()
	_assert_eq(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), orphans_before,
		"Freeing an unmounted HUD releases its controls")
	# Three toasts in one frame must all appear, in order.
	var toast_hud := (load("res://scenes/ui/hud.tscn") as PackedScene).instantiate() as CanvasLayer
	root.add_child(toast_hud)
	await process_frame
	var toast_lbl := toast_hud.get_node("ToastLayer/ToastPill/ToastLabel") as Label
	var toast_bg := toast_hud.get_node("ToastLayer/ToastPill") as NinePatchRect
	gs.toast_requested.emit("甲")
	gs.toast_requested.emit("乙")
	gs.toast_requested.emit("丙")
	var toast_seen: Array[String] = [toast_lbl.text]
	for _i in range(4000):
		await process_frame
		if not toast_seen.has(toast_lbl.text) and not toast_lbl.text.is_empty():
			toast_seen.append(toast_lbl.text)
		if (toast_hud.get("_toast_queue") as Array).is_empty() and toast_bg.modulate.a <= 0.001:
			break
	_assert_eq(toast_seen, ["甲", "乙", "丙"] as Array[String], "Same-frame toasts queue instead of overwriting each other")
	toast_hud.free()
	await process_frame

	# Bars clamp and the printed numbers never leave [0, max].
	var bars_hud := (load("res://scenes/ui/hud.tscn") as PackedScene).instantiate()
	root.add_child(bars_hud)
	await process_frame
	var probe_energy_lbl := bars_hud.get_node("Root/VitalityDock/EnergyPanel/EnergyLabel") as Label
	var probe_energy_bar := bars_hud.get_node("Root/VitalityDock/EnergyPanel/EnergyBar") as Control
	var probe_health_lbl := bars_hud.get_node("Root/VitalityDock/HealthPanel/HealthLabel") as Label
	var probe_health_bar := bars_hud.get_node("Root/VitalityDock/HealthPanel/HealthBar") as Control
	gs.energy = 400.0
	gs.energy_changed.emit(gs.energy, gs.max_energy)
	gs.health = -5.0
	gs.health_changed.emit(gs.health, gs.max_health)
	_assert_true(is_equal_approx(probe_energy_bar.call("get_ratio"), 1.0) and probe_energy_lbl.text == "270", "Over-max energy shows a full clamped tube and 270")
	_assert_true(is_equal_approx(probe_health_bar.call("get_ratio"), 0.0) and probe_health_lbl.text == "0" and "0 / 100" in probe_health_bar.tooltip_text, "Negative health shows an empty clamped tube and 0")
	gs.energy = 1.0
	gs.energy_changed.emit(gs.energy, gs.max_energy)
	_assert_true(float(probe_energy_bar.call("get_ratio")) > 0.0, "1 energy still yields a nonzero fill ratio")
	gs.energy = 0.0
	gs.energy_changed.emit(gs.energy, gs.max_energy)
	_assert_true(is_equal_approx(probe_energy_bar.call("get_ratio"), 0.0) and probe_energy_lbl.text == "力竭", "Zero energy is exhausted with a zero tube")
	bars_hud.free()
	await process_frame

	# Clock sky palette is continuous and the ski timer reuses its glyph nodes.
	var clock_hud := (load("res://scenes/ui/hud.tscn") as PackedScene).instantiate()
	root.add_child(clock_hud)
	await process_frame
	var dial := clock_hud.get_node("Root/ClockPanel/MainRow/ClockBar") as Control
	var worst_sky := 0.0
	for edge in [0.60, 0.68, 0.72, 0.75]:
		var lo: Color = dial.call("_sky_color_for_ratio", float(edge) - 0.0005)
		var hi: Color = dial.call("_sky_color_for_ratio", float(edge) + 0.0005)
		worst_sky = maxf(worst_sky, Vector3(lo.r - hi.r, lo.g - hi.g, lo.b - hi.b).length())
	_assert_true(worst_sky < 0.05, "Clock sky palette has no one-tick colour jump at dusk")
	clock_hud.call("set_ski_timer_state", true, 12.3, 2, 6)
	var glyph_row := clock_hud.get_node("Root/SkiTimerBanner/HBox/GlyphRow") as Control
	var glyph_count := glyph_row.get_child_count()
	clock_hud.call("set_ski_timer_state", true, 13.4, 3, 6)
	_assert_eq(glyph_row.get_child_count(), glyph_count, "Ski timer reuses pooled glyph nodes")
	clock_hud.free()
	await process_frame
	_reset_ui_state()


func _test_audio_regressions() -> void:
	# BGM must not rewind when the previous map is re-entered inside the fade.
	am.set_scene_audio("stream_valley")
	await create_timer(1.1).timeout
	var bgm_a: AudioStreamPlayer = am.get_node("BGMPlayerA")
	var bgm_b: AudioStreamPlayer = am.get_node("BGMPlayerB")
	var meadow_player: AudioStreamPlayer = bgm_a if bgm_a.playing else bgm_b
	var pos_before := meadow_player.get_playback_position()
	_assert_true(pos_before > 0.9, "meadow BGM ran before the bounce (pos=%.2f)" % pos_before)
	am.set_scene_audio("cottage_yard")
	await create_timer(0.25).timeout
	am.set_scene_audio("whispering_woods")
	await create_timer(0.05).timeout
	var pos_after := meadow_player.get_playback_position()
	_assert_true(pos_after > pos_before, "BGM keeps playing instead of restarting at 0 (%.3f -> %.3f)" % [pos_before, pos_after])

	# Repeated set_scene_audio must not restart the ambient fades.
	gs.set_season("spring", false)
	gs.set_weather("sunny", false)
	am.set_scene_audio("mine")
	await create_timer(1.0).timeout
	am.set_scene_audio("stream_valley")
	for i in range(60):
		am.set_scene_audio("stream_valley")
		await create_timer(1.0 / 60.0).timeout
	var water := am.get_node("AmbientWater") as AudioStreamPlayer
	_assert_true(water.playing, "stream water plays on stream_valley")
	_assert_true(absf(water.volume_db + 2.0) < 0.05, "water bed reaches -2.00 dB despite per-frame scene re-applies (%.2f dB)" % water.volume_db)

	# Out-of-range pitch is clamped instead of tripping the engine error path.
	var pool: Array = am.get("_sfx_pool")
	for pl in pool:
		(pl as AudioStreamPlayer).stop()
	am.play_sfx("ui_click", 0.0, 0.0)
	_assert_true(is_equal_approx((pool[0] as AudioStreamPlayer).pitch_scale, 0.01), "play_sfx clamps pitch_scale above 0 (got %.3f)" % (pool[0] as AudioStreamPlayer).pitch_scale)


func _test_save_hardening() -> void:
	# bool(null) inside load_game used to abort it halfway with an engine error.
	sm.save_game(Vector2(120, 120), TEST_SAVE_PATH)
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE_PATH))
	data["auto_season_cycle"] = null
	data["auto_weather_cycle"] = null
	data["auto_day_cycle"] = null
	data["npc_gifts_today"] = {"lin": null}
	data["festival_claims"] = {"spring_fair": null}
	var f := FileAccess.open(TEST_SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(data, "	"))
	f.close()
	var res: Variant = sm.load_game(TEST_SAVE_PATH)
	var ok := typeof(res) == TYPE_DICTIONARY and bool((res as Dictionary).get("ok", false))
	_assert_true(ok, "Save with null boolean fields still loads")
	_assert_eq(gs.auto_season_cycle, true, "null auto_season_cycle falls back to true")
	_assert_eq(bool(gs.npc_gifts_today.get("lin", true)), false, "null gift flag reads as false")

	# JSON hands every number back as a float, and ladder keys come back sorted as
	# strings unless normalised: save -> load -> save must not drift.
	gs.reset_new_game("往返", "girl", "autumn")
	gs.add_item("wildflower", 7)
	gs.current_day = 12
	gs.mine_ladders = {1: Vector2(11.5, 22.5), 10: Vector2(50.0, 60.0)}
	gs.set_flag("verify_int_flag", 7)
	sm.save_game(Vector2(210.5, 140.25), TEST_SAVE_PATH)
	var first_json: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE_PATH))
	sm.load_game(TEST_SAVE_PATH)
	# JSON hands numbers back as floats; the loader must normalise them so a
	# reloaded save keeps integer flags and numeric ladder order.
	_assert_eq(typeof(gs.story_flags.get("verify_int_flag")), TYPE_INT, "Reloaded story flag keeps an int type")
	_assert_eq(int(gs.story_flags.get("verify_int_flag", -1)), 7, "Reloaded story flag keeps its value")
	var ladder_keys: Array = (first_json.get("mine_ladders", {}) as Dictionary).keys()
	var ladder_keys_reloaded: Array = []
	for raw_k in gs.mine_ladders.keys():
		ladder_keys_reloaded.append(str(raw_k))
	ladder_keys_reloaded.sort_custom(func(a: String, b: String) -> bool: return int(a) < int(b))
	_assert_true(ladder_keys_reloaded == ["1", "10"], "Ladder floors keep numeric order (1 then 10): %s" % str(ladder_keys_reloaded))
	_assert_true(ladder_keys.size() == 2, "Ladder table keeps both floors after reload")
	var second_path := TEST_SAVE_PATH + ".roundtrip"
	sm.save_game(Vector2(210.5, 140.25), second_path)
	var second_json: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(second_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(second_path))
	var drift := 0
	for key in ["story_flags", "mine_ladders", "coins", "player_name", "current_day", "current_season"]:
		if JSON.stringify(first_json.get(key)) != JSON.stringify(second_json.get(key)):
			drift += 1
	_assert_eq(drift, 0, "save -> load -> save keeps the normalised fields identical")

	# A failed atomic write must not leave a .tmp (or lose the old save).
	var blocked := "user://verify_save_blocked.json"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(blocked))
	var wrote: bool = sm.call("_atomic_write_json", blocked, {"x": 1})
	_assert_true(not wrote, "Writing over a directory path reports failure")
	_assert_true(not FileAccess.file_exists(blocked + ".tmp"), "Failed atomic write leaves no .tmp behind")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(blocked))


func _test_day_summary_guards() -> void:
	_reset_ui_state()
	var dsum_scene := load("res://scenes/ui/day_summary.tscn") as PackedScene
	# A report opening over an overlay that already owns the pause must not resume it.
	var dsum_a := dsum_scene.instantiate()
	root.add_child(dsum_a)
	paused = true
	dsum_a.call("show_report", {"items": [], "total": 0, "count": 0, "slept": true, "pass_out": false, "gold_lost": 0}, gs.get_date_text(), gs.get_weekday_name())
	dsum_a.call("_close")
	_assert_true(paused, "Day summary keeps a pause owned by another overlay")
	paused = false
	await process_frame

	# Freed without _close it still must not leave the clock frozen.
	var dsum_b := dsum_scene.instantiate()
	root.add_child(dsum_b)
	dsum_b.call("show_report", {"items": [], "total": 0, "count": 0, "slept": true, "pass_out": true, "gold_lost": 12}, gs.get_date_text(), gs.get_weekday_name())
	_assert_true(paused, "Day summary pauses the world it opened over")
	root.remove_child(dsum_b)
	dsum_b.free()
	_assert_true(not paused, "Day summary freed without _close releases its own pause")

	# The morning report must outrank every overlay that can still be up at 02:00.
	var dsum_p := (load("res://scenes/ui/day_summary.tscn") as PackedScene).instantiate() as CanvasLayer
	var fish_p := (load("res://scenes/ui/fishing_minigame.tscn") as PackedScene).instantiate() as CanvasLayer
	var pause_p := (load("res://scenes/ui/pause_menu.tscn") as PackedScene).instantiate() as CanvasLayer
	_assert_true(dsum_p.layer > fish_p.layer and dsum_p.layer > pause_p.layer, "Day summary draws above fishing minigame and pause menu")
	dsum_p.free()
	fish_p.free()
	pause_p.free()
	_reset_ui_state()


func _test_overlay_invariants() -> void:
	# Every screen-owning overlay must (a) refuse to open on top of another
	# overlay, and (b) never leave the clock frozen when it is torn down while
	# open. One test covers the whole family so a new shop cannot regress it.
	var overlays := [
		{"path": "res://scenes/ui/seed_shop.tscn", "open": "open_shop", "stacks": true},
		{"path": "res://scenes/ui/tool_shop.tscn", "open": "open_shop", "stacks": true},
		{"path": "res://scenes/ui/community_center.tscn", "open": "open_shop", "stacks": true},
		{"path": "res://scenes/ui/crafting_menu.tscn", "open": "open_shop", "stacks": true},
		{"path": "res://scenes/ui/cooking_pot.tscn", "open": "open_shop", "stacks": true},
		{"path": "res://scenes/ui/quest_board.tscn", "open": "open_board", "stacks": true},
		{"path": "res://scenes/ui/mine_elevator_ui.tscn", "open": "open_shop", "stacks": true},
	]
	for entry in overlays:
		var cfg: Dictionary = entry
		var packed := load(str(cfg["path"])) as PackedScene
		_assert_true(packed != null, "Overlay scene loads: %s" % str(cfg["path"]))
		if packed == null:
			continue
		_reset_ui_state()
		var inst := packed.instantiate()
		root.add_child(inst)
		await process_frame
		inst.call(str(cfg["open"]))
		await process_frame
		_assert_true(paused, "%s pauses the world when opened" % str(cfg["path"]))
		inst.free()
		await process_frame
		_assert_true(not paused, "%s restores the clock when freed while open" % str(cfg["path"]))
		if bool(cfg["stacks"]):
			gs.set_modal_open("overlay_probe_modal", true)
			paused = true
			var stacked := packed.instantiate()
			root.add_child(stacked)
			await process_frame
			stacked.call(str(cfg["open"]))
			await process_frame
			var refused := not is_instance_valid(stacked) or not bool(stacked.visible)
			_assert_true(refused, "%s refuses to open on top of another overlay" % str(cfg["path"]))
			_assert_true(paused, "%s refusal keeps the other overlay's pause" % str(cfg["path"]))
			if is_instance_valid(stacked):
				stacked.free()
			_reset_ui_state()
			await process_frame
	_reset_ui_state()


func _test_story_data_guards() -> void:
	# Static + runtime walk of scripts/utils/story_data.gd: every next_id, item id
	# and tool id must resolve, no node may bounce to itself, and the one-shot
	# reward guards must actually pay out.
	gs.reset_new_game("故事审查", "boy", "spring")
	var sd := load("res://scripts/utils/story_data.gd")
	var src := FileAccess.get_file_as_string("res://scripts/utils/story_data.gd")
	var ids: Array[String] = _story_ids_from_source(src)
	_assert_true(ids.size() >= 90, "story_data declares its full node table (%d ids found)" % ids.size())

	var found := {"dangling": [], "unknown": [], "fallback": [], "selfloop": [], "flags": []}
	for pass_index in range(2):
		if pass_index == 1:
			for raw_flag in (found["flags"] as Array):
				gs.set_flag(str(raw_flag), true)
			gs.clock_minutes = 21 * 60
		gs.best_ski_time = 20.0
		for season in gs.SEASONS:
			gs.current_season = str(season)
			gs.inventory.clear()
			for raw_item in gs.ITEM_NAMES.keys():
				gs.inventory[str(raw_item)] = 99
			for id in ids:
				var node: Dictionary = sd.get_story(id)
				var pages: Array = node.get("pages", [])
				if node.is_empty() or pages.is_empty():
					(found["fallback"] as Array).append(id)
					continue
				if str((pages[0] as Dictionary).get("text", "")) == "..." and (node.get("choices", []) as Array).is_empty():
					(found["fallback"] as Array).append(id)
					continue
				_story_scan_effects(id, node, ids, found)

	_assert_true((found["fallback"] as Array).is_empty(), "every story id resolves to real content (%s)" % str(found["fallback"]))
	_assert_true((found["dangling"] as Array).is_empty(), "no story node links to a missing node (%s)" % str(found["dangling"]))
	_assert_true((found["unknown"] as Array).is_empty(), "every story item/tool id exists in game_state (%s)" % str(found["unknown"]))
	_assert_true((found["selfloop"] as Array).is_empty(), "no story node re-enters itself (%s)" % str(found["selfloop"]))

	# bench_interactable latches "seen_<story>" *before* start_story, so the bench
	# story must pay its first-visit affection without testing that flag.
	gs.reset_new_game("故事审查", "boy", "spring")
	gs.set_flag("seen_bench_woods_glade", true)
	var bench: Dictionary = sd.get_story("bench_woods_glade")
	_assert_eq(int(bench.get("affection_delta", 0)), 1, "Scenic bench pays +1 affection after bench_interactable pre-latches its seen flag")

	# Buying city_coffee must never be cheaper than selling it again.
	var grocer: Dictionary = sd.get_story("npc_city_grocer_hub")
	var coffee_cost := -1
	for raw_choice in (grocer.get("choices", []) as Array):
		var choice: Dictionary = raw_choice
		var gift: Dictionary = choice.get("give_item", {})
		if str(gift.get("id", "")) == "city_coffee":
			coffee_cost = int(choice.get("spend_coins", 0))
	var coffee_sell := int(gs.ITEM_SELL_PRICES.get("city_coffee", 0))
	_assert_true(coffee_cost > coffee_sell, "city_coffee shelf price %d stays above its sell price %d" % [coffee_cost, coffee_sell])

	# The free companion chat used to pay +1 affection on every click; only the
	# first visit may pay.
	gs.set_flag("met_companion", true)
	gs.set_flag("future_chat_done", false)
	var future_aff := func() -> int:
		for raw_choice in (sd.get_story("companion_yard_greet").get("choices", []) as Array):
			var choice: Dictionary = raw_choice
			if str(choice.get("text", "")).contains("未来的日子"):
				return int(choice.get("affection_delta", 0))
		return -1
	var first_aff := int(future_aff.call())
	gs.set_flag("future_chat_done", true)
	var second_aff := int(future_aff.call())
	_assert_eq(first_aff, 1, "Companion future-chat pays affection on the first visit")
	_assert_eq(second_aff, 0, "Companion future-chat pays no affection on repeat visits")

	# Every heart tier must be reachable and the events must fire in order.
	gs.reset_new_game("故事审查", "boy", "spring")
	gs.npc_friendship["companion"] = gs.FRIENDSHIP_PER_HEART * 6
	_assert_eq(gs.try_heart_events("cottage_yard"), "companion_heart_2", "2-heart event triggers from the cottage yard")
	_assert_eq(gs.try_heart_events("cottage_yard"), "companion_heart_4", "4-heart event follows the 2-heart event")
	_assert_eq(gs.try_heart_events("cottage_yard"), "companion_heart_6", "6-heart event is reachable through the same chain")
	_assert_eq(gs.try_heart_events("cottage_yard"), "", "seen heart events never repeat")
	gs.reset_new_game("故事审查", "boy", "spring")


func _story_ids_from_source(src: String) -> Array[String]:
	var out: Array[String] = []
	var rx := RegEx.new()
	rx.compile("\"([a-z0-9_]+)\"")
	var start := src.find("static func get_story(")
	_assert_true(start >= 0, "story_data keeps its get_story dispatch table")
	if start < 0:
		return out
	var stop := src.find("\nstatic func _build_companion_yard_greet")
	var body := src.substr(start, (stop - start) if stop > start else -1)
	for raw_line in body.split("\n"):
		var line := str(raw_line)
		if not line.begins_with("\t\t\"") or line.begins_with("\t\t\t"):
			continue
		var head := line.strip_edges()
		var cut := head.rfind(":")
		if cut >= 0:
			head = head.substr(0, cut)
		for m in rx.search_all(head):
			var id := m.get_string(1)
			if id != "_" and not out.has(id):
				out.append(id)
	return out


func _story_scan_effects(node_id: String, node: Dictionary, ids: Array[String], found: Dictionary) -> void:
	var check := func(where: String, d: Dictionary) -> void:
		for key in ["give_item", "consume_item"]:
			if d.has(key) and typeof(d[key]) == TYPE_DICTIONARY:
				var item_id := str((d[key] as Dictionary).get("id", ""))
				if not item_id.is_empty() and not gs.ITEM_NAMES.has(item_id):
					(found["unknown"] as Array).append("%s item %s" % [where, item_id])
		for key in ["give_items", "consume_items"]:
			if d.has(key) and typeof(d[key]) == TYPE_ARRAY:
				for raw_entry in (d[key] as Array):
					if typeof(raw_entry) != TYPE_DICTIONARY:
						continue
					var item_id := str((raw_entry as Dictionary).get("id", ""))
					if not item_id.is_empty() and not gs.ITEM_NAMES.has(item_id):
						(found["unknown"] as Array).append("%s item %s" % [where, item_id])
		if d.has("give_tool") and not (str(d["give_tool"]) in gs.TOOL_ORDER):
			(found["unknown"] as Array).append("%s tool %s" % [where, str(d["give_tool"])])
		if d.has("next_id"):
			var next_id := str(d["next_id"])
			if not next_id.is_empty():
				if not ids.has(next_id):
					(found["dangling"] as Array).append("%s -> %s" % [where, next_id])
				elif next_id == node_id:
					(found["selfloop"] as Array).append(where)
		if d.has("set_flags") and typeof(d["set_flags"]) == TYPE_DICTIONARY:
			for raw_flag in (d["set_flags"] as Dictionary).keys():
				if not (found["flags"] as Array).has(str(raw_flag)):
					(found["flags"] as Array).append(str(raw_flag))
	check.call(node_id + " (node)", node)
	var choices: Array = node.get("choices", [])
	for i in range(choices.size()):
		if typeof(choices[i]) != TYPE_DICTIONARY:
			(found["unknown"] as Array).append("%s choice %d is not a dictionary" % [node_id, i])
			continue
		check.call("%s (choice %d)" % [node_id, i], choices[i] as Dictionary)


func _test_portal_transition_guards() -> void:
	_reset_ui_state()
	# Suppress the arrival intro: this test drives real transitions and a dialogue
	# box would sit on top of the probes.
	gs.set_flag("intro_seen", true)
	var scene_mgr := root.get_node("SceneManager")
	var nm := root.get_node("NetworkManager")
	# 1. A change started while the world is paused must still complete: the
	#    fade tween used to pause with the tree, so is_transitioning stayed true
	#    forever and the player was frozen with every portal dead.
	paused = true
	gs.set_modal_open("probe_modal", true)
	scene_mgr.call("transition_to", "station_path")
	var t0 := Time.get_ticks_msec()
	while bool(scene_mgr.get("is_transitioning")) and Time.get_ticks_msec() - t0 < 6000:
		await process_frame
	_assert_true(not bool(scene_mgr.get("is_transitioning")), "A scene change started while paused completes")
	_assert_true(not paused, "A scene change releases the pause its old scene owned")
	_assert_eq(gs.current_scene_id, "station_path", "Paused scene change lands on the requested map")
	_assert_true(not gs.has_open_modal(), "A modal key from the freed scene does not survive the change")
	_assert_true(current_scene != null and current_scene.scene_file_path == "res://scenes/world/station_path.tscn", "Paused scene change loads the target scene")
	if dm.is_active:
		dm.force_close()

	# 2. Two calls in one frame: the first wins, the second is dropped (no double
	#    fade, no second world stacked behind the first).
	var changes: Array[int] = [0]
	var counter := func(_sid: String) -> void:
		changes[0] += 1
	scene_mgr.scene_changed.connect(counter)
	scene_mgr.call("transition_to", "stream_valley")
	scene_mgr.call("transition_to", "cottage_yard")
	t0 = Time.get_ticks_msec()
	while bool(scene_mgr.get("is_transitioning")) and Time.get_ticks_msec() - t0 < 6000:
		await process_frame
	if scene_mgr.scene_changed.is_connected(counter):
		scene_mgr.scene_changed.disconnect(counter)
	_assert_eq(changes[0], 1, "Two transition_to calls in one frame change scene exactly once")
	_assert_eq(gs.current_scene_id, "stream_valley", "The first of two same-frame transitions wins")
	_assert_true(current_scene != null and current_scene.scene_file_path == "res://scenes/world/stream_valley.tscn", "Only the first target scene is loaded")

	# 3. A portal body_entered defers one frame; a menu opened in that window used
	#    to start the change anyway and drag the player out of their menu.
	var portal := load("res://scenes/entities/portal_zone.tscn").instantiate() as Area2D
	portal.set("target_scene_id", "windmill_market")
	current_scene.add_child(portal)
	var player := current_scene.get_node_or_null("YSortRoot/Player")
	portal.call("_on_body_entered", player)
	gs.set_modal_open("probe_backpack", true)
	paused = true
	await process_frame
	await process_frame
	_assert_eq(gs.current_scene_id, "stream_valley", "A portal trigger is dropped while a menu owns the screen")
	_assert_true(not bool(scene_mgr.get("is_transitioning")), "The dropped portal trigger starts no transition")
	_reset_ui_state()
	portal.queue_free()
	await process_frame

	# 4. One flower = one wildflower, even when two interacts land in one frame.
	var flower := (load("res://scenes/entities/flower_pickup.tscn") as PackedScene).instantiate()
	flower.set("flower_id", "probe_verify_flower")
	current_scene.add_child(flower)
	gs.picked_flower_ids.erase("probe_verify_flower")
	var flowers_before := int(gs.get_item_count("wildflower"))
	flower.call("interact", player)
	flower.call("interact", player)
	_assert_eq(int(gs.get_item_count("wildflower")), flowers_before + 1, "A double interact on one flower awards one wildflower")
	await process_frame
	_assert_true(not is_instance_valid(flower), "A picked flower frees itself")

	# 5. A client learns about another player's pick through sync_flower_picked:
	#    the local flower has to disappear, or it stays as an unpickable ghost.
	var ghost := (load("res://scenes/entities/flower_pickup.tscn") as PackedScene).instantiate()
	ghost.set("flower_id", "probe_verify_ghost")
	current_scene.add_child(ghost)
	gs.picked_flower_ids.erase("probe_verify_ghost")
	await process_frame
	nm.flower_picked_synced.emit("probe_verify_ghost")
	await process_frame
	_assert_true(not is_instance_valid(ghost), "A flower another player picked is removed locally")
	gs.picked_flower_ids.erase("probe_verify_flower")
	gs.picked_flower_ids.erase("probe_verify_ghost")
	_reset_ui_state()
	# Leave no live world behind for the rest of the suite.
	scene_mgr.set("is_transitioning", false)
	unload_current_scene()
	await process_frame
	await process_frame
	_assert_true(current_scene == null, "The probe world is unloaded again")


func _test_arrival_story_hooks() -> void:
	# Regression for the world_map_base arrival hooks: the destination scene's
	# _ready runs while the fade-in still owns is_transitioning, so the deferred
	# intro / heart event must wait for it instead of bailing out once.
	_reset_ui_state()
	dm.force_close()
	var scene_mgr := root.get_node("SceneManager")
	gs.reset_new_game("到访测试", "boy", "spring", "sunny", false)
	gs.story_flags.erase("intro_seen")
	scene_mgr.set("is_transitioning", true)
	var station := (load("res://scenes/world/station_path.tscn") as PackedScene).instantiate()
	root.add_child(station)
	await process_frame
	await process_frame
	scene_mgr.set("is_transitioning", false)
	for i in range(40):
		await process_frame
	_assert_true(dm.is_active and str(dm.get("_current_story_id")) == "intro_arrival", "The arrival intro plays after the fade instead of being dropped")
	dm.force_close()
	station.queue_free()
	await process_frame
	await process_frame
	gs.story_flags.erase("intro_seen")

	gs.reset_new_game("到访测试", "girl", "spring", "sunny", false)
	gs.npc_friendship["companion"] = gs.FRIENDSHIP_PER_HEART * 4
	gs.heart_events_seen.clear()
	scene_mgr.set("is_transitioning", true)
	var yard := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard)
	await process_frame
	await process_frame
	scene_mgr.set("is_transitioning", false)
	for i in range(40):
		await process_frame
	_assert_true(dm.is_active and str(dm.get("_current_story_id")) == "companion_heart_2", "An arrival heart event plays after the fade instead of being dropped")
	dm.force_close()
	yard.queue_free()
	await process_frame
	_reset_ui_state()


func _test_elevator_modal_ownership() -> void:
	# Same ownership rule as the pause menu: a server drop flips the client to
	# single player while the elevator panel is open, and a close that asks
	# "am I in MP now?" leaves the modal key behind, locking the backpack and
	# every interaction for the rest of the session.
	_reset_ui_state()
	var nm := root.get_node("NetworkManager")
	nm.call("disconnect_from_server")
	nm.set("mode", 1) # NetworkManager.NetMode.CLIENT
	var ui := (load("res://scenes/ui/mine_elevator_ui.tscn") as PackedScene).instantiate()
	root.add_child(ui)
	await process_frame
	ui.call("open_shop")
	_assert_true(bool(gs.has_open_modal()), "MP elevator registers its modal key")
	nm.set("mode", 0) # NetworkManager.NetMode.SINGLEPLAYER
	ui.call("_close")
	await process_frame
	_assert_true(not bool(gs.has_open_modal()), "Closing after an MP drop clears the elevator modal key")
	nm.call("disconnect_from_server")
	_reset_ui_state()
	await process_frame


func _test_shop_modal_ownership() -> void:
	# Every shop/menu owns its modal key by what it took, not by the mode at
	# close time: a server drop while the panel is open used to leak the key and
	# lock the backpack, pause menu and every interaction.
	var overlays := [
		["res://scenes/ui/seed_shop.tscn", "open_shop"],
		["res://scenes/ui/tool_shop.tscn", "open_shop"],
		["res://scenes/ui/community_center.tscn", "open_shop"],
		["res://scenes/ui/crafting_menu.tscn", "open_shop"],
		["res://scenes/ui/cooking_pot.tscn", "open_shop"],
		["res://scenes/ui/quest_board.tscn", "open_board"],
	]
	var nm_shop := root.get_node("NetworkManager")
	nm_shop.call("disconnect_from_server")
	for entry in overlays:
		var packed := load(str(entry[0])) as PackedScene
		_assert_true(packed != null, "%s loads" % str(entry[0]))
		if packed == null:
			continue
		_reset_ui_state()
		nm_shop.set("mode", 1) # NetworkManager.NetMode.CLIENT
		var shop := packed.instantiate()
		root.add_child(shop)
		await process_frame
		shop.call(str(entry[1]))
		_assert_true(bool(gs.has_open_modal()), "%s registers a modal key in MP" % str(entry[0]))
		nm_shop.set("mode", 0) # NetworkManager.NetMode.SINGLEPLAYER
		shop.call("_close")
		await process_frame
		_assert_true(not bool(gs.has_open_modal()), "%s close after an MP drop clears its key" % str(entry[0]))
		# Freed while open must also hand the key back.
		_reset_ui_state()
		nm_shop.set("mode", 1)
		var shop2 := packed.instantiate()
		root.add_child(shop2)
		await process_frame
		shop2.call(str(entry[1]))
		root.remove_child(shop2)
		shop2.free()
		_assert_true(not bool(gs.has_open_modal()), "%s freed while open clears its key" % str(entry[0]))
	nm_shop.call("disconnect_from_server")
	_reset_ui_state()
	await process_frame


func _test_day_ui_guards() -> void:
	_reset_ui_state()

	# DayClockBar: a non-finite clock used to reach _draw and spam "Vector2
	# cannot be normalized" every frame while drawing no hand at all.
	var clock := DayClockBar.new()
	root.add_child(clock)
	clock.size = Vector2(120, 70)
	clock.set_clock(NAN, "深夜")
	_assert_true(is_finite(clock.ratio), "Clock bar turns a NaN ratio into a finite one")
	clock.set_clock(9.0, "深夜")
	_assert_eq(clock.ratio, 1.0, "Clock bar clamps a ratio above 1.0")
	clock.set_clock(-1.0, "深夜")
	_assert_eq(clock.ratio, 0.0, "Clock bar clamps a ratio below 0.0")
	clock.set_clock(0.75, "夜晚")
	_assert_true(is_equal_approx(clock.ratio, 0.75) and clock.phase == "夜晚", "Clock bar keeps a valid ratio and phase text")
	clock.free()

	# StatBar: NaN/INF/negative max must clamp, never poison the tube (a NaN
	# ratio drew no liquid and disabled the low-value pulse).
	var bar := StatBar.new()
	bar.size = Vector2(28, 140)
	bar.vertical = true
	root.add_child(bar)
	bar.set_values(NAN, 100.0)
	_assert_true(is_finite(bar.get_ratio()) and bar.get_ratio() == 0.0, "Stat bar turns a NaN value into an empty finite bar")
	bar.set_values(INF, 100.0)
	_assert_eq(bar.get_ratio(), 1.0, "Stat bar reads +INF as full")
	bar.set_values(-5.0, -20.0)
	_assert_eq(bar.get_ratio(), 0.0, "Stat bar keeps a finite ratio for a negative maximum")
	bar.set_values(NAN, NAN)
	_assert_true(is_finite(bar.max_value) and is_finite(bar.get_ratio()), "Stat bar keeps both fields finite for NaN/NaN")
	bar.set_values(50.0, 100.0)
	_assert_true(is_equal_approx(bar.get_ratio(), 0.5), "Stat bar still reports the exact ratio for normal values")
	bar.free()

	# DialogueBox: a page change replaces the choice rows, it does not stack the
	# previous page's rows (whose bound indices pointed into the new list).
	var box := (load("res://scenes/ui/dialogue_box.tscn") as PackedScene).instantiate()
	root.add_child(box)
	await process_frame
	# The box now nests the rows in a ChoicesScroll when a page needs to scroll.
	var choices_box: VBoxContainer = box.get("choices_box") as VBoxContainer
	var picks: Array = []
	box.choice_selected.connect(func(index: int) -> void: picks.append(index))
	var first_choices: Array[String] = ["甲", "乙"]
	var second_choices: Array[String] = ["新甲", "新乙", "新丙"]
	box.call("display_page", "旁白", "", "第一页。", first_choices)
	box.call("_finish_typing")
	box.call("display_page", "旁白", "", "第二页。", second_choices)
	box.call("_finish_typing")
	_assert_eq(choices_box.get_child_count(), 3, "Dialogue replaces choice rows in place instead of stacking the old page's")
	box.call("_on_choice_pressed", 9)
	_assert_true(picks.is_empty(), "Dialogue drops a choice index the current page no longer has")
	box.call("_on_choice_pressed", 2)
	_assert_true(picks == [2], "Dialogue forwards a valid choice index")
	box.call("hide_box")
	await process_frame
	box.free()

	# DaySummary: a 12-kind shipment must stay fully on screen and the folded
	# tail must still add up to the report it came from.
	var dsum_scene := load("res://scenes/ui/day_summary.tscn") as PackedScene
	var dsum := dsum_scene.instantiate()
	root.add_child(dsum)
	var items: Array = []
	var rest_count := 0
	var rest_gold := 0
	for i in range(12):
		items.append({"id": "probe_%d" % i, "name": "物产%d" % i, "count": i + 1, "price": 10, "total": (i + 1) * 10})
		if i >= 6:
			rest_count += i + 1
			rest_gold += (i + 1) * 10
	dsum.call("show_report", {"items": items, "total": 780, "count": 78, "slept": true, "pass_out": true, "gold_lost": 0}, gs.get_date_text(), gs.get_weekday_name())
	await process_frame
	var dsum_list: RichTextLabel = dsum.get_node("Root/Panel/Margin/VBox/ItemsLabel")
	var dsum_pass: Label = dsum.get_node("Root/Panel/Margin/VBox/PassOutLabel")
	var dsum_energy: Label = dsum.get_node("Root/Panel/Margin/VBox/EnergyLabel")
	_assert_true(dsum_list.get_content_height() <= dsum_list.size.y + 1.0, "Day summary fits 12 shipped kinds without a hidden scroll")
	_assert_true(dsum_list.text.contains("其他 6 种物产 ×%d" % rest_count), "Day summary folds the tail with its real piece count")
	_assert_true(dsum_list.text.contains("%d 金币" % rest_gold), "Day summary folded row keeps the summed gold")
	_assert_eq(dsum_pass.text, "你在深夜累倒了…… 金币没有损失", "Day summary does not print a 0-gold pass-out loss")
	var keep_energy: float = gs.energy
	gs.energy = gs.max_energy * 0.5
	dsum.call("show_report", {"items": [], "total": 0, "count": 0, "slept": true, "pass_out": false, "gold_lost": 0}, gs.get_date_text(), gs.get_weekday_name())
	_assert_true(dsum_energy.text.begins_with("体力 "), "Day summary only claims a full restore the numbers show")
	gs.energy = keep_energy
	dsum.call("_close")
	await process_frame
	_assert_true(not paused, "Day summary releases the pause it took")

	# Enter closes the report exactly once and never leaves the clock frozen.
	_reset_ui_state()
	var enter_sum := dsum_scene.instantiate()
	root.add_child(enter_sum)
	var closes := [0]
	enter_sum.closed.connect(func() -> void: closes[0] += 1)
	enter_sum.call("show_report", {"items": [], "total": 0, "count": 0, "slept": true, "pass_out": false, "gold_lost": 0}, gs.get_date_text(), gs.get_weekday_name())
	await process_frame
	var enter := InputEventKey.new()
	enter.keycode = KEY_ENTER
	enter.physical_keycode = KEY_ENTER
	enter.pressed = true
	root.push_input(enter)
	await process_frame
	_assert_eq(closes[0], 1, "Day summary closes exactly once on Enter")
	_assert_true(not paused, "Enter on the day summary unpauses the world")

	# In multiplayer nothing is paused, so the modal key is the only thing
	# stopping the world from reacting behind the report.
	var nm_day := root.get_node("NetworkManager")
	var prev_mode: int = int(nm_day.get("mode"))
	nm_day.set("mode", 1) # NetworkManager.NetMode.CLIENT
	var mp_sum := dsum_scene.instantiate()
	root.add_child(mp_sum)
	mp_sum.call("show_report", {"items": [], "total": 0, "count": 0, "slept": true, "pass_out": false, "gold_lost": 0}, gs.get_date_text(), gs.get_weekday_name())
	_assert_true(gs.has_open_modal(), "MP day summary claims a modal key instead of pausing")
	root.remove_child(mp_sum)
	mp_sum.free()
	_assert_true(not gs.has_open_modal(), "MP day summary frees its modal key when torn down without closing")
	nm_day.set("mode", prev_mode)
	_reset_ui_state()
	await process_frame


func _test_network_snapshot_guards() -> void:
	# The snapshot / day-settlement handlers consume client- and disk-authored
	# JSON. One non-numeric value used to raise "Nonexistent 'int' constructor"
	# and abort the rest of the packet (hotbar, tools, quests, flags) and the
	# whole day-start broadcast.
	_reset_ui_state()
	var nm := root.get_node("NetworkManager")
	var sm_ns := sm
	var old_mode: int = nm.get("mode")
	var old_dir: String = nm.get("server_save_dir")
	var old_peers: Dictionary = (nm.get("peers_by_id") as Dictionary).duplicate(true)
	var old_zones: Dictionary = (nm.get("peer_zones") as Dictionary).duplicate(true)
	var old_votes: Dictionary = (nm.get("sleep_ready_peers") as Dictionary).duplicate(true)
	var old_names: Dictionary = (nm.get("name_owner") as Dictionary).duplicate(true)
	var old_live: Dictionary = (nm.get("peer_live_state") as Dictionary).duplicate(true)
	var old_state_ms: Dictionary = (nm.get("_last_state_ms") as Dictionary).duplicate(true)
	var world_before_ns: Dictionary = sm_ns.call("serialize_world_state") as Dictionary
	var ns_dir := "user://verify_net_snapshot"
	_ds_wipe(ProjectSettings.globalize_path(ns_dir))
	nm.set("server_save_dir", ns_dir)
	nm.set("mode", 2)
	(nm.get("peer_zones") as Dictionary).clear()
	(nm.get("sleep_ready_peers") as Dictionary).clear()
	(nm.get("_alive_peers") as Dictionary).clear()

	var ns_rec: Callable = func(uid: String, pname: String) -> Dictionary:
		return {
			"player_uid": uid, "auth_token": "0123456789abcdef0123456789abcdef",
			"player_name": pname, "coins": 40,
			"inventory": {"carrot": 5, "wood": 2},
			"energy": 50.0, "health": 20.0, "max_energy": 100.0, "max_health": 100.0,
			"skills": {"farming": 10}, "npc_friendship": {},
			"owned_tools": ["seed", "water", "harvest"], "hotbar_ids": ["", "", "", ""],
			"active_quests": [], "available_quests": [], "shipping_bin": {}, "active_tool": "seed",
		}
	var ns_peer: Dictionary = ns_rec.call("aaaabbbbccccddddeeeeffff00000001", "探针")
	(nm.get("peers_by_id") as Dictionary).clear()
	(nm.get("peers_by_id") as Dictionary)[0] = ns_peer
	(nm.get("_grant_times") as Dictionary).clear()
	nm.call("rpc_tool_swing", "hammer", Vector2.RIGHT)
	var hammer_key := ""
	for k in (nm.get("_grant_times") as Dictionary).keys():
		if str(k).ends_with(":tool_swing"):
			hammer_key = str(k)
	_assert_true(not hammer_key.is_empty(), "Hammer swings are accepted for relay")
	(nm.get("_grant_times") as Dictionary).clear()
	nm.call("rpc_tool_swing", "not_a_tool", Vector2.RIGHT)
	var bogus_swing := false
	for k in (nm.get("_grant_times") as Dictionary).keys():
		if str(k).ends_with(":tool_swing"):
			bogus_swing = true
	_assert_true(not bogus_swing, "Unknown tool ids are dropped before relay")
	(nm.get("_grant_times") as Dictionary).clear()
	nm.call("req_player_action", "sync_personal_snapshot", {
		"inventory": {"carrot": {"junk": 1}, "wood": [2]},
		"skills": {"farming": {"junk": 1}},
		"npc_friendship": {"companion": ["junk"]},
		"personal_story_flags": {"intro_seen": {"junk": 1}},
		"energy": 60.0,
		"hotbar_ids": ["wood", "", "", ""],
		"available_quests": [{"id": "canary", "type": "harvest", "target": 2, "progress": 0, "status": "available"}],
	})
	_assert_eq(int((ns_peer.get("inventory") as Dictionary).get("carrot", -1)), 5,
		"A junk inventory value keeps the stored count instead of aborting the snapshot")
	_assert_eq(float(ns_peer.get("energy", 0.0)), 60.0,
		"A junk value earlier in the packet does not drop the energy update")
	_assert_eq(str((ns_peer.get("hotbar_ids") as Array)[0]), "wood",
		"A junk value earlier in the packet does not drop the hotbar")
	_assert_eq((ns_peer.get("available_quests") as Array).size(), 1,
		"A junk value earlier in the packet does not drop the quests")
	_assert_true(is_finite(float((ns_peer.get("personal_story_flags") as Dictionary).get("intro_seen", 1.0))),
		"A junk flag value is coerced instead of aborting the flags write")

	var ns_nan: Dictionary = ns_rec.call("aaaabbbbccccddddeeeeffff00000001", "探针")
	(nm.get("peers_by_id") as Dictionary)[0] = ns_nan
	(nm.get("_grant_times") as Dictionary).clear()
	nm.call("req_player_action", "sync_personal_snapshot", {"energy": NAN, "health": INF})
	_assert_true(is_finite(float(ns_nan.get("energy", NAN))) and float(ns_nan.get("energy", 0.0)) <= 100.0,
		"NaN energy does not turn into the full snapshot refill")
	_assert_eq(float(ns_nan.get("health", 0.0)), 20.0, "Inf health is ignored")

	# Shared world record: a player who never raced pushes 0.0, which used to be
	# clamped up into a permanent 5.00 s record no real run could beat.
	gs.best_ski_time = 0.0
	(nm.get("_grant_times") as Dictionary).clear()
	nm.call("req_player_action", "sync_personal_snapshot", {"best_ski_time": 0.0})
	_assert_eq(gs.best_ski_time, 0.0, "A never-raced 0.0 claim leaves the world record unset")
	(nm.get("_grant_times") as Dictionary).clear()
	nm.call("req_player_action", "sync_personal_snapshot", {"best_ski_time": NAN})
	_assert_eq(gs.best_ski_time, 0.0, "A NaN ski claim is dropped")
	(nm.get("_grant_times") as Dictionary).clear()
	nm.call("req_player_action", "sync_personal_snapshot", {"best_ski_time": 42.0})
	_assert_eq(gs.best_ski_time, 42.0, "A plausible ski claim still sets the world record")

	# Every reward helper reads record numbers through the guard: a corrupt count
	# no longer aborts the grant half-way.
	var ns_bad: Dictionary = ns_rec.call("bbbbcccc0000ddddeeee00000000003", "坏档")
	ns_bad["inventory"] = {"carrot": {"junk": 1}, "wood": 3}
	ns_bad["coins"] = {"junk": 1}
	ns_bad["skills"] = {"farming": {"junk": 1}}
	_assert_eq(int(nm.call("_rec_get_item", ns_bad, "carrot")), 0, "_rec_get_item tolerates a junk count")
	_assert_eq(int(nm.call("_rec_get_item", ns_bad, "wood")), 3, "_rec_get_item still reads good counts")
	_assert_true(bool(nm.call("_rec_consume_item", ns_bad, "wood", 1)), "_rec_consume_item works next to a junk entry")
	_assert_eq(int(nm.call("_rec_get_item", ns_bad, "wood")), 2, "The consume wrote the reduced count")
	_assert_eq(int(nm.call("_rec_get_skill_level", ns_bad, "farming")), 0, "_rec_get_skill_level tolerates a junk xp")

	# A corrupt record field must not abort the day settlement for later peers.
	var day_before_ns := int(gs.current_day)
	ns_bad["shipping_bin"] = {}
	var ns_good: Dictionary = ns_rec.call("ccccdddd0000eeeeffff00000000002", "好档")
	ns_good["shipping_bin"] = {"carrot": 1}
	(nm.get("peers_by_id") as Dictionary).clear()
	(nm.get("peers_by_id") as Dictionary)[5] = ns_bad
	(nm.get("peers_by_id") as Dictionary)[6] = ns_good
	nm.call("server_trigger_new_day", false)
	_assert_eq(gs.current_day, day_before_ns + 1, "The day advanced exactly once across a corrupt record")
	_assert_eq((ns_good.get("shipping_bin") as Dictionary).size(), 0, "A healthy peer is still settled next to a corrupt record")
	_assert_eq(int(ns_good.get("coins", -1)), 40 + int(gs.ITEM_SELL_PRICES.get("carrot", 8)),
		"A healthy peer is still paid for the shipment")
	_assert_true(is_finite(float(ns_good.get("energy", NAN))), "A healthy peer has finite energy after the roll")

	# Zone entry: the key decides who receives the player's state, and the spawn
	# becomes the teleport baseline, so both are server-owned.
	(nm.get("peers_by_id") as Dictionary).clear()
	(nm.get("peers_by_id") as Dictionary)[0] = ns_rec.call("aaaabbbbccccddddeeeeffff00000001", "探针")
	nm.call("rpc_enter_zone", "cottage_yard", "mine:7", Vector2(1e9, -1e9), -1)
	_assert_eq(str((nm.get("peer_zones") as Dictionary).get(0, "")), "cottage_yard",
		"A forged zone key is replaced by the scene's own key")
	var ns_pos: Dictionary = ((nm.get("peers_by_id") as Dictionary)[0] as Dictionary).get("player_pos", {})
	_assert_true(absf(float(ns_pos.get("x", 0.0))) <= 100000.0 and absf(float(ns_pos.get("y", 0.0))) <= 100000.0,
		"An out-of-world spawn position is clamped")
	nm.call("rpc_enter_zone", "cottage_yard", "cottage_yard", Vector2(NAN, NAN), -1)
	ns_pos = ((nm.get("peers_by_id") as Dictionary)[0] as Dictionary).get("player_pos", {})
	_assert_true(is_finite(float(ns_pos.get("x", NAN))) and is_finite(float(ns_pos.get("y", NAN))),
		"A non-finite spawn position falls back to a finite one")

	# Chat is echoed into a RichTextLabel that prefixes "name: ": a newline or a
	# control char would forge extra lines in every other player's log.
	var ns_line := str(nm.call("_sanitize_chat_text", "  hello\n[color=red]x[/color]\tworld  "))
	_assert_true(not ("\n" in ns_line) and not ("\t" in ns_line), "Chat text keeps to one line")
	_assert_true(ns_line.begins_with("hello"), "Chat text is trimmed")
	_assert_eq(str(nm.call("_sanitize_chat_text", "长".repeat(400))).length(), int(nm.get("MAX_CHAT_LEN")),
		"Chat text is clamped to MAX_CHAT_LEN")
	_assert_eq(str(nm.call("_sanitize_chat_text", "a" + String.chr(27) + "b")), "a b",
		"Chat control characters become spaces")

	# Appearance: unknown ids fall back to safe values instead of being stored.
	(nm.get("peers_by_id") as Dictionary).clear()
	(nm.get("peers_by_id") as Dictionary)[0] = ns_rec.call("aaaabbbbccccddddeeeeffff00000001", "探针")
	nm.call("rpc_change_appearance", "xx", "yy", "zz")
	var ns_app: Dictionary = (nm.get("peers_by_id") as Dictionary)[0]
	_assert_eq(str(ns_app.get("player_gender", "")), "boy", "Unknown gender falls back to boy")
	_assert_eq(str(ns_app.get("player_outfit_style", "")), "classic", "Unknown outfit falls back to classic")
	_assert_eq(str(ns_app.get("player_hair_style", "")), "curlyhair", "Unknown hair keeps the stored style")

	# Handshake: a hand-edited record (junk player_pos / mine_floor) used to abort
	# rpc_hello, so the client waited for a welcome that never came.
	var ns_uid := "eeeeffff0000aaaa1111222233334444"
	var ns_file: Dictionary = ns_rec.call(ns_uid, "坏档案")
	ns_file["current_scene_id"] = "cottage_yard"
	ns_file["mine_floor"] = {}
	ns_file["player_pos"] = "oops"
	sm_ns.call("save_mp_player", ns_dir, ns_file)
	(nm.get("peers_by_id") as Dictionary).clear()
	(nm.get("peer_zones") as Dictionary).clear()
	(nm.get("peer_live_state") as Dictionary).clear()
	nm.call("rpc_hello", 1, "", ns_uid, "0123456789abcdef0123456789abcdef",
		{"update_profile": {"junk": 1}, "player_name": "阿哲"})
	_assert_true((nm.get("peers_by_id") as Dictionary).has(0), "A hand-edited record still completes the handshake")
	_assert_eq(str((nm.get("peer_zones") as Dictionary).get(0, "")), "cottage_yard",
		"The handshake zone comes from the scene, not a junk floor")
	var ns_spawn: Dictionary = (nm.get("peer_live_state") as Dictionary).get(0, {})
	var ns_vec: Vector2 = ns_spawn.get("pos", Vector2(NAN, NAN))
	_assert_true(ns_vec.is_finite() and absf(ns_vec.x) <= 100000.0,
		"The handshake spawn position is finite and in-world")

	# State packets are relayed snapshots: a burst from a modified client must not
	# be forwarded to every peer in the zone.
	(nm.get("peers_by_id") as Dictionary).clear()
	(nm.get("peers_by_id") as Dictionary)[0] = ns_rec.call("aaaabbbbccccddddeeeeffff00000001", "探针")
	(nm.get("peer_zones") as Dictionary)[0] = "cottage_yard"
	(nm.get("peer_live_state") as Dictionary).clear()
	(nm.get("peer_live_state") as Dictionary)[0] = {"pos": Vector2(100, 100), "dir_idx": 0, "anim_idx": 0, "state_bits": 0}
	(nm.get("_last_state_ms") as Dictionary)[0] = Time.get_ticks_msec()
	nm.call("rpc_player_state", Vector2(110, 100), 0, 0, 0)
	_assert_eq(((nm.get("peer_live_state") as Dictionary)[0] as Dictionary).get("pos"), Vector2(100, 100),
		"A state packet inside the relay floor is dropped")

	# Sleep votes: repeat votes count once and one voter never ends a 2-player day.
	(nm.get("peers_by_id") as Dictionary).clear()
	(nm.get("peers_by_id") as Dictionary)[0] = ns_rec.call("aaaabbbbccccddddeeeeffff00000001", "探针")
	(nm.get("peers_by_id") as Dictionary)[1] = ns_rec.call("ddddeeee0000ffff00000000000004", "探针2")
	(nm.get("sleep_ready_peers") as Dictionary).clear()
	day_before_ns = int(gs.current_day)
	var day_stamp: int = int(nm.call("_current_day_stamp"))
	nm.call("rpc_set_sleep_ready", true, day_stamp)
	nm.call("rpc_set_sleep_ready", true, day_stamp)
	_assert_eq((nm.get("sleep_ready_peers") as Dictionary).size(), 1, "A double ready vote counts once")
	_assert_eq(int(gs.current_day), day_before_ns, "One ready vote does not advance a 2-player day")
	# A vote stamped for the day that already settled must not satisfy the new day.
	nm.call("rpc_set_sleep_ready", false, day_stamp)
	nm.call("rpc_set_sleep_ready", true, day_stamp - 1)
	_assert_eq((nm.get("sleep_ready_peers") as Dictionary).size(), 0, "A stale-day ready vote is dropped")
	nm.call("rpc_set_sleep_ready", false, day_stamp)
	_assert_eq((nm.get("sleep_ready_peers") as Dictionary).size(), 0, "A not-ready vote withdraws the vote")

	# restore
	nm.set("mode", old_mode)
	nm.set("server_save_dir", old_dir)
	(nm.get("peers_by_id") as Dictionary).clear()
	for k in old_peers.keys():
		(nm.get("peers_by_id") as Dictionary)[k] = old_peers[k]
	(nm.get("peer_zones") as Dictionary).clear()
	for k in old_zones.keys():
		(nm.get("peer_zones") as Dictionary)[k] = old_zones[k]
	(nm.get("sleep_ready_peers") as Dictionary).clear()
	for k in old_votes.keys():
		(nm.get("sleep_ready_peers") as Dictionary)[k] = old_votes[k]
	(nm.get("_grant_times") as Dictionary).clear()
	(nm.get("name_owner") as Dictionary).clear()
	for k in old_names.keys():
		(nm.get("name_owner") as Dictionary)[k] = old_names[k]
	(nm.get("peer_live_state") as Dictionary).clear()
	for k in old_live.keys():
		(nm.get("peer_live_state") as Dictionary)[k] = old_live[k]
	(nm.get("_last_state_ms") as Dictionary).clear()
	for k in old_state_ms.keys():
		(nm.get("_last_state_ms") as Dictionary)[k] = old_state_ms[k]
	sm_ns.call("apply_world_state", world_before_ns, false)
	gs.best_ski_time = float(world_before_ns.get("best_ski_time", 0.0))
	_ds_wipe(ProjectSettings.globalize_path(ns_dir))
	_reset_ui_state()


func _test_save_persistence_guards() -> void:
	# Round 77: preview/load agreement, hostile save shapes, partial MP world
	# snapshots, lossless 3-cycle round-trips and MP world write failure.
	_reset_ui_state()
	var scratch := "user://verify_r77_persist"
	var abs_scratch := ProjectSettings.globalize_path(scratch)
	_ds_wipe(abs_scratch)
	DirAccess.make_dir_recursive_absolute(abs_scratch)

	var odd_path := scratch + "/odd.json"
	var f := FileAccess.open(odd_path, FileAccess.WRITE)
	f.store_string(JSON.stringify({
		"version": 6, "player_name": "预览", "player_gender": "boy",
		"current_scene_id": "cottage_yard", "player_pos": {"x": 10.0, "y": 20.0},
		"affection": -5, "story_flags": {}, "inventory": {}, "picked_flower_ids": [],
		"year": -3, "day": 99, "season": "not_a_season", "weather": "not_a_weather",
	}, "\t"))
	f.close()
	var preview: Dictionary = sm.get_save_preview(odd_path)
	var loaded: Dictionary = sm.load_game(odd_path)
	_assert_true(bool(loaded.get("ok", false)), "R77: odd save still loads")
	_assert_eq(int(preview.get("year", 0)), gs.current_year, "R77: preview year matches loaded year")
	_assert_eq(int(preview.get("day", 0)), gs.current_day, "R77: preview day matches loaded day")
	_assert_eq(str(preview.get("season", "")), gs.current_season, "R77: preview season matches loaded season")
	_assert_eq(str(preview.get("weather", "")), gs.current_weather, "R77: preview weather matches loaded weather")
	_assert_eq(int(preview.get("affection", -1)), gs.affection, "R77: preview affection matches loaded affection")

	# A container in a text field used to make str() log "Maximum array recursion
	# reached" and turn the machine uid into 200 brackets of junk.
	var deep: Array = []
	for _i in range(200):
		deep = [deep]
	var machine: Dictionary = sm.call("_normalize_machine_record", {
		"uid": deep, "machine_id": "preserves_jar", "x": INF, "y": "1e400", "days_left": 1e300,
	})
	_assert_true(str(machine.get("uid", "")).is_empty(), "R77: container machine uid is dropped")
	_assert_eq(float(machine.get("x", -1.0)), 0.0, "R77: inf machine x becomes 0")
	_assert_eq(int(machine.get("days_left", -1)), 9000000000000000000, "R77: huge machine days_left clamps")

	var ladders: Dictionary = sm.call("_parse_mine_ladders", {
		Vector2(9, 9): {"x": 1, "y": 2},
		"2": {"x": INF, "y": 0},
		"3": {"x": 5.0, "y": 6.0},
		4: Vector2(7.5, 8.5),
	})
	_assert_eq(ladders.size(), 2, "R77: non-floor ladder keys and inf coordinates are dropped")
	_assert_eq(ladders.get(4), Vector2(7.5, 8.5), "R77: int-keyed ladder floor survives parsing")
	var migrated: Dictionary = sm.call("_migrate_save_data", {"version": INF, "season": "summer"})
	_assert_eq(int(migrated.get("version", 0)), int(sm.SAVE_VERSION), "R77: inf version migrates safely")

	gs.reset_new_game("记录", "boy", "spring")
	sm.apply_player_record_to_local({
		"player_name": "记录", "player_gender": "boy", "current_scene_id": "cottage_yard",
		"player_pos": {"x": 1.0, "y": 2.0}, "inventory": {"wildflower": 1},
		"unlocked_codex": [null, {"x": 1}, ["a"], "wildflower"],
	}, false)
	_assert_eq(gs.unlocked_codex.size(), 1, "R77: non-string codex entries are dropped")
	_assert_true("wildflower" in gs.unlocked_codex, "R77: valid codex entry survives")

	gs.reset_new_game("部分", "boy", "winter")
	gs.current_day = 9
	gs.current_weather = "thunderstorm"
	gs.farm_plots = {"1_2": {"crop": "carrot", "stage": 1, "growth": 0.5, "watered": true}}
	var machine_source: Array[Dictionary] = [{
		"uid": "machine_1", "machine_id": "preserves_jar", "scene_id": "cottage_yard",
		"x": 10.5, "y": 20.25, "working": true, "days_left": 2,
		"output": "jam", "output_count": 1, "input": "berry",
	}]
	gs.placed_machines = machine_source.duplicate(true)
	var chests: Array[String] = ["chest_b"]
	gs.opened_chests = chests
	var flowers: Array[String] = ["flower_2"]
	gs.picked_flower_ids = flowers
	gs.mine_ladders = {5: Vector2(1.0, 2.0)}
	gs.festival_claims = {"spring_fair": true}
	sm.apply_world_state({"current_year": 2, "current_season": "summer", "current_day": 3}, false)
	_assert_eq(gs.current_day, 3, "R77: partial world applies its calendar")
	_assert_eq(gs.current_weather, "thunderstorm", "R77: partial world keeps the weather it omits")
	_assert_eq(gs.farm_plots.size(), 1, "R77: partial world keeps the plots it omits")
	_assert_eq(gs.placed_machines.size(), 1, "R77: partial world keeps the machines it omits")
	_assert_eq(gs.opened_chests.size(), 1, "R77: partial world keeps the chests it omits")
	_assert_eq(gs.picked_flower_ids.size(), 1, "R77: partial world keeps the flowers it omits")
	_assert_eq(gs.mine_ladders.size(), 1, "R77: partial world keeps the ladders it omits")
	_assert_eq(gs.festival_claims.size(), 1, "R77: partial world keeps the festival claims it omits")

	# 3-cycle persistence through real JSON: no key may change value or type.
	gs.reset_new_game("往返", "girl", "autumn")
	gs.daily_luck = 0.05  # a rolled luck float can stringify differently after JSON parse
	gs.current_year = 3
	gs.current_day = 11
	gs.current_weather = "rainy"
	gs.tomorrow_weather = "light_snow"
	gs.farm_plots = {"3_4": {"crop": "carrot", "stage": 2, "growth": 1.5, "watered": true}}
	gs.mine_ladders = {2: Vector2(10.5, 20.25), 10: Vector2(-3.0, 4.0)}
	gs.placed_machines = machine_source.duplicate(true)
	gs.machine_counter = 1
	var chests2: Array[String] = ["chest_a"]
	gs.opened_chests = chests2
	var flowers2: Array[String] = ["flower_1"]
	gs.picked_flower_ids = flowers2
	var world_prev: Dictionary = sm.serialize_world_state()
	for cycle in range(3):
		var world_parsed: Variant = JSON.parse_string(JSON.stringify(world_prev))
		sm.apply_world_state(sm.call("_normalize_json_ints", world_parsed) as Dictionary, false)
		var world_next: Dictionary = sm.serialize_world_state()
		_assert_eq(JSON.stringify(world_next), JSON.stringify(world_prev),
			"R77: world round-trip cycle %d is lossless" % cycle)
		world_prev = world_next

	gs.coins = 123
	gs.inventory["wildflower"] = 4
	var codex_seed: Array[String] = ["wildflower"]
	gs.unlocked_codex = codex_seed
	var hotbar: Array[String] = ["wildflower", "", "", ""]
	gs.hotbar_ids = hotbar
	gs.mine_floor = 4
	gs.energy = 55.5
	gs.health = 42.5
	gs.active_tool = "water"
	gs.owned_tools = gs.TOOL_ORDER.duplicate()
	var record_prev: Dictionary = sm.serialize_local_player_record("uidr77", "tok", Vector2(12.5, 34.25))
	for cycle in range(3):
		var record_parsed: Variant = JSON.parse_string(JSON.stringify(record_prev))
		sm.apply_player_record_to_local(sm.call("_normalize_json_ints", record_parsed) as Dictionary, false)
		var record_next: Dictionary = sm.serialize_local_player_record("uidr77", "tok", Vector2(12.5, 34.25))
		_assert_eq(JSON.stringify(record_next), JSON.stringify(record_prev),
			"R77: player round-trip cycle %d is lossless" % cycle)
		record_prev = record_next

	# A failed world write must leave the previous world byte-identical, and a
	# corrupt world must be quarantined rather than deleted.
	var mp_dir := scratch + "/mp"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(mp_dir))
	gs.reset_new_game("服务器", "boy", "summer")
	_assert_true(sm.save_mp_world(mp_dir), "R77: MP world saves")
	var good_bytes := FileAccess.get_file_as_bytes(mp_dir + "/world.json")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(mp_dir + "/world.json.tmp"))
	_assert_true(not sm.save_mp_world(mp_dir), "R77: blocked MP world save reports failure")
	_assert_true(good_bytes == FileAccess.get_file_as_bytes(mp_dir + "/world.json"),
		"R77: failed MP world save keeps the previous bytes")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(mp_dir + "/world.json.tmp"))
	var bad_world := FileAccess.open(mp_dir + "/world.json", FileAccess.WRITE)
	bad_world.store_string("{ broken")
	bad_world.close()
	_assert_true(not sm.load_mp_world(mp_dir), "R77: corrupt MP world reports failure")
	var quarantined := false
	var world_dir := DirAccess.open(mp_dir)
	world_dir.list_dir_begin()
	var entry := world_dir.get_next()
	while not entry.is_empty():
		if entry.begins_with("world.json.corrupt-"):
			quarantined = true
		entry = world_dir.get_next()
	world_dir.list_dir_end()
	_assert_true(quarantined, "R77: corrupt MP world bytes are quarantined")
	_assert_true(not FileAccess.file_exists(mp_dir + "/world.json"), "R77: corrupt MP world is moved aside")

	# has_save/get_save_preview/delete_save must agree on non-save paths.
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(scratch + "/adir"))
	_assert_true(not sm.has_save(scratch + "/adir"), "R77: a directory is not a save")
	_assert_true(not bool(sm.get_save_preview(scratch + "/adir").get("ok", true)), "R77: directory preview fails")
	_assert_true(not sm.delete_save(scratch + "/adir"), "R77: delete_save refuses a directory")
	var empty_file := FileAccess.open(scratch + "/empty.json", FileAccess.WRITE)
	empty_file.close()
	_assert_true(not sm.has_save(scratch + "/empty.json"), "R77: an empty file is not a save")
	_assert_true(sm.delete_save(scratch + "/empty.json"), "R77: an empty save file can be deleted")
	var corrupt_file := FileAccess.open(scratch + "/corrupt.json", FileAccess.WRITE)
	corrupt_file.store_string("{ broken")
	corrupt_file.close()
	_assert_true(not sm.has_save(scratch + "/corrupt.json"), "R77: a corrupt file is not a save")
	_assert_true(sm.delete_save(scratch + "/corrupt.json"), "R77: a corrupt save file can be deleted")

	_ds_wipe(abs_scratch)
	_reset_ui_state()


func _test_remote_and_slime_guards() -> void:
	_reset_ui_state()
	var nm := root.get_node("NetworkManager")
	var prev_mode := int(nm.get("mode"))
	var prev_welcome := bool(nm.get("client_welcome_received"))

	# --- RemotePlayer: frames cache, rename, zoom, interpolation, boat, tool,
	# --- chat, teardown. ---
	var rp := (load("res://scenes/entities/remote_player.tscn") as PackedScene).instantiate() as Node2D
	root.add_child(rp)
	await process_frame
	var spr := rp.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	var label := rp.get_node_or_null("NameLabel") as Label
	var chat := rp.get_node_or_null("ChatBubble") as Label
	var boat := rp.get_node_or_null("BoatSprite") as AnimatedSprite2D
	var tool := rp.get_node_or_null("HeldToolSprite") as Sprite2D
	_assert_true(spr != null and label != null and chat != null and boat != null and tool != null,
		"remote_player scene exposes sprite/label/chat/boat/tool nodes")
	if spr != null and label != null and chat != null and boat != null and tool != null:
		var state := {
			"player_name": "阿哲",
			"player_gender": "boy",
			"player_outfit_style": "classic",
			"player_hair_style": "curlyhair",
			"pos": Vector2(100, 100),
			"dir_idx": 0,
			"anim_idx": 0,
			"state_bits": 0,
		}
		rp.call("setup", 7, state, 3.0)
		await process_frame
		_assert_eq(label.text, "阿哲", "Remote label shows the setup name")
		var frames_a: SpriteFrames = spr.sprite_frames
		rp.call("setup", 7, state, 3.0)
		await process_frame
		_assert_true(spr.sprite_frames == frames_a, "Re-setup with an unchanged look reuses SpriteFrames")
		var renamed := state.duplicate(true)
		renamed["player_name"] = "阿哲#2"
		rp.call("setup", 7, renamed, 3.0)
		await process_frame
		_assert_eq(label.text, "阿哲#2", "A server rename refreshes the remote name label")
		rp.call("apply_appearance", "girl", "sunnyside", "longhair")
		await process_frame
		var frames_b: SpriteFrames = spr.sprite_frames
		_assert_true(frames_b != frames_a, "A real appearance change swaps SpriteFrames")
		rp.call("apply_appearance", "girl", "sunnyside", "longhair")
		await process_frame
		_assert_true(spr.sprite_frames == frames_b, "A repeated identical appearance broadcast reuses SpriteFrames")
		rp.call("apply_appearance", "boy", "classic", "curlyhair")
		await process_frame
		_assert_true(spr.sprite_frames == frames_a, "Switching back reuses the original look's SpriteFrames")

		rp.call("apply_zoom_scale", 2.0)
		_assert_true(label.scale.is_equal_approx(Vector2(0.5, 0.5)) and chat.scale.is_equal_approx(Vector2(0.5, 0.5)),
			"Overhead labels scale by 1/zoom")
		rp.call("apply_zoom_scale", 3.0)

		rp.call("apply_network_state", {"pos": Vector2(100, 100)}, true)
		rp.call("apply_network_state", {"pos": Vector2(NAN, NAN)}, true)
		_assert_true(rp.global_position.is_finite() and rp.global_position.distance_to(Vector2(100, 100)) < 0.01,
			"A non-finite peer position is ignored")
		rp.call("apply_network_state", {"pos": Vector2(180, 100)}, false)
		await create_timer(0.03).timeout
		var mid: Vector2 = rp.global_position
		_assert_true(mid.x > 100.5 and mid.x < 179.5, "An 80 px state update glides")
		await create_timer(0.15).timeout
		_assert_true(rp.global_position.distance_to(Vector2(180, 100)) < 0.01, "The glide lands on the target")
		rp.call("apply_network_state", {"pos": Vector2(500, 100)}, false)
		_assert_true(rp.global_position.distance_to(Vector2(500, 100)) < 0.01, "A 320 px zone jump snaps")
		rp.call("apply_network_state", {"pos": Vector2(500, 100), "state_bits": 1}, true)
		await process_frame
		_assert_true(boat.visible and boat.is_playing() and boat.sprite_frames != null and boat.sprite_frames.get_frame_count("row") == 4,
			"Boating shows the 4-frame row animation")
		rp.call("apply_network_state", {"pos": Vector2(500, 100), "state_bits": 0}, true)
		await process_frame
		_assert_true(not boat.visible and not boat.is_playing(), "Leaving the boat hides and stops it")

		rp.call("play_tool_swing", "axe", Vector2.RIGHT)
		await create_timer(0.05).timeout
		rp.call("play_tool_swing", "pickaxe", Vector2.LEFT)
		await create_timer(0.03).timeout
		_assert_true(tool.visible and tool.texture != null and tool.texture.resource_path.ends_with("pickaxe.png"),
			"A rapid tool switch shows the newest tool texture")
		await create_timer(0.4).timeout
		_assert_true(not tool.visible, "The held tool hides when the newest swing ends")

		rp.call("show_chat_bubble", "x".repeat(80))
		_assert_true(chat.text.length() <= 36, "A long chat line is clipped")
		rp.call("show_chat_bubble", "第一行\n第二行\t尾")
		_assert_true(not chat.text.contains("\n") and not chat.text.contains("\t"), "A chat bubble stays on one line")
		rp.set("_chat_hide_timer", 0.01)
		await create_timer(0.2).timeout
		rp.call("show_chat_bubble", "再来一句")
		await process_frame
		_assert_true(chat.visible and chat.modulate.a > 0.9, "New chat cancels an in-flight fade")
		rp.set("_chat_hide_timer", 0.01)
		await create_timer(0.5).timeout
		_assert_true(not chat.visible, "The chat bubble expires")

		rp.call("play_tool_swing", "axe", Vector2.RIGHT)
		rp.call("show_chat_bubble", "还在吗")
		rp.queue_free()
		await create_timer(0.4).timeout
		_assert_true(not is_instance_valid(rp), "A remote player with pending tweens frees cleanly")

	# --- Slime: cadence, flash, modal, wall chase, knockback, loot parity, tints. ---
	gs.reset_new_game("副本守卫", "boy", "spring")
	nm.set("mode", 0)
	nm.set("client_welcome_received", false)
	var world := Node2D.new()
	root.add_child(world)
	var stub := _SlimeStubPlayer.new()
	stub.add_to_group("player")
	world.add_child(stub)
	stub.global_position = Vector2(100, 100)
	var slime := (load("res://scenes/entities/slime.tscn") as PackedScene).instantiate() as CharacterBody2D
	world.add_child(slime)
	slime.global_position = Vector2(110, 100)
	await physics_frame
	slime.set("_attack_cooldown", 0.05)
	var hits_before := stub.hits
	await create_timer(1.5).timeout
	_assert_eq(stub.hits - hits_before, 2, "A slime lands exactly two bites in 1.5 s at a 1.25 s cadence")
	var all_eight := stub.amounts.size() == stub.hits
	for a in stub.amounts:
		if not is_equal_approx(float(a), 8.0):
			all_eight = false
	_assert_true(all_eight, "Every slime bite applies 8 damage exactly once")

	slime.call("take_damage", 1, Vector2.ZERO)
	await physics_frame
	await process_frame
	_assert_true(float(slime.get("_hit_flash")) > 0.0 and (slime.get_node("AnimatedSprite2D") as AnimatedSprite2D).modulate.r > 1.0,
		"A hit flashes the slime sprite")
	await create_timer(0.3).timeout
	var tint: Color = slime.get("_tint")
	_assert_true((slime.get_node("AnimatedSprite2D") as AnimatedSprite2D).modulate == tint,
		"Hit flash restores the slime tint")

	stub.global_position = Vector2(70, 100)
	slime.set("_attack_cooldown", 0.1)
	gs.set_modal_open("verify_remote_slime_modal", true)
	var frozen_from: Vector2 = slime.global_position
	await create_timer(0.25).timeout
	_assert_true(slime.global_position.distance_to(frozen_from) < 1.0, "An open modal freezes slime movement")
	_assert_true(float(slime.get("_attack_cooldown")) >= 0.49, "An open modal floors the slime attack timer")
	gs.set_modal_open("verify_remote_slime_modal", false)
	await physics_frame

	var wall := StaticBody2D.new()
	wall.collision_layer = 1
	wall.collision_mask = 0
	var wall_shape := CollisionShape2D.new()
	var wall_rect := RectangleShape2D.new()
	wall_rect.size = Vector2(8.0, 120.0)
	wall_shape.shape = wall_rect
	wall.add_child(wall_shape)
	wall.global_position = Vector2(200, 100) # faces at x=196 / 204
	world.add_child(wall)
	stub.global_position = Vector2(260, 100)
	slime.global_position = Vector2(170, 100)
	slime.set("_attack_cooldown", 1.25)
	var wall_hits := stub.hits
	var max_x := slime.global_position.x
	for _i in range(65):
		await physics_frame
		max_x = maxf(max_x, slime.global_position.x)
	_assert_true(max_x >= 189.0 and max_x <= 190.7,
		"A chasing slime presses against the wall face (max x=%.1f, face 196, radius 6)" % max_x)
	_assert_true(slime.test_move(slime.global_transform, Vector2(10, 0)),
		"A further step into the wall is blocked (test_move)")
	_assert_eq(stub.hits, wall_hits, "A slime cannot bite through a wall")

	slime.set_physics_process(false)
	slime.global_position = Vector2(190.2, 100)
	slime.set("hp", 9999)
	for _i in range(5):
		slime.call("take_damage", 1, Vector2(160.0, 100.0))
		await physics_frame
	_assert_true(slime.global_position.x >= 189.9 and slime.global_position.x < 196.0,
		"Knockback cannot shove the slime through the wall (x=%.1f)" % slime.global_position.x)
	world.queue_free()
	await process_frame
	await physics_frame

	nm.set("mode", 1)
	nm.set("client_welcome_received", false)
	gs.reset_new_game("副本联机", "boy", "spring")
	var rock_before: int = int(gs.get_item_count("rock"))
	var coins_before := int(gs.coins)
	var combat_before: int = int(gs.get_skill_xp("combat"))
	var client_world := Node2D.new()
	root.add_child(client_world)
	var client_slime := (load("res://scenes/entities/slime.tscn") as PackedScene).instantiate() as CharacterBody2D
	client_slime.name = "Slime_0"
	client_world.add_child(client_slime)
	await process_frame
	client_slime.set("hp", 1)
	client_slime.call("take_damage", 5)
	await process_frame
	_assert_true(not is_instance_valid(client_slime), "The client removes the slime it killed")
	_assert_eq(int(gs.get_item_count("rock")), rock_before, "The client pays no slime rock (the server does)")
	_assert_eq(int(gs.coins), coins_before, "The client pays no slime coins (the server does)")
	_assert_eq(int(gs.get_skill_xp("combat")), combat_before + 5,
		"The client keeps the 5 combat XP (a snapshot would otherwise erase it)")
	client_world.queue_free()
	await process_frame

	nm.set("mode", 0)
	gs.reset_new_game("副本单机", "boy", "spring")
	var sp_rock: int = int(gs.get_item_count("rock"))
	var sp_coins := int(gs.coins)
	var sp_xp: int = int(gs.get_skill_xp("combat"))
	var sp_world := Node2D.new()
	root.add_child(sp_world)
	var sp_slime := (load("res://scenes/entities/slime.tscn") as PackedScene).instantiate() as CharacterBody2D
	sp_slime.name = "Slime_0"
	sp_world.add_child(sp_slime)
	await process_frame
	sp_slime.set("hp", 1)
	sp_slime.call("take_damage", 5)
	sp_slime.call("take_damage", 5)
	await process_frame
	_assert_eq(int(gs.get_item_count("rock")), sp_rock + 1, "Single-player pays rock once")
	_assert_eq(int(gs.coins), sp_coins + 2, "Single-player pays 2 coins once")
	_assert_eq(int(gs.get_skill_xp("combat")), sp_xp + 5, "Single-player pays combat XP once")
	sp_world.queue_free()
	await process_frame

	var tint_world := Node2D.new()
	root.add_child(tint_world)
	var tints := {}
	for _i in range(4):
		var tint_slime := (load("res://scenes/entities/slime.tscn") as PackedScene).instantiate() as CharacterBody2D
		tint_world.add_child(tint_slime)
		await process_frame
		tints[str((tint_slime.get_node("AnimatedSprite2D") as AnimatedSprite2D).modulate)] = true
	_assert_true(tints.size() > 1, "Slime tints vary between instances")
	tint_world.queue_free()
	await process_frame

	nm.set("mode", prev_mode)
	nm.set("client_welcome_received", prev_welcome)
	_reset_ui_state()


func _test_economy_faucet_guards() -> void:
	# The courier hub paid 35 coins per delivery with no cap while the cheapest
	# order cost ~12, and the well handed out an item with no use every interact.
	_reset_ui_state()
	gs.reset_new_game("水龙头守卫", "boy", "spring", "sunny")
	var sd := load("res://scripts/utils/story_data.gd")
	var hub: Dictionary = sd.get_story("npc_city_courier_hub")
	var paying := 0
	for raw_choice in (hub.get("choices", []) as Array):
		if int((raw_choice as Dictionary).get("add_coins", 0)) > 0:
			paying += 1
	_assert_eq(paying, 3, "A fresh day offers the three paid courier orders")
	var today_key := "%d_%s_%d" % [gs.current_year, gs.current_season, gs.current_day]
	gs.set_flag("courier_order_day", today_key)
	hub = sd.get_story("npc_city_courier_hub")
	var paid_again := 0
	for raw_choice in (hub.get("choices", []) as Array):
		if int((raw_choice as Dictionary).get("add_coins", 0)) > 0:
			paid_again += 1
	_assert_eq(paid_again, 0, "A second delivery on the same day pays nothing")
	_assert_eq((hub.get("choices", []) as Array).size(), 1, "The courier only offers today's 'done' line after delivery")
	gs.advance_day(1, false)
	hub = sd.get_story("npc_city_courier_hub")
	var next_day_pay := 0
	for raw_choice in (hub.get("choices", []) as Array):
		if int((raw_choice as Dictionary).get("add_coins", 0)) > 0:
			next_day_pay += 1
	_assert_eq(next_day_pay, 3, "The courier pays again the next day")
	var well: Dictionary = sd.get_story("facility_well")
	_assert_true(not well.has("give_item"), "The well no longer grants a dead item on every interact")
	var trough: Dictionary = sd.get_story("facility_trough")
	_assert_true(not trough.has("give_item"), "The trough no longer grants a dead item on every interact")
	_reset_ui_state()


func _test_recipe_data_guards() -> void:
	_reset_ui_state()
	# --- walker: every id in every economy table is a real, named item --------
	var table_ids: Array[String] = []
	for raw in gs.CRAFT_RECIPES:
		var craft: Dictionary = raw
		table_ids.append(str(craft.get("id", "")))
		for cid in (craft.get("cost", {}) as Dictionary).keys():
			table_ids.append(str(cid))
	for raw in gs.COOK_RECIPES:
		var cook: Dictionary = raw
		table_ids.append(str(cook.get("id", "")))
		for cid in (cook.get("cost", {}) as Dictionary).keys():
			table_ids.append(str(cid))
	for raw_id in gs.SEED_PRICES.keys():
		table_ids.append(str(raw_id))
	for raw_id in gs.ENERGY_FOOD_RESTORE.keys():
		table_ids.append(str(raw_id))
	for raw_id in gs.KEEPSAKE_SHORT_NAMES.keys():
		table_ids.append(str(raw_id))
	for machine_id in gs.MACHINE_ITEMS:
		table_ids.append(str(machine_id))
	for ore_id in gs.TOOL_UPGRADE_ORES:
		table_ids.append(str(ore_id))
	for crop_id in gs.FARM_CROPS.keys():
		table_ids.append(str(crop_id))
		table_ids.append(str(gs.FARM_CROPS[crop_id].get("seed_item", "")))
		table_ids.append(str(gs.FARM_CROPS[crop_id].get("produce_item", "")))
	var unknown_ids: Array[String] = []
	for item_id in table_ids:
		if item_id.is_empty() or not gs.ITEM_NAMES.has(item_id):
			unknown_ids.append(item_id)
	_assert_true(unknown_ids.is_empty(), "Every economy table id exists in ITEM_NAMES: %s" % str(unknown_ids))

	var broken_icons: Array[String] = []
	for item_id in gs.ITEM_NAMES.keys():
		if not gs.ITEM_ICONS.has(item_id):
			broken_icons.append("%s(no icon)" % str(item_id))
			continue
		if not ResourceLoader.exists(str(gs.ITEM_ICONS[item_id])):
			broken_icons.append("%s(%s)" % [str(item_id), str(gs.ITEM_ICONS[item_id])])
	_assert_true(broken_icons.is_empty(), "ITEM_ICONS maps every item to a file that exists: %s" % str(broken_icons))

	# --- crops: buyable seed, sellable produce, real season, sane regrow -----
	var crop_errors: Array[String] = []
	for crop_id in gs.FARM_CROPS.keys():
		var crop: Dictionary = gs.FARM_CROPS[crop_id]
		var seed_id := str(crop.get("seed_item", ""))
		var produce := str(crop.get("produce_item", ""))
		if not gs.SEED_PRICES.has(seed_id):
			crop_errors.append("%s seed %s not purchasable" % [crop_id, seed_id])
		if not gs.ITEM_SELL_PRICES.has(produce):
			crop_errors.append("%s produce %s unsellable" % [crop_id, produce])
		if not (str(crop.get("season", "")) in gs.SEASONS):
			crop_errors.append("%s has impossible season %s" % [crop_id, str(crop.get("season", ""))])
		var regrow := int(crop.get("regrow", 0))
		if regrow < 0 or regrow >= gs.FARM_MAX_STAGE:
			crop_errors.append("%s regrow %d outside 0..%d" % [crop_id, regrow, gs.FARM_MAX_STAGE - 1])
		if int(gs.ITEM_SELL_PRICES.get(produce, 0)) <= int(gs.SEED_PRICES.get(seed_id, 0)):
			crop_errors.append("%s cannot repay its seed" % crop_id)
		if not (crop_id in gs.ARTISAN_CROPS):
			crop_errors.append("%s missing from ARTISAN_CROPS" % crop_id)
		if not (crop_id in gs.FARM_PLOT_ORDER or crop_id in gs.MARKET_CROP_ORDER):
			crop_errors.append("%s is in no plot order list" % crop_id)
	_assert_true(crop_errors.is_empty(), "Crop table is coherent: %s" % str(crop_errors))

	# --- cooked food: table energy is what eating restores, and [X] sees it --
	for raw in gs.COOK_RECIPES:
		var cook: Dictionary = raw
		var recipe_id := str(cook.get("id", ""))
		_assert_eq(int(gs.ENERGY_FOOD_RESTORE.get(recipe_id, -1)), int(cook.get("energy", 0)), "%s food energy matches its recipe" % recipe_id)
	var unfed: Array[String] = []
	for food_id in gs.ENERGY_FOOD_RESTORE.keys():
		gs.reset_new_game("快吃守卫", "boy", "spring")
		gs.add_item(str(food_id), 1)
		gs.energy = 1.0
		var eaten: Dictionary = gs.eat_best_food()
		if str(eaten.get("item", "")) != str(food_id):
			unfed.append(str(food_id))
	_assert_true(unfed.is_empty(), "[X] fast-eat consumes every food the backpack calls edible: %s" % str(unfed))

	# --- machines: every batch pays more than it eats ------------------------
	var priciest_crop := 0
	for crop_id in gs.FARM_CROPS.keys():
		priciest_crop = maxi(priciest_crop, int(gs.ITEM_SELL_PRICES.get(str(gs.FARM_CROPS[crop_id].get("produce_item", "")), 0)))
	_assert_true(int(gs.ITEM_SELL_PRICES["iron_bar"]) > 5 * int(gs.ITEM_SELL_PRICES["iron_ore"]) + int(gs.ITEM_SELL_PRICES["wood"]), "Smelting black iron adds value over its ore")
	_assert_true(int(gs.ITEM_SELL_PRICES["gold_bar"]) > 5 * int(gs.ITEM_SELL_PRICES["gold_ore"]) + int(gs.ITEM_SELL_PRICES["wood"]), "Smelting gold ore adds value over its ore")
	_assert_true(int(gs.ITEM_SELL_PRICES["wine"]) > priciest_crop, "Keg output beats the priciest crop it accepts")
	_assert_true(int(gs.ITEM_SELL_PRICES["jelly"]) > priciest_crop, "Jar output beats the priciest crop it accepts")

	# --- tools: tier/ore/count/coin arrays stay in step through all upgrades --
	_assert_eq(gs.TOOL_UPGRADE_ORES.size(), gs.TOOL_TIER_NAMES.size() - 1, "One upgrade step per tier past the first")
	_assert_eq(gs.TOOL_UPGRADE_ORE_COUNT.size(), gs.TOOL_TIER_NAMES.size() - 1, "Ore counts cover every upgrade step")
	_assert_eq(gs.TOOL_UPGRADE_COINS.size(), gs.TOOL_TIER_NAMES.size() - 1, "Coin costs cover every upgrade step")
	gs.reset_new_game("工具守卫", "boy", "spring")
	gs.coins = 50000
	for step in range(gs.TOOL_TIER_NAMES.size() - 1):
		var info: Dictionary = gs.get_tool_upgrade_info("axe")
		_assert_true(not bool(info.get("maxed", false)), "Axe upgrade %d is offered below the last tier" % step)
		gs.add_item(str(info.get("ore_id", "")), int(info.get("ore_count", 0)))
		gs.upgrade_tool("axe")
		_assert_eq(gs.get_tool_level("axe"), step + 1, "Axe reaches tier %d" % (step + 1))
	_assert_true(bool(gs.get_tool_upgrade_info("axe").get("maxed", false)), "Axe reports maxed at the last tier name")

	# --- shop vs sell: buying must never mint coins ---------------------------
	for seed_id in gs.SEED_PRICES.keys():
		gs.reset_new_game("套利守卫", "boy", "spring")
		gs.coins = 1000
		gs.ship_all_sellable()
		gs.process_shipping()
		gs.sell_surplus_produce()
		var wallet := int(gs.coins)
		_assert_true(gs.buy_seed(str(seed_id), int(gs.SEED_PRICES[seed_id])), "Seed %s is purchasable" % str(seed_id))
		gs.ship_all_sellable()
		gs.process_shipping()
		gs.sell_surplus_produce()
		_assert_eq(int(gs.coins), wallet - int(gs.SEED_PRICES[seed_id]), "Buying %s then selling everything returns no profit" % str(seed_id))

	# --- labels the player reads ---------------------------------------------
	gs.reset_new_game("标签守卫", "boy", "spring")
	var furnace_uid: String = gs.place_machine("furnace", "cottage_yard", Vector2.ZERO)
	var furnace_hint: String = gs.machine_prompt(furnace_uid)
	_assert_true(furnace_hint.find(str(gs.ITEM_NAMES["iron_ore"])) >= 0, "Furnace hint uses the inventory's ore name")
	_assert_true(furnace_hint.find(str(gs.ITEM_NAMES["gold_ore"])) >= 0, "Furnace hint mentions the gold-ore batch it accepts")
	_assert_eq(str(gs.start_machine(furnace_uid).get("message", "")), furnace_hint, "Furnace refusal repeats the hint instead of a second recipe text")
	var crate_desc := str(gs.get_craft_recipe("town_crate_gift").get("desc", ""))
	_assert_true(crate_desc.find(str(gs.ITEM_SELL_PRICES["town_crate_gift"])) >= 0, "Crate gift description states its shipping payout")
	_assert_true(crate_desc.find("35") >= 0, "Crate gift description states the courier payout")
	gs.reset_new_game("配方验收", "boy", "spring")
	_reset_ui_state()


func _test_shop_flow_guards() -> void:
	# Round 78: every shopping overlay must charge exactly what it prints, stop
	# a double click on one row, and still trade when the player clicks a second,
	# different row at once. The 300 ms gesture lock used to be panel-wide, so
	# the second click of a fast two-row purchase was swallowed with no charge,
	# no toast and no visible change.
	var nm_flow := root.get_node("NetworkManager")
	nm_flow.call("disconnect_from_server")
	_reset_ui_state()

	# --- seed shop: printed price is the charged price ---
	gs.reset_new_game("种子商店守卫", "boy", "spring", "sunny")
	gs.inventory.clear()
	gs.inventory_order.clear()
	gs.coins = 100
	var seed_shop := (load("res://scenes/ui/seed_shop.tscn") as PackedScene).instantiate()
	root.add_child(seed_shop)
	await process_frame
	seed_shop.call("open_shop")
	var seed_grid: GridContainer = seed_shop.get_node("Root/Panel/Margin/VBox/Scroll/Grid")
	var seed_stock: Array = gs.get_seed_shop_stock()
	_assert_eq(seed_grid.get_child_count(), seed_stock.size() + gs.FERTILIZER_DEFS.size() + 2, "Seed shop renders one row per stock entry")
	var first_seed := str((seed_stock[0] as Dictionary)["seed_id"])
	var first_price := int((seed_stock[0] as Dictionary)["price"])
	_assert_true((seed_grid.get_child(0) as Button).text.contains("%d金币" % first_price),
		"The seed row prints the price it charges")
	var seed_wallet := int(gs.coins)
	seed_shop.call("_on_buy", first_seed, first_price)
	await process_frame
	_assert_eq(seed_wallet - int(gs.coins), first_price, "Buying a seed charges the printed price")
	_assert_eq(gs.get_item_count(first_seed), 1, "Buying a seed grants exactly one packet")

	# Exact funds are enough; an empty wallet disables every row.
	var dearest: Dictionary = seed_stock[seed_stock.size() - 1]
	gs.coins = int(dearest["price"])
	seed_shop.call("_refresh")
	await process_frame
	seed_shop.call("_on_buy", str(dearest["seed_id"]), int(dearest["price"]))
	await process_frame
	_assert_eq(int(gs.coins), 0, "A purchase with exact funds is allowed and lands on 0 coins")
	var seed_rows_enabled := 0
	for i in range(seed_grid.get_child_count()):
		if not (seed_grid.get_child(i) as Button).disabled:
			seed_rows_enabled += 1
	_assert_eq(seed_rows_enabled, 0, "An empty wallet disables every seed row")

	# Two different rows in one gesture window both buy; one row twice buys once.
	gs.coins = 200
	seed_shop.call("_refresh")
	await process_frame
	seed_shop.call("_on_buy", str((seed_stock[0] as Dictionary)["seed_id"]), int((seed_stock[0] as Dictionary)["price"]))
	seed_shop.call("_on_buy", str((seed_stock[1] as Dictionary)["seed_id"]), int((seed_stock[1] as Dictionary)["price"]))
	await process_frame
	_assert_eq(gs.get_item_count(str((seed_stock[1] as Dictionary)["seed_id"])), 1,
		"A fast click on a second seed row still buys")
	var seed_paid := int(gs.coins)
	seed_shop.call("_on_buy", str((seed_stock[1] as Dictionary)["seed_id"]), int((seed_stock[1] as Dictionary)["price"]))
	await process_frame
	_assert_eq(gs.get_item_count(str((seed_stock[1] as Dictionary)["seed_id"])), 1,
		"A double click on one seed row buys exactly one packet")
	_assert_eq(int(gs.coins), seed_paid, "A double click on one seed row charges once")
	seed_shop.call("_close")
	await process_frame

	# --- tool shop: the upgraded tier's label is the amount charged ---
	gs.reset_new_game("铁匠铺守卫", "boy", "spring", "sunny")
	gs.inventory.clear()
	gs.inventory_order.clear()
	gs.coins = 1000
	gs.add_item("rock", 5)
	gs.unlock_tool("pickaxe")
	var tool_shop := (load("res://scenes/ui/tool_shop.tscn") as PackedScene).instantiate()
	root.add_child(tool_shop)
	await process_frame
	tool_shop.call("open_shop")
	var upgrade_info: Dictionary = gs.get_tool_upgrade_info("pickaxe")
	_assert_true(bool(upgrade_info.get("ok", false)), "An owned pickaxe is upgradable with 5 stone")
	var tool_wallet := int(gs.coins)
	var rock_before: int = gs.get_item_count("rock")
	tool_shop.call("_on_upgrade", "pickaxe")
	await process_frame
	_assert_eq(gs.get_tool_level("pickaxe"), 1, "The upgrade reaches the labelled tier (铜制)")
	_assert_eq(tool_wallet - int(gs.coins), int(upgrade_info["coin_cost"]), "The upgrade charges the labelled coins")
	_assert_eq(rock_before - gs.get_item_count("rock"), int(upgrade_info["ore_count"]),
		"The upgrade consumes the labelled ore")
	tool_shop.call("_close")
	await process_frame

	# Two different tools trade at once; the slot that turned into 升级 under a
	# double click must not upgrade the tool that was just bought.
	gs.reset_new_game("铁匠铺守卫", "boy", "spring", "sunny")
	gs.inventory.clear()
	gs.inventory_order.clear()
	gs.coins = 1000
	gs.add_item("rock", 5)
	var tool_shop2 := (load("res://scenes/ui/tool_shop.tscn") as PackedScene).instantiate()
	root.add_child(tool_shop2)
	await process_frame
	tool_shop2.call("open_shop")
	var buy_wallet := int(gs.coins)
	tool_shop2.call("_on_buy", "axe")
	tool_shop2.call("_on_upgrade", "axe")
	tool_shop2.call("_on_buy", "sword")
	await process_frame
	_assert_true(gs.has_tool("axe") and gs.has_tool("sword"), "A fast click buys two different tools")
	_assert_eq(buy_wallet - int(gs.coins), gs.get_tool_price("axe") + gs.get_tool_price("sword"),
		"Two tool purchases charge once each")
	_assert_eq(gs.get_tool_level("axe"), 0, "The second press of a double click does not upgrade the tool just bought")
	_assert_eq(gs.get_item_count("rock"), 5, "The refused upgrade keeps the ore")
	tool_shop2.call("_close")
	await process_frame

	# --- community center: announced reward == paid, counts == consumed ---
	gs.reset_new_game("社区中心守卫", "boy", "spring", "sunny")
	gs.inventory.clear()
	gs.inventory_order.clear()
	gs.coins = 0
	gs.bundles_completed.clear()
	var bundle_def: Dictionary = gs.get_bundle_def("mining")
	var bundle_requires: Dictionary = bundle_def.get("requires", {})
	for raw_id in bundle_requires.keys():
		gs.add_item(str(raw_id), int(bundle_requires[raw_id]))
	var center := (load("res://scenes/ui/community_center.tscn") as PackedScene).instantiate()
	root.add_child(center)
	await process_frame
	center.call("open_shop")
	var center_rows: VBoxContainer = center.get_node("Root/Panel/Margin/VBox/Scroll/Rows")
	_assert_eq(center_rows.get_child_count(), gs.BUNDLE_DEFS.size(), "Community center renders one row per bundle")
	center.call("_on_submit", "mining")
	await process_frame
	_assert_eq(int(gs.coins), int(bundle_def["coins"]), "The bundle pays exactly the announced coins")
	_assert_eq(gs.get_item_count(str(bundle_def["item"])), int(bundle_def["amount"]),
		"The bundle pays exactly the announced item")
	var bundle_leftovers := 0
	for raw_id in bundle_requires.keys():
		bundle_leftovers += gs.get_item_count(str(raw_id))
	_assert_eq(bundle_leftovers, 0, "The bundle consumes exactly the stored counts")
	var bundle_paid := int(gs.coins)
	center.call("_on_submit", "mining")
	await process_frame
	_assert_eq(int(gs.coins), bundle_paid, "Submitting the same bundle again pays nothing")
	center.call("_close")
	await process_frame

	# --- crafting menu: cost text == consumed, one gesture one craft ---
	gs.reset_new_game("工坊守卫", "boy", "spring", "sunny")
	gs.inventory.clear()
	gs.inventory_order.clear()
	gs.add_item("rock", 40)
	gs.add_item("wood", 40)
	gs.add_item("iron_ore", 10)
	var craft_menu := (load("res://scenes/ui/crafting_menu.tscn") as PackedScene).instantiate()
	root.add_child(craft_menu)
	await process_frame
	craft_menu.call("open_shop")
	var furnace_cost: Dictionary = gs.get_craft_recipe("furnace")["cost"]
	var keg_cost: Dictionary = gs.get_craft_recipe("keg")["cost"]
	var craft_rock: int = gs.get_item_count("rock")
	var craft_wood: int = gs.get_item_count("wood")
	craft_menu.call("_on_craft", "furnace")
	craft_menu.call("_on_craft", "keg")
	await process_frame
	_assert_eq(gs.get_item_count("furnace"), 1, "A fast click crafts the first recipe")
	_assert_eq(gs.get_item_count("keg"), 1, "A fast click on a second recipe still crafts")
	_assert_eq(craft_rock - gs.get_item_count("rock"),
		int(furnace_cost.get("rock", 0)) + int(keg_cost.get("rock", 0)),
		"Two crafts consume each recipe's printed stone once")
	_assert_eq(craft_wood - gs.get_item_count("wood"),
		int(furnace_cost.get("wood", 0)) + int(keg_cost.get("wood", 0)),
		"Two crafts consume each recipe's printed wood once")
	craft_menu.call("_on_craft", "keg")
	await process_frame
	_assert_eq(gs.get_item_count("keg"), 1, "A double click on one recipe crafts exactly one item")
	craft_menu.call("_close")
	await process_frame

	# --- cooking pot: energy label == what eating restores, one gesture one dish
	gs.reset_new_game("灶台守卫", "boy", "spring", "sunny")
	gs.inventory.clear()
	gs.inventory_order.clear()
	gs.add_item("egg", 1)
	gs.add_item("milk", 1)
	gs.add_item("wheat", 1)
	gs.add_item("wildflower", 2)
	var pot := (load("res://scenes/ui/cooking_pot.tscn") as PackedScene).instantiate()
	root.add_child(pot)
	await process_frame
	pot.call("open_shop")
	for raw in gs.COOK_RECIPES:
		var recipe: Dictionary = raw
		_assert_eq(int(recipe["energy"]), int(gs.ENERGY_FOOD_RESTORE.get(str(recipe["id"]), -1)),
			"The cooking row's energy matches the restore of %s" % str(recipe["id"]))
	pot.call("_on_cook", "fried_egg")
	pot.call("_on_cook", "floral_tea")
	await process_frame
	_assert_eq(gs.get_item_count("fried_egg"), 1, "A fast click cooks the first dish")
	_assert_eq(gs.get_item_count("floral_tea"), 1, "A fast click on a second dish still cooks")
	_assert_eq(gs.get_item_count("egg"), 0, "Cooking consumes exactly the printed ingredients")
	pot.call("_on_cook", "floral_tea")
	await process_frame
	_assert_eq(gs.get_item_count("floral_tea"), 1, "A double click on one dish cooks exactly one")
	pot.call("_close")
	await process_frame

	# --- quest board: goal-only server records, one accept per gesture ---
	gs.reset_new_game("委托板守卫", "boy", "spring", "sunny")
	gs.active_quests.clear()
	gs.available_quests.clear()
	for i in range(12):
		gs.active_quests.append({"id": "flow_hist_%d" % i, "type": "harvest", "title": "旧委托%d" % i,
			"target": 2, "goal": 2, "progress": 2, "status": "completed", "reward_coins": 40, "reward": 40})
	# A server-issued record carries goal/reward only: no target, no desc.
	gs.active_quests.append({"id": "flow_srv", "type": "mine", "title": "矿脉样本",
		"goal": 3, "progress": 1, "status": "active", "reward": 120})
	gs.available_quests.append({"id": "flow_avail", "type": "fish", "title": "柳叔的订单",
		"goal": 2, "progress": 0, "status": "available", "reward": 85,
		"reward_item": "fish", "reward_amount": 1})
	var board := (load("res://scenes/ui/quest_board.tscn") as PackedScene).instantiate()
	root.add_child(board)
	await process_frame
	board.call("open_board", "board")
	var goal_line := str(board.call("_quest_line", gs.active_quests[12]))
	_assert_true(goal_line.contains("1/3"), "A goal-only server quest shows its real progress")
	_assert_true(goal_line.contains("120金币"), "A goal-only server quest shows its coin reward")
	var board_active: int = gs.active_quests.size()
	board.call("_on_accept", "flow_avail")
	await process_frame
	_assert_eq(gs.active_quests.size(), board_active + 1, "Accepting a quest adds exactly one row")
	_assert_eq(gs.available_quests.size(), 0, "The accepted quest leaves the available list")
	_assert_eq(str(gs.active_quests[0].get("status", "")), "active", "Fresh work sits in front of the history")
	board.set("_last_accept_msec", -100000)
	board.call("_on_accept", "flow_avail")
	await process_frame
	_assert_eq(gs.active_quests.size(), board_active + 1, "Accepting a vanished quest id adds nothing")
	board.call("_close")
	await process_frame

	# --- multiplayer client: the server charges, the panel never does ---
	gs.reset_new_game("联机商店守卫", "boy", "spring", "sunny")
	gs.inventory.clear()
	gs.inventory_order.clear()
	gs.coins = 300
	nm_flow.set("mode", 1) # NetworkManager.NetMode.CLIENT
	_reset_ui_state()
	var mp_shop := (load("res://scenes/ui/seed_shop.tscn") as PackedScene).instantiate()
	root.add_child(mp_shop)
	await process_frame
	mp_shop.call("open_shop")
	_assert_true(gs.has_open_modal(), "An MP shop claims a modal key instead of pausing")
	var mp_entry: Dictionary = gs.get_seed_shop_stock()[0]
	mp_shop.call("_on_buy", str(mp_entry["seed_id"]), int(mp_entry["price"]))
	await process_frame
	_assert_eq(int(gs.coins), 300, "An MP client does not charge for a seed locally")
	_assert_eq(gs.get_item_count(str(mp_entry["seed_id"])), 0, "An MP client does not grant the seed locally")
	mp_shop.call("_close")
	await process_frame
	nm_flow.set("mode", 0) # NetworkManager.NetMode.SINGLEPLAYER
	_reset_ui_state()
	await process_frame


func _test_ui_layout_guards() -> void:
	# Overlay panels are fixed rects in the 1280x720 canvas (canvas_items +
	# expand stretch), so any content whose minimum size is bigger is clamped to
	# that minimum and spills out of the 9-patch -- the bottom-anchored dialogue
	# box then pushes its last rows off-screen. Worst real pages: the wardrobe
	# facility offers seven choices (need 369px), the longest toast is the
	# 39-char community-centre completion message, and a full inventory has 59
	# item slots.
	var canvas := Vector2(1280.0, 720.0)
	_reset_ui_state()
	# Headless boots a 64x64 window: anchored panels then lay out against that
	# tiny rect and every "inside the canvas" check fails. Measure at the real
	# logical canvas instead.
	root.size = Vector2i(1280, 720)
	await process_frame
	var dialogue := (load("res://scenes/ui/dialogue_box.tscn") as PackedScene).instantiate()
	root.add_child(dialogue)
	await process_frame
	var dialogue_choices: Array[String] = [
		"蘑菇圆发", "清爽短发", "蓬松绒发", "利刺短发", "田园卷发", "温柔长发", "保持现在的样子",
	]
	dialogue.display_page("苏晴", "res://assets/sprites/characters/girl_portrait.png",
		"想换一个发型吗？挑一个你喜欢的吧。", dialogue_choices, "companion")
	dialogue._finish_typing()
	await process_frame
	await process_frame
	var dlg_panel: Control = dialogue.get_node("RootControl/BottomMargin/Panel")
	var dlg_margin: Control = dialogue.get_node("RootControl/BottomMargin/Panel/Margin")
	var dlg_need: float = dlg_margin.get_combined_minimum_size().y
	_assert_true(dlg_need <= dlg_panel.size.y + 0.5,
		"Dialogue 7-choice content fits the panel (need=%d panel=%d)" % [int(dlg_need), int(dlg_panel.size.y)])
	_assert_true(dlg_margin.get_global_rect().is_equal_approx(dlg_panel.get_global_rect()),
		"Dialogue content box stays inside its 9-patch panel")
	_assert_true(dlg_panel.get_global_rect().end.y <= canvas.y + 0.5,
		"Dialogue panel stays inside the canvas")
	dialogue.queue_free()
	await process_frame

	var hud := (load("res://scenes/ui/hud.tscn") as PackedScene).instantiate()
	root.add_child(hud)
	await process_frame
	var toast_pill: Control = hud.get_node("ToastLayer/ToastPill")
	var toast_label: Label = hud.get_node("ToastLayer/ToastPill/ToastLabel")
	toast_label.text = "社区中心全部收集包完成！奖励 2000 金币 + 精锻工匠徽章，小镇焕然一新！"
	await process_frame
	_assert_true(toast_label.get_line_count() <= 2,
		"HUD toast wraps to at most two lines (lines=%d)" % toast_label.get_line_count())
	_assert_true(toast_label.get_line_count() * toast_label.get_line_height() <= toast_label.size.y + 0.5,
		"HUD toast text fits inside its pill")
	_assert_true(toast_pill.get_global_rect().position.x >= 360.0,
		"HUD toast pill clears the multiplayer chat box")
	_assert_true(toast_pill.get_global_rect().end.y <= canvas.y - 132.0 + 0.5,
		"HUD toast pill clears the multiplayer sleep-vote bar")
	hud.queue_free()
	await process_frame

	var bag := (load("res://scenes/ui/backpack_modal.tscn") as PackedScene).instantiate()
	root.add_child(bag)
	await process_frame
	bag.open_modal()
	await process_frame
	await process_frame
	var outfit_bar: Control = bag.get_node("Root/CenterPanel/Margin/VBox/OutfitBoard/OutfitBar")
	var outfit_board: Control = bag.get_node("Root/CenterPanel/Margin/VBox/OutfitBoard")
	var grid_scroll: Control = bag.get_node("Root/CenterPanel/Margin/VBox/GridBoard/Scroll")
	var bar_need: float = outfit_bar.get_combined_minimum_size().x
	_assert_true(bar_need <= outfit_bar.size.x + 0.5,
		"Backpack outfit row fits its board (need=%d avail=%d)" % [int(bar_need), int(outfit_bar.size.x)])
	_assert_true(outfit_bar.get_global_rect().position.x >= outfit_board.get_global_rect().position.x - 0.5,
		"Backpack outfit row does not start left of its board")
	_assert_true(outfit_bar.get_global_rect().end.x <= outfit_board.get_global_rect().end.x + 0.5,
		"Backpack outfit row does not end right of its board")
	_assert_true(grid_scroll.size.y >= 72.0 * 2.0 + 10.0 - 0.5,
		"Backpack item grid shows two full slot rows (h=%d)" % int(grid_scroll.size.y))
	bag.close_modal()
	bag.queue_free()
	await process_frame
	_reset_ui_state()

	# Every fixed panel must sit inside the canvas it is anchored in.
	var overlays: Array = [
		["res://scenes/ui/title_screen.tscn", "CreationModal/Panel"],
		["res://scenes/ui/title_screen.tscn", "SettingsModal/Panel"],
		["res://scenes/ui/title_screen.tscn", "MultiplayerModal/Panel"],
		["res://scenes/ui/pause_menu.tscn", "Root/CenterPanel"],
		["res://scenes/ui/backpack_modal.tscn", "Root/CenterPanel"],
		["res://scenes/ui/day_summary.tscn", "Root/Panel"],
		["res://scenes/ui/seed_shop.tscn", "Root/Panel"],
		["res://scenes/ui/tool_shop.tscn", "Root/Panel"],
		["res://scenes/ui/quest_board.tscn", "Root/Panel"],
		["res://scenes/ui/community_center.tscn", "Root/Panel"],
		["res://scenes/ui/cooking_pot.tscn", "Root/Panel"],
		["res://scenes/ui/crafting_menu.tscn", "Root/Panel"],
		["res://scenes/ui/mine_elevator_ui.tscn", "Root/Panel"],
		["res://scenes/ui/fishing_minigame.tscn", "Root/Panel"],
	]
	var bounds := Rect2(Vector2.ZERO, canvas).grow(0.5)
	for entry in overlays:
		var inst := (load(str(entry[0])) as PackedScene).instantiate()
		root.add_child(inst)
		await process_frame
		var panel := inst.get_node_or_null(str(entry[1])) as Control
		_assert_true(panel != null, "%s has %s" % [str(entry[0]), str(entry[1])])
		if panel != null:
			_assert_true(bounds.encloses(panel.get_global_rect()),
				"%s panel fits the 1280x720 canvas (rect=%s)" % [str(entry[0]), str(panel.get_global_rect())])
		inst.free()
		await process_frame


func _test_npc_schedule_targets() -> void:
	_reset_ui_state()
	# Every walking NPC must aim at a spot the player can also occupy: inside the
	# map, clear of layer-1 props, unique per scene, reachable from its post and
	# close enough to talk to. Round 72 patched two authored spots by hand; this
	# sweeps the whole day for every map so a new stroll offset or NPC cannot
	# reintroduce a target inside a stall, a tree or a wall.
	if bool(dm.get("is_active")):
		dm.force_close()
	var saved_auto_cycle := bool(gs.get("auto_day_cycle"))
	gs.set("auto_day_cycle", false)
	gs.reset_new_game("排期检查", "boy", "spring")
	gs.set_weather("sunny")
	var probe_shape := RectangleShape2D.new()
	probe_shape.size = Vector2(10, 6)
	var npc_maps := [
		"cottage_yard", "station_path", "stream_valley", "tiny_city",
		"tiny_ski", "whispering_woods", "windmill_market",
	]
	for map_id in npc_maps:
		var packed := load("res://scenes/world/%s.tscn" % map_id) as PackedScene
		_assert_true(packed != null, "NPC map loads: " + map_id)
		if packed == null:
			continue
		var world := packed.instantiate() as Node2D
		root.add_child(world)
		await process_frame
		await physics_frame
		await physics_frame
		if bool(dm.get("is_active")):
			dm.force_close()
		var player := world.get_node_or_null("YSortRoot/Player") as Node2D
		if player != null:
			player.global_position = Vector2(-4000, -4000)
		var walkers: Array = []
		var stack: Array = [world]
		while not stack.is_empty():
			var node: Node = stack.pop_back()
			for child in node.get_children():
				stack.append(child)
			if node is Node2D and node.has_method("get_schedule_target"):
				walkers.append(node)
		_assert_true(not walkers.is_empty(), "%s mounts at least one scheduled NPC" % map_id)
		var map_w := float(world.get("map_width_tiles")) * 16.0
		var map_h := float(world.get("map_height_tiles")) * 16.0
		var space: PhysicsDirectSpaceState2D = walkers[0].get_world_2d().direct_space_state
		var spots: Dictionary = {}
		for season in ["spring", "summer", "autumn", "winter"]:
			gs.set_season(season, false)
			for minutes in range(360, 1561, 30):
				gs.set_clock(minutes)
				var ring: Array = []
				for walker in walkers:
					var target: Vector2 = walker.call("get_schedule_target")
					_assert_true(
						target.x >= 8.0 and target.y >= 8.0 and target.x <= map_w - 8.0 and target.y <= map_h - 8.0,
						"%s/%s stays inside the map at %s (target=%s)" % [map_id, walker.name, gs.get_clock_text(), str(target)]
					)
					var params := PhysicsShapeQueryParameters2D.new()
					params.shape = probe_shape
					params.transform = Transform2D(0.0, target)
					params.collision_mask = 1
					params.collide_with_areas = false
					params.collide_with_bodies = true
					_assert_true(
						space.intersect_shape(params, 1).is_empty(),
						"%s/%s stands clear of props at %s (target=%s)" % [map_id, walker.name, gs.get_clock_text(), str(target)]
					)
					for other in ring:
						_assert_true(
							target.distance_to(other[1] as Vector2) >= 6.0,
							"%s/%s and %s do not share a spot at %s" % [map_id, walker.name, other[0], gs.get_clock_text()]
						)
					ring.append([walker.name, target])
					if not spots.has(walker.name):
						spots[walker.name] = []
					var seen: Array = spots[walker.name]
					var known := false
					for old in seen:
						if (old as Vector2).distance_to(target) < 0.6:
							known = true
					if not known:
						seen.append(target)
		for walker in walkers:
			for spot in spots.get(walker.name, []):
				var reachable := false
				for k in range(16):
					var ang := TAU * float(k) / 16.0
					var stand: Vector2 = (spot as Vector2) + Vector2(cos(ang), sin(ang)) * 13.0
					if stand.x < 8.0 or stand.y < 8.0 or stand.x > map_w - 8.0 or stand.y > map_h - 8.0:
						continue
					var stand_params := PhysicsShapeQueryParameters2D.new()
					stand_params.shape = probe_shape
					stand_params.transform = Transform2D(0.0, stand)
					stand_params.collision_mask = 1
					stand_params.collide_with_areas = false
					stand_params.collide_with_bodies = true
					if not space.intersect_shape(stand_params, 1).is_empty():
						continue
					var ray := PhysicsRayQueryParameters2D.create(stand, spot as Vector2, 1)
					if space.intersect_ray(ray).is_empty():
						reachable = true
						break
				_assert_true(reachable, "%s/%s spot %s is reachable on foot" % [map_id, walker.name, str(spot)])
		for walker in walkers:
			var list: Array = spots.get(walker.name, [])
			if list.size() < 2:
				continue
			var far_clock := 600
			var far_spot: Vector2 = list[0]
			var far_gap := 0.0
			for minutes in range(360, 1561, 30):
				gs.set_clock(minutes)
				if bool(dm.get("is_active")):
					dm.force_close()
				var spot: Vector2 = walker.call("get_schedule_target")
				var gap: float = (list[0] as Vector2).distance_to(spot)
				if gap > far_gap:
					far_gap = gap
					far_spot = spot
					far_clock = minutes
			gs.set_clock(far_clock)
			if bool(dm.get("is_active")):
				dm.force_close()
			walker.position = list[0]
			walker.velocity = Vector2.ZERO
			var reached := false
			for _frame in range(160):
				await physics_frame
				if walker.position.distance_to(far_spot) <= 2.5:
					reached = true
					break
			_assert_true(
				reached,
				"%s/%s walks from %s to %s (stuck at %s, %.2f px short)" % [
					map_id, walker.name, str(list[0]), str(far_spot), str(walker.position),
					walker.position.distance_to(far_spot),
				]
			)
		gs.set_clock(600)
		world.queue_free()
		await process_frame
		await physics_frame
	# The farm girl is the first NPC the player stands next to; she shows hearts in
	# the prompt and the journal, so the gift key must reach her instead of
	# answering "附近没有可以互赠礼物的人".
	gs.reset_new_game("礼物检查", "boy", "spring")
	gs.set_weather("sunny")
	gs.add_item("wildflower", 1)
	var yard := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard)
	await process_frame
	await physics_frame
	if bool(dm.get("is_active")):
		dm.force_close()
	var farmer := yard.get_node("YSortRoot/FarmerNPC")
	var yard_player := yard.get_node("YSortRoot/Player") as Node2D
	_assert_true(farmer.is_in_group("giftable_npcs"), "The farm girl is a gift target")
	_assert_true(farmer.has_method("receive_gift"), "The farm girl can receive gifts")
	if yard_player != null:
		yard_player.global_position = (farmer as Node2D).global_position + Vector2(14, 0)
	var toasts: Array = []
	var catcher := func(text: String) -> void: toasts.append(text)
	gs.toast_requested.connect(catcher)
	await physics_frame
	if yard_player != null:
		yard_player.call("_try_gift_nearby")
	await process_frame
	gs.toast_requested.disconnect(catcher)
	var gift_text := str(toasts[0]) if not toasts.is_empty() else ""
	_assert_true(not toasts.is_empty(), "Gifting the farm girl answers with a toast")
	_assert_true("阿禾" in gift_text, "Gift toast names the farm girl (got: %s)" % gift_text)
	_assert_true(not "farmer" in gift_text, "Gift toast does not leak the raw npc id (got: %s)" % gift_text)
	var marker := farmer.get_node("MarkerLabel") as Label
	_assert_eq(marker.text, "♥", "A farm gift shows the heart marker")
	for _frame in range(110):
		await physics_frame
	_assert_eq(marker.text, "!", "The heart marker restores to the quest bang")
	yard.queue_free()
	await process_frame
	gs.set("auto_day_cycle", saved_auto_cycle)
	_reset_ui_state()


func _test_world_daynight_guards() -> void:
	_reset_ui_state()
	# The probe parks the clock at 24:00/21:00 for long frame loops; with the auto
	# day cycle on, the live yard would tick past 02:00 mid-test, pass the player
	# out and pause the tree for every later test.
	var saved_auto_day := bool(gs.get("auto_day_cycle"))
	gs.set("auto_day_cycle", false)
	gs.set_weather("clear", false)
	gs.set_season("spring", false)
	gs.set_clock(600)
	var yard := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard)
	await process_frame
	await process_frame

	# 1. Tint curve: no >0.05 RGB step on any 10-minute tick across the whole day.
	var prev: Color = yard.call("_tint_for_minutes", gs.CLOCK_START_MINUTES)
	var worst := 0.0
	var worst_at := 0
	var minutes: int = gs.CLOCK_START_MINUTES
	while minutes <= gs.CLOCK_END_MINUTES:
		var cur: Color = yard.call("_tint_for_minutes", minutes)
		var d := maxf(absf(cur.r - prev.r), maxf(absf(cur.g - prev.g), absf(cur.b - prev.b)))
		if d > worst:
			worst = d
			worst_at = minutes
		prev = cur
		minutes += gs.CLOCK_TICK_MINUTES
	_assert_true(worst <= 0.05, "Day/night tint steps <=0.05 per clock tick (worst %.3f at %d)" % [worst, worst_at])

	# 2. Applied tint at noon vs midnight.
	gs.set_clock(720)
	var noon := (yard.get_node("DayNightTint") as CanvasModulate).color
	gs.set_clock(1440)
	var midnight := (yard.get_node("DayNightTint") as CanvasModulate).color
	_assert_true(noon.r >= 0.95 and noon.g >= 0.95, "Noon tint is near white")
	_assert_true(midnight.r <= 0.60 and midnight.b >= 0.70, "Midnight tint is dark blue")

	# 3. One CanvasModulate per map even when setup runs twice.
	yard.call("_setup_day_night")
	var mods := 0
	for c in yard.get_children():
		if c is CanvasModulate:
			mods += 1
	_assert_eq(mods, 1, "A second day/night setup does not stack a second CanvasModulate")

	# 4. Lamps: dim by day, lit by night, pulse, and dead sprites are pruned.
	var w_lights := yard.get_node_or_null("WorldLights") as Node2D
	var entries: Array = yard.get("_world_lights")
	var lamp := w_lights.get_child(0) as Sprite2D
	gs.set_clock(9 * 60)
	var day_alpha := lamp.modulate.a
	gs.set_clock(21 * 60)
	var night_alpha := lamp.modulate.a
	_assert_true(day_alpha < 0.12 and night_alpha > 0.30, "WorldLights lamps dim by day (%.2f) and lit at night (%.2f)" % [day_alpha, night_alpha])
	yard.set("_anim_time", float(yard.get("_anim_time")) + 0.35)
	yard.call("_update_world_lights", 21 * 60)
	_assert_true(not is_equal_approx(lamp.modulate.a, night_alpha), "WorldLights lamps pulse over time")
	var dead := Sprite2D.new()
	w_lights.add_child(dead)
	entries.append({"node": dead, "color": Color.WHITE, "always_warm": false, "seed": 0.0})
	var before_dead := entries.size()
	dead.free()
	yard.call("_update_world_lights", 21 * 60)
	_assert_eq(entries.size(), before_dead - 1, "A freed lamp is pruned instead of erroring every frame")

	# 5. Grade stays in bounds and follows weather without waiting for a clock tick.
	var gmat := yard.get("_grade_material") as ShaderMaterial
	_assert_true(gmat != null, "Outdoor map has the grade material")
	var out_of_bounds := 0
	for m in range(gs.CLOCK_START_MINUTES, gs.CLOCK_END_MINUTES + 1, 60):
		yard.call("_apply_clock_tint", m)
		var w := float(gmat.get_shader_parameter("daylight_warmth"))
		var d := float(gmat.get_shader_parameter("dusk_factor"))
		if w < 0.0 or w > 1.0 or d < 0.0 or d > 1.0:
			out_of_bounds += 1
	_assert_eq(out_of_bounds, 0, "Grade daylight_warmth/dusk_factor stay in [0,1]")
	gs.set_weather("clear", false)
	yard.set("_cloud_dim", 0.0)
	yard.call("_apply_clock_tint", 21 * 60)
	var warm_clear := float(gmat.get_shader_parameter("daylight_warmth"))
	gs.set_weather("thunderstorm", false)
	for i in range(180):
		await process_frame
	var warm_storm := float(gmat.get_shader_parameter("daylight_warmth"))
	_assert_true(warm_storm < warm_clear - 0.03, "Storms dim the grade without a clock tick (%.3f -> %.3f)" % [warm_clear, warm_storm])
	gs.set_weather("clear", false)
	for i in range(180):
		await process_frame
	var warm_back := float(gmat.get_shader_parameter("daylight_warmth"))
	_assert_true(absf(warm_back - warm_clear) < 0.03, "Grade recovers when the storm clears (%.3f)" % warm_back)

	# 6. Steady-state season uniforms are not rewritten; a real change still lands.
	var smat := yard.get("_season_material") as ShaderMaterial
	yard.set("_wetness", 0.0)
	yard.set("_target_wetness", 0.0)
	yard.set("_cloud_dim", 0.0)
	yard.set("_target_cloud_dim", 0.0)
	yard.set("_snow_frost", 0.0)
	yard.set("_target_snow_frost", 0.0)
	yard.call("_sync_season_shader")
	smat.set_shader_parameter("wetness", 0.7777)
	yard.call("_sync_season_shader")
	_assert_true(is_equal_approx(float(smat.get_shader_parameter("wetness")), 0.7777), "Unchanged season uniforms are not rewritten")
	gs.set_clock(20 * 60)
	yard.call("_sync_season_shader")
	_assert_true(float(smat.get_shader_parameter("wetness")) < 0.01, "A real uniform change rewrites the whole season block")
	yard.queue_free()
	await process_frame

	# 7. Indoor maps never write the unused seasonal shader.
	var indoor := (load("res://scenes/world/cottage_interior.tscn") as PackedScene).instantiate()
	root.add_child(indoor)
	await process_frame
	_assert_true(not bool(indoor.get("_season_shader_live")), "Indoor maps skip the seasonal shader")
	var imat := indoor.get("_season_material") as ShaderMaterial
	imat.set_shader_parameter("sun_dapple", 0.4242)
	indoor.call("_sync_season_shader")
	_assert_true(is_equal_approx(float(imat.get_shader_parameter("sun_dapple")), 0.4242), "Indoor map skips unused seasonal uniform writes")
	indoor.queue_free()
	# The yard itself must not outlive this test: its world keeps processing the
	# clock and its _unhandled_input would eat Esc before the next test's modal.
	# (It can already be gone if a teammate freed root's scratch nodes.)
	if is_instance_valid(yard):
		yard.queue_free()
	await process_frame
	await process_frame
	gs.set("auto_day_cycle", saved_auto_day)
	gs.set_clock(gs.CLOCK_START_MINUTES)
	_reset_ui_state()


func _test_dialogue_runtime_walk() -> void:
	# Drive every authored story node through the real DialogueManager:
	#  1. each page advances, choices pay exactly once, chains terminate
	#  2. Esc / force_close pay nothing and report the root id exactly once
	#  3. a choice that became unaffordable after the page was drawn cannot run
	#  4. stories requested while paused/hidden queue or drop without stranding
	var src := FileAccess.get_file_as_string("res://scripts/utils/story_data.gd")
	var ids: Array[String] = _story_ids_from_source(src)
	_assert_true(ids.size() >= 94, "story_data exposes its full node table (%d ids)" % ids.size())

	var stats := {"visits": 0, "picks": 0}
	for id in ids:
		_dlg_walk(id, [], stats)
	_assert_true(int(stats["visits"]) >= 160, "walk replayed every authored node and its chains (%d visits)" % int(stats["visits"]))
	_assert_true(int(stats["picks"]) >= 70, "walk picked every affordable choice (%d picks)" % int(stats["picks"]))
	print("[dialogue walk] %d visits, %d choices" % [int(stats["visits"]), int(stats["picks"])])

	# A story queued behind a paused modal shows up on unpause; one requested
	# while another story is active is dropped without emitting anything.
	_dlg_reset()
	paused = true
	var started: Array = []
	var started_cb := func(sid: String) -> void:
		started.append(sid)
	var finished: Array = []
	var finished_cb := func(sid: String) -> void:
		finished.append(sid)
	dm.dialogue_started.connect(started_cb)
	dm.dialogue_finished.connect(finished_cb)
	dm.start_story("intro_arrival")
	_assert_true(dm.is_active, "a story requested while paused becomes active")
	_assert_true(not dm._box.visible, "a paused story keeps the box hidden behind the modal")
	dm.start_story("companion_station_first")
	_assert_eq(started.size(), 1, "a story requested on top of an active one never emits dialogue_started")
	paused = false
	await process_frame
	await process_frame
	_assert_true(dm._box.visible, "the queued story draws once the tree unpauses")
	_assert_eq(str(dm._current_story_id), "intro_arrival", "the queued story is still the first one")
	dm.force_close()
	dm.dialogue_started.disconnect(started_cb)
	dm.dialogue_finished.disconnect(finished_cb)
	_assert_eq(finished.size(), 1, "closing the queued story emits dialogue_finished once")
	_assert_true(not dm.is_active and not dm._box.visible, "closing the queued story clears the manager and the box")
	_assert_true(not dm._waiting_for_unpause, "closing the queued story clears _waiting_for_unpause")

	# A story that closes while a modal owns the tree releases its wait, and the
	# next story queued behind the same modal appears when it unpauses.
	_dlg_reset()
	paused = true
	dm.start_story("intro_arrival")
	dm.force_close()
	dm.start_story("companion_station_first")
	_assert_true(dm.is_active and not dm._box.visible, "the next paused story queues behind the modal")
	paused = false
	await process_frame
	await process_frame
	_assert_eq(str(dm._current_story_id), "companion_station_first", "the second queued story shows after unpause")
	dm.force_close()

	# Sleeping through a bed choice opens the day summary (tree paused) and the
	# reward page must wait for it instead of drawing underneath.
	_dlg_reset()
	var bed_run: Dictionary = _dlg_replay("facility_bed", [])
	_assert_true(bool(bed_run["ok"]) and bool(bed_run["choosing"]), "the bed reaches its choice page")
	if bool(bed_run["ok"]) and bool(bed_run["choosing"]):
		paused = true
		dm._on_box_choice_selected(0)
		_assert_true(dm.is_active, "the bed story stays active across the sleep")
		_assert_true(dm._waiting_for_unpause, "the follow-up page waits while the day summary owns the tree")
		_assert_true(not dm._box.visible, "the follow-up page never draws under the day summary")
		paused = false
		await process_frame
		await process_frame
		_assert_true(dm._box.visible, "the bed follow-up page appears once the summary closes")
		dm.force_close()
		_assert_true(not dm._waiting_for_unpause, "closing the bed follow-up clears its unpause wait")

	# Hidden box + no active dialogue: starting a story must show it.
	_dlg_reset()
	dm._ensure_box()
	dm._box.hide_box()
	dm.start_story("intro_arrival")
	_assert_true(dm._box.visible, "a story started while the box was hidden shows it again")
	dm.force_close()

	# Affordability re-check: the page was drawn while the player could pay, the
	# purse is emptied afterwards, and the stale choice must not run.
	_dlg_reset()
	var run: Dictionary = _dlg_replay("npc_city_grocer_hub", [])
	_assert_true(bool(run["ok"]) and bool(run["choosing"]), "city grocer reaches its choice page")
	if bool(run["ok"]) and bool(run["choosing"]):
		var drawn: int = dm._page_choices.size()
		_assert_true(drawn >= 3, "city grocer draws its full price list while rich")
		var before: Dictionary = _dlg_snapshot()
		gs.coins = 0
		dm._on_box_choice_selected(0)
		_assert_true(dm._page_choices.size() < drawn, "an unaffordable choice disappears from the list")
		_assert_eq(int(gs.coins), 0, "an unaffordable choice never spends coins")
		for raw_choice in dm._page_choices:
			_assert_true(int((raw_choice as Dictionary).get("spend_coins", 0)) <= int(gs.coins),
				"every listed choice is still affordable")
		dm._on_box_choice_selected(999)
		_assert_true(dm.is_active, "an out-of-range choice index is ignored")
		dm.force_close()
		before["coins"] = 0
		_dlg_assert_unchanged("grocer affordability flip", before, _dlg_snapshot())

	# Item-based affordability: the anvil page was drawn with a full bag, then the
	# ore is gone. The badge that vanished must never be crafted by its old index.
	_dlg_reset()
	run = _dlg_replay("facility_anvil", [])
	_assert_true(bool(run["ok"]) and bool(run["choosing"]), "anvil reaches its choice page")
	if bool(run["ok"]) and bool(run["choosing"]):
		_assert_eq(dm._page_choices.size(), 4, "anvil offers three crafts and a way out while rich")
		for res_id in ["wood", "iron_ore", "crystal_gem", "gold_ore"]:
			gs.inventory[res_id] = 0
		var wood_before: int = gs.get_item_count("wood")
		dm._on_box_choice_selected(0)
		_assert_eq(gs.get_item_count("artisan_toolset"), int((run["base"] as Dictionary)["items"].get("artisan_toolset", 0)),
			"the badge whose ore vanished mid-page cannot be crafted by a stale index")
		_assert_eq(gs.get_item_count("starlight_lantern"), int((run["base"] as Dictionary)["items"].get("starlight_lantern", 0)),
			"the lantern whose gems vanished mid-page cannot be crafted")
		_assert_eq(gs.get_item_count("town_crate_gift"), int((run["base"] as Dictionary)["items"].get("town_crate_gift", 0)),
			"the crate whose wood vanished mid-page cannot be crafted")
		_assert_eq(gs.get_item_count("wood"), wood_before, "no wood is spent by a refused craft")
		_assert_eq(dm._page_choices.size(), 1, "only the way out stays affordable")
		dm.force_close()

	# Chains: node effects + set_flags of the follow-up node pay once, and the
	# dialogue terminates instead of bouncing.
	_dlg_reset()
	var base: Dictionary = _dlg_snapshot()
	dm.start_story("companion_station_first")
	var node_a: Dictionary = dm._current_node.duplicate(true)
	dm._box.call("_finish_typing")
	dm._on_box_advance_requested()
	dm._box.call("_finish_typing")
	_assert_eq(dm._page_choices.size(), 2, "station meeting offers two replies")
	var picked: Dictionary = (dm._page_choices[0] as Dictionary).duplicate(true)
	dm._on_box_choice_selected(0)
	var node_b: Dictionary = dm._current_node.duplicate(true)
	_assert_eq(str(dm._current_story_id), "companion_station_reply_warm", "the choice loads its chained node")
	dm._box.call("_finish_typing")
	dm._on_box_advance_requested()
	dm._box.call("_finish_typing")
	dm._on_box_advance_requested()
	_assert_true(not dm.is_active, "the chained node terminates the dialogue")
	_dlg_assert_ledger("chain station->warm", _dlg_expected(base, [
		{"node": node_a, "choice": picked},
		{"node": node_b, "choice": {}},
	], "companion_station_first"), _dlg_snapshot())
	_dlg_reset()


func _dlg_reset() -> void:
	paused = false
	gs.clear_open_modals()
	dm.force_close()
	dm._waiting_for_unpause = false
	gs.reset_new_game("对话审查", "boy", "spring")
	gs.coins = 5000
	for key in gs.ITEM_NAMES.keys():
		gs.inventory[str(key)] = 50
	gs.heart_events_seen.clear()


func _dlg_snapshot() -> Dictionary:
	return {
		"coins": int(gs.coins),
		"affection": int(gs.affection),
		"items": gs.inventory.duplicate(true),
		"flags": gs.story_flags.duplicate(true),
		"tools": gs.owned_tools.duplicate(),
		"friendship": gs.npc_friendship.duplicate(true),
		"day": int(gs.current_day),
	}


func _dlg_npc_id(node: Dictionary, root: String) -> String:
	# Reuse the product's own routing instead of duplicating its NPC table.
	var saved := str(dm._current_root_id)
	dm._current_root_id = root
	var npc := str(dm._story_npc_id(node))
	dm._current_root_id = saved
	return npc


func _dlg_apply(state: Dictionary, d: Dictionary, root: String) -> void:
	if d.has("spend_coins"):
		state["coins"] = int(state["coins"]) - int(d["spend_coins"])
	if d.has("add_coins"):
		state["coins"] = int(state["coins"]) + int(d["add_coins"])
	if d.has("consume_item"):
		var req: Dictionary = d["consume_item"]
		var have := int((state["items"] as Dictionary).get(str(req["id"]), 0))
		(state["items"] as Dictionary)[str(req["id"])] = have - int(req.get("amount", 1))
	if d.has("consume_items"):
		for raw in (d["consume_items"] as Array):
			if typeof(raw) == TYPE_DICTIONARY:
				var req2: Dictionary = raw
				var have2 := int((state["items"] as Dictionary).get(str(req2["id"]), 0))
				(state["items"] as Dictionary)[str(req2["id"])] = have2 - int(req2.get("amount", 1))
	if d.has("give_item"):
		var gift: Dictionary = d["give_item"]
		var have3 := int((state["items"] as Dictionary).get(str(gift["id"]), 0))
		(state["items"] as Dictionary)[str(gift["id"])] = have3 + int(gift.get("amount", 1))
	if d.has("give_items"):
		for raw in (d["give_items"] as Array):
			if typeof(raw) == TYPE_DICTIONARY:
				var g2: Dictionary = raw
				var have4 := int((state["items"] as Dictionary).get(str(g2["id"]), 0))
				(state["items"] as Dictionary)[str(g2["id"])] = have4 + int(g2.get("amount", 1))
	if d.has("affection_delta") and int(d["affection_delta"]) != 0:
		var delta := int(d["affection_delta"])
		var target := _dlg_npc_id(d, root)
		if target == "companion":
			state["affection"] = int(state["affection"]) + delta
		var fr: Dictionary = state["friendship"]
		fr[target] = int(fr.get(target, 0)) + delta * 25
	if d.has("add_npc_friendship") and typeof(d["add_npc_friendship"]) == TYPE_DICTIONARY:
		var fe: Dictionary = d["add_npc_friendship"]
		var target2 := str(fe.get("npc_id", "companion"))
		var fr2: Dictionary = state["friendship"]
		fr2[target2] = int(fr2.get(target2, 0)) + int(fe.get("points", 0))
	if d.has("give_tool"):
		(state["tools"] as Array).append(str(d["give_tool"]))
	if bool(d.get("claim_ahe_seeds", false)) or d.has("spring_bench_action") or d.has("consume_any_from") or d.has("routine_action"):
		state["unpredictable"] = true
	if bool(d.get("sell_surplus", false)) or bool(d.get("ship_surplus", false)):
		state["unpredictable"] = true
	if bool(d.get("sleep_next_day", false)):
		state["day"] = int(state["day"]) + 1
	var flags: Dictionary = d.get("set_flags", {})
	for key in flags.keys():
		(state["flags"] as Dictionary)[str(key)] = flags[key]


func _dlg_expected(base: Dictionary, trace: Array, root: String) -> Dictionary:
	var state := {
		"coins": int(base["coins"]),
		"affection": int(base["affection"]),
		"items": (base["items"] as Dictionary).duplicate(true),
		"flags": (base["flags"] as Dictionary).duplicate(true),
		"tools": (base["tools"] as Array).duplicate(),
		"friendship": (base["friendship"] as Dictionary).duplicate(true),
		"day": int(base["day"]),
		"unpredictable": false,
	}
	for entry in trace:
		_dlg_apply(state, (entry as Dictionary)["node"], root)
		var choice: Dictionary = (entry as Dictionary)["choice"]
		if not choice.is_empty():
			_dlg_apply(state, choice, root)
	return state


func _dlg_assert_ledger(label: String, expected: Dictionary, actual: Dictionary) -> void:
	if bool(expected["unpredictable"]):
		return
	_assert_eq(int(actual["coins"]), int(expected["coins"]), label + ": coins paid exactly once")
	_assert_eq(int(actual["affection"]), int(expected["affection"]), label + ": affection paid exactly once")
	_assert_eq(int(actual["day"]), int(expected["day"]), label + ": sleep advances exactly one day")
	var expected_items: Dictionary = expected["items"]
	var actual_items: Dictionary = actual["items"]
	for key in expected_items.keys():
		_assert_eq(int(actual_items.get(key, 0)), int(expected_items[key]), "%s: item %s paid exactly once" % [label, str(key)])
	var expected_flags: Dictionary = expected["flags"]
	var actual_flags: Dictionary = actual["flags"]
	for key in expected_flags.keys():
		_assert_eq(actual_flags.get(key, null), expected_flags[key], "%s: flag %s paid exactly once" % [label, str(key)])
	for raw_tool in (expected["tools"] as Array):
		_assert_true(str(raw_tool) in (actual["tools"] as Array), "%s: tool %s granted" % [label, str(raw_tool)])
	var expected_friendship: Dictionary = expected["friendship"]
	var actual_friendship: Dictionary = actual["friendship"]
	for key in expected_friendship.keys():
		_assert_eq(int(actual_friendship.get(key, 0)), int(expected_friendship[key]),
			"%s: friendship with %s paid exactly once" % [label, str(key)])
	for key in actual_items.keys():
		if expected_items.has(key):
			continue
		_assert_eq(int(actual_items[key]), 0, "%s: no unexpected item %s" % [label, str(key)])


func _dlg_assert_unchanged(label: String, before: Dictionary, after: Dictionary) -> void:
	var expected := (before as Dictionary).duplicate(true)
	expected["unpredictable"] = false
	_dlg_assert_ledger(label, expected, after)


func _dlg_advance_current(node_id: String, root: String) -> Dictionary:
	# Click through the pages of the node the manager is already showing. A story
	# that ends here must emit dialogue_finished exactly once with the root id.
	var emitted: Array = []
	var cb := func(sid: String) -> void:
		emitted.append(sid)
	dm.dialogue_finished.connect(cb)
	var node_copy: Dictionary = dm._current_node.duplicate(true)
	_assert_eq(str(dm._current_story_id), node_id, "DialogueManager shows %s" % node_id)
	var guard := 0
	while dm.is_active and guard < 64:
		guard += 1
		_assert_true(dm._box != null and is_instance_valid(dm._box), node_id + ": the box exists")
		if dm._box == null or not is_instance_valid(dm._box):
			break
		_assert_true(dm._box.visible, "%s: the box is visible while the dialogue is active" % node_id)
		dm._box.call("_finish_typing")
		if not dm._page_choices.is_empty():
			dm.dialogue_finished.disconnect(cb)
			return {"ok": true, "node": node_copy, "choosing": true}
		dm._on_box_advance_requested()
	if dm.is_active:
		dm.dialogue_finished.disconnect(cb)
		_assert_true(false, "%s: dialogue left stuck after 64 advances" % node_id)
		return {"ok": false}
	dm.dialogue_finished.disconnect(cb)
	_assert_eq(emitted.size(), 1, "%s: dialogue_finished fires exactly once" % node_id)
	if emitted.size() == 1:
		_assert_eq(str(emitted[0]), root, "%s: dialogue_finished reports the root story id" % node_id)
	_assert_true(not dm._box.visible, "%s: the box is released after the last page" % node_id)
	_assert_true(not dm._waiting_for_unpause, "%s: no unpause wait is left behind" % node_id)
	return {"ok": true, "node": node_copy, "choosing": false}


func _dlg_advance_first(story_id: String, root: String) -> Dictionary:
	if dm.is_active:
		dm.force_close()
	dm.start_story(story_id)
	if not dm.is_active:
		_assert_true(false, "%s: start_story activates the dialogue" % story_id)
		return {"ok": false}
	return _dlg_advance_current(story_id, root)


func _dlg_replay(root: String, path: Array) -> Dictionary:
	# Replays a recorded branch from a clean state; returns the exact node
	# dictionaries the runtime used (builders branch on GameState).
	_dlg_reset()
	var base: Dictionary = _dlg_snapshot()
	var trace: Array = []
	var cur := root
	var res := _dlg_advance_first(cur, root)
	for entry in path:
		if not bool(res.get("ok", false)):
			return res
		trace.append({"node": res["node"], "choice": {}})
		var idx := int((entry as Dictionary)["index"])
		_assert_true(idx >= 0 and idx < dm._page_choices.size(),
			"%s: replayed choice %d exists" % [cur, idx])
		if idx < 0 or idx >= dm._page_choices.size():
			return {"ok": false}
		var choice: Dictionary = (dm._page_choices[idx] as Dictionary).duplicate(true)
		_assert_true(dm._is_choice_affordable(choice), "%s: replayed choice %d is affordable" % [cur, idx])
		(trace[trace.size() - 1] as Dictionary)["choice"] = choice
		dm._on_box_choice_selected(idx)
		cur = str((entry as Dictionary)["next"])
		if cur.is_empty():
			return {"ok": true, "base": base, "trace": trace, "choosing": false, "cur": cur}
		res = _dlg_advance_current(cur, root)
	if not bool(res.get("ok", false)):
		return res
	trace.append({"node": res["node"], "choice": {}})
	var out := {"ok": true, "base": base, "trace": trace, "choosing": bool(res["choosing"]), "cur": cur}
	if bool(res["choosing"]):
		out["choices"] = dm._page_choices.duplicate(true)
	return out


func _dlg_walk(root: String, path: Array, stats: Dictionary) -> void:
	if path.size() > 6:
		_assert_true(false, "%s: choice chain deeper than 6" % root)
		return
	var run: Dictionary = _dlg_replay(root, path)
	if not bool(run.get("ok", false)):
		return
	var label := root + str(path)
	var trace: Array = run["trace"]
	stats["visits"] = int(stats["visits"]) + 1
	if bool(run["choosing"]):
		var available: Array = run["choices"]
		_assert_true(not available.is_empty(), label + ": a choice page always has an affordable choice")
		# Aborting on the choice page must not pay the node's own effects.
		var before: Dictionary = _dlg_snapshot()
		dm.force_close()
		_dlg_assert_unchanged(label + " abort at choice", before, _dlg_snapshot())
		_assert_true(not dm.is_active and not dm._box.visible, label + ": abort clears the manager and the box")
		for i in range(available.size()):
			var choice: Dictionary = available[i]
			var next_path: Array = path.duplicate(true)
			next_path.append({"index": i, "next": str(choice.get("next_id", ""))})
			stats["picks"] = int(stats["picks"]) + 1
			_dlg_walk(root, next_path, stats)
		return
	_dlg_assert_ledger(label, _dlg_expected(run["base"], trace, root), _dlg_snapshot())


func _test_dialogue_box_guards() -> void:
	# The real window is 1280x720; headless reports a square viewport, so the panel
	# budget is only meaningful at the shipped height. Restore it afterwards.
	var original_view: Vector2 = root.get_visible_rect().size
	root.size = Vector2i(1280, 720)
	_dlg_reset()
	await process_frame
	await process_frame
	var box: CanvasLayer = dm._ensure_box()
	# typing can be skipped with one click
	box.display_page("旁白", "", "这是一段用来测试打字机的旁白文本。", [] as Array[String])
	_assert_true(box._is_typing, "display_page starts the typewriter")
	_assert_true(bool(box.call("_handle_advance")), "the first click during typing is consumed")
	_assert_true(not box._is_typing and box.body_label.visible_characters == -1, "the click reveals the whole page")
	# swapping pages mid-type restarts the effect and never leaks the old options
	box.display_page("旁白", "", "第一页第一页第一页", ["甲", "乙"] as Array[String])
	await process_frame
	box._char_accum = 3.0
	box._process(0.1)
	_assert_true(box.body_label.visible_characters > 0, "typing reveals characters over time")
	box.display_page("旁白", "", "第二页", [] as Array[String])
	_assert_eq(box.body_label.visible_characters, 0, "a page change mid-type restarts the reveal")
	_assert_true(box._is_typing, "a page change mid-type keeps typing")
	box.call("_finish_typing")
	_assert_true(not box.choices_box.visible, "the previous page's options are dropped on a page change")
	# Esc during typing leaves the conversation (it does not just skip the text)
	_dlg_reset()
	dm.start_story("intro_arrival")
	_assert_true(dm._box._is_typing, "a story starts typing its first page")
	var esc := InputEventAction.new()
	esc.action = "ui_cancel"
	esc.pressed = true
	dm._box.call("_input", esc)
	_assert_true(not dm.is_active, "Esc during typing ends the dialogue")
	_assert_true(not dm._box.visible, "Esc during typing releases the box")
	# zero-character pages finish immediately, with and without options
	box.display_page("旁白", "", "", [] as Array[String])
	box._process(0.016)
	_assert_true(not box._is_typing, "a zero-character page finishes typing at once")
	_assert_true(box.continue_hint.visible, "a zero-character page shows the continue hint")
	box.display_page("旁白", "", "", ["甲", "乙"] as Array[String])
	box._process(0.016)
	await process_frame
	await process_frame
	_assert_true(not box._is_typing, "a zero-character page with options still finishes typing")
	_assert_eq(box.choices_box.get_child_count(), 2, "a zero-character page still builds its option buttons")
	# every authored choice page must stay inside the 380px panel
	var sd := load("res://scripts/utils/story_data.gd")
	var ids: Array[String] = _story_ids_from_source(FileAccess.get_file_as_string("res://scripts/utils/story_data.gd"))
	_dlg_reset()
	gs.clock_minutes = 21 * 60
	var worst := ""
	var worst_overflow := -99999.0
	var widest := 0
	for id in ids:
		var node: Dictionary = sd.get_story(id)
		var choices: Array = node.get("choices", [])
		if choices.is_empty():
			continue
		widest = maxi(widest, choices.size())
		var pages: Array = node.get("pages", [])
		var page: Dictionary = pages[pages.size() - 1] if not pages.is_empty() else {}
		var labels: Array[String] = []
		for raw_choice in choices:
			labels.append(gs.format_story_text(str((raw_choice as Dictionary).get("text", ""))))
		box.display_page("旁白", "", gs.format_story_text(str(page.get("text", ""))), labels)
		box.call("_finish_typing")
		await process_frame
		await process_frame
		await process_frame
		await _dlg_assert_choices_inside(id, box, choices.size())
		var panel_end: float = box.panel.get_global_rect().end.y
		var list_end: float = box.choices_box.get_global_rect().end.y
		if box._choices_scroll != null and is_instance_valid(box._choices_scroll):
			list_end = box._choices_scroll.get_global_rect().end.y
		if panel_end - list_end > worst_overflow:
			worst_overflow = panel_end - list_end
			worst = "%s (%d choices)" % [id, choices.size()]
	_assert_true(widest >= 11, "the companion can offer eleven choices at once (%d)" % widest)
	print("[dialogue layout] tightest page: %s, %.1fpx inside the panel" % [worst, worst_overflow])
	box.hide_box()
	root.size = Vector2i(original_view)
	await process_frame
	_dlg_reset()


func _dlg_assert_choices_inside(label: String, box: CanvasLayer, count: int) -> void:
	var panel_rect: Rect2 = box.panel.get_global_rect()
	var scroll: ScrollContainer = box._choices_scroll
	var visible_rect: Rect2 = box.choices_box.get_global_rect()
	var clipped := false
	if scroll != null and is_instance_valid(scroll):
		visible_rect = scroll.get_global_rect()
		clipped = true
	_assert_true(visible_rect.end.y <= panel_rect.end.y + 0.5,
		"%s: the option list stays inside the dialogue panel (%.1fpx past)" % [label, visible_rect.end.y - panel_rect.end.y])
	_assert_eq(box.choices_box.get_child_count(), count, "%s: every choice gets a button" % label)
	if box.choices_box.get_child_count() != count:
		return
	var last_btn: Control = box.choices_box.get_child(box.choices_box.get_child_count() - 1) as Control
	_assert_true((last_btn as Button).pressed.get_connections().size() > 0,
		label + ": the last choice button is wired to a handler")
	_assert_true((last_btn as Button).disabled == false, label + ": the last choice button is clickable")
	var needed: float = box.choices_box.get_combined_minimum_size().y
	if clipped and needed > visible_rect.size.y + 0.5:
		_assert_true(scroll.get_v_scroll_bar().visible, label + ": an overflowing list shows a scrollbar")
		scroll.scroll_vertical = 1 << 20
		await process_frame
		await process_frame
		_assert_true(last_btn.get_global_rect().end.y <= visible_rect.end.y + 1.0,
			"%s: the last choice is reachable by scrolling" % label)
	else:
		_assert_true(last_btn.get_global_rect().end.y <= panel_rect.end.y + 0.5,
			"%s: the last choice stays inside the panel" % label)


func _test_farm_harvest_repeat_guard() -> void:
	_reset_ui_state()
	gs.reset_new_game("收获连按", "boy", "spring", "sunny")
	gs.add_item("carrot_seed", 3)
	var pid := "verify_harvest_repeat"
	var plot_scene := load("res://scenes/entities/farm_plot.tscn") as PackedScene

	# Direct interact double tap: harvest once, do not re-sow with the earned seed.
	var plot := plot_scene.instantiate() as Node2D
	plot.set("plot_id", pid)
	plot.set("crop_id", "carrot")
	root.add_child(plot)
	await process_frame
	gs.farm_plots[pid] = {"crop": "carrot", "stage": gs.FARM_MAX_STAGE, "growth": 0.0, "watered": false}
	plot.call("interact", null)
	plot.call("interact", null)
	_assert_eq(gs.get_item_count("carrot"), 1, "Double harvest yields exactly one carrot")
	_assert_eq(gs.get_item_count("carrot_seed"), 4, "Double harvest keeps the earned seed")
	_assert_true(not gs.farm_plots.has(pid), "Double harvest leaves the bed empty instead of re-sowing it")
	plot.queue_free()
	await process_frame

	# Tool swings land through apply_tool_hit; the same one-action rule applies.
	var swing_plot := plot_scene.instantiate() as Node2D
	swing_plot.set("plot_id", pid)
	swing_plot.set("crop_id", "carrot")
	root.add_child(swing_plot)
	await process_frame
	gs.farm_plots[pid] = {"crop": "carrot", "stage": gs.FARM_MAX_STAGE, "growth": 0.0, "watered": false}
	swing_plot.call("apply_tool_hit", null, "harvest")
	swing_plot.call("apply_tool_hit", null, "harvest")
	_assert_eq(gs.get_item_count("carrot"), 2, "Double tool swing harvests exactly one more")
	_assert_true(not gs.farm_plots.has(pid), "Double tool swing does not re-sow the bed")
	swing_plot.queue_free()
	await process_frame

	# The lock is short: a deliberate second press still sows.
	var guard_plot := plot_scene.instantiate() as Node2D
	guard_plot.set("plot_id", pid)
	guard_plot.set("crop_id", "carrot")
	root.add_child(guard_plot)
	await process_frame
	gs.farm_plots[pid] = {"crop": "carrot", "stage": gs.FARM_MAX_STAGE, "growth": 0.0, "watered": false}
	guard_plot.call("interact", null)
	await create_timer(0.5).timeout
	while Time.get_ticks_msec() <= int(guard_plot.get("_next_action_ms")):
		await process_frame
	guard_plot.call("interact", null)
	_assert_true(gs.farm_plots.has(pid), "A deliberate press after the guard re-sows the bed")
	guard_plot.queue_free()
	await process_frame

	# MP client: one harvest request per tap; the follow-up must not become "sow".
	gs.reset_new_game("联机收获", "boy", "spring", "sunny")
	var mp_plot := plot_scene.instantiate() as Node2D
	mp_plot.set("plot_id", pid)
	mp_plot.set("crop_id", "carrot")
	root.add_child(mp_plot)
	await process_frame
	gs.farm_plots[pid] = {"crop": "carrot", "stage": gs.FARM_MAX_STAGE, "growth": 0.0, "watered": false}
	var nm := root.get_node("NetworkManager")
	nm.set("mode", 1)
	nm.set("client_welcome_received", false)
	var first: Dictionary = mp_plot.call("_execute_farm_action", null)
	var second: Dictionary = mp_plot.call("_execute_farm_action", null)
	nm.set("mode", 0)
	_assert_eq(str(first.get("tool", "")), "harvest", "MP client asks the server for a harvest")
	_assert_true(not bool(second.get("acted", true)), "MP client blocks the same-frame follow-up request")
	mp_plot.queue_free()
	gs.farm_plots.erase(pid)
	await process_frame
	_reset_ui_state()


func _test_audio_lifecycle_guards() -> void:
	# Crossfades, ambient beds and the SFX pool are tween/cache driven; these
	# guards pin the states a player can hear. Audio is not audible headless, so
	# every check reads playing/stream/volume_db instead.
	var prev_season: String = gs.current_season
	var prev_weather: String = gs.current_weather
	var was_paused := paused
	paused = false
	gs.set_season("spring", false)
	gs.set_weather("sunny", false)
	am.stop_all()
	var bgm_a := am.get_node("BGMPlayerA") as AudioStreamPlayer
	var bgm_b := am.get_node("BGMPlayerB") as AudioStreamPlayer
	var water := am.get_node("AmbientWater") as AudioStreamPlayer

	# 1) valley -> cottage -> valley inside the 0.6 s fade: the returning track
	#    resumes, ends up alone, and the outgoing voice stops at the fade floor.
	am.play_bgm("meadow")
	await create_timer(0.9).timeout
	var meadow: AudioStreamPlayer = bgm_a if bgm_a.playing else bgm_b
	var outgoing: AudioStreamPlayer = bgm_b if meadow == bgm_a else bgm_a
	var pos_before := meadow.get_playback_position()
	am.play_bgm("cottage")
	await create_timer(0.2).timeout
	am.play_bgm("meadow")
	await create_timer(0.9).timeout
	_assert_true(meadow.playing and not outgoing.playing, "A->B->A leaves exactly one BGM voice")
	_assert_true(is_equal_approx(meadow.volume_db, 0.0), "A->B->A restores the BGM to 0 dB (%.2f)" % meadow.volume_db)
	_assert_true(is_equal_approx(outgoing.volume_db, -38.0), "the outgoing BGM voice parks at the fade floor (%.2f)" % outgoing.volume_db)
	_assert_true(meadow.get_playback_position() > pos_before, "A->B->A keeps the running playback (%.2f -> %.2f)" % [pos_before, meadow.get_playback_position()])

	# 2) Unknown/empty ids must not disturb the running track.
	var id_before := str(am.get("_current_bgm_id"))
	var pos_after := meadow.get_playback_position()
	am.play_bgm("")
	am.play_bgm("no_such_track")
	await create_timer(0.2).timeout
	_assert_true(meadow.playing and meadow.get_playback_position() > pos_after, "unknown/empty bgm ids keep the current track playing")
	_assert_true(str(am.get("_current_bgm_id")) == id_before, "unknown/empty bgm ids leave the current id untouched")

	# 3) Re-applying the scene while an outdoor bed fades out must keep that fade
	#    and its stop callback; rebuilding the -40 dB tween left the water bed
	#    audible in the mine at almost full volume.
	am.set_scene_audio("stream_valley")
	await create_timer(0.9).timeout
	_assert_true(water.playing and absf(water.volume_db + 2.0) < 0.1, "valley water bed sits at -2 dB before entering the mine")
	am.set_scene_audio("mine")
	var fade_tween: Tween = am.get("_water_tween")
	for i in range(40):
		am.set_scene_audio("mine")
		await create_timer(1.0 / 60.0).timeout
	_assert_true(am.get("_water_tween") == fade_tween, "re-applying an already-fading ambient bed keeps its tween")
	await create_timer(0.7).timeout
	_assert_true(not water.playing, "the outdoor water bed stops indoors despite repeated re-applies (vol=%.2f)" % water.volume_db)

	# 4) Off -> on inside the fade restores the bed to its scene target.
	am.set_scene_audio("stream_valley")
	await create_timer(0.9).timeout
	am.set_scene_audio("mine")
	await create_timer(0.2).timeout
	am.set_scene_audio("stream_valley")
	await create_timer(0.9).timeout
	_assert_true(water.playing and absf(water.volume_db + 2.0) < 0.15, "off->on inside a fade restores the water bed to -2 dB (%.2f)" % water.volume_db)

	# 5) Pause: voices and their fades keep running, and an SFX fired during the
	#    pause starts now instead of bursting in on resume.
	var bgm_now: AudioStreamPlayer = bgm_a if bgm_a.playing else bgm_b
	var bgm_pos := bgm_now.get_playback_position()
	for pl in am.get("_sfx_pool"):
		(pl as AudioStreamPlayer).stop()
	paused = true
	am.play_sfx("thunder_rumble")
	var sfx := (am.get("_sfx_pool") as Array)[0] as AudioStreamPlayer
	var sfx_pos := sfx.get_playback_position()
	await create_timer(0.35).timeout
	var sfx_after := sfx.get_playback_position()
	var bgm_after := bgm_now.get_playback_position()
	paused = false
	_assert_true(bgm_after > bgm_pos + 0.2, "BGM keeps playing under pause (%.2f -> %.2f)" % [bgm_pos, bgm_after])
	_assert_true(sfx.playing and sfx_after > sfx_pos + 0.2, "SFX fired during pause starts immediately (%.2f -> %.2f)" % [sfx_pos, sfx_after])

	# 6) Footstep surfaces map to their own sample, and stop_all silences every
	#    voice while the scene audio can still rebuild afterwards.
	var surfaces := {"grass": "sfx_step_grass.wav", "dirt": "sfx_step_dirt.wav", "snow": "sfx_step_snow.wav", "wood_stone": "sfx_step_wood_stone.wav"}
	for surface in surfaces.keys():
		for pl in am.get("_sfx_pool"):
			(pl as AudioStreamPlayer).stop()
		am.play_footstep(str(surface))
		var played := ""
		for pl in am.get("_sfx_pool"):
			if (pl as AudioStreamPlayer).playing:
				played = (pl as AudioStreamPlayer).stream.resource_path.get_file()
				break
		_assert_eq(played, str(surfaces[surface]), "footstep(%s) plays %s" % [surface, surfaces[surface]])
	am.stop_all()
	_assert_true(not bgm_a.playing and not bgm_b.playing and not water.playing, "stop_all silences every audio voice")
	am.set_scene_audio("stream_valley")
	await create_timer(0.9).timeout
	_assert_true(water.playing and absf(water.volume_db + 2.0) < 0.15, "scene audio rebuilds after stop_all (%.2f)" % water.volume_db)

	am.stop_all()
	gs.set_season(prev_season, false)
	gs.set_weather(prev_weather, false)
	paused = was_paused


func _test_mp_day_transition_guards() -> void:
	# Round 79: the server->client day payload must land every authoritative
	# field while leaving locally-owned state alone, a new day must not inherit
	# an open dialogue, a client must never tick the authoritative clock, and a
	# sleep vote cast for the day that just ended must never satisfy the new
	# day's barrier (a one-player server used to skip a whole day the moment the
	# 2 AM settle and a late vote met).
	_reset_ui_state()
	var nm := root.get_node("NetworkManager")
	var old_mode: int = int(nm.get("mode"))
	var old_dir: String = str(nm.get("server_save_dir"))
	var old_guard: int = int(nm.get("_sleep_vote_guard_until_msec"))
	var old_peers: Dictionary = (nm.get("peers_by_id") as Dictionary).duplicate(true)
	var old_zones: Dictionary = (nm.get("peer_zones") as Dictionary).duplicate(true)
	var old_live: Dictionary = (nm.get("peer_live_state") as Dictionary).duplicate(true)
	var old_votes: Dictionary = (nm.get("sleep_ready_peers") as Dictionary).duplicate(true)
	var old_alive: Dictionary = (nm.get("_alive_peers") as Dictionary).duplicate(true)
	var world_before: Dictionary = sm.call("serialize_world_state") as Dictionary
	var keep_coins := int(gs.coins)
	var keep_energy := float(gs.energy)
	var keep_health := float(gs.health)
	var keep_times := int(gs.times_passed_out)
	var keep_total := int(gs.total_shipped_gold)
	var keep_inventory: Dictionary = (gs.inventory as Dictionary).duplicate(true)
	var keep_skills: Dictionary = (gs.skills as Dictionary).duplicate(true)
	var keep_hotbar: Array[String] = (gs.hotbar_ids as Array[String]).duplicate()
	var keep_active: Array[Dictionary] = (gs.active_quests as Array[Dictionary]).duplicate(true)
	var keep_available: Array[Dictionary] = (gs.available_quests as Array[Dictionary]).duplicate(true)
	var keep_ship: Dictionary = (gs.shipping_bin as Dictionary).duplicate(true)
	var keep_report: Dictionary = (gs.last_shipping_report as Dictionary).duplicate(true)
	var scratch := "user://verify_mp_day"
	_ds_wipe(ProjectSettings.globalize_path(scratch))

	# --- Client apply: authoritative fields land, personal fields stay.
	nm.set("mode", 1) # NetworkManager.NetMode.CLIENT
	var day_next := 1 + (int(gs.current_day) % int(gs.DAYS_PER_SEASON))
	var world: Dictionary = sm.call("serialize_world_state") as Dictionary
	world["current_day"] = day_next
	world["clock_minutes"] = int(gs.CLOCK_START_MINUTES)
	world["current_weather"] = "rainy"
	var personal := {
		"coins": 777, "total_shipped_gold": 123, "times_passed_out": 2,
		"shipping_bin": {}, "energy": 200.0, "health": 90.0,
		"npc_gifts_today": {}, "animals_cared_today": {},
		"available_quests": [{"id": "day_probe_q", "type": "harvest", "target": 3, "goal": 3, "progress": 0, "status": "available"}],
	}
	var report := {
		"day": "probe", "items": [{"id": "carrot", "name": "胡萝卜", "count": 2, "price": 8, "total": 16}],
		"total": 16, "count": 2, "slept": true, "pass_out": false, "gold_lost": 0,
	}
	gs.coins = 5
	gs.energy = 3.0
	gs.health = 4.0
	gs.inventory = {"carrot": 9}
	var local_hotbar: Array[String] = ["carrot", "wood", "", ""]
	gs.hotbar_ids = local_hotbar
	gs.skills["farming"] = 42
	var local_active: Array[Dictionary] = [{"id": "local_active", "type": "mine", "target": 2, "progress": 1, "status": "active"}]
	gs.active_quests = local_active
	gs.shipping_bin = {"wood": 3}
	var day_emits: Array = []
	var on_day := func(rep: Dictionary) -> void: day_emits.append(rep)
	gs.day_started.connect(on_day)
	nm.call("rpc_day_started", world, personal, report)
	gs.day_started.disconnect(on_day)
	_assert_eq(int(gs.current_day), day_next, "MP day apply sets the server day")
	_assert_eq(int(gs.clock_minutes), int(gs.CLOCK_START_MINUTES), "MP day apply takes the server clock")
	_assert_true(str(gs.current_weather) == "rainy", "MP day apply takes the server weather")
	_assert_eq(int(gs.coins), 777, "MP day apply takes the server coins")
	_assert_eq(int(gs.total_shipped_gold), 123, "MP day apply takes total_shipped_gold")
	_assert_eq(int(gs.times_passed_out), 2, "MP day apply takes times_passed_out")
	_assert_true(is_equal_approx(float(gs.energy), 200.0) and is_equal_approx(float(gs.health), 90.0),
		"MP day apply takes the server energy and health")
	_assert_true((gs.shipping_bin as Dictionary).is_empty(), "MP day apply clears the settled shipping bin")
	_assert_eq(int((gs.inventory as Dictionary).get("carrot", -1)), 9, "MP day apply leaves the inventory alone")
	_assert_eq(int((gs.skills as Dictionary).get("farming", -1)), 42, "MP day apply leaves the skills alone")
	_assert_eq(str((gs.hotbar_ids as Array)[0]), "carrot", "MP day apply leaves the hotbar alone")
	_assert_eq(str((gs.active_quests as Array)[0].get("id", "")), "local_active", "MP day apply leaves active quests alone")
	_assert_true((gs.available_quests as Array).size() == 1 and str((gs.available_quests as Array)[0].get("id", "")) == "day_probe_q",
		"MP day apply replaces available quests with the server's new-day list")
	_assert_eq(int((gs.last_shipping_report as Dictionary).get("total", -1)), 16,
		"MP day apply stores the server report total")
	_assert_eq(int((gs.last_shipping_report as Dictionary).get("gold_lost", -1)), 0,
		"MP day apply stores the server report gold_lost")
	_assert_eq(day_emits.size(), 1, "MP day apply emits day_started exactly once")
	var emitted := day_emits[0] as Dictionary
	_assert_true(not bool(emitted.get("pass_out", true)) and int(emitted.get("gold_lost", -1)) == 0
		and (emitted.get("items", []) as Array).size() == 1,
		"day_started forwards the server report (items/pass_out/gold_lost)")

	# --- An open dialogue must not survive into the new day.
	dm.call("force_close")
	dm.call("show_monologue", "测试对白")
	_assert_true(bool(dm.get("is_active")), "Dialogue is open before the new day arrives")
	var world2: Dictionary = world.duplicate(true)
	world2["clock_minutes"] = int(gs.CLOCK_START_MINUTES) + 10
	nm.call("rpc_day_started", world2, personal, report)
	_assert_true(not bool(dm.get("is_active")), "MP day apply closes the dialogue left over from the old day")

	# --- A client must never advance the authoritative clock on its own.
	# The yard's own _process is driven once with a delta that crosses a whole
	# clock tick; on a client the authoritative clock must stay put.
	var sc := root.get_node("SceneManager")
	sc.set("is_transitioning", false)
	dm.call("force_close")
	gs.clock_minutes = int(gs.CLOCK_START_MINUTES) + 300
	gs._clock_tick_accum = float(gs.REAL_SECONDS_PER_CLOCK_TICK) - 0.5
	var client_yard := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(client_yard)
	client_yard.call("_process", 1.0)
	_assert_eq(int(gs.clock_minutes), int(gs.CLOCK_START_MINUTES) + 300,
		"A client never advances the server clock on its own")
	root.remove_child(client_yard)
	client_yard.free()
	gs._clock_tick_accum = 0.0

	# --- Sleep votes across the roll: stale days never satisfy the barrier.
	nm.set("mode", 2) # NetworkManager.NetMode.DEDICATED_SERVER
	nm.set("server_save_dir", scratch)
	(nm.get("peers_by_id") as Dictionary).clear()
	(nm.get("peer_zones") as Dictionary).clear()
	(nm.get("peer_live_state") as Dictionary).clear()
	(nm.get("_alive_peers") as Dictionary).clear()
	(nm.get("sleep_ready_peers") as Dictionary).clear()
	var rec: Dictionary = {
		"player_uid": "aaaabbbbccccddddeeeeffff00000790", "auth_token": "0123456789abcdef0123456789abcdef",
		"player_name": "日结探针", "coins": 40, "inventory": {"carrot": 5},
		"energy": 50.0, "health": 20.0, "max_energy": 270.0, "max_health": 100.0,
		"skills": {"farming": 1}, "owned_tools": ["seed"], "hotbar_ids": ["", "", "", ""],
		"active_quests": [], "available_quests": [], "shipping_bin": {}, "active_tool": "seed",
	}
	# Two peers is enough for the barrier; _alive_peers stays empty so the
	# broadcast helpers do not try to send while offline (test log stays clean).
	for pid in [0, 1]:
		(nm.get("peers_by_id") as Dictionary)[pid] = rec.duplicate(true)
	var day_before := int(gs.current_day)
	nm.call("server_trigger_new_day", false)
	var after_roll := int(gs.current_day)
	_assert_eq(after_roll, day_before + 1, "A forced settle advances the day exactly once")
	var stamp := int(gs.current_year) * 10000 + maxi(0, gs.SEASONS.find(gs.current_season)) * 100 + after_roll
	_assert_eq(int(nm.call("_current_day_stamp")), stamp, "The day stamp encodes the new year/season/day")
	# A legacy one-argument vote (old client) delivered right after the settle.
	nm.call("rpc_set_sleep_ready", true)
	_assert_true((nm.get("sleep_ready_peers") as Dictionary).is_empty(),
		"A legacy sleep vote inside the roll window is dropped")
	# A vote stamped for the new day is accepted; the other peer has not voted,
	# so this cannot end the day here.
	nm.call("rpc_set_sleep_ready", true, stamp)
	_assert_eq((nm.get("sleep_ready_peers") as Dictionary).size(), 1,
		"A sleep vote stamped for the current day is accepted")
	nm.call("rpc_set_sleep_ready", false, stamp)
	_assert_true((nm.get("sleep_ready_peers") as Dictionary).is_empty(), "A withdrawal clears the sleep vote")
	# After the window an old-day stamp is still refused.
	nm.set("_sleep_vote_guard_until_msec", 0)
	nm.call("rpc_set_sleep_ready", true, stamp - 1)
	_assert_true((nm.get("sleep_ready_peers") as Dictionary).is_empty(),
		"A sleep vote stamped for the previous day is dropped after the roll window")
	_assert_eq(int(gs.current_day), after_roll, "A stale sleep vote never rolls the day a second time")
	# Disconnect cleanup: a ready peer that drops leaves the barrier.
	nm.call("rpc_set_sleep_ready", true, stamp)
	nm.call("rpc_set_sleep_ready", true, stamp)
	_assert_eq((nm.get("sleep_ready_peers") as Dictionary).size(), 1, "A repeated ready vote counts once")
	nm.call("_on_peer_disconnected", 0)
	_assert_true(not (nm.get("peers_by_id") as Dictionary).has(0)
		and (nm.get("sleep_ready_peers") as Dictionary).is_empty(),
		"A disconnecting ready peer is removed from the sleep barrier")
	_assert_eq(int(gs.current_day), after_roll, "A disconnect never rolls the day for the remaining non-voters")

	# --- Restore everything this test touched.
	nm.set("mode", old_mode)
	nm.set("server_save_dir", old_dir)
	nm.set("_sleep_vote_guard_until_msec", old_guard)
	(nm.get("peers_by_id") as Dictionary).clear()
	for k in old_peers.keys():
		(nm.get("peers_by_id") as Dictionary)[k] = old_peers[k]
	(nm.get("peer_zones") as Dictionary).clear()
	for k in old_zones.keys():
		(nm.get("peer_zones") as Dictionary)[k] = old_zones[k]
	(nm.get("peer_live_state") as Dictionary).clear()
	for k in old_live.keys():
		(nm.get("peer_live_state") as Dictionary)[k] = old_live[k]
	(nm.get("sleep_ready_peers") as Dictionary).clear()
	for k in old_votes.keys():
		(nm.get("sleep_ready_peers") as Dictionary)[k] = old_votes[k]
	(nm.get("_alive_peers") as Dictionary).clear()
	for k in old_alive.keys():
		(nm.get("_alive_peers") as Dictionary)[k] = old_alive[k]
	sm.call("apply_world_state", world_before, false)
	gs.coins = keep_coins
	gs.energy = keep_energy
	gs.health = keep_health
	gs.times_passed_out = keep_times
	gs.total_shipped_gold = keep_total
	gs.inventory = keep_inventory
	gs.skills = keep_skills
	gs.hotbar_ids = keep_hotbar
	gs.active_quests = keep_active
	gs.available_quests = keep_available
	gs.shipping_bin = keep_ship
	gs.last_shipping_report = keep_report
	_ds_wipe(ProjectSettings.globalize_path(scratch))
	_reset_ui_state()


func _test_story_credit_guards() -> void:
	# Two content credits that the runtime walk cannot see because they depend on
	# the interactable/latch order: the anvil must credit the blacksmith (it is
	# its own interactable, so the old affection_delta fell back to the companion),
	# and aborting a scenic bench must not consume its one-shot +1.
	_reset_ui_state()
	gs.reset_new_game("署名守卫", "boy", "spring", "sunny")
	var sd := load("res://scripts/utils/story_data.gd")
	gs.add_item("wood", 2)
	gs.add_item("iron_ore", 2)
	var anvil: Dictionary = sd.get_story("facility_anvil")
	var craft_choice: Dictionary = (anvil.get("choices", []) as Array)[0]
	var comp_before := int(gs.get_npc_friendship("companion"))
	var smith_before := int(gs.get_npc_friendship("blacksmith"))
	var aff_before := int(gs.affection)
	dm.apply_choice_effects(craft_choice)
	_assert_eq(int(gs.get_npc_friendship("blacksmith")) - smith_before, 25,
		"Forging at the anvil credits the blacksmith with 25 friendship")
	_assert_eq(int(gs.get_npc_friendship("companion")), comp_before,
		"Forging at the anvil no longer credits the companion")
	_assert_eq(int(gs.affection), aff_before, "Forging at the anvil does not touch the companion affection counter")
	_assert_eq(gs.get_item_count("artisan_toolset"), 1, "The forge still hands over the badge")

	# A bench vignette is one-shot through its own close node, not a pre-latch.
	gs.reset_new_game("长椅守卫", "boy", "spring", "sunny")
	var bench := (load("res://scenes/entities/bench.tscn") as PackedScene).instantiate()
	bench.set("custom_story_id", "bench_woods_glade")
	root.add_child(bench)
	await process_frame
	var aff_b := int(gs.affection)
	bench.call("interact", null)
	await process_frame
	_assert_true(bool(dm.get("is_active")), "Sitting on the bench starts its vignette")
	_assert_true(not bool(gs.get_flag("seen_bench_woods_glade", false)),
		"The bench does not latch its seen flag before the story finishes")
	dm.force_close()
	await process_frame
	_assert_true(not bool(gs.get_flag("seen_bench_woods_glade", false)),
		"Aborting the bench leaves the vignette replayable")
	_assert_eq(int(gs.affection), aff_b, "Aborting the bench pays no affection")
	bench.call("interact", null)
	await process_frame
	var guard := 0
	while bool(dm.get("is_active")) and guard < 20:
		dm.call("_on_box_advance_requested")
		await process_frame
		guard += 1
	_assert_true(bool(gs.get_flag("seen_bench_woods_glade", false)),
		"Completing the bench sets its one-shot flag")
	_assert_eq(int(gs.affection) - aff_b, 1, "Completing the bench pays its +1 affection")
	bench.call("interact", null)
	await process_frame
	_assert_true(not bool(dm.get("is_active")), "A seen bench only shows the sit toast")
	bench.queue_free()
	await process_frame
	_reset_ui_state()


func _test_character_sprite_guards() -> void:
	var helper_script := load("res://scripts/utils/character_sprite_helper.gd")
	var dirs := ["down", "up", "left", "right"]
	var hairs := ["bowlhair", "shorthair", "mophair", "spikeyhair", "curlyhair", "longhair"]

	# 1. All 2x2x6 looks: right sheet, 4f idle on rows 0-3, 8f walk on rows 4-7,
	#    rects inside the texture and locked to the 48x64 grid (no drifting crop,
	#    so no neighbour frame can bleed in).
	for gender in ["boy", "girl"]:
		for outfit in ["classic", "sunnyside"]:
			for hair in hairs:
				var expect := ""
				if outfit == "sunnyside":
					expect = "res://assets/sprites/characters/sunnyside_%s_full_sheet.png" % hair
				elif hair != "curlyhair":
					expect = "res://assets/sprites/characters/classic_%s_%s_full_sheet.png" % [gender, hair]
				else:
					expect = "res://assets/sprites/characters/%s_full_sheet.png" % gender
				var sf: SpriteFrames = helper_script.load_player_frames(gender, outfit, hair)
				var prefix := expect.trim_suffix("_full_sheet.png")
				var actions := load(prefix + "_actions.png") as Texture2D
				_assert_true(actions != null and actions.get_size() == Vector2(768, 2376),
					prefix + " has nine tools with front, back and mirrorable side frames")
				var actor: SpriteFrames = helper_script.load_actor_frames(gender, outfit, hair)
				for pose in ["sit_", "sleep_", "row_", "ski_"]:
					for direction in dirs:
						var last := actor.get_frame_texture(pose + direction, 7) as AtlasTexture
						_assert_true(last != null and last.atlas.resource_path == prefix + "_poses.png"
							and last.region.size == Vector2(96, 88) and last.region.end.y <= last.atlas.get_height(),
							prefix + " keeps appearance for " + pose + direction)
				var tag := "%s/%s/%s" % [gender, outfit, hair]
				_assert_eq(sf.get_animation_names().size(), 8, tag + " exposes 4 idle + 4 walk animations")
				var idle0 := sf.get_frame_texture("idle_down", 0) as AtlasTexture
				_assert_true(idle0 != null and idle0.atlas != null, tag + " idle_down has an atlas slice")
				_assert_eq(str(idle0.atlas.resource_path), expect, tag + " uses its own sheet")
				var tex_w := int(idle0.atlas.get_width())
				var tex_h := int(idle0.atlas.get_height())
				for d in dirs:
					var row := dirs.find(d)
					_assert_eq(sf.get_frame_count("idle_" + d), 4, "%s idle_%s has 4 breathing frames" % [tag, d])
					_assert_eq(sf.get_frame_count("walk_" + d), 8, "%s walk_%s has 8 stride frames" % [tag, d])
					_assert_true(sf.get_animation_loop("idle_" + d) and sf.get_animation_loop("walk_" + d),
						"%s %s idle+walk loop" % [tag, d])
					_assert_true(sf.get_animation_speed("walk_" + d) > sf.get_animation_speed("idle_" + d),
						"%s %s walk plays faster than idle" % [tag, d])
					for i in sf.get_frame_count("idle_" + d):
						var r := (sf.get_frame_texture("idle_" + d, i) as AtlasTexture).region
						_assert_true(r.position.is_equal_approx(Vector2(i * 48.0, row * 64.0))
							and r.end.x <= tex_w and r.end.y <= tex_h, "%s idle_%s frame %d sits on the grid" % [tag, d, i])
					for i in sf.get_frame_count("walk_" + d):
						var wr := (sf.get_frame_texture("walk_" + d, i) as AtlasTexture).region
						_assert_true(wr.position.is_equal_approx(Vector2(i * 48.0, (row + 4) * 64.0))
							and wr.end.x <= tex_w and wr.end.y <= tex_h, "%s walk_%s frame %d sits on the grid" % [tag, d, i])
			# 2. classic + curlyhair has no classic_*_curlyhair sheet: it must resolve to
			#    the gender default sheet, and the portrait must fall back the same way.
			var curly: SpriteFrames = helper_script.load_player_frames(gender, "classic", "curlyhair")
			var curly_atlas := (curly.get_frame_texture("walk_left", 0) as AtlasTexture).atlas
			_assert_eq(str(curly_atlas.resource_path),
				"res://assets/sprites/characters/%s_full_sheet.png" % gender,
				"classic curlyhair %s uses the gender default sheet" % gender)

	# 3. Sprite family and portrait family must never disagree (two separate
	#    fallback chains: this helper and DialogueManager._resolve_portrait_path).
	var old_gender := str(gs.player_gender)
	var old_style := str(gs.player_outfit_style)
	var old_hair := str(gs.player_hair_style)
	for gender in ["boy", "girl"]:
		for outfit in ["classic", "sunnyside"]:
			for hair in hairs:
				gs.player_gender = gender
				gs.player_outfit_style = outfit
				gs.player_hair_style = hair
				var portrait := str(dm._resolve_portrait_path("player"))
				_assert_true(ResourceLoader.exists(portrait), "portrait exists for %s/%s/%s" % [gender, outfit, hair])
				var sf: SpriteFrames = helper_script.load_player_frames(gender, outfit, hair)
				var sheet := str((sf.get_frame_texture("idle_down", 0) as AtlasTexture).atlas.resource_path)
				var want_portrait := "res://assets/sprites/characters/sunnyside_%s_portrait.png" % hair
				if outfit != "sunnyside":
					want_portrait = "res://assets/sprites/characters/%s_portrait.png" % gender
					if hair != "curlyhair":
						want_portrait = "res://assets/sprites/characters/classic_%s_%s_portrait.png" % [gender, hair]
				_assert_eq(portrait, want_portrait, "portrait matches look %s/%s/%s" % [gender, outfit, hair])
				_assert_true(sheet.get_file().begins_with(portrait.get_file().trim_suffix("_portrait.png")),
					"sheet %s and portrait %s are the same look" % [sheet.get_file(), portrait.get_file()])
	gs.player_gender = old_gender
	gs.player_outfit_style = old_style
	gs.player_hair_style = old_hair

	# 4. NPC ids used by villager_npc.tscn instances, plus the typo fallback.
	for npc_id in ["station_master", "painter", "florist", "grandma"]:
		var nsf: SpriteFrames = helper_script.load_character_frames(npc_id)
		_assert_eq(nsf.get_frame_count("walk_right"), 8, "npc %s walks on an 8-frame stride" % npc_id)
		_assert_eq(nsf.get_frame_count("idle_up"), 4, "npc %s idles on 4 frames" % npc_id)
	var fallback: SpriteFrames = helper_script.load_character_frames("npc_ghost_typo")
	var boy: SpriteFrames = helper_script.load_player_frames("boy", "classic", "curlyhair")
	_assert_eq(str((fallback.get_frame_texture("idle_down", 0) as AtlasTexture).atlas.resource_path),
		str((boy.get_frame_texture("idle_down", 0) as AtlasTexture).atlas.resource_path),
		"unknown villager id falls back to the boy sheet instead of an empty SpriteFrames")

	# 5. Legacy 4x4 sheets: column 0 is the standing pose, so the walk cycle must
	#    start at column 1 - otherwise every loop replays the idle frame (freeze).
	for legacy in ["boy_sheet", "girl_sheet", "sunnyside_bowlhair_sheet", "sunnyside_curlyhair_sheet",
			"florist_sheet", "grandma_sheet", "painter_sheet", "station_master_sheet"]:
		var ltex: Texture2D = load("res://assets/sprites/characters/%s.png" % legacy)
		var lsf: SpriteFrames = helper_script.build_sprite_frames(ltex)
		for d in dirs:
			var row := dirs.find(d)
			var standing := (lsf.get_frame_texture("idle_" + d, 0) as AtlasTexture).region
			_assert_eq(lsf.get_frame_count("walk_" + d), 3, "%s walk_%s uses the 3 stride columns" % [legacy, d])
			for i in lsf.get_frame_count("walk_" + d):
				var lr := (lsf.get_frame_texture("walk_" + d, i) as AtlasTexture).region
				_assert_true(lr != standing, "%s walk_%s frame %d is not the standing pose" % [legacy, d, i])
				_assert_true(lr.position.is_equal_approx(Vector2((i + 1) * 48.0, row * 64.0))
					and lr.end.x <= ltex.get_width() and lr.end.y <= ltex.get_height(),
					"%s walk_%s frame %d sits on the grid" % [legacy, d, i])

	# 6. Remote players share one cached SpriteFrames per look: two nodes must be
	#    able to play different animations, and a look swap must not disturb them.
	var shared: SpriteFrames = helper_script.load_player_frames("girl", "sunnyside", "longhair")
	var node_a := AnimatedSprite2D.new()
	var node_b := AnimatedSprite2D.new()
	root.add_child(node_a)
	root.add_child(node_b)
	node_a.sprite_frames = shared
	node_b.sprite_frames = shared
	node_a.play("walk_left")
	node_b.play("idle_up")
	await process_frame
	await process_frame
	await process_frame
	_assert_eq(node_a.animation, "walk_left", "shared frames: first peer keeps its animation")
	_assert_eq(node_b.animation, "idle_up", "shared frames: second peer keeps its own animation")
	node_a.sprite_frames = helper_script.load_player_frames("boy", "classic", "spikeyhair")
	_assert_true(node_b.sprite_frames == shared and node_b.animation == "idle_up",
		"swapping one peer's look leaves the other peer untouched")
	_assert_eq(shared.get_frame_count("walk_left"), 8, "shared SpriteFrames is never mutated in place")
	node_a.free()
	node_b.free()

	# 7. Frame bleeding needs linear filtering; the project renders pixel art with
	#    nearest, so AtlasTexture slices cannot sample their neighbours.
	_assert_eq(int(ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter", -1)), 0,
		"2D canvas default filter is nearest (no atlas edge bleeding)")


func _test_quest_journal_guards() -> void:
	# Round 80: the journal (J / the HUD 任务 button) is a log, not a second
	# market counter. It used to build the same 接受 buttons as the physical
	# board, so a commission could be taken from anywhere; keyboard/gamepad
	# could not scroll a long journal and gamepad B could not close it.
	_reset_ui_state()
	var saved_coins: int = int(gs.coins)
	var base_conns: int = gs.state_changed.get_connections().size()
	gs.available_quests.clear()
	gs.active_quests.clear()
	gs.coins = 50
	for i in range(3):
		gs.available_quests.append({
			"id": "verify_avail_%d" % i, "type": "harvest", "title": "验证委托 %d" % i,
			"desc": "交付 2 份作物", "target": 2, "goal": 2, "progress": 0,
			"status": "available", "reward_coins": 40, "reward": 40,
		})
	for i in range(25):
		gs.active_quests.append({
			"id": "verify_run_%d" % i, "type": "ship", "title": "验证进度 %d" % i,
			"desc": "交付 5 件物产", "target": 5, "goal": 5, "progress": 1,
			"status": "active", "reward_coins": 40, "reward": 40,
		})

	var journal := (load("res://scenes/ui/quest_board.tscn") as PackedScene).instantiate()
	root.add_child(journal)
	await process_frame
	journal.call("open_board", "journal")
	await process_frame
	await process_frame
	var avail_rows: Node = journal.get_node("Root/Panel/Margin/VBox/AvailableTitle/AvailableRows")
	var journal_buttons := 0
	for card in avail_rows.get_children():
		for inner in card.get_children():
			if inner is HBoxContainer:
				for leaf in inner.get_children():
					if leaf is Button:
						journal_buttons += 1
	_assert_eq(journal_buttons, 0, "Journal mode builds no accept buttons")
	_assert_eq(avail_rows.get_child_count(), 3, "Journal mode still lists today's commissions")
	_assert_true((journal.get_node("Root/Panel/Margin/VBox/HintLabel") as Label).text.contains("委托板"),
		"Journal hint sends the player to the market board")
	_assert_true((journal.get_node("Root/Panel/Margin/VBox/ActiveHeader") as Label).text.contains("历史"),
		"Journal header covers completed history")
	var scroll: ScrollContainer = journal.get_node("Root/Panel/Margin/VBox/ActiveScroll")
	_assert_true(scroll.get_v_scroll_bar().max_value > scroll.size.y, "25 journal rows overflow the scroll")
	var scroll_before := int(scroll.scroll_vertical)
	var down := InputEventKey.new()
	down.keycode = KEY_DOWN
	down.physical_keycode = KEY_DOWN
	down.pressed = true
	root.push_input(down)
	await process_frame
	_assert_true(scroll.scroll_vertical > scroll_before, "Down arrow scrolls the journal")
	var cancel := InputEventAction.new()
	cancel.action = "ui_cancel"
	cancel.pressed = true
	root.push_input(cancel)
	await process_frame
	_assert_true(not is_instance_valid(journal) or not bool(journal.visible), "Gamepad B closes the journal")
	_reset_ui_state()

	# Only the physical board hands out a commission.
	gs.active_quests.clear()
	var board := (load("res://scenes/ui/quest_board.tscn") as PackedScene).instantiate()
	root.add_child(board)
	await process_frame
	board.call("open_board", "board")
	await process_frame
	await process_frame
	var board_rows: Node = board.get_node("Root/Panel/Margin/VBox/AvailableTitle/AvailableRows")
	var board_buttons := 0
	var first_btn: Button = null
	for card in board_rows.get_children():
		for inner in card.get_children():
			if inner is HBoxContainer:
				for leaf in inner.get_children():
					if leaf is Button:
						board_buttons += 1
						if first_btn == null:
							first_btn = leaf
	_assert_eq(board_buttons, 3, "The physical board builds one accept button per commission")
	# A gather tick lands inside the accept button's own pressed emission: the
	# rebuild must not duplicate rows or accept two commissions.
	var reentered := [false]
	var nested := func() -> void:
		if reentered[0]:
			return
		reentered[0] = true
		gs.state_changed.emit()
	if first_btn != null:
		gs.state_changed.connect(nested)
		first_btn.emit_signal("pressed")
		if gs.state_changed.is_connected(nested):
			gs.state_changed.disconnect(nested)
	await process_frame
	await process_frame
	_assert_eq(gs.active_quests.size(), 1, "A press with a re-entrant rebuild accepts one commission")
	_assert_eq(gs.available_quests.size(), 2, "The accepted commission leaves the board")
	_assert_eq(board_rows.get_child_count(), 2, "A re-entrant rebuild leaves two commission rows")

	# Completing work while the panel is open pays once and flips the row.
	var active_rows_node: Node = board.get_node("Root/Panel/Margin/VBox/ActiveScroll/ActiveRows")
	gs.active_quests.clear()
	gs.coins = 0
	gs.active_quests.append({
		"id": "verify_near", "type": "harvest", "title": "验证收成", "desc": "",
		"target": 2, "goal": 2, "progress": 1, "status": "active",
		"reward_coins": 40, "reward": 40,
	})
	gs.state_changed.emit()
	await process_frame
	gs.advance_quests("harvest", 1)
	await process_frame
	await process_frame
	_assert_eq(int(gs.coins), 40, "Completing a commission with the board open pays once")
	gs.advance_quests("harvest", 1)
	_assert_eq(int(gs.coins), 40, "A second tick on a completed commission pays nothing")
	var done_text := ""
	for card in active_rows_node.get_children():
		for inner in card.get_children():
			if inner is Label:
				done_text = (inner as Label).text
	_assert_true(done_text.contains("已完成") and done_text.contains("2/2"),
		"The finished row flips to 已完成 2/2 while open")

	# A goal-only server record renders its goal and coin reward.
	gs.active_quests.clear()
	gs.active_quests.append({
		"id": "verify_goal_only", "type": "ship", "title": "小镇委托", "desc": "",
		"goal": 4, "progress": 2, "status": "active", "reward": 60,
	})
	gs.state_changed.emit()
	await process_frame
	await process_frame
	var goal_text := ""
	for card in active_rows_node.get_children():
		for inner in card.get_children():
			if inner is Label:
				goal_text = (inner as Label).text
	_assert_true(goal_text.contains("2/4") and goal_text.contains("60金币"),
		"A goal-only server quest prints 2/4 and its 60金币 reward")

	# Empty states.
	gs.active_quests.clear()
	gs.available_quests.clear()
	board.call("_refresh")
	await process_frame
	await process_frame
	var empty_texts: Array[String] = []
	for holder in [active_rows_node, board_rows]:
		for card in holder.get_children():
			if card is Label:
				empty_texts.append((card as Label).text)
			for inner in card.get_children():
				if inner is Label:
					empty_texts.append((inner as Label).text)
	_assert_eq(empty_texts.size(), 2, "Both empty states render")
	if empty_texts.size() == 2:
		_assert_true(empty_texts[0].contains("还没有接受任何委托"), "Empty journal explains there is no work")
		_assert_true(empty_texts[1].contains("全部接下或完成"), "Empty board explains the day is done")

	board.call("_close")
	await process_frame
	await process_frame
	_assert_eq(gs.state_changed.get_connections().size(), base_conns,
		"Closing the board drops its state_changed connection")

	# A board refused by another overlay frees itself and leaves that owner's key.
	_reset_ui_state()
	gs.set_modal_open("verify_owner", true)
	var refused := (load("res://scenes/ui/quest_board.tscn") as PackedScene).instantiate()
	root.add_child(refused)
	refused.call("open_board", "board")
	await process_frame
	_assert_true(not is_instance_valid(refused), "A board refused by another modal frees itself")
	_assert_true(gs.has_open_modal() and gs._open_modals.has("verify_owner"),
		"A refused board leaves the owning modal key intact")
	gs.set_modal_open("verify_owner", false)
	gs.coins = saved_coins
	gs.available_quests.clear()
	gs.active_quests.clear()
	_reset_ui_state()
	await process_frame


func _test_flower_request_retry() -> void:
	# A refused/never-answered client pick must not leave the flower standing but
	# permanently unpickable (a rate-limit refusal sends no sync, only a toast).
	_reset_ui_state()
	gs.reset_new_game("采花重试", "boy", "spring")
	var nm := root.get_node("NetworkManager")
	nm.set("mode", 0)
	var flower := (load("res://scenes/entities/flower_pickup.tscn") as PackedScene).instantiate()
	flower.set("flower_id", "verify_flower_retry")
	root.add_child(flower)
	await process_frame
	flower.set("_requested", true)
	flower.set("_request_left", 3.0)
	flower.call("_process", 2.9)
	_assert_true(bool(flower.get("_requested")), "A pick request stays locked while the server may still answer")
	flower.call("_process", 0.2)
	_assert_true(not bool(flower.get("_requested")), "An unanswered pick request expires so the flower stays pickable")
	var before: int = gs.get_item_count("wildflower")
	flower.call("interact", null)
	_assert_eq(gs.get_item_count("wildflower"), before + 1, "The flower can be picked again after the request expires")
	await process_frame
	_assert_true(not is_instance_valid(flower), "A successful pick still frees the flower")
	gs.picked_flower_ids.erase("verify_flower_retry")
	_reset_ui_state()


func _test_player_interaction_camera_guards() -> void:
	_reset_ui_state()
	if bool(dm.get("is_active")):
		dm.call("_close_dialogue")
	gs.reset_new_game("互动镜头守卫", "boy", "spring", "sunny")

	# --- E target priority: a resting resource must not outrank a usable prop. ---
	var iworld := Node2D.new()
	root.add_child(iworld)
	var p := (load("res://scenes/entities/player.tscn") as PackedScene).instantiate() as CharacterBody2D
	iworld.add_child(p)
	await process_frame
	p.global_position = Vector2.ZERO
	p.set("facing", Vector2.DOWN)
	p.set("facing_dir_name", "down")
	p.call("_update_finder_position")
	var tree := (load("res://scenes/entities/gatherable_node.tscn") as PackedScene).instantiate()
	tree.set("kind", "tree")
	tree.set("node_id", "r80_priority_tree")
	iworld.add_child(tree)
	tree.global_position = Vector2(0, 18)
	var sign_node := (load("res://scenes/entities/signpost.tscn") as PackedScene).instantiate()
	iworld.add_child(sign_node)
	sign_node.global_position = Vector2(0, 24)
	for _i in range(3):
		await physics_frame
	_assert_true(p.get_node("InteractionFinder").get_overlapping_areas().size() >= 2, "Probe layout: tree and sign both overlap the finder")
	gs.set_gather_cooldown("r80_priority_tree", 30.0)
	await physics_frame
	p.call("_refresh_interactable")
	_assert_true(p.get("_active_target") == sign_node, "A cooling tree does not steal E from a usable sign")
	_assert_true((p.get_node("PromptLabel") as Label).text.contains("告示牌"), "Prompt names the sign E will use")

	tree.global_position = Vector2(0, -4)
	sign_node.global_position = Vector2(0, 30)
	for _i in range(2):
		await physics_frame
	p.call("_refresh_interactable")
	_assert_true(p.get("_active_target") == sign_node, "A cooling tree behind the player is not targeted")

	tree.global_position = Vector2(0, 18)
	sign_node.queue_free()
	for _i in range(2):
		await physics_frame
	p.call("_refresh_interactable")
	_assert_true(p.get("_active_target") == tree, "A lone cooling tree is still the target")
	_assert_true((p.get_node("PromptLabel") as Label).text.contains("恢复中"), "A lone cooling tree keeps its recovery prompt")

	gs.set_gather_cooldown("r80_priority_tree", 0.0)
	await physics_frame
	p.call("_refresh_interactable")
	_assert_true(p.get("_active_target") == tree, "A ready tree wins again once the cooldown ends")
	_assert_true((p.get_node("PromptLabel") as Label).text.contains("智能处理"), "A ready tree with a mismatched tool advertises smart use")

	tree.set("kind", "forage")
	tree.set("node_id", "r80_priority_bush")
	tree.set("prompt_title", "摘取苹果")
	gs.set_gather_cooldown("r80_priority_bush", 30.0)
	for _i in range(2):
		await physics_frame
	p.call("_refresh_interactable")
	var fprompt := (p.get_node("PromptLabel") as Label).text
	_assert_true(not fprompt.begins_with("[E"), "A cooling forage bush does not advertise E")
	gs.set_gather_cooldown("r80_priority_bush", 0.0)
	gs.set_active_tool("harvest")
	await physics_frame
	p.call("_refresh_interactable")
	fprompt = (p.get_node("PromptLabel") as Label).text
	_assert_true(fprompt.contains("左键") and fprompt.contains("摘取苹果"), "A ready bush with the basket advertises the direct tool action")
	gs.set_active_tool("seed")
	gs.set_gather_cooldown("r80_priority_bush", 0.0)

	# --- Camera: an in-scene teleport snaps instead of dragging the view. ---
	var cam := p.get_node("Camera2D") as Camera2D
	await physics_frame
	await physics_frame
	p.global_position = Vector2(320, 240)
	await physics_frame
	await physics_frame
	_assert_true(cam.get_screen_center_position().distance_to(p.global_position) < 2.0, "Camera snaps to a teleported player")
	_assert_true(p.call("_resolve_interactable", null) == null, "Interact resolver ignores a null area")
	iworld.queue_free()
	await process_frame

	# --- Camera: per-map zoom, limits and prompt counter-scale. ---
	var map := (load("res://scenes/world/whispering_woods.tscn") as PackedScene).instantiate()
	root.add_child(map)
	await process_frame
	await physics_frame
	var mp := map.get_node("YSortRoot/Player") as CharacterBody2D
	var mcam := mp.get_node("Camera2D") as Camera2D
	var mzoom := float(map.get("camera_zoom"))
	_assert_true(absf(mcam.zoom.x - mzoom) < 0.01, "Camera zoom follows the map export")
	_assert_eq(mcam.limit_right, int(map.get("map_width_tiles")) * 16, "Camera limit_right covers the map width")
	_assert_eq(mcam.limit_bottom, int(map.get("map_height_tiles")) * 16, "Camera limit_bottom covers the map height")
	_assert_true(absf((mp.get_node("PromptLabel") as Label).scale.x - 1.0 / mzoom) < 0.001, "Prompt label is counter-scaled to camera zoom")
	map.queue_free()
	await process_frame
	_reset_ui_state()


func _test_scene_soak_guards() -> void:
	# One lap over every map: each visit must settle with input restored and no
	# pause/modal left behind, and a map rebuilt after ten other maps must have
	# exactly the same node/signal/CanvasLayer footprint as its first build. The
	# lap ends by asking for the title while the last fade still runs: that
	# request used to be dropped, leaving the caller in a map it had asked to leave.
	_reset_ui_state()
	dm.force_close()
	gs.reset_new_game("遍历测试", "boy")
	gs.set_flag("intro_seen", true)
	var auto_day := bool(gs.auto_day_cycle)
	var auto_weather := bool(gs.auto_weather_cycle)
	gs.auto_day_cycle = false
	gs.auto_weather_cycle = false
	var scene_mgr := root.get_node("SceneManager")
	var fade := scene_mgr.get("_fade_rect") as ColorRect
	if current_scene != null:
		unload_current_scene()
	await process_frame

	var scene_ids: Array[String] = []
	for key in scene_mgr.SCENES.keys():
		scene_ids.append(str(key))
	scene_ids.sort()
	var coins_before := int(gs.coins)
	var inventory_before := str(gs.inventory)
	var day_before := int(gs.current_day)
	var year_before := int(gs.current_year)
	var quests_before := str(gs.active_quests)

	await _soak_visit_scene(scene_mgr, "station_path")
	_soak_assert_clean_visit(scene_mgr, fade, "station_path")
	var first_root := current_scene
	var base_nodes := _soak_count_nodes(root)
	var base_scene_nodes := _soak_count_nodes(current_scene)
	var base_canvases := _soak_count_scene_canvases(current_scene)
	var base_root_children := root.get_child_count()
	var base_conn_gs := _soak_count_connections(gs)
	var base_conn_dm := _soak_count_connections(dm)

	for scene_id in scene_ids:
		if scene_id == "station_path":
			continue
		await _soak_visit_scene(scene_mgr, scene_id)
		_soak_assert_clean_visit(scene_mgr, fade, scene_id)

	# 12th transition_to of the lap: rebuild the first map and sample it while the
	# fade-in still owns the manager, then request the title in that window.
	scene_mgr.call("transition_to", "station_path", "DefaultSpawn", false)
	var guard := 0
	while (current_scene == null or current_scene.scene_file_path != "res://scenes/world/station_path.tscn") and guard < 1200:
		await process_frame
		guard += 1
	_assert_true(bool(scene_mgr.get("is_transitioning")), "The rebuilt map is sampled while the fade still runs")
	_assert_true(not is_instance_valid(first_root), "The first map's root is freed by the lap")
	_assert_eq(_soak_count_nodes(root), base_nodes, "A map rebuilt after a full lap keeps its node count")
	_assert_eq(_soak_count_nodes(current_scene), base_scene_nodes, "A rebuilt map keeps its scene subtree size")
	_assert_eq(_soak_count_scene_canvases(current_scene), base_canvases, "A rebuilt map keeps its CanvasLayer count")
	_assert_eq(root.get_child_count(), base_root_children, "No extra scene root is stacked in the tree")
	_assert_eq(_soak_count_connections(gs), base_conn_gs, "GameState connections do not grow across a lap of maps")
	_assert_eq(_soak_count_connections(dm), base_conn_dm, "DialogueManager connections do not grow across a lap of maps")
	scene_mgr.call("return_to_title")
	guard = 0
	while bool(scene_mgr.get("is_transitioning")) and guard < 2400:
		await process_frame
		guard += 1
	guard = 0
	while (current_scene == null or current_scene.scene_file_path != "res://scenes/ui/title_screen.tscn") and guard < 600:
		await process_frame
		guard += 1
	for _i in range(4):
		await process_frame
	_assert_true(current_scene != null and current_scene.scene_file_path == "res://scenes/ui/title_screen.tscn", "A title return requested mid-fade is honoured instead of dropped")
	_assert_true(not bool(scene_mgr.get("is_transitioning")), "The mid-fade title return settles the manager")
	_assert_true(fade.color.a == 0.0, "The fade is exactly transparent after the last scene change")
	_assert_eq(fade.mouse_filter, Control.MOUSE_FILTER_IGNORE, "The fade rect does not keep eating clicks")
	_assert_true(not paused, "No pause survives the lap")
	_assert_true(not gs.has_open_modal(), "No modal key survives the lap")
	_assert_eq(int(gs.coins), coins_before, "A lap of maps does not change coins")
	_assert_eq(str(gs.inventory), inventory_before, "A lap of maps does not change the inventory")
	_assert_eq(int(gs.current_day), day_before, "A lap of maps does not advance the day")
	_assert_eq(int(gs.current_year), year_before, "A lap of maps does not advance the year")
	_assert_eq(str(gs.active_quests), quests_before, "A lap of maps does not change the quest log")
	unload_current_scene()
	await process_frame
	gs.auto_day_cycle = auto_day
	gs.auto_weather_cycle = auto_weather
	_reset_ui_state()


func _soak_visit_scene(scene_mgr: Node, scene_id: String) -> void:
	scene_mgr.call("transition_to", scene_id, "DefaultSpawn", false)
	var guard := 0
	while not bool(scene_mgr.get("is_transitioning")) and guard < 60:
		await process_frame
		guard += 1
	guard = 0
	while bool(scene_mgr.get("is_transitioning")) and guard < 1200:
		await process_frame
		guard += 1


func _soak_assert_clean_visit(scene_mgr: Node, fade: ColorRect, scene_id: String) -> void:
	_assert_true(not bool(scene_mgr.get("is_transitioning")), "%s: the visit settles" % scene_id)
	_assert_true(not paused, "%s: the visit does not leave the tree paused" % scene_id)
	_assert_true(not gs.has_open_modal(), "%s: the visit does not leave a modal key" % scene_id)
	_assert_true(fade.color.a == 0.0, "%s: the fade ends exactly transparent" % scene_id)
	_assert_eq(fade.mouse_filter, Control.MOUSE_FILTER_IGNORE, "%s: the fade rect stops eating clicks" % scene_id)
	_assert_true(current_scene != null and current_scene.scene_file_path == str(scene_mgr.SCENES[scene_id]["path"]), "%s: the requested map is the live scene" % scene_id)
	_assert_eq(str(gs.current_scene_id), scene_id, "%s: GameState tracks the loaded map" % scene_id)
	_assert_eq(int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), 0, "%s: no orphan node survives the visit" % scene_id)


func _soak_count_nodes(node: Node) -> int:
	var total := 1
	for child in node.get_children():
		total += _soak_count_nodes(child)
	return total


func _soak_count_scene_canvases(node: Node) -> int:
	var total := 0
	for child in node.get_children():
		if child is CanvasLayer:
			total += 1
	return total


func _soak_count_connections(obj: Object) -> int:
	var total := 0
	for sig in obj.get_signal_list():
		total += obj.get_signal_connection_list(str(sig["name"])).size()
	return total


func _test_title_frontend_guards() -> void:
	# Round 80 title front end: gamepad focus layer, Esc past focused LineEdits,
	# sunnyside preview ground line, backdrop wrapping/chimney anchor, and the
	# vanished-save message.
	_reset_ui_state()
	root.size = Vector2i(1280, 720)
	await process_frame
	gs.reset_new_game("标题探针", "boy", "spring", "sunny", true)
	var ts := (load("res://scenes/ui/title_screen.tscn") as PackedScene).instantiate()
	root.add_child(ts)
	await process_frame
	await process_frame
	var new_story := ts.get_node("MainMenuLayer/MenuSignRow/NewStorySignButton") as Button
	var cont := ts.get_node("MainMenuLayer/MenuSignRow/ContinueSignButton") as Button
	_assert_eq(new_story.focus_mode, Control.FOCUS_ALL, "Title signs accept keyboard/joypad focus")
	var boot_focus := ts.get_viewport().gui_get_focus_owner()
	_assert_true(boot_focus == new_story or boot_focus == cont,
		"Title boots with a main-menu sign focused (got: %s)" % str(boot_focus))
	if cont.disabled:
		_assert_eq(cont.focus_mode, Control.FOCUS_NONE, "暂无存档 is not a D-pad stop")

	# A gamepad A press on the focused sign must reach the handler.
	new_story.grab_focus()
	var creation := ts.get_node("CreationModal") as Control
	var pad_down := InputEventJoypadButton.new()
	pad_down.device = 0
	pad_down.button_index = 0
	pad_down.pressed = true
	Input.parse_input_event(pad_down)
	var pad_up := InputEventJoypadButton.new()
	pad_up.device = 0
	pad_up.button_index = 0
	pad_up.pressed = false
	Input.parse_input_event(pad_up)
	await process_frame
	_assert_true(creation.visible, "Joypad A on the focused 新的故事 opens the creator")

	# A focused name box swallows Esc in gui_input; the title must listen earlier.
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.physical_keycode = KEY_ESCAPE
	esc.pressed = true
	Input.parse_input_event(esc)
	var esc_up := InputEventKey.new()
	esc_up.keycode = KEY_ESCAPE
	esc_up.physical_keycode = KEY_ESCAPE
	esc_up.pressed = false
	Input.parse_input_event(esc_up)
	await process_frame
	_assert_true(not creation.visible, "Esc backs out of the creator with the name box focused")
	_assert_true(ts.get_viewport().gui_get_focus_owner() == new_story,
		"Closing the creator returns focus to its opener")

	# Both outfit previews must stand on the stage ground line / shadow.
	ts.call("open_creation_modal")
	await process_frame
	var cp := ts.get_node("CreationModal/Panel/Margin/MainVBox/ContentRow/StageCard/StageCanvas/CharPreview") as AnimatedSprite2D
	for style in ["classic", "sunnyside"]:
		ts.call("_select_outfit_style", style, false)
		await process_frame
		var tex := cp.sprite_frames.get_frame_texture("walk_down", 0) as AtlasTexture
		_assert_true(tex != null, "%s preview has a walk_down frame" % style)
		if tex != null:
			var region := Rect2i(tex.region)
			var sub := tex.atlas.get_image().get_region(region)
			var feet := cp.position.y + (float(sub.get_used_rect().end.y) - tex.get_size().y * 0.5) * cp.scale.y
			_assert_true(absf(feet - 198.0) <= 5.0,
				"%s preview feet sit on the stage path (feet=%.1f)" % [style, feet])
	ts.call("close_creation_modal")

	# Backdrop must wrap/anchor against the viewport, not its oversized Control rect.
	var dyn := ts.get_node("DynamicScenery") as Control
	var viewport := root.get_visible_rect().size
	_assert_true((dyn.call("_canvas_size") as Vector2).is_equal_approx(viewport),
		"Backdrop scenery bounds follow the viewport (got: %s)" % str(dyn.call("_canvas_size")))
	var chimney: Vector2 = dyn.call("_world_uv_to_screen", Vector2(0.775, 0.174), dyn.call("_canvas_size"))
	_assert_true(chimney.x > 0.0 and chimney.x < viewport.x and chimney.y > 0.0 and chimney.y < viewport.y,
		"Chimney smoke anchors inside the screen (got: %s)" % str(chimney))
	var motes: Array = dyn.get("_motes")
	motes[0]["x"] = viewport.x + 500.0
	motes[0]["vx"] = 10.0
	dyn.call("_process", 0.016)
	_assert_true(float(motes[0]["x"]) < 0.0, "A mote past the right edge wraps back on screen")

	# Single-player season pick: shader crossfade + spring petal gate.
	ts.call("_open_settings_modal")
	ts.call("_on_pick_season", "winter")
	for _i in range(4):
		dyn.call("_process", 0.5)
	_assert_true(not (ts.get_node("PetalParticles") as GPUParticles2D).visible, "Winter hides spring petals")
	ts.call("_on_pick_season", "spring")
	for _i in range(4):
		dyn.call("_process", 0.5)
	_assert_true((ts.get_node("PetalParticles") as GPUParticles2D).visible, "Spring shows petals again")
	ts.call("_close_settings_modal")

	# A repeated welcome must not run a second transition.
	ts.set("_mp_welcome_handled", true)
	ts.call("_on_mp_connected", {"name_collided": true})
	await process_frame
	var scene_mgr := root.get_node("SceneManager")
	_assert_true(not bool(scene_mgr.get("is_transitioning")), "A repeated welcome does not start a transition")
	ts.set("_mp_welcome_handled", false)

	# 踏上旅途 during an in-flight transition must not reset the new game again.
	var name_before := str(gs.player_name)
	scene_mgr.set("is_transitioning", true)
	ts.call("_on_start_pressed")
	_assert_eq(str(gs.player_name), name_before, "A second 踏上旅途 press during a transition is a no-op")
	scene_mgr.set("is_transitioning", false)

	# A save deleted between the title refresh and the click reports in Chinese
	# and hands focus to 新的故事. Only exercised when no real save is present.
	if not FileAccess.file_exists("user://cozy_zone_save.json"):
		ts.call("_on_continue_pressed")
		await process_frame
		var badge := (ts.get_node("MainMenuLayer/SaveBadge/SaveBadgeLabel") as Label).text
		_assert_true("存档已不存在" in badge and not "Save file" in badge,
			"Continue with a vanished save explains itself in Chinese (got: %s)" % badge)
		_assert_true(ts.get_viewport().gui_get_focus_owner() == new_story,
			"Focus moves off the disabled Continue after a load failure")
	ts.queue_free()
	await process_frame
	_reset_ui_state()


func _test_mp_new_day_ladder_guards() -> void:
	# A co-op new day cleared gather cooldowns and mine floors but not the revealed
	# ladders, so the server's world sync kept broadcasting yesterday's ladder
	# spots and the mine could be descended all day without breaking a rock.
	# Single-player _begin_new_day() has always cleared them.
	_reset_ui_state()
	var nm_day := root.get_node("NetworkManager")
	var saved_dir := str(nm_day.get("server_save_dir"))
	var saved_mode := int(nm_day.get("mode"))
	nm_day.set("server_save_dir", "user://verify_mp_day_ladders")
	gs.reset_new_game("联机日切", "boy", "spring", "sunny")
	gs.mine_floor = 4
	gs.record_mine_ladder(4, Vector2(321.0, 96.0))
	_assert_eq(gs.mine_ladders.size(), 1, "MP day test seeds one revealed ladder")
	nm_day.set("mode", 2) # NetworkManager.NetMode.DEDICATED_SERVER
	nm_day.call("server_trigger_new_day", false)
	_assert_true(gs.mine_ladders.is_empty(), "An MP new day clears the revealed ladders like single player")
	_assert_eq(gs.current_day, 2, "The MP new day still advances the calendar")
	nm_day.set("mode", saved_mode)
	nm_day.set("server_save_dir", saved_dir)
	for path in ["user://verify_mp_day_ladders/world.json", "user://verify_mp_day_ladders/players", "user://verify_mp_day_ladders"]:
		if FileAccess.file_exists(path) or DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(path)):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	gs.reset_new_game("联机日切后", "boy", "spring", "sunny")
	_reset_ui_state()
	await process_frame


func _test_cooking_guards() -> void:
	# Online the dedicated server answers a cook with an inventory delta only;
	# the client applier (NetworkManager.rpc_sync_player_delta) raises
	# inventory_changed and never state_changed, so a pot wired to state_changed
	# alone kept the pre-cook 持有 count and left 烹饪 clickable with an empty
	# bag -- every extra click bounced off the server with 食材不足.
	_reset_ui_state()
	gs.reset_new_game("灶台守卫", "boy", "spring", "sunny")
	gs.inventory.clear()
	gs.inventory_order.clear()
	gs.add_item("egg", 1)
	gs.add_item("milk", 1)
	var pot := (load("res://scenes/ui/cooking_pot.tscn") as PackedScene).instantiate()
	root.add_child(pot)
	await process_frame
	pot.call("open_shop")
	await process_frame
	var rows: Node = pot.get_node("Root/Panel/Margin/VBox/Scroll/Rows")
	var idx := -1
	for i in range(gs.COOK_RECIPES.size()):
		if str((gs.COOK_RECIPES[i] as Dictionary).get("id", "")) == "fried_egg":
			idx = i
	_assert_true(idx >= 0, "COOK_RECIPES still offers fried_egg")
	var hbox: Node = rows.get_child(idx).get_child(0)
	var lbl := hbox.get_child(1) as RichTextLabel
	var btn := hbox.get_child(hbox.get_child_count() - 1) as Button
	_assert_true(lbl != null and btn != null, "The cooking row keeps its label and 烹饪 button")
	_assert_true(not btn.disabled, "The pot offers 烹饪 while the bag holds egg + milk")
	# Exactly the payload NetworkManager.rpc_sync_player_delta() applies for a
	# cook: the cost leaves the bag, one dish arrives, no state_changed is sent.
	gs.inventory["egg"] = 0
	gs.inventory["milk"] = 0
	gs.inventory["fried_egg"] = 1
	gs.inventory_changed.emit("egg", 0)
	gs.inventory_changed.emit("milk", 0)
	gs.inventory_changed.emit("fried_egg", 1)
	await process_frame
	hbox = rows.get_child(idx).get_child(0)
	lbl = hbox.get_child(1) as RichTextLabel
	btn = hbox.get_child(hbox.get_child_count() - 1) as Button
	_assert_true("持有 x1" in lbl.text, "An online inventory delta refreshes the cooked-dish count")
	_assert_true(btn.disabled, "An online inventory delta disables 烹饪 once the ingredients are gone")
	pot.call("_close")
	await process_frame
	_assert_true(not paused, "Closing the pot restores the clock")
	_reset_ui_state()


func _test_community_center_guards() -> void:
	# The center's rows are pure action buttons and all of them were authored
	# FOCUS_NONE with nothing grabbing focus when the panel opened: a keyboard
	# or gamepad player opened the center and could not submit a bundle at all,
	# and the rebuild every submit triggers freed the button under the cursor.
	# Focus must land inside the panel, survive the rebuild, move with the
	# D-pad, and fall back to the close button when nothing is ready.
	var nm_cc := root.get_node("NetworkManager")
	nm_cc.call("disconnect_from_server")
	nm_cc.set("mode", 0)
	_reset_ui_state()
	await process_frame

	var joy := func(button_index: int) -> void:
		var down := InputEventJoypadButton.new()
		down.button_index = button_index
		down.pressed = true
		down.device = 0
		Input.parse_input_event(down)
		var up := InputEventJoypadButton.new()
		up.button_index = button_index
		up.pressed = false
		up.device = 0
		Input.parse_input_event(up)

	gs.reset_new_game("社区中心焦点", "boy", "spring", "sunny")
	gs.inventory.clear()
	gs.inventory_order.clear()
	gs.bundles_completed.clear()
	var mining_def: Dictionary = gs.get_bundle_def("mining")
	var mining_req: Dictionary = mining_def.get("requires", {})
	for raw_id in mining_req.keys():
		gs.add_item(str(raw_id), int(mining_req[raw_id]))
	var center := (load("res://scenes/ui/community_center.tscn") as PackedScene).instantiate()
	root.add_child(center)
	await process_frame
	center.call("open_shop")
	await process_frame

	var open_focus := root.gui_get_focus_owner()
	_assert_true(open_focus != null and center.is_ancestor_of(open_focus),
		"Opening the community center focuses a control a gamepad can operate")
	var coins_before_submit: int = gs.coins
	joy.call(JOY_BUTTON_A)
	await process_frame
	await process_frame
	_assert_true("mining" in gs.bundles_completed, "Joypad A submits the ready bundle")
	_assert_true(gs.coins == coins_before_submit + int(mining_def["coins"]),
		"Joypad submit pays the announced coins once")
	var rebuilt_focus := root.gui_get_focus_owner()
	_assert_true(rebuilt_focus != null and center.is_ancestor_of(rebuilt_focus),
		"Focus stays inside the panel after the submit rebuilds the rows")
	center.call("_close")
	await process_frame
	_reset_ui_state()

	# Two ready bundles: the D-pad must walk between the submit buttons.
	gs.reset_new_game("社区中心焦点", "boy", "spring", "sunny")
	gs.inventory.clear()
	gs.inventory_order.clear()
	gs.bundles_completed.clear()
	for bundle_id in ["spring_crops", "mining"]:
		var bundle_req: Dictionary = gs.get_bundle_def(str(bundle_id)).get("requires", {})
		for raw_id in bundle_req.keys():
			gs.add_item(str(raw_id), int(bundle_req[raw_id]))
	var center_two := (load("res://scenes/ui/community_center.tscn") as PackedScene).instantiate()
	root.add_child(center_two)
	await process_frame
	center_two.call("open_shop")
	await process_frame
	var first_focus := root.gui_get_focus_owner()
	joy.call(JOY_BUTTON_DPAD_DOWN)
	await process_frame
	var second_focus := root.gui_get_focus_owner()
	_assert_true(first_focus != null and second_focus != null and second_focus != first_focus
		and center_two.is_ancestor_of(second_focus),
		"D-pad down moves focus to the next submit button")
	center_two.call("_close")
	await process_frame
	_reset_ui_state()

	# Nothing ready: focus must still land somewhere, so a controller can leave.
	gs.reset_new_game("社区中心焦点", "boy", "spring", "sunny")
	gs.inventory.clear()
	gs.inventory_order.clear()
	gs.bundles_completed.clear()
	var center_empty := (load("res://scenes/ui/community_center.tscn") as PackedScene).instantiate()
	root.add_child(center_empty)
	await process_frame
	center_empty.call("open_shop")
	await process_frame
	var empty_close := center_empty.get_node("Root/Panel/Margin/VBox/Header/CloseButton") as Button
	_assert_true(root.gui_get_focus_owner() == empty_close,
		"With no ready bundle the close button takes focus")
	joy.call(JOY_BUTTON_A)
	await process_frame
	await process_frame
	_assert_true(not is_instance_valid(center_empty) or not center_empty.visible,
		"Joypad A on the focused close button closes the panel")
	_reset_ui_state()


func _test_crafting_guards() -> void:
	# The recipe rows used to be rebuilt on every GameState.state_changed. Online
	# the server pushes deltas (another player's flower / crop / machine) all the
	# time, so a delta landing between mouse-down and mouse-up freed the button
	# being pressed: the release hit a dead node and the craft was silently
	# swallowed. Rows are now built once and updated in place.
	_reset_ui_state()
	gs.reset_new_game("工坊回归", "boy", "spring", "sunny")
	gs.inventory.clear()
	gs.inventory_order.clear()
	gs.add_item("rock", 60)
	gs.add_item("wood", 30)
	# Headless boots a 64x64 window; the menu is a centred 660x480 panel, so the
	# craft buttons need the real logical canvas before a click can reach them.
	var saved_window := root.size
	root.size = Vector2i(1280, 720)
	var menu := (load("res://scenes/ui/crafting_menu.tscn") as PackedScene).instantiate()
	root.add_child(menu)
	await process_frame
	menu.call("open_shop")
	await process_frame
	await process_frame
	var rows_node: Node = menu.get_node("Root/Panel/Margin/VBox/Scroll/Rows")
	_assert_eq(rows_node.get_child_count(), gs.CRAFT_RECIPES.size(),
		"Crafting menu builds one row per recipe")
	var first_recipe: Dictionary = gs.CRAFT_RECIPES[0]
	var first_id := str(first_recipe.get("id", ""))
	var box: Node = rows_node.get_child(0).get_child(0)
	var btn := box.get_child(box.get_child_count() - 1) as Button
	var lbl: Label = null
	for child in box.get_children():
		if child is Label:
			lbl = child as Label
			break
	_assert_true(btn != null and lbl != null, "Crafting row has a label and a craft button")
	_assert_true(not btn.disabled, "The row of an affordable recipe is enabled")
	var btn_id := btn.get_instance_id()
	var center: Vector2 = btn.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = center
	motion.global_position = center
	root.push_input(motion)
	await process_frame
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = center
	down.global_position = center
	root.push_input(down)
	await process_frame
	# Another player's sync lands while the mouse is still held down.
	gs.add_item("wildflower", 1)
	await process_frame
	var live_box: Node = rows_node.get_child(0).get_child(0)
	var live_btn := live_box.get_child(live_box.get_child_count() - 1) as Button
	_assert_eq(live_btn.get_instance_id(), btn_id,
		"A background state change keeps the pressed craft button alive")
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = center
	up.global_position = center
	root.push_input(up)
	await process_frame
	_assert_eq(gs.get_item_count(first_id), 1,
		"A click held across a background state change still crafts exactly one item")
	var rock_need := int((first_recipe.get("cost", {}) as Dictionary).get("rock", 0))
	_assert_true(is_instance_valid(lbl) and lbl.text.contains("%d/%d" % [gs.get_item_count("rock"), rock_need]),
		"An in-place refresh updates the printed ingredient counts")
	_assert_true(is_instance_valid(lbl) and lbl.text.contains("已造 x1"),
		"An in-place refresh updates the crafted counter")
	# The 300ms per-recipe gesture lock must have expired before the next real
	# click, exactly like a player's next press.
	await create_timer(0.35).timeout
	var press_box: Node = rows_node.get_child(0).get_child(0)
	var press_btn := press_box.get_child(press_box.get_child_count() - 1) as Button
	press_btn.pressed.emit()
	await process_frame
	_assert_eq(gs.get_item_count(first_id), 2, "A single press crafts one item")
	var again_box: Node = rows_node.get_child(0).get_child(0)
	var again_btn := again_box.get_child(again_box.get_child_count() - 1) as Button
	again_btn.pressed.emit()
	await process_frame
	_assert_eq(gs.get_item_count(first_id), 2,
		"A double press on one recipe still costs one set of materials")
	var keg_before: int = gs.get_item_count("keg")
	menu.call("_on_craft", "keg")
	await process_frame
	_assert_eq(gs.get_item_count("keg"), keg_before,
		"An unaffordable recipe spends nothing even on a stale press")
	var last_index: int = gs.CRAFT_RECIPES.size() - 1
	var last_id := str((gs.CRAFT_RECIPES[last_index] as Dictionary).get("id", ""))
	var last_box: Node = rows_node.get_child(last_index).get_child(0)
	var last_btn := last_box.get_child(last_box.get_child_count() - 1) as Button
	_assert_true(not last_btn.disabled, "The gift box row starts affordable")
	gs.consume_item("wood", gs.get_item_count("wood"))
	await process_frame
	var spent_box: Node = rows_node.get_child(last_index).get_child(0)
	var spent_btn := spent_box.get_child(spent_box.get_child_count() - 1) as Button
	_assert_true(spent_btn.disabled == (not gs.can_craft_recipe(last_id)),
		"A row re-evaluates its ingredients when the bag changes")
	menu.call("_close")
	await process_frame
	_assert_true(not paused, "Closing the crafting menu restores the clock")
	root.size = saved_window
	_reset_ui_state()


func _test_shop_focus_guards() -> void:
	# The seed shop, the smithy and the mine elevator built every row FOCUS_NONE
	# and grabbed no focus on open: a keyboard/gamepad player could open each
	# panel and buy, upgrade or travel nowhere at all.
	var saved_window := root.size
	root.size = Vector2i(1280, 720)
	var joy := func(button_index: int) -> void:
		var down := InputEventJoypadButton.new()
		down.button_index = button_index
		down.pressed = true
		down.device = 0
		Input.parse_input_event(down)
		var up := InputEventJoypadButton.new()
		up.button_index = button_index
		up.pressed = false
		up.device = 0
		Input.parse_input_event(up)

	_reset_ui_state()
	gs.reset_new_game("商店焦点", "boy", "spring", "sunny")
	gs.coins = 500
	var seed_shop := (load("res://scenes/ui/seed_shop.tscn") as PackedScene).instantiate()
	root.add_child(seed_shop)
	await process_frame
	seed_shop.call("open_shop")
	await process_frame
	var seed_focus := root.gui_get_focus_owner()
	_assert_true(seed_focus != null and seed_shop.is_ancestor_of(seed_focus),
		"The seed shop focuses a control a gamepad can operate")
	var seeds_before: int = gs.get_item_count("carrot_seed")
	var coins_before: int = gs.coins
	joy.call(JOY_BUTTON_A)
	await process_frame
	await process_frame
	_assert_true(gs.get_item_count("carrot_seed") == seeds_before + 1, "Joypad A buys a seed packet")
	_assert_true(gs.coins < coins_before, "The joypad purchase charges its price")
	var seed_focus_after := root.gui_get_focus_owner()
	_assert_true(seed_focus_after != null and seed_shop.is_ancestor_of(seed_focus_after),
		"Focus stays inside the seed shop after the purchase rebuilds the grid")
	seed_shop.call("_close")
	await process_frame

	_reset_ui_state()
	gs.reset_new_game("铁匠焦点", "boy", "spring", "sunny")
	gs.coins = 500
	var tool_shop := (load("res://scenes/ui/tool_shop.tscn") as PackedScene).instantiate()
	root.add_child(tool_shop)
	await process_frame
	tool_shop.call("open_shop")
	await process_frame
	var tool_focus := root.gui_get_focus_owner()
	_assert_true(tool_focus != null and tool_shop.is_ancestor_of(tool_focus),
		"The smithy focuses a control a gamepad can operate")
	coins_before = gs.coins
	joy.call(JOY_BUTTON_A)
	await process_frame
	await process_frame
	_assert_true(gs.has_tool("axe"), "Joypad A buys the focused tool")
	_assert_true(gs.coins < coins_before, "The joypad tool purchase charges its price")
	var tool_focus_after := root.gui_get_focus_owner()
	_assert_true(tool_focus_after != null and tool_shop.is_ancestor_of(tool_focus_after),
		"Focus stays inside the smithy after the purchase rebuilds the rows")
	tool_shop.call("_close")
	await process_frame

	_reset_ui_state()
	gs.mine_deepest = 11
	var elevator := (load("res://scenes/ui/mine_elevator_ui.tscn") as PackedScene).instantiate()
	root.add_child(elevator)
	await process_frame
	elevator.call("open_shop")
	await process_frame
	var elev_focus := root.gui_get_focus_owner()
	_assert_true(elev_focus != null and elevator.is_ancestor_of(elev_focus),
		"The mine elevator focuses a floor a gamepad can pick")
	joy.call(JOY_BUTTON_DPAD_RIGHT)
	await process_frame
	var elev_moved := root.gui_get_focus_owner()
	_assert_true(elev_moved != null and elev_moved != elev_focus and elevator.is_ancestor_of(elev_moved),
		"D-pad right moves focus to the next elevator floor")
	elevator.call("_close")
	await process_frame
	root.size = saved_window
	_reset_ui_state()


func _test_craft_panel_focus_guards() -> void:
	# The workshop and the cooking pot also built every row FOCUS_NONE and
	# grabbed no focus on open: a gamepad/keyboard player could not craft or
	# cook at all, and the pot's rebuild after a cook freed the focused button.
	var saved_window := root.size
	root.size = Vector2i(1280, 720)
	var joy := func(button_index: int) -> void:
		var down := InputEventJoypadButton.new()
		down.button_index = button_index
		down.pressed = true
		down.device = 0
		Input.parse_input_event(down)
		var up := InputEventJoypadButton.new()
		up.button_index = button_index
		up.pressed = false
		up.device = 0
		Input.parse_input_event(up)

	_reset_ui_state()
	gs.reset_new_game("面板焦点", "boy", "spring", "sunny")
	gs.inventory.clear()
	gs.inventory_order.clear()
	gs.add_item("rock", 60)
	gs.add_item("wood", 30)
	gs.add_item("egg", 2)
	gs.add_item("milk", 2)
	var craft := (load("res://scenes/ui/crafting_menu.tscn") as PackedScene).instantiate()
	root.add_child(craft)
	await process_frame
	craft.call("open_shop")
	await process_frame
	var craft_focus := root.gui_get_focus_owner()
	_assert_true(craft_focus != null and craft.is_ancestor_of(craft_focus),
		"The workshop focuses a control a gamepad can operate")
	var first_id := str((gs.CRAFT_RECIPES[0] as Dictionary).get("id", ""))
	joy.call(JOY_BUTTON_A)
	await process_frame
	await process_frame
	_assert_eq(gs.get_item_count(first_id), 1, "Joypad A crafts the focused recipe")
	var craft_focus_after := root.gui_get_focus_owner()
	_assert_true(craft_focus_after != null and craft.is_ancestor_of(craft_focus_after),
		"Focus stays inside the workshop after crafting")
	craft.call("_close")
	await process_frame

	_reset_ui_state()
	gs.reset_new_game("面板焦点", "boy", "spring", "sunny")
	gs.inventory.clear()
	gs.inventory_order.clear()
	gs.add_item("egg", 2)
	gs.add_item("milk", 2)
	var pot := (load("res://scenes/ui/cooking_pot.tscn") as PackedScene).instantiate()
	root.add_child(pot)
	await process_frame
	pot.call("open_shop")
	await process_frame
	var pot_focus := root.gui_get_focus_owner()
	_assert_true(pot_focus != null and pot.is_ancestor_of(pot_focus),
		"The cooking pot focuses a control a gamepad can operate")
	joy.call(JOY_BUTTON_A)
	await process_frame
	await process_frame
	_assert_eq(gs.get_item_count("fried_egg"), 1, "Joypad A cooks the focused dish")
	_assert_eq(gs.get_item_count("egg"), 1, "The joypad cook spends exactly one set of ingredients")
	var pot_focus_after := root.gui_get_focus_owner()
	_assert_true(pot_focus_after != null and pot.is_ancestor_of(pot_focus_after),
		"Focus stays inside the pot after the cook rebuilds the rows")
	pot.call("_close")
	await process_frame
	root.size = saved_window
	_reset_ui_state()


func _test_vehicle_portal_guards() -> void:
	# A doorway must not travel a player who cannot walk: sitting/lying/rowing
	# players have collision_mask 0 and only get moved by a seat/boat tween, so a
	# portal firing for them drags them out of a rest they never ended (and skips
	# exit_seat(), the only place that clears the MP sleep-ready vote).
	var scene_mgr := root.get_node("SceneManager")
	_reset_ui_state()
	var was_curated := bool(gs.get("curated_core_mode"))
	gs.set("curated_core_mode", false)
	gs.set_flag("intro_seen", true)
	scene_mgr.call("transition_to", "cottage_yard", "FromValley")
	var t0 := Time.get_ticks_msec()
	while bool(scene_mgr.get("is_transitioning")) and Time.get_ticks_msec() - t0 < 6000:
		await process_frame
	await process_frame
	var world := current_scene
	var player := world.get_node_or_null("YSortRoot/Player") as CharacterBody2D
	player.global_position = Vector2(240, 200)
	var portal := (load("res://scenes/entities/portal_zone.tscn") as PackedScene).instantiate() as Area2D
	portal.set("target_scene_id", "stream_valley")
	portal.set("target_spawn_name", "DefaultSpawn")
	portal.global_position = Vector2(240, 300)
	world.get_node("Portals").add_child(portal)
	var changes: Array[String] = []
	var counter := func(sid: String) -> void: changes.append(sid)
	scene_mgr.scene_changed.connect(counter)

	# 1. Seated: the doorway slides onto the player instead of the player walking in.
	player.call("enter_seat", player.global_position, "down", null, false)
	await create_timer(0.25).timeout
	_assert_true(bool(player.get("is_sitting")), "Probe player sits down")
	changes.clear()
	portal.global_position = player.global_position
	await create_timer(0.5).timeout
	_assert_eq(changes.size(), 0, "A doorway does not travel a seated player")
	_assert_true(not bool(scene_mgr.get("is_transitioning")), "A seated doorway entry starts no transition")
	_assert_eq(gs.current_scene_id, "cottage_yard", "A seated player stays in the map they sat down in")

	# 2. Lying in bed takes the same rule.
	player.call("exit_seat", true)
	await create_timer(0.15).timeout
	player.call("enter_seat", player.global_position, "down", null, true)
	await create_timer(0.25).timeout
	_assert_true(bool(player.get("is_lying_in_bed")), "Probe player lies in bed")
	changes.clear()
	await create_timer(0.5).timeout
	_assert_eq(changes.size(), 0, "A doorway does not travel a player lying in bed")

	# 3. Standing back up leaves a working door (the guard is a state check, not a latch).
	player.call("exit_seat", true)
	await create_timer(0.15).timeout
	player.global_position = Vector2(240, 250)
	await physics_frame
	await physics_frame
	player.global_position = Vector2(240, 201)
	await physics_frame
	t0 = Time.get_ticks_msec()
	while changes.is_empty() and Time.get_ticks_msec() - t0 < 3000:
		await physics_frame
	_assert_eq(changes.size(), 1, "A standing player still enters the doorway")
	t0 = Time.get_ticks_msec()
	while bool(scene_mgr.get("is_transitioning")) and Time.get_ticks_msec() - t0 < 6000:
		await process_frame
	_assert_eq(gs.current_scene_id, "stream_valley", "A standing player lands in the doorway's map")

	# 4. city_vehicle still yields to a pedestrian in its path and resumes afterwards.
	scene_mgr.call("transition_to", "tiny_city", "DefaultSpawn")
	t0 = Time.get_ticks_msec()
	while bool(scene_mgr.get("is_transitioning")) and Time.get_ticks_msec() - t0 < 6000:
		await process_frame
	await process_frame
	var city := current_scene
	var city_player := city.get_node_or_null("YSortRoot/Player") as CharacterBody2D
	var van := city.get_node_or_null("YSortRoot/CityShuttleVan") as Node2D
	_assert_true(city_player != null and van != null, "tiny_city has a player and a shuttle van")
	if city_player != null and van != null:
		city_player.global_position = Vector2(792, 548)
		await create_timer(0.4).timeout
		var van_before: Vector2 = van.global_position
		await create_timer(0.5).timeout
		_assert_true(van_before.distance_to(van.global_position) > 5.0, "The shuttle drives with the road clear")
		city_player.global_position = van.global_position + Vector2(18, 0)
		await create_timer(0.3).timeout
		van_before = van.global_position
		await create_timer(0.5).timeout
		_assert_true(van_before.distance_to(van.global_position) < 1.0, "The shuttle yields to a pedestrian ahead of it")
		city_player.global_position = Vector2(792, 548)
		van_before = van.global_position
		await create_timer(0.5).timeout
		_assert_true(van_before.distance_to(van.global_position) > 5.0, "The shuttle resumes once the road is clear")
	if scene_mgr.scene_changed.is_connected(counter):
		scene_mgr.scene_changed.disconnect(counter)
	gs.set("curated_core_mode", was_curated)
	_reset_ui_state()
	scene_mgr.set("is_transitioning", false)
	unload_current_scene()
	await process_frame
	await process_frame


func _test_sit_and_sign_guards() -> void:
	# A bench vignette must only run for a seat the player actually took. The bench
	# used to start its story (and pay its one-shot) even when enter_seat refused
	# because the player was skiing: SkiBench (464,328) sits inside the slalom area
	# (finish y=368), the prompt still advertises a sit, and E then froze the racer
	# mid-slope while burning bench_tiny_ski's +1.
	_reset_ui_state()
	if bool(dm.get("is_active")):
		dm.force_close()
	gs.reset_new_game("长椅坐姿守卫", "boy", "winter", "sunny")
	var prev_scene_id := str(gs.current_scene_id)
	gs.current_scene_id = "tiny_ski"
	var ski_map := (load("res://scenes/world/tiny_ski.tscn") as PackedScene).instantiate()
	root.add_child(ski_map)
	await process_frame
	await physics_frame
	var sp := ski_map.get_node("YSortRoot/Player") as CharacterBody2D
	var slalom := ski_map.get_node("YSortRoot/SkiSlalomController") as Node2D
	var ski_bench := ski_map.get_node("YSortRoot/SkiBench") as Node2D
	var ski_press := func() -> void:
		var ev := InputEventAction.new()
		ev.action = "interact"
		ev.pressed = true
		sp.call("_unhandled_input", ev)
	slalom.call("start_race", sp)
	await physics_frame
	_assert_true(bool(sp.get("is_skiing")), "Probe layout: the slalom race puts the player on skis")
	sp.global_position = ski_bench.global_position + Vector2(0, -14)
	await physics_frame
	sp.call("_refresh_interactable")
	_assert_true(sp.get("_active_target") == ski_bench, "A racer standing by the ski bench is offered the bench")
	var aff_before := int(gs.affection)
	var toasts: Array[String] = []
	var on_toast := func(msg: String) -> void: toasts.append(msg)
	gs.toast_requested.connect(on_toast)
	ski_press.call()
	await process_frame
	gs.toast_requested.disconnect(on_toast)
	_assert_true(not bool(dm.get("is_active")), "E on a bench while skiing does not open the sit vignette")
	_assert_true(not bool(sp.get("is_sitting")), "The bench never seats a player who is skiing")
	_assert_eq(int(gs.affection), aff_before, "No bench affection is paid for a seat that never happened")
	_assert_true(not bool(gs.get_flag("seen_bench_tiny_ski", false)), "Skiing past the bench does not burn its one-shot")
	_assert_true(not toasts.is_empty() and "没法坐下" in str(toasts[0]),
		"The refused sit answers the press instead of dropping it")
	# The same bench must still seat (and pay) a player who is on foot.
	sp.set("is_skiing", false)
	slalom.set("race_active", false)
	await create_timer(0.25).timeout
	sp.global_position = ski_bench.global_position + Vector2(0, 14)
	sp.set("facing", Vector2.UP)
	sp.set("facing_dir_name", "up")
	sp.call("_update_finder_position")
	for _i in range(3):
		await physics_frame
	sp.call("_refresh_interactable")
	ski_press.call()
	await process_frame
	_assert_true(bool(sp.get("is_sitting")), "The bench still seats a player who is on foot")
	_assert_true(bool(dm.get("is_active")) and str(dm.get("_current_root_id")) == "bench_tiny_ski",
		"A normal sit still plays the bench vignette")
	var drain := 0
	while bool(dm.get("is_active")) and drain < 20:
		dm.call("_on_box_advance_requested")
		await process_frame
		drain += 1
	_assert_eq(int(gs.affection), aff_before + 1, "A real sit still pays the bench's +1")
	_assert_true(bool(gs.get_flag("seen_bench_tiny_ski", false)), "A real sit latches the one-shot")
	# Standing must hand back the body state the seat took over.
	await create_timer(0.25).timeout
	ski_press.call()
	await create_timer(0.35).timeout
	_assert_true(not bool(sp.get("is_sitting")), "E stands the player back up off the bench")
	_assert_eq(int(sp.get("collision_mask")), 1, "Standing off the bench restores world collision")
	_assert_eq(int(sp.get("z_index")), 0, "Standing off the bench restores y-sort")
	_assert_true(sp.global_position.distance_to(ski_bench.global_position + Vector2(0, 14)) < 1.5,
		"Standing returns the player to the pre-sit spot")
	ski_map.queue_free()
	await process_frame
	gs.current_scene_id = prev_scene_id

	# A sign: one dialogue per press, its own text per instance, and no reopen from
	# the press that closed it (the player is blocked then, so the box sees E).
	var sign_world := Node2D.new()
	root.add_child(sign_world)
	var sp2 := (load("res://scenes/entities/player.tscn") as PackedScene).instantiate() as CharacterBody2D
	sign_world.add_child(sp2)
	var sign_a := (load("res://scenes/entities/signpost.tscn") as PackedScene).instantiate()
	sign_world.add_child(sign_a)
	sign_a.global_position = Vector2(0, 30)
	sign_a.set("sign_text", "第一块牌子")
	var sign_b := (load("res://scenes/entities/signpost.tscn") as PackedScene).instantiate()
	sign_world.add_child(sign_b)
	sign_b.global_position = Vector2(0, 120)
	sign_b.set("sign_text", "第二块牌子")
	await process_frame
	sp2.global_position = Vector2(0, 16)
	sp2.set("facing", Vector2.DOWN)
	sp2.set("facing_dir_name", "down")
	sp2.call("_update_finder_position")
	for _i in range(3):
		await physics_frame
	sp2.call("_refresh_interactable")
	_assert_true(sp2.get("_active_target") == sign_a, "The nearby sign is the sign E will read")
	await create_timer(0.25).timeout
	var starts: Array[String] = []
	var on_start := func(id: String) -> void: starts.append(id)
	dm.dialogue_started.connect(on_start)
	var sign_press := func() -> void:
		var ev := InputEventAction.new()
		ev.action = "interact"
		ev.pressed = true
		sp2.call("_unhandled_input", ev)
	sign_press.call()
	await process_frame
	_assert_eq(starts.size(), 1, "One sign E press starts exactly one dialogue")
	_assert_true(bool(dm.get("is_active")) and str(dm.get("_current_root_id")) == "monologue",
		"The sign opens its monologue")
	var page_a: Dictionary = ((dm.get("_current_node") as Dictionary).get("pages", []) as Array)[0]
	_assert_eq(str(page_a.get("text", "")), "第一块牌子", "A sign shows its own instance text")
	dm.get("_box").call("_finish_typing")
	dm.call("_on_box_advance_requested")
	await process_frame
	_assert_eq(starts.size(), 1, "Closing the sign does not start a second dialogue")
	_assert_true(not bool(dm.get("is_active")), "The closing press does not re-open the sign")
	gs.set_modal_open("sit_guard_modal", true)
	await create_timer(0.22).timeout
	sign_press.call()
	await process_frame
	_assert_eq(starts.size(), 1, "E while a modal is open does not read the sign")
	gs.set_modal_open("sit_guard_modal", false)
	await create_timer(0.22).timeout
	sign_press.call()
	await process_frame
	_assert_eq(starts.size(), 2, "Re-reading the sign starts exactly one new dialogue")
	dm.force_close()
	await process_frame
	dm.dialogue_started.disconnect(on_start)
	# The second sign keeps its own text instead of reusing the first one's.
	sp2.global_position = Vector2(0, 106)
	sp2.set("facing", Vector2.DOWN)
	sp2.set("facing_dir_name", "down")
	sp2.call("_update_finder_position")
	for _i in range(3):
		await physics_frame
	sp2.call("_refresh_interactable")
	_assert_true(sp2.get("_active_target") == sign_b, "The second sign is targeted after moving")
	await create_timer(0.25).timeout
	sign_press.call()
	await process_frame
	var page_b: Dictionary = ((dm.get("_current_node") as Dictionary).get("pages", []) as Array)[0]
	_assert_eq(str(page_b.get("text", "")), "第二块牌子", "Each sign keeps its own text")
	dm.force_close()
	await process_frame
	sign_world.queue_free()
	await process_frame
	_reset_ui_state()


func _test_quest_board_guards() -> void:
	# The market board built its accept buttons FOCUS_NONE and grabbed no focus on
	# open: a keyboard/gamepad player could walk to the board, read every
	# commission, and never accept one. Accepting also rebuilds the rows, which
	# freed the focused button and dropped focus to nothing.
	var saved_window := root.size
	root.size = Vector2i(1280, 720)
	var joy := func(button_index: int) -> void:
		var down := InputEventJoypadButton.new()
		down.button_index = button_index
		down.pressed = true
		down.device = 0
		Input.parse_input_event(down)
		var up := InputEventJoypadButton.new()
		up.button_index = button_index
		up.pressed = false
		up.device = 0
		Input.parse_input_event(up)

	_reset_ui_state()
	gs.reset_new_game("委托板焦点", "boy", "spring", "sunny")
	gs.available_quests.clear()
	gs.active_quests.clear()
	for i in range(2):
		gs.available_quests.append({
			"id": "verify_board_focus_%d" % i, "type": "harvest", "title": "焦点委托 %d" % i,
			"desc": "交付 2 份作物", "target": 2, "goal": 2, "progress": 0,
			"status": "available", "reward_coins": 40, "reward": 40,
		})
	var board := (load("res://scenes/ui/quest_board.tscn") as PackedScene).instantiate()
	root.add_child(board)
	await process_frame
	board.call("open_board", "board")
	await process_frame
	await process_frame
	var board_focus := root.gui_get_focus_owner()
	_assert_true(board_focus != null and board.is_ancestor_of(board_focus),
		"The market board focuses a control a gamepad can press")
	_assert_true(board_focus is Button and (board_focus as Button).text == "接受",
		"Focus starts on an accept button")
	joy.call(JOY_BUTTON_A)
	await process_frame
	await process_frame
	_assert_eq(gs.active_quests.size(), 1, "Joypad A accepts the focused commission")
	_assert_eq(gs.available_quests.size(), 1, "The accepted commission leaves the board")
	var focus_after := root.gui_get_focus_owner()
	_assert_true(focus_after != null and board.is_ancestor_of(focus_after),
		"Focus stays on the board after accepting rebuilds the rows")
	# ACCEPT_LOCK_MSEC is 300 ms by design: one gesture accepts one commission.
	await create_timer(0.35).timeout
	joy.call(JOY_BUTTON_A)
	await process_frame
	await process_frame
	_assert_eq(gs.active_quests.size(), 2, "A second joypad A accepts the next commission")
	_assert_true(gs.available_quests.is_empty(), "The board is empty after both commissions are taken")
	board.call("_close")
	await process_frame

	# With nothing to accept the board must not grab focus away from the log the
	# player is scrolling with the D-pad.
	_reset_ui_state()
	gs.available_quests.clear()
	gs.active_quests.clear()
	for i in range(25):
		gs.active_quests.append({
			"id": "verify_board_log_%d" % i, "type": "ship", "title": "焦点进度 %d" % i,
			"desc": "交付 5 件物产", "target": 5, "goal": 5, "progress": 1,
			"status": "active", "reward_coins": 40, "reward": 40,
		})
	var empty_board := (load("res://scenes/ui/quest_board.tscn") as PackedScene).instantiate()
	root.add_child(empty_board)
	await process_frame
	empty_board.call("open_board", "board")
	await process_frame
	await process_frame
	var no_focus: Control = root.gui_get_focus_owner()
	_assert_true(no_focus == null or not empty_board.is_ancestor_of(no_focus),
		"An empty board steals no focus")
	var scroll: ScrollContainer = empty_board.get_node("Root/Panel/Margin/VBox/ActiveScroll")
	var scroll_before := int(scroll.scroll_vertical)
	var down_key := InputEventKey.new()
	down_key.keycode = KEY_DOWN
	down_key.physical_keycode = KEY_DOWN
	down_key.pressed = true
	root.push_input(down_key)
	await process_frame
	_assert_true(scroll.scroll_vertical > scroll_before, "Arrow/D-pad still scrolls a board with no commissions")
	var cancel := InputEventAction.new()
	cancel.action = "ui_cancel"
	cancel.pressed = true
	root.push_input(cancel)
	await process_frame
	_assert_true(not is_instance_valid(empty_board) or not bool(empty_board.visible), "B / Esc still closes the board")
	root.size = saved_window
	gs.available_quests.clear()
	gs.active_quests.clear()
	_reset_ui_state()


func _test_backpack_focus_guards() -> void:
	# The bag opens from the bookshelf, but every slot and action button was
	# authored FOCUS_NONE with no focus grab: a keyboard or gamepad player could
	# not select, eat, ship or place anything. The focused slot also died on the
	# rebuild that every state change and every item use triggers.
	_reset_ui_state()
	var nm_focus := root.get_node("NetworkManager")
	nm_focus.call("disconnect_from_server")
	gs.reset_new_game("背包焦点守卫", "boy", "spring", "sunny", false)
	gs.inventory.clear()
	gs.inventory_order.clear()
	gs.energy = 40.0
	gs.add_item("fried_egg", 3)
	gs.add_item("carrot", 1)
	gs.set_hotbar_slot(0, "fried_egg")
	var saved_window := root.size
	root.size = Vector2i(1280, 720)
	var bp_focus := (load("res://scenes/ui/backpack_modal.tscn") as PackedScene).instantiate() as CanvasLayer
	root.add_child(bp_focus)
	await process_frame
	bp_focus.call("open_modal")
	await process_frame
	var fgrid: Node = bp_focus.get_node("Root/CenterPanel/Margin/VBox/GridBoard/Scroll/ItemGrid")
	var fhot: Node = bp_focus.get_node("Root/CenterPanel/Margin/VBox/HotbarBoard/HotbarRow")
	var f_eat := bp_focus.get_node("Root/CenterPanel/Margin/VBox/ActionRow/EatButton") as Button
	var f_ship := bp_focus.get_node("Root/CenterPanel/Margin/VBox/ActionRow/ShipButton") as Button
	var f_place := bp_focus.get_node("Root/CenterPanel/Margin/VBox/ActionRow/PlaceButton") as Button
	var f_close := bp_focus.get_node("Root/CenterPanel/Margin/VBox/HeaderRow/CloseButton") as Button
	_assert_true((fgrid.get_node("ItemSlot_fried_egg") as Button).focus_mode != Control.FOCUS_NONE,
		"Backpack grid slots are focusable so a gamepad can select them")
	_assert_true((fhot.get_node("HotbarSlot_0") as Button).focus_mode != Control.FOCUS_NONE,
		"An occupied backpack hotbar slot is focusable")
	_assert_true((fhot.get_node("HotbarSlot_3") as Button).focus_mode == Control.FOCUS_NONE,
		"An empty backpack hotbar slot is skipped by the cursor")
	_assert_true(f_eat.focus_mode != Control.FOCUS_NONE and f_ship.focus_mode != Control.FOCUS_NONE
		and f_place.focus_mode != Control.FOCUS_NONE and f_close.focus_mode != Control.FOCUS_NONE,
		"Backpack action and close buttons are reachable by keyboard/gamepad")
	var open_owner := root.gui_get_focus_owner()
	_assert_true(open_owner != null and bp_focus.is_ancestor_of(open_owner),
		"Opening the bag hands focus to a control inside it")
	var joy_a := func() -> void:
		var press := InputEventJoypadButton.new()
		press.button_index = JOY_BUTTON_A
		press.pressed = true
		press.device = 0
		Input.parse_input_event(press)
		var release := InputEventJoypadButton.new()
		release.button_index = JOY_BUTTON_A
		release.pressed = false
		release.device = 0
		Input.parse_input_event(release)
	# Gamepad A on the focused hotbar slot uses the item, exactly like a click.
	(fhot.get_node("HotbarSlot_0") as Button).grab_focus()
	await process_frame
	joy_a.call()
	await process_frame
	await process_frame
	_assert_eq(gs.get_item_count("fried_egg"), 2, "Joypad A on the focused hotbar slot eats one egg")
	var kept := root.gui_get_focus_owner()
	_assert_true(kept != null and bp_focus.is_ancestor_of(kept),
		"Using a hotbar slot keeps focus inside the bag across the rebuild")
	# A focused grid slot selects on A, and the focused eat button then eats it.
	(fgrid.get_node("ItemSlot_fried_egg") as Button).grab_focus()
	await process_frame
	joy_a.call()
	await process_frame
	await process_frame
	_assert_eq(str(bp_focus.get("_selected_item_id")), "fried_egg",
		"Joypad A on a focused grid slot selects that item")
	var eat_now := bp_focus.get_node("Root/CenterPanel/Margin/VBox/ActionRow/EatButton") as Button
	eat_now.grab_focus()
	await process_frame
	joy_a.call()
	await process_frame
	await process_frame
	_assert_eq(gs.get_item_count("fried_egg"), 1, "Joypad A on the focused eat button eats the selected item")
	# Mouse behaviour is untouched: a click still selects, a drag still assigns.
	var carrot_slot := fgrid.get_node("ItemSlot_carrot") as Button
	var click_at: Vector2 = carrot_slot.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = click_at
	motion.global_position = click_at
	root.push_input(motion)
	var click_down := InputEventMouseButton.new()
	click_down.button_index = MOUSE_BUTTON_LEFT
	click_down.pressed = true
	click_down.position = click_at
	click_down.global_position = click_at
	root.push_input(click_down)
	await process_frame
	var click_up := InputEventMouseButton.new()
	click_up.button_index = MOUSE_BUTTON_LEFT
	click_up.pressed = false
	click_up.position = click_at
	click_up.global_position = click_at
	root.push_input(click_up)
	await process_frame
	_assert_eq(str(bp_focus.get("_selected_item_id")), "carrot",
		"A mouse click still selects the backpack slot under the cursor")
	fhot.get_node("HotbarSlot_1").call("_drop_data", Vector2.ZERO,
		{"kind": "item", "index": int(carrot_slot.get("slot_index")), "item_id": "carrot"})
	await process_frame
	_assert_eq(gs.get_hotbar_id(1), "carrot", "A mouse drag still assigns the dragged item to the hotbar")
	# The last stack in the focused slot: emptying it must not strand the cursor.
	gs.energy = 10.0
	await process_frame
	var hot_live := fhot.get_node("HotbarSlot_0") as Button
	hot_live.grab_focus()
	await process_frame
	joy_a.call()
	await process_frame
	await process_frame
	_assert_eq(gs.get_item_count("fried_egg"), 0, "Joypad A uses the last egg of the focused hotbar slot")
	var empty_owner := root.gui_get_focus_owner()
	_assert_true(empty_owner != null and bp_focus.is_ancestor_of(empty_owner),
		"An emptied hotbar slot leaves focus on another control in the bag")
	# Gamepad B is ui_cancel. Pause menu, quest board and fishing minigame all
	# accept it; the bag only listened for pause_menu (Esc/Start) and the KEY_B
	# key, so a controller player had to D-pad back to 关闭 to leave.
	_assert_true(bp_focus.visible and paused, "The bag is open and paused before the B press")
	var joy_b_press := InputEventJoypadButton.new()
	joy_b_press.button_index = JOY_BUTTON_B
	joy_b_press.pressed = true
	joy_b_press.device = 0
	Input.parse_input_event(joy_b_press)
	var joy_b_release := InputEventJoypadButton.new()
	joy_b_release.button_index = JOY_BUTTON_B
	joy_b_release.pressed = false
	joy_b_release.device = 0
	Input.parse_input_event(joy_b_release)
	await process_frame
	await process_frame
	_assert_true(not bp_focus.visible, "Gamepad B closes the bag")
	_assert_true(not paused, "Gamepad B unpauses the world the bag paused")
	_assert_true(not gs.has_open_modal(), "Gamepad B clears the bag's modal registration")
	bp_focus.call("open_modal")
	await process_frame
	_assert_true(bp_focus.visible and paused, "The bag reopens for the Esc path")
	bp_focus.call("close_modal")
	root.remove_child(bp_focus)
	bp_focus.free()
	root.size = saved_window
	_reset_ui_state()
	await process_frame


func _test_villager_gift_guards() -> void:
	_reset_ui_state()
	var saved_auto_cycle := bool(gs.get("auto_day_cycle"))
	gs.reset_new_game("礼物检查", "boy", "spring")
	gs.set_weather("sunny")
	gs.set("auto_day_cycle", false)

	# The farm girl's marker is the only gift confirmation the player gets: a
	# refused gift used to leave the previous gift's heart claiming success.
	gs.add_item("wildflower", 3)
	var farmer := (load("res://scenes/entities/farmer_npc.tscn") as PackedScene).instantiate()
	root.add_child(farmer)
	await process_frame
	var farmer_marker := farmer.get_node("MarkerLabel") as Label
	var first: Dictionary = farmer.call("receive_gift")
	_assert_true(bool(first.get("ok", false)), "The farm girl accepts the first gift of the day")
	_assert_eq(farmer_marker.text, "♥", "An accepted gift shows the heart marker")
	var farmer_points := int(gs.npc_friendship.get("farmer", 0))
	var second: Dictionary = farmer.call("receive_gift")
	_assert_eq(str(second.get("reason", "")), "already_gifted", "A second gift in the same day is refused")
	_assert_eq(farmer_marker.text, "!", "A refused gift clears the heart instead of leaving it glowing")
	_assert_eq(int(gs.npc_friendship.get("farmer", 0)), farmer_points, "A refused gift pays no friendship")
	for _frame in range(110):
		await physics_frame
	_assert_eq(farmer_marker.text, "!", "The heart pulse restores the quest bang")
	# A real day roll re-arms the gift; the new heart must not be cut short by the
	# stale pulse of the previous day.
	gs.set_flag("got_farm_seeds", true)
	gs.sleep_to_next_day()
	await process_frame
	_assert_eq(farmer_marker.text, "!", "The marker is not a stale heart after the day rolls")
	var third: Dictionary = farmer.call("receive_gift")
	_assert_true(bool(third.get("ok", false)), "The gift is available again after the day rolls")
	_assert_eq(farmer_marker.text, "♥", "The new day's first gift shows the heart again")
	for _frame in range(110):
		await physics_frame
	_assert_eq(farmer_marker.text, "!", "The new day's heart expires back to the quest bang")
	farmer.queue_free()
	await process_frame

	# Villagers follow the same guard through their story-bang marker.
	gs.reset_new_game("礼物检查", "boy", "spring")
	gs.set_weather("sunny")
	gs.set("auto_day_cycle", false)
	gs.add_item("wildflower", 2)
	var villager := (load("res://scenes/entities/villager_npc.tscn") as PackedScene).instantiate()
	villager.set("npc_id", "florist")
	root.add_child(villager)
	await process_frame
	var villager_marker := villager.get_node("MarkerLabel") as Label
	var florist_ok: Dictionary = villager.call("receive_gift")
	_assert_true(bool(florist_ok.get("ok", false)), "The florist accepts the first gift of the day")
	_assert_eq(villager_marker.text, "♥", "The florist shows the heart for an accepted gift")
	var florist_points := int(gs.npc_friendship.get("florist", 0))
	var florist_refused: Dictionary = villager.call("receive_gift")
	_assert_eq(str(florist_refused.get("reason", "")), "already_gifted", "The florist refuses a second gift")
	_assert_true(villager_marker.text != "♥", "The florist's refused gift leaves no heart behind")
	_assert_eq(int(gs.npc_friendship.get("florist", 0)), florist_points, "The florist's refused gift pays nothing")
	villager.queue_free()
	await process_frame

	# The companion shares the refusal path (her yard heart is story-driven, so
	# only the payout is asserted here).
	gs.reset_new_game("礼物检查", "boy", "spring")
	gs.set("auto_day_cycle", false)
	gs.set_flag("met_companion", true)
	gs.add_item("wildflower", 1)
	var companion := (load("res://scenes/entities/companion_npc.tscn") as PackedScene).instantiate()
	companion.set("location_role", "yard")
	root.add_child(companion)
	await process_frame
	var comp_ok: Dictionary = companion.call("receive_gift")
	_assert_true(bool(comp_ok.get("ok", false)), "The companion accepts the first gift of the day")
	var comp_points := int(gs.npc_friendship.get("companion", 0))
	var comp_refused: Dictionary = companion.call("receive_gift")
	_assert_eq(str(comp_refused.get("reason", "")), "already_gifted", "The companion refuses a second gift")
	_assert_eq(int(gs.npc_friendship.get("companion", 0)), comp_points, "The companion's refused gift pays nothing")
	companion.queue_free()
	await process_frame

	# The Sunnyside actor family never had a heart pulse; its bang must still draw.
	var actor := (load("res://scenes/entities/sunnyside_actor_npc.tscn") as PackedScene).instantiate()
	actor.set("actor_id", "blacksmith")
	actor.set("flag_for_bang", "met_blacksmith")
	root.add_child(actor)
	await process_frame
	var actor_marker := actor.get_node("MarkerLabel") as Label
	_assert_true(actor_marker.visible and actor_marker.text == "!", "A Sunnyside actor draws its quest bang")
	gs.set_flag("met_blacksmith", true)
	await process_frame
	_assert_true(not actor_marker.visible, "The Sunnyside bang hides once the meet flag is set")
	actor.queue_free()
	await process_frame

	gs.set("auto_day_cycle", saved_auto_cycle)
	_reset_ui_state()


func _test_mp_gift_guards() -> void:
	# A client's gift used to be computed locally, and the personal snapshot clips
	# a friendship jump to +5: a 45/80-point gift arrived as +5 and the player was
	# told it had been clipped. The server now picks the item from the record,
	# consumes it, and pays the full (birthday-tripled) value once per day.
	_reset_ui_state()
	var nm_gift := root.get_node("NetworkManager")
	var saved_mode := int(nm_gift.get("mode"))
	var saved_peers: Dictionary = (nm_gift.get("peers_by_id") as Dictionary).duplicate(true)
	var saved_alive: Dictionary = (nm_gift.get("_alive_peers") as Dictionary).duplicate(true)
	gs.reset_new_game("礼物服务端", "boy", "spring", "sunny")
	gs.auto_day_cycle = false
	var rec := {
		"player_uid": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
		"player_name": "礼物测试",
		"inventory": {"wildflower": 2, "rock": 1},
		"npc_friendship": {"florist": 240},
		"npc_gifts_today": {},
		"active_quests": [],
		"coins": 100,
	}
	nm_gift.set("mode", 2) # NetworkManager.NetMode.DEDICATED_SERVER
	nm_gift.set("peers_by_id", {7: rec})
	(nm_gift.get("_alive_peers") as Dictionary).clear()
	nm_gift.call("_apply_player_action", 7, "gift", {"npc_id": "florist"})
	_assert_eq(int((rec["inventory"] as Dictionary).get("wildflower", 0)), 1,
		"A server-settled gift consumes exactly one item from the record")
	_assert_eq(int((rec["npc_friendship"] as Dictionary).get("florist", 0)), 320,
		"A loved gift pays its full 80 points on the server (240 -> 320)")
	_assert_true(bool((rec["npc_gifts_today"] as Dictionary).get("florist", false)),
		"The server records the gift for the day")
	nm_gift.call("_apply_player_action", 7, "gift", {"npc_id": "florist"})
	_assert_eq(int((rec["inventory"] as Dictionary).get("wildflower", 0)), 1,
		"A second gift in the same day consumes nothing")
	_assert_eq(int((rec["npc_friendship"] as Dictionary).get("florist", 0)), 320,
		"A second gift in the same day pays nothing")
	var empty_rec := {
		"player_uid": "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
		"player_name": "空包",
		"inventory": {},
		"npc_friendship": {},
		"npc_gifts_today": {},
		"active_quests": [],
	}
	(nm_gift.get("peers_by_id") as Dictionary)[8] = empty_rec
	nm_gift.call("_apply_player_action", 8, "gift", {"npc_id": "florist"})
	_assert_eq(int((empty_rec["npc_friendship"] as Dictionary).get("florist", 0)), 0,
		"An empty bag pays no friendship")
	nm_gift.call("_apply_player_action", 7, "gift", {"npc_id": "not_an_npc"})
	_assert_true(not (rec["npc_gifts_today"] as Dictionary).has("not_an_npc"),
		"An unknown npc id is ignored")
	nm_gift.set("mode", saved_mode)
	nm_gift.set("peers_by_id", saved_peers)
	nm_gift.set("_alive_peers", saved_alive)
	gs.auto_day_cycle = true
	_reset_ui_state()


func _test_fishing_input_guards() -> void:
	# The hint tells the player to reel with the left mouse button, but the
	# overlay's full-screen Root was mouse_filter=IGNORE: every click outside the
	# small centered panel fell through to the HUD below, and the hotbar buttons
	# have no modal guard, so a reel click ate food / switched the held seed in
	# the middle of a cast. The cast must own the mouse until it settles.
	var packed := load("res://scenes/ui/fishing_minigame.tscn") as PackedScene
	_assert_true(packed != null, "fishing minigame scene loads")
	if packed == null:
		return
	var saved_size := root.size
	var saved_lv: int = int(gs.skills.get("fishing", 0))
	var saved_luck: float = float(gs.daily_luck)
	gs.skills["fishing"] = 0
	gs.daily_luck = 0.0
	# Headless roots are 64x64, so GUI picking needs a real viewport size to test.
	root.size = Vector2i(1280, 720)
	var click := func(pos: Vector2) -> void:
		var motion := InputEventMouseMotion.new()
		motion.position = pos
		motion.global_position = pos
		Input.parse_input_event(motion)
		var down := InputEventMouseButton.new()
		down.button_index = MOUSE_BUTTON_LEFT
		down.pressed = true
		down.position = pos
		down.global_position = pos
		Input.parse_input_event(down)
		var up := InputEventMouseButton.new()
		up.button_index = MOUSE_BUTTON_LEFT
		up.pressed = false
		up.position = pos
		up.global_position = pos
		Input.parse_input_event(up)

	# Stand-in for a HUD hotbar button (layer 20, bottom of the screen, below the
	# layer-60 overlay and outside its panel).
	var hotbar := Button.new()
	hotbar.position = Vector2(80, 640)
	hotbar.size = Vector2(60, 60)
	root.add_child(hotbar)
	var presses: Array = [0]
	hotbar.pressed.connect(func() -> void: presses[0] += 1)
	await process_frame
	await process_frame
	click.call(Vector2(110, 670))
	await process_frame
	await process_frame
	_assert_eq(presses[0], 1, "The HUD button responds to a click while no cast is up")

	var mini := packed.instantiate()
	root.add_child(mini)
	await process_frame
	mini.set_process(false)
	var emissions: Array = []
	mini.connect("finished", func(success: bool, _fid: String, perfect: bool) -> void:
		emissions.append([success, perfect])
	)
	mini.call("start", "fish", "鲜鱼", 0.5)
	await process_frame
	click.call(Vector2(110, 670))
	await process_frame
	await process_frame
	_assert_eq(presses[0], 1, "A reel click during a cast does not press the HUD underneath")
	_assert_true(Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) == false, "The reel click is still delivered as input")

	# Both reel inputs must still work while the overlay owns the mouse.
	var bar_y: float = float(mini.get("_bar_y"))
	Input.action_press("ui_accept")
	mini.call("_process", 0.1)
	Input.action_release("ui_accept")
	_assert_true(float(mini.get("_bar_y")) < bar_y, "Holding the reel action (pad A / Space) raises the rod")
	bar_y = float(mini.get("_bar_y"))
	var hold := InputEventMouseButton.new()
	hold.button_index = MOUSE_BUTTON_LEFT
	hold.pressed = true
	hold.position = Vector2(110, 670)
	hold.global_position = hold.position
	Input.parse_input_event(hold)
	await process_frame
	mini.call("_process", 0.1)
	_assert_true(float(mini.get("_bar_y")) < bar_y, "Holding the mouse button still raises the rod")
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = Vector2(110, 670)
	release.global_position = release.position
	Input.parse_input_event(release)
	await process_frame

	# Esc must settle the cast exactly once and hand the mouse back to the HUD.
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.physical_keycode = KEY_ESCAPE
	esc.pressed = true
	Input.parse_input_event(esc)
	await process_frame
	await process_frame
	_assert_eq(emissions.size(), 1, "Esc settles the cast exactly once")
	_assert_true(not bool(gs.has_open_modal()), "Esc releases the cast modal")
	var esc_up := InputEventKey.new()
	esc_up.keycode = KEY_ESCAPE
	esc_up.physical_keycode = KEY_ESCAPE
	esc_up.pressed = false
	Input.parse_input_event(esc_up)
	await process_frame
	await process_frame
	click.call(Vector2(110, 670))
	await process_frame
	await process_frame
	_assert_eq(presses[0], 2, "The HUD button is clickable again once the cast is over")

	hotbar.queue_free()
	gs.skills["fishing"] = saved_lv
	gs.daily_luck = saved_luck
	root.size = saved_size
	await process_frame
	_reset_ui_state()


func _test_hotbar_access_guards() -> void:
	# HUD hotbar slots are plain buttons, so player.gd's control-block list never
	# saw their clicks: while the MP chatbox owned a modal, a slot click still ate
	# a food item even though keys and movement were frozen for that same modal.
	_reset_ui_state()
	var nm_hb := root.get_node("NetworkManager")
	nm_hb.call("disconnect_from_server")
	gs.reset_new_game("快捷栏模态守卫", "boy")
	gs.energy = 40.0
	gs.add_item("fried_egg", 3)
	gs.set_hotbar_slot(0, "fried_egg")
	gs.set_hotbar_slot(1, "")
	nm_hb.set("mode", 1) # NetworkManager.NetMode.CLIENT: builds the chatbox
	var hud_hb := (load("res://scenes/ui/hud.tscn") as PackedScene).instantiate()
	root.add_child(hud_hb)
	await process_frame
	var row_hb := hud_hb.get_node("Root/ActionRow/HotbarRow")
	var egg_slot := row_hb.get_node("HotbarSlot_0") as Button

	# 1. The chatbox owns a modal, so its frozen world must not eat on a click.
	hud_hb.call("_open_mp_chat_input")
	await process_frame
	_assert_true(gs.has_open_modal(), "The chatbox owns a modal while typing")
	egg_slot.emit_signal("pressed")
	await process_frame
	_assert_eq(gs.get_item_count("fried_egg"), 3, "A hotbar click behind the open chatbox consumes nothing")
	_assert_eq(int(round(gs.energy)), 40, "A blocked hotbar click restores no energy")

	# 2. Dragging one HUD hotbar slot onto another is inert behind the overlay too.
	gs.set_hotbar_slot(1, "wood")
	row_hb.get_node("HotbarSlot_1").call("_drop_data", Vector2.ZERO,
		{"kind": "hotbar", "index": 0, "item_id": "fried_egg"})
	_assert_eq(gs.get_hotbar_id(0), "fried_egg", "A hotbar drag behind the chatbox does not reorder the bar")
	_assert_eq(gs.get_hotbar_id(1), "wood", "A blocked hotbar drag leaves the target slot intact")

	# 3. Closing the overlay hands the bar back: the same click eats exactly one.
	hud_hb.call("_close_mp_chat_input")
	await process_frame
	_assert_true(not gs.has_open_modal(), "Closing the chatbox releases its modal")
	egg_slot.emit_signal("pressed")
	await process_frame
	_assert_eq(gs.get_item_count("fried_egg"), 2, "The hotbar works again once no overlay owns the mouse")
	_assert_eq(int(round(gs.energy)), 100, "The unblocked click restores energy like a normal eat")

	# 4. A dialogue's hidden bar stays inert as well (same guard, same reason).
	gs.add_item("fried_egg", 1)
	gs.energy = 40.0
	dm.set("is_active", true)
	dm.dialogue_started.emit("hotbar_guard_story")
	await process_frame
	_assert_true(dm.is_active and not row_hb.get_parent().visible, "A dialogue hides the action row")
	egg_slot.emit_signal("pressed")
	await process_frame
	_assert_eq(gs.get_item_count("fried_egg"), 3, "A hotbar press during a dialogue consumes nothing")
	dm.set("is_active", false)
	dm.dialogue_finished.emit("hotbar_guard_story")
	await process_frame

	gs.set_hotbar_slot(0, "")
	gs.set_hotbar_slot(1, "")
	gs.inventory.erase("fried_egg")
	hud_hb.free()
	await process_frame
	nm_hb.call("disconnect_from_server")
	_reset_ui_state()


func _test_pause_overlay_entries_guards() -> void:
	# The HUD's 委托 / 行囊 buttons are mouse-only and their hotkeys (J / B) are
	# keyboard-only, so a gamepad player could open the pause menu (Start) and
	# nothing else: the backpack and the quest journal were unreachable. The
	# pause menu now carries both entries and hands focus to them.
	var saved_size := root.size
	root.size = Vector2i(1280, 720)
	var joy := func(button_index: int) -> void:
		var down := InputEventJoypadButton.new()
		down.button_index = button_index
		down.pressed = true
		down.device = 0
		Input.parse_input_event(down)
		var up := InputEventJoypadButton.new()
		up.button_index = button_index
		up.pressed = false
		up.device = 0
		Input.parse_input_event(up)

	_reset_ui_state()
	gs.reset_new_game("暂停入口", "boy", "spring", "sunny")
	gs.set_flag("intro_seen", true)
	dm.force_close()
	var world := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(world)
	await process_frame
	await process_frame
	if dm.is_active:
		dm.force_close()
		await process_frame
	var pause: Node = null
	for c in world.get_children():
		if c.has_method("toggle_menu"):
			pause = c
	_assert_true(pause != null, "The world builds a pause menu")
	if pause == null:
		world.queue_free()
		root.size = saved_size
		return
	pause.call("open_menu")
	await process_frame
	_assert_true(paused, "The pause menu freezes the world in single player")
	_assert_true((root.gui_get_focus_owner() as Node).name == "ResumeButton",
		"The pause menu opens with focus on 继续游玩")
	joy.call(JOY_BUTTON_DPAD_DOWN)
	await process_frame
	_assert_eq((root.gui_get_focus_owner() as Node).name, "BagButton",
		"D-pad down reaches the bag entry a gamepad can press")
	joy.call(JOY_BUTTON_A)
	await process_frame
	await process_frame
	var bag: Node = null
	for c in world.get_children():
		if c.has_method("toggle_modal"):
			bag = c
	_assert_true(bag != null and bool(bag.get("visible")), "Joypad A on 行囊 opens the backpack")
	_assert_true(not bool(pause.get("visible")), "The pause menu closes before the bag opens")
	if bag != null and bool(bag.get("visible")):
		bag.call("close_modal")
	await process_frame

	pause.call("open_menu")
	await process_frame
	joy.call(JOY_BUTTON_DPAD_DOWN)
	await process_frame
	joy.call(JOY_BUTTON_DPAD_DOWN)
	await process_frame
	_assert_eq((root.gui_get_focus_owner() as Node).name, "JournalButton",
		"The next row is the quest journal entry")
	joy.call(JOY_BUTTON_A)
	await process_frame
	await process_frame
	var board: Node = null
	for c in world.get_children():
		if c.has_method("open_board"):
			board = c
	_assert_true(board != null, "Joypad A on 委托 opens the journal")
	if board != null:
		_assert_eq(str(board.get("_mode")), "journal",
			"The pause menu opens the read-only journal, not the market board")
		board.call("_close")
	await process_frame
	_assert_true(not bool(pause.get("visible")), "The pause menu stays closed after the journal opens")

	# Two extra rows must not push the status line out of the panel art.
	pause.call("open_menu")
	await process_frame
	var pm_vbox := pause.get_node("Root/CenterPanel/Margin/VBox") as VBoxContainer
	var pm_panel := pause.get_node("Root/CenterPanel") as Control
	var worst_bottom := -INF
	for child in pm_vbox.get_children():
		if child is Control and (child as Control).visible:
			worst_bottom = maxf(worst_bottom, (child as Control).get_global_rect().end.y)
	_assert_true(worst_bottom <= pm_panel.get_global_rect().end.y + 0.5,
		"Pause menu content stays inside the panel (bottom=%.1f panel=%.1f)" % [worst_bottom, pm_panel.get_global_rect().end.y])
	pause.call("close_menu")
	await process_frame
	world.queue_free()
	await process_frame
	root.size = saved_size
	_reset_ui_state()


func _test_panel_scroll_focus_guards() -> void:
	# Once the shop/elevator rows became focusable, a list taller than its
	# ScrollContainer dead-ended the D-pad at the last visible row: Godot's
	# automatic focus neighbours skip the clipped children, so the floors below
	# the fold (and every seed/recipe past the fold) were unreachable. With
	# follow_focus the scroll follows the cursor and the chain continues.
	var saved_size := root.size
	root.size = Vector2i(1280, 720)
	var joy := func(button_index: int) -> void:
		var down := InputEventJoypadButton.new()
		down.button_index = button_index
		down.pressed = true
		down.device = 0
		Input.parse_input_event(down)
		var up := InputEventJoypadButton.new()
		up.button_index = button_index
		up.pressed = false
		up.device = 0
		Input.parse_input_event(up)

	_reset_ui_state()
	gs.reset_new_game("滚动焦点", "boy", "spring", "sunny")
	gs.mine_deepest = 999
	var elevator := (load("res://scenes/ui/mine_elevator_ui.tscn") as PackedScene).instantiate()
	root.add_child(elevator)
	await process_frame
	elevator.call("open_shop")
	await process_frame
	await process_frame
	var elev_scroll := elevator.get_node("Root/Panel/Margin/VBox/Scroll") as ScrollContainer
	_assert_true(elev_scroll.follow_focus, "The elevator scroll follows the focus cursor")
	_assert_true(elev_scroll.get_child(0).size.y > elev_scroll.size.y + 1.0,
		"The 999-floor list really overflows the elevator viewport")
	var first_owner := root.gui_get_focus_owner()
	_assert_true(first_owner != null and elevator.is_ancestor_of(first_owner),
		"The elevator focuses its first floor")
	for _i in range(240):
		joy.call(JOY_BUTTON_DPAD_DOWN)
		await process_frame
	_assert_true(elev_scroll.scroll_vertical > 0, "D-pad navigation scrolls the floor list into view")
	var last_owner := root.gui_get_focus_owner() as Button
	_assert_true(last_owner != null and last_owner.text == "第 999 层",
		"The D-pad reaches the deepest floor instead of stopping at the fold (got: %s)" % (last_owner.text if last_owner != null else "null"))
	elevator.call("_close")
	await process_frame

	# Every panel that builds focusable rows inside a ScrollContainer must carry
	# the same property, or its list dead-ends at the fold.
	var scroll_paths := {
		"res://scenes/ui/seed_shop.tscn": "Root/Panel/Margin/VBox/Scroll",
		"res://scenes/ui/cooking_pot.tscn": "Root/Panel/Margin/VBox/Scroll",
		"res://scenes/ui/crafting_menu.tscn": "Root/Panel/Margin/VBox/Scroll",
		"res://scenes/ui/community_center.tscn": "Root/Panel/Margin/VBox/Scroll",
	}
	for scene_path in scroll_paths.keys():
		var panel := (load(str(scene_path)) as PackedScene).instantiate()
		root.add_child(panel)
		await process_frame
		var scroll := panel.get_node_or_null(str(scroll_paths[scene_path])) as ScrollContainer
		_assert_true(scroll != null and scroll.follow_focus,
			"%s follows the focus cursor" % str(scene_path).get_file())
		panel.queue_free()
		await process_frame
	root.size = saved_size
	_reset_ui_state()


func _test_tool_visual_guards() -> void:
	_reset_ui_state()
	gs.reset_new_game("持械视觉测试", "girl", "spring", "sunny")
	var tv_world := Node2D.new()
	root.add_child(tv_world)
	var tv_player := (load("res://scenes/entities/player.tscn") as PackedScene).instantiate() as CharacterBody2D
	tv_world.add_child(tv_player)
	await process_frame
	await physics_frame
	var tv_held := tv_player.get_node("HeldToolSprite") as Sprite2D
	var tv_burst := tv_player.get_node("ActionBurstSprite") as AnimatedSprite2D
	_assert_true(tv_held != null and tv_held.visible, "Held tool is visible at rest")

	# Sunnyside action bursts replace the body sprite; the held tool must stay
	# hidden with the body instead of being re-shown by the per-frame pose sync.
	gs.player_outfit_style = "sunnyside"
	gs.unlock_tool("axe")
	gs.set_active_tool("axe")
	tv_player.call("release_action_lock")
	await process_frame
	tv_player.call("play_tool_action", "axe", 0.6)
	_assert_true(tv_burst.visible and not tv_held.visible, "Burst action hides the held tool at start")
	await physics_frame
	await physics_frame
	_assert_true(not tv_held.visible, "Held tool stays hidden while the burst animation plays")
	var tv_frames := 0
	while tv_burst.visible and tv_frames < 240:
		await physics_frame
		tv_frames += 1
	_assert_true(not tv_burst.visible and tv_player.sprite.visible, "Burst animation ends and restores the body sprite")
	_assert_true(tv_held != null and tv_held.visible, "Held tool returns after the burst animation ends")
	_assert_true(is_equal_approx(tv_held.scale.x, 0.45) and tv_held.z_index == 1, "Held tool returns with its rest pose, not a swing/stale pose")

	# Classic (non-burst) swing must keep the tool in hand and settle back.
	gs.player_outfit_style = "classic"
	tv_player.call("_refresh_held_tool")
	tv_player.call("play_tool_action", "axe", 0.36)
	await physics_frame
	_assert_true(tv_held.visible, "Classic swing keeps the held tool visible")
	_assert_true(tv_burst.visible and tv_burst.sprite_frames.get_frame_count("default") == 8,
		"Classic swings now animate the body along with the held tool")
	await create_timer(0.5).timeout
	_assert_true(tv_held.visible and not bool(tv_player.get("_is_swinging_tool")), "Classic swing settles back to the rest pose")

	# Seat / boat transitions keep the tool stowed, and restore it on exit.
	tv_player.call("enter_boat", Rect2(-500.0, -500.0, 1000.0, 1000.0))
	await physics_frame
	_assert_true(not tv_held.visible, "Held tool is hidden while boating")
	tv_player.call("exit_boat", Vector2.ZERO)
	await physics_frame
	_assert_true(tv_held.visible, "Held tool returns after leaving the boat")
	tv_world.queue_free()
	await process_frame
	_reset_ui_state()


func _test_day_flow_guards() -> void:
	_reset_ui_state()
	var nm := root.get_node("NetworkManager")
	var rep_d := {"items": [], "total": 0, "count": 0, "slept": true, "pass_out": false, "gold_lost": 0}
	var dsum_scene := load("res://scenes/ui/day_summary.tscn") as PackedScene
	var yard_scene := load("res://scenes/world/cottage_yard.tscn") as PackedScene
	var date_d: String = gs.get_date_text()
	var week_d: String = gs.get_weekday_name()

	# A day change in a headless run must not freeze the clock behind a report nobody can see.
	var yard := yard_scene.instantiate()
	root.add_child(yard)
	await process_frame
	yard.call("_on_day_started", rep_d)
	_assert_true(not paused and yard.get("_day_summary") == null,
		"Headless day start spawns no report and leaves the clock running")

	# The report lives inside the world: tearing the world down must release its pause.
	var rep := dsum_scene.instantiate()
	yard.add_child(rep)
	rep.call("show_report", rep_d, date_d, week_d)
	_assert_true(paused, "Morning report pauses the world it opened over")
	yard.queue_free()
	await process_frame
	_assert_true(not paused, "World teardown frees the report and releases the pause")

	# MP keeps the clock out of it: the modal key is the only lock, and it must not outlive the world.
	nm.set("mode", 1) # NetworkManager.NetMode.CLIENT
	gs.clear_open_modals()
	var mp_world := yard_scene.instantiate()
	root.add_child(mp_world)
	await process_frame
	var mp_rep := dsum_scene.instantiate()
	mp_world.add_child(mp_rep)
	mp_rep.call("show_report", rep_d, date_d, week_d)
	_assert_true(gs.has_open_modal() and not paused, "MP report claims a modal key instead of pausing")
	mp_world.queue_free()
	await process_frame
	_assert_true(not gs.has_open_modal(), "MP world teardown clears the report modal key")
	nm.set("mode", 0)

	# A report opening over a pause it does not own must not release it on close.
	paused = true
	var foreign := dsum_scene.instantiate()
	root.add_child(foreign)
	foreign.call("show_report", rep_d, date_d, week_d)
	foreign.call("_close")
	_assert_true(paused, "Report keeps a pause owned by another overlay")
	paused = false
	_reset_ui_state()
	await process_frame


func _test_chest_forage_guards() -> void:
	_reset_ui_state()
	gs.reset_new_game("宝箱采集守卫", "boy", "spring")
	gs.energy = 200.0
	var nm := root.get_node("NetworkManager")
	nm.call("disconnect_from_server")

	# A forage node pays once per cooldown, and the cooldown it arms is the one
	# its prompt advertises: three presses in one window used to be one reward but
	# the node came back early whenever a branch armed a fallback instead.
	var bush := (load("res://scenes/entities/gatherable_node.tscn") as PackedScene).instantiate()
	bush.set("kind", "forage")
	bush.set("variant", "mushroom_blue_01")
	bush.set("node_id", "verify_forage_bush")
	bush.set("reward_item", "mushroom_blue")
	bush.set("cooldown_sec", 35.0)
	root.add_child(bush)
	await process_frame
	var mush0: int = gs.get_item_count("mushroom_blue")
	bush.call("interact", null)
	bush.call("interact", null)
	bush.call("apply_tool_hit", null, "harvest")
	_assert_eq(gs.get_item_count("mushroom_blue"), mush0 + 1, "Three presses inside one cooldown gather one mushroom")
	_assert_true(is_equal_approx(gs.get_gather_cooldown("verify_forage_bush"), 35.0), "The forage node arms the 35s its prompt claims")
	gs.tick_gatherables(34.0)
	_assert_true(bool(bush.call("is_on_cooldown")), "A forage node still rests one second before its cooldown ends")
	_assert_eq(str(bush.call("get_interaction_prompt")).find("恢复") >= 0, true, "The resting forage node says 恢复中")
	gs.tick_gatherables(2.0)
	_assert_true(not bool(bush.call("is_on_cooldown")), "The forage node is ready once the cooldown ends")
	bush.queue_free()
	await process_frame

	# A chest pays once and the opened flag survives a scene reload: a fresh
	# instance of the same chest must not hand out the reward again.
	var chest_gem0: int = gs.get_item_count("crystal_gem")
	var chest_coin0: int = gs.coins
	var chest := (load("res://scenes/entities/gatherable_node.tscn") as PackedScene).instantiate()
	chest.set("kind", "chest")
	chest.set("variant", "water_chest")
	chest.set("node_id", "verify_chest_reload")
	chest.set("reward_item", "crystal_gem")
	chest.set("reward_amount", 1)
	chest.set("cooldown_sec", 0.0)
	root.add_child(chest)
	await process_frame
	chest.call("interact", null)
	chest.call("interact", null)
	chest.call("apply_tool_hit", null, "harvest")
	_assert_eq(gs.get_item_count("crystal_gem"), chest_gem0 + 1, "Three presses on one chest pay one gem")
	_assert_eq(gs.coins, chest_coin0 + 25, "Three presses on one chest pay 25 coins once")
	chest.queue_free()
	await process_frame
	var reloaded := (load("res://scenes/entities/gatherable_node.tscn") as PackedScene).instantiate()
	reloaded.set("kind", "chest")
	reloaded.set("variant", "water_chest")
	reloaded.set("node_id", "verify_chest_reload")
	reloaded.set("reward_item", "crystal_gem")
	reloaded.set("reward_amount", 1)
	reloaded.set("cooldown_sec", 0.0)
	root.add_child(reloaded)
	await process_frame
	var gem_after_reload: int = gs.get_item_count("crystal_gem")
	reloaded.call("interact", null)
	_assert_eq(gs.get_item_count("crystal_gem"), gem_after_reload, "A reloaded already-opened chest pays nothing")
	_assert_true(str(reloaded.call("get_interaction_prompt")).contains("已开启"), "A reloaded opened chest says 已开启")
	reloaded.queue_free()
	await process_frame

	# Online, the server owns the rock: the client used to add the stone itself
	# before the answer, so a rock a peer broke first still appeared in the bag
	# (and its "+2" toast fired) until the next delta erased it.
	nm.set("mode", 1) # NetworkManager.NetMode.CLIENT: no welcome yet, so the RPC is a no-op
	var rock0: int = gs.get_item_count("rock")
	var online_rock := (load("res://scenes/entities/gatherable_node.tscn") as PackedScene).instantiate()
	online_rock.set("kind", "boulder")
	online_rock.set("variant", "boulder_med")
	online_rock.set("node_id", "verify_online_rock")
	online_rock.set("reward_item", "rock")
	online_rock.set("reward_amount", 2)
	online_rock.set("cooldown_sec", 45.0)
	root.add_child(online_rock)
	await process_frame
	for _i in range(3):
		online_rock.call("interact", null)
	_assert_eq(gs.get_item_count("rock"), rock0, "An online boulder banks no stone before the server answers")
	_assert_true(gs.get_gather_cooldown("verify_online_rock") > 0.0, "An online boulder still arms its cooldown locally")
	online_rock.queue_free()
	await process_frame
	var online_vein := (load("res://scenes/entities/gatherable_node.tscn") as PackedScene).instantiate()
	online_vein.set("kind", "ore")
	online_vein.set("variant", "stone")
	online_vein.set("node_id", "verify_online_vein")
	online_vein.set("reward_item", "rock")
	online_vein.set("reward_amount", 2)
	online_vein.set("cooldown_sec", 50.0)
	root.add_child(online_vein)
	await process_frame
	for _i in range(3):
		online_vein.call("interact", null)
	_assert_eq(gs.get_item_count("rock"), rock0, "An online vein banks no ore before the server answers")
	online_vein.queue_free()
	await process_frame
	nm.set("mode", 0)
	nm.call("disconnect_from_server")

	# Single player is still its own authority: the guard must not remove the payout.
	gs.tick_gatherables(9999.0)
	var solo0: int = gs.get_item_count("rock")
	var solo_rock := (load("res://scenes/entities/gatherable_node.tscn") as PackedScene).instantiate()
	solo_rock.set("kind", "boulder")
	solo_rock.set("variant", "boulder_med")
	solo_rock.set("node_id", "verify_solo_rock")
	solo_rock.set("reward_item", "rock")
	solo_rock.set("reward_amount", 2)
	solo_rock.set("cooldown_sec", 45.0)
	root.add_child(solo_rock)
	await process_frame
	for _i in range(3):
		solo_rock.call("interact", null)
	_assert_eq(gs.get_item_count("rock"), solo0 + 2, "A solo boulder still pays 2 stone for one press")
	solo_rock.queue_free()
	await process_frame
	_reset_ui_state()


func _test_slime_mine_combat_guards() -> void:
	_reset_ui_state()
	gs.reset_new_game("史莱姆防线", "boy", "spring")
	gs.gather_cooldowns.clear()
	gs.mine_ladders.clear()
	var mine_scene := load("res://scenes/world/mine.tscn") as PackedScene

	# 1. A slime killed today must stay dead: the floor's rocks are once-per-day,
	# and a respawning slime paid rock + coins + combat XP on every re-entry.
	gs.enter_mine_floor(1)
	var farm := mine_scene.instantiate()
	root.add_child(farm)
	await process_frame
	await physics_frame
	var w: int = farm.get("map_width_tiles")
	var h: int = farm.get("map_height_tiles")
	var slimes: Array[Node] = []
	var rock_positions: Dictionary = {}
	for child in farm.get_node("YSortRoot").get_children():
		if str(child.name).begins_with("Slime_"):
			slimes.append(child)
			var sp := (child as Node2D).global_position
			_assert_true(
				sp.x > 8.0 and sp.y > 8.0 and sp.x < w * 16.0 - 8.0 and sp.y < h * 16.0 - 8.0,
				"A slime spawns inside the mine chamber, not in the wall/void (%s)" % str(sp)
			)
		elif str(child.name).begins_with("MineRock_"):
			rock_positions[str(child.name)] = (child as Node2D).position
	_assert_true(slimes.size() >= 1, "Floor 1 spawns a slime")
	var coins0 := int(gs.coins)
	var rocks0 := int(gs.get_item_count("rock"))
	var xp0 := int(gs.get_skill_xp("combat"))
	for s in slimes:
		s.set("hp", 1)
		s.call("take_damage", 9999)
	await process_frame
	var slime_n := slimes.size()
	_assert_eq(int(gs.coins) - coins0, 2 * slime_n, "Each slime kill pays its coins once")
	_assert_eq(int(gs.get_item_count("rock")) - rocks0, 1 * slime_n, "Each slime kill pays its rock once")
	_assert_eq(int(gs.get_skill_xp("combat")) - xp0, 5 * slime_n, "Each slime kill pays its combat XP once")
	farm.queue_free()
	await process_frame

	gs.enter_mine_floor(1)
	var reentry := mine_scene.instantiate()
	root.add_child(reentry)
	await process_frame
	var relive := 0
	var shifted: Array[String] = []
	for child in reentry.get_node("YSortRoot").get_children():
		if str(child.name).begins_with("Slime_"):
			relive += 1
		elif str(child.name).begins_with("MineRock_"):
			var key := str(child.name)
			if not rock_positions.has(key) or (child as Node2D).position.distance_to(rock_positions[key]) > 0.5:
				shifted.append(key)
	var coins1 := int(gs.coins)
	_assert_eq(relive, 0, "A floor's killed slimes do not respawn on re-entry")
	_assert_eq(coins1, coins0 + 2 * slime_n, "Re-entering the mine pays no extra slime coins")
	_assert_eq(shifted.size(), 0, "Skipping a dead slime does not reshuffle the floor's rocks (%s)" % str(shifted))
	reentry.queue_free()
	await process_frame

	# 2. Combat guards: a dead slime pays once, and a modal/dialogue stops the
	# damage, not just the legs.
	gs.gather_cooldowns.clear()
	gs.mine_ladders.clear()
	gs.enter_mine_floor(2)
	var arena := mine_scene.instantiate()
	root.add_child(arena)
	await process_frame
	await physics_frame
	for child in arena.get_node("YSortRoot").get_children():
		if str(child.name).begins_with("Slime_"):
			child.queue_free()
	await process_frame
	var stub := _SlimeStubPlayer.new()
	stub.add_to_group("player")
	arena.get_node("YSortRoot").add_child(stub)
	var test_slime := (load("res://scenes/entities/slime.tscn") as PackedScene).instantiate() as CharacterBody2D
	arena.get_node("YSortRoot").add_child(test_slime)
	await physics_frame
	test_slime.set("hp", 9999)
	test_slime.set("max_hp", 9999)
	stub.global_position = Vector2(200, 140)
	test_slime.global_position = Vector2(212, 140)
	test_slime.set("_attack_cooldown", 0.0)
	gs.set_modal_open("verify_slime_mine_modal", true)
	var modal_base := stub.hits
	for _i in range(90):
		await physics_frame
	var modal_hits := stub.hits - modal_base
	gs.set_modal_open("verify_slime_mine_modal", false)
	_assert_eq(modal_hits, 0, "An open modal stops slime damage, not only its movement")

	dm.set("is_active", true)
	var dm_base := stub.hits
	for _i in range(60):
		await physics_frame
	var dm_hits := stub.hits - dm_base
	dm.set("is_active", false)
	_assert_eq(dm_hits, 0, "An active dialogue stops slime damage")
	_assert_true(float(test_slime.get("_attack_cooldown")) >= 0.49, "A frozen slime keeps a recovery timer")

	var coins_before_kill := int(gs.coins)
	test_slime.set("hp", 1)
	test_slime.call("take_damage", 9999)
	if is_instance_valid(test_slime):
		test_slime.call("take_damage", 9999)
	await process_frame
	_assert_eq(int(gs.coins) - coins_before_kill, 2, "A slime killed twice pays its loot once")
	arena.queue_free()
	await process_frame
	gs.gather_cooldowns.clear()
	gs.mine_ladders.clear()
	_reset_ui_state()


func _test_audio_settings_guards() -> void:
	var settings_path := "user://verify_test_audio_guards.json"
	var abs_settings := ProjectSettings.globalize_path(settings_path)
	var bgm_idx := AudioServer.get_bus_index("BGM")
	var master_idx := 0
	var prev_bgm := float(am.bgm_volume)
	var prev_sfx := float(am.sfx_volume)
	var prev_muted := bool(am.muted)

	# 1) Truncated settings file: keep live values, never reset/crash, and stay
	#    able to overwrite the corrupt bytes afterwards.
	am.set_bgm_volume(0.42, false)
	am.set_sfx_volume(0.43, false)
	am.set_muted(false, false)
	var f := FileAccess.open(settings_path, FileAccess.WRITE)
	f.store_string("{\"bgm_volume\": 0.4, \"sfx_vol")
	f.close()
	_assert_true(not bool(am.load_settings(settings_path)), "truncated audio settings report failure")
	_assert_true(is_equal_approx(float(am.bgm_volume), 0.42) and is_equal_approx(float(am.sfx_volume), 0.43),
		"truncated audio settings keep the live volumes")
	_assert_true(bool(am.save_settings(settings_path)), "audio settings recover over a corrupt file")

	# 2) Partial file: present keys win, absent keys keep their values.
	am.set_muted(true, false)
	f = FileAccess.open(settings_path, FileAccess.WRITE)
	f.store_string("{\"bgm_volume\": 0.25}")
	f.close()
	_assert_true(bool(am.load_settings(settings_path)), "partial audio settings still load")
	_assert_eq(int(round(float(am.bgm_volume) * 100.0)), 25, "partial audio settings apply the present key")
	_assert_true(is_equal_approx(float(am.sfx_volume), 0.43) and bool(am.muted),
		"partial audio settings keep the missing keys")

	# 3) 0% volume is a per-bus mute, global mute is Master-only, and raising a
	#    silenced slider restores its level (works with nothing playing).
	am.set_muted(false, false)
	am.set_bgm_volume(0.0, false)
	_assert_true(AudioServer.is_bus_mute(bgm_idx), "BGM volume 0 mutes the BGM bus")
	_assert_true(not AudioServer.is_bus_mute(master_idx), "volume 0 is not the global mute")
	am.set_muted(true, false)
	_assert_true(AudioServer.is_bus_mute(master_idx), "global mute mutes Master")
	am.set_muted(false, false)
	_assert_true(AudioServer.is_bus_mute(bgm_idx) and not AudioServer.is_bus_mute(master_idx),
		"unmuting globally keeps the silent BGM slider silenced")
	am.set_bgm_volume(0.5, false)
	_assert_true(not AudioServer.is_bus_mute(bgm_idx) and absf(AudioServer.get_bus_volume_db(bgm_idx) + 6.02) < 0.2,
		"raising a 0% BGM slider unmutes and restores its level")

	# 4) Re-applying the same scene (every map load does) never rewinds the BGM.
	gs.set_season("spring", false)
	gs.set_weather("sunny", false)
	am.stop_all()
	am.set_scene_audio("stream_valley")
	await create_timer(0.9).timeout
	var bgm_a := am.get_node("BGMPlayerA") as AudioStreamPlayer
	var bgm_b := am.get_node("BGMPlayerB") as AudioStreamPlayer
	var meadow: AudioStreamPlayer = bgm_a if bgm_a.playing else bgm_b
	var pos_before := meadow.get_playback_position()
	for i in range(10):
		am.set_scene_audio("stream_valley")
		await create_timer(0.05).timeout
	_assert_true(meadow.playing and meadow.get_playback_position() > pos_before,
		"re-applying the same scene never restarts the BGM (%.2f -> %.2f)" % [pos_before, meadow.get_playback_position()])

	# 5) Moving indoors stops the outdoor bed instead of leaving it playing.
	var water := am.get_node("AmbientWater") as AudioStreamPlayer
	am.set_scene_audio("mine")
	await create_timer(0.9).timeout
	_assert_true(not water.playing, "the outdoor water bed stops in the mine")
	_assert_eq(am.get_current_bgm_id(), "mine", "the mine switches BGM")

	# 6) A full SFX pool steals its oldest voice for the new sound, keeping the
	#    remaining voices alive instead of dropping everything.
	var pool: Array = am.get("_sfx_pool")
	for pl in pool:
		(pl as AudioStreamPlayer).stop()
	for i in range(pool.size()):
		am.play_sfx("thunder_rumble", 1.0, 1.0)
		await create_timer(0.02).timeout
	am.play_sfx("ui_click", 1.0, 1.0)
	await process_frame
	var click_idx := -1
	var rumble_left := 0
	for i in range(pool.size()):
		var pl := pool[i] as AudioStreamPlayer
		# Streams stay assigned after a short clip finishes, and a headless frame
		# can outlast the click: check the slot's assignment, not `playing`.
		if pl.stream != null and pl.stream.resource_path.ends_with("sfx_ui_click.wav"):
			click_idx = i
		elif pl.stream != null and pl.stream.resource_path.ends_with("sfx_thunder_rumble.wav"):
			rumble_left += 1
	_assert_eq(click_idx, 0, "an exhausted SFX pool steals the oldest voice for the new sound")
	_assert_eq(rumble_left, pool.size() - 1, "an exhausted SFX pool keeps every other voice playing")

	for pl in pool:
		(pl as AudioStreamPlayer).stop()
	am.stop_all()
	am.set_bgm_volume(prev_bgm, false)
	am.set_sfx_volume(prev_sfx, false)
	am.set_muted(prev_muted, false)
	DirAccess.remove_absolute(abs_settings)
	DirAccess.remove_absolute(abs_settings + ".tmp")
	_reset_ui_state()


func _test_hud_chat_clock_guards() -> void:
	_reset_ui_state()
	gs.reset_new_game("HUD聊天", "boy")
	gs.current_scene_id = "station_path"
	var nm_hud := root.get_node("NetworkManager")
	nm_hud.call("disconnect_from_server")
	nm_hud.set("mode", 1) # NetworkManager.NetMode.CLIENT

	var hud := (load("res://scenes/ui/hud.tscn") as PackedScene).instantiate()
	root.add_child(hud)
	await process_frame

	# 1. Chat log: the panel never closes, so the log is a rolling window.
	var chat_log := hud.get("_mp_chat_log") as RichTextLabel
	_assert_true(chat_log != null, "A client HUD builds the chat log")
	if chat_log != null:
		var cap := int((hud.get_script() as Script).get_script_constant_map().get("MP_CHAT_MAX_PARAGRAPHS", 40))
		_assert_true(cap > 0 and cap <= 60, "The chat window cap is a sane line count")
		for i in range(200):
			hud.call("_on_mp_chat_message", 2, "小明", "消息 %d" % i, "town")
		await process_frame
		_assert_true(chat_log.get_paragraph_count() <= cap, "Chat history stops growing once the window is full (cap=%d, paragraphs=%d)" % [cap, chat_log.get_paragraph_count()])
		var parsed := chat_log.get_parsed_text()
		_assert_true(parsed.contains("消息 199"), "The newest chat line stays in the log")
		_assert_true(not parsed.contains("消息 0"), "The oldest chat line falls off the window")

	# 2. Clock/date panel: a day roll refreshes the label instead of showing yesterday.
	var day_label := hud.get_node("Root/ClockPanel/MainRow/RightCol/TopStatusRow/ClockDayLabel") as Label
	var old_day := int(gs.current_day)
	gs.current_day = old_day + 1
	gs.date_changed.emit(int(gs.current_year), str(gs.current_season), int(gs.current_day))
	await process_frame
	var stamp := "%s %d日" % [gs.get_season_name().substr(0, 1), int(gs.current_day)]
	_assert_true(day_label.text.begins_with(stamp), "The clock day label follows a day roll")
	gs.current_day = old_day
	gs.date_changed.emit(int(gs.current_year), str(gs.current_season), old_day)
	await process_frame
	_assert_true(day_label.text.begins_with("%s %d日" % [gs.get_season_name().substr(0, 1), old_day]), "The clock day label follows a roll back")

	# 3. Online count: a peer leaving re-renders the player row.
	var player_label := hud.get_node("Root/TopLeftCard/Margin/VBox/PlayerLabel") as Label
	var old_count := int(nm_hud.get("online_player_count"))
	nm_hud.set("online_player_count", 4)
	nm_hud.online_count_changed.emit(4)
	await process_frame
	_assert_true(player_label.text.contains("在线 4 人"), "The online count label follows an online-count update")
	nm_hud.set("online_player_count", 2)
	nm_hud.online_count_changed.emit(2)
	await process_frame
	_assert_true(player_label.text.contains("在线 2 人"), "The online count label drops after a peer leaves")
	nm_hud.set("online_player_count", old_count)

	hud.free()
	await process_frame
	nm_hud.call("disconnect_from_server")
	nm_hud.set("mode", 0)
	_reset_ui_state()


func _test_scene_fade_guards() -> void:
	# A leave-to-title request that arrives while the title is already the live
	# scene must be a no-op: the old path faded to black, reloaded the title and
	# wiped whatever the player had open on it (lobby modal, typed address).
	_reset_ui_state()
	gs.set_flag("intro_seen", true)
	var scene_mgr := root.get_node("SceneManager")
	var fade := scene_mgr.get("_fade_rect") as ColorRect
	if current_scene != null:
		unload_current_scene()
		await process_frame

	scene_mgr.call("transition_to", "station_path")
	var guard := 0
	while bool(scene_mgr.get("is_transitioning")) and guard < 1200:
		await process_frame
		guard += 1
	_assert_true(not bool(scene_mgr.get("is_transitioning")), "The baseline map transition settles")

	scene_mgr.call("return_to_title")
	guard = 0
	while bool(scene_mgr.get("is_transitioning")) and guard < 2400:
		await process_frame
		guard += 1
	guard = 0
	while (current_scene == null or current_scene.scene_file_path != "res://scenes/ui/title_screen.tscn") and guard < 600:
		await process_frame
		guard += 1
	for _i in range(4):
		await process_frame
	var title_node := current_scene
	_assert_true(title_node != null and title_node.scene_file_path == "res://scenes/ui/title_screen.tscn", "The leave request brings the title screen up")

	# Two duplicate leave requests on the live title: no fade, no reload.
	scene_mgr.call("return_to_title")
	scene_mgr.call("return_to_title")
	await process_frame
	_assert_true(not bool(scene_mgr.get("is_transitioning")), "A leave request on the live title starts no transition")
	_assert_true(not bool(scene_mgr.get("_pending_title_return")), "A leave request on the live title arms no pending exit")
	await create_timer(0.6).timeout
	_assert_true(current_scene == title_node, "A leave request on the live title does not rebuild it")
	_assert_true(fade.color.a == 0.0, "A leave request on the live title leaves the fade transparent")
	_assert_eq(fade.mouse_filter, Control.MOUSE_FILTER_IGNORE, "A leave request on the live title does not block input")

	# A request issued mid map-fade is still honoured: the exit must not be lost.
	scene_mgr.call("transition_to", "stream_valley")
	await process_frame
	scene_mgr.call("return_to_title")
	guard = 0
	while bool(scene_mgr.get("is_transitioning")) and guard < 2400:
		await process_frame
		guard += 1
	guard = 0
	while (current_scene == null or current_scene.scene_file_path != "res://scenes/ui/title_screen.tscn") and guard < 600:
		await process_frame
		guard += 1
	for _i in range(4):
		await process_frame
	_assert_true(current_scene != null and current_scene.scene_file_path == "res://scenes/ui/title_screen.tscn", "A leave request issued mid map-fade still lands on the title")
	_assert_true(not bool(scene_mgr.get("is_transitioning")), "The mid-fade leave request settles")
	_assert_true(not bool(scene_mgr.get("_pending_title_return")), "The mid-fade leave request drains the pending flag")
	_assert_true(fade.color.a == 0.0, "The mid-fade leave request leaves the fade transparent")
	_assert_eq(fade.mouse_filter, Control.MOUSE_FILTER_IGNORE, "The mid-fade leave request does not leave the fade eating clicks")

	unload_current_scene()
	await process_frame
	await process_frame
	_assert_true(current_scene == null, "The fade guard probe leaves no live scene behind")
	_reset_ui_state()


func _test_companion_hooks_guards() -> void:
	_reset_ui_state()
	if bool(dm.get("is_active")):
		dm.call("_close_dialogue")
	var scene_mgr_comp := root.get_node("SceneManager")
	# A heart event is gated on hearts, not on the station greeting, so gifting her
	# at the station reaches two hearts before met_companion is set. The yard then
	# played companion_heart_2 with the speaker off screen and un-interactable.
	gs.reset_new_game("伙伴钩子", "boy", "spring")
	gs.set("auto_day_cycle", false)
	gs.set_flag("intro_seen", true)
	gs.npc_friendship["companion"] = gs.FRIENDSHIP_PER_HEART * 2
	gs.heart_events_seen.clear()
	scene_mgr_comp.set("is_transitioning", true)
	var yard := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard)
	await process_frame
	await process_frame
	scene_mgr_comp.set("is_transitioning", false)
	for _i in range(40):
		await process_frame
	var yard_comp := yard.get_node("YSortRoot/CompanionNPC")
	var yard_body := yard_comp.get_node("CollisionShape2D") as CollisionShape2D
	var yard_area := yard_comp.get_node("InteractArea") as Area2D
	_assert_true(not bool(gs.get_flag("met_companion", false)), "The yard case starts before the station greeting")
	_assert_eq(str(dm.get("_current_story_id")), "companion_heart_2", "The 2-heart event still opens on yard arrival")
	_assert_true((yard_comp as Node2D).visible, "The companion is on screen for her own heart event")
	_assert_true(not yard_body.disabled and yard_area.monitorable, "The heart scene's speaker is a real body and interact target")
	dm.force_close()
	for _i in range(3):
		await process_frame
	yard.queue_free()
	for _i in range(3):
		await process_frame

	# Negative control: one heart and no greeting still keeps her off the yard, and
	# interact must not start a story for an NPC that is not there.
	gs.reset_new_game("伙伴钩子", "boy", "spring")
	gs.set("auto_day_cycle", false)
	gs.npc_friendship["companion"] = gs.FRIENDSHIP_PER_HEART
	var absent := (load("res://scenes/entities/companion_npc.tscn") as PackedScene).instantiate()
	absent.set("location_role", "yard")
	absent.set("visible_when_met", true)
	root.add_child(absent)
	await process_frame
	var absent_area := absent.get_node("InteractArea") as Area2D
	var walker := Node2D.new()
	root.add_child(walker)
	absent.call("interact", walker)
	await process_frame
	_assert_true(not (absent as Node2D).visible and not absent_area.monitorable, "Below two hearts and unmet she is still absent from the yard")
	_assert_eq(str(dm.get("_current_story_id")), "", "An absent companion cannot open her greet story")
	walker.queue_free()
	absent.queue_free()
	await process_frame

	# Her gift hint belongs to the greet story she actually offers, not to the flag.
	gs.reset_new_game("伙伴钩子", "boy", "spring")
	gs.set("auto_day_cycle", false)
	gs.npc_friendship["companion"] = gs.FRIENDSHIP_PER_HEART * 2
	gs.add_item("wildflower", 1)
	var present := (load("res://scenes/entities/companion_npc.tscn") as PackedScene).instantiate()
	present.set("location_role", "yard")
	present.set("visible_when_met", true)
	root.add_child(present)
	await process_frame
	var present_marker := present.get_node("MarkerLabel") as Label
	_assert_true(present_marker.visible and present_marker.text == "♥", "The present companion advertises the flower the greet story wants")
	gs.consume_item("wildflower", 1)
	await process_frame
	_assert_true(not present_marker.visible, "The gift hint clears once the bag no longer backs the greet choice")
	present.queue_free()
	await process_frame

	# Unchanged guard: the station copy still leaves once the intro is done, and
	# keeps its quest bang while she is still waiting there.
	gs.reset_new_game("伙伴钩子", "boy", "spring")
	gs.set("auto_day_cycle", false)
	var station_comp := (load("res://scenes/entities/companion_npc.tscn") as PackedScene).instantiate()
	station_comp.set("hide_when_met", true)
	root.add_child(station_comp)
	await process_frame
	var station_marker := station_comp.get_node("MarkerLabel") as Label
	_assert_true((station_comp as Node2D).visible and station_marker.text == "!" and station_marker.visible, "The unmet station companion waits with her quest bang")
	gs.set_flag("met_companion", true)
	await process_frame
	_assert_true(not (station_comp as Node2D).visible and not station_marker.visible, "The met companion still leaves the platform")
	station_comp.queue_free()
	await process_frame
	gs.set("auto_day_cycle", true)
	_reset_ui_state()


func _test_fishing_payout_guards() -> void:
	# Online the server owns a catch. The client used to add the fish (and print
	# its own 垂钓上钩 toast) before the server answered, so a spot a peer took
	# first still showed a fish that vanished on the next inventory delta.
	_reset_ui_state()
	var nm_fish := root.get_node("NetworkManager")
	nm_fish.call("disconnect_from_server")
	gs.reset_new_game("钓鱼结算", "boy", "spring", "sunny")
	var paid_toasts: Array[String] = []
	var on_fish_toast := func(t: String) -> void: paid_toasts.append(t)
	gs.toast_requested.connect(on_fish_toast)

	nm_fish.set("mode", 1) # NetworkManager.NetMode.CLIENT
	nm_fish.set("client_welcome_received", false)
	var fish0 := int(gs.get_item_count("fish"))
	var spot_client := (load("res://scenes/entities/gatherable_node.tscn") as PackedScene).instantiate()
	spot_client.set("kind", "fish_spot")
	spot_client.set("variant", "fish_01")
	spot_client.set("node_id", "verify_fish_client")
	spot_client.set("reward_item", "fish")
	spot_client.set("cooldown_sec", 12.0)
	root.add_child(spot_client)
	await process_frame
	spot_client.call("_start_fishing_minigame", null, "verify_fish_client", "fish", 0.3)
	await process_frame
	var mini_client: Node = null
	for c in spot_client.get_children():
		if c is CanvasLayer and c.has_method("_finish"):
			mini_client = c
	_assert_true(mini_client != null, "The fishing overlay opens over the spot")
	if mini_client != null:
		mini_client.call("_finish", true, false)
	for _i in range(4):
		await process_frame
	_assert_eq(int(gs.get_item_count("fish")), fish0, "An online catch banks no fish before the server answers")
	var local_toast := false
	for t in paid_toasts:
		if str(t).contains("垂钓上钩"):
			local_toast = true
	_assert_true(not local_toast, "An online catch does not print a second local toast")
	spot_client.queue_free()
	await process_frame

	nm_fish.call("disconnect_from_server")
	paid_toasts.clear()
	var fish1 := int(gs.get_item_count("fish"))
	var spot_solo := (load("res://scenes/entities/gatherable_node.tscn") as PackedScene).instantiate()
	spot_solo.set("kind", "fish_spot")
	spot_solo.set("variant", "fish_01")
	spot_solo.set("node_id", "verify_fish_solo")
	spot_solo.set("reward_item", "fish")
	spot_solo.set("cooldown_sec", 12.0)
	root.add_child(spot_solo)
	await process_frame
	spot_solo.call("_start_fishing_minigame", null, "verify_fish_solo", "fish", 0.3)
	await process_frame
	var mini_solo: Node = null
	for c in spot_solo.get_children():
		if c is CanvasLayer and c.has_method("_finish"):
			mini_solo = c
	_assert_true(mini_solo != null, "The single-player fishing overlay opens")
	if mini_solo != null:
		mini_solo.call("_finish", true, false)
	for _i in range(4):
		await process_frame
	_assert_eq(int(gs.get_item_count("fish")), fish1 + 1, "A single-player catch still pays its fish")
	var solo_toast := false
	for t in paid_toasts:
		if str(t).contains("垂钓上钩"):
			solo_toast = true
	_assert_true(solo_toast, "A single-player catch still prints its toast")
	gs.toast_requested.disconnect(on_fish_toast)
	spot_solo.queue_free()
	await process_frame
	nm_fish.set("mode", 0)
	nm_fish.call("disconnect_from_server")
	_reset_ui_state()


func _test_gather_payout_guards() -> void:
	# Online the server pays every gather. The client used to bank forage/dig/
	# tree loot and its own toast first, so a node a peer took (or an RPC that
	# never left) showed loot that vanished on the next inventory delta.
	_reset_ui_state()
	var nm_g := root.get_node("NetworkManager")
	nm_g.call("disconnect_from_server")
	gs.reset_new_game("采集结算", "boy", "spring", "sunny")
	gs.energy = 400.0
	var gather_toasts: Array[String] = []
	var on_gather_toast := func(t: String) -> void: gather_toasts.append(t)
	gs.toast_requested.connect(on_gather_toast)
	nm_g.set("mode", 1) # NetworkManager.NetMode.CLIENT
	nm_g.set("client_welcome_received", false)

	var mush0 := int(gs.get_item_count("mushroom_blue"))
	var coins0 := int(gs.coins)
	var forage_node := (load("res://scenes/entities/gatherable_node.tscn") as PackedScene).instantiate()
	forage_node.set("kind", "forage")
	forage_node.set("variant", "bush_01")
	forage_node.set("node_id", "verify_gather_forage")
	forage_node.set("reward_item", "mushroom_blue")
	forage_node.set("cooldown_sec", 35.0)
	root.add_child(forage_node)
	await process_frame
	forage_node.call("interact", null)
	for _i in range(3):
		await process_frame
	_assert_eq(int(gs.get_item_count("mushroom_blue")), mush0, "An online forage banks no mushroom before the server answers")
	_assert_eq(int(gs.coins), coins0, "An online forage changes no coins")
	_assert_true(gather_toasts.is_empty(), "An online forage prints no local payout toast")
	forage_node.queue_free()

	gather_toasts.clear()
	coins0 = int(gs.coins)
	var shell0 := int(gs.get_item_count("seashell"))
	var dig_node := (load("res://scenes/entities/gatherable_node.tscn") as PackedScene).instantiate()
	dig_node.set("kind", "dig")
	dig_node.set("variant", "dig_01")
	dig_node.set("node_id", "verify_gather_dig")
	dig_node.set("reward_item", "seashell")
	dig_node.set("cooldown_sec", 40.0)
	root.add_child(dig_node)
	await process_frame
	dig_node.call("_play_dig_sequence", null, "verify_gather_dig", 1)
	await create_timer(0.7).timeout
	_assert_eq(int(gs.get_item_count("seashell")), shell0, "An online dig banks no shell before the server answers")
	_assert_eq(int(gs.coins), coins0, "An online dig does not add its local +3 coins")
	_assert_true(gather_toasts.is_empty(), "An online dig prints no local payout toast")
	dig_node.queue_free()

	nm_g.call("disconnect_from_server")
	gather_toasts.clear()
	mush0 = int(gs.get_item_count("mushroom_blue"))
	var solo_forage := (load("res://scenes/entities/gatherable_node.tscn") as PackedScene).instantiate()
	solo_forage.set("kind", "forage")
	solo_forage.set("variant", "bush_01")
	solo_forage.set("node_id", "verify_gather_forage_solo")
	solo_forage.set("reward_item", "mushroom_blue")
	solo_forage.set("cooldown_sec", 35.0)
	root.add_child(solo_forage)
	await process_frame
	solo_forage.call("interact", null)
	for _i in range(3):
		await process_frame
	_assert_eq(int(gs.get_item_count("mushroom_blue")), mush0 + 1, "A solo forage still pays its mushroom")
	_assert_true(not gather_toasts.is_empty(), "A solo forage still prints its toast")
	solo_forage.queue_free()

	gather_toasts.clear()
	coins0 = int(gs.coins)
	shell0 = int(gs.get_item_count("seashell"))
	var solo_dig := (load("res://scenes/entities/gatherable_node.tscn") as PackedScene).instantiate()
	solo_dig.set("kind", "dig")
	solo_dig.set("variant", "dig_01")
	solo_dig.set("node_id", "verify_gather_dig_solo")
	solo_dig.set("reward_item", "seashell")
	solo_dig.set("cooldown_sec", 40.0)
	root.add_child(solo_dig)
	await process_frame
	solo_dig.call("_play_dig_sequence", null, "verify_gather_dig_solo", 1)
	await create_timer(0.7).timeout
	_assert_eq(int(gs.get_item_count("seashell")), shell0 + 1, "A solo dig still pays its shell")
	_assert_eq(int(gs.coins), coins0 + 3, "A solo dig still pays its +3 coins")
	solo_dig.queue_free()
	gs.toast_requested.disconnect(on_gather_toast)
	await process_frame
	nm_g.set("mode", 0)
	nm_g.call("disconnect_from_server")
	_reset_ui_state()


func _test_machine_node_guards() -> void:
	_reset_ui_state()
	# A co-op client must never mark a bed wet itself: it can only ask the server.
	# A refused or lost request used to leave the bed "watered" locally, which then
	# refused the client's own water press for the whole day and stalled the crop.
	gs.reset_new_game("洒水联机", "girl", "spring", "sunny")
	gs.add_item("carrot_seed", 2)
	_assert_true(gs.plant_crop("yard_plot_carrot", "carrot"), "Co-op sprinkler bed is planted")
	var mi_yard := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(mi_yard)
	await process_frame
	var mi_plot := mi_yard.get_node("YSortRoot/FarmPlotCarrot") as Node2D
	var mi_pos := mi_plot.global_position + Vector2(12, 0)
	var mi_uid: String = gs.place_machine("sprinkler", "cottage_yard", mi_pos)
	var mi_node := (load("res://scenes/entities/machine_node.tscn") as PackedScene).instantiate()
	mi_node.set("uid", mi_uid)
	mi_node.position = mi_pos
	mi_yard.get_node("YSortRoot").add_child(mi_node)
	await process_frame
	var nm_spr := root.get_node("NetworkManager")
	nm_spr.set("mode", 1) # NetworkManager.NetMode.CLIENT
	nm_spr.set("client_welcome_received", true)
	_assert_true(not bool(gs.get_farm_plot("yard_plot_carrot").get("watered", true)), "Bed starts dry")
	gs.day_started.emit({"items": [], "total": 0, "count": 0})
	await process_frame
	await process_frame
	_assert_true(
		not bool(gs.get_farm_plot("yard_plot_carrot").get("watered", false)),
		"MP client sprinkler leaves the bed dry until the server answers"
	)
	_assert_true(gs.water_crop("yard_plot_carrot"), "An unsynced co-op bed can still be watered by hand")

	# A matured bed must not be asked for either: the server's farm action would
	# harvest it instead of watering it.
	var mi_mature: Dictionary = gs.get_farm_plot("yard_plot_carrot")
	mi_mature["stage"] = gs.FARM_MAX_STAGE
	mi_mature["watered"] = false
	gs.farm_plots["yard_plot_carrot"] = mi_mature
	gs.day_started.emit({"items": [], "total": 0, "count": 0})
	await process_frame
	await process_frame
	_assert_true(
		not bool(gs.get_farm_plot("yard_plot_carrot").get("watered", true)),
		"A client sprinkler does not water a matured bed"
	)
	_assert_eq(gs.get_farm_plot("yard_plot_carrot").get("stage"), gs.FARM_MAX_STAGE, "Matured co-op bed is left alone")

	# Single player still waters from the sprinkler node itself.
	nm_spr.set("mode", 0) # NetworkManager.NetMode.SINGLEPLAYER
	nm_spr.set("client_welcome_received", false)
	gs.farm_plots["yard_plot_carrot"] = {"crop": "carrot", "stage": 1, "growth": 0.0, "watered": false}
	gs.day_started.emit({"items": [], "total": 0, "count": 0})
	await process_frame
	await process_frame
	_assert_true(gs.get_farm_plot("yard_plot_carrot").get("watered", false), "Single-player sprinkler still waters")
	nm_spr.set("mode", 0)
	nm_spr.set("client_welcome_received", false)
	mi_node.queue_free()
	mi_yard.queue_free()
	await process_frame


func _test_machine_server_interact_guards() -> void:
	# A second machine request that lands right after a collect used to fall
	# through to "start a batch" and bill 5 ore the player never asked to spend.
	# The server now has the same 350 ms guard as the node.
	_reset_ui_state()
	var nm_ms := root.get_node("NetworkManager")
	var saved_mode := int(nm_ms.get("mode"))
	var saved_peers: Dictionary = (nm_ms.get("peers_by_id") as Dictionary).duplicate(true)
	gs.reset_new_game("机器双击", "boy", "spring", "sunny")
	gs.placed_machines.clear()
	gs.machine_counter = 0
	var ms_uid: String = gs.place_machine("furnace", "cottage_yard", Vector2(220, 120))
	gs.placed_machines[0]["working"] = false
	gs.placed_machines[0]["output"] = "iron_bar"
	gs.placed_machines[0]["output_count"] = 1
	var ms_rec := {
		"player_uid": "ffffffffffffffffffffffffffffffff",
		"player_name": "机器测试",
		"inventory": {"iron_ore": 10, "wood": 2, "iron_bar": 0},
		"npc_friendship": {},
		"npc_gifts_today": {},
		"active_quests": [],
		"coins": 100,
	}
	nm_ms.set("mode", 2) # NetworkManager.NetMode.DEDICATED_SERVER
	nm_ms.set("peers_by_id", {7: ms_rec})
	(nm_ms.get("_alive_peers") as Dictionary).clear()
	nm_ms.call("_apply_machine_interact", 7, ms_uid)
	nm_ms.call("_apply_machine_interact", 7, ms_uid)
	_assert_eq(int((ms_rec["inventory"] as Dictionary).get("iron_bar", 0)), 1, "A double tap collects exactly one bar")
	_assert_eq(int((ms_rec["inventory"] as Dictionary).get("iron_ore", 0)), 10, "A double tap does not start a batch with the player's ore")
	_assert_true(not bool(gs.placed_machines[0].get("working", false)), "A double tap leaves the machine idle")
	(nm_ms.get("_machine_collect_msec") as Dictionary).clear()
	nm_ms.call("_apply_machine_interact", 7, ms_uid)
	_assert_eq(int((ms_rec["inventory"] as Dictionary).get("iron_ore", 0)), 5, "A later request starts the batch and spends 5 ore")
	_assert_eq(int((ms_rec["inventory"] as Dictionary).get("wood", 0)), 1, "A later request spends 1 wood")
	_assert_true(bool(gs.placed_machines[0].get("working", false)), "A later request starts processing")
	nm_ms.set("mode", saved_mode)
	nm_ms.set("peers_by_id", saved_peers)
	gs.placed_machines.clear()
	gs.machine_counter = 0
	_reset_ui_state()


func _test_story_effect_guards() -> void:
	# One pick / one exit pays exactly once: a chained page's first row must not
	# be paid by the pick that reached it, aborting a choice page pays nothing,
	# and a flag-guarded replay cannot farm the node gift again.
	if bool(dm.is_active):
		dm.force_close()
	dm._waiting_for_unpause = false
	paused = false
	gs.clear_open_modals()
	var reset := func() -> void:
		paused = false
		gs.clear_open_modals()
		gs.reset_new_game("效果审查", "boy", "spring")
		gs.coins = 5000
		for key in gs.ITEM_NAMES.keys():
			gs.inventory[str(key)] = 50
	var reach_choices := func() -> bool:
		var guard := 0
		while bool(dm.is_active) and guard < 64:
			guard += 1
			dm._box.call("_finish_typing")
			if not (dm._page_choices as Array).is_empty():
				return true
			dm._on_box_advance_requested()
		return false

	reset.call()
	var badge0 := int(gs.get_item_count("artisan_toolset"))
	var wood0 := int(gs.get_item_count("wood"))
	var ore0 := int(gs.get_item_count("iron_ore"))
	dm.start_story("npc_blacksmith_hub")
	_assert_true(reach_choices.call() as bool, "blacksmith hub reaches its choice page")
	dm._on_box_choice_selected(0)
	_assert_eq(str(dm._current_story_id), "facility_anvil", "the hub pick loads the anvil page")
	_assert_eq(int(gs.get_item_count("artisan_toolset")), badge0, "the pick that reaches the anvil crafts nothing")
	_assert_eq(int(gs.get_item_count("wood")), wood0, "the reaching pick spends no wood")
	_assert_true(reach_choices.call() as bool, "the anvil page shows its crafts")
	dm._on_box_choice_selected(0)
	_assert_eq(int(gs.get_item_count("artisan_toolset")), badge0 + 1, "the anvil pick crafts exactly one badge")
	_assert_eq(int(gs.get_item_count("wood")), wood0 - 2, "the anvil pick spends exactly 2 wood")
	_assert_eq(int(gs.get_item_count("iron_ore")), ore0 - 2, "the anvil pick spends exactly 2 ore")
	dm._on_box_choice_selected(0)
	_assert_eq(int(gs.get_item_count("artisan_toolset")), badge0 + 1, "a selection on the terminal page is refused")
	dm.force_close()

	reset.call()
	var aborted: Array = []
	var aborted_cb := func(sid: String) -> void:
		aborted.append(sid)
	dm.dialogue_finished.connect(aborted_cb)
	dm.start_story("npc_blacksmith_hub")
	_assert_true(reach_choices.call() as bool, "the hub shows its choices before the abort")
	var aff_before := int(gs.affection)
	dm.force_close()
	dm.dialogue_finished.disconnect(aborted_cb)
	_assert_eq(aborted.size(), 1, "aborting a choice page emits dialogue_finished once")
	_assert_eq(int(gs.affection), aff_before, "aborting a choice page pays no affection")
	_assert_eq(bool(gs.get_flag("met_blacksmith", false)), false, "aborting a choice page sets no node flag")
	_assert_true(not dm.is_active and not dm._box.visible, "aborting a choice page releases the manager and the box")

	reset.call()
	var finished: Array = []
	var finished_cb := func(sid: String) -> void:
		finished.append(sid)
	dm.dialogue_finished.connect(finished_cb)
	var fish0 := int(gs.get_item_count("fish"))
	for i in range(2):
		dm.start_story("npc_angler_hub")
		while bool(dm.is_active):
			dm._box.call("_finish_typing")
			if (dm._page_choices as Array).is_empty():
				dm._on_box_advance_requested()
			else:
				dm.force_close()
	dm.dialogue_finished.disconnect(finished_cb)
	_assert_eq(finished.size(), 2, "each angler visit emits dialogue_finished once")
	_assert_eq(int(gs.get_item_count("fish")), fish0 + 1, "the flag-guarded见面礼 pays once across replays")

	dm.start_story("intro_arrival")
	dm.force_close()
	paused = true
	dm.start_story("intro_arrival")
	_assert_true(bool(dm.is_active), "a story requested while paused becomes active")
	_assert_true(not dm._box.visible, "a paused story keeps the box hidden behind the modal")
	_assert_true(bool(dm._waiting_for_unpause), "a paused story queues for the unpause")
	dm.force_close()
	_assert_true(not dm._waiting_for_unpause, "closing the queued story clears the unpause wait")
	paused = false
	_reset_ui_state()


func _test_farm_plot_mp_guards() -> void:
	var saved_plots: Dictionary = gs.farm_plots.duplicate(true)
	var saved_inv: Dictionary = gs.inventory.duplicate(true)
	var saved_energy: float = gs.energy
	var nm: Node = root.get_node("NetworkManager")
	var saved_mode: int = nm.mode
	var saved_welcome: bool = nm.client_welcome_received
	var pid := "yard_plot_carrot"
	var plot_scene := load("res://scenes/entities/farm_plot.tscn") as PackedScene

	# A regrow crop must come back as the same crop at stage MAX-regrow, dry, and
	# a double tap must still harvest only once.
	var kale_plot := plot_scene.instantiate() as Node2D
	kale_plot.plot_id = pid
	kale_plot.crop_id = "kale"
	root.add_child(kale_plot)
	gs.farm_plots.clear()
	gs.inventory.clear()
	gs.inventory["kale"] = 0
	gs.inventory["kale_seed"] = 0
	gs.energy = 50.0
	gs.farm_plots[pid] = {"crop": "kale", "stage": gs.FARM_MAX_STAGE, "growth": 0.0, "watered": false}
	await process_frame
	kale_plot.call("interact", null)
	kale_plot.call("interact", null)
	var regrow: Dictionary = gs.farm_plots.get(pid, {})
	_assert_eq(gs.get_item_count("kale"), 1, "Regrow double harvest yields one crop")
	_assert_eq(str(regrow.get("crop", "")), "kale", "Regrow bed keeps its crop")
	_assert_eq(int(regrow.get("stage", -1)), gs.FARM_MAX_STAGE - 2, "Regrow bed resets to stage 3")
	_assert_true(not bool(regrow.get("watered", true)), "Regrow bed must be watered again")
	_assert_eq(str(kale_plot.call("get_interaction_prompt")), "给羽衣甘蓝浇水", "Regrow prompt asks for water")
	root.remove_child(kale_plot)
	kale_plot.free()

	# The sprinkler must never re-water a wet or matured bed, and never water an empty one.
	var sprinkle_plot := plot_scene.instantiate() as Node2D
	sprinkle_plot.plot_id = pid
	root.add_child(sprinkle_plot)
	gs.farm_plots.clear()
	gs.farm_plots[pid] = {"crop": "carrot", "stage": 2, "growth": 0.0, "watered": false}
	await process_frame
	_assert_true(bool(sprinkle_plot.call("water_by_sprinkler")), "Sprinkler waters a dry growing bed")
	_assert_true(not bool(sprinkle_plot.call("water_by_sprinkler")), "Sprinkler ignores a watered bed")
	gs.farm_plots[pid] = {"crop": "carrot", "stage": gs.FARM_MAX_STAGE, "growth": 0.0, "watered": false}
	await process_frame
	_assert_true(not bool(sprinkle_plot.call("water_by_sprinkler")), "Sprinkler never waters a matured bed")
	root.remove_child(sprinkle_plot)
	sprinkle_plot.free()

	# A client must not fire a second harvest before the server echoes the empty bed.
	var mp_plot := plot_scene.instantiate() as Node2D
	mp_plot.plot_id = pid
	mp_plot.crop_id = "carrot"
	root.add_child(mp_plot)
	gs.farm_plots.clear()
	gs.inventory.clear()
	gs.energy = 50.0
	gs.farm_plots[pid] = {"crop": "carrot", "stage": gs.FARM_MAX_STAGE, "growth": 0.0, "watered": false}
	await process_frame
	nm.mode = 1
	nm.client_welcome_received = false
	var first_mp: Dictionary = mp_plot.call("_execute_farm_action", null)
	var second_mp: Dictionary = mp_plot.call("_execute_farm_action", null)
	_assert_true(bool(first_mp.get("acted", false)) and str(first_mp.get("tool", "")) == "harvest", "MP client sends a harvest")
	_assert_true(not bool(second_mp.get("acted", false)), "MP client blocks the second harvest tap")
	nm.mode = saved_mode
	nm.client_welcome_received = saved_welcome
	root.remove_child(mp_plot)
	mp_plot.free()

	gs.farm_plots = saved_plots
	gs.inventory = saved_inv
	gs.energy = saved_energy
	_reset_ui_state()


func _test_rpc_payload_fuzz_guards() -> void:
	# A modified client can send any JSON-shaped payload for any action. The
	# server must stay on its own tables, keep the record's types sane, and still
	# be able to settle the day afterwards.
	_reset_ui_state()
	var nm_fz := root.get_node("NetworkManager")
	var saved_mode := int(nm_fz.get("mode"))
	var saved_peers: Dictionary = (nm_fz.get("peers_by_id") as Dictionary).duplicate(true)
	var saved_dir := str(nm_fz.get("server_save_dir"))
	nm_fz.set("server_save_dir", "user://verify_rpc_fuzz_day")
	gs.reset_new_game("RPC模糊", "boy", "spring", "sunny")
	var fz_rec := {
		"player_uid": "gggggggggggggggggggggggggggggggg",
		"player_name": "模糊",
		"coins": 100,
		"inventory": {"wood": 5, "iron_ore": 5, "egg": 1, "milk": 1, "carrot_seed": 3},
		"npc_friendship": {},
		"npc_gifts_today": {},
		"animals_cared_today": {},
		"active_quests": [],
		"available_quests": [],
		"skills": {"farming": 0, "mining": 0, "foraging": 0, "fishing": 0, "combat": 0},
		"owned_tools": ["axe"],
		"tool_levels": {"axe": 0},
		"energy": 50.0,
		"health": 100.0,
		"max_energy": 100.0,
		"max_health": 100.0,
		"shipping_bin": {},
		"total_shipped_gold": 0,
		"times_passed_out": 0,
	}
	nm_fz.set("mode", 2) # NetworkManager.NetMode.DEDICATED_SERVER
	nm_fz.set("peers_by_id", {9: fz_rec})
	(nm_fz.get("_alive_peers") as Dictionary).clear()
	var fz_actions := ["claim_festival", "buy_seed", "buy_tool", "upgrade_tool", "craft_artisan_toolset", "craft_item", "cook_recipe", "eat_item", "gift", "sync_personal_snapshot", "nope"]
	var fz_payloads: Array = [
		{},
		{"seed_id": null, "tool_id": {}, "recipe_id": 3.5, "item_id": [], "npc_id": null},
		{"seed_id": ["x"], "tool_id": -1, "recipe_id": "", "item_id": "egg", "npc_id": "florist"},
		{"coin_cost": "999", "price": -50, "item_id": "wood", "count": -3, "npc_id": "florist"},
		{"coins": "NaN", "inventory": {"wood": "inf", "iron_ore": -8}, "energy": "nan", "health": {},
			"npc_friendship": {"florist": "9999"}, "npc_gifts_today": {"florist": null},
			"animals_cared_today": [1, 2], "skills": {"farming": "999999"},
			"hotbar_ids": ["", 1, {}, "wood"], "owned_tools": [null, 3, "axe"],
			"active_quests": {"a": 1}, "available_quests": ["x", {}, {"id": null}]},
		{"coins": -1000000, "inventory": {"wood": 99999999}, "energy": 1e400, "health": -1e400,
			"best_ski_time": "NaN", "affection": "inf", "personal_story_flags": {"a": null, "b": 2}},
		{"coins": null, "inventory": null, "energy": null, "health": null, "npc_friendship": null,
			"active_quests": null, "available_quests": null},
	]
	var bad_fields := 0
	for action in fz_actions:
		for payload in fz_payloads:
			nm_fz.call("_apply_player_action", 9, action, payload)
			if typeof(fz_rec.get("coins", -1)) not in [TYPE_INT, TYPE_FLOAT] or int(fz_rec.get("coins", -1)) < 0:
				bad_fields += 1
			var fz_inv: Variant = fz_rec.get("inventory", null)
			if typeof(fz_inv) != TYPE_DICTIONARY:
				bad_fields += 1
				fz_rec["inventory"] = {}
			else:
				for k in (fz_inv as Dictionary).keys():
					if typeof((fz_inv as Dictionary)[k]) != TYPE_INT or int((fz_inv as Dictionary)[k]) < 0:
						bad_fields += 1
			if typeof(fz_rec.get("active_quests", null)) != TYPE_ARRAY:
				bad_fields += 1
	_assert_eq(bad_fields, 0, "Malformed action payloads never leave the record with bad field types")
	_assert_true(int(fz_rec.get("coins", -1)) >= 0, "Malformed payloads cannot drive the wallet negative")
	# The record must still be settle-able after the fuzz.
	fz_rec["shipping_bin"] = {"carrot": 1}
	nm_fz.call("server_trigger_new_day", false)
	_assert_true((fz_rec["shipping_bin"] as Dictionary).is_empty(), "A fuzzed record still settles its shipping bin")
	_assert_true(int(fz_rec.get("coins", 0)) >= 0, "A fuzzed record settles to a sane wallet")
	nm_fz.set("mode", saved_mode)
	nm_fz.set("peers_by_id", saved_peers)
	nm_fz.set("server_save_dir", saved_dir)
	for path in ["user://verify_rpc_fuzz_day/world.json", "user://verify_rpc_fuzz_day/players", "user://verify_rpc_fuzz_day"]:
		var abs_path := ProjectSettings.globalize_path(path)
		if FileAccess.file_exists(path) or DirAccess.dir_exists_absolute(abs_path):
			var dir := DirAccess.open(path)
			if dir != null:
				dir.list_dir_begin()
				var f := dir.get_next()
				while f != "":
					if not dir.current_is_dir():
						DirAccess.remove_absolute(ProjectSettings.globalize_path(path.path_join(f)))
					f = dir.get_next()
			DirAccess.remove_absolute(abs_path)
	_reset_ui_state()


func _test_overlay_priority_guards() -> void:
	# Gamepad B is the ui_cancel action; every overlay (shop, board, journal, day
	# summary) closes on it, but the pause menu only listened to pause_menu
	# (Esc / Start), so B was a dead key on the menu a controller reaches first.
	# The close must still release exactly the pause/modal that open_menu() took.
	var saved_size := root.size
	root.size = Vector2i(1280, 720)
	var joy := func(button_index: int) -> void:
		for pressed in [true, false]:
			var ev := InputEventJoypadButton.new()
			ev.button_index = button_index
			ev.pressed = pressed
			ev.device = 0
			Input.parse_input_event(ev)
	var esc := func() -> void:
		for pressed in [true, false]:
			var ev := InputEventKey.new()
			ev.keycode = KEY_ESCAPE
			ev.physical_keycode = KEY_ESCAPE
			ev.pressed = pressed
			Input.parse_input_event(ev)

	_reset_ui_state()
	var nm := root.get_node("NetworkManager")
	nm.call("disconnect_from_server")
	gs.reset_new_game("覆盖优先级", "boy", "spring", "sunny")
	gs.set_flag("intro_seen", true)
	dm.force_close()
	var world := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(world)
	await process_frame
	await process_frame
	if dm.is_active:
		dm.force_close()
		await process_frame
	var pause: Node = null
	var bag: Node = null
	for c in world.get_children():
		if c.has_method("toggle_menu"):
			pause = c
		elif c.has_method("toggle_modal"):
			bag = c
	_assert_true(pause != null and bag != null, "The world builds the pause menu and the backpack")
	if pause == null or bag == null:
		world.queue_free()
		root.size = saved_size
		return

	# 1. B on the open pause menu closes it and hands the clock back.
	pause.call("open_menu")
	await process_frame
	_assert_true(paused, "The pause menu freezes the world before the B press")
	joy.call(JOY_BUTTON_B)
	await process_frame
	await process_frame
	_assert_true(not bool(pause.get("visible")), "Gamepad B closes the open pause menu")
	_assert_true(not paused, "B on the pause menu releases the pause it took")

	# 2. Esc and Start keep working: B is an addition, not a replacement.
	pause.call("open_menu")
	await process_frame
	joy.call(JOY_BUTTON_START)
	await process_frame
	await process_frame
	_assert_true(not bool(pause.get("visible")) and not paused, "Start still closes the pause menu")
	pause.call("open_menu")
	await process_frame
	esc.call()
	await process_frame
	await process_frame
	_assert_true(not bool(pause.get("visible")) and not paused, "Esc still closes the pause menu")

	# 3. Priority when another overlay owns the pause: B closes only this menu.
	gs.set_modal_open("overlay_priority_probe", true)
	paused = true
	pause.call("open_menu")
	await process_frame
	joy.call(JOY_BUTTON_B)
	await process_frame
	await process_frame
	_assert_true(not bool(pause.get("visible")), "B closes the pause menu stacked on another overlay")
	_assert_true(paused, "A pause owned by another overlay survives the pause menu close")
	gs.clear_open_modals()
	paused = false

	# 4. The bag owns its own pause: Start closes the bag, not a hidden pause menu.
	bag.call("open_modal")
	await process_frame
	joy.call(JOY_BUTTON_START)
	await process_frame
	await process_frame
	_assert_true(not bool(bag.get("visible")) and not paused, "Start closes the bag and releases its own pause")
	_assert_true(not bool(pause.get("visible")), "Start on the bag never opens the pause menu behind it")

	# 5. Journal over the pause action: Start closes the journal and its pause.
	world.call("_on_quest_journal_requested")
	await process_frame
	await process_frame
	var board: Node = null
	for c in world.get_children():
		if c.has_method("open_board") and not c.is_queued_for_deletion():
			board = c
	_assert_true(board != null and bool(board.get("visible")) and paused, "The journal opens and owns the pause")
	if board != null:
		joy.call(JOY_BUTTON_START)
		await process_frame
		await process_frame
		var board_gone := not is_instance_valid(board) or board.is_queued_for_deletion()
		_assert_true(board_gone and not paused, "Start closes the journal and releases its pause")

	# 6. MP: the pause menu owns a modal key instead of the clock; B releases it.
	_reset_ui_state()
	nm.set("mode", 1) # NetworkManager.NetMode.CLIENT
	pause.call("open_menu")
	await process_frame
	_assert_true(bool(gs.has_open_modal()) and not paused, "MP pause menu owns a modal key instead of the clock")
	joy.call(JOY_BUTTON_B)
	await process_frame
	await process_frame
	_assert_true(not bool(pause.get("visible")) and not bool(gs.has_open_modal()),
		"B releases the MP pause modal key")
	nm.set("mode", 0)
	nm.call("disconnect_from_server")
	_reset_ui_state()
	world.queue_free()
	root.size = saved_size


func _test_remote_player_state_guards() -> void:
	# A 16-char CJK name measures 320 px at NameLabel's design font while its box
	# is 216 px: the Label's minimum size overrode the offsets, so the box grew
	# right and the name drifted off the actor's head. The box was also only
	# centred at zoom 3, leaving every name 9 px left in the zoom-4 worlds
	# (tiny_city / cottage_interior / tiny_ski).
	var packed := load("res://scenes/entities/remote_player.tscn") as PackedScene
	_assert_true(packed != null, "remote_player scene loads for state guards")
	if packed == null:
		return
	var rp := packed.instantiate() as Node2D
	root.add_child(rp)
	await process_frame
	var label := rp.get_node_or_null("NameLabel") as Label
	var spr := rp.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	var boat := rp.get_node_or_null("BoatSprite") as AnimatedSprite2D
	_assert_true(label != null and spr != null and boat != null,
		"remote_player exposes its label and sprites")
	if label == null or spr == null or boat == null:
		rp.queue_free()
		return

	rp.call("setup", 41, {"player_name": "阿哲", "pos": Vector2(120.0, 120.0)}, 4.0)
	await process_frame
	_assert_true(absf(label.get_global_rect().get_center().x - rp.global_position.x) < 1.0,
		"A short peer name stays centred in a zoom-4 world")

	var long_name := "小明".repeat(8)
	rp.call("setup", 41, {"player_name": long_name, "pos": Vector2(120.0, 120.0)}, 3.0)
	await process_frame
	_assert_eq(label.text, long_name, "A 16-char name is shown in full, not truncated")
	_assert_true(label.size.x <= 217.0, "A 16-char name stays inside the 216 px name box")
	_assert_true(label.get_theme_font_size("font_size") < 20,
		"A long name shrinks its font instead of widening the label")
	_assert_true(absf(label.get_global_rect().get_center().x - rp.global_position.x) < 1.0,
		"A long name stays centred over its actor")
	rp.call("setup", 41, {"player_name": "阿哲#2", "pos": Vector2(120.0, 120.0)}, 3.0)
	await process_frame
	_assert_eq(label.get_theme_font_size("font_size"), 20, "A short name restores the design font")

	# Audited clean while fixing the label: every state packet rebuilds the pose
	# from its bits, so standing always clears sitting/lying/boating, and a far
	# state snaps instead of gliding off the actor.
	rp.call("apply_network_state", {"pos": Vector2(120.0, 120.0), "state_bits": 4}, true)
	_assert_true(spr.scale.is_equal_approx(Vector2.ONE*0.4) and spr.animation == "sit_down" and spr.offset.y == -35.0,
		"Network updates use the seated frames at natural scale")
	rp.call("apply_network_state", {"pos": Vector2(120.0, 120.0), "state_bits": 0}, true)
	_assert_true(spr.scale.is_equal_approx(Vector2(0.4, 0.4)) and absf(spr.offset.y + 24.0) < 0.001,
		"Standing clears the sitting pose and offset")
	rp.call("apply_network_state", {"pos": Vector2(120.0, 120.0), "state_bits": 1}, true)
	rp.call("apply_network_state", {"pos": Vector2(120.0, 120.0), "state_bits": 0}, true)
	_assert_true(not boat.visible and not boat.is_playing(), "Standing also hides and stops the boat")
	rp.call("apply_network_state", {"pos": Vector2(900.0, 120.0)}, false)
	_assert_true(rp.global_position.distance_to(Vector2(900.0, 120.0)) < 0.01,
		"A far state update snaps instead of gliding")
	rp.queue_free()
	await process_frame


func _test_bag_outfit_guards() -> void:
	_reset_ui_state()
	gs.reset_new_game("背包换装守卫", "boy", "spring", "sunny", false)
	gs.inventory.clear()
	gs.inventory_order.clear()
	gs.add_item("fried_egg", 2)
	gs.set_player_appearance("classic", "curlyhair")
	var bp := (load("res://scenes/ui/backpack_modal.tscn") as PackedScene).instantiate()
	root.add_child(bp)
	await process_frame
	bp.call("open_modal")
	await process_frame
	await process_frame
	var bar: Node = bp.get_node("Root/CenterPanel/Margin/VBox/OutfitBoard/OutfitBar")
	var grid: Node = bp.get_node("Root/CenterPanel/Margin/VBox/GridBoard/Scroll/ItemGrid")
	var hot: Node = bp.get_node("Root/CenterPanel/Margin/VBox/HotbarBoard/HotbarRow")
	var press := func(b: Button) -> void:
		b.button_pressed = not b.button_pressed
		b.pressed.emit()
	_assert_true((bar.get_node("ClassicOutfitButton") as Button).button_pressed, "Bag starts on the classic outfit")
	press.call(bar.get_node("SunnysideOutfitButton"))
	await process_frame
	_assert_eq(gs.player_outfit_style, "sunnyside", "Bag outfit button switches the player style")
	_assert_true((bar.get_node("SunnysideOutfitButton") as Button).button_pressed
		and not (bar.get_node("ClassicOutfitButton") as Button).button_pressed,
		"Only the active outfit button stays pressed")
	press.call(bar.get_node("HairButton_longhair"))
	await process_frame
	_assert_eq(gs.player_hair_style, "longhair", "Bag hair button applies the hair style")
	var hair_pressed := 0
	for hair_id in gs.SUNNYSIDE_HAIRS:
		if (bar.get_node("HairButton_%s" % hair_id) as Button).button_pressed:
			hair_pressed += 1
	_assert_eq(hair_pressed, 1, "Exactly one hair button is selected after a change")
	press.call(bar.get_node("ClassicOutfitButton"))
	await process_frame
	press.call(bar.get_node("ClassicOutfitButton"))
	await process_frame
	_assert_eq(gs.player_outfit_style, "classic", "Re-clicking the active outfit keeps it selected")
	_assert_true((bar.get_node("ClassicOutfitButton") as Button).button_pressed,
		"Active outfit button survives its own re-click")
	var slot := grid.get_node("ItemSlot_fried_egg") as Button
	slot.grab_focus()
	await process_frame
	gs.set_player_appearance("sunnyside", "curlyhair")
	await process_frame
	await process_frame
	var kept := root.gui_get_focus_owner()
	_assert_true(kept != null and kept.name == "ItemSlot_fried_egg",
		"Appearance state change keeps the grid cursor on its slot")
	gs.set_hotbar_slot(0, "fried_egg")
	await process_frame
	(hot.get_node("HotbarSlot_0") as Button).grab_focus()
	await process_frame
	bp.call("_on_swap_requested", "hotbar", 0, "hotbar", 0, "fried_egg")
	await process_frame
	await process_frame
	_assert_eq(gs.get_hotbar_id(0), "fried_egg", "Dropping a hotbar slot on itself keeps its item")
	var self_owner := root.gui_get_focus_owner()
	_assert_true(self_owner != null and self_owner.name == "HotbarSlot_0",
		"Self-drop keeps the hotbar cursor on that slot")
	var carrot_slot := grid.get_node("ItemSlot_fried_egg") as Button
	carrot_slot.grab_focus()
	await process_frame
	bp.call("_on_swap_requested", "item", int(carrot_slot.get("slot_index")), "hotbar", 1, "fried_egg")
	await process_frame
	await process_frame
	_assert_eq(gs.get_hotbar_id(1), "fried_egg", "Dragging a grid item assigns that exact id to the hotbar")
	var grid_owner := root.gui_get_focus_owner()
	_assert_true(grid_owner != null and grid_owner.name == "ItemSlot_fried_egg",
		"Grid drag to the hotbar keeps the grid cursor")
	bp.call("close_modal")
	root.remove_child(bp)
	bp.free()
	_reset_ui_state()
	await process_frame


func _test_tree_wood_accounting_guards() -> void:
	# The server settles a tree's wood once, at the fall. Online, counting the
	# ungranted branch logs as paid made that settlement send total-minus-branches,
	# so a co-op player silently lost the branch wood they had just chopped.
	_reset_ui_state()
	var nm_tree := root.get_node("NetworkManager")
	nm_tree.call("disconnect_from_server")
	gs.reset_new_game("砍树记账", "boy", "spring", "sunny")
	gs.energy = 400.0
	var stub := Node2D.new()
	root.add_child(stub)
	var make_tree := func(id: String) -> Node:
		var tree := (load("res://scenes/entities/gatherable_node.tscn") as PackedScene).instantiate()
		tree.set("kind", "tree")
		tree.set("variant", "tree_01")
		tree.set("node_id", id)
		tree.set("reward_item", "wood")
		tree.set("cooldown_sec", 45.0)
		root.add_child(tree)
		return tree

	nm_tree.set("mode", 1) # NetworkManager.NetMode.CLIENT
	nm_tree.set("client_welcome_received", false)
	var wood0 := int(gs.get_item_count("wood"))
	var client_tree: Node = make_tree.call("verify_tree_client")
	await process_frame
	for _i in range(2):
		client_tree.call("apply_tool_hit", stub, "axe")
		await process_frame
	_assert_eq(int(client_tree.get("_wood_given_so_far")), 0,
		"Online branch logs are not counted as paid before the server grants them")
	_assert_eq(int(gs.get_item_count("wood")), wood0, "Online branch hits bank no wood locally")
	client_tree.queue_free()
	await process_frame

	nm_tree.set("mode", 0)
	nm_tree.call("disconnect_from_server")
	wood0 = int(gs.get_item_count("wood"))
	var solo_tree: Node = make_tree.call("verify_tree_solo")
	await process_frame
	for _i in range(2):
		solo_tree.call("apply_tool_hit", stub, "axe")
		await process_frame
	_assert_eq(int(solo_tree.get("_wood_given_so_far")), 1, "A solo branch log counts as paid exactly once")
	_assert_eq(int(gs.get_item_count("wood")), wood0 + 1, "A solo branch hit pays its log")
	solo_tree.queue_free()
	stub.queue_free()
	await process_frame
	_reset_ui_state()


func _test_chair_seat_guards() -> void:
	# Wood chairs: the seat owns the player's collision state, E always hands it
	# back, a chair freed under a seated player cannot leave them collision-less,
	# and two chairs never stack seat state.
	gs.reset_new_game("椅子守卫", "boy", "spring", "sunny")
	var interior := (load("res://scenes/world/cottage_interior.tscn") as PackedScene).instantiate()
	root.add_child(interior)
	await process_frame
	await physics_frame
	var p := interior.get_node("YSortRoot/Player") as CharacterBody2D
	var chair1 := interior.get_node("YSortRoot/WoodChair_1") as StaticBody2D
	var chair2 := interior.get_node("YSortRoot/WoodChair_2") as StaticBody2D
	var pl := p.get_node_or_null("PromptLabel") as Label

	# 1. Sitting takes collision + facing from the chair's exports.
	p.global_position = chair1.global_position + Vector2(-14, 4)
	chair1.call("interact", p)
	await create_timer(0.25).timeout
	_assert_true(bool(p.get("is_sitting")), "Chair seats the player")
	_assert_eq(int(p.collision_mask), 0, "Seated player drops collision")
	_assert_eq(str(p.get("facing_dir_name")), "right", "WoodChair_1 seat_facing drives facing")
	_assert_true(pl.visible and pl.text.contains("起身"), "Seated prompt is the stand-up prompt")
	var sitting := p.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var left_seat := chair1.get_node("Sprite2D") as Sprite2D
	var right_seat := chair2.get_node("Sprite2D") as Sprite2D
	_assert_true(sitting.animation == "sit_right" and sitting.scale.is_equal_approx(Vector2.ONE*0.4),
		"Chair uses the bent-knee side pose without flattening the head")
	_assert_true(not left_seat.flip_h and right_seat.flip_h, "Chair backs face away from the table")
	# The seat surface is 42 pixels from the top of the 80px chair sprite.
	var cushion := left_seat.to_global(left_seat.offset + Vector2(4,2))
	var contact := sitting.to_global(sitting.offset + Vector2(0,19))
	_assert_true(cushion.distance_to(contact) < 1.0, "Hips meet the centre of the chair cushion")
	var table := interior.get_node("YSortRoot/DiningTable") as Node2D
	_assert_true(table.position.is_equal_approx((chair1.position + chair2.position)*0.5), "Dining table is centred between chairs")

	# 2. A boating/skiing player is refused by enter_seat; seat state stays clean.
	p.call("exit_seat", true)
	p.set("is_boating", true)
	chair1.call("interact", p)
	_assert_true(not bool(p.get("is_sitting")), "Chair refuses a boating player")
	_assert_eq(int(p.collision_mask), 1, "Refused sit leaves collision intact")
	p.set("is_boating", false)

	# 3. Damage while seated must not slide the player off the chair.
	chair1.call("interact", p)
	await create_timer(0.25).timeout
	var seat_pos := p.global_position
	p.call("take_damage", 1.0, p.global_position + Vector2(0, 40))
	await create_timer(0.2).timeout
	_assert_true(p.global_position.distance_to(seat_pos) < 0.5, "Seated player is not knocked off the chair")
	_assert_eq(int(p.collision_mask), 0, "Seated damage keeps the seat's collision state")

	# 4. Freed chair under a seated player: E still stands them, collision returns.
	chair1.queue_free()
	await process_frame
	await physics_frame
	var ev := InputEventAction.new()
	ev.action = "interact"
	ev.pressed = true
	p.call("_unhandled_input", ev)
	await create_timer(0.3).timeout
	_assert_true(not bool(p.get("is_sitting")), "E stands the player when the chair is gone")
	_assert_eq(int(p.collision_mask), 1, "Standing after a freed chair restores collision")

	# 5. The second chair is a fully independent seat (no stacked seat state).
	chair2.call("interact", p)
	await create_timer(0.25).timeout
	_assert_true(bool(p.get("is_sitting")), "WoodChair_2 seats the player")
	_assert_eq(str(p.get("facing_dir_name")), "left", "WoodChair_2 seat_facing drives facing")
	_assert_true(p.global_position.distance_to(chair2.global_position) <= 2.0, "Seat lands on WoodChair_2")
	p.call("exit_seat", true)
	_assert_true(not bool(p.get("is_sitting")) and int(p.collision_mask) == 1, "leave_seat restores walk state")

	interior.queue_free()
	await process_frame
	_reset_ui_state()


func _test_animal_care_guards() -> void:
	# A networked sync (player snapshot / day sync) replaces animals_cared_today
	# wholesale; a care this animal already paid for must not pay a second time
	# the same day, while a real day rollover must still re-arm it.
	gs.reset_new_game("动物照料守卫", "boy", "spring")
	var yard := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard)
	await process_frame
	var chick: Node = yard.get_node("YSortRoot/FarmChickenA")
	chick.call("interact", null)
	chick.call("interact", null)
	_assert_eq(gs.get_item_count("egg"), 1, "Two taps in one day pay exactly one egg")
	_assert_true(str(chick.call("get_interaction_prompt")).contains("已经喂过"), "Cared animal prompt says already fed")
	_assert_true(chick.call("get_interaction_icon") == null, "Cared animal has no care icon left")

	# The exact shape of a server snapshot: the whole map arrives again, empty.
	gs.animals_cared_today = {}
	chick.call("interact", null)
	_assert_eq(gs.get_item_count("egg"), 1, "A care-map snapshot cannot re-pay the same animal")
	_assert_true(not gs.can_care_animal("yard_chicken_a"), "The local grant heals the shared care flag")

	# A real rollover still re-arms care, exactly once.
	gs.call("_begin_new_day", {"items": [], "total": 0, "count": 0})
	_assert_true(gs.can_care_animal("yard_chicken_a"), "A new day re-arms animal care")
	chick.call("interact", null)
	chick.call("interact", null)
	_assert_eq(gs.get_item_count("egg"), 2, "A new day pays once more, not twice")

	# Same day, map reloaded: the networked flag still holds.
	yard.queue_free()
	await process_frame
	var yard2 := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard2)
	await process_frame
	yard2.get_node("YSortRoot/FarmChickenA").call("interact", null)
	_assert_eq(gs.get_item_count("egg"), 2, "Reloading the yard the same day does not re-pay")
	_assert_true(str(yard2.get_node("YSortRoot/FarmChickenA").call("get_interaction_prompt")).contains("已经喂过"), "A reloaded cared animal still reads as cared")
	yard2.queue_free()
	await process_frame
	_reset_ui_state()


func _test_boat_row_guards() -> void:
	_reset_ui_state()
	gs.reset_new_game("划船回归", "boy", "spring")
	var row_lake := (load("res://scenes/world/mirror_lake.tscn") as PackedScene).instantiate()
	root.add_child(row_lake)
	await process_frame
	var row_player := row_lake.get_node("YSortRoot/Player")
	var row_boat := row_lake.get_node("YSortRoot/CoracleBoat")
	var dock: Vector2 = row_boat.get("dock_pos")
	var land_spot: Vector2 = row_boat.get("land_exit_pos")

	row_player.global_position = dock + Vector2(0.0, 2.0)
	await physics_frame
	row_boat.call("interact", row_player)
	_assert_true(bool(row_player.get("is_boating")), "CoracleBoat boards from the dock")
	_assert_true(int(row_player.get("collision_mask")) == 0, "Rowing drops world collision")

	# The water clamp keeps the rower inside the configured rect, and the boat
	# follows so the pier stays reachable; mid-lake it is deliberately not a target.
	var water: Rect2 = row_player.get("boat_water_bounds")
	row_player.global_position = water.position - Vector2(60.0, 60.0)
	for _i in range(3):
		await physics_frame
		await process_frame
	_assert_true(water.has_point(row_player.global_position), "Rowing outside the lake is clamped back inside")
	_assert_true(row_boat.global_position.distance_to(row_player.global_position) <= 12.0, "The boat follows its rower")
	_assert_true(not row_boat.monitorable, "Mid-lake the boat is not a disembark target")

	row_player.global_position = dock + Vector2(0.0, 2.0)
	for _i in range(3):
		await physics_frame
		await process_frame
	_assert_true(row_boat.monitorable, "Reaching the dock makes the boat a disembark target")

	# The boat owns the rowing state: losing it mid-row must hand the rower
	# back to land instead of leaving collision_mask 0 on a player with no boat.
	row_player.global_position = water.position + water.size * 0.5
	await physics_frame
	row_boat.queue_free()
	for _i in range(3):
		await process_frame
	_assert_true(not bool(row_player.get("is_boating")), "A freed boat clears is_boating")
	_assert_true(int(row_player.get("collision_mask")) == 1, "A freed boat restores world collision")
	_assert_true(not (row_player.get_node("BoatSprite") as CanvasItem).visible, "A freed boat hides the rowing sprite")
	_assert_true(row_player.global_position.is_equal_approx(land_spot), "A freed boat returns the rower to land")
	row_lake.queue_free()
	await process_frame
	_reset_ui_state()


func _test_quest_history_guards() -> void:
	# Completed commissions are kept as journal history, and nothing capped them:
	# a player finishing the daily board for months grew the save and the journal
	# list without bound. Keep the newest MAX_QUEST_HISTORY, never active work.
	gs.reset_new_game("委托历史", "boy", "spring", "sunny")
	gs.active_quests.clear()
	for i in range(40):
		gs.active_quests.append({"id": "old_%d" % i, "type": "harvest", "title": "旧%d" % i, "target": 1, "goal": 1, "progress": 1, "status": "completed", "reward_coins": 0, "reward": 0})
	gs.active_quests.append({"id": "live_ship", "type": "ship", "title": "进行中", "target": 5, "goal": 5, "progress": 0, "status": "active", "reward_coins": 0, "reward": 0})
	gs.advance_quests("ship", 1)
	var completed := 0
	var ids: Array[String] = []
	for q in gs.active_quests:
		var qd: Dictionary = q
		ids.append(str(qd.get("id", "")))
		if str(qd.get("status", "")) != "active":
			completed += 1
	_assert_eq(completed, gs.MAX_QUEST_HISTORY, "Completed quest history is capped")
	_assert_true(ids.has("live_ship"), "Active work survives the history trim")
	_assert_true(ids.has("old_39"), "The newest completed row is kept")
	_assert_true(not ids.has("old_0"), "The oldest completed row is dropped")
	var board := (load("res://scenes/ui/quest_board.tscn") as PackedScene).instantiate()
	root.add_child(board)
	await process_frame
	board.call("open_board", "journal")
	await process_frame
	var active_rows := board.get_node("Root/Panel/Margin/VBox/ActiveScroll/ActiveRows") as VBoxContainer
	_assert_eq(active_rows.get_child_count(), gs.MAX_QUEST_HISTORY + 1, "The journal renders the capped list")
	board.call("_close")
	await process_frame
	gs.active_quests.clear()
	_reset_ui_state()


func _test_vfx_lifecycle_guards2() -> void:
	_reset_ui_state()
	# A soft shadow authored at a negative z_index used to be forced to -2 in
	# _ready(). Every world scene draws its opaque ground TileMapLayer at
	# z_index 0 and the actor/prop roots are z_index 0 too, so every player,
	# tree and cottage shadow was drawn *behind* the ground tiles: the node
	# existed, stayed visible, and never rendered on any map.
	var abs_z := func(item: CanvasItem):
		var z: int = item.z_index
		if not item.z_as_relative:
			return z
		var n := item.get_parent() as CanvasItem
		while n != null:
			z += n.z_index
			if not n.z_as_relative:
				break
			n = n.get_parent() as CanvasItem
		return z

	var shadow_script := load("res://scripts/utils/soft_shadow.gd")
	var ground := TileMapLayer.new()   # z_index 0, like GroundLayer in every map
	root.add_child(ground)
	var prop := Node2D.new()
	root.add_child(prop)
	var authored: Node2D = shadow_script.new()
	authored.z_index = -2
	prop.add_child(authored)
	var raised: Node2D = shadow_script.new()
	raised.z_index = 3
	prop.add_child(raised)
	await process_frame
	_assert_eq(int(abs_z.call(ground)), 0, "Reference ground layer is at z_index 0")
	_assert_eq(int(abs_z.call(authored)), 0, "A scene-authored shadow z_index -2 is lifted into the ground bucket")
	_assert_true(int(abs_z.call(authored)) >= int(abs_z.call(ground)), "Soft shadow is not drawn behind the ground tiles")
	_assert_eq(int(abs_z.call(raised)), 3, "A deliberately raised shadow z_index is kept")

	var shadow_player := (load("res://scenes/entities/player.tscn") as PackedScene).instantiate()
	root.add_child(shadow_player)
	await process_frame
	var player_shadow := shadow_player.get_node_or_null("Shadow") as CanvasItem
	_assert_true(player_shadow != null, "Player still carries its soft ground shadow")
	if player_shadow != null:
		_assert_true(int(abs_z.call(player_shadow)) >= int(abs_z.call(ground)),
			"Player shadow draws above the z_index 0 ground layer (z=%d)" % int(abs_z.call(player_shadow)))
	shadow_player.queue_free()
	prop.queue_free()
	ground.queue_free()
	await process_frame
	_reset_ui_state()


func _test_weather_particle_guards() -> void:
	_reset_ui_state()
	var prev_season: String = gs.current_season
	var prev_weather: String = gs.current_weather
	gs.set_season("spring", false)
	gs.set_weather("sunny", false)
	var yard := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard)
	await process_frame
	await process_frame
	if dm.is_active:
		dm.force_close()
		await process_frame
	var wfx := yard.get_node_or_null("SeasonalWeatherFX")
	_assert_true(wfx != null, "cottage_yard mounts SeasonalWeatherFX")
	if wfx == null:
		gs.set_season(prev_season, false)
		gs.set_weather(prev_weather, false)
		return
	var hud := yard.get_node_or_null("HUD") as CanvasLayer
	_assert_true(hud != null and hud.layer > wfx.layer,
		"weather overlay layer %d stays under the HUD layer %d" % [wfx.layer, hud.layer if hud != null else -1])
	var canvas_children: int = wfx.get_child_count()
	var raindrops: int = (wfx.get("_raindrops") as Array).size()
	var snowflakes: int = (wfx.get("_snowflakes") as Array).size()

	# A weather signal must retarget the pool on a scene that never reloads.
	gs.set_weather("rainy", false)
	await create_timer(1.2).timeout
	_assert_eq(wfx.get("_target_w_weather"), Vector4(0.0, 0.0, 1.0, 0.0), "weather signal retargets rain while the yard stays loaded")
	_assert_true(float((wfx.get("_w_weather") as Vector4).z) > 0.6, "rain weight converges after 1.2s")
	_assert_true(float(wfx.get("_snow_weather")) < 0.01, "rainy weather clears snow intensity")

	# MP day sync path: one world snapshot while the same map is up must switch both season and weather.
	sm.apply_world_state({"current_season": "winter", "current_weather": "heavy_snow"}, true)
	await create_timer(1.2).timeout
	_assert_eq(wfx.get("_target_weights"), Vector4(0.0, 0.0, 0.0, 1.0), "day sync retargets winter")
	_assert_true(float(wfx.get("_target_snow_weather")) > 0.99, "day sync retargets heavy snow")
	_assert_true(float(wfx.get("_snow_weather")) > 0.6, "heavy snow intensity converges")
	_assert_true(float((wfx.get("_weights") as Vector4).w) > 0.6, "winter season weight converges")

	# Winter owns the season: the autumn leaf pool must not keep animating.
	wfx.set("_weights", Vector4(0.0, 0.0, 0.0, 1.0))
	wfx.set("_target_weights", Vector4(0.0, 0.0, 0.0, 1.0))
	var leaves: Array = wfx.get("_autumn_leaves")
	var leaf_start := Vector2(float(leaves[0]["x"]), float(leaves[0]["y"]))
	await create_timer(0.4).timeout
	var leaf_now := Vector2(float(leaves[0]["x"]), float(leaves[0]["y"]))
	_assert_true(leaf_start.distance_to(leaf_now) < 0.01,
		"autumn leaves stay still in winter (moved %.3f px)" % leaf_start.distance_to(leaf_now))

	# Weather churn must not leak canvas or particle nodes.
	for i in range(20):
		wfx.set_immediate_weather(str(gs.WEATHERS[i % gs.WEATHERS.size()]))
		await process_frame
	_assert_eq(wfx.get_child_count(), canvas_children, "20 weather swaps keep one WeatherCanvas child")
	_assert_eq((wfx.get("_raindrops") as Array).size(), raindrops, "20 weather swaps keep the raindrop pool stable")
	_assert_eq((wfx.get("_snowflakes") as Array).size(), snowflakes, "20 weather swaps keep the snowflake pool stable")

	yard.queue_free()
	await process_frame
	await process_frame

	# Interiors must never mount the outdoor weather layer.
	for scene_id in ["cottage_interior", "mine"]:
		var indoor := (load("res://scenes/world/%s.tscn" % scene_id) as PackedScene).instantiate()
		root.add_child(indoor)
		await process_frame
		_assert_true(indoor.get_node_or_null("SeasonalWeatherFX") == null, "%s does not mount outdoor weather particles" % scene_id)
		if dm.is_active:
			dm.force_close()
		indoor.queue_free()
		await process_frame
	gs.set_season(prev_season, false)
	gs.set_weather(prev_weather, false)
	_reset_ui_state()
	await process_frame


func _test_ski_race_guards() -> void:
	# Gate detection used a 28 px half-width while the flag posts stand at ±18,
	# so the 6 px seam between the alternating rows — exactly the race start x —
	# sat inside two gates at once. Letting the downhill drift carry the player
	# down without input collected all 6 gates (probe: 6/6, finish 7.68 s). Now a
	# gate only counts between its own two posts.
	_reset_ui_state()
	if bool(dm.get("is_active")):
		dm.force_close()
	var prev_scene_id := str(gs.current_scene_id)
	gs.reset_new_game("回转旗门守卫", "girl", "winter", "sunny")
	gs.current_scene_id = "tiny_ski"
	var ski_map := (load("res://scenes/world/tiny_ski.tscn") as PackedScene).instantiate()
	root.add_child(ski_map)
	await process_frame
	await physics_frame
	var ctrl := ski_map.get_node("YSortRoot/SkiSlalomController")
	var sp := ski_map.get_node("YSortRoot/Player") as CharacterBody2D
	var centers: Array = ctrl.get("_gate_centers")
	var start_x := float((ctrl.get("race_start_pos") as Vector2).x)
	_assert_eq(centers.size(), 6, "The slalom course mounts six gates")

	ctrl.call("start_race", sp)
	var gate0: Vector2 = centers[0]
	sp.global_position = Vector2(start_x, gate0.y)
	ctrl.call("_process", 0.016)
	_assert_eq(int(ctrl.get("gates_passed")), 0,
		"Skiing the seam beside gate 1 (outside its posts) does not collect it")
	sp.global_position = gate0
	ctrl.call("_process", 0.016)
	_assert_eq(int(ctrl.get("gates_passed")), 1,
		"A gate still counts when the racer passes between its posts")

	# The old box let the downhill-only line collect every gate. Sweep each row
	# on that line: the run must stay imperfect.
	ctrl.call("start_race", sp)
	for i in range(centers.size()):
		var row: Vector2 = centers[i]
		sp.global_position = Vector2(start_x, row.y)
		ctrl.call("_process", 0.016)
	_assert_true(int(ctrl.get("gates_passed")) < centers.size(),
		"The start-line seam cannot light all six gates without steering through them")

	ctrl.set("race_active", false)
	sp.set("is_skiing", false)
	ski_map.queue_free()
	await process_frame
	gs.current_scene_id = prev_scene_id
	_reset_ui_state()


func _hud_rect(node: Node) -> Rect2:
	var c := node as Control
	return Rect2(c.global_position, c.size)


func _hud_overlaps(a: Rect2, b: Rect2) -> bool:
	var hit := a.intersection(b)
	return hit.size.x > 0.5 and hit.size.y > 0.5


func _hud_inside(inner: Rect2, outer: Rect2, pad: float) -> bool:
	return inner.position.x >= outer.position.x + pad - 0.5 and inner.position.y >= outer.position.y + pad - 0.5 \
		and inner.end.x <= outer.end.x - pad + 0.5 and inner.end.y <= outer.end.y - pad + 0.5


func _test_hud_layout_720_guards() -> void:
	_reset_ui_state()
	var gs := root.get_node("GameState")
	var nm_hud := root.get_node("NetworkManager")
	nm_hud.call("disconnect_from_server")
	# canvas_items + expand never makes the logical viewport smaller than
	# 1280x720: 1920x1080 renders at 1280x720, while 960x600 and 1280x800 both
	# render at 1280x800. SubViewports give those two logical sizes without
	# resizing the real window out from under the rest of the suite.
	nm_hud.set("mode", 1) # NetworkManager.NetMode.CLIENT: chat log + sleep bar exist
	var panels := ["Root/TopLeftCard", "Root/AreaBanner", "ToastLayer/ToastPill", "Root/ClockPanel",
		"Root/TopRightBar", "Root/ToolBeltBg", "Root/ActionRow", "Root/ActiveToolBanner",
		"Root/VitalityDock", "Root/SleepVoteBar", "Root/MPChatPanel"]
	for logical in [Vector2i(1280, 720), Vector2i(1280, 800)]:
		var sv := SubViewport.new()
		sv.size = logical
		root.add_child(sv)
		var hud := (load("res://scenes/ui/hud.tscn") as PackedScene).instantiate()
		sv.add_child(hud)
		await process_frame
		await process_frame
		hud.call("set_ski_timer_state", true, 33.3, 2, 6)
		hud.call("_on_mp_sleep_votes_changed", 1, 2)
		hud.call("_flash_active_tool_banner")
		hud.call("show_toast", "名字已被占用，已改为 小明#2")
		await create_timer(0.4).timeout
		var win := Rect2(Vector2.ZERO, Vector2(sv.size))
		var rects := {}
		for path in panels:
			var node: Control = hud.get_node_or_null(path)
			_assert_true(node != null, "HUD has %s" % path)
			if node != null:
				rects[path] = _hud_rect(node)
				_assert_true(_hud_inside(rects[path], win, 6.0),
					"%s stays inside %s (%s)" % [path, logical, rects[path]])
		if rects.size() < panels.size():
			hud.queue_free()
			sv.queue_free()
			await process_frame
			continue
		# Top-right buttons sit below the clock card instead of on it.
		_assert_true(not _hud_overlaps(rects["Root/TopRightBar"], rects["Root/ClockPanel"]),
			"TopRightBar clears ClockPanel at %s" % logical)
		# Hotbar: every slot's bottom edge is on screen.
		var slots := hud.get_node("Root/ActionRow/HotbarRow")
		for slot in slots.get_children():
			var sr := _hud_rect(slot)
			_assert_true(sr.size.x > 1.0 and sr.end.y <= win.end.y - 8.0,
				"Hotbar slot %s is not cut off at the bottom of %s" % [slot.name, logical])
		# Toast pill: centered, fully on screen, and clear of the tool banner.
		_assert_true(rects["ToastLayer/ToastPill"].position.x >= 8.0 and rects["ToastLayer/ToastPill"].end.x <= win.end.x - 8.0,
			"Toast pill is fully on screen at %s" % logical)
		_assert_true(not _hud_overlaps(rects["ToastLayer/ToastPill"], rects["Root/ActiveToolBanner"]),
			"Toast pill clears the tool banner at %s" % logical)
		# Sleep vote bar: the bottom-center stack is hotbar / tool banner / toast,
		# so a vote banner placed in the tool banner lane drew over its text.
		_assert_true(not _hud_overlaps(rects["Root/SleepVoteBar"], rects["Root/ActiveToolBanner"]),
			"Sleep vote bar does not overlap the tool banner at %s (%s)" % [logical, rects["Root/SleepVoteBar"].intersection(rects["Root/ActiveToolBanner"])])
		_assert_true(not _hud_overlaps(rects["Root/SleepVoteBar"], rects["ToastLayer/ToastPill"]),
			"Sleep vote bar does not overlap the toast pill at %s" % logical)
		_assert_true(not _hud_overlaps(rects["Root/SleepVoteBar"], rects["Root/MPChatPanel"]),
			"Sleep vote bar does not overlap the chat log at %s" % logical)
		_assert_true(not _hud_overlaps(rects["Root/VitalityDock"], rects["Root/ToolBeltBg"]),
			"Vitality dock does not overlap the tool belt at %s" % logical)
		hud.queue_free()
		sv.queue_free()
		await process_frame
	nm_hud.set("mode", 0)
	gs.current_scene_id = "station_path"
	_reset_ui_state()


func _test_bars_guards() -> void:
	# DayClockBar: the dial's 06:00 and 02:00 ends sit exactly on the dome's
	# diameter, where the rim and the wooden plinth are painted, and both are
	# reachable every day (get_clock_ratio() is exactly 0.0 at 06:00 and exactly
	# 1.0 at 02:00). Mapping them straight onto the horizon buried the sun/moon
	# marker half inside the base, so the sweep is inset by one marker radius at
	# each end: the whole marker must stay inside the dome for every ratio, at
	# the production size and on a squeezed dial.
	var clock := DayClockBar.new()
	root.add_child(clock)
	for clock_size in [Vector2(74, 66), Vector2(120, 70), Vector2(46, 40)]:
		clock.size = clock_size
		for i in range(21):
			var r := float(i) / 20.0
			clock.set_clock(r, "上午")
			var center: Vector2 = clock.dome_center()
			var marker: float = clock.hand_marker_radius()
			var tip: Vector2 = clock.hand_tip()
			_assert_true(tip.y + marker <= center.y + 0.01, "Clock hand marker stays out of the plinth at %.2f for %s" % [r, str(clock_size)])
			_assert_true(tip.distance_to(center) + marker <= clock.dome_sky_radius() + 0.01, "Clock hand marker stays inside the dome at %.2f for %s" % [r, str(clock_size)])
	# The inset must not squash the dial: the ends still point sideways, no more
	# than one marker radius above the horizon, and noon still points straight up.
	clock.size = Vector2(74, 66)
	clock.set_clock(0.0, "清晨")
	var start_tip: Vector2 = clock.hand_tip()
	var dial_center: Vector2 = clock.dome_center()
	clock.set_clock(1.0, "深夜")
	var end_tip: Vector2 = clock.hand_tip()
	var marker_r: float = clock.hand_marker_radius()
	_assert_true(start_tip.x < dial_center.x and end_tip.x > dial_center.x, "Clock hand ends point to opposite sides of the dial")
	_assert_true(dial_center.y - start_tip.y <= marker_r + 0.01 and dial_center.y - end_tip.y <= marker_r + 0.01, "Clock hand ends still rest on the horizon instead of climbing the dome")
	clock.set_clock(0.5, "正午")
	var noon_tip: Vector2 = clock.hand_tip()
	_assert_true(absf(noon_tip.x - dial_center.x) < 0.01 and noon_tip.y < dial_center.y, "Clock hand still points straight up at noon")
	# Clamping keeps holding: a NaN clock never reaches the draw pass as a
	# non-finite needle, and the hand stays inside the dial.
	clock.set_clock(NAN, "深夜")
	_assert_true(is_finite(clock.ratio) and is_finite(clock.hand_tip().y), "Clock keeps a finite hand for a NaN ratio")
	clock.set_clock(9.0, "深夜")
	_assert_eq(clock.ratio, 1.0, "Clock clamps a ratio above 1.0")
	await process_frame
	clock.free()

	# StatBar: no hostile input may produce a non-finite ratio (a NaN ratio drew
	# no liquid at all and killed the low-value pulse) or let the fill spill out
	# of [0, 1].
	var bar := StatBar.new()
	bar.size = Vector2(28, 140)
	bar.vertical = true
	root.add_child(bar)
	bar.set_values(NAN, 100.0)
	_assert_eq(bar.get_ratio(), 0.0, "Stat bar turns a NaN value into an empty bar")
	bar.set_values(INF, 100.0)
	_assert_eq(bar.get_ratio(), 1.0, "Stat bar reads +INF as full")
	bar.set_values(-INF, 100.0)
	_assert_eq(bar.get_ratio(), 0.0, "Stat bar reads -INF as empty")
	bar.set_values(-5.0, 100.0)
	_assert_eq(bar.get_ratio(), 0.0, "Stat bar clamps a negative value to empty")
	bar.set_values(50.0, 100.0)
	bar.set_values(50.0, 0.0)
	_assert_true(is_finite(bar.get_ratio()) and bar.get_ratio() >= 0.0 and bar.get_ratio() <= 1.0, "Stat bar keeps a zero maximum inside [0, 1]")
	bar.set_values(NAN, -20.0)
	_assert_true(is_finite(bar.max_value) and bar.get_ratio() >= 0.0 and bar.get_ratio() <= 1.0, "Stat bar keeps a finite ratio for a NaN value on a negative maximum")
	bar.set_values(50.0, 100.0)
	await process_frame
	bar.vertical = false
	await process_frame
	bar.free()


func _test_drag_preview_guards() -> void:
	# Drag/drop contract: a slot only offers drag data when it holds a real item,
	# the payload carries the source's own id (never re-derived from a target
	# index), drops consume nothing, cancelled/rebuilding drags leave no nodes
	# behind, and custom row-card padding never mutates the shared card style.
	_reset_ui_state()
	gs.reset_new_game("拖拽预览守卫", "boy", "spring", "sunny", false)
	gs.add_item("carrot", 2)
	var bp := (load("res://scenes/ui/backpack_modal.tscn") as PackedScene).instantiate()
	root.add_child(bp)
	await process_frame
	bp.call("open_modal")
	await process_frame
	var grid := bp.get_node("Root/CenterPanel/Margin/VBox/GridBoard/Scroll/ItemGrid")
	var hot_row := bp.get_node("Root/CenterPanel/Margin/VBox/HotbarBoard/HotbarRow")
	var carrot_slot := grid.get_node("ItemSlot_carrot") as Button
	var empty_slot := grid.get_node("ItemSlot_pumpkin") as Button
	var sink := hot_row.get_node("HotbarSlot_0") as Button
	_assert_eq(gs.get_item_count("pumpkin"), 0, "The probe starts with an empty pumpkin slot")
	_assert_true(empty_slot._get_drag_data(Vector2.ZERO) == null, "An empty slot offers no drag payload")
	_assert_eq(int(carrot_slot.get("item_count")), 2, "The carrot slot carries its live count")
	var orphan_count := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	var payload: Dictionary = carrot_slot._get_drag_data(Vector2.ZERO)
	_assert_eq(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), orphan_count,
		"Inspecting a drag payload outside a drag does not orphan a preview")
	carrot_slot.force_drag(payload, null)
	_assert_eq(carrot_slot._get_drag_data(Vector2.ZERO), payload, "A live drag offers the same payload")
	root.gui_cancel_drag()
	await process_frame
	_assert_eq(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), orphan_count,
		"Cancelling a live drag releases its preview")
	_assert_eq(str(payload.get("item_id", "")), "carrot", "The drag payload carries the source slot's item id")
	_assert_eq(int(payload.get("index", -1)), int(carrot_slot.get("slot_index")), "The payload keeps the source grid index")
	sink._drop_data(Vector2.ZERO, payload)
	await process_frame
	_assert_eq(gs.get_hotbar_id(0), "carrot", "Dropping the payload assigns that exact item")
	_assert_eq(gs.get_item_count("carrot"), 2, "Assigning the hotbar consumes nothing")
	# The drop rebuilt the grid; the old slot node is gone. Re-acquire it before
	# connecting (touching a freed node here printed a script error).
	carrot_slot = grid.get_node("ItemSlot_carrot") as Button
	await process_frame
	var emitted: Array = []
	carrot_slot.swap_requested.connect(func(from_kind, from_index, to_kind, to_index, dragged) -> void:
		emitted.append([str(from_kind), int(from_index), str(to_kind), int(to_index), str(dragged)]))
	carrot_slot._drop_data(Vector2.ZERO, {"kind": "hotbar", "index": 0, "item_id": "carrot"})
	await process_frame
	_assert_eq(emitted.size(), 1, "One drop emits exactly one swap request")
	_assert_eq(str(emitted[0][0]) + "," + str(emitted[0][2]), "hotbar,item", "A drop reports the source kind then the target kind")
	_assert_eq(str(emitted[0][4]), "carrot", "The drop forwards the dragged item id, not the target slot's id")
	_assert_eq(gs.get_hotbar_id(0), "", "Dragging a hotbar slot onto the grid clears that hotbar slot")
	var nodes_before := get_node_count()
	for _i in range(5):
		bp.call("_rebuild_grid")
		await process_frame
	_assert_eq(get_node_count(), nodes_before, "Bag refreshes free their slots instead of stacking duplicates")
	var holder := Control.new()
	root.add_child(holder)
	holder.add_child(UiThemeHelper.wrap_row_card(Label.new()))
	var custom_card: PanelContainer = UiThemeHelper.wrap_row_card(Label.new(), 4, 6)
	holder.add_child(custom_card)
	var custom_style := custom_card.get_theme_stylebox("panel") as StyleBoxTexture
	var shared_style: StyleBoxTexture = UiThemeHelper.get_row_card_style()
	_assert_true(custom_style != shared_style, "Custom padding clones the shared row-card style")
	_assert_eq(int(custom_style.content_margin_left), 4, "A custom-padded card honours its own padding")
	_assert_eq(int(shared_style.content_margin_left), 12, "A custom-padded card leaves the cached card style untouched")
	holder.queue_free()
	bp.call("close_modal")
	root.remove_child(bp)
	bp.queue_free()
	_reset_ui_state()
	await process_frame


func _test_shop_mp_guards() -> void:
	# A server tool_levels delta (NetworkManager.rpc_sync_player_delta) writes
	# GameState.tool_levels and emits tool_changed -- not tools_changed. The
	# smithy only listened for the latter, so a synced upgrade left the row
	# offering the tier the tool had already reached, and at the cap the button
	# still offered an upgrade the server silently drops.
	var nm_shop := root.get_node("NetworkManager")
	nm_shop.call("disconnect_from_server")
	_reset_ui_state()
	gs.reset_new_game("联机铁匠铺守卫", "boy", "spring", "sunny")
	gs.inventory.clear()
	gs.inventory_order.clear()
	gs.coins = 5000
	gs.add_item("rock", 9)
	gs.add_item("iron_ore", 9)
	gs.add_item("crystal_gem", 9)
	gs.unlock_tool("pickaxe")
	var shop := (load("res://scenes/ui/tool_shop.tscn") as PackedScene).instantiate()
	root.add_child(shop)
	await process_frame
	shop.call("open_shop")
	await process_frame
	var btn: Button = (shop.get("_action_buttons") as Dictionary).get("pickaxe") as Button
	_assert_true(btn.text.contains("铜制"), "An un-upgraded pickaxe offers the 铜制 tier")
	_assert_true(not btn.disabled, "The offered upgrade stays clickable with enough coins and stone")

	# Server syncs the tool to 铜制: the row must offer 铁制, not the tier just bought.
	gs.tool_levels["pickaxe"] = 1
	gs.tool_changed.emit(gs.active_tool)
	await process_frame
	btn = (shop.get("_action_buttons") as Dictionary).get("pickaxe") as Button
	_assert_true(btn.text.contains("铁制"), "A synced level delta moves the row to the next tier")
	_assert_true(not btn.text.contains("铜制"), "The row stops offering the tier the server already granted")

	# Server syncs the tool to 铱制 (the cap): no phantom upgrade may remain.
	gs.tool_levels["pickaxe"] = gs.TOOL_TIER_NAMES.size() - 1
	gs.tool_changed.emit(gs.active_tool)
	await process_frame
	btn = (shop.get("_action_buttons") as Dictionary).get("pickaxe") as Button
	_assert_eq(btn.text, "已达最高等级", "A synced max level retitles the row instead of offering a phantom tier")
	_assert_true(btn.disabled, "The capped tool's button is not clickable")
	_assert_eq((shop.get("_action_buttons") as Dictionary).size(), 6, "The sync rebuild leaves one button per tool")
	shop.call("_close")
	await process_frame
	_reset_ui_state()


func _test_mine_ladder_floor_guards() -> void:
	_reset_ui_state()
	var scn := root.get_node("SceneManager")
	var mine_scene := load("res://scenes/world/mine.tscn") as PackedScene
	var ladder_scene := load("res://scenes/entities/mine_ladder.tscn") as PackedScene
	var floor_before := int(gs.mine_floor)
	var deepest_before := int(gs.mine_deepest)
	gs.gather_cooldowns.clear()
	gs.mine_ladders.clear()

	# The deepest floor has nowhere left to go: a rock broken there used to drop
	# a ladder whose toast promised "走近按 E 下到更深一层" (E then only said
	# "already the deepest") and saved that dead ladder into mine_ladders[999]
	# for every later visit.
	gs.enter_mine_floor(999)
	var toasts: Array[String] = []
	var spy := func(text: String) -> void: toasts.append(text)
	gs.toast_requested.connect(spy)
	var cap := mine_scene.instantiate()
	root.add_child(cap)
	await process_frame
	var entry_toast := ""
	for text in toasts:
		if text.contains("矿洞第 999 层"):
			entry_toast = text
	_assert_true(not entry_toast.contains("敲碎岩石"), "Floor 999 does not advertise a ladder that cannot exist (%s)" % entry_toast)
	toasts.clear()
	var cap_total := int(cap.get("_rocks_total"))
	for i in range(cap_total - 2):
		cap.call("_on_rock_gathered", "boulder", "boulder_med", Vector2(100, 100), "mine_999_rock_%d" % i)
	await process_frame
	_assert_eq(int(cap.get("_rocks_cleared")), cap_total - 2, "Floor 999 rocks still break and count")
	_assert_true(cap.get_node_or_null("YSortRoot/MineLadder") == null, "Breaking rocks on floor 999 drops no ladder")
	_assert_true(not gs.mine_ladders.has(999), "Floor 999 saves no ladder")
	var ladder_toast := false
	for text in toasts:
		if text.contains("木梯"):
			ladder_toast = true
	_assert_true(not ladder_toast, "Floor 999 never announces a ladder")
	# A server/late-joiner sync still claims the floor has a ladder, and an older
	# save may already hold mine_ladders[999]: neither may put one back.
	cap.call("_on_mp_mine_floor_synced", 999, {"broken_rocks": {}, "has_ladder": true, "ladder_pos": Vector2(120, 120)})
	cap.call("_on_mp_mine_rock_broken", 999, "mine_999_rock_9", Vector2(120, 120))
	await process_frame
	_assert_true(cap.get_node_or_null("YSortRoot/MineLadder") == null, "A floor sync cannot plant a ladder on floor 999")
	gs.record_mine_ladder(999, Vector2(120, 120))
	cap.queue_free()
	await process_frame
	var restored := mine_scene.instantiate()
	root.add_child(restored)
	await process_frame
	_assert_true(restored.get_node_or_null("YSortRoot/MineLadder") == null, "A saved floor-999 ladder is not restored")
	restored.queue_free()
	await process_frame
	gs.toast_requested.disconnect(spy)
	gs.mine_ladders.clear()

	# The ladder node itself: at the cap it must not move the floor, and a save
	# holding a floor past the cap must not be pulled *up* to the clamped 999.
	gs.enter_mine_floor(999)
	var cap_ladder := ladder_scene.instantiate()
	root.add_child(cap_ladder)
	_assert_true(str(cap_ladder.call("get_interaction_prompt")).contains("最深处"), "Cap ladder prompt says deepest")
	cap_ladder.call("interact", null)
	_assert_eq(int(gs.mine_floor), 999, "Cap ladder leaves the floor at 999")
	cap_ladder.queue_free()
	await process_frame
	gs.mine_floor = 1500
	var deep_ladder := ladder_scene.instantiate()
	root.add_child(deep_ladder)
	deep_ladder.call("interact", null)
	_assert_eq(int(gs.mine_floor), 1500, "An over-cap saved floor is not teleported up to 999")
	deep_ladder.queue_free()
	await process_frame

	# Mid-transition the ladder is still in the tree for a moment; pressing E
	# there used to bump the floor counter without ever loading that floor.
	gs.enter_mine_floor(8)
	var busy_ladder := ladder_scene.instantiate()
	root.add_child(busy_ladder)
	scn.is_transitioning = true
	busy_ladder.call("interact", null)
	scn.is_transitioning = false
	_assert_eq(int(gs.mine_floor), 8, "Ladder pressed mid-transition does not bump the floor")
	busy_ladder.queue_free()
	await process_frame

	# The floor just above the cap still descends.
	gs.enter_mine_floor(998)
	var near_ladder := ladder_scene.instantiate()
	root.add_child(near_ladder)
	_assert_true(str(near_ladder.call("get_interaction_prompt")).contains("999"), "Floor 998 still offers floor 999")
	near_ladder.queue_free()
	await process_frame

	gs.mine_floor = floor_before
	gs.mine_deepest = deepest_before
	gs.gather_cooldowns.clear()
	gs.mine_ladders.clear()
	scn.is_transitioning = false
	_reset_ui_state()


func _test_portal_elevator_guards() -> void:
	var scene_mgr := root.get_node("SceneManager")
	_reset_ui_state()
	var prev_scene := str(gs.current_scene_id)
	var world := (load("res://scenes/world/mine.tscn") as PackedScene).instantiate()
	root.add_child(world)
	await process_frame
	await process_frame
	var player := world.get_node_or_null("YSortRoot/Player") as CharacterBody2D
	var elevator := world.get_node_or_null("YSortRoot/MineElevator")
	var portals := world.get_node_or_null("Portals")
	_assert_true(elevator != null and portals != null, "Probe mine mounts its elevator and portal root")
	var count_uis := func() -> int:
		var n := 0
		for child in world.get_children():
			if child.get_script() != null and str(child.get_script().resource_path).ends_with("mine_elevator_ui.gd"):
				n += 1
		return n

	# 1. A fade already owns the screen: no panel may mount on the dying scene.
	scene_mgr.set("is_transitioning", true)
	elevator.call("interact", player)
	await process_frame
	_assert_eq(count_uis.call(), 0, "An elevator interaction during a fade mounts no panel")
	_assert_true(not paused, "A refused elevator interaction leaves the tree running")
	scene_mgr.set("is_transitioning", false)

	# 2. The normal path still opens exactly one panel and closing it releases the pause.
	elevator.call("interact", player)
	await process_frame
	_assert_eq(count_uis.call(), 1, "A normal elevator interaction mounts one panel")
	_assert_true(paused, "The elevator pauses the tree in single player")
	for child in world.get_children():
		if child.get_script() != null and str(child.get_script().resource_path).ends_with("mine_elevator_ui.gd"):
			child.call("_close")
	await process_frame
	_assert_eq(count_uis.call(), 0, "Closing the elevator frees its panel")
	_assert_true(not paused and not gs.has_open_modal(), "Closing the elevator releases the pause it took")

	# 3. A portal pointing at a removed map must not fade, freeze or half-travel.
	var bad := (load("res://scenes/entities/portal_zone.tscn") as PackedScene).instantiate() as Area2D
	bad.set("target_scene_id", "no_such_map")
	bad.set("target_spawn_name", "Nowhere")
	portals.add_child(bad)
	await process_frame
	bad.call("_on_body_entered", player)
	await process_frame
	await process_frame
	_assert_true(not bool(scene_mgr.get("is_transitioning")), "An unknown portal target starts no fade")
	_assert_eq(str(gs.current_scene_id), "mine", "An unknown portal target keeps the player in their map")
	var fade := scene_mgr.get("_fade_rect") as ColorRect
	_assert_true(fade == null or fade.color.a < 0.01, "An unknown portal target leaves no black fade behind")
	_assert_true(not paused, "An unknown portal target does not freeze the tree")

	# 4. A doorway must not fire while the elevator panel owns the screen.
	var door := (load("res://scenes/entities/portal_zone.tscn") as PackedScene).instantiate() as Area2D
	door.set("target_scene_id", "whispering_woods")
	door.set("target_spawn_name", "FromMine")
	portals.add_child(door)
	await process_frame
	var fired: Array[int] = [0]
	var counter := func(_sid: String) -> void: fired[0] += 1
	scene_mgr.scene_changed.connect(counter)
	elevator.call("interact", player)
	await process_frame
	door.global_position = player.global_position
	await create_timer(0.3).timeout
	_assert_eq(fired[0], 0, "A doorway does not travel the player while the elevator owns the screen")
	_assert_true(not bool(scene_mgr.get("is_transitioning")), "A doorway blocked by the elevator starts no fade")
	if scene_mgr.scene_changed.is_connected(counter):
		scene_mgr.scene_changed.disconnect(counter)
	for child in world.get_children():
		if child.get_script() != null and str(child.get_script().resource_path).ends_with("mine_elevator_ui.gd"):
			child.call("_close")
	await process_frame
	world.free()
	gs.current_scene_id = prev_scene
	_reset_ui_state()
	await process_frame


func _test_creation_overwrite_guards() -> void:
	# One save slot: "新的故事" silently kept the old file until the new game's
	# first save, then overwrote it. The creation modal now says so before the
	# player invests a day.
	var real_save := "user://cozy_zone_save.json"
	var backup_existed := FileAccess.file_exists(real_save)
	var backup := FileAccess.get_file_as_string(real_save) if backup_existed else ""
	_reset_ui_state()
	gs.reset_new_game("警告甲", "boy", "spring")
	gs.current_day = 5
	_assert_true(sm.save_game(Vector2(200.0, 140.0)), "The warning probe seeds a readable save")
	var ts := (load("res://scenes/ui/title_screen.tscn") as PackedScene).instantiate()
	root.add_child(ts)
	await process_frame
	ts.call("open_creation_modal")
	await process_frame
	var warn_label := ts.get_node("CreationModal/Panel/Margin/MainVBox/BottomActionRow/StatusLabel") as Label
	_assert_true(warn_label.text.contains("覆盖") and warn_label.text.contains("警告甲"),
		"The new-story modal names the save it will overwrite (%s)" % warn_label.text)
	ts.call("close_creation_modal")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(real_save))
	ts.call("open_creation_modal")
	await process_frame
	_assert_true(not warn_label.text.contains("覆盖"),
		"With no save the modal shows the neutral hint (%s)" % warn_label.text)
	ts.queue_free()
	await process_frame
	if backup_existed:
		var restore := FileAccess.open(real_save, FileAccess.WRITE)
		if restore != null:
			restore.store_string(backup)
			restore.close()
	elif FileAccess.file_exists(real_save):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(real_save))
	_reset_ui_state()
	await process_frame


func _test_daily_reset_guards() -> void:
	# A-1: the pause menu's season lock must actually freeze the season when the
	# calendar rolls past day 28. The date still loops and the farm day still runs.
	gs.reset_new_game("锁季", "girl", "spring", "sunny")
	gs.set_auto_season_cycle(false)
	gs.add_item("radish_seed", 1)
	_assert_true(gs.plant_crop("market_plot_radish", "radish"), "Locked-season radish is planted")
	_assert_true(gs.water_crop("market_plot_radish"), "Locked-season radish is watered")
	gs.current_day = 28
	gs.sleep_to_next_day()
	_assert_eq(gs.current_season, "spring", "Locked season does not flip on day-28 sleep")
	_assert_eq(gs.current_day, 1, "Locked calendar wraps day 28 to 1")
	_assert_true(gs.farm_plots.has("market_plot_radish"), "Locked season does not wither the in-season market crop")
	_assert_eq(int(gs.get_farm_plot("market_plot_radish").get("stage", -1)), 2, "Locked-season sleep still runs the farm day (fast-grow radish +2)")

	# A-2: with the cycle on, the same sleep still enters summer and withers the
	# spring market crop (the fix must not soften the normal seasonal rule).
	gs.reset_new_game("换季", "girl", "spring", "sunny")
	_assert_true(gs.auto_season_cycle, "reset_new_game re-enables the season cycle")
	gs.add_item("radish_seed", 1)
	_assert_true(gs.plant_crop("market_plot_radish", "radish"), "Unlocked radish is planted")
	_assert_true(gs.water_crop("market_plot_radish"), "Unlocked radish is watered")
	gs.current_day = 28
	gs.sleep_to_next_day()
	_assert_eq(gs.current_season, "summer", "Unlocked day-28 sleep enters summer")
	_assert_true(not gs.farm_plots.has("market_plot_radish"), "Unlocked wrap withers the spring market crop")

	# A-3: a normal sleep restores, grows, forecasts and re-rolls the board.
	gs.reset_new_game("日常", "girl", "spring", "sunny")
	gs.add_item("carrot_seed", 1)
	_assert_true(gs.plant_crop("yard_plot_carrot", "carrot"), "Daily carrot is planted")
	_assert_true(gs.water_crop("yard_plot_carrot"), "Daily carrot is watered")
	gs.energy = 17.0
	gs.health = 23.0
	gs.tomorrow_weather = "rainy"
	gs.sleep_to_next_day()
	_assert_true(is_equal_approx(gs.energy, gs.max_energy) and is_equal_approx(gs.health, gs.max_health),
		"Sleep restores energy and health")
	_assert_eq(int(gs.get_farm_plot("yard_plot_carrot").get("stage", -1)), 1, "Sleep advances watered crops")
	_assert_eq(gs.current_weather, "rainy", "Sleep applies yesterday's forecast")
	var day_tag := "_%d_%d_%d_" % [gs.current_year, gs.SEASONS.find(gs.current_season), gs.current_day]
	_assert_true(not gs.available_quests.is_empty()
		and str((gs.available_quests[0] as Dictionary).get("id", "")).find(day_tag) >= 0,
		"Sleep regenerates the daily board for the new date")

	# A-4: 2:00 AM pass-out settles shipping, charges 10% and reports both.
	gs.reset_new_game("过夜", "girl", "spring", "sunny")
	gs.coins = 200
	gs.add_item("carrot", 2)
	_assert_eq(gs.ship_item("carrot", 2), 2, "Shipping accepts 2 carrots")
	var pending: int = gs.get_shipping_pending_value()
	gs.set_clock(25 * 60 + 50)
	gs.tick_clock(gs.REAL_SECONDS_PER_CLOCK_TICK)
	var rep: Dictionary = gs.last_shipping_report
	_assert_eq(gs.current_day, 2, "2:00 AM passes out into the next day")
	_assert_eq(gs.times_passed_out, 1, "Pass-out increments the counter")
	_assert_true(bool(rep.get("pass_out", false)) and not bool(rep.get("slept", true)),
		"Pass-out report is flagged as a pass-out, not a sleep")
	_assert_eq(int(rep.get("gold_lost", -1)), 20, "Pass-out report charges 10% of the wallet")
	_assert_eq(int(rep.get("total", -1)), pending, "Pass-out report settles the shipping bin")
	_assert_eq(gs.coins, 200 - 20 + pending, "Pass-out wallet = wallet - loss + shipping")
	_assert_eq(gs.shipping_bin.size(), 0, "Pass-out clears the shipping bin")
	gs.reset_new_game("回收", "girl", "spring", "sunny")
	_reset_ui_state()


func _test_exit_cleanup_guards() -> void:
	_reset_ui_state()
	var nm := root.get_node("NetworkManager")
	nm.call("disconnect_from_server")
	var world := (load("res://scenes/world/station_path.tscn") as PackedScene).instantiate()
	root.add_child(world)
	await process_frame
	await process_frame
	if dm.is_active:
		dm.force_close()
		await process_frame
	var overlays := [
		["res://scenes/ui/seed_shop.tscn", "open_shop"],
		["res://scenes/ui/tool_shop.tscn", "open_shop"],
		["res://scenes/ui/cooking_pot.tscn", "open_shop"],
		["res://scenes/ui/crafting_menu.tscn", "open_shop"],
		["res://scenes/ui/community_center.tscn", "open_shop"],
		["res://scenes/ui/mine_elevator_ui.tscn", "open_shop"],
		["res://scenes/ui/fishing_minigame.tscn", "start"],
		["res://scenes/ui/day_summary.tscn", "show_report"],
		["res://scenes/ui/quest_board.tscn", "open_board"],
		["res://scenes/ui/backpack_modal.tscn", "open_modal"],
	]
	for raw in overlays:
		nm.set("mode", 1) # NetworkManager.NetMode.CLIENT
		var node := (load(str(raw[0])) as PackedScene).instantiate()
		world.add_child(node)
		await process_frame
		if str(raw[1]) == "start":
			node.call("start", "fish", "鲜鱼", 0.5)
		elif str(raw[1]) == "show_report":
			node.call("show_report", {"items": [], "total": 0, "count": 0, "slept": true, "pass_out": false, "gold_lost": 0},
				gs.get_date_text(), gs.get_weekday_name())
		else:
			node.call(str(raw[1]))
		_assert_true(gs.has_open_modal(), "%s owns a modal before the drop" % str(raw[0]))
		world.call("_on_mp_disconnected", "断线测试")
		await process_frame
		await process_frame
		_assert_true(not gs.has_open_modal(), "%s: no modal key survives the drop" % str(raw[0]))
		_assert_true(not paused, "%s: tree pause released on the drop" % str(raw[0]))
		_assert_true(not is_instance_valid(node) or not node.visible, "%s: overlay closed on the drop" % str(raw[0]))
		_reset_ui_state()
	nm.set("mode", 1)
	var pause: Node = null
	for c in world.get_children():
		if c.has_method("toggle_menu"):
			pause = c
			break
	_assert_true(pause != null, "The world builds a pause menu")
	if pause != null:
		pause.call("open_menu")
		_assert_true(gs.has_open_modal(), "MP pause menu owns a modal")
		world.call("_on_mp_disconnected", "断线测试")
		await process_frame
		_assert_true(not gs.has_open_modal() and not bool(pause.get("visible")),
			"A drop closes the open pause menu and clears its modal")
		_assert_true(not paused, "A drop leaves the tree unpaused")
	world.free()
	nm.call("disconnect_from_server")
	_reset_ui_state()
	await process_frame


func _test_save_record_edges_guards() -> void:
	# A players/<uid>.json is untrusted: a hand-edited or backup-restored file can
	# carry any type. The server reads the record back with plain typed reads
	# (`var inv: Dictionary = rec.get("inventory", {})`), so one array-valued
	# "inventory" used to raise a runtime error inside the harvest/chest/shop
	# handler and silently swallow that player's action.
	var dir := "user://verify_r95_mp"
	var uid := "r95verify00000000000000000000001"
	var tok := "0123456789abcdef0123456789abcdef"
	var players_dir := dir.path_join("players")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(players_dir))
	var rec_path := players_dir.path_join("%s.json" % uid)
	var writer := FileAccess.open(rec_path, FileAccess.WRITE)
	writer.store_string(JSON.stringify({
		"version": 6, "player_uid": uid, "auth_token": tok, "player_name": 77,
		"player_gender": {"oops": 1}, "player_outfit_style": ["sunnyside"],
		"current_scene_id": {"scene": "mine"}, "player_pos": ["240", "190"],
		"use_saved_pos": "yes", "coins": {"gold": 5}, "mine_floor": {"floor": 3},
		"inventory": ["wood", "stone"], "inventory_order": {"a": 1},
		"hotbar_ids": {"0": "wood"}, "owned_tools": {"axe": true},
		"active_tool": ["axe"], "tool_levels": [1, 2, 3], "energy": "1e400",
		"max_energy": 1e400, "skills": [], "npc_friendship": ["a"],
		"affection": "lots", "npc_gifts_today": [], "animals_cared_today": ["x"],
		"active_quests": {"q1": {}}, "unlocked_codex": {"k": 1},
		"shipping_bin": [], "total_shipped_gold": "5", "times_passed_out": {},
		"heart_events_seen": {"a": 1}, "personal_story_flags": ["intro_seen"],
		"future_field": {"v": 2},
	}))
	writer.close()
	var rec: Dictionary = sm.load_mp_player(dir, uid)
	_assert_true(not rec.is_empty(), "R95: a wrong-typed record still loads (identity intact)")
	_assert_eq(typeof(rec.get("player_name")), TYPE_STRING, "R95: player_name is a String after load")
	_assert_eq(typeof(rec.get("coins")), TYPE_INT, "R95: coins is an int after load")
	_assert_eq(typeof(rec.get("energy")), TYPE_FLOAT, "R95: energy is a float after load")
	_assert_eq(typeof(rec.get("use_saved_pos")), TYPE_BOOL, "R95: use_saved_pos is a bool after load")
	for key in ["inventory", "skills", "tool_levels", "personal_story_flags"]:
		_assert_eq(typeof(rec.get(key)), TYPE_DICTIONARY, "R95: %s is a Dictionary after load" % key)
	for key in ["unlocked_codex", "hotbar_ids", "owned_tools", "inventory_order", "heart_events_seen"]:
		_assert_eq(typeof(rec.get(key)), TYPE_ARRAY, "R95: %s is an Array after load" % key)
	_assert_eq(typeof(rec.get("player_pos")), TYPE_DICTIONARY, "R95: a junk player_pos becomes a Dictionary")
	_assert_true((rec.get("player_pos") as Dictionary).is_empty(), "R95: a junk position is not moved to the origin")
	_assert_eq(int((rec.get("future_field") as Dictionary).get("v", 0)), 2, "R95: unknown record keys survive the load")
	var inv_read: Dictionary = rec.get("inventory", {})
	var skills_read: Dictionary = rec.get("skills", {})
	_assert_true(inv_read.is_empty() and skills_read.is_empty(),
		"R95: the server's typed reads of a loaded record do not abort")
	# Values stored as strings must still be usable by the action handlers.
	writer = FileAccess.open(rec_path, FileAccess.WRITE)
	writer.store_string(JSON.stringify({
		"version": 6, "player_uid": uid, "auth_token": tok, "player_name": "探查",
		"inventory": {"wood": 7, "stone": "3"}, "skills": {"farming": "12"}, "coins": "40",
	}))
	writer.close()
	rec = sm.load_mp_player(dir, uid)
	_assert_eq(int((rec.get("inventory") as Dictionary).get("stone", -1)), 3,
		"R95: a string inventory count loads as 3")
	_assert_eq(int((rec.get("skills") as Dictionary).get("farming", -1)), 12,
		"R95: a string skill xp loads as 12")
	_assert_eq(rec.get("coins"), 40, "R95: a string coin count loads as 40")
	# A self-written record must load back unchanged.
	var live: Dictionary = sm.serialize_local_player_record(uid, tok, Vector2(240.0, 190.0))
	writer = FileAccess.open(rec_path, FileAccess.WRITE)
	writer.store_string(JSON.stringify(live, "\t"))
	writer.close()
	_assert_eq(JSON.stringify(sm.load_mp_player(dir, uid)), JSON.stringify(live),
		"R95: a self-written record survives load unchanged")
	# Empty hotbar slots are positional: de-duplicating them moved a later item
	# into slot 0 (["", "carrot"] -> ["carrot"]).
	writer = FileAccess.open(rec_path, FileAccess.WRITE)
	writer.store_string(JSON.stringify({
		"version": 6, "player_uid": uid, "auth_token": tok, "player_name": "槽位",
		"hotbar_ids": ["", "carrot", "", "wood"],
	}))
	writer.close()
	rec = sm.load_mp_player(dir, uid)
	_assert_eq(JSON.stringify(rec.get("hotbar_ids")), JSON.stringify(["", "carrot", "", "wood"]),
		"R95: empty hotbar slots keep their position through the load")
	# Identity-less junk is quarantined instead of reaching rpc_hello.
	var junk_uid := "r95verify00000000000000000000002"
	writer = FileAccess.open(players_dir.path_join("%s.json" % junk_uid), FileAccess.WRITE)
	writer.store_string("{\"player_uid\": {}, \"auth_token\": []}")
	writer.close()
	_assert_true(sm.load_mp_player(dir, junk_uid).is_empty(), "R95: a record without identity loads as {}")
	_assert_true(sm.load_mp_player(dir.path_join("missing"), uid).is_empty(), "R95: an absent players dir loads as {}")
	# World: wrong-typed fields load, an unknown version is refused untouched.
	var world_path := dir.path_join("world.json")
	writer = FileAccess.open(world_path, FileAccess.WRITE)
	writer.store_string(JSON.stringify({
		"version": 6, "current_year": "many", "current_season": {"s": "winter"}, "current_day": [3],
		"farm_plots": {"p1": "junk"}, "placed_machines": ["machine", {"uid": 5, "machine_id": ["furnace"]}],
		"mine_ladders": {"1": "nope"}, "opened_chests": {"c": 1}, "best_ski_time": "1e400",
	}))
	writer.close()
	_assert_true(bool(sm.load_mp_world(dir)), "R95: a wrong-typed world.json still loads")
	_assert_true(is_finite(float(gs.best_ski_time)), "R95: a junk ski record stays finite")
	var season_before := str(gs.current_season)
	writer = FileAccess.open(world_path, FileAccess.WRITE)
	writer.store_string(JSON.stringify({"version": 99, "current_year": 9, "current_season": "winter", "current_day": 2}))
	writer.close()
	_assert_true(not bool(sm.load_mp_world(dir)), "R95: an unknown world version is rejected")
	_assert_eq(str(gs.current_season), season_before, "R95: a rejected world file touches no state")
	gs.reset_new_game("验证", "boy", "spring")
	# Cleanup: the quarantine rename leaves <file>.corrupt-<ts> behind.
	for entry in DirAccess.get_files_at(players_dir):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(players_dir.path_join(entry)))
	for entry in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(dir.path_join(entry)))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(players_dir))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(dir))


func _test_dialogue_ui_guards() -> void:
	# The interaction key (E) advanced every page of a story, then went dead the
	# moment a choice page appeared: only Space/Enter/A reached the focused row,
	# so a keyboard player pressing E again saw the highlighted first option do
	# nothing and thought the conversation had frozen.
	_reset_ui_state()
	var saved_view: Vector2 = root.get_visible_rect().size
	root.size = Vector2i(1280, 720)
	var key := func(code: int, pressed: bool) -> void:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = pressed
		Input.parse_input_event(ev)
	var joy := func(button_index: int, pressed: bool) -> void:
		var ev := InputEventJoypadButton.new()
		ev.button_index = button_index
		ev.pressed = pressed
		ev.device = 0
		Input.parse_input_event(ev)
	var fill_bag := func() -> void:
		gs.inventory.clear()
		for item_id in gs.ITEM_NAMES.keys():
			gs.inventory[str(item_id)] = 99

	dm.force_close()
	await process_frame
	gs.reset_new_game("对话键位", "boy", "spring", "sunny")
	gs.clock_minutes = 21 * 60
	fill_bag.call()
	dm.start_story("companion_yard_greet")
	await process_frame
	await process_frame
	var box: CanvasLayer = dm._box
	_assert_true(box._is_typing, "a story page starts typing")
	key.call(KEY_E, true)
	await process_frame
	await process_frame
	key.call(KEY_E, false)
	await process_frame
	await process_frame
	_assert_true(not box._is_typing, "the interact key skips the typewriter")
	_assert_eq(dm._current_story_id, "companion_yard_greet", "skipping the text never picks a choice")
	await process_frame
	_assert_eq(box.choices_box.get_child_count(), 10, "the ten companion offers build ten rows (modern essay removed)")
	var first_row: Button = root.gui_get_focus_owner() as Button
	_assert_true(first_row != null and box.choices_box.is_ancestor_of(first_row), "the first offer is focused")
	key.call(KEY_E, true)
	await process_frame
	await process_frame
	key.call(KEY_E, false)
	await process_frame
	await process_frame
	_assert_eq(dm._current_story_id, "companion_yard_flower_thanks", "the interact key confirms the focused offer")
	dm.force_close()
	await process_frame

	# Long list + gamepad: the D-pad has to walk past the fold (the scroll follows
	# the cursor) and A confirms the row the player actually navigated to.
	gs.reset_new_game("对话长列表", "boy", "spring", "sunny")
	gs.clock_minutes = 21 * 60
	fill_bag.call()
	dm.start_story("companion_yard_greet")
	await process_frame
	await process_frame
	joy.call(JOY_BUTTON_A, true)
	await process_frame
	await process_frame
	joy.call(JOY_BUTTON_A, false)
	await process_frame
	await process_frame
	var scroll: ScrollContainer = box._choices_scroll
	_assert_true(scroll != null and scroll.follow_focus, "the choice list follows the focus cursor")
	for _i in range(14):
		joy.call(JOY_BUTTON_DPAD_DOWN, true)
		await process_frame
		joy.call(JOY_BUTTON_DPAD_DOWN, false)
		await process_frame
	var last_row: Button = root.gui_get_focus_owner() as Button
	_assert_true(last_row != null and last_row.text.begins_with("▸ 一起聊聊"), "the D-pad reaches the last offer")
	_assert_true(scroll.scroll_vertical > 0, "navigating past the fold scrolls the list")
	_assert_true(scroll.get_global_rect().end.y <= box.panel.get_global_rect().end.y + 0.5, "the scrolled list stays inside the panel")
	joy.call(JOY_BUTTON_A, true)
	await process_frame
	await process_frame
	joy.call(JOY_BUTTON_A, false)
	await process_frame
	await process_frame
	_assert_eq(dm._current_story_id, "companion_yard_chat", "A confirms the row the player navigated to")
	dm.force_close()
	await process_frame

	# A portrait path that resolves to no usable texture must collapse the
	# portrait column, not paint an empty recessed frame.
	box.display_page("旁白", "res://assets/sprites/characters/girl_portrait.png", "有立绘", [] as Array[String])
	await process_frame
	_assert_true(box.portrait_frame.visible and box.portrait_rect.texture != null, "a real portrait fills the frame")
	box.display_page("旁白", "res://assets/sprites/characters/__missing__.png", "无立绘", [] as Array[String])
	await process_frame
	_assert_true(not box.portrait_frame.visible and box.portrait_rect.texture == null, "a missing portrait hides the empty frame")

	# Eleven rows stay inside the 380px panel and clear of the window edge at
	# both shipped logical heights.
	var eleven: Array[String] = []
	for i in range(11):
		eleven.append("选项%d" % (i + 1))
	for h in [720, 800]:
		root.size = Vector2i(1280, h)
		box.display_page("旁白", "", "请选择。", eleven)
		box._finish_typing()
		await process_frame
		await process_frame
		var panel_rect: Rect2 = box.panel.get_global_rect()
		_assert_true(scroll.get_global_rect().end.y <= panel_rect.end.y + 0.5,
			"the offer list stays inside the panel at 1280x%d" % h)
		_assert_true(panel_rect.end.y <= float(h) - 20.0 + 0.5,
			"the dialogue panel keeps clear of the window edge at 1280x%d" % h)

	# Esc still leaves the conversation mid-typewriter.
	dm.start_story("intro_arrival")
	await process_frame
	_assert_true(box._is_typing, "a fresh story is typing again")
	var esc := InputEventAction.new()
	esc.action = "ui_cancel"
	esc.pressed = true
	box.call("_input", esc)
	_assert_true(not dm.is_active and not box.visible, "Esc during typing closes the conversation")
	root.size = Vector2i(saved_view)
	await process_frame
	_reset_ui_state()


func _test_quest_board_mp_guards() -> void:
	# A co-op accept is local-first: GameState.accept_quest moves the commission
	# and push_local_personal_snapshot() uploads it. The server allows three of
	# those per 10 s and every ended dialogue spends one, so the upload can be
	# dropped outright. The next personal delta then rewrites active_quests from
	# the pre-accept record; the board had already removed the commission from
	# available_quests, so it vanished from both lists for the rest of the day.
	_reset_ui_state()
	var nm: Node = root.get_node("NetworkManager")
	nm.call("disconnect_from_server")
	var saved_mode: int = int(nm.mode)
	var saved_welcome: bool = bool(nm.client_welcome_received)
	gs.reset_new_game("委托板联机", "boy", "spring", "sunny")
	gs.available_quests.clear()
	gs.active_quests.clear()
	gs.available_quests.append({
		"id": "verify_net_accept", "type": "harvest", "title": "联机委托",
		"desc": "交付 2 份作物", "target": 2, "goal": 2, "progress": 0,
		"status": "available", "reward_coins": 40, "reward": 40,
	})
	# CLIENT mode without a welcome: the upload is a transport no-op, the same
	# client-side state the server's snapshot budget leaves behind.
	nm.mode = 1
	nm.client_welcome_received = false
	var toasts: Array[String] = []
	var spy := func(text: String) -> void: toasts.append(text)
	gs.toast_requested.connect(spy)

	var board := (load("res://scenes/ui/quest_board.tscn") as PackedScene).instantiate()
	root.add_child(board)
	await process_frame
	board.call("open_board", "board")
	await process_frame
	await process_frame
	var count_rows := func() -> int:
		var n := 0
		for card in board.get_node("Root/Panel/Margin/VBox/AvailableTitle/AvailableRows").get_children():
			for inner in card.get_children():
				if inner is HBoxContainer:
					for leaf in inner.get_children():
						if leaf is Button:
							n += 1
		return n
	_assert_eq(count_rows.call(), 1, "The board offers the commission")
	board.call("_on_accept", "verify_net_accept")
	await process_frame
	_assert_eq(gs.active_quests.size(), 1, "A co-op accept moves the commission into the journal")
	_assert_true(gs.available_quests.is_empty(), "The accepted commission leaves the board")

	# The server never stored the upload: its next personal delta is the
	# pre-accept record, so active_quests comes back without the commission.
	nm.call("rpc_sync_player_delta", {"active_quests": [], "coins": int(gs.coins)})
	await process_frame
	await process_frame
	var back := false
	for raw in gs.available_quests:
		if str((raw as Dictionary).get("id", "")) == "verify_net_accept":
			back = true
	_assert_true(back, "A dropped co-op accept puts the commission back on the board")
	_assert_eq(count_rows.call(), 1, "The restored commission is offered again")
	_assert_true(not toasts.is_empty() and str(toasts[-1]).contains("委托板"),
		"The player is told the commission came back")
	# The recovered row must be actionable, not eaten by the undone gesture's lock.
	await create_timer(0.35).timeout
	board.call("_on_accept", "verify_net_accept")
	await process_frame
	_assert_eq(gs.active_quests.size(), 1, "The restored commission can be accepted again")

	board.call("_close")
	await process_frame
	gs.toast_requested.disconnect(spy)
	nm.mode = saved_mode
	nm.client_welcome_received = saved_welcome
	_reset_ui_state()


func _test_community_mp_guards() -> void:
	# Online the server owns the bag and the completed list, so a submitted row
	# kept looking ready for the whole round trip: the button stayed live, and a
	# second press past the 300 ms gesture lock sent a second req_submit_bundle
	# whose answer came back as "这个收集包已经完成了" about the player's own
	# submit, right after the first one succeeded.
	var nm_cc: Node = root.get_node("NetworkManager")
	var prev_mode := int(nm_cc.get("mode"))
	_reset_ui_state()
	gs.reset_new_game("联机收集包守卫", "boy", "spring", "sunny")
	gs.inventory.clear()
	gs.inventory_order.clear()
	gs.bundles_completed.clear()
	var mining_def: Dictionary = gs.get_bundle_def("mining")
	var mining_req: Dictionary = mining_def.get("requires", {})
	for raw_id in mining_req.keys():
		gs.add_item(str(raw_id), int(mining_req[raw_id]))
	nm_cc.set("mode", 1) # NetworkManager.NetMode.CLIENT: no welcome yet, so the RPC is a no-op
	var center := (load("res://scenes/ui/community_center.tscn") as PackedScene).instantiate()
	root.add_child(center)
	await process_frame
	center.call("open_shop")
	await process_frame

	var items_before: Dictionary = gs.inventory.duplicate()
	center.call("_on_submit", "mining")
	await process_frame
	var sent_raw: Variant = center.get("_submit_sent_msec")
	_assert_true(typeof(sent_raw) == TYPE_DICTIONARY and (sent_raw as Dictionary).has("mining"),
		"An online submit is held until the server answers it")
	var btn: Button = (center.get("_submit_buttons") as Dictionary).get("mining") as Button
	_assert_true(btn != null and btn.disabled and "提交中" in btn.text,
		"The submitted row stops offering a second submit before the verdict")
	_assert_eq(gs.inventory, items_before, "The client does not consume the bundle itself")

	var armed_msec := int(center.get("_last_submit_msec"))
	await create_timer(0.35).timeout
	center.call("_on_submit", "mining")
	await process_frame
	_assert_eq(int(center.get("_last_submit_msec")), armed_msec,
		"A second press after the gesture lock is not a second submit")

	# Server verdict: sync_bundle_completed writes the bundle, then emits state_changed.
	gs.bundles_completed.append("mining")
	gs.state_changed.emit()
	await process_frame
	btn = (center.get("_submit_buttons") as Dictionary).get("mining") as Button
	_assert_true(btn != null and btn.disabled and "已完成" in btn.text,
		"The server's completion sync turns the row into 已完成")
	var after_raw: Variant = center.get("_submit_sent_msec")
	_assert_true(typeof(after_raw) == TYPE_DICTIONARY and not (after_raw as Dictionary).has("mining"),
		"The verdict releases the hold")
	var focus_owner := root.gui_get_focus_owner()
	_assert_true(focus_owner != null and center.is_ancestor_of(focus_owner),
		"Focus stays inside the panel after the synced rebuild")

	# A refusal moves nothing locally: the lapsed reply window must re-arm the row.
	gs.bundles_completed.clear()
	gs.state_changed.emit()
	await process_frame
	center.set("_last_submit_id", "")
	center.call("_on_submit", "mining")
	await process_frame
	var pending_raw: Variant = center.get("_submit_sent_msec")
	if typeof(pending_raw) == TYPE_DICTIONARY and (pending_raw as Dictionary).has("mining"):
		(pending_raw as Dictionary)["mining"] = Time.get_ticks_msec() - 3000
	center.call("_refresh")
	await process_frame
	btn = (center.get("_submit_buttons") as Dictionary).get("mining") as Button
	_assert_true(btn != null and not btn.disabled and "提交收集包" in btn.text,
		"A refused submit re-arms the row once the reply window lapses")

	# Single player still submits synchronously, exactly once.
	nm_cc.set("mode", 0) # NetworkManager.NetMode.SINGLEPLAYER
	gs.bundles_completed.clear()
	center.set("_last_submit_id", "")
	center.call("_refresh")
	var coins_before := int(gs.coins)
	center.call("_on_submit", "mining")
	await process_frame
	_assert_true(gs.is_bundle_completed("mining"), "Single player still completes the bundle at once")
	_assert_eq(int(gs.coins), coins_before + int(mining_def.get("coins", 0)),
		"Single player pays the announced coins once")
	center.call("_close")
	await process_frame
	nm_cc.set("mode", prev_mode)
	_reset_ui_state()


func _test_npc_schedule_sweep_guards() -> void:
	_reset_ui_state()
	if bool(dm.get("is_active")):
		dm.force_close()
	gs.reset_new_game("巡夜", "boy", "spring")
	gs.set("auto_day_cycle", false)
	gs.set_weather("sunny")
	var maps := [
		{"path": "res://scenes/world/cottage_yard.tscn", "npcs": ["VillagerGrandma"]},
		{"path": "res://scenes/world/station_path.tscn", "npcs": ["VillagerStationMaster"]},
		{"path": "res://scenes/world/stream_valley.tscn", "npcs": ["VillagerPainter", "VillagerFlorist"]},
	]
	for spec in maps:
		var packed := load(str(spec["path"])) as PackedScene
		_assert_true(packed != null, "NPC map loads: " + str(spec["path"]))
		if packed == null:
			continue
		var world := packed.instantiate() as Node2D
		world.set("trigger_intro_if_unseen", false)
		root.add_child(world)
		await process_frame
		await physics_frame
		if bool(dm.get("is_active")):
			dm.force_close()
		var player := world.get_node_or_null("YSortRoot/Player") as Node2D
		var map_w := float(int(world.get("map_width_tiles"))) * 16.0
		var map_h := float(int(world.get("map_height_tiles"))) * 16.0
		for npc_name in spec["npcs"]:
			var npc := world.get_node_or_null("YSortRoot/" + str(npc_name)) as Node2D
			_assert_true(npc != null, "mounts " + str(npc_name))
			if npc == null:
				continue
			var post: Vector2 = npc.position
			for minutes in range(360, 1561, 120):
				gs.set_clock(minutes)
				var target: Vector2 = npc.call("get_schedule_target")
				_assert_true(
					target.x >= 8.0 and target.y >= 8.0 and target.x <= map_w - 8.0 and target.y <= map_h - 8.0,
					"%s target inside map at %s (%s)" % [npc_name, gs.get_clock_text(), str(target)]
				)
			gs.set_clock(840)
			npc.position = npc.call("get_schedule_target") as Vector2
			npc.set("velocity", Vector2.ZERO)
			gs.set_clock(1320)
			var home := str({"VillagerGrandma": "mei_home", "VillagerFlorist": "xing_home"}.get(npc_name, ""))
			if not home.is_empty():
				var loc: Dictionary = gs.get_npc_current_location(npc.get_npc_id())
				_assert_eq(loc.scene, home, "%s sleeps in her own house" % npc_name)
				_assert_true(not npc.visible, "%s absent from her daytime post after lights out" % npc_name)
				if player != null:
					player.global_position = npc.global_position + Vector2(0, 11)
					await physics_frame
					await physics_frame
					player.call("_refresh_interactable")
					_assert_true(player.get("_active_target") != npc, "%s cannot be targeted in two maps" % npc_name)
				# Exercise the same return walk, interaction and dialogue at reopening.
				gs.set_clock(360)
				_assert_true(npc.visible, "%s returns at dawn" % npc_name)
			if player != null:
				player.global_position = Vector2(-4000, -4000)
			var reached := false
			for _frame in range(400):
				await physics_frame
				if npc.position.distance_to(post) <= 2.0:
					reached = true
					break
			_assert_true(reached, "%s reaches the post at %s (stuck at %s)" % [npc_name, gs.get_clock_text(), str(npc.position)])
			_assert_true(
				npc.position.x >= 0.0 and npc.position.y >= 0.0 and npc.position.x <= map_w and npc.position.y <= map_h,
				"%s never leaves the map on the return walk" % npc_name
			)
			var prompt := str(npc.call("get_interaction_prompt"))
			_assert_true(not prompt.is_empty(), "%s still offers a prompt when on duty" % npc_name)
			var marker := npc.get_node_or_null("MarkerLabel") as Label
			_assert_true(marker != null, "%s keeps its marker node when on duty" % npc_name)
			if player != null:
				player.global_position = npc.global_position + Vector2(0, 11)
				await physics_frame
				await physics_frame
				player.call("_refresh_interactable")
				_assert_true(player.get("_active_target") == npc, "%s is the interact target when on duty" % npc_name)
				if player.get("_active_target") == npc:
					npc.call("interact", player)
					_assert_true(bool(dm.get("is_active")), "%s dialogue opens when on duty" % npc_name)
					dm.force_close()
					await process_frame
		world.queue_free()
		await process_frame
	gs.set_clock(600)
	gs.set("auto_day_cycle", true)
	_reset_ui_state()


func _test_camera_bounds_guards() -> void:
	# A Camera2D centres the view on any axis whose visible span is wider than
	# its limit rect: the cottage room (18x13 at zoom 4 -> 320x180 visible) used
	# to show 16 px of background past both walls and the mine (26x18 at zoom 3)
	# 5.3 px per side. Every authored map must clamp the view inside its ground
	# at all four corners, and the effective zoom may only rise as far as the
	# fit needs.
	_reset_ui_state()
	var saved_window := root.size
	root.size = Vector2i(1280, 720)  # authored design viewport
	await process_frame
	await process_frame
	var design := Vector2(1280, 720)
	var paths := [
		"res://scenes/world/cottage_interior.tscn",
		"res://scenes/world/cottage_yard.tscn",
		"res://scenes/world/mine.tscn",
		"res://scenes/world/mirror_lake.tscn",
		"res://scenes/world/tiny_ski.tscn",
	]
	for path in paths:
		var map := (load(path) as PackedScene).instantiate()
		root.add_child(map)
		await process_frame
		await physics_frame
		var scene_id := str(map.get("scene_id"))
		var player := map.get_node("YSortRoot/Player") as CharacterBody2D
		var cam := player.get_node("Camera2D") as Camera2D
		var ground := map.get_node("GroundLayer") as TileMapLayer
		var used := ground.get_used_rect()
		var per := Vector2(ground.tile_set.tile_size) * ground.global_scale
		var bounds := Rect2(ground.global_position + Vector2(used.position) * per, Vector2(used.size) * per)
		_assert_eq(cam.limit_left, int(bounds.position.x), scene_id + " camera limit_left covers the ground")
		_assert_eq(cam.limit_top, int(bounds.position.y), scene_id + " camera limit_top covers the ground")
		_assert_eq(cam.limit_right, int(bounds.end.x), scene_id + " camera limit_right covers the ground")
		_assert_eq(cam.limit_bottom, int(bounds.end.y), scene_id + " camera limit_bottom covers the ground")
		var span := design / cam.zoom
		_assert_true(span.x <= bounds.size.x + 0.5 and span.y <= bounds.size.y + 0.5,
			"%s view %s fits its %s ground at zoom %.3f" % [scene_id, str(span), str(bounds.size), cam.zoom.x])
		var corners := [
			bounds.position + Vector2(8, 8),
			Vector2(bounds.end.x - 8, bounds.position.y + 8),
			Vector2(bounds.position.x + 8, bounds.end.y - 8),
			bounds.end - Vector2(8, 8),
		]
		for corner in corners:
			player.global_position = corner
			cam.reset_smoothing()
			await physics_frame
			await physics_frame
			var visible := Rect2(cam.get_screen_center_position() - span * 0.5, span)
			_assert_true(visible.position.x >= bounds.position.x - 0.5 and visible.position.y >= bounds.position.y - 0.5
				and visible.end.x <= bounds.end.x + 0.5 and visible.end.y <= bounds.end.y + 0.5,
				"%s corner %s keeps the view inside the ground (view=%s)" % [scene_id, str(corner), str(visible)])
		if scene_id == "cottage_interior":
			_assert_true(is_equal_approx(cam.zoom.x, 4.0), "cottage_interior fits comfortably at its authored 4x zoom")
		if scene_id == "cottage_yard":
			_assert_true(is_equal_approx(cam.zoom.x, 2.65), "cottage_yard keeps its 2.65x camera")
		map.queue_free()
		await process_frame

	# zoom 2/3/4 still clamp on a map wide enough for all three
	var wide := (load("res://scenes/world/mirror_lake.tscn") as PackedScene).instantiate()
	root.add_child(wide)
	await process_frame
	await physics_frame
	var wplayer := wide.get_node("YSortRoot/Player") as CharacterBody2D
	var wcam := wplayer.get_node("Camera2D") as Camera2D
	var wbounds := Rect2(Vector2.ZERO, Vector2(106 * 16, 64 * 16))
	for zoom in [2.0, 3.0, 4.0]:
		wcam.zoom = Vector2(zoom, zoom)
		wcam.reset_smoothing()
		for corner in [wbounds.position + Vector2.ONE, wbounds.end - Vector2.ONE]:
			wplayer.global_position = corner
			await physics_frame
			await physics_frame
			var span := design / Vector2(zoom, zoom)
			var visible := Rect2(wcam.get_screen_center_position() - span * 0.5, span)
			_assert_true(visible.position.x >= -0.5 and visible.position.y >= -0.5
				and visible.end.x <= wbounds.end.x + 0.5 and visible.end.y <= wbounds.end.y + 0.5,
				"mirror_lake clamps at zoom %.0f (%s)" % [zoom, str(visible)])
	wide.queue_free()
	await process_frame

	# Replacing the scene must rebuild the limits for the new map, never reuse
	# the old camera's (a stale 7x9 limit would pin the yard to its top-left).
	var stale := (load("res://scenes/world/cottage_interior.tscn") as PackedScene).instantiate()
	root.add_child(stale)
	await process_frame
	var stale_cam := (stale.get_node("YSortRoot/Player") as CharacterBody2D).get_node("Camera2D") as Camera2D
	stale_cam.limit_right = 7
	stale_cam.limit_bottom = 9
	stale.queue_free()
	await process_frame
	var next := (load("res://scenes/world/windmill_market.tscn") as PackedScene).instantiate()
	root.add_child(next)
	await process_frame
	var next_cam := (next.get_node("YSortRoot/Player") as CharacterBody2D).get_node("Camera2D") as Camera2D
	_assert_eq(next_cam.limit_right, 106 * 16, "Scene replacement rebuilds camera limit_right")
	_assert_eq(next_cam.limit_bottom, 64 * 16, "Scene replacement rebuilds camera limit_bottom")
	next.queue_free()
	await process_frame

	# 21:9 / ultrawide: the stretched canvas is 1706x720, so the same camera
	# zoom spans more world px. The small cottage room must zoom out enough that
	# the extra width still lands inside the ground instead of showing void.
	root.size = Vector2i(2560, 1080)
	await process_frame
	await process_frame
	var uw_canvas := root.get_visible_rect().size
	_assert_true(uw_canvas.x > 1600.0, "Ultrawide canvas is wider than the design viewport (got %s)" % str(uw_canvas))
	var uw := (load("res://scenes/world/cottage_interior.tscn") as PackedScene).instantiate()
	root.add_child(uw)
	await process_frame
	await physics_frame
	var uw_player := uw.get_node("YSortRoot/Player") as CharacterBody2D
	var uw_cam := uw_player.get_node("Camera2D") as Camera2D
	var uw_ground := uw.get_node("GroundLayer") as TileMapLayer
	var uw_used := uw_ground.get_used_rect()
	var uw_per := Vector2(uw_ground.tile_set.tile_size) * uw_ground.global_scale
	var uw_bounds := Rect2(uw_ground.global_position + Vector2(uw_used.position) * uw_per, Vector2(uw_used.size) * uw_per)
	var uw_span := uw_canvas / uw_cam.zoom
	_assert_true(uw_span.x <= uw_bounds.size.x + 0.5 and uw_span.y <= uw_bounds.size.y + 0.5,
		"Ultrawide cottage view %s fits its %s ground at zoom %.3f" % [str(uw_span), str(uw_bounds.size), uw_cam.zoom.x])
	for corner in [uw_bounds.position + Vector2(8, 8), uw_bounds.end - Vector2(8, 8)]:
		uw_player.global_position = corner
		uw_cam.reset_smoothing()
		await physics_frame
		await physics_frame
		var uw_visible := Rect2(uw_cam.get_screen_center_position() - uw_span * 0.5, uw_span)
		_assert_true(uw_visible.position.x >= uw_bounds.position.x - 0.5 and uw_visible.position.y >= uw_bounds.position.y - 0.5
			and uw_visible.end.x <= uw_bounds.end.x + 0.5 and uw_visible.end.y <= uw_bounds.end.y + 0.5,
			"Ultrawide cottage corner %s keeps the view inside the ground (view=%s)" % [str(corner), str(uw_visible)])
	uw.queue_free()
	await process_frame

	# Resizing a live window must re-fit the camera, not wait for a map change.
	root.size = Vector2i(1280, 720)
	await process_frame
	await process_frame
	var rs := (load("res://scenes/world/cottage_interior.tscn") as PackedScene).instantiate()
	rs.set("map_width_tiles", 18)
	rs.set("map_height_tiles", 13)
	root.add_child(rs)
	await process_frame
	await physics_frame
	var rs_player := rs.get_node("YSortRoot/Player") as CharacterBody2D
	var rs_cam := rs_player.get_node("Camera2D") as Camera2D
	var rs_zoom := rs_cam.zoom.x
	root.size = Vector2i(2560, 1080)
	await process_frame
	await process_frame
	await process_frame
	_assert_true(rs_cam.zoom.x > rs_zoom + 0.01,
		"Resizing wider re-fits the live camera (%.3f -> %.3f)" % [rs_zoom, rs_cam.zoom.x])
	var rs_span := root.get_visible_rect().size / rs_cam.zoom
	var rs_bounds := Rect2(Vector2.ZERO, Vector2(18 * 16, 13 * 16))
	_assert_true(rs_span.x <= rs_bounds.size.x + 0.5 and rs_span.y <= rs_bounds.size.y + 0.5,
		"Resized live view fits the ground (span=%s)" % str(rs_span))
	rs.queue_free()
	await process_frame

	# 4:3 (1024x768) has a TALLER canvas (1280x960): the vertical fit is what
	# keeps a small 13-tile room from showing void above/below its floor.
	root.size = Vector2i(1024, 768)
	await process_frame
	await process_frame
	var tall_canvas := root.get_visible_rect().size
	_assert_true(tall_canvas.y > 900.0, "4:3 canvas is taller than the design viewport (got %s)" % str(tall_canvas))
	var tall := (load("res://scenes/world/cottage_interior.tscn") as PackedScene).instantiate()
	tall.set("map_width_tiles", 18)
	tall.set("map_height_tiles", 13)
	root.add_child(tall)
	await process_frame
	await physics_frame
	var tall_player := tall.get_node("YSortRoot/Player") as CharacterBody2D
	var tall_cam := tall_player.get_node("Camera2D") as Camera2D
	var tall_span := tall_canvas / tall_cam.zoom
	_assert_true(tall_span.x <= 18 * 16 + 0.5 and tall_span.y <= 13 * 16 + 0.5,
		"4:3 cottage view fits the 288x208 ground (span=%s zoom=%.3f)" % [str(tall_span), tall_cam.zoom.x])
	_assert_true(tall_cam.zoom.x >= 960.0 / 208.0 - 0.01,
		"4:3 vertical span fits at zoom >= %.2f (got %.3f)" % [960.0 / 208.0, tall_cam.zoom.x])
	tall.queue_free()
	await process_frame
	root.size = saved_window
	await process_frame
	_reset_ui_state()


func _test_ui_resolutions_guards() -> void:
	# canvas_items + expand keeps the layout canvas at least 1280x720, so a
	# window smaller than that only scales the UI down -- it must never crop it.
	# Nothing asserted that: a stretch-mode/aspect change or a taller panel would
	# silently push the lobby's Connect button or the pause rows off the window.
	# Sweep the five shapes players actually use, and require every interactive
	# control of the title menu, lobby and pause menu inside the canvas AND its
	# own 9-patch panel.
	_reset_ui_state()
	var saved_window := root.size
	var identity_path := "user://player_identity.json"
	var identity_existed := FileAccess.file_exists(identity_path)
	var identity_backup := FileAccess.get_file_as_string(identity_path) if identity_existed else ""
	for window_size in [Vector2i(640, 360), Vector2i(1024, 768), Vector2i(1366, 768), Vector2i(1920, 1080), Vector2i(2560, 1080)]:
		root.size = window_size
		await process_frame
		await process_frame
		var canvas_rect := root.get_visible_rect()
		var canvas := Rect2(canvas_rect.position, canvas_rect.size)
		_assert_true(canvas.size.x >= 1280.0 - 0.5 and canvas.size.y >= 720.0 - 0.5,
			"Window %s keeps a >=1280x720 layout canvas (got %s)" % [str(window_size), str(canvas.size)])

		var title := (load("res://scenes/ui/title_screen.tscn") as PackedScene).instantiate()
		root.add_child(title)
		await process_frame
		await process_frame
		for sign_name in ["NewStorySignButton", "ContinueSignButton", "SettingsSignButton", "QuitSignButton", "MultiplayerSignButton"]:
			var sign_btn := title.get_node("MainMenuLayer/MenuSignRow/" + sign_name) as Control
			_assert_true(canvas.encloses(sign_btn.get_global_rect()),
				"Title sign %s is inside the canvas at %s (rect=%s)" % [sign_name, str(window_size), str(sign_btn.get_global_rect())])
		title.call("open_multiplayer_modal")
		await process_frame
		await process_frame
		var lobby_panel := title.get_node("MultiplayerModal/Panel") as Control
		var lobby_panel_rect := lobby_panel.get_global_rect()
		_assert_true(canvas.encloses(lobby_panel_rect),
			"Lobby panel is inside the canvas at %s (rect=%s)" % [str(window_size), str(lobby_panel_rect)])
		for ctrl_name in ["AddrRow/HostInput", "AddrRow/PortInput", "PassRow/PasswordInput", "PassRow/RevealButton", "NameRow/MPNameInput", "NameRow/MPRandomNameButton", "GenderRow/MPBoyButton", "GenderRow/MPGirlButton", "StyleRow/MPClassicButton", "StyleRow/MPSunnysideButton", "HairRow/MPHairOption", "ActionRow/MPCancelButton", "ActionRow/MPConnectButton"]:
			var lobby_ctrl := title.get_node("MultiplayerModal/Panel/Margin/VBox/" + ctrl_name) as Control
			var lobby_ctrl_rect := lobby_ctrl.get_global_rect()
			_assert_true(canvas.encloses(lobby_ctrl_rect),
				"Lobby control %s is inside the canvas at %s (rect=%s)" % [ctrl_name, str(window_size), str(lobby_ctrl_rect)])
			_assert_true(lobby_panel_rect.encloses(lobby_ctrl_rect),
				"Lobby control %s is inside its panel at %s (rect=%s)" % [ctrl_name, str(window_size), str(lobby_ctrl_rect)])
		# The creator's content (two 236/409-wide columns plus margins) used to
		# outgrow its 660 px panel: the stage card and the right-hand buttons drew
		# over the wooden frame, leaving no inner margin on either side.
		title.call("_close_multiplayer_modal")
		title.call("open_creation_modal")
		await process_frame
		await process_frame
		var create_panel := title.get_node("CreationModal/Panel") as Control
		var create_margin := title.get_node("CreationModal/Panel/Margin") as Control
		var create_vbox := title.get_node("CreationModal/Panel/Margin/MainVBox") as Control
		var create_panel_rect := create_panel.get_global_rect()
		var create_margin_rect := create_margin.get_global_rect()
		_assert_true(canvas.encloses(create_panel_rect),
			"Creator panel is inside the canvas at %s (rect=%s)" % [str(window_size), str(create_panel_rect)])
		_assert_true(create_panel_rect.encloses(create_margin_rect),
			"Creator content margin is inside its panel at %s (panel=%s margin=%s)" % [str(window_size), str(create_panel_rect), str(create_margin_rect)])
		var create_inner := create_panel_rect.grow(-16.0)
		_assert_true(create_inner.encloses(create_vbox.get_global_rect()),
			"Creator columns keep an inner margin at %s (inner=%s vbox=%s)" % [str(window_size), str(create_inner), str(create_vbox.get_global_rect())])
		title.call("close_creation_modal")
		await process_frame
		title.queue_free()
		await process_frame

		var pause := (load("res://scenes/ui/pause_menu.tscn") as PackedScene).instantiate()
		root.add_child(pause)
		await process_frame
		pause.call("open_menu")
		await process_frame
		await process_frame
		var pause_panel := pause.get_node("Root/CenterPanel") as Control
		var pause_panel_rect := pause_panel.get_global_rect()
		var pause_rows := pause.get_node("Root/CenterPanel/Margin/VBox") as Control
		_assert_true(canvas.encloses(pause_panel_rect),
			"Pause panel is inside the canvas at %s (rect=%s)" % [str(window_size), str(pause_panel_rect)])
		_assert_true(pause_rows.get_combined_minimum_size().y <= pause_rows.size.y + 0.5,
			"Pause rows fit their panel at %s (need=%d have=%d)" % [str(window_size), int(pause_rows.get_combined_minimum_size().y), int(pause_rows.size.y)])
		for row_name in ["SaveButton", "MuteToggleButton", "ResumeButton", "BagButton", "JournalButton", "WipeSaveButton", "ReturnTitleButton"]:
			var row := pause.get_node("Root/CenterPanel/Margin/VBox/" + row_name) as Control
			var row_rect := row.get_global_rect()
			_assert_true(canvas.encloses(row_rect),
				"Pause row %s is reachable at %s (rect=%s)" % [row_name, str(window_size), str(row_rect)])
			_assert_true(pause_panel_rect.encloses(row_rect),
				"Pause row %s is inside its panel at %s (rect=%s)" % [row_name, str(window_size), str(row_rect)])
		pause.call("close_menu")
		pause.queue_free()
		await process_frame
	root.size = saved_window
	await process_frame
	# open_multiplayer_modal() seeds player_identity.json on a fresh profile;
	# leave the player's real identity byte-identical.
	if identity_existed:
		var identity_write := FileAccess.open(identity_path, FileAccess.WRITE)
		if identity_write != null:
			identity_write.store_string(identity_backup)
			identity_write.close()
	elif FileAccess.file_exists(identity_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(identity_path))
	_reset_ui_state()


func _test_craft_cook_input_guards() -> void:
	# Both panels advertise "按 B / Esc 关闭" but only listened for pause_menu
	# (Esc / gamepad Start) plus a raw KEY_B keyboard code. Gamepad B arrives as
	# ui_cancel (button_index 1), so a controller could open the pot/workshop and
	# not close it, unlike the pause menu, quest board, bag and fishing minigame.
	var saved_window := root.size
	root.size = Vector2i(1280, 720)
	var tap := func(button_index: int) -> void:
		var down := InputEventJoypadButton.new()
		down.button_index = button_index
		down.pressed = true
		down.device = 0
		Input.parse_input_event(down)
		var up := InputEventJoypadButton.new()
		up.button_index = button_index
		up.pressed = false
		up.device = 0
		Input.parse_input_event(up)

	_reset_ui_state()
	gs.reset_new_game("工坊关闭守卫", "boy", "spring", "sunny")
	gs.inventory.clear()
	gs.inventory_order.clear()
	gs.add_item("rock", 60)
	gs.add_item("wood", 30)
	var craft := (load("res://scenes/ui/crafting_menu.tscn") as PackedScene).instantiate()
	root.add_child(craft)
	await process_frame
	craft.call("open_shop")
	await process_frame
	var craft_focus: Control = root.gui_get_focus_owner()
	_assert_true(craft_focus != null and craft.is_ancestor_of(craft_focus),
		"The workshop still focuses a control on open")
	# The longest recipe (furnace) used to wrap its single cost line mid-label:
	# "已" ended the line and "造 x0" sat alone on the next, against the card
	# border. Every recipe now spells its three lines out explicitly.
	var craft_rows: Array = craft.get("_row_labels")
	_assert_eq(craft_rows.size(), gs.CRAFT_RECIPES.size(), "The workshop builds one label per recipe")
	for raw_row in craft_rows:
		var row_lbl := raw_row as Label
		_assert_true(row_lbl != null, "Each recipe row has a text label")
		if row_lbl == null:
			continue
		var row_lines := row_lbl.text.split("\n")
		_assert_eq(row_lines.size(), 3, "Recipe %s uses three explicit lines" % row_lbl.text.get_slice("\n", 0))
		if row_lines.size() == 3:
			_assert_true(str(row_lines[2]).begins_with("已造 x"),
				"Recipe %s keeps 已造 whole on its own line" % row_lbl.text.get_slice("\n", 0))
	tap.call(JOY_BUTTON_B)
	await process_frame
	await process_frame
	_assert_true(not is_instance_valid(craft), "Gamepad B closes the workshop")
	_assert_true(not paused, "Pad B on the workshop hands the world back unpaused")

	_reset_ui_state()
	gs.add_item("rock", 60)
	gs.add_item("wood", 30)
	var craft2 := (load("res://scenes/ui/crafting_menu.tscn") as PackedScene).instantiate()
	root.add_child(craft2)
	await process_frame
	craft2.call("open_shop")
	await process_frame
	tap.call(JOY_BUTTON_START)
	await process_frame
	await process_frame
	_assert_true(not is_instance_valid(craft2), "Gamepad Start still closes the workshop")

	_reset_ui_state()
	gs.reset_new_game("料理关闭守卫", "boy", "spring", "sunny")
	gs.inventory.clear()
	gs.inventory_order.clear()
	gs.add_item("egg", 2)
	gs.add_item("milk", 2)
	var pot := (load("res://scenes/ui/cooking_pot.tscn") as PackedScene).instantiate()
	root.add_child(pot)
	await process_frame
	pot.call("open_shop")
	await process_frame
	var pot_focus: Control = root.gui_get_focus_owner()
	_assert_true(pot_focus != null and pot.is_ancestor_of(pot_focus),
		"The pot still focuses a control on open")
	tap.call(JOY_BUTTON_B)
	await process_frame
	await process_frame
	_assert_true(not is_instance_valid(pot), "Gamepad B closes the cooking pot")
	_assert_true(not paused, "Pad B on the pot hands the world back unpaused")

	_reset_ui_state()
	gs.add_item("egg", 2)
	var pot2 := (load("res://scenes/ui/cooking_pot.tscn") as PackedScene).instantiate()
	root.add_child(pot2)
	await process_frame
	pot2.call("open_shop")
	await process_frame
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	Input.parse_input_event(esc)
	await process_frame
	await process_frame
	_assert_true(not is_instance_valid(pot2), "Esc still closes the pot, exactly once")

	_reset_ui_state()
	gs.inventory.clear()
	gs.inventory_order.clear()
	var craft_id := str((gs.CRAFT_RECIPES[0] as Dictionary).get("id", ""))
	var coins_before := int(gs.coins)
	var empty_craft := (load("res://scenes/ui/crafting_menu.tscn") as PackedScene).instantiate()
	root.add_child(empty_craft)
	await process_frame
	empty_craft.call("open_shop")
	await process_frame
	tap.call(JOY_BUTTON_A)
	await process_frame
	_assert_eq(gs.get_item_count(craft_id), 0, "A with no materials crafts nothing")
	_assert_eq(int(gs.coins), coins_before, "A refused craft spends no coins")
	if is_instance_valid(empty_craft):
		empty_craft.call("_close")
	await process_frame

	_reset_ui_state()
	var empty_pot := (load("res://scenes/ui/cooking_pot.tscn") as PackedScene).instantiate()
	root.add_child(empty_pot)
	await process_frame
	empty_pot.call("open_shop")
	await process_frame
	tap.call(JOY_BUTTON_A)
	await process_frame
	_assert_eq(gs.get_item_count("fried_egg"), 0, "A with an empty bag cooks nothing")
	if is_instance_valid(empty_pot):
		empty_pot.call("_close")
	await process_frame
	root.size = saved_window
	_reset_ui_state()


func _test_overlay_close_parity_guards() -> void:
	# Esc / Start and the gamepad B button (ui_cancel) must both close every world
	# overlay exactly once, release the pause (single player) or modal key (online)
	# it took, seat focus inside on open, and a B press on a focused row must not
	# fire that row. Only the quest board listened for ui_cancel: the seed stall
	# (whose hint says "按 B / Esc"), the smithy, the community center, the mine
	# elevator and the morning report left gamepad B dead, so a controller could
	# open them and then had to D-pad to 关闭.
	var saved_size := root.size
	root.size = Vector2i(1280, 720)
	var press_esc := func() -> void:
		for pressed in [true, false]:
			var ev := InputEventKey.new()
			ev.keycode = KEY_ESCAPE
			ev.physical_keycode = KEY_ESCAPE
			ev.pressed = pressed
			Input.parse_input_event(ev)
	var press_b := func() -> void:
		for pressed in [true, false]:
			var ev := InputEventJoypadButton.new()
			ev.button_index = JOY_BUTTON_B
			ev.pressed = pressed
			ev.device = 0
			Input.parse_input_event(ev)
	var panels := [
		{"key": "seed_shop", "path": "res://scenes/ui/seed_shop.tscn", "open": "open_shop"},
		{"key": "tool_shop", "path": "res://scenes/ui/tool_shop.tscn", "open": "open_shop"},
		{"key": "community_center", "path": "res://scenes/ui/community_center.tscn", "open": "open_shop"},
		{"key": "quest_board", "path": "res://scenes/ui/quest_board.tscn", "open": "open_board"},
		{"key": "mine_elevator", "path": "res://scenes/ui/mine_elevator_ui.tscn", "open": "open_shop"},
		{"key": "day_summary", "path": "res://scenes/ui/day_summary.tscn", "open": "show_report"},
	]
	_reset_ui_state()
	var nm := root.get_node("NetworkManager")
	nm.call("disconnect_from_server")
	gs.reset_new_game("关闭覆盖", "boy", "spring", "sunny")
	gs.set_flag("intro_seen", true)
	dm.force_close()
	var world := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(world)
	await process_frame
	await process_frame
	if dm.is_active:
		dm.force_close()
		await process_frame
	# The board only seats focus when it has an accept row to seat it on.
	if gs.available_quests.is_empty():
		gs.available_quests.append({
			"id": "close_parity_quest", "title": "关闭探针委托", "desc": "测试",
			"target": 1, "progress": 0, "status": "available", "reward_coins": 10,
		})

	# Single player: both keys close, unpause, and leave focus somewhere alive.
	for raw_panel in panels:
		var panel: Dictionary = raw_panel
		var key := str(panel["key"])
		var scene_path := str(panel["path"])
		var opener := str(panel["open"])
		var node := (load(scene_path) as PackedScene).instantiate() as CanvasLayer
		world.add_child(node)
		await process_frame
		var closes := [0]
		var has_closed := node.has_signal("closed")
		if has_closed:
			node.connect("closed", func() -> void: closes[0] += 1)
		if opener == "show_report":
			node.call(opener, {"items": [], "count": 0, "total": 0}, "春 1日", "周一")
		elif opener == "open_board":
			node.call(opener, "board")
		else:
			node.call(opener)
		await process_frame
		await process_frame
		_assert_true(node.visible, key + ": opens over the world")
		_assert_true(paused, key + ": pauses the world it covers")
		var focus := root.gui_get_focus_owner()
		_assert_true(focus != null and node.is_ancestor_of(focus),
			key + ": focus lands inside the overlay on open")
		press_esc.call()
		await process_frame
		await process_frame
		_assert_true(not is_instance_valid(node) or not node.visible, key + ": Esc closes the overlay")
		_assert_true(not paused, key + ": Esc releases the pause the overlay took")
		_assert_true(not gs.has_open_modal(), key + ": Esc leaves no modal key behind")
		if has_closed:
			_assert_eq(closes[0], 1, key + ": one Esc announces exactly one close")
		if is_instance_valid(node):
			node.queue_free()
			await process_frame

		var coins_before := int(gs.coins)
		node = (load(scene_path) as PackedScene).instantiate() as CanvasLayer
		world.add_child(node)
		await process_frame
		if opener == "show_report":
			node.call(opener, {"items": [], "count": 0, "total": 0}, "春 1日", "周一")
		elif opener == "open_board":
			node.call(opener, "board")
		else:
			node.call(opener)
		await process_frame
		await process_frame
		_assert_true(node.visible and paused, key + ": reopens for the gamepad B path")
		press_b.call()
		await process_frame
		await process_frame
		_assert_true(not is_instance_valid(node) or not node.visible, key + ": gamepad B closes the overlay")
		_assert_true(not paused, key + ": gamepad B releases the pause the overlay took")
		_assert_true(not gs.has_open_modal(), key + ": gamepad B leaves no modal key behind")
		_assert_eq(int(gs.coins), coins_before, key + ": B on a focused row does not fire its action")
		if is_instance_valid(node):
			node.queue_free()
			await process_frame
		var focus_after := root.gui_get_focus_owner()
		_assert_true(focus_after == null or is_instance_valid(focus_after),
			key + ": close leaves no dangling focus")

	# Online the same panels hold a modal key instead of the tree pause; a B close
	# must hand that key back every time (a leaked key blocks every later overlay).
	nm.set("mode", 2)
	gs.clear_open_modals()
	for raw_panel in panels:
		var panel: Dictionary = raw_panel
		var key := str(panel["key"])
		var scene_path := str(panel["path"])
		var opener := str(panel["open"])
		var node := (load(scene_path) as PackedScene).instantiate() as CanvasLayer
		world.add_child(node)
		await process_frame
		if opener == "show_report":
			node.call(opener, {"items": [], "count": 0, "total": 0}, "春 1日", "周一")
		elif opener == "open_board":
			node.call(opener, "board")
		else:
			node.call(opener)
		await process_frame
		await process_frame
		_assert_true(node.visible and gs.has_open_modal(), key + " (online): opens and holds the modal key")
		press_b.call()
		await process_frame
		await process_frame
		_assert_true(not is_instance_valid(node) or not node.visible, key + " (online): gamepad B closes the overlay")
		_assert_true(not gs.has_open_modal(), key + " (online): B releases the modal key it took")
		if is_instance_valid(node):
			node.queue_free()
			await process_frame
	nm.set("mode", 0)
	_reset_ui_state()
	world.queue_free()
	await process_frame
	root.size = saved_size
	_reset_ui_state()


func _test_title_modal_back_guards() -> void:
	# The title screen backed out of Settings / Creator / Lobby only on pause_menu
	# (Esc / gamepad Start). Gamepad B is ui_cancel, which every in-game overlay
	# accepts; here it did nothing, so a controller player had to navigate to the
	# 取消/返回 button in each modal.
	_reset_ui_state()
	var saved_size := root.size
	root.size = Vector2i(1280, 720)
	var identity_path := "user://player_identity.json"
	var identity_existed := FileAccess.file_exists(identity_path)
	var identity_backup := FileAccess.get_file_as_string(identity_path) if identity_existed else ""
	var press_joy_b := func() -> void:
		for pressed in [true, false]:
			var ev := InputEventJoypadButton.new()
			ev.button_index = JOY_BUTTON_B
			ev.pressed = pressed
			ev.device = 0
			Input.parse_input_event(ev)
	var press_esc := func() -> void:
		for pressed in [true, false]:
			var ev := InputEventKey.new()
			ev.keycode = KEY_ESCAPE
			ev.physical_keycode = KEY_ESCAPE
			ev.pressed = pressed
			Input.parse_input_event(ev)
	var title := (load("res://scenes/ui/title_screen.tscn") as PackedScene).instantiate()
	root.add_child(title)
	await process_frame
	await process_frame
	var settings_modal := title.get("settings_modal") as Control
	var creation_modal := title.get("creation_modal") as Control
	var lobby_modal := title.get("multiplayer_modal") as Control
	title.call("_open_settings_modal")
	await process_frame
	_assert_true(settings_modal.visible, "Settings opens from the title")
	# The menu stays visible behind the dimmer; its signs used to stay in the
	# focus chain, so D-pad Down from the modal's bottom-most button escaped onto
	# the hidden menu and Enter there re-opened settings or quit the game.
	var menu_settings_btn := title.get_node("MainMenuLayer/MenuSignRow/SettingsSignButton") as Button
	_assert_eq(menu_settings_btn.focus_mode, Control.FOCUS_NONE,
		"Main menu signs leave the focus chain while settings is open")
	for _step in range(4):
		var down := InputEventAction.new()
		down.action = "ui_down"
		down.pressed = true
		Input.parse_input_event(down)
		await process_frame
		await process_frame
		var trap_focus := root.gui_get_focus_owner()
		_assert_true(trap_focus == null or settings_modal.is_ancestor_of(trap_focus),
			"D-pad down keeps focus inside settings (step %d)" % _step)
	press_joy_b.call()
	await process_frame
	await process_frame
	_assert_true(not settings_modal.visible, "Gamepad B closes the settings modal")
	_assert_true(menu_settings_btn.focus_mode != Control.FOCUS_NONE,
		"Closing settings puts the main menu signs back in the focus chain")
	title.call("open_creation_modal")
	await process_frame
	_assert_true(creation_modal.visible, "The creator opens from the title")
	for _step in range(6):
		var c_down := InputEventAction.new()
		c_down.action = "ui_down"
		c_down.pressed = true
		Input.parse_input_event(c_down)
		await process_frame
		await process_frame
		var c_focus := root.gui_get_focus_owner()
		_assert_true(c_focus == null or creation_modal.is_ancestor_of(c_focus),
			"Creator keeps focus inside the modal (step %d)" % _step)
	press_joy_b.call()
	await process_frame
	await process_frame
	_assert_true(not creation_modal.visible, "Gamepad B closes the creator")
	title.call("open_multiplayer_modal")
	await process_frame
	_assert_true(lobby_modal.visible, "The lobby opens from the title")
	for _step in range(6):
		var l_down := InputEventAction.new()
		l_down.action = "ui_down"
		l_down.pressed = true
		Input.parse_input_event(l_down)
		await process_frame
		await process_frame
		var l_focus := root.gui_get_focus_owner()
		_assert_true(l_focus == null or lobby_modal.is_ancestor_of(l_focus),
			"Lobby keeps focus inside the modal (step %d)" % _step)
	press_joy_b.call()
	await process_frame
	await process_frame
	_assert_true(not lobby_modal.visible, "Gamepad B closes the lobby")
	# B on the bare title must stay a no-op; only Esc opens settings there.
	press_joy_b.call()
	await process_frame
	_assert_true(not settings_modal.visible, "B on the bare title does not open settings")
	press_esc.call()
	await process_frame
	_assert_true(settings_modal.visible, "Esc still opens settings from the title")
	press_esc.call()
	await process_frame
	await process_frame
	_assert_true(not settings_modal.visible, "Esc still closes the settings modal")
	title.queue_free()
	await process_frame
	if identity_existed:
		var identity_write := FileAccess.open(identity_path, FileAccess.WRITE)
		if identity_write != null:
			identity_write.store_string(identity_backup)
			identity_write.close()
	elif FileAccess.file_exists(identity_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(identity_path))
	root.size = saved_size
	_reset_ui_state()


func _test_overlay_churn_guards() -> void:
	# Every overlay must hand the world back exactly as it found it, no matter
	# how it was opened or closed. Churn them in a seeded random order with
	# random back keys (Esc, gamepad B, focused A) over a real world: after each
	# close the tree must be unpaused, no modal key may survive, and the next
	# overlay must still be able to open (a leaked pause/modal wedges the game).
	_reset_ui_state()
	var saved_size := root.size
	root.size = Vector2i(1280, 720)
	var nm_churn := root.get_node("NetworkManager")
	nm_churn.call("disconnect_from_server")
	gs.reset_new_game("浮层翻搅", "boy", "spring", "sunny")
	gs.set_flag("intro_seen", true)
	dm.force_close()
	gs.auto_day_cycle = false
	gs.add_item("rock", 20)
	gs.add_item("wood", 20)
	gs.add_item("carrot_seed", 2)
	var world := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(world)
	await process_frame
	await process_frame
	if dm.is_active:
		dm.force_close()
		await process_frame
	var overlays := [
		{"path": "res://scenes/ui/seed_shop.tscn", "open": "open_shop"},
		{"path": "res://scenes/ui/tool_shop.tscn", "open": "open_shop"},
		{"path": "res://scenes/ui/community_center.tscn", "open": "open_shop"},
		{"path": "res://scenes/ui/quest_board.tscn", "open": "open_board"},
		{"path": "res://scenes/ui/mine_elevator_ui.tscn", "open": "open_shop"},
		{"path": "res://scenes/ui/cooking_pot.tscn", "open": "open_shop"},
		{"path": "res://scenes/ui/crafting_menu.tscn", "open": "open_shop"},
		{"path": "res://scenes/ui/backpack_modal.tscn", "open": "open_modal"},
		{"path": "res://scenes/ui/pause_menu.tscn", "open": "open_menu"},
		{"path": "res://scenes/ui/day_summary.tscn", "open": "show_report"},
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 101
	var press_back := func(kind: int) -> void:
		if kind == 0:
			for pressed in [true, false]:
				var ev := InputEventKey.new()
				ev.keycode = KEY_ESCAPE
				ev.physical_keycode = KEY_ESCAPE
				ev.pressed = pressed
				Input.parse_input_event(ev)
		elif kind == 1:
			for pressed in [true, false]:
				var ev := InputEventJoypadButton.new()
				ev.button_index = JOY_BUTTON_B
				ev.pressed = pressed
				ev.device = 0
				Input.parse_input_event(ev)
		else:
			for pressed in [true, false]:
				var ev := InputEventJoypadButton.new()
				ev.button_index = JOY_BUTTON_A
				ev.pressed = pressed
				ev.device = 0
				Input.parse_input_event(ev)
	for i in range(24):
		var spec: Dictionary = overlays[rng.randi() % overlays.size()]
		var key := str(spec["path"]).get_file().get_basename()
		var node := (load(str(spec["path"])) as PackedScene).instantiate() as CanvasLayer
		world.add_child(node)
		await process_frame
		if key == "quest_board":
			node.call("open_board", "board")
		elif key == "day_summary":
			node.call("show_report", {"items": [], "count": 0, "total": 0}, "春 1日", "周一")
		else:
			node.call(str(spec["open"]))
		await process_frame
		await process_frame
		_assert_true(paused, key + ": opens over a frozen world (iter %d)" % i)
		var kind := rng.randi() % 4
		if kind == 3:
			# Scene teardown frees the overlay without a close key: _exit_tree must
			# hand back the pause/modal key it took.
			node.queue_free()
			await process_frame
			await process_frame
		else:
			press_back.call(kind)
			await process_frame
			await process_frame
			if kind == 2 and is_instance_valid(node) and node.visible:
				# A performs whatever row holds focus (buy, travel, save, mute...);
				# the overlay staying open is correct, so back out afterwards.
				press_back.call(0)
				await process_frame
				await process_frame
		_assert_true(not paused, key + ": close key %d hands the world back unpaused (iter %d)" % [kind, i])
		_assert_true(not gs.has_open_modal(), key + ": close key %d leaves no modal key (iter %d)" % [kind, i])
		if is_instance_valid(node):
			node.queue_free()
			await process_frame
		# Never let a bad iteration poison the next one's premise.
		paused = false
		gs.clear_open_modals()
		# The next open must still work: a leaked pause would have refused it.
		if dm.is_active:
			dm.force_close()
			await process_frame
	world.queue_free()
	await process_frame
	root.size = saved_size
	gs.auto_day_cycle = true
	_reset_ui_state()


func _test_day_summary_disconnect_guards() -> void:
	# Online the morning report holds a modal key instead of the tree pause.
	# Whether to release it was decided by asking NetworkManager.is_multiplayer()
	# at close time; if the connection dropped while the report was open, the
	# answer flipped to false and the key it had taken survived, so every later
	# overlay (shop, bag, board) refused to open for the rest of the visit.
	_reset_ui_state()
	var nm_ds := root.get_node("NetworkManager")
	nm_ds.call("disconnect_from_server")
	gs.reset_new_game("结算断线", "boy", "spring", "sunny")
	gs.clear_open_modals()
	nm_ds.set("mode", 2)  # NetworkManager.NetMode.DEDICATED_SERVER: is_multiplayer() true
	var report := (load("res://scenes/ui/day_summary.tscn") as PackedScene).instantiate() as CanvasLayer
	root.add_child(report)
	await process_frame
	report.call("show_report", {"items": [], "count": 0, "total": 0}, "春 1日", "周一")
	await process_frame
	_assert_true(gs.has_open_modal(), "The online report holds its modal key while open")
	nm_ds.set("mode", 0)  # the link drops while the report is still on screen
	for pressed in [true, false]:
		var ev := InputEventJoypadButton.new()
		ev.button_index = JOY_BUTTON_B
		ev.pressed = pressed
		ev.device = 0
		Input.parse_input_event(ev)
	await process_frame
	await process_frame
	_assert_true(not is_instance_valid(report) or not report.visible, "B closes the report after a disconnect")
	_assert_true(not gs.has_open_modal(), "The report releases its modal key even if the link dropped")
	# The next overlay must still open: a leaked key would refuse it.
	nm_ds.set("mode", 2)
	var shop := (load("res://scenes/ui/seed_shop.tscn") as PackedScene).instantiate() as CanvasLayer
	root.add_child(shop)
	await process_frame
	shop.call("open_shop")
	await process_frame
	_assert_true(shop.visible and gs.has_open_modal(), "A shop still opens after the dropped-link report")
	shop.call("_close")
	await process_frame
	await process_frame
	nm_ds.set("mode", 0)
	gs.clear_open_modals()
	if is_instance_valid(report):
		report.queue_free()
		await process_frame
	_reset_ui_state()


func _test_world_input_fuzz_guards() -> void:
	# Seeded monkey test over the real cottage yard: random movement, tool swings,
	# hotbar keys, menus, gifts, eating and back keys. It asserts the invariants a
	# player would notice breaking (position, pause, modal keys, dialogue) while
	# the suite run itself is watcher for SCRIPT ERROR output: any crash inside a
	# handler shows up there even when no assertion fires.
	_reset_ui_state()
	var nm_fz := root.get_node("NetworkManager")
	nm_fz.call("disconnect_from_server")
	gs.reset_new_game("随机输入", "boy", "spring", "sunny")
	gs.set_flag("intro_seen", true)
	gs.auto_day_cycle = false
	gs.auto_weather_cycle = false
	var world := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(world)
	await process_frame
	await process_frame
	dm.force_close()
	await process_frame
	var player := world.get_node("YSortRoot/Player") as CharacterBody2D
	var spawn := player.global_position
	var map_w := float(int(world.get("map_width_tiles"))) * 16.0
	var map_h := float(int(world.get("map_height_tiles"))) * 16.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 102
	var dirs := ["move_up", "move_down", "move_left", "move_right"]
	var keys := [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_C, KEY_J, KEY_G, KEY_X, KEY_9, KEY_0, KEY_MINUS, KEY_EQUAL]
	var tap_key := func(code: int) -> void:
		for pressed in [true, false]:
			var ev := InputEventKey.new()
			ev.keycode = code
			ev.physical_keycode = code
			ev.pressed = pressed
			Input.parse_input_event(ev)
	var tap_joy := func(button: int) -> void:
		for pressed in [true, false]:
			var ev := InputEventJoypadButton.new()
			ev.button_index = button
			ev.pressed = pressed
			ev.device = 0
			Input.parse_input_event(ev)
	for i in range(240):
		# Keep the walk inside the yard: portals sit on the map edges.
		player.global_position = spawn + Vector2(rng.randf_range(-40, 40), rng.randf_range(-40, 40))
		var dir := str(dirs[rng.randi() % dirs.size()])
		Input.action_press(dir)
		await physics_frame
		await physics_frame
		Input.action_release(dir)
		var roll := rng.randi() % 10
		if roll == 0:
			tap_key.call(KEY_F)
		elif roll == 1:
			tap_key.call(KEY_E)
		elif roll == 2:
			tap_key.call(int(keys[rng.randi() % keys.size()]))
		elif roll == 3:
			tap_key.call(KEY_ESCAPE)
		elif roll == 4:
			tap_joy.call(JOY_BUTTON_B)
		elif roll == 5:
			tap_joy.call(JOY_BUTTON_A)
		elif roll == 6:
			player.call("exit_seat")
		await process_frame
		if dm.is_active:
			dm.force_close()
			await process_frame
		if i % 40 == 39:
			# Release anything a handler left open, then re-assert the invariants.
			if paused:
				paused = false
			gs.clear_open_modals()
			for child in world.get_children():
				if child is CanvasLayer and child.has_method("force_resolve"):
					child.call("force_resolve", false)
				elif child is CanvasLayer and child != world.get("_hud") and child.get_script() != null and \
						str(child.get_script().resource_path).contains("/ui/"):
					child.queue_free()
			await process_frame
			_assert_true(not paused, "Fuzz round %d leaves the world running" % i)
			_assert_true(not gs.has_open_modal(), "Fuzz round %d leaves no modal key" % i)
			_assert_true(not dm.is_active, "Fuzz round %d leaves no dialogue open" % i)
			_assert_true(player.global_position.x >= -64.0 and player.global_position.y >= -64.0
				and player.global_position.x <= map_w + 64.0 and player.global_position.y <= map_h + 64.0,
				"Fuzz round %d keeps the player on the map (pos=%s)" % [i, str(player.global_position)])
	for dir in dirs:
		Input.action_release(dir)
	world.queue_free()
	await process_frame
	gs.auto_day_cycle = true
	gs.auto_weather_cycle = true
	_reset_ui_state()


func _test_keypad_enter_interact_guards() -> void:
	# README promises interaction/advance on 小键盘 Enter, but only the main
	# Return key was bound to `interact`: a numpad Enter player could walk up to
	# a sign and press it with nothing happening.
	_reset_ui_state()
	var nm_kp := root.get_node("NetworkManager")
	nm_kp.call("disconnect_from_server")
	gs.reset_new_game("小键盘交互", "boy", "spring", "sunny")
	gs.set_flag("intro_seen", true)
	dm.force_close()
	var kp := InputEventKey.new()
	kp.keycode = KEY_KP_ENTER
	kp.physical_keycode = KEY_KP_ENTER
	kp.pressed = true
	_assert_true(InputMap.event_is_action(kp, "interact"),
		"Keypad Enter is bound to interact")
	var world := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(world)
	await process_frame
	await physics_frame
	dm.force_close()
	await process_frame
	var player := world.get_node("YSortRoot/Player") as CharacterBody2D
	var sign_node := (load("res://scenes/entities/signpost.tscn") as PackedScene).instantiate()
	world.add_child(sign_node)
	sign_node.global_position = player.global_position + Vector2(0, 22)
	await physics_frame
	await physics_frame
	player.call("_refresh_interactable")
	_assert_true(player.get("_active_target") == sign_node, "The sign is the interact target")
	for pressed in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = KEY_KP_ENTER
		ev.physical_keycode = KEY_KP_ENTER
		ev.pressed = pressed
		Input.parse_input_event(ev)
	await process_frame
	await process_frame
	_assert_true(bool(dm.get("is_active")), "Keypad Enter opens the sign's dialogue")
	dm.force_close()
	await process_frame
	sign_node.queue_free()
	world.queue_free()
	await process_frame
	_reset_ui_state()


func _rel_luminance(c: Vector3) -> float:
	var f := func(v: float) -> float:
		return v / 12.92 if v <= 0.03928 else pow((v + 0.055) / 1.055, 2.4)
	return 0.2126 * f.call(c.x) + 0.7152 * f.call(c.y) + 0.0722 * f.call(c.z)


func _contrast_ratio(a: Vector3, b: Vector3) -> float:
	var l1 := _rel_luminance(a)
	var l2 := _rel_luminance(b)
	return (maxf(l1, l2) + 0.05) / (minf(l1, l2) + 0.05)


func _test_disabled_button_contrast_guard() -> void:
	# A disabled button still has to say why (an unaffordable price, a locked
	# tool). The theme's near-white disabled font sat on the muted gray wood
	# texture at 1.8:1, so at 18 coins every tool-shop row was disabled and
	# unreadable. Keep the label at WCAG large-text contrast (4.5:1) or better.
	var theme_res := load("res://resources/default_theme.tres") as Theme
	_assert_true(theme_res != null, "The default theme loads")
	if theme_res == null:
		return
	var font_col := theme_res.get_color("font_disabled_color", "Button")
	var sb := theme_res.get_stylebox("disabled", "Button") as StyleBoxTexture
	_assert_true(sb != null and sb.texture != null, "The disabled button carries a texture style")
	if sb == null or sb.texture == null:
		return
	var img := sb.texture.get_image()
	_assert_true(img != null and img.get_width() > 4 and img.get_height() > 4, "The disabled texture has pixels")
	if img == null or img.get_width() <= 4:
		return
	var x0 := img.get_width() / 4
	var x1 := img.get_width() * 3 / 4
	var y0 := img.get_height() / 4
	var y1 := img.get_height() * 3 / 4
	var acc := Vector3.ZERO
	var samples := 0
	for y in range(y0, y1):
		for x in range(x0, x1):
			var c := img.get_pixel(x, y)
			acc += Vector3(c.r, c.g, c.b)
			samples += 1
	_assert_true(samples > 0, "Disabled texture sampling covers the button face")
	var bg := acc / maxf(1.0, float(samples))
	var ratio := _contrast_ratio(Vector3(font_col.r, font_col.g, font_col.b), bg)
	_assert_true(ratio >= 4.5, "Disabled button label keeps >=4.5:1 contrast (got %.2f)" % ratio)


func _test_stacked_overlays_guards() -> void:
	# Overlays can legitimately stack: the morning report can open while a shop is
	# up (2 AM timeout, a co-op day roll), and the pause menu can open over the
	# report. Each must release only the freeze it took: the first close must not
	# resume the world underneath the second, and neither may leave a stale pause
	# or modal key behind.
	_reset_ui_state()
	var nm_st := root.get_node("NetworkManager")
	nm_st.call("disconnect_from_server")
	gs.reset_new_game("叠层守卫", "boy", "spring", "sunny")
	gs.set_flag("intro_seen", true)
	dm.force_close()
	var world := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(world)
	await process_frame
	await process_frame
	if dm.is_active:
		dm.force_close()
		await process_frame
	var report := {"items": [], "count": 0, "total": 0}
	# a) shop then report, close shop first: the report still owns the pause.
	var shop := (load("res://scenes/ui/seed_shop.tscn") as PackedScene).instantiate() as CanvasLayer
	world.add_child(shop)
	await process_frame
	shop.call("open_shop")
	await process_frame
	var ds := (load("res://scenes/ui/day_summary.tscn") as PackedScene).instantiate() as CanvasLayer
	world.add_child(ds)
	await process_frame
	ds.call("show_report", report, "春 1日", "周一")
	await process_frame
	_assert_true(paused and shop.visible and ds.visible, "Shop and report stack over one frozen world")
	shop.call("_close")
	await process_frame
	await process_frame
	_assert_true(paused, "Closing the shop under a report does not resume the world")
	_assert_true(ds.visible, "The report survives the shop closing")
	ds.call("_close")
	await process_frame
	await process_frame
	_assert_true(not paused, "Closing the report afterwards resumes the world")
	_assert_true(not gs.has_open_modal(), "Single-player stacking leaves no modal key")

	# b) reverse order: report then shop, close report first, shop still owns it.
	shop = (load("res://scenes/ui/seed_shop.tscn") as PackedScene).instantiate() as CanvasLayer
	world.add_child(shop)
	await process_frame
	shop.call("open_shop")
	await process_frame
	ds = (load("res://scenes/ui/day_summary.tscn") as PackedScene).instantiate() as CanvasLayer
	world.add_child(ds)
	await process_frame
	ds.call("show_report", report, "春 1日", "周一")
	await process_frame
	ds.call("_close")
	await process_frame
	await process_frame
	_assert_true(paused and shop.visible, "Closing the report under a shop keeps the shop's pause")
	shop.call("_close")
	await process_frame
	await process_frame
	_assert_true(not paused, "The shop still releases its own pause afterwards")

	# c) pause menu over the report: the menu refuses to claim a second pause.
	ds = (load("res://scenes/ui/day_summary.tscn") as PackedScene).instantiate() as CanvasLayer
	world.add_child(ds)
	await process_frame
	ds.call("show_report", report, "春 1日", "周一")
	await process_frame
	var menu := (load("res://scenes/ui/pause_menu.tscn") as PackedScene).instantiate() as CanvasLayer
	world.add_child(menu)
	await process_frame
	menu.call("open_menu")
	await process_frame
	_assert_true(paused and menu.visible and ds.visible, "Pause menu stacks over the report")
	menu.call("close_menu")
	await process_frame
	await process_frame
	_assert_true(paused, "Closing the pause menu does not resume the world under the report")
	ds.call("_close")
	await process_frame
	await process_frame
	_assert_true(not paused, "The report still releases the last pause")

	# d) Online: both hold their own modal key; closing one keeps the other's.
	nm_st.set("mode", 2)
	gs.clear_open_modals()
	shop = (load("res://scenes/ui/seed_shop.tscn") as PackedScene).instantiate() as CanvasLayer
	world.add_child(shop)
	await process_frame
	shop.call("open_shop")
	await process_frame
	ds = (load("res://scenes/ui/day_summary.tscn") as PackedScene).instantiate() as CanvasLayer
	world.add_child(ds)
	await process_frame
	ds.call("show_report", report, "春 1日", "周一")
	await process_frame
	_assert_true(gs.has_open_modal(), "Online stacked overlays hold a modal key")
	shop.call("_close")
	await process_frame
	await process_frame
	_assert_true(gs.has_open_modal(), "Closing one online overlay keeps the other's modal key")
	ds.call("_close")
	await process_frame
	await process_frame
	_assert_true(not gs.has_open_modal(), "Closing both online overlays clears every key")
	nm_st.set("mode", 0)
	gs.clear_open_modals()
	world.queue_free()
	await process_frame
	_reset_ui_state()


func _test_slider_focus_affordance_guard() -> void:
	# Keyboard/gamepad players reach the two volume sliders with the D-pad, but
	# the theme had no HSlider focus style: the focused slider looked identical
	# to the idle one, so the player could not tell which slider Left/Right was
	# about to change. Keep a visible focus ring defined for the slider.
	var theme_res := load("res://resources/default_theme.tres") as Theme
	_assert_true(theme_res != null, "The default theme loads")
	if theme_res == null:
		return
	var focus_sb := theme_res.get_stylebox("focus", "HSlider") as StyleBoxFlat
	_assert_true(focus_sb != null, "The slider defines a focus style")
	if focus_sb == null:
		return
	var ring := mini(mini(focus_sb.border_width_left, focus_sb.border_width_top),
		mini(focus_sb.border_width_right, focus_sb.border_width_bottom))
	_assert_true(ring >= 2, "The slider focus ring is at least 2 px (got %d)" % ring)
	_assert_true(focus_sb.border_color.a > 0.9, "The slider focus ring is opaque")
	var slider := HSlider.new()
	_assert_true(slider.focus_mode == Control.FOCUS_ALL, "Sliders stay reachable by keyboard/gamepad focus")
	slider.free()


func _test_mp_chat_bubble_guards() -> void:
	# Remote chat used a character cap (36) instead of a width cap: 36 CJK
	# glyphs measure ~680 design px in the 336 px ChatBubble box, so the Label
	# grew and drew a long line skewed to the right of the speaker (and much
	# wider on zoomed-in maps). The box must fit the rendered width and stay
	# centred on the actor.
	_reset_ui_state()
	var rp := (load("res://scenes/entities/remote_player.tscn") as PackedScene).instantiate()
	root.add_child(rp)
	await process_frame
	rp.call("setup", 99, {"player_name": "气泡同伴", "pos": Vector2.ZERO})
	var long_cjk := "这是一条很长很长的联机聊天消息用来测试气泡是否会把文字画到屏幕外面去呀"
	rp.call("show_chat_bubble", long_cjk)
	await process_frame
	var lbl := rp.get_node("ChatBubble") as Label
	var font := lbl.get_theme_font("font")
	var fs := lbl.get_theme_font_size("font_size")
	_assert_true(lbl.visible, "A chat bubble shows on a fresh message")
	_assert_true(lbl.size.x <= 336.5, "CJK chat bubble stays in its 336 px box (got %.1f)" % lbl.size.x)
	if font != null:
		var tw := font.get_string_size(lbl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		_assert_true(tw <= lbl.size.x + 1.0, "Chat text fits the fitted box (text=%.1f box=%.1f)" % [tw, lbl.size.x])
	_assert_true(absf(lbl.position.x + lbl.size.x * lbl.scale.x * 0.5) <= 1.0,
		"Chat bubble is centred on the speaker (x=%.1f w=%.1f s=%.3f)" % [lbl.position.x, lbl.size.x, lbl.scale.x])
	_assert_true(lbl.text.ends_with("…"), "Truncated chat text ends with an ellipsis")
	var long_ascii := "This is a deliberately long chatter line that should not run off the actor"
	rp.call("show_chat_bubble", long_ascii)
	await process_frame
	_assert_true(lbl.size.x <= 336.5, "ASCII chat bubble stays in its 336 px box (got %.1f)" % lbl.size.x)
	if font != null:
		var tw2 := font.get_string_size(lbl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		_assert_true(tw2 <= lbl.size.x + 1.0, "ASCII chat text fits the fitted box (text=%.1f box=%.1f)" % [tw2, lbl.size.x])
	_assert_true(absf(lbl.position.x + lbl.size.x * lbl.scale.x * 0.5) <= 1.0, "ASCII chat bubble stays centred")
	# A short message still centres instead of keeping the scene's -56 left anchor.
	rp.call("show_chat_bubble", "晚安")
	await process_frame
	_assert_true(absf(lbl.position.x + lbl.size.x * lbl.scale.x * 0.5) <= 1.0, "Short chat bubble is centred too")
	# A live resize re-applies the counter-scale; the bubble must re-centre at the
	# new scale instead of keeping an offset computed for the old zoom.
	rp.call("show_chat_bubble", long_cjk)
	await process_frame
	rp.call("apply_zoom_scale", 4.0)
	await process_frame
	_assert_true(absf(lbl.position.x + lbl.size.x * lbl.scale.x * 0.5) <= 1.0,
		"Chat bubble re-centres after a zoom change (x=%.1f w=%.1f s=%.3f)" % [lbl.position.x, lbl.size.x, lbl.scale.x])
	rp.queue_free()
	await process_frame
	_reset_ui_state()


func _test_mp_death_settle_guard() -> void:
	# Co-op defeat was settled only on the client: it deducted coins locally and
	# toasted a loss, but the server wallet never changed (the next delta restored
	# it). The server now settles the 10% capped loss; the client defers and only
	# revives locally.
	_reset_ui_state()
	var old_coins := int(gs.coins)
	var old_health := float(gs.health)
	var nm_death := root.get_node("NetworkManager")
	nm_death.call("disconnect_from_server")
	var rec := {"coins": 100, "max_health": 100.0, "health": 100.0}
	var settled: Dictionary = nm_death.call("_settle_player_death", rec)
	_assert_eq(int(settled.get("loss", -1)), 10, "A 100-coin defeat loses 10 coins")
	_assert_eq(int(rec.get("coins", -1)), 90, "The server wallet pays the defeat loss")
	_assert_eq(int(round(float(rec.get("health", 0.0)))), 60, "The server revives at 60% health")
	var poor := {"coins": 3, "max_health": 100.0, "health": 100.0}
	var poor_res: Dictionary = nm_death.call("_settle_player_death", poor)
	_assert_eq(int(poor_res.get("loss", -1)), 0, "A 3-coin defeat loses nothing")
	_assert_eq(int(poor.get("coins", -1)), 3, "A poor wallet is not driven negative")
	var huge := {"coins": 1000000000, "max_health": "oops", "health": 100.0}
	var huge_res: Dictionary = nm_death.call("_settle_player_death", huge)
	_assert_eq(int(huge_res.get("loss", -1)), int(gs.PASS_OUT_GOLD_CAP), "The defeat loss is capped")
	_assert_eq(int(round(float(huge.get("health", 0.0)))), 60, "A malformed max_health falls back to 100")
	# Client branch: no local deduction, no local toast; the server delta owns it.
	nm_death.set("mode", 1)  # NetworkManager.NetMode.CLIENT
	nm_death.set("client_welcome_received", false)
	gs.coins = 100
	gs.health = 1.0
	var toasts: Array[String] = []
	gs.toast_requested.connect(func(t: String) -> void: toasts.append(t))
	var client_loss := int(gs.handle_player_death())
	_assert_eq(client_loss, 0, "A co-op client reports the defeat instead of deducting")
	_assert_eq(int(gs.coins), 100, "A co-op client keeps its coins until the server answers")
	_assert_true(toasts.is_empty(), "A co-op client does not toast a loss the server never applied")
	_assert_eq(int(round(gs.health)), 60, "The co-op client still revives at 60% health locally")
	nm_death.set("mode", 0)
	_reset_ui_state()


func _test_long_season_cycle_guards() -> void:
	# Four full seasons plus a bit: day/year/week rollovers, yearly festival
	# claims and per-day resets used to be exercised one day at a time only.
	# This soaks the calendar for 132 days and claims every festival on the way,
	# including the second year's spring festival.
	_reset_ui_state()
	var nm_cycle := root.get_node("NetworkManager")
	nm_cycle.call("disconnect_from_server")
	gs.reset_new_game("季节长跑", "boy", "spring", "sunny")
	gs.auto_day_cycle = false
	gs.auto_weather_cycle = true
	gs.auto_season_cycle = true
	var claims := 0
	var gifts: Dictionary = {}
	var seen_keys: Dictionary = {}
	for _i in range(132):
		_assert_true(gs.current_day >= 1 and gs.current_day <= 28,
			"Day stays in 1..28 (got %d at year %d)" % [gs.current_day, gs.current_year])
		_assert_true(gs.current_season in gs.SEASONS, "Season stays valid (got %s)" % gs.current_season)
		_assert_true(not gs.get_weekday_name().is_empty(), "Weekday label is never empty")
		_assert_true(int(gs.coins) >= 0, "Coins never go negative")
		if gs.is_festival_today():
			var res: Dictionary = gs.claim_festival_gift()
			if bool(res.get("ok", false)) and str(res.get("reason", "")) != "sent":
				claims += 1
				var gift := str(res.get("gift", ""))
				gifts[gift] = int(gifts.get(gift, 0)) + 1
				var fkey := "%d_%s_%d" % [gs.current_year, gs.current_season, gs.current_day]
				_assert_true(not seen_keys.has(fkey), "A festival day is claimed once: " + fkey)
				seen_keys[fkey] = true
		gs.sleep_to_next_day()
	# 132 rolls from Year 1 Spring 1 land on Year 2 Spring 21: every Year 1
	# festival (4) plus Year 2's spring festival (1) were claimable.
	_assert_eq(int(gs.current_year), 2, "132 days advance into Year 2")
	_assert_eq(gs.current_season, "spring", "132 days land back in spring")
	_assert_eq(gs.current_day, 21, "132 days land on Spring 21")
	_assert_eq(claims, 5, "Five festival gifts were claimable across the two years")
	_assert_eq(gs.festival_claims.size(), 5, "Festival claims are keyed per year/season/day")
	for gift in gifts.keys():
		_assert_eq(gs.get_item_count(str(gift)), int(gifts[gift]),
			"Every claimed festival gift is in the bag: " + str(gift))
	_reset_ui_state()


func _test_overlay_layer_guards() -> void:
	# Z-order contract for every screen-owning CanvasLayer:
	#   world grade (14) < weather (15) < HUD (20) < dialogue (50)
	#   < shops/backpack/journal/elevator (58) < pause + fishing (60)
	#   < day summary (61) < toasts (90) < scene fade (100)
	# A full-screen Dim paints over everything in a lower layer, so a toast left
	# in the HUD layer is invisible behind a shop/pause/day-summary panel.
	var saved_size := root.size
	root.size = Vector2i(1280, 720)
	_reset_ui_state()
	var nm := root.get_node("NetworkManager")
	nm.call("disconnect_from_server")
	nm.set("mode", 0)

	var shops := [
		"res://scenes/ui/seed_shop.tscn",
		"res://scenes/ui/tool_shop.tscn",
		"res://scenes/ui/community_center.tscn",
		"res://scenes/ui/crafting_menu.tscn",
		"res://scenes/ui/cooking_pot.tscn",
		"res://scenes/ui/quest_board.tscn",
		"res://scenes/ui/mine_elevator_ui.tscn",
		"res://scenes/ui/backpack_modal.tscn",
	]
	var all_paths: Array = shops.duplicate()
	all_paths.append_array([
		"res://scenes/ui/dialogue_box.tscn",
		"res://scenes/ui/pause_menu.tscn",
		"res://scenes/ui/fishing_minigame.tscn",
		"res://scenes/ui/day_summary.tscn",
	])
	var layers := {}
	var highest_overlay := 0
	for path in all_paths:
		var packed := load(str(path)) as PackedScene
		_assert_true(packed != null, "Overlay scene loads for the layer map: %s" % str(path))
		if packed == null:
			continue
		var node := packed.instantiate() as CanvasLayer
		layers[str(path)] = node.layer
		highest_overlay = maxi(highest_overlay, int(node.layer))
		node.free()

	var hud_packed := load("res://scenes/ui/hud.tscn") as PackedScene
	var hud := hud_packed.instantiate() as CanvasLayer
	var hud_layer := hud.layer
	var toast_layer := hud.get_node_or_null("ToastLayer") as CanvasLayer
	var toast_layer_value := -1 if toast_layer == null else toast_layer.layer
	_assert_true(toast_layer != null, "The HUD owns a dedicated toast CanvasLayer")
	_assert_true(hud.get_node_or_null("Root/ToastPill") == null,
		"The toast pill no longer shares the HUD's own layer")
	_assert_true(toast_layer != null and toast_layer.get_node_or_null("ToastPill") != null,
		"The toast pill lives inside the toast layer")
	for path in layers:
		_assert_true(hud_layer < int(layers[path]),
			"HUD layer %d sits under %s (layer %d)" % [hud_layer, str(path).get_file(), int(layers[path])])
	_assert_true(toast_layer_value > highest_overlay,
		"Toast layer %d paints above every overlay (highest %d)" % [toast_layer_value, highest_overlay])
	_assert_true(int(layers["res://scenes/ui/day_summary.tscn"]) > int(layers["res://scenes/ui/seed_shop.tscn"]),
		"Day summary draws above the shop family")
	_assert_true(int(layers["res://scenes/ui/day_summary.tscn"]) >= int(layers["res://scenes/ui/pause_menu.tscn"]),
		"Day summary draws above the pause menu")

	var scene_mgr := root.get_node("SceneManager")
	var fade := scene_mgr.get("_fade_layer") as CanvasLayer
	_assert_true(fade != null, "SceneManager builds its fade layer")
	if fade != null:
		_assert_true(fade.layer > toast_layer_value,
			"Scene fade layer %d covers the toast layer %d" % [fade.layer, toast_layer_value])
		_assert_true(fade.layer > highest_overlay,
			"Scene fade layer %d covers every overlay (highest %d)" % [fade.layer, highest_overlay])

	# Chat shares the HUD layer but must be added after (and clear of) the belt.
	nm.set("mode", 1) # NetworkManager.NetMode.CLIENT
	root.add_child(hud)
	await process_frame
	await process_frame
	var chat := hud.get("_mp_chat_panel") as Control
	var belt := hud.get_node_or_null("Root/ToolBeltBg") as Control
	var banner := hud.get_node_or_null("Root/ActiveToolBanner") as Control
	_assert_true(chat != null, "A client HUD builds the MP chat panel")
	if chat != null and belt != null and banner != null:
		var chat_rect := chat.get_global_rect()
		_assert_true(not chat_rect.intersects(belt.get_global_rect()),
			"The chat panel stays clear of the toolbelt (chat=%s belt=%s)" % [str(chat_rect), str(belt.get_global_rect())])
		_assert_true(not chat_rect.intersects(banner.get_global_rect()),
			"The chat panel stays clear of the active-tool banner (chat=%s banner=%s)" % [str(chat_rect), str(banner.get_global_rect())])
		_assert_true(chat.get_parent() == hud.get_node("Root") and chat.get_index() > belt.get_index(),
			"The chat panel draws after the toolbelt inside the HUD layer")

	# Dialogue choices apply their effects while the next page loads, so those
	# toasts must clear the dialogue panel instead of covering its text.
	var dlg := (load("res://scenes/ui/dialogue_box.tscn") as PackedScene).instantiate() as CanvasLayer
	root.add_child(dlg)
	dlg.visible = true
	await process_frame
	var dlg_panel := dlg.get_node("RootControl/BottomMargin/Panel") as Control
	var dm_hud := root.get_node("DialogueManager")
	var was_active := bool(dm_hud.get("is_active"))
	dm_hud.set("is_active", true)
	hud.call("_play_toast", "获得金币 (+35)")
	await create_timer(0.25).timeout
	var lifted := (hud.get_node("ToastLayer/ToastPill") as Control).get_global_rect()
	_assert_true(lifted.end.y <= dlg_panel.get_global_rect().position.y + 0.5,
		"Dialogue-time toast sits above the dialogue panel (toast=%s panel=%s)" % [str(lifted), str(dlg_panel.get_global_rect())])
	dm_hud.set("is_active", false)
	var toast_tween := hud.get("_toast_tween") as Tween
	if toast_tween != null and toast_tween.is_valid():
		toast_tween.kill()
	hud.set("_toast_tween", null)
	hud.call("_play_toast", "普通提示")
	await create_timer(0.25).timeout
	var normal := (hud.get_node("ToastLayer/ToastPill") as Control).get_global_rect()
	_assert_true(is_equal_approx(normal.position.y, 14.0) and normal.end.y <= dlg_panel.get_global_rect().position.y + 0.5,
		"Normal toasts stay in the sleek top-center lane (normal=%s lifted=%s)" % [str(normal), str(lifted)])
	dlg.queue_free()
	dm_hud.set("is_active", was_active)
	await process_frame

	# Back to single player: the shop must take the tree pause (not a modal key).
	nm.set("mode", 0)
	# A toast emitted while a shop Dim is up must be painted above it AND keep
	# animating: the shop pauses the tree in single player, and a tween bound to
	# the pausable HUD froze at alpha 0 until the panel closed.
	var shop := (load("res://scenes/ui/seed_shop.tscn") as PackedScene).instantiate() as CanvasLayer
	root.add_child(shop)
	await process_frame
	shop.call("open_shop")
	await process_frame
	_assert_true(paused, "The seed shop pauses the tree in single player")
	hud.call("show_toast", "layer probe")
	await create_timer(0.3).timeout
	var toast_pill := hud.get_node_or_null("ToastLayer/ToastPill") as Control
	_assert_true(toast_pill != null and toast_pill.modulate.a > 0.5,
		"The toast pill fades in while the shop keeps the tree paused (alpha=%.2f)" % (0.0 if toast_pill == null else toast_pill.modulate.a))
	if toast_pill != null:
		_assert_true(int(shop.layer) < toast_layer_value,
			"An open shop (layer %d) cannot paint over the toast (layer %d)" % [shop.layer, toast_layer_value])
	shop.call("_close")
	await process_frame
	_assert_true(not paused, "Closing the shop resumes the tree after the toast probe")
	# Seed shop._close() queue_frees itself; calling free() again corrupts the heap.
	if is_instance_valid(shop):
		shop.free()
	hud.free()
	await process_frame
	nm.call("disconnect_from_server")
	nm.set("mode", 0)
	root.size = saved_size
	_reset_ui_state()


func _test_close_save_guards() -> void:
	# Closing the window used to bypass the game entirely: a player who built
	# for an hour without sleeping lost everything. A real close request now
	# saves the live single-player world position first; multiplayer is owned by
	# the server and the title/menus have nothing to save.
	_reset_ui_state()
	var nm_close := root.get_node("NetworkManager")
	nm_close.call("disconnect_from_server")
	var scene_mgr := root.get_node("SceneManager")
	var save_path := "user://verify_close_save.json"
	var client_path := "user://verify_close_save_mp.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(client_path))
	scene_mgr.call("transition_to", "cottage_yard", "DefaultSpawn", false)
	var guard := 0
	while bool(scene_mgr.get("is_transitioning")) and guard < 600:
		guard += 1
		await process_frame
	await process_frame
	_assert_true(current_scene != null and current_scene.scene_file_path == "res://scenes/world/cottage_yard.tscn",
		"The close-save probe reaches the yard")
	if current_scene == null:
		_reset_ui_state()
		return
	var player := current_scene.get_node("YSortRoot/Player") as Node2D
	player.global_position = Vector2(321.0, 123.0)
	_assert_true(bool(scene_mgr.call("save_world_before_quit", save_path)),
		"A single-player close request saves the running world")
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	var data: Dictionary = parsed if typeof(parsed) == TYPE_DICTIONARY else {}
	_assert_eq(str(data.get("current_scene_id", "")), "cottage_yard", "The close save names the live map")
	var pos: Dictionary = data.get("player_pos", {})
	_assert_true(absf(float(pos.get("x", 0.0)) - 321.0) < 0.01 and absf(float(pos.get("y", 0.0)) - 123.0) < 0.01,
		"The close save stores the live player position (got %s)" % str(pos))
	nm_close.set("mode", 1) # NetworkManager.NetMode.CLIENT
	_assert_true(not bool(scene_mgr.call("save_world_before_quit", client_path)),
		"A co-op client does not fork a local save on close")
	_assert_true(not FileAccess.file_exists(client_path), "A co-op close leaves no local save file")
	# A real close on a client must close the peer, not let the server keep a
	# ghost online until the ENet timeout (that ghost also blocks the sleep vote).
	scene_mgr.call("shutdown_for_quit")
	_assert_eq(int(nm_close.get("mode")), 0, "A co-op close disconnects the client cleanly")
	_assert_true(not FileAccess.file_exists(client_path), "A clean co-op close still writes no local save")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(client_path))
	# Leave no live scene behind: a lingering TitleScreen would consume Esc in
	# later overlay tests (the title opens settings on Esc).
	var leftover := current_scene
	if leftover != null:
		leftover.queue_free()
		await process_frame
	await process_frame
	_assert_true(current_scene == null, "The close-save probe leaves no live scene")
	_reset_ui_state()


func _test_mp_quest_payout_guard() -> void:
	# Co-op quest rewards used to be paid by the client only: shipping quests are
	# completed by a server action, so they never paid there, and a local
	# completion could be lost if the socket dropped before the next snapshot.
	# The server now pays once on completion and pushes a full authoritative
	# delta; the client only advances progress/status locally.
	_reset_ui_state()
	var nm_q := root.get_node("NetworkManager")
	nm_q.call("disconnect_from_server")
	var rec := {
		"coins": 10,
		"inventory": {},
		"active_quests": [{
			"id": "q_pay", "title": "收成检查", "type": "harvest",
			"status": "active", "target": 2, "goal": 2, "progress": 0,
			"reward_coins": 70, "reward": 70,
			"reward_item": "carrot", "reward_amount": 1,
		}],
	}
	var done: Array = nm_q.call("_rec_advance_quests", rec, "harvest", 1)
	_assert_eq(done.size(), 0, "A partly finished server quest pays nothing yet")
	done = nm_q.call("_rec_advance_quests", rec, "harvest", 1)
	_assert_eq(done.size(), 1, "Completing a server quest returns it exactly once")
	_assert_eq(int(rec.get("coins", -1)), 80, "The server wallet pays the quest coins")
	_assert_eq(int((rec.get("inventory", {}) as Dictionary).get("carrot", 0)), 1, "The server grants the quest item")
	var q0: Dictionary = (rec.get("active_quests", []) as Array)[0]
	_assert_eq(str(q0.get("status", "")), "completed", "The server marks the quest completed")
	done = nm_q.call("_rec_advance_quests", rec, "harvest", 1)
	_assert_eq(done.size(), 0, "A completed server quest never pays twice")
	_assert_eq(int(rec.get("coins", -1)), 80, "The wallet stays at one payout")

	# Client side: progress/status update locally, no local coins/toast.
	nm_q.set("mode", 1) # NetworkManager.NetMode.CLIENT
	gs.reset_new_game("联机委托", "boy", "spring", "sunny")
	gs.active_quests.clear()
	gs.active_quests.append({
		"id": "q_client", "title": "本地检查", "type": "harvest",
		"status": "active", "target": 1, "progress": 0,
		"reward_coins": 70, "reward_item": "carrot", "reward_amount": 1,
	})
	var coins_before := int(gs.coins)
	var toasts_q: Array[String] = []
	gs.toast_requested.connect(func(t: String) -> void: toasts_q.append(t))
	gs.advance_quests("harvest", 1)
	_assert_eq(str((gs.active_quests[0] as Dictionary).get("status", "")), "completed", "The client still shows the quest completed")
	_assert_eq(int(gs.coins), coins_before, "The co-op client does not pay the reward locally")
	_assert_true(toasts_q.is_empty(), "The co-op client does not toast a reward the server owns")
	nm_q.set("mode", 0)
	_reset_ui_state()


func _test_pause_menu_guards() -> void:
	# The pause menu must release exactly the pause/modal it took in open_menu().
	# Another overlay can already own the pause, and a server drop flips the
	# client to single player while the menu is open, so neither branch may be
	# derived from the mode at close time.
	_reset_ui_state()
	var nm_pm := root.get_node("NetworkManager")
	nm_pm.call("disconnect_from_server")
	var pm_packed := load("res://scenes/ui/pause_menu.tscn") as PackedScene
	_assert_true(pm_packed != null, "PauseMenu scene loads for the ownership test")

	# Single player: open/close is symmetric, and a teardown while open releases it.
	var pm := pm_packed.instantiate() as CanvasLayer
	root.add_child(pm)
	await process_frame
	pm.call("open_menu")
	_assert_true(paused, "Pause menu pauses the world in single player")
	pm.call("close_menu")
	_assert_true(not paused, "Pause menu close restores the world")
	pm.call("open_menu")
	root.remove_child(pm)
	pm.free()
	_assert_true(not paused, "Pause menu freed while open restores the clock")

	# A pause owned by somebody else stays owned by them.
	var stacked := pm_packed.instantiate() as CanvasLayer
	root.add_child(stacked)
	await process_frame
	gs.set_modal_open("overlay_probe_modal", true)
	paused = true
	stacked.call("open_menu")
	stacked.call("close_menu")
	_assert_true(paused, "Pause menu close keeps a pause owned by another overlay")
	stacked.free()
	_reset_ui_state()
	await process_frame

	# HUD button + hotkey can both open it in one frame; one close must suffice.
	var twice := pm_packed.instantiate() as CanvasLayer
	root.add_child(twice)
	await process_frame
	twice.call("open_menu")
	twice.call("open_menu")
	twice.call("close_menu")
	_assert_true(not paused, "A double open still releases the world on one close")
	twice.free()
	_reset_ui_state()

	# Multiplayer: no world pause, one modal key, no local save, debug pickers gone.
	nm_pm.set("mode", 1) # NetworkManager.NetMode.CLIENT
	var mp_pm := pm_packed.instantiate() as CanvasLayer
	root.add_child(mp_pm)
	await process_frame
	mp_pm.call("open_menu")
	var mp_vbox := mp_pm.get_node("Root/CenterPanel/Margin/VBox") as VBoxContainer
	_assert_true(not paused, "MP pause menu does not freeze the client world")
	_assert_true(bool(gs.has_open_modal()), "MP pause menu registers a modal key")
	_assert_true((mp_vbox.get_node("SaveButton") as Button).disabled, "MP save button is disabled")
	_assert_true(not (mp_vbox.get_node("SeasonRow") as CanvasItem).visible, "MP hides the season picker")
	_assert_true(not (mp_vbox.get_node("WeatherRow") as CanvasItem).visible, "MP hides the weather picker")
	_assert_true(not (mp_vbox.get_node("SnowWeatherRow") as CanvasItem).visible, "MP hides the snow weather picker")
	_assert_true(not (mp_vbox.get_node("WeatherAutoButton") as CanvasItem).visible, "MP hides the weather auto toggle")
	_assert_true(not (mp_vbox.get_node("WipeSaveButton") as CanvasItem).visible, "MP hides the wipe button")
	# Never overwrite a real save to prove this: press only when none exists, and
	# drop the file a regression would create (a real save is left untouched).
	if not bool(sm.has_save()):
		mp_pm.call("_on_save_pressed")
		_assert_true(not bool(sm.has_save()), "Pressing save in MP writes no local save")
		if bool(sm.has_save()):
			DirAccess.remove_absolute(ProjectSettings.globalize_path("user://cozy_zone_save.json"))
	# A server drop flips the mode before the player closes the menu.
	nm_pm.set("mode", 0) # NetworkManager.NetMode.SINGLEPLAYER
	mp_pm.call("close_menu")
	_assert_true(not bool(gs.has_open_modal()), "Closing after an MP drop still clears the modal key")
	mp_pm.free()
	nm_pm.call("disconnect_from_server")
	_reset_ui_state()
	await process_frame

	# Audio controls mirror AudioManager on reopen, and opening never writes them.
	var bgm_backup := float(am.bgm_volume)
	var sfx_backup := float(am.sfx_volume)
	am.set_bgm_volume(0.42, false)
	am.set_sfx_volume(0.61, false)
	var audio_pm := pm_packed.instantiate() as CanvasLayer
	root.add_child(audio_pm)
	await process_frame
	audio_pm.call("open_menu")
	_assert_eq(int((audio_pm.get_node("Root/CenterPanel/Margin/VBox/BGMRow/BGMSlider") as HSlider).value), 42,
		"Pause menu BGM slider reflects AudioManager on reopen")
	_assert_eq((audio_pm.get_node("Root/CenterPanel/Margin/VBox/BGMRow/BGMValueLabel") as Label).text, "42%",
		"Pause menu BGM label reflects AudioManager on reopen")
	_assert_eq(int((audio_pm.get_node("Root/CenterPanel/Margin/VBox/SFXRow/SFXSlider") as HSlider).value), 61,
		"Pause menu SFX slider reflects AudioManager on reopen")
	audio_pm.call("close_menu")
	audio_pm.free()
	am.set_bgm_volume(bgm_backup, false)
	am.set_sfx_volume(sfx_backup, false)
	_reset_ui_state()
	await process_frame


func _test_pause_menu_modal_guard() -> void:
	# Esc must not stack the pause menu behind an overlay the world does not own
	# (fishing minigame / shop / day summary): both are CanvasLayer 60, the
	# overlay draws on top, and pausing the tree makes it look like a hang.
	_reset_ui_state()
	var world_ts := (load("res://scenes/world/station_path.tscn") as PackedScene).instantiate()
	root.add_child(world_ts)
	await process_frame
	await process_frame
	# Entering station_path defers _try_heart_event, which can start a story.
	# Leaving it open would swallow the Esc events below and leak into later tests.
	if dm.is_active:
		dm.force_close()
		await process_frame
	var pause: Node = null
	for c in world_ts.get_children():
		if c.has_method("toggle_menu"):
			pause = c
			break
	_assert_true(pause != null, "The world builds a pause menu")
	if pause == null:
		world_ts.free()
		return
	var esc := InputEventAction.new()
	esc.action = "pause_menu"
	esc.pressed = true
	gs.set_modal_open("probe_foreign_modal", true)
	Input.parse_input_event(esc)
	await process_frame
	_assert_true(not bool(pause.get("visible")), "Esc does not open the pause menu behind a foreign modal")
	_assert_true(not paused, "Esc behind a foreign modal leaves the clock running")
	gs.set_modal_open("probe_foreign_modal", false)
	Input.parse_input_event(esc)
	await process_frame
	_assert_true(bool(pause.get("visible")), "Esc opens the pause menu when no modal holds the input")
	_assert_true(paused, "The pause menu pauses the world in single-player")
	Input.parse_input_event(esc)
	await process_frame
	_assert_true(not bool(pause.get("visible")), "Esc closes the pause menu it opened")
	_assert_true(not paused, "Closing the pause menu restores the clock")

	# A disconnect clears every modal key but used to leave the overlay on screen:
	# for the 1.4 s before the title screen the player could walk and fish behind it.
	var mini := (load("res://scenes/ui/fishing_minigame.tscn") as PackedScene).instantiate()
	world_ts.add_child(mini)
	await process_frame
	mini.call("start", "fish", "鲜鱼", 0.5)
	_assert_true(bool(gs.has_open_modal()), "The fishing minigame owns a modal key")
	world_ts.call("_on_mp_disconnected", "断线测试")
	await process_frame
	await process_frame
	_assert_true(not bool(gs.has_open_modal()), "A disconnect clears the minigame modal key")
	_assert_true(not is_instance_valid(mini), "A disconnect closes the overlay it was showing")
	_assert_true(bool(world_ts.get_node("YSortRoot/Player").get("pause_open")),
		"A disconnect freezes the player for the exit window")
	world_ts.free()
	_reset_ui_state()
	await process_frame


func _test_title_continue_error() -> void:
	# A save that breaks between the title refresh and the click must keep the
	# load error on the badge instead of reverting to "尚未留下旅途记录".
	var real_save := "user://cozy_zone_save.json"
	var backup_existed := FileAccess.file_exists(real_save)
	var backup := FileAccess.get_file_as_string(real_save) if backup_existed else ""
	_reset_ui_state()
	gs.reset_new_game("存档甲", "boy")
	_assert_true(sm.save_game(Vector2(300.0, 200.0)), "Title test seeds a readable save")
	_assert_true(bool(sm.get_save_preview().get("ok", false)), "Title test save passes the preview")
	var ts := (load("res://scenes/ui/title_screen.tscn") as PackedScene).instantiate()
	root.add_child(ts)
	await process_frame
	var cont := ts.get_node("MainMenuLayer/MenuSignRow/ContinueSignButton") as Button
	# Break the save between the title refresh and the click.
	var f := FileAccess.open(real_save, FileAccess.WRITE)
	if f != null:
		f.store_string("{broken")
		f.close()
	ts.call("_on_continue_pressed")
	await process_frame
	var badge := (ts.get_node("MainMenuLayer/SaveBadge/SaveBadgeLabel") as Label).text
	_assert_true("读档失败" in badge, "A load failure at click time stays visible (got: %s)" % badge)
	_assert_true(cont.disabled, "A broken save disables Continue")
	ts.queue_free()
	await process_frame
	if backup_existed:
		var wf := FileAccess.open(real_save, FileAccess.WRITE)
		if wf != null:
			wf.store_string(backup)
			wf.close()
	elif FileAccess.file_exists(real_save):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(real_save))


func _test_lobby_guards() -> void:
	_reset_ui_state()
	var lobby_ts := (load("res://scenes/ui/title_screen.tscn") as PackedScene).instantiate()
	root.add_child(lobby_ts)
	await process_frame
	var nm_mp := root.get_node("NetworkManager")
	# This test seeds mp_client.cfg; keep the player's real file byte-identical.
	var cfg_backup_path := "user://mp_client.cfg"
	var cfg_backup_existed := FileAccess.file_exists(cfg_backup_path)
	var cfg_backup := FileAccess.get_file_as_string(cfg_backup_path) if cfg_backup_existed else ""
	nm_mp.call("disconnect_from_server")
	nm_mp.set("pending_lobby_notice", "")
	lobby_ts.call("open_multiplayer_modal")
	(lobby_ts.get_node("MultiplayerModal/Panel/Margin/VBox/AddrRow/HostInput") as LineEdit).text = "127.0.0.1"
	(lobby_ts.get_node("MultiplayerModal/Panel/Margin/VBox/AddrRow/PortInput") as LineEdit).text = "65530"
	(lobby_ts.get_node("MultiplayerModal/Panel/Margin/VBox/NameRow/MPNameInput") as LineEdit).text = "小#明"
	lobby_ts.call("_on_mp_connect_pressed")
	await process_frame
	var lobby_status := (lobby_ts.get_node("MultiplayerModal/Panel/Margin/VBox/StatusLabel") as Label).text
	_assert_eq(int(nm_mp.get("mode")), 0, "Lobby refuses a name containing '#' before opening a connection")
	_assert_true("#" in lobby_status, "Lobby explains the '#' refusal in the status line (got: %s)" % lobby_status)

	(lobby_ts.get_node("MultiplayerModal/Panel/Margin/VBox/NameRow/MPNameInput") as LineEdit).text = "阿哲"
	var cfg_path := "user://mp_client.cfg"
	# A known-good address on disk: a failed attempt to 127.0.0.1:65530 must not
	# replace it (a typo'd host used to poison the next launch's prefill).
	nm_mp.call("save_client_connect_prefs", "10.9.8.7", 1234, "goodpass")
	var cfg_before := FileAccess.get_file_as_string(cfg_path) if FileAccess.file_exists(cfg_path) else "<missing>"
	_assert_true("10.9.8.7" in cfg_before, "The known-good connect prefs were written")
	lobby_ts.call("_on_mp_connect_pressed")
	await process_frame
	var peer_first: int = nm_mp.multiplayer.multiplayer_peer.get_instance_id() if nm_mp.multiplayer.multiplayer_peer != null else 0
	lobby_ts.call("_on_mp_connect_pressed")
	await process_frame
	var peer_second: int = nm_mp.multiplayer.multiplayer_peer.get_instance_id() if nm_mp.multiplayer.multiplayer_peer != null else 0
	_assert_true(peer_first != 0, "Lobby opened one ENet peer for the first connect press")
	_assert_eq(peer_second, peer_first, "A second connect press while dialling does not replace the ENet peer")
	_assert_true((lobby_ts.get_node("MultiplayerModal/Panel/Margin/VBox/ActionRow/MPConnectButton") as Button).disabled, "Connect button stays disabled while an attempt is in flight")

	nm_mp.call("_on_connection_failed")
	await process_frame
	var cfg_after := FileAccess.get_file_as_string(cfg_path) if FileAccess.file_exists(cfg_path) else "<missing>"
	_assert_eq(cfg_after, cfg_before, "A failed connect attempt does not overwrite mp_client.cfg")
	lobby_ts.call("_close_multiplayer_modal")
	lobby_ts.call("open_creation_modal")
	await process_frame
	nm_mp.set("pending_lobby_notice", "")
	nm_mp.connection_failed.emit("连接服务器超时或地址不可达")
	await process_frame
	_assert_true(not (lobby_ts.get_node("MultiplayerModal") as Control).visible, "A late connect failure does not stack the lobby over the creation modal")
	_assert_true(not str(nm_mp.get("pending_lobby_notice")).is_empty(), "A late connect failure is kept as the next lobby notice")
	nm_mp.set("pending_lobby_notice", "")
	nm_mp.call("disconnect_from_server")

	# A pre-upgrade identity has no cached name. Its hello must still carry the
	# lobby name as a new-record hint, without turning an appearance edit into a
	# rename. Build the same profile the connect button sends.
	var probe = (load("res://scripts/ui/title_screen.gd") as GDScript).new()
	probe.set("_mp_gender", "boy")
	probe.set("_mp_outfit_style", "classic")
	probe.set("_mp_hair_style", "curlyhair")
	probe.set("_mp_baseline", {"name": "旧默认", "gender": "boy", "outfit": "classic", "hair": "curlyhair"})
	var legacy_ident := {"display_name": "", "legacy": true}
	var p_legacy: Dictionary = probe.call("_build_mp_connect_profile", "旧默认", legacy_ident, false)
	_assert_eq(str(p_legacy.get("player_name", "")), "旧默认", "A legacy hello still carries the lobby name")
	_assert_true(bool(p_legacy.get("player_name_for_new_only", false)), "The unedited legacy name is only a new-record hint")
	_assert_true(not bool(p_legacy.get("update_profile", true)), "An unchanged legacy profile requests no update")
	probe.set("_mp_gender", "girl")
	var p_look: Dictionary = probe.call("_build_mp_connect_profile", "旧默认", legacy_ident, false)
	_assert_true(bool(p_look.get("update_profile", false)), "An appearance edit still requests a profile update")
	_assert_true(bool(p_look.get("player_name_for_new_only", false)), "The unchanged name stays a hint during an appearance edit")
	var p_edit: Dictionary = probe.call("_build_mp_connect_profile", "新名字", legacy_ident, true)
	_assert_eq(str(p_edit.get("player_name", "")), "新名字", "An edited lobby name rides in the profile")
	_assert_true(not bool(p_edit.get("player_name_for_new_only", true)), "An edited name is a real update request")
	probe.free()

	lobby_ts.queue_free()
	await process_frame
	if cfg_backup_existed:
		var restore := FileAccess.open(cfg_backup_path, FileAccess.WRITE)
		if restore != null:
			restore.store_string(cfg_backup)
			restore.close()
	elif FileAccess.file_exists(cfg_backup_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(cfg_backup_path))


func _test_remote_player_poses() -> void:
	# Observers must use the same contact points and scale as the local actor.
	var packed := load("res://scenes/entities/remote_player.tscn") as PackedScene
	_assert_true(packed != null, "remote_player scene loads")
	var rp := packed.instantiate()
	root.add_child(rp)
	var spr := rp.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	_assert_true(spr != null, "remote_player has AnimatedSprite2D")
	var base := Vector2(0.4, 0.4)
	rp.call("apply_network_state", {"pos": Vector2.ZERO, "state_bits": 0}, true)
	_assert_true(spr.scale.is_equal_approx(base) and absf(spr.rotation) < 0.001 and spr.offset.y == -24.0,
		"Remote standing pose is upright at 0.4 scale")
	rp.call("apply_network_state", {"pos": Vector2.ZERO, "state_bits": 4}, true)
	_assert_true(spr.scale.is_equal_approx(base) and absf(spr.rotation) < 0.001 and spr.offset.y == -35.0,
		"Remote sitting pose keeps proportions and anchors hips above the floor")
	rp.call("apply_network_state", {"pos": Vector2.ZERO, "state_bits": 8}, true)
	_assert_true(spr.scale.is_equal_approx(Vector2(0.38, 0.36)) and absf(spr.rotation) < 0.001 and spr.offset.y == -31.0,
		"Remote sleeping pose rests its head on the pillow")
	rp.call("apply_network_state", {"pos": Vector2.ZERO, "state_bits": 0}, true)
	_assert_true(spr.scale.is_equal_approx(base) and spr.offset.y == -24.0, "Remote pose returns to standing")
	rp.free()


func _test_ski_reward_cap() -> void:
	# The slalom used to pay 18 G on every finish: an instant gondola join plus a
	# ~300 px course made it the fastest gold faucet in the game.
	var ski := (load("res://scenes/world/tiny_ski.tscn") as PackedScene).instantiate()
	root.add_child(ski)
	var ctrl := ski.get_node_or_null("YSortRoot/SkiSlalomController")
	_assert_true(ctrl != null, "tiny_ski mounts SkiSlalomController")
	if ctrl != null:
		gs.reset_new_game("雪道", "girl", "winter", "light_snow")
		var before := int(gs.coins)
		ctrl.call("finish_race")
		_assert_eq(int(gs.coins), before + 18, "First finish of the day pays 18 gold")
		ctrl.call("finish_race")
		_assert_eq(int(gs.coins), before + 18, "A repeat finish on the same day pays nothing")
		gs.advance_day(1, false)
		ctrl.call("finish_race")
		_assert_eq(int(gs.coins), before + 36, "The next day pays again")
		# A new personal best still pays even when the day was already claimed.
		ctrl.call("finish_race")
		_assert_eq(int(gs.coins), before + 36, "Same day, no record, no payout")
		gs.best_ski_time = 900.0
		ctrl.call("finish_race")
		_assert_eq(int(gs.coins), before + 54, "A new personal best pays again on a claimed day")
	ski.free()


func _test_inventory_guards() -> void:
	# A negative consume amount used to pass `current < amount` and create items
	# (3 - (-5) = 8); story nodes and RPC payloads are all allowed to carry 0.
	gs.reset_new_game("背包守卫", "girl", "spring")
	gs.add_item("wood", 3)
	_assert_true(gs.consume_item("wood", -5), "Consuming a negative amount reports success (no-op)")
	_assert_eq(gs.get_item_count("wood"), 3, "Negative consume does not create items")
	_assert_true(gs.consume_item("wood", 0), "Consuming zero is a no-op success")
	_assert_eq(gs.get_item_count("wood"), 3, "Zero consume keeps the count")
	_assert_true(gs.consume_item("wood", 2), "Consuming an affordable amount succeeds")
	_assert_eq(gs.get_item_count("wood"), 1, "Affordable consume subtracts exactly")
	_assert_true(not gs.consume_item("wood", 5), "Consuming more than held fails")
	_assert_eq(gs.get_item_count("wood"), 1, "Failed consume leaves the count untouched")
	gs.add_item("wood", -99)
	_assert_eq(gs.get_item_count("wood"), 0, "Negative add clamps at zero instead of going negative")


func _test_backpack_hotbar_guards() -> void:
	# 1. Hotbar assignment must use the dragged item, not an index into inventory_order.
	gs.reset_new_game("拖拽映射测试", "boy")
	gs.add_item("carrot", 1)
	gs.inventory_order.insert(0, "legacy_ghost_item")
	var bp_drag := (load("res://scenes/ui/backpack_modal.tscn") as PackedScene).instantiate()
	root.add_child(bp_drag)
	await process_frame
	var drag_grid := bp_drag.get_node("Root/CenterPanel/Margin/VBox/GridBoard/Scroll/ItemGrid")
	var drag_hotbar := bp_drag.get_node("Root/CenterPanel/Margin/VBox/HotbarBoard/HotbarRow")
	var carrot_slot := drag_grid.get_node("ItemSlot_carrot")
	drag_hotbar.get_node("HotbarSlot_0").call("_drop_data", Vector2.ZERO,
		{"kind": "item", "index": int(carrot_slot.get("slot_index")), "item_id": "carrot"})
	_assert_eq(gs.get_hotbar_id(0), "carrot", "Backpack drag assigns the dragged item to the hotbar")
	_assert_eq(gs.get_item_count("carrot"), 1, "Backpack drag does not consume the dragged item")
	gs.inventory_order.erase("legacy_ghost_item")
	bp_drag.free()
	await process_frame

	# 2. HUD hotbar slots swap on drag/drop.
	gs.set_hotbar_slot(0, "carrot")
	gs.set_hotbar_slot(1, "wood")
	var hud_grab := (load("res://scenes/ui/hud.tscn") as PackedScene).instantiate()
	root.add_child(hud_grab)
	await process_frame
	hud_grab.get_node("Root/ActionRow/HotbarRow/HotbarSlot_1").call("_drop_data", Vector2.ZERO,
		{"kind": "hotbar", "index": 0, "item_id": "carrot"})
	_assert_eq(gs.get_hotbar_id(0), "wood", "HUD hotbar slots swap on drag/drop")
	_assert_eq(gs.get_hotbar_id(1), "carrot", "HUD hotbar drag carries the source assignment")
	hud_grab.free()
	await process_frame

	# 3. Conservation: hotbar use eats exactly one per click and leaks no slot nodes.
	gs.reset_new_game("背包守恒测试", "boy")
	gs.energy = 40.0
	gs.add_item("fried_egg", 3)
	var bp_keep := (load("res://scenes/ui/backpack_modal.tscn") as PackedScene).instantiate()
	root.add_child(bp_keep)
	await process_frame
	var keep_grid := bp_keep.get_node("Root/CenterPanel/Margin/VBox/GridBoard/Scroll/ItemGrid")
	var keep_hot := bp_keep.get_node("Root/CenterPanel/Margin/VBox/HotbarBoard/HotbarRow")
	keep_hot.get_node("HotbarSlot_0").call("_drop_data", Vector2.ZERO,
		{"kind": "item", "index": int(keep_grid.get_node("ItemSlot_fried_egg").get("slot_index")), "item_id": "fried_egg"})
	_assert_eq(gs.get_item_count("fried_egg"), 3, "Assigning a hotbar slot does not consume the item")
	for _i in range(5):
		keep_hot.get_node("HotbarSlot_0").emit_signal("pressed")
	_assert_eq(gs.get_item_count("fried_egg"), 0, "Five hotbar clicks consume exactly the three held eggs")
	_assert_eq(keep_hot.get_child_count(), 5, "Hotbar rebuilds do not leak slot nodes")
	bp_keep.free()
	await process_frame

	# 4. A multiplayer snapshot must keep item ids in the hotbar (a tools-only
	#    filter used to wipe every assignment on the next sync) and drop junk.
	var nm_hotbar := root.get_node("NetworkManager")
	var sanitized: Array = nm_hotbar.call("_sanitize_hotbar_ids", ["carrot", "fried_egg", "furnace", "axe", "junk_id"])
	_assert_true(sanitized.size() == gs.HOTBAR_SIZE, "Hotbar sanitizer always returns HOTBAR_SIZE slots")
	_assert_eq(str(sanitized[0]), "carrot", "Hotbar sanitizer keeps an item id")
	_assert_eq(str(sanitized[2]), "furnace", "Hotbar sanitizer keeps a machine id")
	_assert_eq(str(sanitized[3]), "axe", "Hotbar sanitizer still accepts tool ids")
	var sanitized_junk: Array = nm_hotbar.call("_sanitize_hotbar_ids", ["carrot", "junk_id", "", ""])
	_assert_eq(str(sanitized_junk[1]), "", "Hotbar sanitizer drops an unknown id")


func _test_backpack_modal_guards() -> void:
	# The backpack must release exactly the pause/modal it took, and a grid drop
	# must resolve items by id: the grid lists DEFAULT_INVENTORY order plus any
	# extra held id, which is not GameState.inventory_order order.
	_reset_ui_state()
	var nm_bp := root.get_node("NetworkManager")
	nm_bp.call("disconnect_from_server")
	gs.reset_new_game("背包拖拽守卫", "boy", "spring", "sunny", false)
	gs.add_item("carrot", 2)
	gs.add_item("cabbage", 3)
	# An order entry the grid skips used to shift every grid drop onto its neighbour.
	gs.inventory_order.insert(0, "legacy_ghost_item")
	var bp_packed := load("res://scenes/ui/backpack_modal.tscn") as PackedScene
	_assert_true(bp_packed != null, "BackpackModal scene loads for the ownership test")
	var bp := bp_packed.instantiate() as CanvasLayer
	root.add_child(bp)
	await process_frame
	bp.call("open_modal")
	await process_frame
	var swap_grid := bp.get_node("Root/CenterPanel/Margin/VBox/GridBoard/Scroll/ItemGrid")
	var ids_before: Array[String] = []
	for child in swap_grid.get_children():
		ids_before.append(str(child.name).trim_prefix("ItemSlot_"))
	var carrot_at := ids_before.find("carrot")
	var cabbage_at := ids_before.find("cabbage")
	swap_grid.get_node("ItemSlot_cabbage").call("_drop_data", Vector2.ZERO, {
		"kind": "item", "index": int(swap_grid.get_node("ItemSlot_carrot").get("slot_index")),
		"item_id": "carrot",
	})
	await process_frame
	var ids_after: Array[String] = []
	for child in swap_grid.get_children():
		ids_after.append(str(child.name).trim_prefix("ItemSlot_"))
	_assert_eq(ids_after.find("carrot"), cabbage_at, "Backpack grid drag moves the dragged item onto the drop target")
	_assert_eq(ids_after.find("cabbage"), carrot_at, "Backpack grid drag moves the target item onto the source slot")
	_assert_eq(str(gs.inventory_order[0]), "legacy_ghost_item", "Backpack grid drag leaves order-only ids in place")
	# A held id outside DEFAULT_INVENTORY (older save, server snapshot) needs a slot,
	# or it can never be sold, placed or eaten again.
	gs.inventory["moon_shard"] = 2
	gs.state_changed.emit()
	await process_frame
	_assert_true(swap_grid.get_node_or_null("ItemSlot_moon_shard") != null, "Backpack lists a held id outside DEFAULT_INVENTORY")
	gs.inventory.erase("moon_shard")
	gs.state_changed.emit()
	await process_frame
	_assert_true(swap_grid.get_node_or_null("ItemSlot_moon_shard") == null, "The extra slot disappears with the stack")
	# Single player: open/close is symmetric, and a teardown while open releases it.
	bp.call("close_modal")
	_assert_true(not paused, "Backpack close restores the clock")
	bp.call("open_modal")
	_assert_true(paused, "Backpack pauses the world in single player")
	bp.call("open_modal")
	bp.call("close_modal")
	_assert_true(not paused, "A double open still releases the world on one close")
	bp.call("open_modal")
	root.remove_child(bp)
	bp.free()
	_assert_true(not paused, "Backpack freed while open restores the clock")
	# A pause owned by somebody else stays owned by them.
	var stacked_bp := bp_packed.instantiate() as CanvasLayer
	root.add_child(stacked_bp)
	await process_frame
	paused = true
	stacked_bp.call("open_modal")
	stacked_bp.call("close_modal")
	_assert_true(paused, "Backpack close keeps a pause owned by another overlay")
	stacked_bp.free()
	_reset_ui_state()
	await process_frame
	# Multiplayer: no world pause, one modal key, handed back on close and on teardown
	# even when the server dropped us to single player in between.
	nm_bp.set("mode", 1) # NetworkManager.NetMode.CLIENT
	var mp_bp := bp_packed.instantiate() as CanvasLayer
	root.add_child(mp_bp)
	await process_frame
	mp_bp.call("open_modal")
	_assert_true(not paused, "MP backpack does not freeze the client world")
	_assert_true(bool(gs.has_open_modal()), "MP backpack registers a modal key")
	nm_bp.set("mode", 0) # NetworkManager.NetMode.SINGLEPLAYER
	mp_bp.call("close_modal")
	_assert_true(not bool(gs.has_open_modal()), "Closing after an MP drop still clears the modal key")
	mp_bp.call("open_modal")
	root.remove_child(mp_bp)
	mp_bp.free()
	_assert_true(not bool(gs.has_open_modal()), "Freeing an open backpack clears its modal key")
	gs.inventory_order.erase("legacy_ghost_item")
	nm_bp.call("disconnect_from_server")
	_reset_ui_state()
	await process_frame


func _test_machine_guards() -> void:
	# One collect must not turn into "start the next batch".
	gs.reset_new_game("机器连按", "boy", "spring", "sunny")
	gs.placed_machines.clear()
	gs.machine_counter = 0
	var guard_uid: String = gs.place_machine("furnace", "cottage_yard", Vector2(220, 120))
	gs.add_item("iron_ore", 10)
	gs.add_item("wood", 2)
	_assert_true(bool(gs.start_machine(guard_uid).get("ok", false)), "Guard furnace starts processing")
	gs.sleep_to_next_day()
	var guard_node := (load("res://scenes/entities/machine_node.tscn") as PackedScene).instantiate()
	guard_node.set("uid", guard_uid)
	root.add_child(guard_node)
	await process_frame
	guard_node.interact(null)
	guard_node.interact(null)
	_assert_eq(gs.get_item_count("iron_bar"), 1, "Double press on a finished machine collects exactly one product")
	_assert_eq(gs.get_item_count("iron_ore"), 5, "Double press must not start a second batch with the player's ore")
	_assert_true(not bool(gs.get_machine(guard_uid).get("working", true)), "Double press leaves the machine idle")
	guard_node.queue_free()
	await process_frame

	# A legacy record with output but no output_count must still be collectable.
	gs.placed_machines.clear()
	var legacy_uid: String = gs.place_machine("furnace", "cottage_yard", Vector2(240, 120))
	var legacy_rec: Dictionary = gs.get_machine(legacy_uid).duplicate(true)
	legacy_rec["working"] = false
	legacy_rec["output"] = "iron_bar"
	legacy_rec.erase("output_count")
	gs.placed_machines.clear()
	gs.placed_machines.append(legacy_rec)
	var legacy_bars_before: int = gs.get_item_count("iron_bar")
	var legacy_res: Dictionary = gs.collect_machine(legacy_uid)
	_assert_true(bool(legacy_res.get("ok", false)), "A machine record without output_count still collects")
	_assert_eq(gs.get_item_count("iron_bar"), legacy_bars_before + 1, "The legacy machine yields its product")

	# MP clients must not water server-owned beds locally (that unsynced flag
	# suppresses their own water action, so sprinkler-adjacent crops never grow).
	gs.reset_new_game("洒水器客户端", "girl", "spring", "sunny")
	gs.add_item("carrot_seed", 1)
	_assert_true(gs.plant_crop("yard_plot_carrot", "carrot"), "Client-guard bed is planted")
	var guard_yard := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(guard_yard)
	await process_frame
	var guard_plot := guard_yard.get_node("YSortRoot/FarmPlotCarrot") as Node2D
	var sp_uid: String = gs.place_machine("sprinkler", "cottage_yard", guard_plot.global_position + Vector2(12, 0))
	var guard_sp := (load("res://scenes/entities/machine_node.tscn") as PackedScene).instantiate()
	guard_sp.set("uid", sp_uid)
	guard_sp.position = guard_plot.global_position + Vector2(12, 0)
	guard_yard.get_node("YSortRoot").add_child(guard_sp)
	await process_frame
	var nm_machine := root.get_node("NetworkManager")
	nm_machine.set("mode", 1)
	nm_machine.set("client_welcome_received", true)
	gs.day_started.emit({"items": [], "total": 0, "count": 0})
	await process_frame
	var client_watered := bool(gs.get_farm_plot("yard_plot_carrot").get("watered", false))
	nm_machine.set("mode", 0)
	nm_machine.set("client_welcome_received", false)
	_assert_true(not client_watered, "An MP client does not water server-owned beds locally")
	gs.day_started.emit({"items": [], "total": 0, "count": 0})
	await process_frame
	_assert_true(bool(gs.get_farm_plot("yard_plot_carrot").get("watered", true)), "Single player still lets the sprinkler water")
	guard_sp.queue_free()
	guard_yard.queue_free()
	await process_frame


func _test_ui_instantiation() -> void:
	for path in [
		"res://scenes/ui/title_screen.tscn",
		"res://scenes/ui/dialogue_box.tscn",
		"res://scenes/ui/hud.tscn",
		"res://scenes/ui/pause_menu.tscn",
	]:
		var packed := load(path) as PackedScene
		_assert_true(packed != null, "UI scene loads: " + path)
		var inst := packed.instantiate()
		_assert_true(inst != null, "UI scene instantiates: " + path)
		if path.ends_with("title_screen.tscn"):
			_assert_true(inst.get_node_or_null("MuteToggleButton") == null, "TitleScreen mute moved into settings")
			_assert_true(inst.get_node_or_null("SettingsButton") == null, "TitleScreen removed lonely top-right SettingsButton")
			_assert_true(inst.get_node_or_null("CenterStack") == null, "TitleScreen removed blocking CenterStack form")
			var logo := inst.get_node_or_null("MainMenuLayer/LogoSign") as TextureRect
			_assert_true(logo != null and logo.texture != null, "TitleScreen has wooden plaque LogoSign texture")
			var sub_plaque := inst.get_node_or_null("MainMenuLayer/LogoSign/SubtitlePlaqueLabel") as Label
			_assert_true(sub_plaque != null and sub_plaque.text == "且行且珍惜", "TitleScreen LogoSign sub-plaque displays 且行且珍惜")
			var sign_row := inst.get_node_or_null("MainMenuLayer/MenuSignRow")
			_assert_true(sign_row != null and sign_row.get_child_count() == 5, "TitleScreen MenuSignRow has 5 wooden signs")
			_assert_true(inst.get_node_or_null("MainMenuLayer/MenuSignRow/MultiplayerSignButton") != null, "TitleScreen has 联机共游 sign")
			var mp_modal := inst.get_node_or_null("MultiplayerModal") as Control
			_assert_true(mp_modal != null and not mp_modal.visible, "TitleScreen MultiplayerModal starts hidden")
			_assert_true(inst.get_node_or_null("MultiplayerModal/Panel/Margin/VBox/AddrRow/HostInput") != null, "MultiplayerModal has host input")
			_assert_true(inst.get_node_or_null("MultiplayerModal/Panel/Margin/VBox/HairRow/MPHairOption") != null, "MultiplayerModal has hair selector")
			var c_modal := inst.get_node_or_null("CreationModal") as Control
			_assert_true(c_modal != null and not c_modal.visible, "TitleScreen CreationModal starts hidden on main menu")
			var tp := inst.get_node_or_null("MainMenuLayer/GameTitlePreview") as Label
			_assert_true(tp != null and tp.text == "Cozy Zone", "TitleScreen semantic title is Cozy Zone")
			_assert_true(inst.get_node_or_null("DynamicScenery") != null, "TitleScreen has DynamicScenery")
			var bd := inst.get_node_or_null("Backdrop") as TextureRect
			_assert_true(bd != null and bd.material != null, "TitleScreen Backdrop has dynamic ShaderMaterial")
			_assert_true(inst.get_node_or_null("SettingsModal/Panel/Margin/VBox/ModalMuteButton") != null, "TitleScreen settings keeps mute control")
			_assert_true(inst.get_node_or_null("SettingsModal/Panel/Margin/VBox/BGMRow/BGMSlider") != null, "TitleScreen has SettingsModal BGMSlider")
			_assert_true(inst.get_node_or_null("SettingsModal/Panel/Margin/VBox/SeasonRow/SpringButton") != null, "TitleScreen settings keeps season selection")
			_assert_true(inst.get_node_or_null("SettingsModal/Panel/Margin/VBox/SeasonRow/WinterButton") != null, "TitleScreen SettingsModal has WinterButton")
		elif path.ends_with("hud.tscn"):
			_assert_true(inst.get_node_or_null("Root/TopRightBar/QuestButton") != null, "HUD TopRightBar has QuestButton")
			_assert_true(inst.get_node_or_null("Root/TopRightBar/BackpackButton") != null, "HUD keeps direct backpack button")
			_assert_true(inst.get_node_or_null("Root/TopRightBar/SettingsButton") != null, "HUD has SettingsButton")
			_assert_true(inst.get_node_or_null("Root/ClockPanel/MainRow/ClockBar") != null, "HUD ClockPanel has semicircle ClockBar")
			_assert_true(inst.get_node_or_null("Root/ClockPanel/MainRow/RightCol/GoldTray/HBox/GoldDigitsLabel") != null, "HUD ClockPanel integrates GoldDigitsLabel")
			_assert_true(inst.get_node_or_null("Root/VitalityDock/EnergyPanel/EnergyBar") != null, "HUD VitalityDock has vertical EnergyBar")
			_assert_true(inst.get_node_or_null("Root/VitalityDock/HealthPanel/HealthBar") != null, "HUD VitalityDock has vertical HealthBar")
		elif path.ends_with("pause_menu.tscn"):
			_assert_true(inst.get_node_or_null("Root/CenterPanel/Margin/VBox/RenameRow") == null, "PauseMenu has no RenameRow")
			_assert_true(inst.get_node_or_null("Root/CenterPanel/Margin/VBox/SettingsHint") != null, "PauseMenu explains settings controls")
			_assert_true(inst.get_node_or_null("Root/CenterPanel/Margin/VBox/BGMRow/BGMSlider") != null, "PauseMenu has BGMSlider")
			_assert_true(inst.get_node_or_null("Root/CenterPanel/Margin/VBox/SFXRow/SFXSlider") != null, "PauseMenu has SFXSlider")
			_assert_true(inst.get_node_or_null("Root/CenterPanel/Margin/VBox/MuteToggleButton") != null, "PauseMenu has MuteToggleButton")
			_assert_true(inst.get_node_or_null("Root/CenterPanel/Margin/VBox/SeasonRow/WinterButton") != null, "PauseMenu has WinterButton")
			_assert_true(inst.get_node_or_null("Root/CenterPanel/Margin/VBox/SeasonAutoButton") != null, "PauseMenu has SeasonAutoButton")
			_assert_true(inst.get_node_or_null("Root/CenterPanel/Margin/VBox/WeatherRow/StormButton") != null, "PauseMenu has StormButton")
			_assert_true(inst.get_node_or_null("Root/CenterPanel/Margin/VBox/SnowWeatherRow/LightSnowButton") != null, "PauseMenu has LightSnowButton")
			_assert_true(inst.get_node_or_null("Root/CenterPanel/Margin/VBox/SnowWeatherRow/HeavySnowButton") != null, "PauseMenu has HeavySnowButton")
			_assert_true(inst.get_node_or_null("Root/CenterPanel/Margin/VBox/WeatherAutoButton") != null, "PauseMenu has WeatherAutoButton")
			# The wipe button arms twice; that armed state must not survive a
			# close/reopen, where the danger text is replaced by the skill summary.
			root.add_child(inst)
			inst.call("open_menu")
			var wipe_btn := inst.get_node_or_null("Root/CenterPanel/Margin/VBox/WipeSaveButton") as Button
			_assert_true(wipe_btn != null, "PauseMenu builds WipeSaveButton")
			inst.call("_on_wipe_pressed")
			_assert_true(bool(inst.get("_wipe_armed")) and wipe_btn != null and String(wipe_btn.text).find("再点一次") >= 0,
				"Wipe button arms on the first click")
			inst.call("close_menu")
			inst.call("open_menu")
			_assert_true(not bool(inst.get("_wipe_armed")), "Reopening the pause menu clears the wipe arm flag")
			_assert_true(wipe_btn != null and String(wipe_btn.text).find("再点一次") < 0,
				"Reopening the pause menu restores the wipe button label")
			inst.call("close_menu")
		inst.free()


func _test_audio_system() -> void:
	_assert_true(am != null, "AudioManager autoload exists")
	var catalogs: Dictionary = am.get_script().get_script_constant_map()
	for entry in [["BGM_PATHS", "_bgm_streams", 50.0], ["AMBIENT_PATHS", "_ambient_streams", 15.0], ["SFX_PATHS", "_sfx_streams", 0.01]]:
		var streams: Dictionary = am.get(entry[1])
		for key in catalogs[entry[0]]:
			var clip := streams.get(key) as AudioStreamWAV
			_assert_true(clip != null and clip.get_length() >= entry[2], "Audio imported with usable duration: %s" % key)
			if clip != null and entry[0] != "SFX_PATHS":
				_assert_true(clip.loop_mode == AudioStreamWAV.LOOP_FORWARD and clip.loop_end > 0, "Loop enabled: %s" % key)
	for bus_name in ["BGM", "Ambient", "SFX"]:
		var idx := AudioServer.get_bus_index(bus_name)
		_assert_true(idx >= 1, "Audio bus '%s' exists (idx=%d)" % [bus_name, idx])

	var expected_wavs := [
		"res://assets/audio/bgm/bgm_title.wav",
		"res://assets/audio/bgm/bgm_meadow.wav",
		"res://assets/audio/bgm/bgm_cottage.wav",
		"res://assets/audio/ambient/amb_birds_breeze.wav",
		"res://assets/audio/ambient/amb_stream_water.wav",
		"res://assets/audio/ambient/amb_winter_wind.wav",
		"res://assets/audio/ambient/amb_rain_gentle.wav",
		"res://assets/audio/ambient/amb_rain_storm.wav",
		"res://assets/audio/sfx/sfx_step_grass.wav",
		"res://assets/audio/sfx/sfx_step_dirt.wav",
		"res://assets/audio/sfx/sfx_step_wood_stone.wav",
		"res://assets/audio/sfx/sfx_step_snow.wav",
		"res://assets/audio/sfx/sfx_ui_click.wav",
		"res://assets/audio/sfx/sfx_ui_cancel.wav",
		"res://assets/audio/sfx/sfx_dialogue_open.wav",
		"res://assets/audio/sfx/sfx_dialogue_blip.wav",
		"res://assets/audio/sfx/sfx_choice_select.wav",
		"res://assets/audio/sfx/sfx_pickup_flower.wav",
		"res://assets/audio/sfx/sfx_affection_up.wav",
		"res://assets/audio/sfx/sfx_portal_transition.wav",
		"res://assets/audio/sfx/sfx_thunder_rumble.wav",
	]
	_assert_eq(expected_wavs.size(), 21, "Checking all 21 audio asset paths")
	for wav_path in expected_wavs:
		var wav := load(wav_path) as AudioStreamWAV
		_assert_true(wav != null, "Audio asset loads as AudioStreamWAV: " + wav_path)

	# Scene BGM & stream ambient switching
	am.set_scene_audio("station_path")
	_assert_eq(am.get_current_bgm_id(), gs.current_season, "station_path plays seasonal BGM")

	am.set_scene_audio("stream_valley")
	_assert_eq(am.get_current_bgm_id(), gs.current_season, "stream_valley continues seasonal BGM")
	var water_player := am.get_node_or_null("AmbientWater") as AudioStreamPlayer
	_assert_true(water_player != null and water_player.playing, "stream_valley AmbientWater is playing")

	am.set_scene_audio("cottage_interior")
	_assert_eq(am.get_current_bgm_id(), "cottage", "cottage_interior switches to cottage BGM")

	# Settings round-trip persistence in isolated path
	var orig_bgm := float(am.bgm_volume)
	var orig_sfx := float(am.sfx_volume)
	var orig_muted := bool(am.muted)

	am.set_bgm_volume(0.35, true, TEST_AUDIO_SETTINGS_PATH)
	am.set_sfx_volume(0.6, true, TEST_AUDIO_SETTINGS_PATH)
	am.set_muted(true, true, TEST_AUDIO_SETTINGS_PATH)

	am.set_bgm_volume(0.8, false)
	am.set_sfx_volume(0.85, false)
	am.set_muted(false, false)
	_assert_eq(AudioServer.is_bus_mute(0), false, "Master unmuted before reload")

	var loaded_ok := bool(am.load_settings(TEST_AUDIO_SETTINGS_PATH))
	_assert_true(loaded_ok, "AudioManager.load_settings succeeds")
	_assert_true(is_equal_approx(float(am.bgm_volume), 0.35), "Reloaded bgm_volume == 0.35")
	_assert_true(is_equal_approx(float(am.sfx_volume), 0.6), "Reloaded sfx_volume == 0.6")
	_assert_eq(bool(am.muted), true, "Reloaded muted == true")
	_assert_eq(AudioServer.is_bus_mute(0), true, "Master bus muted after reload")

	# Restore original runtime values without polluting user settings
	am.set_bgm_volume(orig_bgm, false)
	am.set_sfx_volume(orig_sfx, false)
	am.set_muted(orig_muted, false)


func _test_weather_fx_guards() -> void:
	_reset_ui_state()
	# SeasonalWeatherFX draws its lightning veil above the world. A flash armed by a
	# storm used to survive the weather change (the only in-game weather control is the
	# pause menu, which halts _process), leaving a white 36%-alpha wash over a clear sky
	# that stayed frozen for the whole pause session.
	var prev_season: String = gs.current_season
	var prev_weather: String = gs.current_weather
	gs.set_season("spring", false)
	gs.set_weather("thunderstorm", false)
	var yard := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard)
	await process_frame
	await process_frame
	# Entering the yard defers _try_heart_event, which can open a story.
	if dm.is_active:
		dm.force_close()
		await process_frame
	var wfx := yard.get_node_or_null("SeasonalWeatherFX")
	_assert_true(wfx != null, "cottage_yard mounts SeasonalWeatherFX for weather guards")
	if wfx == null:
		gs.set_season(prev_season, false)
		gs.set_weather(prev_weather, false)
		return
	wfx.trigger_lightning_flash()
	_assert_true(float(wfx.get("_lightning_flash")) > 0.5, "trigger_lightning_flash arms the veil")
	gs.set_weather("sunny", false)
	_assert_eq(float(wfx.get("_lightning_flash")), 0.0, "weather change to sunny clears the lightning veil")
	_assert_eq(float(wfx.get("_lightning_elapsed")), -1.0, "weather change to sunny stops the flash clock")

	# The same signal while the storm continues must not eat an armed flash.
	gs.weather_changed.emit("thunderstorm")
	wfx.trigger_lightning_flash()
	gs.weather_changed.emit("thunderstorm")
	_assert_true(float(wfx.get("_lightning_flash")) > 0.5, "thunderstorm signal keeps an armed flash")

	# The immediate setter must mirror the signal handler and re-arm the strike timer.
	wfx.set("_thunder_timer", 0.5)
	wfx.set_immediate_weather("thunderstorm")
	var timer := float(wfx.get("_thunder_timer"))
	_assert_true(timer >= 4.4 and timer <= 9.6, "set_immediate_weather(thunderstorm) re-arms _thunder_timer (was %f)" % timer)

	# Weather churn must not rebuild the canvas or the particle pools.
	var canvas_children: int = wfx.get_child_count()
	var petal_count: int = (wfx.get("_petals") as Array).size()
	var raindrop_count: int = (wfx.get("_raindrops") as Array).size()
	for i in range(20):
		wfx.set_immediate_weather(str(gs.WEATHERS[i % gs.WEATHERS.size()]))
		await process_frame
	_assert_eq(wfx.get_child_count(), canvas_children, "20 weather swaps keep one WeatherCanvas child")
	_assert_eq((wfx.get("_petals") as Array).size(), petal_count, "20 weather swaps keep the petal pool stable")
	_assert_eq((wfx.get("_raindrops") as Array).size(), raindrop_count, "20 weather swaps keep the raindrop pool stable")

	# Freeing the map must drop its GameState listeners instead of leaving stale
	# callables that later resolve to freed FX nodes.
	var conns_with_fx: int = gs.weather_changed.get_connections().size()
	yard.queue_free()
	await process_frame
	await process_frame
	_assert_true(gs.weather_changed.get_connections().size() < conns_with_fx,
		"freeing the world map drops its weather listeners (%d -> %d)" % [conns_with_fx, gs.weather_changed.get_connections().size()])
	gs.set_season(prev_season, false)
	gs.set_weather(prev_weather, false)
	if dm.is_active:
		dm.force_close()
	_reset_ui_state()
	await process_frame


func _test_shader_guards() -> void:
	# A typo in set_shader_parameter is silent: the material keeps the value it
	# already had (stale winter palette, frozen dapple). A declared uniform no
	# script writes keeps its authored default for the whole session.
	var table := [
		["res://resources/shaders/seasonal_world.gdshader",
			["res://scripts/world/world_map_base.gd","res://scripts/world/weather_surfaces.gd"], ""],
		["res://resources/shaders/rain_pool.gdshader",
			["res://scripts/world/weather_surfaces.gd"], ""],
		["res://resources/shaders/world_grade.gdshader",
			["res://scripts/world/world_map_base.gd"], ""],
		["res://resources/shaders/title_backdrop_alive.gdshader",
			["res://scripts/ui/title_backdrop_fx.gd"], "res://scenes/ui/title_screen.tscn"],
	]
	var all_declared: Array[String] = []
	var all_written: Array[String] = []
	for row in table:
		var shader_path := str(row[0])
		var src := _shader_read_text(shader_path)
		_assert_true(not src.is_empty(), "shader is readable: " + shader_path)
		if src.is_empty():
			continue
		var declared := _shader_uniform_names(src)
		_assert_true(declared.size() > 0, "shader declares uniforms: " + shader_path)
		var written: Array[String] = []
		for path in (row[1] as Array):
			for name in _shader_script_parameters(_shader_read_text(str(path))):
				if not written.has(name):
					written.append(name)
		if not str(row[2]).is_empty():
			for name in _shader_scene_parameters(_shader_read_text(str(row[2]))):
				if not written.has(name):
					written.append(name)
		for name in declared:
			_assert_true(written.has(name),
				"%s declares uniform '%s' that no script/scene ever sets" % [shader_path, name])
			if not all_declared.has(name):
				all_declared.append(name)
		for name in written:
			if not all_written.has(name):
				all_written.append(name)
		_assert_eq(_shader_descending_smoothsteps(src), 0,
			"%s has a smoothstep with edge0 >= edge1 (undefined in GLSL)" % shader_path)
		var broken := src.replace("uniform float wetness = 0.0;", "uniform float wetnesss = 0.0;")
		if broken != src:
			_assert_true(_shader_uniform_names(broken).has("wetnesss"), "uniform parser reads renamed names")
			_assert_true(not _shader_uniform_names(broken).has("wetness"), "uniform parser drops removed names")
	for name in all_written:
		_assert_true(all_declared.has(name),
			"set_shader_parameter('%s') matches no uniform in the checked shaders" % name)

	var tscn := _shader_read_text("res://scenes/ui/title_screen.tscn")
	_assert_true("title_backdrop_alive.gdshader" in tscn, "title_screen.tscn uses the alive backdrop shader")
	var title_declared := _shader_uniform_names(_shader_read_text("res://resources/shaders/title_backdrop_alive.gdshader"))
	for name in _shader_scene_parameters(tscn):
		_assert_true(title_declared.has(name),
			"title_screen.tscn sets unknown backdrop parameter '%s'" % name)

	# Degenerate weight sets used to normalise to vec4(0): the whole map rendered
	# black (measured luma 0.0000). Both shaders must fall back to spring.
	_assert_eq(_season_weights_for_shader(Vector4(0, 0, 0, 0)), Vector4(1, 0, 0, 0),
		"all-zero season weights resolve to spring instead of black")
	_assert_eq(_season_weights_for_shader(Vector4(-1, -1, 0, 0)), Vector4(1, 0, 0, 0),
		"negative season weights resolve to spring instead of black")
	_assert_eq(_season_weights_for_shader(Vector4(0.00001, 0, 0, 0)), Vector4(1, 0, 0, 0),
		"a weight sum under the guard floor resolves to spring, never a 10%-lit frame")
	_assert_eq(_season_weights_for_shader(Vector4(0, 0, 1, 0)), Vector4(0, 0, 1, 0),
		"a normal single-season vector passes through unchanged")
	for w in [Vector4(0.5, 0.5, 0, 0), Vector4(0.2, 0.3, 0.25, 0.25), Vector4(0, 0, 0, 1)]:
		var got := _season_weights_for_shader(w)
		_assert_true(is_equal_approx(got.x + got.y + got.z + got.w, 1.0),
			"normalised weights stay a unit vector for " + str(w))
		_assert_true(minf(minf(got.x, got.y), minf(got.z, got.w)) >= 0.0,
			"normalised weights stay non-negative for " + str(w))

	for season in ["spring", "summer", "autumn", "winter"]:
		var v: Vector4 = gs.get_season_weights(season)
		_assert_true(is_equal_approx(v.x + v.y + v.z + v.w, 1.0),
			"GameState.get_season_weights(%s) is a unit weight vector" % season)
		_assert_true(minf(minf(v.x, v.y), minf(v.z, v.w)) >= 0.0,
			"GameState.get_season_weights(%s) has no negative component" % season)
	var seasons := ["spring", "summer", "autumn", "winter"]
	for i in range(seasons.size()):
		for j in range(seasons.size()):
			if i == j:
				continue
			var a: Vector4 = gs.get_season_weights(str(seasons[i]))
			var b: Vector4 = gs.get_season_weights(str(seasons[j]))
			var mid := _season_weights_for_shader(a.lerp(b, 0.5))
			_assert_true(is_equal_approx(mid.x + mid.y + mid.z + mid.w, 1.0),
				"50/50 %s+%s transition still sums to 1" % [str(seasons[i]), str(seasons[j])])

	for path in ["res://resources/shaders/seasonal_world.gdshader",
			"res://resources/shaders/title_backdrop_alive.gdshader"]:
		var s := _shader_read_text(path)
		_assert_true("> 0.001 ?" in s, "%s keeps the degenerate-season guard" % path)
		_assert_true("max(vec4(w_spring" in s, "%s clamps season weights at zero before normalising" % path)
	# Reverse-verify the invariants themselves: the pre-fix source must fail.
	var pre_fix := "float w_sum = max(0.0001, w_spring + w_summer + w_autumn + w_winter);\nvec4 w = vec4(w_spring, w_summer, w_autumn, w_winter) / w_sum;"
	_assert_true(not ("> 0.001 ?" in pre_fix), "guard assertion rejects the pre-fix weight normalisation")
	_assert_eq(_shader_descending_smoothsteps("float x = smoothstep(0.26, 0.05, uv.y);"), 1,
		"smoothstep scan flags a reversed edge pair")


func _shader_read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	return f.get_as_text()


func _shader_uniform_names(src: String) -> Array[String]:
	var out: Array[String] = []
	for raw in src.split("\n"):
		var line := raw.strip_edges()
		if not line.begins_with("uniform "):
			continue
		if "hint_screen_texture" in line:
			continue
		var rest := line.substr(8).strip_edges()
		var idx := rest.find(" ")
		if idx <= 0:
			continue
		var name := rest.substr(idx + 1).strip_edges()
		for sep in [" ", "=", ":", ";"]:
			var cut := name.find(sep)
			if cut > 0:
				name = name.substr(0, cut)
		name = name.strip_edges()
		if not name.is_empty() and not out.has(name):
			out.append(name)
	return out


func _shader_script_parameters(src: String) -> Array[String]:
	var out: Array[String] = []
	var re := RegEx.new()
	re.compile("set_shader_parameter\\(\\s*\"([A-Za-z0-9_]+)\"")
	for m in re.search_all(src):
		var name := m.get_string(1)
		if not out.has(name):
			out.append(name)
	return out


func _shader_scene_parameters(src: String) -> Array[String]:
	var out: Array[String] = []
	var re := RegEx.new()
	re.compile("(?m)^shader_parameter/([A-Za-z0-9_]+) =")
	for m in re.search_all(src):
		var name := m.get_string(1)
		if not out.has(name):
			out.append(name)
	return out


func _shader_descending_smoothsteps(src: String) -> int:
	var bad := 0
	var re := RegEx.new()
	re.compile("smoothstep\\(\\s*(-?[0-9.]+)\\s*,\\s*(-?[0-9.]+)\\s*,")
	for m in re.search_all(_shader_strip_comments(src)):
		if float(m.get_string(1)) >= float(m.get_string(2)):
			bad += 1
	return bad


func _shader_strip_comments(src: String) -> String:
	var lines: Array[String] = []
	for raw in src.split("\n"):
		var line := raw
		var cut := line.find("//")
		if cut >= 0:
			line = line.substr(0, cut)
		lines.append(line)
	return "\n".join(lines)


func _season_weights_for_shader(w: Vector4) -> Vector4:
	# Mirrors the guard in seasonal_world.gdshader / title_backdrop_alive.gdshader.
	var raw := Vector4(maxf(w.x, 0.0), maxf(w.y, 0.0), maxf(w.z, 0.0), maxf(w.w, 0.0))
	var total := raw.x + raw.y + raw.z + raw.w
	if total <= 0.001:
		return Vector4(1.0, 0.0, 0.0, 0.0)
	return raw / total


func _test_four_seasons_system() -> void:
	gs.reset_new_game("阿哲", "boy", "spring")
	_assert_eq(gs.current_season, "spring", "Initial season is spring")
	_assert_eq(gs.get_season_weights("spring"), Vector4(1, 0, 0, 0), "Spring weights")

	gs.cycle_next_season(false)
	_assert_eq(gs.current_season, "summer", "Cycled to summer")
	gs.cycle_next_season(false)
	_assert_eq(gs.current_season, "autumn", "Cycled to autumn")
	gs.cycle_next_season(false)
	_assert_eq(gs.current_season, "winter", "Cycled to winter")
	_assert_eq(gs.get_season_weights("winter"), Vector4(0, 0, 0, 1), "Winter weights")

	# Winter ambient wind activates on scene audio
	am.set_scene_audio("cottage_yard")
	var winter_player := am.get_node_or_null("AmbientWinter") as AudioStreamPlayer
	_assert_true(winter_player != null and winter_player.playing, "Winter ambient wind plays in winter")

	# Instantiate world map in winter and verify SeasonalWeatherFX & shader material
	var yard := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard)
	var wfx := yard.get_node_or_null("SeasonalWeatherFX")
	_assert_true(wfx != null, "World map mounts SeasonalWeatherFX")
	var snowflakes_arr: Array = wfx.get("_snowflakes")
	_assert_true(snowflakes_arr.size() >= 100, "Winter weather has >=100 multi-layer snowflakes")
	var ground := yard.get_node_or_null("GroundLayer") as CanvasItem
	_assert_true(ground != null and ground.material is ShaderMaterial, "GroundLayer uses seasonal ShaderMaterial")
	var player := yard.get_node_or_null("YSortRoot/Player")
	if player != null and player.has_method("_detect_surface"):
		player.global_position = Vector2(64, 64)
		_assert_eq(player._detect_surface(), "snow", "Player detects snow footsteps on winter meadow")
	yard.free()

	# 28-day season wrap (Stardew calendar)
	gs.set_season("winter", false)
	gs.current_day = 28
	gs.current_year = 1
	gs.advance_day(1, false)
	_assert_eq(gs.current_season, "spring", "Winter day 28 wraps to spring")
	_assert_eq(gs.current_day, 1, "Season wrap resets day to 1")
	_assert_eq(gs.current_year, 2, "Winter -> spring increments year to 2")

	# Winter save & load persistence
	gs.set_season("winter", false)
	gs.set_auto_season_cycle(false)
	_assert_true(sm.save_game(Vector2(120, 140), TEST_SAVE_PATH), "Saved winter state")
	gs.set_season("summer", false)
	gs.set_auto_season_cycle(true)
	var loaded: Dictionary = sm.load_game(TEST_SAVE_PATH)
	_assert_true(bool(loaded.get("ok", false)), "Loaded winter save")
	_assert_eq(gs.current_season, "winter", "Restored winter season from save")
	_assert_eq(gs.auto_season_cycle, false, "Restored auto_season_cycle=false from save")
	gs.set_season("spring", false)
	gs.set_auto_season_cycle(true)


func _test_villagers_and_story_arc() -> void:
	var story_data_script := load("res://scripts/utils/story_data.gd")

	# 1. Verify all 8 new NPC textures & portrait paths exist
	for npc_id in ["station_master", "painter", "florist", "grandma"]:
		var sheet_path := "res://assets/sprites/characters/%s_sheet.png" % npc_id
		var port_path: String = dm._resolve_portrait_path(npc_id)
		_assert_true(ResourceLoader.exists(sheet_path), "Sheet exists: " + sheet_path)
		_assert_true(ResourceLoader.exists(port_path), "Portrait exists: " + port_path)
		var sheet_tex := load(sheet_path) as Texture2D
		var port_tex := load(port_path) as Texture2D
		_assert_true(sheet_tex != null and sheet_tex.get_width() == 192 and sheet_tex.get_height() == 256, npc_id + " sheet is 192x256")
		_assert_true(port_tex != null and port_tex.get_width() == 128 and port_tex.get_height() == 128, npc_id + " portrait is 128x128")

	# 2. Verify villager placement, animations, and shader exemption across all 3 maps
	gs.reset_new_game("阿哲", "boy", "winter")
	var map_checks := [
		{"path": "res://scenes/world/station_path.tscn", "villagers": ["VillagerStationMaster"]},
		{"path": "res://scenes/world/stream_valley.tscn", "villagers": ["VillagerPainter", "VillagerFlorist"]},
		{"path": "res://scenes/world/cottage_yard.tscn", "villagers": ["VillagerGrandma"]},
	]
	for mc in map_checks:
		var m_inst := (load(mc["path"]) as PackedScene).instantiate()
		root.add_child(m_inst)
		for v_name in mc["villagers"]:
			var v_node := m_inst.get_node_or_null("YSortRoot/" + str(v_name))
			_assert_true(v_node != null, "%s has %s" % [mc["path"], v_name])
			if v_node != null:
				var anim_sp := v_node.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
				_assert_true(anim_sp != null and anim_sp.material == null, "%s AnimatedSprite2D exempt from seasonal ground shader" % v_name)
				_assert_true(anim_sp != null and anim_sp.sprite_frames != null and anim_sp.sprite_frames.has_animation("idle_down") and anim_sp.sprite_frames.has_animation("walk_right"), "%s has idle_down & walk_right animations" % v_name)
		if str(mc["path"]).ends_with("station_path.tscn"):
			_assert_true(m_inst.get_node_or_null("YSortRoot/station_flower_1") != null, "station_path has station_flower_1")
		if str(mc["path"]).ends_with("cottage_yard.tscn"):
			_assert_true(m_inst.get_node_or_null("YSortRoot/CompanionNPC") != null, "cottage_yard retains CompanionNPC")
		m_inst.free()

	# 3. Full end-to-end wish commission chain & 4-stage romance progression
	gs.reset_new_game("阿哲", "boy", "spring")
	_assert_true("林间小站" in gs.get_current_wish_hint(), "Initial wish hint points to 林间小站")

	# Meet companion
	var stn_first: Dictionary = story_data_script.get_story("companion_station_first")
	dm.apply_choice_effects(stn_first["choices"][0])
	_assert_true("周伯" in gs.get_current_wish_hint(), "Wish hint points to 周伯 after meeting companion")

	# Station Master -> Postcard
	var sm_hub: Dictionary = story_data_script.get_story("npc_station_master_hub")
	_assert_eq(str(sm_hub["choices"][0]["next_id"]), "npc_station_master_postcard", "Station master offers postcard story")
	var postcard_node: Dictionary = story_data_script.get_story("npc_station_master_postcard")
	dm._apply_node_effects(postcard_node)
	_assert_eq(gs.get_item_count("valley_postcard"), 1, "Received valley_postcard")
	_assert_true(bool(gs.get_flag("got_postcard", false)), "got_postcard flag set")
	_assert_true("杏儿" in gs.get_current_wish_hint(), "Wish hint points to 杏儿")

	# Florist -> Verify zero-wildflower fallback exists, then test 2-wildflower tea blending
	var fl_hub_no_flw: Dictionary = story_data_script.get_story("npc_florist_hub")
	_assert_eq( str(fl_hub_no_flw["choices"][0]["next_id"]), "npc_florist_tea_from_watering", "Florist provides watering fallback when <2 wildflowers")
	gs.add_item("wildflower", 2)
	var fl_hub_with_flw: Dictionary = story_data_script.get_story("npc_florist_hub")
	_assert_eq(str(fl_hub_with_flw["choices"][0]["next_id"]), "npc_florist_tea_from_flowers", "Florist offers 2-wildflower tea blending")
	dm.apply_choice_effects(fl_hub_with_flw["choices"][0])
	_assert_eq(gs.get_item_count("wildflower"), 0, "2 wildflowers consumed for floral tea")
	_assert_eq(gs.get_item_count("floral_tea"), 1, "Received floral_tea")
	_assert_true(bool(gs.get_flag("got_floral_tea", false)), "got_floral_tea flag set")
	_assert_true("梅婶" in gs.get_current_wish_hint(), "Wish hint points to 梅婶")

	# Grandma -> Taste floral tea & receive honey pastry
	var gm_hub: Dictionary = story_data_script.get_story("npc_grandma_hub")
	_assert_eq(str(gm_hub["choices"][0]["next_id"]), "npc_grandma_pastry_gift", "Grandma accepts floral tea")
	gs.set_flag("met_grandma", true)
	var gm_cold_pages: int = (story_data_script.get_story("npc_grandma_hub").get("pages", []) as Array).size()
	gs.add_npc_friendship("grandma", 500)
	var gm_warm_pages: int = (story_data_script.get_story("npc_grandma_hub").get("pages", []) as Array).size()
	_assert_eq(gm_warm_pages, gm_cold_pages + 1, "Two hearts unlock an extra grandma line")
	dm.apply_choice_effects(gm_hub["choices"][0])
	_assert_eq(gs.get_item_count("floral_tea"), 0, "floral_tea consumed by grandma")
	_assert_eq(gs.get_item_count("honey_pastry"), 1, "Received honey_pastry")
	_assert_true(bool(gs.get_flag("got_pastry", false)), "got_pastry flag set")
	_assert_true("茶话会" in gs.get_current_wish_hint(), "Wish hint points to 茶话会")

	# Companion -> Tea party (+4 affection)
	var aff_before_tea := int(gs.affection)
	var yard_greet_tea: Dictionary = story_data_script.get_story("companion_yard_greet")
	var tea_choice: Dictionary = {}
	for ch in yard_greet_tea["choices"]:
		if str(ch.get("next_id", "")) == "companion_tea_party":
			tea_choice = ch
			break
	_assert_true(not tea_choice.is_empty(), "Companion yard greet offers tea party choice")
	dm.apply_choice_effects(tea_choice)
	var tea_party_node: Dictionary = story_data_script.get_story("companion_tea_party")
	_assert_true((tea_party_node.get("pages", []) as Array).size() >= 3, "companion_tea_party has >=3 pages")
	_assert_eq(gs.get_item_count("honey_pastry"), 0, "honey_pastry consumed at tea party")
	_assert_true(bool(gs.get_flag("tea_party_done", false)), "tea_party_done flag set")
	_assert_eq(gs.affection, aff_before_tea + 4, "Affection +4 from tea party")
	_assert_true("沈墨" in gs.get_current_wish_hint(), "Wish hint points to 沈墨")

	# Painter -> Show postcard (kept as souvenir) & receive season_sketch -> Gift to companion
	var pt_hub: Dictionary = story_data_script.get_story("npc_painter_hub")
	_assert_eq(str(pt_hub["choices"][0]["next_id"]), "npc_painter_sketch_gift", "Painter reacts to valley_postcard")
	dm.apply_choice_effects(pt_hub["choices"][0])
	_assert_eq(gs.get_item_count("valley_postcard"), 1, "valley_postcard kept as souvenir")
	_assert_eq(gs.get_item_count("season_sketch"), 1, "Received season_sketch")
	_assert_true(bool(gs.get_flag("got_sketch", false)), "got_sketch flag set")
	_assert_true("速写" in gs.get_current_wish_hint(), "Wish hint prompts gifting sketch")

	var yard_greet_sk: Dictionary = story_data_script.get_story("companion_yard_greet")
	var sk_choice: Dictionary = {}
	for ch in yard_greet_sk["choices"]:
		if str(ch.get("next_id", "")) == "companion_gift_sketch":
			sk_choice = ch
			break
	_assert_true(not sk_choice.is_empty(), "Companion offers sketch gift choice")
	dm.apply_choice_effects(sk_choice)
	_assert_eq(gs.get_item_count("season_sketch"), 0, "season_sketch consumed on gift")
	_assert_true(bool(gs.get_flag("gave_sketch", false)), "gave_sketch flag set")

	# Bench -> Four seasons promise finale
	var promise_node: Dictionary = story_data_script.get_story("bench_four_seasons_promise")
	dm._apply_node_effects(promise_node)
	_assert_true(bool(gs.get_flag("season_promise_made", false)), "season_promise_made flag set")
	_assert_true("四季常伴" in gs.get_current_wish_hint(), "Final wish hint reached")

	# 4. Verify spring vs winter (snow) seasonal dialogue differences for all 5 characters
	var seasonal_prefixes := [
		"companion_season_",
		"npc_station_master_season_",
		"npc_florist_season_",
		"npc_painter_season_",
		"npc_grandma_season_",
	]
	for prefix in seasonal_prefixes:
		gs.set_season("spring", false)
		var sp_node: Dictionary = story_data_script.get_story(prefix + "spring")
		var sp_text := ""
		for pg in sp_node.get("pages", []):
			sp_text += gs.format_story_text(str(pg.get("text", "")))

		gs.set_season("winter", false)
		var wi_node: Dictionary = story_data_script.get_story(prefix + "winter")
		var wi_text := ""
		for pg in wi_node.get("pages", []):
			wi_text += gs.format_story_text(str(pg.get("text", "")))

		_assert_true(sp_text != wi_text, prefix + " spring and winter dialogues differ")
		_assert_true("雪" in wi_text, prefix + " winter dialogue references snow (雪)")

	# 5. Save & load roundtrip with new keepsakes & flags
	_assert_true(sm.save_game(Vector2(250, 180), TEST_SAVE_PATH), "Save with keepsakes succeeds")
	gs.reset_new_game("路人", "girl", "spring")
	_assert_eq(gs.get_item_count("valley_postcard"), 0, "Postcard cleared on reset")
	var reload_res: Dictionary = sm.load_game(TEST_SAVE_PATH)
	_assert_true(bool(reload_res.get("ok", false)), "Reload with keepsakes succeeds")
	_assert_eq(gs.get_item_count("valley_postcard"), 1, "Restored valley_postcard count == 1")
	_assert_true(bool(gs.get_flag("tea_party_done", false)), "Restored tea_party_done flag")
	_assert_true(bool(gs.get_flag("season_promise_made", false)), "Restored season_promise_made flag")
	gs.set_season("spring", false)


func _test_seven_maps_and_weather_system() -> void:
	_reset_ui_state()
	var scene_mgr := root.get_node("SceneManager")
	var story_data_script := load("res://scripts/utils/story_data.gd")

	# 1. All 10 maps load, mount landmarks & benches, and form a 100% valid bidirectional portal graph
	var expected_map_ids := [
		"station_path", "stream_valley", "cottage_yard",
		"whispering_woods", "starlight_hill", "mirror_lake", "windmill_market",
		"cottage_interior", "tiny_city", "tiny_ski",
	]
	_assert_eq(scene_mgr.SCENES.size(), 18, "11 maps plus seven market interiors")
	for room_id in ["market_mill", "market_bakery", "market_smithy", "market_seeds", "smith_loft", "mei_home", "xing_home", "mine"]:
		_assert_true(scene_mgr.SCENES.has(room_id), "SceneManager has scene_id: " + room_id)
	# Map previews can be freed without ever entering the scene tree.
	var orphan_count := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	for preview_id in ["windmill_market", "market_smithy", "market_seeds", "smith_loft", "mei_home", "xing_home"]:
		var preview := (load(scene_mgr.SCENES[preview_id].path) as PackedScene).instantiate()
		preview.free()
	_assert_eq(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), orphan_count, "Unmounted market scenes free their artwork")
	var map_nodes: Dictionary = {}
	for sid in expected_map_ids:
		_assert_true(scene_mgr.SCENES.has(sid), "SceneManager has scene_id: " + sid)
		var spath := str(scene_mgr.SCENES[sid]["path"])
		var packed := load(spath) as PackedScene
		_assert_true(packed != null, "World scene loads: " + spath)
		if packed != null:
			var inst := packed.instantiate()
			_assert_true(inst.get_node_or_null("Spawns/DefaultSpawn") != null, sid + " has DefaultSpawn")
			map_nodes[sid] = inst

	var total_portals := 0
	for sid in map_nodes.keys():
		var m_inst: Node = map_nodes[sid]
		var portals_root := m_inst.get_node_or_null("Portals")
		_assert_true(portals_root != null and portals_root.get_child_count() >= 2, sid + " has >=2 portals")
		if portals_root != null:
			for portal in portals_root.get_children():
				if str(portal.name) == "ToMine":
					continue
				total_portals += 1
				var t_scene := str(portal.get("target_scene_id"))
				var t_spawn := str(portal.get("target_spawn_name"))
				_assert_true(map_nodes.has(t_scene), "%s portal %s targets valid scene '%s'" % [sid, portal.name, t_scene])
				if map_nodes.has(t_scene):
					var dst: Node = map_nodes[t_scene]
					_assert_true(dst.get_node_or_null("Spawns/" + t_spawn) != null, "%s portal %s resolves target Spawns/%s in %s" % [sid, portal.name, t_spawn, t_scene])
					var has_reverse := false
					var dst_portals := dst.get_node_or_null("Portals")
					if dst_portals != null:
						for rev_p in dst_portals.get_children():
							if str(rev_p.get("target_scene_id")) == sid:
								has_reverse = true
								break
					_assert_true(has_reverse, "%s <-> %s portal link is bidirectional" % [sid, t_scene])
					# Landing inside the destination's own portal rect would re-trigger
					# the transition forever (scene ping-pong). Keep 12px player radius.
					var landing := dst.get_node_or_null("Spawns/" + t_spawn) as Node2D
					if landing != null and dst_portals != null:
						var inside_any := false
						for rev_p in dst_portals.get_children():
							var rev_node := rev_p as Node2D
							if rev_node == null:
								continue
							var psize: Vector2 = rev_node.get("portal_size") if rev_node.get("portal_size") != null else Vector2(16, 48)
							if absf(landing.position.x - rev_node.position.x) <= psize.x * 0.5 + 12.0 \
									and absf(landing.position.y - rev_node.position.y) <= psize.y * 0.5 + 12.0:
								inside_any = true
								break
						_assert_true(not inside_any, "%s portal %s lands outside every %s portal rect" % [sid, portal.name, t_scene])
	_assert_eq(total_portals, 28, "Overworld network keeps 28 bidirectional portals")
	_assert_true(map_nodes.has("whispering_woods") and map_nodes["whispering_woods"].get_node_or_null("Portals/ToMine") != null, "whispering_woods has ToMine portal")
	_assert_true(map_nodes["whispering_woods"].get_node_or_null("Spawns/FromMine") != null, "whispering_woods has FromMine spawn")
	var woods_inst_probe: Node = map_nodes["whispering_woods"]
	var from_mine_probe := woods_inst_probe.get_node_or_null("Spawns/FromMine") as Node2D
	var to_mine_probe := woods_inst_probe.get_node_or_null("Portals/ToMine") as Node2D
	if from_mine_probe != null and to_mine_probe != null:
		var to_mine_size: Vector2 = to_mine_probe.get("portal_size") if to_mine_probe.get("portal_size") != null else Vector2(16, 48)
		var away_x := absf(from_mine_probe.position.x - to_mine_probe.position.x) > to_mine_size.x * 0.5 + 12.0
		var away_y := absf(from_mine_probe.position.y - to_mine_probe.position.y) > to_mine_size.y * 0.5 + 12.0
		_assert_true(away_x or away_y, "Exiting the mine lands outside the woods ToMine portal")

	var mine_inst := (load("res://scenes/world/mine.tscn") as PackedScene).instantiate()
	root.add_child(mine_inst)
	await process_frame
	await physics_frame
	var mine_ground := mine_inst.get_node_or_null("GroundLayer") as TileMapLayer
	_assert_true(mine_ground != null and mine_ground.get_used_cells().size() > 100, "Mine generates a tiled floor")
	_assert_true(mine_inst.get_node_or_null("MineWalls") != null, "Mine has solid wall bounds")
	_assert_true(mine_inst.get_node_or_null("YSortRoot/Player") != null, "Mine mounts the player")
	_assert_true(mine_inst.get_node_or_null("YSortRoot/Slime_0") != null, "Mine spawns at least one slime")
	_assert_true(mine_inst.get_node_or_null("Portals/MineExitPortal") != null, "Mine has an exit portal back to the woods")
	_assert_true(mine_inst.get_node_or_null("YSortRoot/MineElevator") != null, "Mine has an elevator")
	var elev_scene := load("res://scenes/ui/mine_elevator_ui.tscn") as PackedScene
	_assert_true(elev_scene != null, "Mine elevator UI scene loads")
	var elev_ui := elev_scene.instantiate()
	root.add_child(elev_ui)
	gs.enter_mine_floor(12)
	_reset_ui_state()
	elev_ui.call("open_shop")
	_assert_true(elev_ui.get_node("Root/Panel/Margin/VBox/Scroll/Grid").get_child_count() >= 3, "Elevator lists unlocked checkpoint floors")
	elev_ui.call("_close")
	await process_frame
	var mine_tint := mine_inst.get_node_or_null("DayNightTint") as CanvasModulate
	_assert_true(mine_tint != null and mine_tint.color.r < 0.6, "Mine is permanently dim")
	var mine_rocks := 0
	for child in mine_inst.get_node("YSortRoot").get_children():
		if child is Area2D and str(child.get("kind")) in ["ore", "boulder"]:
			mine_rocks += 1
	_assert_true(mine_rocks >= 6, "Mine spawns >=6 breakable rocks (found=%d)" % mine_rocks)
	var ladder_pos := Vector2(240, 140)
	mine_inst.call("_spawn_ladder", ladder_pos)
	_assert_true(mine_inst.get_node_or_null("YSortRoot/MineLadder") != null, "Mine can reveal a ladder")
	# Floor state must never move ahead of the floor that actually loads.
	var mine_ladder := mine_inst.get_node("YSortRoot/MineLadder")
	var mine_player := mine_inst.get_node("YSortRoot/Player") as Node2D
	var deepest_before_guard := int(gs.mine_deepest)
	var floor_before_ladder := int(gs.mine_floor)
	scene_mgr.set("is_transitioning", true)
	mine_ladder.call("interact", mine_player)
	scene_mgr.set("is_transitioning", false)
	_assert_eq(gs.mine_floor, floor_before_ladder, "A ladder used mid-transition leaves mine_floor on the loaded floor")
	_assert_eq(gs.mine_deepest, deepest_before_guard, "A ladder used mid-transition unlocks no deeper floor")
	var guard_ui := elev_scene.instantiate()
	root.add_child(guard_ui)
	guard_ui.call("open_shop")
	scene_mgr.set("is_transitioning", true)
	guard_ui.call("_on_pick", 20)
	guard_ui.call("_on_pick", 5)
	scene_mgr.set("is_transitioning", false)
	_assert_eq(gs.mine_floor, floor_before_ladder, "An elevator pick during a scene change does not move mine_floor")
	_assert_eq(gs.mine_deepest, deepest_before_guard, "An elevator pick during a scene change unlocks nothing")
	guard_ui.call("_close")
	await process_frame
	gs.mine_floor = 999
	gs.mine_deepest = 5000
	_reset_ui_state()
	var cap_ui := elev_scene.instantiate()
	root.add_child(cap_ui)
	cap_ui.call("open_shop")
	var cap_grid := cap_ui.get_node("Root/Panel/Margin/VBox/Scroll/Grid") as GridContainer
	_assert_true(cap_grid.get_child_count() > 0, "Elevator list is not empty at the 999-floor cap")
	if cap_grid.get_child_count() > 0:
		_assert_true(cap_grid.get_child_count() <= 250, "Elevator list is capped at the 999-floor mine limit (got %d)" % cap_grid.get_child_count())
		_assert_true(str((cap_grid.get_child(cap_grid.get_child_count() - 1) as Button).text).contains("999"), "The last elevator button is the deepest valid floor")
	cap_ui.call("_close")
	await process_frame
	var cap_prompt := str(mine_ladder.call("get_interaction_prompt"))
	_assert_true(cap_prompt.find("1000") == -1, "A ladder on floor 999 advertises no floor 1000")
	gs.mine_floor = floor_before_ladder
	gs.mine_deepest = deepest_before_guard
	var slime_node := mine_inst.get_node("YSortRoot/Slime_0")
	var rocks_before_slime: int = gs.get_item_count("rock")
	var coins_before_slime: int = gs.coins
	_assert_eq(int(root.get_node("NetworkManager").get("mode")), 0,
		"The mine drop probe runs in single player (a leaked CLIENT mode would pay no loot)")
	slime_node.set("_dead", false)
	slime_node.set("hp", 5)
	# The drops are paid synchronously inside _die(); assert before the next frame so
	# a day rollover (or any other world event) cannot land between kill and check.
	slime_node.call("take_damage", 999, Vector2.ZERO)
	_assert_eq(gs.get_item_count("rock"), rocks_before_slime + 1, "Slime death drops stone")
	_assert_eq(gs.coins, coins_before_slime + 2, "Slime death drops 2 coins")
	gs.coins = coins_before_slime
	await process_frame
	mine_inst.queue_free()
	await process_frame
	_assert_true(map_nodes["whispering_woods"].get_node_or_null("YSortRoot/StoneLantern_1") != null, "whispering_woods mounts StoneLantern_1")
	_assert_true(map_nodes["whispering_woods"].get_node_or_null("YSortRoot/WoodsBench") != null, "whispering_woods mounts WoodsBench")
	_assert_true(map_nodes["starlight_hill"].get_node_or_null("YSortRoot/WoodPavilion") != null, "starlight_hill mounts WoodPavilion")
	_assert_true(map_nodes["starlight_hill"].get_node_or_null("YSortRoot/HillBench") != null, "starlight_hill mounts HillBench")
	_assert_true(map_nodes["mirror_lake"].get_node_or_null("YSortRoot/WoodPavilion") != null, "mirror_lake mounts WoodPavilion")
	_assert_true(map_nodes["mirror_lake"].get_node_or_null("YSortRoot/LakeBench") != null, "mirror_lake mounts LakeBench")
	_assert_true(map_nodes["windmill_market"].get_node_or_null("YSortRoot/Windmill") != null, "windmill_market mounts Windmill")
	_assert_true(map_nodes["windmill_market"].get_node_or_null("YSortRoot/MarketStall_1") != null, "windmill_market mounts MarketStall_1")
	_assert_true(map_nodes["windmill_market"].get_node_or_null("YSortRoot/MarketBench") != null, "windmill_market mounts MarketBench")

	for sid in map_nodes.keys():
		(map_nodes[sid] as Node).free()
	map_nodes.clear()

	# 2. Season-aware weighted random weather sampling & timed auto-evolution
	var counts := {"sunny": 0, "overcast": 0, "rainy": 0, "thunderstorm": 0, "light_snow": 0, "heavy_snow": 0}
	for s_name in ["spring", "summer", "autumn", "winter"]:
		for _i in range(80):
			var picked: String = gs.pick_random_weather(false, s_name)
			_assert_true(counts.has(picked), "Picked valid weather id: " + picked)
			if s_name == "summer":
				_assert_true(not (picked in ["light_snow", "heavy_snow"]), "Summer never draws snow: " + picked)
			elif s_name == "winter":
				_assert_true(picked != "thunderstorm", "Winter never draws thunderstorm: " + picked)
			if counts.has(picked):
				counts[picked] = int(counts[picked]) + 1
	for w_key in counts.keys():
		_assert_true(int(counts[w_key]) > 0, "320 seasonal weather draws hit '%s' (count=%d)" % [w_key, int(counts[w_key])])

	gs.set_weather("sunny", false)
	gs.set_auto_weather_cycle(true)
	gs.tomorrow_weather = "rainy"
	gs.sleep_to_next_day()
	_assert_eq(gs.current_weather, "rainy", "A new day adopts the forecast weather")
	_assert_true(gs.tomorrow_weather in gs.WEATHERS, "A fresh forecast is rolled for tomorrow")

	# 3. 4-state weather shader uniforms, rain ambient streams, lightning flash, and weather dialogue
	var lake_scene := (load("res://scenes/world/mirror_lake.tscn") as PackedScene).instantiate()
	root.add_child(lake_scene)
	var ground_ci := lake_scene.get_node_or_null("GroundLayer") as CanvasItem
	var smat := ground_ci.material as ShaderMaterial if ground_ci != null else null
	_assert_true(smat != null, "mirror_lake GroundLayer has seasonal ShaderMaterial")

	lake_scene.set_weather_immediate("sunny")
	var wet_sun := float(smat.get_shader_parameter("wetness"))
	var dim_sun := float(smat.get_shader_parameter("cloud_dim"))

	lake_scene.set_weather_immediate("overcast")
	var wet_ovc := float(smat.get_shader_parameter("wetness"))
	var dim_ovc := float(smat.get_shader_parameter("cloud_dim"))

	lake_scene.set_weather_immediate("rainy")
	var wet_rain := float(smat.get_shader_parameter("wetness"))
	var dim_rain := float(smat.get_shader_parameter("cloud_dim"))
	var rain_gentle_p := am.get_node_or_null("AmbientRainGentle") as AudioStreamPlayer
	var lake_water_p := am.get_node_or_null("AmbientWater") as AudioStreamPlayer
	_assert_true(rain_gentle_p != null and rain_gentle_p.playing, "AmbientRainGentle plays in rainy weather")
	_assert_true(lake_water_p != null and lake_water_p.playing, "mirror_lake AmbientWater plays alongside rain")

	lake_scene.set_weather_immediate("thunderstorm")
	var wet_stm := float(smat.get_shader_parameter("wetness"))
	var dim_stm := float(smat.get_shader_parameter("cloud_dim"))
	var rain_storm_p := am.get_node_or_null("AmbientRainStorm") as AudioStreamPlayer
	_assert_true(rain_storm_p != null and rain_storm_p.playing, "AmbientRainStorm plays in thunderstorm weather")

	_assert_true(wet_sun < wet_ovc and wet_ovc < wet_rain and wet_rain < wet_stm, "Shader wetness increases strictly across sunny < overcast < rainy < thunderstorm")
	_assert_true(dim_sun < dim_ovc and dim_ovc < dim_rain and dim_rain < dim_stm, "Shader cloud_dim increases strictly across sunny < overcast < rainy < thunderstorm")

	var wfx := lake_scene.get_node_or_null("SeasonalWeatherFX")
	_assert_true(wfx != null and wfx.has_method("trigger_lightning_flash"), "SeasonalWeatherFX exposes trigger_lightning_flash()")
	if wfx != null:
		var raindrops_arr: Array = wfx.get("_raindrops")
		var splashes_arr: Array = wfx.get("_splashes")
		_assert_eq(raindrops_arr.size(), 220, "SeasonalWeatherFX initializes 220 3-layer raindrops")
		_assert_eq(splashes_arr.size(), 56, "SeasonalWeatherFX initializes 56 splash ripples")
		wfx.trigger_lightning_flash()
		_assert_true(float(wfx.get("_lightning_flash")) > 0.5, "trigger_lightning_flash() sets _lightning_flash > 0.5")
	lake_scene.free()

	# Weather-linked seasonal dialogue & new scenic bench stories
	gs.set_season("spring", false)
	gs.set_weather("sunny", false)
	var comp_sunny: Dictionary = story_data_script.get_story("companion_season_spring")
	var sunny_pages := (comp_sunny.get("pages", []) as Array).size()

	for wet_w in ["rainy", "thunderstorm"]:
		gs.set_weather(wet_w, false)
		for story_key in [
			"companion_season_spring",
			"npc_station_master_season_spring",
			"npc_florist_season_spring",
			"npc_painter_season_spring",
			"npc_grandma_season_spring",
		]:
			var st_node: Dictionary = story_data_script.get_story(story_key)
			var st_pages: Array = st_node.get("pages", [])
			var combined := ""
			for pg in st_pages:
				combined += gs.format_story_text(str(pg.get("text", "")))
			_assert_true("雨" in combined, "%s under %s includes rain-reactive dialogue" % [story_key, wet_w])
		var comp_wet: Dictionary = story_data_script.get_story("companion_season_spring")
		_assert_true((comp_wet.get("pages", []) as Array).size() > sunny_pages, "Rain/storm appends weather flavor page to companion seasonal story")

	for bench_id in ["bench_woods_glade", "bench_starlight_hill", "bench_mirror_lake", "bench_windmill_market"]:
		var b_node: Dictionary = story_data_script.get_story(bench_id)
		_assert_true((b_node.get("pages", []) as Array).size() >= 2, bench_id + " has >=2 pages")
		_assert_eq(int(b_node.get("affection_delta", 0)), 1, bench_id + " grants +1 affection on first sit")

	# 4. Weather save & load roundtrip persistence
	gs.set_weather("thunderstorm", false)
	gs.set_auto_weather_cycle(false)
	_assert_true(sm.save_game(Vector2(180, 160), TEST_SAVE_PATH), "Saved thunderstorm & auto_weather_cycle=false")
	gs.set_weather("sunny", false)
	gs.set_auto_weather_cycle(true)
	var w_load: Dictionary = sm.load_game(TEST_SAVE_PATH)
	_assert_true(bool(w_load.get("ok", false)), "Loaded thunderstorm save")
	_assert_eq(gs.current_weather, "thunderstorm", "Restored thunderstorm weather from save")
	_assert_eq(gs.auto_weather_cycle, false, "Restored auto_weather_cycle=false from save")
	gs.set_weather("sunny", false)
	gs.set_auto_weather_cycle(true)


func _test_sunnyside_farmstead() -> void:
	var story_data_script := load("res://scripts/utils/story_data.gd")

	# 1. Imported Sunnyside assets keep their generated dimensions
	var idle_tex := load("res://assets/sprites/characters/farmer_idle.png") as Texture2D
	_assert_true(idle_tex != null and idle_tex.get_width() == 432 and idle_tex.get_height() == 48, "farmer_idle.png is 432x48 (9 frames of 48x48)")
	var watering_tex := load("res://assets/sprites/characters/farmer_watering.png") as Texture2D
	_assert_true(watering_tex != null and watering_tex.get_width() == 240 and watering_tex.get_height() == 48, "farmer_watering.png is 240x48 (5 frames of 48x48)")
	var portrait_tex := load("res://assets/sprites/characters/farmer_portrait.png") as Texture2D
	_assert_true(portrait_tex != null and portrait_tex.get_width() == 128 and portrait_tex.get_height() == 128, "farmer_portrait.png is 128x128")
	_assert_true(load("res://assets/sprites/farm/soil.png") is Texture2D, "farm soil sprite loads")
	for crop_id in ["carrot", "cabbage", "pumpkin", "sunflower"]:
		for stage in range(6):
			var crop_path := "res://assets/sprites/crops/%s_%02d.png" % [crop_id, stage]
			_assert_true(ResourceLoader.exists(crop_path), "crop stage sprite exists: " + crop_path)
	for animal_id in ["chicken", "cow", "sheep", "duck"]:
		var animal_tex := load("res://assets/sprites/animals/%s.png" % animal_id) as Texture2D
		_assert_true(animal_tex != null, "animal strip loads: " + animal_id)
	for tool_id in ["seed", "water", "harvest"]:
		_assert_true(load("res://assets/ui/tools/%s.png" % tool_id) is Texture2D, "farm tool icon loads: " + tool_id)

	# 2. Farmstead scene layout
	var yard := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard)
	_assert_eq(int(yard.get("map_width_tiles")), 148, "cottage_yard is 148 tiles wide")
	_assert_eq(int(yard.get("map_height_tiles")), 80, "cottage_yard is 80 tiles tall")
	var east_gate := (yard.get_node("DecorLayer") as TileMapLayer).get_cell_source_id(Vector2i(89, 36))
	_assert_eq(east_gate, -1, "The east farm fence has a path gate")
	_assert_true((yard.get_node("YSortRoot").get_node_or_null("VillagerGrandma") != null), "The expanded yard keeps its villagers")
	_assert_eq((yard.get_node("Portals/ToWindmillMarket") as Node2D).position, Vector2(67.5 * 16.0, 79.5 * 16.0), "The south market portal moved to the new edge")
	for node_name in [
		"FarmerNPC", "FarmPlotCarrot", "FarmPlotCabbage", "FarmPlotPumpkin", "FarmPlotSunflower",
		"FarmChickenA", "FarmChickenB", "FarmDuck", "FarmSheep", "FarmCow", "FarmSign",
	]:
		_assert_true(yard.get_node_or_null("YSortRoot/" + node_name) != null, "cottage_yard has " + node_name)
	var carrot_plot := yard.get_node_or_null("YSortRoot/FarmPlotCarrot")
	_assert_eq(str(carrot_plot.get("plot_id")), "yard_plot_carrot", "FarmPlotCarrot plot_id")
	_assert_eq(str(carrot_plot.get("crop_id")), "carrot", "FarmPlotCarrot crop_id")
	var chicken := yard.get_node_or_null("YSortRoot/FarmChickenA")
	var chicken_sprite := chicken.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	_assert_true(
		chicken_sprite != null and chicken_sprite.sprite_frames != null
		and chicken_sprite.sprite_frames.has_animation("idle")
		and chicken_sprite.sprite_frames.get_frame_count("idle") == 4,
		"FarmChickenA idle animation has 4 frames"
	)
	_assert_true(yard.get_node_or_null("YSortRoot/FarmAnimalFree") == null, "farm animals use only the shared strip scenes")
	yard.free()

	# 3. Seeds pack from 阿禾
	gs.reset_new_game("农夫测试", "boy", "spring")
	var hub: Dictionary = story_data_script.get_story("npc_farmer_hub")
	dm._apply_node_effects(hub)
	_assert_true(bool(gs.get_flag("met_farmer", false)), "met_farmer flag set on first farmer talk")
	_assert_eq(gs.get_npc_friendship("farmer"), 25, "First farmer meeting grants 25 farmer friendship")
	_assert_eq(int(gs.affection), 0, "Villager chat no longer inflates companion affection")
	var seeds_node: Dictionary = story_data_script.get_story("npc_farmer_seeds")
	dm._apply_node_effects(seeds_node)
	for seed_id in ["carrot_seed", "cabbage_seed", "pumpkin_seed", "sunflower_seed"]:
		_assert_eq(gs.get_item_count(seed_id), 1, "Seed pack grants 1x " + seed_id)
	_assert_true(bool(gs.get_flag("got_farm_seeds", false)), "got_farm_seeds flag set")

	# 4. Carrot full plant -> water -> grow -> harvest loop
	gs.current_scene_id = "cottage_yard"
	_assert_true(gs.plant_crop("yard_plot_carrot", "carrot"), "plant_crop succeeds on empty carrot bed")
	_assert_eq(gs.get_item_count("carrot_seed"), 0, "Planting consumes the carrot seed")
	var carrot_data: Dictionary = gs.get_farm_plot("yard_plot_carrot")
	_assert_eq(int(carrot_data.get("stage", -1)), 0, "Freshly planted crop is stage 0")
	_assert_eq(bool(carrot_data.get("watered", true)), false, "Freshly planted crop is unwatered")
	_assert_true(not gs.plant_crop("yard_plot_carrot", "carrot"), "Occupied bed rejects a second planting")
	_assert_true(gs.water_crop("yard_plot_carrot"), "water_crop succeeds on unwatered crop")
	_assert_eq(bool(gs.get_farm_plot("yard_plot_carrot").get("watered", false)), true, "Watering marks the crop watered")
	gs.advance_farm_day()
	_assert_eq(int(gs.get_farm_plot("yard_plot_carrot").get("stage", -1)), 1, "One watered day advances one stage")
	_assert_eq(bool(gs.get_farm_plot("yard_plot_carrot").get("watered", true)), false, "Soil dries out each morning")
	_grow_to_maturity(gs, "yard_plot_carrot")
	_assert_eq(int(gs.get_farm_plot("yard_plot_carrot").get("stage", -1)), 5, "Five watered days reach stage 5")
	_assert_eq(bool(gs.get_farm_plot("yard_plot_carrot").get("watered", true)), false, "Mature crop stops needing water")
	_assert_true(gs.harvest_crop("yard_plot_carrot"), "harvest_crop succeeds on mature crop")
	_assert_eq(gs.get_item_count("carrot"), 1, "Harvest yields 1 carrot")
	_assert_eq(gs.get_item_count("carrot_seed"), 1, "Harvest returns 1 carrot seed")
	_assert_true(gs.get_farm_plot("yard_plot_carrot").is_empty(), "Harvested bed becomes empty")

	# 5. Only a day change grows crops; real time no longer matters
	_assert_true(gs.plant_crop("yard_plot_cabbage", "cabbage"), "Plant cabbage for the day-clock test")
	_assert_true(gs.water_crop("yard_plot_cabbage"), "Water cabbage")
	gs.advance_farm_day()
	_assert_eq(int(gs.get_farm_plot("yard_plot_cabbage").get("stage", -1)), 1, "A watered bed advances one stage per day")
	gs.advance_farm_day()
	_assert_eq(int(gs.get_farm_plot("yard_plot_cabbage").get("stage", -1)), 1, "An unwatered bed does not advance the next day")
	_grow_to_maturity(gs, "yard_plot_cabbage")
	_assert_eq(int(gs.get_farm_plot("yard_plot_cabbage").get("stage", -1)), 5, "Cabbage matures after five watered days")
	_assert_true(gs.harvest_crop("yard_plot_cabbage"), "Harvest cabbage")
	_assert_eq(gs.get_item_count("cabbage"), 1, "Harvest yields 1 cabbage")

	# 6. Unwatered crops never grow
	_assert_true(gs.plant_crop("yard_plot_pumpkin", "pumpkin"), "Plant pumpkin without watering")
	gs.advance_farm_day()
	_assert_eq(int(gs.get_farm_plot("yard_plot_pumpkin").get("stage", -1)), 0, "Unwatered pumpkin stays at stage 0")
	_assert_true(gs.water_crop("yard_plot_pumpkin"), "Water pumpkin after the dry test")
	_grow_to_maturity(gs, "yard_plot_pumpkin")
	_assert_true(gs.harvest_crop("yard_plot_pumpkin"), "Harvest pumpkin")
	_assert_eq(gs.get_item_count("pumpkin"), 1, "Harvest yields 1 pumpkin")

	# 7. Fourth crop completes the bundle
	_assert_true(gs.plant_crop("yard_plot_sunflower", "sunflower"), "Plant sunflower")
	_assert_true(gs.water_crop("yard_plot_sunflower"), "Water sunflower")
	_grow_to_maturity(gs, "yard_plot_sunflower")
	_assert_true(gs.harvest_crop("yard_plot_sunflower"), "Harvest sunflower")
	_assert_eq(gs.get_item_count("sunflower"), 1, "Harvest yields 1 sunflower")
	_assert_true(gs.is_farm_bundle_ready(), "Four produce types mark the farm bundle ready")
	_assert_eq(gs.get_farm_summary(), "田园：🥕 1 · 🥬 1 · 🎃 1 · 🌻 1", "Farm summary counts all four crops")

	# 8. Farm state survives a save/load roundtrip
	_assert_true(gs.plant_crop("yard_plot_carrot", "carrot"), "Replant carrot for the save test")
	_assert_true(gs.water_crop("yard_plot_carrot"), "Water replanted carrot")
	gs.current_scene_id = "cottage_yard"
	_assert_true(sm.save_game(Vector2(300, 200), TEST_SAVE_PATH), "Save with farm state succeeds")
	gs.reset_new_game("路人", "girl", "spring")
	_assert_true(gs.get_farm_plot("yard_plot_carrot").is_empty(), "Farm state cleared on new game")
	var farm_load: Dictionary = sm.load_game(TEST_SAVE_PATH)
	_assert_true(bool(farm_load.get("ok", false)), "Load farm save succeeds")
	var restored: Dictionary = gs.get_farm_plot("yard_plot_carrot")
	_assert_eq(str(restored.get("crop", "")), "carrot", "Restored plot crop")
	_assert_eq(int(restored.get("stage", -1)), 0, "Restored plot stage")
	_assert_eq(bool(restored.get("watered", false)), true, "Restored plot watered flag")
	_assert_true(is_equal_approx(float(restored.get("growth", 0.0)), 0.0), "Restored plot growth is day-based")
	for produce_id in ["carrot", "cabbage", "pumpkin", "sunflower"]:
		_assert_eq(int(gs.get_item_count(produce_id)), 1, "Restored produce count: " + produce_id)
	_assert_eq(int(gs.get_item_count("carrot_seed")), 0, "Restored carrot seed count")
	_assert_eq(int(gs.get_item_count("cabbage_seed")), 1, "Restored cabbage seed count")

	# 9. Farmer reward for the four-colour harvest
	var reward_hub: Dictionary = story_data_script.get_story("npc_farmer_hub")
	var harvest_choice: Dictionary = {}
	for ch in (reward_hub.get("choices", []) as Array):
		if str(ch.get("next_id", "")) == "npc_farmer_harvest":
			harvest_choice = ch
			break
	_assert_true(not harvest_choice.is_empty(), "Farmer hub offers the harvest reward once all four crops are grown")
	var friendship_before_reward := int(gs.get_npc_friendship("farmer"))
	var affection_before_reward := int(gs.affection)
	var harvest_node: Dictionary = story_data_script.get_story("npc_farmer_harvest")
	dm._apply_node_effects(harvest_node)
	_assert_eq(int(gs.get_item_count("farm_basket")), 1, "Harvest reward grants farm_basket")
	_assert_true(bool(gs.get_flag("farm_bundle_done", false)), "farm_bundle_done flag set")
	_assert_eq(int(gs.get_npc_friendship("farmer")), mini(2500, friendship_before_reward + 75), "Harvest reward grants +3 worth of farmer friendship")
	_assert_eq(int(gs.affection), affection_before_reward, "Farmer reward leaves companion affection untouched")
	_assert_true("丰收篮" in gs.get_keepsake_summary(), "Keepsake summary lists the harvest basket")

	# 10. Companion shares the fresh produce
	gs.add_item("carrot", 1)
	var share_greet: Dictionary = story_data_script.get_story("companion_yard_greet")
	var share_choice: Dictionary = {}
	for ch in (share_greet.get("choices", []) as Array):
		if str(ch.get("next_id", "")) == "companion_harvest_gift":
			share_choice = ch
			break
	_assert_true(not share_choice.is_empty(), "Companion greet offers the fresh-produce share choice")
	var carrots_before_share := int(gs.get_item_count("carrot"))
	var affection_before_share := int(gs.affection)
	dm.apply_choice_effects(share_choice)
	_assert_eq(int(gs.get_item_count("carrot")), carrots_before_share - 1, "Sharing consumes 1 fresh carrot")
	_assert_eq(int(gs.affection), affection_before_share + 1, "Sharing produce grants +1 affection")
	var share_node: Dictionary = story_data_script.get_story("companion_harvest_gift")
	_assert_true((share_node.get("pages", []) as Array).size() == 2, "companion_harvest_gift has 2 pages")

	# 11. Fresh save keeps the original three yard choices and the wish order
	gs.reset_new_game("阿哲", "boy", "spring")
	var fresh_greet: Dictionary = story_data_script.get_story("companion_yard_greet")
	_assert_eq((fresh_greet.get("choices", []) as Array).size(), 2, "Fresh yard greet still offers only the seasonal and daily chats")
	var fresh_has_share := false
	for ch in (fresh_greet.get("choices", []) as Array):
		if str(ch.get("next_id", "")) == "companion_harvest_gift":
			fresh_has_share = true
	_assert_true(not fresh_has_share, "Fresh save has no produce-share choice")
	var fresh_florist: Dictionary = story_data_script.get_story("npc_florist_hub")
	_assert_eq(str(fresh_florist["choices"][0]["next_id"]), "npc_florist_tea_from_watering", "Florist first choice unchanged")
	_assert_true("林间小站" in gs.get_current_wish_hint(), "Wish hint order unchanged by the farm")

	# 12. Farmer seasonal chat reacts to weather
	gs.set_weather("rainy", false)
	var rainy_chat: Dictionary = story_data_script.get_story("npc_farmer_chat")
	var rainy_pages: Array = rainy_chat.get("pages", [])
	_assert_eq(rainy_pages.size(), 3, "Rainy farmer chat appends one weather page")
	gs.set_weather("sunny", false)

	# 13. Interaction UI feedback
	var player := (load("res://scenes/entities/player.tscn") as PackedScene).instantiate()
	root.add_child(player)
	_assert_true(player.get_node_or_null("PromptIcon") != null, "player.tscn has PromptIcon")
	_assert_true(player.get_node_or_null("ToolFlash") != null, "player.tscn has ToolFlash")
	player.play_tool_flash(load("res://assets/ui/tools/water.png"))
	var tool_flash := player.get_node_or_null("ToolFlash") as Sprite2D
	_assert_true(tool_flash != null and tool_flash.visible, "play_tool_flash shows ToolFlash")
	_assert_true(tool_flash != null and tool_flash.texture != null, "ToolFlash carries the watering tool texture")
	player.free()

	var hud := (load("res://scenes/ui/hud.tscn") as PackedScene).instantiate()
	root.add_child(hud)
	var farm_label := hud.get_node_or_null("Root/TopLeftCard/Margin/VBox/FarmLabel") as Label
	_assert_true(farm_label != null, "HUD has FarmLabel")
	_assert_true(farm_label != null and "田园：" in farm_label.text, "HUD FarmLabel renders the farm summary")
	hud.free()

	# 14. Legacy v1 save without farm_plots still loads
	var legacy := {
		"version": 1,
		"game_title": "Cozy Zone",
		"player_name": "旧存档",
		"player_gender": "girl",
		"current_scene_id": "station_path",
		"player_pos": {"x": 96.0, "y": 152.0},
		"affection": 2,
		"story_flags": {},
		"inventory": {"wildflower": 1},
		"picked_flower_ids": [],
		"season": "autumn",
		"auto_season_cycle": true,
		"weather": "sunny",
		"auto_weather_cycle": true,
	}
	var legacy_file := FileAccess.open(TEST_SAVE_PATH, FileAccess.WRITE)
	_assert_true(legacy_file != null, "Legacy save path opens for writing")
	if legacy_file != null:
		legacy_file.store_string(JSON.stringify(legacy))
		legacy_file.close()
		var legacy_load: Dictionary = sm.load_game(TEST_SAVE_PATH)
		_assert_true(bool(legacy_load.get("ok", false)), "Legacy v1 save (no farm_plots) still loads")
		_assert_true(gs.farm_plots.is_empty(), "Legacy save restores an empty farm")
		_assert_eq(gs.get_item_count("carrot_seed"), 0, "Legacy save backfills new inventory keys with defaults")
		_assert_eq(gs.get_item_count("wildflower"), 1, "Legacy save keeps existing inventory")


func _test_full_asset_pack_expansion() -> void:
	var story_data_script := load("res://scripts/utils/story_data.gd")
	var helper_script := load("res://scripts/utils/character_sprite_helper.gd")

	# 1. Integrity of all 4 imported asset packs
	var all_crops := [
		"carrot", "cabbage", "pumpkin", "sunflower",
		"beetroot", "cauliflower", "kale", "parsnip", "potato", "radish", "wheat"
	]
	for crop_id in all_crops:
		for st in range(6):
			var c_path := "res://assets/sprites/crops/%s_%02d.png" % [crop_id, st]
			_assert_true(ResourceLoader.exists(c_path) and load(c_path) != null, "Crop asset loads: " + c_path)

	for animal_id in ["chicken", "cow", "sheep", "duck", "pig", "bird", "blinking"]:
		var a_path := "res://assets/sprites/animals/%s.png" % animal_id
		_assert_true(ResourceLoader.exists(a_path) and load(a_path) != null, "Animal strip loads: " + a_path)

	for hair_id in gs.SUNNYSIDE_HAIRS:
		var s_tex := load("res://assets/sprites/characters/sunnyside_%s_sheet.png" % hair_id) as Texture2D
		var p_tex := load("res://assets/sprites/characters/sunnyside_%s_portrait.png" % hair_id) as Texture2D
		_assert_true(s_tex != null and s_tex.get_width() == 192 and s_tex.get_height() == 256, "Aseprite 4-dir sheet 192x256: " + hair_id)
		_assert_true(p_tex != null and p_tex.get_width() == 128 and p_tex.get_height() == 128, "Aseprite portrait 128x128: " + hair_id)

	var gob_idle := load("res://assets/sprites/characters/goblin_idle_strip8.png") as Texture2D
	_assert_true(gob_idle != null and gob_idle.get_width() == 768 and gob_idle.get_height() == 64, "Goblin idle strip 768x64 (8 frames)")
	for skel_p in [
		"res://assets/sprites/characters/skeleton_idle_strip6.png",
		"res://assets/sprites/characters/skeleton_walk_strip8.png",
		"res://assets/sprites/characters/skeleton_attack_strip7.png",
		"res://assets/sprites/characters/skeleton_hurt_strip7.png",
	]:
		_assert_true(load(skel_p) != null, "Skeleton strip loads: " + skel_p)

	for ts_p in [
		"res://assets/tilesets/sunnyside_interior.tres",
		"res://assets/tilesets/kenney_tiny_city.tres",
		"res://assets/tilesets/kenney_tiny_ski.tres",
	]:
		_assert_true(load(ts_p) is TileSet, "TileSet loads: " + ts_p)

	for i in range(7):
		_assert_true(load("res://assets/ui/sunnyside/bars/greenbar_%02d.png" % i) != null, "greenbar loads")
		_assert_true(load("res://assets/ui/sunnyside/bars/redbar_%02d.png" % i) != null, "redbar loads")
	for i in range(6):
		_assert_true(load("res://assets/ui/sunnyside/bars/bluebar_%02d.png" % i) != null, "bluebar loads")
	for e_name in ["love", "chat", "working", "alerted", "confused", "stress", "attack"]:
		_assert_true(load("res://assets/ui/sunnyside/emotes/expression_%s.png" % e_name) != null, "emote loads: " + e_name)

	# 2. Scene nodes & shader/indoor flags across new and upgraded maps
	var interior := (load("res://scenes/world/cottage_interior.tscn") as PackedScene).instantiate()
	_assert_true(bool(interior.get("indoor_scene")), "cottage_interior indoor_scene == true")
	for n_name in ["YSortRoot/Wardrobe", "YSortRoot/BedRed", "YSortRoot/DiningTable", "YSortRoot/Bookshelf"]:
		_assert_true(interior.get_node_or_null(n_name) != null, "cottage_interior has " + n_name)
	interior.free()

	var city := (load("res://scenes/world/tiny_city.tscn") as PackedScene).instantiate()
	_assert_true(bool(city.get("disable_ground_season_shader")), "tiny_city disable_ground_season_shader == true")
	for n_name in ["YSortRoot/CityGrocerNPC", "YSortRoot/CityCourierNPC", "YSortRoot/CityShuttleVan", "YSortRoot/CityBench"]:
		_assert_true(city.get_node_or_null(n_name) != null, "tiny_city has " + n_name)
	city.free()

	var ski := (load("res://scenes/world/tiny_ski.tscn") as PackedScene).instantiate()
	_assert_true(bool(ski.get("disable_ground_season_shader")), "tiny_ski disable_ground_season_shader == true")
	for n_name in ["YSortRoot/YetiCoachNPC", "YSortRoot/SkiGondola", "YSortRoot/SkiSlalomController", "YSortRoot/Snowman", "YSortRoot/SkiBench"]:
		_assert_true(ski.get_node_or_null(n_name) != null, "tiny_ski has " + n_name)
	ski.free()

	var woods := (load("res://scenes/world/whispering_woods.tscn") as PackedScene).instantiate()
	for n_name in ["YSortRoot/MineEntrance", "YSortRoot/GoblinNPC", "YSortRoot/SkeletonNPC", "YSortRoot/WoodsMineChest"]:
		_assert_true(woods.get_node_or_null(n_name) != null, "whispering_woods has " + n_name)
	woods.free()

	var lake := (load("res://scenes/world/mirror_lake.tscn") as PackedScene).instantiate()
	for n_name in ["YSortRoot/CoracleBoat", "YSortRoot/LakeIsletChest", "YSortRoot/LakeFishSpot_1"]:
		_assert_true(lake.get_node_or_null(n_name) != null, "mirror_lake has " + n_name)
	lake.free()

	# Overlays must not stack: the fishing minigame owns a modal, so the backpack
	# hotkey/HUD button and the settings button have to be ignored while it runs.
	_reset_ui_state()
	var lake_mod := (load("res://scenes/world/mirror_lake.tscn") as PackedScene).instantiate()
	root.add_child(lake_mod)
	await process_frame
	var mini_scene := load("res://scenes/ui/fishing_minigame.tscn") as PackedScene
	var mini := mini_scene.instantiate()
	root.add_child(mini)
	mini.call("start", "fish", "鲜鱼", 0.4)
	# Registration is synchronous; freeze the progress timer so a slow suite frame
	# cannot let the fish escape before the refusal checks run.
	_assert_true(gs.has_open_modal(), "Fishing minigame registers a modal")
	mini.set_process(false)
	await process_frame
	var bp_mod := lake_mod.get("_backpack_modal") as Node
	var pm_mod := lake_mod.get("_pause_menu") as Node
	# The rule under test is "no overlay stacks", independent of the minigame's
	# own lifetime: hold a probe modal while both entry points are exercised.
	gs.set_modal_open("verify_overlay_probe", true)
	lake_mod.call("toggle_backpack")
	await process_frame
	_assert_true(bp_mod == null or not bool(bp_mod.get("visible")), "Backpack refuses to open while another overlay owns the screen")
	lake_mod.call("_on_settings_requested")
	await process_frame
	_assert_true(pm_mod == null or not bool(pm_mod.get("visible")), "Pause menu refuses to open while another overlay owns the screen")
	gs.set_modal_open("verify_overlay_probe", false)
	mini.call("force_resolve", false)
	await process_frame
	_assert_true(not gs.has_open_modal(), "Closing the minigame releases its modal")
	lake_mod.call("toggle_backpack")
	await process_frame
	_assert_true(bp_mod != null and bool(bp_mod.get("visible")), "Backpack opens normally once the minigame is gone")
	lake_mod.call("toggle_backpack")
	await process_frame
	_assert_true(bp_mod != null and not bool(bp_mod.get("visible")), "Backpack toggle still closes its own modal")
	lake_mod.free()

	var market := (load("res://scenes/world/windmill_market.tscn") as PackedScene).instantiate()
	var market_authored_plots: Array[String] = ["beetroot", "cauliflower", "kale", "parsnip", "potato", "radish", "wheat"]
	for cid in market_authored_plots:
		_assert_true(market.get_node_or_null("YSortRoot/MarketPlot" + cid.capitalize()) != null, "windmill_market has MarketPlot" + cid.capitalize())
	_assert_true(market.get_node_or_null("YSortRoot/BlacksmithNPC") != null, "windmill_market has BlacksmithNPC")
	_assert_true(market.get_node_or_null("YSortRoot/WindmillSails") != null, "windmill_market has WindmillSails")
	market.free()

	# 3. 7 new crops grown on the day clock (summer market crops)
	gs.reset_new_game("小满", "girl", "summer")
	gs.current_scene_id = "windmill_market"
	gs.add_item("wheat_seed", 1)
	_assert_true(gs.plant_crop("market_plot_wheat", "wheat"), "Plant market_plot_wheat")
	_assert_true(gs.water_crop("market_plot_wheat"), "Water market_plot_wheat")
	_grow_to_maturity(gs, "market_plot_wheat")
	_assert_eq(int(gs.get_farm_plot("market_plot_wheat").get("stage", 0)), 5, "Wheat matures in windmill_market")
	_assert_true(gs.harvest_crop("market_plot_wheat"), "Harvest market_plot_wheat")
	_assert_eq(gs.get_item_count("wheat"), 1, "Wheat count == 1 after harvest")

	gs.add_item("beetroot_seed", 1)
	gs.add_item("carrot_seed", 1)
	gs.plant_crop("market_plot_beetroot", "beetroot")
	gs.water_crop("market_plot_beetroot")
	gs.plant_crop("yard_plot_carrot", "carrot")
	gs.water_crop("yard_plot_carrot")
	gs.current_scene_id = "station_path"
	gs.advance_farm_day()
	_assert_eq(int(gs.get_farm_plot("market_plot_beetroot").get("stage", -1)), 1, "A day advances the market bed from any map")
	_assert_eq(int(gs.get_farm_plot("yard_plot_carrot").get("stage", -1)), 1, "A day advances the yard bed from any map")

	# 4. Farm animals, trees, ores, dig spots, fishing, chests & coracle boat
	gs.reset_new_game("小满", "girl", "spring")
	var yard := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard)
	yard.get_node("YSortRoot/FarmChickenA").interact(null)
	yard.get_node("YSortRoot/FarmCow").interact(null)
	yard.get_node("YSortRoot/FarmSheep").interact(null)
	yard.get_node("YSortRoot/FarmPig").interact(null)
	_assert_eq(gs.get_item_count("egg"), 1, "Chicken yields egg")
	_assert_eq(gs.get_item_count("milk"), 1, "Cow yields milk")
	_assert_eq(gs.get_item_count("wool"), 1, "Sheep yields wool")
	_assert_eq(gs.get_item_count("mushroom_red"), 1, "Pig yields mushroom_red")
	_assert_true(gs.can_care_animal("yard_chicken_a") == false, "Animal cannot be cared twice in one day")
	yard.get_node("YSortRoot/FarmChickenA").interact(null)
	_assert_eq(gs.get_item_count("egg"), 1, "Second care the same day yields nothing")
	gs._begin_new_day({"items": [], "total": 0, "count": 0})
	_assert_true(gs.can_care_animal("yard_chicken_a"), "A new day resets animal care")
	yard.queue_free()
	await process_frame

	var woods_live := (load("res://scenes/world/whispering_woods.tscn") as PackedScene).instantiate()
	root.add_child(woods_live)
	var woods_player := woods_live.get_node("YSortRoot/Player")
	var woods_tree := woods_live.get_node("YSortRoot/WoodsTree_1")
	var woods_ysort := woods_live.get_node("YSortRoot")
	var ysort_children_before := woods_ysort.get_child_count()
	_assert_eq(int(woods_tree.get("max_hits")), 4, "Tall pine WoodsTree_1 has max_hits == 4")
	woods_tree.interact(woods_player)
	_assert_eq(int(woods_tree.get("hits_left")), 3, "1st chop decrements hits_left to 3")
	_assert_true(not bool(woods_tree.get("is_felling")), "1st chop does not instantly fell tree")
	_assert_eq(gs.get_gather_cooldown("woods_tree_1"), 0.0, "1st chop does not put tree on cooldown")
	_assert_true(woods_ysort.get_child_count() > ysort_children_before, "1st chop spawns branch/leaf/chip VFX nodes")
	var hit_bar := woods_tree.get_node_or_null("HitBarSprite") as Sprite2D
	_assert_true(hit_bar != null and hit_bar.visible, "1st chop reveals HitBarSprite")
	woods_tree.interact(woods_player)
	woods_tree.interact(woods_player)
	_assert_true(gs.get_item_count("wood") >= 1, "Mid-chop hits drop wood pieces")
	woods_tree.interact(woods_player)
	_assert_true(bool(woods_tree.get("is_felling")), "4th chop starts tree falling sequence")
	var stump_spr := woods_tree.get_node_or_null("StumpSprite") as Sprite2D
	_assert_true(stump_spr != null and stump_spr.visible, "Falling sequence reveals StumpSprite at base")
	await create_timer(0.45).timeout
	var tree_main_spr := woods_tree.get_node_or_null("MainSprite") as AnimatedSprite2D
	_assert_true(tree_main_spr != null and absf(tree_main_spr.rotation) > 0.1, "Tree MainSprite visibly tilts during fall")
	await create_timer(1.10).timeout
	_assert_true(not bool(woods_tree.get("is_felling")), "Tree falling sequence finishes after ~1.5s")
	_assert_true(gs.get_gather_cooldown("woods_tree_1") > 0.0, "Tree enters stump cooldown after falling")
	_assert_true(gs.get_item_count("wood") >= 4, "Full felling grants >= 4 wood")

	var gold_vein := woods_live.get_node("YSortRoot/OreVeinGold")
	gold_vein.interact(woods_player)
	_assert_eq(int(gold_vein.get("hits_left")), 2, "1st pickaxe hit on gold vein leaves 2/3 hits")
	_assert_eq(gs.get_item_count("gold_ore"), 0, "Gold vein does not yield ore on 1st hit")
	gold_vein.interact(woods_player)
	gold_vein.interact(woods_player)
	_assert_eq(gs.get_item_count("gold_ore"), 1, "Mining gold vein 3 hits grants gold_ore")

	# Baseline immediately before the click: felling/mining above may legitimately
	# complete a quest and move coins.
	var coins_before := int(gs.coins)
	woods_live.get_node("YSortRoot/WoodsMineChest").interact(woods_player)
	_assert_true(gs.is_chest_opened("woods_mine_chest"), "WoodsMineChest marked opened")
	_assert_eq(gs.coins, coins_before + 25, "Chest grants +25 coins")
	_assert_eq(gs.get_item_count("crystal_gem"), 1, "WoodsMineChest grants crystal_gem")

	# Skeleton 3-hit wooden sword sparring
	var skel := woods_live.get_node("YSortRoot/SkeletonNPC")
	skel.call("begin_sparring")
	skel.interact(woods_player)
	skel.interact(woods_player)
	skel.interact(woods_player)
	dm.force_close()
	_assert_eq(int(skel.get("sparring_hits_left")), 0, "Skeleton sparring finishes after 3 hits")
	var win_node: Dictionary = story_data_script.get_story("npc_skeleton_spar_win")
	dm._apply_node_effects(win_node)
	_assert_true(bool(gs.get_flag("won_skeleton_spar", false)), "Skeleton spar victory sets won_skeleton_spar")
	_assert_eq(gs.get_item_count("crystal_gem"), 2, "Skeleton spar grants crystal_gem")
	woods_live.queue_free()
	await process_frame

	var station_live := (load("res://scenes/world/station_path.tscn") as PackedScene).instantiate()
	root.add_child(station_live)
	var coins_dig_before := int(gs.coins)
	station_live.get_node("YSortRoot/StationDigSpot").interact(station_live.get_node("YSortRoot/Player"))
	_assert_eq(gs.get_item_count("iron_ore"), 0, "StationDigSpot plays dig animation before granting iron_ore")
	await create_timer(0.70).timeout
	_assert_eq(gs.get_item_count("iron_ore"), 1, "StationDigSpot grants iron_ore after dig animation")
	_assert_eq(gs.coins, coins_dig_before + 3, "StationDigSpot grants +3 coins after dig animation")
	station_live.queue_free()
	dm.force_close()
	await process_frame

	var lake_live := (load("res://scenes/world/mirror_lake.tscn") as PackedScene).instantiate()
	root.add_child(lake_live)
	var lake_player := lake_live.get_node("YSortRoot/Player")
	var boat := lake_live.get_node("YSortRoot/CoracleBoat")
	var fish_spot_1 := lake_live.get_node("YSortRoot/LakeFishSpot_1")
	fish_spot_1.interact(lake_player)
	await create_timer(1.6).timeout
	var minigame := lake_live.get_node_or_null("FishingMinigame")
	_assert_true(minigame != null, "Fishing minigame opens after the bobber bite")
	if minigame != null:
		minigame.call("force_resolve", true)
	await create_timer(0.25).timeout
	var total_aquatic := func() -> int:
		var s := 0
		for fid in gs.FISH_CATALOG.keys():
			s += gs.get_item_count(str(fid))
		return s
	_assert_true(total_aquatic.call() >= 1, "Fishing minigame success yields an aquatic catch")
	var catch_before_fail: int = total_aquatic.call()
	var fish_spot_2 := lake_live.get_node("YSortRoot/LakeFishSpot_2")
	fish_spot_2.interact(lake_player)
	await create_timer(1.6).timeout
	var minigame_fail := lake_live.get_node_or_null("FishingMinigame")
	if minigame_fail != null:
		minigame_fail.call("force_resolve", false)
	await create_timer(0.25).timeout
	_assert_eq(total_aquatic.call(), catch_before_fail, "Failed fishing minigame awards no item")
	boat.interact(lake_player)
	_assert_true(bool(lake_player.get("is_boating")), "CoracleBoat sets player.is_boating == true")
	boat.interact(lake_player)
	_assert_true(not bool(lake_player.get("is_boating")), "CoracleBoat disembarks sets player.is_boating == false")
	lake_live.queue_free()
	await process_frame
	# 5. Anvil crafting, cottage cooking, surplus selling, and ski slalom
	gs.add_item("wood", 2)
	gs.add_item("iron_ore", 2)
	var anvil_story: Dictionary = story_data_script.get_story("facility_anvil")
	dm.apply_choice_effects(anvil_story["choices"][0] as Dictionary)
	_assert_eq(gs.get_item_count("artisan_toolset"), 1, "Anvil crafts artisan_toolset")

	gs.add_item("egg", 1)
	gs.add_item("milk", 1)
	var stove_story: Dictionary = story_data_script.get_story("facility_stove")
	dm.apply_choice_effects(stove_story["choices"][0] as Dictionary)
	_assert_eq(gs.get_item_count("fried_egg"), 1, "Stove cooks fried_egg")

	var coins_sell_before := int(gs.coins)
	var sold_info: Dictionary = gs.sell_surplus_produce()
	_assert_true(int(sold_info.get("coins_earned", 0)) > 0 and gs.coins > coins_sell_before, "sell_surplus_produce increases coins")
	_assert_eq(gs.get_item_count("artisan_toolset"), 1, "sell_surplus_produce preserves keepsakes")

	var ski_live := (load("res://scenes/world/tiny_ski.tscn") as PackedScene).instantiate()
	root.add_child(ski_live)
	var ski_player := ski_live.get_node("YSortRoot/Player")
	var ctrl := ski_live.get_node("YSortRoot/SkiSlalomController")
	ctrl.call("start_race", ski_player)
	_assert_true(bool(ski_player.get("is_skiing")), "start_race activates player.is_skiing")
	ctrl.set("elapsed_time", 16.5)
	ctrl.set("gates_passed", 6)
	var rec_time: float = float(ctrl.call("finish_race", ski_player))
	_assert_true(rec_time <= 20.0 and gs.best_ski_time > 0.0 and gs.best_ski_time <= 20.0, "finish_race records best_ski_time <= 20.0")
	_assert_true(not bool(ski_player.get("is_skiing")), "finish_race clears player.is_skiing")
	var yeti_hub: Dictionary = story_data_script.get_story("npc_yeti_hub")
	var medal_choice: Dictionary = {}
	for ch in (yeti_hub.get("choices", []) as Array):
		if str(ch.get("next_id", "")) == "npc_yeti_medal_award":
			medal_choice = ch
			break
	_assert_true(not medal_choice.is_empty(), "Yeti unlocks alpine_ski_medal reward after <=25s run")
	var medal_node: Dictionary = story_data_script.get_story("npc_yeti_medal_award")
	dm._apply_node_effects(medal_node)
	_assert_eq(gs.get_item_count("alpine_ski_medal"), 1, "Yeti awards alpine_ski_medal")
	ski_live.queue_free()
	await process_frame

	# 6. Aseprite 4-dir outfit hot-swap (4f idle + 8f walk), HeldToolSprite, ToolBelt HUD, and BackpackModal UI
	gs.set_player_appearance("sunnyside", "longhair")
	var p_frames: SpriteFrames = helper_script.load_player_frames(gs.player_gender, gs.player_outfit_style, gs.player_hair_style)
	for d in ["down", "up", "left", "right"]:
		_assert_true(p_frames.has_animation("idle_" + d) and p_frames.has_animation("walk_" + d), "Sunnyside SpriteFrames has " + d)
		_assert_eq(p_frames.get_frame_count("walk_" + d), 8, "Sunnyside walk_" + d + " has full 8-frame stride")
	_assert_eq(dm._resolve_portrait_path("player"), "res://assets/sprites/characters/sunnyside_longhair_portrait.png", "Portrait resolves to sunnyside longhair")
	for g_id in ["boy", "girl"]:
		gs.player_gender = g_id
		for h_id in ["bowlhair", "shorthair", "mophair", "spikeyhair", "longhair"]:
			var sheet_p := "res://assets/sprites/characters/classic_%s_%s_full_sheet.png" % [g_id, h_id]
			var port_p := "res://assets/sprites/characters/classic_%s_%s_portrait.png" % [g_id, h_id]
			_assert_true(ResourceLoader.exists(sheet_p), "Classic hair full sheet exists: " + sheet_p)
			_assert_true(ResourceLoader.exists(port_p), "Classic hair portrait exists: " + port_p)
			gs.set_player_appearance("classic", h_id)
			var cf: SpriteFrames = helper_script.load_player_frames(g_id, "classic", h_id)
			_assert_true(cf != null and cf.get_frame_count("walk_down") == 8 and cf.get_frame_count("idle_down") == 4, "Classic %s %s loads 8f walk + 4f idle" % [g_id, h_id])
			_assert_eq(dm._resolve_portrait_path("player"), port_p, "Classic %s %s portrait resolves" % [g_id, h_id])
	gs.set_player_appearance("sunnyside", "longhair")

	var held_test_player := (load("res://scenes/entities/player.tscn") as PackedScene).instantiate()
	root.add_child(held_test_player)
	gs.unlock_tool("axe")
	gs.unlock_tool("pickaxe")
	gs.set_active_tool("axe")
	var held_spr := held_test_player.get_node_or_null("HeldToolSprite") as Sprite2D
	_assert_true(held_spr != null and held_spr.visible and held_spr.texture != null, "HeldToolSprite displays equipped axe in hand")
	held_test_player.play_tool_action("pickaxe")
	_assert_eq(gs.active_tool, "pickaxe", "play_tool_action updates active_tool & HeldToolSprite")
	held_test_player.free()

	var hud := (load("res://scenes/ui/hud.tscn") as PackedScene).instantiate()
	root.add_child(hud)
	var tool_belt := hud.get_node_or_null("Root/ActionRow/ToolBelt")
	_assert_true(tool_belt != null and tool_belt.get_child_count() == 8, "HUD ToolBelt mounts 8 tool slots")
	_assert_true(hud.get_node_or_null("Root/TopLeftCard/Margin/VBox/StatsRow/CoinLabel") != null, "HUD has CoinLabel")
	hud.free()

	var bp := (load("res://scenes/ui/backpack_modal.tscn") as PackedScene).instantiate()
	root.add_child(bp)
	var bp_actions := bp.get_node_or_null("Root/CenterPanel/Margin/VBox/ActionRow/EatButton")
	_assert_true(bp_actions != null, "Backpack modal has eat action")
	_assert_true(bp.get_node_or_null("Root/CenterPanel/Margin/VBox/ActionRow/PlaceButton") != null, "Backpack modal has place-machine action")
	_assert_true(bp.get_node_or_null("Root/CenterPanel/Margin/VBox/FilterRow/OwnedButton") != null, "Backpack modal has inventory filters")
	_assert_true(bp.get_node_or_null("Root/CenterPanel/Margin/VBox/FilterRow/ShipAllButton") != null, "Backpack modal has ship-all action")
	var bp_hotbar := bp.get_node_or_null("Root/CenterPanel/Margin/VBox/HotbarBoard/HotbarRow")
	_assert_true(bp_hotbar != null and bp_hotbar.get_child_count() == 5, "Backpack hotbar has 4 slots plus title")
	_assert_true(bp.get_node_or_null("Root/CenterPanel/Margin/VBox/HotbarBoard/HotbarRow/HotbarSlot_0") != null, "Backpack hotbar builds slot 0")
	var bp_skills := bp.get_node_or_null("Root/CenterPanel/Margin/VBox/SkillsBoard/SkillsLabel") as Label
	_assert_true(bp_skills != null and "耕种" in bp_skills.text, "Backpack modal shows skill levels")
	var bp_friends := bp.get_node_or_null("Root/CenterPanel/Margin/VBox/SkillsBoard/FriendshipLabel") as Label
	_assert_true(bp_friends != null and "铁匠" in bp_friends.text, "Backpack modal shows friendship hearts")
	var bp_grid := bp.get_node_or_null("Root/CenterPanel/Margin/VBox/GridBoard/Scroll/ItemGrid")
	var bp_outfit := bp.get_node_or_null("Root/CenterPanel/Margin/VBox/OutfitBoard/OutfitBar")
	_assert_eq(bp_grid.get_child_count(), gs.DEFAULT_INVENTORY.size(), "BackpackModal grid lists every inventory item")
	_assert_true(bp_outfit.get_node_or_null("ClassicOutfitButton") != null and bp_outfit.get_node_or_null("HairButton_longhair") != null, "BackpackModal has outfit & 6 hair buttons")
	bp.free()

	# 7. Save v3 roundtrip
	gs.unlock_tool("pickaxe")
	gs.set_active_tool("pickaxe")
	gs.set_gather_cooldown("woods_ore_gold", 28.5)
	gs.current_scene_id = "windmill_market"
	gs.add_item("radish_seed", 1)
	gs.plant_crop("market_plot_radish", "radish")
	gs.water_crop("market_plot_radish")
	var saved_coins := int(gs.coins)
	var saved_ski := float(gs.best_ski_time)
	_assert_true(sm.save_game(Vector2(180, 210), TEST_SAVE_PATH), "Save v3 succeeds")
	gs.reset_new_game("临时", "boy", "spring")
	var v3_res: Dictionary = sm.load_game(TEST_SAVE_PATH)
	_assert_true(bool(v3_res.get("ok", false)), "Load v3 succeeds")
	_assert_eq(gs.coins, saved_coins, "Save v3 restores coins")
	_assert_eq(gs.active_tool, "pickaxe", "Save v3 restores active_tool")
	_assert_eq(gs.player_outfit_style, "sunnyside", "Save v3 restores outfit style")
	_assert_eq(gs.player_hair_style, "longhair", "Save v3 restores hair style")
	_assert_true(gs.is_chest_opened("woods_mine_chest"), "Save v3 restores opened_chests")
	_assert_true(gs.get_gather_cooldown("woods_ore_gold") > 20.0, "Save v3 restores gather_cooldowns")
	_assert_true(is_equal_approx(gs.best_ski_time, saved_ski), "Save v3 restores best_ski_time")
	_assert_eq(str(gs.get_farm_plot("market_plot_radish").get("crop", "")), "radish", "Save v3 restores market_plot_radish")


func _test_calendar_snow_and_ecology() -> void:
	# 1. Calendar date progression & sleep_to_next_day()
	gs.reset_new_game("小晴", "girl", "spring", "sunny")
	_assert_eq(gs.current_year, 1, "Initial year is 1")
	_assert_eq(gs.current_day, 1, "Initial day is 1")
	_assert_eq(gs.get_date_text(), "第 1 年 · 春季 1 日", "Initial date text matches")

	gs.advance_day(28, false)
	_assert_eq(gs.current_season, "summer", "advance_day(28) enters summer")
	_assert_eq(gs.current_day, 1, "advance_day(28) resets day to 1")
	_assert_eq(gs.current_year, 1, "advance_day(28) keeps year 1")

	gs.set_season("winter", false)
	gs.current_day = 1
	gs.advance_day(28, false)
	_assert_eq(gs.current_season, "spring", "Winter day 1 + 28 wraps to spring")
	_assert_eq(gs.current_day, 1, "Year wrap sets day to 1")
	_assert_eq(gs.current_year, 2, "Winter -> spring increments year to 2")

	# Bed sleep_to_next_day advances watered crop & clears cooldowns
	gs.current_scene_id = "cottage_yard"
	gs.add_item("carrot_seed", 1)
	_assert_true(gs.plant_crop("yard_plot_carrot", "carrot"), "Plant carrot before sleeping")
	_assert_true(gs.water_crop("yard_plot_carrot"), "Water carrot before sleeping")
	gs.set_gather_cooldown("station_spruce_1", 30.0)
	var day_before_sleep := int(gs.current_day)
	gs.sleep_to_next_day()
	_assert_eq(gs.current_day, day_before_sleep + 1, "sleep_to_next_day advances day by 1")
	_assert_eq(int(gs.get_farm_plot("yard_plot_carrot").get("stage", 0)), 1, "sleep_to_next_day advances watered crop by 1 stage")
	_assert_eq(gs.get_gather_cooldown("station_spruce_1"), 0.0, "sleep_to_next_day clears gather cooldowns")
	_assert_eq(gs.clock_minutes, gs.CLOCK_START_MINUTES, "sleep_to_next_day resets clock to 6:00")
	_assert_true(is_equal_approx(gs.energy, gs.max_energy), "sleep_to_next_day fully restores energy")

	# 1b. Stardew clock, pass-out, stamina and shipping
	gs.reset_new_game("小晴", "girl", "spring", "sunny")
	_assert_eq(gs.get_clock_text(), "06:00", "New game clock starts at 06:00")
	_assert_eq(gs.get_clock_phase_text(), "清晨", "6:00 reports 清晨")
	gs.tick_clock(gs.REAL_SECONDS_PER_CLOCK_TICK)
	_assert_eq(gs.clock_minutes, gs.CLOCK_START_MINUTES + 10, "Clock advances 10 in-game minutes per tick")
	gs.set_clock(25 * 60 + 50)
	gs.coins = 200
	gs.tick_clock(gs.REAL_SECONDS_PER_CLOCK_TICK)
	_assert_eq(gs.current_day, 2, "Reaching 2:00 AM passes out into next day")
	_assert_eq(gs.clock_minutes, gs.CLOCK_START_MINUTES, "Pass-out wakes at 6:00")
	_assert_eq(gs.coins, 180, "Pass-out costs 10% gold")
	_assert_eq(gs.times_passed_out, 1, "Pass-out counter increments")

	gs.reset_new_game("小晴", "girl", "spring", "sunny")
	_assert_true(is_equal_approx(gs.energy, 270.0), "Starting energy is 270")
	_assert_true(gs.spend_energy(2.0), "Spending 2 energy succeeds")
	_assert_true(is_equal_approx(gs.energy, 268.0), "Energy decrements to 268")
	_assert_true(gs.spend_energy(1000.0), "Large spend clamps to zero")
	_assert_true(is_equal_approx(gs.energy, 0.0), "Energy floors at 0")
	_assert_true(not gs.spend_energy(2.0), "Cannot spend energy at 0")
	gs.restore_energy(60.0)
	_assert_true(is_equal_approx(gs.energy, 60.0), "Restoring energy works")
	gs.add_item("fried_egg", 1)
	gs.energy = 100.0
	var eaten: Dictionary = gs.eat_best_food()
	_assert_eq(str(eaten.get("item", "")), "fried_egg", "eat_best_food picks fried_egg")
	_assert_eq(gs.get_item_count("fried_egg"), 0, "Eating consumes the food item")
	_assert_true(is_equal_approx(gs.energy, 160.0), "Fried egg restores 60 energy")

	gs.add_item("carrot", 2)
	gs.add_item("wood", 3)
	var shipped_moved: int = gs.ship_all_sellable()
	_assert_eq(shipped_moved, 5, "ship_all_sellable moves 5 sellable items")
	_assert_eq(gs.get_shipping_pending_count(), 5, "Shipping bin holds 5 pending items")
	var expected_ship := 2 * int(gs.ITEM_SELL_PRICES["carrot"]) + 3 * int(gs.ITEM_SELL_PRICES["wood"])
	_assert_eq(gs.get_shipping_pending_value(), expected_ship, "Pending shipping value matches 2 carrots + 3 wood (%d gold)" % expected_ship)
	var coins_before_ship := int(gs.coins)
	gs.sleep_to_next_day()
	var ship_report: Dictionary = gs.last_shipping_report
	_assert_eq(int(ship_report.get("total", 0)), expected_ship, "Sleep shipping report totals %d gold" % expected_ship)
	_assert_eq(gs.coins, coins_before_ship + expected_ship, "Shipping pays out on sleep")
	_assert_eq(gs.get_shipping_pending_count(), 0, "Shipping bin clears after payout")

	# Save v4 year & day persistence
	gs.current_year = 3
	gs.current_day = 12
	_assert_true(sm.save_game(Vector2(140, 160), TEST_SAVE_PATH), "Save v4 succeeds")
	gs.reset_new_game("临时", "boy", "spring", "sunny")
	var v4_load: Dictionary = sm.load_game(TEST_SAVE_PATH)
	_assert_true(bool(v4_load.get("ok", false)), "Load v4 succeeds")
	_assert_eq(gs.current_year, 3, "Save v4 restores current_year")
	_assert_eq(gs.current_day, 12, "Save v4 restores current_day")

	# 2. Light snow & heavy snow in any season (e.g. spring)
	gs.reset_new_game("小晴", "girl", "spring", "sunny")
	var yard := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard)
	var wfx := yard.get_node_or_null("SeasonalWeatherFX")
	var ground_ci := yard.get_node_or_null("GroundLayer") as CanvasItem
	var smat := ground_ci.material as ShaderMaterial if ground_ci != null else null

	yard.set_weather_immediate("light_snow")
	_assert_true(is_equal_approx(float(wfx.get("_snow_weather")), 0.48), "light_snow sets SeasonalWeatherFX _snow_weather == 0.48")
	_assert_true(smat != null and float(smat.get_shader_parameter("snow_frost")) > 0.4, "light_snow sets shader snow_frost > 0.4")
	var winter_p := am.get_node_or_null("AmbientWinter") as AudioStreamPlayer
	_assert_true(winter_p != null and winter_p.playing, "AmbientWinter plays during light_snow")

	yard.set_weather_immediate("heavy_snow")
	_assert_true(is_equal_approx(float(wfx.get("_snow_weather")), 1.0), "heavy_snow sets SeasonalWeatherFX _snow_weather == 1.0")
	_assert_true(smat != null and float(smat.get_shader_parameter("snow_frost")) > 0.9, "heavy_snow sets shader snow_frost > 0.9")
	yard.queue_free()
	await process_frame

	# 3. 7 tree variants, boulders & brambles across all 7 outdoor maps
	# 3. Tall trees, 5 new AI tree sprites + 7 VFX sprites, boulders & brambles across all 7 outdoor maps
	for tall_id in ["tall_pine", "tall_oak", "tall_cypress", "tall_broadleaf", "tall_cherry"]:
		var tt := load("res://assets/sprites/props/tall/%s.png" % tall_id) as Texture2D
		_assert_true(tt != null and tt.get_height() >= 176, "Tall tree sprite loads >=176px: " + tall_id)
	for vfx_id in ["branch_twig", "leaf_cluster", "wood_chip", "log_piece", "stone_chip", "dirt_clod", "bobber_float"]:
		var vt := load("res://assets/sprites/vfx/tools/%s.png" % vfx_id) as Texture2D
		_assert_true(vt != null, "Tool VFX sprite loads: " + vfx_id)

	var outdoor_maps := [
		"station_path", "stream_valley", "cottage_yard",
		"whispering_woods", "starlight_hill", "mirror_lake", "windmill_market",
	]
	var total_trees := 0
	var total_boulders := 0
	var total_brambles := 0
	var seen_tree_variants: Dictionary = {}
	var seen_canopies: Dictionary = {}
	var min_tree_visual_h := 9999.0
	for sid in outdoor_maps:
		var sc := (load("res://scenes/world/%s.tscn" % sid) as PackedScene).instantiate()
		var ysort := sc.get_node_or_null("YSortRoot")
		if ysort != null:
			for child in ysort.get_children():
				var k := str(child.get("kind")) if child.get("kind") != null else ""
				if k == "tree":
					total_trees += 1
					var tv_name := str(child.get("variant"))
					seen_tree_variants[tv_name] = true
					var cs: Vector2 = child.get("custom_scale")
					var tex_h := 32.0
					if tv_name == "tall_pine":
						tex_h = 192.0
					elif tv_name in ["tall_oak", "tall_cypress", "tall_broadleaf", "tall_cherry"]:
						tex_h = 176.0
					elif tv_name in ["oak_tree", "cherry_tree"]:
						tex_h = 128.0
					elif tv_name == "tree_02":
						tex_h = 43.0
					elif tv_name == "tree_01":
						tex_h = 34.0
					elif tv_name == "forest_oak":
						tex_h = 33.0
					var style := str(child.get("canopy_style"))
					seen_canopies[style] = true
					var h := float(child.get("canopy_height"))
					min_tree_visual_h = minf(min_tree_visual_h, h if h > 0 else tex_h * cs.y)
					if style != "auto":
						_assert_true(child.call("_canopy_region",style).has_area(), sid+" valid tree region "+style)
				elif k == "boulder":
					total_boulders += 1
				elif k == "bramble":
					total_brambles += 1
		sc.free()
	_assert_true(total_trees >= 35, "Outdoor maps contain >=35 choppable trees (found=%d)" % total_trees)
	_assert_true(seen_canopies.size() >= 14, "Outdoor maps use at least fourteen distinct canopy silhouettes")
	_assert_true(min_tree_visual_h >= 68.0, "Every tree visual height >= 68px (min=%.1f)" % min_tree_visual_h)
	_assert_true(total_boulders >= 20, "Outdoor maps contain >=20 smashable boulders (found=%d)" % total_boulders)
	_assert_true(total_brambles >= 10, "Outdoor maps contain >=10 slashable brambles (found=%d)" % total_brambles)
	for tv in ["tall_pine", "tall_oak", "tall_cypress", "tall_broadleaf", "tall_cherry", "tree_01", "tree_02", "tree_spruce", "tree_sapling", "forest_oak", "oak_tree", "cherry_tree"]:
		_assert_true(seen_tree_variants.has(tv), "World maps include choppable tree variant: " + tv)

	# 4. Large centered HUD ToolBelt, DateLabel, ActiveToolBanner (with tool desc) & direct tool swing
	gs.reset_new_game("小晴", "girl", "spring", "sunny")
	for tid in gs.TOOL_ORDER:
		var t_meta: Dictionary = gs.TOOL_META.get(tid, {})
		_assert_true(not str(t_meta.get("desc", "")).is_empty(), "TOOL_META has desc for: " + tid)
	var hud := (load("res://scenes/ui/hud.tscn") as PackedScene).instantiate()
	root.add_child(hud)
	var date_lbl := hud.get_node_or_null("Root/TopLeftCard/Margin/VBox/DateLabel") as Label
	var banner_lbl := hud.get_node_or_null("Root/ActiveToolBanner/ActiveToolLabel") as Label
	var belt := hud.get_node_or_null("Root/ActionRow/ToolBelt")
	_assert_true(date_lbl != null and "第 1 年" in date_lbl.text, "HUD DateLabel displays year/season/day")
	_assert_true(banner_lbl != null and "播种袋" in banner_lbl.text and "对空苗床播撒对应种子" in banner_lbl.text, "HUD ActiveToolLabel shows tool name and desc")
	_assert_true(belt != null and belt.get_child_count() == 8, "HUD ToolBelt has 8 slots")
	var clock_lbl := hud.get_node_or_null("Root/ClockPanel/MainRow/RightCol/ClockTimeSlot/ClockTimeLabel") as Label
	var clock_day_lbl := hud.get_node_or_null("Root/ClockPanel/MainRow/RightCol/TopStatusRow/ClockDayLabel") as Label
	var luck_icon_node := hud.get_node_or_null("Root/ClockPanel/MainRow/RightCol/TopStatusRow/LuckIcon") as Control
	var quest_lbl := hud.get_node_or_null("Root/TopLeftCard/Margin/VBox/QuestLabel") as Label
	_assert_true(quest_lbl != null and "委托" in quest_lbl.text, "HUD shows the active quest hint")
	var energy_lbl := hud.get_node_or_null("Root/VitalityDock/EnergyPanel/EnergyLabel") as Label
	var energy_bar := hud.get_node_or_null("Root/VitalityDock/EnergyPanel/EnergyBar") as Control
	_assert_true(clock_lbl != null and "06:00" in clock_lbl.text, "HUD clock shows 06:00")
	_assert_true(clock_day_lbl != null and "周一" in clock_day_lbl.text, "HUD clock shows weekday")
	_assert_true(luck_icon_node != null and "运气" in luck_icon_node.tooltip_text, "HUD luck icon tooltip shows daily luck")
	_assert_true(energy_lbl != null and "270" in energy_lbl.text, "HUD energy label shows 270")
	_assert_true(energy_bar != null and bool(energy_bar.get("vertical")) and is_equal_approx(float(energy_bar.get("max_value")), 270.0), "HUD energy bar is vertical with max 270")
	var hunger_bar := hud.get_node_or_null("Root/VitalityDock/FullnessPanel/FullnessBar") as Control
	_assert_true(hunger_bar != null and is_equal_approx(float(hunger_bar.get("max_value")),100.0), "HUD fullness has max 100")
	var health_lbl := hud.get_node_or_null("Root/VitalityDock/HealthPanel/HealthLabel") as Label
	var health_bar_node := hud.get_node_or_null("Root/VitalityDock/HealthPanel/HealthBar") as Control
	var hud_hotbar := hud.get_node_or_null("Root/ActionRow/HotbarRow")
	_assert_true(hud_hotbar != null and hud_hotbar.get_child_count() == 4, "HUD hotbar has 4 slots")
	_assert_true(hud.get_node_or_null("Root/ActionRow/HotbarRow/HotbarSlot_0") != null, "HUD hotbar builds slot 0")
	_assert_true(health_lbl != null and "100" in health_lbl.text, "HUD health label shows 100")
	_assert_true(health_bar_node != null and bool(health_bar_node.get("vertical")) and is_equal_approx(float(health_bar_node.get("max_value")), 100.0), "HUD health bar is vertical with max 100")
	var clock_bar_node := hud.get_node_or_null("Root/ClockPanel/MainRow/ClockBar") as Control
	_assert_true(clock_bar_node != null and is_equal_approx(float(clock_bar_node.get("ratio")), 0.0), "HUD clock dial starts at ratio 0.0 at 06:00")
	var summary_scene := load("res://scenes/ui/day_summary.tscn") as PackedScene
	_assert_true(summary_scene != null, "Day summary scene loads")
	var summary := summary_scene.instantiate()
	_assert_true(summary.get_node_or_null("Root/Panel/Margin/VBox/ItemsLabel") != null, "Day summary has item list")
	_assert_true(summary.get_node_or_null("Root/Panel/Margin/VBox/ContinueButton") != null, "Day summary has continue button")
	summary.free()

	# 4a-2. Skill XP curve, energy discount, quality harvest and persistence
	gs.reset_new_game("技能测试", "boy", "spring", "sunny")
	_assert_eq(gs.get_skill_level("farming"), 0, "Farming starts at level 0")
	_assert_true(is_equal_approx(gs.get_tool_energy_cost("water"), 2.0), "Watering costs 2.0 at level 0")
	gs.add_skill_xp("farming", 100)
	_assert_eq(gs.get_skill_level("farming"), 1, "100 farming XP reaches level 1")
	_assert_true(is_equal_approx(gs.get_tool_energy_cost("water"), 1.9), "Farming level 1 discounts watering to 1.9")
	gs.add_skill_xp("farming", 280)
	_assert_eq(gs.get_skill_level("farming"), 2, "380 total farming XP reaches level 2")
	_assert_true("耕种" in gs.get_skill_progress_text("farming"), "Skill progress text names the skill")
	_assert_true(sm.save_game(Vector2(100, 100), TEST_SAVE_PATH), "Save with skills succeeds")
	gs.skills["farming"] = 0
	_assert_true(bool(sm.load_game(TEST_SAVE_PATH).get("ok", false)), "Load with skills succeeds")
	_assert_eq(gs.get_skill_level("farming"), 2, "Save restores farming skill level")
	_assert_eq(gs.get_skill_xp("farming"), 380, "Save restores farming XP")
	# Quality harvest keeps one produce but can add bonus coins.
	gs.skills["farming"] = 15000
	gs.current_scene_id = "cottage_yard"
	gs.add_item("carrot_seed", 1)
	gs.plant_crop("yard_plot_carrot", "carrot")
	gs.water_crop("yard_plot_carrot")
	_grow_to_maturity(gs, "yard_plot_carrot")
	var coins_before_quality := int(gs.coins)
	gs.harvest_crop("yard_plot_carrot")
	_assert_eq(gs.get_item_count("carrot"), 1, "Quality harvest still yields exactly one produce")
	_assert_true(gs.coins >= coins_before_quality, "Quality harvest can add bonus coins")

	# Hotbar assignment, use, swapping and persistence.
	_assert_eq(gs.hotbar_ids.size(), 4, "Hotbar starts with 4 slots")
	gs.add_item("fried_egg", 1)
	gs.energy = 100.0
	gs.set_hotbar_slot(0, "fried_egg")
	_assert_true(gs.use_hotbar_slot(0), "Using a food hotbar slot succeeds")
	_assert_true(is_equal_approx(gs.energy, 160.0), "Hotbar food restores energy")
	gs.set_hotbar_slot(0, "carrot_seed")
	_assert_true(gs.use_hotbar_slot(0), "Using a seed hotbar slot succeeds")
	_assert_eq(gs.active_tool, "seed", "Seed hotbar selects the seed tool")
	var order_before_swap := str(gs.inventory_order[0])
	var order_second := str(gs.inventory_order[1])
	gs.swap_inventory_order(0, 1)
	_assert_eq(str(gs.inventory_order[0]), order_second, "Inventory order swaps for drag/drop")
	_assert_eq(str(gs.inventory_order[1]), order_before_swap, "Inventory swap keeps both ids")
	gs.set_hotbar_slot(1, "carrot")
	gs.swap_hotbar_slots(0, 1)
	_assert_eq(gs.get_hotbar_id(0), "carrot", "Hotbar slots swap for drag/drop")
	var hotbar_save := "user://verify_hotbar_save.json"
	_assert_true(sm.save_game(Vector2(100, 100), hotbar_save), "Save with hotbar succeeds")
	gs.hotbar_ids.clear()
	_assert_true(bool(sm.load_game(hotbar_save).get("ok", false)), "Load with hotbar succeeds")
	_assert_eq(gs.hotbar_ids.size(), 4, "Save restores 4 hotbar slots")
	_assert_eq(gs.get_hotbar_id(0), "carrot", "Save restores hotbar assignment")
	if FileAccess.file_exists(hotbar_save):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(hotbar_save))

	# 4a-7. Crafting, placeable machines, artisan processing and sprinklers
	gs.reset_new_game("工坊测试", "boy", "spring", "sunny")
	gs.add_item("rock", 20)
	gs.add_item("wood", 5)
	_assert_true(gs.can_craft_recipe("furnace"), "Furnace recipe is craftable with stone and wood")
	_assert_true(gs.craft_item("furnace"), "Crafting a furnace succeeds")
	_assert_eq(gs.get_item_count("furnace"), 1, "Crafted furnace enters inventory")
	_assert_eq(gs.get_item_count("rock"), 0, "Crafting consumes stone")
	var furnace_uid: String = gs.place_machine("furnace", "cottage_yard", Vector2(120, 120))
	_assert_true(not furnace_uid.is_empty(), "Furnace can be placed as a machine record")
	_assert_eq(gs.placed_machines.size(), 1, "Placed machine is recorded")
	gs.add_item("iron_ore", 5)
	gs.add_item("wood", 1)
	var furnace_start: Dictionary = gs.start_machine(furnace_uid)
	_assert_true(bool(furnace_start.get("ok", false)), "Furnace starts with iron ore and wood")
	_assert_true(bool(gs.get_machine(furnace_uid).get("working", false)), "Furnace enters working state")
	gs.sleep_to_next_day()
	var furnace_record: Dictionary = gs.get_machine(furnace_uid)
	_assert_true(not bool(furnace_record.get("working", true)), "Furnace finishes after one day")
	_assert_eq(str(furnace_record.get("output", "")), "iron_bar", "Furnace output is an iron bar")
	var furnace_display := (load("res://scenes/entities/machine_node.tscn") as PackedScene).instantiate()
	furnace_display.set("uid", furnace_uid)
	furnace_display.position = Vector2(160, 160)
	root.add_child(furnace_display)
	await process_frame
	var ready_icon := furnace_display.get_node_or_null("ReadyIcon") as Sprite2D
	_assert_true(ready_icon != null and ready_icon.visible and ready_icon.texture != null, "Ready machine shows a floating output icon")
	furnace_display.queue_free()
	await process_frame
	var collect_result: Dictionary = gs.collect_machine(furnace_uid)
	_assert_true(bool(collect_result.get("ok", false)), "Furnace output can be collected")
	_assert_eq(gs.get_item_count("iron_bar"), 1, "Collecting furnace adds iron bar")
	_assert_eq(str(gs.get_machine(furnace_uid).get("output", "")), "", "Collecting clears furnace output")

	# Keg crop -> wine over three days.
	gs.add_item("wood", 30)
	gs.add_item("iron_ore", 5)
	gs.craft_item("keg")
	var keg_uid: String = gs.place_machine("keg", "cottage_yard", Vector2(150, 120))
	gs.add_item("carrot", 1)
	var keg_start: Dictionary = gs.start_machine(keg_uid)
	_assert_true(bool(keg_start.get("ok", false)), "Keg accepts a crop")
	gs.sleep_to_next_day()
	gs.sleep_to_next_day()
	gs.sleep_to_next_day()
	var keg_record: Dictionary = gs.get_machine(keg_uid)
	_assert_true(not bool(keg_record.get("working", true)), "Keg finishes after three days")
	_assert_eq(str(keg_record.get("output", "")), "wine", "Keg outputs wine")
	gs.collect_machine(keg_uid)
	_assert_eq(gs.get_item_count("wine"), 1, "Collecting keg adds wine")

	# Sprinkler waters a nearby unwatered plot on day start.
	gs.reset_new_game("洒水器测试", "girl", "spring", "sunny")
	gs.add_item("carrot_seed", 1)
	gs.plant_crop("yard_plot_carrot", "carrot")
	_assert_true(not bool(gs.get_farm_plot("yard_plot_carrot").get("watered", true)), "Plot starts unwatered")
	var yard_live := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard_live)
	await process_frame
	var plot_node := yard_live.get_node("YSortRoot/FarmPlotCarrot") as Node2D
	var sprinkler_uid: String = gs.place_machine("sprinkler", "cottage_yard", plot_node.global_position + Vector2(12, 0))
	var sprinkler_scene := load("res://scenes/entities/machine_node.tscn") as PackedScene
	var sprinkler_node := sprinkler_scene.instantiate()
	sprinkler_node.set("uid", sprinkler_uid)
	sprinkler_node.position = plot_node.global_position + Vector2(12, 0)
	yard_live.get_node("YSortRoot").add_child(sprinkler_node)
	await process_frame
	sprinkler_node.call("_water_nearby_plots")
	_assert_true(bool(gs.get_farm_plot("yard_plot_carrot").get("watered", false)), "Sprinkler waters the nearby plot")
	yard_live.queue_free()
	await process_frame

	# Placement from a world map consumes the item and spawns a node.
	gs.reset_new_game("放置测试", "boy", "spring", "sunny")
	gs.add_item("furnace", 1)
	var yard_place := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard_place)
	await process_frame
	var placed_ok: bool = bool(yard_place.call("place_machine_near_player", "furnace"))
	_assert_true(placed_ok, "World places a machine near the player on clear ground")
	_assert_eq(gs.get_item_count("furnace"), 0, "Placing a machine consumes the item")
	_assert_true(yard_place.get_node_or_null("YSortRoot/Machine_machine_1") != null, "Placed machine spawns in the world")
	var machine_save := "user://verify_machine_save.json"
	_assert_true(sm.save_game(Vector2(120, 120), machine_save), "Save with machines succeeds")
	gs.placed_machines.clear()
	_assert_true(bool(sm.load_game(machine_save).get("ok", false)), "Load with machines succeeds")
	_assert_eq(gs.placed_machines.size(), 1, "Save restores placed machines")
	if FileAccess.file_exists(machine_save):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(machine_save))
	yard_place.queue_free()
	await process_frame

	var craft_scene := load("res://scenes/ui/crafting_menu.tscn") as PackedScene
	_assert_true(craft_scene != null, "Crafting menu scene loads")
	var craft_ui := craft_scene.instantiate()
	root.add_child(craft_ui)
	_assert_true(craft_ui.get_node_or_null("Root/Panel/Margin/VBox/Scroll/Rows") != null, "Crafting menu has recipe rows")
	craft_ui.free()

	# Crafting/cooking overlays: one gesture = one recipe, and no frozen world.
	gs.reset_new_game("工坊界面测试", "boy", "spring", "sunny")
	gs.add_item("rock", 60)
	gs.add_item("wood", 15)
	var craft_ui2 := (load("res://scenes/ui/crafting_menu.tscn") as PackedScene).instantiate()
	root.add_child(craft_ui2)
	craft_ui2.call("open_shop")
	_assert_true(paused, "Crafting menu pauses the world")
	var craft_row := -1
	for i in range(gs.CRAFT_RECIPES.size()):
		if str((gs.CRAFT_RECIPES[i] as Dictionary).get("id", "")) == "furnace":
			craft_row = i
	_assert_true(craft_row >= 0, "CRAFT_RECIPES contains furnace")
	var craft_box: Node = craft_ui2.get_node("Root/Panel/Margin/VBox/Scroll/Rows").get_child(craft_row).get_child(0)
	var craft_button := craft_box.get_child(craft_box.get_child_count() - 1) as Button
	craft_button.pressed.emit()
	craft_button.pressed.emit()
	await process_frame
	_assert_eq(gs.get_item_count("furnace"), 1, "A double click crafts exactly one furnace")
	_assert_eq(gs.get_item_count("rock"), 40, "A double click spends the furnace cost once")
	var stacked := (load("res://scenes/ui/crafting_menu.tscn") as PackedScene).instantiate()
	root.add_child(stacked)
	stacked.call("open_shop")
	await process_frame
	_assert_true(not is_instance_valid(stacked), "A second crafting menu refuses to stack")
	craft_ui2.queue_free()
	await process_frame
	_assert_true(not paused, "Destroying the crafting menu restores the clock")

	gs.add_item("egg", 2)
	gs.add_item("milk", 2)
	var pot_ui := (load("res://scenes/ui/cooking_pot.tscn") as PackedScene).instantiate()
	root.add_child(pot_ui)
	pot_ui.call("open_shop")
	var cook_row := -1
	for i in range(gs.COOK_RECIPES.size()):
		if str((gs.COOK_RECIPES[i] as Dictionary).get("id", "")) == "fried_egg":
			cook_row = i
	_assert_true(cook_row >= 0, "COOK_RECIPES contains fried_egg")
	var cook_box: Node = pot_ui.get_node("Root/Panel/Margin/VBox/Scroll/Rows").get_child(cook_row).get_child(0)
	var cook_button := cook_box.get_child(cook_box.get_child_count() - 1) as Button
	cook_button.pressed.emit()
	cook_button.pressed.emit()
	await process_frame
	_assert_eq(gs.get_item_count("fried_egg"), 1, "A double click cooks exactly one dish")
	_assert_eq(gs.get_item_count("egg"), 1, "A double click spends one egg")
	pot_ui.queue_free()
	await process_frame
	_assert_true(not paused, "Destroying the cooking pot restores the clock")
	var machine_scene_check := load("res://scenes/entities/machine_node.tscn") as PackedScene
	_assert_true(machine_scene_check != null, "Machine node scene loads")
	gs.reset_new_game("背包放置测试", "boy", "spring", "sunny")
	gs.add_item("furnace", 1)
	var yard_bp := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard_bp)
	await process_frame
	var bp_place := (load("res://scenes/ui/backpack_modal.tscn") as PackedScene).instantiate()
	root.add_child(bp_place)
	bp_place.bind_player(yard_bp.get_node("YSortRoot/Player"))
	bp_place.open_modal()
	bp_place.call("_on_slot_selected", "furnace", true)
	bp_place.call("_on_place_selected")
	await process_frame
	_assert_eq(gs.get_item_count("furnace"), 0, "Backpack place action consumes the machine item")
	_assert_true(gs.placed_machines.size() >= 1, "Backpack place action records a machine")
	_assert_true(not paused, "Placing from backpack closes the paused modal")
	bp_place.queue_free()
	yard_bp.queue_free()
	await process_frame
	gs.add_item("kale_seed", 1)
	gs.current_season = "summer"
	gs.plant_crop("yard_plot_kale", "kale")
	gs.water_crop("yard_plot_kale")
	_grow_to_maturity(gs, "yard_plot_kale")
	_assert_true(gs.harvest_crop("yard_plot_kale"), "Kale can be harvested")
	_assert_true(not gs.get_farm_plot("yard_plot_kale").is_empty(), "Regrow crop stays in the plot after harvest")
	_assert_eq(int(gs.get_farm_plot("yard_plot_kale").get("stage", 0)), 3, "Regrow crop rewinds to stage 3")
	gs.current_season = "spring"
	gs.add_item("fried_egg", 1)
	gs.energy = 100.0
	var eat_gain: float = gs.eat_item("fried_egg")
	_assert_true(is_equal_approx(eat_gain, 60.0), "eat_item restores 60 energy for fried egg")
	_assert_eq(gs.get_item_count("fried_egg"), 0, "eat_item consumes the item")
	gs.add_item("carrot", 2)
	var carrots_before_ship: int = gs.get_item_count("carrot")
	var shipped_one: int = gs.ship_item("carrot", 1)
	_assert_eq(shipped_one, 1, "ship_item moves one carrot")
	_assert_eq(gs.get_item_count("carrot"), carrots_before_ship - 1, "ship_item leaves the rest in the bag")
	_assert_eq(gs.get_shipping_pending_count(), 1, "ship_item adds to the pending bin")

	# 4a-5. Community Center bundles
	gs.reset_new_game("社区测试", "girl", "spring", "sunny")
	gs.add_item("carrot", 1)
	gs.add_item("cabbage", 1)
	gs.add_item("cauliflower", 1)
	gs.add_item("parsnip", 1)
	_assert_true(gs.is_bundle_ready("spring_crops"), "Spring crop bundle is ready with four crops")
	var bundle_coins_before := int(gs.coins)
	_assert_true(gs.submit_bundle("spring_crops"), "Submitting the spring bundle succeeds")
	_assert_true(gs.is_bundle_completed("spring_crops"), "Spring bundle is marked completed")
	_assert_eq(gs.coins, bundle_coins_before + 300, "Spring bundle pays 300 gold")
	_assert_eq(gs.get_item_count("carrot"), 0, "Bundle consumes required crops")
	_assert_true(not gs.submit_bundle("spring_crops"), "Completed bundle cannot be submitted twice")




	_assert_true(sm.save_game(Vector2(120, 120), TEST_SAVE_PATH), "Save with bundles succeeds")
	gs.bundles_completed.clear()
	_assert_true(bool(sm.load_game(TEST_SAVE_PATH).get("ok", false)), "Load with bundles succeeds")
	_assert_true(gs.is_bundle_completed("spring_crops"), "Save restores completed bundles")

	# 4a-5b. Seasonal festivals
	gs.reset_new_game("祭典测试", "girl", "spring", "sunny")
	gs.current_day = 13
	_assert_true(gs.is_festival_today(), "Spring 13 is the flower festival")
	_assert_true("花祭" in gs.get_festival_hint(), "Festival hint names the flower festival")
	var festival_gift: Dictionary = gs.claim_festival_gift()
	_assert_true(bool(festival_gift.get("ok", false)), "Festival gift can be claimed")
	_assert_eq(gs.get_item_count("floral_tea"), 1, "Flower festival grants floral tea")
	_assert_true(not bool(gs.claim_festival_gift().get("ok", false)), "Festival gift is once per festival day")
	gs.current_day = 14
	_assert_true(not gs.is_festival_today(), "Non-festival day has no festival")
	_assert_true(sm.save_game(Vector2(120, 120), TEST_SAVE_PATH), "Save with festival claims succeeds")
	var festival_save := TEST_SAVE_PATH
	gs.festival_claims.clear()
	_assert_true(bool(sm.load_game(festival_save).get("ok", false)), "Load with festival claims succeeds")
	_assert_true(not gs.festival_claims.is_empty(), "Save restores festival claims")
	var station_fest := (load("res://scenes/world/station_path.tscn") as PackedScene).instantiate()
	_assert_true(station_fest.get_node_or_null("YSortRoot/SpringFestivalStall") != null, "station_path has SpringFestivalStall")
	station_fest.free()

	# 4a-5c. Companion heart events
	gs.reset_new_game("心动测试", "girl", "spring", "sunny")
	gs.add_npc_friendship("companion", 500)
	_assert_eq(gs.get_npc_hearts("companion"), 2, "Companion reaches 2 hearts")
	var heart_event: String = gs.try_heart_events("cottage_yard")
	_assert_eq(heart_event, "companion_heart_2", "Two-heart event triggers in the yard")
	_assert_true("companion_heart_2" in gs.heart_events_seen, "Heart event is recorded as seen")
	_assert_true(gs.try_heart_events("cottage_yard").is_empty(), "Heart event does not repeat")
	var heart_story_script := load("res://scripts/utils/story_data.gd")
	var heart_story: Dictionary = heart_story_script.get_story("companion_heart_2")
	_assert_true((heart_story.get("pages", []) as Array).size() >= 2, "Heart event story has multiple pages")
	var friend_before_heart: int = gs.get_npc_friendship("companion")
	dm.apply_choice_effects((heart_story.get("choices", []) as Array)[0])
	_assert_true(gs.get_npc_friendship("companion") > friend_before_heart, "Heart event choice grants companion friendship")
	gs.add_npc_friendship("companion", 500)
	_assert_eq(gs.try_heart_events("cottage_yard"), "companion_heart_4", "Four-heart event triggers in the yard")
	_assert_true(sm.save_game(Vector2(120, 120), TEST_SAVE_PATH), "Save with heart events succeeds")
	gs.heart_events_seen.clear()
	_assert_true(bool(sm.load_game(TEST_SAVE_PATH).get("ok", false)), "Load with heart events succeeds")
	_assert_true("companion_heart_2" in gs.heart_events_seen, "Save restores seen heart events")
	var cc_scene := load("res://scenes/ui/community_center.tscn") as PackedScene
	_assert_true(cc_scene != null, "Community center scene loads")
	var cc_ui := cc_scene.instantiate()
	root.add_child(cc_ui)
	_assert_true(cc_ui.get_node_or_null("Root/Panel/Margin/VBox/Scroll/Rows") != null, "Community center has bundle rows")
	cc_ui.call("open_shop")
	_assert_true(paused, "Opening community center pauses the world")
	cc_ui.call("_close")
	await process_frame
	_assert_true(not paused, "Closing community center unpauses the world")

	# Community center: a double click submits the bundle once, and pays once.
	_assert_true(not gs.is_bundle_completed("forage"), "Forage bundle starts uncompleted")
	var forage_req: Dictionary = gs.get_bundle_def("forage").get("requires", {})
	for raw_req_id in forage_req.keys():
		gs.add_item(str(raw_req_id), int(forage_req[raw_req_id]))
	var submit_toasts: Array[String] = []
	var submit_spy := func(text: String) -> void: submit_toasts.append(text)
	gs.toast_requested.connect(submit_spy)
	var cc_submit: Node = cc_scene.instantiate()
	root.add_child(cc_submit)
	cc_submit.call("open_shop")
	var forage_box: Node = cc_submit.get_node("Root/Panel/Margin/VBox/Scroll/Rows").get_child(3).get_child(0)
	var forage_row: Node = forage_box.get_child(forage_box.get_child_count() - 1)
	var submit_btn := forage_row.get_child(forage_row.get_child_count() - 1) as Button
	var coins_before_submit: int = gs.coins
	var wild_before_submit: int = gs.get_item_count("wildflower")
	submit_btn.pressed.emit()
	submit_btn.pressed.emit()
	gs.toast_requested.disconnect(submit_spy)
	await process_frame
	_assert_eq(gs.coins, coins_before_submit + 350, "Forage bundle pays 350 gold once per gesture")
	_assert_eq(submit_toasts.size(), 1, "A double click on submit submits the bundle once")
	_assert_eq(gs.get_item_count("wildflower"), wild_before_submit - 5, "Submitting consumes the required items once")
	cc_submit.call("_close")
	await process_frame
	_assert_true(not paused, "Closing the community center restores the clock")

	var cc_open: Node = cc_scene.instantiate()
	root.add_child(cc_open)
	cc_open.call("open_shop")
	_assert_true(paused, "Community center pauses the world")
	var cc_stack: Node = cc_scene.instantiate()
	root.add_child(cc_stack)
	cc_stack.call("open_shop")
	await process_frame
	_assert_true(not is_instance_valid(cc_stack), "A second community center refuses to stack")
	_assert_true(paused, "The refused center leaves the clock paused under the first one")
	_assert_true(bool(cc_open.visible), "The first community center stays on screen")
	cc_open.call("_close")
	await process_frame
	_assert_true(not paused, "Closing the first center still restores the clock")

	var cc_teardown: Node = cc_scene.instantiate()
	root.add_child(cc_teardown)
	cc_teardown.call("open_shop")
	_assert_true(paused, "Community center pauses the world before teardown")
	cc_teardown.free()
	_assert_true(not paused, "Freeing the community center without closing restores the clock")
	var station_cc := (load("res://scenes/world/station_path.tscn") as PackedScene).instantiate()
	_assert_true(station_cc.get_node_or_null("YSortRoot/CommunityCenterChest") != null, "station_path has CommunityCenterChest")
	station_cc.free()

	# 4a-6. Cooking and daily luck
	gs.reset_new_game("料理测试", "girl", "spring", "sunny")
	_assert_true(gs.daily_luck >= -0.1 and gs.daily_luck <= 0.1, "Daily luck is within -0.1..0.1")
	_assert_true("运气" in gs.get_luck_badge(), "Luck badge text names luck")
	gs.add_item("egg", 1)
	gs.add_item("milk", 1)
	_assert_true(gs.can_cook_recipe("fried_egg"), "Fried egg recipe is cookable with egg and milk")
	_assert_true(gs.cook_recipe("fried_egg"), "cook_recipe produces fried egg")
	_assert_eq(gs.get_item_count("fried_egg"), 1, "Cooking yields one fried egg")
	_assert_eq(gs.get_item_count("egg"), 0, "Cooking consumes the egg")
	_assert_true(not gs.cook_recipe("mushroom_stew"), "Cooking fails without ingredients")
	var saved_luck: float = gs.daily_luck
	var cook_save := "user://verify_cooking_save.json"
	_assert_true(sm.save_game(Vector2(100, 100), cook_save), "Save with luck succeeds")
	gs.daily_luck = 0.0
	_assert_true(bool(sm.load_game(cook_save).get("ok", false)), "Load with luck succeeds")
	_assert_true(is_equal_approx(gs.daily_luck, saved_luck), "Save restores daily luck")
	if FileAccess.file_exists(cook_save):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(cook_save))
	var cook_scene := load("res://scenes/ui/cooking_pot.tscn") as PackedScene
	_assert_true(cook_scene != null, "Cooking UI scene loads")
	var cook_ui := cook_scene.instantiate()
	root.add_child(cook_ui)
	_assert_true(cook_ui.get_node_or_null("Root/Panel/Margin/VBox/Scroll/Rows") != null, "Cooking UI has recipe rows")
	cook_ui.free()

	# 4a-2b. Health, damage, death penalty and mine progress
	gs.reset_new_game("矿洞测试", "boy", "spring", "sunny")
	_assert_true(is_equal_approx(gs.health, 100.0), "Player starts with 100 health")
	gs.damage_health(30.0)
	_assert_true(is_equal_approx(gs.health, 70.0), "Damage reduces health to 70")
	gs.heal_health(10.0)
	_assert_true(is_equal_approx(gs.health, 80.0), "Healing restores health")
	gs.coins = 500
	gs.health = 0.0
	var death_loss: int = gs.handle_player_death()
	_assert_eq(death_loss, 50, "Death costs 10% of gold")
	_assert_true(gs.health >= 60.0, "Death restores a chunk of health")
	gs.health = 30.0
	gs.sleep_to_next_day()
	_assert_true(is_equal_approx(gs.health, gs.max_health), "Sleep fully restores health")
	gs.enter_mine_floor(5)
	_assert_eq(gs.mine_floor, 5, "Mine floor advances")
	_assert_eq(gs.mine_deepest, 5, "Deepest mine floor tracks progress")
	_assert_true(sm.save_game(Vector2(100, 100), TEST_SAVE_PATH), "Save with health and mine depth succeeds")
	gs.health = 5.0
	gs.mine_floor = 1
	_assert_true(bool(sm.load_game(TEST_SAVE_PATH).get("ok", false)), "Load with health and mine depth succeeds")
	_assert_eq(gs.mine_floor, 5, "Save restores mine floor")
	_assert_true(gs.health > 5.0, "Save restores health")
	var ladder_scene := load("res://scenes/entities/mine_ladder.tscn") as PackedScene
	_assert_true(ladder_scene != null, "Mine ladder scene loads")
	var ladder_inst := ladder_scene.instantiate()
	_assert_true("第 6 层" in str(ladder_inst.call("get_interaction_prompt")), "Ladder prompt targets the next floor")
	ladder_inst.free()
	var slime_scene := load("res://scenes/entities/slime.tscn") as PackedScene
	_assert_true(slime_scene != null, "Slime scene loads")

	# 4a-3. Friendship, gift tastes, once-per-day limit, birthdays and persistence
	gs.reset_new_game("礼物测试", "girl", "spring", "sunny")
	_assert_eq(gs.get_npc_hearts("blacksmith"), 0, "Blacksmith starts at 0 hearts")
	_assert_true(not bool(gs.give_gift("blacksmith").get("ok", false)), "Gift fails with an empty bag")
	gs.add_item("iron_ore", 2)
	var gift1: Dictionary = gs.give_gift("blacksmith")
	_assert_true(bool(gift1.get("ok", false)), "Iron ore gift succeeds")
	_assert_true(bool(gift1.get("loved", false)), "Iron ore is a loved gift for the blacksmith")
	_assert_eq(int(gift1.get("points", 0)), 80, "Loved gift grants 80 points")
	_assert_eq(gs.get_item_count("iron_ore"), 1, "Gift consumes one iron ore")
	_assert_true(not bool(gs.give_gift("blacksmith").get("ok", false)), "Only one gift per NPC per day")
	gs.add_npc_friendship("blacksmith", 170)
	_assert_eq(gs.get_npc_hearts("blacksmith"), 1, "250 points reaches one heart")
	gs.sleep_to_next_day()
	_assert_true(gs.can_gift_npc("blacksmith"), "Gift limit resets on a new day")
	gs.current_season = "spring"
	gs.current_day = 12
	var birthday_gift: Dictionary = gs.give_gift("blacksmith")
	_assert_true(bool(birthday_gift.get("birthday", false)), "Birthday gift is detected")
	_assert_eq(int(birthday_gift.get("points", 0)), 240, "Birthday gift triples loved points")
	_assert_true(sm.save_game(Vector2(120, 120), TEST_SAVE_PATH), "Save with friendship succeeds")
	var saved_hearts: int = gs.get_npc_friendship("blacksmith")
	gs.npc_friendship = {}
	_assert_true(bool(sm.load_game(TEST_SAVE_PATH).get("ok", false)), "Load with friendship succeeds")
	_assert_eq(gs.get_npc_friendship("blacksmith"), saved_hearts, "Save restores NPC friendship")
	var market_npc := (load("res://scenes/world/windmill_market.tscn") as PackedScene).instantiate()
	root.add_child(market_npc)
	await process_frame
	var blacksmith := market_npc.get_node("YSortRoot/BlacksmithNPC")
	_assert_true(blacksmith.is_in_group("giftable_npcs"), "Blacksmith joins the giftable NPC group")
	_assert_eq(str(blacksmith.call("get_npc_id")), "blacksmith", "Blacksmith exposes its NPC id")
	_assert_true("铁匠阿锻" in str(blacksmith.call("get_interaction_prompt")), "Blacksmith prompt shows name and hearts")
	gs.set_clock(12 * 60)
	await physics_frame
	var noon_target: Vector2 = blacksmith.call("get_schedule_target")
	gs.set_clock(23 * 60)
	await physics_frame
	var night_target: Vector2 = blacksmith.call("get_schedule_target")
	_assert_true(noon_target.distance_to(night_target) > 4.0, "Blacksmith schedule differs between noon and night")
	market_npc.queue_free()
	await process_frame
	var station_npc := (load("res://scenes/world/station_path.tscn") as PackedScene).instantiate()
	root.add_child(station_npc)
	await process_frame
	dm.force_close()
	var villager := station_npc.get_node("YSortRoot/VillagerStationMaster")
	gs.set_weather("sunny", false)
	gs.set_clock(12 * 60)
	await physics_frame
	var villager_day: Vector2 = villager.call("get_schedule_target")
	gs.set_clock(23 * 60)
	await physics_frame
	var villager_night: Vector2 = villager.call("get_schedule_target")
	_assert_true(villager_day.distance_to(villager_night) > 4.0, "Villager returns home at night")
	gs.set_clock(12 * 60)
	gs.set_weather("rainy", false)
	await physics_frame
	var villager_rain: Vector2 = villager.call("get_schedule_target")
	_assert_true(villager_rain.distance_to(villager_day) > 4.0, "Rain sends the villager home for shelter")
	gs.set_weather("sunny", false)
	var cc_props := 0
	for ch in station_npc.get_node("YSortRoot").get_children():
		if str(ch.name).begins_with("CC_Restore_"):
			cc_props += 1
	_assert_eq(cc_props, 7, "station_path spawns 7 community restoration props")
	var cc_lantern := station_npc.get_node_or_null("YSortRoot/CC_Restore_mining_0") as Sprite2D
	_assert_true(cc_lantern != null and not cc_lantern.visible, "Restoration props stay hidden while bundles are open")
	gs.bundles_completed.append("mining")
	station_npc.call("_refresh_community_restoration")
	_assert_true(cc_lantern.visible, "Completing a bundle reveals its restoration prop")
	gs.bundles_completed.erase("mining")
	station_npc.queue_free()
	await process_frame

	# 4a-4. Daily quest board, acceptance, progress, rewards and persistence
	gs.reset_new_game("委托测试", "boy", "spring", "sunny")
	_assert_eq(gs.available_quests.size(), 3, "Three daily quests are posted")
	var quest: Dictionary = gs.available_quests[0].duplicate(true)
	var quest_id := str(quest.get("id", ""))
	var quest_type := str(quest.get("type", ""))
	var quest_target := int(quest.get("target", 1))
	var coins_before_quest := int(gs.coins)
	var reward_coins := int(quest.get("reward_coins", 0))
	var reward_item := str(quest.get("reward_item", ""))
	var reward_amount := int(quest.get("reward_amount", 0))
	var item_before_quest: int = gs.get_item_count(reward_item)
	_assert_true(gs.accept_quest(quest_id), "Quest can be accepted from the board")
	_assert_eq(gs.active_quests.size(), 1, "Accepted quest enters the active log")
	_assert_eq(gs.available_quests.size(), 2, "Accepted quest leaves the board")
	gs.advance_quests(quest_type, quest_target)
	var completed_quest: Dictionary = gs.active_quests[0]
	_assert_eq(str(completed_quest.get("status", "")), "completed", "Quest completes at target progress")
	_assert_eq(gs.coins, coins_before_quest + reward_coins, "Quest completion pays coins")
	_assert_eq(gs.get_item_count(reward_item), item_before_quest + reward_amount, "Quest completion grants reward item")
	_assert_true("委托" in gs.get_active_quest_hint(), "HUD quest hint reports active or available quests")
	_assert_true(sm.save_game(Vector2(120, 120), TEST_SAVE_PATH), "Save with quests succeeds")
	gs.active_quests.clear()
	_assert_true(bool(sm.load_game(TEST_SAVE_PATH).get("ok", false)), "Load with quests succeeds")
	_assert_eq(gs.active_quests.size(), 1, "Save restores active quests")
	_assert_eq(str(gs.active_quests[0].get("id", "")), quest_id, "Save restores quest id")

	var quest_scene := load("res://scenes/ui/quest_board.tscn") as PackedScene
	_assert_true(quest_scene != null, "Quest board scene loads")
	var quest_board := quest_scene.instantiate()
	root.add_child(quest_board)
	_assert_true(quest_board.get_node_or_null("Root/Panel/Margin/VBox/AvailableTitle/AvailableRows") != null, "Quest board has available rows")
	_assert_true(quest_board.get_node_or_null("Root/Panel/Margin/VBox/ActiveScroll/ActiveRows") != null, "Quest board has active rows")
	quest_board.call("open_board", "board")
	_assert_true(paused, "Opening quest board pauses the world")
	quest_board.call("_close")
	await process_frame
	_assert_true(not paused, "Closing quest board unpauses the world")
	var market_board := (load("res://scenes/world/windmill_market.tscn") as PackedScene).instantiate()
	_assert_true(market_board.get_node_or_null("YSortRoot/MarketQuestBoard") != null, "windmill_market has MarketQuestBoard")
	market_board.free()

	# Quest board UI: a double click accepts one quest, online quest records
	# (goal/reward keys) render honestly, and the board never stacks.
	gs.reset_new_game("委托板UI测试", "boy", "spring", "sunny")
	var qb := (load("res://scenes/ui/quest_board.tscn") as PackedScene).instantiate()
	root.add_child(qb)
	await process_frame
	qb.call("open_board", "board")
	var qb_avail: Node = qb.get_node("Root/Panel/Margin/VBox/AvailableTitle/AvailableRows")
	var qb_btns := qb_avail.find_children("*", "Button", true, false)
	_assert_true(qb_btns.size() > 0, "Quest board row has an accept button")
	var qb_active_before: int = gs.active_quests.size()
	if qb_btns.size() > 0:
		(qb_btns[0] as Button).emit_signal("pressed")
		var qb_btns2 := qb_avail.find_children("*", "Button", true, false)
		if qb_btns2.size() > 0:
			(qb_btns2[0] as Button).emit_signal("pressed")
	_assert_eq(gs.active_quests.size(), qb_active_before + 1, "A double click on 接受 accepts exactly one quest")

	gs.active_quests.clear()
	gs.active_quests.append({
		"id": "qb_srv", "title": "小镇委托", "type": "harvest", "goal": 4,
		"progress": 2, "reward": 60, "desc": "交付 4 份", "status": "active",
	})
	qb.call("_refresh")
	var qb_active_rows: Node = qb.get_node("Root/Panel/Margin/VBox/ActiveScroll/ActiveRows")
	var qb_labels := qb_active_rows.find_children("*", "Label", true, false)
	_assert_true(
		qb_labels.size() == 1
			and "进度 2/4" in (qb_labels[0] as Label).text
			and "60金币" in (qb_labels[0] as Label).text,
		"Quest row shows the online goal/reward instead of target=1 and 0金币"
	)
	qb.call("_close")
	await process_frame

	gs.set_modal_open("qb_probe_modal", true)
	var qb_stacked := (load("res://scenes/ui/quest_board.tscn") as PackedScene).instantiate()
	root.add_child(qb_stacked)
	await process_frame
	qb_stacked.call("open_board", "board")
	_assert_true(not qb_stacked.visible, "Quest board refuses to open on top of another modal")
	gs.set_modal_open("qb_probe_modal", false)
	await process_frame
	_assert_true(not paused, "A refused quest board leaves the world unpaused")

	# Server-issued co-op quests must carry the local keys so the client can pay.
	gs.reset_new_game("联机委托", "boy", "spring", "sunny")
	var nm_probe := root.get_node("NetworkManager")
	var rec_probe := {"active_quests": [], "available_quests": []}
	nm_probe.call("_refresh_player_daily_quests", rec_probe)
	var srv_quests: Array = rec_probe.get("available_quests", [])
	_assert_true(srv_quests.size() == 3, "Server builds three daily quests")
	var keyed_ok := true
	for raw_q in srv_quests:
		var q: Dictionary = raw_q
		if int(q.get("target", -1)) != int(q.get("goal", -2)) or int(q.get("reward_coins", 0)) <= 0 or str(q.get("reward_item", "")).is_empty():
			keyed_ok = false
	_assert_true(keyed_ok, "Server quests carry target/reward_coins/reward_item like local ones")
	if srv_quests.size() > 0:
		var first: Dictionary = srv_quests[0]
		gs.active_quests.clear()
		gs.active_quests.append(first.duplicate(true))
		gs.active_quests[0]["status"] = "active"
		var coins_before_q := int(gs.coins)
		gs.advance_quests(str(gs.active_quests[0].get("type", "")), int(gs.active_quests[0].get("target", 1)))
		_assert_true(int(gs.coins) > coins_before_q, "Completing a server-issued quest pays its coins")
		var coins_after_once := int(gs.coins)
		gs.advance_quests(str(gs.active_quests[0].get("type", "")), 99)
		_assert_eq(int(gs.coins), coins_after_once, "A completed server quest pays only once")
	gs.active_quests.clear()

	# 4b. Tool tiers, blacksmith upgrades, seed shop and season rules
	gs.reset_new_game("铁匠测试", "boy", "spring", "sunny")
	gs.coins = 1000
	gs.add_item("rock", 5)
	_assert_eq(gs.get_tool_level("axe"), 0, "Axe starts at wood tier")
	var up_info: Dictionary = gs.get_tool_upgrade_info("axe")
	_assert_true(bool(up_info.get("ok", false)), "Axe upgrade info is affordable")
	gs.upgrade_tool("axe")
	_assert_eq(gs.get_tool_level("axe"), 1, "Axe upgraded to copper tier")
	_assert_eq(gs.get_tool_power("axe"), 2, "Copper axe deals 2 damage")
	_assert_eq(gs.coins, 800, "Axe upgrade costs 200 gold")
	_assert_eq(gs.get_item_count("rock"), 0, "Axe upgrade consumes 5 stone")
	_assert_eq(gs.get_tool_display_name("axe"), "铜制伐木斧", "Tool display name includes tier")
	gs.add_item("iron_ore", 5)
	gs.coins = 1000
	gs.upgrade_tool("axe")
	_assert_eq(gs.get_tool_level("axe"), 2, "Axe upgraded to iron tier")
	_assert_eq(gs.get_tool_display_name("axe"), "铁制伐木斧", "Iron axe display name")

	gs.reset_new_game("种子店测试", "boy", "spring", "sunny")
	gs.coins = 50
	_assert_true(gs.buy_seed("carrot_seed", 5), "Buying carrot seeds succeeds")
	_assert_eq(gs.get_item_count("carrot_seed"), 1, "Bought carrot seed enters inventory")
	_assert_eq(gs.coins, 45, "Seed purchase deducts coins")
	gs.coins = 0
	_assert_true(not gs.buy_seed("carrot_seed", 5), "Seed purchase fails without coins")
	gs.add_item("wheat_seed", 1)
	gs.current_season = "spring"
	_assert_true(not gs.plant_crop("market_plot_wheat", "wheat"), "Out-of-season market wheat is rejected in spring")
	gs.set_season("summer", false)
	_assert_true(gs.plant_crop("market_plot_wheat", "wheat"), "Wheat can be planted in summer")
	gs.current_season = "spring"
	gs.add_item("pumpkin_seed", 1)
	_assert_true(gs.plant_crop("yard_plot_pumpkin", "pumpkin"), "Greenhouse yard accepts pumpkin in spring")

	var seed_shop_scene := load("res://scenes/ui/seed_shop.tscn") as PackedScene
	_assert_true(seed_shop_scene != null, "Seed shop scene loads")
	var seed_shop := seed_shop_scene.instantiate()
	root.add_child(seed_shop)
	_assert_true(seed_shop.get_node_or_null("Root/Panel/Margin/VBox/Scroll/Grid") != null, "Seed shop has stock grid")
	seed_shop.call("open_shop")
	_assert_true(paused, "Opening seed shop pauses the world")
	seed_shop.call("_close")
	await process_frame
	_assert_true(not paused, "Closing seed shop unpauses the world")

	# One double-click on a shop slot must buy exactly one pack.
	gs.coins = 100
	var dbl_shop := seed_shop_scene.instantiate()
	root.add_child(dbl_shop)
	await process_frame
	dbl_shop.call("open_shop")
	await process_frame
	var dbl_grid: GridContainer = dbl_shop.get_node("Root/Panel/Margin/VBox/Scroll/Grid")
	var dbl_stock: Array = gs.get_seed_shop_stock()
	var dbl_sid := str(dbl_stock[0]["seed_id"])
	var dbl_price := int(dbl_stock[0]["price"])
	var dbl_owned: int = gs.get_item_count(dbl_sid)
	var dbl_coins: int = gs.coins
	(dbl_grid.get_child(0) as Button).emit_signal("pressed")
	(dbl_grid.get_child(0) as Button).emit_signal("pressed")
	_assert_eq(gs.get_item_count(dbl_sid) - dbl_owned, 1, "A double-click on a seed slot buys exactly one pack")
	_assert_eq(dbl_coins - gs.coins, dbl_price, "A double-click on a seed slot charges exactly one price")
	_assert_eq(dbl_grid.get_child_count(), dbl_stock.size() + gs.FERTILIZER_DEFS.size() + 2, "A seed purchase leaves no stale buttons in the grid")
	dbl_shop.call("_close")
	await process_frame

	gs.set_modal_open("shop_probe_modal", true)
	var stacked_shop := seed_shop_scene.instantiate()
	root.add_child(stacked_shop)
	await process_frame
	stacked_shop.call("open_shop")
	_assert_true(not stacked_shop.visible, "Seed shop refuses to open on top of another modal")
	_assert_true(not paused, "A refused seed shop leaves the world unpaused")
	gs.set_modal_open("shop_probe_modal", false)
	await process_frame

	var teardown_shop := seed_shop_scene.instantiate()
	root.add_child(teardown_shop)
	await process_frame
	teardown_shop.call("open_shop")
	_assert_true(paused, "Seed shop pauses the world before teardown")
	teardown_shop.queue_free()
	await process_frame
	await process_frame
	_assert_true(not paused, "Freeing an open seed shop restores the clock")
	var fishing_scene := load("res://scenes/ui/fishing_minigame.tscn") as PackedScene
	_assert_true(fishing_scene != null, "Fishing minigame scene loads")
	var fishing_ui := fishing_scene.instantiate()
	root.add_child(fishing_ui)
	_assert_true(fishing_ui.get_node_or_null("Root/Panel/TrackBg") != null, "Fishing minigame has catch track")
	_assert_true(fishing_ui.get_node_or_null("Root/Panel/ProgressBg") != null, "Fishing minigame has progress bar")
	fishing_ui.call("start", "fish", "鲜鱼", 0.4)
	var fish_hint := fishing_ui.get_node_or_null("Root/Panel/HintLabel") as Label
	_assert_true(fish_hint != null and "手柄A" in fish_hint.text and "F" in fish_hint.text,
		"Fishing minigame start() keeps keyboard and gamepad hints ([手柄A])")
	fishing_ui.free()
	var tool_shop_scene := load("res://scenes/ui/tool_shop.tscn") as PackedScene
	_assert_true(tool_shop_scene != null, "Tool shop scene loads")
	var tool_shop := tool_shop_scene.instantiate()
	root.add_child(tool_shop)
	_assert_true(tool_shop.get_node_or_null("Root/Panel/Margin/VBox/Rows") != null, "Tool shop has upgrade rows")
	_assert_true(tool_shop.get_node_or_null("Root/Panel/Margin/VBox/CraftButton") != null, "Tool shop has artisan crafting button")
	tool_shop.free()
	# The blacksmith rebuilds every row after a trade, so a double click must not
	# pay for the next tier (or for the upgrade of the tool just bought).
	gs.reset_new_game("铁匠双击", "boy", "spring", "sunny")
	for tid in ["axe", "pickaxe", "rod", "shovel", "sword"]:
		gs.unlock_tool(tid)
	gs.coins = 1000
	gs.add_item("rock", 5)
	gs.add_item("iron_ore", 5)
	var ts_dbl := (load("res://scenes/ui/tool_shop.tscn") as PackedScene).instantiate()
	root.add_child(ts_dbl)
	await process_frame
	ts_dbl.call("open_shop")
	var ts_dbl_rows: Node = ts_dbl.get_node("Root/Panel/Margin/VBox/Rows")
	_assert_eq(ts_dbl_rows.get_child_count(), 6, "Tool shop renders exactly one row per tool")
	var ts_axe_btn := ts_dbl_rows.find_children("*", "Button", true, false)[0] as Button
	ts_axe_btn.emit_signal("pressed")
	ts_axe_btn.emit_signal("pressed")
	_assert_eq(gs.get_tool_level("axe"), 1, "A double click on 升级 upgrades exactly one tier")
	_assert_eq(int(gs.coins), 800, "A double click on 升级 charges one tier (200 gold)")
	_assert_eq(gs.get_item_count("rock"), 0, "A double click on 升级 consumes one tier of stone (5)")
	_assert_eq(gs.get_item_count("iron_ore"), 5, "A double click on 升级 never touches the next tier's ore")
	_assert_eq(ts_dbl_rows.get_child_count(), 6, "A purchase does not stack duplicate shop rows")
	ts_dbl.call("_close")
	await process_frame
	_assert_true(not paused, "Closing the blacksmith unpauses the world")

	gs.reset_new_game("工匠双击", "boy", "spring", "sunny")
	gs.add_item("wood", 4)
	gs.add_item("iron_ore", 4)
	var ts_craft_shop := (load("res://scenes/ui/tool_shop.tscn") as PackedScene).instantiate()
	root.add_child(ts_craft_shop)
	await process_frame
	ts_craft_shop.call("open_shop")
	var ts_craft := ts_craft_shop.get_node("Root/Panel/Margin/VBox/CraftButton") as Button
	_assert_true(not ts_craft.disabled, "Artisan craft is enabled with 4 wood + 4 iron")
	ts_craft.emit_signal("pressed")
	ts_craft.emit_signal("pressed")
	_assert_eq(gs.get_item_count("wood"), 2, "A double click on 锻造 consumes wood once")
	_assert_eq(gs.get_item_count("iron_ore"), 2, "A double click on 锻造 consumes iron once")
	_assert_eq(gs.get_item_count("artisan_toolset"), 1, "A double click on 锻造 forges one badge")
	var ts_status := ts_craft_shop.get_node("Root/Panel/Margin/VBox/StatusLabel") as Label
	_assert_eq(ts_status.text, "锻造成功：精锻工匠徽章 ×1", "The result line reports the craft once")
	ts_craft_shop.call("_close")
	await process_frame
	_assert_true(not paused, "Closing the craftsman unpauses the world")

	# Freed open (world teardown) must hand the clock back, and a second overlay
	# must never be stacked on top of a paused world.
	var ts_exit := (load("res://scenes/ui/tool_shop.tscn") as PackedScene).instantiate()
	root.add_child(ts_exit)
	await process_frame
	ts_exit.call("open_shop")
	_assert_true(paused, "Opening the blacksmith pauses the world")
	ts_exit.free()
	await process_frame
	_assert_true(not paused, "A blacksmith freed while open restores the clock")
	paused = true
	gs.set_modal_open("toolshop_probe_modal", true)
	var ts_stack := (load("res://scenes/ui/tool_shop.tscn") as PackedScene).instantiate()
	root.add_child(ts_stack)
	await process_frame
	ts_stack.call("open_shop")
	_assert_true(not bool(ts_stack.visible), "The blacksmith refuses to stack on another modal")
	await process_frame
	_assert_true(paused, "A refused blacksmith overlay keeps the other overlay's pause")
	paused = false
	gs.set_modal_open("toolshop_probe_modal", false)
	if is_instance_valid(ts_stack):
		ts_stack.free()
	await process_frame
	gs.reset_new_game("商店场景", "girl", "spring", "sunny")
	var market_scene := (load("res://scenes/world/windmill_market.tscn") as PackedScene).instantiate()
	_assert_true(market_scene.get_node_or_null("YSortRoot/MarketSeedShop") != null, "windmill_market has MarketSeedShop")
	market_scene.free()
	if belt != null and belt.get_child_count() > 0:
		var slot0 := belt.get_child(0) as Control
		_assert_true(slot0.custom_minimum_size == Vector2(60, 66), "HUD ToolBelt slot uses unified 60x66 size")
	if hud != null:
		var banner_label := hud.get_node_or_null("Root/ActiveToolBanner/ActiveToolLabel") as Label
		_assert_true(banner_label != null and banner_label.clip_text, "Active tool banner clips instead of bleeding past its frame")
		if banner_label != null:
			var bfont := banner_label.get_theme_font("font")
			var bfs := banner_label.get_theme_font_size("font_size")
			var widest := 0.0
			var widest_tool := ""
			for tid in gs.TOOL_ORDER:
				var bmeta: Dictionary = gs.TOOL_META.get(tid, {})
				var b_idx: int = gs.TOOL_ORDER.find(tid)
				var b_line := "【%d】%s · %s · [F/左键/手柄A] 使用" % [b_idx + 1, gs.get_tool_display_name(tid), str(bmeta.get("desc", ""))]
				var b_w := bfont.get_string_size(b_line, HORIZONTAL_ALIGNMENT_LEFT, -1, bfs).x
				if b_w > widest:
					widest = b_w
					widest_tool = tid
			_assert_true(widest <= banner_label.size.x,
				"Widest tool banner line (%s %.0fpx) fits the label (%.0fpx)" % [widest_tool, widest, banner_label.size.x])
	hud.queue_free()
	await process_frame

	# Direct swing test in whispering_woods (target reticle + prompt + multi-hit axe/pickaxe/sword)
	var woods := (load("res://scenes/world/whispering_woods.tscn") as PackedScene).instantiate()
	root.add_child(woods)
	var player := woods.get_node("YSortRoot/Player")
	var tree_node := woods.get_node("YSortRoot/WoodsSpruce_1")
	var boulder_node := woods.get_node("YSortRoot/WoodsBoulder_1")
	var bramble_node := woods.get_node("YSortRoot/WoodsBramble_1")

	gs.unlock_tool("pickaxe")
	gs.set_active_tool("pickaxe")
	player.global_position = tree_node.global_position + Vector2(0, 12)
	player.set("facing", Vector2.UP)
	player.set("facing_dir_name", "up")
	player.call("_update_finder_position")
	await physics_frame
	await physics_frame
	await process_frame
	var prompt_lbl := player.get_node_or_null("PromptLabel") as Label
	var reticle := player.get_node_or_null("TargetReticle") as Node2D
	_assert_true(prompt_lbl != null and "伐木斧" in prompt_lbl.text and "(4/4)" in prompt_lbl.text, "Mismatched tool prompt shows required [伐木斧] and (4/4)")
	_assert_true(reticle != null and not reticle.visible, "TargetReticle stays hidden without drawing box clutter")

	gs.unlock_tool("axe")
	gs.set_active_tool("axe")
	await physics_frame
	_assert_true(prompt_lbl != null and "(4/4)" in prompt_lbl.text and "[左键/F]" in prompt_lbl.text, "Matched axe prompt shows [左键/F] and (4/4)")
	for _hit_i in range(4):
		player.call("use_active_tool_in_front")
		await create_timer(0.42).timeout
	await create_timer(1.45).timeout
	_assert_true(gs.get_item_count("wood") >= 4, "Direct 4-hit axe swing fells WoodsSpruce_1 for wood >= 4")

	gs.set_active_tool("pickaxe")
	player.global_position = boulder_node.global_position + Vector2(0, 12)
	player.set("facing", Vector2.UP)
	player.set("facing_dir_name", "up")
	player.call("_update_finder_position")
	await physics_frame
	await physics_frame
	for _hit_j in range(3):
		player.call("use_active_tool_in_front")
		await create_timer(0.40).timeout
	_assert_true(gs.get_item_count("rock") >= 2 and gs.get_item_count("iron_ore") >= 1, "Direct 3-hit pickaxe swing smashes iron boulder for rock + iron_ore")

	var coins_before_bramble := int(gs.coins)
	gs.unlock_tool("sword")
	gs.set_active_tool("sword")
	player.global_position = bramble_node.global_position + Vector2(0, 12)
	player.set("facing", Vector2.UP)
	player.set("facing_dir_name", "up")
	player.call("_update_finder_position")
	await physics_frame
	await physics_frame
	for _hit_k in range(2):
		player.call("use_active_tool_in_front")
		await create_timer(0.34).timeout
	_assert_true(gs.get_item_count("apple_berry") >= 1 and gs.coins >= coins_before_bramble + 2, "Direct 2-hit sword swing clears bramble for apple_berry + coins")

	woods.queue_free()
	await process_frame


func _test_visual_polish() -> void:
	gs.reset_new_game("视觉测试", "girl", "spring", "sunny")
	_assert_eq(gs.HOTBAR_SIZE, 4, "GameState hotbar size is 4")
	_assert_eq(gs.hotbar_ids.size(), 4, "Hotbar starts with 4 slots")

	var hud := (load("res://scenes/ui/hud.tscn") as PackedScene).instantiate()
	root.add_child(hud)
	await process_frame
	_assert_true(hud.get_node_or_null("Root/HotbarBg") == null, "HUD removed the duplicate HotbarBg")
	_assert_true(hud.get_node_or_null("Root/ControlsHint") == null, "HUD removed ControlsHint")
	var action_row := hud.get_node_or_null("Root/ActionRow") as HBoxContainer
	var tool_belt := hud.get_node_or_null("Root/ActionRow/ToolBelt") as HBoxContainer
	var hotbar := hud.get_node_or_null("Root/ActionRow/HotbarRow") as HBoxContainer
	_assert_true(action_row != null, "HUD has one ActionRow")
	_assert_true(action_row != null and action_row.get_child_count() == 3, "ActionRow holds tools, divider and hotbar")
	_assert_true(tool_belt != null and tool_belt.get_child_count() == 8, "ActionRow has 8 tool slots")
	_assert_true(hotbar != null and hotbar.get_child_count() == 4, "ActionRow has 4 hotbar slots")
	var axe_slot := hud.get_node_or_null("Root/ActionRow/ToolBelt/ToolSlot_axe") as Button
	_assert_true(axe_slot != null and is_equal_approx(axe_slot.modulate.a, 1.0) and axe_slot.get_node("Lock").visible, "Locked tool keeps full contrast and displays a lock")
	_assert_true(axe_slot != null and gs.get_tool_unlock_hint("axe") in axe_slot.tooltip_text, "Locked tool slot tooltip names where to get it")
	gs.unlock_tool("axe")
	hud.call("_refresh_tool_belt")
	_assert_true(axe_slot != null and is_equal_approx(axe_slot.modulate.a, 1.0) and not axe_slot.get_node("Lock").visible, "Unlocked tool hides the lock")
	_assert_true(hud.get_node_or_null("Root/ActionRow/ToolBelt/ToolSlot_axe/KeyLabel") != null, "Tool slots show key labels")
	_assert_true(hud.get_node_or_null("Root/ActionRow/HotbarRow/HotbarSlot_0/KeyLabel") != null, "Hotbar slots show key labels")
	var top_card := hud.get_node_or_null("Root/TopLeftCard") as Control
	_assert_true(top_card != null and top_card.size.x == 308.0 and top_card.size.y == 106.0, "TopLeftCard has space for three readable rows")
	hud.queue_free()
	await process_frame

	var ui_player := (load("res://scenes/entities/player.tscn") as PackedScene).instantiate()
	root.add_child(ui_player)
	_assert_true(ui_player.get_node_or_null("ActionProgressBar") == null, "Player no longer has ActionProgressBar")
	_assert_true(ui_player.get_node_or_null("Shadow") != null, "Player has a soft ground shadow")
	var prompt := ui_player.get_node_or_null("PromptLabel") as Label
	_assert_true(prompt != null and is_equal_approx(prompt.scale.x, 0.25), "PromptLabel compensates the default 4x camera")
	await process_frame
	var key_press := InputEventKey.new()
	key_press.keycode = KEY_1
	key_press.physical_keycode = KEY_1
	key_press.pressed = true
	Input.parse_input_event(key_press)
	await process_frame
	_assert_eq(gs.active_tool, "seed", "KEY_1 selects the seed tool")
	var key_release := key_press.duplicate()
	key_release.pressed = false
	Input.parse_input_event(key_release)
	await process_frame
	var key_eight := InputEventKey.new()
	key_eight.keycode = KEY_8
	key_eight.physical_keycode = KEY_8
	key_eight.pressed = true
	Input.parse_input_event(key_eight)
	await process_frame
	_assert_eq(gs.active_tool, "seed", "KEY_8 on a locked sword keeps the current tool")
	var key_eight_release := key_eight.duplicate()
	key_eight_release.pressed = false
	Input.parse_input_event(key_eight_release)
	await process_frame
	gs.unlock_tool("sword")
	Input.parse_input_event(key_eight)
	await process_frame
	_assert_eq(gs.active_tool, "sword", "KEY_8 selects the sword tool once owned")
	Input.parse_input_event(key_eight_release)
	await process_frame
	ui_player.queue_free()
	await process_frame

	var yard := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard)
	await process_frame
	var yard_camera := yard.get_node_or_null("YSortRoot/Player/Camera2D") as Camera2D
	_assert_true(yard_camera != null and is_equal_approx(yard_camera.zoom.x, 2.65) and is_equal_approx(yard_camera.zoom.y, 2.65), "cottage_yard uses a 2.65x camera")
	_assert_true(yard.get_node_or_null("WorldGradeLayer") != null, "Outdoor world adds the WorldGradeLayer")
	var yard_tree := yard.get_node_or_null("YSortRoot/OakTree_1")
	_assert_true(yard_tree != null and yard_tree.get_node_or_null("Shadow") != null, "Yard trees cast a soft shadow")
	var yard_npc := yard.get_node_or_null("YSortRoot/CompanionNPC")
	var npc_marker := yard_npc.get_node_or_null("MarkerLabel") as Label if yard_npc != null else null
	_assert_true(npc_marker != null and is_equal_approx(npc_marker.scale.x, 1.0 / 2.65), "NPC marker label compensates the 2.65x camera")
	var yard_bench := yard.get_node_or_null("YSortRoot/BenchInteractable") as Node2D
	_assert_true(yard_bench != null and is_equal_approx(yard_bench.position.x, 73.5 * 16.0) and is_equal_approx(yard_bench.position.y, 35.0 * 16.0), "Yard bench moved beside the main road")
	yard.queue_free()
	await process_frame

	var city := (load("res://scenes/world/tiny_city.tscn") as PackedScene).instantiate()
	root.add_child(city)
	await process_frame
	var city_camera := city.get_node_or_null("YSortRoot/Player/Camera2D") as Camera2D
	_assert_true(city_camera != null and city_camera.zoom == Vector2(4, 4), "tiny_city keeps its 4x camera")
	city.queue_free()
	await process_frame

	# UI overhaul regression assertions (LXGWWenKai font, 2x 9-slices, HUD slots & auto-fade, emoji cleanup)
	var default_theme := load("res://resources/default_theme.tres") as Theme
	_assert_true(default_theme != null, "default_theme.tres loads cleanly")
	if default_theme != null:
		var df := default_theme.default_font
		var font_path := ""
		if df is FontVariation and (df as FontVariation).base_font != null:
			font_path = (df as FontVariation).base_font.resource_path
		elif df != null:
			font_path = df.resource_path
		_assert_true("LXGWWenKaiLite-Medium.ttf" in font_path, "default_theme uses LXGWWenKaiLite-Medium.ttf")
		_assert_true(default_theme.get_stylebox("normal", "Button") is StyleBoxTexture, "default_theme Button normal uses StyleBoxTexture")

	for tex_spec in [
		["res://assets/ui/hud_wood_frame_9slice.png", 52, 52],
		["res://assets/ui/panel_9patch.png", 52, 52],
		["res://assets/ui/wood_button_normal_9slice.png", 52, 52],
		["res://assets/ui/wood_button_toggle_on_9slice.png", 52, 52],
		["res://assets/ui/hud_slot_idle_9slice.png", 36, 36],
		["res://assets/ui/hud_slot_active_9slice.png", 36, 36],
		["res://assets/ui/row_card_9slice.png", 36, 36],
		["res://assets/ui/ribbon_banner_9slice.png", 52, 36],
	]:
		var t2d := load(str(tex_spec[0])) as Texture2D
		_assert_true(
			t2d != null and t2d.get_width() == int(tex_spec[1]) and t2d.get_height() == int(tex_spec[2]),
			"2x 9-slice %s is %dx%d" % [tex_spec[0], tex_spec[1], tex_spec[2]]
		)

	var hud2 := (load("res://scenes/ui/hud.tscn") as PackedScene).instantiate()
	root.add_child(hud2)
	await process_frame
	var tool_banner := hud2.get_node_or_null("Root/ActiveToolBanner") as Control
	_assert_true(tool_banner != null and is_equal_approx(tool_banner.modulate.a, 0.0), "HUD ActiveToolBanner starts hidden (modulate.a == 0.0)")
	var seed_slot := hud2.get_node_or_null("Root/ActionRow/ToolBelt/ToolSlot_seed") as Control
	var hb0 := hud2.get_node_or_null("Root/ActionRow/HotbarRow/HotbarSlot_0") as Control
	_assert_true(seed_slot != null and seed_slot.custom_minimum_size == Vector2(60, 66), "ToolSlot_seed is 60x66")
	_assert_true(hb0 != null and hb0.custom_minimum_size == Vector2(60, 66), "HotbarSlot_0 is 60x66")
	_assert_true(seed_slot != null and seed_slot.get_node_or_null("Disc") is NinePatchRect, "ToolSlot_seed Disc is NinePatchRect")
	_assert_true(hb0 != null and hb0.get_node_or_null("Disc") is NinePatchRect, "HotbarSlot_0 Disc is NinePatchRect")
	hud2.queue_free()
	await process_frame

	var banned_emojis := ["🌱", "📖", "♪", "✦", "🌸", "🌿", "🍁", "❄️", "🔊"]
	var ts_check := (load("res://scenes/ui/title_screen.tscn") as PackedScene).instantiate()
	root.add_child(ts_check)
	await process_frame
	var menu_row := ts_check.get_node_or_null("MainMenuLayer/MenuSignRow")
	if menu_row != null:
		for child in menu_row.get_children():
			if child is Button:
				for em in banned_emojis:
					_assert_true(not (em in (child as Button).text), "TitleScreen button %s has no emoji %s" % [child.name, em])
	ts_check.queue_free()
	await process_frame

	var pm_check := (load("res://scenes/ui/pause_menu.tscn") as PackedScene).instantiate()
	root.add_child(pm_check)
	await process_frame
	for btn_path in [
		"Root/CenterPanel/Margin/VBox/SeasonRow/SpringButton",
		"Root/CenterPanel/Margin/VBox/SeasonRow/SummerButton",
		"Root/CenterPanel/Margin/VBox/SeasonRow/AutumnButton",
		"Root/CenterPanel/Margin/VBox/SeasonRow/WinterButton",
		"Root/CenterPanel/Margin/VBox/WeatherRow/SunnyButton",
		"Root/CenterPanel/Margin/VBox/WeatherRow/OvercastButton",
		"Root/CenterPanel/Margin/VBox/WeatherRow/RainyButton",
		"Root/CenterPanel/Margin/VBox/WeatherRow/StormButton",
		"Root/CenterPanel/Margin/VBox/SnowWeatherRow/LightSnowButton",
		"Root/CenterPanel/Margin/VBox/SnowWeatherRow/HeavySnowButton",
		"Root/CenterPanel/Margin/VBox/MuteToggleButton",
	]:
		var b := pm_check.get_node_or_null(btn_path) as Button
		_assert_true(b != null, "PauseMenu button exists: " + btn_path)
		if b != null:
			for em in banned_emojis:
				_assert_true(not (em in b.text), "PauseMenu button %s has no emoji %s" % [b.name, em])
	pm_check.queue_free()
	await process_frame


func _test_farm_plot_seeding_visuals() -> void:
	gs.reset_new_game("播种视觉", "boy", "spring", "sunny")

	for bed_path in [
		"res://assets/sprites/farm/soil.png",
		"res://assets/sprites/farm/soil_planted.png",
		"res://assets/sprites/farm/soil_wet.png",
		"res://assets/sprites/farm/soil_wet_alt.png",
	]:
		var bed := load(bed_path) as Texture2D
		_assert_true(bed != null and bed.get_size() == Vector2(64,48), "Farm bed texture is 64x48: " + bed_path)

	var plot_scene := load("res://scenes/entities/farm_plot.tscn") as PackedScene
	_assert_true(plot_scene != null, "farm_plot.tscn loads for seeding visuals")
	var plot := plot_scene.instantiate()
	var pid := "verify_visual_plot"
	plot.set("plot_id", pid)
	plot.set("crop_id", "carrot")
	root.add_child(plot)
	await process_frame

	var soil := plot.get_node("SoilSprite") as Sprite2D
	_assert_true(soil.texture.get_size()*soil.scale == Vector2(32,24), "Higher resolution soil preserves the 32x24 world footprint")
	var crop := plot.get_node("CropSprite") as Sprite2D
	var seed0_paths := {}

	for crop_id in ["carrot", "cabbage", "pumpkin", "sunflower"]:
		var max_stage: int = gs.FARM_MAX_STAGE
		for stage in range(max_stage + 1):
			gs.farm_plots[pid] = {"crop": crop_id, "stage": stage, "growth": 0.0, "watered": false}
			plot.call("_refresh_visual")
			_assert_true(crop.visible and crop.texture != null, "%s stage %d renders a crop sprite" % [crop_id, stage])
			if crop.texture == null:
				continue
			var tex_path := crop.texture.resource_path
			if stage == 0:
				_assert_true(tex_path.ends_with("%s_seed0.png" % crop_id), "%s stage 0 uses distinct %s_seed0.png" % [crop_id, crop_id])
				_assert_eq(crop.texture.get_width(), 64, "%s_seed0 matches 64px soil bed" % crop_id)
				_assert_eq(crop.texture.get_height(), 48, "%s_seed0 matches 48px soil bed" % crop_id)
				_assert_eq(crop.offset, soil.offset, "%s_seed0 aligns 1:1 inside soil bed" % crop_id)
				seed0_paths[tex_path] = true
			else:
				_assert_true(tex_path.ends_with("%s_%02d.png" % [crop_id, stage]), "%s stage %d uses its Sunnyside growth art" % [crop_id, stage])
				var base_y := (crop.offset.y + crop.texture.get_height() * 0.5) * 0.5
				_assert_true(absf(base_y - 6.0) < 0.01, "%s stage %d roots inside soil centre (base=%.2f)" % [crop_id, stage, base_y])

	_assert_eq(seed0_paths.size(), 4, "All 4 yard crops have distinct stage-0 sown seed sprites")

	gs.farm_plots[pid] = {"crop": "carrot", "stage": 1, "growth": 0.0, "watered": false}
	plot.call("_refresh_visual")
	_assert_true(soil.texture != null and soil.texture.resource_path.ends_with("soil_planted.png"), "Unwatered planted bed uses soil_planted.png")
	gs.farm_plots[pid] = {"crop": "carrot", "stage": 1, "growth": 0.0, "watered": true}
	plot.call("_refresh_visual")
	_assert_true(soil.texture != null and soil.texture.resource_path.ends_with("soil_wet.png"), "Watered bed uses soil_wet.png")

	plot.queue_free()
	gs.farm_plots.erase(pid)
	await process_frame

	# Indoor furniture: no reticle box / magnifying glass on DiningTable, chairs sit, BedRed lies under quilt!
	gs.reset_new_game("家具测试", "boy", "spring", "sunny")
	var interior := (load("res://scenes/world/cottage_interior.tscn") as PackedScene).instantiate()
	root.add_child(interior)
	await process_frame
	var p := interior.get_node("YSortRoot/Player") as CharacterBody2D
	var table := interior.get_node("YSortRoot/DiningTable") as Node2D
	p.global_position = table.global_position + Vector2(18, 0)
	p.set("facing", Vector2.LEFT)
	p.set("facing_dir_name", "left")
	p.call("_update_finder_position")
	await physics_frame
	await physics_frame
	p.call("_refresh_interactable")
	var p_ret := p.get_node_or_null("TargetReticle") as Node2D
	var p_icon := p.get_node_or_null("PromptIcon") as Sprite2D
	_assert_true(p_ret == null or not p_ret.visible, "No ugly TargetReticle box near DiningTable")
	_assert_true(p_icon == null or not p_icon.visible, "No magnifying-glass PromptIcon clutter near DiningTable")

	var chair1 := interior.get_node_or_null("YSortRoot/WoodChair_1") as Node2D
	_assert_true(chair1 != null and chair1.has_method("interact"), "WoodChair_1 is an interactive ChairInteractable")
	chair1.call("interact", p)
	await process_frame
	_assert_true(bool(p.get("is_sitting")), "Interacting with WoodChair_1 seats the player")
	_assert_eq(str(p.get("facing_dir_name")), "right", "WoodChair_1 faces player right toward DiningTable")
	p.call("exit_seat", true)
	_assert_true(not bool(p.get("is_sitting")), "exit_seat stands the player back up")

	var bed := interior.get_node_or_null("YSortRoot/BedRed") as Node2D
	bed.call("interact", p)
	await process_frame
	_assert_true(bool(p.get("is_lying_in_bed")), "Interacting with BedRed tucks the player into bed")
	var quilt := p.get_node_or_null("BedQuiltOverlay") as Sprite2D
	_assert_true(quilt != null and quilt.visible, "BedQuiltOverlay covers player legs in bed")
	dm.force_close()
	p.call("exit_seat", true)
	_assert_true(not bool(p.get("is_lying_in_bed")), "Standing up from bed clears lying state")

	interior.queue_free()
	await process_frame

	# Modern smartphone essay was intentionally removed from mailbox/bed/companion menus in favor of the daily mail system.
	var sd := load("res://scripts/utils/story_data.gd")
	for entry_id in ["facility_bed", "facility_mailbox", "companion_yard_chat"]:
		var entry_node: Dictionary = sd.get_story(entry_id)
		var has_link := false
		for ch in (entry_node.get("choices", []) as Array):
			if str(ch.get("next_id", "")) == "story_midnight_goodnight":
				has_link = true
				break
		_assert_true(not has_link, "%s no longer exposes out-of-place story_midnight_goodnight choice" % entry_id)
	gs.set_clock(20 * 60 + 30)
	var eve_greet: Dictionary = sd.get_story("companion_yard_greet")
	var has_eve_link := false
	for ch in (eve_greet.get("choices", []) as Array):
		if str(ch.get("next_id", "")) == "story_midnight_goodnight":
			has_eve_link = true
			break
	_assert_true(not has_eve_link, "Evening companion_yard_greet no longer exposes story_midnight_goodnight")
	var mn_story: Dictionary = sd.get_story("story_midnight_goodnight")
	var mn_pages: Array = mn_story.get("pages", [])
	_assert_eq(mn_pages.size(), 9, "story_midnight_goodnight has all 9 pages")
	var mn_joined := ""
	for pg in mn_pages:
		mn_joined += str(pg.get("text", ""))
	_assert_true("手机砸脸上了" in mn_joined and "难道我们明天不见了" in mn_joined and "越来越喜欢这种感觉" in mn_joined, "story_midnight_goodnight preserves key beats")
	var aff_before_mn := int(gs.affection)
	dm.apply_choice_effects(mn_story)
	_assert_true(bool(gs.get_flag("seen_midnight_goodnight", false)), "seen_midnight_goodnight flag set after reading")
	_assert_eq(int(gs.affection), aff_before_mn + 2, "First read of story_midnight_goodnight grants +2 affection")


func _grow_to_maturity(gs: Node, plot_id: String) -> void:
	# Crops grow one stage per watered day: water, sleep, repeat.
	for _i in range(gs.FARM_MAX_STAGE + 1):
		var plot: Dictionary = gs.get_farm_plot(plot_id)
		if plot.is_empty() or int(plot.get("stage", 0)) >= gs.FARM_MAX_STAGE:
			return
		gs.water_crop(plot_id)
		gs.advance_farm_day()


func _count_diff_pixels(img_a: Image, img_b: Image) -> int:
	if img_a == null or img_b == null:
		return 0
	var w := mini(img_a.get_width(), img_b.get_width())
	var h := mini(img_a.get_height(), img_b.get_height())
	var diffs := 0
	for y in range(h):
		for x in range(w):
			if not img_a.get_pixel(x, y).is_equal_approx(img_b.get_pixel(x, y)):
				diffs += 1
	return diffs


func _extract_frame_image(sf: SpriteFrames, anim: String, idx: int) -> Image:
	var tex := sf.get_frame_texture(anim, idx)
	if tex is AtlasTexture:
		var at := tex as AtlasTexture
		if at.atlas != null and at.atlas.get_image() != null:
			return at.atlas.get_image().get_region(Rect2i(at.region))
	return tex.get_image() if tex != null else null


func _test_stardew_hud_title_walk_and_map_polish() -> void:
	# 1. Two-stage TitleScreen & Traveler Registry interactive checks
	gs.reset_new_game("林阳", "boy", "spring", "sunny")
	var ts := (load("res://scenes/ui/title_screen.tscn") as PackedScene).instantiate()
	root.add_child(ts)
	await process_frame
	var main_layer := ts.get_node_or_null("MainMenuLayer") as Control
	var c_modal := ts.get_node_or_null("CreationModal") as Control
	_assert_true(main_layer != null and main_layer.visible and c_modal != null and not c_modal.visible, "TitleScreen Stage 1 shows MainMenuLayer and hides CreationModal")
	ts.call("open_creation_modal")
	await process_frame
	_assert_true(c_modal.visible and not main_layer.visible, "Clicking New Story opens CreationModal and hides MainMenuLayer")
	var char_prev := ts.get_node_or_null("CreationModal/Panel/Margin/MainVBox/ContentRow/StageCard/StageCanvas/CharPreview") as AnimatedSprite2D
	var comp_prev := ts.get_node_or_null("CreationModal/Panel/Margin/MainVBox/ContentRow/StageCard/StageCanvas/CompanionPreview") as AnimatedSprite2D
	_assert_true(char_prev != null and char_prev.sprite_frames != null, "Traveler Registry mounts CharPreview frames")
	_assert_true(comp_prev != null and comp_prev.sprite_frames != null, "Traveler Registry mounts CompanionPreview frames")
	var name_in := ts.get_node_or_null("CreationModal/Panel/Margin/MainVBox/ContentRow/RightCol/NameRow/PlayerNameInput") as LineEdit
	var prev_name := name_in.text
	ts.call("_on_random_name_pressed")
	_assert_true(name_in.text != prev_name and not name_in.text.is_empty(), "RandomNameButton picks a new pastoral name")
	var hair_row := ts.get_node_or_null("CreationModal/Panel/Margin/MainVBox/ContentRow/RightCol/HairBox/HairRow")
	_assert_true(hair_row != null and hair_row.get_child_count() == 6, "Traveler Registry builds all 6 hair buttons")
	ts.call("_select_hair_style", "longhair", false)
	_assert_eq(str(ts.get("_selected_outfit_style")), "classic", "Selecting hairstyle in classic mode keeps classic style")
	_assert_eq(str(ts.get("_selected_hair_style")), "longhair", "Selected hairstyle updates to longhair")
	ts.call("_select_outfit_style", "sunnyside", false)
	_assert_eq(str(ts.get("_selected_outfit_style")), "sunnyside", "StyleSunnysideButton switches to sunnyside style")
	ts.call("_select_outfit_style", "classic", false)
	_assert_eq(str(ts.get("_selected_outfit_style")), "classic", "StyleClassicButton restores classic style")
	ts.call("_on_pick_season", "autumn")
	_assert_eq(gs.current_season, "autumn", "Traveler Registry season button updates live season to autumn")
	ts.call("close_creation_modal")
	_assert_true(main_layer.visible and not c_modal.visible, "Closing CreationModal returns to Stage 1 MainMenuLayer")
	ts.queue_free()
	await process_frame

	# 2. Character & Villager 8-frame walk + 4-frame breathing idle pixel verification
	var helper := load("res://scripts/utils/character_sprite_helper.gd")
	var sf_sets := {
		"boy": helper.load_gender_frames("boy"),
		"girl": helper.load_gender_frames("girl"),
		"station_master": helper.load_character_frames("station_master"),
		"painter": helper.load_character_frames("painter"),
		"florist": helper.load_character_frames("florist"),
		"grandma": helper.load_character_frames("grandma"),
	}
	for cid in sf_sets.keys():
		var sf: SpriteFrames = sf_sets[cid]
		_assert_true(sf != null, "SpriteFrames loaded for " + str(cid))
		for d in ["down", "up", "left", "right"]:
			_assert_eq(sf.get_frame_count("idle_" + d), 4, "%s idle_%s has 4 breathing frames" % [cid, d])
			_assert_true(sf.get_animation_loop("idle_" + d), "%s idle_%s loops" % [cid, d])
			_assert_eq(sf.get_frame_count("walk_" + d), 8, "%s walk_%s has 8 stride frames" % [cid, d])
			_assert_true(sf.get_animation_loop("walk_" + d), "%s walk_%s loops" % [cid, d])
		for side_d in ["walk_left", "walk_right"]:
			var f0 := _extract_frame_image(sf, side_d, 0)
			var f1 := _extract_frame_image(sf, side_d, 1)
			var f2 := _extract_frame_image(sf, side_d, 2)
			var f4 := _extract_frame_image(sf, side_d, 4)
			var f5 := _extract_frame_image(sf, side_d, 5)
			_assert_true(_count_diff_pixels(f0, f1) >= 25, "%s %s f0 vs f1 has distinct stride pixels" % [cid, side_d])
			_assert_true(_count_diff_pixels(f0, f2) >= 50, "%s %s f0 vs f2 passing knee differs significantly" % [cid, side_d])
			_assert_true(_count_diff_pixels(f0, f4) >= 60, "%s %s f0 vs f4 opposite scissor stride differs significantly" % [cid, side_d])
			_assert_true(_count_diff_pixels(f1, f5) >= 60, "%s %s f1 vs f5 opposite arm/leg swing differs significantly" % [cid, side_d])

	# 3. Pastoral tileset rows 6..8, crossroad inner corners, fence end caps & evening warm lights
	var p_ts := load("res://assets/tilesets/pastoral_tileset.tres") as TileSet
	_assert_true(p_ts != null, "pastoral_tileset.tres loads")
	var p_atlas := p_ts.get_source(0) as TileSetAtlasSource
	_assert_true(p_atlas != null and p_atlas.has_tile(Vector2i(0, 6)) and p_atlas.has_tile(Vector2i(4, 6)), "pastoral_tileset includes Row 6 outer & inner dirt corners")
	_assert_true(p_atlas != null and p_atlas.has_tile(Vector2i(0, 7)) and p_atlas.has_tile(Vector2i(4, 7)), "pastoral_tileset includes Row 7 bank corners & flora")
	_assert_true(p_atlas != null and p_atlas.has_tile(Vector2i(0, 8)) and p_atlas.has_tile(Vector2i(1, 8)), "pastoral_tileset includes Row 8 fence end & corner posts")

	gs.reset_new_game("光影测试", "boy", "spring", "sunny")
	gs.set_clock(9 * 60 + 30)
	var yard := (load("res://scenes/world/cottage_yard.tscn") as PackedScene).instantiate()
	root.add_child(yard)
	await process_frame
	var y_ground := yard.get_node_or_null("GroundLayer") as TileMapLayer
	var y_decor := yard.get_node_or_null("DecorLayer") as TileMapLayer
	_assert_eq(y_ground.get_cell_atlas_coords(Vector2i(70, 36)), Vector2i(4, 6), "cottage_yard (70,36) uses T_DIRT_INNER_NW")
	_assert_eq(y_ground.get_cell_atlas_coords(Vector2i(71, 36)), Vector2i(5, 6), "cottage_yard (71,36) uses T_DIRT_INNER_NE")
	_assert_eq(y_ground.get_cell_atlas_coords(Vector2i(67, 37)), Vector2i(6, 6), "cottage_yard (67,37) uses T_DIRT_INNER_SW")
	_assert_eq(y_ground.get_cell_atlas_coords(Vector2i(68, 37)), Vector2i(7, 6), "cottage_yard (68,37) uses T_DIRT_INNER_SE")
	_assert_eq(y_decor.get_cell_atlas_coords(Vector2i(57, 42)), Vector2i(0, 8), "cottage_yard fence south end uses T_FENCE_END_S")

	var w_lights := yard.get_node_or_null("WorldLights") as Node2D
	_assert_true(w_lights != null and w_lights.get_child_count() >= 5, "cottage_yard mounts WorldLights warm glow sprites")
	var lamp0 := w_lights.get_child(0) as Sprite2D
	var day_alpha := lamp0.modulate.a
	gs.set_clock(19 * 60 + 30)
	await process_frame
	var night_alpha := lamp0.modulate.a
	_assert_true(day_alpha < 0.12 and night_alpha > 0.30, "WorldLights warm glow brightens from daytime (%.2f) to evening (%.2f)" % [day_alpha, night_alpha])

	# 4. Winter tree visuals & seasonal switching regression check
	var yard_oak := yard.get_node_or_null("YSortRoot/OakTree_1")
	var yard_oak_spr := yard_oak.get_node_or_null("MainSprite") as AnimatedSprite2D if yard_oak != null else null
	var orchard := yard.get_node("YSortRoot/TimberTree_1/MainSprite") as AnimatedSprite2D
	var spring_scale := orchard.scale
	for season_anim in ["default", "winter"]:
		_assert_eq(orchard.sprite_frames.get_frame_count(season_anim), 4, season_anim + " orchard idle frames")
		var frame := orchard.sprite_frames.get_frame_texture(season_anim, 0) as AtlasTexture
		_assert_true(frame != null and Rect2(Vector2.ZERO, frame.atlas.get_size()).encloses(frame.region), "Orchard tree fits atlas")
		_assert_true(is_zero_approx(orchard.offset.y + 0.5 * frame.get_height()), "Orchard tree pivots at its roots")
	_assert_true(yard_oak_spr != null and yard_oak_spr.sprite_frames.has_animation("winter"), "OakTree_1 has dedicated winter animation")
	_assert_eq(str(yard_oak_spr.animation), "default", "OakTree_1 plays default canopy in spring")
	_assert_true(yard_oak_spr.material != null, "OakTree_1 uses seasonal shader in spring")
	gs.set_season("winter", false)
	await process_frame
	_assert_eq(str(yard_oak_spr.animation), "winter", "OakTree_1 switches to bare/snow winter animation in winter")
	_assert_eq(orchard.scale, spring_scale, "Orchard tree keeps the same scale in snow")
	_assert_eq(str(orchard.animation), "winter", "Orchard tree uses snowy row")
	_assert_true(yard_oak_spr.material == null, "OakTree_1 bypasses bleaching shader in winter")
	gs.set_season("spring", false)
	await process_frame
	_assert_eq(str(yard_oak_spr.animation), "default", "OakTree_1 restores default animation when returning to spring")

	var winter_tex_paths := [
		"res://assets/sprites/props/winter/tall_pine_winter.png",
		"res://assets/sprites/props/winter/tall_cypress_winter.png",
		"res://assets/sprites/props/winter/tree_spruce_winter.png",
		"res://assets/sprites/props/winter/oak_tree_winter.png",
		"res://assets/sprites/props/winter/cherry_tree_winter.png",
		"res://assets/sprites/props/winter/tall_oak_winter.png",
		"res://assets/sprites/props/winter/tall_cherry_winter.png",
		"res://assets/sprites/props/winter/tall_broadleaf_winter.png",
		"res://assets/sprites/props/winter/forest_oak_winter.png",
		"res://assets/sprites/props/winter/tree_sapling_winter.png",
		"res://assets/sprites/props/winter/tree_01_winter_strip4.png",
		"res://assets/sprites/props/winter/tree_02_winter_strip4.png",
	]
	for wp in winter_tex_paths:
		var wtex := load(wp) as Texture2D
		_assert_true(wtex != null, "Winter tree texture loads: " + wp)
		if wtex != null and wtex.get_image() != null:
			var wimg := wtex.get_image()
			var opaque_cnt := 0
			var dark_cnt := 0
			var snow_cnt := 0
			for yy in range(wimg.get_height()):
				for xx in range(wimg.get_width()):
					var pc := wimg.get_pixel(xx, yy)
					if pc.a >= 0.7:
						opaque_cnt += 1
						var l := pc.r * 0.299 + pc.g * 0.587 + pc.b * 0.114
						if l < 0.48:
							dark_cnt += 1
						elif l > 0.78:
							snow_cnt += 1
			_assert_true(opaque_cnt > 50 and dark_cnt >= int(opaque_cnt * 0.15) and snow_cnt >= int(opaque_cnt * 0.10), "Winter tree %s has both dark bark/needle contrast (%d) and snow caps (%d)" % [wp.get_file(), dark_cnt, snow_cnt])

	yard.queue_free()
	await process_frame


func _test_project_bootable() -> void:
	# The shipped project must boot on a clean checkout: every autoload must
	# point at a file that exists, and scratch dirs (.mcp/) are gitignored so a
	# reference to them breaks everyone else's checkout.
	var cfg := FileAccess.get_file_as_string("res://project.godot")
	_assert_true(not cfg.is_empty(), "project.godot readable")
	_assert_true(not cfg.contains(".mcp/"), "project.godot does not reference the MCP scratch dir")
	var version := str(ProjectSettings.get_setting("application/config/version", ""))
	var presets := ConfigFile.new()
	_assert_eq(presets.load("res://export_presets.cfg"), OK, "Export presets readable")
	for key in ["application/file_version", "application/product_version"]:
		_assert_eq(presets.get_value("preset.0.options", key), version + ".0", "Windows version agrees with the title")
	var installer := FileAccess.get_file_as_string("res://tools/installer/cozyzone.iss")
	_assert_true(installer.contains('#define AppVersion "%s"' % version), "Installer version agrees with the title")
	for line in cfg.split("\n"):
		var t := line.strip_edges()
		if not t.contains("=\"*res://"):
			continue
		var parts := t.split("\"")
		if parts.size() < 2:
			continue
		var path := str(parts[1]).trim_prefix("*")
		_assert_true(ResourceLoader.exists(path), "autoload script exists: %s" % path)


func _test_valid_node_table() -> void:
	# res://resources/valid_nodes.json gates every gather/chest/flower id on the
	# server. If a scene gains a node and the table is not regenerated, legit
	# gathering would be refused — so the table must match the scenes exactly.
	var raw := FileAccess.get_file_as_string("res://resources/valid_nodes.json")
	_assert_true(not raw.is_empty(), "valid_nodes.json is shipped")
	var table: Variant = JSON.parse_string(raw)
	_assert_true(typeof(table) == TYPE_DICTIONARY, "valid_nodes.json parses as a dictionary")
	if typeof(table) != TYPE_DICTIONARY:
		return
	var dict := table as Dictionary
	var scenes_ok := 0
	for scene_id in dict.keys():
		var path := "res://scenes/world/%s.tscn" % str(scene_id)
		var text := FileAccess.get_file_as_string(path)
		_assert_true(not text.is_empty(), "scene %s backing the node table exists" % str(scene_id))
		if text.is_empty():
			continue
		var entry := dict[scene_id] as Dictionary
		# Every node block that declares a kind (or leans on the script default
		# through node_id) must appear in exactly one of the three lists.
		var kind_count := 0
		for block in text.split("[node "):
			if block.contains("\nkind = ") or block.contains("\nnode_id = "):
				kind_count += 1
		var flower_count := 0
		for line in text.split("\n"):
			if line.begins_with("flower_id = "):
				flower_count += 1
		_assert_eq((entry.get("gather", []) as Array).size() + (entry.get("chests", []) as Array).size()
			+ (entry.get("facilities", []) as Array).size(),
			kind_count, "node table gather+chest+facility count matches %s.tscn (rerun tools/generate_valid_nodes.py)" % str(scene_id))
		_assert_eq((entry.get("flowers", []) as Array).size(), flower_count,
			"node table flower count matches %s.tscn" % str(scene_id))
		# An id the client can send must be in the table, or the harvest is
		# refused on a real server ("Unknown gather id"). This caught nodes that
		# rely on the script's default kind instead of overriding it.
		var all_ids: Array = (entry.get("gather", []) as Array) + (entry.get("chests", []) as Array) + (entry.get("facilities", []) as Array)
		for line in text.split("\n"):
			if not line.begins_with("node_id = \""):
				continue
			var nid := line.trim_prefix("node_id = \"").trim_suffix("\"")
			_assert_true(nid in all_ids, "%s: node id '%s' is in the table" % [str(scene_id), nid])
		scenes_ok += 1
	_assert_true(scenes_ok >= 9, "node table covers every scene with gatherables (%d)" % scenes_ok)


func _test_fishing_minigame_guards() -> void:
	# A cast is a timed modal: the play band must sit on its track, the overlap
	# box must follow the sprite, non-finite difficulty must not poison the HUD,
	# a settled overlay must never restart, and Esc must end a cast the pause
	# menu refuses to touch (it returned early on a foreign modal).
	_reset_ui_state()
	var packed := load("res://scenes/ui/fishing_minigame.tscn") as PackedScene
	_assert_true(packed != null, "fishing minigame scene loads")
	if packed == null:
		return
	var saved_skill: int = int(gs.skills.get("fishing", 0))
	var saved_luck: float = float(gs.daily_luck)
	gs.skills["fishing"] = 0
	gs.daily_luck = 0.0

	var mini := packed.instantiate()
	root.add_child(mini)
	await process_frame
	mini.set_process(false)
	var emissions: Array = []
	mini.connect("finished", func(success: bool, _fid: String, perfect: bool) -> void:
		emissions.append([success, perfect])
	)
	mini.call("start", "fish", "鲜鱼", 0.5)
	_assert_true(bool(gs.has_open_modal()), "A cast owns a modal key")
	var track: Control = mini.get_node("Root/Panel/TrackBg")
	var bar: Control = mini.get_node("Root/Panel/Bar")
	var fish: Control = mini.get_node("Root/Panel/Fish")
	var track_h: float = float(mini.get("TRACK_H"))
	var bar_h: float = float(mini.get("_bar_h"))
	_assert_true(absf(track_h - track.size.y) < 0.5, "Fishing track height matches its node")
	mini.set("_bar_y", 0.0)
	mini.call("_apply_layout")
	_assert_true(absf(bar.position.y - track.position.y) < 0.5, "Fishing rod starts at the track top, not above it")
	mini.set("_bar_y", track_h - bar_h)
	mini.call("_apply_layout")
	_assert_true(absf((bar.position.y + bar.size.y) - (track.position.y + track.size.y)) < 0.5,
		"Fishing rod reaches the track bottom")
	var fish_h: float = float(mini.get("_fish_h"))
	_assert_true(absf(fish_h - fish.size.y) < 0.5, "Fishing overlap box follows the fish sprite height")
	mini.set("_fish_y", track_h - fish_h)
	mini.call("_apply_layout")
	_assert_true(fish.position.y + fish.size.y <= track.position.y + track.size.y + 0.5,
		"The fish is never drawn past the track bottom")

	# NaN slips through clampf(): one bad difficulty used to poison the rod, the
	# fish, progress and the "%d%%" label for the whole 16 s while every frame
	# spammed Control::set_size.
	var nan_mini := packed.instantiate()
	root.add_child(nan_mini)
	await process_frame
	nan_mini.set_process(false)
	nan_mini.call("start", "fish", "鲜鱼", NAN)
	nan_mini.call("_process", 0.016)
	_assert_true(is_finite(float(nan_mini.get("difficulty"))), "A NaN difficulty is sanitised")
	_assert_true(is_finite(float(nan_mini.get("_progress"))), "A NaN difficulty does not poison progress")
	_assert_true(str(nan_mini.get_node("Root/Panel/TimeLabel").text).length() <= 5,
		"A NaN difficulty does not print a garbage percentage")
	nan_mini.call("force_resolve", false)
	await process_frame
	await process_frame

	# One cast per overlay: a second start reset the live cast, and a start after
	# force_resolve revived a node already queued for deletion (its waiter never
	# saw `finished`, and the modal was re-armed with nobody to clear it).
	mini.call("_process", 0.016)
	var progress_before: float = float(mini.get("_progress"))
	mini.call("start", "starfish", "海星", 0.9)
	_assert_eq(str(mini.get("fish_id")), "fish", "A second start cannot hijack the running cast")
	_assert_true(absf(float(mini.get("_progress")) - progress_before) < 0.0001, "A second start does not reset progress")
	# A timed challenge must not run while the window is in the background.
	mini.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	mini.call("_process", 0.05)
	_assert_true(absf(float(mini.get("_progress")) - progress_before) < 0.0001, "An unfocused window freezes the cast")
	mini.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)

	# Esc: the pause menu bails on a foreign modal, so the cast has to settle
	# itself instead of swallowing the key for the rest of the challenge.
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.physical_keycode = KEY_ESCAPE
	esc.pressed = true
	Input.parse_input_event(esc)
	await process_frame
	await process_frame
	_assert_eq(emissions.size(), 1, "Esc settles the cast exactly once")
	_assert_true(emissions.size() == 1 and not bool(emissions[0][0]), "Esc counts as a lost fish")
	_assert_true(not bool(gs.has_open_modal()), "Esc releases the cast modal")
	await process_frame
	_assert_true(not is_instance_valid(mini), "Esc frees the overlay")
	var esc_up := InputEventKey.new()
	esc_up.keycode = KEY_ESCAPE
	esc_up.physical_keycode = KEY_ESCAPE
	esc_up.pressed = false
	Input.parse_input_event(esc_up)
	await process_frame

	var resolved := packed.instantiate()
	root.add_child(resolved)
	await process_frame
	resolved.set_process(false)
	resolved.call("start", "fish", "鲜鱼", 0.5)
	resolved.call("force_resolve", true)
	resolved.call("start", "starfish", "海星", 0.9)
	_assert_true(not bool(resolved.get("active")), "A settled minigame cannot start a new cast")
	_assert_true(not bool(gs.has_open_modal()), "A settled minigame does not re-arm its modal")
	await process_frame
	await process_frame
	_assert_true(not is_instance_valid(resolved), "The settled minigame frees itself")
	gs.skills["fishing"] = saved_skill
	gs.daily_luck = saved_luck
	_reset_ui_state()


func _test_fishing_pauses() -> void:
	# A timed challenge must freeze with the game: the pause menu used to let the
	# fish escape while the player was away.
	var packed := load("res://scenes/ui/fishing_minigame.tscn") as PackedScene
	_assert_true(packed != null, "fishing minigame scene loads")
	if packed == null:
		return
	var mini := packed.instantiate()
	root.add_child(mini)
	await create_timer(0.1).timeout
	mini.call("start", "fish", "鲜鱼", 1.0)
	await create_timer(0.25).timeout
	var before: float = float(mini.get("_progress"))
	paused = true
	await create_timer(0.7).timeout
	var during: float = float(mini.get("_progress"))
	paused = false
	mini.queue_free()
	_assert_true(absf(during - before) < 0.01,
		"the fishing minigame freezes while paused (%.4f -> %.4f)" % [before, during])


func _test_security_limits_match_docs() -> void:
	# The deployment README states the anti-cheat limits; if someone changes a
	# constant without updating the doc, operators get a false picture.
	var nm := root.get_node("NetworkManager")
	var doc := FileAccess.get_file_as_string("res://deploy/README_SERVER.md")
	_assert_true(not doc.is_empty(), "README_SERVER.md readable for the limits check")
	var pairs := [
		["采集 ≤%d" % int(nm.get("MAX_GATHER_AMOUNT")), "gather amount"],
		["矿石/史莱姆 ≤%d" % int(nm.get("MAX_MINE_AMOUNT")), "mine amount"],
		["宝箱物品 ≤%d" % int(nm.get("MAX_CHEST_ITEM_AMOUNT")), "chest item amount"],
		["金币 ≤%d" % int(nm.get("MAX_CHEST_COINS")), "chest coin amount"],
		["10 秒最多 %d 次" % int(nm.get("MAX_GRANTS_PER_WINDOW")), "grant window"],
		["%d 次/10 秒" % int(nm.get("MAX_FLOWER_PICKS_PER_WINDOW")), "flower window"],
		["单次金币 +%d" % int(nm.get("MAX_SNAPSHOT_COIN_GAIN")), "snapshot coins"],
		["每件物品 +%d" % int(nm.get("MAX_SNAPSHOT_ITEM_GAIN")), "snapshot items"],
		["好感 +%d" % int(nm.get("MAX_SNAPSHOT_AFFECTION_GAIN")), "snapshot affection"],
		["采过的花 %d" % int(nm.get("MAX_PICKED_FLOWERS")), "flower capacity"],
		["开过的宝箱 %d" % int(nm.get("MAX_OPENED_CHESTS")), "chest capacity"],
		["摆放设备 %d" % int(nm.get("MAX_PLACED_MACHINES")), "machine capacity"],
		["农田记录 %d" % int(nm.get("MAX_FARM_PLOTS")), "farm plot capacity"],
		["冷却夹在 5–%d 秒" % int(nm.get("MAX_GATHER_COOLDOWN_SEC")), "gather cooldown cap"],
		["回填 +%d 体力" % int(nm.get("MAX_SNAPSHOT_ENERGY_GAIN")), "snapshot energy gain"],
		["各 %d" % int(nm.get("MAX_FLOOR_ENTRIES")), "floor entry capacity"],
		["1..%d" % int(nm.get("MAX_MINE_FLOOR_NUM")), "mine floor clamp"],
		["最多同时跟踪 %d 层" % int(nm.get("MAX_TRACKED_MINE_FLOORS")), "tracked floors"],
		["各最多 %d 个键" % int(nm.get("MAX_SNAPSHOT_GIFTS")), "gift map cap"],
		["剧情标记最多 %d 个" % int(nm.get("MAX_SNAPSHOT_FLAGS")), "flag map cap"],
		["任务列表最多保留 %d 条" % int(nm.get("MAX_SNAPSHOT_QUESTS")), "quest list cap"],
		["每项技能 XP +%d" % int(nm.get("MAX_SNAPSHOT_SKILL_XP")), "skill xp cap"],
	]
	for pair in pairs:
		_assert_true(doc.contains(str(pair[0])), "README documents the shipped %s limit (%s)" % [str(pair[1]), str(pair[0])])


func _test_tool_ownership() -> void:
	gs.reset_new_game("工具测试", "boy", "spring")
	_assert_true(gs.owned_tools == gs.STARTER_TOOLS, "New game starts with only the three farming tools")
	_assert_true(not bool(gs.has_tool("axe")), "New game does not own the axe")
	_assert_true(not bool(gs.set_active_tool("axe")), "Switching to a locked tool is refused")
	_assert_eq(gs.active_tool, "seed", "Refused switch keeps the seed tool active")

	var story_data_script := load("res://scripts/utils/story_data.gd")
	var hub: Dictionary = story_data_script.get_story("npc_lumberjack_hub")
	_assert_eq(str(hub.get("give_tool", "")), "axe", "Lumberjack hub hands over the axe")
	dm._apply_node_effects(hub)
	_assert_true(bool(gs.has_tool("axe")), "Dialogue give_tool unlocks the axe")

	gs.add_coins(500)
	var coins_before_buy := int(gs.coins)
	_assert_true(bool(gs.buy_tool("pickaxe")), "Blacksmith shop sells the pickaxe")
	_assert_eq(gs.coins, coins_before_buy - gs.get_tool_price("pickaxe"), "Buying a tool charges its listed price")
	_assert_true(not bool(gs.buy_tool("pickaxe")), "Buying an already owned tool is refused")
	gs.coins = 10
	_assert_true(not bool(gs.buy_tool("rod")), "Buying without enough coins is refused")
	_assert_true(not bool(gs.has_tool("rod")), "Failed purchase leaves the rod locked")

	var pose_player := (load("res://scenes/entities/player.tscn") as PackedScene).instantiate()
	root.add_child(pose_player)
	await process_frame
	gs.set_active_tool("axe")
	var pose_sprite := pose_player.get_node_or_null("HeldToolSprite") as Sprite2D
	var poses_ok := pose_sprite != null
	if pose_sprite != null:
		for facing_dir in ["down", "up", "left", "right"]:
			pose_player.set("facing_dir_name", str(facing_dir))
			pose_player.call("_refresh_held_tool")
			poses_ok = poses_ok and pose_sprite.position.y >= -10.0 and pose_sprite.position.y <= -4.0 and pose_sprite.scale.x <= 0.5
	_assert_true(poses_ok, "Held tool sits at hand height (not above the head or at the feet) and hand size in every facing")
	pose_player.queue_free()
	await process_frame

	# A pre-v0.3 save has no owned_tools field: it must keep every tool.
	var legacy_path := "user://verify_legacy_tool_save.json"
	sm.save_game(Vector2(180, 210), TEST_SAVE_PATH)
	var legacy_data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEST_SAVE_PATH))
	legacy_data.erase("owned_tools")
	var legacy_file := FileAccess.open(legacy_path, FileAccess.WRITE)
	legacy_file.store_string(JSON.stringify(legacy_data))
	legacy_file.close()
	gs.reset_new_game("旧档", "boy", "spring")
	var legacy_res: Dictionary = sm.load_game(legacy_path)
	_assert_true(bool(legacy_res.get("ok", false)), "Legacy save without owned_tools still loads")
	_assert_true(gs.owned_tools == gs.TOOL_ORDER, "Legacy save without owned_tools keeps every tool")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(legacy_path))
	gs.reset_new_game("工具测试", "boy", "spring")
