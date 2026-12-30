extends RefCounted

const SCENES := ["station_path", "stream_valley", "starlight_hill"]
const District := preload("res://scripts/world/district_composition.gd")
const ALL_SCENES := SCENES + District.SCENES
const GROUND := preload("res://assets/maps/starlight_hill_quality_v1.png")
const WAITING := preload("res://assets/sprites/props/world_quality/waiting_house_v2.tres")
const CARGO := preload("res://assets/sprites/props/world_quality/cargo_house_v2.tres")

# Door anchors and interactive IDs stay stable. The front veranda is walkable.
static func configure(world: Node2D) -> void:
	if world.scene_id in District.SCENES:
		District.configure(world)
		if world.scene_id in ["cottage_yard", "windmill_market", "whispering_woods"]:
			_open_path_gaps(world)
		return
	if world.scene_id not in SCENES:
		return
	_open_path_gaps(world)
	var terrain := world.get_node_or_null("TerrainArt") as TextureRect
	if terrain != null:
		terrain.texture = GROUND
	if world.scene_id != "station_path":
		return
	_building(world, "StationShelter", WAITING, 116.0, Vector2(101, 18), Vector2(0, -30))
	_building(world, "StationShelter_Depot", CARGO, 108.0, Vector2(94, 18), Vector2(0, -23))
	var slip := world.get_node_or_null("YSortRoot/MealSlip") as Node2D
	for entry in [["HeroStatue_Park", Vector2(708, 595.2)], ["MarketStall_Park", Vector2(850, 610)]]:
		var node := world.get_node_or_null("YSortRoot/" + entry[0]) as Node2D
		if node != null:
			node.position = entry[1]
	if slip != null:
		slip.position = Vector2(476, 404)


static func _building(world: Node, node_name: String, texture: Texture2D, width: float, footprint: Vector2, foot_at: Vector2) -> void:
	var host := world.get_node_or_null("YSortRoot/" + node_name) as Node2D
	if host == null:
		return
	var sprite := host.get_node("Sprite2D") as Sprite2D
	sprite.texture = texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2.ONE * width / texture.get_width()
	sprite.offset = Vector2(0, -texture.get_height() * 0.5)
	sprite.position = Vector2(0, 4)
	var collision := host.get_node("CollisionShape2D") as CollisionShape2D
	var shape := RectangleShape2D.new()
	shape.size = footprint
	collision.shape = shape
	collision.position = foot_at
	for side in [-1, 1]:
		var key := "VerandaPostLeft" if side < 0 else "VerandaPostRight"
		var post := host.get_node_or_null(key) as CollisionShape2D
		if post == null:
			post = CollisionShape2D.new()
			post.name = key
			host.add_child(post)
			post.owner = world
		var shape_post := RectangleShape2D.new()
		shape_post.size = Vector2(4, 7)
		post.shape = shape_post
		post.position = Vector2(side * width * 0.42, -2)


static func paths(scene: String) -> Array:
	if scene in District.SCENES:
		return District.paths(scene)
	match scene:
		"station_path":
			return [
				[31, [0,480,270,492,440,470,560,461,664,484,816,480,1080,486,1304,472,1536,480]],
				[28, [816,928,830,760,796,628,816,480]],
				[26, [816,0,810,136,838,270,812,386,852,433,850,478,816,480]],
				[30, [600,372,598,414,560,461]],
				[21, [476,425,512,415,555,415,598,414]],
				[27, [1008,376,1058,427,1080,486]],
				[23, [664,484,672,546,662,607,700,636,768,638,936,620,1000,585]],
				[17, [768,638,790,671,771,720,736,714]],
				[21, [344,400,365,454,440,470]],
			]
		"stream_valley":
			return [
				[31, [0,512,288,500,510,518,680,500,760,512,792,512]],
				[31, [888,512,930,522,1110,509,1340,527,1696,512]],
				[22, [510,518,505,419,503,365,506,296,602,279,692,238,792,208]],
				[22, [888,208,1012,238,1197,287,1392,384,1392,468,1340,527]],
				[21, [680,500,775,620,713,700,712,796,744,862,792,832]],
				[22, [888,832,936,852,982,821,990,758,1051,686,1054,602,1090,540,1110,509]],
				[19, [930,522,935,487,932,454]],
			]
		"starlight_hill":
			return [
				[27, [0,480,260,470,500,496,640,473,713,488,775,486,790,454]],
				[25, [808,928,784,806,834,661,789,548,790,454]],
				[24, [1000,0,1016,150,1050,257,1000,364,1008,428,961,468,900,448]],
				[22, [834,661,966,671,1080,646,1150,650,1215,590,1248,587,1304,602]],
				[21, [260,470,234,370,202,300,223,250]],
			]
	return []


static func terraces(scene: String) -> Array:
	match scene:
		"station_path":
			return [
				[2, [530,362,570,351,650,352,682,369,698,392,680,413,570,411,530,396]],
				[2, [480,380,505,369,538,376,545,399,520,414,487,406]],
				[2, [675,382,721,371,744,389,728,420,688,422,665,402]],
				[2, [932,384,950,342,1044,335,1108,366,1108,412,1060,440,977,427]],
				[3, [678,589,716,565,782,570,842,589,866,620,833,646,754,651,701,630]],
			]
		"starlight_hill":
			return [
				[5, [690,376,738,350,818,346,890,363,925,401,911,439,860,460,776,453,730,431]],
				[5, [160,188,192,167,270,169,301,199,280,240,209,257,163,236]],
				[6, [1217,565,1270,540,1346,541,1398,579,1387,623,1344,663,1258,663,1216,628]],
			]
	return []


static func points(values: Array) -> PackedVector2Array:
	var result := PackedVector2Array()
	for i in range(0, values.size(), 2):
		result.append(Vector2(values[i], values[i + 1]))
	return result


static func ridges(scene: String) -> Array:
	if scene != "starlight_hill":
		return []
	return [
		[3, [610,382,665,323,760,288,864,301,950,346,980,415,948,474,862,503,756,501,672,456]],
		[4, [1169,581,1211,521,1300,501,1390,527,1440,581,1424,653,1370,701,1257,705,1188,656]],
	]


static func _open_path_gaps(world: Node2D) -> void:
	var decor := world.get_node_or_null("DecorLayer") as TileMapLayer
	if decor == null:
		return
	var corridors: Array[PackedVector2Array] = []
	for row in paths(world.scene_id):
		for polygon in Geometry2D.offset_polyline(smooth_path(points(row[1])), row[0] * 0.5 + 7.0, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND):
			corridors.append(polygon)
	for cell in decor.get_used_cells():
		var centre := decor.position + decor.map_to_local(cell) * decor.scale
		if world.scene_id == "stream_valley" and centre.x >= 792 and centre.x <= 888:
			continue
		for polygon in corridors:
			if Geometry2D.is_point_in_polygon(centre, polygon):
				decor.erase_cell(cell)
				break


static func smooth_path(line: PackedVector2Array) -> PackedVector2Array:
	var result := PackedVector2Array()
	for i in line.size() - 1:
		var a := line[maxi(0, i-1)]
		var b := line[i]
		var c := line[i+1]
		var d := line[mini(line.size()-1, i+2)]
		var samples := clampi(ceili(b.distance_to(c)/12.0),4,32)
		for j in samples:
			var t := float(j)/samples
			result.append(0.5*((2.0*b)+(-a+c)*t+(2.0*a-5.0*b+4.0*c-d)*t*t+(-a+3.0*b-3.0*c+d)*t*t*t))
	result.append(line[-1])
	return result
