extends RefCounted

# Staff move along a single aisle. A shift change can reverse a walk mid-step.
const MILL := [Vector2(160, 172), Vector2(160, 99), Vector2(115, 99), Vector2(78, 99)]
const EARLY := [Vector2(160, 172), Vector2(160, 123), Vector2(92, 123), Vector2(92, 72),
	Vector2(142, 72), Vector2(232, 72), Vector2(232, 90), Vector2(260, 90)]
const LATE := [Vector2(160, 172), Vector2(160, 123), Vector2(232, 123), Vector2(232, 90),
	Vector2(232, 72), Vector2(175, 72)]
var points: Array
var actor: Node2D
var sprite: AnimatedSprite2D
var goal := 0
var index := 0
var direction := 0
var look := "down"


func _init(body: Node2D, art: AnimatedSprite2D, path: Array) -> void:
	actor = body
	sprite = art
	points = path


func set_task(stop: int, facing: String, initial := false) -> void:
	goal = stop
	look = facing
	if initial:
		index = stop
		actor.position = points[index]
		actor.visible = stop != 0
		sprite.play("idle_" + look)
	elif stop != 0:
		actor.visible = true


func advance(delta: float) -> void:
	if not actor.visible or DialogueManager.is_active or SceneManager.is_transitioning or GameState.has_open_modal():
		return
	if actor.position == points[index]:
		direction = signi(goal - index)
		if direction == 0:
			actor.visible = goal > 0
			sprite.play("idle_" + look)
			return
		index += direction
	elif (goal - index) * direction < 0:
		index -= direction
		direction *= -1
	var diff: Vector2 = points[index] - actor.position
	var facing := "up" if diff.y < 0 else "down"
	if diff.x != 0:
		facing = "left" if diff.x < 0 else "right"
	sprite.play("walk_" + facing)
	actor.position = actor.position.move_toward(points[index], delta * 56.0)
