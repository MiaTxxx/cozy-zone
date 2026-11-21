extends Node2D

const SpriteHelper := preload("res://scripts/utils/character_sprite_helper.gd")
const BOAT_TEX := preload("res://assets/sprites/props/sunnyside/coracle_water_strip4.png")

const DIR_NAMES: Array[String] = ["down", "up", "left", "right"]
const INTERP_DURATION := 0.10
# NameLabel's design box: offset_left -36 .. offset_right 180 in remote_player.tscn.
const NAME_LABEL_WIDTH := 216.0
# ChatBubble design box (offset_left -56 .. offset_right 280).
const CHAT_BUBBLE_MAX_W := 336.0

var peer_id: int = -1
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
var _tool_tex_cache: Dictionary = {}
var _swing_tween: Tween = null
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
	_preload_tool_textures()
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


func _preload_tool_textures() -> void:
	for tool_id in GameState.TOOL_ORDER:
		var meta: Dictionary = GameState.TOOL_META.get(tool_id, {})
		var path := str(meta.get("icon", ""))
		if ResourceLoader.exists(path):
			_tool_tex_cache[tool_id] = load(path) as Texture2D


func setup(p_peer_id: int, state: Dictionary, camera_zoom: float = 3.0) -> void:
	peer_id = p_peer_id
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
		frames = SpriteHelper.load_player_frames(gender, outfit_style, hair_style)
		_frames_cache[key] = frames
	if sprite.sprite_frames != frames:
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
		# Mirror the local poses: sitting squashes onto the bench, lying stretches
		# out on the bed. Rotating the sprite for bed made observers see a body
		# lying across the frame, unlike the sleeper's own screen.
		if is_lying:
			sprite.offset = Vector2(0.0, -15.0)
			sprite.scale = Vector2(0.38, 0.36)
		elif is_sitting:
			sprite.offset = Vector2(0.0, -20.0)
			sprite.scale = Vector2(0.41, 0.35)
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
	if sprite.sprite_frames.has_animation(anim) and sprite.animation != anim:
		sprite.play(anim)


func play_tool_swing(tool_id: String, facing: Vector2) -> void:
	if held_tool_sprite == null:
		return
	var tex: Texture2D = _tool_tex_cache.get(tool_id, null) as Texture2D
	if tex == null:
		return
	held_tool_sprite.texture = tex
	held_tool_sprite.visible = true
	var dir_sign := -1.0 if facing.x < -0.1 else 1.0
	held_tool_sprite.flip_h = (dir_sign < 0.0)
	held_tool_sprite.position = Vector2(dir_sign * 7.0, -7.0)
	held_tool_sprite.rotation = -dir_sign * 0.75
	if _swing_tween != null and _swing_tween.is_valid():
		_swing_tween.kill()
	_swing_tween = create_tween()
	_swing_tween.tween_property(held_tool_sprite, "rotation", dir_sign * 0.95, 0.16)
	_swing_tween.tween_property(held_tool_sprite, "rotation", 0.0, 0.12)
	_swing_tween.tween_callback(func() -> void:
		if is_instance_valid(held_tool_sprite):
			held_tool_sprite.visible = false
	)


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
