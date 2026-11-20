extends CanvasLayer

signal finished(success: bool, fish_id: String, perfect: bool)

# TrackBg spans y 92..372 in the panel; the play band must start exactly there.
# It used to start at 62, so the rod and the fish were drawn 30 px above the
# track (over the "目标" caption) and the bottom strip of the track was dead.
const TRACK_H := 280.0
const BAR_H := 62.0
var _bar_h := BAR_H
# Overlap and the movement clamp must use the sprite as it is drawn: the scene's
# fish is 32 px tall, so a hardcoded 28 let it hang 4 px past the track bottom and
# made the visible bottom strip of the fish count as a miss.
var _fish_h := 28.0

@onready var root_control: Control = $Root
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
# Once a cast has been settled the overlay is queued for deletion. Restarting it
# in that window left a live overlay that would never emit `finished` (the spot's
# await hung) and re-armed a modal nobody would clear.
var _resolved := false
# Alt-tabbing mid-cast kept the simulation running (and, when Windows never
# delivers the key-up, the rod stuck down), so the fish escaped while the player
# was in another window.
var _focused := true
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
	if fish.size.y > 0.0:
		_fish_h = fish.size.y
	# A timed challenge must not keep ticking while the player has the game
	# paused, or opening the pause menu silently costs the fish.
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_rng.randomize()


func start(p_fish_id: String, p_fish_name: String, p_difficulty: float) -> void:
	# One cast per overlay: a second start while fishing (or after the cast was
	# already settled) used to reset a live cast and leave its waiter hanging.
	if active or _resolved:
		return
	fish_id = p_fish_id
	fish_name = p_fish_name
	# clampf() lets NaN through (every comparison is false), and one NaN here
	# poisoned the bar, the fish, _progress and the "%d%%" label for the whole
	# cast while every frame spammed Control::set_size errors.
	var raw_diff := p_difficulty if is_finite(p_difficulty) else 0.5
	var fishing_lv := GameState.get_skill_level("fishing")
	var tuned := raw_diff - 0.02 * float(fishing_lv) - GameState.daily_luck * 0.8
	if not is_finite(tuned):
		tuned = raw_diff
	difficulty = clampf(tuned, 0.1, 1.0)
	_bar_h = BAR_H + float(fishing_lv) * 1.8
	active = true
	visible = true
	# Own a modal key while casting: otherwise hotkeys (1-8, X, C, G, B) keep
	# working during the minigame and scenes can be paused behind it.
	if _modal_key.is_empty():
		_modal_key = "%s_%d" % [name, get_instance_id()]
	GameState.set_modal_open(_modal_key, true)
	# The hint tells the player to reel with the left mouse button, but this
	# full-screen Root was mouse_filter=IGNORE, so every click outside the small
	# panel fell through to the HUD underneath: the hotbar buttons are not
	# modal-aware, so a reel click ate food / switched the held seed mid-cast.
	# As a modal overlay we own the mouse for the whole challenge; reeling polls
	# the button globally, so swallowing the click does not cost the player input.
	root_control.mouse_filter = Control.MOUSE_FILTER_STOP
	_bar_y = (TRACK_H - _bar_h) * 0.5
	_bar_vel = 0.0
	_fish_y = _rng.randf_range(0.15, 0.75) * (TRACK_H - _fish_h)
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
	# Freeze the timed challenge while the window is unfocused: the world keeps
	# running, so the fish used to escape during an alt-tab / a system dialog.
	if not _focused:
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
		var jump := (0.55 + difficulty * 0.75) * (TRACK_H - _fish_h) * 0.35
		_fish_target = clampf(_fish_target + _rng.randf_range(-jump, jump), 0.0, TRACK_H - _fish_h)
	_fish_y = move_toward(_fish_y, _fish_target, (34.0 + difficulty * 92.0) * delta)

	var overlap := absf((_bar_y + _bar_h * 0.5) - (_fish_y + _fish_h * 0.5)) < (_bar_h + _fish_h) * 0.5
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
	# Origin comes from the track node (same as the x axis below): a constant
	# that drifted from the scene shifted the whole play band off the track.
	bar.position = Vector2(track_bg.position.x, track_bg.position.y + _bar_y)
	bar.size = Vector2(track_bg.size.x, _bar_h)
	fish.position = Vector2(track_bg.position.x + (track_bg.size.x - fish.size.x) * 0.5, track_bg.position.y + _fish_y)
	var fill_h := TRACK_H * _progress
	progress_fill.position = Vector2(0, TRACK_H - fill_h)
	progress_fill.size = Vector2(progress_bg.size.x, fill_h)


func _unhandled_input(event: InputEvent) -> void:
	# Esc / gamepad B / Start while a cast: the pause menu refuses to open on a
	# foreign modal, so before this the key did nothing at all and the player was
	# locked into the remaining cast with no way out. Cancel through the normal
	# failure path (spot settles, short cooldown, "鱼儿挣脱了…" toast).
	if not active:
		return
	if event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_finish(false, false)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_focused = false
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_focused = true


func force_resolve(success: bool) -> void:
	if active:
		_finish(success, success)


func _exit_tree() -> void:
	GameState.set_modal_open(_modal_key, false)


func _finish(success: bool, perfect: bool) -> void:
	if not active:
		return
	active = false
	_resolved = true
	visible = false
	# Hand the mouse back before the overlay is gone: while it is not casting it
	# must never eat a click meant for the HUD.
	root_control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	GameState.set_modal_open(_modal_key, false)
	if success:
		AudioManager.play_sfx("affection_up", 1.02, 1.1)
	else:
		AudioManager.play_sfx("ui_cancel", 0.92, 1.0)
	finished.emit(success, fish_id, perfect)
	queue_free()
