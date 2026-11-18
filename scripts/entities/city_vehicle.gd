extends Node2D

@export var vehicle_texture: Texture2D = null
@export var start_pos: Vector2 = Vector2(64, 184)
@export var end_pos: Vector2 = Vector2(544, 184)
@export var speed: float = 34.0
@export var polite_stop_distance: float = 28.0

var _going_to_end: bool = true
var _sprite: Sprite2D = null


func _ready() -> void:
	y_sort_enabled = true
	_sprite = get_node_or_null("Sprite2D") as Sprite2D
	if _sprite == null:
		_sprite = Sprite2D.new()
		_sprite.name = "Sprite2D"
		_sprite.offset = Vector2(0, -10)
		add_child(_sprite)
	if vehicle_texture != null:
		_sprite.texture = vehicle_texture
	global_position = start_pos


func _process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player != null and player.global_position.distance_to(global_position) < polite_stop_distance:
		return

	var target := end_pos if _going_to_end else start_pos
	var diff := target - global_position
	if diff.length() <= 2.0:
		_going_to_end = not _going_to_end
		return
	if _sprite != null and absf(diff.x) > 0.5:
		_sprite.flip_h = (diff.x < 0.0)
	global_position = global_position.move_toward(target, speed * delta)
