extends Node2D

const Layout := preload("res://scripts/world/map_composition.gd")
const Art := preload("res://scripts/world/world_art.gd")
const PAVING := preload("res://assets/sprites/props/world_quality/cobble_v2.png")
const RIVER := preload("res://assets/maps/stream_valley.png")
static var _textures: Dictionary = {}
var routes: Array[Dictionary] = []
var plazas: Array[Dictionary] = []
var scene_id := ""
var world_size := Vector2.ONE
var banks: Array[Dictionary] = []


func _ready() -> void:
	var world := get_parent()
	scene_id = world.scene_id
	world_size = Vector2(world.map_width_tiles, world.map_height_tiles) * 16.0
	z_index = -2
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	material = world._season_material
	set_instance_shader_parameter("snow_surface", 1)
	if scene_id == "stream_valley":
		set_instance_shader_parameter("flowing_water", true)
	var source := world.get_node("GroundLayer") as TileMapLayer
	if _textures.is_empty():
		var atlas := source.tile_set.get_source(0) as TileSetAtlasSource
		var image := atlas.texture.get_image()
		if image.is_compressed():
			image.decompress()
		for pair in [["soil", Vector2i(0, 1)], ["stone", Vector2i(7, 0)]]:
			var tile := image.get_region(Rect2i(pair[1] * atlas.texture_region_size, atlas.texture_region_size))
			tile.resize(16, 16, Image.INTERPOLATE_NEAREST)
			_textures[pair[0]] = ImageTexture.create_from_image(tile)
	_textures["stone"] = PAVING
	for row in Layout.paths(scene_id):
		var curve := _curve(Layout.points(row[1]))
		var polygon := Geometry2D.offset_polyline(curve, row[0] * 0.5, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND)
		var border := Geometry2D.offset_polyline(curve, row[0] * 0.5 + 1.5, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND)
		for part in polygon:
			routes.append({"polygon": part, "borders": border})
	for row in Layout.ridges(scene_id):
		banks.append({"height": row[0], "polygon": _closed_curve(Layout.points(row[1]))})
	for row in Layout.terraces(scene_id):
		plazas.append({"height": row[0], "polygon": Layout.points(row[1])})
	# Surface sounds follow the visible paths. Water, banks, bridge collisions,
	# resource nodes and the river gate keep their original authored cells.
	for cell in source.get_used_cells():
		var tile := source.get_cell_atlas_coords(cell)
		if tile.y in [2, 3, 7, 8]:
			continue
		var centre := source.to_global(source.map_to_local(cell))
		var road := false
		for route in routes:
			if Geometry2D.is_point_in_polygon(centre, route.polygon):
				road = true
				break
		var paved := false
		for plaza in plazas:
			if Geometry2D.is_point_in_polygon(centre, plaza.polygon):
				paved = true
				break
		source.set_cell(cell, 0, Vector2i(7, 0) if paved else (Vector2i(0, 1) if road else Vector2i.ZERO))
	queue_redraw()


func _curve(points: PackedVector2Array) -> PackedVector2Array:
	return Layout.smooth_path(points)


func _fill(polygon: PackedVector2Array, kind: String, tint: Color = Color.WHITE) -> void:
	var uvs := PackedVector2Array()
	for point in polygon:
		uvs.append(point / (64.0 if kind == "stone" else 16.0))
	draw_polygon(polygon, PackedColorArray([tint]), uvs, _textures[kind])


func _draw() -> void:
	for bank in banks:
		var outline: PackedVector2Array = bank.polygon
		# Shallow turf slopes have a soft contact shadow, not a cliff outline.
		var depth := maxi(1, int(bank.height))
		for step in range(depth, 0, -1):
			var lower := outline.duplicate()
			for i in lower.size():
				lower[i] += Vector2(0, step)
			draw_colored_polygon(lower, Color(0.38, 0.47, 0.23, 0.035))
		var uvs := PackedVector2Array()
		for point in outline:
			uvs.append(point / world_size)
		draw_polygon(outline, PackedColorArray([Color("f8f9ef")]), uvs, Layout.GROUND)
	for route in routes:
		for border in route.borders:
			draw_colored_polygon(border, Color("698046", 0.55))
	for route in routes:
		_fill(route.polygon, "soil", Color("f1e6cd"))
	for plaza in plazas:
		var polygon: PackedVector2Array = plaza.polygon
		var lower := polygon.duplicate()
		for i in lower.size():
			lower[i] += Vector2(0, plaza.height)
		draw_colored_polygon(lower, Color("615e49"))
		_fill(polygon, "stone", Color("e9dfc8"))
		for i in polygon.size():
			var a: Vector2 = polygon[i]
			var b: Vector2 = polygon[(i + 1) % polygon.size()]
			if b.x < a.x:
				var count := maxi(1, int(a.distance_to(b) / 12))
				for j in count:
					var at := a.lerp(b, float(j) / count)
					draw_texture_rect(Art.texture("steps"), Rect2(at - Vector2(7, 1), Vector2(14, plaza.height + 2)), false, Color("d7d9bb"))
	if scene_id == "stream_valley":
		# Retain the detailed river and all three bridge artworks exactly where
		# the physical banks and bridge decks are. No water is painted as grass.
		draw_texture_rect_region(RIVER, Rect2(792, 0, 96, 1024), Rect2(1584, 0, 192, 2048))


func _closed_curve(points: PackedVector2Array) -> PackedVector2Array:
	var result := PackedVector2Array()
	for i in points.size():
		var a := points[posmod(i-1, points.size())]
		var b := points[i]
		var c := points[(i+1) % points.size()]
		var d := points[(i+2) % points.size()]
		for j in 12:
			var t := j / 12.0
			result.append((0.5 * ((2.0*b)+(-a+c)*t+(2.0*a-5.0*b+4.0*c-d)*t*t+(-a+3.0*b-3.0*c+d)*t*t*t)).round())
	return result
