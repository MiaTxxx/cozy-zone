extends Node2D

const Art := preload("res://scripts/world/world_art.gd")
const DETAILS := {
	"cottage_interior": [["planters", Vector2(270, 46), 15.0]],
	"cottage_yard": [["wildflowers", Vector2(1000, 590), 26.0], ["planters", Vector2(1112, 520), 18.0]],
	"station_path": [["wildflowers", Vector2(492, 407), 29.0]],
	"windmill_market": [["planters", Vector2(834, 579), 17.0]],
	"stream_valley": [["wildflowers", Vector2(925, 475), 39.0], ["wildflowers", Vector2(1014, 447), 32.0], ["reeds", Vector2(790, 590), 17.0], ["ferns", Vector2(765, 393), 19.0]],
	"whispering_woods": [["ferns", Vector2(899, 503), 25.0], ["ferns", Vector2(931, 442), 21.0], ["shale", Vector2(575, 388), 25.0]],
	"mirror_lake": [["reeds", Vector2(701, 523), 21.0], ["reeds", Vector2(953, 495), 19.0], ["wildflowers", Vector2(487, 628), 22.0]],
	"starlight_hill": [["shale", Vector2(1265, 643), 27.0], ["shale", Vector2(1166, 594), 23.0], ["wildflowers", Vector2(1291, 611), 20.0]],
	"tiny_city": [["planters", Vector2(628, 390), 17.0], ["planters", Vector2(902, 390), 17.0]],
	"mine": [["shale", Vector2(470, 112), 22.0]],
	"tiny_ski": [["ski_flags", Vector2(565, 948), 20.0], ["ski_flags", Vector2(607, 104), 18.0]],
}
var world: Node2D
var _refresh_pending := false


func _ready() -> void:
	world = get_parent()
	_install_terrain_paths()
	var ysort := world.get_node("YSortRoot")
	for entry in DETAILS.get(world.scene_id, []):
		var host := Node2D.new()
		host.name = "WorldDetail_%d" % ysort.get_child_count()
		host.position = entry[1]
		ysort.add_child(host)
		var sprite := Art.install(host, entry[0], entry[2])
		# Ground-cover stays below feet and does not introduce hidden obstacles.
		if entry[0] in ["ferns", "wildflowers", "reeds", "shale"]:
			host.z_index = -1
			if world._season_shader_live:
				sprite.material = world._season_material
	if world.scene_id in ["station_path", "cottage_interior"]:
		GameState.state_changed.connect(_schedule_refresh)
	_refresh()


func _schedule_refresh() -> void:
	if not _refresh_pending:
		_refresh_pending = true
		_refresh.call_deferred()


func _refresh() -> void:
	_refresh_pending = false
	if not is_instance_valid(world):
		return
	var ysort := world.get_node("YSortRoot")
	if world.scene_id == "cottage_interior":
		var shelf := ysort.get_node_or_null("Bookshelf") as Node2D
		if shelf != null:
			var old := shelf.get_node_or_null("MainSprite") as CanvasItem
			if old != null:
				old.hide()
			Art.install(shelf, "bookshelf", 31.0, Vector2(0, 0))
	if world.scene_id != "station_path":
		return
	for entry in [["StationCommunalTable", Vector2(32, 7), Vector2(0, 8)], ["StationPickupCubbies", Vector2(15, 5), Vector2(0, 8)], ["SummerRainShelter", Vector2(31, 5), Vector2(0, 2)]]:
		var fixture := ysort.get_node_or_null(entry[0]) as Node2D
		if fixture != null:
			_fixture_footprint(fixture, entry[1], entry[2])
	for item in [["SummerRainShelter", "awning", 43.0, Vector2(0, 3)], ["SummerDrainageChannel", "drain", 47.0, Vector2(0, 5)]]:
		var host := ysort.get_node_or_null(item[0]) as Sprite2D
		if host != null:
			# Scale a child, never the gameplay host or its interaction finder.
			host.texture = null
			Art.install(host, item[1], item[2], item[3])


func _fixture_footprint(host: Node2D, size: Vector2, at: Vector2) -> void:
	var body := host.get_node_or_null("FurnitureFootprint") as StaticBody2D
	if body == null:
		body = StaticBody2D.new()
		body.name = "FurnitureFootprint"
		body.collision_mask = 0
		var hit := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = size
		hit.shape = shape
		hit.position = at
		body.add_child(hit)
		host.add_child(body)
	body.collision_layer = 1 if host.visible else 0


func _install_terrain_paths() -> void:
	if world.scene_id in preload("res://scripts/world/district_composition.gd").SCENES:
		var district := preload("res://scripts/world/district_surface.gd").new()
		district.name = "DistrictSurface"
		world.add_child(district)
		return
	if world.scene_id not in preload("res://scripts/world/map_composition.gd").SCENES:
		return
	var surface := preload("res://scripts/world/composed_surface.gd").new()
	surface.name = "ComposedSurface"
	world.add_child(surface)
	var beds := preload("res://scripts/world/habitat_beds.gd").new()
	beds.name = "HabitatBeds"
	world.add_child(beds)
	# Existing fences retain their visible posts and their original collision.
	var source := world.get_node("DecorLayer") as TileMapLayer
	var fences := TileMapLayer.new()
	fences.name = "VisibleFences"
	fences.tile_set = source.tile_set
	fences.scale = source.scale
	fences.z_index = -1
	fences.collision_enabled = false
	fences.material = world._season_material
	for cell in source.get_used_cells():
		var tile := source.get_cell_atlas_coords(cell)
		if not (world.scene_id == "stream_valley" and cell.x >= 49 and cell.x <= 55):
			fences.set_cell(cell, source.get_cell_source_id(cell), tile, source.get_cell_alternative_tile(cell))
	world.add_child(fences)
