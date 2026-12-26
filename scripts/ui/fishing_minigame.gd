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
var got_treasure := false
var _has_treasure := false
var _treasure_y := 120.0
var _treasure_progress := 0.0
var _treasure_node: TextureRect = null
var _treasure_bar: ColorRect = null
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
var _bubbles: Array[Dictionary] = []
var _bubble_layer: Node2D = null
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	visible = false
	if fish.size.y > 0.0:
		_fish_h = fish.size.y
	# A timed challenge must not keep ticking while the player has the game
	# paused, or opening the pause menu silently costs the fish.
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_rng.randomize()
	_setup_visual_polish()


func _setup_visual_polish() -> void:
	if track_bg == null:
		return
	track_bg.color = Color(0.09, 0.24, 0.36, 0.96)
	var track_frame := Panel.new()
	track_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track_frame.position = track_bg.position - Vector2(4, 4)
	track_frame.size = track_bg.size + Vector2(8, 8)
	var tf_style := StyleBoxFlat.new()
	tf_style.bg_color = Color(0, 0, 0, 0)
	tf_style.border_color = Color(0.46, 0.28, 0.14, 1.0)
	tf_style.set_border_width_all(4)
	tf_style.set_corner_radius_all(5)
	track_frame.add_theme_stylebox_override("panel", tf_style)
	track_bg.get_parent().add_child(track_frame)
	track_bg.get_parent().move_child(track_frame, track_bg.get_index() + 1)
	if progress_bg != null:
		var prog_frame := Panel.new()
		prog_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		prog_frame.position = progress_bg.position - Vector2(3, 3)
		prog_frame.size = progress_bg.size + Vector2(6, 6)
		var pf_style := StyleBoxFlat.new()
		pf_style.bg_color = Color(0, 0, 0, 0)
		pf_style.border_color = Color(0.46, 0.28, 0.14, 1.0)
		pf_style.set_border_width_all(3)
		pf_style.set_corner_radius_all(4)
		prog_frame.add_theme_stylebox_override("panel", pf_style)
		progress_bg.get_parent().add_child(prog_frame)
	# Subtle water depth bands
	for band_i in range(4):
		var band := ColorRect.new()
		band.mouse_filter = Control.MOUSE_FILTER_IGNORE
		band.position = Vector2(0, band_i * (TRACK_H * 0.25))
		band.size = Vector2(track_bg.size.x, TRACK_H * 0.25)
		band.color = Color(0.24, 0.62, 0.80, 0.16 - band_i * 0.03)
		track_bg.add_child(band)
	# Rising bubbles inside water track
	_bubbles.clear()
	for _i in range(7):
		var dot := ColorRect.new()
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sz := _rng.randf_range(3.0, 6.0)
		dot.size = Vector2(sz, sz)
		dot.color = Color(0.84, 0.96, 1.0, 0.36)
		dot.position = Vector2(_rng.randf_range(6.0, track_bg.size.x - 10.0), _rng.randf_range(0.0, TRACK_H))
		track_bg.add_child(dot)
		_bubbles.append({"node": dot, "speed": _rng.randf_range(22.0, 48.0)})
	if bar != null:
		var bar_border := Panel.new()
		bar_border.name = "CatchBarBorder"
		bar_border.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar_border.set_anchors_preset(Control.PRESET_FULL_RECT)
		var bb_style := StyleBoxFlat.new()
		bb_style.bg_color = Color(0, 0, 0, 0)
		bb_style.border_color = Color(0.95, 0.98, 0.72, 0.95)
		bb_style.set_border_width_all(2)
		bb_style.set_corner_radius_all(3)
		bar_border.add_theme_stylebox_override("panel", bb_style)
		bar.add_child(bar_border)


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
	var fishing_lv := GameState.get_skill_level("fishing") + GameState.get_fishing_buff_levels()
	var tuned := raw_diff - 0.02 * float(fishing_lv) - GameState.get_effective_luck() * 0.8
	if not is_finite(tuned):
		tuned = raw_diff
	difficulty = clampf(tuned, 0.1, 1.0)
	_bar_h = BAR_H + float(fishing_lv) * 1.8
	got_treasure = false
	_treasure_progress = 0.0
	var t_chance := 0.30 + (0.15 if GameState.get_item_count("bait") > 0 else 0.0) + maxf(0.0, GameState.get_effective_luck()) * 0.5
	if GameState.has_profession("treasure_hunter"):
		t_chance = minf(0.85, t_chance * 2.0)
	_has_treasure = _rng.randf() < t_chance
	_treasure_y = _rng.randf_range(0.15, 0.82) * (TRACK_H - 22.0)
	_setup_treasure_node()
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
	var stars := "★☆☆" if difficulty < 0.45 else ("★★☆" if difficulty < 0.72 else "★★★")
	fish_label.text = "目标：%s  %s" % [fish_name, stars]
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
	if bar != null:
		bar.color = Color(0.38, 0.90, 0.42, 0.88) if overlap else Color(0.56, 0.72, 0.44, 0.62)
	for b in _bubbles:
		var dot := b["node"] as ColorRect
		if dot != null:
			dot.position.y -= float(b["speed"]) * delta
			if dot.position.y < -6.0:
				dot.position.y = TRACK_H
				dot.position.x = _rng.randf_range(6.0, track_bg.size.x - 10.0)
	if progress_fill != null:
		progress_fill.color = Color(0.92, 0.40, 0.30, 0.95).lerp(Color(0.36, 0.86, 0.38, 0.98), _progress)
	if overlap:
		_progress += delta * (0.36 + (1.0 - difficulty) * 0.16)
	else:
		# First second is forgiving: the player is still finding the bar.
		var drain := 0.24 + difficulty * 0.14
		if _elapsed < 1.2:
			drain *= 0.35
		_progress -= delta * drain
	if _has_treasure and not got_treasure:
		var t_hit := absf((_bar_y + _bar_h * 0.5) - (_treasure_y + 11.0)) < (_bar_h * 0.5 + 11.0)
		if t_hit:
			_treasure_progress = minf(1.0, _treasure_progress + delta / 1.35)
			if _treasure_progress >= 1.0:
				got_treasure = true
				AudioManager.play_sfx("coin_clink", 1.04, 1.12)
				if _treasure_node != null:
					_treasure_node.modulate = Color(1.4, 1.3, 0.6, 1.0)
		else:
			_treasure_progress = maxf(0.0, _treasure_progress - delta * 0.18)
		if _treasure_bar != null:
			_treasure_bar.size.x = 20.0 * _treasure_progress
	_progress = clampf(_progress, 0.0, 1.0)
	time_label.text = "%d%%" % int(round(_progress * 100.0))
	_apply_layout()

	if _progress >= 1.0:
		_finish(true, _elapsed < 9.0)
	elif _progress <= 0.0:
		_finish(false, false)
	elif _elapsed > 16.0:
		_finish(false, false)


func _setup_treasure_node() -> void:
	if _treasure_node != null and is_instance_valid(_treasure_node):
		_treasure_node.queue_free()
		_treasure_node = null
		_treasure_bar = null
	if not _has_treasure or track_bg == null:
		return
	var tr := TextureRect.new()
	tr.name = "TreasureChest"
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var cpath := "res://assets/sprites/props/sunnyside/chest_closed.png"
	if ResourceLoader.exists(cpath):
		tr.texture = load(cpath) as Texture2D
	tr.size = Vector2(22, 22)
	tr.position = Vector2(track_bg.position.x + (track_bg.size.x - 22.0) * 0.5, track_bg.position.y + _treasure_y)
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.08, 0.06, 0.8)
	bg.position = Vector2(1, 22)
	bg.size = Vector2(20, 4)
	tr.add_child(bg)
	var fill := ColorRect.new()
	fill.color = Color(0.98, 0.82, 0.24, 1.0)
	fill.size = Vector2(0, 4)
	bg.add_child(fill)
	track_bg.get_parent().add_child(tr)
	_treasure_node = tr
	_treasure_bar = fill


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
		AudioManager.play_sfx("fish_catch", 0.96, 1.06)
	else:
		AudioManager.play_sfx("ui_cancel", 0.92, 1.0)
	finished.emit(success, fish_id, perfect)
	queue_free()
