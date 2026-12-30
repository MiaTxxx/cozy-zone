extends Area2D

const Places := preload("res://scripts/world/secret_places.gd")
const TASTE := "bakery_first_taste"
const PROMPTS := {
	"leave_mill": "推门回到风车集市",
	"leave_bakery": "推门回到风车集市",
	"flour": "查看接粉袋",
	"tea_book": "翻看茶桌上的留言",
	"grandma_note": "看看梅婶去了哪儿",
	"tea": "东街茶摊 · 自调桂花珍珠奶茶",
	"oven": "面包坊 · 使用料理台",
	"crust": "尝一块酥脆的面包边",
	"soup": "掰一块面包蘸热汤",
}

@export var action: String


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	monitoring = false
	var reach := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 10
	reach.shape = shape
	add_child(reach)
	set_process(action == "bakery")
	if action == "bakery":
		var wall := StaticBody2D.new()
		var hit := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(15, 10)
		hit.shape = box
		hit.position.y = -7
		wall.add_child(hit)
		add_child(wall)
		GameState.clock_changed.connect(_on_clock_changed)


func _process(delta: float) -> void:
	var player := get_node_or_null("../Player") as Node2D
	if player != null:
		var behind := Rect2(-46, -48, 58, 47).has_point(to_local(player.global_position))
		self_modulate.a = move_toward(self_modulate.a, 0.34 if behind else 1.0, delta * 6)


func _on_clock_changed(_minutes: int) -> void:
	queue_redraw()


static func open_now() -> bool:
	return GameState.clock_minutes >= 480 and GameState.clock_minutes < 1020


static func reserved() -> String:
	var memory := GameState.get_story_event_state(TASTE)
	var day := int(memory.get("step", "0"))
	if day > 0 and day < GameState.get_absolute_day():
		return str(memory.get("choice", ""))
	return ""


func get_interaction_prompt() -> String:
	if action == "bakery":
		return "推门进入面包坊" if open_now() else "面包坊已打烊 · 08:00–17:00"
	if action in ["crust", "soup"]:
		if not open_now():
			return "查看明早的开炉时间"
		if reserved() == action:
			return "看看为你留的早餐"
		if GameState.is_story_event_completed(TASTE):
			return "查看面包师的取货单"
	return PROMPTS.get(action, "")


func interact(player: Node2D) -> void:
	if GameState.has_open_modal() or get_tree().paused or SceneManager.is_transitioning or DialogueManager.is_active:
		return
	if not is_instance_valid(player) or player.is_sitting or player.is_lying_in_bed or player.is_boating or player.is_skiing:
		return
	match action:
		"bakery":
			if open_now():
				SceneManager.transition_to("market_bakery")
			else:
				DialogueManager.show_monologue("早八点开炉，下午五点收工。门边的料理台仍能用。", "面包坊 · 营业牌")
		"leave_mill", "leave_bakery":
			SceneManager.transition_to("windmill_market", "FromMill" if action == "leave_mill" else "FromBakery")
		"grandma_note":
			var loc := GameState.get_npc_current_location("grandma")
			var where := "风车集市的面包坊" if loc.scene == "market_bakery" else SceneManager.get_scene_title(loc.scene)
			var back := "十点二十交班。" if loc.scene == "market_bakery" else ""
			DialogueManager.show_monologue("我在%s，%s。%s花茶先别泡，等我回来一起喝。" % [where, loc.activity, back], "梅婶的便条")
		"tea_book":
			var text := "梅婶说，吃脆边时把手拢在下巴底下。她把接到的碎屑包好，带回去喂院里的鸡。"
			if GameState.current_weather in ["rainy", "thunderstorm"]:
				text = "「给文静留把干伞。她每次都说只去东街喝杯奶茶，很快就回来。」\n底下用小字补了一行。「伞还了，明天请您喝茶。——静」"
			elif GameState.clock_minutes >= 610:
				text = "「掌柜，烤盘记得转半圈。上回烤焦的那排，我只好说是特意烤的脆边。」\n「梅婶，今天又有人点名要那一排。」"
			DialogueManager.show_monologue(text, "两只茶杯之间")
		"flour":
			var line := "借你一把麦子。到磨盘前试试，记得先开风闸。"
			if Places.stamped(2):
				line = "试磨的粉已经送往面包坊。从磨坊出来往左走，面包摊右边的小门就是入口。"
			DialogueManager.show_monologue(line, "磨坊 · 袋口的纸条")
		"oven", "tea":
			var pot := preload("res://scenes/ui/cooking_pot.tscn").instantiate()
			get_tree().current_scene.add_child(pot)
			if action == "tea":
				pot.tea_stall = true
			pot.open_shop()
			AudioManager.play_sfx("ui_click")
		"crust", "soup":
			_taste()


func _taste() -> void:
	var note := GameState.get_story_event_state(TASTE)
	var line: String
	if not open_now():
		line = "炉火已经熄了，明早八点再来尝新吧。"
	elif not note.is_empty():
		var crisp: bool = note.get("choice") == "crust"
		if reserved() == action:
			line = "那头别切薄了，有个人就等着那一口呢。\n纸袋上写着你的名字，里面是最酥的两块。" if crisp else "碗已经给你烫热了。\n面包掰成小块，刚好能蘸进汤里。"
		else:
			line = "取货单上写着「%s，%s」。" % [GameState.player_name, "留一份脆边" if crisp else "记得温汤碗"]
	elif not Places.stamped(2):
		line = "第一炉还缺一点麦粉。出门往右上走，风车下的磨坊有麦子可借。"
	else:
		# A tasting never grants a tradeable item or consumes the tea quest reward.
		GameState.advance_story_event(TASTE, str(GameState.get_absolute_day()), action, true)
		line = "咔嚓。你挑了最薄的那一片。\n「喜欢脆的？明天我给你留个边儿。」" if action == "crust" else "面包吸饱了汤汁，暖意从手心慢慢漫开。\n「下次来，我先给你温好碗。」"
	DialogueManager.show_monologue(line, "边角最香 · 面包坊")


func _draw() -> void:
	if action in ["leave_mill", "leave_bakery"]:
		# Mark the threshold above the hotbar, even at a 16:9 crop.
		var arrow := PackedVector2Array([Vector2(-5, -23), Vector2(0, -20), Vector2(5, -23)])
		draw_polyline(arrow, Color("733b22"), 3.0)
		draw_polyline(arrow, Color("ffdf8c"), 1.4)
		return
	if action in ["grandma_note", "tea_book"]:
		var y := -12 if action == "grandma_note" else -19
		if action == "grandma_note":
			draw_rect(Rect2(-1, -14, 3, 14), Color("693622"))
		draw_rect(Rect2(-6, y - 5, 12, 10), Color("743724"))
		draw_rect(Rect2(-5, y - 4, 10, 8), Color("fff1bf"))
		for j in 3:
			draw_rect(Rect2(-4, y - 3 + 2 * j, 7 - j, 1), Color("bd8a53"))
		draw_circle(Vector2(3, y + 2), 1.5, Color("bb412b"))
		return
	if action != "bakery":
		return
	# One tiled roof joins the door and the existing outdoor serving counter.
	draw_rect(Rect2(-44, -36, 53, 35), Color("6c392d"))
	draw_rect(Rect2(-42, -32, 48, 30), Color("ecb675"))
	for row in 5:
		var left := -38 - row * 2
		var width := 42 + row * 4
		var y := -49 + row * 4
		draw_rect(Rect2(left, y, width, 6), Color("632936"))
		draw_rect(Rect2(left + 1, y + 1, width - 2, 3), Color("b94d30"))
		for x in range(left + 2, left + width - 3, 6):
			draw_rect(Rect2(x, y + 1, 4, 1), Color("ec8942"))
			draw_rect(Rect2(x + 4, y + 2, 1, 2), Color("8c3c30"))
	draw_rect(Rect2(-47, -29, 60, 3), Color("5c2b23"))
	draw_rect(Rect2(-9, -31, 18, 32), Color("492635"))
	draw_rect(Rect2(-7, -29, 14, 29), Color("935434"))
	for x in [-4, 0, 4]:
		draw_rect(Rect2(x, -26, 1, 24), Color("71352a"))
	draw_rect(Rect2(-6, -25, 12, 11), Color("532638"))
	draw_rect(Rect2(-5, -24, 10, 9), Color("ffcf6b" if open_now() else "464764"))
	draw_rect(Rect2(-1, -24, 2, 9), Color("713529"))
	draw_rect(Rect2(-5, -20, 10, 1), Color("713529"))
	draw_rect(Rect2(4, -10, 2, 2), Color("ffda7d"))
	draw_rect(Rect2(-10, -33, 20, 4), Color("713529"))
	draw_rect(Rect2(-10, -33, 20, 2), Color("e7ac67"))
	draw_rect(Rect2(-9, 0, 18, 2), Color("dca56e"))
