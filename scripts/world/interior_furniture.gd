extends RefCounted

const ATLAS := preload("res://assets/sprites/props/world_quality/furniture_v3.png")
const REGIONS := [Rect2(166,72,336,550),Rect2(753,61,360,562),Rect2(108,705,407,451),Rect2(636,740,555,417)]


static func install(world: Node2D) -> void:
	var actors := world.get_node("YSortRoot")
	for entry in [["BedRed",0,26.0,Vector2(24,29),Vector2(0,-14)], ["Wardrobe",1,28.0,Vector2(24,12),Vector2(0,-7)], ["TeaTable_Bed",3,32.0,Vector2(28,9),Vector2(0,-3)], ["TeaTable_SW",3,34.0,Vector2(28,9),Vector2(0,-3)], ["TeaTable_SE",3,34.0,Vector2(28,9),Vector2(0,-3)]]:
		var host := actors.get_node_or_null(entry[0]) as Node2D
		if host == null:
			continue
		for key in ["MainSprite","Sprite2D"]:
			var old := host.get_node_or_null(key) as CanvasItem
			if old != null:
				old.hide()
		_sprite(host,entry[1],entry[2])
		var hit := host.get_node_or_null("ObstacleBody/CollisionShape2D") as CollisionShape2D
		if hit == null:
			hit = host.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if hit != null:
			var shape := RectangleShape2D.new()
			shape.size = entry[3]
			hit.shape = shape
			hit.position = entry[4]
	var range_node := StaticBody2D.new()
	range_node.name = "KitchenRange"
	range_node.position = Vector2(706,87)
	range_node.collision_layer = 1
	range_node.collision_mask = 0
	actors.add_child(range_node)
	_sprite(range_node,2,38)
	var hit := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(34,12)
	hit.shape = shape
	hit.position = Vector2(0,-6)
	range_node.add_child(hit)
	# Both prompts use the original table's activation guards and cooking UI.
	var stove := preload("res://scripts/entities/kitchen_range.gd").new()
	stove.table = actors.get_node("DiningTable")
	range_node.add_child(stove)


static func _sprite(host: Node2D, index: int, width: float) -> void:
	var sprite := Sprite2D.new()
	sprite.name = "FurnitureArt"
	var atlas := AtlasTexture.new()
	atlas.atlas = ATLAS
	atlas.region = REGIONS[index]
	atlas.filter_clip = true
	sprite.texture = atlas
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2.ONE * width / atlas.region.size.x
	sprite.offset = Vector2(0,-atlas.region.size.y * 0.5)
	host.add_child(sprite)
