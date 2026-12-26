extends Node2D

const FPS := 4.0
const TEX_HAPPY := preload("res://assets/ui/sunnyside/emotes/happiness_04.png")
const TEX_LOVE := preload("res://assets/ui/sunnyside/emotes/expression_love.png")

@export var animal_texture: Texture2D = null
@export var wander_width: float = 24.0
@export var move_speed: float = 6.0
@export var frame_count: int = 4
@export var animal_id: String = ""
@export var produce_item: String = ""
@export var animal_label: String = "小动物"

var _origin_x: float = 0.0
var _target_x: float = 0.0
var _pause_timer: float = 0.0
var _emote_tween: Tween = null
# GameState.animals_cared_today is a networked map: a snapshot/day sync replaces
# it wholesale, so a care this animal already paid out for can be erased and the
# next tap would hand out a second egg the same day. Remember the grant locally,
# stamped with the calendar day so a real rollover still re-arms it.
var _paid_key: String = ""
var _paid_day_stamp: int = -1

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var interact_area: Area2D = $InteractArea
@onready var emote_sprite: Sprite2D = $EmoteSprite


func _ready() -> void:
	_origin_x = position.x
	_target_x = _origin_x
	if interact_area != null and produce_item.is_empty():
		interact_area.monitorable = false
		interact_area.monitoring = false
	if animal_texture == null:
		return
	if animal_texture.resource_path.ends_with("_stroll.png"):
		sprite.scale = Vector2.ONE * 0.4
		sprite.offset = Vector2(0,-18)
	sprite.sprite_frames = _build_sprite_frames()
	sprite.play("idle")
	_pause_timer = randf_range(1.0, 3.0)
	_pick_target()


func _build_sprite_frames() -> SpriteFrames:
	var count := maxi(1, frame_count)
	var frame_width := maxi(1, int(animal_texture.get_width()) / count)
	var frame_height := animal_texture.get_height()
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	frames.add_animation("idle")
	frames.set_animation_speed("idle", FPS)
	frames.set_animation_loop("idle", true)
	for i in range(count):
		var atlas := AtlasTexture.new()
		atlas.atlas = animal_texture
		atlas.region = Rect2(i * frame_width, 0, frame_width, frame_height)
		frames.add_frame("idle", atlas)
	return frames
func _pick_target() -> void:
	_target_x = _origin_x + randf_range(-wander_width, wander_width)


func _process(delta: float) -> void:
	if sprite.sprite_frames == null:
		return
	if _pause_timer > 0.0:
		if animal_texture.resource_path.ends_with("_stroll.png"):
			sprite.frame = 2
			sprite.pause()
		_pause_timer -= delta
		return
	if not sprite.is_playing():
		sprite.play("idle")
	var direction := signf(_target_x - position.x)
	if is_zero_approx(direction):
		_pause_timer = randf_range(1.5, 4.0)
		_pick_target()
		return
	sprite.flip_h = direction < 0.0
	position.x = move_toward(position.x, _target_x, move_speed * delta)
	if is_equal_approx(position.x, _target_x):
		_pause_timer = randf_range(1.5, 4.0)
		_pick_target()


func _care_key() -> String:
	return animal_id if not animal_id.is_empty() else ("animal_" + str(name))


func _day_stamp() -> int:
	var season_idx := maxi(0, GameState.SEASONS.find(GameState.current_season))
	return GameState.current_year * 10000 + season_idx * 100 + GameState.current_day


func _care_available(key: String) -> bool:
	# Local grants outrank the networked map for the rest of the same day, so a
	# world sync cannot re-open an animal this client has already been paid for.
	if _paid_key == key and _paid_day_stamp == _day_stamp():
		# Put the flag back too: prompts, saves and the next personal snapshot
		# must agree with the payout instead of advertising a free second egg.
		if GameState.can_care_animal(key):
			GameState.mark_animal_cared(key)
		return false
	return GameState.can_care_animal(key)


func get_interaction_prompt() -> String:
	if produce_item.is_empty():
		return animal_label
	if _care_available(_care_key()):
		return "照料%s" % animal_label
	return "%s今天已经喂过了" % animal_label


func get_interaction_icon() -> Texture2D:
	if produce_item.is_empty():
		return null
	if not _care_available(_care_key()):
		return null
	var icon_path := GameState.get_item_icon(produce_item)
	if ResourceLoader.exists(icon_path):
		return load(icon_path) as Texture2D
	return null


func interact(player_node: Node2D) -> void:
	if produce_item.is_empty():
		return
	var key := _care_key()
	if not _care_available(key):
		GameState.toast_requested.emit("%s今天已经吃过啦，明天再来吧" % animal_label)
		return
	GameState.add_item(produce_item, 1)
	GameState.mark_animal_cared(key)
	_paid_key = key
	_paid_day_stamp = _day_stamp()
	GameState.add_skill_xp("farming", 3)
	AudioManager.play_sfx("animal_happy", 0.92, 1.12)
	var item_title := str(GameState.ITEM_NAMES.get(produce_item, produce_item))
	var vp := get_parent() if get_parent() != null else self
	ToolVfxHelper.spawn_floating_text(vp, global_position + Vector2(0, -18), "+%s" % item_title, Color(1.0, 0.95, 0.72, 1.0), 12)
	GameState.toast_requested.emit("照料%s，获得：%s (+1)" % [animal_label, item_title])
	if player_node != null and player_node.has_method("play_tool_action"):
		player_node.play_tool_action("harvest")
	_pop_emote(TEX_HAPPY if randf() < 0.5 else TEX_LOVE)


func _pop_emote(tex: Texture2D) -> void:
	if emote_sprite == null or tex == null:
		return
	if _emote_tween != null and _emote_tween.is_valid():
		_emote_tween.kill()
	emote_sprite.texture = tex
	emote_sprite.position = Vector2(0, -22)
	emote_sprite.modulate.a = 1.0
	emote_sprite.visible = true
	_emote_tween = create_tween().set_parallel(true)
	_emote_tween.tween_property(emote_sprite, "position:y", -30.0, 0.9)
	_emote_tween.tween_property(emote_sprite, "modulate:a", 0.0, 0.9)
	_emote_tween.chain().tween_callback(func() -> void:
		if emote_sprite != null:
			emote_sprite.visible = false
	)
