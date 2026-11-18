extends Control

const SpriteHelper := preload("res://scripts/utils/character_sprite_helper.gd")
const WOOD_NORMAL_TEX := preload("res://assets/ui/wood_button_normal_9slice.png")
const WOOD_HOVER_TEX := preload("res://assets/ui/wood_button_hover_9slice.png")
const WOOD_PRESSED_TEX := preload("res://assets/ui/wood_button_pressed_9slice.png")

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
@onready var menu_sign_row: HBoxContainer = $MainMenuLayer/MenuSignRow
@onready var new_story_sign_btn: Button = $MainMenuLayer/MenuSignRow/NewStorySignButton
@onready var continue_sign_btn: Button = $MainMenuLayer/MenuSignRow/ContinueSignButton
@onready var settings_sign_btn: Button = $MainMenuLayer/MenuSignRow/SettingsSignButton
@onready var quit_sign_btn: Button = $MainMenuLayer/MenuSignRow/QuitSignButton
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
	if stage_canvas != null:
		stage_canvas.draw.connect(_on_stage_canvas_draw)

	new_story_sign_btn.pressed.connect(open_creation_modal)
	continue_sign_btn.pressed.connect(_on_continue_pressed)
	settings_sign_btn.pressed.connect(_open_settings_modal)
	quit_sign_btn.pressed.connect(_on_quit_pressed)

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
	main_menu_layer.visible = true
	_select_gender("boy", false)
	_select_outfit_style("classic", false)
	_refresh_continue_button()
	_refresh_audio_ui()
	AudioManager.set_scene_audio("title")
	set_process(true)


func _process(delta: float) -> void:
	_logo_time += delta
	if logo_sign != null and main_menu_layer.visible:
		var bob := sin(_logo_time * 1.65) * 2.5
		logo_sign.offset_top = _logo_base_top + bob
		logo_sign.offset_bottom = _logo_base_bottom + bob


func _make_wood_style(tex: Texture2D, top_pad: float = 3.0) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = 6.0
	sb.texture_margin_top = 6.0
	sb.texture_margin_right = 6.0
	sb.texture_margin_bottom = 6.0
	sb.content_margin_left = 5.0
	sb.content_margin_right = 5.0
	sb.content_margin_top = top_pad
	sb.content_margin_bottom = 3.0
	return sb


func _build_hair_buttons() -> void:
	if hair_row == null:
		return
	for child in hair_row.get_children():
		child.free()
	_hair_buttons.clear()
	var st_norm := _make_wood_style(WOOD_NORMAL_TEX)
	var st_hov := _make_wood_style(WOOD_HOVER_TEX)
	var st_prs := _make_wood_style(WOOD_PRESSED_TEX, 4.0)
	for hair_id in GameState.SUNNYSIDE_HAIRS:
		var btn := Button.new()
		btn.name = "HairBtn_" + hair_id
		btn.custom_minimum_size = Vector2(0, 28)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.focus_mode = Control.FOCUS_NONE
		btn.toggle_mode = true
		btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		btn.text = str(GameState.HAIR_NAMES.get(hair_id, hair_id))
		btn.add_theme_font_size_override("font_size", 12)
		btn.add_theme_color_override("font_color", Color(1.0, 0.99, 0.94, 1.0))
		btn.add_theme_color_override("font_outline_color", Color(0.22, 0.12, 0.07, 1.0))
		btn.add_theme_constant_override("outline_size", 2)
		btn.add_theme_stylebox_override("normal", st_norm)
		btn.add_theme_stylebox_override("hover", st_hov)
		btn.add_theme_stylebox_override("pressed", st_hov)
		btn.add_theme_stylebox_override("disabled", st_prs)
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

	# Seasonal sky backdrop inside stage window
	var sky_top := Color(0.68, 0.86, 0.97, 1.0)
	var sky_bot := Color(0.86, 0.94, 0.98, 1.0)
	var grass_top := Color(0.54, 0.76, 0.42, 1.0)
	var grass_bot := Color(0.45, 0.68, 0.35, 1.0)
	match GameState.current_season:
		"summer":
			sky_top = Color(0.46, 0.78, 0.96, 1.0)
			grass_top = Color(0.38, 0.72, 0.34, 1.0)
			grass_bot = Color(0.30, 0.60, 0.28, 1.0)
		"autumn":
			sky_top = Color(0.92, 0.76, 0.58, 1.0)
			sky_bot = Color(0.98, 0.88, 0.74, 1.0)
			grass_top = Color(0.82, 0.62, 0.30, 1.0)
			grass_bot = Color(0.70, 0.48, 0.24, 1.0)
		"winter":
			sky_top = Color(0.74, 0.84, 0.94, 1.0)
			sky_bot = Color(0.90, 0.95, 0.99, 1.0)
			grass_top = Color(0.84, 0.90, 0.97, 1.0)
			grass_bot = Color(0.75, 0.83, 0.93, 1.0)

	var horizon_y := floorf(h * 0.46)
	stage_canvas.draw_rect(Rect2(0, 0, w, horizon_y * 0.55), sky_top, true)
	stage_canvas.draw_rect(Rect2(0, horizon_y * 0.55, w, horizon_y * 0.45), sky_bot, true)
	stage_canvas.draw_rect(Rect2(0, horizon_y, w, h - horizon_y), grass_top, true)
	stage_canvas.draw_rect(Rect2(0, horizon_y + 26.0, w, h - horizon_y - 26.0), grass_bot, true)

	# Miniature wooden fence along horizon
	var fy := horizon_y - 14.0
	stage_canvas.draw_rect(Rect2(10, fy + 5, w - 20, 4), Color(0.72, 0.48, 0.28, 1.0), true)
	stage_canvas.draw_rect(Rect2(10, fy + 12, w - 20, 4), Color(0.64, 0.42, 0.24, 1.0), true)
	for px_i in range(6):
		var fx := 16.0 + float(px_i) * ((w - 38.0) / 5.0)
		stage_canvas.draw_rect(Rect2(fx - 1, fy - 1, 8, 20), Color(0.24, 0.17, 0.15, 1.0), true)
		stage_canvas.draw_rect(Rect2(fx, fy, 6, 18), Color(0.82, 0.56, 0.34, 1.0), true)

	# Warm dirt stepping path & wildflowers
	stage_canvas.draw_rect(Rect2(36, h - 48, w - 72, 26), Color(0.84, 0.68, 0.48, 1.0), true)
	stage_canvas.draw_rect(Rect2(40, h - 46, w - 80, 22), Color(0.89, 0.75, 0.56, 1.0), true)
	for flw_x in [24.0, w - 28.0, 116.0]:
		stage_canvas.draw_rect(Rect2(flw_x, horizon_y + 18, 4, 4), Color(0.98, 0.62, 0.72, 1.0), true)
		stage_canvas.draw_rect(Rect2(flw_x + 1, horizon_y + 19, 2, 2), Color(1.0, 0.92, 0.46, 1.0), true)

	# Soft elliptical ground shadows beneath player & companion previews
	stage_canvas.draw_circle(Vector2(74, 194), 16.0, Color(0.12, 0.10, 0.08, 0.24))
	stage_canvas.draw_circle(Vector2(158, 194), 14.5, Color(0.12, 0.10, 0.08, 0.22))


func open_creation_modal() -> void:
	AudioManager.play_sfx("ui_click")
	creation_modal.visible = true
	main_menu_layer.visible = false
	status_label.text = "背景溪谷会随启程季节实时变换"
	_refresh_stage_previews()
	if stage_canvas != null:
		stage_canvas.queue_redraw()


func close_creation_modal() -> void:
	if creation_modal.visible:
		creation_modal.visible = false
		main_menu_layer.visible = true
		AudioManager.play_sfx("ui_cancel")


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
	boy_btn.text = "✦ 少年" if _selected_gender == "boy" else "少年"
	girl_btn.text = "✦ 少女" if _selected_gender == "girl" else "少女"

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
	style_classic_btn.text = "✦ 绘本大头风" if _selected_outfit_style == "classic" else "绘本大头风"
	style_sunnyside_btn.text = "✦ 像素小人风" if _selected_outfit_style == "sunnyside" else "像素小人风"
	_sync_hair_buttons_ui()
	_refresh_stage_previews()


func _select_hair_style(hair_id: String, play_sound: bool = false) -> void:
	if not (hair_id in GameState.SUNNYSIDE_HAIRS):
		return
	if play_sound:
		AudioManager.play_sfx("ui_click")
	_selected_hair_style = hair_id
	if _selected_outfit_style != "sunnyside":
		_selected_outfit_style = "sunnyside"
		style_classic_btn.button_pressed = false
		style_sunnyside_btn.button_pressed = true
		style_classic_btn.text = "绘本大头风"
		style_sunnyside_btn.text = "✦ 像素小人风"
	_sync_hair_buttons_ui()
	_refresh_stage_previews()


func _sync_hair_buttons_ui() -> void:
	var is_sun := (_selected_outfit_style == "sunnyside")
	if hair_box != null:
		hair_box.modulate = Color.WHITE if is_sun else Color(0.92, 0.88, 0.82, 0.55)
	for hair_id in _hair_buttons.keys():
		var btn := _hair_buttons[hair_id] as Button
		if btn != null:
			var sel := is_sun and (str(hair_id) == _selected_hair_style)
			btn.button_pressed = sel
			var base_name := str(GameState.HAIR_NAMES.get(hair_id, hair_id))
			btn.text = ("✦ " + base_name) if sel else base_name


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
		char_preview.position = Vector2(74, 152 if is_sun else 134)
		var anim_name := "walk_" + dir_name
		if char_preview.sprite_frames != null and char_preview.sprite_frames.has_animation(anim_name):
			char_preview.play(anim_name)
	if companion_preview != null:
		var comp_gender := "girl" if _selected_gender == "boy" else "boy"
		companion_preview.sprite_frames = SpriteHelper.load_gender_frames(comp_gender)
		if companion_preview.sprite_frames != null and companion_preview.sprite_frames.has_animation("idle_down"):
			companion_preview.play("idle_down")


func _refresh_continue_button() -> void:
	var preview := SaveManager.get_save_preview()
	if bool(preview.get("ok", false)):
		continue_sign_btn.disabled = false
		continue_sign_btn.text = "📖 继续旅程"
		var s_id := str(preview.get("season", "spring"))
		var s_name := GameState.get_season_name(s_id)
		var day_num := maxi(1, int(preview.get("day", 1)))
		save_badge_label.text = "存档：%s · %s %d日" % [str(preview.get("player_name", "")), s_name, day_num]
	else:
		continue_sign_btn.disabled = true
		continue_sign_btn.text = "📖 暂无存档"
		save_badge_label.text = "尚未留下旅途记录 · 点击「新的故事」启程"


func _refresh_audio_ui() -> void:
	_syncing_audio_ui = true
	if modal_mute_btn != null:
		modal_mute_btn.text = "🔇 全局声音：静音" if AudioManager.muted else "🔊 全局声音：开启"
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
	settings_modal.visible = true
	AudioManager.play_sfx("ui_click")


func _close_settings_modal() -> void:
	if settings_modal.visible:
		settings_modal.visible = false
		AudioManager.play_sfx("ui_cancel")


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


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause_menu"):
		if settings_modal.visible:
			_close_settings_modal()
		elif creation_modal.visible:
			close_creation_modal()
		else:
			_open_settings_modal()
		get_viewport().set_input_as_handled()


func _on_start_pressed() -> void:
	if SceneManager.is_transitioning:
		return
	AudioManager.play_sfx("ui_click")
	GameState.reset_new_game(player_name_input.text, _selected_gender, GameState.current_season, "", true)
	GameState.set_player_appearance(_selected_outfit_style, _selected_hair_style)
	SceneManager.transition_to("station_path", "DefaultSpawn", false)


func _on_continue_pressed() -> void:
	if SceneManager.is_transitioning:
		return
	AudioManager.play_sfx("ui_click")
	var res := SaveManager.load_game()
	if not bool(res.get("ok", false)):
		save_badge_label.text = "读档失败：" + str(res.get("error", "未知错误"))
		_refresh_continue_button()
		return
	SceneManager.transition_to(str(res["scene_id"]), "DefaultSpawn", true)
