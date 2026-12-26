extends Node2D

const Motion := preload("res://scripts/utils/character_motion.gd")
const SpriteHelper := preload("res://scripts/utils/character_sprite_helper.gd")
const BOAT_TEX := preload("res://assets/sprites/props/sunnyside/coracle_water_strip4.png")

const DIR_NAMES: Array[String] = ["down", "up", "left", "right"]
const INTERP_DURATION := 0.10
# NameLabel's design box: offset_left -36 .. offset_right 180 in remote_player.tscn.
const NAME_LABEL_WIDTH := 216.0
# ChatBubble design box (offset_left -56 .. offset_right 280).
const CHAT_BUBBLE_MAX_W := 336.0

var peer_id: int = -1
var player_uid: String = ""
var friend_code: String = ""
var display_name: String = "旅人"
var gender: String = "boy"
var outfit_style: String = "classic"
var hair_style: String = "curlyhair"
var facing_dir_name: String = "down"

var _start_pos: Vector2 = Vector2.ZERO
var _target_pos: Vector2 = Vector2.ZERO
var _interp_elapsed: float = INTERP_DURATION
var _state_bits: int = 0
var _anim_idx: int = 0
var _name_base_font_size: int = 0
var _motion: Motion
var _chat_tween: Tween = null
var _chat_hide_timer: float = 0.0
# One player sheet becomes dozens of AtlasTexture slices (48 on the full sheet).
# A zone snapshot re-emits join for peers that are already on screen, and a
# wardrobe confirm without changes still broadcasts, so the same look was rebuilt
# repeatedly. The look space is small (gender x outfit x hair), so share the
# built frames; AnimatedSprite2D never mutates sprite_frames.
static var _frames_cache: Dictionary = {}

@onready var boat_sprite: AnimatedSprite2D = $BoatSprite
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var held_tool_sprite: Sprite2D = $HeldToolSprite
@onready var name_label: Label = $NameLabel
@onready var chat_bubble: Label = $ChatBubble


func _ready() -> void:
	_build_boat_frames()
	_motion = Motion.new()
	add_child(_motion)
	if held_tool_sprite != null:
		held_tool_sprite.visible = false
	if chat_bubble != null:
		chat_bubble.visible = false
		chat_bubble.modulate.a = 0.0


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


func setup(p_peer_id: int, state: Dictionary, camera_zoom: float = 3.0) -> void:
	peer_id = p_peer_id
	player_uid = str(state.get("player_uid", ""))
	friend_code = str(state.get("friend_code", ""))
	display_name = str(state.get("player_name", "旅人"))
	gender = str(state.get("player_gender", "boy"))
	outfit_style = str(state.get("player_outfit_style", "classic"))
	hair_style = str(state.get("player_hair_style", "curlyhair"))
	var init_pos: Vector2 = state.get("pos", Vector2(240.0, 190.0))
	if not init_pos.is_finite():
		init_pos = Vector2(240.0, 190.0)
	global_position = init_pos
	_start_pos = init_pos
	_target_pos = init_pos
	_interp_elapsed = INTERP_DURATION

	if name_label != null:
		name_label.text = display_name
		_fit_name_label()
	apply_zoom_scale(camera_zoom)
	_refresh_appearance()
	apply_network_state(state, true)


func apply_zoom_scale(camera_zoom: float) -> void:
	var inv := 1.0 / maxf(0.01, camera_zoom)
	if name_label != null:
		name_label.scale = Vector2(inv, inv)
		_center_name_label()
	if chat_bubble != null:
		chat_bubble.scale = Vector2(inv, inv)
		# The centring offset depends on the counter-scale: a resize/zoom change
		# must re-centre the bubble, not keep the offset computed at the old zoom.
		_fit_chat_bubble()


func _fit_name_label() -> void:
	if name_label == null:
		return
	if _name_base_font_size <= 0:
		_name_base_font_size = name_label.get_theme_font_size("font_size")
	var font := name_label.get_theme_font("font")
	if font == null:
		return
	var text_w := font.get_string_size(
		name_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, _name_base_font_size
	).x
	var font_size := _name_base_font_size
	if text_w > NAME_LABEL_WIDTH:
		# A 16-char CJK name measures 320 px at the design size, and a Label's
		# minimum size wins over its offsets: the 216 px box grew to the right and
		# the name slid ~17 px off the actor's head. Fit the font to the box
		# instead of truncating, so the full name still tells players apart.
		font_size = maxi(8, int(floor(float(_name_base_font_size) * NAME_LABEL_WIDTH / text_w)))
	name_label.add_theme_font_size_override("font_size", font_size)
	name_label.size = Vector2(NAME_LABEL_WIDTH, name_label.size.y)
	_center_name_label()


func _center_name_label() -> void:
	if name_label == null:
		return
	# The scene pins offset_left = -36, which only centres a 216 px box at the
	# scene's 1/3 scale. Worlds with camera_zoom 4 (tiny_city, cottage_interior,
	# tiny_ski) scale the label to 1/4 and put every name 9 px left of its actor;
	# derive the offset from the live size and scale instead of hard-coding it.
	name_label.position.x = -name_label.size.x * name_label.scale.x * 0.5


func _fit_chat_bubble() -> void:
	if chat_bubble == null:
		return
	var font := chat_bubble.get_theme_font("font")
	var font_size := chat_bubble.get_theme_font_size("font_size")
	var width := CHAT_BUBBLE_MAX_W
	if font != null:
		width = minf(CHAT_BUBBLE_MAX_W, font.get_string_size(chat_bubble.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	chat_bubble.size = Vector2(width, chat_bubble.size.y)
	# The Label is counter-scaled (1/zoom) so its drawn width is `width` SCREEN px;
	# centre that drawn box on the speaker instead of leaving it anchored at the
	# scene left offset (and do not offset by the unscaled local width).
	chat_bubble.position.x = -width * chat_bubble.scale.x * 0.5

func apply_appearance(p_gender: String, p_outfit: String, p_hair: String) -> void:
	gender = "girl" if p_gender == "girl" else "boy"
	outfit_style = "sunnyside" if p_outfit == "sunnyside" else "classic"
	hair_style = p_hair if (p_hair in GameState.SUNNYSIDE_HAIRS) else hair_style
	_refresh_appearance()


func _refresh_appearance() -> void:
	if sprite == null:
		return
	var key := "%s|%s|%s" % [gender, outfit_style, hair_style]
	var frames := _frames_cache.get(key, null) as SpriteFrames
	if frames == null:
		frames = SpriteHelper.load_actor_frames(gender, outfit_style, hair_style)
		_frames_cache[key] = frames
	if sprite.sprite_frames != frames:
		if _motion:
			_motion.finish()
		sprite.sprite_frames = frames
	_play_current_anim()


func apply_network_state(state: Dictionary, snap: bool = false) -> void:
	var next_pos: Vector2 = state.get("pos", _target_pos)
	if not next_pos.is_finite():
		# A physics glitch or hand-rolled client can serialize NaN/INF. The server
		# teleport check compares with > and NaN fails that, so the value reached
		# every observer; assigning it to global_position made the peer vanish and
		# poisoned distance_to() for the rest of the session. Keep the last good pos.
		next_pos = _target_pos
	if snap or global_position.distance_to(next_pos) > 140.0:
		global_position = next_pos
		_start_pos = next_pos
		_target_pos = next_pos
		_interp_elapsed = INTERP_DURATION
	else:
		_start_pos = global_position
		_target_pos = next_pos
		_interp_elapsed = 0.0

	var dir_idx := clampi(int(state.get("dir_idx", 0)), 0, DIR_NAMES.size() - 1)
	facing_dir_name = DIR_NAMES[dir_idx]
	_anim_idx = int(state.get("anim_idx", 0))
	_state_bits = int(state.get("state_bits", 0))

	if (_state_bits & 15) != 0:
		_motion.finish()
	var is_boating := (_state_bits & 1) != 0
	var is_sitting := (_state_bits & 4) != 0
	var is_lying := (_state_bits & 8) != 0
	if boat_sprite != null:
		boat_sprite.visible = is_boating
		if is_boating:
			boat_sprite.flip_h = (facing_dir_name == "left")
			if not boat_sprite.is_playing():
				boat_sprite.play("row")
		else:
			boat_sprite.stop()
	if sprite != null:
		var resting := is_sitting or is_lying
		z_index = 1 if resting else 0
		$Shadow.visible = not resting
		if resting:
			SpriteHelper.apply_rest_pose(sprite, is_lying)
		else:
			sprite.offset = Vector2(0.0, -24.0)
			sprite.scale = Vector2(0.4, 0.4)
		sprite.rotation = 0.0
	_play_current_anim()


func _play_current_anim() -> void:
	if sprite == null or sprite.sprite_frames == null:
		return
	var prefix := "walk_" if _anim_idx == 1 else "idle_"
	var anim := prefix + facing_dir_name
	if _state_bits & 8:
		anim = "sleep_down"
	elif _state_bits & 4:
		anim = "sit_"+facing_dir_name
	elif _state_bits & 2:
		anim = "ski_"+facing_dir_name
	elif _state_bits & 1:
		anim = ("row_" if _anim_idx==1 else "sit_")+facing_dir_name
	if sprite.sprite_frames.has_animation(anim) and sprite.animation != anim:
		sprite.play(anim)


func play_tool_swing(tool_id: String, facing: Vector2) -> void:
	if (_state_bits & 15) != 0:
		return
	var dir := "down" if facing.y >= 0 else "up"
	if absf(facing.x) > absf(facing.y):
		dir = "left" if facing.x < 0 else "right"
	var key := SpriteHelper.player_key(gender,outfit_style,hair_style)
	_motion.start(sprite,held_tool_sprite,key,tool_id,dir,0.32)


func show_chat_bubble(text: String) -> void:
	if chat_bubble == null:
		return
	# ChatBubble is a single-line Label; a raw newline from a pasted/hand-rolled
	# client stacked the message into a tall column over the world.
	var clipped := text.replace("\r", " ").replace("\n", " ").replace("\t", " ").strip_edges()
	if clipped.length() > 36:
		clipped = clipped.substr(0, 35) + "…"
	# The 36-char cap was counted, not measured: 36 CJK glyphs are ~680 design
	# px wide, so the Label grew from its 336 px box and drew a line running far
	# to the right of the speaker. Trim by rendered width, then centre the box.
	var font := chat_bubble.get_theme_font("font")
	var font_size := chat_bubble.get_theme_font_size("font_size")
	if font != null:
		var trimmed := false
		while clipped.length() > 1 and font.get_string_size(clipped, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > CHAT_BUBBLE_MAX_W - 26.0:
			clipped = clipped.substr(0, clipped.length() - 1)
			trimmed = true
		if trimmed:
			clipped += "…"
	chat_bubble.text = clipped
	_fit_chat_bubble()
	chat_bubble.visible = true
	chat_bubble.modulate.a = 1.0
	_chat_hide_timer = 4.0
	if _chat_tween != null and _chat_tween.is_valid():
		_chat_tween.kill()


func _process(delta: float) -> void:
	if _interp_elapsed < INTERP_DURATION:
		_interp_elapsed = minf(INTERP_DURATION, _interp_elapsed + delta)
		var t := _interp_elapsed / INTERP_DURATION
		global_position = _start_pos.lerp(_target_pos, t)

	if _chat_hide_timer > 0.0:
		_chat_hide_timer -= delta
		if _chat_hide_timer <= 0.0 and chat_bubble != null:
			_chat_tween = create_tween()
			_chat_tween.tween_property(chat_bubble, "modulate:a", 0.0, 0.35)
			_chat_tween.tween_callback(func() -> void:
				if is_instance_valid(chat_bubble):
					chat_bubble.visible = false
			)


func _unhandled_input(event: InputEvent) -> void:
	if not NetworkManager.is_client() or player_uid.is_empty():
		return
	if DialogueManager.is_active or GameState.has_open_modal() or SceneManager.is_transitioning:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var world_pos := get_global_mouse_position()
		if world_pos.distance_to(global_position + Vector2(0.0, -8.0)) <= 18.0:
			_open_player_card_popup()
			get_viewport().set_input_as_handled()


func _open_player_card_popup() -> void:
	var layer := CanvasLayer.new()
	layer.name = "RemotePlayerCardPopup"
	layer.layer = 65
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)
	var dim := ColorRect.new()
	dim.color = Color(0.08, 0.05, 0.03, 0.38)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -180.0
	panel.offset_right = 180.0
	panel.offset_top = -120.0
	panel.offset_bottom = 120.0
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.98, 0.94, 0.85, 1.0)
	st.border_color = Color(0.46, 0.28, 0.14, 1.0)
	st.set_border_width_all(2)
	st.set_corner_radius_all(10)
	st.content_margin_left = 14
	st.content_margin_right = 14
	st.content_margin_top = 10
	st.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", st)
	root.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	panel.add_child(vb)
	var hdr := Label.new()
	hdr.text = "旅人名片 · %s" % display_name
	hdr.add_theme_font_size_override("font_size", 18)
	hdr.add_theme_color_override("font_color", Color(0.28, 0.16, 0.08, 1.0))
	vb.add_child(hdr)
	var sub := Label.new()
	sub.text = "好友码：%s\n外观：%s / %s" % [friend_code if not friend_code.is_empty() else "—", "女孩" if gender == "girl" else "男孩", outfit_style]
	sub.add_theme_font_size_override("font_size", 13)
	sub.add_theme_color_override("font_color", Color(0.40, 0.26, 0.14, 1.0))
	vb.add_child(sub)
	var close_fn := func() -> void:
		GameState.set_modal_open("remote_card", false)
		if is_instance_valid(layer):
			layer.queue_free()
	var add_b := Button.new()
	add_b.text = "发送好友申请"
	add_b.pressed.connect(func() -> void:
		NetworkManager.send_friend_action("request", player_uid)
		close_fn.call()
	)
	vb.add_child(add_b)
	var trade_b := Button.new()
	trade_b.text = "发起面对面交易"
	trade_b.pressed.connect(func() -> void:
		NetworkManager.send_face_trade_action("open", {"target_uid": player_uid})
		close_fn.call()
	)
	vb.add_child(trade_b)
	var visit_b := Button.new()
	visit_b.text = "拜访 TA 的私人农场"
	visit_b.pressed.connect(func() -> void:
		NetworkManager.send_visit_farm(player_uid, "cottage_yard")
		close_fn.call()
	)
	vb.add_child(visit_b)
	var cancel_b := Button.new()
	cancel_b.text = "关闭"
	cancel_b.pressed.connect(close_fn)
	vb.add_child(cancel_b)
	GameState.set_modal_open("remote_card", true)
	get_tree().root.add_child(layer)
