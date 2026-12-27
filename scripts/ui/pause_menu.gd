extends CanvasLayer

# The HUD's 委托/行囊 buttons are mouse-only and their hotkeys (J/B) are
# keyboard-only, so a gamepad player had no way to open either overlay. The
# pause menu already grabs focus when Start opens it, so it hosts both entries.
signal backpack_requested
signal journal_requested

var _player: CharacterBody2D = null
var _syncing_ui: bool = false

@onready var status_label: Label = $Root/CenterPanel/Margin/VBox/StatusLabel
@onready var save_btn: Button = $Root/CenterPanel/Margin/VBox/SaveButton
@onready var resume_btn: Button = $Root/CenterPanel/Margin/VBox/ResumeButton
@onready var bag_btn: Button = $Root/CenterPanel/Margin/VBox/BagButton
@onready var journal_btn: Button = $Root/CenterPanel/Margin/VBox/JournalButton
@onready var title_btn: Button = $Root/CenterPanel/Margin/VBox/ReturnTitleButton
@onready var bgm_slider: HSlider = $Root/CenterPanel/Margin/VBox/BGMRow/BGMSlider
@onready var bgm_val_label: Label = $Root/CenterPanel/Margin/VBox/BGMRow/BGMValueLabel
@onready var sfx_slider: HSlider = $Root/CenterPanel/Margin/VBox/SFXRow/SFXSlider
@onready var sfx_val_label: Label = $Root/CenterPanel/Margin/VBox/SFXRow/SFXValueLabel
@onready var mute_btn: Button = $Root/CenterPanel/Margin/VBox/MuteToggleButton
@onready var spring_btn: Button = $Root/CenterPanel/Margin/VBox/SeasonRow/SpringButton
@onready var summer_btn: Button = $Root/CenterPanel/Margin/VBox/SeasonRow/SummerButton
@onready var autumn_btn: Button = $Root/CenterPanel/Margin/VBox/SeasonRow/AutumnButton
@onready var winter_btn: Button = $Root/CenterPanel/Margin/VBox/SeasonRow/WinterButton
@onready var season_auto_btn: Button = $Root/CenterPanel/Margin/VBox/SeasonAutoButton
@onready var sunny_btn: Button = $Root/CenterPanel/Margin/VBox/WeatherRow/SunnyButton
@onready var overcast_btn: Button = $Root/CenterPanel/Margin/VBox/WeatherRow/OvercastButton
@onready var rainy_btn: Button = $Root/CenterPanel/Margin/VBox/WeatherRow/RainyButton
@onready var storm_btn: Button = $Root/CenterPanel/Margin/VBox/WeatherRow/StormButton
@onready var light_snow_btn: Button = $Root/CenterPanel/Margin/VBox/SnowWeatherRow/LightSnowButton
@onready var heavy_snow_btn: Button = $Root/CenterPanel/Margin/VBox/SnowWeatherRow/HeavySnowButton
@onready var weather_auto_btn: Button = $Root/CenterPanel/Margin/VBox/WeatherAutoButton


func _ready() -> void:
	preload("res://scripts/ui/harvest_skin.gd").skin_modal($Root)
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_display_button()
	_build_accessibility_controls()
	_build_sandbox_toggle()
	_build_wipe_button()
	save_btn.pressed.connect(_on_save_pressed)
	resume_btn.pressed.connect(_on_resume_pressed)
	bag_btn.pressed.connect(_on_bag_pressed)
	journal_btn.pressed.connect(_on_journal_pressed)
	title_btn.pressed.connect(_on_return_title_pressed)
	bgm_slider.value_changed.connect(_on_bgm_slider_changed)
	sfx_slider.value_changed.connect(_on_sfx_slider_changed)
	mute_btn.pressed.connect(_on_mute_toggled)
	AudioManager.audio_settings_changed.connect(_sync_audio_controls)
	spring_btn.pressed.connect(_on_pick_season.bind("spring"))
	summer_btn.pressed.connect(_on_pick_season.bind("summer"))
	autumn_btn.pressed.connect(_on_pick_season.bind("autumn"))
	winter_btn.pressed.connect(_on_pick_season.bind("winter"))
	season_auto_btn.pressed.connect(_on_toggle_season_auto)
	GameState.season_changed.connect(_on_season_state_changed)
	sunny_btn.pressed.connect(_on_pick_weather.bind("sunny"))
	overcast_btn.pressed.connect(_on_pick_weather.bind("overcast"))
	rainy_btn.pressed.connect(_on_pick_weather.bind("rainy"))
	storm_btn.pressed.connect(_on_pick_weather.bind("thunderstorm"))
	light_snow_btn.pressed.connect(_on_pick_weather.bind("light_snow"))
	heavy_snow_btn.pressed.connect(_on_pick_weather.bind("heavy_snow"))
	weather_auto_btn.pressed.connect(_on_toggle_weather_auto)
	GameState.weather_changed.connect(_on_weather_state_changed)
	_sync_audio_controls()


var _display_btn: Button = null
var _acc_toggle_btn: Button = null
var _acc_open: bool = false
var _acc_panel_btns: Array[Button] = []
var _acc_font_btn: Button = null
var _acc_speed_btn: Button = null
var _acc_skip_btn: Button = null
var _acc_motion_btn: Button = null
var _sandbox_toggle_btn: Button = null
var _sandbox_open: bool = false
var _wipe_btn: Button = null
var _wipe_armed: bool = false
# What open_menu() actually took. Closing must undo exactly that: another
# overlay (shop, day summary) may already own the pause, and the client mode can
# flip to single player (server drop) while this menu is still open.
var _paused_world: bool = false
var _modal_open: bool = false


func _build_accessibility_controls() -> void:
	var vbox := $Root/CenterPanel/Margin/VBox as VBoxContainer
	if vbox == null or _display_btn == null:
		return
	var insert_idx := _display_btn.get_index() + 1
	_acc_toggle_btn = Button.new()
	_acc_toggle_btn.name = "AccessibilityToggleButton"
	_acc_toggle_btn.custom_minimum_size = Vector2(0, 30)
	_acc_toggle_btn.add_theme_font_size_override("font_size", 13)
	_acc_toggle_btn.pressed.connect(func() -> void:
		_acc_open = not _acc_open
		_refresh_accessibility_controls()
	)
	vbox.add_child(_acc_toggle_btn)
	vbox.move_child(_acc_toggle_btn, insert_idx)
	insert_idx += 1

	_acc_font_btn = Button.new()
	_acc_font_btn.custom_minimum_size = Vector2(0, 28)
	_acc_font_btn.add_theme_font_size_override("font_size", 13)
	_acc_font_btn.pressed.connect(func() -> void:
		var order: Array[String] = ["normal", "large", "xlarge"]
		var next: String = order[(order.find(GameState.ui_font_scale) + 1) % order.size()]
		GameState.set_accessibility_setting("ui_font_scale", next)
		_refresh_accessibility_controls()
	)
	vbox.add_child(_acc_font_btn)
	vbox.move_child(_acc_font_btn, insert_idx)
	insert_idx += 1

	_acc_speed_btn = Button.new()
	_acc_speed_btn.custom_minimum_size = Vector2(0, 28)
	_acc_speed_btn.add_theme_font_size_override("font_size", 13)
	_acc_speed_btn.pressed.connect(func() -> void:
		var order: Array[String] = ["normal", "fast", "instant"]
		var next: String = order[(order.find(GameState.text_speed_mode) + 1) % order.size()]
		GameState.set_accessibility_setting("text_speed_mode", next)
		_refresh_accessibility_controls()
	)
	vbox.add_child(_acc_speed_btn)
	vbox.move_child(_acc_speed_btn, insert_idx)
	insert_idx += 1

	_acc_skip_btn = Button.new()
	_acc_skip_btn.custom_minimum_size = Vector2(0, 28)
	_acc_skip_btn.add_theme_font_size_override("font_size", 13)
	_acc_skip_btn.pressed.connect(func() -> void:
		GameState.set_accessibility_setting("skip_read_dialogue", not GameState.skip_read_dialogue)
		_refresh_accessibility_controls()
	)
	vbox.add_child(_acc_skip_btn)
	vbox.move_child(_acc_skip_btn, insert_idx)
	insert_idx += 1

	_acc_motion_btn = Button.new()
	_acc_motion_btn.custom_minimum_size = Vector2(0, 28)
	_acc_motion_btn.add_theme_font_size_override("font_size", 13)
	_acc_motion_btn.pressed.connect(func() -> void:
		GameState.set_accessibility_setting("reduce_motion", not GameState.reduce_motion)
		_refresh_accessibility_controls()
	)
	vbox.add_child(_acc_motion_btn)
	vbox.move_child(_acc_motion_btn, insert_idx)
	_acc_panel_btns = [_acc_font_btn, _acc_speed_btn, _acc_skip_btn, _acc_motion_btn]
	_refresh_accessibility_controls()


func _refresh_accessibility_controls() -> void:
	if _acc_toggle_btn != null:
		_acc_toggle_btn.text = "▾ 辅助功能：字号 / 语速 / 已读 / 动效（点击收起）" if _acc_open else "▸ 辅助功能：字号 / 语速 / 已读 / 动效（默认收起）"
	if _acc_font_btn != null:
		var fn := "标准 (100%)"
		if GameState.ui_font_scale == "large":
			fn = "较大 (115%)"
		elif GameState.ui_font_scale == "xlarge":
			fn = "特大 (130%)"
		_acc_font_btn.text = "对话字号：%s" % fn
	if _acc_speed_btn != null:
		var sn := "标准"
		if GameState.text_speed_mode == "fast":
			sn = "较快"
		elif GameState.text_speed_mode == "instant":
			sn = "整句立即显示"
		_acc_speed_btn.text = "文字速度：%s" % sn
	if _acc_skip_btn != null:
		_acc_skip_btn.text = "跳过已读对话：%s" % ("开启" if GameState.skip_read_dialogue else "关闭")
	if _acc_motion_btn != null:
		_acc_motion_btn.text = "减少动态效果：%s" % ("开启" if GameState.reduce_motion else "关闭")
	for b in _acc_panel_btns:
		if b != null:
			b.visible = _acc_open


func _build_sandbox_toggle() -> void:
	var vbox := $Root/CenterPanel/Margin/VBox as VBoxContainer
	var season_row := vbox.get_node_or_null("SeasonRow")
	if vbox == null or season_row == null:
		return
	_sandbox_toggle_btn = Button.new()
	_sandbox_toggle_btn.name = "SandboxToggleButton"
	_sandbox_toggle_btn.custom_minimum_size = Vector2(0, 30)
	_sandbox_toggle_btn.add_theme_font_size_override("font_size", 13)
	_sandbox_toggle_btn.text = "▸ 沙盒调试：季节与天气（默认收起）"
	_sandbox_toggle_btn.pressed.connect(func() -> void:
		_sandbox_open = not _sandbox_open
		_apply_sandbox_visibility()
	)
	vbox.add_child(_sandbox_toggle_btn)
	vbox.move_child(_sandbox_toggle_btn, season_row.get_index())


func _apply_sandbox_visibility() -> void:
	var is_mp := NetworkManager.is_multiplayer()
	var vbox := $Root/CenterPanel/Margin/VBox as VBoxContainer
	if _sandbox_toggle_btn != null:
		_sandbox_toggle_btn.visible = not is_mp
		_sandbox_toggle_btn.text = ("▾ 沙盒调试：季节与天气（点击收起）" if _sandbox_open else "▸ 沙盒调试：季节与天气（默认收起）")
	for ctrl_name in ["SeasonRow", "SeasonAutoButton", "WeatherRow", "SnowWeatherRow", "WeatherAutoButton"]:
		var n := vbox.get_node_or_null(ctrl_name) as CanvasItem
		if n != null:
			n.visible = (not is_mp) and _sandbox_open


func _build_display_button() -> void:
	var vbox := $Root/CenterPanel/Margin/VBox as VBoxContainer
	if vbox == null or mute_btn == null:
		return
	_display_btn = Button.new()
	_display_btn.name = "DisplayModeButton"
	_display_btn.custom_minimum_size = Vector2(0, 32)
	_display_btn.add_theme_font_size_override("font_size", 14)
	_display_btn.pressed.connect(_on_toggle_display_mode)
	vbox.add_child(_display_btn)
	vbox.move_child(_display_btn, mute_btn.get_index() + 1)
	_refresh_display_button()


func _refresh_display_button() -> void:
	if _display_btn == null:
		return
	var is_fs := DisplayServer.get_name() != "headless" and DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	_display_btn.text = "显示模式：全屏" if is_fs else "显示模式：窗口"


func _on_toggle_display_mode() -> void:
	AudioManager.play_sfx("ui_click")
	if DisplayServer.get_name() == "headless":
		return
	var cur := DisplayServer.window_get_mode()
	if cur == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	_refresh_display_button()


func _build_wipe_button() -> void:
	var vbox := $Root/CenterPanel/Margin/VBox as VBoxContainer
	_wipe_btn = Button.new()
	_wipe_btn.name = "WipeSaveButton"
	_wipe_btn.text = "清除所有存档数据"
	_wipe_btn.custom_minimum_size = Vector2(0, 34)
	_wipe_btn.add_theme_font_size_override("font_size", 15)
	_wipe_btn.pressed.connect(_on_wipe_pressed)
	vbox.add_child(_wipe_btn)
	vbox.move_child(_wipe_btn, title_btn.get_index())


func _on_wipe_pressed() -> void:
	if not _wipe_armed:
		_wipe_armed = true
		_wipe_btn.text = "再点一次确认：删除上述存档并回到标题"
		status_label.text = "存档管理 · 将删除本地 %s（第 %d 年 %s %d 日，金币 %d G）的全部进度。\n联机身份与好友关系保存在云端独立服，不受影响；本地操作不可撤销。" % [
			GameState.player_name, GameState.current_year, GameState.current_season, GameState.current_day, GameState.coins
		]
		return
	_wipe_armed = false
	_wipe_btn.text = "清除所有存档数据"
	var removed := SaveManager.delete_save()
	GameState.reset_new_game("旅人", "boy", "spring", "sunny", false)
	status_label.text = "存档已删除，正在返回标题…" if removed else "没有找到存档，正在返回标题…"
	close_menu()
	if DialogueManager.is_active:
		DialogueManager.force_close()
	SceneManager.return_to_title()


func bind_player(player_node: CharacterBody2D) -> void:
	_player = player_node


func toggle_menu() -> void:
	if visible:
		close_menu()
	else:
		open_menu()


func _sync_audio_controls() -> void:
	_syncing_ui = true
	var bgm_pct := int(round(AudioManager.bgm_volume * 100.0))
	var sfx_pct := int(round(AudioManager.sfx_volume * 100.0))
	bgm_slider.value = bgm_pct
	bgm_val_label.text = "%d%%" % bgm_pct
	sfx_slider.value = sfx_pct
	sfx_val_label.text = "%d%%" % sfx_pct
	mute_btn.text = "全局声音：静音" if AudioManager.muted else "全局声音：开启"
	spring_btn.button_pressed = (GameState.current_season == "spring")
	summer_btn.button_pressed = (GameState.current_season == "summer")
	autumn_btn.button_pressed = (GameState.current_season == "autumn")
	winter_btn.button_pressed = (GameState.current_season == "winter")
	season_auto_btn.text = "四季自动流转：开启" if GameState.auto_season_cycle else "四季自动流转：锁定当前"
	sunny_btn.button_pressed = (GameState.current_weather == "sunny")
	overcast_btn.button_pressed = (GameState.current_weather == "overcast")
	rainy_btn.button_pressed = (GameState.current_weather == "rainy")
	storm_btn.button_pressed = (GameState.current_weather == "thunderstorm")
	light_snow_btn.button_pressed = (GameState.current_weather == "light_snow")
	heavy_snow_btn.button_pressed = (GameState.current_weather == "heavy_snow")
	weather_auto_btn.text = "每日天气流转：开启" if GameState.auto_weather_cycle else "每日天气流转：锁定当前"
	_syncing_ui = false


func _disarm_wipe() -> void:
	# The two-step wipe must not survive closing/reopening the menu: the status
	# line that explains the danger is rewritten by open_menu().
	if _wipe_armed:
		_wipe_armed = false
	if _wipe_btn != null:
		_wipe_btn.text = "清除所有存档数据"


func open_menu() -> void:
	visible = true
	_disarm_wipe()
	var is_mp := NetworkManager.is_multiplayer()
	var skill_parts: Array[String] = []
	for skill_id in ["farming", "mining", "foraging", "fishing", "combat"]:
		skill_parts.append(GameState.get_skill_progress_text(skill_id))
	var skills_text := "%s  ·  %s  ·  %s\n%s  ·  %s" % [
		skill_parts[0], skill_parts[1], skill_parts[2], skill_parts[3], skill_parts[4]
	]
	if is_mp:
		status_label.text = "联机中：%s:%d · 在线 %d 人\n%s" % [
			NetworkManager.client_host, NetworkManager.client_port, NetworkManager.get_online_player_count(), skills_text
		]
		save_btn.disabled = true
		save_btn.text = "联机进度由服务端自动保存"
		title_btn.text = "断开并返回标题"
	else:
		status_label.text = skills_text
		save_btn.disabled = DialogueManager.is_active
		save_btn.text = "保存进度（对话中暂不可用）" if DialogueManager.is_active else "保存进度"
		title_btn.text = "返回标题画面"
	var vbox := $Root/CenterPanel/Margin/VBox
	_acc_open = false
	_refresh_accessibility_controls()
	_sandbox_open = false
	_apply_sandbox_visibility()
	if _wipe_btn != null:
		_wipe_btn.visible = not is_mp
	_sync_audio_controls()
	AudioManager.play_sfx("ui_click")
	if _player != null and is_instance_valid(_player):
		_player.set("pause_open", true)
	if is_mp:
		GameState.set_modal_open(name, true)
		_modal_open = true
	elif not get_tree().paused:
		# Never claim a pause a shop / day summary already holds: close_menu()
		# would then resume the world underneath it.
		_paused_world = true
		get_tree().paused = true
	resume_btn.grab_focus()


func close_menu() -> void:
	var was_visible := visible
	_disarm_wipe()
	visible = false
	if was_visible:
		AudioManager.play_sfx("ui_cancel")
	if _player != null and is_instance_valid(_player):
		_player.set("pause_open", false)
	if _modal_open:
		_modal_open = false
		GameState.set_modal_open(name, false)
	if _paused_world:
		_paused_world = false
		get_tree().paused = false

func _exit_tree() -> void:
	# Freed while open (scene swap, world teardown, MP drop): release what
	# open_menu() took, or the next scene inherits a frozen clock or a stale
	# modal key that blocks every other overlay.
	if _modal_open:
		_modal_open = false
		GameState.set_modal_open(name, false)
	if _paused_world:
		_paused_world = false
		var tree := get_tree()
		if tree != null:
			tree.paused = false
	if _player != null and is_instance_valid(_player):
		_player.set("pause_open", false)


func _on_bgm_slider_changed(value: float) -> void:
	if _syncing_ui:
		return
	var pct := int(round(value))
	bgm_val_label.text = "%d%%" % pct
	AudioManager.set_bgm_volume(float(pct) / 100.0)


func _on_sfx_slider_changed(value: float) -> void:
	if _syncing_ui:
		return
	var pct := int(round(value))
	sfx_val_label.text = "%d%%" % pct
	AudioManager.set_sfx_volume(float(pct) / 100.0)


func _on_mute_toggled() -> void:
	AudioManager.set_muted(not AudioManager.muted)
	_sync_audio_controls()
	AudioManager.play_sfx("ui_click")


func _on_season_state_changed(_s: String) -> void:
	_sync_audio_controls()


func _on_pick_season(season_id: String) -> void:
	AudioManager.play_sfx("dialogue_open", 0.98, 1.06, -3.0)
	GameState.set_season(season_id, true)
	_sync_audio_controls()


func _on_toggle_season_auto() -> void:
	AudioManager.play_sfx("ui_click")
	GameState.set_auto_season_cycle(not GameState.auto_season_cycle)
	_sync_audio_controls()



func _on_weather_state_changed(_w: String) -> void:
	_sync_audio_controls()


func _on_pick_weather(weather_id: String) -> void:
	AudioManager.play_sfx("dialogue_open", 0.96, 1.04, -3.0)
	GameState.set_weather(weather_id, true)
	_sync_audio_controls()


func _on_toggle_weather_auto() -> void:
	AudioManager.play_sfx("ui_click")
	GameState.set_auto_weather_cycle(not GameState.auto_weather_cycle)
	_sync_audio_controls()
func _on_save_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	# The button is disabled in MP, but the handler must not depend on UI state:
	# a local save of a server-owned world is a forked save that single player
	# would silently load back later.
	if NetworkManager.is_multiplayer():
		status_label.text = "联机进度由服务端自动保存"
		return
	var pos := _player.global_position if _player != null else Vector2.ZERO
	if SaveManager.save_game(pos):
		status_label.text = "进度已保存！"
	else:
		status_label.text = "保存失败，请重试。"



func _on_resume_pressed() -> void:
	close_menu()


# Close first: both overlays refuse to stack on a paused tree / foreign modal, and
# closing here is what unpauses the world for them.
func _on_bag_pressed() -> void:
	close_menu()
	backpack_requested.emit()


func _on_journal_pressed() -> void:
	close_menu()
	journal_requested.emit()


func _on_return_title_pressed() -> void:
	var was_mp := NetworkManager.is_multiplayer()
	close_menu()
	if DialogueManager.is_active:
		DialogueManager.force_close()
	if was_mp:
		NetworkManager.disconnect_from_server()
	else:
		# Same rule as closing the window: leaving the world for the title must
		# not silently drop everything since the last sleep/manual save.
		SceneManager.save_world_before_quit()
	SceneManager.return_to_title()

func _unhandled_input(event: InputEvent) -> void:
	# pause_menu is Esc / gamepad Start only; ui_cancel adds the gamepad B button
	# that closes every other overlay (shop, board, day summary, journal). Without
	# it, B was a dead key on the one menu a controller reaches first.
	if visible and (event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel")):
		close_menu()
		get_viewport().set_input_as_handled()
