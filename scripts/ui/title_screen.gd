extends Control

const SpriteHelper := preload("res://scripts/utils/character_sprite_helper.gd")

const RANDOM_BOY_NAMES: Array[String] = [
	"林阳", "沈知夏", "周牧野", "苏怀瑾", "顾青禾",
	"陆星河", "陈听风", "温言蹊", "江逾白", "许朝暮",
]
const RANDOM_GIRL_NAMES: Array[String] = [
	"苏晴", "林知微", "许南枝", "沈清欢", "温晚柠",
	"叶星眠", "顾云舒", "程知意", "宋清浅", "鹿鸣溪",
]
const PREVIEW_DIRS: Array[String] = ["down", "left", "up", "right"]
const PREVIEW_DIR_NAMES := {
	"down": "步态：正面",
	"left": "步态：左侧",
	"up": "步态：背面",
	"right": "步态：右侧",
}

var _selected_gender: String = "boy"
var _selected_outfit_style: String = "classic"
var _selected_hair_style: String = "curlyhair"
# The lobby form keeps its own picks: changing how you join must not rewrite the
# singleplayer creation form, and vice versa.
var _mp_gender: String = "boy"
var _mp_outfit_style: String = "classic"
var _mp_hair_style: String = "curlyhair"
# Snapshot of the lobby form when it opened: the diff target for update_profile.
var _mp_baseline: Dictionary = {}
var _mp_requested_name: String = ""
# The values of the attempt currently in flight. They are only written to
# user://mp_client.cfg once the server accepts, so a typo'd host/port (or a wrong
# password) cannot replace the address that used to work.
var _mp_last_host: String = ""
var _mp_last_port: int = 0
var _mp_last_password: String = ""
# A welcome must move the player exactly once; a duplicate rpc_welcome would
# otherwise re-run the transition bookkeeping.
var _mp_welcome_handled: bool = false
# Control to hand keyboard/gamepad focus back to when a modal closes.
var _focus_return: Control = null
var _preview_dir_idx: int = 0
var _syncing_audio_ui: bool = false
var _logo_time: float = 0.0
var _logo_base_top: float = 30.0
var _logo_base_bottom: float = 198.0
var _hair_buttons: Dictionary = {}
var _rng := RandomNumberGenerator.new()

@onready var backdrop_rect: TextureRect = $Backdrop
@onready var dynamic_scenery: Control = $DynamicScenery
@onready var petals_particles: GPUParticles2D = $PetalParticles

@onready var main_menu_layer: Control = $MainMenuLayer
@onready var logo_sign: TextureRect = $MainMenuLayer/LogoSign
@onready var title_preview: Label = $MainMenuLayer/GameTitlePreview
@onready var menu_sign_row: VBoxContainer = $MainMenuLayer/MenuSignRow
@onready var new_story_sign_btn: Button = $MainMenuLayer/MenuSignRow/NewStorySignButton
@onready var continue_sign_btn: Button = $MainMenuLayer/MenuSignRow/ContinueSignButton
@onready var settings_sign_btn: Button = $MainMenuLayer/MenuSignRow/SettingsSignButton
@onready var quit_sign_btn: Button = $MainMenuLayer/MenuSignRow/QuitSignButton
@onready var multiplayer_sign_btn: Button = $MainMenuLayer/MenuSignRow/MultiplayerSignButton
@onready var multiplayer_modal: Control = $MultiplayerModal
@onready var mp_host_input: LineEdit = $MultiplayerModal/Panel/Margin/VBox/AddrRow/HostInput
@onready var mp_port_input: LineEdit = $MultiplayerModal/Panel/Margin/VBox/AddrRow/PortInput
@onready var mp_password_input: LineEdit = $MultiplayerModal/Panel/Margin/VBox/PassRow/PasswordInput
@onready var mp_reveal_btn: Button = $MultiplayerModal/Panel/Margin/VBox/PassRow/RevealButton
@onready var mp_name_input: LineEdit = $MultiplayerModal/Panel/Margin/VBox/NameRow/MPNameInput
@onready var mp_random_name_btn: Button = $MultiplayerModal/Panel/Margin/VBox/NameRow/MPRandomNameButton
@onready var mp_boy_btn: Button = $MultiplayerModal/Panel/Margin/VBox/GenderRow/MPBoyButton
@onready var mp_girl_btn: Button = $MultiplayerModal/Panel/Margin/VBox/GenderRow/MPGirlButton
@onready var mp_classic_btn: Button = $MultiplayerModal/Panel/Margin/VBox/StyleRow/MPClassicButton
@onready var mp_sunnyside_btn: Button = $MultiplayerModal/Panel/Margin/VBox/StyleRow/MPSunnysideButton
@onready var mp_hair_option: OptionButton = $MultiplayerModal/Panel/Margin/VBox/HairRow/MPHairOption
@onready var mp_status_label: Label = $MultiplayerModal/Panel/Margin/VBox/StatusLabel
@onready var mp_cancel_btn: Button = $MultiplayerModal/Panel/Margin/VBox/ActionRow/MPCancelButton
@onready var mp_connect_btn: Button = $MultiplayerModal/Panel/Margin/VBox/ActionRow/MPConnectButton
@onready var save_badge: NinePatchRect = $MainMenuLayer/SaveBadge
@onready var save_badge_label: Label = $MainMenuLayer/SaveBadge/SaveBadgeLabel

@onready var creation_modal: Control = $CreationModal
@onready var stage_canvas: Control = $CreationModal/Panel/Margin/MainVBox/ContentRow/StageCard/StageCanvas
@onready var char_preview: AnimatedSprite2D = $CreationModal/Panel/Margin/MainVBox/ContentRow/StageCard/StageCanvas/CharPreview
@onready var companion_preview: AnimatedSprite2D = $CreationModal/Panel/Margin/MainVBox/ContentRow/StageCard/StageCanvas/CompanionPreview
@onready var turn_left_btn: Button = $CreationModal/Panel/Margin/MainVBox/ContentRow/StageCard/TurnRow/TurnLeftButton
@onready var turn_dir_label: Label = $CreationModal/Panel/Margin/MainVBox/ContentRow/StageCard/TurnRow/TurnDirLabel
@onready var turn_right_btn: Button = $CreationModal/Panel/Margin/MainVBox/ContentRow/StageCard/TurnRow/TurnRightButton
@onready var companion_hint: Label = $CreationModal/Panel/Margin/MainVBox/ContentRow/StageCard/CompanionHint

@onready var player_name_input: LineEdit = $CreationModal/Panel/Margin/MainVBox/ContentRow/RightCol/NameRow/PlayerNameInput
@onready var random_name_btn: Button = $CreationModal/Panel/Margin/MainVBox/ContentRow/RightCol/NameRow/RandomNameButton
@onready var boy_btn: Button = $CreationModal/Panel/Margin/MainVBox/ContentRow/RightCol/GenderRow/BoyButton
@onready var girl_btn: Button = $CreationModal/Panel/Margin/MainVBox/ContentRow/RightCol/GenderRow/GirlButton
@onready var style_classic_btn: Button = $CreationModal/Panel/Margin/MainVBox/ContentRow/RightCol/StyleRow/StyleClassicButton
@onready var style_sunnyside_btn: Button = $CreationModal/Panel/Margin/MainVBox/ContentRow/RightCol/StyleRow/StyleSunnysideButton
@onready var hair_box: Control = $CreationModal/Panel/Margin/MainVBox/ContentRow/RightCol/HairBox
@onready var hair_row: GridContainer = $CreationModal/Panel/Margin/MainVBox/ContentRow/RightCol/HairBox/HairRow

@onready var reg_spring_btn: Button = $CreationModal/Panel/Margin/MainVBox/ContentRow/RightCol/SeasonRow/RegSpringButton
@onready var reg_summer_btn: Button = $CreationModal/Panel/Margin/MainVBox/ContentRow/RightCol/SeasonRow/RegSummerButton
@onready var reg_autumn_btn: Button = $CreationModal/Panel/Margin/MainVBox/ContentRow/RightCol/SeasonRow/RegAutumnButton
@onready var reg_winter_btn: Button = $CreationModal/Panel/Margin/MainVBox/ContentRow/RightCol/SeasonRow/RegWinterButton

@onready var back_to_menu_btn: Button = $CreationModal/Panel/Margin/MainVBox/BottomActionRow/BackToMenuButton
@onready var status_label: Label = $CreationModal/Panel/Margin/MainVBox/BottomActionRow/StatusLabel
@onready var confirm_start_btn: Button = $CreationModal/Panel/Margin/MainVBox/BottomActionRow/ConfirmStartButton

@onready var settings_modal: Control = $SettingsModal
@onready var modal_spring_btn: Button = $SettingsModal/Panel/Margin/VBox/SeasonRow/SpringButton
@onready var modal_summer_btn: Button = $SettingsModal/Panel/Margin/VBox/SeasonRow/SummerButton
@onready var modal_autumn_btn: Button = $SettingsModal/Panel/Margin/VBox/SeasonRow/AutumnButton
@onready var modal_winter_btn: Button = $SettingsModal/Panel/Margin/VBox/SeasonRow/WinterButton
@onready var bgm_slider: HSlider = $SettingsModal/Panel/Margin/VBox/BGMRow/BGMSlider
@onready var bgm_val_label: Label = $SettingsModal/Panel/Margin/VBox/BGMRow/BGMValueLabel
@onready var sfx_slider: HSlider = $SettingsModal/Panel/Margin/VBox/SFXRow/SFXSlider
@onready var sfx_val_label: Label = $SettingsModal/Panel/Margin/VBox/SFXRow/SFXValueLabel
@onready var modal_mute_btn: Button = $SettingsModal/Panel/Margin/VBox/ModalMuteButton
@onready var close_settings_btn: Button = $SettingsModal/Panel/Margin/VBox/CloseSettingsButton


func _add_version_label() -> void:
	# Bottom-right build stamp so a fresh install can be told apart from an old one.
	var version := str(ProjectSettings.get_setting("application/config/version", "0.0.0"))
	var label := Label.new()
	label.name = "VersionLabel"
	label.text = "v%s" % version
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_color", Color(0.32, 0.24, 0.18, 0.75))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.anchor_left = 1.0
	label.anchor_top = 1.0
	label.anchor_right = 1.0
	label.anchor_bottom = 1.0
	label.offset_left = -120.0
	label.offset_top = -30.0
	label.offset_right = -14.0
	label.offset_bottom = -8.0
	main_menu_layer.add_child(label)


func _ready() -> void:
	_rng.randomize()
	_add_version_label()
	if dynamic_scenery != null:
		dynamic_scenery.set("backdrop_node", backdrop_rect)
		dynamic_scenery.set("petals_node", petals_particles)
	if logo_sign != null:
		_logo_base_top = logo_sign.offset_top
		_logo_base_bottom = logo_sign.offset_bottom
	title_preview.text = GameState.GAME_TITLE
	player_name_input.text = GameState.DEFAULT_BOY_NAME

	_build_hair_buttons()
	_build_save_slot_bar()
	if stage_canvas != null:
		stage_canvas.draw.connect(_on_stage_canvas_draw)

	new_story_sign_btn.pressed.connect(open_creation_modal)
	continue_sign_btn.pressed.connect(_on_continue_pressed)
	settings_sign_btn.pressed.connect(_open_settings_modal)
	quit_sign_btn.pressed.connect(_on_quit_pressed)
	multiplayer_sign_btn.pressed.connect(open_multiplayer_modal)
	multiplayer_sign_btn.modulate = Color(1.0, 1.0, 1.0, 0.78)
	mp_cancel_btn.pressed.connect(_close_multiplayer_modal)
	mp_connect_btn.pressed.connect(_on_mp_connect_pressed)
	mp_reveal_btn.pressed.connect(_on_mp_reveal_pressed)
	mp_random_name_btn.pressed.connect(_on_mp_random_name_pressed)
	mp_boy_btn.pressed.connect(_mp_select_gender.bind("boy", true))
	mp_girl_btn.pressed.connect(_mp_select_gender.bind("girl", true))
	mp_classic_btn.pressed.connect(_mp_select_outfit_style.bind("classic", true))
	mp_sunnyside_btn.pressed.connect(_mp_select_outfit_style.bind("sunnyside", true))
	_build_mp_hair_options()
	if not NetworkManager.connected_to_server_ok.is_connected(_on_mp_connected):
		NetworkManager.connected_to_server_ok.connect(_on_mp_connected)
	if not NetworkManager.connection_failed.is_connected(_on_mp_connection_failed):
		NetworkManager.connection_failed.connect(_on_mp_connection_failed)
	if not NetworkManager.disconnected_from_server.is_connected(_on_mp_connection_failed):
		NetworkManager.disconnected_from_server.connect(_on_mp_connection_failed)
	if NetworkManager.is_multiplayer():
		NetworkManager.disconnect_from_server()

	random_name_btn.pressed.connect(_on_random_name_pressed)
	boy_btn.pressed.connect(_select_gender.bind("boy", true))
	girl_btn.pressed.connect(_select_gender.bind("girl", true))
	style_classic_btn.pressed.connect(_select_outfit_style.bind("classic", true))
	style_sunnyside_btn.pressed.connect(_select_outfit_style.bind("sunnyside", true))
	turn_left_btn.pressed.connect(_rotate_preview.bind(-1))
	turn_right_btn.pressed.connect(_rotate_preview.bind(1))

	reg_spring_btn.pressed.connect(_on_pick_season.bind("spring"))
	reg_summer_btn.pressed.connect(_on_pick_season.bind("summer"))
	reg_autumn_btn.pressed.connect(_on_pick_season.bind("autumn"))
	reg_winter_btn.pressed.connect(_on_pick_season.bind("winter"))

	back_to_menu_btn.pressed.connect(close_creation_modal)
	confirm_start_btn.pressed.connect(_on_start_pressed)

	close_settings_btn.pressed.connect(_close_settings_modal)
	modal_mute_btn.pressed.connect(_on_mute_toggled)
	bgm_slider.value_changed.connect(_on_bgm_slider_changed)
	sfx_slider.value_changed.connect(_on_sfx_slider_changed)
	AudioManager.audio_settings_changed.connect(_refresh_audio_ui)
	modal_spring_btn.pressed.connect(_on_pick_season.bind("spring"))
	modal_summer_btn.pressed.connect(_on_pick_season.bind("summer"))
	modal_autumn_btn.pressed.connect(_on_pick_season.bind("autumn"))
	modal_winter_btn.pressed.connect(_on_pick_season.bind("winter"))
	GameState.season_changed.connect(_on_season_changed)

	creation_modal.visible = false
	multiplayer_modal.visible = false
	main_menu_layer.visible = true
	_select_gender("boy", false)
	_select_outfit_style("classic", false)
	_refresh_continue_button()
	_refresh_audio_ui()
	_style_title()
	_enable_focus_navigation()
	_focus_entry(continue_sign_btn if not continue_sign_btn.disabled else new_story_sign_btn)
	AudioManager.set_scene_audio("title")
	set_process(true)


# Every button in this scene is authored mouse-only (focus_mode = NONE), which
# left keyboard/joypad players with no way to start the game at all. Re-enable
# focus on the whole screen and let Godot resolve D-pad neighbours by geometry.
func _enable_focus_navigation() -> void:
	for node in _collect_buttons(self):
		var button := node as BaseButton
		# A disabled sign (e.g. 暂无存档) must not swallow a D-pad stop.
		button.focus_mode = Control.FOCUS_NONE if button.disabled else Control.FOCUS_ALL


func _collect_buttons(node: Node) -> Array[Control]:
	var found: Array[Control] = []
	for child in node.get_children():
		if child is Button:
			found.append(child as Control)
		found.append_array(_collect_buttons(child))
	return found


func _set_main_menu_focus_enabled(enabled: bool) -> void:
	for node in _collect_buttons(main_menu_layer):
		var button := node as BaseButton
		button.focus_mode = Control.FOCUS_ALL if (enabled and not button.disabled) else Control.FOCUS_NONE


func _focus_entry(node: Control) -> void:
	if node != null and is_instance_valid(node) and node.is_inside_tree() and node.is_visible_in_tree():
		node.grab_focus()


func _remember_focus(opener: Control) -> void:
	var current := get_viewport().gui_get_focus_owner()
	_focus_return = current if current != null and current != opener and current.is_visible_in_tree() else opener


func _restore_focus() -> void:
	var target := _focus_return
	_focus_return = null
	if target == null or not is_instance_valid(target) or not target.is_inside_tree() or not target.is_visible_in_tree():
		target = continue_sign_btn if not continue_sign_btn.disabled else new_story_sign_btn
	_focus_entry(target)


func _process(delta: float) -> void:
	_logo_time += delta
	if logo_sign != null and main_menu_layer.visible:
		var bob := sin(_logo_time * 1.65) * 2.5
		logo_sign.offset_top = _logo_base_top + bob
		logo_sign.offset_bottom = _logo_base_bottom + bob


func _build_hair_buttons() -> void:
	if hair_row == null:
		return
	for child in hair_row.get_children():
		child.free()
	_hair_buttons.clear()
	for hair_id in GameState.SUNNYSIDE_HAIRS:
		var btn := Button.new()
		btn.name = "HairBtn_" + hair_id
		btn.custom_minimum_size = Vector2(0, 32)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.focus_mode = Control.FOCUS_NONE
		btn.toggle_mode = true
		btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		btn.text = str(GameState.HAIR_NAMES.get(hair_id, hair_id))
		btn.add_theme_font_size_override("font_size", 14)
		btn.pressed.connect(_select_hair_style.bind(hair_id, true))
		hair_row.add_child(btn)
		_hair_buttons[hair_id] = btn


func _on_stage_canvas_draw() -> void:
	if stage_canvas == null:
		return
	var w := stage_canvas.size.x
	var h := stage_canvas.size.y
	if w <= 8.0 or h <= 8.0:
		return

	var tint: Color = {"summer": Color("e3fff1"), "autumn": Color("ffdcaa"), "winter": Color("c6dafa")}.get(GameState.current_season,Color.WHITE)
	stage_canvas.draw_texture_rect_region(preload("res://assets/ui/dawn.png"),Rect2(0,0,w,h),Rect2(40,254,638,668),tint)
	if GameState.current_season == "winter":
		stage_canvas.draw_rect(Rect2(0,0,w,h),Color("effaff66"))
		for i in 37:
			stage_canvas.draw_circle(Vector2((i*47)%int(w),(i*83)%int(h)),1.6,Color.WHITE)
	for x in [74,158]:
		stage_canvas.draw_set_transform(Vector2(x,194),0.0,Vector2(1.0,0.3))
		stage_canvas.draw_circle(Vector2.ZERO,26,Color("40251980"))
	stage_canvas.draw_set_transform(Vector2.ZERO)


func open_creation_modal() -> void:
	AudioManager.play_sfx("ui_click")
	_remember_focus(new_story_sign_btn)
	creation_modal.visible = true
	main_menu_layer.visible = false
	status_label.text = "背景溪谷会随启程季节实时变换"
	var create_preview := SaveManager.get_save_preview()
	if bool(create_preview.get("ok", false)):
		# A single save slot: the new story does not touch the file until it is saved,
		# and then it overwrites the only one. Say so before the player invests a day.
		status_label.text = "已有存档：%s · %s %d日，新故事保存时会覆盖它" % [
			str(create_preview.get("player_name", "旅人")),
			GameState.get_season_name(str(create_preview.get("season", "spring"))),
			maxi(1, int(create_preview.get("day", 1))),
		]
	_refresh_stage_previews()
	if stage_canvas != null:
		stage_canvas.queue_redraw()
	_focus_entry(player_name_input)


func close_creation_modal() -> void:
	if creation_modal.visible:
		creation_modal.visible = false
		main_menu_layer.visible = true
		AudioManager.play_sfx("ui_cancel")
		_restore_focus()


func _rotate_preview(step: int) -> void:
	AudioManager.play_sfx("ui_click")
	_preview_dir_idx = posmod(_preview_dir_idx + step, PREVIEW_DIRS.size())
	_refresh_stage_previews()


func _on_random_name_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	var pool := RANDOM_BOY_NAMES if _selected_gender == "boy" else RANDOM_GIRL_NAMES
	var cur := player_name_input.text.strip_edges()
	var candidates: Array[String] = []
	for item in pool:
		if item != cur:
			candidates.append(item)
	if candidates.is_empty():
		candidates = pool
	player_name_input.text = candidates[_rng.randi_range(0, candidates.size() - 1)]


func _select_gender(gender: String, play_sound: bool = false) -> void:
	if play_sound:
		AudioManager.play_sfx("ui_click")
	var prev_gender := _selected_gender
	_selected_gender = "girl" if gender == "girl" else "boy"
	boy_btn.button_pressed = (_selected_gender == "boy")
	girl_btn.button_pressed = (_selected_gender == "girl")
	boy_btn.text = "少年"
	girl_btn.text = "少女"

	var current_name := player_name_input.text.strip_edges()
	if _selected_gender == "boy":
		if current_name.is_empty() or (prev_gender == "girl" and current_name in RANDOM_GIRL_NAMES):
			player_name_input.text = GameState.DEFAULT_BOY_NAME
		companion_hint.text = "初遇伙伴：%s" % GameState.DEFAULT_GIRL_NAME
	else:
		if current_name.is_empty() or (prev_gender == "boy" and current_name in RANDOM_BOY_NAMES):
			player_name_input.text = GameState.DEFAULT_GIRL_NAME
		companion_hint.text = "初遇伙伴：%s" % GameState.DEFAULT_BOY_NAME

	_refresh_stage_previews()


func _select_outfit_style(style: String, play_sound: bool = false) -> void:
	if play_sound:
		AudioManager.play_sfx("ui_click")
	_selected_outfit_style = "sunnyside" if style == "sunnyside" else "classic"
	style_classic_btn.button_pressed = (_selected_outfit_style == "classic")
	style_sunnyside_btn.button_pressed = (_selected_outfit_style == "sunnyside")
	style_classic_btn.text = "绘本大头风"
	style_sunnyside_btn.text = "像素小人风"
	_sync_hair_buttons_ui()
	_refresh_stage_previews()


func _select_hair_style(hair_id: String, play_sound: bool = false) -> void:
	if not (hair_id in GameState.SUNNYSIDE_HAIRS):
		return
	if play_sound:
		AudioManager.play_sfx("ui_click")
	_selected_hair_style = hair_id
	_sync_hair_buttons_ui()
	_refresh_stage_previews()


func _sync_hair_buttons_ui() -> void:
	if hair_box != null:
		hair_box.modulate = Color.WHITE
	for hair_id in _hair_buttons.keys():
		var btn := _hair_buttons[hair_id] as Button
		if btn != null:
			var sel := (str(hair_id) == _selected_hair_style)
			btn.button_pressed = sel
			var base_name := str(GameState.HAIR_NAMES.get(hair_id, hair_id))
			btn.text = base_name

func _refresh_stage_previews() -> void:
	var dir_name := PREVIEW_DIRS[_preview_dir_idx]
	if turn_dir_label != null:
		turn_dir_label.text = str(PREVIEW_DIR_NAMES.get(dir_name, "步态：正面"))
	if char_preview != null:
		char_preview.sprite_frames = SpriteHelper.load_player_frames(
			_selected_gender,
			_selected_outfit_style,
			_selected_hair_style
		)
		var is_sun := (_selected_outfit_style == "sunnyside")
		char_preview.scale = Vector2(2.6, 2.6) if is_sun else Vector2(2.0, 2.0)
		# The pixel sheet's art sits 29 px above its 64 px frame centre; 2.6x of
		# that lands the feet at y=198, the same ground line/shadow as the
		# classic sheet (which fills its frame down to the bottom). Placing it at
		# 152 like the old code dropped the 像素小人 below the stepping path and
		# hid the shadow behind its legs.
		char_preview.position = Vector2(74, 123 if is_sun else 134)
		var anim_name := "walk_" + dir_name
		if char_preview.sprite_frames != null and char_preview.sprite_frames.has_animation(anim_name):
			char_preview.play(anim_name)
	if companion_preview != null:
		var comp_gender := "girl" if _selected_gender == "boy" else "boy"
		companion_preview.sprite_frames = SpriteHelper.load_gender_frames(comp_gender)
		if companion_preview.sprite_frames != null and companion_preview.sprite_frames.has_animation("idle_down"):
			companion_preview.play("idle_down")


var _save_slot_buttons: Array[Button] = []


func _build_save_slot_bar() -> void:
	if save_badge_label == null:
		return
	var panel := save_badge_label.get_parent() as Control
	if panel == null:
		return
	var host := panel.get_parent()
	if host == null or host.get_node_or_null("SaveSlotBar") != null:
		return
	var bar := HBoxContainer.new()
	bar.name = "SaveSlotBar"
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation", 8)
	_save_slot_buttons.clear()
	for s in range(1, SaveManager.MAX_SLOTS + 1):
		var b := Button.new()
		b.custom_minimum_size = Vector2(78, 28)
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_ALL
		b.add_theme_font_size_override("font_size", 12)
		b.pressed.connect(_on_select_save_slot.bind(s))
		bar.add_child(b)
		_save_slot_buttons.append(b)
	panel.add_child(bar)
	bar.anchor_left = 0.0
	bar.anchor_right = 1.0
	bar.anchor_top = 1.0
	bar.anchor_bottom = 1.0
	bar.offset_left = 0.0
	bar.offset_right = 0.0
	bar.offset_top = 8.0
	bar.offset_bottom = 36.0
	_refresh_save_slot_bar()


func _refresh_save_slot_bar() -> void:
	for i in range(_save_slot_buttons.size()):
		var slot := i + 1
		var b := _save_slot_buttons[i]
		var has_data := SaveManager.has_save(SaveManager.get_slot_path(slot))
		var is_cur := (SaveManager.active_slot == slot)
		b.button_pressed = is_cur
		b.text = ("●槽位%d" if has_data else "槽位%d") % slot
		b.tooltip_text = ("存档槽位 %d（已有存档）" if has_data else "存档槽位 %d（空）") % slot
		var st := StyleBoxFlat.new()
		st.set_corner_radius_all(5)
		st.set_border_width_all(2 if is_cur else 1)
		if is_cur:
			st.bg_color = Color(0.24, 0.46, 0.34, 1.0)
			st.border_color = Color(0.98, 0.86, 0.48, 1.0)
			b.add_theme_color_override("font_color", Color.WHITE)
		else:
			st.bg_color = Color(0.96, 0.90, 0.76, 0.94)
			st.border_color = Color(0.54, 0.36, 0.20, 0.9)
			b.add_theme_color_override("font_color", Color(0.28, 0.16, 0.08, 1.0))
		b.add_theme_stylebox_override("normal", st)
		b.add_theme_stylebox_override("hover", st)
		b.add_theme_stylebox_override("pressed", st)
		b.add_theme_stylebox_override("focus", st)


func _on_select_save_slot(slot: int) -> void:
	SaveManager.set_active_slot(slot)
	AudioManager.play_sfx("ui_click")
	_refresh_save_slot_bar()
	_refresh_continue_button()


func _refresh_continue_button() -> void:
	if not _save_slot_buttons.is_empty():
		_refresh_save_slot_bar()
	var preview := SaveManager.get_save_preview()
	if bool(preview.get("ok", false)):
		continue_sign_btn.disabled = false
		continue_sign_btn.focus_mode = Control.FOCUS_ALL
		continue_sign_btn.text = "继续旅程"
		var s_id := str(preview.get("season", "spring"))
		var s_name := GameState.get_season_name(s_id)
		var day_num := maxi(1, int(preview.get("day", 1)))
		save_badge_label.text = "存档：%s · %s %d日" % [str(preview.get("player_name", "")), s_name, day_num]
	else:
		continue_sign_btn.disabled = true
		continue_sign_btn.focus_mode = Control.FOCUS_NONE
		continue_sign_btn.text = "暂无存档"
		save_badge_label.text = "从一座小屋，开始田园生活"


func _refresh_audio_ui() -> void:
	_syncing_audio_ui = true
	if modal_mute_btn != null:
		modal_mute_btn.text = "全局声音：静音" if AudioManager.muted else "全局声音：开启"
	if bgm_slider != null and bgm_val_label != null:
		var bgm_pct := int(round(AudioManager.bgm_volume * 100.0))
		bgm_slider.value = bgm_pct
		bgm_val_label.text = "%d%%" % bgm_pct
	if sfx_slider != null and sfx_val_label != null:
		var sfx_pct := int(round(AudioManager.sfx_volume * 100.0))
		sfx_slider.value = sfx_pct
		sfx_val_label.text = "%d%%" % sfx_pct
	var cur_s := GameState.current_season
	if modal_spring_btn != null:
		modal_spring_btn.button_pressed = (cur_s == "spring")
		modal_summer_btn.button_pressed = (cur_s == "summer")
		modal_autumn_btn.button_pressed = (cur_s == "autumn")
		modal_winter_btn.button_pressed = (cur_s == "winter")
	if reg_spring_btn != null:
		reg_spring_btn.button_pressed = (cur_s == "spring")
		reg_summer_btn.button_pressed = (cur_s == "summer")
		reg_autumn_btn.button_pressed = (cur_s == "autumn")
		reg_winter_btn.button_pressed = (cur_s == "winter")
	if stage_canvas != null:
		stage_canvas.queue_redraw()
	_syncing_audio_ui = false


func _open_settings_modal() -> void:
	_refresh_audio_ui()
	_remember_focus(settings_sign_btn)
	# The menu stays visible behind the dimmer, so its signs were still in the
	# focus chain: pressing D-pad Down from the close button (the bottom-most
	# control of the modal) moved the cursor onto the hidden menu behind it,
	# and Enter there re-opened settings or quit the game. Trap focus inside.
	_set_main_menu_focus_enabled(false)
	settings_modal.visible = true
	AudioManager.play_sfx("ui_click")
	_focus_entry(close_settings_btn)


func _close_settings_modal() -> void:
	if settings_modal.visible:
		settings_modal.visible = false
		_set_main_menu_focus_enabled(true)
		AudioManager.play_sfx("ui_cancel")
		_restore_focus()


func _on_quit_pressed() -> void:
	AudioManager.play_sfx("ui_cancel")
	get_tree().quit()


func _on_bgm_slider_changed(value: float) -> void:
	if _syncing_audio_ui:
		return
	var pct := int(round(value))
	bgm_val_label.text = "%d%%" % pct
	AudioManager.set_bgm_volume(float(pct) / 100.0)


func _on_sfx_slider_changed(value: float) -> void:
	if _syncing_audio_ui:
		return
	var pct := int(round(value))
	sfx_val_label.text = "%d%%" % pct
	AudioManager.set_sfx_volume(float(pct) / 100.0)


func _on_mute_toggled() -> void:
	AudioManager.set_muted(not AudioManager.muted)
	_refresh_audio_ui()
	AudioManager.play_sfx("ui_click")


func _on_season_changed(_new_season: String) -> void:
	_refresh_audio_ui()


func _on_pick_season(season_id: String) -> void:
	AudioManager.play_sfx("dialogue_open", 0.98, 1.06, -3.0)
	GameState.set_season(season_id, false)
	_refresh_audio_ui()


# `_input`, not `_unhandled_input`: a focused LineEdit consumes Esc inside its
# own gui_input, so the creator/lobby name boxes used to swallow the back-out
# key (and the creator now opens with the name box focused for keyboard users).
# ui_cancel adds the gamepad B button every in-game overlay already accepts;
# without it B did nothing in the settings, creator and lobby modals.
func _input(event: InputEvent) -> void:
	var wants_back := event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel")
	if not wants_back:
		return
	if settings_modal.visible:
		_close_settings_modal()
	elif creation_modal.visible:
		close_creation_modal()
	elif multiplayer_modal.visible:
		# The lobby is a modal too: without this branch Esc stacked the
		# settings modal on top of it instead of backing out.
		_close_multiplayer_modal()
	elif event.is_action_pressed("pause_menu"):
		_open_settings_modal()
	else:
		# B on the bare title has no action; only Esc opens settings.
		return
	get_viewport().set_input_as_handled()


func _on_start_pressed() -> void:
	if SceneManager.is_transitioning:
		return
	AudioManager.play_sfx("ui_click")
	GameState.reset_new_game(player_name_input.text, _selected_gender, GameState.current_season, "", true)
	GameState.set_player_appearance(_selected_outfit_style, _selected_hair_style)
	if DisplayServer.get_name() == "headless":
		SceneManager.transition_to("cottage_yard", "FromInterior", false)
		return
	var cutscene := preload("res://scripts/ui/intro_cutscene.gd").new()
	get_tree().root.add_child(cutscene)
	cutscene.finished.connect(func() -> void:
		SceneManager.transition_to("cottage_yard", "FromInterior", false)
	)


func _on_continue_pressed() -> void:
	if SceneManager.is_transitioning:
		return
	AudioManager.play_sfx("ui_click")
	var res := SaveManager.load_game()
	if not bool(res.get("ok", false)):
		var reason := str(res.get("error", "")).strip_edges()
		# The validator names file-level failures in English; a save deleted or
		# locked between the title refresh and this click must still explain
		# itself in Chinese.
		if not FileAccess.file_exists(SaveManager.SAVE_PATH) or reason == "Save file does not exist":
			reason = "存档已不存在"
		elif reason == "Failed to open save file":
			reason = "存档无法打开"
		elif reason.is_empty():
			reason = "未知错误"
		# Refresh first: it rewrites the badge, which used to erase the error
		# text set on the line before it, so a save that broke between opening
		# the title screen and pressing the button failed silently.
		_refresh_continue_button()
		save_badge_label.text = "读档失败：" + reason
		# The refresh may have disabled Continue under the player's focus; a
		# disabled button drops keyboard/joypad focus, leaving the menu dead.
		if continue_sign_btn.disabled:
			_focus_entry(new_story_sign_btn)
		return
	SceneManager.transition_to(str(res["scene_id"]), "DefaultSpawn", true)


# ---------------------------------------------------------------------------
# Multiplayer lobby modal
# ---------------------------------------------------------------------------

func _build_mp_hair_options() -> void:
	if mp_hair_option == null:
		return
	mp_hair_option.clear()
	for hair_id in GameState.SUNNYSIDE_HAIRS:
		mp_hair_option.add_item(str(GameState.HAIR_NAMES.get(hair_id, hair_id)))
		mp_hair_option.set_item_metadata(mp_hair_option.item_count - 1, hair_id)
	mp_hair_option.item_selected.connect(func(idx: int) -> void:
		var hair_id := str(mp_hair_option.get_item_metadata(idx))
		_mp_select_hair_style(hair_id, true)
	)


func _sync_mp_hair_selection() -> void:
	if mp_hair_option == null:
		return
	for i in range(mp_hair_option.item_count):
		if str(mp_hair_option.get_item_metadata(i)) == _mp_hair_style:
			mp_hair_option.select(i)
			return


func _on_mp_random_name_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	var pool := RANDOM_BOY_NAMES if _mp_gender == "boy" else RANDOM_GIRL_NAMES
	var cur := mp_name_input.text.strip_edges()
	var candidates: Array[String] = []
	for item in pool:
		if item != cur:
			candidates.append(item)
	if candidates.is_empty():
		candidates = pool
	mp_name_input.text = candidates[_rng.randi_range(0, candidates.size() - 1)]


func _mp_select_gender(gender: String, play_sound: bool = false) -> void:
	if play_sound:
		AudioManager.play_sfx("ui_click")
	_mp_gender = "girl" if gender == "girl" else "boy"
	mp_boy_btn.button_pressed = (_mp_gender == "boy")
	mp_girl_btn.button_pressed = (_mp_gender == "girl")


func _mp_select_outfit_style(style: String, play_sound: bool = false) -> void:
	if play_sound:
		AudioManager.play_sfx("ui_click")
	_mp_outfit_style = "sunnyside" if style == "sunnyside" else "classic"
	mp_classic_btn.button_pressed = (_mp_outfit_style == "classic")
	mp_sunnyside_btn.button_pressed = (_mp_outfit_style == "sunnyside")


func _mp_select_hair_style(hair_id: String, play_sound: bool = false) -> void:
	if not (hair_id in GameState.SUNNYSIDE_HAIRS):
		return
	if play_sound:
		AudioManager.play_sfx("ui_click")
	_mp_hair_style = hair_id
	_sync_mp_hair_selection()


# True only when the lobby form differs from how it opened, so a plain reconnect
# neither renames the player nor resets their look, while any real edit applies.
# A fresh identity has nothing cached yet, so its first connect always pushes.
func _mp_profile_changed(clean_name: String, ident: Dictionary) -> bool:
	if str(ident.get("display_name", "")).strip_edges().is_empty() and not bool(ident.get("legacy", false)):
		return true
	if _mp_baseline.is_empty():
		return true
	return (
		str(_mp_baseline.get("name", "")) != clean_name
		or str(_mp_baseline.get("gender", "")) != _mp_gender
		or str(_mp_baseline.get("outfit", "")) != _mp_outfit_style
		or str(_mp_baseline.get("hair", "")) != _mp_hair_style
	)


# A pre-upgrade identity has no cached name, so the box shows a title-screen
# default that is NOT what the server stores. Pushing it would rename the player,
# so the name is only sent when the box was actually edited.
func _mp_name_was_edited(clean_name: String) -> bool:
	if _mp_baseline.is_empty():
		return true
	return str(_mp_baseline.get("name", "")) != clean_name


func open_multiplayer_modal() -> void:
	AudioManager.play_sfx("ui_click")
	_remember_focus(multiplayer_sign_btn)
	var prefs := NetworkManager.load_client_connect_prefs()
	mp_host_input.text = str(prefs.get("host", NetworkManager.DEFAULT_HOST))
	mp_port_input.text = str(prefs.get("port", NetworkManager.DEFAULT_CLIENT_PORT))
	mp_password_input.text = str(prefs.get("password", ""))
	mp_password_input.secret = true
	mp_reveal_btn.text = "显示"
	var ident := NetworkManager.get_or_create_identity()
	var known_name := str(ident.get("display_name", "")).strip_edges()
	# Mirror what the server has, so "join again without touching anything" is a
	# no-op instead of resending title-screen defaults.
	var cached_gender := str(ident.get("display_gender", ""))
	_mp_gender = cached_gender if cached_gender == "girl" or cached_gender == "boy" else _selected_gender
	var cached_outfit := str(ident.get("display_outfit_style", ""))
	_mp_outfit_style = cached_outfit if cached_outfit == "sunnyside" or cached_outfit == "classic" else _selected_outfit_style
	var cached_hair := str(ident.get("display_hair_style", ""))
	_mp_hair_style = cached_hair if cached_hair in GameState.SUNNYSIDE_HAIRS else _selected_hair_style
	_mp_select_gender(_mp_gender, false)
	_mp_select_outfit_style(_mp_outfit_style, false)
	_sync_mp_hair_selection()
	# The singleplayer draft is free-form; the lobby box must never show a name the
	# server would truncate on arrival.
	var draft_name := player_name_input.text.strip_edges().substr(0, NetworkManager.MAX_DISPLAY_NAME_LEN)
	mp_name_input.text = known_name if not known_name.is_empty() else draft_name
	if mp_name_input.text.is_empty():
		mp_name_input.text = GameState.DEFAULT_BOY_NAME if _mp_gender == "boy" else GameState.DEFAULT_GIRL_NAME
	_mp_baseline = {
		"name": mp_name_input.text.strip_edges(),
		"gender": _mp_gender,
		"outfit": _mp_outfit_style,
		"hair": _mp_hair_style,
	}
	# An attempt can still be in flight when the modal opens: never present a
	# ready form while ENet is still dialling, or the form starts a second
	# handshake on top of the first one.
	var attempt_in_flight: bool = NetworkManager.is_client() and not NetworkManager.client_welcome_received
	var lobby_notice := NetworkManager.pending_lobby_notice
	if not lobby_notice.is_empty():
		mp_status_label.text = lobby_notice
		NetworkManager.pending_lobby_notice = ""
	elif attempt_in_flight:
		mp_status_label.text = "正在连接 %s:%d …" % [NetworkManager.client_host, NetworkManager.client_port]
	else:
		mp_status_label.text = "自动续接上次进度，重名时添加编号。"
	mp_connect_btn.disabled = attempt_in_flight
	multiplayer_modal.visible = true
	main_menu_layer.visible = false
	_focus_entry(mp_cancel_btn if attempt_in_flight else mp_connect_btn)


func _close_multiplayer_modal() -> void:
	if not multiplayer_modal.visible:
		return
	# Connecting is asynchronous: cancelling has to tear the attempt down, or the
	# welcome lands later and drags the player into the world they just cancelled.
	if NetworkManager.is_client() and not NetworkManager.client_welcome_received:
		NetworkManager.disconnect_from_server()
	mp_connect_btn.disabled = false
	multiplayer_modal.visible = false
	main_menu_layer.visible = true
	AudioManager.play_sfx("ui_cancel")
	_restore_focus()


func _on_mp_reveal_pressed() -> void:
	mp_password_input.secret = not mp_password_input.secret
	mp_reveal_btn.text = "显示" if mp_password_input.secret else "隐藏"
	AudioManager.play_sfx("ui_click")


# The name always rides along so a server with no record for this uid can
# create the player with the lobby name. On an existing record the server only
# applies it when it is an explicit edit; `player_name_for_new_only` keeps a
# pre-upgrade identity (no cached name) from renaming itself on an appearance
# change while still naming a brand-new record correctly.
func _build_mp_connect_profile(clean_name: String, ident: Dictionary, name_pushed: bool) -> Dictionary:
	return {
		"player_name": clean_name,
		"player_name_for_new_only": not name_pushed,
		"player_gender": _mp_gender,
		"player_outfit_style": _mp_outfit_style,
		"player_hair_style": _mp_hair_style,
		"update_profile": _mp_profile_changed(clean_name, ident),
	}


func _on_mp_connect_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	# Guard the handler itself, not just the button: a second entry while the
	# first attempt is dialling would close that peer and open ENet a second
	# time, so two handshakes race and the earlier welcome lands on a dead peer.
	if NetworkManager.is_client() and not NetworkManager.client_welcome_received:
		mp_connect_btn.disabled = true
		mp_status_label.text = "正在连接 %s:%d …" % [NetworkManager.client_host, NetworkManager.client_port]
		return
	var host := mp_host_input.text.strip_edges()
	if host.is_empty():
		mp_status_label.text = "请填写服务器 IP 或域名"
		mp_host_input.grab_focus()
		return
	var port := int(mp_port_input.text.strip_edges())
	if port <= 0 or port > 65535:
		mp_status_label.text = "端口必须是 1-65535 之间的数字"
		mp_port_input.grab_focus()
		return
	var clean_name := mp_name_input.text.strip_edges()
	if clean_name.is_empty():
		clean_name = GameState.DEFAULT_BOY_NAME if _mp_gender == "boy" else GameState.DEFAULT_GIRL_NAME
	# Send exactly what the field shows: the server trims anyway, but the lobby
	# should never claim a name it did not ask for.
	mp_name_input.text = clean_name
	var password := mp_password_input.text
	var ident := NetworkManager.get_or_create_identity()
	var legacy := bool(ident.get("legacy", false))
	var known_name := str(ident.get("display_name", "")).strip_edges()
	var name_edited := _mp_name_was_edited(clean_name)
	# '#' separates duplicate suffixes server-side, so a typed one is dropped
	# there and the player silently comes back with a different name.
	var name_pushed: bool = name_edited or (not legacy and known_name.is_empty())
	if name_pushed and clean_name.contains("#"):
		mp_status_label.text = "名字不能包含 #（服务器用它区分重名）"
		mp_name_input.grab_focus()
		return
	var profile := _build_mp_connect_profile(clean_name, ident, name_pushed)
	_mp_requested_name = clean_name
	_mp_welcome_handled = false
	_mp_last_host = host
	_mp_last_port = port
	_mp_last_password = password
	mp_connect_btn.disabled = true
	mp_status_label.text = "正在连接 %s:%d …" % [host, port]
	var err := NetworkManager.connect_to_server(host, port, password, profile)
	if err != OK:
		# ENet reports both an unresolvable host and a refused socket as one
		# code, so name the address instead of leaving a bare error number.
		mp_connect_btn.disabled = false
		mp_status_label.text = "无法连接 %s:%d（错误码 %d）" % [host, port, err]


func _on_mp_connected(welcome: Dictionary) -> void:
	if _mp_welcome_handled:
		return
	_mp_welcome_handled = true
	mp_connect_btn.disabled = false
	mp_status_label.text = "连接成功，正在载入世界…"
	multiplayer_modal.visible = false
	# Only an accepted address is remembered: a typo'd host/port or a wrong
	# password must not replace the settings that last worked.
	if not _mp_last_host.is_empty():
		NetworkManager.save_client_connect_prefs(_mp_last_host, _mp_last_port, _mp_last_password)
	# The server may have suffixed the requested name; remember what it decided
	# so the next login reuses it instead of overwriting it with a default.
	var server_name := str(GameState.player_name)
	# Tools/tests connect with their own identity: do not overwrite the player's
	# cached name and appearance with what that session happened to receive.
	if not NetworkManager.identity_is_override:
		NetworkManager.set_identity_profile(
			server_name,
			GameState.player_gender,
			GameState.player_outfit_style,
			GameState.player_hair_style
		)
	if bool(welcome.get("name_collided", false)):
		NetworkManager.pending_join_notice = "名字已被占用，已改为 %s" % server_name
	elif not str(welcome.get("name_adjusted_from", "")).is_empty():
		NetworkManager.pending_join_notice = "名字已调整为 %s" % server_name
	elif not _mp_sent_name().is_empty() and _mp_sent_name() != server_name:
		# Reconnect kept the stored name (or this identity belongs to another
		# server): say so instead of silently showing a name nobody typed.
		NetworkManager.pending_join_notice = "本服记录的名字是 %s" % server_name
	var target_scene := GameState.current_scene_id
	if not SceneManager.SCENES.has(target_scene):
		target_scene = "cottage_yard"
	SceneManager.transition_to(target_scene, "DefaultSpawn", GameState.use_saved_pos)


# Name the player believes they are (what the lobby showed at connect time).
# The welcome is compared against this, not against the wire payload: a pre-upgrade
# identity deliberately sends no name at all.
func _mp_sent_name() -> String:
	return _mp_requested_name


func _on_mp_connection_failed(reason: String) -> void:
	mp_connect_btn.disabled = false
	var msg := reason if not reason.is_empty() else "连接失败，请检查地址与口令"
	if multiplayer_modal.visible:
		mp_status_label.text = msg
		return
	# The lobby is not on screen: the player is in the creation modal or already
	# on their way into the world. Forcing it open stacked the lobby on top of
	# whichever modal was showing and hid the reason behind it; keep the reason
	# for the next time the lobby opens instead.
	NetworkManager.pending_lobby_notice = msg

const Harvest = preload("res://scripts/ui/harvest_skin.gd")

func _style_title() -> void:
	for modal in [creation_modal,multiplayer_modal,$SettingsModal]:
		Harvest.skin_modal(modal)
	var plaque := $MultiplayerModal/Panel/Margin/VBox/Plaque
	plaque.add_theme_stylebox_override("panel",Harvest.box(Harvest.PINE,Harvest.INK))
	Harvest.font(plaque.get_node("PlaqueLabel"),21,Harvest.PAPER)
	logo_sign.hide()
	title_preview.show()
	Harvest.font(title_preview,82,Color("fff0b8"))
	title_preview.add_theme_color_override("font_outline_color",Color("61331f"))
	title_preview.add_theme_constant_override("outline_size",13)
	title_preview.add_theme_color_override("font_shadow_color",Color("703b22"))
	title_preview.add_theme_constant_override("shadow_offset_y",7)
	title_preview.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Harvest.place(title_preview,36,60,456,120)
	var motto := Harvest.label(main_menu_layer,"且  行  且  珍  惜",146,181,236,39,21,Harvest.PINE)
	motto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	motto.add_theme_color_override("font_outline_color",Harvest.PAPER)
	motto.add_theme_constant_override("outline_size",5)
	Harvest.stamp(main_menu_layer,7,140,182,34)
	Harvest.stamp(main_menu_layer,8,354,182,34)
	var card := Panel.new()
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_menu_layer.add_child(card)
	main_menu_layer.move_child(card,0)
	card.add_theme_stylebox_override("panel",Harvest.box(Color("4c2e21eb"),Color("ffdc96"),16,3,7))
	Harvest.place(card,104,244,320,376)
	menu_sign_row.add_theme_constant_override("separation",10)
	menu_sign_row.move_child(multiplayer_sign_btn,2)
	if not continue_sign_btn.disabled:
		menu_sign_row.move_child(continue_sign_btn,0)
	Harvest.place(menu_sign_row,121,253,286,304)
	for btn in menu_sign_row.get_children():
		Harvest.button(btn,btn.get_index()==0,22)
		btn.custom_minimum_size = Vector2(286,52)
		btn.size_flags_vertical = Control.SIZE_FILL
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.icon = Harvest.icon([7,4,8,5,3][btn.get_index()])
		btn.expand_icon = true
		btn.add_theme_constant_override("icon_max_width",29)
		btn.add_theme_constant_override("h_separation",14)
	var badge := $MainMenuLayer/SaveBadge
	badge.texture = null
	Harvest.place(badge,109,565,310,42)
	Harvest.font(save_badge_label,16,Harvest.PAPER)
	Harvest.place(save_badge_label,0,0,310,42)
	save_badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	save_badge_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
