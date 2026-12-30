extends Area2D

const Places := preload("res://scripts/world/secret_places.gd")
const Room := preload("res://scripts/ui/secret_room.gd")
const FACADES := {1:0,4:1,7:2,9:3}
const FRONT := preload("res://assets/secret/sheet4.png")
var index: int
var at_millstone := false
var pulse := 0.0
var beacon: Node2D

func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	monitoring = false
	var reach := CollisionShape2D.new()
	var ring := CircleShape2D.new()
	ring.radius = 10
	reach.shape = ring
	add_child(reach)
	if FACADES.has(index):
		var cell: int = FACADES[index]
		var art := Sprite2D.new()
		art.texture = FRONT
		art.hframes = 2
		art.vframes = 2
		art.frame = cell
		art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		art.scale = Vector2.ONE * (68.0 / (FRONT.get_width() / 2.0))
		art.position.y = -31
		add_child(art)
		var wall := StaticBody2D.new()
		var col := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(54,22)
		col.shape = box
		col.position.y = -11
		wall.add_child(col)
		add_child(wall)
	elif index in [8,10]:
		var ladder := Sprite2D.new()
		ladder.texture = preload("res://assets/sprites/props/sunnyside/mine_ladder.png") if index==10 else preload("res://assets/sprites/props/sunnyside/vein_crystal.png")
		ladder.position.y = -6
		add_child(ladder)
	beacon = Node2D.new()
	beacon.z_index = 12
	add_child(beacon)
	beacon.draw.connect(_draw_beacon)
	GameState.state_changed.connect(beacon.queue_redraw)

func _process(delta: float) -> void:
	pulse += delta*3
	beacon.position.y = -12 + sin(pulse)*1.5

func _draw_beacon() -> void:
	var color := Color("9effcf") if Places.stamped(index) else Color("ffda62")
	var points := PackedVector2Array([Vector2(0,-5),Vector2(2,-1.5),Vector2(5,0),Vector2(2,1.5),Vector2(0,5),Vector2(-2,1.5),Vector2(-5,0),Vector2(-2,-1.5)])
	beacon.draw_circle(Vector2.ZERO,7,Color(1,0.8,0.2,0.24))
	beacon.draw_colored_polygon(points,color)
	points.append(points[0])
	beacon.draw_polyline(points,Color("52281a"),1)
	beacon.draw_circle(Vector2.ZERO,1,Color.WHITE)

func get_interaction_prompt() -> String:
	if at_millstone:
		return "翻阅磨坊夜班手账" if Places.stamped(index) else "借麦试磨 · 风闸、磨盘与布袋"
	return "进入"+Places.ROOMS[index][3]+(" · 已盖章" if Places.stamped(index) else "")

func interact(player: Node2D) -> void:
	if GameState.has_open_modal() or get_tree().paused or SceneManager.is_transitioning or DialogueManager.is_active:
		return
	if not is_instance_valid(player) or player.is_skiing or player.is_boating or player.is_sitting or player.is_lying_in_bed:
		return
	if index == 2 and not at_millstone:
		SceneManager.transition_to("market_mill")
		return
	var room := Room.new()
	room.name = "SecretRoom"
	room.origin = index
	room.frames = player.sprite.sprite_frames
	add_child(room)

