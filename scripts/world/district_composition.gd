extends RefCounted

# Stable gameplay anchors. These surfaces introduce no asset migration.
const SCENES := ["cottage_interior", "cottage_yard", "windmill_market", "whispering_woods", "mirror_lake", "tiny_city", "mine", "tiny_ski"]
const MATERIALS := preload("res://assets/sprites/props/world_quality/materials_v3.png")
const SHOPS := preload("res://assets/sprites/props/world_quality/shops_v3.png")
static var _materials: Dictionary = {}


static func texture(kind: String) -> Texture2D:
	if not _materials.has(kind):
		var index: int = {"wood": 0, "forest": 1, "pavers": 2, "snow": 3}[kind]
		var size := MATERIALS.get_size() * 0.5
		var atlas := AtlasTexture.new()
		atlas.atlas = MATERIALS
		atlas.region = Rect2(Vector2(index % 2, int(index / 2)) * size, size)
		atlas.filter_clip = true
		_materials[kind] = atlas
	return _materials[kind]


static func configure(world: Node2D) -> void:
	if world.scene_id not in SCENES:
		return
	world.get_node("TerrainArt").visible = world.scene_id in ["tiny_city", "tiny_ski"]
	# The city and interior authored tiles include the physical walls and door
	# openings. Show those exact cells, rather than a conflicting painted image.
	if world.scene_id in ["cottage_interior", "tiny_city"]:
		world.get_node("GroundLayer").hide()
		world.get_node("DecorLayer").visible = world.scene_id == "cottage_interior"
	if world.scene_id == "whispering_woods":
		# Cluster existing resource trees. Their IDs and personal cooldowns stay
		# stable; the layered surface supplies the new visible trails and sounds.
		var groves := [Vector2(164,174),Vector2(238,192),Vector2(304,147),Vector2(1120,177),Vector2(1190,211),Vector2(1300,162),Vector2(176,380),Vector2(214,734),Vector2(172,840),Vector2(478,858),Vector2(1177,856),Vector2(1390,832)]
		for i in groves.size():
			var tree := world.get_node_or_null("YSortRoot/OakTree_%d" % (i + 10)) as Node2D
			if tree != null:
				tree.position = groves[i]
	if world.scene_id == "tiny_city":
		_install_shops(world)
	if world.scene_id == "cottage_interior":
		for key in ["RugCrimson_2", "RugCrimson_SW", "RugCrimson_SE"]:
			var rug := world.get_node_or_null(key) as CanvasItem
			if rug != null:
				rug.hide()


static func _install_shops(world: Node2D) -> void:
	var ground := world.get_node("GroundLayer") as TileMapLayer
	# Remove only the four core facades. Side streets retain their authored
	# architecture and collisions; door IDs, order and personal stamps stay put.
	for rect in [Rect2i(35,20,6,5),Rect2i(43,20,5,5),Rect2i(52,20,6,5),Rect2i(60,20,5,5)]:
		for y in range(rect.position.y, rect.end.y):
			for x in range(rect.position.x, rect.end.x):
				ground.set_cell(Vector2i(x,y), 0, Vector2i(4,7))
	var regions := [Rect2(0,0,611,594),Rect2(649,0,599,594),Rect2(0,625,622,619),Rect2(654,628,593,590)]
	var names := ["街角杂货", "蓝顶书屋", "晴空邮局", "钟表工坊"]
	var anchors := [600,728,874,1001]
	for i in 4:
		var key := "StampShop%d" % i
		var body := world.get_node_or_null("YSortRoot/" + key) as StaticBody2D
		if body == null:
			body = StaticBody2D.new()
			body.name = key
			body.collision_layer = 1
			body.collision_mask = 0
			world.get_node("YSortRoot").add_child(body)
			body.owner = world
			var hit := CollisionShape2D.new()
			hit.name = "WallFootprint"
			var box := RectangleShape2D.new()
			box.size = Vector2(86, 29)
			hit.shape = box
			hit.position = Vector2(0, -20)
			body.add_child(hit)
			hit.owner = world
			var sprite := Sprite2D.new()
			sprite.name = "Facade"
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			body.add_child(sprite)
			sprite.owner = world
			var label := Label.new()
			label.name = "ShopName"
			label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			label.text = names[i]
			label.position = Vector2(-25, 5)
			label.size = Vector2(50, 10)
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.add_theme_font_override("font", load("res://assets/fonts/LXGWWenKaiLite-Medium.ttf"))
			label.add_theme_font_size_override("font_size", 8)
			label.add_theme_color_override("font_color", Color("573d29"))
			body.add_child(label)
			label.owner = world
		body.position = Vector2(anchors[i], 398)
		(body.get_node("ShopName") as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		var atlas := AtlasTexture.new()
		atlas.atlas = SHOPS
		atlas.region = regions[i]
		atlas.filter_clip = true
		var facade := body.get_node("Facade") as Sprite2D
		facade.texture = atlas
		facade.scale = Vector2.ONE * 104.0 / regions[i].size.x
		facade.offset = Vector2(0, -regions[i].size.y * 0.5)


static func paths(scene: String) -> Array:
	match scene:
		"cottage_yard":
			return [
				[31,[1080,1280,1080,1030,1100,820,1080,680,1080,604,1064,574,1064,536]],
				[27,[944,592,990,585,1064,574,1170,596,1300,595,1450,596,1514,581]],
				[23,[1080,680,1008,742,820,810,620,810,540,800,448,760]],
				[24,[448,760,430,654,420,504,448,390]],
				[23,[1300,595,1510,600,1580,531,1670,511,1840,535,1990,522]],
				[24,[1580,531,1597,654,1696,790,1900,884]],
			]
		"windmill_market":
			return [
				[33,[0,232,400,236,760,236,970,232,1104,232]],
				[32,[0,512,280,505,510,523,650,511,760,512,845,515,870,500,885,487,905,486,930,523,1030,512,1260,519,1480,503,1696,512]],
				[30,[760,0,760,210,778,330,777,416,760,512]],
				[19,[846,515,852,491,856,478]],
				[17,[844,516,826,507]],
				[16,[690,418,690,421,712,426,747,426,773,420]],
				[21,[1032,610,1074,632,1112,646,1142,644,1150,626]],
				[27,[760,1024,754,850,744,788,720,750,708,662,742,593,760,512]],
				[23,[744,788,868,775]],
				[23,[1030,512,1032,610,1020,702,1008,766,868,775]],
				[22,[650,511,560,479,463,479,401,468,384,458]],
				[22,[463,479,473,420,472,375,498,370]],
				[17,[472,375,415,378,353,380,295,374,254,366]],
				[17,[254,366,192,360,188,288,225,235]],
				[23,[742,593,800,610,906,602,976,598,1032,610]],
				[24,[1260,519,1310,555,1341,610,1350,675,1400,694]],
			]
		"whispering_woods":
			return [
				[29,[808,1024,794,842,825,707,806,607,808,512,767,496,766,468,785,421,792,384,800,250,792,0]],
				[28,[808,512,913,521,1082,495,1260,519,1423,498,1600,512]],
				[23,[808,512,766,496,690,508,650,500,624,467,624,428]],
				[21,[913,521,934,482,940,430]],
				[22,[1260,519,1305,534,1333,518,1340,470,1360,453]],
				[21,[808,512,810,572,780,642,610,685,452,688,382,665,367,587,316,574,292,575,252,577,240,556,240,537]],
			]
		"mirror_lake":
			return [
				[28,[776,0,785,174,754,301,776,440,815,445,972,442,1035,442,1057,478,1170,499,1395,487,1696,512]],
				[23,[776,440,776,415,727,402,698,429,666,450,624,471,533,473,497,545,442,550,410,530,350,534,302,520,272,510,272,566,272,710,272,780,325,790]],
				[23,[497,545,422,560,422,654,472,679,550,715,682,740,850,723,1011,704,1070,684,1070,615,1100,597,1137,603,1200,608,1200,640,1248,640,1280,640]],
				[22,[1170,499,1163,560,1137,603]],
				[20,[624,471,651,420,664,382,620,358,559,358,510,388,480,344]],
			]
		"tiny_city":
			return [[38,[800,0,800,260,800,420,800,472,1600,472]], [27,[160,443,600,443,661,456,701,456,728,443,874,443,905,459,955,459,1001,443,1440,443]], [27,[160,580,480,590,800,580,1120,590,1450,580]]]
		"tiny_ski":
			return [
				[31,[1000,1088,1000,1030,945,1038,790,1028,620,1047,508,1045,416,992]],
				[26,[0,648,180,652,307,646,466,671,575,760,630,900,620,1035]],
				[23,[620,1035,610,976]],
				[26,[790,1028,960,1030,1070,1025,1120,990]],
				[25,[496,185,520,217,576,225,660,200,728,163,768,145]],
			]
	return []


static func terraces(scene: String) -> Array:
	match scene:
		"windmill_market":
			return [[1,[744,478,790,462,942,465,987,490,994,536,957,595,862,609,786,588,740,547]], [1,[736,646,967,646,985,684,975,742,940,760,755,758,730,719]], [1,[1122,595,1150,582,1181,595,1186,625,1170,647,1136,651,1119,632]]]
		"cottage_yard":
			return [[1,[1000,522,1040,508,1110,514,1140,545,1115,573,1038,580,1005,557]]]
		"whispering_woods":
			return [[1,[600,461,624,448,673,459,695,485,674,508,630,511,600,487]]]
		"mirror_lake":
			return [[1,[400,480,440,460,490,470,513,495,497,524,439,531,408,515]], [1,[1210,584,1254,566,1301,583,1328,613,1307,641,1241,644,1212,622]]]
	return []


static func lake_shapes() -> Array[PackedVector2Array]:
	# Cut back corners within the margin around the rectangular rowing bounds.
	# All boat-bound corners remain inside the central water polygon.
	var shapes: Array[PackedVector2Array] = []
	for row in [[688,500,710,480,785,479,858,483,946,478,976,486,995,511,991,568,994,620,979,651,935,659,849,654,776,660,716,655,690,647,684,618,689,557], [161,583,181,560,238,563,295,557,340,561,366,583,364,632,370,679,365,710,342,738,282,733,228,739,181,734,159,714,163,661,158,613], [1152,695,1176,672,1243,676,1308,668,1368,673,1392,697,1386,760,1391,804,1367,832,1305,827,1241,836,1177,831,1151,808,1157,747]]:
		var polygon := PackedVector2Array()
		for i in range(0,row.size(),2):
			polygon.append(Vector2(row[i],row[i+1]))
		var curve := PackedVector2Array()
		for i in polygon.size():
			var a := polygon[posmod(i-1,polygon.size())]
			var b := polygon[i]
			var c := polygon[(i+1)%polygon.size()]
			var d := polygon[(i+2)%polygon.size()]
			for j in 8:
				var t := j / 8.0
				curve.append((0.5*((2.0*b)+(-a+c)*t+(2.0*a-5.0*b+4.0*c-d)*t*t+(-a+3.0*b-3.0*c+d)*t*t*t)).round())
		shapes.append(curve)
	return shapes
