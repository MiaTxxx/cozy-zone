@tool
extends SceneTree

var WORLD_BASE_SCRIPT: Script
var SOFT_SHADOW_SCRIPT: Script
var TILESET_RES: TileSet
var TILESET_INTERIOR_RES: TileSet
var TILESET_CITY_RES: TileSet
var TILESET_SKI_RES: TileSet

var PLAYER_SCENE: PackedScene
var COMPANION_SCENE: PackedScene
var VILLAGER_SCENE: PackedScene
var FLOWER_SCENE: PackedScene
var SIGN_SCENE: PackedScene
var BENCH_SCENE: PackedScene
var CHAIR_SCENE: PackedScene
var PORTAL_SCENE: PackedScene
var CROP_PLOT_SCENE: PackedScene
var FARMER_NPC_SCENE: PackedScene
var FARM_ANIMAL_SCENE: PackedScene
var GATHERABLE_SCENE: PackedScene
var SUNNYSIDE_ACTOR_SCENE: PackedScene
var SHIPPING_CRATE_SCENE: PackedScene
var CORACLE_BOAT_SCENE: PackedScene
var CITY_VEHICLE_SCRIPT: Script
var SKI_SLALOM_SCRIPT: Script
var TEX_CHICKEN: Texture2D
var TEX_COW: Texture2D
var TEX_SHEEP: Texture2D
var TEX_DUCK: Texture2D

var TEX_OAK: Texture2D
var TEX_CHERRY: Texture2D
var TEX_BUSH: Texture2D
var TEX_COTTAGE: Texture2D
var TEX_SHELTER: Texture2D
var TEX_PETAL: Texture2D
var TEX_WINDMILL: Texture2D
var TEX_PAVILION: Texture2D
var TEX_STONE_LANTERN: Texture2D
var TEX_SHEET4: Texture2D
var TEX_MARKET_STALL: Texture2D
var TEX_PRODUCE_BIN: Texture2D
var TEX_WELL_ROOFED: Texture2D
var TEX_HERO_STATUE: Texture2D
var TEX_CAMPFIRE_RING: Texture2D
var TEX_TEA_TABLE: Texture2D
var TEX_BOOKSHELF: Texture2D
var TEX_WARDROBE: Texture2D
var TEX_MINECART: Texture2D
var TEX_RUIN_PILLAR: Texture2D
const T_GRASS := Vector2i(0, 0)
const T_GRASS_A := Vector2i(1, 0)
const T_GRASS_B := Vector2i(2, 0)
const T_GRASS_WHITE_FLW := Vector2i(3, 0)
const T_GRASS_YELLOW_FLW := Vector2i(4, 0)
const T_GRASS_TUFT := Vector2i(5, 0)
const T_PLAT_EDGE := Vector2i(6, 0)
const T_PLAT_STONE := Vector2i(7, 0)

const T_DIRT := Vector2i(0, 1)
const T_DIRT_GRAVEL := Vector2i(1, 1)
const T_DIRT_TOP := Vector2i(2, 1)
const T_DIRT_BOT := Vector2i(3, 1)
const T_DIRT_LEFT := Vector2i(4, 1)
const T_DIRT_RIGHT := Vector2i(5, 1)
const T_SOIL := Vector2i(7, 1)
const T_BOARD := Vector2i(6, 1)

const T_WATER := Vector2i(0, 2)
const T_BANK_TOP := Vector2i(3, 2)
const T_BANK_BOT := Vector2i(4, 2)
const T_BANK_LEFT := Vector2i(5, 2)
const T_BANK_RIGHT := Vector2i(6, 2)
const T_STEP_ST := Vector2i(7, 2)

const T_BRIDGE := Vector2i(0, 3)
const T_RAIL_TOP := Vector2i(1, 3)
const T_RAIL_BOT := Vector2i(2, 3)
const T_FENCE_POST := Vector2i(3, 3)
const T_FENCE_H := Vector2i(4, 3)
const T_FENCE_V := Vector2i(5, 3)
const T_BUSH_TILE := Vector2i(7, 3)

const T_PINK_FLW := Vector2i(0, 4)
const T_BLUE_FLW := Vector2i(1, 4)
const T_WHEAT := Vector2i(2, 4)
const T_CRATE := Vector2i(3, 4)
const T_MAILBOX := Vector2i(4, 4)
const T_LAMP_BASE := Vector2i(5, 4)
const T_LAMP_HEAD := Vector2i(6, 4)
const T_FLOWERPOT := Vector2i(3, 5)

const T_DIRT_CORNER_NW := Vector2i(0, 6)
const T_DIRT_CORNER_NE := Vector2i(1, 6)
const T_DIRT_CORNER_SW := Vector2i(2, 6)
const T_DIRT_CORNER_SE := Vector2i(3, 6)
const T_DIRT_INNER_NW := Vector2i(4, 6)
const T_DIRT_INNER_NE := Vector2i(5, 6)
const T_DIRT_INNER_SW := Vector2i(6, 6)
const T_DIRT_INNER_SE := Vector2i(7, 6)

const T_BANK_CORNER_NW := Vector2i(0, 7)
const T_BANK_CORNER_NE := Vector2i(1, 7)
const T_BANK_CORNER_SW := Vector2i(2, 7)
const T_BANK_CORNER_SE := Vector2i(3, 7)
const T_CLOVER_PATCH := Vector2i(4, 7)
const T_PETAL_CARPET := Vector2i(5, 7)
const T_MOSS_PEBBLE := Vector2i(6, 7)
const T_FERN_TUFT := Vector2i(7, 7)

const T_FENCE_END_S := Vector2i(0, 8)
const T_FENCE_CORNER_NW := Vector2i(1, 8)
const T_FENCE_CORNER_NE := Vector2i(2, 8)
const T_PLAT_TOP := Vector2i(3, 8)
const T_PLAT_LEFT := Vector2i(4, 8)
const T_PLAT_RIGHT := Vector2i(5, 8)
const T_STONE_PATH := Vector2i(6, 8)
const T_WOOD_STEP := Vector2i(7, 8)

func _initialize() -> void:
	WORLD_BASE_SCRIPT = load("res://scripts/world/world_map_base.gd")
	SOFT_SHADOW_SCRIPT = load("res://scripts/utils/soft_shadow.gd")
	TILESET_RES = load("res://assets/tilesets/pastoral_tileset.tres")
	TILESET_INTERIOR_RES = load("res://assets/tilesets/sunnyside_interior.tres")
	TILESET_CITY_RES = load("res://assets/tilesets/kenney_tiny_city.tres")
	TILESET_SKI_RES = load("res://assets/tilesets/kenney_tiny_ski.tres")
	PLAYER_SCENE = load("res://scenes/entities/player.tscn")
	COMPANION_SCENE = load("res://scenes/entities/companion_npc.tscn")
	VILLAGER_SCENE = load("res://scenes/entities/villager_npc.tscn")
	FLOWER_SCENE = load("res://scenes/entities/flower_pickup.tscn")
	SIGN_SCENE = load("res://scenes/entities/signpost.tscn")
	BENCH_SCENE = load("res://scenes/entities/bench.tscn")
	CHAIR_SCENE = load("res://scenes/entities/chair.tscn")
	PORTAL_SCENE = load("res://scenes/entities/portal_zone.tscn")
	CROP_PLOT_SCENE = load("res://scenes/entities/farm_plot.tscn")
	FARMER_NPC_SCENE = load("res://scenes/entities/farmer_npc.tscn")
	FARM_ANIMAL_SCENE = load("res://scenes/entities/farm_animal.tscn")
	GATHERABLE_SCENE = load("res://scenes/entities/gatherable_node.tscn")
	SUNNYSIDE_ACTOR_SCENE = load("res://scenes/entities/sunnyside_actor_npc.tscn")
	SHIPPING_CRATE_SCENE = load("res://scenes/entities/shipping_crate.tscn")
	CORACLE_BOAT_SCENE = load("res://scenes/entities/coracle_boat.tscn")
	CITY_VEHICLE_SCRIPT = load("res://scripts/entities/city_vehicle.gd")
	SKI_SLALOM_SCRIPT = load("res://scripts/entities/ski_slalom_controller.gd")
	TEX_CHICKEN = load("res://assets/sprites/animals/chicken.png")
	TEX_COW = load("res://assets/sprites/animals/cow.png")
	TEX_SHEEP = load("res://assets/sprites/animals/sheep.png")
	TEX_DUCK = load("res://assets/sprites/animals/duck.png")
	TEX_OAK = load("res://assets/sprites/props/oak_tree.png")
	TEX_CHERRY = load("res://assets/sprites/props/cherry_tree.png")
	TEX_BUSH = load("res://assets/sprites/props/bush_large.png")
	TEX_COTTAGE = load("res://assets/sprites/props/cottage.png")
	TEX_SHELTER = load("res://assets/sprites/props/station_shelter.png")
	TEX_PETAL = load("res://assets/sprites/props/petal_particle.png")
	TEX_WINDMILL = load("res://assets/sprites/props/mill_tower.png")
	TEX_PAVILION = load("res://assets/sprites/props/wood_pavilion.png")
	TEX_STONE_LANTERN = load("res://assets/sprites/props/stone_lantern.png")
	TEX_SHEET4 = load("res://assets/secret/sheet4.png")
	TEX_MARKET_STALL = load("res://assets/sprites/props/market_stall.png")
	TEX_PRODUCE_BIN = load("res://assets/sprites/props/produce_bin.png")
	TEX_WELL_ROOFED = load("res://assets/sprites/props/sunnyside/well_roofed.png")
	TEX_HERO_STATUE = load("res://assets/sprites/props/sunnyside/hero_statue.png")
	TEX_CAMPFIRE_RING = load("res://assets/sprites/props/sunnyside/campfire_ring.png")
	TEX_TEA_TABLE = load("res://assets/sprites/interior/tea_table.png")
	TEX_BOOKSHELF = load("res://assets/sprites/interior/bookshelf.png")
	TEX_WARDROBE = load("res://assets/sprites/interior/wardrobe.png")
	TEX_MINECART = load("res://assets/sprites/props/sunnyside/minecart.png")
	TEX_RUIN_PILLAR = load("res://assets/sprites/props/sunnyside/stone_ruin_pillar.png")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://scenes/world"))
	_build_station_path()
	_build_stream_valley()
	_build_cottage_yard()
	_build_whispering_woods()
	_build_starlight_hill()
	_build_mirror_lake()
	_build_windmill_market()
	_build_cottage_interior()
	_build_tiny_city()
	_build_tiny_ski()
	print("Built all 10 world scenes successfully.")
	quit(0)


func _create_base_map(id: String, w: int, h: int, intro: bool) -> Dictionary:
	var root := Node2D.new()
	root.name = id.capitalize().replace(" ", "")
	root.set_script(WORLD_BASE_SCRIPT)
	root.set("scene_id", id)
	root.set("map_width_tiles", w)
	root.set("map_height_tiles", h)
	root.set("trigger_intro_if_unseen", intro)
	root.set("camera_zoom", 3.0)

	var ground := TileMapLayer.new()
	ground.name = "GroundLayer"
	ground.tile_set = TILESET_RES
	ground.scale = Vector2(0.5, 0.5)
	root.add_child(ground)
	ground.owner = root

	var decor := TileMapLayer.new()
	decor.name = "DecorLayer"
	decor.tile_set = TILESET_RES
	decor.scale = Vector2(0.5, 0.5)
	# Decor is scenery: it must never block the player. The atlas carries collision
	# polygons for fences/flower beds, so the layer-level switch is the single source
	# of truth (visible GroundLayer solids still block).
	decor.collision_enabled = false
	root.add_child(decor)
	decor.owner = root
	var ysort := Node2D.new()
	ysort.name = "YSortRoot"
	ysort.y_sort_enabled = true
	root.add_child(ysort)
	ysort.owner = root

	var player := PLAYER_SCENE.instantiate()
	player.name = "Player"
	ysort.add_child(player)
	player.owner = root

	var spawns := Node2D.new()
	spawns.name = "Spawns"
	root.add_child(spawns)
	spawns.owner = root

	var portals := Node2D.new()
	portals.name = "Portals"
	root.add_child(portals)
	portals.owner = root

	_add_world_bounds(root, w * 16, h * 16)
	_add_petal_particles(root, w * 16, h * 16)

	# Fill grass baseline with deterministic organic biome clusters & ground flora
	for y in range(h):
		for x in range(w):
			var hash_v := (x * 37 + y * 23 + (x * y) % 13) % 29
			var cluster := sin(float(x) * 0.34) + cos(float(y) * 0.41)
			var tile := T_GRASS
			if cluster > 1.05 and hash_v in [2, 9, 18]:
				tile = T_CLOVER_PATCH
			elif cluster < -1.05 and hash_v in [3, 14]:
				tile = T_FERN_TUFT
			elif hash_v == 0:
				tile = T_GRASS_A
			elif hash_v == 5:
				tile = T_GRASS_B
			elif hash_v == 11:
				tile = T_GRASS_WHITE_FLW
			elif hash_v == 17:
				tile = T_GRASS_YELLOW_FLW
			elif hash_v == 21:
				tile = T_GRASS_TUFT
			elif hash_v == 26:
				tile = T_MOSS_PEBBLE
			ground.set_cell(Vector2i(x, y), 0, tile)
	return {
		"root": root,
		"ground": ground,
		"decor": decor,
		"ysort": ysort,
		"spawns": spawns,
		"portals": portals,
	}


func _add_world_bounds(root: Node2D, px_w: float, px_h: float) -> void:
	var bounds := StaticBody2D.new()
	bounds.name = "WorldBounds"
	bounds.collision_layer = 1
	bounds.collision_mask = 0
	root.add_child(bounds)
	bounds.owner = root

	var edges := [
		{"pos": Vector2(px_w * 0.5, -8.0), "size": Vector2(px_w + 32.0, 16.0)},
		{"pos": Vector2(px_w * 0.5, px_h + 8.0), "size": Vector2(px_w + 32.0, 16.0)},
		{"pos": Vector2(-8.0, px_h * 0.5), "size": Vector2(16.0, px_h + 32.0)},
		{"pos": Vector2(px_w + 8.0, px_h * 0.5), "size": Vector2(16.0, px_h + 32.0)},
	]
	for idx in range(edges.size()):
		var col := CollisionShape2D.new()
		col.name = "Edge_%d" % idx
		var shape := RectangleShape2D.new()
		shape.size = edges[idx]["size"]
		col.shape = shape
		col.position = edges[idx]["pos"]
		bounds.add_child(col)
		col.owner = root


func _add_petal_particles(root: Node2D, px_w: float, px_h: float) -> void:
	var particles := GPUParticles2D.new()
	particles.name = "PetalParticles"
	particles.position = Vector2(px_w * 0.5, px_h * 0.5)
	particles.amount = 24
	particles.lifetime = 5.5
	particles.preprocess = 2.0
	particles.texture = TEX_PETAL
	particles.z_index = 15

	var mat := ParticleProcessMaterial.new()
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	mat.emission_box_extents = Vector3(px_w * 0.5, px_h * 0.5, 1.0)
	mat.direction = Vector3(0.7, 1.0, 0.0)
	mat.spread = 22.0
	mat.initial_velocity_min = 6.0
	mat.initial_velocity_max = 14.0
	mat.gravity = Vector3(3.0, 5.0, 0.0)
	particles.process_material = mat

	root.add_child(particles)
	particles.owner = root


func _add_spawn(spawns: Node2D, root: Node2D, spawn_name: String, pos: Vector2) -> void:
	var marker := Marker2D.new()
	marker.name = spawn_name
	marker.position = pos
	spawns.add_child(marker)
	marker.owner = root


func _add_portal(portals: Node2D, root: Node2D, p_name: String, pos: Vector2, target_scene: String, target_spawn: String, p_size: Vector2 = Vector2(16, 48)) -> void:
	var portal := PORTAL_SCENE.instantiate()
	portal.name = p_name
	portal.position = pos
	portal.set("target_scene_id", target_scene)
	portal.set("target_spawn_name", target_spawn)
	portal.set("portal_size", p_size)
	portals.add_child(portal)
	portal.owner = root

func _add_prop_obstacle(ysort: Node2D, root: Node2D, node_name: String, tex: Texture2D, pos: Vector2, sprite_offset: Vector2, col_size: Vector2, col_offset: Vector2, sprite_scale: Vector2 = Vector2.ONE) -> void:
	var body := StaticBody2D.new()
	body.name = node_name
	body.y_sort_enabled = true
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = pos

	var sp := Sprite2D.new()
	sp.name = "Sprite2D"
	sp.texture = tex
	sp.scale = sprite_scale
	sp.offset = sprite_offset
	body.add_child(sp)
	var col := CollisionShape2D.new()
	col.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = col_size
	col.shape = rect
	col.position = col_offset
	body.add_child(col)
	var shadow: Node2D = SOFT_SHADOW_SCRIPT.new()
	shadow.name = "Shadow"
	shadow.position = Vector2(0, 1)
	shadow.radius = Vector2(col_size.x * 0.55, maxf(4.0, col_size.y * 0.35))
	shadow.z_index = -2
	body.add_child(shadow)

	ysort.add_child(body)
	body.owner = root
	sp.owner = root
	col.owner = root
	shadow.owner = root


func _add_oak(ysort: Node2D, root: Node2D, idx: int, tile_pos: Vector2) -> void:
	var sid := str(root.get("scene_id"))
	var use_legacy := (sid == "cottage_yard" and idx == 1)
	var t_var := "oak_tree" if use_legacy else "tall_oak"
	var t_scale := Vector2(0.72, 0.72) if use_legacy else Vector2(0.66, 0.66)
	_add_gatherable(ysort, root, "OakTree_%d" % idx, "%s_oak_%d" % [sid, idx], "tree", t_var, "wood", tile_pos, 4, 45.0, "", "砍伐古橡树", t_scale)


func _add_cherry(ysort: Node2D, root: Node2D, idx: int, tile_pos: Vector2) -> void:
	var sid := str(root.get("scene_id"))
	var use_legacy := (sid == "station_path" and idx == 1)
	var t_var := "cherry_tree" if use_legacy else "tall_cherry"
	var t_scale := Vector2(0.74, 0.74) if use_legacy else Vector2(0.66, 0.66)
	_add_gatherable(ysort, root, "CherryTree_%d" % idx, "%s_cherry_%d" % [sid, idx], "tree", t_var, "wood", tile_pos, 3, 45.0, "", "砍伐樱花树", t_scale)
	var ground := root.get_node_or_null("GroundLayer") as TileMapLayer
	if ground != null:
		var cx := int(round(tile_pos.x))
		var cy := int(round(tile_pos.y))
		var offsets: Array[Vector2i] = [Vector2i(-1, 1), Vector2i(1, 1), Vector2i(0, 2), Vector2i(-2, 0)]
		for off in offsets:
			var gp: Vector2i = Vector2i(cx, cy) + off
			var cur := ground.get_cell_atlas_coords(gp)
			if cur in [T_GRASS, T_GRASS_A, T_GRASS_B]:
				ground.set_cell(gp, 0, T_PETAL_CARPET)
func _add_bush(ysort: Node2D, root: Node2D, idx: int, tile_pos: Vector2) -> void:
	_add_prop_obstacle(ysort, root, "BushLarge_%d" % idx, TEX_BUSH, tile_pos * 16.0, Vector2(0, -12), Vector2(22, 8), Vector2(0, 2), Vector2(0.5, 0.5))

func _add_valley_stop(ysort: Node2D, root: Node2D, stop_name: String, pos: Vector2) -> void:
	var stop = load("res://scripts/entities/valley_stop.gd").new()
	stop.name = stop_name
	stop.position = pos
	stop.collision_layer = 4
	stop.collision_mask = 0
	ysort.add_child(stop)
	stop.owner = root


func _add_sign(ysort: Node2D, root: Node2D, s_name: String, tile_pos: Vector2, text: String) -> void:
	var sign := SIGN_SCENE.instantiate()
	sign.name = s_name
	sign.position = tile_pos * 16.0
	sign.set("sign_text", text)
	ysort.add_child(sign)
	sign.owner = root



func _add_scenic_bench(ysort: Node2D, root: Node2D, node_name: String, tile_pos: Vector2, story_id: String) -> void:
	var bench := BENCH_SCENE.instantiate()
	bench.name = node_name
	bench.position = tile_pos * 16.0
	bench.set("custom_story_id", story_id)
	ysort.add_child(bench)
	bench.owner = root


func _add_stone_lantern(ysort: Node2D, root: Node2D, idx: int, tile_pos: Vector2) -> void:
	_add_prop_obstacle(ysort, root, "StoneLantern_%d" % idx, TEX_STONE_LANTERN, tile_pos * 16.0, Vector2(0, -24), Vector2(14, 8), Vector2(0, 2), Vector2(0.5, 0.5))


func _add_pavilion(ysort: Node2D, root: Node2D, node_name: String, tile_pos: Vector2) -> void:
	_add_prop_obstacle(ysort, root, node_name, TEX_PAVILION, tile_pos * 16.0, Vector2(0, -52), Vector2(44, 18), Vector2(0, -4), Vector2(0.5, 0.5))


func _add_windmill(ysort: Node2D, root: Node2D, node_name: String, tile_pos: Vector2) -> void:
	_add_prop_obstacle(ysort, root, node_name, TEX_WINDMILL, tile_pos * 16.0, Vector2(0, -82), Vector2(48, 22), Vector2(0, -4), Vector2(0.5, 0.5))


func _add_sheet4_building(ysort: Node2D, root: Node2D, node_name: String, cell_idx: int, tile_pos: Vector2, target_w: float = 78.0) -> void:
	var at := AtlasTexture.new()
	at.atlas = TEX_SHEET4
	at.region = Rect2((cell_idx % 2) * 627.0, int(cell_idx / 2) * 627.0, 627.0, 627.0)
	var s := target_w / 627.0
	_add_prop_obstacle(ysort, root, node_name, at, tile_pos * 16.0, Vector2(0, -275), Vector2(target_w * 0.72, 24.0), Vector2(0, -6.0), Vector2(s, s))


func _add_deco_cottage(ysort: Node2D, root: Node2D, node_name: String, tile_pos: Vector2, sc: float = 0.50) -> void:
	_add_prop_obstacle(ysort, root, node_name, TEX_COTTAGE, tile_pos * 16.0, Vector2(0, -68), Vector2(58.0 * (sc / 0.5), 28.0 * (sc / 0.5)), Vector2(0, -6), Vector2(sc, sc))


func _add_deco_shelter(ysort: Node2D, root: Node2D, node_name: String, tile_pos: Vector2, sc: float = 0.50) -> void:
	_add_prop_obstacle(ysort, root, node_name, TEX_SHELTER, tile_pos * 16.0, Vector2(0, -36), Vector2(52.0 * (sc / 0.5), 20.0 * (sc / 0.5)), Vector2(0, -2), Vector2(sc, sc))


func _add_deco_stall(ysort: Node2D, root: Node2D, node_name: String, tile_pos: Vector2) -> void:
	_add_prop_obstacle(ysort, root, node_name, TEX_MARKET_STALL, tile_pos * 16.0, Vector2(0, -34), Vector2(44, 18), Vector2(0, -2), Vector2(0.45, 0.45))


func _add_deco_bin(ysort: Node2D, root: Node2D, node_name: String, tile_pos: Vector2) -> void:
	_add_prop_obstacle(ysort, root, node_name, TEX_PRODUCE_BIN, tile_pos * 16.0, Vector2(0, -10), Vector2(26, 12), Vector2(0, 0), Vector2(0.55, 0.55))


func _add_deco_well(ysort: Node2D, root: Node2D, node_name: String, tile_pos: Vector2) -> void:
	_add_prop_obstacle(ysort, root, node_name, TEX_WELL_ROOFED, tile_pos * 16.0, Vector2(0, -18), Vector2(22, 14), Vector2(0, -2), Vector2(0.95, 0.95))


func _add_deco_statue(ysort: Node2D, root: Node2D, node_name: String, tile_pos: Vector2) -> void:
	_add_prop_obstacle(ysort, root, node_name, TEX_HERO_STATUE, tile_pos * 16.0, Vector2(0, -26), Vector2(20, 14), Vector2(0, -2), Vector2(0.95, 0.95))


func _add_deco_campfire(ysort: Node2D, root: Node2D, node_name: String, tile_pos: Vector2) -> void:
	_add_prop_obstacle(ysort, root, node_name, TEX_CAMPFIRE_RING, tile_pos * 16.0, Vector2(0, -6), Vector2(18, 12), Vector2(0, 0), Vector2(0.85, 0.85))
	_add_animated_prop(ysort, root, node_name + "_Flame", "res://assets/sprites/vfx/fire_01_strip4.png", 4, 8.0, tile_pos + Vector2(0.0, -0.7), Vector2(1.15, 1.15), 4)


func _add_deco_furniture(ysort: Node2D, root: Node2D, node_name: String, tex: Texture2D, tile_pos: Vector2, sc: Vector2, col_size: Vector2, col_off: Vector2, spr_off: Vector2) -> void:
	_add_prop_obstacle(ysort, root, node_name, tex, tile_pos * 16.0, spr_off, col_size, col_off, sc)


func _add_stone_pad(ground: TileMapLayer, x0: int, y0: int, x1: int, y1: int) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			ground.set_cell(Vector2i(x, y), 0, T_PLAT_EDGE if y == y1 else T_PLAT_STONE)


func _add_fence_rect(decor: TileMapLayer, x0: int, y0: int, x1: int, y1: int, gap_start: int = -1, gap_end: int = -1, gap_side: String = "south") -> void:
	for x in range(x0, x1 + 1):
		if not (gap_side == "north" and x >= gap_start and x <= gap_end):
			decor.set_cell(Vector2i(x, y0), 0, T_FENCE_H)
		if not (gap_side == "south" and x >= gap_start and x <= gap_end):
			decor.set_cell(Vector2i(x, y1), 0, T_FENCE_H)
	for y in range(y0 + 1, y1):
		if not (gap_side == "west" and y >= gap_start and y <= gap_end):
			decor.set_cell(Vector2i(x0, y), 0, T_FENCE_V)
		if not (gap_side == "east" and y >= gap_start and y <= gap_end):
			decor.set_cell(Vector2i(x1, y), 0, T_FENCE_V)
	decor.set_cell(Vector2i(x0, y0), 0, T_FENCE_CORNER_NW)
	decor.set_cell(Vector2i(x1, y0), 0, T_FENCE_CORNER_NE)
	decor.set_cell(Vector2i(x0, y1), 0, T_FENCE_POST)
	decor.set_cell(Vector2i(x1, y1), 0, T_FENCE_POST)
	if gap_start >= 0 and gap_end >= gap_start:
		if gap_side == "south":
			decor.set_cell(Vector2i(gap_start - 1, y1), 0, T_FENCE_POST)
			decor.set_cell(Vector2i(gap_end + 1, y1), 0, T_FENCE_POST)
		elif gap_side == "north":
			decor.set_cell(Vector2i(gap_start - 1, y0), 0, T_FENCE_POST)
			decor.set_cell(Vector2i(gap_end + 1, y0), 0, T_FENCE_POST)
		elif gap_side == "west":
			decor.set_cell(Vector2i(x0, gap_start - 1), 0, T_FENCE_POST)
			decor.set_cell(Vector2i(x0, gap_end + 1), 0, T_FENCE_POST)
		elif gap_side == "east":
			decor.set_cell(Vector2i(x1, gap_start - 1), 0, T_FENCE_POST)
			decor.set_cell(Vector2i(x1, gap_end + 1), 0, T_FENCE_POST)


func _add_flower(ysort: Node2D, root: Node2D, f_id: String, tile_pos: Vector2) -> void:
	var flower := FLOWER_SCENE.instantiate()
	flower.name = f_id
	flower.position = tile_pos * 16.0
	flower.set("flower_id", f_id)
	ysort.add_child(flower)
	flower.owner = root


func _add_villager(ysort: Node2D, root: Node2D, node_name: String, npc_id: String, tile_pos: Vector2, stroll_offset: Vector2) -> void:
	var v := VILLAGER_SCENE.instantiate()
	v.name = node_name
	v.position = tile_pos * 16.0
	v.set("npc_id", npc_id)
	v.set("stroll_offset", stroll_offset)
	ysort.add_child(v)
	v.owner = root

func _add_farm_plot(ysort: Node2D, root: Node2D, plot_id: String, crop_id: String, tile_pos: Vector2) -> void:
	var plot := CROP_PLOT_SCENE.instantiate()
	plot.name = "FarmPlot" + plot_id.replace("yard_plot_", "").capitalize()
	plot.position = tile_pos * 16.0
	plot.set("plot_id", plot_id)
	plot.set("crop_id", crop_id)
	ysort.add_child(plot)
	plot.owner = root


func _add_farm_animal(
	ysort: Node2D,
	root: Node2D,
	node_name: String,
	texture: Texture2D,
	tile_pos: Vector2,
	wander_width: float,
	frame_count: int = 4,
	animal_id: String = "",
	produce_item: String = "",
	animal_label: String = "小动物"
) -> void:
	var animal := FARM_ANIMAL_SCENE.instantiate()
	animal.name = node_name
	animal.position = tile_pos * 16.0
	animal.set("animal_texture", texture)
	animal.set("wander_width", wander_width)
	animal.set("frame_count", frame_count)
	animal.set("animal_id", animal_id)
	animal.set("produce_item", produce_item)
	animal.set("animal_label", animal_label)
	ysort.add_child(animal)
	animal.owner = root


func _create_16px_map(
	id: String,
	w: int,
	h: int,
	tileset_res: TileSet,
	indoor: bool,
	disable_shader: bool
) -> Dictionary:
	var root := Node2D.new()
	root.name = id.capitalize().replace(" ", "")
	root.set_script(WORLD_BASE_SCRIPT)
	root.set("scene_id", id)
	root.set("map_width_tiles", w)
	root.set("map_height_tiles", h)
	root.set("trigger_intro_if_unseen", false)
	root.set("indoor_scene", indoor)
	root.set("disable_ground_season_shader", disable_shader)
	root.set("camera_zoom", 4.0)

	var ground := TileMapLayer.new()
	ground.name = "GroundLayer"
	ground.tile_set = tileset_res
	ground.scale = Vector2(1.0, 1.0)
	root.add_child(ground)
	ground.owner = root

	var decor := TileMapLayer.new()
	decor.name = "DecorLayer"
	decor.tile_set = tileset_res
	decor.scale = Vector2(1.0, 1.0)
	decor.collision_enabled = false
	root.add_child(decor)
	decor.owner = root

	var ysort := Node2D.new()
	ysort.name = "YSortRoot"
	ysort.y_sort_enabled = true
	root.add_child(ysort)
	ysort.owner = root

	var player := PLAYER_SCENE.instantiate()
	player.name = "Player"
	ysort.add_child(player)
	player.owner = root

	var spawns := Node2D.new()
	spawns.name = "Spawns"
	root.add_child(spawns)
	spawns.owner = root

	var portals := Node2D.new()
	portals.name = "Portals"
	root.add_child(portals)
	portals.owner = root

	_add_world_bounds(root, w * 16, h * 16)
	return {
		"root": root,
		"ground": ground,
		"decor": decor,
		"ysort": ysort,
		"spawns": spawns,
		"portals": portals,
	}


func _add_animated_prop(
	ysort: Node2D,
	root: Node2D,
	node_name: String,
	tex_path: String,
	frame_count: int,
	fps: float,
	tile_pos: Vector2,
	sprite_scale: Vector2 = Vector2.ONE,
	z_ord: int = 0,
	sprite_offset: Vector2 = Vector2.ZERO
) -> void:
	var tex := load(tex_path) as Texture2D
	if tex == null:
		return
	var anim := AnimatedSprite2D.new()
	anim.name = node_name
	anim.position = tile_pos * 16.0
	anim.scale = sprite_scale
	anim.z_index = z_ord
	anim.offset = sprite_offset
	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")
	sf.add_animation("default")
	sf.set_animation_speed("default", fps)
	sf.set_animation_loop("default", true)
	var fw := maxi(1, int(tex.get_width() / maxi(1, frame_count)))
	var fh := tex.get_height()
	for i in range(frame_count):
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(i * fw, 0, fw, fh)
		sf.add_frame("default", at)
	anim.sprite_frames = sf
	anim.autoplay = "default"
	ysort.add_child(anim)
	anim.owner = root


func _add_gatherable(
	ysort: Node2D,
	root: Node2D,
	node_name: String,
	g_node_id: String,
	g_kind: String,
	g_variant: String,
	g_reward: String,
	tile_pos: Vector2,
	g_amount: int = 1,
	g_cooldown: float = 40.0,
	g_story: String = "",
	g_prompt: String = "",
	g_scale: Vector2 = Vector2.ONE
) -> void:
	var g := GATHERABLE_SCENE.instantiate()
	g.name = node_name
	g.position = tile_pos * 16.0
	g.set("node_id", g_node_id)
	g.set("kind", g_kind)
	g.set("variant", g_variant)
	g.set("reward_item", g_reward)
	g.set("reward_amount", g_amount)
	g.set("cooldown_sec", g_cooldown)
	g.set("facility_story_id", g_story)
	g.set("prompt_title", g_prompt)
	g.set("custom_scale", g_scale)
	if g_kind == "tree":
		var pool: Array[String] = ["oak"]
		match g_variant:
			"cherry_tree", "tall_cherry":
				pool = ["cherry", "dogwood"]
			"oak_tree", "tall_oak":
				pool = ["oak", "birch", "willow", "apple", "poplar"]
			"tall_pine", "tree_spruce":
				pool = ["pine", "spruce", "tree_spruce"]
			"tall_cypress", "tree_sapling":
				pool = ["tree_sapling", "poplar"]
			"tall_broadleaf", "forest_oak":
				pool = ["forest_oak", "oak", "birch", "willow"]
			"tree_01":
				pool = ["tree_01"]
			"tree_02":
				pool = ["tree_02", "apple"]
		g.set("canopy_style", pool[absi(hash(g_node_id)) % pool.size()])
		g.set("canopy_height", 80.0 + float(absi(hash(g_node_id + "_h")) % 16))
	ysort.add_child(g)
	g.owner = root



func _add_tree_variant(ysort: Node2D, root: Node2D, node_name: String, t_node_id: String, variant: String, tile_pos: Vector2, prompt: String = "砍伐林木", reward_item: String = "wood", t_scale: Vector2 = Vector2.ZERO) -> void:
	var final_var := variant
	var final_scale := t_scale
	var final_amt := 3
	if variant == "tree_spruce":
		if t_node_id.ends_with("_2"):
			final_var = "tree_spruce"
			if final_scale == Vector2.ZERO:
				final_scale = Vector2(2.5, 2.5)
		else:
			final_var = "tall_pine"
			final_amt = 4
			if final_scale == Vector2.ZERO:
				final_scale = Vector2(0.55, 0.55)
	elif variant == "tree_sapling":
		if t_node_id == "yard_sapling_1":
			final_var = "tree_sapling"
			if final_scale == Vector2.ZERO:
				final_scale = Vector2(2.2, 2.2)
		else:
			final_var = "tall_cypress"
			if final_scale == Vector2.ZERO:
				final_scale = Vector2(0.56, 0.56)
	elif variant == "forest_oak":
		if t_node_id == "valley_forest_oak_1":
			final_var = "forest_oak"
			if final_scale == Vector2.ZERO:
				final_scale = Vector2(2.15, 2.15)
		else:
			final_var = "tall_broadleaf"
			final_amt = 4
			if final_scale == Vector2.ZERO:
				final_scale = Vector2(0.64, 0.64)
	elif variant == "tree_01":
		if final_scale == Vector2.ZERO:
			final_scale = Vector2(2.05, 2.05)
	elif variant == "tree_02":
		if final_scale == Vector2.ZERO:
			final_scale = Vector2(2.0, 2.0)
	elif final_scale == Vector2.ZERO:
		final_scale = Vector2(0.60, 0.60)
	_add_gatherable(ysort, root, node_name, t_node_id, "tree", final_var, reward_item, tile_pos, final_amt, 45.0, "", prompt, final_scale)

func _add_boulder(ysort: Node2D, root: Node2D, node_name: String, b_node_id: String, variant: String, tile_pos: Vector2, prompt: String = "砸碎乱石") -> void:
	_add_gatherable(ysort, root, node_name, b_node_id, "boulder", variant, "rock", tile_pos, 2, 45.0, "", prompt)


func _add_bramble(ysort: Node2D, root: Node2D, node_name: String, br_node_id: String, variant: String, reward_item: String, tile_pos: Vector2, prompt: String = "挥剑清理荆棘") -> void:
	_add_gatherable(ysort, root, node_name, br_node_id, "bramble", variant, reward_item, tile_pos, 1, 40.0, "", prompt)

func _add_sunnyside_actor(
	ysort: Node2D,
	root: Node2D,
	node_name: String,
	actor_id: String,
	story_id: String,
	prompt_name: String,
	tile_pos: Vector2,
	bang_flag: String = ""
) -> void:
	var npc := SUNNYSIDE_ACTOR_SCENE.instantiate()
	npc.name = node_name
	npc.position = tile_pos * 16.0
	npc.set("actor_id", actor_id)
	npc.set("story_id", story_id)
	npc.set("prompt_name", prompt_name)
	npc.set("flag_for_bang", bang_flag)
	ysort.add_child(npc)
	npc.owner = root


func _add_shipping_crate(ysort: Node2D, root: Node2D, node_name: String, tile_pos: Vector2) -> void:
	var crate := SHIPPING_CRATE_SCENE.instantiate()
	crate.name = node_name
	crate.position = tile_pos * 16.0
	ysort.add_child(crate)
	crate.owner = root


func _add_market_plot(ysort: Node2D, root: Node2D, plot_id: String, crop_id: String, tile_pos: Vector2) -> void:
	var plot := CROP_PLOT_SCENE.instantiate()
	plot.name = "MarketPlot" + crop_id.capitalize()
	plot.position = tile_pos * 16.0
	plot.set("plot_id", plot_id)
	plot.set("crop_id", crop_id)
	ysort.add_child(plot)
	plot.owner = root


func _add_simple_prop(
	ysort: Node2D,
	root: Node2D,
	node_name: String,
	tex_path: String,
	tile_pos: Vector2,
	sprite_offset: Vector2 = Vector2.ZERO,
	sprite_scale: Vector2 = Vector2.ONE,
	z_ord: int = 0
) -> void:
	var sp := Sprite2D.new()
	sp.name = node_name
	sp.position = tile_pos * 16.0
	sp.texture = load(tex_path)
	sp.offset = sprite_offset
	sp.scale = sprite_scale
	sp.z_index = z_ord
	ysort.add_child(sp)
	sp.owner = root

func _paint_dirt_rect(ground: TileMapLayer, x0: int, y0: int, x1: int, y1: int) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var t := T_DIRT_GRAVEL if (x + y * 3) % 7 == 0 else T_DIRT
			ground.set_cell(Vector2i(x, y), 0, t)


func _is_grass_cell(ground: TileMapLayer, pos: Vector2i) -> bool:
	var c := ground.get_cell_atlas_coords(pos)
	if c.y == 0 and c.x >= 0 and c.x <= 5:
		return true
	if c.y == 7 and c.x >= 4 and c.x <= 7:
		return true
	if c == T_STONE_PATH:
		return true
	return false


func _apply_dirt_edges(ground: TileMapLayer, w: int, h: int) -> void:
	var updates: Array[Dictionary] = []
	for y in range(h):
		for x in range(w):
			var pos := Vector2i(x, y)
			var c := ground.get_cell_atlas_coords(pos)
			if c != T_DIRT and c != T_DIRT_GRAVEL:
				continue
			var up_g := (y > 0) and _is_grass_cell(ground, Vector2i(x, y - 1))
			var dn_g := (y < h - 1) and _is_grass_cell(ground, Vector2i(x, y + 1))
			var lt_g := (x > 0) and _is_grass_cell(ground, Vector2i(x - 1, y))
			var rt_g := (x < w - 1) and _is_grass_cell(ground, Vector2i(x + 1, y))
			var nw_g := (x > 0 and y > 0) and _is_grass_cell(ground, Vector2i(x - 1, y - 1))
			var ne_g := (x < w - 1 and y > 0) and _is_grass_cell(ground, Vector2i(x + 1, y - 1))
			var sw_g := (x > 0 and y < h - 1) and _is_grass_cell(ground, Vector2i(x - 1, y + 1))
			var se_g := (x < w - 1 and y < h - 1) and _is_grass_cell(ground, Vector2i(x + 1, y + 1))

			if up_g and lt_g and not dn_g and not rt_g:
				updates.append({"pos": pos, "tile": T_DIRT_CORNER_NW})
			elif up_g and rt_g and not dn_g and not lt_g:
				updates.append({"pos": pos, "tile": T_DIRT_CORNER_NE})
			elif dn_g and lt_g and not up_g and not rt_g:
				updates.append({"pos": pos, "tile": T_DIRT_CORNER_SW})
			elif dn_g and rt_g and not up_g and not lt_g:
				updates.append({"pos": pos, "tile": T_DIRT_CORNER_SE})
			elif up_g and not dn_g and not lt_g and not rt_g:
				updates.append({"pos": pos, "tile": T_DIRT_TOP})
			elif dn_g and not up_g and not lt_g and not rt_g:
				updates.append({"pos": pos, "tile": T_DIRT_BOT})
			elif lt_g and not rt_g and not up_g and not dn_g:
				updates.append({"pos": pos, "tile": T_DIRT_LEFT})
			elif rt_g and not lt_g and not up_g and not dn_g:
				updates.append({"pos": pos, "tile": T_DIRT_RIGHT})
			elif not up_g and not dn_g and not lt_g and not rt_g:
				if nw_g and not ne_g and not sw_g and not se_g:
					updates.append({"pos": pos, "tile": T_DIRT_INNER_NW})
				elif ne_g and not nw_g and not sw_g and not se_g:
					updates.append({"pos": pos, "tile": T_DIRT_INNER_NE})
				elif sw_g and not nw_g and not ne_g and not se_g:
					updates.append({"pos": pos, "tile": T_DIRT_INNER_SW})
				elif se_g and not nw_g and not ne_g and not sw_g:
					updates.append({"pos": pos, "tile": T_DIRT_INNER_SE})
	for u in updates:
		ground.set_cell(u["pos"], 0, u["tile"])
func _separate_spawns_from_portals(root: Node) -> void:
	# A spawn that lands next to the portal it came from makes the return trip a
	# trap (walk 2 px east and you are bounced back). Keep 4 tiles of breathing room.
	const MIN_DIST := 64.0
	var spawns := root.get_node_or_null("Spawns")
	var portals := root.get_node_or_null("Portals")
	if spawns == null or portals == null:
		return
	for sp_node in spawns.get_children():
		if not (sp_node is Node2D):
			continue
		var sp := sp_node as Node2D
		for po_node in portals.get_children():
			if not (po_node is Node2D):
				continue
			var po := po_node as Node2D
			var delta := sp.position - po.position
			if delta.length() >= MIN_DIST:
				continue
			var dir := delta.normalized() if delta.length() > 0.01 else Vector2.DOWN
			if absf(dir.x) >= absf(dir.y):
				dir = Vector2(signf(dir.x), 0.0)
			else:
				dir = Vector2(0.0, signf(dir.y))
			sp.position = po.position + dir * MIN_DIST


func _add_terrain_art(root: Node) -> void:
	var path := "res://assets/maps/%s.png" % root.get("scene_id")
	if root.get("scene_id") == "starlight_hill":
		path = "res://assets/maps/starlight_hill_quality_v1.png"
	if not ResourceLoader.exists(path):
		return
	var art := TextureRect.new()
	art.name = "TerrainArt"
	art.texture = load(path)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.size = Vector2(root.get("map_width_tiles"), root.get("map_height_tiles")) * 16
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.z_index = -2
	root.add_child(art)
	root.move_child(art, 0)
	art.owner = root
	# Keep the authored cells active for physics, surface sounds and lamp positions.
	root.get_node("GroundLayer").hide()
	root.get_node("DecorLayer").hide()


func _sv(v: Vector2, ox: int, oy: int) -> Vector2:
	return v + Vector2(float(ox), float(oy))


func _svi(x: int, y: int, ox: int, oy: int) -> Vector2i:
	return Vector2i(x + ox, y + oy)


func _paint_dirt_rect_off(ground: TileMapLayer, x0: int, y0: int, x1: int, y1: int, ox: int, oy: int) -> void:
	_paint_dirt_rect(ground, x0 + ox, y0 + oy, x1 + ox, y1 + oy)


func _save_scene(root: Node, path: String) -> void:
	_separate_spawns_from_portals(root)
	_add_terrain_art(root)
	load("res://scripts/world/map_composition.gd").configure(root)
	var packed := PackedScene.new()
	var err := packed.pack(root)
	if err != OK:
		push_error("Failed to pack scene %s: err=%d" % [path, err])
		quit(1)
		return
	err = ResourceSaver.save(packed, path)
	if err != OK:
		push_error("Failed to save scene %s: err=%d" % [path, err])
		quit(1)
		return
	root.free()


func _build_station_path() -> void:
	var w := 96
	var h := 58
	var ox := 30
	var oy := 18
	var m := _create_base_map("station_path", w, h, true)
	var root: Node2D = m["root"]
	var ground: TileMapLayer = m["ground"]
	var decor: TileMapLayer = m["decor"]
	var ysort: Node2D = m["ysort"]

	# Stone station platform (core NW, shifted by ox, oy)
	for y in range(2, 7):
		for x in range(2, 13):
			ground.set_cell(_svi(x, y, ox, oy), 0, T_PLAT_EDGE if y == 6 else T_PLAT_STONE)

	# Core dirt paths + extended avenues to map edges
	_paint_dirt_rect_off(ground, 7, 7, 10, 12, ox, oy)
	_paint_dirt_rect(ground, 0, 11 + oy, w - 1, 12 + oy)
	_paint_dirt_rect(ground, 20 + ox, 0, 21 + ox, 10 + oy)
	_paint_dirt_rect_off(ground, 6, 9, 13, 10, ox, oy)
	# Outer scenic park trails (southern loop & NW woodland spur)
	_paint_dirt_rect(ground, 14, 44, 82, 45)
	_paint_dirt_rect(ground, 14, 31, 15, 43)
	_paint_dirt_rect(ground, 81, 31, 82, 43)
	_paint_dirt_rect(ground, 10, 14, 28, 15)
	_paint_dirt_rect(ground, 10, 16, 11, 28)
	_apply_dirt_edges(ground, w, h)
	ground.set_cell(_svi(8, 7, ox, oy), 0, T_STEP_ST)
	ground.set_cell(_svi(9, 7, ox, oy), 0, T_STEP_ST)
	# Lamps & crates on platform
	decor.set_cell(_svi(3, 6, ox, oy), 0, T_CRATE)
	decor.set_cell(_svi(12, 6, ox, oy), 0, T_LAMP_BASE)
	decor.set_cell(_svi(12, 5, ox, oy), 0, T_LAMP_HEAD)
	decor.set_cell(_svi(6, 7, ox, oy), 0, T_FLOWERPOT)
	decor.set_cell(_svi(2, 7, ox, oy), 0, T_FLOWERPOT)
	decor.set_cell(_svi(12, 7, ox, oy), 0, T_FLOWERPOT)

	# Decorative wildflower clusters & small bush pockets (core)
	for fx in [17, 18, 25, 26, 29]:
		decor.set_cell(_svi(fx, 15, ox, oy), 0, T_PINK_FLW)
	for fx in [17, 18, 30, 31]:
		decor.set_cell(_svi(fx, 7, ox, oy), 0, T_BLUE_FLW)
	for pos in [Vector2i(15, 1), Vector2i(16, 1), Vector2i(18, 1), Vector2i(23, 1),
			Vector2i(30, 1), Vector2i(31, 1), Vector2i(14, 20), Vector2i(15, 20),
			Vector2i(30, 20), Vector2i(31, 20)]:
		decor.set_cell(pos + Vector2i(ox, oy), 0, T_BUSH_TILE)
	for pos in [Vector2i(7, 13), Vector2i(15, 13), Vector2i(25, 13), Vector2i(31, 13),
			Vector2i(3, 10), Vector2i(15, 10), Vector2i(25, 10), Vector2i(31, 10)]:
		decor.set_cell(pos + Vector2i(ox, oy), 0, T_PINK_FLW if (pos.x + pos.y) % 2 == 0 else T_BLUE_FLW)
	for x in [2, 3, 4, 13, 15, 18, 23, 26, 29, 32, 34]:
		ground.set_cell(_svi(x, 10, ox, oy), 0, T_GRASS_TUFT)
		ground.set_cell(_svi(x, 13, ox, oy), 0, T_GRASS_TUFT)
	for pos in [Vector2i(17, 7), Vector2i(18, 7), Vector2i(24, 15), Vector2i(25, 15),
			Vector2i(29, 14), Vector2i(30, 14)]:
		decor.set_cell(pos + Vector2i(ox, oy), 0, T_PINK_FLW if (pos.x + pos.y) % 2 == 0 else T_BLUE_FLW)
	decor.set_cell(_svi(4, 10, ox, oy), 0, T_LAMP_BASE)
	decor.set_cell(_svi(4, 9, ox, oy), 0, T_LAMP_HEAD)
	decor.set_cell(_svi(27, 10, ox, oy), 0, T_LAMP_BASE)
	decor.set_cell(_svi(27, 9, ox, oy), 0, T_LAMP_HEAD)
	# Outer streetlamps & flower drifts
	for lx in [10, 22, 74, 86]:
		decor.set_cell(Vector2i(lx, 28), 0, T_LAMP_BASE)
		decor.set_cell(Vector2i(lx, 27), 0, T_LAMP_HEAD)
	for ly in [8, 16]:
		decor.set_cell(Vector2i(49, ly), 0, T_LAMP_BASE)
		decor.set_cell(Vector2i(49, ly - 1), 0, T_LAMP_HEAD)
	for pos in [Vector2i(8, 20), Vector2i(16, 12), Vector2i(22, 10), Vector2i(36, 8),
			Vector2i(62, 10), Vector2i(74, 14), Vector2i(84, 22), Vector2i(18, 36),
			Vector2i(32, 42), Vector2i(48, 42), Vector2i(62, 42), Vector2i(76, 36),
			Vector2i(24, 49), Vector2i(44, 51), Vector2i(68, 50), Vector2i(84, 48)]:
		decor.set_cell(pos, 0, T_PINK_FLW if (pos.x + pos.y) % 2 == 0 else T_BLUE_FLW)
	for pos in [Vector2i(6, 6), Vector2i(20, 6), Vector2i(38, 4), Vector2i(66, 5),
			Vector2i(88, 7), Vector2i(7, 52), Vector2i(34, 53), Vector2i(60, 53), Vector2i(89, 51)]:
		decor.set_cell(pos, 0, T_BUSH_TILE)

	# Core props (shifted by ox, oy)
	_add_prop_obstacle(ysort, root, "StationShelter", TEX_SHELTER, Vector2(120 + ox * 16, 76 + oy * 16), Vector2(0, -36), Vector2(52, 20), Vector2(0, -2), Vector2(0.5, 0.5))
	_add_cherry(ysort, root, 1, _sv(Vector2(16, 5), ox, oy))
	_add_cherry(ysort, root, 2, _sv(Vector2(26, 0), ox, oy))
	_add_oak(ysort, root, 1, _sv(Vector2(5, 16), ox, oy))
	_add_oak(ysort, root, 2, _sv(Vector2(22, 17), ox, oy))
	_add_oak(ysort, root, 3, _sv(Vector2(32, 17), ox, oy))
	_add_bush(ysort, root, 1, _sv(Vector2(14, 15), ox, oy))
	_add_bush(ysort, root, 2, _sv(Vector2(25, 8), ox, oy))

	_add_sign(ysort, root, "StationSign", _sv(Vector2(15.5, 10.0), ox, oy), "林间小站\n↓ 晴空微缩小镇 | 北行 ↑ 微风松林 | 东行 → 溪流花谷")

	var npc := COMPANION_SCENE.instantiate()
	npc.name = "CompanionNPC"
	npc.position = _sv(Vector2(11.5, 9.5), ox, oy) * 16.0
	npc.set("location_role", "station")
	npc.set("hide_when_met", true)
	ysort.add_child(npc)
	npc.owner = root

	_add_villager(ysort, root, "VillagerStationMaster", "station_master", _sv(Vector2(13.5, 8.5), ox, oy), Vector2(28, 0))
	_add_flower(ysort, root, "station_flower_1", _sv(Vector2(23.0, 9.0), ox, oy))

	var tex_bird := load("res://assets/sprites/animals/bird.png") as Texture2D
	_add_farm_animal(ysort, root, "AmbientBird_1", tex_bird, _sv(Vector2(19.0, 8.0), ox, oy), 18.0, 4, "", "", "小雀")
	_add_farm_animal(ysort, root, "AmbientBird_2", tex_bird, _sv(Vector2(27.0, 14.5), ox, oy), 18.0, 4, "", "", "小雀")
	_add_gatherable(ysort, root, "StationDigSpot", "station_dig_1", "dig", "", "iron_ore", _sv(Vector2(24.5, 16.0), ox, oy), 1, 40.0, "", "挖掘小站闪光点")
	_add_gatherable(ysort, root, "CommunityCenterChest", "station_community_center", "facility", "community_chest", "", _sv(Vector2(14.5, 13.2), ox, oy), 1, 0.0, "facility_community_center", "向社区中心捐赠收集包")
	_add_gatherable(ysort, root, "SpringFestivalStall", "station_festival_stall", "facility", "festival_stall", "", Vector2(66.0, 36.5), 1, 0.0, "facility_festival_stall", "春季花祭摊位", Vector2(0.85, 0.85))
	_add_gatherable(ysort, root, "MinecartStation", "station_minecart", "facility", "minecart", "", _sv(Vector2(20.5, 9.5), ox, oy), 1, 0.0, "facility_minecart", "乘坐山谷矿车快线")
	_add_tree_variant(ysort, root, "StationSpruce_1", "station_spruce_1", "tree_spruce", _sv(Vector2(3.0, 14.5), ox, oy), "砍伐云杉松")
	_add_tree_variant(ysort, root, "StationSpruce_2", "station_spruce_2", "tree_spruce", _sv(Vector2(18.0, 4.5), ox, oy), "砍伐云杉松")
	_add_tree_variant(ysort, root, "StationSapling_1", "station_sapling_1", "tree_sapling", _sv(Vector2(24.5, 1.5), ox, oy), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "StationTree_1", "station_tree_1", "tree_01", _sv(Vector2(26.5, 17.5), ox, oy), "砍伐阔叶林木")
	_add_tree_variant(ysort, root, "StationTree_2", "station_tree_2", "tree_02", _sv(Vector2(43.5, 8.5), ox, oy), "砍伐果木树", "apple_berry")
	_add_boulder(ysort, root, "StationBoulder_1", "station_boulder_1", "rubble_stone", _sv(Vector2(15.5, 14.5), ox, oy), "砸碎路旁碎石")
	_add_boulder(ysort, root, "StationBoulder_2", "station_boulder_2", "boulder_med", _sv(Vector2(23.0, 3.5), ox, oy), "砸碎灰岩巨石")
	_add_boulder(ysort, root, "StationBoulder_3", "station_boulder_3", "iron_rubble", _sv(Vector2(30.0, 14.5), ox, oy), "砸碎含铁碎石")
	_add_bramble(ysort, root, "StationBramble_1", "station_bramble_1", "bramble_bush", "wildflower", _sv(Vector2(6.0, 18.0), ox, oy), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "StationBramble_2", "station_bramble_2", "round_shrub", "apple_berry", _sv(Vector2(29.5, 9.5), ox, oy), "挥剑修剪灌木丛")

	# Outer expanded grove, boulders, brambles, flowers, lanterns, benches & birds
	var ext_oaks := [Vector2(8, 8), Vector2(20, 8), Vector2(40, 8), Vector2(68, 9), Vector2(84, 12), Vector2(8, 40), Vector2(24, 50), Vector2(74, 50)]
	for i in range(ext_oaks.size()):
		_add_oak(ysort, root, 4 + i, ext_oaks[i])
	var ext_cherries := [Vector2(16, 20), Vector2(36, 12), Vector2(60, 12), Vector2(80, 20), Vector2(34, 48), Vector2(56, 48)]
	for i in range(ext_cherries.size()):
		_add_cherry(ysort, root, 3 + i, ext_cherries[i])
	_add_tree_variant(ysort, root, "StationSpruce_3", "station_spruce_3", "tree_spruce", Vector2(14.5, 22), "砍伐云杉松")
	_add_tree_variant(ysort, root, "StationSpruce_4", "station_spruce_4", "tree_spruce", Vector2(72, 22), "砍伐云杉松")
	_add_tree_variant(ysort, root, "StationSapling_2", "station_sapling_2", "tree_sapling", Vector2(18, 36), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "StationSapling_3", "station_sapling_3", "tree_sapling", Vector2(86, 38), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "StationTree_3", "station_tree_3", "tree_01", Vector2(46, 51), "砍伐阔叶林木")
	_add_tree_variant(ysort, root, "StationTree_4", "station_tree_4", "tree_02", Vector2(76, 8), "砍伐果木树", "apple_berry")
	_add_boulder(ysort, root, "StationBoulder_4", "station_boulder_4", "boulder_med", Vector2(12, 10), "砸碎林外巨石")
	_add_boulder(ysort, root, "StationBoulder_5", "station_boulder_5", "iron_rubble", Vector2(32, 6), "砸碎含铁碎石")
	_add_boulder(ysort, root, "StationBoulder_6", "station_boulder_6", "rubble_stone", Vector2(64, 7), "砸碎路旁碎石")
	_add_boulder(ysort, root, "StationBoulder_7", "station_boulder_7", "iron_boulder", Vector2(88, 17), "砸碎含铁巨石")
	_add_boulder(ysort, root, "StationBoulder_8", "station_boulder_8", "boulder_med", Vector2(10, 48), "砸碎南坡巨石")
	_add_boulder(ysort, root, "StationBoulder_9", "station_boulder_9", "rubble_stone", Vector2(34, 41), "砸碎小径碎石")
	_add_boulder(ysort, root, "StationBoulder_10", "station_boulder_10", "iron_rubble", Vector2(66, 49), "砸碎含铁碎石")
	_add_boulder(ysort, root, "StationBoulder_11", "station_boulder_11", "boulder_med", Vector2(88, 46), "砸碎东角巨石")
	_add_bramble(ysort, root, "StationBramble_3", "station_bramble_3", "bramble_bush", "wildflower", Vector2(14, 24), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "StationBramble_4", "station_bramble_4", "round_shrub", "apple_berry", Vector2(43, 14), "挥剑修剪灌木丛")
	_add_bramble(ysort, root, "StationBramble_5", "station_bramble_5", "bramble_bush", "wildflower", Vector2(78, 16), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "StationBramble_6", "station_bramble_6", "round_shrub", "apple_berry", Vector2(22, 40), "挥剑修剪灌木丛")
	_add_bramble(ysort, root, "StationBramble_7", "station_bramble_7", "bramble_bush", "wildflower", Vector2(54, 41), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "StationBramble_8", "station_bramble_8", "round_shrub", "apple_berry", Vector2(76, 42), "挥剑修剪灌木丛")
	_add_gatherable(ysort, root, "StationDigSpot_2", "station_dig_2", "dig", "", "iron_ore", Vector2(19.0, 12.0), 1, 40.0, "", "挖掘北林闪光点")
	_add_gatherable(ysort, root, "StationDigSpot_3", "station_dig_3", "dig", "", "rock", Vector2(75.0, 20.0), 1, 40.0, "", "挖掘东坪闪光点")
	_add_gatherable(ysort, root, "StationDigSpot_4", "station_dig_4", "dig", "", "gold_ore", Vector2(48.0, 48.0), 1, 40.0, "", "挖掘南园闪光点")
	_add_flower(ysort, root, "station_flower_2", Vector2(18.0, 18.0))
	_add_flower(ysort, root, "station_flower_3", Vector2(64.0, 16.0))
	_add_flower(ysort, root, "station_flower_4", Vector2(28.0, 42.0))
	_add_flower(ysort, root, "station_flower_5", Vector2(68.0, 42.0))
	_add_stone_lantern(ysort, root, 1, Vector2(16.5, 43.0))
	_add_stone_lantern(ysort, root, 2, Vector2(79.5, 43.0))
	_add_stone_lantern(ysort, root, 3, Vector2(26.5, 13.0))
	_add_stone_lantern(ysort, root, 4, Vector2(48.5, 22.0))
	_add_scenic_bench(ysort, root, "StationParkBench_1", Vector2(46.0, 43.2), "bench_woods_glade")
	_add_scenic_bench(ysort, root, "StationParkBench_2", Vector2(20.0, 13.2), "bench_woods_glade")
	_add_farm_animal(ysort, root, "AmbientBird_3", tex_bird, Vector2(24.0, 20.0), 18.0, 4, "", "", "小雀")
	_add_farm_animal(ysort, root, "AmbientBird_4", tex_bird, Vector2(70.0, 38.0), 18.0, 4, "", "", "小雀")

	# Coordinated station architecture: NW station master house, east cargo depot, south park plaza
	_add_fence_rect(decor, 17, 17, 27, 25, 20, 23, "south")
	_add_deco_cottage(ysort, root, "CottageStationMaster", Vector2(21.5, 20.5))
	_add_deco_well(ysort, root, "DecoWell_Stn", Vector2(25.2, 23.0))
	_add_stone_pad(ground, 57, 20, 69, 25)
	_add_deco_shelter(ysort, root, "StationShelter_Depot", Vector2(63.0, 23.0))
	_add_deco_bin(ysort, root, "ProduceBin_Stn1", Vector2(59.0, 23.5))
	_add_deco_bin(ysort, root, "ProduceBin_Stn2", Vector2(63.0, 26.625))
	_add_deco_stall(ysort, root, "MarketStall_Stn", Vector2(67.0, 23.5))
	_add_stone_pad(ground, 38, 34, 58, 40)
	_add_pavilion(ysort, root, "WoodPavilion_Park", Vector2(48.0, 37.2))
	_add_deco_statue(ysort, root, "HeroStatue_Park", Vector2(41.5, 37.2))
	_add_deco_stall(ysort, root, "MarketStall_Park", Vector2(54.5, 37.5))

	_add_spawn(m["spawns"], root, "DefaultSpawn", _sv(Vector2(8.0, 9.5), ox, oy) * 16.0)
	_add_spawn(m["spawns"], root, "FromCity", Vector2(816, 856))
	_add_spawn(m["spawns"], root, "FromValley", Vector2(91.5 * 16.0, 30.0 * 16.0))
	_add_spawn(m["spawns"], root, "FromWoods", Vector2(51.0 * 16.0, 4.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromMinecart", _sv(Vector2(20.5, 11.0), ox, oy) * 16.0)
	_add_portal(m["portals"], root, "ToTinyCity", Vector2(816, 920), "tiny_city", "FromStation", Vector2(56, 16))
	_add_portal(m["portals"], root, "ToStreamValley", Vector2(95.5 * 16.0, 30.0 * 16.0), "stream_valley", "FromStation")
	_add_portal(m["portals"], root, "ToWhisperingWoods", Vector2(51.0 * 16.0, 0.5 * 16.0), "whispering_woods", "FromStation", Vector2(56, 16))
	var horse = load("res://scripts/entities/station_horse.gd").new()
	horse.name = "WindowHorse"
	horse.position = Vector2(571, 354)
	horse.z_index = 1
	ysort.add_child(horse)
	horse.owner = root
	_add_valley_stop(ysort, root, "MealSlip", Vector2(476, 404))
	_add_valley_stop(ysort, root, "DepotShelf", Vector2(977, 400))
	_save_scene(root, "res://scenes/world/station_path.tscn")


func _build_stream_valley() -> void:
	var w := 106
	var h := 64
	var ox := 33
	var oy := 20
	var m := _create_base_map("stream_valley", w, h, false)
	var root: Node2D = m["root"]
	var ground: TileMapLayer = m["ground"]
	var decor: TileMapLayer = m["decor"]
	var ysort: Node2D = m["ysort"]

	# Extended West-East road + South waterside trail + outer riverbank loops
	_paint_dirt_rect(ground, 0, 11 + oy, w - 1, 12 + oy)
	_paint_dirt_rect(ground, 15 + ox, 13 + oy, 16 + ox, h - 1)
	_paint_dirt_rect(ground, 14, 12, 49, 13)
	_paint_dirt_rect(ground, 14, 51, 49, 52)
	_paint_dirt_rect(ground, 14, 14, 15, 50)
	_paint_dirt_rect(ground, 55, 12, 90, 13)
	_paint_dirt_rect(ground, 55, 51, 90, 52)
	_paint_dirt_rect(ground, 89, 14, 90, 50)
	_apply_dirt_edges(ground, w, h)

	# Stream running north-south at x = 51..53, banks at 50 and 54 (full height)
	for y in range(h):
		if y == 31 or y == 32 or y == 12 or y == 13 or y == 51 or y == 52:
			for x in range(50, 55):
				ground.set_cell(Vector2i(x, y), 0, T_BRIDGE)
		else:
			ground.set_cell(Vector2i(50, y), 0, T_BANK_LEFT)
			ground.set_cell(Vector2i(51, y), 0, T_WATER)
			ground.set_cell(Vector2i(52, y), 0, T_WATER)
			ground.set_cell(Vector2i(53, y), 0, T_WATER)
			ground.set_cell(Vector2i(54, y), 0, T_BANK_RIGHT)

	# Bridge railings for central and outer footbridges
	for by in [30, 33, 11, 14, 50, 53]:
		var is_top: bool = by in [30, 11, 50]
		for x in range(50, 55):
			decor.set_cell(Vector2i(x, by), 0, T_RAIL_TOP if is_top else T_RAIL_BOT)

	# Core flower meadows & wheat
	for pos in [Vector2i(25, 6), Vector2i(27, 7), Vector2i(28, 9), Vector2i(30, 14), Vector2i(32, 16), Vector2i(24, 17)]:
		decor.set_cell(pos + Vector2i(ox, oy), 0, T_PINK_FLW if (pos.x + pos.y) % 2 == 0 else T_BLUE_FLW)
	for pos in [Vector2i(6, 6), Vector2i(9, 16), Vector2i(12, 18), Vector2i(35, 7)]:
		decor.set_cell(pos + Vector2i(ox, oy), 0, T_WHEAT)
	# Outer wildflower meadows & wheat
	for pos in [Vector2i(20, 18), Vector2i(26, 22), Vector2i(62, 10), Vector2i(74, 18),
			Vector2i(82, 24), Vector2i(22, 42), Vector2i(34, 46), Vector2i(66, 44),
			Vector2i(78, 48), Vector2i(96, 22), Vector2i(96, 44)]:
		decor.set_cell(pos, 0, T_PINK_FLW if (pos.x + pos.y) % 2 == 0 else T_BLUE_FLW)
	for pos in [Vector2i(8, 22), Vector2i(10, 42), Vector2i(95, 16), Vector2i(94, 46)]:
		decor.set_cell(pos, 0, T_WHEAT)

	# Core props (shifted)
	_add_oak(ysort, root, 1, _sv(Vector2(6, 5), ox, oy))
	_add_oak(ysort, root, 2, _sv(Vector2(13, 18), ox, oy))
	_add_cherry(ysort, root, 1, _sv(Vector2(28, 5), ox, oy))
	_add_cherry(ysort, root, 2, _sv(Vector2(34, 19), ox, oy))
	_add_bush(ysort, root, 1, _sv(Vector2(10, 8), ox, oy))
	_add_bush(ysort, root, 2, _sv(Vector2(25, 19), ox, oy))

	_add_sign(ysort, root, "ValleySign", _sv(Vector2(15.0, 10.0), ox, oy), "溪流花谷\n← 林间小站 | 南下 ↓ 镜湖浅滩 | 东行 → 村口老树与院门")

	_add_flower(ysort, root, "valley_flower_1", _sv(Vector2(26.5, 7.5), ox, oy))
	_add_flower(ysort, root, "valley_flower_2", _sv(Vector2(31.5, 15.5), ox, oy))
	_add_flower(ysort, root, "valley_flower_3", _sv(Vector2(24.5, 18.0), ox, oy))

	_add_villager(ysort, root, "VillagerPainter", "painter", Vector2(748, 433) / 16.0, Vector2(0, 22))
	_add_villager(ysort, root, "VillagerFlorist", "florist", _sv(Vector2(29.5, 10.0), ox, oy), Vector2(26, 0))
	_add_sunnyside_actor(
		ysort, root, "AnglerNPC", "angler", "npc_angler_hub", "和钓客柳叔聊聊",
		_sv(Vector2(16.2, 9.2), ox, oy), "met_angler"
	)
	_add_gatherable(ysort, root, "ValleyFishSpot", "valley_fish_1", "fish_spot", "", "fish", Vector2(803, 608) / 16.0, 1, 12.0, "", "在溪边抛竿垂钓")
	_add_gatherable(ysort, root, "ValleyBerryBush", "valley_berry_1", "forage", "apple_bush", "apple_berry", _sv(Vector2(23.5, 6.5), ox, oy), 1, 35.0, "", "采摘果香红莓", Vector2(0.8, 0.8))
	_add_tree_variant(ysort, root, "ValleySpruce_1", "valley_spruce_1", "tree_spruce", _sv(Vector2(4.0, 16.0), ox, oy), "砍伐云杉松")
	_add_tree_variant(ysort, root, "ValleySpruce_2", "valley_spruce_2", "tree_spruce", _sv(Vector2(24.0, 4.5), ox, oy), "砍伐云杉松")
	_add_tree_variant(ysort, root, "ValleyForestOak_1", "valley_forest_oak_1", "forest_oak", _sv(Vector2(8.5, 19.5), ox, oy), "砍伐深林橡树")
	_add_tree_variant(ysort, root, "ValleySapling_1", "valley_sapling_1", "tree_sapling", _sv(Vector2(35.5, 6.0), ox, oy), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "ValleyTree_1", "valley_tree_1", "tree_01", _sv(Vector2(37.0, 16.5), ox, oy), "砍伐阔叶林木")
	_add_tree_variant(ysort, root, "ValleyTree_2", "valley_tree_2", "tree_02", _sv(Vector2(9.5, 5.5), ox, oy), "砍伐果木树", "apple_berry")
	_add_boulder(ysort, root, "ValleyBoulder_1", "valley_boulder_1", "rubble_stone", _sv(Vector2(14.0, 14.5), ox, oy), "砸碎溪畔碎石")
	_add_boulder(ysort, root, "ValleyBoulder_2", "valley_boulder_2", "boulder_med", _sv(Vector2(7.0, 14.5), ox, oy), "砸碎灰岩巨石")
	_add_boulder(ysort, root, "ValleyBoulder_3", "valley_boulder_3", "iron_rubble", _sv(Vector2(23.0, 15.5), ox, oy), "砸碎含铁碎石")
	_add_boulder(ysort, root, "ValleyBoulder_4", "valley_boulder_4", "boulder_med", _sv(Vector2(33.0, 8.5), ox, oy), "砸碎路旁巨石")
	_add_bramble(ysort, root, "ValleyBramble_1", "valley_bramble_1", "bramble_bush", "wildflower", _sv(Vector2(5.5, 8.5), ox, oy), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "ValleyBramble_2", "valley_bramble_2", "round_shrub", "apple_berry", _sv(Vector2(28.0, 18.5), ox, oy), "挥剑修剪灌木丛")
	var tex_bird_v := load("res://assets/sprites/animals/bird.png") as Texture2D
	_add_farm_animal(ysort, root, "AmbientBird_1", tex_bird_v, _sv(Vector2(12.0, 6.5), ox, oy), 18.0, 4, "", "", "小雀")
	_add_farm_animal(ysort, root, "AmbientBird_2", tex_bird_v, _sv(Vector2(31.0, 17.0), ox, oy), 18.0, 4, "", "", "小雀")

	# Outer expanded valley content
	var ext_oaks_v := [Vector2(8, 8), Vector2(26, 7), Vector2(40, 8), Vector2(68, 7), Vector2(96, 9), Vector2(9, 56), Vector2(30, 58), Vector2(76, 58), Vector2(97, 55)]
	for i in range(ext_oaks_v.size()):
		_add_oak(ysort, root, 3 + i, ext_oaks_v[i])
	var ext_cherries_v := [Vector2(22, 18), Vector2(38, 22), Vector2(63.5, 19), Vector2(82, 16), Vector2(24, 46), Vector2(81, 47), Vector2(84, 56)]
	for i in range(ext_cherries_v.size()):
		_add_cherry(ysort, root, 3 + i, ext_cherries_v[i])
	_add_tree_variant(ysort, root, "ValleySpruce_3", "valley_spruce_3", "tree_spruce", Vector2(20, 26), "砍伐云杉松")
	_add_tree_variant(ysort, root, "ValleySpruce_4", "valley_spruce_4", "tree_spruce", Vector2(83.5, 25), "砍伐云杉松")
	_add_tree_variant(ysort, root, "ValleySapling_2", "valley_sapling_2", "tree_sapling", Vector2(20, 38), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "ValleySapling_3", "valley_sapling_3", "tree_sapling", Vector2(84, 38), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "ValleyTree_3", "valley_tree_3", "tree_01", Vector2(42, 57), "砍伐阔叶林木")
	_add_tree_variant(ysort, root, "ValleyTree_4", "valley_tree_4", "tree_02", Vector2(62, 57), "砍伐果木树", "apple_berry")
	_add_tree_variant(ysort, root, "ValleyForestOak_2", "valley_forest_oak_2", "forest_oak", Vector2(96, 26), "砍伐深林橡树")
	_add_tree_variant(ysort, root, "ValleyForestOak_3", "valley_forest_oak_3", "forest_oak", Vector2(96, 40), "砍伐深林橡树")
	_add_gatherable(ysort, root, "ValleyFishSpot_2", "valley_fish_2", "fish_spot", "", "fish", Vector2(50.5, 16.5), 1, 12.0, "", "在北桥溪畔垂钓")
	_add_gatherable(ysort, root, "ValleyFishSpot_3", "valley_fish_3", "fish_spot", "", "fish", Vector2(54.5, 45.5), 1, 12.0, "", "在南湾东岸垂钓")
	_add_gatherable(ysort, root, "ValleyFishSpot_4", "valley_fish_4", "fish_spot", "", "fish", Vector2(54.5, 19.5), 1, 12.0, "", "在北溪东岸垂钓")
	_add_gatherable(ysort, root, "ValleyBerryBush_2", "valley_berry_2", "forage", "apple_bush", "apple_berry", Vector2(36.0, 16.5), 1, 35.0, "", "采摘果香红莓", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "ValleyBerryBush_3", "valley_berry_3", "forage", "apple_bush", "apple_berry", Vector2(76.0, 22.0), 1, 35.0, "", "采摘果香红莓", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "ValleyBerryBush_4", "valley_berry_4", "forage", "apple_bush", "apple_berry", Vector2(30.0, 48.0), 1, 35.0, "", "采摘果香红莓", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "ValleyDigSpot_1", "valley_dig_1", "dig", "", "iron_ore", Vector2(26.0, 20.0), 1, 40.0, "", "挖掘西谷闪光点")
	_add_gatherable(ysort, root, "ValleyDigSpot_2", "valley_dig_2", "dig", "", "gold_ore", Vector2(78.0, 46.0), 1, 40.0, "", "挖掘花甸闪光点")
	_add_boulder(ysort, root, "ValleyBoulder_5", "valley_boulder_5", "boulder_med", Vector2(18, 9), "砸碎灰岩巨石")
	_add_boulder(ysort, root, "ValleyBoulder_6", "valley_boulder_6", "iron_rubble", Vector2(44, 7), "砸碎含铁碎石")
	_add_boulder(ysort, root, "ValleyBoulder_7", "valley_boulder_7", "rubble_stone", Vector2(64, 17), "砸碎溪畔碎石")
	_add_boulder(ysort, root, "ValleyBoulder_8", "valley_boulder_8", "iron_boulder", Vector2(96, 15), "砸碎含铁巨石")
	_add_boulder(ysort, root, "ValleyBoulder_9", "valley_boulder_9", "boulder_med", Vector2(10, 38), "砸碎西坡巨石")
	_add_boulder(ysort, root, "ValleyBoulder_10", "valley_boulder_10", "rubble_stone", Vector2(36, 56), "砸碎南岸碎石")
	_add_boulder(ysort, root, "ValleyBoulder_11", "valley_boulder_11", "iron_rubble", Vector2(68, 48), "砸碎含铁碎石")
	_add_boulder(ysort, root, "ValleyBoulder_12", "valley_boulder_12", "boulder_med", Vector2(94, 49), "砸碎东角巨石")
	_add_bramble(ysort, root, "ValleyBramble_3", "valley_bramble_3", "bramble_bush", "wildflower", Vector2(28, 16), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "ValleyBramble_4", "valley_bramble_4", "round_shrub", "apple_berry", Vector2(64, 22), "挥剑修剪灌木丛")
	_add_bramble(ysort, root, "ValleyBramble_5", "valley_bramble_5", "bramble_bush", "wildflower", Vector2(24, 38), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "ValleyBramble_6", "valley_bramble_6", "round_shrub", "apple_berry", Vector2(82, 42), "挥剑修剪灌木丛")
	_add_flower(ysort, root, "valley_flower_4", Vector2(22.0, 22.0))
	_add_flower(ysort, root, "valley_flower_5", Vector2(74.0, 16.0))
	_add_flower(ysort, root, "valley_flower_6", Vector2(32.0, 44.0))
	_add_flower(ysort, root, "valley_flower_7", Vector2(74.0, 44.0))
	_add_stone_lantern(ysort, root, 1, Vector2(48.5, 11.0))
	_add_stone_lantern(ysort, root, 2, Vector2(56.5, 11.0))
	_add_stone_lantern(ysort, root, 3, Vector2(48.5, 50.0))
	_add_stone_lantern(ysort, root, 4, Vector2(56.5, 50.0))
	_add_scenic_bench(ysort, root, "ValleyBench_1", Vector2(42.0, 10.2), "bench_mirror_lake")
	_add_scenic_bench(ysort, root, "ValleyBench_2", Vector2(64.0, 49.2), "bench_mirror_lake")
	_add_farm_animal(ysort, root, "AmbientBird_3", tex_bird_v, Vector2(24.0, 16.0), 18.0, 4, "", "", "小雀")
	_add_farm_animal(ysort, root, "AmbientBird_4", tex_bird_v, Vector2(78.0, 20.0), 18.0, 4, "", "", "小雀")

	# Coordinated riverside architecture: NW angler cabin, NE florist cottage, SW/SE bridge pavilions
	_add_fence_rect(decor, 20, 17, 35, 25, 27, 30, "south")
	_add_sheet4_building(ysort, root, "CabinAngler", 2, Vector2(28.5, 19.8))
	_add_deco_well(ysort, root, "DecoWell_ValW", Vector2(33.5, 21.8))
	_add_deco_campfire(ysort, root, "Campfire_ValW", Vector2(24.0, 23.0))
	_add_stone_pad(ground, 28, 42, 38, 48)
	_add_pavilion(ysort, root, "WoodPavilion_ValSW", Vector2(33.0, 45.0))
	_add_fence_rect(decor, 67, 17, 81, 25, 73, 76, "south")
	_add_deco_cottage(ysort, root, "CottageFlorist", Vector2(72.0, 20.5))
	_add_deco_stall(ysort, root, "MarketStall_Florist", Vector2(78.5, 22.5))
	_add_deco_bin(ysort, root, "ProduceBin_Val", Vector2(73.5, 23.875))
	_add_stone_pad(ground, 68, 42, 78, 48)
	_add_pavilion(ysort, root, "WoodPavilion_ValSE", Vector2(73.0, 45.0))

	_add_spawn(m["spawns"], root, "DefaultSpawn", _sv(Vector2(4.0, 12.0), ox, oy) * 16.0)
	_add_spawn(m["spawns"], root, "FromMarket", Vector2(1624, 512))
	_add_spawn(m["spawns"], root, "FromStation", Vector2(4.5 * 16.0, 32.0 * 16.0))
	_add_spawn(m["spawns"], root, "FromYard", Vector2(101.5 * 16.0, 32.0 * 16.0))
	_add_spawn(m["spawns"], root, "FromLake", Vector2(48.5 * 16.0, 59.5 * 16.0))
	_add_portal(m["portals"], root, "ToStationPath", Vector2(0.5 * 16.0, 32.0 * 16.0), "station_path", "FromValley")
	_add_portal(m["portals"], root, "ToWindmillMarket", Vector2(1688, 512), "windmill_market", "FromValley", Vector2(16, 56))
	_add_portal(m["portals"], root, "ToMirrorLake", Vector2(48.5 * 16.0, 63.5 * 16.0), "mirror_lake", "FromValley", Vector2(56, 16))
	_add_valley_stop(ysort, root, "WaterMark", Vector2(825, 432))
	_save_scene(root, "res://scenes/world/stream_valley.tscn")


func _build_cottage_yard() -> void:
	var w := 148
	var h := 80
	var ox := 46
	var oy := 25
	var m := _create_base_map("cottage_yard", w, h, false)
	var root: Node2D = m["root"]
	var ground: TileMapLayer = m["ground"]
	var decor: TileMapLayer = m["decor"]
	var ysort: Node2D = m["ysort"]

	# Extended main roads + estate loop trails
	_paint_dirt_rect(ground, 0, 11 + oy, w - 1, 12 + oy)
	_paint_dirt_rect_off(ground, 19, 9, 21, 12, ox, oy)
	_paint_dirt_rect(ground, 24 + ox, 0, 25 + ox, 11 + oy)
	_paint_dirt_rect(ground, 21 + ox, 13 + oy, 22 + ox, h - 1)
	_paint_dirt_rect_off(ground, 18, 9, 22, 10, ox, oy)
	# NE orchard loop, NW grove trail, SW garden trail, SE pasture lane
	_paint_dirt_rect(ground, 96, 16, 134, 17)
	_paint_dirt_rect(ground, 96, 18, 97, 35)
	_paint_dirt_rect(ground, 133, 18, 134, 35)
	_paint_dirt_rect(ground, 14, 14, 44, 15)
	_paint_dirt_rect(ground, 14, 16, 15, 35)
	_paint_dirt_rect(ground, 16, 54, 66, 55)
	_paint_dirt_rect(ground, 16, 38, 17, 53)
	_paint_dirt_rect(ground, 70, 56, 132, 57)
	_paint_dirt_rect(ground, 130, 38, 131, 55)
	_apply_dirt_edges(ground, w, h)
	ground.set_cell(_svi(20, 8, ox, oy), 0, T_PLAT_STONE)
	ground.set_cell(_svi(21, 8, ox, oy), 0, T_PLAT_STONE)
	# Tilled flowerbeds in front of yard (shifted)
	for x in range(14, 18):
		ground.set_cell(_svi(x, 8, ox, oy), 0, T_SOIL)
		decor.set_cell(_svi(x, 8, ox, oy), 0, T_PINK_FLW if x % 2 == 0 else T_BLUE_FLW)

	# Cozy north fence and side rails (shifted)
	for x in range(12, 30):
		if x != 24 and x != 25:
			decor.set_cell(_svi(x, 4, ox, oy), 0, T_FENCE_H)
	decor.set_cell(_svi(11, 4, ox, oy), 0, T_FENCE_CORNER_NW)
	decor.set_cell(_svi(30, 4, ox, oy), 0, T_FENCE_CORNER_NE)
	decor.set_cell(_svi(23, 4, ox, oy), 0, T_FENCE_POST)
	decor.set_cell(_svi(26, 4, ox, oy), 0, T_FENCE_POST)
	for x in range(12, 30):
		if x == 21 or x == 22:
			continue
		decor.set_cell(_svi(x, 18, ox, oy), 0, T_PINK_FLW if x % 2 == 0 else T_BLUE_FLW)
	for y in range(5, 17):
		if y != 11 and y != 12:
			decor.set_cell(_svi(30, y, ox, oy), 0, T_FENCE_V)
			decor.set_cell(_svi(11, y, ox, oy), 0, T_FENCE_V)
	decor.set_cell(_svi(11, 17, ox, oy), 0, T_FENCE_END_S)
	decor.set_cell(_svi(30, 17, ox, oy), 0, T_FENCE_END_S)
	decor.set_cell(_svi(11, 10, ox, oy), 0, T_FENCE_POST)
	decor.set_cell(_svi(11, 13, ox, oy), 0, T_FENCE_POST)
	decor.set_cell(_svi(30, 10, ox, oy), 0, T_FENCE_POST)
	decor.set_cell(_svi(30, 13, ox, oy), 0, T_FENCE_POST)
	decor.set_cell(_svi(18, 9, ox, oy), 0, T_MAILBOX)
	decor.set_cell(_svi(22, 9, ox, oy), 0, T_FLOWERPOT)
	decor.set_cell(_svi(12, 9, ox, oy), 0, T_PINK_FLW)
	decor.set_cell(_svi(13, 9, ox, oy), 0, T_BLUE_FLW)
	decor.set_cell(_svi(27, 8, ox, oy), 0, T_BLUE_FLW)
	decor.set_cell(_svi(28, 8, ox, oy), 0, T_PINK_FLW)
	decor.set_cell(_svi(19, 8, ox, oy), 0, T_FLOWERPOT)
	decor.set_cell(_svi(22, 8, ox, oy), 0, T_FLOWERPOT)
	decor.set_cell(_svi(10, 10, ox, oy), 0, T_LAMP_BASE)
	decor.set_cell(_svi(10, 9, ox, oy), 0, T_LAMP_HEAD)
	decor.set_cell(_svi(29, 14, ox, oy), 0, T_LAMP_BASE)
	decor.set_cell(_svi(29, 13, ox, oy), 0, T_LAMP_HEAD)
	for x in [3, 6, 9, 12, 16, 23, 27, 31, 34, 38, 41]:
		ground.set_cell(_svi(x, 10, ox, oy), 0, T_GRASS_TUFT)
		ground.set_cell(_svi(x, 13, ox, oy), 0, T_GRASS_TUFT)
	for pos in [Vector2i(8, 10), Vector2i(15, 10), Vector2i(27, 10), Vector2i(39, 10),
			Vector2i(8, 13), Vector2i(15, 13), Vector2i(27, 13), Vector2i(39, 13)]:
		decor.set_cell(pos + Vector2i(ox, oy), 0, T_PINK_FLW if (pos.x + pos.y) % 2 == 0 else T_BLUE_FLW)
	for pos in [Vector2i(0, 10), Vector2i(0, 13), Vector2i(43, 10), Vector2i(43, 13),
			Vector2i(5, 5), Vector2i(28, 2), Vector2i(33, 20), Vector2i(8, 20)]:
		ground.set_cell(pos + Vector2i(ox, oy), 0, T_GRASS_WHITE_FLW)

	# Four-seasons farmstead enclosure (shifted)
	for x in range(31, 44):
		decor.set_cell(_svi(x, 7, ox, oy), 0, T_FENCE_H)
		decor.set_cell(_svi(x, 19, ox, oy), 0, T_FENCE_H)
	for y in range(7, 20):
		if y == 11 or y == 12:
			continue
		decor.set_cell(_svi(43, y, ox, oy), 0, T_FENCE_V)
	decor.set_cell(_svi(43, 10, ox, oy), 0, T_FENCE_POST)
	decor.set_cell(_svi(43, 13, ox, oy), 0, T_FENCE_POST)
	for x in range(33, 43):
		if x != 37 and x != 38:
			decor.set_cell(_svi(x, 14, ox, oy), 0, T_FENCE_H)
	for y in range(15, 20):
		decor.set_cell(_svi(33, y, ox, oy), 0, T_FENCE_V)
		decor.set_cell(_svi(42, y, ox, oy), 0, T_FENCE_V)
	decor.set_cell(_svi(32, 14, ox, oy), 0, T_FENCE_POST)
	decor.set_cell(_svi(37, 14, ox, oy), 0, T_FENCE_POST)
	decor.set_cell(_svi(38, 14, ox, oy), 0, T_FENCE_POST)
	decor.set_cell(_svi(43, 14, ox, oy), 0, T_FENCE_POST)
	decor.set_cell(_svi(43, 7, ox, oy), 0, T_FENCE_POST)
	decor.set_cell(_svi(43, 19, ox, oy), 0, T_FENCE_POST)
	for pos in [Vector2i(31, 8), Vector2i(32, 8), Vector2i(31, 18), Vector2i(32, 18)]:
		decor.set_cell(pos + Vector2i(ox, oy), 0, T_WHEAT)
	decor.set_cell(_svi(42, 17, ox, oy), 0, T_CRATE)
	decor.set_cell(_svi(42, 18, ox, oy), 0, T_CRATE)
	decor.set_cell(_svi(33, 13, ox, oy), 0, T_FLOWERPOT)

	# Core Props (shifted)
	_add_prop_obstacle(ysort, root, "Cottage", TEX_COTTAGE, _sv(Vector2(20.5, 7.5), ox, oy) * 16.0, Vector2(0, -68), Vector2(58, 28), Vector2(0, -6), Vector2(0.5, 0.5))
	_add_animated_prop(ysort, root, "ChimneySmoke", "res://assets/sprites/vfx/chimney_smoke_01_strip30.png", 30, 10.0, _sv(Vector2(22.2, 3.6), ox, oy), Vector2(0.8, 0.8), 12)
	_add_oak(ysort, root, 1, _sv(Vector2(14.0, 6.5), ox, oy))
	_add_oak(ysort, root, 2, _sv(Vector2(6.0, 6.0), ox, oy))
	_add_cherry(ysort, root, 1, _sv(Vector2(26.5, 9.0), ox, oy))
	_add_cherry(ysort, root, 2, _sv(Vector2(7.0, 17.0), ox, oy))
	_add_bush(ysort, root, 1, _sv(Vector2(28.0, 16.0), ox, oy))

	_add_sign(ysort, root, "YardSign", _sv(Vector2(9.0, 9.0), ox, oy), "橡树小屋庭院\n南出院门 ↓ 公共村道、集市、花谷与山丘 | 东行 → 四季农场")
	_add_sign(ysort, root, "FarmSign", _sv(Vector2(31.5, 13.0), ox, oy), "阿禾的四季农场\nE 播种 / 浇水 / 收获")

	var farmer := FARMER_NPC_SCENE.instantiate()
	farmer.name = "FarmerNPC"
	farmer.position = _sv(Vector2(32.0, 10.2), ox, oy) * 16.0
	ysort.add_child(farmer)
	farmer.owner = root

	_add_farm_plot(ysort, root, "yard_plot_carrot", "carrot", _sv(Vector2(34.5, 9.5), ox, oy))
	_add_farm_plot(ysort, root, "yard_plot_cabbage", "cabbage", _sv(Vector2(37.0, 9.5), ox, oy))
	_add_farm_plot(ysort, root, "yard_plot_pumpkin", "pumpkin", _sv(Vector2(39.5, 9.5), ox, oy))
	_add_farm_plot(ysort, root, "yard_plot_sunflower", "sunflower", _sv(Vector2(42.0, 9.5), ox, oy))

	var tex_pig := load("res://assets/sprites/animals/pig.png") as Texture2D
	_add_farm_animal(ysort, root, "FarmChickenA", TEX_CHICKEN, _sv(Vector2(35.5, 16.0), ox, oy), 20.0, 4, "yard_chicken_a", "egg", "小花鸡")
	_add_farm_animal(ysort, root, "FarmChickenB", TEX_CHICKEN, _sv(Vector2(40.0, 17.0), ox, oy), 16.0, 4, "yard_chicken_b", "egg", "小黄鸡")
	_add_farm_animal(ysort, root, "FarmDuck", TEX_DUCK, _sv(Vector2(35.0, 17.5), ox, oy), 8.0, 4, "yard_duck", "egg", "小水鸭")
	_add_farm_animal(ysort, root, "FarmSheep", TEX_SHEEP, Vector2(112, 52), 14.0, 4, "yard_sheep", "wool", "绵绵羊")
	_add_farm_animal(ysort, root, "FarmCow", TEX_COW, Vector2(117, 49), 18.0, 4, "yard_cow", "milk", "花奶牛")
	_add_farm_animal(ysort, root, "FarmPig", tex_pig, _sv(Vector2(36.0, 15.5), ox, oy), 14.0, 4, "yard_pig", "mushroom_red", "小粉猪")

	_add_shipping_crate(ysort, root, "YardShippingCrate", _sv(Vector2(46.375, 10.0), ox, oy))
	_add_gatherable(ysort, root, "TimberTree_1", "yard_tree_1", "tree", "tree_01", "wood", _sv(Vector2(8.5, 8.5), ox, oy), 3, 45.0, "", "砍伐庭院松树", Vector2(2.05, 2.05))
	_add_gatherable(ysort, root, "TimberTree_2", "yard_tree_2", "tree", "tree_02", "wood", _sv(Vector2(8.5, 14.5), ox, oy), 3, 45.0, "", "砍伐庭院橡树", Vector2(2.0, 2.0))
	_add_tree_variant(ysort, root, "YardSpruce_1", "yard_spruce_1", "tree_spruce", _sv(Vector2(4.5, 14.5), ox, oy), "砍伐庭院云杉")
	_add_tree_variant(ysort, root, "YardSapling_1", "yard_sapling_1", "tree_sapling", _sv(Vector2(34.5, 4.5), ox, oy), "砍伐细柏幼树")
	_add_boulder(ysort, root, "YardBoulder_1", "yard_boulder_1", "rubble_stone", _sv(Vector2(4.0, 9.5), ox, oy), "砸碎院外碎石")
	_add_boulder(ysort, root, "YardBoulder_2", "yard_boulder_2", "boulder_med", _sv(Vector2(14.5, 20.0), ox, oy), "砸碎庭院巨石")
	_add_boulder(ysort, root, "YardBoulder_3", "yard_boulder_3", "iron_rubble", _sv(Vector2(38.5, 4.5), ox, oy), "砸碎含铁碎石")
	_add_bramble(ysort, root, "YardBramble_1", "yard_bramble_1", "bramble_bush", "wildflower", _sv(Vector2(5.5, 19.5), ox, oy), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "YardBramble_2", "yard_bramble_2", "round_shrub", "apple_berry", _sv(Vector2(28.5, 20.0), ox, oy), "挥剑修剪灌木丛")
	_add_gatherable(ysort, root, "YardMailbox", "yard_mailbox", "facility", "mailbox", "", _sv(Vector2(18.5, 9.5), ox, oy), 1, 0.0, "facility_mailbox", "查看小屋信箱")

	var bench := BENCH_SCENE.instantiate()
	bench.name = "BenchInteractable"
	bench.position = _sv(Vector2(27.5, 10.0), ox, oy) * 16.0
	ysort.add_child(bench)
	bench.owner = root

	var npc := COMPANION_SCENE.instantiate()
	npc.name = "CompanionNPC"
	npc.position = _sv(Vector2(23.5, 10.5), ox, oy) * 16.0
	npc.set("location_role", "yard")
	npc.set("visible_when_met", true)
	ysort.add_child(npc)
	npc.owner = root

	_add_villager(ysort, root, "VillagerGrandma", "grandma", _sv(Vector2(17.5, 14.0), ox, oy), Vector2(26, 0))

	_add_flower(ysort, root, "yard_flower_1", _sv(Vector2(14.5, 15.0), ox, oy))
	_add_flower(ysort, root, "yard_flower_2", _sv(Vector2(28.5, 13.5), ox, oy))

	# Eastern and southern meadow flora (shifted from core)
	for x in [46, 48, 51, 53, 55]:
		ground.set_cell(_svi(x, 9, ox, oy), 0, T_GRASS_TUFT)
		ground.set_cell(_svi(x, 16, ox, oy), 0, T_GRASS_TUFT)
	for pos in [Vector2i(47, 10), Vector2i(50, 13), Vector2i(53, 9), Vector2i(54, 18),
			Vector2i(45, 22), Vector2i(51, 25), Vector2i(30, 26), Vector2i(38, 27)]:
		decor.set_cell(pos + Vector2i(ox, oy), 0, T_PINK_FLW if (pos.x + pos.y) % 2 == 0 else T_BLUE_FLW)
	_add_bush(ysort, root, 2, _sv(Vector2(47.0, 17.0), ox, oy))
	_add_bush(ysort, root, 3, _sv(Vector2(50.0, 7.5), ox, oy))
	_add_bush(ysort, root, 4, _sv(Vector2(50.0, 25.0), ox, oy))
	_add_bush(ysort, root, 5, _sv(Vector2(32.0, 26.0), ox, oy))

	# Outer expanded estate content: orchards, groves, meadows, paths & landmarks
	for lx in [18, 34, 108, 126]:
		decor.set_cell(Vector2i(lx, 35), 0, T_LAMP_BASE)
		decor.set_cell(Vector2i(lx, 34), 0, T_LAMP_HEAD)
	for pos in [Vector2i(10, 8), Vector2i(26, 8), Vector2i(42, 10), Vector2i(104, 10),
			Vector2i(120, 10), Vector2i(138, 12), Vector2i(12, 62), Vector2i(36, 64),
			Vector2i(52, 68), Vector2i(90, 66), Vector2i(118, 66), Vector2i(140, 60)]:
		decor.set_cell(pos, 0, T_PINK_FLW if (pos.x + pos.y) % 2 == 0 else T_BLUE_FLW)
	var ext_oaks_y := [
		Vector2(8, 10), Vector2(22, 8), Vector2(36, 9), Vector2(56, 8), Vector2(82, 8),
		Vector2(10, 48), Vector2(28, 66), Vector2(48, 68), Vector2(90, 68), Vector2(118, 68), Vector2(140, 52),
	]
	for i in range(ext_oaks_y.size()):
		_add_oak(ysort, root, 3 + i, ext_oaks_y[i])
	var ext_cherries_y := [
		Vector2(104, 10), Vector2(114, 10), Vector2(124, 10), Vector2(138, 18),
		Vector2(104, 24), Vector2(116, 30), Vector2(126, 24), Vector2(18, 26),
		Vector2(42.5, 26), Vector2(42, 62), Vector2(108, 62),
	]
	for i in range(ext_cherries_y.size()):
		_add_cherry(ysort, root, 3 + i, ext_cherries_y[i])
	_add_tree_variant(ysort, root, "YardSpruce_2", "yard_spruce_2", "tree_spruce", Vector2(17.5, 19.5), "砍伐庭院云杉")
	_add_tree_variant(ysort, root, "YardSpruce_3", "yard_spruce_3", "tree_spruce", Vector2(138, 28), "砍伐庭院云杉")
	_add_tree_variant(ysort, root, "YardSpruce_4", "yard_spruce_4", "tree_spruce", Vector2(26, 46), "砍伐庭院云杉")
	_add_tree_variant(ysort, root, "YardSapling_2", "yard_sapling_2", "tree_sapling", Vector2(116, 46.5), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "YardSapling_3", "yard_sapling_3", "tree_sapling", Vector2(122, 46), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "YardTree_3", "yard_tree_3", "tree_01", Vector2(54, 18), "砍伐阔叶林木")
	_add_tree_variant(ysort, root, "YardTree_4", "yard_tree_4", "tree_02", Vector2(103, 29), "砍伐果木树", "apple_berry")
	_add_tree_variant(ysort, root, "YardTree_5", "yard_tree_5", "tree_02", Vector2(126.5, 29), "砍伐果木树", "apple_berry")
	_add_tree_variant(ysort, root, "YardForestOak_1", "yard_forest_oak_1", "forest_oak", Vector2(8, 66), "砍伐深林橡树")
	_add_tree_variant(ysort, root, "YardForestOak_2", "yard_forest_oak_2", "forest_oak", Vector2(136, 70), "砍伐深林橡树")
	_add_boulder(ysort, root, "YardBoulder_4", "yard_boulder_4", "boulder_med", Vector2(18, 9), "砸碎西林巨石")
	_add_boulder(ysort, root, "YardBoulder_5", "yard_boulder_5", "iron_rubble", Vector2(32, 19), "砸碎含铁碎石")
	_add_boulder(ysort, root, "YardBoulder_6", "yard_boulder_6", "rubble_stone", Vector2(60, 12), "砸碎路旁碎石")
	_add_boulder(ysort, root, "YardBoulder_7", "yard_boulder_7", "iron_boulder", Vector2(90, 12), "砸碎含铁巨石")
	_add_boulder(ysort, root, "YardBoulder_8", "yard_boulder_8", "boulder_med", Vector2(138, 12), "砸碎果园巨石")
	_add_boulder(ysort, root, "YardBoulder_9", "yard_boulder_9", "rubble_stone", Vector2(10, 42), "砸碎南坡碎石")
	_add_boulder(ysort, root, "YardBoulder_10", "yard_boulder_10", "iron_rubble", Vector2(32, 58), "砸碎含铁碎石")
	_add_boulder(ysort, root, "YardBoulder_11", "yard_boulder_11", "boulder_med", Vector2(56, 60), "砸碎南园巨石")
	_add_boulder(ysort, root, "YardBoulder_12", "yard_boulder_12", "iron_boulder", Vector2(100, 62), "砸碎含铁巨石")
	_add_boulder(ysort, root, "YardBoulder_13", "yard_boulder_13", "rubble_stone", Vector2(138, 44), "砸碎东角碎石")
	_add_boulder(ysort, root, "YardBoulder_14", "yard_boulder_14", "boulder_med", Vector2(126, 64), "砸碎牧坡巨石")
	_add_boulder(ysort, root, "YardBoulder_15", "yard_boulder_15", "iron_rubble", Vector2(82, 72), "砸碎含铁碎石")
	_add_bramble(ysort, root, "YardBramble_3", "yard_bramble_3", "bramble_bush", "wildflower", Vector2(20, 26), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "YardBramble_4", "yard_bramble_4", "round_shrub", "apple_berry", Vector2(46, 16), "挥剑修剪灌木丛")
	_add_bramble(ysort, root, "YardBramble_5", "yard_bramble_5", "bramble_bush", "wildflower", Vector2(102, 28), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "YardBramble_6", "yard_bramble_6", "round_shrub", "apple_berry", Vector2(128, 28), "挥剑修剪灌木丛")
	_add_bramble(ysort, root, "YardBramble_7", "yard_bramble_7", "bramble_bush", "wildflower", Vector2(24, 50), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "YardBramble_8", "yard_bramble_8", "round_shrub", "apple_berry", Vector2(48, 50), "挥剑修剪灌木丛")
	_add_bramble(ysort, root, "YardBramble_9", "yard_bramble_9", "bramble_bush", "wildflower", Vector2(106, 52), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "YardBramble_10", "yard_bramble_10", "round_shrub", "apple_berry", Vector2(138, 60), "挥剑修剪灌木丛")
	_add_gatherable(ysort, root, "YardBerryBush_1", "yard_berry_1", "forage", "apple_bush", "apple_berry", Vector2(108.0, 28.0), 1, 35.0, "", "采摘果香红莓", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "YardBerryBush_2", "yard_berry_2", "forage", "apple_bush", "apple_berry", Vector2(118.0, 28.0), 1, 35.0, "", "采摘果香红莓", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "YardBerryBush_3", "yard_berry_3", "forage", "apple_bush", "apple_berry", Vector2(36.0, 48.0), 1, 35.0, "", "采摘果香红莓", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "YardBerryBush_4", "yard_berry_4", "forage", "apple_bush", "apple_berry", Vector2(116.0, 52.0), 1, 35.0, "", "采摘果香红莓", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "YardDigSpot_1", "yard_dig_1", "dig", "", "iron_ore", Vector2(30.0, 24.0), 1, 40.0, "", "挖掘西林闪光点")
	_add_gatherable(ysort, root, "YardDigSpot_2", "yard_dig_2", "dig", "", "gold_ore", Vector2(114.0, 13.0), 1, 40.0, "", "挖掘果园闪光点")
	_add_gatherable(ysort, root, "YardDigSpot_3", "yard_dig_3", "dig", "", "rock", Vector2(36.0, 62.0), 1, 40.0, "", "挖掘南坡闪光点")
	_add_gatherable(ysort, root, "YardDigSpot_4", "yard_dig_4", "dig", "", "iron_ore", Vector2(114.0, 62.0), 1, 40.0, "", "挖掘牧坪闪光点")
	_add_flower(ysort, root, "yard_flower_3", Vector2(28.0, 12.0))
	_add_flower(ysort, root, "yard_flower_4", Vector2(102.0, 14.0))
	_add_flower(ysort, root, "yard_flower_5", Vector2(128.0, 14.0))
	_add_flower(ysort, root, "yard_flower_6", Vector2(22.0, 52.0))
	_add_flower(ysort, root, "yard_flower_7", Vector2(54.0, 58.0))
	_add_flower(ysort, root, "yard_flower_8", Vector2(118.0, 60.0))
	_add_stone_lantern(ysort, root, 1, Vector2(95.0, 15.0))
	_add_stone_lantern(ysort, root, 2, Vector2(132.0, 15.0))
	_add_stone_lantern(ysort, root, 3, Vector2(13.0, 13.0))
	_add_stone_lantern(ysort, root, 4, Vector2(15.0, 53.0))
	_add_stone_lantern(ysort, root, 5, Vector2(129.0, 55.0))
	_add_stone_lantern(ysort, root, 6, Vector2(65.5, 58.0))
	_add_scenic_bench(ysort, root, "YardBench_1", Vector2(114.0, 15.0), "bench_woods_glade")
	_add_scenic_bench(ysort, root, "YardBench_2", Vector2(30.0, 53.0), "bench_mirror_lake")
	_add_scenic_bench(ysort, root, "YardBench_3", Vector2(104.0, 55.0), "bench_starlight_hill")
	var tex_bird_y := load("res://assets/sprites/animals/bird.png") as Texture2D
	_add_farm_animal(ysort, root, "AmbientBird_1", tex_bird_y, Vector2(106.0, 20.0), 18.0, 4, "", "", "小雀")
	_add_farm_animal(ysort, root, "AmbientBird_2", tex_bird_y, Vector2(28.0, 44.0), 18.0, 4, "", "", "小雀")
	_add_farm_animal(ysort, root, "AmbientBird_3", tex_bird_y, Vector2(110.0, 62.0), 18.0, 4, "", "", "小雀")

	# Coordinated 5-zone valley estate architecture
	# 1. NE Orchard Conservatory & courtyard
	_add_fence_rect(decor, 100, 19, 130, 33, 113, 117, "south")
	_add_stone_pad(ground, 108, 19, 122, 24)
	_add_sheet4_building(ysort, root, "GreenhouseOrchard", 0, Vector2(115.0, 22.0), 82.0)
	_add_deco_well(ysort, root, "DecoWell_NE", Vector2(106.0, 22.0))
	_add_deco_bin(ysort, root, "ProduceBin_NE1", Vector2(119.5, 22.5))
	_add_deco_bin(ysort, root, "ProduceBin_NE2", Vector2(124.0, 22.5))
	_add_deco_stall(ysort, root, "MarketStall_Orchard", Vector2(125.0, 21.8))
	# 2. NW Timber & Workshop Yard
	_add_fence_rect(decor, 19, 18, 41, 31, 29, 32, "south")
	_add_sheet4_building(ysort, root, "CabinWorkshop", 2, Vector2(28.0, 21.5))
	_add_deco_shelter(ysort, root, "StationShelter_Woodshed", Vector2(36.0, 21.5))
	_add_deco_campfire(ysort, root, "Campfire_NW", Vector2(31.5, 26.0))
	_add_deco_well(ysort, root, "DecoWell_NW", Vector2(22.5, 25.5))
	# 3. SE Expanded Pasture & Barn Quarter
	_add_fence_rect(decor, 98, 44, 127, 54, 48, 51, "west")
	_add_deco_cottage(ysort, root, "CottageBarn", Vector2(106.0, 45.8))
	_add_deco_well(ysort, root, "DecoWell_SE", Vector2(113.0, 46.5))
	# 4. SW Garden Pavilion Terrace
	_add_stone_pad(ground, 28, 44, 42, 50)
	_add_pavilion(ysort, root, "WoodPavilion_SW", Vector2(35.0, 47.0))
	_add_deco_statue(ysort, root, "HeroStatue_SW", Vector2(30.0, 47.0))

	_add_spawn(m["spawns"], root, "DefaultSpawn", _sv(Vector2(13.0, 12.0), ox, oy) * 16.0)
	_add_spawn(m["spawns"], root, "FromValley", Vector2(4.5 * 16.0, 37.0 * 16.0))
	_add_spawn(m["spawns"], root, "FromHill", Vector2(70.5 * 16.0, 4.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromMarket", Vector2(67.5 * 16.0, 75.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromInterior", _sv(Vector2(20.5, 9.8), ox, oy) * 16.0)
	_add_spawn(m["spawns"], root, "FromInteriorFarm", _sv(Vector2(31.8, 11.2), ox, oy) * 16.0)

	_add_portal(m["portals"], root, "ToWindmillMarket", Vector2(67.5 * 16.0, 79.5 * 16.0), "windmill_market", "FromYard", Vector2(56, 16))
	_add_portal(m["portals"], root, "ToCottageInterior", _sv(Vector2(20.5, 8.5), ox, oy) * 16.0, "cottage_interior", "FromYard", Vector2(28, 12))
	_add_portal(m["portals"], root, "ToCottageSunroom", _sv(Vector2(30.8, 8.5), ox, oy) * 16.0, "cottage_interior", "FromFarm", Vector2(20, 16))

	_save_scene(root, "res://scenes/world/cottage_yard.tscn")


func _build_whispering_woods() -> void:
	var w := 100
	var h := 64
	var ox := 31
	var oy := 20
	var m := _create_base_map("whispering_woods", w, h, false)
	var root: Node2D = m["root"]
	var ground: TileMapLayer = m["ground"]
	var decor: TileMapLayer = m["decor"]
	var ysort: Node2D = m["ysort"]

	# Dirt approach roads from south (station_path) and east (starlight_hill) extended to map edges
	_paint_dirt_rect(ground, 19 + ox, 17 + oy, 20 + ox, h - 1)
	_paint_dirt_rect(ground, 31 + ox, 11 + oy, w - 1, 12 + oy)
	_apply_dirt_edges(ground, w, h)

	# Core winding forest wooden boardwalks (shifted) + extensions to north edge
	for y in range(14, 18):
		ground.set_cell(_svi(19, y, ox, oy), 0, T_BOARD)
		ground.set_cell(_svi(20, y, ox, oy), 0, T_BOARD)
	for x in range(23, 32):
		ground.set_cell(_svi(x, 11, ox, oy), 0, T_BOARD)
		ground.set_cell(_svi(x, 12, ox, oy), 0, T_BOARD)
	for x in range(9, 16):
		ground.set_cell(_svi(x, 11, ox, oy), 0, T_BOARD)
		ground.set_cell(_svi(x, 6, ox, oy), 0, T_BOARD)
	for y in range(6, 12):
		ground.set_cell(_svi(9, y, ox, oy), 0, T_BOARD)
		ground.set_cell(_svi(10, y, ox, oy), 0, T_BOARD)
	for y in range(0, 9 + oy):
		ground.set_cell(Vector2i(18 + ox, y), 0, T_BOARD)
		ground.set_cell(Vector2i(19 + ox, y), 0, T_BOARD)
	for x in range(15, 19):
		ground.set_cell(_svi(x, 6, ox, oy), 0, T_BOARD)
	# Outer west & east boardwalk loops with small mossy flagstone clearings
	for x in range(14, 39):
		ground.set_cell(Vector2i(x, 14), 0, T_BOARD)
		ground.set_cell(Vector2i(x, 15), 0, T_BOARD)
		ground.set_cell(Vector2i(x, 49), 0, T_BOARD)
		ground.set_cell(Vector2i(x, 50), 0, T_BOARD)
	for y in range(14, 51):
		ground.set_cell(Vector2i(14, y), 0, T_BOARD)
		ground.set_cell(Vector2i(15, y), 0, T_BOARD)
	for x in range(38, 41):
		ground.set_cell(Vector2i(x, 31), 0, T_BOARD)
		ground.set_cell(Vector2i(x, 32), 0, T_BOARD)
	for x in range(38, 49):
		ground.set_cell(Vector2i(x, 14), 0, T_BOARD)
		ground.set_cell(Vector2i(x, 15), 0, T_BOARD)
	for x in range(38, 51):
		ground.set_cell(Vector2i(x, 49), 0, T_BOARD)
		ground.set_cell(Vector2i(x, 50), 0, T_BOARD)
	for x in range(64, 87):
		ground.set_cell(Vector2i(x, 14), 0, T_BOARD)
		ground.set_cell(Vector2i(x, 15), 0, T_BOARD)
		ground.set_cell(Vector2i(x, 49), 0, T_BOARD)
		ground.set_cell(Vector2i(x, 50), 0, T_BOARD)
	for y in range(14, 51):
		ground.set_cell(Vector2i(85, y), 0, T_BOARD)
		ground.set_cell(Vector2i(86, y), 0, T_BOARD)
	for y in range(16, 49):
		ground.set_cell(Vector2i(74, y), 0, T_BOARD)
		ground.set_cell(Vector2i(75, y), 0, T_BOARD)
	for x in range(51, 65):
		ground.set_cell(Vector2i(x, 14), 0, T_BOARD)
		ground.set_cell(Vector2i(x, 15), 0, T_BOARD)
	for x in range(51, 65):
		ground.set_cell(Vector2i(x, 49), 0, T_BOARD)
		ground.set_cell(Vector2i(x, 50), 0, T_BOARD)
	# Outer mossy flagstone clearings
	for y in range(29, 34):
		for x in range(12, 18):
			ground.set_cell(Vector2i(x, y), 0, T_PLAT_EDGE if y == 33 else T_PLAT_STONE)
		for x in range(82, 88):
			ground.set_cell(Vector2i(x, y), 0, T_PLAT_EDGE if y == 33 else T_PLAT_STONE)
	# Central stone lantern glade (shifted)
	for y in range(9, 14):
		for x in range(16, 23):
			var is_edge := (y == 13 and x != 19 and x != 20)
			ground.set_cell(_svi(x, y, ox, oy), 0, T_PLAT_EDGE if is_edge else T_PLAT_STONE)

	# Forest blossom & fern-like bush accents (core + outer)
	for pos in [Vector2i(12, 8), Vector2i(14, 15), Vector2i(25, 8), Vector2i(27, 15), Vector2i(30, 8), Vector2i(13, 18)]:
		decor.set_cell(pos + Vector2i(ox, oy), 0, T_BLUE_FLW if (pos.x + pos.y) % 2 == 0 else T_PINK_FLW)
	for x in range(3, 35, 4):
		if x < 17 or x > 22:
			decor.set_cell(_svi(x, 1, ox, oy), 0, T_BUSH_TILE)
			decor.set_cell(_svi(x, 22, ox, oy), 0, T_BUSH_TILE)
	for pos in [Vector2i(22, 22), Vector2i(28, 40), Vector2i(66, 22), Vector2i(80, 42), Vector2i(10, 12), Vector2i(90, 52)]:
		decor.set_cell(pos, 0, T_BLUE_FLW if (pos.x + pos.y) % 2 == 0 else T_PINK_FLW)
	for x in range(6, 94, 6):
		if x < 46 or x > 55:
			decor.set_cell(Vector2i(x, 2), 0, T_BUSH_TILE)
			decor.set_cell(Vector2i(x, 61), 0, T_BUSH_TILE)

	# 4 mossy warm stone lanterns around central glade + 4 outer glade lanterns
	_add_stone_lantern(ysort, root, 1, _sv(Vector2(15.5, 8.8), ox, oy))
	_add_stone_lantern(ysort, root, 2, _sv(Vector2(23.5, 8.8), ox, oy))
	_add_stone_lantern(ysort, root, 3, _sv(Vector2(15.5, 14.2), ox, oy))
	_add_stone_lantern(ysort, root, 4, _sv(Vector2(23.5, 14.2), ox, oy))
	_add_stone_lantern(ysort, root, 5, Vector2(12.5, 28.5))
	_add_stone_lantern(ysort, root, 6, Vector2(17.5, 34.5))
	_add_stone_lantern(ysort, root, 7, Vector2(82.5, 28.5))
	_add_stone_lantern(ysort, root, 8, Vector2(87.5, 34.5))

	# Dense staggered oak & cherry canopy (core + outer)
	var oaks := [
		Vector2(4.5, 5.0), Vector2(6.5, 14.0), Vector2(5.5, 19.5),
		Vector2(13.0, 4.0), Vector2(24.5, 4.5), Vector2(32.0, 5.5),
		Vector2(28.0, 18.5), Vector2(33.5, 18.0), Vector2(12.0, 20.0),
	]
	for i in range(oaks.size()):
		_add_oak(ysort, root, i + 1, _sv(oaks[i], ox, oy))
	_add_cherry(ysort, root, 1, _sv(Vector2(13.5, 14.5), ox, oy))
	_add_cherry(ysort, root, 2, _sv(Vector2(22.0, 6.0), ox, oy))
	_add_bush(ysort, root, 1, _sv(Vector2(11.5, 16.5), ox, oy))
	_add_bush(ysort, root, 2, _sv(Vector2(25.5, 16.5), ox, oy))

	_add_scenic_bench(ysort, root, "WoodsBench", _sv(Vector2(19.5, 9.8), ox, oy), "bench_woods_glade")
	_add_sign(ysort, root, "WoodsSign", _sv(Vector2(17.2, 15.2), ox, oy), "微风松林\n北上 ↑ 云顶滑雪场 | 东行 → 星光山丘 | 南返 ↓ 林间小站")

	# NW Mine Glade & Skeleton sparring (shifted)
	_add_prop_obstacle(ysort, root, "MineEntrance", load("res://assets/sprites/props/sunnyside/mine_entrance.png"), _sv(Vector2(8.0, 3.8), ox, oy) * 16.0, Vector2(0, -16), Vector2(40, 20), Vector2(0, -2))
	_add_prop_obstacle(ysort, root, "Minecart", load("res://assets/sprites/props/sunnyside/minecart.png"), Vector2(44.25, 24.125) * 16.0, Vector2(0, -10), Vector2(14, 12), Vector2(0, -2))
	_add_sunnyside_actor(
		ysort, root, "SkeletonNPC", "skeleton", "npc_skeleton_hub", "和矿洞小骷髅咔咔切磋",
		_sv(Vector2(8.0, 5.6), ox, oy), "won_skeleton_spar"
	)
	_add_gatherable(ysort, root, "WoodsMineChest", "woods_mine_chest", "chest", "", "crystal_gem", _sv(Vector2(6.2, 5.2), ox, oy), 1, 0.0, "", "开启矿洞宝箱")
	_add_gatherable(ysort, root, "MinecartStation", "woods_minecart", "facility", "minecart", "", _sv(Vector2(10.5, 9.2), ox, oy), 1, 0.0, "facility_minecart", "乘坐山谷矿车快线")
	_add_portal(m["portals"], root, "ToMine", _sv(Vector2(8.0, 5.2), ox, oy) * 16.0, "mine", "DefaultSpawn", Vector2(32, 16))
	_add_gatherable(ysort, root, "OreVeinStone", "woods_ore_stone", "ore", "stone", "rock", _sv(Vector2(5.2, 7.2), ox, oy), 2, 50.0, "", "开采石脉", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "OreVeinIron", "woods_ore_iron", "ore", "iron", "iron_ore", _sv(Vector2(7.0, 8.2), ox, oy), 1, 50.0, "", "开采黑铁矿", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "OreVeinCrystal", "woods_ore_crystal", "ore", "crystal", "crystal_gem", _sv(Vector2(11.6, 5.4), ox, oy), 1, 50.0, "", "开采蓝晶矿", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "OreVeinGold", "woods_ore_gold", "ore", "gold", "gold_ore", _sv(Vector2(12.2, 7.4), ox, oy), 1, 50.0, "", "开采金矿脉", Vector2(0.8, 0.8))

	# East goblin, lumberjack, trees, mushrooms & campfire (shifted)
	_add_sunnyside_actor(
		ysort, root, "GoblinNPC", "goblin", "npc_goblin_hub", "和蘑菇哥布林咕噜交易",
		_sv(Vector2(28.5, 9.5), ox, oy), "met_goblin"
	)
	_add_sunnyside_actor(
		ysort, root, "LumberjackNPC", "lumberjack", "npc_lumberjack_hub", "和樵夫阿木聊聊",
		_sv(Vector2(29.5, 13.5), ox, oy), "met_lumberjack"
	)
	_add_gatherable(ysort, root, "WoodsTree_1", "woods_tree_1", "tree", "tall_pine", "wood", _sv(Vector2(25.5, 11.0), ox, oy), 4, 45.0, "", "砍伐高大松树", Vector2(0.55, 0.55))
	_add_gatherable(ysort, root, "WoodsTree_2", "woods_tree_2", "tree", "tall_broadleaf", "wood", _sv(Vector2(31.5, 15.0), ox, oy), 4, 45.0, "", "砍伐高大阔叶树", Vector2(0.64, 0.64))
	_add_gatherable(ysort, root, "MushroomBlue_1", "woods_mush_b1", "forage", "mushroom_blue_01", "mushroom_blue", _sv(Vector2(23.5, 7.5), ox, oy), 1, 35.0, "", "采集荧光蓝菇")
	_add_gatherable(ysort, root, "MushroomBlue_2", "woods_mush_b2", "forage", "mushroom_blue_02", "mushroom_blue", _sv(Vector2(26.0, 18.0), ox, oy), 1, 35.0, "", "采集荧光蓝菇")
	_add_gatherable(ysort, root, "MushroomRed_1", "woods_mush_r1", "forage", "mushroom_red_01", "mushroom_red", _sv(Vector2(14.5, 16.5), ox, oy), 1, 35.0, "", "采集松林红菇")
	_add_gatherable(ysort, root, "MushroomRed_2", "woods_mush_r2", "forage", "mushroom_red_01", "mushroom_red", _sv(Vector2(30.0, 8.0), ox, oy), 1, 35.0, "", "采集松林红菇")
	_add_gatherable(ysort, root, "WoodsCampfire", "woods_campfire", "facility", "campfire", "", _sv(Vector2(21.5, 14.5), ox, oy), 1, 0.0, "facility_campfire", "在松林篝火旁取暖", Vector2(0.75, 0.75))
	_add_animated_prop(ysort, root, "WoodsCampfireFlame", "res://assets/sprites/vfx/fire_01_strip4.png", 4, 8.0, _sv(Vector2(21.5, 13.2), ox, oy), Vector2(1.2, 1.2), 4)
	_add_tree_variant(ysort, root, "SunnysideForestOak_1", "woods_forest_oak_1", "forest_oak", _sv(Vector2(4.0, 10.5), ox, oy), "砍伐深林橡树")
	_add_tree_variant(ysort, root, "SunnysideForestOak_2", "woods_forest_oak_2", "forest_oak", _sv(Vector2(34.0, 7.5), ox, oy), "砍伐深林橡树")
	_add_tree_variant(ysort, root, "WoodsSpruce_1", "woods_spruce_1", "tree_spruce", _sv(Vector2(3.5, 16.5), ox, oy), "砍伐云杉松")
	_add_tree_variant(ysort, root, "WoodsSpruce_2", "woods_spruce_2", "tree_spruce", _sv(Vector2(34.5, 14.0), ox, oy), "砍伐云杉松")
	_add_tree_variant(ysort, root, "WoodsSapling_1", "woods_sapling_1", "tree_sapling", _sv(Vector2(22.5, 4.0), ox, oy), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "WoodsSapling_2", "woods_sapling_2", "tree_sapling", _sv(Vector2(15.5, 19.0), ox, oy), "砍伐细柏幼树")
	_add_boulder(ysort, root, "WoodsBoulder_1", "woods_boulder_1", "iron_boulder", _sv(Vector2(4.5, 9.5), ox, oy), "砸碎矿区含铁巨石")
	_add_boulder(ysort, root, "WoodsBoulder_2", "woods_boulder_2", "boulder_med", _sv(Vector2(14.5, 5.5), ox, oy), "砸碎林间巨石")
	_add_boulder(ysort, root, "WoodsBoulder_3", "woods_boulder_3", "stone_ruin_pillar", _sv(Vector2(14.5, 10.5), ox, oy), "敲碎古遗迹石柱")
	_add_boulder(ysort, root, "WoodsBoulder_4", "woods_boulder_4", "rubble_stone", _sv(Vector2(24.5, 14.0), ox, oy), "砸碎松林碎石")
	_add_boulder(ysort, root, "WoodsBoulder_5", "woods_boulder_5", "stone_ruin_pillar", _sv(Vector2(34.0, 14.5), ox, oy), "敲碎古遗迹石柱")
	_add_bramble(ysort, root, "WoodsBramble_1", "woods_bramble_1", "round_shrub", "apple_berry", _sv(Vector2(8.5, 16.5), ox, oy), "挥剑修剪果灌木")
	_add_bramble(ysort, root, "WoodsBramble_2", "woods_bramble_2", "bramble_bush", "wildflower", _sv(Vector2(22.5, 18.0), ox, oy), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "WoodsBramble_3", "woods_bramble_3", "bramble_bush", "wildflower", _sv(Vector2(31.5, 9.5), ox, oy), "挥剑清理荆棘丛")
	var tex_blink := load("res://assets/sprites/animals/blinking.png") as Texture2D
	_add_farm_animal(ysort, root, "BlinkingBushEyes_1", tex_blink, _sv(Vector2(11.5, 16.0), ox, oy), 0.0, 12, "", "", "树丛微光")
	_add_farm_animal(ysort, root, "BlinkingBushEyes_2", tex_blink, _sv(Vector2(25.5, 16.0), ox, oy), 0.0, 12, "", "", "树丛微光")

	_add_flower(ysort, root, "woods_flower_1", _sv(Vector2(12.5, 9.2), ox, oy))
	_add_flower(ysort, root, "woods_flower_2", _sv(Vector2(26.5, 14.5), ox, oy))

	# Outer dense emerald woodland: ~34 new trees, extra ores, mushrooms, boulders, brambles & camps
	var ext_oaks_w := [
		Vector2(6, 8), Vector2(18, 8), Vector2(36, 7), Vector2(62, 7), Vector2(82, 8), Vector2(93, 10),
		Vector2(6, 24), Vector2(7, 42), Vector2(8, 56), Vector2(26, 56), Vector2(72, 56), Vector2(92, 55),
	]
	for i in range(ext_oaks_w.size()):
		_add_oak(ysort, root, 10 + i, ext_oaks_w[i])
	var ext_pines_w := [
		Vector2(24, 22), Vector2(26, 40), Vector2(66, 20), Vector2(80, 20),
		Vector2(92, 22), Vector2(92, 42), Vector2(20, 44), Vector2(66, 44),
	]
	for i in range(ext_pines_w.size()):
		_add_gatherable(ysort, root, "WoodsTallPine_%d" % (i + 1), "woods_ext_pine_%d" % (i + 1), "tree", "tall_pine", "wood", ext_pines_w[i], 4, 45.0, "", "砍伐高大松树", Vector2(0.55, 0.55))
	var ext_broad_w := [Vector2(10, 18), Vector2(32, 10), Vector2(70, 9), Vector2(94, 48), Vector2(38, 56), Vector2(60, 56)]
	for i in range(ext_broad_w.size()):
		_add_gatherable(ysort, root, "WoodsBroadleaf_%d" % (i + 1), "woods_ext_broad_%d" % (i + 1), "tree", "tall_broadleaf", "wood", ext_broad_w[i], 4, 45.0, "", "砍伐高大阔叶树", Vector2(0.64, 0.64))
	_add_cherry(ysort, root, 3, Vector2(24, 34))
	_add_cherry(ysort, root, 4, Vector2(79, 26))
	_add_cherry(ysort, root, 5, Vector2(80, 44))
	_add_tree_variant(ysort, root, "WoodsSpruce_3", "woods_spruce_3", "tree_spruce", Vector2(22, 54), "砍伐云杉松")
	_add_tree_variant(ysort, root, "WoodsSpruce_4", "woods_spruce_4", "tree_spruce", Vector2(88, 12), "砍伐云杉松")
	_add_tree_variant(ysort, root, "WoodsSapling_3", "woods_sapling_3", "tree_sapling", Vector2(28, 22), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "WoodsSapling_4", "woods_sapling_4", "tree_sapling", Vector2(62, 54), "砍伐细柏幼树")
	_add_gatherable(ysort, root, "OreVeinExt_1", "woods_ore_ext_1", "ore", "iron", "iron_ore", Vector2(10.0, 28.0), 1, 50.0, "", "开采黑铁矿", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "OreVeinExt_2", "woods_ore_ext_2", "ore", "crystal", "crystal_gem", Vector2(10.0, 38.0), 1, 50.0, "", "开采蓝晶矿", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "OreVeinExt_3", "woods_ore_ext_3", "ore", "gold", "gold_ore", Vector2(22.0, 10.0), 1, 50.0, "", "开采金矿脉", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "OreVeinExt_4", "woods_ore_ext_4", "ore", "stone", "rock", Vector2(90.0, 26.0), 2, 50.0, "", "开采石脉", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "OreVeinExt_5", "woods_ore_ext_5", "ore", "iron", "iron_ore", Vector2(90.0, 38.0), 1, 50.0, "", "开采黑铁矿", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "OreVeinExt_6", "woods_ore_ext_6", "ore", "crystal", "crystal_gem", Vector2(78.0, 10.0), 1, 50.0, "", "开采蓝晶矿", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "MushroomBlue_3", "woods_mush_b3", "forage", "mushroom_blue_01", "mushroom_blue", Vector2(20.0, 24.0), 1, 35.0, "", "采集荧光蓝菇")
	_add_gatherable(ysort, root, "MushroomBlue_4", "woods_mush_b4", "forage", "mushroom_blue_02", "mushroom_blue", Vector2(24.0, 46.0), 1, 35.0, "", "采集荧光蓝菇")
	_add_gatherable(ysort, root, "MushroomBlue_5", "woods_mush_b5", "forage", "mushroom_blue_01", "mushroom_blue", Vector2(70.0, 22.0), 1, 35.0, "", "采集荧光蓝菇")
	_add_gatherable(ysort, root, "MushroomBlue_6", "woods_mush_b6", "forage", "mushroom_blue_02", "mushroom_blue", Vector2(82.0, 40.0), 1, 35.0, "", "采集荧光蓝菇")
	_add_gatherable(ysort, root, "MushroomRed_3", "woods_mush_r3", "forage", "mushroom_red_01", "mushroom_red", Vector2(18.0, 42.0), 1, 35.0, "", "采集松林红菇")
	_add_gatherable(ysort, root, "MushroomRed_4", "woods_mush_r4", "forage", "mushroom_red_01", "mushroom_red", Vector2(36.0, 10.0), 1, 35.0, "", "采集松林红菇")
	_add_gatherable(ysort, root, "MushroomRed_5", "woods_mush_r5", "forage", "mushroom_red_01", "mushroom_red", Vector2(72.0, 46.0), 1, 35.0, "", "采集松林红菇")
	_add_gatherable(ysort, root, "MushroomRed_6", "woods_mush_r6", "forage", "mushroom_red_01", "mushroom_red", Vector2(92.0, 16.0), 1, 35.0, "", "采集松林红菇")
	_add_boulder(ysort, root, "WoodsBoulder_6", "woods_boulder_6", "stone_ruin_pillar", Vector2(19, 20), "敲碎古遗迹石柱")
	_add_boulder(ysort, root, "WoodsBoulder_7", "woods_boulder_7", "iron_boulder", Vector2(12, 46), "砸碎含铁巨石")
	_add_boulder(ysort, root, "WoodsBoulder_8", "woods_boulder_8", "boulder_med", Vector2(40, 52), "砸碎林间巨石")
	_add_boulder(ysort, root, "WoodsBoulder_9", "woods_boulder_9", "rubble_stone", Vector2(60, 10), "砸碎松林碎石")
	_add_boulder(ysort, root, "WoodsBoulder_10", "woods_boulder_10", "stone_ruin_pillar", Vector2(82, 18), "敲碎古遗迹石柱")
	_add_boulder(ysort, root, "WoodsBoulder_11", "woods_boulder_11", "iron_rubble", Vector2(92, 46), "砸碎含铁碎石")
	_add_bramble(ysort, root, "WoodsBramble_4", "woods_bramble_4", "bramble_bush", "wildflower", Vector2(20, 38), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "WoodsBramble_5", "woods_bramble_5", "round_shrub", "apple_berry", Vector2(32, 46), "挥剑修剪果灌木")
	_add_bramble(ysort, root, "WoodsBramble_6", "woods_bramble_6", "bramble_bush", "wildflower", Vector2(68, 18), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "WoodsBramble_7", "woods_bramble_7", "round_shrub", "apple_berry", Vector2(80, 38), "挥剑修剪果灌木")
	_add_gatherable(ysort, root, "WoodsDigSpot_1", "woods_dig_1", "dig", "", "iron_ore", Vector2(22.0, 28.0), 1, 40.0, "", "挖掘西林闪光点")
	_add_gatherable(ysort, root, "WoodsDigSpot_2", "woods_dig_2", "dig", "", "crystal_gem", Vector2(80.0, 22.0), 1, 40.0, "", "挖掘东林闪光点")
	_add_gatherable(ysort, root, "WoodsDigSpot_3", "woods_dig_3", "dig", "", "gold_ore", Vector2(68.0, 52.0), 1, 40.0, "", "挖掘南林闪光点")
	_add_flower(ysort, root, "woods_flower_3", Vector2(18.0, 26.0))
	_add_flower(ysort, root, "woods_flower_4", Vector2(24.0, 44.0))
	_add_flower(ysort, root, "woods_flower_5", Vector2(78.0, 18.0))
	_add_flower(ysort, root, "woods_flower_6", Vector2(70.0, 48.0))
	_add_scenic_bench(ysort, root, "WoodsBench_W", Vector2(19.75, 33.1875), "bench_woods_glade")
	_add_scenic_bench(ysort, root, "WoodsBench_E", Vector2(85.0, 30.2), "bench_woods_glade")
	_add_farm_animal(ysort, root, "BlinkingBushEyes_3", tex_blink, Vector2(18.0, 20.0), 0.0, 12, "", "", "树丛微光")
	_add_farm_animal(ysort, root, "BlinkingBushEyes_4", tex_blink, Vector2(82.0, 44.0), 0.0, 12, "", "", "树丛微光")

	# Anchor outer forest clearings & north quarry approach
	_add_pavilion(ysort, root, "WoodPavilion_WoodsW", Vector2(15.0, 31.2))
	_add_deco_campfire(ysort, root, "Campfire_WoodsW", Vector2(20.5, 31.5))
	_add_prop_obstacle(ysort, root, "RuinPillar_W1", TEX_RUIN_PILLAR, Vector2(12.5, 32.5) * 16.0, Vector2(0, -14), Vector2(16, 12), Vector2(0, 0))
	_add_prop_obstacle(ysort, root, "RuinPillar_W2", TEX_RUIN_PILLAR, Vector2(17.5, 32.5) * 16.0, Vector2(0, -14), Vector2(16, 12), Vector2(0, 0))
	_add_sheet4_building(ysort, root, "CabinWoodsE", 2, Vector2(85.0, 26.5))
	_add_deco_shelter(ysort, root, "StationShelter_WoodsE", Vector2(85.0, 36.5))
	_add_deco_campfire(ysort, root, "Campfire_WoodsE", Vector2(79.5, 31.5))
	_add_deco_shelter(ysort, root, "StationShelter_Mine", Vector2(34.5, 19.5))
	_add_prop_obstacle(ysort, root, "Minecart_2", TEX_MINECART, Vector2(44.5, 23.0) * 16.0, Vector2(0, -10), Vector2(14, 12), Vector2(0, -2))

	_add_spawn(m["spawns"], root, "DefaultSpawn", _sv(Vector2(19.5, 12.0), ox, oy) * 16.0)
	_add_spawn(m["spawns"], root, "FromStation", Vector2(50.5 * 16.0, 59.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromHill", Vector2(95.5 * 16.0, 32.0 * 16.0))
	_add_spawn(m["spawns"], root, "FromSki", Vector2(49.5 * 16.0, 4.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromMine", _sv(Vector2(8.0, 9.2), ox, oy) * 16.0)
	_add_spawn(m["spawns"], root, "FromMinecart", _sv(Vector2(10.5, 10.6), ox, oy) * 16.0)

	_add_portal(m["portals"], root, "ToStationPath", Vector2(50.5 * 16.0, 63.5 * 16.0), "station_path", "FromWoods", Vector2(56, 16))
	_add_portal(m["portals"], root, "ToStarlightHill", Vector2(99.5 * 16.0, 32.0 * 16.0), "starlight_hill", "FromWoods")
	_add_portal(m["portals"], root, "ToTinySki", Vector2(49.5 * 16.0, 0.5 * 16.0), "tiny_ski", "FromWoods", Vector2(56, 16))

	_save_scene(root, "res://scenes/world/whispering_woods.tscn")

func _build_starlight_hill() -> void:
	var w := 100
	var h := 58
	var ox := 31
	var oy := 18
	var m := _create_base_map("starlight_hill", w, h, false)
	var root: Node2D = m["root"]
	var ground: TileMapLayer = m["ground"]
	var decor: TileMapLayer = m["decor"]
	var ysort: Node2D = m["ysort"]

	# West, south, and NE approach trails extended to map edges
	_paint_dirt_rect(ground, 0, 11 + oy, 20 + ox, 12 + oy)
	_paint_dirt_rect(ground, 18 + ox, 11 + oy, 20 + ox, h - 1)
	_paint_dirt_rect_off(ground, 26, 9, 32, 10, ox, oy)
	_paint_dirt_rect(ground, 31 + ox, 0, 32 + ox, 10 + oy)
	# Outer ridge trails leading to two scenic overlooks (continuous eastern path, no stub road)
	_paint_dirt_rect(ground, 13, 16, 14, 28)
	_paint_dirt_rect(ground, 80, 29, 81, 33)
	_paint_dirt_rect(ground, 64, 14, 82, 15)
	_paint_dirt_rect(ground, 80, 16, 81, 28)
	_apply_dirt_edges(ground, w, h)
	# Elevated stone scenic terrace (shifted)
	for y in range(4, 11):
		for x in range(13, 26):
			var is_edge := (y == 10 and (x < 18 or x > 20))
			ground.set_cell(_svi(x, y, ox, oy), 0, T_PLAT_EDGE if is_edge else T_PLAT_STONE)
	# West Overlook (x=10..18, y=10..15) and East Meadow Overlook (x=76..86, y=34..40)
	for y in range(10, 16):
		for x in range(10, 19):
			ground.set_cell(Vector2i(x, y), 0, T_PLAT_EDGE if y == 15 else T_PLAT_STONE)
	for y in range(34, 41):
		for x in range(76, 87):
			ground.set_cell(Vector2i(x, y), 0, T_PLAT_EDGE if y == 40 else T_PLAT_STONE)

	# Terrace lamps, flowerpots & hilltop wildflowers
	for lx in [13, 25]:
		decor.set_cell(_svi(lx, 9, ox, oy), 0, T_LAMP_BASE)
		decor.set_cell(_svi(lx, 8, ox, oy), 0, T_LAMP_HEAD)
	decor.set_cell(_svi(16, 9, ox, oy), 0, T_FLOWERPOT)
	decor.set_cell(_svi(22, 9, ox, oy), 0, T_FLOWERPOT)
	for pos in [Vector2i(7, 8), Vector2i(9, 15), Vector2i(28, 7), Vector2i(30, 13), Vector2i(25, 16), Vector2i(14, 16)]:
		decor.set_cell(pos + Vector2i(ox, oy), 0, T_PINK_FLW if pos.x % 2 == 0 else T_BLUE_FLW)
	for pos in [Vector2i(8, 22), Vector2i(20, 18), Vector2i(24, 40), Vector2i(38, 46),
			Vector2i(66, 44), Vector2i(78, 48), Vector2i(88, 22), Vector2i(90, 36)]:
		decor.set_cell(pos, 0, T_PINK_FLW if pos.x % 2 == 0 else T_BLUE_FLW)

	# Central octagonal wooden pavilion & symmetrical cherry trees (shifted)
	_add_pavilion(ysort, root, "WoodPavilion", _sv(Vector2(19.0, 6.8), ox, oy))
	_add_cherry(ysort, root, 1, _sv(Vector2(10.5, 6.0), ox, oy))
	_add_cherry(ysort, root, 2, _sv(Vector2(28.5, 6.0), ox, oy))
	_add_cherry(ysort, root, 3, _sv(Vector2(31.5, 15.5), ox, oy))
	_add_oak(ysort, root, 1, _sv(Vector2(6.0, 17.5), ox, oy))
	_add_oak(ysort, root, 2, _sv(Vector2(33.5, 8.5), ox, oy))
	_add_bush(ysort, root, 1, _sv(Vector2(11.5, 15.5), ox, oy))
	_add_bush(ysort, root, 2, _sv(Vector2(27.0, 15.5), ox, oy))

	_add_gatherable(ysort, root, "WinterFestivalStall", "hill_festival_stall", "facility", "festival_stall", "", Vector2(63.0, 30.75), 1, 0.0, "facility_festival_stall", "星光夜摊位", Vector2(0.85, 0.85))
	_add_scenic_bench(ysort, root, "HillBench", _sv(Vector2(23.2, 8.2), ox, oy), "bench_starlight_hill")
	_add_sign(ysort, root, "HillSign", _sv(Vector2(15.5, 11.2), ox, oy), "星光山丘\n← 微风松林 | 东北 ↑ 云顶滑雪场 | 南下 ↓ 村口老树与集市")

	_add_gatherable(ysort, root, "HillCampfire", "hill_campfire", "facility", "campfire", "", _sv(Vector2(16.0, 7.8), ox, oy), 1, 0.0, "facility_campfire", "在山丘篝火旁取暖", Vector2(0.75, 0.75))
	_add_animated_prop(ysort, root, "HillCampfireFlame", "res://assets/sprites/vfx/fire_02_strip4.png", 4, 8.0, _sv(Vector2(16.0, 6.5), ox, oy), Vector2(1.2, 1.2), 4)
	_add_gatherable(ysort, root, "HillCrystalVein", "hill_ore_crystal", "ore", "crystal", "crystal_gem", _sv(Vector2(5.5, 6.5), ox, oy), 1, 50.0, "", "开采山丘蓝晶矿", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "HillGoldVein", "hill_ore_gold", "ore", "gold", "gold_ore", _sv(Vector2(28.5, 4.2), ox, oy), 1, 50.0, "", "开采山顶金矿脉", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "HillDigSpot", "hill_dig_1", "dig", "", "gold_ore", _sv(Vector2(24.0, 13.5), ox, oy), 1, 40.0, "", "挖掘山顶闪光点")
	_add_tree_variant(ysort, root, "HillSpruce_1", "hill_spruce_1", "tree_spruce", _sv(Vector2(4.5, 14.0), ox, oy), "砍伐山坡云杉")
	_add_tree_variant(ysort, root, "HillSpruce_2", "hill_spruce_2", "tree_spruce", _sv(Vector2(34.5, 14.0), ox, oy), "砍伐山坡云杉")
	_add_tree_variant(ysort, root, "HillSapling_1", "hill_sapling_1", "tree_sapling", _sv(Vector2(13.5, 14.0), ox, oy), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "HillForestOak_1", "hill_forest_oak_1", "forest_oak", _sv(Vector2(26.5, 18.5), ox, oy), "砍伐深林橡树")
	_add_tree_variant(ysort, root, "HillTree_1", "hill_tree_1", "tree_01", _sv(Vector2(8.0, 4.5), ox, oy), "砍伐阔叶林木")
	_add_tree_variant(ysort, root, "HillTree_2", "hill_tree_2", "tree_02", _sv(Vector2(24.5, 2.5), ox, oy), "砍伐果木树", "apple_berry")
	_add_boulder(ysort, root, "HillBoulder_1", "hill_boulder_1", "boulder_med", _sv(Vector2(7.0, 10.0), ox, oy), "砸碎山坡巨石")
	_add_boulder(ysort, root, "HillBoulder_2", "hill_boulder_2", "iron_boulder", _sv(Vector2(35.0, 5.5), ox, oy), "砸碎含铁巨石")
	_add_boulder(ysort, root, "HillBoulder_3", "hill_boulder_3", "stone_ruin_pillar", _sv(Vector2(12.0, 18.0), ox, oy), "敲碎古石柱")
	_add_boulder(ysort, root, "HillBoulder_4", "hill_boulder_4", "rubble_stone", _sv(Vector2(25.5, 19.5), ox, oy), "砸碎山丘碎石")
	_add_bramble(ysort, root, "HillBramble_1", "hill_bramble_1", "bramble_bush", "wildflower", _sv(Vector2(10.0, 17.0), ox, oy), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "HillBramble_2", "hill_bramble_2", "round_shrub", "apple_berry", _sv(Vector2(29.5, 17.5), ox, oy), "挥剑修剪灌木丛")

	_add_flower(ysort, root, "hill_flower_1", _sv(Vector2(9.5, 9.2), ox, oy))
	_add_flower(ysort, root, "hill_flower_2", _sv(Vector2(28.5, 12.5), ox, oy))

	# Outer hilltop content: overlooks, lanterns, benches, crystal/gold veins, groves & ruins
	var ext_cherries_h := [Vector2(26, 8), Vector2(44, 8), Vector2(74, 8), Vector2(88, 12), Vector2(24, 44), Vector2(70, 48)]
	for i in range(ext_cherries_h.size()):
		_add_cherry(ysort, root, 4 + i, ext_cherries_h[i])
	var ext_oaks_h := [Vector2(6, 18), Vector2(10, 42), Vector2(22, 50), Vector2(40, 50), Vector2(68, 52), Vector2(88, 48), Vector2(92, 22)]
	for i in range(ext_oaks_h.size()):
		_add_oak(ysort, root, 3 + i, ext_oaks_h[i])
	_add_tree_variant(ysort, root, "HillSpruce_3", "hill_spruce_3", "tree_spruce", Vector2(28, 18), "砍伐山坡云杉")
	_add_tree_variant(ysort, root, "HillSpruce_4", "hill_spruce_4", "tree_spruce", Vector2(72, 20), "砍伐山坡云杉")
	_add_tree_variant(ysort, root, "HillSapling_2", "hill_sapling_2", "tree_sapling", Vector2(16, 36), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "HillSapling_3", "hill_sapling_3", "tree_sapling", Vector2(86, 30), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "HillForestOak_2", "hill_forest_oak_2", "forest_oak", Vector2(8, 52), "砍伐深林橡树")
	_add_tree_variant(ysort, root, "HillForestOak_3", "hill_forest_oak_3", "forest_oak", Vector2(92, 50), "砍伐深林橡树")
	_add_gatherable(ysort, root, "HillCrystalVein_2", "hill_ore_crystal_2", "ore", "crystal", "crystal_gem", Vector2(10.0, 20.0), 1, 50.0, "", "开采蓝晶矿", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "HillCrystalVein_3", "hill_ore_crystal_3", "ore", "crystal", "crystal_gem", Vector2(86.0, 10.0), 1, 50.0, "", "开采蓝晶矿", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "HillGoldVein_2", "hill_ore_gold_2", "ore", "gold", "gold_ore", Vector2(34.0, 44.0), 1, 50.0, "", "开采金矿脉", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "HillGoldVein_3", "hill_ore_gold_3", "ore", "gold", "gold_ore", Vector2(90.0, 42.0), 1, 50.0, "", "开采金矿脉", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "HillIronVein_1", "hill_ore_iron_1", "ore", "iron", "iron_ore", Vector2(18.0, 48.0), 1, 50.0, "", "开采黑铁矿", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "HillIronVein_2", "hill_ore_iron_2", "ore", "iron", "iron_ore", Vector2(72.0, 38.0), 1, 50.0, "", "开采黑铁矿", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "HillDigSpot_2", "hill_dig_2", "dig", "", "crystal_gem", Vector2(22.0, 16.0), 1, 40.0, "", "挖掘西坡闪光点")
	_add_gatherable(ysort, root, "HillDigSpot_3", "hill_dig_3", "dig", "", "gold_ore", Vector2(68.0, 22.0), 1, 40.0, "", "挖掘东坪闪光点")
	_add_gatherable(ysort, root, "HillDigSpot_4", "hill_dig_4", "dig", "", "iron_ore", Vector2(62.0, 46.0), 1, 40.0, "", "挖掘南坡闪光点")
	_add_boulder(ysort, root, "HillBoulder_5", "hill_boulder_5", "stone_ruin_pillar", Vector2(24, 14), "敲碎古石柱")
	_add_boulder(ysort, root, "HillBoulder_6", "hill_boulder_6", "iron_boulder", Vector2(54, 9), "砸碎含铁巨石")
	_add_boulder(ysort, root, "HillBoulder_7", "hill_boulder_7", "boulder_med", Vector2(88, 18), "砸碎山坡巨石")
	_add_boulder(ysort, root, "HillBoulder_8", "hill_boulder_8", "rubble_stone", Vector2(20, 38), "砸碎山丘碎石")
	_add_boulder(ysort, root, "HillBoulder_9", "hill_boulder_9", "stone_ruin_pillar", Vector2(76, 46), "敲碎古石柱")
	_add_boulder(ysort, root, "HillBoulder_10", "hill_boulder_10", "iron_rubble", Vector2(90, 34), "砸碎含铁碎石")
	_add_bramble(ysort, root, "HillBramble_3", "hill_bramble_3", "bramble_bush", "wildflower", Vector2(18, 22), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "HillBramble_4", "hill_bramble_4", "round_shrub", "apple_berry", Vector2(36, 12), "挥剑修剪灌木丛")
	_add_bramble(ysort, root, "HillBramble_5", "hill_bramble_5", "bramble_bush", "wildflower", Vector2(28, 38), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "HillBramble_6", "hill_bramble_6", "round_shrub", "apple_berry", Vector2(74, 24), "挥剑修剪灌木丛")
	_add_flower(ysort, root, "hill_flower_3", Vector2(20.0, 12.0))
	_add_flower(ysort, root, "hill_flower_4", Vector2(70.0, 12.0))
	_add_flower(ysort, root, "hill_flower_5", Vector2(30.0, 42.0))
	_add_flower(ysort, root, "hill_flower_6", Vector2(68.0, 42.0))
	_add_flower(ysort, root, "hill_flower_7", Vector2(88.0, 38.0))
	_add_stone_lantern(ysort, root, 1, Vector2(10.5, 10.5))
	_add_stone_lantern(ysort, root, 2, Vector2(18.0, 10.5))
	_add_stone_lantern(ysort, root, 3, Vector2(10.5, 14.5))
	_add_stone_lantern(ysort, root, 4, Vector2(76.5, 34.5))
	_add_stone_lantern(ysort, root, 5, Vector2(86.0, 34.5))
	_add_stone_lantern(ysort, root, 6, Vector2(76.5, 39.5))
	_add_scenic_bench(ysort, root, "HillBench_W", Vector2(16.8, 13.5), "bench_starlight_hill")
	_add_scenic_bench(ysort, root, "HillBench_E", Vector2(81.5, 39.2), "bench_starlight_hill")
	_add_pavilion(ysort, root, "WoodPavilion_HillW", Vector2(14.5, 12.0))
	_add_deco_campfire(ysort, root, "Campfire_HillW", Vector2(12.0, 13.5))
	_add_deco_cottage(ysort, root, "CottageObservatory", Vector2(81.5, 35.5))
	_add_deco_statue(ysort, root, "HeroStatue_HillE", Vector2(78.0, 38.5))
	_add_deco_campfire(ysort, root, "Campfire_HillE", Vector2(84.5, 38.5))

	_add_spawn(m["spawns"], root, "DefaultSpawn", _sv(Vector2(19.5, 11.5), ox, oy) * 16.0)
	_add_spawn(m["spawns"], root, "FromMarket", Vector2(808, 856))
	_add_spawn(m["spawns"], root, "FromWoods", Vector2(4.5 * 16.0, 30.0 * 16.0))
	_add_spawn(m["spawns"], root, "FromYard", Vector2(50.5 * 16.0, 53.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromSki", Vector2(62.5 * 16.0, 4.5 * 16.0))

	_add_portal(m["portals"], root, "ToWhisperingWoods", Vector2(0.5 * 16.0, 30.0 * 16.0), "whispering_woods", "FromHill")
	_add_portal(m["portals"], root, "ToWindmillMarket", Vector2(808, 920), "windmill_market", "FromHill", Vector2(56, 16))
	_add_portal(m["portals"], root, "ToTinySki", Vector2(62.5 * 16.0, 0.5 * 16.0), "tiny_ski", "FromHill", Vector2(56, 16))

	_save_scene(root, "res://scenes/world/starlight_hill.tscn")


func _build_mirror_lake() -> void:
	var w := 106
	var h := 64
	var ox := 33
	var oy := 20
	var m := _create_base_map("mirror_lake", w, h, false)
	var root: Node2D = m["root"]
	var ground: TileMapLayer = m["ground"]
	var decor: TileMapLayer = m["decor"]
	var ysort: Node2D = m["ysort"]

	# North & east roads extended + scenic outer lakeside loop trail
	_paint_dirt_rect(ground, 15 + ox, 0, 16 + ox, 7 + oy)
	_paint_dirt_rect_off(ground, 6, 7, 33, 8, ox, oy)
	_paint_dirt_rect_off(ground, 6, 8, 7, 15, ox, oy)
	_paint_dirt_rect_off(ground, 31, 8, 33, 15, ox, oy)
	_paint_dirt_rect(ground, 33 + ox, 11 + oy, w - 1, 12 + oy)
	# Outer lakeside loop trail
	_paint_dirt_rect(ground, 16, 12, 90, 13)
	_paint_dirt_rect(ground, 16, 54, 90, 55)
	_paint_dirt_rect(ground, 16, 14, 17, 53)
	_paint_dirt_rect(ground, 89, 14, 90, 53)
	_apply_dirt_edges(ground, w, h)

	# Core expansive animated lake (shifted) with 4-way scalloped grassy banks
	for y in range(10 + oy, 21 + oy):
		for x in range(10 + ox, 29 + ox):
			ground.set_cell(Vector2i(x, y), 0, T_WATER)
	for x in range(10 + ox, 29 + ox):
		ground.set_cell(Vector2i(x, 9 + oy), 0, T_BANK_TOP)
		ground.set_cell(Vector2i(x, 21 + oy), 0, T_BANK_BOT)
	for y in range(10 + oy, 21 + oy):
		ground.set_cell(Vector2i(9 + ox, y), 0, T_BANK_LEFT)
		ground.set_cell(Vector2i(29 + ox, y), 0, T_BANK_RIGHT)
	ground.set_cell(_svi(9, 9, ox, oy), 0, T_BANK_CORNER_NW)
	ground.set_cell(_svi(29, 9, ox, oy), 0, T_BANK_CORNER_NE)
	ground.set_cell(_svi(9, 21, ox, oy), 0, T_BANK_CORNER_SW)
	ground.set_cell(_svi(29, 21, ox, oy), 0, T_BANK_CORNER_SE)
	# Walkable wooden lakeside pier + shallow stepping stones (shifted)
	for x in range(9, 19):
		ground.set_cell(_svi(x, 14, ox, oy), 0, T_BRIDGE)
		ground.set_cell(_svi(x, 15, ox, oy), 0, T_BRIDGE)
	for x in range(10, 18):
		decor.set_cell(_svi(x, 13, ox, oy), 0, T_RAIL_TOP)
		decor.set_cell(_svi(x, 16, ox, oy), 0, T_RAIL_BOT)
	for x in range(19, 30):
		ground.set_cell(_svi(x, 15, ox, oy), 0, T_STEP_ST)
	_paint_dirt_rect_off(ground, 7, 14, 8, 15, ox, oy)
	_paint_dirt_rect_off(ground, 30, 15, 31, 15, ox, oy)

	# Outer West Lily Pond (x=10..22, y=35..45) with vertical wooden bridge at x=16..17
	for y in range(35, 46):
		for x in range(10, 23):
			ground.set_cell(Vector2i(x, y), 0, T_WATER)
	for x in range(10, 23):
		ground.set_cell(Vector2i(x, 34), 0, T_BANK_TOP)
		ground.set_cell(Vector2i(x, 46), 0, T_BANK_BOT)
	for y in range(35, 46):
		ground.set_cell(Vector2i(9, y), 0, T_BANK_LEFT)
		ground.set_cell(Vector2i(23, y), 0, T_BANK_RIGHT)
	ground.set_cell(Vector2i(9, 34), 0, T_BANK_CORNER_NW)
	ground.set_cell(Vector2i(23, 34), 0, T_BANK_CORNER_NE)
	ground.set_cell(Vector2i(9, 46), 0, T_BANK_CORNER_SW)
	ground.set_cell(Vector2i(23, 46), 0, T_BANK_CORNER_SE)
	for y in range(34, 47):
		ground.set_cell(Vector2i(16, y), 0, T_BRIDGE)
		ground.set_cell(Vector2i(17, y), 0, T_BRIDGE)

	# Outer Southeast Lotus Cove (x=72..86, y=42..51)
	for y in range(42, 52):
		for x in range(72, 87):
			ground.set_cell(Vector2i(x, y), 0, T_WATER)
	for x in range(72, 87):
		ground.set_cell(Vector2i(x, 41), 0, T_BANK_TOP)
		ground.set_cell(Vector2i(x, 52), 0, T_BANK_BOT)
	for y in range(42, 52):
		ground.set_cell(Vector2i(71, y), 0, T_BANK_LEFT)
		ground.set_cell(Vector2i(87, y), 0, T_BANK_RIGHT)
	ground.set_cell(Vector2i(71, 41), 0, T_BANK_CORNER_NW)
	ground.set_cell(Vector2i(87, 41), 0, T_BANK_CORNER_NE)
	ground.set_cell(Vector2i(71, 52), 0, T_BANK_CORNER_SW)
	ground.set_cell(Vector2i(87, 52), 0, T_BANK_CORNER_SE)

	# Waterside flowers & reeds/wheat tufts (core + outer)
	for pos in [Vector2i(8, 5), Vector2i(11, 5), Vector2i(27, 5), Vector2i(34, 8), Vector2i(35, 16), Vector2i(7, 19)]:
		decor.set_cell(pos + Vector2i(ox, oy), 0, T_BLUE_FLW if (pos.x + pos.y) % 2 == 0 else T_PINK_FLW)
	for pos in [Vector2i(8, 11), Vector2i(8, 18), Vector2i(30, 11), Vector2i(30, 19)]:
		decor.set_cell(pos + Vector2i(ox, oy), 0, T_WHEAT)
	for pos in [Vector2i(12, 16), Vector2i(28, 16), Vector2i(76, 16), Vector2i(84, 24),
			Vector2i(26, 48), Vector2i(62, 50), Vector2i(94, 44), Vector2i(94, 22)]:
		decor.set_cell(pos, 0, T_BLUE_FLW if (pos.x + pos.y) % 2 == 0 else T_PINK_FLW)

	# North shore pavilion, bench, sign, trees & wildflowers (shifted)
	_add_pavilion(ysort, root, "WoodPavilion", _sv(Vector2(23.5, 5.5), ox, oy))
	_add_scenic_bench(ysort, root, "LakeBench", _sv(Vector2(19.2, 6.0), ox, oy), "bench_mirror_lake")
	_add_sign(ysort, root, "LakeSign", _sv(Vector2(13.2, 6.5), ox, oy), "镜湖浅滩\n北返 ↑ 溪流花谷 | 东行 → 风车集市")

	_add_gatherable(ysort, root, "SummerFestivalStall", "lake_festival_stall", "facility", "festival_stall", "", Vector2(67.0, 26.0), 1, 0.0, "facility_festival_stall", "夏夜灯会摊位", Vector2(0.85, 0.85))
	_add_cherry(ysort, root, 1, _sv(Vector2(9.5, 4.8), ox, oy))
	_add_cherry(ysort, root, 2, _sv(Vector2(30.5, 5.2), ox, oy))
	_add_oak(ysort, root, 1, _sv(Vector2(4.0, 11.5), ox, oy))
	_add_oak(ysort, root, 2, _sv(Vector2(4.5, 20.5), ox, oy))
	_add_oak(ysort, root, 3, _sv(Vector2(35.5, 19.5), ox, oy))
	_add_bush(ysort, root, 1, _sv(Vector2(6.5, 17.5), ox, oy))
	_add_bush(ysort, root, 2, _sv(Vector2(34.5, 6.5), ox, oy))

	var boat := CORACLE_BOAT_SCENE.instantiate()
	boat.name = "CoracleBoat"
	boat.position = _sv(Vector2(18.5, 14.2), ox, oy) * 16.0
	boat.set("dock_pos", _sv(Vector2(18.5, 14.2), ox, oy) * 16.0)
	boat.set("land_exit_pos", _sv(Vector2(17.5, 14.5), ox, oy) * 16.0)
	boat.set("water_bounds", Rect2((10.8 + ox) * 16.0, (10.8 + oy) * 16.0, 17.4 * 16.0, 9.4 * 16.0))
	boat.set("dock_exit_rect", Rect2((9.0 + ox) * 16.0, (14.0 + oy) * 16.0, 10.0 * 16.0, 2.0 * 16.0))
	ysort.add_child(boat)
	boat.owner = root

	_add_gatherable(ysort, root, "LakeIsletChest", "lake_islet_chest", "chest", "water_chest", "crystal_gem", Vector2(57.5, 36.0), 1, 0.0, "", "开启湖心沉箱")
	_add_gatherable(ysort, root, "LakeFishSpot_1", "lake_fish_1", "fish_spot", "", "fish", _sv(Vector2(11.5, 10.5), ox, oy), 1, 12.0, "", "在北岸浅滩垂钓")
	_add_gatherable(ysort, root, "LakeFishSpot_2", "lake_fish_2", "fish_spot", "", "fish", _sv(Vector2(27.0, 20.75), ox, oy), 1, 12.0, "", "在南岸浅滩垂钓")
	_add_gatherable(ysort, root, "LakeFishSpot_3", "lake_fish_3", "fish_spot", "", "fish", _sv(Vector2(20.0, 10.5), ox, oy), 1, 12.0, "", "在湖堤边抛竿垂钓")
	_add_tree_variant(ysort, root, "LakeSpruce_1", "lake_spruce_1", "tree_spruce", _sv(Vector2(3.5, 6.0), ox, oy), "砍伐湖畔云杉")
	_add_tree_variant(ysort, root, "LakeSpruce_2", "lake_spruce_2", "tree_spruce", _sv(Vector2(36.5, 6.0), ox, oy), "砍伐湖畔云杉")
	_add_tree_variant(ysort, root, "LakeSapling_1", "lake_sapling_1", "tree_sapling", _sv(Vector2(26.5, 4.5), ox, oy), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "LakeForestOak_1", "lake_forest_oak_1", "forest_oak", _sv(Vector2(3.5, 16.5), ox, oy), "砍伐深林橡树")
	_add_tree_variant(ysort, root, "LakeTree_1", "lake_tree_1", "tree_01", _sv(Vector2(35.5, 16.0), ox, oy), "砍伐阔叶林木")
	_add_tree_variant(ysort, root, "LakeTree_2", "lake_tree_2", "tree_02", _sv(Vector2(6.5, 5.0), ox, oy), "砍伐果木树", "apple_berry")
	_add_boulder(ysort, root, "LakeBoulder_1", "lake_boulder_1", "rubble_stone", _sv(Vector2(7.5, 19.5), ox, oy), "砸碎湖畔碎石")
	_add_boulder(ysort, root, "LakeBoulder_2", "lake_boulder_2", "boulder_med", _sv(Vector2(32.5, 20.5), ox, oy), "砸碎灰岩巨石")
	_add_boulder(ysort, root, "LakeBoulder_3", "lake_boulder_3", "iron_rubble", _sv(Vector2(3.5, 8.5), ox, oy), "砸碎含铁碎石")
	_add_boulder(ysort, root, "LakeBoulder_4", "lake_boulder_4", "stone_ruin_pillar", _sv(Vector2(36.5, 9.0), ox, oy), "敲碎湖畔古石柱")
	_add_bramble(ysort, root, "LakeBramble_1", "lake_bramble_1", "bramble_bush", "wildflower", _sv(Vector2(5.5, 14.5), ox, oy), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "LakeBramble_2", "lake_bramble_2", "round_shrub", "apple_berry", _sv(Vector2(33.5, 5.5), ox, oy), "挥剑修剪灌木丛")
	_add_gatherable(ysort, root, "LakeSeashell", "lake_seashell_1", "forage", "seashell", "seashell", _sv(Vector2(29.8, 13.5), ox, oy), 1, 35.0, "", "拾取扇贝壳")
	_add_gatherable(ysort, root, "LakeStarfish", "lake_starfish_1", "forage", "starfish", "starfish", _sv(Vector2(8.5, 16.5), ox, oy), 1, 35.0, "", "拾取橙海星")
	_add_gatherable(ysort, root, "LakeDigSpot", "lake_dig_1", "dig", "", "seashell", _sv(Vector2(32.5, 17.5), ox, oy), 1, 40.0, "", "挖掘湖畔闪光点")
	var tex_crab := load("res://assets/sprites/props/sunnyside/crab_strip2.png") as Texture2D
	_add_farm_animal(ysort, root, "BeachCrab_1", tex_crab, _sv(Vector2(9.2, 19.5), ox, oy), 16.0, 2, "", "", "沙滩小蟹")
	_add_farm_animal(ysort, root, "BeachCrab_2", tex_crab, _sv(Vector2(29.8, 17.0), ox, oy), 14.0, 2, "", "", "沙滩小蟹")

	_add_flower(ysort, root, "lake_flower_1", _sv(Vector2(11.5, 6.2), ox, oy))
	_add_flower(ysort, root, "lake_flower_2", _sv(Vector2(34.5, 14.5), ox, oy))

	# Outer expanded lake district: ponds, fishing spots, seashells, groves, benches & lanterns
	var ext_oaks_l := [Vector2(8, 8), Vector2(26, 7), Vector2(40, 8), Vector2(68, 7), Vector2(96, 8), Vector2(8, 56), Vector2(36, 58), Vector2(98, 56)]
	for i in range(ext_oaks_l.size()):
		_add_oak(ysort, root, 4 + i, ext_oaks_l[i])
	var ext_cherries_l := [Vector2(22, 18), Vector2(34, 20), Vector2(74, 18), Vector2(84, 20), Vector2(28, 48), Vector2(64, 48)]
	for i in range(ext_cherries_l.size()):
		_add_cherry(ysort, root, 3 + i, ext_cherries_l[i])
	_add_tree_variant(ysort, root, "LakeSpruce_3", "lake_spruce_3", "tree_spruce", Vector2(26, 26), "砍伐湖畔云杉")
	_add_tree_variant(ysort, root, "LakeSpruce_4", "lake_spruce_4", "tree_spruce", Vector2(80, 26), "砍伐湖畔云杉")
	_add_tree_variant(ysort, root, "LakeSapling_2", "lake_sapling_2", "tree_sapling", Vector2(30, 38), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "LakeSapling_3", "lake_sapling_3", "tree_sapling", Vector2(96, 40), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "LakeForestOak_2", "lake_forest_oak_2", "forest_oak", Vector2(6, 26), "砍伐深林橡树")
	_add_tree_variant(ysort, root, "LakeForestOak_3", "lake_forest_oak_3", "forest_oak", Vector2(96, 22), "砍伐深林橡树")
	_add_gatherable(ysort, root, "LakeFishSpot_4", "lake_fish_4", "fish_spot", "", "fish", Vector2(12.5, 34.5), 1, 12.0, "", "在西莲塘垂钓")
	_add_gatherable(ysort, root, "LakeFishSpot_5", "lake_fish_5", "fish_spot", "", "fish", Vector2(20.5, 45.5), 1, 12.0, "", "在莲塘南岸垂钓")
	_add_gatherable(ysort, root, "LakeFishSpot_6", "lake_fish_6", "fish_spot", "", "fish", Vector2(75.5, 41.5), 1, 12.0, "", "在荷湾北岸垂钓")
	_add_gatherable(ysort, root, "LakeFishSpot_7", "lake_fish_7", "fish_spot", "", "fish", Vector2(83.5, 51.5), 1, 12.0, "", "在荷湾南岸垂钓")
	_add_gatherable(ysort, root, "LakeSeashell_2", "lake_seashell_2", "forage", "seashell", "seashell", Vector2(24.0, 40.0), 1, 35.0, "", "拾取扇贝壳")
	_add_gatherable(ysort, root, "LakeSeashell_3", "lake_seashell_3", "forage", "seashell", "seashell", Vector2(70.0, 46.0), 1, 35.0, "", "拾取扇贝壳")
	_add_gatherable(ysort, root, "LakeStarfish_2", "lake_starfish_2", "forage", "starfish", "starfish", Vector2(8.0, 40.0), 1, 35.0, "", "拾取橙海星")
	_add_gatherable(ysort, root, "LakeDigSpot_2", "lake_dig_2", "dig", "", "seashell", Vector2(28.0, 18.0), 1, 40.0, "", "挖掘北畔闪光点")
	_add_gatherable(ysort, root, "LakeDigSpot_3", "lake_dig_3", "dig", "", "crystal_gem", Vector2(76.0, 22.0), 1, 40.0, "", "挖掘东岸闪光点")
	_add_gatherable(ysort, root, "LakeDigSpot_4", "lake_dig_4", "dig", "", "starfish", Vector2(54.0, 50.0), 1, 40.0, "", "挖掘南湾闪光点")
	_add_boulder(ysort, root, "LakeBoulder_5", "lake_boulder_5", "boulder_med", Vector2(18, 8), "砸碎灰岩巨石")
	_add_boulder(ysort, root, "LakeBoulder_6", "lake_boulder_6", "iron_rubble", Vector2(36, 16), "砸碎含铁碎石")
	_add_boulder(ysort, root, "LakeBoulder_7", "lake_boulder_7", "rubble_stone", Vector2(68, 18), "砸碎湖畔碎石")
	_add_boulder(ysort, root, "LakeBoulder_8", "lake_boulder_8", "stone_ruin_pillar", Vector2(96, 14), "敲碎古石柱")
	_add_boulder(ysort, root, "LakeBoulder_9", "lake_boulder_9", "iron_boulder", Vector2(22, 58), "砸碎含铁巨石")
	_add_boulder(ysort, root, "LakeBoulder_10", "lake_boulder_10", "boulder_med", Vector2(66, 58), "砸碎南岸巨石")
	_add_bramble(ysort, root, "LakeBramble_3", "lake_bramble_3", "bramble_bush", "wildflower", Vector2(24, 22), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "LakeBramble_4", "lake_bramble_4", "round_shrub", "apple_berry", Vector2(78, 16), "挥剑修剪灌木丛")
	_add_bramble(ysort, root, "LakeBramble_5", "lake_bramble_5", "bramble_bush", "wildflower", Vector2(30, 50), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "LakeBramble_6", "lake_bramble_6", "round_shrub", "apple_berry", Vector2(94, 48), "挥剑修剪灌木丛")
	_add_flower(ysort, root, "lake_flower_3", Vector2(26.0, 16.0))
	_add_flower(ysort, root, "lake_flower_4", Vector2(72.0, 16.0))
	_add_flower(ysort, root, "lake_flower_5", Vector2(28.0, 44.0))
	_add_flower(ysort, root, "lake_flower_6", Vector2(68.0, 40.0))
	_add_stone_lantern(ysort, root, 1, Vector2(14.5, 33.0))
	_add_stone_lantern(ysort, root, 2, Vector2(18.5, 47.0))
	_add_stone_lantern(ysort, root, 3, Vector2(71.0, 40.0))
	_add_stone_lantern(ysort, root, 4, Vector2(88.0, 53.0))
	_add_scenic_bench(ysort, root, "LakeBench_W", Vector2(21.0, 32.0), "bench_mirror_lake")
	_add_scenic_bench(ysort, root, "LakeBench_SE", Vector2(78.0, 39.2), "bench_mirror_lake")
	_add_farm_animal(ysort, root, "BeachCrab_3", tex_crab, Vector2(25.0, 44.0), 14.0, 2, "", "", "沙滩小蟹")
	_add_farm_animal(ysort, root, "BeachCrab_4", tex_crab, Vector2(70.0, 49.0), 14.0, 2, "", "", "沙滩小蟹")

	# Lakeside resort, west pond boathouse & SE lotus cove tea terrace
	_add_deco_cottage(ysort, root, "CottageLakeview", Vector2(30.0, 19.5))
	_add_deco_well(ysort, root, "DecoWell_Lake", Vector2(36.0, 20.5))
	_add_deco_shelter(ysort, root, "StationShelter_LakeN", Vector2(72.0, 19.5))
	_add_stone_pad(ground, 24, 28, 33, 34)
	_add_pavilion(ysort, root, "WoodPavilion_PondW", Vector2(28.5, 31.5))
	_add_sheet4_building(ysort, root, "CabinBoathouse", 2, Vector2(29.5, 39.5))
	_add_deco_campfire(ysort, root, "Campfire_LakeW", Vector2(33.0, 42.5))
	_add_stone_pad(ground, 73, 35, 85, 40)
	_add_pavilion(ysort, root, "WoodPavilion_Lotus", Vector2(79.0, 37.5))

	_add_spawn(m["spawns"], root, "DefaultSpawn", _sv(Vector2(15.5, 7.5), ox, oy) * 16.0)
	_add_spawn(m["spawns"], root, "FromValley", Vector2(48.5 * 16.0, 4.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromMarket", Vector2(101.5 * 16.0, 32.0 * 16.0))
	_add_portal(m["portals"], root, "ToStreamValley", Vector2(48.5 * 16.0, 0.5 * 16.0), "stream_valley", "FromLake", Vector2(56, 16))
	_add_portal(m["portals"], root, "ToWindmillMarket", Vector2(105.5 * 16.0, 32.0 * 16.0), "windmill_market", "FromLake")

	_save_scene(root, "res://scenes/world/mirror_lake.tscn")


func _build_windmill_market() -> void:
	var w := 106
	var h := 64
	var ox := 33
	var oy := 20
	var m := _create_base_map("windmill_market", w, h, false)
	var root: Node2D = m["root"]
	var ground: TileMapLayer = m["ground"]
	var decor: TileMapLayer = m["decor"]
	var ysort: Node2D = m["ysort"]

	# Main roads extended to edges + outer village loop lanes
	_paint_dirt_rect(ground, 0, 11 + oy, 13 + ox, 12 + oy)
	_paint_dirt_rect(ground, 14 + ox, 0, 15 + ox, 8 + oy)
	_paint_dirt_rect(ground, 28 + ox, 11 + oy, w - 1, 12 + oy)
	_paint_dirt_rect(ground, 14, 14, 92, 15)
	_paint_dirt_rect(ground, 14, 52, 92, 53)
	_paint_dirt_rect(ground, 14, 16, 15, 51)
	_paint_dirt_rect(ground, 91, 16, 92, 51)
	_apply_dirt_edges(ground, w, h)

	# Cobblestone village market square (shifted)
	for y in range(8 + oy, 17 + oy):
		for x in range(13 + ox, 28 + ox):
			ground.set_cell(Vector2i(x, y), 0, T_PLAT_EDGE if y == 16 + oy else T_PLAT_STONE)

	# Core southeast golden wheat fields & flowerbeds (shifted)
	for y in range(16, 21):
		for x in range(29, 37):
			ground.set_cell(_svi(x, y, ox, oy), 0, T_SOIL if y == 16 else T_GRASS_A)
			decor.set_cell(_svi(x, y, ox, oy), 0, (T_PINK_FLW if x % 2 == 0 else T_BLUE_FLW) if y == 16 else T_WHEAT)
	for x in range(29, 37):
		decor.set_cell(_svi(x, 15, ox, oy), 0, T_FENCE_H)
	# Expanded golden wheat fields (SE & south)
	for y in range(44, 51):
		for x in range(64, 88):
			ground.set_cell(Vector2i(x, y), 0, T_SOIL if y == 44 else T_GRASS_A)
			decor.set_cell(Vector2i(x, y), 0, (T_PINK_FLW if x % 2 == 0 else T_BLUE_FLW) if y == 44 else T_WHEAT)
	for x in range(64, 88):
		decor.set_cell(Vector2i(x, 43), 0, T_FENCE_H)
	for y in range(46, 51):
		for x in range(36, 58):
			ground.set_cell(Vector2i(x, y), 0, T_SOIL if y == 46 else T_GRASS_A)
			decor.set_cell(Vector2i(x, y), 0, (T_PINK_FLW if x % 2 == 0 else T_BLUE_FLW) if y == 46 else T_WHEAT)
	for x in range(36, 58):
		decor.set_cell(Vector2i(x, 45), 0, T_FENCE_H)

	# Plaza crates, flowerpots & street lamps (shifted)
	for lx in [13, 27]:
		decor.set_cell(_svi(lx, 8, ox, oy), 0, T_LAMP_BASE)
		decor.set_cell(_svi(lx, 7, ox, oy), 0, T_LAMP_HEAD)
		decor.set_cell(_svi(lx, 15, ox, oy), 0, T_FLOWERPOT)
	decor.set_cell(_svi(18, 9, ox, oy), 0, T_CRATE)
	decor.set_cell(_svi(23, 9, ox, oy), 0, T_CRATE)
	decor.set_cell(_svi(18, 15, ox, oy), 0, T_FLOWERPOT)
	decor.set_cell(_svi(23, 15, ox, oy), 0, T_FLOWERPOT)
	# Outer flowerbeds & lane lamps
	for lx in [16, 89]:
		decor.set_cell(Vector2i(lx, 30), 0, T_LAMP_BASE)
		decor.set_cell(Vector2i(lx, 29), 0, T_LAMP_HEAD)
	for pos in [Vector2i(22, 18), Vector2i(32, 18), Vector2i(70, 18), Vector2i(82, 20),
			Vector2i(20, 42), Vector2i(26, 48), Vector2i(76, 22), Vector2i(96, 24), Vector2i(96, 44)]:
		decor.set_cell(pos, 0, T_PINK_FLW if (pos.x + pos.y) % 2 == 0 else T_BLUE_FLW)

	# Core windmill, stalls, blacksmith & 7 market plots (shifted)
	_add_windmill(ysort, root, "Windmill", _sv(Vector2(20.5, 8.2), ox, oy))
	_add_animated_prop(ysort, root, "WindmillSails", "res://assets/sprites/props/sunnyside/windmill_sails_strip9.png", 9, 8.0, _sv(Vector2(20.5, 4.8), ox, oy), Vector2(0.78, 0.78), 4)
	_add_gatherable(ysort, root, "MarketStall_1", "market_bakery", "facility", "bakery", "", _sv(Vector2(17.0, 10.8), ox, oy), 1, 0.0, "facility_stove", "面包坊 · 使用料理台")
	_add_gatherable(ysort, root, "MarketSeedShop", "market_seed_shop", "facility", "seed_shop", "", _sv(Vector2(17.0, 16.0), ox, oy), 1, 0.0, "facility_seed_shop", "在种子铺选购当季种子")
	_add_gatherable(ysort, root, "MarketStall_2", "market_fish_market", "facility", "fish_market", "", _sv(Vector2(25.5, 10.8), ox, oy), 1, 0.0, "facility_fish_market", "鱼市 · 查询渔获估价")
	_add_gatherable(ysort, root, "MinecartStation", "market_minecart", "facility", "minecart", "", _sv(Vector2(29.0, 10.8), ox, oy), 1, 0.0, "facility_minecart", "乘坐山谷矿车快线")

	_add_sunnyside_actor(
		ysort, root, "BlacksmithNPC", "blacksmith", "npc_blacksmith_hub", "找铁匠阿锻聊聊",
		_sv(Vector2(12.5, 9.2), ox, oy), "met_blacksmith"
	)
	_add_prop_obstacle(ysort, root, "Furnace", load("res://assets/sprites/props/sunnyside/furnace.png"), _sv(Vector2(7.5, 8.5), ox, oy) * 16.0, Vector2(0, -10), Vector2(24, 14), Vector2(0, -2))
	_add_animated_prop(ysort, root, "FurnaceFire", "res://assets/sprites/vfx/fire_01_strip4.png", 4, 8.0, _sv(Vector2(7.5, 7.8), ox, oy), Vector2(1.1, 1.1), 4)
	_add_gatherable(ysort, root, "Anvil", "market_anvil", "facility", "anvil", "", _sv(Vector2(9.5, 8.2), ox, oy), 1, 0.0, "facility_anvil", "使用铁匠锻造铁砧")
	_add_gatherable(ysort, root, "WaterTrough", "market_water_trough", "facility", "water_trough", "", _sv(Vector2(11.5, 8.2), ox, oy), 1, 0.0, "facility_trough", "从蓄水槽取用清泉")
	_add_gatherable(ysort, root, "RoofedWell", "market_well", "facility", "well_roofed", "", _sv(Vector2(10.25, 15.125), ox, oy), 1, 0.0, "facility_well", "从古井打取清泉")
	_add_gatherable(ysort, root, "HeroStatue", "market_hero_statue", "facility", "statue", "", _sv(Vector2(28.0, 8.2), ox, oy), 1, 0.0, "facility_statue", "瞻仰山谷英雄雕像")

	var market_crops: Array[String] = ["beetroot", "cauliflower", "kale", "parsnip", "potato", "radish", "wheat"]
	for i in range(market_crops.size()):
		var cid := market_crops[i]
		_add_market_plot(ysort, root, "market_plot_" + cid, cid, _sv(Vector2(17.0 + float(i) * 1.5, 18.5), ox, oy))
	_add_shipping_crate(ysort, root, "MarketShippingCrate", _sv(Vector2(28.75, 14.75), ox, oy))

	_add_gatherable(ysort, root, "AutumnFestivalStall", "market_festival_stall", "facility", "festival_stall", "", Vector2(67.5, 35.375), 1, 0.0, "facility_festival_stall", "丰收祭摊位", Vector2(0.85, 0.85))
	_add_scenic_bench(ysort, root, "MarketBench", _sv(Vector2(20.5, 14.5), ox, oy), "bench_windmill_market")
	_add_gatherable(ysort, root, "MarketQuestBoard", "market_quest_board", "facility", "quest_board", "", _sv(Vector2(23.0, 13.0), ox, oy), 1, 0.0, "facility_quest_board", "查看今日委托板")
	_add_sign(ysort, root, "MarketSign", _sv(Vector2(11.5, 10.0), ox, oy), "风车集市\n← 镜湖 | 北 ↑ 村口、庭院与山丘 | 南 ↓ 小镇货运路")

	_add_oak(ysort, root, 1, _sv(Vector2(6.5, 6.5), ox, oy))
	_add_oak(ysort, root, 2, _sv(Vector2(8.0, 18.5), ox, oy))
	_add_cherry(ysort, root, 1, _sv(Vector2(31.5, 6.5), ox, oy))
	_add_cherry(ysort, root, 2, _sv(Vector2(13.5, 21.5), ox, oy))
	_add_bush(ysort, root, 1, _sv(Vector2(10.5, 6.5), ox, oy))
	_add_bush(ysort, root, 2, _sv(Vector2(29.5, 9.0), ox, oy))
	_add_tree_variant(ysort, root, "MarketSpruce_1", "market_spruce_1", "tree_spruce", _sv(Vector2(4.0, 5.5), ox, oy), "砍伐集市云杉")
	_add_tree_variant(ysort, root, "MarketSapling_1", "market_sapling_1", "tree_sapling", _sv(Vector2(36.0, 6.5), ox, oy), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "MarketForestOak_1", "market_forest_oak_1", "forest_oak", _sv(Vector2(4.0, 17.5), ox, oy), "砍伐深林橡树")
	_add_tree_variant(ysort, root, "MarketTree_1", "market_tree_1", "tree_01", _sv(Vector2(10.5, 19.5), ox, oy), "砍伐阔叶林木")
	_add_tree_variant(ysort, root, "MarketTree_2", "market_tree_2", "tree_02", _sv(Vector2(34.5, 9.0), ox, oy), "砍伐果木树", "apple_berry")
	_add_boulder(ysort, root, "MarketBoulder_1", "market_boulder_1", "rubble_stone", _sv(Vector2(5.5, 15.0), ox, oy), "砸碎集市旁碎石")
	_add_boulder(ysort, root, "MarketBoulder_2", "market_boulder_2", "boulder_med", _sv(Vector2(37.5, 15.0), ox, oy), "砸碎麦田旁巨石")
	_add_boulder(ysort, root, "MarketBoulder_3", "market_boulder_3", "iron_rubble", _sv(Vector2(3.5, 9.0), ox, oy), "砸碎含铁碎石")
	_add_bramble(ysort, root, "MarketBramble_1", "market_bramble_1", "bramble_bush", "wildflower", _sv(Vector2(5.5, 19.5), ox, oy), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "MarketBramble_2", "market_bramble_2", "round_shrub", "apple_berry", _sv(Vector2(37.5, 18.5), ox, oy), "挥剑修剪灌木丛")

	_add_flower(ysort, root, "market_flower_1", _sv(Vector2(9.5, 14.5), ox, oy))
	_add_flower(ysort, root, "market_flower_2", _sv(Vector2(27.5, 20.8), ox, oy))

	# Outer expanded village market content: green pavilion, orchards, groves, boulders & lanterns
	_add_pavilion(ysort, root, "MarketSouthPavilion", Vector2(24.0, 44.0))
	var ext_oaks_m := [Vector2(8, 8), Vector2(28, 8), Vector2(64, 8), Vector2(96, 9), Vector2(8, 57), Vector2(28, 58), Vector2(76, 58), Vector2(97, 56)]
	for i in range(ext_oaks_m.size()):
		_add_oak(ysort, root, 3 + i, ext_oaks_m[i])
	var ext_cherries_m := [Vector2(22, 22), Vector2(36, 20), Vector2(68, 20), Vector2(88, 20.5), Vector2(86, 26), Vector2(20, 38)]
	for i in range(ext_cherries_m.size()):
		_add_cherry(ysort, root, 3 + i, ext_cherries_m[i])
	_add_tree_variant(ysort, root, "MarketSpruce_2", "market_spruce_2", "tree_spruce", Vector2(26, 26), "砍伐集市云杉")
	_add_tree_variant(ysort, root, "MarketSpruce_3", "market_spruce_3", "tree_spruce", Vector2(98, 24), "砍伐集市云杉")
	_add_tree_variant(ysort, root, "MarketSapling_2", "market_sapling_2", "tree_sapling", Vector2(30, 38), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "MarketSapling_3", "market_sapling_3", "tree_sapling", Vector2(96, 40), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "MarketTree_3", "market_tree_3", "tree_02", Vector2(72, 27), "砍伐果木树", "apple_berry")
	_add_tree_variant(ysort, root, "MarketTree_4", "market_tree_4", "tree_02", Vector2(87, 27.5), "砍伐果木树", "apple_berry")
	_add_tree_variant(ysort, root, "MarketForestOak_2", "market_forest_oak_2", "forest_oak", Vector2(8, 26), "砍伐深林橡树")
	_add_tree_variant(ysort, root, "MarketForestOak_3", "market_forest_oak_3", "forest_oak", Vector2(98, 46), "砍伐深林橡树")
	_add_boulder(ysort, root, "MarketBoulder_4", "market_boulder_4", "boulder_med", Vector2(18, 9), "砸碎灰岩巨石")
	_add_boulder(ysort, root, "MarketBoulder_5", "market_boulder_5", "iron_rubble", Vector2(38, 10), "砸碎含铁碎石")
	_add_boulder(ysort, root, "MarketBoulder_6", "market_boulder_6", "rubble_stone", Vector2(60, 10), "砸碎路旁碎石")
	_add_boulder(ysort, root, "MarketBoulder_7", "market_boulder_7", "iron_boulder", Vector2(96, 15), "砸碎含铁巨石")
	_add_boulder(ysort, root, "MarketBoulder_8", "market_boulder_8", "boulder_med", Vector2(8, 44), "砸碎西坡巨石")
	_add_boulder(ysort, root, "MarketBoulder_9", "market_boulder_9", "rubble_stone", Vector2(34, 56), "砸碎南路碎石")
	_add_boulder(ysort, root, "MarketBoulder_10", "market_boulder_10", "iron_rubble", Vector2(66, 56), "砸碎含铁碎石")
	_add_boulder(ysort, root, "MarketBoulder_11", "market_boulder_11", "boulder_med", Vector2(96, 50), "砸碎东角巨石")
	_add_bramble(ysort, root, "MarketBramble_3", "market_bramble_3", "bramble_bush", "wildflower", Vector2(20, 26), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "MarketBramble_4", "market_bramble_4", "round_shrub", "apple_berry", Vector2(62, 18), "挥剑修剪灌木丛")
	_add_bramble(ysort, root, "MarketBramble_5", "market_bramble_5", "bramble_bush", "wildflower", Vector2(28, 48), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "MarketBramble_6", "market_bramble_6", "round_shrub", "apple_berry", Vector2(86, 40), "挥剑修剪灌木丛")
	_add_gatherable(ysort, root, "MarketDigSpot_1", "market_dig_1", "dig", "", "iron_ore", Vector2(26.0, 22.0), 1, 40.0, "", "挖掘北坪闪光点")
	_add_gatherable(ysort, root, "MarketDigSpot_2", "market_dig_2", "dig", "", "gold_ore", Vector2(76.0, 18.0), 1, 40.0, "", "挖掘果园闪光点")
	_add_gatherable(ysort, root, "MarketDigSpot_3", "market_dig_3", "dig", "", "rock", Vector2(26.0, 48.0), 1, 40.0, "", "挖掘村坪闪光点")
	_add_gatherable(ysort, root, "MarketDigSpot_4", "market_dig_4", "dig", "", "iron_ore", Vector2(60.0, 48.0), 1, 40.0, "", "挖掘麦田闪光点")
	_add_flower(ysort, root, "market_flower_3", Vector2(28.0, 18.0))
	_add_flower(ysort, root, "market_flower_4", Vector2(72.0, 16.0))
	_add_flower(ysort, root, "market_flower_5", Vector2(24.0, 38.0))
	_add_flower(ysort, root, "market_flower_6", Vector2(36.0, 42.0))
	_add_flower(ysort, root, "market_flower_7", Vector2(84.0, 38.0))
	_add_stone_lantern(ysort, root, 1, Vector2(18.0, 41.0))
	_add_stone_lantern(ysort, root, 2, Vector2(30.0, 41.0))
	_add_stone_lantern(ysort, root, 3, Vector2(13.0, 13.0))
	_add_stone_lantern(ysort, root, 4, Vector2(93.0, 13.0))
	_add_stone_lantern(ysort, root, 5, Vector2(13.0, 51.0))
	_add_stone_lantern(ysort, root, 6, Vector2(93.0, 51.0))
	_add_scenic_bench(ysort, root, "MarketBench_SW", Vector2(24.0, 48.0), "bench_windmill_market")
	_add_scenic_bench(ysort, root, "MarketBench_NE", Vector2(76.0, 22.0), "bench_windmill_market")
	_add_scenic_bench(ysort, root, "MarketBench_SE", Vector2(62.0, 44.0), "bench_windmill_market")

	# Full pastoral market village architecture
	for house in [["Mei", "mei_home", Vector2(498, 354)], ["Xing", "xing_home", Vector2(254, 350)]]:
		var door = load("res://scripts/entities/house_door.gd").new()
		door.name = house[0] + "Door"
		door.action = house[1]
		door.position = house[2]
		ysort.add_child(door)
		door.owner = root
		_add_spawn(m["spawns"], root, "From" + house[0], house[2] + Vector2(0, 16))
	_add_deco_well(ysort, root, "DecoWell_North", Vector2(75.0, 22.5))
	_add_windmill(ysort, root, "Windmill_East", Vector2(82.0, 21.5))
	_add_animated_prop(ysort, root, "WindmillSails_East", "res://assets/sprites/props/sunnyside/windmill_sails_strip9.png", 9, 8.0, Vector2(82.0, 18.1), Vector2(0.78, 0.78), 4)
	_add_sheet4_building(ysort, root, "CabinArtisan", 2, Vector2(24.0, 27.5))
	_add_sheet4_building(ysort, root, "RootCellar_Market", 3, Vector2(32.0, 27.5), 74.0)
	_add_deco_campfire(ysort, root, "Campfire_MarketW", Vector2(28.0, 35.5))
	_add_sheet4_building(ysort, root, "GreenhouseMarket", 0, Vector2(79.0, 37.0), 82.0)
	_add_deco_stall(ysort, root, "MarketStall_East1", Vector2(72.0, 37.5))
	ysort.get_node("MarketStall_East1").set_script(preload("res://scripts/entities/market_tea_stall.gd"))
	_add_deco_stall(ysort, root, "MarketStall_East2", Vector2(85.5, 37.5))
	_add_deco_bin(ysort, root, "ProduceBin_Mkt", Vector2(75.0, 38.5))
	_add_stone_pad(ground, 19, 42, 29, 48)
	_add_deco_well(ysort, root, "DecoWell_SW", Vector2(28.0, 46.0))

	_add_spawn(m["spawns"], root, "DefaultSpawn", _sv(Vector2(20.5, 12.8), ox, oy) * 16.0)
	_add_spawn(m["spawns"], root, "FromValley", Vector2(72, 232))
	_add_spawn(m["spawns"], root, "FromHill", Vector2(760, 72))
	_add_spawn(m["spawns"], root, "FromYard", Vector2(1040, 240))
	_add_spawn(m["spawns"], root, "FromMill", Vector2(856, 478))
	_add_spawn(m["spawns"], root, "FromBakery", Vector2(826, 507))
	_add_spawn(m["spawns"], root, "FromSmithy", Vector2(690, 426))
	_add_spawn(m["spawns"], root, "FromSeeds", Vector2(826, 581))
	for shop in [["SmithDoor", "market_smithy", Vector2(690, 410)], ["SeedsDoor", "market_seeds", Vector2(826, 565)]]:
		var entrance = load("res://scripts/entities/trade_door.gd").new()
		entrance.name = shop[0]
		entrance.action = shop[1]
		entrance.position = shop[2]
		ysort.add_child(entrance)
		entrance.owner = root
	# Market interiors are authored separately. Keep the street counters.
	var bakery_door = load("res://scenes/entities/bakery_door.tscn").instantiate()
	bakery_door.position = Vector2(826, 490)
	ysort.add_child(bakery_door)
	bakery_door.owner = root
	_add_spawn(m["spawns"], root, "FromLake", Vector2(4.5 * 16.0, 32.0 * 16.0))
	_add_spawn(m["spawns"], root, "FromCity", Vector2(760, 952))
	_add_spawn(m["spawns"], root, "FromMinecart", _sv(Vector2(29.0, 12.2), ox, oy) * 16.0)

	_add_portal(m["portals"], root, "ToCottageYard", Vector2(1104, 232), "cottage_yard", "FromMarket", Vector2(32, 38))
	_add_portal(m["portals"], root, "ToMirrorLake", Vector2(0.5 * 16.0, 32.0 * 16.0), "mirror_lake", "FromMarket")
	_add_portal(m["portals"], root, "ToTinyCity", Vector2(760, 1016), "tiny_city", "FromMarket", Vector2(56, 16))
	_add_portal(m["portals"], root, "ToStreamValley", Vector2(8, 232), "stream_valley", "FromMarket", Vector2(16, 56))
	_add_portal(m["portals"], root, "ToStarlightHill", Vector2(760, 8), "starlight_hill", "FromMarket", Vector2(56, 16))

	_save_scene(root, "res://scenes/world/windmill_market.tscn")


func _build_cottage_interior() -> void:
	var w := 48
	var h := 34
	var m := _create_16px_map("cottage_interior", w, h, TILESET_INTERIOR_RES, true, true)
	var root: Node2D = m["root"]
	var ground: TileMapLayer = m["ground"]
	var decor: TileMapLayer = m["decor"]
	var ysort: Node2D = m["ysort"]

	for y in range(h):
		for x in range(w):
			ground.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))

	# Warm timber walls along top (rows 0..1) with 6 sunlit windows
	var win_starts := [6, 13, 20, 27, 34, 41]
	for x in range(w):
		if x in win_starts:
			ground.set_cell(Vector2i(x, 0), 0, Vector2i(2, 0))
			ground.set_cell(Vector2i(x, 1), 0, Vector2i(2, 1))
		elif (x - 1) in win_starts:
			ground.set_cell(Vector2i(x, 0), 0, Vector2i(3, 0))
			ground.set_cell(Vector2i(x, 1), 0, Vector2i(3, 1))
		else:
			ground.set_cell(Vector2i(x, 0), 0, Vector2i(1, 0))
			ground.set_cell(Vector2i(x, 1), 0, Vector2i(1, 1))

	for y in range(2, h):
		ground.set_cell(Vector2i(0, y), 0, Vector2i(1, 1))
		if y != 16 and y != 17 and y != 18:
			ground.set_cell(Vector2i(w - 1, y), 0, Vector2i(1, 1))
	for x in range(w):
		if x != 23 and x != 24:
			ground.set_cell(Vector2i(x, h - 1), 0, Vector2i(1, 1))

	# Interior solid oak partition walls dividing the manor into 6 cozy rooms with wide open doorways
	for y in range(2, h - 1):
		if not ((y >= 8 and y <= 12) or (y >= 22 and y <= 26)):
			ground.set_cell(Vector2i(16, y), 0, Vector2i(1, 1))
			ground.set_cell(Vector2i(31, y), 0, Vector2i(1, 1))
	for x in range(1, w - 1):
		if x == 16 or x == 31:
			continue
		if x >= 7 and x <= 10:
			continue
		if x >= 21 and x <= 26:
			continue
		if x >= 37 and x <= 40:
			continue
		ground.set_cell(Vector2i(x, 15), 0, Vector2i(1, 1))

	# Cozy room rugs (children of root before YSortRoot so they stay below furniture/player)
	var rugs := [
		["RugCrimson", Vector2(24.0, 21.5), Vector2(2.8, 1.8)],
		["RugCrimson_2", Vector2(6.5, 7.0), Vector2(2.0, 1.5)],
		["RugCrimson_Lib", Vector2(24.0, 9.0), Vector2(2.2, 1.4)],
		["RugCrimson_3", Vector2(39.5, 9.0), Vector2(2.2, 1.4)],
		["RugCrimson_SW", Vector2(8.0, 24.5), Vector2(2.0, 1.3)],
		["RugCrimson_SE", Vector2(39.5, 24.5), Vector2(2.0, 1.3)],
	]
	for rg in rugs:
		_add_simple_prop(root, root, rg[0], "res://assets/sprites/interior/rug_crimson.png", rg[1], Vector2.ZERO, rg[2], 0)
		root.move_child(root.get_node(rg[0]), ysort.get_index())

	_add_simple_prop(ysort, root, "WallPainting", "res://assets/sprites/interior/wall_painting.png", Vector2(24.0, 1.3), Vector2.ZERO, Vector2(1.4, 1.4), 1)
	var pot_positions := [
		Vector2(2.5, 2.5), Vector2(14.5, 2.5), Vector2(17.8, 2.5), Vector2(30.2, 2.5),
		Vector2(33.2, 2.5), Vector2(45.5, 2.5), Vector2(2.5, 17.2), Vector2(14.5, 17.2),
		Vector2(20.5, 31.0), Vector2(27.5, 31.0), Vector2(2.5, 31.0), Vector2(45.5, 26.0),
	]
	for i in range(pot_positions.size()):
		_add_simple_prop(ysort, root, "PottedSunflower_%d" % (i + 1), "res://assets/sprites/interior/potted_sunflower.png", pot_positions[i])

	var chair_l := CHAIR_SCENE.instantiate()
	chair_l.name = "WoodChair_1"
	chair_l.position = Vector2(21.8 * 16.0, 21.5 * 16.0)
	chair_l.set("seat_facing", "right")
	ysort.add_child(chair_l)
	chair_l.owner = root
	var chair_r := CHAIR_SCENE.instantiate()
	chair_r.name = "WoodChair_2"
	chair_r.position = Vector2(26.2 * 16.0, 21.5 * 16.0)
	chair_r.set("seat_facing", "left")
	ysort.add_child(chair_r)
	chair_r.owner = root
	var chair_3 := CHAIR_SCENE.instantiate()
	chair_3.name = "WoodChair_3"
	chair_3.position = Vector2(37.2 * 16.0, 9.0 * 16.0)
	chair_3.set("seat_facing", "right")
	ysort.add_child(chair_3)
	chair_3.owner = root
	var chair_4 := CHAIR_SCENE.instantiate()
	chair_4.name = "WoodChair_4"
	chair_4.position = Vector2(41.8 * 16.0, 9.0 * 16.0)
	chair_4.set("seat_facing", "left")
	ysort.add_child(chair_4)
	chair_4.owner = root

	# Interactive cozy manor furniture (original named nodes preserved)
	_add_gatherable(ysort, root, "BedRed", "interior_bed", "facility", "bed_red", "", Vector2(6.5, 5.5), 1, 0.0, "facility_bed", "在红格暖床小憩")
	_add_gatherable(ysort, root, "Wardrobe", "interior_wardrobe", "facility", "wardrobe", "", Vector2(12.5, 4.5), 1, 0.0, "facility_wardrobe", "打开换装衣橱")
	_add_gatherable(ysort, root, "Bookshelf", "interior_bookshelf", "facility", "bookshelf", "", Vector2(20.5, 4.5), 1, 0.0, "open_backpack", "翻阅物产图鉴书架")
	_add_gatherable(ysort, root, "DiningTable", "interior_table", "facility", "dining_table", "", Vector2(24.0, 21.5), 1, 0.0, "facility_stove", "田园料理餐桌")
	_add_gatherable(ysort, root, "RetroTV", "interior_tv", "facility", "retro_tv", "", Vector2(24.0, 17.2), 1, 0.0, "facility_tv", "打开复古电视机")

	# Decorative room-completing furniture (bedroom, library, sunroom, parlor, foyer)
	_add_deco_furniture(ysort, root, "Bookshelf_Bed", TEX_BOOKSHELF, Vector2(3.5, 4.5), Vector2(1.0, 1.0), Vector2(24, 14), Vector2(0, -2), Vector2(0, -10))
	_add_deco_furniture(ysort, root, "TeaTable_Bed", TEX_TEA_TABLE, Vector2(10.5, 5.8), Vector2(0.32, 0.32), Vector2(24, 14), Vector2(0, 0), Vector2(0, -8))
	_add_deco_furniture(ysort, root, "Bookshelf_Lib2", TEX_BOOKSHELF, Vector2(27.5, 4.5), Vector2(1.0, 1.0), Vector2(24, 14), Vector2(0, -2), Vector2(0, -10))
	_add_deco_furniture(ysort, root, "Bookshelf_Lib3", TEX_BOOKSHELF, Vector2(18.2, 4.5), Vector2(1.0, 1.0), Vector2(24, 14), Vector2(0, -2), Vector2(0, -10))
	_add_deco_furniture(ysort, root, "Bookshelf_Lib4", TEX_BOOKSHELF, Vector2(29.8, 4.5), Vector2(1.0, 1.0), Vector2(24, 14), Vector2(0, -2), Vector2(0, -10))
	_add_deco_furniture(ysort, root, "TeaTable_Lib", TEX_TEA_TABLE, Vector2(24.0, 9.0), Vector2(0.42, 0.42), Vector2(32, 16), Vector2(0, 0), Vector2(0, -10))
	_add_deco_furniture(ysort, root, "TeaTable_Sun", TEX_TEA_TABLE, Vector2(39.5, 9.0), Vector2(0.45, 0.45), Vector2(36, 16), Vector2(0, 0), Vector2(0, -10))
	_add_deco_furniture(ysort, root, "TeaTable_SW", TEX_TEA_TABLE, Vector2(8.0, 24.5), Vector2(0.34, 0.34), Vector2(26, 14), Vector2(0, 0), Vector2(0, -8))
	_add_deco_furniture(ysort, root, "Wardrobe_Pantry", TEX_WARDROBE, Vector2(4.0, 18.0), Vector2(1.0, 1.0), Vector2(18, 14), Vector2(0, -2), Vector2(0, -10))
	_add_deco_furniture(ysort, root, "Bookshelf_Pantry", TEX_BOOKSHELF, Vector2(12.0, 18.0), Vector2(1.0, 1.0), Vector2(24, 14), Vector2(0, -2), Vector2(0, -10))
	_add_deco_furniture(ysort, root, "TeaTable_SE", TEX_TEA_TABLE, Vector2(39.5, 24.5), Vector2(0.34, 0.34), Vector2(26, 14), Vector2(0, 0), Vector2(0, -8))
	_add_deco_furniture(ysort, root, "Wardrobe_SE", TEX_WARDROBE, Vector2(43.5, 29.0), Vector2(1.0, 1.0), Vector2(18, 14), Vector2(0, -2), Vector2(0, -10))

	decor.set_cell(Vector2i(23, h - 1), 0, Vector2i(0, 0))
	decor.set_cell(Vector2i(24, h - 1), 0, Vector2i(0, 0))

	_add_spawn(m["spawns"], root, "DefaultSpawn", Vector2(24.0 * 16.0, 28.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromYard", Vector2(24.0 * 16.0, 29.0 * 16.0))
	_add_spawn(m["spawns"], root, "FromFarm", Vector2(42.5 * 16.0, 17.5 * 16.0))

	_add_portal(m["portals"], root, "ToCottageYard", Vector2(24.0 * 16.0, 33.4 * 16.0), "cottage_yard", "FromInterior", Vector2(44, 16))
	_add_portal(m["portals"], root, "ToFarmGarden", Vector2(47.4 * 16.0, 17.5 * 16.0), "cottage_yard", "FromInteriorFarm", Vector2(16, 40))

	_save_scene(root, "res://scenes/world/cottage_interior.tscn")


func _paint_city_building(ground: TileMapLayer, x0: int, y0: int, w_tiles: int, door_dx: int, tan_variant: bool) -> void:
	var c_off := 6 if tan_variant else 0
	for dx in range(w_tiles):
		var col := c_off + 1
		if dx == 0:
			col = c_off
		elif dx == w_tiles - 1:
			col = c_off + 2
		ground.set_cell(Vector2i(x0 + dx, y0), 0, Vector2i(col, 0))
		ground.set_cell(Vector2i(x0 + dx, y0 + 1), 0, Vector2i(col, 1))
		ground.set_cell(Vector2i(x0 + dx, y0 + 2), 0, Vector2i(col, 2))
		var wall_c := c_off + 1
		var bot_c := c_off + 1
		if dx == 0:
			wall_c = c_off
			bot_c = c_off
		elif dx == w_tiles - 1:
			wall_c = c_off + 2
			bot_c = c_off + 2
		elif dx == door_dx:
			wall_c = c_off + 3
			bot_c = c_off + 4
		elif dx == door_dx + 1 and not tan_variant:
			wall_c = c_off + 5
			bot_c = c_off + 5
		ground.set_cell(Vector2i(x0 + dx, y0 + 3), 0, Vector2i(wall_c, 3))
		ground.set_cell(Vector2i(x0 + dx, y0 + 4), 0, Vector2i(bot_c, 4))


func _build_tiny_city() -> void:
	var w := 100
	var h := 58
	var ox := 31
	var oy := 18
	var m := _create_16px_map("tiny_city", w, h, TILESET_CITY_RES, false, true)
	var root: Node2D = m["root"]
	var ground: TileMapLayer = m["ground"]
	var decor: TileMapLayer = m["decor"]
	var ysort: Node2D = m["ysort"]

	# Light-grey stone sidewalk base across city
	for y in range(h):
		for x in range(w):
			var tile := Vector2i(5, 7) if (x + y) % 5 == 0 else Vector2i(4, 7)
			ground.set_cell(Vector2i(x, y), 0, tile)

	# Extended east-west avenue (y = 28..30) + north-south street (x = 49..50)
	for x in range(w):
		ground.set_cell(Vector2i(x, 10 + oy), 0, Vector2i(1, 5))
		ground.set_cell(Vector2i(x, 11 + oy), 0, Vector2i(4, 5))
		ground.set_cell(Vector2i(x, 12 + oy), 0, Vector2i(1, 6))
	for y in range(6, 52):
		if y < 10 + oy or y > 12 + oy:
			ground.set_cell(Vector2i(18 + ox, y), 0, Vector2i(1, 5))
			ground.set_cell(Vector2i(19 + ox, y), 0, Vector2i(2, 5))
	# Crosswalks along full avenue
	for cx in [16, 10 + ox, 27 + ox, 83]:
		for cy in [10 + oy, 11 + oy, 12 + oy]:
			ground.set_cell(Vector2i(cx, cy), 0, Vector2i(4, 6))

	# Core 4 shop buildings (shifted) + extended street blocks + southern block row
	_paint_city_building(ground, 4 + ox, 2 + oy, 6, 2, false)
	_paint_city_building(ground, 12 + ox, 2 + oy, 5, 2, true)
	_paint_city_building(ground, 21 + ox, 2 + oy, 6, 2, false)
	_paint_city_building(ground, 29 + ox, 2 + oy, 5, 2, true)
	# Extended main street shops (west & east wings)
	_paint_city_building(ground, 9, 20, 6, 2, false)
	_paint_city_building(ground, 17, 20, 5, 2, true)
	_paint_city_building(ground, 24, 20, 6, 2, false)
	_paint_city_building(ground, 70, 20, 6, 2, false)
	_paint_city_building(ground, 78, 20, 5, 2, true)
	_paint_city_building(ground, 85, 20, 6, 2, false)
	# Complete southern shop avenue (8 harmonious buildings matching the north boulevard)
	_paint_city_building(ground, 10, 43, 6, 2, true)
	_paint_city_building(ground, 22, 43, 5, 2, false)
	_paint_city_building(ground, 30, 43, 6, 2, true)
	_paint_city_building(ground, 38, 43, 5, 2, false)
	_paint_city_building(ground, 56, 43, 6, 2, false)
	_paint_city_building(ground, 64, 43, 5, 2, true)
	_paint_city_building(ground, 73, 43, 5, 2, true)
	_paint_city_building(ground, 84, 43, 6, 2, false)

	# Core planters, bus stops, lamps & trees (shifted)
	for px in [5, 13, 23, 30]:
		decor.set_cell(_svi(px, 16, ox, oy), 0, Vector2i(9, 6))
		decor.set_cell(_svi(px + 1, 16, ox, oy), 0, Vector2i(10, 6))
		decor.set_cell(_svi(px + 2, 16, ox, oy), 0, Vector2i(11, 6))
	decor.set_cell(_svi(2, 9, ox, oy), 0, Vector2i(0, 8))
	decor.set_cell(_svi(35, 9, ox, oy), 0, Vector2i(0, 7))
	decor.set_cell(_svi(9, 8, ox, oy), 0, Vector2i(2, 7))
	decor.set_cell(_svi(28, 8, ox, oy), 0, Vector2i(2, 7))
	decor.set_cell(_svi(16, 14, ox, oy), 0, Vector2i(6, 8))
	decor.set_cell(_svi(21, 14, ox, oy), 0, Vector2i(6, 8))
	for tx in [3, 17, 20, 34]:
		decor.set_cell(_svi(tx, 14, ox, oy), 0, Vector2i(7 if tx % 2 == 1 else 8, 5))
		decor.set_cell(_svi(tx, 15, ox, oy), 0, Vector2i(7 if tx % 2 == 1 else 8, 6))
	# North town park square & outer street planters, lamps, trees
	for px in [12, 24, 38, 56, 70, 82]:
		decor.set_cell(Vector2i(px, 10), 0, Vector2i(9, 6))
		decor.set_cell(Vector2i(px + 1, 10), 0, Vector2i(10, 6))
		decor.set_cell(Vector2i(px + 2, 10), 0, Vector2i(11, 6))
		decor.set_cell(Vector2i(px, 37), 0, Vector2i(9, 6))
		decor.set_cell(Vector2i(px + 1, 37), 0, Vector2i(10, 6))
		decor.set_cell(Vector2i(px + 2, 37), 0, Vector2i(11, 6))
	for lx in [15, 29, 71, 85]:
		decor.set_cell(Vector2i(lx, 26), 0, Vector2i(2, 7))
		decor.set_cell(Vector2i(lx, 40), 0, Vector2i(2, 7))
	for tx in [6, 20, 32, 46, 53, 66, 79, 93]:
		decor.set_cell(Vector2i(tx, 12), 0, Vector2i(7 if tx % 2 == 1 else 8, 5))
		decor.set_cell(Vector2i(tx, 13), 0, Vector2i(7 if tx % 2 == 1 else 8, 6))
		decor.set_cell(Vector2i(tx, 52), 0, Vector2i(7 if tx % 2 == 0 else 8, 5))
		decor.set_cell(Vector2i(tx, 53), 0, Vector2i(7 if tx % 2 == 0 else 8, 6))

	# Vehicles (full-width avenue)
	var van := Node2D.new()
	van.name = "CityShuttleVan"
	van.set_script(CITY_VEHICLE_SCRIPT)
	van.set("vehicle_texture", load("res://assets/sprites/city/city_van.png"))
	van.set("start_pos", Vector2(4.0 * 16.0, (11.0 + oy) * 16.0))
	van.set("end_pos", Vector2(91.0 * 16.0, (11.0 + oy) * 16.0))
	van.set("speed", 36.0)
	ysort.add_child(van)
	van.owner = root

	var truck := Node2D.new()
	truck.name = "CityDeliveryTruck"
	truck.set_script(CITY_VEHICLE_SCRIPT)
	truck.set("vehicle_texture", load("res://assets/sprites/city/city_truck.png"))
	truck.set("start_pos", Vector2(91.0 * 16.0, (13.0 + oy) * 16.0))
	truck.set("end_pos", Vector2(4.0 * 16.0, (13.0 + oy) * 16.0))
	truck.set("speed", 30.0)
	ysort.add_child(truck)
	truck.owner = root

	# NPCs, benches & sign (core shifted + outer)
	_add_sunnyside_actor(
		ysort, root, "CityGrocerNPC", "city_grocer", "npc_city_grocer_hub", "逛逛晴空杂货铺",
		_sv(Vector2(4.5, 7.8), ox, oy), "met_city_grocer"
	)
	_add_sunnyside_actor(
		ysort, root, "CityCourierNPC", "city_courier", "npc_city_courier_hub", "找快递员阿速交单",
		_sv(Vector2(21.5, 7.8), ox, oy), "met_city_courier"
	)
	_add_gatherable(ysort, root, "MinecartStation", "city_minecart", "facility", "minecart", "", _sv(Vector2(27.0, 9.2), ox, oy), 1, 0.0, "facility_minecart", "乘坐山谷矿车快线")
	_add_farm_animal(ysort, root, "CityStrollingBoy", load("res://assets/sprites/characters/city_boy_stroll.png"), _sv(Vector2(14.5, 14.5), ox, oy), 22.0, 8, "", "", "小镇少年")
	_add_farm_animal(ysort, root, "CityStrollingBoy_2", load("res://assets/sprites/characters/city_boy_stroll.png"), Vector2(22.0, 33.0), 28.0, 8, "", "", "小镇少年")
	_add_farm_animal(ysort, root, "CityStrollingBoy_3", load("res://assets/sprites/characters/city_boy_stroll.png"), Vector2(78.0, 33.0), 28.0, 8, "", "", "小镇少年")
	_add_scenic_bench(ysort, root, "CityBench", _sv(Vector2(10.375, 15.8), ox, oy), "bench_tiny_city")
	_add_scenic_bench(ysort, root, "CityBench_W", Vector2(20.0, 34.0), "bench_tiny_city")
	_add_scenic_bench(ysort, root, "CityBench_E", Vector2(80.0, 34.0), "bench_tiny_city")
	_add_scenic_bench(ysort, root, "CityBench_N", Vector2(40.0, 14.0), "bench_tiny_city")
	_add_scenic_bench(ysort, root, "CityBench_NE", Vector2(60.0, 14.0), "bench_tiny_city")
	_add_scenic_bench(ysort, root, "CityBench_S1", Vector2(36.0, 51.0), "bench_tiny_city")
	_add_scenic_bench(ysort, root, "CityBench_S2", Vector2(64.0, 51.0), "bench_tiny_city")
	# North civic park landmarks & garden cottages
	_add_pavilion(ysort, root, "WoodPavilion_CityN", Vector2(38.0, 8.5))
	_add_pavilion(ysort, root, "WoodPavilion_CityNE", Vector2(62.0, 8.5))
	_add_deco_statue(ysort, root, "HeroStatue_CityN", Vector2(45.5, 9.5))
	_add_deco_stall(ysort, root, "MarketStall_CityN", Vector2(54.5, 9.5))
	_add_deco_cottage(ysort, root, "CottageCity_NW", Vector2(14.0, 8.5))
	_add_deco_cottage(ysort, root, "CottageCity_NE", Vector2(86.0, 8.5))
	_add_sign(ysort, root, "CitySign", _sv(Vector2(11.5, 9.2), ox, oy), "晴空微缩小镇\n↑ 北行 林间小站 | 东侧货运路 → 风车集市")

	_add_spawn(m["spawns"], root, "DefaultSpawn", Vector2(49.5 * 16.0, 32.0 * 16.0))
	_add_spawn(m["spawns"], root, "FromMarket", Vector2(1528, 472))
	_add_spawn(m["spawns"], root, "FromStation", Vector2(800, 72))
	_add_spawn(m["spawns"], root, "FromMinecart", _sv(Vector2(27.0, 10.6), ox, oy) * 16.0)

	_add_portal(m["portals"], root, "ToWindmillMarket", Vector2(1592, 472), "windmill_market", "FromCity", Vector2(16, 56))
	_add_portal(m["portals"], root, "ToStationPath", Vector2(800, 8), "station_path", "FromCity", Vector2(56, 16))

	_save_scene(root, "res://scenes/world/tiny_city.tscn")


func _build_tiny_ski() -> void:
	var w := 100
	var h := 68
	var m := _create_16px_map("tiny_ski", w, h, TILESET_SKI_RES, false, true)
	var root: Node2D = m["root"]
	var ground: TileMapLayer = m["ground"]
	var decor: TileMapLayer = m["decor"]
	var ysort: Node2D = m["ysort"]

	# Alpine snow base
	for y in range(h):
		for x in range(w):
			ground.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))

	# Groomed grand central slalom piste (x = 46..53, y = 7..62) + TWO snow jumps
	for y in range(7, 63):
		for x in range(46, 54):
			var tile := Vector2i(2, 0)
			if x == 46:
				tile = Vector2i(1, 0)
			elif x == 53:
				tile = Vector2i(3, 0)
			ground.set_cell(Vector2i(x, y), 0, tile)
	for jy in [24, 44]:
		for x in range(47, 53):
			ground.set_cell(Vector2i(x, jy), 0, Vector2i(2, 1))
			ground.set_cell(Vector2i(x, jy + 1), 0, Vector2i(2, 0))

	# Pine borders & red/blue safety nets flanking full piste
	for y in range(6, 61, 3):
		decor.set_cell(Vector2i(43, y), 0, Vector2i(6, 1))
		decor.set_cell(Vector2i(56, y), 0, Vector2i(6, 1))
		decor.set_cell(Vector2i(45, y), 0, Vector2i(10, 0))
		decor.set_cell(Vector2i(54, y), 0, Vector2i(11, 0))
	# Organic alpine pine groves flanking slopes (replacing rigid mathematical grid)
	var organic_pines := [
		Vector2i(5, 11), Vector2i(8, 13), Vector2i(11, 10), Vector2i(19, 12), Vector2i(22, 15), Vector2i(25, 11),
		Vector2i(6, 23), Vector2i(10, 26), Vector2i(14, 21), Vector2i(24, 27), Vector2i(29, 23), Vector2i(32, 26),
		Vector2i(8, 34), Vector2i(12, 31), Vector2i(27, 36), Vector2i(31, 39),
		Vector2i(7, 48), Vector2i(11, 51), Vector2i(15, 47), Vector2i(21, 50), Vector2i(32, 49),
		Vector2i(62, 12), Vector2i(67, 10), Vector2i(71, 14), Vector2i(79, 11), Vector2i(84, 15), Vector2i(91, 12), Vector2i(94, 16),
		Vector2i(64, 24), Vector2i(69, 21), Vector2i(73, 27), Vector2i(85, 22), Vector2i(90, 26), Vector2i(94, 24),
		Vector2i(65, 38), Vector2i(70, 35), Vector2i(84, 39), Vector2i(89, 36), Vector2i(93, 41),
		Vector2i(63, 49), Vector2i(68, 46), Vector2i(77, 50), Vector2i(88, 48), Vector2i(92, 52),
		Vector2i(10, 62), Vector2i(20, 63), Vector2i(75, 62), Vector2i(88, 63),
	]
	for p in organic_pines:
		decor.set_cell(p, 0, Vector2i(6, 0))

	# West gondola cable & towers (x = 37, y = 7..60)
	decor.set_cell(Vector2i(37, 6), 0, Vector2i(6, 3))
	for y in range(7, 60):
		decor.set_cell(Vector2i(37, y), 0, Vector2i(6, 4))
	decor.set_cell(Vector2i(37, 60), 0, Vector2i(6, 5))
	decor.set_cell(Vector2i(59, 61), 0, Vector2i(11, 3))

	# Gondola cab + Slalom controller + Yeti Coach + Skiers + Snowman + Benches + Chest
	_add_simple_prop(ysort, root, "SkiGondola", "res://assets/sprites/ski/ski_gondola.png", Vector2(37.0, 60.0), Vector2.ZERO, Vector2.ONE, 8)

	var slalom := Node2D.new()
	slalom.name = "SkiSlalomController"
	slalom.set_script(SKI_SLALOM_SCRIPT)
	slalom.position = Vector2(49.5 * 16.0, 8.0 * 16.0)
	ysort.add_child(slalom)
	slalom.owner = root

	_add_sunnyside_actor(
		ysort, root, "YetiCoachNPC", "yeti", "npc_yeti_hub", "找雪怪白团开启滑雪赛",
		Vector2(47.0, 7.8), "met_yeti"
	)
	_add_farm_animal(ysort, root, "SkierGreen", load("res://assets/sprites/characters/skier_green_stroll.png"), Vector2(42.0, 61.5), 20.0, 8, "", "", "绿衣滑雪客")
	_add_farm_animal(ysort, root, "SkierPink", load("res://assets/sprites/characters/skier_pink_stroll.png"), Vector2(57.5, 61.5), 20.0, 8, "", "", "粉衣滑雪客")
	_add_farm_animal(ysort, root, "SkierGreen_2", load("res://assets/sprites/characters/skier_green_stroll.png"), Vector2(20.0, 36.0), 26.0, 8, "", "", "绿衣滑雪客")
	_add_farm_animal(ysort, root, "SkierPink_2", load("res://assets/sprites/characters/skier_pink_stroll.png"), Vector2(76.0, 36.0), 26.0, 8, "", "", "粉衣滑雪客")
	_add_gatherable(ysort, root, "Snowman", "ski_snowman", "facility", "ski_snowman", "", Vector2(56.5, 62.5), 1, 0.0, "facility_snowman", "堆小雪人")
	_add_gatherable(ysort, root, "SkiSummitChest", "ski_summit_chest", "chest", "", "gold_ore", Vector2(41.5, 8.2), 1, 0.0, "", "开启山巅雪藏宝箱")
	_add_scenic_bench(ysort, root, "SkiBench", Vector2(60.0, 60.5), "bench_tiny_ski")
	_add_scenic_bench(ysort, root, "SkiBench_W", Vector2(18.0, 26.0), "bench_tiny_ski")
	_add_scenic_bench(ysort, root, "SkiBench_E", Vector2(78.0, 26.0), "bench_tiny_ski")
	# Summit ski chalet & lift station + Base ski village lodges & campfires
	_add_sheet4_building(ysort, root, "LodgeSummit", 1, Vector2(31.0, 9.5), 86.0)
	_add_deco_shelter(ysort, root, "StationShelter_LiftTop", Vector2(37.0, 5.2), 0.46)
	_add_deco_campfire(ysort, root, "Campfire_Summit", Vector2(34.5, 12.0))
	_add_sheet4_building(ysort, root, "LodgeBaseW", 1, Vector2(26.0, 59.5), 86.0)
	_add_deco_shelter(ysort, root, "StationShelter_LiftBot", Vector2(32.5, 61.5), 0.46)
	_add_deco_campfire(ysort, root, "Campfire_BaseW", Vector2(29.5, 62.5))
	_add_sheet4_building(ysort, root, "LodgeBaseE", 1, Vector2(70.0, 59.5), 86.0)
	_add_deco_campfire(ysort, root, "Campfire_BaseE", Vector2(66.0, 62.5))
	_add_pavilion(ysort, root, "WoodPavilion_SkiE", Vector2(80.0, 58.0))
	_add_sign(ysort, root, "SkiSign", Vector2(59.0, 63.5), "云顶滑雪场\n← 西行返 微风松林 | 南下 ↓ 星光山丘")

	_add_spawn(m["spawns"], root, "DefaultSpawn", Vector2(49.5 * 16.0, 63.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromHill", Vector2(62.5 * 16.0, 63.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromWoods", Vector2(4.5 * 16.0, 40.5 * 16.0))

	_add_portal(m["portals"], root, "ToStarlightHill", Vector2(62.5 * 16.0, 67.5 * 16.0), "starlight_hill", "FromSki", Vector2(56, 16))
	_add_portal(m["portals"], root, "ToWhisperingWoods", Vector2(0.5 * 16.0, 40.5 * 16.0), "whispering_woods", "FromSki")

	_save_scene(root, "res://scenes/world/tiny_ski.tscn")
