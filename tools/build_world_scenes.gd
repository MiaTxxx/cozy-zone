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
var TEX_MARKET_STALL: Texture2D
var TEX_PAVILION: Texture2D
var TEX_STONE_LANTERN: Texture2D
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
	TEX_WINDMILL = load("res://assets/sprites/props/windmill.png")
	TEX_MARKET_STALL = load("res://assets/sprites/props/market_stall.png")
	TEX_PAVILION = load("res://assets/sprites/props/wood_pavilion.png")
	TEX_STONE_LANTERN = load("res://assets/sprites/props/stone_lantern.png")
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


func _add_market_stall(ysort: Node2D, root: Node2D, node_name: String, tile_pos: Vector2) -> void:
	_add_prop_obstacle(ysort, root, node_name, TEX_MARKET_STALL, tile_pos * 16.0, Vector2(0, -36), Vector2(52, 18), Vector2(0, -2), Vector2(0.5, 0.5))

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
	idle_path: String,
	idle_frames: int,
	tile_pos: Vector2,
	work_path: String = "",
	work_frames: int = 0,
	hurt_path: String = "",
	hurt_frames: int = 0,
	s_scale: Vector2 = Vector2(0.85, 0.85),
	s_offset: Vector2 = Vector2(0, -6),
	bang_flag: String = ""
) -> void:
	var npc := SUNNYSIDE_ACTOR_SCENE.instantiate()
	npc.name = node_name
	npc.position = tile_pos * 16.0
	npc.set("actor_id", actor_id)
	npc.set("story_id", story_id)
	npc.set("prompt_name", prompt_name)
	npc.set("idle_texture", load(idle_path))
	npc.set("idle_frames", idle_frames)
	if not work_path.is_empty():
		npc.set("work_texture", load(work_path))
		npc.set("work_frames", work_frames)
	if not hurt_path.is_empty():
		npc.set("hurt_texture", load(hurt_path))
		npc.set("hurt_frames", hurt_frames)
	npc.set("sprite_scale", s_scale)
	npc.set("sprite_offset", s_offset)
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


func _save_scene(root: Node, path: String) -> void:
	_separate_spawns_from_portals(root)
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
	var w := 36
	var h := 22
	var m := _create_base_map("station_path", w, h, true)
	var root: Node2D = m["root"]
	var ground: TileMapLayer = m["ground"]
	var decor: TileMapLayer = m["decor"]
	var ysort: Node2D = m["ysort"]

	# Stone station platform (NW)
	for y in range(2, 7):
		for x in range(2, 13):
			ground.set_cell(Vector2i(x, y), 0, T_PLAT_EDGE if y == 6 else T_PLAT_STONE)

	# Dirt path from platform down, north to Whispering Woods, & east to Stream Valley
	_paint_dirt_rect(ground, 7, 7, 10, 12)
	_paint_dirt_rect(ground, 0, 11, 35, 12)
	_paint_dirt_rect(ground, 20, 0, 21, 10)
	_paint_dirt_rect(ground, 6, 9, 13, 10)
	_apply_dirt_edges(ground, w, h)
	ground.set_cell(Vector2i(8, 7), 0, T_STEP_ST)
	ground.set_cell(Vector2i(9, 7), 0, T_STEP_ST)
	# Lamps & crates on platform
	decor.set_cell(Vector2i(3, 6), 0, T_CRATE)
	decor.set_cell(Vector2i(12, 6), 0, T_LAMP_BASE)
	decor.set_cell(Vector2i(12, 5), 0, T_LAMP_HEAD)
	decor.set_cell(Vector2i(6, 7), 0, T_FLOWERPOT)
	decor.set_cell(Vector2i(2, 7), 0, T_FLOWERPOT)
	decor.set_cell(Vector2i(12, 7), 0, T_FLOWERPOT)

	# Decorative wildflower clusters & small bush pockets
	for fx in [17, 18, 25, 26, 29]:
		decor.set_cell(Vector2i(fx, 15), 0, T_PINK_FLW)
	for fx in [17, 18, 30, 31]:
		decor.set_cell(Vector2i(fx, 7), 0, T_BLUE_FLW)
	for pos in [Vector2i(15, 1), Vector2i(16, 1), Vector2i(18, 1), Vector2i(23, 1),
			Vector2i(30, 1), Vector2i(31, 1), Vector2i(14, 20), Vector2i(15, 20),
			Vector2i(30, 20), Vector2i(31, 20)]:
		decor.set_cell(pos, 0, T_BUSH_TILE)
	for pos in [Vector2i(7, 13), Vector2i(15, 13), Vector2i(25, 13), Vector2i(31, 13),
			Vector2i(3, 10), Vector2i(15, 10), Vector2i(25, 10), Vector2i(31, 10)]:
		decor.set_cell(pos, 0, T_PINK_FLW if (pos.x + pos.y) % 2 == 0 else T_BLUE_FLW)
	for x in [2, 3, 4, 13, 15, 18, 23, 26, 29, 32, 34]:
		ground.set_cell(Vector2i(x, 10), 0, T_GRASS_TUFT)
		ground.set_cell(Vector2i(x, 13), 0, T_GRASS_TUFT)
	for pos in [Vector2i(17, 7), Vector2i(18, 7), Vector2i(24, 15), Vector2i(25, 15),
			Vector2i(29, 14), Vector2i(30, 14)]:
		decor.set_cell(pos, 0, T_PINK_FLW if (pos.x + pos.y) % 2 == 0 else T_BLUE_FLW)
	decor.set_cell(Vector2i(4, 10), 0, T_LAMP_BASE)
	decor.set_cell(Vector2i(4, 9), 0, T_LAMP_HEAD)
	decor.set_cell(Vector2i(27, 10), 0, T_LAMP_BASE)
	decor.set_cell(Vector2i(27, 9), 0, T_LAMP_HEAD)

	# Props
	_add_prop_obstacle(ysort, root, "StationShelter", TEX_SHELTER, Vector2(120, 76), Vector2(0, -36), Vector2(52, 20), Vector2(0, -2), Vector2(0.5, 0.5))
	_add_cherry(ysort, root, 1, Vector2(16, 5))
	_add_cherry(ysort, root, 2, Vector2(28, 6))
	_add_oak(ysort, root, 1, Vector2(5, 16))
	_add_oak(ysort, root, 2, Vector2(22, 17))
	_add_oak(ysort, root, 3, Vector2(32, 17))
	_add_bush(ysort, root, 1, Vector2(14, 15))
	_add_bush(ysort, root, 2, Vector2(25, 8))

	_add_sign(ysort, root, "StationSign", Vector2(15.5, 10.0), "林间小站\n← 晴空微缩小镇 | 北行 ↑ 微风松林 | 东行 → 溪流花谷")

	var npc := COMPANION_SCENE.instantiate()
	npc.name = "CompanionNPC"
	npc.position = Vector2(11.5 * 16.0, 9.5 * 16.0)
	npc.set("location_role", "station")
	npc.set("hide_when_met", true)
	ysort.add_child(npc)
	npc.owner = root

	_add_villager(ysort, root, "VillagerStationMaster", "station_master", Vector2(13.5, 8.5), Vector2(28, 0))
	_add_flower(ysort, root, "station_flower_1", Vector2(23.0, 9.0))

	var tex_bird := load("res://assets/sprites/animals/bird.png") as Texture2D
	_add_farm_animal(ysort, root, "AmbientBird_1", tex_bird, Vector2(19.0, 8.0), 18.0, 4, "", "", "小雀")
	_add_farm_animal(ysort, root, "AmbientBird_2", tex_bird, Vector2(27.0, 14.5), 18.0, 4, "", "", "小雀")
	_add_gatherable(ysort, root, "StationDigSpot", "station_dig_1", "dig", "", "iron_ore", Vector2(24.5, 16.0), 1, 40.0, "", "挖掘小站闪光点")
	_add_gatherable(ysort, root, "CommunityCenterChest", "station_community_center", "facility", "community_chest", "", Vector2(14.5, 13.2), 1, 0.0, "facility_community_center", "向社区中心捐赠收集包")
	_add_gatherable(ysort, root, "SpringFestivalStall", "station_festival_stall", "facility", "festival_stall", "", Vector2(18.0, 8.6), 1, 0.0, "facility_festival_stall", "春季花祭摊位", Vector2(0.85, 0.85))
	_add_tree_variant(ysort, root, "StationSpruce_1", "station_spruce_1", "tree_spruce", Vector2(3.0, 14.5), "砍伐云杉松")
	_add_tree_variant(ysort, root, "StationSpruce_2", "station_spruce_2", "tree_spruce", Vector2(18.0, 4.5), "砍伐云杉松")
	_add_tree_variant(ysort, root, "StationSapling_1", "station_sapling_1", "tree_sapling", Vector2(24.5, 5.5), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "StationTree_1", "station_tree_1", "tree_01", Vector2(26.5, 17.5), "砍伐阔叶林木")
	_add_tree_variant(ysort, root, "StationTree_2", "station_tree_2", "tree_02", Vector2(33.5, 8.5), "砍伐果木树", "apple_berry")
	_add_boulder(ysort, root, "StationBoulder_1", "station_boulder_1", "rubble_stone", Vector2(15.5, 14.5), "砸碎路旁碎石")
	_add_boulder(ysort, root, "StationBoulder_2", "station_boulder_2", "boulder_med", Vector2(23.0, 3.5), "砸碎灰岩巨石")
	_add_boulder(ysort, root, "StationBoulder_3", "station_boulder_3", "iron_rubble", Vector2(30.0, 14.5), "砸碎含铁碎石")
	_add_bramble(ysort, root, "StationBramble_1", "station_bramble_1", "bramble_bush", "wildflower", Vector2(13.0, 18.0), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "StationBramble_2", "station_bramble_2", "round_shrub", "apple_berry", Vector2(29.5, 9.5), "挥剑修剪灌木丛")

	_add_spawn(m["spawns"], root, "DefaultSpawn", Vector2(8.0 * 16.0, 9.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromCity", Vector2(2.5 * 16.0, 12.0 * 16.0))
	_add_spawn(m["spawns"], root, "FromValley", Vector2(33.0 * 16.0, 12.0 * 16.0))
	_add_spawn(m["spawns"], root, "FromWoods", Vector2(21.0 * 16.0, 2.5 * 16.0))
	_add_portal(m["portals"], root, "ToTinyCity", Vector2(0.5 * 16.0, 12.0 * 16.0), "tiny_city", "FromStation")
	_add_portal(m["portals"], root, "ToStreamValley", Vector2(35.5 * 16.0, 12.0 * 16.0), "stream_valley", "FromStation")
	_add_portal(m["portals"], root, "ToWhisperingWoods", Vector2(21.0 * 16.0, 0.5 * 16.0), "whispering_woods", "FromStation", Vector2(56, 16))
	_save_scene(root, "res://scenes/world/station_path.tscn")


func _build_stream_valley() -> void:
	var w := 40
	var h := 24
	var m := _create_base_map("stream_valley", w, h, false)
	var root: Node2D = m["root"]
	var ground: TileMapLayer = m["ground"]
	var decor: TileMapLayer = m["decor"]
	var ysort: Node2D = m["ysort"]

	# West-East dirt road + South waterside trail to Mirror Lake
	_paint_dirt_rect(ground, 0, 11, 39, 12)
	_paint_dirt_rect(ground, 15, 13, 16, 23)
	_apply_dirt_edges(ground, w, h)

	# Stream running north-south at x = 18..20, banks at 17 and 21
	for y in range(h):
		if y == 11 or y == 12:
			# Wooden bridge across the stream (replaces water on GroundLayer!)
			for x in range(17, 22):
				ground.set_cell(Vector2i(x, y), 0, T_BRIDGE)
		else:
			ground.set_cell(Vector2i(17, y), 0, T_BANK_LEFT)
			ground.set_cell(Vector2i(18, y), 0, T_WATER)
			ground.set_cell(Vector2i(19, y), 0, T_WATER)
			ground.set_cell(Vector2i(20, y), 0, T_WATER)
			ground.set_cell(Vector2i(21, y), 0, T_BANK_RIGHT)

	# Bridge railings above and below bridge
	for x in range(17, 22):
		decor.set_cell(Vector2i(x, 10), 0, T_RAIL_TOP)
		decor.set_cell(Vector2i(x, 13), 0, T_RAIL_BOT)

	# Flower meadows on east bank
	for pos in [Vector2i(25, 6), Vector2i(27, 7), Vector2i(28, 9), Vector2i(30, 14), Vector2i(32, 16), Vector2i(24, 17)]:
		decor.set_cell(pos, 0, T_PINK_FLW if (pos.x + pos.y) % 2 == 0 else T_BLUE_FLW)
	for pos in [Vector2i(6, 6), Vector2i(9, 16), Vector2i(12, 18), Vector2i(35, 7)]:
		decor.set_cell(pos, 0, T_WHEAT)

	_add_oak(ysort, root, 1, Vector2(6, 5))
	_add_oak(ysort, root, 2, Vector2(13, 18))
	_add_cherry(ysort, root, 1, Vector2(28, 5))
	_add_cherry(ysort, root, 2, Vector2(34, 19))
	_add_bush(ysort, root, 1, Vector2(10, 8))
	_add_bush(ysort, root, 2, Vector2(25, 19))

	_add_sign(ysort, root, "ValleySign", Vector2(15.0, 10.0), "溪流花谷\n← 林间小站 | 南下 ↓ 镜湖浅滩 | 东行 → 橡树小屋庭院")

	# 3 pickable wildflowers
	_add_flower(ysort, root, "valley_flower_1", Vector2(26.5, 7.5))
	_add_flower(ysort, root, "valley_flower_2", Vector2(31.5, 15.5))
	_add_flower(ysort, root, "valley_flower_3", Vector2(24.5, 18.0))

	_add_villager(ysort, root, "VillagerPainter", "painter", Vector2(15.0, 7.5), Vector2(0, 22))
	_add_villager(ysort, root, "VillagerFlorist", "florist", Vector2(29.5, 10.0), Vector2(26, 0))
	_add_sunnyside_actor(
		ysort, root, "AnglerNPC", "angler", "npc_angler_hub", "和钓客柳叔聊聊",
		"res://assets/sprites/characters/angler_idle.png", 9, Vector2(16.2, 9.2),
		"res://assets/sprites/characters/angler_casting.png", 15, "", 0,
		Vector2(0.85, 0.85), Vector2(0, -6), "met_angler"
	)
	_add_gatherable(ysort, root, "ValleyFishSpot", "valley_fish_1", "fish_spot", "", "fish", Vector2(17.5, 14.5), 1, 12.0, "", "在溪边抛竿垂钓")
	_add_gatherable(ysort, root, "ValleyBerryBush", "valley_berry_1", "forage", "apple_bush", "apple_berry", Vector2(23.5, 6.5), 1, 35.0, "", "采摘果香红莓", Vector2(0.8, 0.8))
	_add_tree_variant(ysort, root, "ValleySpruce_1", "valley_spruce_1", "tree_spruce", Vector2(4.0, 16.0), "砍伐云杉松")
	_add_tree_variant(ysort, root, "ValleySpruce_2", "valley_spruce_2", "tree_spruce", Vector2(24.0, 4.5), "砍伐云杉松")
	_add_tree_variant(ysort, root, "ValleyForestOak_1", "valley_forest_oak_1", "forest_oak", Vector2(8.5, 19.5), "砍伐深林橡树")
	_add_tree_variant(ysort, root, "ValleySapling_1", "valley_sapling_1", "tree_sapling", Vector2(35.5, 6.0), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "ValleyTree_1", "valley_tree_1", "tree_01", Vector2(37.0, 16.5), "砍伐阔叶林木")
	_add_tree_variant(ysort, root, "ValleyTree_2", "valley_tree_2", "tree_02", Vector2(9.5, 5.5), "砍伐果木树", "apple_berry")
	_add_boulder(ysort, root, "ValleyBoulder_1", "valley_boulder_1", "rubble_stone", Vector2(14.0, 14.5), "砸碎溪畔碎石")
	_add_boulder(ysort, root, "ValleyBoulder_2", "valley_boulder_2", "boulder_med", Vector2(7.0, 14.5), "砸碎灰岩巨石")
	_add_boulder(ysort, root, "ValleyBoulder_3", "valley_boulder_3", "iron_rubble", Vector2(23.0, 15.5), "砸碎含铁碎石")
	_add_boulder(ysort, root, "ValleyBoulder_4", "valley_boulder_4", "boulder_med", Vector2(33.0, 8.5), "砸碎路旁巨石")
	_add_bramble(ysort, root, "ValleyBramble_1", "valley_bramble_1", "bramble_bush", "wildflower", Vector2(5.5, 8.5), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "ValleyBramble_2", "valley_bramble_2", "round_shrub", "apple_berry", Vector2(28.0, 18.5), "挥剑修剪灌木丛")
	var tex_bird_v := load("res://assets/sprites/animals/bird.png") as Texture2D
	_add_farm_animal(ysort, root, "AmbientBird_1", tex_bird_v, Vector2(12.0, 6.5), 18.0, 4, "", "", "小雀")
	_add_farm_animal(ysort, root, "AmbientBird_2", tex_bird_v, Vector2(31.0, 17.0), 18.0, 4, "", "", "小雀")
	_add_spawn(m["spawns"], root, "DefaultSpawn", Vector2(4.0 * 16.0, 12.0 * 16.0))
	_add_spawn(m["spawns"], root, "FromStation", Vector2(2.5 * 16.0, 12.0 * 16.0))
	_add_spawn(m["spawns"], root, "FromYard", Vector2(37.5 * 16.0, 12.0 * 16.0))
	_add_spawn(m["spawns"], root, "FromLake", Vector2(15.5 * 16.0, 21.5 * 16.0))
	_add_portal(m["portals"], root, "ToStationPath", Vector2(0.5 * 16.0, 12.0 * 16.0), "station_path", "FromValley")
	_add_portal(m["portals"], root, "ToCottageYard", Vector2(39.5 * 16.0, 12.0 * 16.0), "cottage_yard", "FromValley")
	_add_portal(m["portals"], root, "ToMirrorLake", Vector2(15.5 * 16.0, 23.5 * 16.0), "mirror_lake", "FromValley", Vector2(56, 16))
	_save_scene(root, "res://scenes/world/stream_valley.tscn")


func _build_cottage_yard() -> void:
	var w := 56
	var h := 30
	var m := _create_base_map("cottage_yard", w, h, false)
	var root: Node2D = m["root"]
	var ground: TileMapLayer = m["ground"]
	var decor: TileMapLayer = m["decor"]
	var ysort: Node2D = m["ysort"]

	# Dirt path from west portal through the farm gate + north hill trail + south market trail
	_paint_dirt_rect(ground, 0, 11, 55, 12)
	_paint_dirt_rect(ground, 19, 9, 21, 12)
	_paint_dirt_rect(ground, 24, 0, 25, 11)
	_paint_dirt_rect(ground, 21, 13, 22, 29)
	_paint_dirt_rect(ground, 18, 9, 22, 10)
	_apply_dirt_edges(ground, w, h)
	ground.set_cell(Vector2i(20, 8), 0, T_PLAT_STONE)
	ground.set_cell(Vector2i(21, 8), 0, T_PLAT_STONE)
	# Tilled flowerbeds in front of yard
	for x in range(14, 18):
		ground.set_cell(Vector2i(x, 8), 0, T_SOIL)
		decor.set_cell(Vector2i(x, 8), 0, T_PINK_FLW if x % 2 == 0 else T_BLUE_FLW)

	# Cozy north fence and side rails; the south edge is a flower border with a market gate
	for x in range(12, 30):
		if x != 24 and x != 25:
			decor.set_cell(Vector2i(x, 4), 0, T_FENCE_H)
	decor.set_cell(Vector2i(11, 4), 0, T_FENCE_CORNER_NW)
	decor.set_cell(Vector2i(30, 4), 0, T_FENCE_CORNER_NE)
	decor.set_cell(Vector2i(23, 4), 0, T_FENCE_POST)
	decor.set_cell(Vector2i(26, 4), 0, T_FENCE_POST)
	for x in range(12, 30):
		if x == 21 or x == 22:
			continue
		decor.set_cell(Vector2i(x, 18), 0, T_PINK_FLW if x % 2 == 0 else T_BLUE_FLW)
	for y in range(5, 17):
		if y != 11 and y != 12:
			decor.set_cell(Vector2i(30, y), 0, T_FENCE_V)
			decor.set_cell(Vector2i(11, y), 0, T_FENCE_V)
	decor.set_cell(Vector2i(11, 17), 0, T_FENCE_END_S)
	decor.set_cell(Vector2i(30, 17), 0, T_FENCE_END_S)
	decor.set_cell(Vector2i(11, 10), 0, T_FENCE_POST)
	decor.set_cell(Vector2i(11, 13), 0, T_FENCE_POST)
	decor.set_cell(Vector2i(30, 10), 0, T_FENCE_POST)
	decor.set_cell(Vector2i(30, 13), 0, T_FENCE_POST)
	decor.set_cell(Vector2i(18, 9), 0, T_MAILBOX)
	decor.set_cell(Vector2i(22, 9), 0, T_FLOWERPOT)
	decor.set_cell(Vector2i(12, 9), 0, T_PINK_FLW)
	decor.set_cell(Vector2i(13, 9), 0, T_BLUE_FLW)
	decor.set_cell(Vector2i(27, 8), 0, T_BLUE_FLW)
	decor.set_cell(Vector2i(28, 8), 0, T_PINK_FLW)
	decor.set_cell(Vector2i(19, 8), 0, T_FLOWERPOT)
	decor.set_cell(Vector2i(22, 8), 0, T_FLOWERPOT)
	decor.set_cell(Vector2i(10, 10), 0, T_LAMP_BASE)
	decor.set_cell(Vector2i(10, 9), 0, T_LAMP_HEAD)
	decor.set_cell(Vector2i(29, 14), 0, T_LAMP_BASE)
	decor.set_cell(Vector2i(29, 13), 0, T_LAMP_HEAD)
	for x in [3, 6, 9, 12, 16, 23, 27, 31, 34, 38, 41]:
		ground.set_cell(Vector2i(x, 10), 0, T_GRASS_TUFT)
		ground.set_cell(Vector2i(x, 13), 0, T_GRASS_TUFT)
	for pos in [Vector2i(8, 10), Vector2i(15, 10), Vector2i(27, 10), Vector2i(39, 10),
			Vector2i(8, 13), Vector2i(15, 13), Vector2i(27, 13), Vector2i(39, 13)]:
		decor.set_cell(pos, 0, T_PINK_FLW if (pos.x + pos.y) % 2 == 0 else T_BLUE_FLW)
	for pos in [Vector2i(0, 10), Vector2i(0, 13), Vector2i(43, 10), Vector2i(43, 13),
			Vector2i(5, 5), Vector2i(28, 2), Vector2i(33, 20), Vector2i(8, 20)]:
		ground.set_cell(pos, 0, T_GRASS_WHITE_FLW)

	# Four-seasons farmstead enclosure east of the yard (x = 31..43, y = 7..19)
	for x in range(31, 44):
		decor.set_cell(Vector2i(x, 7), 0, T_FENCE_H)
		decor.set_cell(Vector2i(x, 19), 0, T_FENCE_H)
	for y in range(7, 20):
		if y == 11 or y == 12:
			continue
		decor.set_cell(Vector2i(43, y), 0, T_FENCE_V)
	decor.set_cell(Vector2i(43, 10), 0, T_FENCE_POST)
	decor.set_cell(Vector2i(43, 13), 0, T_FENCE_POST)
	# Southeast animal paddock (x = 33..42, y = 14..19) with a north gate
	for x in range(33, 43):
		if x != 37 and x != 38:
			decor.set_cell(Vector2i(x, 14), 0, T_FENCE_H)
	for y in range(15, 20):
		decor.set_cell(Vector2i(33, y), 0, T_FENCE_V)
		decor.set_cell(Vector2i(42, y), 0, T_FENCE_V)
	decor.set_cell(Vector2i(32, 14), 0, T_FENCE_POST)
	decor.set_cell(Vector2i(37, 14), 0, T_FENCE_POST)
	decor.set_cell(Vector2i(38, 14), 0, T_FENCE_POST)
	decor.set_cell(Vector2i(43, 14), 0, T_FENCE_POST)
	decor.set_cell(Vector2i(43, 7), 0, T_FENCE_POST)
	decor.set_cell(Vector2i(43, 19), 0, T_FENCE_POST)
	for pos in [Vector2i(31, 8), Vector2i(32, 8), Vector2i(31, 18), Vector2i(32, 18)]:
		decor.set_cell(pos, 0, T_WHEAT)
	decor.set_cell(Vector2i(42, 17), 0, T_CRATE)
	decor.set_cell(Vector2i(42, 18), 0, T_CRATE)
	decor.set_cell(Vector2i(33, 13), 0, T_FLOWERPOT)

	# Props
	_add_prop_obstacle(ysort, root, "Cottage", TEX_COTTAGE, Vector2(20.5 * 16.0, 7.5 * 16.0), Vector2(0, -68), Vector2(58, 28), Vector2(0, -6), Vector2(0.5, 0.5))
	_add_animated_prop(ysort, root, "ChimneySmoke", "res://assets/sprites/vfx/chimney_smoke_01_strip30.png", 30, 10.0, Vector2(22.2, 3.6), Vector2(0.8, 0.8), 12)
	_add_oak(ysort, root, 1, Vector2(14.0, 6.5))
	_add_oak(ysort, root, 2, Vector2(6.0, 6.0))
	_add_cherry(ysort, root, 1, Vector2(26.5, 9.0))
	_add_cherry(ysort, root, 2, Vector2(7.0, 17.0))
	_add_bush(ysort, root, 1, Vector2(28.0, 16.0))

	_add_sign(ysort, root, "YardSign", Vector2(9.0, 9.0), "橡树小屋庭院\n北上 ↑ 星光山丘 | 南下 ↓ 风车集市 | 东行 → 四季农场")
	_add_sign(ysort, root, "FarmSign", Vector2(31.5, 13.0), "阿禾的四季农场\nE 播种 / 浇水 / 收获")

	# Farmstead actors
	var farmer := FARMER_NPC_SCENE.instantiate()
	farmer.name = "FarmerNPC"
	farmer.position = Vector2(32.0 * 16.0, 10.2 * 16.0)
	ysort.add_child(farmer)
	farmer.owner = root

	_add_farm_plot(ysort, root, "yard_plot_carrot", "carrot", Vector2(34.5, 9.5))
	_add_farm_plot(ysort, root, "yard_plot_cabbage", "cabbage", Vector2(37.0, 9.5))
	_add_farm_plot(ysort, root, "yard_plot_pumpkin", "pumpkin", Vector2(39.5, 9.5))
	_add_farm_plot(ysort, root, "yard_plot_sunflower", "sunflower", Vector2(42.0, 9.5))

	var tex_pig := load("res://assets/sprites/animals/pig.png") as Texture2D
	_add_farm_animal(ysort, root, "FarmChickenA", TEX_CHICKEN, Vector2(35.5, 16.0), 20.0, 4, "yard_chicken_a", "egg", "小花鸡")
	_add_farm_animal(ysort, root, "FarmChickenB", TEX_CHICKEN, Vector2(40.0, 17.0), 16.0, 4, "yard_chicken_b", "egg", "小黄鸡")
	_add_farm_animal(ysort, root, "FarmDuck", TEX_DUCK, Vector2(35.0, 17.5), 8.0, 4, "yard_duck", "egg", "小水鸭")
	_add_farm_animal(ysort, root, "FarmSheep", TEX_SHEEP, Vector2(37.5, 18.0), 14.0, 4, "yard_sheep", "wool", "绵绵羊")
	_add_farm_animal(ysort, root, "FarmCow", TEX_COW, Vector2(39.5, 15.5), 18.0, 4, "yard_cow", "milk", "花奶牛")
	_add_farm_animal(ysort, root, "FarmPig", tex_pig, Vector2(36.0, 15.5), 14.0, 4, "yard_pig", "mushroom_red", "小粉猪")

	_add_shipping_crate(ysort, root, "YardShippingCrate", Vector2(33.5, 12.6))
	_add_gatherable(ysort, root, "TimberTree_1", "yard_tree_1", "tree", "tree_01", "wood", Vector2(8.5, 8.5), 3, 45.0, "", "砍伐庭院松树", Vector2(2.05, 2.05))
	_add_gatherable(ysort, root, "TimberTree_2", "yard_tree_2", "tree", "tree_02", "wood", Vector2(8.5, 14.5), 3, 45.0, "", "砍伐庭院橡树", Vector2(2.0, 2.0))
	_add_tree_variant(ysort, root, "YardSpruce_1", "yard_spruce_1", "tree_spruce", Vector2(4.5, 14.5), "砍伐庭院云杉")
	_add_tree_variant(ysort, root, "YardSapling_1", "yard_sapling_1", "tree_sapling", Vector2(34.5, 4.5), "砍伐细柏幼树")
	_add_boulder(ysort, root, "YardBoulder_1", "yard_boulder_1", "rubble_stone", Vector2(4.0, 9.5), "砸碎院外碎石")
	_add_boulder(ysort, root, "YardBoulder_2", "yard_boulder_2", "boulder_med", Vector2(14.5, 20.0), "砸碎庭院巨石")
	_add_boulder(ysort, root, "YardBoulder_3", "yard_boulder_3", "iron_rubble", Vector2(38.5, 4.5), "砸碎含铁碎石")
	_add_bramble(ysort, root, "YardBramble_1", "yard_bramble_1", "bramble_bush", "wildflower", Vector2(5.5, 19.5), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "YardBramble_2", "yard_bramble_2", "round_shrub", "apple_berry", Vector2(28.5, 20.0), "挥剑修剪灌木丛")
	_add_gatherable(ysort, root, "YardMailbox", "yard_mailbox", "facility", "mailbox", "", Vector2(18.5, 9.5), 1, 0.0, "facility_mailbox", "查看小屋信箱")

	var bench := BENCH_SCENE.instantiate()
	bench.name = "BenchInteractable"
	bench.position = Vector2(27.5 * 16.0, 10.0 * 16.0)
	ysort.add_child(bench)
	bench.owner = root

	var npc := COMPANION_SCENE.instantiate()
	npc.name = "CompanionNPC"
	npc.position = Vector2(23.5 * 16.0, 10.5 * 16.0)
	npc.set("location_role", "yard")
	npc.set("visible_when_met", true)
	ysort.add_child(npc)
	npc.owner = root

	_add_villager(ysort, root, "VillagerGrandma", "grandma", Vector2(17.5, 14.0), Vector2(26, 0))

	# 2 pickable wildflowers
	_add_flower(ysort, root, "yard_flower_1", Vector2(14.5, 15.0))
	_add_flower(ysort, root, "yard_flower_2", Vector2(28.5, 13.5))

	# Eastern and southern meadow expansion: open grass beyond the old farm
	# fence and market gate, with only decorative flora (no new gather ids).
	for x in [46, 48, 51, 53, 55]:
		ground.set_cell(Vector2i(x, 9), 0, T_GRASS_TUFT)
		ground.set_cell(Vector2i(x, 16), 0, T_GRASS_TUFT)
	for pos in [Vector2i(47, 10), Vector2i(50, 13), Vector2i(53, 9), Vector2i(54, 18),
			Vector2i(45, 22), Vector2i(51, 25), Vector2i(30, 26), Vector2i(38, 27)]:
		decor.set_cell(pos, 0, T_PINK_FLW if (pos.x + pos.y) % 2 == 0 else T_BLUE_FLW)
	_add_bush(ysort, root, 2, Vector2(47.0, 17.0))
	_add_bush(ysort, root, 3, Vector2(50.0, 7.5))
	_add_bush(ysort, root, 4, Vector2(50.0, 25.0))
	_add_bush(ysort, root, 5, Vector2(32.0, 26.0))

	_add_spawn(m["spawns"], root, "DefaultSpawn", Vector2(13.0 * 16.0, 12.0 * 16.0))
	_add_spawn(m["spawns"], root, "FromValley", Vector2(2.5 * 16.0, 12.0 * 16.0))
	_add_spawn(m["spawns"], root, "FromHill", Vector2(24.5 * 16.0, 2.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromMarket", Vector2(21.5 * 16.0, 27.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromInterior", Vector2(20.5 * 16.0, 9.8 * 16.0))
	_add_spawn(m["spawns"], root, "FromInteriorFarm", Vector2(31.8 * 16.0, 11.2 * 16.0))

	_add_portal(m["portals"], root, "ToStreamValley", Vector2(0.5 * 16.0, 12.0 * 16.0), "stream_valley", "FromYard")
	_add_portal(m["portals"], root, "ToStarlightHill", Vector2(24.5 * 16.0, 0.5 * 16.0), "starlight_hill", "FromYard", Vector2(56, 16))
	_add_portal(m["portals"], root, "ToWindmillMarket", Vector2(21.5 * 16.0, 29.5 * 16.0), "windmill_market", "FromYard", Vector2(56, 16))
	_add_portal(m["portals"], root, "ToCottageInterior", Vector2(20.5 * 16.0, 8.5 * 16.0), "cottage_interior", "FromYard", Vector2(28, 12))
	_add_portal(m["portals"], root, "ToCottageSunroom", Vector2(30.8 * 16.0, 8.5 * 16.0), "cottage_interior", "FromFarm", Vector2(20, 16))

	_save_scene(root, "res://scenes/world/cottage_yard.tscn")


func _build_whispering_woods() -> void:
	var w := 38
	var h := 24
	var m := _create_base_map("whispering_woods", w, h, false)
	var root: Node2D = m["root"]
	var ground: TileMapLayer = m["ground"]
	var decor: TileMapLayer = m["decor"]
	var ysort: Node2D = m["ysort"]

	# Dirt approach roads from south (station_path) and east (starlight_hill)
	_paint_dirt_rect(ground, 19, 17, 20, 23)
	_paint_dirt_rect(ground, 31, 11, 37, 12)
	_apply_dirt_edges(ground, w, h)

	# Winding forest wooden boardwalks connecting south, west glade loop, and east trail
	for y in range(14, 18):
		ground.set_cell(Vector2i(19, y), 0, T_BOARD)
		ground.set_cell(Vector2i(20, y), 0, T_BOARD)
	for x in range(23, 32):
		ground.set_cell(Vector2i(x, 11), 0, T_BOARD)
		ground.set_cell(Vector2i(x, 12), 0, T_BOARD)
	for x in range(9, 16):
		ground.set_cell(Vector2i(x, 11), 0, T_BOARD)
		ground.set_cell(Vector2i(x, 6), 0, T_BOARD)
	for y in range(6, 12):
		ground.set_cell(Vector2i(9, y), 0, T_BOARD)
		ground.set_cell(Vector2i(10, y), 0, T_BOARD)
	for y in range(0, 9):
		ground.set_cell(Vector2i(18, y), 0, T_BOARD)
		ground.set_cell(Vector2i(19, y), 0, T_BOARD)
	for x in range(15, 19):
		ground.set_cell(Vector2i(x, 6), 0, T_BOARD)
	# Central stone lantern glade (x = 16..22, y = 9..13)
	for y in range(9, 14):
		for x in range(16, 23):
			var is_edge := (y == 13 and x != 19 and x != 20)
			ground.set_cell(Vector2i(x, y), 0, T_PLAT_EDGE if is_edge else T_PLAT_STONE)

	# Forest blossom & fern-like bush accents
	for pos in [Vector2i(12, 8), Vector2i(14, 15), Vector2i(25, 8), Vector2i(27, 15), Vector2i(30, 8), Vector2i(13, 18)]:
		decor.set_cell(pos, 0, T_BLUE_FLW if (pos.x + pos.y) % 2 == 0 else T_PINK_FLW)
	for x in range(3, 35, 4):
		if x < 17 or x > 22:
			decor.set_cell(Vector2i(x, 1), 0, T_BUSH_TILE)
			decor.set_cell(Vector2i(x, 22), 0, T_BUSH_TILE)

	# 4 mossy warm stone lanterns around the glade
	_add_stone_lantern(ysort, root, 1, Vector2(15.5, 8.8))
	_add_stone_lantern(ysort, root, 2, Vector2(23.5, 8.8))
	_add_stone_lantern(ysort, root, 3, Vector2(15.5, 14.2))
	_add_stone_lantern(ysort, root, 4, Vector2(23.5, 14.2))

	# Dense staggered oak & cherry canopy
	var oaks := [
		Vector2(4.5, 5.0), Vector2(6.5, 14.0), Vector2(5.5, 19.5),
		Vector2(13.0, 4.0), Vector2(24.5, 4.5), Vector2(32.0, 5.5),
		Vector2(28.0, 18.5), Vector2(33.5, 18.0), Vector2(12.0, 20.0),
	]
	for i in range(oaks.size()):
		_add_oak(ysort, root, i + 1, oaks[i])
	_add_cherry(ysort, root, 1, Vector2(13.5, 14.5))
	_add_cherry(ysort, root, 2, Vector2(27.0, 6.5))
	_add_bush(ysort, root, 1, Vector2(11.5, 16.5))
	_add_bush(ysort, root, 2, Vector2(25.5, 16.5))

	_add_scenic_bench(ysort, root, "WoodsBench", Vector2(19.5, 9.8), "bench_woods_glade")
	_add_sign(ysort, root, "WoodsSign", Vector2(17.2, 15.2), "微风松林\n北上 ↑ 云顶滑雪场 | 东行 → 星光山丘 | 南返 ↓ 林间小站")

	# NW Mine Glade & Skeleton sparring
	_add_prop_obstacle(ysort, root, "MineEntrance", load("res://assets/sprites/props/sunnyside/mine_entrance.png"), Vector2(8.0 * 16.0, 3.8 * 16.0), Vector2(0, -16), Vector2(40, 20), Vector2(0, -2))
	_add_prop_obstacle(ysort, root, "Minecart", load("res://assets/sprites/props/sunnyside/minecart.png"), Vector2(10.2 * 16.0, 4.5 * 16.0), Vector2(0, -10), Vector2(14, 12), Vector2(0, -2))
	_add_sunnyside_actor(
		ysort, root, "SkeletonNPC", "skeleton", "npc_skeleton_hub", "和矿洞小骷髅咔咔切磋",
		"res://assets/sprites/characters/skeleton_idle_strip6.png", 6, Vector2(8.0, 5.6),
		"res://assets/sprites/characters/skeleton_attack_strip7.png", 7,
		"res://assets/sprites/characters/skeleton_hurt_strip7.png", 7,
		Vector2(0.85, 0.85), Vector2(0, -6), "won_skeleton_spar"
	)
	_add_gatherable(ysort, root, "WoodsMineChest", "woods_mine_chest", "chest", "", "crystal_gem", Vector2(6.2, 5.2), 1, 0.0, "", "开启矿洞宝箱")
	_add_portal(m["portals"], root, "ToMine", Vector2(8.0 * 16.0, 5.2 * 16.0), "mine", "DefaultSpawn", Vector2(32, 16))
	_add_gatherable(ysort, root, "OreVeinStone", "woods_ore_stone", "ore", "stone", "rock", Vector2(5.2, 7.2), 2, 50.0, "", "开采石脉", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "OreVeinIron", "woods_ore_iron", "ore", "iron", "iron_ore", Vector2(7.0, 8.2), 1, 50.0, "", "开采黑铁矿", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "OreVeinCrystal", "woods_ore_crystal", "ore", "crystal", "crystal_gem", Vector2(11.6, 5.4), 1, 50.0, "", "开采蓝晶矿", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "OreVeinGold", "woods_ore_gold", "ore", "gold", "gold_ore", Vector2(12.2, 7.4), 1, 50.0, "", "开采金矿脉", Vector2(0.8, 0.8))

	# East goblin, lumberjack, trees, mushrooms & campfire
	_add_sunnyside_actor(
		ysort, root, "GoblinNPC", "goblin", "npc_goblin_hub", "和蘑菇哥布林咕噜交易",
		"res://assets/sprites/characters/goblin_idle_strip8.png", 8, Vector2(28.5, 9.5),
		"res://assets/sprites/characters/goblin_walk_strip8.png", 8, "", 0,
		Vector2(0.85, 0.85), Vector2(0, -6), "met_goblin"
	)
	_add_sunnyside_actor(
		ysort, root, "LumberjackNPC", "lumberjack", "npc_lumberjack_hub", "和樵夫阿木聊聊",
		"res://assets/sprites/characters/lumberjack_idle.png", 9, Vector2(29.5, 13.5),
		"res://assets/sprites/characters/lumberjack_axe.png", 10, "", 0,
		Vector2(0.85, 0.85), Vector2(0, -6), "met_lumberjack"
	)
	_add_gatherable(ysort, root, "WoodsTree_1", "woods_tree_1", "tree", "tall_pine", "wood", Vector2(25.5, 11.0), 4, 45.0, "", "砍伐高大松树", Vector2(0.55, 0.55))
	_add_gatherable(ysort, root, "WoodsTree_2", "woods_tree_2", "tree", "tall_broadleaf", "wood", Vector2(31.5, 15.0), 4, 45.0, "", "砍伐高大阔叶树", Vector2(0.64, 0.64))
	_add_gatherable(ysort, root, "MushroomBlue_1", "woods_mush_b1", "forage", "mushroom_blue_01", "mushroom_blue", Vector2(23.5, 7.5), 1, 35.0, "", "采集荧光蓝菇")
	_add_gatherable(ysort, root, "MushroomBlue_2", "woods_mush_b2", "forage", "mushroom_blue_02", "mushroom_blue", Vector2(26.0, 18.0), 1, 35.0, "", "采集荧光蓝菇")
	_add_gatherable(ysort, root, "MushroomRed_1", "woods_mush_r1", "forage", "mushroom_red_01", "mushroom_red", Vector2(14.5, 16.5), 1, 35.0, "", "采集松林红菇")
	_add_gatherable(ysort, root, "MushroomRed_2", "woods_mush_r2", "forage", "mushroom_red_01", "mushroom_red", Vector2(30.0, 8.0), 1, 35.0, "", "采集松林红菇")
	_add_gatherable(ysort, root, "WoodsCampfire", "woods_campfire", "facility", "campfire", "", Vector2(21.5, 14.5), 1, 0.0, "facility_campfire", "在松林篝火旁取暖", Vector2(0.75, 0.75))
	_add_animated_prop(ysort, root, "WoodsCampfireFlame", "res://assets/sprites/vfx/fire_01_strip4.png", 4, 8.0, Vector2(21.5, 14.2), Vector2(1.2, 1.2), 4)
	_add_tree_variant(ysort, root, "SunnysideForestOak_1", "woods_forest_oak_1", "forest_oak", Vector2(4.0, 10.5), "砍伐深林橡树")
	_add_tree_variant(ysort, root, "SunnysideForestOak_2", "woods_forest_oak_2", "forest_oak", Vector2(34.0, 7.5), "砍伐深林橡树")
	_add_tree_variant(ysort, root, "WoodsSpruce_1", "woods_spruce_1", "tree_spruce", Vector2(3.5, 16.5), "砍伐云杉松")
	_add_tree_variant(ysort, root, "WoodsSpruce_2", "woods_spruce_2", "tree_spruce", Vector2(34.5, 14.0), "砍伐云杉松")
	_add_tree_variant(ysort, root, "WoodsSapling_1", "woods_sapling_1", "tree_sapling", Vector2(22.5, 4.0), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "WoodsSapling_2", "woods_sapling_2", "tree_sapling", Vector2(15.5, 19.0), "砍伐细柏幼树")
	_add_boulder(ysort, root, "WoodsBoulder_1", "woods_boulder_1", "iron_boulder", Vector2(4.5, 9.5), "砸碎矿区含铁巨石")
	_add_boulder(ysort, root, "WoodsBoulder_2", "woods_boulder_2", "boulder_med", Vector2(14.5, 5.5), "砸碎林间巨石")
	_add_boulder(ysort, root, "WoodsBoulder_3", "woods_boulder_3", "stone_ruin_pillar", Vector2(14.5, 10.5), "敲碎古遗迹石柱")
	_add_boulder(ysort, root, "WoodsBoulder_4", "woods_boulder_4", "rubble_stone", Vector2(24.5, 14.0), "砸碎松林碎石")
	_add_boulder(ysort, root, "WoodsBoulder_5", "woods_boulder_5", "stone_ruin_pillar", Vector2(34.0, 14.5), "敲碎古遗迹石柱")
	_add_bramble(ysort, root, "WoodsBramble_1", "woods_bramble_1", "round_shrub", "apple_berry", Vector2(8.5, 16.5), "挥剑修剪果灌木")
	_add_bramble(ysort, root, "WoodsBramble_2", "woods_bramble_2", "bramble_bush", "wildflower", Vector2(22.5, 18.0), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "WoodsBramble_3", "woods_bramble_3", "bramble_bush", "wildflower", Vector2(31.5, 9.5), "挥剑清理荆棘丛")
	var tex_blink := load("res://assets/sprites/animals/blinking.png") as Texture2D
	_add_farm_animal(ysort, root, "BlinkingBushEyes_1", tex_blink, Vector2(11.5, 16.0), 0.0, 12, "", "", "树丛微光")
	_add_farm_animal(ysort, root, "BlinkingBushEyes_2", tex_blink, Vector2(25.5, 16.0), 0.0, 12, "", "", "树丛微光")

	_add_flower(ysort, root, "woods_flower_1", Vector2(12.5, 9.2))
	_add_flower(ysort, root, "woods_flower_2", Vector2(26.5, 14.5))

	_add_spawn(m["spawns"], root, "DefaultSpawn", Vector2(19.5 * 16.0, 12.0 * 16.0))
	_add_spawn(m["spawns"], root, "FromStation", Vector2(19.5 * 16.0, 21.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromHill", Vector2(35.5 * 16.0, 12.0 * 16.0))
	_add_spawn(m["spawns"], root, "FromSki", Vector2(18.5 * 16.0, 2.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromMine", Vector2(10.5 * 16.0, 5.5 * 16.0))

	_add_portal(m["portals"], root, "ToStationPath", Vector2(19.5 * 16.0, 23.5 * 16.0), "station_path", "FromWoods", Vector2(56, 16))
	_add_portal(m["portals"], root, "ToStarlightHill", Vector2(37.5 * 16.0, 12.0 * 16.0), "starlight_hill", "FromWoods")
	_add_portal(m["portals"], root, "ToTinySki", Vector2(18.5 * 16.0, 0.5 * 16.0), "tiny_ski", "FromWoods", Vector2(56, 16))

	_save_scene(root, "res://scenes/world/whispering_woods.tscn")

func _build_starlight_hill() -> void:
	var w := 38
	var h := 22
	var m := _create_base_map("starlight_hill", w, h, false)
	var root: Node2D = m["root"]
	var ground: TileMapLayer = m["ground"]
	var decor: TileMapLayer = m["decor"]
	var ysort: Node2D = m["ysort"]

	# West approach from Whispering Woods, south ridge trail to Cottage Yard, & NE trail to Tiny Ski
	_paint_dirt_rect(ground, 0, 11, 20, 12)
	_paint_dirt_rect(ground, 18, 11, 20, 21)
	_paint_dirt_rect(ground, 26, 9, 32, 10)
	_paint_dirt_rect(ground, 31, 0, 32, 10)
	_apply_dirt_edges(ground, w, h)
	# Elevated stone scenic terrace (x = 13..25, y = 4..10)
	for y in range(4, 11):
		for x in range(13, 26):
			var is_edge := (y == 10 and (x < 18 or x > 20))
			ground.set_cell(Vector2i(x, y), 0, T_PLAT_EDGE if is_edge else T_PLAT_STONE)

	# Terrace lamps, flowerpots & hilltop wildflowers
	for lx in [13, 25]:
		decor.set_cell(Vector2i(lx, 9), 0, T_LAMP_BASE)
		decor.set_cell(Vector2i(lx, 8), 0, T_LAMP_HEAD)
	decor.set_cell(Vector2i(16, 9), 0, T_FLOWERPOT)
	decor.set_cell(Vector2i(22, 9), 0, T_FLOWERPOT)
	for pos in [Vector2i(7, 8), Vector2i(9, 15), Vector2i(28, 7), Vector2i(30, 13), Vector2i(25, 16), Vector2i(14, 16)]:
		decor.set_cell(pos, 0, T_PINK_FLW if pos.x % 2 == 0 else T_BLUE_FLW)

	# Central octagonal wooden pavilion & symmetrical cherry trees
	_add_pavilion(ysort, root, "WoodPavilion", Vector2(19.0, 6.8))
	_add_cherry(ysort, root, 1, Vector2(10.5, 6.0))
	_add_cherry(ysort, root, 2, Vector2(28.5, 6.0))
	_add_cherry(ysort, root, 3, Vector2(31.5, 15.5))
	_add_oak(ysort, root, 1, Vector2(6.0, 17.5))
	_add_oak(ysort, root, 2, Vector2(33.5, 8.5))
	_add_bush(ysort, root, 1, Vector2(11.5, 15.5))
	_add_bush(ysort, root, 2, Vector2(27.0, 15.5))

	_add_gatherable(ysort, root, "WinterFestivalStall", "hill_festival_stall", "facility", "festival_stall", "", Vector2(22.0, 7.0), 1, 0.0, "facility_festival_stall", "星光夜摊位", Vector2(0.85, 0.85))
	_add_scenic_bench(ysort, root, "HillBench", Vector2(23.2, 8.2), "bench_starlight_hill")
	_add_sign(ysort, root, "HillSign", Vector2(15.5, 11.2), "星光山丘\n← 微风松林 | 东北 ↑ 云顶滑雪场 | 南下 ↓ 橡树小屋庭院")

	_add_gatherable(ysort, root, "HillCampfire", "hill_campfire", "facility", "campfire", "", Vector2(16.0, 7.8), 1, 0.0, "facility_campfire", "在山丘篝火旁取暖", Vector2(0.75, 0.75))
	_add_animated_prop(ysort, root, "HillCampfireFlame", "res://assets/sprites/vfx/fire_02_strip4.png", 4, 8.0, Vector2(16.0, 7.5), Vector2(1.2, 1.2), 4)
	_add_gatherable(ysort, root, "HillCrystalVein", "hill_ore_crystal", "ore", "crystal", "crystal_gem", Vector2(5.5, 6.5), 1, 50.0, "", "开采山丘蓝晶矿", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "HillGoldVein", "hill_ore_gold", "ore", "gold", "gold_ore", Vector2(28.5, 4.2), 1, 50.0, "", "开采山顶金矿脉", Vector2(0.8, 0.8))
	_add_gatherable(ysort, root, "HillDigSpot", "hill_dig_1", "dig", "", "gold_ore", Vector2(24.0, 13.5), 1, 40.0, "", "挖掘山顶闪光点")
	_add_tree_variant(ysort, root, "HillSpruce_1", "hill_spruce_1", "tree_spruce", Vector2(4.5, 14.0), "砍伐山坡云杉")
	_add_tree_variant(ysort, root, "HillSpruce_2", "hill_spruce_2", "tree_spruce", Vector2(34.5, 14.0), "砍伐山坡云杉")
	_add_tree_variant(ysort, root, "HillSapling_1", "hill_sapling_1", "tree_sapling", Vector2(13.5, 14.0), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "HillForestOak_1", "hill_forest_oak_1", "forest_oak", Vector2(26.5, 18.5), "砍伐深林橡树")
	_add_tree_variant(ysort, root, "HillTree_1", "hill_tree_1", "tree_01", Vector2(8.0, 4.5), "砍伐阔叶林木")
	_add_tree_variant(ysort, root, "HillTree_2", "hill_tree_2", "tree_02", Vector2(24.5, 2.5), "砍伐果木树", "apple_berry")
	_add_boulder(ysort, root, "HillBoulder_1", "hill_boulder_1", "boulder_med", Vector2(7.0, 10.0), "砸碎山坡巨石")
	_add_boulder(ysort, root, "HillBoulder_2", "hill_boulder_2", "iron_boulder", Vector2(35.0, 5.5), "砸碎含铁巨石")
	_add_boulder(ysort, root, "HillBoulder_3", "hill_boulder_3", "stone_ruin_pillar", Vector2(12.0, 18.0), "敲碎古石柱")
	_add_boulder(ysort, root, "HillBoulder_4", "hill_boulder_4", "rubble_stone", Vector2(25.5, 19.5), "砸碎山丘碎石")
	_add_bramble(ysort, root, "HillBramble_1", "hill_bramble_1", "bramble_bush", "wildflower", Vector2(10.0, 17.0), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "HillBramble_2", "hill_bramble_2", "round_shrub", "apple_berry", Vector2(29.5, 17.5), "挥剑修剪灌木丛")

	_add_flower(ysort, root, "hill_flower_1", Vector2(9.5, 9.2))
	_add_flower(ysort, root, "hill_flower_2", Vector2(28.5, 12.5))

	_add_spawn(m["spawns"], root, "DefaultSpawn", Vector2(19.5 * 16.0, 11.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromWoods", Vector2(2.5 * 16.0, 12.0 * 16.0))
	_add_spawn(m["spawns"], root, "FromYard", Vector2(19.5 * 16.0, 19.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromSki", Vector2(31.5 * 16.0, 2.5 * 16.0))

	_add_portal(m["portals"], root, "ToWhisperingWoods", Vector2(0.5 * 16.0, 12.0 * 16.0), "whispering_woods", "FromHill")
	_add_portal(m["portals"], root, "ToCottageYard", Vector2(19.5 * 16.0, 21.5 * 16.0), "cottage_yard", "FromHill", Vector2(56, 16))
	_add_portal(m["portals"], root, "ToTinySki", Vector2(31.5 * 16.0, 0.5 * 16.0), "tiny_ski", "FromHill", Vector2(56, 16))

	_save_scene(root, "res://scenes/world/starlight_hill.tscn")


func _build_mirror_lake() -> void:
	var w := 40
	var h := 24
	var m := _create_base_map("mirror_lake", w, h, false)
	var root: Node2D = m["root"]
	var ground: TileMapLayer = m["ground"]
	var decor: TileMapLayer = m["decor"]
	var ysort: Node2D = m["ysort"]

	# North shore trail from Stream Valley, west pier approach, and east trail to Windmill Market
	_paint_dirt_rect(ground, 15, 0, 16, 7)
	_paint_dirt_rect(ground, 6, 7, 33, 8)
	_paint_dirt_rect(ground, 6, 8, 7, 15)
	_paint_dirt_rect(ground, 31, 8, 33, 15)
	_paint_dirt_rect(ground, 33, 11, 39, 12)
	_apply_dirt_edges(ground, w, h)

	# Expansive animated lake (x = 10..28, y = 10..20) with 4-way scalloped grassy banks
	for y in range(10, 21):
		for x in range(10, 29):
			ground.set_cell(Vector2i(x, y), 0, T_WATER)
	for x in range(10, 29):
		ground.set_cell(Vector2i(x, 9), 0, T_BANK_TOP)
		ground.set_cell(Vector2i(x, 21), 0, T_BANK_BOT)
	for y in range(10, 21):
		ground.set_cell(Vector2i(9, y), 0, T_BANK_LEFT)
		ground.set_cell(Vector2i(29, y), 0, T_BANK_RIGHT)
	ground.set_cell(Vector2i(9, 9), 0, T_BANK_CORNER_NW)
	ground.set_cell(Vector2i(29, 9), 0, T_BANK_CORNER_NE)
	ground.set_cell(Vector2i(9, 21), 0, T_BANK_CORNER_SW)
	ground.set_cell(Vector2i(29, 21), 0, T_BANK_CORNER_SE)
	# Walkable wooden lakeside pier (x = 9..18, y = 14..15) + shallow stepping stones (x = 19..29, y = 15)
	for x in range(9, 19):
		ground.set_cell(Vector2i(x, 14), 0, T_BRIDGE)
		ground.set_cell(Vector2i(x, 15), 0, T_BRIDGE)
	for x in range(10, 18):
		decor.set_cell(Vector2i(x, 13), 0, T_RAIL_TOP)
		decor.set_cell(Vector2i(x, 16), 0, T_RAIL_BOT)
	for x in range(19, 30):
		ground.set_cell(Vector2i(x, 15), 0, T_STEP_ST)
	_paint_dirt_rect(ground, 7, 14, 8, 15)
	_paint_dirt_rect(ground, 30, 15, 31, 15)

	# Waterside flowers & reeds/wheat tufts
	for pos in [Vector2i(8, 5), Vector2i(11, 5), Vector2i(27, 5), Vector2i(34, 8), Vector2i(35, 16), Vector2i(7, 19)]:
		decor.set_cell(pos, 0, T_BLUE_FLW if (pos.x + pos.y) % 2 == 0 else T_PINK_FLW)
	for pos in [Vector2i(8, 11), Vector2i(8, 18), Vector2i(30, 11), Vector2i(30, 19)]:
		decor.set_cell(pos, 0, T_WHEAT)

	# North shore pavilion, bench, sign, trees & wildflowers
	_add_pavilion(ysort, root, "WoodPavilion", Vector2(23.5, 5.5))
	_add_scenic_bench(ysort, root, "LakeBench", Vector2(19.2, 6.0), "bench_mirror_lake")
	_add_sign(ysort, root, "LakeSign", Vector2(13.2, 6.5), "镜湖浅滩\n北返 ↑ 溪流花谷 | 东行 → 风车集市")

	_add_gatherable(ysort, root, "SummerFestivalStall", "lake_festival_stall", "facility", "festival_stall", "", Vector2(20.5, 7.2), 1, 0.0, "facility_festival_stall", "夏夜灯会摊位", Vector2(0.85, 0.85))
	_add_cherry(ysort, root, 1, Vector2(9.5, 4.8))
	_add_cherry(ysort, root, 2, Vector2(30.5, 5.2))
	_add_oak(ysort, root, 1, Vector2(4.0, 11.5))
	_add_oak(ysort, root, 2, Vector2(4.5, 20.5))
	_add_oak(ysort, root, 3, Vector2(35.5, 19.5))
	_add_bush(ysort, root, 1, Vector2(6.5, 17.5))
	_add_bush(ysort, root, 2, Vector2(34.5, 6.5))

	var boat := CORACLE_BOAT_SCENE.instantiate()
	boat.name = "CoracleBoat"
	boat.position = Vector2(18.5 * 16.0, 14.2 * 16.0)
	ysort.add_child(boat)
	boat.owner = root

	_add_gatherable(ysort, root, "LakeIsletChest", "lake_islet_chest", "chest", "water_chest", "crystal_gem", Vector2(24.0, 12.0), 1, 0.0, "", "开启湖心沉箱")
	_add_gatherable(ysort, root, "LakeFishSpot_1", "lake_fish_1", "fish_spot", "", "fish", Vector2(11.5, 10.5), 1, 12.0, "", "在北岸浅滩垂钓")
	_add_gatherable(ysort, root, "LakeFishSpot_2", "lake_fish_2", "fish_spot", "", "fish", Vector2(28.0, 18.5), 1, 12.0, "", "在南岸浅滩垂钓")
	_add_gatherable(ysort, root, "LakeFishSpot_3", "lake_fish_3", "fish_spot", "", "fish", Vector2(20.0, 10.5), 1, 12.0, "", "在湖堤边抛竿垂钓")
	_add_tree_variant(ysort, root, "LakeSpruce_1", "lake_spruce_1", "tree_spruce", Vector2(3.5, 6.0), "砍伐湖畔云杉")
	_add_tree_variant(ysort, root, "LakeSpruce_2", "lake_spruce_2", "tree_spruce", Vector2(36.5, 6.0), "砍伐湖畔云杉")
	_add_tree_variant(ysort, root, "LakeSapling_1", "lake_sapling_1", "tree_sapling", Vector2(26.5, 4.5), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "LakeForestOak_1", "lake_forest_oak_1", "forest_oak", Vector2(3.5, 16.5), "砍伐深林橡树")
	_add_tree_variant(ysort, root, "LakeTree_1", "lake_tree_1", "tree_01", Vector2(35.5, 16.0), "砍伐阔叶林木")
	_add_tree_variant(ysort, root, "LakeTree_2", "lake_tree_2", "tree_02", Vector2(6.5, 5.0), "砍伐果木树", "apple_berry")
	_add_boulder(ysort, root, "LakeBoulder_1", "lake_boulder_1", "rubble_stone", Vector2(7.5, 19.5), "砸碎湖畔碎石")
	_add_boulder(ysort, root, "LakeBoulder_2", "lake_boulder_2", "boulder_med", Vector2(32.5, 20.5), "砸碎灰岩巨石")
	_add_boulder(ysort, root, "LakeBoulder_3", "lake_boulder_3", "iron_rubble", Vector2(3.5, 8.5), "砸碎含铁碎石")
	_add_boulder(ysort, root, "LakeBoulder_4", "lake_boulder_4", "stone_ruin_pillar", Vector2(36.5, 9.0), "敲碎湖畔古石柱")
	_add_bramble(ysort, root, "LakeBramble_1", "lake_bramble_1", "bramble_bush", "wildflower", Vector2(5.5, 14.5), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "LakeBramble_2", "lake_bramble_2", "round_shrub", "apple_berry", Vector2(33.5, 5.5), "挥剑修剪灌木丛")
	_add_gatherable(ysort, root, "LakeSeashell", "lake_seashell_1", "forage", "seashell", "seashell", Vector2(29.8, 13.5), 1, 35.0, "", "拾取扇贝壳")
	_add_gatherable(ysort, root, "LakeStarfish", "lake_starfish_1", "forage", "starfish", "starfish", Vector2(8.5, 16.5), 1, 35.0, "", "拾取橙海星")
	_add_gatherable(ysort, root, "LakeDigSpot", "lake_dig_1", "dig", "", "seashell", Vector2(32.5, 17.5), 1, 40.0, "", "挖掘湖畔闪光点")
	var tex_crab := load("res://assets/sprites/props/sunnyside/crab_strip2.png") as Texture2D
	_add_farm_animal(ysort, root, "BeachCrab_1", tex_crab, Vector2(9.2, 19.5), 16.0, 2, "", "", "沙滩小蟹")
	_add_farm_animal(ysort, root, "BeachCrab_2", tex_crab, Vector2(29.8, 17.0), 14.0, 2, "", "", "沙滩小蟹")

	_add_flower(ysort, root, "lake_flower_1", Vector2(11.5, 6.2))
	_add_flower(ysort, root, "lake_flower_2", Vector2(34.5, 14.5))
	_add_spawn(m["spawns"], root, "DefaultSpawn", Vector2(15.5 * 16.0, 7.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromValley", Vector2(15.5 * 16.0, 2.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromMarket", Vector2(37.5 * 16.0, 12.0 * 16.0))
	_add_portal(m["portals"], root, "ToStreamValley", Vector2(15.5 * 16.0, 0.5 * 16.0), "stream_valley", "FromLake", Vector2(56, 16))
	_add_portal(m["portals"], root, "ToWindmillMarket", Vector2(39.5 * 16.0, 12.0 * 16.0), "windmill_market", "FromLake")

	_save_scene(root, "res://scenes/world/mirror_lake.tscn")


func _build_windmill_market() -> void:
	var w := 40
	var h := 24
	var m := _create_base_map("windmill_market", w, h, false)
	var root: Node2D = m["root"]
	var ground: TileMapLayer = m["ground"]
	var decor: TileMapLayer = m["decor"]
	var ysort: Node2D = m["ysort"]

	# West road from Mirror Lake, north orchard road from Cottage Yard, & east avenue to Tiny City
	_paint_dirt_rect(ground, 0, 11, 13, 12)
	_paint_dirt_rect(ground, 14, 0, 15, 8)
	_paint_dirt_rect(ground, 28, 11, 39, 12)
	_apply_dirt_edges(ground, w, h)

	# Cobblestone village market square (x = 13..27, y = 8..16)
	for y in range(8, 17):
		for x in range(13, 28):
			ground.set_cell(Vector2i(x, y), 0, T_PLAT_EDGE if y == 16 else T_PLAT_STONE)

	# Southeast golden wheat fields & flowerbeds
	for y in range(16, 21):
		for x in range(29, 37):
			ground.set_cell(Vector2i(x, y), 0, T_SOIL if y == 16 else T_GRASS_A)
			decor.set_cell(Vector2i(x, y), 0, (T_PINK_FLW if x % 2 == 0 else T_BLUE_FLW) if y == 16 else T_WHEAT)
	for x in range(29, 37):
		decor.set_cell(Vector2i(x, 15), 0, T_FENCE_H)

	# Plaza crates, flowerpots & street lamps
	for lx in [13, 27]:
		decor.set_cell(Vector2i(lx, 8), 0, T_LAMP_BASE)
		decor.set_cell(Vector2i(lx, 7), 0, T_LAMP_HEAD)
		decor.set_cell(Vector2i(lx, 15), 0, T_FLOWERPOT)
	decor.set_cell(Vector2i(18, 9), 0, T_CRATE)
	decor.set_cell(Vector2i(23, 9), 0, T_CRATE)
	decor.set_cell(Vector2i(18, 15), 0, T_FLOWERPOT)
	decor.set_cell(Vector2i(23, 15), 0, T_FLOWERPOT)

	# Grand pastoral Windmill at north of square + animated sails + 2 symmetrical MarketStalls
	_add_windmill(ysort, root, "Windmill", Vector2(20.5, 8.2))
	_add_animated_prop(ysort, root, "WindmillSails", "res://assets/sprites/props/sunnyside/windmill_sails_strip9.png", 9, 8.0, Vector2(20.5, 4.8), Vector2(0.55, 0.55), 4)
	_add_market_stall(ysort, root, "MarketStall_1", Vector2(15.5, 11.2))
	_add_gatherable(ysort, root, "MarketSeedShop", "market_seed_shop", "facility", "seed_shop", "", Vector2(15.5, 12.6), 1, 0.0, "facility_seed_shop", "在种子铺选购当季种子")
	_add_market_stall(ysort, root, "MarketStall_2", Vector2(25.5, 11.2))

	# Blacksmith Workshop (west square) + Well + HeroStatue
	_add_sunnyside_actor(
		ysort, root, "BlacksmithNPC", "blacksmith", "npc_blacksmith_hub", "找铁匠阿锻聊聊",
		"res://assets/sprites/characters/blacksmith_idle.png", 9, Vector2(12.5, 9.2),
		"res://assets/sprites/characters/blacksmith_hammering.png", 23, "", 0,
		Vector2(0.85, 0.85), Vector2(0, -6), "met_blacksmith"
	)
	_add_prop_obstacle(ysort, root, "Furnace", load("res://assets/sprites/props/sunnyside/furnace.png"), Vector2(7.5 * 16.0, 8.5 * 16.0), Vector2(0, -10), Vector2(24, 14), Vector2(0, -2))
	_add_animated_prop(ysort, root, "FurnaceFire", "res://assets/sprites/vfx/fire_01_strip4.png", 4, 8.0, Vector2(7.5, 8.8), Vector2(1.1, 1.1), 4)
	_add_gatherable(ysort, root, "Anvil", "market_anvil", "facility", "anvil", "", Vector2(9.5, 8.2), 1, 0.0, "facility_anvil", "使用铁匠锻造铁砧")
	_add_gatherable(ysort, root, "WaterTrough", "market_water_trough", "facility", "water_trough", "", Vector2(11.5, 8.2), 1, 0.0, "facility_trough", "从蓄水槽取用清泉")
	_add_gatherable(ysort, root, "RoofedWell", "market_well", "facility", "well_roofed", "", Vector2(7.5, 14.5), 1, 0.0, "facility_well", "从古井打取清泉")
	_add_gatherable(ysort, root, "HeroStatue", "market_hero_statue", "facility", "statue", "", Vector2(28.0, 8.2), 1, 0.0, "facility_statue", "瞻仰山谷英雄雕像")

	# South 7-Crop Market Garden & Crate
	var market_crops: Array[String] = ["beetroot", "cauliflower", "kale", "parsnip", "potato", "radish", "wheat"]
	for i in range(market_crops.size()):
		var cid := market_crops[i]
		_add_market_plot(ysort, root, "market_plot_" + cid, cid, Vector2(17.0 + float(i) * 1.5, 18.5))
	_add_shipping_crate(ysort, root, "MarketShippingCrate", Vector2(28.0, 18.5))

	_add_gatherable(ysort, root, "AutumnFestivalStall", "market_festival_stall", "facility", "festival_stall", "", Vector2(17.0, 13.4), 1, 0.0, "facility_festival_stall", "丰收祭摊位", Vector2(0.85, 0.85))
	_add_scenic_bench(ysort, root, "MarketBench", Vector2(20.5, 14.5), "bench_windmill_market")
	_add_gatherable(ysort, root, "MarketQuestBoard", "market_quest_board", "facility", "quest_board", "", Vector2(24.5, 13.2), 1, 0.0, "facility_quest_board", "查看今日委托板")
	_add_sign(ysort, root, "MarketSign", Vector2(11.5, 10.0), "风车集市\n← 镜湖浅滩 | 北返 ↑ 橡树小屋庭院 | 东行 → 晴空微缩小镇")

	_add_oak(ysort, root, 1, Vector2(6.5, 6.5))
	_add_oak(ysort, root, 2, Vector2(8.0, 18.5))
	_add_cherry(ysort, root, 1, Vector2(31.5, 6.5))
	_add_cherry(ysort, root, 2, Vector2(14.5, 20.5))
	_add_bush(ysort, root, 1, Vector2(10.5, 6.5))
	_add_bush(ysort, root, 2, Vector2(29.5, 9.0))
	_add_tree_variant(ysort, root, "MarketSpruce_1", "market_spruce_1", "tree_spruce", Vector2(4.0, 5.5), "砍伐集市云杉")
	_add_tree_variant(ysort, root, "MarketSapling_1", "market_sapling_1", "tree_sapling", Vector2(36.0, 6.5), "砍伐细柏幼树")
	_add_tree_variant(ysort, root, "MarketForestOak_1", "market_forest_oak_1", "forest_oak", Vector2(4.0, 17.5), "砍伐深林橡树")
	_add_tree_variant(ysort, root, "MarketTree_1", "market_tree_1", "tree_01", Vector2(10.5, 19.5), "砍伐阔叶林木")
	_add_tree_variant(ysort, root, "MarketTree_2", "market_tree_2", "tree_02", Vector2(34.5, 9.0), "砍伐果木树", "apple_berry")
	_add_boulder(ysort, root, "MarketBoulder_1", "market_boulder_1", "rubble_stone", Vector2(5.5, 15.0), "砸碎集市旁碎石")
	_add_boulder(ysort, root, "MarketBoulder_2", "market_boulder_2", "boulder_med", Vector2(37.5, 15.0), "砸碎麦田旁巨石")
	_add_boulder(ysort, root, "MarketBoulder_3", "market_boulder_3", "iron_rubble", Vector2(3.5, 9.0), "砸碎含铁碎石")
	_add_bramble(ysort, root, "MarketBramble_1", "market_bramble_1", "bramble_bush", "wildflower", Vector2(5.5, 19.5), "挥剑清理荆棘丛")
	_add_bramble(ysort, root, "MarketBramble_2", "market_bramble_2", "round_shrub", "apple_berry", Vector2(37.5, 18.5), "挥剑修剪灌木丛")

	_add_flower(ysort, root, "market_flower_1", Vector2(9.5, 14.5))
	_add_flower(ysort, root, "market_flower_2", Vector2(27.5, 20.8))

	_add_spawn(m["spawns"], root, "DefaultSpawn", Vector2(20.5 * 16.0, 12.8 * 16.0))
	_add_spawn(m["spawns"], root, "FromYard", Vector2(14.5 * 16.0, 2.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromLake", Vector2(2.5 * 16.0, 12.0 * 16.0))
	_add_spawn(m["spawns"], root, "FromCity", Vector2(37.5 * 16.0, 12.0 * 16.0))

	_add_portal(m["portals"], root, "ToCottageYard", Vector2(14.5 * 16.0, 0.5 * 16.0), "cottage_yard", "FromMarket", Vector2(56, 16))
	_add_portal(m["portals"], root, "ToMirrorLake", Vector2(0.5 * 16.0, 12.0 * 16.0), "mirror_lake", "FromMarket")
	_add_portal(m["portals"], root, "ToTinyCity", Vector2(39.5 * 16.0, 12.0 * 16.0), "tiny_city", "FromMarket")

	_save_scene(root, "res://scenes/world/windmill_market.tscn")


func _build_cottage_interior() -> void:
	var w := 18
	var h := 13
	var m := _create_16px_map("cottage_interior", w, h, TILESET_INTERIOR_RES, true, true)
	var root: Node2D = m["root"]
	var ground: TileMapLayer = m["ground"]
	var decor: TileMapLayer = m["decor"]
	var ysort: Node2D = m["ysort"]

	for y in range(h):
		for x in range(w):
			ground.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))

	# Warm timber walls along top (rows 0..1) and perimeter borders
	for x in range(w):
		if x == 4 or x == 12:
			ground.set_cell(Vector2i(x, 0), 0, Vector2i(2, 0))
			ground.set_cell(Vector2i(x, 1), 0, Vector2i(2, 1))
		elif x == 5 or x == 13:
			ground.set_cell(Vector2i(x, 0), 0, Vector2i(3, 0))
			ground.set_cell(Vector2i(x, 1), 0, Vector2i(3, 1))
		else:
			ground.set_cell(Vector2i(x, 0), 0, Vector2i(1, 0))
			ground.set_cell(Vector2i(x, 1), 0, Vector2i(1, 1))

	for y in range(2, h):
		ground.set_cell(Vector2i(0, y), 0, Vector2i(1, 1))
		if y != 6 and y != 7:
			ground.set_cell(Vector2i(w - 1, y), 0, Vector2i(1, 1))
	for x in range(w):
		if x != 8 and x != 9:
			ground.set_cell(Vector2i(x, h - 1), 0, Vector2i(1, 1))

	# Crimson woven rug under dining zone (child of root before YSortRoot so it sits above GroundLayer and below furniture/player)
	_add_simple_prop(root, root, "RugCrimson", "res://assets/sprites/interior/rug_crimson.png", Vector2(9.0, 7.2), Vector2.ZERO, Vector2(1.4, 1.2), 0)
	root.move_child(root.get_node("RugCrimson"), ysort.get_index())
	_add_simple_prop(ysort, root, "WallPainting", "res://assets/sprites/interior/wall_painting.png", Vector2(9.0, 1.3), Vector2.ZERO, Vector2(1.2, 1.2), 1)
	_add_simple_prop(ysort, root, "PottedSunflower_1", "res://assets/sprites/interior/potted_sunflower.png", Vector2(2.2, 2.5))
	_add_simple_prop(ysort, root, "PottedSunflower_2", "res://assets/sprites/interior/potted_sunflower.png", Vector2(15.6, 2.5))
	var chair_l := CHAIR_SCENE.instantiate()
	chair_l.name = "WoodChair_1"
	chair_l.position = Vector2(7.5 * 16.0, 7.2 * 16.0)
	chair_l.set("seat_facing", "right")
	ysort.add_child(chair_l)
	chair_l.owner = root
	var chair_r := CHAIR_SCENE.instantiate()
	chair_r.name = "WoodChair_2"
	chair_r.position = Vector2(10.5 * 16.0, 7.2 * 16.0)
	chair_r.set("seat_facing", "left")
	ysort.add_child(chair_r)
	chair_r.owner = root

	# Interactive cozy furniture
	_add_gatherable(ysort, root, "BedRed", "interior_bed", "facility", "bed_red", "", Vector2(3.0, 3.6), 1, 0.0, "facility_bed", "在红格暖床小憩")
	_add_gatherable(ysort, root, "Wardrobe", "interior_wardrobe", "facility", "wardrobe", "", Vector2(6.5, 3.3), 1, 0.0, "facility_wardrobe", "打开换装衣橱")
	_add_gatherable(ysort, root, "Bookshelf", "interior_bookshelf", "facility", "bookshelf", "", Vector2(11.5, 3.3), 1, 0.0, "open_backpack", "翻阅物产图鉴书架")
	_add_gatherable(ysort, root, "DiningTable", "interior_table", "facility", "dining_table", "", Vector2(9.0, 6.8), 1, 0.0, "facility_stove", "田园料理餐桌")

	decor.set_cell(Vector2i(8, h - 1), 0, Vector2i(0, 0))
	decor.set_cell(Vector2i(9, h - 1), 0, Vector2i(0, 0))

	_add_spawn(m["spawns"], root, "DefaultSpawn", Vector2(9.0 * 16.0, 10.2 * 16.0))
	_add_spawn(m["spawns"], root, "FromYard", Vector2(9.0 * 16.0, 10.6 * 16.0))
	_add_spawn(m["spawns"], root, "FromFarm", Vector2(15.5 * 16.0, 7.0 * 16.0))

	_add_portal(m["portals"], root, "ToCottageYard", Vector2(9.0 * 16.0, 12.4 * 16.0), "cottage_yard", "FromInterior", Vector2(44, 16))
	_add_portal(m["portals"], root, "ToFarmGarden", Vector2(17.4 * 16.0, 7.0 * 16.0), "cottage_yard", "FromInteriorFarm", Vector2(16, 40))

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
	var w := 38
	var h := 22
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

	# East-west avenue (y = 10..12) + North-south street (x = 18..19)
	for x in range(w):
		ground.set_cell(Vector2i(x, 10), 0, Vector2i(1, 5))
		ground.set_cell(Vector2i(x, 11), 0, Vector2i(4, 5))
		ground.set_cell(Vector2i(x, 12), 0, Vector2i(1, 6))
	for y in range(7, 19):
		if y < 10 or y > 12:
			ground.set_cell(Vector2i(18, y), 0, Vector2i(1, 5))
			ground.set_cell(Vector2i(19, y), 0, Vector2i(2, 5))
	# Crosswalks
	for cy in [10, 11, 12]:
		ground.set_cell(Vector2i(10, cy), 0, Vector2i(4, 6))
		ground.set_cell(Vector2i(27, cy), 0, Vector2i(4, 6))

	# 4 multi-story brick & tan shop buildings on north & south blocks
	_paint_city_building(ground, 4, 2, 6, 2, false)
	_paint_city_building(ground, 12, 2, 5, 2, true)
	_paint_city_building(ground, 21, 2, 6, 2, false)
	_paint_city_building(ground, 29, 2, 5, 2, true)

	# South park promenade flower planters, trees, lamps, bus stop & hydrants
	for px in [5, 13, 23, 30]:
		decor.set_cell(Vector2i(px, 16), 0, Vector2i(9, 6))
		decor.set_cell(Vector2i(px + 1, 16), 0, Vector2i(10, 6))
		decor.set_cell(Vector2i(px + 2, 16), 0, Vector2i(11, 6))
	decor.set_cell(Vector2i(2, 9), 0, Vector2i(0, 8))
	decor.set_cell(Vector2i(35, 9), 0, Vector2i(0, 7))
	decor.set_cell(Vector2i(9, 8), 0, Vector2i(2, 7))
	decor.set_cell(Vector2i(28, 8), 0, Vector2i(2, 7))
	decor.set_cell(Vector2i(16, 14), 0, Vector2i(6, 8))
	decor.set_cell(Vector2i(21, 14), 0, Vector2i(6, 8))
	for tx in [3, 17, 20, 34]:
		decor.set_cell(Vector2i(tx, 14), 0, Vector2i(7 if tx % 2 == 1 else 8, 5))
		decor.set_cell(Vector2i(tx, 15), 0, Vector2i(7 if tx % 2 == 1 else 8, 6))

	# Vehicles
	var van := Node2D.new()
	van.name = "CityShuttleVan"
	van.set_script(CITY_VEHICLE_SCRIPT)
	van.set("vehicle_texture", load("res://assets/sprites/city/city_van.png"))
	van.set("start_pos", Vector2(4.0 * 16.0, 11.4 * 16.0))
	van.set("end_pos", Vector2(33.5 * 16.0, 11.4 * 16.0))
	van.set("speed", 36.0)
	ysort.add_child(van)
	van.owner = root

	var truck := Node2D.new()
	truck.name = "CityDeliveryTruck"
	truck.set_script(CITY_VEHICLE_SCRIPT)
	truck.set("vehicle_texture", load("res://assets/sprites/city/city_truck.png"))
	truck.set("start_pos", Vector2(33.5 * 16.0, 12.2 * 16.0))
	truck.set("end_pos", Vector2(4.0 * 16.0, 12.2 * 16.0))
	truck.set("speed", 30.0)
	ysort.add_child(truck)
	truck.owner = root

	# NPCs, bench & sign
	_add_sunnyside_actor(
		ysort, root, "CityGrocerNPC", "city_grocer", "npc_city_grocer_hub", "逛逛晴空杂货铺",
		"res://assets/sprites/city/city_grocer.png", 1, Vector2(6.5, 7.8),
		"", 0, "", 0, Vector2(1.2, 1.2), Vector2(0, -6), "met_city_grocer"
	)
	_add_sunnyside_actor(
		ysort, root, "CityCourierNPC", "city_courier", "npc_city_courier_hub", "找快递员阿速交单",
		"res://assets/sprites/city/city_courier.png", 1, Vector2(23.5, 7.8),
		"", 0, "", 0, Vector2(1.2, 1.2), Vector2(0, -6), "met_city_courier"
	)
	_add_farm_animal(ysort, root, "CityStrollingBoy", load("res://assets/sprites/city/city_boy.png"), Vector2(14.5, 14.5), 22.0, 1, "", "", "小镇少年")
	_add_scenic_bench(ysort, root, "CityBench", Vector2(18.5, 15.8), "bench_tiny_city")
	_add_sign(ysort, root, "CitySign", Vector2(11.5, 9.2), "晴空微缩小镇\n← 西门返 风车集市 | 东门通 → 林间小站")

	_add_spawn(m["spawns"], root, "DefaultSpawn", Vector2(18.5 * 16.0, 14.0 * 16.0))
	_add_spawn(m["spawns"], root, "FromMarket", Vector2(2.5 * 16.0, 11.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromStation", Vector2(35.5 * 16.0, 11.5 * 16.0))

	_add_portal(m["portals"], root, "ToWindmillMarket", Vector2(0.5 * 16.0, 11.5 * 16.0), "windmill_market", "FromCity")
	_add_portal(m["portals"], root, "ToStationPath", Vector2(37.5 * 16.0, 11.5 * 16.0), "station_path", "FromCity")

	_save_scene(root, "res://scenes/world/tiny_city.tscn")


func _build_tiny_ski() -> void:
	var w := 38
	var h := 26
	var m := _create_16px_map("tiny_ski", w, h, TILESET_SKI_RES, false, true)
	var root: Node2D = m["root"]
	var ground: TileMapLayer = m["ground"]
	var decor: TileMapLayer = m["decor"]
	var ysort: Node2D = m["ysort"]

	# Alpine snow base
	for y in range(h):
		for x in range(w):
			ground.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))

	# Groomed central slalom piste (x = 15..22, y = 3..23) + jump lip at y = 14..15
	for y in range(3, 24):
		for x in range(15, 23):
			var tile := Vector2i(2, 0)
			if x == 15:
				tile = Vector2i(1, 0)
			elif x == 22:
				tile = Vector2i(3, 0)
			ground.set_cell(Vector2i(x, y), 0, tile)
	for x in range(16, 22):
		ground.set_cell(Vector2i(x, 14), 0, Vector2i(2, 1))
		ground.set_cell(Vector2i(x, 15), 0, Vector2i(2, 0))

	# Pine borders & red/blue safety nets
	for y in range(2, 23, 3):
		decor.set_cell(Vector2i(12, y), 0, Vector2i(6, 1))
		decor.set_cell(Vector2i(25, y), 0, Vector2i(6, 1))
		decor.set_cell(Vector2i(14, y), 0, Vector2i(10, 0))
		decor.set_cell(Vector2i(23, y), 0, Vector2i(11, 0))
	for x in range(3, 12, 4):
		decor.set_cell(Vector2i(x, 6), 0, Vector2i(6, 0))
		decor.set_cell(Vector2i(x, 14), 0, Vector2i(7, 1))
	for x in range(28, 36, 3):
		decor.set_cell(Vector2i(x, 7), 0, Vector2i(6, 0))
		decor.set_cell(Vector2i(x, 16), 0, Vector2i(6, 2))

	# West gondola cable & towers (x = 6, y = 4..21)
	decor.set_cell(Vector2i(6, 3), 0, Vector2i(6, 3))
	for y in range(4, 21):
		decor.set_cell(Vector2i(6, y), 0, Vector2i(6, 4))
	decor.set_cell(Vector2i(6, 21), 0, Vector2i(6, 5))
	decor.set_cell(Vector2i(28, 22), 0, Vector2i(11, 3))

	# Gondola cab + Slalom controller + Yeti Coach + Skiers + Snowman + Bench + Chest
	_add_simple_prop(ysort, root, "SkiGondola", "res://assets/sprites/ski/ski_gondola.png", Vector2(6.0, 21.0), Vector2.ZERO, Vector2.ONE, 8)

	var slalom := Node2D.new()
	slalom.name = "SkiSlalomController"
	slalom.set_script(SKI_SLALOM_SCRIPT)
	slalom.position = Vector2(18.5 * 16.0, 4.0 * 16.0)
	ysort.add_child(slalom)
	slalom.owner = root

	_add_sunnyside_actor(
		ysort, root, "YetiCoachNPC", "yeti", "npc_yeti_hub", "找雪怪白团开启滑雪赛",
		"res://assets/sprites/ski/ski_yeti_strip3.png", 3, Vector2(16.0, 3.8),
		"", 0, "", 0, Vector2(1.25, 1.25), Vector2(0, -7), "met_yeti"
	)
	_add_farm_animal(ysort, root, "SkierGreen", load("res://assets/sprites/ski/ski_skier_green_strip2.png"), Vector2(11.0, 21.5), 20.0, 2, "", "", "绿衣滑雪客")
	_add_farm_animal(ysort, root, "SkierPink", load("res://assets/sprites/ski/ski_skier_pink_strip2.png"), Vector2(26.5, 21.5), 20.0, 2, "", "", "粉衣滑雪客")
	_add_gatherable(ysort, root, "Snowman", "ski_snowman", "facility", "ski_snowman", "", Vector2(25.5, 22.5), 1, 0.0, "facility_snowman", "堆小雪人")
	_add_gatherable(ysort, root, "SkiSummitChest", "ski_summit_chest", "chest", "", "gold_ore", Vector2(10.5, 4.2), 1, 0.0, "", "开启山巅雪藏宝箱")
	_add_scenic_bench(ysort, root, "SkiBench", Vector2(29.0, 20.5), "bench_tiny_ski")
	_add_sign(ysort, root, "SkiSign", Vector2(28.0, 23.5), "云顶滑雪场\n← 西行返 微风松林 | 南下 ↓ 星光山丘")

	_add_spawn(m["spawns"], root, "DefaultSpawn", Vector2(18.5 * 16.0, 23.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromHill", Vector2(31.5 * 16.0, 23.5 * 16.0))
	_add_spawn(m["spawns"], root, "FromWoods", Vector2(2.5 * 16.0, 18.5 * 16.0))

	_add_portal(m["portals"], root, "ToStarlightHill", Vector2(31.5 * 16.0, 25.5 * 16.0), "starlight_hill", "FromSki", Vector2(56, 16))
	_add_portal(m["portals"], root, "ToWhisperingWoods", Vector2(0.5 * 16.0, 18.5 * 16.0), "whispering_woods", "FromSki")

	_save_scene(root, "res://scenes/world/tiny_ski.tscn")
