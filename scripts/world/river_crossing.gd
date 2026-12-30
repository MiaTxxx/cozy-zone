extends Node2D

const Art := preload("res://scripts/world/world_art.gd")
const Journal := preload("res://scripts/world/valley_journal.gd")
const STEPS := Rect2(800, 416, 32, 32)
var river := false
var actor: Node2D
var gate: StaticBody2D
var engraving: Area2D
var flooded := false
var rising := false
var level := 0.0
var elapsed := 0.0
var refresh := 0.0


func _ready() -> void:
	z_index = -1
	river = get_parent().scene_id == "stream_valley"
	actor = get_parent().get_node("YSortRoot/Player")
	if not river:
		return
	engraving = get_parent().get_node("YSortRoot/WaterMark")
	# The painted river stays intact. Replace exactly four hidden collision
	# tiles with one gate so a rising river never embeds the player's feet.
	var ground: TileMapLayer = get_parent().get_node("GroundLayer")
	for x in [50, 51]:
		for y in [26, 27]:
			ground.erase_cell(Vector2i(x, y))
	gate = StaticBody2D.new()
	gate.collision_mask = 0
	gate.position = STEPS.get_center()
	var hit := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = STEPS.size
	hit.shape = box
	gate.add_child(hit)
	add_child(gate)
	level = 1.0 if _wet() else 0.0
	_set_gate(_wet() and not _occupied())


func _wet() -> bool:
	return GameState.current_weather in ["rainy", "thunderstorm"]


func _occupied() -> bool:
	return STEPS.grow(6).has_point(actor.global_position)


func _set_gate(closed: bool) -> void:
	flooded = closed
	gate.collision_layer = 1 if closed else 0
	engraving.monitorable = not closed
	engraving.visible = not closed
	queue_redraw()


func _physics_process(delta: float) -> void:
	if not is_instance_valid(actor):
		return
	if river:
		var wet := _wet()
		level = move_toward(level, 1.0 if wet else 0.0, delta * 0.45)
		var waiting := wet and not flooded and _occupied()
		if waiting and not rising:
			GameState.toast_requested.emit("溪水正在上涨，沿石阶向左回到西岸。")
		rising = waiting
		if wet and level >= 0.8 and not flooded and not waiting:
			_set_gate(true)
		elif not wet and flooded and level <= 0.2:
			_set_gate(false)
	refresh -= delta
	if refresh <= 0:
		refresh = 0.10
		elapsed = 0.4 if GameState.reduce_motion else elapsed + 0.10
		queue_redraw()


func _draw() -> void:
	if river:
		_draw_steps()
	else:
		_draw_eaves()


func _draw_steps() -> void:
	if not flooded:
		draw_texture_rect(Art.texture("steps"), Rect2(798, 422, 35, 15), false, Color.WHITE.lerp(Color("7eafb0"), level * 0.45))
		draw_polyline(PackedVector2Array([Vector2(823,430), Vector2(826,432), Vector2(829,430)]), Color("fff6ce"))
	draw_texture_rect(Art.texture("gauge"), Rect2(803, 447, 12, 30), false)
	var water := 474 - roundi(level * 15)
	draw_rect(Rect2(807, water, 8, 479 - water), Color("268e9d", 0.85))
	draw_line(Vector2(804, water), Vector2(818, water), Color("cbfff7"), 1.5)
	var note := Journal.entry(1)
	if note.get("choice") == "2":
		draw_rect(Rect2(806, 458, 10, 2), Color("e84430"))
	elif note.get("choice") == "0":
		draw_polyline(PackedVector2Array([Vector2(822,465), Vector2(827,468), Vector2(832,465)]), Color("fff5cf"), 1.5)
	if level > 0:
		for i in 14:
			var p := Vector2(818 + (i * 19) % 37, 396 + fmod(i * 23 + elapsed * 32, 79))
			draw_line(p, p + Vector2(4, 1), Color(0.8, 1, 1, level * 0.7))


func _draw_eaves() -> void:
	var works := GameState.public_facilities
	var both := bool(works.get("summer_both_repaired", false))
	var first := str(works.get("summer_first_repair", ""))
	var gutter := both or first == "eaves_first"
	var drain := both or first == "drainage_first"
	# Timber and masonry now come from the shared sprite atlas. Keep the
	# animated runoff independent of the persistent repair state and artwork.
	if gutter:
		draw_line(Vector2(491, 370), Vector2(491, 392), Color("527774"), 2)
	if not _wet():
		return
	var outlet := Vector2(491, 392) if gutter else Vector2(525, 385)
	var end := Vector2(491, 412)
	if drain:
		draw_line(outlet, end, Color("586562"), 6)
		draw_line(outlet, end, Color("6ca6b6"), 3)
		for i in 5:
			var p := outlet.lerp(end, fmod(i * 0.2 + elapsed, 1.0)).round()
			draw_rect(Rect2(p, Vector2(2, 2)), Color("ceffff"))
	else:
		draw_circle(outlet, 9, Color("688f9e", 0.52))
	for i in 6:
		var t := fmod(elapsed * 2 + i * 0.37, 1.0)
		var fall := 12 if gutter else 24
		var p := outlet + Vector2(i % 2 if gutter else 4 * i, -fall + t * fall)
		draw_line(p, p + Vector2(0, 4), Color("c5efff", 0.9))
