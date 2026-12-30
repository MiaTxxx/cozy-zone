extends "res://scripts/world/world_map_base.gd"

const Service := preload("res://scripts/entities/market_service.gd")
const VILLAGER := preload("res://scenes/entities/villager_npc.tscn")
const Millstone := preload("res://scripts/entities/secret_door.gd")
const Decor := preload("res://scripts/world/market_carpentry.gd")


var handover_day := -1


func _ready() -> void:
	var mill := scene_id == "market_mill"
	var floor_art := Decor.new()
	floor_art.name = "WorkshopFloor"
	floor_art.mill = mill
	floor_art.z_index = -5
	add_child(floor_art)
	_solid("North", Rect2(0, 0, 320, 78 if mill else 69))
	_solid("West", Rect2(0, 0, 6, 192))
	_solid("East", Rect2(314, 0, 6, 192))
	_solid("South", Rect2(0, 177, 320, 15))
	_service("ExitDoor", Vector2(160, 172), "leave_mill" if mill else "leave_bakery")
	if mill:
		_solid("Wheel", Rect2(129, 78, 62, 12))
		_solid("Bin", Rect2(6, 78, 97, 8))
		_solid("Sacks", Rect2(207, 78, 69, 8))
		_prop("WheatDelivery", Rect2(12, 142, 44, 12), Decor.SACKS, 49)
		var stone := Millstone.new()
		stone.name = "SecretDoor2"
		stone.index = 2
		stone.at_millstone = true
		stone.position = Vector2(160, 91)
		$YSortRoot.add_child(stone)
		_service("Flour", Vector2(244, 87), "flour")
	else:
		_solid("Shelves", Rect2(6, 69, 80, 11))
		_solid("KitchenRange", Rect2(244, 69, 70, 11))
		_service("Oven", Vector2(278, 82), "oven")
		var desk := _solid("Counter", Rect2(97, 81, 122, 24))
		floor_art.attach_counter(desk)
		_service("Crust", Vector2(116, 107), "crust")
		_service("Soup", Vector2(201, 107), "soup")
		var table := _solid("TeaTable", Rect2(20, 133, 49, 17))
		var tea := Sprite2D.new()
		tea.texture = preload("res://assets/sprites/interior/tea_table.png")
		tea.scale = Vector2.ONE * 0.4
		tea.position.y = -16
		table.add_child(tea)
		_service("TeaBook", Vector2(45, 151), "tea_book")
		_prop("WindowPlant", Rect2(276, 132, 24, 10), Decor.DAISIES, 35)
		var grandma := VILLAGER.instantiate()
		grandma.set_script(preload("res://scripts/entities/bakery_grandma.gd"))
		grandma.name = "BakeryGrandma"
		grandma.npc_id = "grandma"
		$YSortRoot.add_child(grandma)
	var keeper := preload("res://scripts/entities/mill_keeper.gd").new()
	keeper.name = "MillKeeper"
	keeper.mill = mill
	$YSortRoot.add_child(keeper)
	super._ready()


func _process(delta: float) -> void:
	super._process(delta)
	if scene_id != "market_bakery" or GameState.clock_minutes < 610 or GameState.clock_minutes >= 620:
		return
	if handover_day == GameState.get_absolute_day() or DialogueManager.is_active or GameState.has_open_modal():
		return
	var baker := $YSortRoot/BakeryGrandma
	var keeper := $YSortRoot/MillKeeper
	if not baker.visible or not keeper.visible or keeper.position.y > 90:
		return
	handover_day = GameState.get_absolute_day()
	var reminder := "先拍掉手上的粉呀。"
	var answer := "这次连袖口都拍了！"
	match Service.reserved():
		"crust":
			reminder = "左边那包，别压碎了。"
			answer = "给爱吃脆边的那位？"
		"soup":
			reminder = "蓝花碗先烫一烫。"
			answer = "知道，蘸汤的老客人。"
	_show_npc_bubble(baker, reminder, 0.0, 2.65)
	_show_npc_bubble(keeper, answer, 1.25, 2.3)
	baker.get_node("AmbientBubble").position.x = -33
	keeper.get_node("AmbientBubble").position.x = -12


func _prop(key: String, foot: Rect2, region: Rect2, height: float) -> void:
	var body := _solid(key, foot)
	var art := Sprite2D.new()
	art.texture = Decor.PROPS
	art.region_enabled = true
	art.region_rect = Decor.region(region)
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	art.scale = Vector2.ONE * (height / art.region_rect.size.y)
	art.position.y = -height * 0.5
	body.add_child(art)


func _solid(key: String, rect: Rect2) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.name = key
	body.collision_mask = 0
	body.position = Vector2(rect.get_center().x, rect.end.y)
	var hit := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	hit.shape = box
	hit.position.y = -rect.size.y * 0.5
	body.add_child(hit)
	$YSortRoot.add_child(body)
	return body


func _service(key: String, at: Vector2, action: String) -> void:
	var service := Service.new()
	service.name = key
	service.action = action
	service.position = at
	$YSortRoot.add_child(service)


func place_machine_near_player(_item_id: String) -> bool:
	GameState.toast_requested.emit("请把机器放回自己的农场。")
	return false
