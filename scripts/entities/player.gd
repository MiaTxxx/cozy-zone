extends CharacterBody2D

const Motion := preload("res://scripts/utils/character_motion.gd")
const SpriteHelper := preload("res://scripts/utils/character_sprite_helper.gd")

const MOVE_SPEED := 126.0
const BOAT_MOVE_SPEED := 116.0
const SKI_MOVE_SPEED := 136.0
const SKI_DOWNHILL_VEL := Vector2(0.0, 38.0)
const STEP_INTERVAL := 0.32
const BOAT_TEX := preload("res://assets/sprites/props/sunnyside/coracle_water_strip4.png")

var facing: Vector2 = Vector2.DOWN
var facing_dir_name: String = "down"
var pause_open: bool = false
var is_boating: bool = false
var boat_water_bounds: Rect2 = Rect2()
var is_skiing: bool = false
var is_sitting: bool = false
var is_lying_in_bed: bool = false
var _seat_return_pos: Vector2 = Vector2.ZERO
var _active_seat: Node = null
var _bed_quilt_sprite: Sprite2D = null
var _seat_tween: Tween = null
var _rest_energy_accum: float = 0.0
var _last_dialogue_end_msec: int = 0
var _last_physics_pos: Vector2 = Vector2.ZERO
var _last_physics_pos_valid: bool = false
var _active_target: Node = null
var _step_timer: float = 0.0
var _walk_bob_phase: float = 0.0
var _is_swinging_tool: bool = false
var _is_performing_action: bool = false
var _action_lock_timer: float = 0.0
var _f_tool_held: bool = false
var _mouse_tool_held: bool = false
var _invincible_timer: float = 0.0
var _last_tired_notice_msec: int = 0
const BASE_SPRITE_SCALE := Vector2(0.4, 0.4)
var _impact_scale_tween: Tween = null
var _hold_repeat_guard_msec: int = 0
const NET_SYNC_INTERVAL := 1.0 / 15.0
var _net_sync_accum: float = 0.0
var _last_sent_pos: Vector2 = Vector2(INF, INF)
var _last_sent_dir: int = -1
var _last_sent_anim: int = -1
var _last_sent_bits: int = -1

@onready var target_reticle: TargetReticle = $TargetReticle
@onready var boat_sprite: AnimatedSprite2D = $BoatSprite
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var held_tool_sprite: Sprite2D = $HeldToolSprite
@onready var interaction_finder: Area2D = $InteractionFinder
@onready var prompt_label: Label = $PromptLabel
@onready var prompt_icon: Sprite2D = $PromptIcon
@onready var tool_flash: Sprite2D = $ToolFlash
@onready var action_burst_sprite: Motion = $ActionBurstSprite
@onready var camera: Camera2D = $Camera2D

var _tool_tween: Tween = null
var _hit_tween: Tween = null
var _tool_tex_cache: Dictionary = {}
var _dust_tex: Texture2D = null

func _update_prompt_position() -> void:
	if prompt_label == null:
		return
	var resting := is_sitting or is_lying_in_bed
	var place_below := false
	if not resting and _active_target != null and is_instance_valid(_active_target) and _active_target is Node2D:
		var target_y := (_active_target as Node2D).global_position.y
		if target_y < global_position.y - 4.0:
			place_below = true
	prompt_label.position.y = 10.0 if place_below else -36.0
	prompt_label.position.x = -prompt_label.size.x * prompt_label.scale.x * 0.5

func _center_hint() -> void:
	prompt_label.reset_size()
	_update_prompt_position()

func _ready() -> void:
	var hint := preload("res://scripts/ui/harvest_skin.gd").box(Color("3b2419d8"),Color("e6b97a"),7,1)
	hint.content_margin_left = 7
	hint.content_margin_right = 7
	hint.content_margin_top = 2
	hint.content_margin_bottom = 2
	prompt_label.add_theme_stylebox_override("normal",hint)
	prompt_label.add_theme_font_size_override("font_size", 17)
	prompt_label.add_theme_constant_override("outline_size",1)
	prompt_label.minimum_size_changed.connect(_center_hint)
	_center_hint()
	add_to_group("player")
	_build_boat_frames()
	action_burst_sprite.animation_finished.connect(_on_action_burst_finished)
	_preload_tool_textures()
	_refresh_appearance()
	_refresh_held_tool()
	_apply_world_camera_zoom()
	_apply_camera_scale()
	sprite.play("idle_down")
	prompt_label.visible = false
	if target_reticle != null:
		target_reticle.clear_target()
	_update_finder_position()
	DialogueManager.dialogue_finished.connect(_on_dialogue_finished)
	GameState.outfit_changed.connect(_refresh_appearance)
	GameState.tool_changed.connect(_on_active_tool_changed)
	GameState.day_started.connect(_on_day_started_wake)

func _apply_world_camera_zoom() -> void:
	if camera == null or get_parent() == null or get_parent().get_parent() == null:
		return
	var zoom_value: Variant = get_parent().get_parent().get("camera_zoom")
	if zoom_value == null:
		return
	var z := float(zoom_value)
	if z > 0.0:
		camera.zoom = Vector2(z, z)


func _apply_camera_scale() -> void:
	if camera == null:
		return
	var z := maxf(0.01, camera.zoom.x)
	var resting := is_sitting or is_lying_in_bed
	prompt_label.scale = Vector2.ONE * ((0.78 if resting else 1.0) / z)
	_update_prompt_position()
	prompt_icon.scale = Vector2(2.4 / z, 2.4 / z)
	if target_reticle != null:
		target_reticle.set_size_scale(4.0 / z)


func _preload_tool_textures() -> void:
	for tool_id in GameState.TOOL_ORDER:
		var meta: Dictionary = GameState.TOOL_META.get(tool_id, {})
		var path := str(meta.get("icon", ""))
		if ResourceLoader.exists(path):
			_tool_tex_cache[tool_id] = load(path) as Texture2D
	if ResourceLoader.exists("res://assets/ui/tools/hammer.png"):
		_tool_tex_cache["hammer"] = load("res://assets/ui/tools/hammer.png") as Texture2D


func _on_active_tool_changed(_tool_id: String) -> void:
	_refresh_held_tool()
	if interaction_finder != null and not _is_control_blocked():
		_refresh_interactable()

func _refresh_held_tool() -> void:
	if held_tool_sprite == null or action_burst_sprite.visible:
		return
	var id := GameState.active_tool
	held_tool_sprite.visible = id in Motion.TOOLS and not (is_boating or is_skiing or is_sitting or is_lying_in_bed)
	if held_tool_sprite.visible:
		held_tool_sprite.texture = load(Motion.GEAR+id+".png")
		_place_rest_tool(false)


func _refresh_appearance() -> void:
	if sprite == null:
		return
	if action_burst_sprite.visible:
		_on_action_burst_finished()
	sprite.sprite_frames = SpriteHelper.load_actor_frames(
		GameState.player_gender,
		GameState.player_outfit_style,
		GameState.player_hair_style
	)
	var anim_prefix := "walk_" if velocity.length() > 0.01 else "idle_"
	var anim_name := _resting_animation() if is_sitting or is_lying_in_bed else anim_prefix + facing_dir_name
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim_name):
		sprite.play(anim_name)


func _build_boat_frames() -> void:
	if boat_sprite == null or BOAT_TEX == null:
		return
	var frames := SpriteFrames.new()
	frames.add_animation("row")
	frames.set_animation_speed("row", 6.0)
	frames.set_animation_loop("row", true)
	var fw := int(BOAT_TEX.get_width() / 4)
	var fh := BOAT_TEX.get_height()
	for i in range(4):
		var at := AtlasTexture.new()
		at.atlas = BOAT_TEX
		at.region = Rect2(i * fw, 0, fw, fh)
		frames.add_frame("row", at)
	boat_sprite.sprite_frames = frames


func _on_action_burst_finished() -> void:
	action_burst_sprite.finish()
	_is_swinging_tool = false
	_refresh_held_tool()


func _resting_animation() -> String:
	return "sleep_down" if is_lying_in_bed else "sit_" + facing_dir_name


func _on_dialogue_finished(_story_id: String) -> void:
	_last_dialogue_end_msec = Time.get_ticks_msec()


func set_camera_limits(left: int, top: int, right: int, bottom: int) -> void:
	camera.limit_left = left
	camera.limit_top = top
	camera.limit_right = right
	camera.limit_bottom = bottom


func _is_control_blocked() -> bool:
	return DialogueManager.is_active or SceneManager.is_transitioning or pause_open or GameState.has_open_modal() or get_tree().paused


func _physics_process(delta: float) -> void:
	if is_skiing and GameState.current_scene_id != "tiny_ski":
		is_skiing = false
	# In-scene teleports (ski lift, race start, boat exit) move the player across
	# the map in a single frame. With position smoothing on, the camera then
	# glides toward the new spot for about a second and the player is off-screen
	# while skiing away; snap instead of smoothing over a jump no walk could make.
	if camera != null:
		if _last_physics_pos_valid and global_position.distance_squared_to(_last_physics_pos) > 64.0 * 64.0:
			camera.reset_smoothing()
		_last_physics_pos = global_position
		_last_physics_pos_valid = true
	if _is_control_blocked():
		velocity = Vector2.ZERO
		_step_timer = 0.08
		_walk_bob_phase = 0.0
		_is_performing_action = false
		_action_lock_timer = 0.0
		# A swing that was interrupted by a dialogue/menu/scene change must not
		# land later: the pending on_hit would charge energy behind the overlay.
		if _hit_tween != null and _hit_tween.is_valid():
			_hit_tween.kill()
		_f_tool_held = false
		_mouse_tool_held = false
		sprite.visible = true
		if not is_sitting and not is_lying_in_bed:
			sprite.position = Vector2.ZERO
			sprite.rotation = 0.0
		if action_burst_sprite.visible:
			_on_action_burst_finished()
		sprite.play(_resting_animation() if is_sitting or is_lying_in_bed else "idle_" + facing_dir_name)
		prompt_label.visible = false
		prompt_icon.visible = false
		tool_flash.visible = false
		if target_reticle != null:
			target_reticle.clear_target()
		_refresh_held_tool()
		_tick_network_state_sync(delta, false)
		return

	if _invincible_timer > 0.0:
		_invincible_timer -= delta
		if sprite != null:
			sprite.modulate = Color(1.0, 0.55, 0.55, 1.0) if _invincible_timer > 0.0 else Color.WHITE
	else:
		if sprite != null and sprite.modulate != Color.WHITE:
			sprite.modulate = Color.WHITE

	if _action_lock_timer > 0.0:
		_action_lock_timer -= delta
		if _action_lock_timer <= 0.0:
			_action_lock_timer = 0.0
			_is_performing_action = false

	if _f_tool_held and not Input.is_key_pressed(KEY_F):
		_f_tool_held = false
	if _mouse_tool_held and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_mouse_tool_held = false

	var input_vec := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if is_sitting or is_lying_in_bed:
		velocity = Vector2.ZERO
		prompt_icon.visible = false
		if target_reticle != null:
			target_reticle.clear_target()
		if held_tool_sprite != null:
			held_tool_sprite.visible = false
		prompt_label.text = "[A] 起身" if GameState.using_pad else "[E] 起身"
		prompt_label.visible = true
		_update_prompt_position()
		_rest_energy_accum += delta * (4.0 if is_lying_in_bed else 2.5) * (0.75 if GameState.fullness <= 0 else 1.0)
		if _rest_energy_accum >= 1.0:
			var gain := floorf(_rest_energy_accum)
			_rest_energy_accum -= gain
			GameState.restore_energy(gain)
		if input_vec.length() > 0.15:
			exit_seat()
		_tick_network_state_sync(delta, false)
		return
	if is_boating:
		if input_vec.length() > 0.01:
			velocity = input_vec.normalized() * BOAT_MOVE_SPEED
			_update_facing(input_vec)
			_update_finder_position()
			sprite.play("row_" + facing_dir_name)
		else:
			velocity = Vector2.ZERO
			sprite.play("sit_" + facing_dir_name)
		if boat_sprite != null:
			boat_sprite.flip_h = (facing_dir_name == "left")
	elif is_skiing:
		if input_vec.length() > 0.01:
			velocity = input_vec.normalized() * SKI_MOVE_SPEED + SKI_DOWNHILL_VEL
			_update_facing(input_vec)
		else:
			velocity = SKI_DOWNHILL_VEL
			facing = Vector2.DOWN
			facing_dir_name = "down"
		_update_finder_position()
		sprite.play("ski_" + facing_dir_name)
	elif _is_performing_action:
		velocity = Vector2.ZERO
		if sprite.visible:
			sprite.play("idle_" + facing_dir_name)
	else:
		if input_vec.length() > 0.01:
			var move_speed := MOVE_SPEED * GameState.get_move_speed_multiplier() * (0.55 if GameState.energy <= 0.0 else 1.0)
			if Input.is_key_pressed(KEY_SHIFT) and GameState.energy > 0.0 and not (GameState.current_scene_id in ["cottage_interior"]):
				move_speed *= 1.37
			velocity = input_vec.normalized() * move_speed
			_update_facing(input_vec)
			_update_finder_position()
			sprite.play("walk_" + facing_dir_name)
		else:
			velocity = Vector2.ZERO
			sprite.play("idle_" + facing_dir_name)

	var _pre_move_pos := global_position
	move_and_slide()
	if not is_boating and not is_skiing and input_vec.length() > 0.01 and global_position.distance_to(_pre_move_pos) < 0.1 and get_slide_collision_count() > 0:
		_try_unstuck_if_embedded()
	if is_boating and boat_water_bounds.size.x > 0.0 and boat_water_bounds.size.y > 0.0:
		global_position = global_position.clamp(boat_water_bounds.position, boat_water_bounds.end)

	var is_walking := (not is_boating and not is_skiing and not _is_performing_action and input_vec.length() > 0.01 and get_real_velocity().length() > 8.0)
	if is_walking:
		_walk_bob_phase += delta * 12.5
		sprite.position = Vector2.ZERO
		sprite.rotation = 0.0
	elif not _is_performing_action:
		_walk_bob_phase = 0.0
		sprite.position = Vector2.ZERO
		sprite.rotation = 0.0

	_sync_held_tool_pose(is_walking)

	if not is_boating and not _is_performing_action and (input_vec.length() > 0.01 or is_skiing) and get_real_velocity().length() > 8.0:
		_step_timer -= delta
		if _step_timer <= 0.0:
			var sprint_mult := 0.78 if (Input.is_key_pressed(KEY_SHIFT) and GameState.energy > 0.0 and not is_skiing) else 1.0
			_step_timer = STEP_INTERVAL * (0.72 if is_skiing else sprint_mult)
			var surf := _detect_surface()
			AudioManager.play_footstep(surf)
			_spawn_step_puff(surf)
	else:
		_step_timer = 0.08
	_refresh_interactable()

	if not _is_performing_action and not is_boating and not is_skiing and (_f_tool_held or _mouse_tool_held):
		use_active_tool_in_front()
	_tick_network_state_sync(delta, is_walking or is_skiing or (is_boating and input_vec.length() > 0.01))


func _dir_index_for_name(dir_name: String) -> int:
	match dir_name:
		"up":
			return 1
		"left":
			return 2
		"right":
			return 3
		_:
			return 0


func _tick_network_state_sync(delta: float, is_moving: bool) -> void:
	if not NetworkManager.is_client():
		return
	_net_sync_accum += delta
	if _net_sync_accum < NET_SYNC_INTERVAL:
		return
	_net_sync_accum = 0.0
	var dir_idx := _dir_index_for_name(facing_dir_name)
	var anim_idx := 1 if is_moving else 0
	var bits := 0
	if is_boating:
		bits |= 1
	if is_skiing:
		bits |= 2
	if is_sitting:
		bits |= 4
	if is_lying_in_bed:
		bits |= 8
	if (
		global_position.distance_squared_to(_last_sent_pos) < 0.25
		and dir_idx == _last_sent_dir
		and anim_idx == _last_sent_anim
		and bits == _last_sent_bits
	):
		return
	_last_sent_pos = global_position
	_last_sent_dir = dir_idx
	_last_sent_anim = anim_idx
	_last_sent_bits = bits
	NetworkManager.send_player_state(global_position, dir_idx, anim_idx, bits)

func _sync_held_tool_pose(is_walking: bool) -> void:
	if action_burst_sprite.visible:
		if is_boating or is_skiing:
			_on_action_burst_finished()
		return
	if is_boating or is_skiing or (has_node("Umbrella") and $Umbrella.visible):
		held_tool_sprite.visible = false
		return
	if not held_tool_sprite.visible:
		_refresh_held_tool()
	if held_tool_sprite.visible:
		_place_rest_tool(is_walking)


func _place_rest_tool(is_walking: bool) -> void:
	var id := GameState.active_tool
	var side := facing_dir_name in ["left", "right"]
	var sign_x := -1.0 if facing_dir_name=="left" else 1.0
	var stride := cos(sprite.frame*PI/4.0) if is_walking else 0.0
	var light := id in ["water","seed","harvest"]
	var p := Vector2(4.35,-4.0+stride*1.25)
	if side:
		p = Vector2(0.5-3.9*stride,-4.0-absf(stride))
	held_tool_sprite.flip_h = sign_x < 0
	held_tool_sprite.position = p*Vector2(sign_x,1)
	held_tool_sprite.rotation = sign_x*(0.1 if light else 0.95+stride*0.28)
	held_tool_sprite.scale = Vector2.ONE*0.45
	held_tool_sprite.offset = (Vector2(0.5,0.5)-Motion.pivot(id))*Motion.gear_size(id)*Vector2(sign_x,1)
	held_tool_sprite.z_index = -1 if facing_dir_name=="up" else 1


func _on_day_started_wake(_report: Dictionary) -> void:
	if is_sitting or is_lying_in_bed:
		exit_seat(true)


func _ensure_bed_quilt_sprite() -> Sprite2D:
	if _bed_quilt_sprite != null and is_instance_valid(_bed_quilt_sprite):
		return _bed_quilt_sprite
	var img := Image.create(14, 10, false, Image.FORMAT_RGBA8)
	var dark := Color(0.45, 0.15, 0.22, 1.0)
	var red := Color(0.89, 0.23, 0.27, 1.0)
	var fold := Color(0.96, 0.88, 0.84, 1.0)
	var shade := Color(0.66, 0.16, 0.20, 1.0)
	for y in range(10):
		for x in range(14):
			if x == 0 or x == 13 or y == 9:
				img.set_pixel(x, y, dark)
			elif y <= 1:
				img.set_pixel(x, y, fold)
			elif y == 2:
				img.set_pixel(x, y, dark)
			elif y >= 7:
				img.set_pixel(x, y, shade)
			else:
				img.set_pixel(x, y, red)
	var sp := Sprite2D.new()
	sp.name = "BedQuiltOverlay"
	sp.texture = ImageTexture.create_from_image(img)
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.z_index = 2
	sp.position = Vector2(0.0, -5.0)
	sp.visible = false
	add_child(sp)
	_bed_quilt_sprite = sp
	return sp


func _dir_vec_for_name(dir_name: String) -> Vector2:
	match dir_name:
		"up":
			return Vector2.UP
		"left":
			return Vector2.LEFT
		"right":
			return Vector2.RIGHT
		_:
			return Vector2.DOWN


func enter_seat(seat_pos: Vector2, seat_facing: String = "down", seat_node: Node = null, lie_down: bool = false) -> void:
	if is_boating or is_skiing:
		return
	if not is_sitting and not is_lying_in_bed:
		_seat_return_pos = global_position
	if action_burst_sprite.visible:
		_on_action_burst_finished()
	is_sitting = not lie_down
	is_lying_in_bed = lie_down
	_apply_camera_scale()
	_active_seat = seat_node
	_rest_energy_accum = 0.0
	velocity = Vector2.ZERO
	collision_mask = 0
	z_index = 1
	facing_dir_name = seat_facing
	facing = _dir_vec_for_name(seat_facing)
	_update_finder_position()
	if held_tool_sprite != null:
		held_tool_sprite.visible = false
	var sh := get_node_or_null("Shadow") as CanvasItem
	if sh != null:
		sh.visible = false
	if sprite != null:
		sprite.position = Vector2.ZERO
		SpriteHelper.apply_rest_pose(sprite, lie_down)
		sprite.play(_resting_animation())
	var quilt := _ensure_bed_quilt_sprite()
	quilt.visible = lie_down
	if _seat_tween != null and _seat_tween.is_valid():
		_seat_tween.kill()
	_seat_tween = create_tween()
	_seat_tween.tween_property(self, "global_position", seat_pos, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	AudioManager.play_sfx("step_wood_stone", 0.92, 1.02, -5.0)


func exit_seat(instant: bool = false) -> void:
	if not is_sitting and not is_lying_in_bed:
		return
	var was_lying := is_lying_in_bed
	is_sitting = false
	is_lying_in_bed = false
	_apply_camera_scale()
	_active_seat = null
	_rest_energy_accum = 0.0
	if was_lying and NetworkManager.is_client() and NetworkManager.local_sleep_ready:
		NetworkManager.request_sleep_ready(false)
	if _bed_quilt_sprite != null and is_instance_valid(_bed_quilt_sprite):
		_bed_quilt_sprite.visible = false
	var sh := get_node_or_null("Shadow") as CanvasItem
	if sh != null:
		sh.visible = true
	if sprite != null:
		sprite.offset = Vector2(0.0, -24.0)
		sprite.scale = BASE_SPRITE_SCALE
		sprite.position = Vector2.ZERO
		sprite.rotation = 0.0
		sprite.play("idle_" + facing_dir_name)
	collision_mask = 1
	z_index = 0
	if _seat_tween != null and _seat_tween.is_valid():
		_seat_tween.kill()
	if instant or _seat_return_pos == Vector2.ZERO:
		if _seat_return_pos != Vector2.ZERO:
			global_position = _seat_return_pos
	else:
		_seat_tween = create_tween()
		_seat_tween.tween_property(self, "global_position", _seat_return_pos, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_refresh_held_tool()

func enter_boat(bounds: Rect2) -> void:
	# Seated + boating at once leaves the player unable to walk or row (the
	# coracle guards this too, but the state invariant belongs to the player).
	if is_sitting or is_lying_in_bed:
		exit_seat(true)
	if action_burst_sprite.visible:
		_on_action_burst_finished()
	is_boating = true
	is_skiing = false
	boat_water_bounds = bounds
	collision_mask = 0
	if boat_sprite != null:
		boat_sprite.visible = true
		boat_sprite.play("row")
	if bounds.size.x > 0.0 and bounds.size.y > 0.0:
		global_position = global_position.clamp(bounds.position, bounds.end)
	_refresh_held_tool()


func exit_boat(land_pos: Vector2) -> void:
	is_boating = false
	collision_mask = 1
	if boat_sprite != null:
		boat_sprite.visible = false
	global_position = land_pos
	_refresh_held_tool()

func _get_dust_texture() -> Texture2D:
	if _dust_tex != null:
		return _dust_tex
	var img := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	_dust_tex = ImageTexture.create_from_image(img)
	return _dust_tex


func _spawn_step_puff(surface: String) -> void:
	var parent_node := get_parent()
	if parent_node == null:
		return
	var base_col := Color(0.86, 0.96, 0.80, 0.76)
	match surface:
		"dirt":
			base_col = Color(0.95, 0.85, 0.66, 0.82)
		"snow":
			base_col = Color(0.94, 0.98, 1.0, 0.86)
		"wood_stone":
			base_col = Color(0.88, 0.86, 0.82, 0.52)
	var back_dir := -facing.normalized()
	var side_dir := Vector2(-back_dir.y, back_dir.x)
	var tex := _get_dust_texture()
	for i in range(2):
		var sgn := -1.0 if i == 0 else 1.0
		var puff := Sprite2D.new()
		puff.texture = tex
		puff.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		puff.z_index = -1
		puff.modulate = base_col
		puff.position = position + back_dir * 4.0 + side_dir * (sgn * 2.2) + Vector2(0.0, 1.5)
		parent_node.add_child(puff)
		var drift := puff.position + back_dir * 4.5 + side_dir * (sgn * 3.2) + Vector2(0.0, -4.5)
		var tw := puff.create_tween()
		tw.set_parallel(true)
		tw.tween_property(puff, "position", drift, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(puff, "modulate:a", 0.0, 0.28)
		tw.chain().tween_callback(puff.queue_free)


func _detect_surface() -> String:
	if GameState.current_scene_id == "cottage_interior" or GameState.current_scene_id == "tiny_city":
		return "wood_stone"
	if GameState.current_scene_id == "tiny_ski":
		return "snow"
	var ysort := get_parent()
	if ysort == null or ysort.get_parent() == null:
		return "grass"
	var district := ysort.get_parent().get_node_or_null("DistrictSurface")
	if district != null:
		var surface: String = district.surface_at(global_position)
		if not surface.is_empty():
			return "snow" if GameState.current_season == "winter" and surface != "wood_stone" else surface
	var ground := ysort.get_parent().get_node_or_null("GroundLayer") as TileMapLayer
	if ground == null:
		return "grass"
	var cell := ground.local_to_map(ground.to_local(global_position))
	var c := ground.get_cell_atlas_coords(cell)
	if c in [Vector2i(6, 0), Vector2i(7, 0), Vector2i(6, 1), Vector2i(7, 2), Vector2i(0, 3), Vector2i(6, 5), Vector2i(3, 8), Vector2i(4, 8), Vector2i(5, 8), Vector2i(6, 8), Vector2i(7, 8)]:
		return "wood_stone"
	if c.y == 1 or c.y == 6 or c == Vector2i(4, 5):
		return "snow" if GameState.current_season == "winter" else "dirt"
	return "snow" if GameState.current_season == "winter" else "grass"

func _update_facing(vec: Vector2) -> void:
	if absf(vec.x) > absf(vec.y):
		if vec.x > 0.0:
			facing = Vector2.RIGHT
			facing_dir_name = "right"
		else:
			facing = Vector2.LEFT
			facing_dir_name = "left"
	else:
		if vec.y > 0.0:
			facing = Vector2.DOWN
			facing_dir_name = "down"
		else:
			facing = Vector2.UP
			facing_dir_name = "up"


func _update_finder_position() -> void:
	interaction_finder.position = facing * 10.0


func _resolve_interactable(area: Area2D) -> Node:
	if area == null:
		return null
	if area.has_method("interact"):
		return area
	var parent := area.get_parent()
	if parent != null and parent.has_method("interact"):
		return parent
	return null


func _refresh_interactable() -> void:
	var areas := interaction_finder.get_overlapping_areas()
	var best: Node = null
	var best_dist := INF
	# Resting resources (cooldown / felling) only answer E with a "still
	# recovering" toast. Keep them as a last resort so the prompt can still
	# explain them, but never let one outrank a shop/NPC/sign the player can
	# actually use just because its 20px area happens to be nearer.
	var resting: Node = null
	var resting_dist := INF
	for a in areas:
		if not a.monitorable:
			continue
		var candidate := _resolve_interactable(a)
		if candidate == null:
			continue
		if candidate is CanvasItem and not (candidate as CanvasItem).visible:
			continue
		# A gather target behind the back cannot be hit by the swing that follows
		# (use_active_tool_in_front applies the same rule); allowing E to pick it
		# chopped trees the player was facing away from.
		if _is_gather_target(candidate) and not _target_in_front(candidate):
			continue
		var d := global_position.distance_squared_to(a.global_position)
		if _gather_target_ready(candidate):
			if d < best_dist:
				best_dist = d
				best = candidate
		elif d < resting_dist:
			resting_dist = d
			resting = candidate
	if best == null:
		best = resting

	_active_target = best
	var show_prompt := _should_show_overhead_prompt(_active_target)
	prompt_label.visible = show_prompt
	if _active_target == null:
		prompt_icon.visible = false
		_update_farm_reticle()
		return

	var prompt_text := "互动"
	if _active_target.has_method("get_interaction_prompt"):
		prompt_text = str(_active_target.get_interaction_prompt())

	var t_kind := str(_active_target.get("kind")) if _active_target.get("kind") != null else ""
	# "forage" belongs here too: apple bushes share the gather cooldown, and
	# leaving them in the generic branch advertised "[E] 采集…" on a bush that
	# could only answer with a recovery toast.
	var is_tool_gather := t_kind in ["tree", "ore", "boulder", "bramble", "dig", "fish_spot", "forage"]
	var on_cd := bool(_active_target.call("is_on_cooldown")) if _active_target.has_method("is_on_cooldown") else false
	var matched := _tool_matches_candidate(GameState.active_tool, _active_target) and _target_in_front(_active_target)
	var sug := _suggested_tool_label(_active_target)

	if is_tool_gather:
		if on_cd:
			prompt_label.text = prompt_text
		else:
			if matched:
				prompt_label.text = ("[X] " if GameState.using_pad else "[左键/F] ") + prompt_text
			elif not sug.is_empty():
				var hits_sfx := str(_active_target.call("get_hits_suffix")) if _active_target.has_method("get_hits_suffix") else ""
				prompt_label.text = ("[A] " if GameState.using_pad else "[E] ") + "智能处理 · 需[%s]%s" % [sug, (" " + hits_sfx) if not hits_sfx.is_empty() else ""]
			else:
				prompt_label.text = ("[A] " if GameState.using_pad else "[E] ") + prompt_text
	elif ("plot_id" in _active_target) or ("animal_id" in _active_target) or (str(_active_target.get("actor_id")) == "skeleton" and int(_active_target.get("sparring_hits_left")) > 0):
		if matched:
			prompt_label.text = ("[X] " if GameState.using_pad else "[左键/F] ") + prompt_text
		elif not sug.is_empty():
			prompt_label.text = ("[A] " if GameState.using_pad else "[E] ") + "%s · 需[%s]" % [prompt_text, sug]
		else:
			prompt_label.text = ("[A] " if GameState.using_pad else "[E] ") + prompt_text
	else:
		prompt_label.text = ("[A] " if GameState.using_pad else "[E] ") + prompt_text

	_center_hint()
	_update_farm_reticle()

	var hide_icon: bool = (not show_prompt) or (_active_target.get("hide_prompt_icon") == true) or t_kind == "facility" or t_kind == "chest"
	var icon: Variant = null
	if not hide_icon and _active_target.has_method("get_interaction_icon"):
		icon = _active_target.get_interaction_icon()
	if icon is Texture2D and not str((icon as Texture2D).resource_path).ends_with("search.png"):
		prompt_icon.texture = icon
		prompt_icon.visible = true
	else:
		prompt_icon.visible = false


func _should_show_overhead_prompt(target: Node) -> bool:
	if target == null:
		return false
	if target.is_in_group("giftable_npcs") or target.is_in_group("sunnyside_actors") or target.has_method("get_npc_id"):
		return true
	var t_kind := str(target.get("kind")) if target.get("kind") != null else ""
	if t_kind == "facility":
		var f_id := str(target.get("facility_story_id")) if target.get("facility_story_id") != null else ""
		if f_id in [
			"facility_seed_shop",
			"facility_anvil",
			"facility_community_center",
			"facility_festival_stall",
			"facility_fish_market",
			"facility_quest_board",
			"facility_minecart",
		]:
			return true
	var scr: Script = target.get_script() as Script
	if scr != null:
		var sp := scr.resource_path
		if sp.get_file() in ["secret_door.gd", "mine_elevator.gd", "mine_ladder.gd", "portal_zone.gd", "market_service.gd", "mill_keeper.gd", "kitchen_range.gd"]:
			return true
	var nm := str(target.name)
	if "Door" in nm or "Elevator" in nm or "Ladder" in nm:
		return true
	return false

func play_tool_flash(icon: Texture2D) -> void:
	if icon == null:
		return
	tool_flash.texture = icon
	tool_flash.position = Vector2(0, -14)
	tool_flash.modulate.a = 1.0
	tool_flash.visible = true
	if _tool_tween != null and _tool_tween.is_valid():
		_tool_tween.kill()
	_tool_tween = create_tween().set_parallel(true)
	_tool_tween.tween_property(tool_flash, "position:y", -24.0, 0.45)
	_tool_tween.tween_property(tool_flash, "modulate:a", 0.0, 0.45)
	_tool_tween.chain().tween_callback(_hide_tool_flash)


func _hide_tool_flash() -> void:
	tool_flash.visible = false


func set_action_lock(duration_sec: float) -> void:
	if duration_sec > _action_lock_timer:
		_action_lock_timer = duration_sec
		_is_performing_action = true


func release_action_lock() -> void:
	_action_lock_timer = 0.0
	_is_performing_action = false


func play_tool_action(tool_id: String, lock_sec: float = 0.32, on_hit: Callable = Callable()) -> void:
	if tool_id in GameState.TOOL_ORDER and GameState.active_tool != tool_id:
		GameState.set_active_tool(tool_id)

	if NetworkManager.is_client():
		NetworkManager.send_tool_swing(tool_id, facing)
	if lock_sec > 0.0:
		_is_performing_action = true
		_action_lock_timer = maxf(_action_lock_timer, lock_sec)

	var icon_path := "res://assets/ui/tools/%s.png" % tool_id
	if GameState.TOOL_META.has(tool_id):
		icon_path = str(GameState.TOOL_META[tool_id].get("icon", icon_path))
	var icon_tex: Texture2D = _tool_tex_cache.get(tool_id, null) as Texture2D
	if icon_tex == null and ResourceLoader.exists(icon_path):
		icon_tex = load(icon_path) as Texture2D
	if icon_tex != null:
		play_tool_flash(icon_tex)

	if not (is_boating or is_skiing or is_sitting or is_lying_in_bed):
		var key := SpriteHelper.player_key(GameState.player_gender, GameState.player_outfit_style, GameState.player_hair_style)
		if action_burst_sprite.start(sprite,held_tool_sprite,key,tool_id,facing_dir_name,lock_sec):
			_is_swinging_tool = true

	if tool_id == "sword" and get_parent() != null:
		ToolVfxHelper.spawn_slash_arc(get_parent(), global_position, facing, Color(1.0, 0.94, 0.68, 0.95))

	if on_hit.is_valid():
		if _hit_tween != null and _hit_tween.is_valid():
			_hit_tween.kill()
		var hit_delay := minf(0.08, maxf(0.04, lock_sec * 0.36))
		_hit_tween = create_tween()
		_hit_tween.tween_interval(hit_delay)
		_hit_tween.tween_callback(on_hit)

func _world_root() -> Node:
	var p := get_parent()
	if p != null and p.get_parent() != null:
		return p.get_parent()
	return null


func _update_farm_reticle() -> void:
	if target_reticle == null:
		return
	if is_boating or is_skiing or is_sitting or is_lying_in_bed or not (GameState.current_scene_id in ["cottage_yard", "windmill_market"]):
		target_reticle.clear_target()
		return
	var world := _world_root()
	if GameState.active_tool == "shovel" and _active_target == null and world != null and world.has_method("can_till_world_pos"):
		var check: Dictionary = world.call("can_till_world_pos", global_position + facing * 18.0)
		if bool(check.get("ok", false)):
			target_reticle.show_tile(check["pos"] as Vector2, Color(0.98, 0.88, 0.42, 0.85))
			return
	elif GameState.active_tool in ["seed", "water"] and _active_target != null and ("plot_id" in _active_target):
		if _tool_matches_candidate(GameState.active_tool, _active_target):
			var col := Color(0.55, 0.92, 1.0, 0.85) if GameState.active_tool == "water" else Color(0.68, 0.98, 0.56, 0.85)
			target_reticle.show_tile((_active_target as Node2D).global_position + Vector2(0, 4), col)
			return
	target_reticle.clear_target()


func _tool_matches_candidate(tool_id: String, cand: Node) -> bool:
	if cand == null or not cand.has_method("interact"):
		return false
	var cand_kind := str(cand.get("kind")) if cand.get("kind") != null else ""
	match tool_id:
		"axe":
			return cand_kind == "tree" or ("uid" in cand)
		"pickaxe":
			if cand_kind == "ore" or cand_kind == "boulder" or ("uid" in cand):
				return true
			if "plot_id" in cand:
				var pid_c := str(cand.get("plot_id"))
				return pid_c.begins_with("free_") and GameState.get_farm_plot(pid_c).is_empty()
			return false
		"shovel":
			return cand_kind == "dig"
		"rod":
			return cand_kind == "fish_spot"
		"sword":
			if cand_kind == "bramble":
				return true
			return str(cand.get("actor_id")) == "skeleton" and int(cand.get("sparring_hits_left")) > 0
		"seed", "water", "harvest":
			if "plot_id" in cand:
				var plot := GameState.get_farm_plot(str(cand.get("plot_id")))
				if tool_id == "seed":
					return plot.is_empty()
				if tool_id == "water":
					return not plot.is_empty() and int(plot.get("stage", 0)) < GameState.FARM_MAX_STAGE and not bool(plot.get("watered", false))
				if tool_id == "harvest":
					return not plot.is_empty() and int(plot.get("stage", 0)) >= GameState.FARM_MAX_STAGE
			if tool_id == "harvest":
				return ("animal_id" in cand) or cand_kind == "forage"
			return false
		_:
			return false


func _suggested_tool_label(cand: Node) -> String:
	if cand == null:
		return ""
	var cand_kind := str(cand.get("kind")) if cand.get("kind") != null else ""
	match cand_kind:
		"tree":
			return "伐木斧"
		"ore", "boulder":
			return "采矿镐"
		"dig":
			return "寻宝铲"
		"fish_spot":
			return "垂钓竿"
		"bramble":
			return "练习木剑"
		"forage":
			return "采收篮"
	if "plot_id" in cand:
		var plot := GameState.get_farm_plot(str(cand.get("plot_id")))
		if plot.is_empty():
			return "播种袋"
		if int(plot.get("stage", 0)) >= GameState.FARM_MAX_STAGE:
			return "采收篮"
		if not bool(plot.get("watered", false)):
			return "洒水壶"
		return ""
	if "animal_id" in cand:
		return "采收篮"
	if str(cand.get("actor_id")) == "skeleton" and int(cand.get("sparring_hits_left")) > 0:
		return "练习木剑"
	return ""


func _tool_action_duration(tool_id: String, target: Node = null) -> float:
	if target != null and str(target.get("kind")) == "fish_spot":
		return 1.25
	match tool_id:
		"axe":
			return 0.24
		"pickaxe":
			return 0.22
		"shovel":
			return 0.24
		"rod":
			return 0.28
		"sword":
			return 0.20
		_:
			return 0.22


func trigger_impact_juice(shake_px: float = 2.0, hitstop_sec: float = 0.028) -> void:
	if camera != null:
		var cam_tw := create_tween()
		cam_tw.tween_property(camera, "offset", Vector2(shake_px, -shake_px * 0.6), 0.035)
		cam_tw.tween_property(camera, "offset", Vector2(-shake_px * 0.8, shake_px * 0.5), 0.04)
		cam_tw.tween_property(camera, "offset", Vector2.ZERO, 0.055)
	if sprite != null and not is_sitting and not is_lying_in_bed:
		if _impact_scale_tween != null and _impact_scale_tween.is_valid():
			_impact_scale_tween.kill()
		_impact_scale_tween = create_tween()
		_impact_scale_tween.tween_property(sprite, "scale", Vector2(BASE_SPRITE_SCALE.x * 1.06, BASE_SPRITE_SCALE.y * 0.94), 0.04)
		_impact_scale_tween.tween_property(sprite, "scale", BASE_SPRITE_SCALE, 0.07)
	if hitstop_sec > 0.0 and DisplayServer.get_name() != "headless" and is_inside_tree():
		var prev_scale := Engine.time_scale
		if prev_scale >= 0.95:
			Engine.time_scale = 0.15
			get_tree().create_timer(hitstop_sec, true, false, true).timeout.connect(func() -> void:
				Engine.time_scale = prev_scale
			)


func take_damage(amount: float, from_pos: Vector2 = Vector2.ZERO) -> void:
	if _invincible_timer > 0.0 or _is_control_blocked():
		return
	var reduced_dmg := maxf(1.0, amount - float(GameState.get_player_defense()))
	GameState.damage_health(reduced_dmg)
	_invincible_timer = 1.0
	AudioManager.play_sfx("step_wood_stone", 0.68, 0.78)
	if sprite != null:
		sprite.modulate = Color(1.0, 0.4, 0.4, 1.0)
	var knock_dir := (global_position - from_pos).normalized() if from_pos != Vector2.ZERO else Vector2.DOWN
	if not is_sitting and not is_lying_in_bed:
		# Seated players must stay on the seat/bed instead of being slid off it.
		var tw := create_tween()
		tw.tween_property(self, "global_position", global_position + knock_dir * 10.0, 0.10).set_trans(Tween.TRANS_QUAD)
	if camera != null:
		var cam_tw := create_tween()
		cam_tw.tween_property(camera, "offset", Vector2(2.0, -1.0), 0.05)
		cam_tw.tween_property(camera, "offset", Vector2(-2.0, 1.0), 0.05)
		cam_tw.tween_property(camera, "offset", Vector2.ZERO, 0.08)
	if GameState.health <= 0.0:
		_on_player_died()


func _on_player_died() -> void:
	GameState.handle_player_death()
	GameState.set_health(maxf(1.0, GameState.max_health * 0.6))
	_invincible_timer = 2.0
	SceneManager.transition_to("cottage_yard", "DefaultSpawn")


func _hit_monsters_in_front() -> bool:
	if GameState.active_tool != "sword":
		return false
	var hit_any := false
	var atk := GameState.get_combat_attack()
	var power := int(atk["damage"])
	var is_crit := bool(atk["crit"])
	var monsters := get_tree().get_nodes_in_group("monsters")
	var space := get_world_2d().direct_space_state
	for raw_monster in monsters:
		if not (raw_monster is Node2D):
			continue
		var monster := raw_monster as Node2D
		if not is_instance_valid(monster):
			continue
		var to_monster := monster.global_position - global_position
		if to_monster.length() > 42.0:
			continue
		if to_monster.length() > 0.1 and to_monster.normalized().dot(facing.normalized()) < 0.1:
			continue
		if monster.has_method("take_damage"):
			# Mine rocks and other gatherables carry a solid body on the world
			# layer; without a line-of-sight test the sword killed slimes hiding
			# behind one. Other monsters are excluded so one swing can still
			# reach a whole cluster, but walls/rocks stop it.
			var excludes: Array[RID] = [get_rid()]
			for raw_other in monsters:
				if raw_other != monster and raw_other is CollisionObject2D:
					excludes.append((raw_other as CollisionObject2D).get_rid())
			var query := PhysicsRayQueryParameters2D.create(global_position, monster.global_position, 1, excludes)
			var obstruction := space.intersect_ray(query)
			if not obstruction.is_empty() and obstruction.get("collider") != monster:
				continue
			monster.call("take_damage", power, global_position)
			if is_crit and get_parent() != null:
				ToolVfxHelper.spawn_floating_text(get_parent(), monster.global_position + Vector2(0, -24), "暴击 -%d!" % power, Color(1.0, 0.88, 0.24, 1.0), 14)
			hit_any = true
	if hit_any:
		GameState.add_skill_xp("combat", 2)
		AudioManager.play_sfx("sword_swing", 0.95, 1.12)
	return hit_any


func use_active_tool_in_front() -> void:
	if is_boating or is_skiing or _is_performing_action:
		return
	if Time.get_ticks_msec() < _hold_repeat_guard_msec:
		return
	if _hit_monsters_in_front():
		play_tool_action("sword", 0.28)
		return
	var exhausted := _tool_energy_exhausted(GameState.active_tool)
	_refresh_interactable()
	var areas := interaction_finder.get_overlapping_areas()
	var matched: Node = null
	var best_dist := INF
	var fallback_cand: Node = null
	var fallback_dist := INF
	for a in areas:
		if not a.monitorable:
			continue
		var cand := _resolve_interactable(a)
		if cand == null:
			continue
		if cand is CanvasItem and not (cand as CanvasItem).visible:
			continue
		# Gather targets behind the player are out of reach of a forward swing;
		# keeping them out of the fallback also stops the "wrong tool" hint loop.
		if _is_gather_target(cand) and not _target_in_front(cand):
			continue
		var d := global_position.distance_squared_to(a.global_position)
		if _tool_matches_candidate(GameState.active_tool, cand) and d < best_dist:
			best_dist = d
			matched = cand
		elif d < fallback_dist:
			fallback_dist = d
			fallback_cand = cand

	if matched != null:
		if exhausted:
			_announce_tired()
			return
		var active_id := GameState.active_tool
		var dur := _tool_action_duration(active_id, matched)
		play_tool_action(active_id, dur, func() -> void:
			if not is_instance_valid(matched):
				return
			# The swing may have been cancelled by a dialogue/menu/scene change;
			# a cancelled swing must not still spend energy and harvest.
			if not _is_performing_action or _is_control_blocked():
				return
			if matched.has_method("apply_tool_hit"):
				matched.apply_tool_hit(self, active_id)
			elif matched.has_method("interact"):
				matched.interact(self)
		)
		return

	if fallback_cand != null:
		var f_kind := str(fallback_cand.get("kind")) if fallback_cand.get("kind") != null else ""
		if (f_kind == "facility" or f_kind == "chest") and fallback_cand.has_method("interact"):
			fallback_cand.interact(self)
			# Facility/chest interactions do not swing, so nothing would throttle
			# hold-to-repeat: without this the interact fires once per physics frame.
			_hold_repeat_guard_msec = Time.get_ticks_msec() + 400
			return
		if exhausted:
			_announce_tired()
			return
		var sug := _suggested_tool_label(fallback_cand)
		if not sug.is_empty():
			GameState.toast_requested.emit("目标需要[%s]（或按 [E/手柄A] 智能使用）" % sug)
		AudioManager.play_sfx("ui_click", 1.05, 1.15, -6.0)
		play_tool_action(GameState.active_tool, 0.24)
		return

	if exhausted:
		_announce_tired()
		return
	var world := _world_root()
	if GameState.active_tool == "shovel" and world != null and world.has_method("try_till_at"):
		if bool(world.call("try_till_at", global_position + facing * 18.0, self)):
			play_tool_action("shovel", 0.34)
			return
	if GameState.active_tool == "water" and world != null and world.has_method("is_near_water_source"):
		if bool(world.call("is_near_water_source", global_position + facing * 18.0)):
			GameState.refill_water_can()
			AudioManager.play_sfx("water_splash", 0.96, 1.08, -2.0)
			if get_parent() != null:
				ToolVfxHelper.spawn_water_droplets(get_parent(), global_position + facing * 16.0)
				ToolVfxHelper.spawn_floating_text(get_parent(), global_position + Vector2(0, -16), "水壶已装满!", Color(0.55, 0.92, 1.0, 1.0), 12)
			GameState.toast_requested.emit("洒水壶已装满 (%d/%d)" % [GameState.water_can_charges, GameState.get_water_can_max()])
			play_tool_action("water", 0.30)
			return
	AudioManager.play_sfx("ui_click", 1.05, 1.15, -6.0)
	play_tool_action(GameState.active_tool, 0.26)


func _tool_energy_exhausted(tool_id: String) -> bool:
	return GameState.energy <= 0.0 and GameState.get_tool_energy_cost(tool_id) > 0.0


func _announce_tired() -> void:
	var now := Time.get_ticks_msec()
	if now - _last_tired_notice_msec < 1200:
		return
	_last_tired_notice_msec = now
	GameState.toast_requested.emit("体力耗尽了……按 [X] 吃点东西再来干活")


func _target_in_front(target: Node) -> bool:
	if not (target is Node2D):
		return true
	var to_target := (target as Node2D).global_position - global_position
	if to_target.length_squared() < 0.25:
		return true
	return to_target.normalized().dot(facing.normalized()) >= -0.2


func _is_gather_target(cand: Node) -> bool:
	if cand == null:
		return false
	var cand_kind := str(cand.get("kind")) if cand.get("kind") != null else ""
	if cand_kind in ["tree", "ore", "boulder", "bramble", "dig", "fish_spot", "forage"]:
		return true
	return ("plot_id" in cand) or ("animal_id" in cand)


func _gather_target_ready(cand: Node) -> bool:
	if not _is_gather_target(cand):
		return true
	if cand.has_method("is_on_cooldown"):
		return not bool(cand.call("is_on_cooldown"))
	return true


func _open_crafting_menu() -> void:
	var top: Node = self
	while top.get_parent() != null and top.get_parent() != get_tree().root:
		top = top.get_parent()
	var scene_res := load("res://scenes/ui/crafting_menu.tscn") as PackedScene
	if scene_res == null:
		return
	var menu := scene_res.instantiate()
	top.add_child(menu)
	if menu.has_method("open_shop"):
		menu.call("open_shop")


func _open_world_map() -> void:
	var cur: Node = self
	while cur != null:
		if cur.has_method("open_world_map"):
			cur.call("open_world_map")
			return
		cur = cur.get_parent()


func _cycle_owned_tool(step: int) -> void:
	var owned: Array[String] = []
	for tid in GameState.TOOL_ORDER:
		if GameState.has_tool(tid):
			owned.append(tid)
	if owned.is_empty():
		return
	var idx := owned.find(GameState.active_tool)
	if idx < 0:
		idx = 0
	var next_idx := (idx + step + owned.size()) % owned.size()
	GameState.set_active_tool(owned[next_idx])


func _open_quest_journal() -> void:
	var top: Node = self
	while top.get_parent() != null and top.get_parent() != get_tree().root:
		top = top.get_parent()
	var scene_res := load("res://scenes/ui/quest_board.tscn") as PackedScene
	if scene_res == null:
		return
	var board := scene_res.instantiate()
	top.add_child(board)
	if board.has_method("open_board"):
		board.call("open_board", "journal")


func _try_gift_nearby() -> void:
	var best: Node2D = null
	var best_dist := INF
	for npc in get_tree().get_nodes_in_group("giftable_npcs"):
		if not (npc is Node2D):
			continue
		var node2d := npc as Node2D
		if not node2d.visible:
			continue
		var d := global_position.distance_squared_to(node2d.global_position)
		if d < best_dist and d <= 48.0 * 48.0:
			best_dist = d
			best = node2d
	if best == null:
		GameState.toast_requested.emit("附近没有可以互赠礼物的人")
		return
	if DisplayServer.get_name() != "headless" and not NetworkManager.is_client() and best.has_method("get_npc_id"):
		var top: Node = self
		while top.get_parent() != null and top.get_parent() != get_tree().root:
			top = top.get_parent()
		var gm := preload("res://scripts/ui/gift_modal.gd").new()
		top.add_child(gm)
		gm.call("open_for_npc", best, str(best.call("get_npc_id")))
		return
	if best.has_method("receive_gift"):
		best.call("receive_gift")


func _unhandled_input(event: InputEvent) -> void:
	if _is_control_blocked():
		return
	if event.is_action_pressed("interact"):
		if Time.get_ticks_msec() - _last_dialogue_end_msec < 160:
			return
		if is_sitting or is_lying_in_bed:
			exit_seat()
			get_viewport().set_input_as_handled()
			return
		if _is_performing_action:
			return
		_refresh_interactable()
		if _active_target != null and _active_target.has_method("interact"):
			_active_target.interact(self)
			get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.keycode == KEY_F:
		if is_sitting or is_lying_in_bed:
			return
		if event.pressed:
			_f_tool_held = true
			if not event.echo:
				use_active_tool_in_front()
		else:
			_f_tool_held = false
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode >= KEY_1 and event.keycode <= KEY_8:
		var tool_index := int(event.keycode - KEY_1)
		if tool_index >= 0 and tool_index < GameState.TOOL_ORDER.size():
			GameState.set_active_tool(GameState.TOOL_ORDER[tool_index])
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_9, KEY_0, KEY_MINUS, KEY_EQUAL]:
		var hotbar_index := 0
		if event.keycode == KEY_0:
			hotbar_index = 1
		elif event.keycode == KEY_MINUS:
			hotbar_index = 2
		elif event.keycode == KEY_EQUAL:
			hotbar_index = 3
		GameState.use_hotbar_slot(hotbar_index)
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_C:
		_open_crafting_menu()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_J:
		_open_quest_journal()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		_open_world_map()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_Q:
		var next_s := GameState.cycle_active_seed(1)
		if not next_s.is_empty():
			AudioManager.play_sfx("ui_click", 1.0, 1.08, -4.0)
			GameState.toast_requested.emit("当前种子：%s (×%d)" % [str(GameState.ITEM_NAMES.get(next_s, next_s)), GameState.get_item_count(next_s)])
		else:
			GameState.toast_requested.emit("背包里还没有种子，去风车集市种子铺看看吧")
		get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton and event.pressed:
		match event.button_index:
			JOY_BUTTON_LEFT_SHOULDER:
				_cycle_owned_tool(-1)
				get_viewport().set_input_as_handled()
			JOY_BUTTON_RIGHT_SHOULDER:
				_cycle_owned_tool(1)
				get_viewport().set_input_as_handled()
			JOY_BUTTON_X:
				if not is_sitting and not is_lying_in_bed:
					use_active_tool_in_front()
					get_viewport().set_input_as_handled()
			JOY_BUTTON_Y:
				var eaten_gp := GameState.eat_best_food()
				if not eaten_gp.is_empty():
					var ip_gp := GameState.get_item_icon(str(eaten_gp.get("item", "")))
					if ResourceLoader.exists(ip_gp):
						play_tool_flash(load(ip_gp) as Texture2D)
				get_viewport().set_input_as_handled()
			JOY_BUTTON_BACK:
				_open_world_map()
				get_viewport().set_input_as_handled()
			JOY_BUTTON_LEFT_STICK:
				_try_gift_nearby()
				get_viewport().set_input_as_handled()
			JOY_BUTTON_RIGHT_STICK:
				_open_crafting_menu()
				get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_G:
		_try_gift_nearby()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_X:
		var eaten := GameState.eat_best_food()
		if not eaten.is_empty():
			var icon_path := GameState.get_item_icon(str(eaten.get("item", "")))
			if ResourceLoader.exists(icon_path):
				play_tool_flash(load(icon_path) as Texture2D)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if is_sitting or is_lying_in_bed:
			return
		if event.pressed:
			if Time.get_ticks_msec() - _last_dialogue_end_msec < 160:
				return
			# Auto-face toward clicked world point so clicks hit what the player aims at.
			var click_world := get_global_mouse_position()
			var delta_m := click_world - global_position
			if delta_m.length() > 6.0:
				if absf(delta_m.x) > absf(delta_m.y):
					facing = Vector2.RIGHT if delta_m.x > 0.0 else Vector2.LEFT
					facing_dir_name = "right" if delta_m.x > 0.0 else "left"
				else:
					facing = Vector2.DOWN if delta_m.y > 0.0 else Vector2.UP
					facing_dir_name = "down" if delta_m.y > 0.0 else "up"
				interaction_finder.position = facing * 10.0
			_mouse_tool_held = true
			use_active_tool_in_front()
		else:
			_mouse_tool_held = false
		get_viewport().set_input_as_handled()


func _try_unstuck_if_embedded() -> bool:
	var world := get_world_2d()
	if world == null:
		return false
	var space := world.direct_space_state
	if space == null:
		return false
	var inner := RectangleShape2D.new()
	inner.size = Vector2(8.0, 4.0)
	var q := PhysicsShapeQueryParameters2D.new()
	q.shape = inner
	q.collision_mask = 1
	q.collide_with_areas = false
	q.collide_with_bodies = true
	q.transform = Transform2D(0.0, global_position + Vector2(0.0, 1.0))
	if space.intersect_shape(q, 1).is_empty():
		return false
	var full := RectangleShape2D.new()
	full.size = Vector2(10.0, 6.0)
	q.shape = full
	var origin := global_position
	for r in [6.0, 12.0, 18.0, 24.0, 28.0]:
		for i in range(16):
			var ang := TAU * float(i) / 16.0
			var cand := origin + Vector2(cos(ang), sin(ang)) * float(r)
			q.transform = Transform2D(0.0, cand + Vector2(0.0, 1.0))
			if space.intersect_shape(q, 1).is_empty():
				global_position = cand
				return true
	return false
