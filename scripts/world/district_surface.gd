extends Node2D

const District := preload("res://scripts/world/district_composition.gd")
const Layout := preload("res://scripts/world/map_composition.gd")
const Art := preload("res://scripts/world/world_art.gd")
const COBBLE := preload("res://assets/sprites/props/world_quality/cobble_v2.png")
const LAKE := preload("res://assets/maps/mirror_lake.png")
const MEADOW := preload("res://assets/sprites/props/world_quality/meadow_v3.png")
var world: Node2D
var routes: Array[PackedVector2Array] = []
var route_borders: Array[PackedVector2Array] = []
var soil: Texture2D
var ground: TileMapLayer
var size: Vector2
var lake_water: Texture2D
static var _repeat_cache: Dictionary = {}


func _ready() -> void:
	world = get_parent()
	ground = world.get_node("GroundLayer")
	size = Vector2(world.map_width_tiles, world.map_height_tiles) * 16
	z_index = -2
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if world._season_shader_live:
		material = world._season_material
		set_instance_shader_parameter("snow_surface", 1)
		if world.scene_id == "mirror_lake":
			set_instance_shader_parameter("flowing_water", true)
	var atlas := ground.tile_set.get_source(0) as TileSetAtlasSource
	var texture := AtlasTexture.new()
	texture.atlas = atlas.texture
	texture.region = Rect2(Vector2(0, atlas.texture_region_size.y), atlas.texture_region_size)
	soil = texture
	for row in District.paths(world.scene_id):
		var line := Layout.smooth_path(Layout.points(row[1]))
		for part in Geometry2D.offset_polyline(line, row[0] * 0.5, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND):
			routes.append(part)
		for part in Geometry2D.offset_polyline(line, row[0] * 0.5 + 1.2, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND):
			route_borders.append(part)
	_install_visible_cells()
	if world.scene_id == "mirror_lake":
		_install_lake_water()
	_install_habitat()
	if world.scene_id == "cottage_interior":
		preload("res://scripts/world/interior_furniture.gd").install(world)
	queue_redraw()


func _curve(points: PackedVector2Array) -> PackedVector2Array:
	return Layout.smooth_path(points)


func surface_at(point: Vector2) -> String:
	if world.scene_id not in ["cottage_yard", "windmill_market", "whispering_woods", "mirror_lake"]:
		return ""
	# Keep water/deck sounds with the authored cells, and farming permissions
	# with their existing grid. Surface sounds need no save or tile migration.
	var tile := ground.get_cell_atlas_coords(ground.local_to_map(ground.to_local(point)))
	if tile.y == 2 or (tile.y == 3 and tile.x < 3):
		return ""
	for row in District.terraces(world.scene_id):
		if Geometry2D.is_point_in_polygon(point,Layout.points(row[1])):
			return "wood_stone"
	for polygon in routes:
		if Geometry2D.is_point_in_polygon(point,polygon):
			return "dirt"
	return "grass"


func _tile_copy(source: TileMapLayer, name_hint: String) -> TileMapLayer:
	var copy := TileMapLayer.new()
	copy.name = name_hint
	copy.tile_set = source.tile_set
	copy.scale = source.scale
	copy.position = source.position
	copy.z_index = -1
	copy.collision_enabled = false
	copy.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if world._season_shader_live:
		copy.material = world._season_material
	world.add_child(copy)
	return copy


func _install_visible_cells() -> void:
	var id: String = world.scene_id
	if id in ["tiny_city", "tiny_ski"]:
		# Preserve the coordinated street and alpine architecture, replacing
		# only the conflicting four shop facades and adding ground routes.
		return
	if id == "cottage_interior":
		# Retain the actual walls, street markings and all tile-built houses.
		# Replacing only floor cells removes the old image's phantom partitions.
		ground.hide()
		var shell := _tile_copy(ground, "VisibleArchitecture")
		for cell in ground.get_used_cells():
			var tile := ground.get_cell_atlas_coords(cell)
			var floor_cell := tile == Vector2i.ZERO if id == "cottage_interior" else tile in [Vector2i(4, 7), Vector2i(5, 7)]
			if not floor_cell and (id != "cottage_interior" or tile.x in [2,3]):
				shell.set_cell(cell, ground.get_cell_source_id(cell), tile, ground.get_cell_alternative_tile(cell))
		return
	if id == "mine":
		# The floor generator owns resource positions and RNG. Only the visual
		# shell is new, so existing floor IDs and saved ladders remain meaningful.
		return
	var visible_ground := _tile_copy(ground, "VisibleWaterAndDecks")
	for cell in ground.get_used_cells():
		var tile := ground.get_cell_atlas_coords(cell)
		var keep := tile.y == 2 or (tile.y == 3 and tile.x < 3) or (tile.y == 7 and tile.x < 4)
		if id == "tiny_ski":
			keep = tile.y == 1 and tile.x == 2
		if id == "mirror_lake" and (tile.y == 2 or (tile.y == 7 and tile.x < 4)):
			keep = false
		if keep:
			visible_ground.set_cell(cell, ground.get_cell_source_id(cell), tile, ground.get_cell_alternative_tile(cell))
	var decor := world.get_node("DecorLayer") as TileMapLayer
	var visible_decor := _tile_copy(decor, "VisibleDistrictDecor")
	for cell in decor.get_used_cells():
		var tile := decor.get_cell_atlas_coords(cell)
		if id != "tiny_ski" and not ((tile.y == 3 and tile.x in [3,4,5]) or tile.y == 8 or tile == Vector2i(5,4) or tile == Vector2i(6,4)):
			continue
		visible_decor.set_cell(cell, decor.get_cell_source_id(cell), decor.get_cell_atlas_coords(cell), decor.get_cell_alternative_tile(cell))


func _fill(polygon: PackedVector2Array, texture: Texture2D, repeat_size: float, tint: Color = Color.WHITE) -> void:
	var uvs := PackedVector2Array()
	for point in polygon:
		uvs.append(point / repeat_size)
	# AtlasTexture does not repeat its subregion in draw_polygon. Extract just
	# the source region into a cached GPU texture, keeping the source PNG intact.
	draw_polygon(polygon, PackedColorArray([tint]), uvs, _repeat_texture(texture))


func _repeat_texture(texture: Texture2D) -> Texture2D:
	if texture is not AtlasTexture:
		return texture
	var key := str(texture.atlas.get_rid()) + str(texture.region)
	if not _repeat_cache.has(key):
		var image: Image = texture.atlas.get_image()
		if image.is_compressed():
			image.decompress()
		_repeat_cache[key] = ImageTexture.create_from_image(image.get_region(Rect2i(texture.region)))
	return _repeat_cache[key]


func _draw() -> void:
	if world == null:
		return
	var id: String = world.scene_id
	var bounds := PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)])
	if id == "cottage_interior":
		_fill(bounds, District.texture("wood"), 128, Color("ead2ac"))
		_draw_interior()
		return
	if id == "tiny_city":
		for patch in [Rect2(552,313,111,94),Rect2(680,313,96,94),Rect2(824,313,111,94),Rect2(952,313,96,94)]:
			_fill(PackedVector2Array([patch.position,Vector2(patch.end.x,patch.position.y),patch.end,Vector2(patch.position.x,patch.end.y)]), District.texture("pavers"), 256, Color("f7efdf"))
		return
	if id == "mine":
		_draw_mine(bounds)
		return
	if id == "tiny_ski":
		pass # Original mountains, snow pine art and course remain aligned.
	else:
		_fill(bounds, MEADOW, 256)
		if id == "whispering_woods":
			# Understorey islands are concentrated away from the return trail.
			for patch in [[80,70,610,290],[1040,78,480,250],[100,700,500,260],[1090,705,440,240]]:
				var rect := Rect2(patch[0], patch[1], patch[2], patch[3])
				for layer in 8:
					var outline := PackedVector2Array()
					for j in 24:
						var angle := TAU * j / 24.0
						var radius := 0.45 - layer * 0.035 + 0.035 * sin(angle * 3.0) + 0.025 * cos(angle * 5.0)
						outline.append(rect.get_center() + Vector2(cos(angle), sin(angle)) * rect.size * radius)
					_fill(outline, District.texture("forest"), 160, Color(1, 1, 1, 0.025))
	for border in route_borders:
		draw_colored_polygon(border, Color("72834b", 0.35))
	for route in routes:
		if id == "tiny_ski":
			draw_colored_polygon(route, Color(0.56, 0.71, 0.83, 0.22))
		else:
			_fill(route, soil, 16, Color("f1e6cd"))
	for terrace in District.terraces(id):
		_fill(Layout.points(terrace[1]), COBBLE, 64, Color("e9dfc8"))
	if id == "mirror_lake":
		for polygon in District.lake_shapes():
			for border in Geometry2D.offset_polygon(polygon,6,Geometry2D.JOIN_ROUND):
				draw_colored_polygon(border,Color(0.28,0.36,0.2,0.15))
			for border in Geometry2D.offset_polygon(polygon,3,Geometry2D.JOIN_ROUND):
				draw_colored_polygon(border,Color("a4a16a"))
			_fill(polygon,lake_water,64)
			var line := polygon.duplicate()
			line.append(polygon[0])
			draw_polyline(line,Color(0.66,0.84,0.7,0.65),1)
		for cell in ground.get_used_cells():
			if ground.get_cell_atlas_coords(cell) == Vector2i(7,2):
				draw_texture_rect(Art.texture("steps"),Rect2(Vector2(cell)*16+Vector2(0,3),Vector2(16,10)),false)


func _install_lake_water() -> void:
	var sample := AtlasTexture.new()
	sample.atlas = LAKE
	sample.region = Rect2(1728,992,128,96)
	lake_water = sample
	# Replace the old full-cell water/bank colliders with the same polygons
	# drawn above. Other tile solids, fences and all interactables stay active.
	ground.tile_set = ground.tile_set.duplicate(true)
	var atlas := ground.tile_set.get_source(0) as TileSetAtlasSource
	for i in atlas.get_tiles_count():
		var tile := atlas.get_tile_id(i)
		if tile.y == 2 or (tile.y == 7 and tile.x < 4):
			atlas.get_tile_data(tile,0).set_collision_polygons_count(0,0)
	var water := StaticBody2D.new()
	water.name = "LakeWaterCollision"
	water.collision_layer = 1
	water.collision_mask = 0
	world.add_child(water)
	var decks: Array[PackedVector2Array] = []
	for rect in [Rect2(672,544,160,32),Rect2(832,560,176,16),Rect2(256,544,32,208)]:
		decks.append(PackedVector2Array([rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)]))
	for outline in District.lake_shapes():
		var pieces: Array[PackedVector2Array] = [outline]
		for deck in decks:
			var remaining: Array[PackedVector2Array] = []
			for piece in pieces:
				remaining.append_array(Geometry2D.clip_polygons(piece,deck))
			pieces = remaining
		for piece in pieces:
			var collision := CollisionPolygon2D.new()
			collision.polygon = piece
			water.add_child(collision)


func _draw_interior() -> void:
	# Cutaway timber and plaster occupy exactly the authored wall cells.
	var walls := {}
	for cell in ground.get_used_cells():
		var tile := ground.get_cell_atlas_coords(cell)
		if tile == Vector2i.ZERO or tile.x in [2,3]:
			continue
		walls[cell] = true
	for cell: Vector2i in walls:
		var rect := Rect2(Vector2(cell) * 16, Vector2(16,16))
		draw_rect(rect,Color("e4ceb0"))
		if not walls.has(cell + Vector2i.DOWN):
			draw_rect(Rect2(rect.position + Vector2(1,14),Vector2(16,4)),Color(0.2,0.12,0.06,0.22))
			draw_rect(Rect2(rect.position + Vector2(0,12),Vector2(16,4)),Color("986640"))
		if not walls.has(cell + Vector2i.UP):
			draw_rect(Rect2(rect.position,Vector2(16,2)),Color("986640"))
		if not walls.has(cell + Vector2i.LEFT):
			draw_rect(Rect2(rect.position,Vector2(2,16)),Color("69462e"))
		if not walls.has(cell + Vector2i.RIGHT):
			draw_rect(Rect2(rect.position + Vector2(14,0),Vector2(2,16)),Color("69462e"))
	# A modest woven bedside rug and entry runner replace three identical
	# dining-room rugs. They never add collision or change furniture IDs.
	for rect in [Rect2(77,62,56,60),Rect2(360,427,48,82),Rect2(602,378,60,28)]:
		draw_rect(rect,Color("675b3c"))
		draw_rect(rect.grow(-2),Color("a9aa79"))
		draw_rect(rect.grow(-5),Color("c6c2a0"))
		for y in range(int(rect.position.y)+5,int(rect.end.y)-5,3):
			draw_line(Vector2(rect.position.x+5,y),Vector2(rect.end.x-5,y),Color(0.47,0.49,0.3,0.22),1)


func _draw_mine(bounds: PackedVector2Array) -> void:
	var biome: String = world._biome_for_floor(GameState.mine_floor)
	var tint: Color = {"earth": Color("afa59b"), "frost": Color("bdd7e5"), "lava": Color("c5a18c")}[biome]
	_fill(bounds, preload("res://assets/sprites/props/world_quality/mine_floor_v3.png"), 128, tint)
	# Actual world bounds stay at the tile edges. The low rim never promises
	# an opening that the physics or generated exit cannot provide.
	for x in range(0, int(size.x), 16):
		for y in [0, int(size.y) - 16]:
			draw_texture_rect(Art.texture("shale"), Rect2(x, y, 18, 16), false, tint)
	for y in range(16, int(size.y) - 16, 16):
		for x in [0, int(size.x) - 16]:
			draw_texture_rect(Art.texture("shale"), Rect2(x, y, 16, 18), false, tint)


func _install_habitat() -> void:
	if world.scene_id == "mine":
		var entrance := StaticBody2D.new()
		entrance.name = "EchoCaveArch"
		entrance.position = Vector2(508,136)
		entrance.collision_layer = 1
		entrance.collision_mask = 0
		world.get_node("YSortRoot").add_child(entrance)
		Art.install(entrance,"mine_arch",64)
		for side in [-1,1]:
			var hit := CollisionShape2D.new()
			var shape := RectangleShape2D.new()
			shape.size = Vector2(5,8)
			hit.shape = shape
			hit.position = Vector2(side * 27,-3)
			entrance.add_child(hit)
	var specs: Array = {
		"cottage_yard": [["seedlings",998,548,23],["wildflowers",1148,602,26],["crates",1550,558,24]],
		"windmill_market": [["seedlings",778,610,24],["crates",970,565,27],["planters",1113,575,21],["planters",712,603,22]],
		"whispering_woods": [["ferns",714,683,38],["ferns",701,701,30],["ferns",750,723,32],["ferns",1086,376,39],["ferns",1114,386,31],["ferns",1104,409,32],["shale",592,390,25],["ferns",306,399,34],["ferns",342,382,32]],
		"mirror_lake": [["reeds",692,508,23],["reeds",688,530,23],["reeds",1018,588,24],["reeds",1026,607,26],["reeds",1172,704,25],["reeds",1181,731,28],["reeds",212,650,23],["reeds",201,676,21]],
		"tiny_city": [["planters",545,418,23],["planters",787,418,23],["planters",929,418,23],["planters",1056,418,23]],
	}.get(world.scene_id, [])
	for entry in specs:
		var host := Node2D.new()
		host.name = "DistrictPlant%d" % world.get_node("YSortRoot").get_child_count()
		host.position = Vector2(entry[1], entry[2])
		host.z_index = -1
		world.get_node("YSortRoot").add_child(host)
		var sprite := Art.install(host, entry[0], entry[3])
		if world._season_shader_live and entry[0] in ["ferns", "reeds", "wildflowers", "seedlings"]:
			sprite.material = world._season_material
			sprite.set_instance_shader_parameter("snow_surface", 1)
