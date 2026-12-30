extends "res://scripts/entities/trade_service.gd"

const Family := preload("res://scripts/utils/family_visits.gd")
const COTTAGES := preload("res://assets/sprites/interior/market/neighbors.png")
@onready var facade := Sprite2D.new()
var lamps := 0


func _ready() -> void:
	super._ready()
	facade.texture = COTTAGES
	facade.texture_filter = TEXTURE_FILTER_LINEAR
	facade.region_enabled = true
	facade.region_rect = Rect2(0 if action == "mei_home" else 887, 35, 887, 813)
	facade.scale = Vector2.ONE * (90.0 / 887)
	facade.position = Vector2(2 if action == "mei_home" else -2, -40)
	add_child(facade)
	var wall := StaticBody2D.new()
	var hit := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(72, 25)
	hit.shape = rect
	wall.position.y = -12.5
	wall.collision_mask = 0
	wall.add_child(hit)
	add_child(wall)
	GameState.clock_changed.connect(_refresh)
	GameState.day_started.connect(_refresh)
	GameState.weather_changed.connect(_refresh)
	_refresh()


func _refresh(_value = null) -> void:
	lamps = int(Family.present(GameState, action, "grandma")) + int(Family.present(GameState, action, "florist"))
	facade.self_modulate = Color("a4a1b3") if lamps == 0 and (GameState.clock_minutes >= 1080 or GameState.clock_minutes < 360) else Color.WHITE
	queue_redraw()


func _process(delta: float) -> void:
	var player := get_node_or_null("../Player") as Node2D
	if player:
		var behind := facade.get_rect().has_point(facade.to_local(player.global_position)) and player.position.y < position.y
		modulate.a = move_toward(modulate.a, 0.3 if behind else 1.0, delta * 6.0)


func _draw() -> void:
	draw_set_transform(Vector2(0, -1), 0, Vector2(1, 0.2))
	draw_circle(Vector2.ZERO, 40, Color("502b2766"))
	draw_set_transform(Vector2.ZERO)
	for i in lamps:
		var p := Vector2(-17 if i == 0 else 17, 4)
		for r in range(16, 4, -3):
			draw_circle(p, r, Color("ffb33317"))
		draw_rect(Rect2(p + Vector2(-3.5, -4.5), Vector2(7, 9)), Color("512624"))
		draw_rect(Rect2(p + Vector2(-2.5, -3), Vector2(5, 6)), Color("ed8326"))
		draw_rect(Rect2(p + Vector2(-1.5, -2.5), Vector2(3, 5)), Color("ffe264"))
		draw_rect(Rect2(p + Vector2(-0.5, -1.5), Vector2(1, 3)), Color("ffffd0"))
		draw_rect(Rect2(p + Vector2(-4, -5), Vector2(8, 1)), Color("b77734"))
		draw_rect(Rect2(p + Vector2(-1, -6.5), Vector2(2, 1.5)), Color("563423"))
		draw_rect(Rect2(p + Vector2(-4, 4), Vector2(8, 1.5)), Color("4d2418"))


func get_interaction_prompt() -> String:
	var title: String = Family.TITLES[action]
	match lamps:
		2: return title + " · 一起喝晚茶"
		1: return title + " · 敲门拜访"
	return title + " · 看门条"


func interact(player: Node2D) -> void:
	if GameState.has_open_modal() or DialogueManager.is_active or SceneManager.is_transitioning or get_tree().paused:
		return
	if player.is_sitting or player.is_lying_in_bed or player.is_boating or player.is_skiing:
		return
	if Family.present(GameState, action, Family.HOSTS[action]):
		SceneManager.transition_to(action)
		return
	var note := "欢迎晚六点到十点来做客。"
	if GameState.clock_minutes >= 1320 or GameState.clock_minutes < 360:
		note = "屋里熄了灯。明晚六点以后再来吧。"
	elif GameState.clock_minutes >= 1080:
		note = "我出门啦。"
	DialogueManager.show_monologue(note + "\n" + Family.invitation(GameState), Family.TITLES[action])
