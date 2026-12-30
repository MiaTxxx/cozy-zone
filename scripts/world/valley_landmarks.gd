extends Node2D

const Places := preload("res://scripts/world/secret_places.gd")
const Journal := preload("res://scripts/world/valley_journal.gd")
const TRAILS := {
	2: [Vector2(808, 505), Vector2(836, 499), Vector2(854, 486), Vector2(856, 469)],
	4: [Vector2(1000, 944), Vector2(990, 801), Vector2(978, 670), Vector2(985, 545), Vector2(960, 494)],
	6: [Vector2(606, 568), Vector2(560, 605), Vector2(537, 656), Vector2(480, 663)],
	7: [Vector2(866, 510), Vector2(911, 496), Vector2(926, 457), Vector2(962, 442)],
	5: [Vector2(1152, 607), Vector2(1196, 622), Vector2(1249, 609), Vector2(1282, 587)],
}
var roofs: Array[Sprite2D] = []
var canopies: Array[AnimatedSprite2D] = []
var actor: Node2D
var stop := -1
var state := ""
var refresh_in := 0.0
var scene_id := ""
var post: Label
var night_shift: Label

func _ready() -> void:
	var root := get_parent().get_node("YSortRoot")
	actor = root.get_node("Player")
	scene_id = get_parent().scene_id
	if scene_id in ["windmill_market", "whispering_woods", "tiny_city"]:
		post = Label.new()
		post.mouse_filter = Control.MOUSE_FILTER_IGNORE
		post.scale = Vector2.ONE / 3.0
		post.z_index = 8
		post.add_theme_font_size_override("font_size", 23)
		post.add_theme_constant_override("outline_size", 7)
		post.add_theme_color_override("font_outline_color", Color("492914"))
		add_child(post)
		if scene_id == "windmill_market":
			night_shift = post.duplicate() as Label
			night_shift.name = "NightShift"
			add_child(night_shift)
	for body in root.get_children():
		if body.get("kind") in ["tree", "facility"]:
			var art := body.get_node_or_null("MainSprite") as AnimatedSprite2D
			if art != null:
				canopies.append(art)
		if body is StaticBody2D:
			if body.name.begins_with("WoodPavilion") or body.name == "MarketSouthPavilion":
				_open_pavilion(body)
			var sprite := body.get_node_or_null("Sprite2D") as Sprite2D
			if sprite != null and sprite.texture != null and sprite.get_rect().size.y * sprite.scale.y >= 32:
				roofs.append(sprite)
	for i in TRAILS:
		if scene_id == Places.ROOMS[i][0] and root.has_node("SecretDoor%d" % i):
			stop = i
	z_index = -1

func _open_pavilion(body: StaticBody2D) -> void:
	var wall := body.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if wall == null:
		return
	# The stairs and the floor are walkable. Only the posts catch the feet.
	wall.disabled = true
	for x in [-17, 17]:
		for y in [-14, -2]:
			var post := CollisionShape2D.new()
			var shape := RectangleShape2D.new()
			shape.size = Vector2(5, 6)
			post.shape = shape
			post.position = Vector2(x, y)
			body.add_child(post)


func _process(delta: float) -> void:
	if not is_instance_valid(actor):
		return
	for roof in roofs:
		if not is_instance_valid(roof):
			continue
		var behind: bool = actor.global_position.y < roof.get_parent().global_position.y
		var covered: bool = behind and roof.get_rect().has_point(roof.to_local(actor.global_position - Vector2(0, 10)))
		roof.self_modulate.a = move_toward(roof.self_modulate.a, 0.37 if covered else 1.0, delta * 5)
	for art in canopies:
		if not is_instance_valid(art) or not art.is_visible_in_tree():
			continue
		var gap := actor.global_position - art.global_position
		var hidden := false
		if gap.y < 0 and gap.y > -130 and absf(gap.x) < 65 and art.sprite_frames != null:
			var tex := art.sprite_frames.get_frame_texture(art.animation, art.frame)
			if tex != null:
				var size := tex.get_size()
				var bounds := Rect2(art.offset - size * 0.5 if art.centered else art.offset, size)
				hidden = bounds.has_point(art.to_local(actor.global_position - Vector2(0, 10)))
		art.self_modulate.a = move_toward(art.self_modulate.a, 0.34 if hidden else 1.0, delta * 6)
	refresh_in -= delta
	if refresh_in <= 0:
		refresh_in = 0.5
		var key := "%s/%s/%s/%s/%s/%s/%s" % [GameState.current_weather, GameState.current_season, GameState.clock_minutes / 60, GameState.get_absolute_day(), GameState.story_events.size(), GameState.mushroom_site(), Places.count()]
		if night_shift:
			key += str(Journal.entry(2).get("choice", ""))
		if state != key:
			state = key
			_update_post()
			queue_redraw()

func _update_post() -> void:
	if not post:
		return
	var caption := ""
	var at := Vector2.ZERO
	match scene_id:
		"whispering_woods":
			at = Vector2(502, 444)
			if GameState.mushroom_site() == "market_corner":
				caption = "咕噜今日在风车集市"
		"windmill_market":
			if GameState.mushroom_site() == "quiet_edge":
				at = Vector2(522, 550)
				caption = "咕噜今日在微风松林"
			var choice := str(Journal.entry(2).get("choice", ""))
			night_shift.visible = choice in ["0", "2"] and _next_day(2)
			night_shift.text = "留给%s的面包" % GameState.player_name.left(8) if choice == "0" else "夜班工钱 · 烤栗子"
			night_shift.position = Vector2(856, 422) - night_shift.get_combined_minimum_size() / 6.0
		"tiny_city":
			if not Journal.entry(3).is_empty() and int(GameState.get_absolute_day() - 1) / 28 > (_entry_day(3) - 1) / 28:
				at = Vector2(874, 408)
				caption = "邮局有你的回信"
	post.text = caption
	post.visible = not caption.is_empty()
	post.position = at - post.get_combined_minimum_size() / 6.0


func _entry_day(index: int) -> int:
	return int(str(Journal.entry(index).get("step", "0")).get_slice("|", 0))


func _next_day(index: int) -> bool:
	return GameState.get_absolute_day() > _entry_day(index)


func _draw() -> void:
	if scene_id == "mine" and not Journal.entry(8).is_empty():
		for i in 3:
			var y := 668 + i * 16
			draw_polyline(PackedVector2Array([Vector2(538, y), Vector2(544, y + 4), Vector2(550, y)]), Color("ffc661"), 2)
		if Journal.entry(8).get("choice") == "0":
			draw_circle(Vector2(565, 728), 10, Color(1, 0.67, 0.15, 0.3))
			draw_rect(Rect2(563, 724, 4, 7), Color("ffe8a5"))
	if scene_id == "tiny_city":
		for y in range(450, 510, 8):
			draw_rect(Rect2(784, y, 32, 4), Color("fff7d5", 0.6))
	if stop == 6 and Places.stamped(6):
		for p in [Vector2(863, 561), Vector2(906, 532)]:
			draw_arc(p, 11, 0, TAU, 20, Color("c0fff5", 0.75))
			draw_arc(p, 6, 0, TAU, 12, Color("effffa", 0.7))
	if stop < 0:
		return
	if stop == 2 and GameState.clock_minutes >= 720:
		return
	var path: Array = TRAILS[stop]
	var night := GameState.clock_minutes >= 1080 and GameState.current_season != "summer"
	var wet := GameState.current_weather in ["rainy", "thunderstorm"]
	var ink := Color("8c6144", 0.78) if GameState.current_season != "winter" else Color("839fb1", 0.8)
	if stop == 2:
		ink = Color("fff6d7")
	if stop == 4:
		ink = Color("7496af")
		for y in range(540, 941, 80):
			draw_line(Vector2(1016, y), Vector2(1016, y - 13), Color("714433"), 2)
			draw_colored_polygon(PackedVector2Array([Vector2(1016, y - 13), Vector2(1026, y - 10), Vector2(1016, y - 7)]), Color("418e70"))
	for segment in range(path.size() - 1):
		for j in 4:
			var pt: Vector2 = path[segment].lerp(path[segment + 1], j * 0.25)
			var p := pt.round() + Vector2(0, 2 if j % 2 else -2)
			if stop == 5 and night:
				draw_circle(p, 4, Color(1, 0.84, 0.39, 0.2))
				draw_rect(Rect2(p, Vector2(2, 2)), Color("fff6a8"))
			elif stop == 7 and wet and j == 0:
				draw_rect(Rect2(p, Vector2(2, 4)), Color("ffe8c1"))
				draw_rect(Rect2(p - Vector2(2, 1), Vector2(6, 3)), Color("bf4c34"))
				draw_rect(Rect2(p, Vector2.ONE), Color.WHITE)
			else:
				draw_rect(Rect2(p, Vector2(3, 2)), ink)
				draw_rect(Rect2(p + Vector2(-1, -1), Vector2.ONE), ink)
