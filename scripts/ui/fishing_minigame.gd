extends CanvasLayer

signal finished(success: bool, fish_id: String, perfect: bool)

const TRACK_TOP := 62.0
const TRACK_H := 280.0
const BAR_H := 62.0
const FISH_H := 28.0
var _bar_h := BAR_H

@onready var title_label: Label = $Root/Panel/VBox/TitleLabel
@onready var fish_label: Label = $Root/Panel/VBox/FishLabel
@onready var track_bg: ColorRect = $Root/Panel/TrackBg
@onready var bar: ColorRect = $Root/Panel/Bar
@onready var fish: TextureRect = $Root/Panel/Fish
@onready var progress_bg: ColorRect = $Root/Panel/ProgressBg
@onready var progress_fill: ColorRect = $Root/Panel/ProgressBg/ProgressFill
@onready var hint_label: Label = $Root/Panel/HintLabel
@onready var time_label: Label = $Root/Panel/TimeLabel

var active := false
# Modal keys are node names, so two overlapping minigames used to alias: freeing
# the earlier one cleared the later one's modal and unblocked hotkeys mid-cast.
var _modal_key := ""
var fish_id := "fish"
var fish_name := "鲜鱼"
var difficulty := 0.5
var _bar_y := 100.0
var _bar_vel := 0.0
var _fish_y := 120.0
var _fish_target := 120.0
var _fish_timer := 0.0
var _progress := 0.3
var _elapsed := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	visible = false
	# A timed challenge must not keep ticking while the player has the game
	# paused, or opening the pause menu silently costs the fish.
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_rng.randomize()


func start(p_fish_id: String, p_fish_name: String, p_difficulty: float) -> void:
	fish_id = p_fish_id
	fish_name = p_fish_name
	difficulty = clampf(p_difficulty, 0.1, 1.0)
	var fishing_lv := GameState.get_skill_level("fishing")
	difficulty = clampf(difficulty - 0.02 * float(fishing_lv) - GameState.daily_luck * 0.8, 0.1, 1.0)
	_bar_h = BAR_H + float(fishing_lv) * 1.8
	active = true
	visible = true
	# Own a modal key while casting: otherwise hotkeys (1-8, X, C, G, B) keep
	# working during the minigame and scenes can be paused behind it.
	if _modal_key.is_empty():
		_modal_key = "%s_%d" % [name, get_instance_id()]
	GameState.set_modal_open(_modal_key, true)
	_bar_y = (TRACK_H - _bar_h) * 0.5
	_bar_vel = 0.0
	_fish_y = _rng.randf_range(0.15, 0.75) * (TRACK_H - FISH_H)
	_fish_target = _fish_y
	_fish_timer = 0.0
	_progress = 0.45
	_elapsed = 0.0
	title_label.text = "鱼儿上钩了！"
	fish_label.text = "目标：%s" % fish_name
	hint_label.text = "按住 F / 鼠标左键 / [手柄A] 抬杆，让绿框套住鱼影"
	_apply_layout()
	AudioManager.play_sfx("dialogue_open", 1.08, 1.15, -4.0)


func _process(delta: float) -> void:
	if not active:
		return
	_elapsed += delta
	var holding := Input.is_key_pressed(KEY_F) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_action_pressed("ui_accept")
	if holding:
		_bar_vel -= 1250.0 * delta
	_bar_vel += 620.0 * delta
	_bar_vel = clampf(_bar_vel * 0.985, -280.0, 280.0)
	_bar_y += _bar_vel * delta
	if _bar_y < 0.0:
		_bar_y = 0.0
		_bar_vel = 0.0
	elif _bar_y > TRACK_H - _bar_h:
		_bar_y = TRACK_H - _bar_h
		_bar_vel = 0.0

	_fish_timer -= delta
	if _fish_timer <= 0.0:
		_fish_timer = _rng.randf_range(0.42, 1.0) * (1.05 - difficulty * 0.22)
		var jump := (0.55 + difficulty * 0.75) * (TRACK_H - FISH_H) * 0.35
		_fish_target = clampf(_fish_target + _rng.randf_range(-jump, jump), 0.0, TRACK_H - FISH_H)
	_fish_y = move_toward(_fish_y, _fish_target, (34.0 + difficulty * 92.0) * delta)

	var overlap := absf((_bar_y + _bar_h * 0.5) - (_fish_y + FISH_H * 0.5)) < (_bar_h + FISH_H) * 0.5
	if overlap:
		_progress += delta * (0.36 + (1.0 - difficulty) * 0.16)
	else:
		# First second is forgiving: the player is still finding the bar.
		var drain := 0.24 + difficulty * 0.14
		if _elapsed < 1.2:
			drain *= 0.35
		_progress -= delta * drain
	_progress = clampf(_progress, 0.0, 1.0)
	time_label.text = "%d%%" % int(round(_progress * 100.0))
	_apply_layout()

	if _progress >= 1.0:
		_finish(true, _elapsed < 9.0)
	elif _progress <= 0.0:
		_finish(false, false)
	elif _elapsed > 16.0:
		_finish(false, false)


func _apply_layout() -> void:
	if bar == null:
		return
	bar.position = Vector2(track_bg.position.x, TRACK_TOP + _bar_y)
	bar.size = Vector2(track_bg.size.x, _bar_h)
	fish.position = Vector2(track_bg.position.x + (track_bg.size.x - 32.0) * 0.5, TRACK_TOP + _fish_y)
	var fill_h := TRACK_H * _progress
	progress_fill.position = Vector2(0, TRACK_H - fill_h)
	progress_fill.size = Vector2(progress_bg.size.x, fill_h)


func force_resolve(success: bool) -> void:
	if active:
		_finish(success, success)


func _exit_tree() -> void:
	GameState.set_modal_open(_modal_key, false)


func _finish(success: bool, perfect: bool) -> void:
	if not active:
		return
	active = false
	visible = false
	GameState.set_modal_open(_modal_key, false)
	if success:
		AudioManager.play_sfx("affection_up", 1.02, 1.1)
	else:
		AudioManager.play_sfx("ui_cancel", 0.92, 1.0)
	finished.emit(success, fish_id, perfect)
	queue_free()
