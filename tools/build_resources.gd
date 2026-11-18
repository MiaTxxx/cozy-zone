@tool
extends SceneTree

const TILESET_PNG := "res://assets/tilesets/pastoral_tileset.png"
const TILESET_OUT := "res://assets/tilesets/pastoral_tileset.tres"

func _init() -> void:
	if not _build_pastoral_tileset():
		quit(1)
		return
	if not _build_interior_tileset():
		quit(1)
		return
	if not _build_city_tileset():
		quit(1)
		return
	if not _build_ski_tileset():
		quit(1)
		return
	quit(0)


func _build_pastoral_tileset() -> bool:
	var tex := load(TILESET_PNG) as Texture2D
	if tex == null:
		push_error("Failed to load tileset texture: " + TILESET_PNG)
		return false

	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(32, 32)
	tileset.add_physics_layer()
	tileset.set_physics_layer_collision_layer(0, 1)
	tileset.set_physics_layer_collision_mask(0, 0)

	var atlas := TileSetAtlasSource.new()
	atlas.texture = tex
	atlas.texture_region_size = Vector2i(32, 32)
	tileset.add_source(atlas, 0)

	for row in range(9):
		for col in range(8):
			var coords := Vector2i(col, row)
			if row == 2 and (col == 1 or col == 2):
				continue
			atlas.create_tile(coords)

	# 3-frame animated water at (0,2) using (0,2), (1,2), (2,2)
	var water_coords := Vector2i(0, 2)
	atlas.set_tile_animation_columns(water_coords, 3)
	atlas.set_tile_animation_frames_count(water_coords, 3)
	atlas.set_tile_animation_speed(water_coords, 3.0)

	var solid_tiles: Array[Vector2i] = [
		Vector2i(0, 2),
		Vector2i(3, 2), Vector2i(4, 2), Vector2i(5, 2), Vector2i(6, 2),
		Vector2i(1, 3), Vector2i(2, 3),
		Vector2i(3, 3), Vector2i(4, 3), Vector2i(5, 3), Vector2i(6, 3), Vector2i(7, 3),
		Vector2i(3, 4), Vector2i(4, 4), Vector2i(5, 4),
		Vector2i(3, 5),
		Vector2i(0, 7), Vector2i(1, 7), Vector2i(2, 7), Vector2i(3, 7),
		Vector2i(0, 8), Vector2i(1, 8), Vector2i(2, 8),
	]
	var full_box := PackedVector2Array([
		Vector2(-16, -16),
		Vector2(16, -16),
		Vector2(16, 16),
		Vector2(-16, 16),
	])

	for coords in solid_tiles:
		var tile_data := atlas.get_tile_data(coords, 0)
		if tile_data == null:
			push_error("Missing tile_data for " + str(coords))
			return false
		tile_data.add_collision_polygon(0)
		tile_data.set_collision_polygon_points(0, 0, full_box)

	var err := ResourceSaver.save(tileset, TILESET_OUT)
	if err != OK:
		push_error("Failed to save TileSet: error " + str(err))
		return false

	print("Saved TileSet successfully to " + TILESET_OUT)
	return true


func _save_16px_tileset(
	png_path: String,
	out_path: String,
	cols: int,
	rows: int,
	solid_tiles: Array[Vector2i]
) -> bool:
	var tex := load(png_path) as Texture2D
	if tex == null:
		push_error("Failed to load tileset texture: " + png_path)
		return false

	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(16, 16)
	tileset.add_physics_layer()
	tileset.set_physics_layer_collision_layer(0, 1)
	tileset.set_physics_layer_collision_mask(0, 0)

	var atlas := TileSetAtlasSource.new()
	atlas.texture = tex
	atlas.texture_region_size = Vector2i(16, 16)
	tileset.add_source(atlas, 0)

	for r in range(rows):
		for c in range(cols):
			atlas.create_tile(Vector2i(c, r))

	var box_16 := PackedVector2Array([
		Vector2(-8, -8),
		Vector2(8, -8),
		Vector2(8, 8),
		Vector2(-8, 8),
	])

	for coords in solid_tiles:
		var tile_data := atlas.get_tile_data(coords, 0)
		if tile_data == null:
			push_error("Missing 16px tile_data for " + str(coords) + " in " + out_path)
			return false
		tile_data.add_collision_polygon(0)
		tile_data.set_collision_polygon_points(0, 0, box_16)

	var err := ResourceSaver.save(tileset, out_path)
	if err != OK:
		push_error("Failed to save TileSet " + out_path + ": error " + str(err))
		return false

	print("Saved TileSet successfully to " + out_path)
	return true


func _build_interior_tileset() -> bool:
	var solid: Array[Vector2i] = [
		Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0),
		Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1),
	]
	return _save_16px_tileset(
		"res://assets/tilesets/sunnyside_interior.png",
		"res://assets/tilesets/sunnyside_interior.tres",
		4,
		2,
		solid
	)


func _build_city_tileset() -> bool:
	var solid: Array[Vector2i] = []
	for r in range(5):
		for c in range(12):
			if r == 4 and (c == 4 or c == 10):
				continue
			solid.append(Vector2i(c, r))
	solid.append(Vector2i(7, 6))
	solid.append(Vector2i(8, 6))
	for r in range(5, 7):
		for c in range(9, 12):
			solid.append(Vector2i(c, r))
	for c in range(6, 9):
		solid.append(Vector2i(c, 10))
	for r in range(8, 11):
		for c in range(9, 12):
			solid.append(Vector2i(c, r))
	return _save_16px_tileset(
		"res://assets/tilesets/kenney_tiny_city.png",
		"res://assets/tilesets/kenney_tiny_city.tres",
		12,
		11,
		solid
	)


func _build_ski_tileset() -> bool:
	var solid: Array[Vector2i] = [
		Vector2i(6, 0), Vector2i(6, 1), Vector2i(6, 2),
		Vector2i(7, 0), Vector2i(7, 1), Vector2i(7, 2),
		Vector2i(10, 0), Vector2i(11, 0),
		Vector2i(6, 5),
		Vector2i(11, 3),
		Vector2i(9, 6),
	]
	return _save_16px_tileset(
		"res://assets/tilesets/kenney_tiny_ski.png",
		"res://assets/tilesets/kenney_tiny_ski.tres",
		12,
		7,
		solid
	)
