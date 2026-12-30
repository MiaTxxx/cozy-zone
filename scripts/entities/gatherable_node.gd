extends Area2D

signal gathered(kind: String, variant: String, pos: Vector2)

const TEX_STUMP := preload("res://assets/sprites/props/sunnyside/tree_stump.png")
# Each region is centred on the trunk with its roots at the bottom edge.
# Snow-covered counterparts use the same framing in the second row.
const WOODLAND_REGIONS := {
	"tree_01": Rect2(14, 40, 376, 376),
	"tree_02": Rect2(411, 20, 302, 396),
	"tree_spruce": Rect2(746, 0, 290, 416),
	"tree_sapling": Rect2(1093, 10, 194, 406),
	"forest_oak": Rect2(1313, 4, 460, 412),
}
const GROVE_CELL := Vector2(288,216)
const GROVE := ["oak","birch","willow","spruce","cherry","pine","apple","poplar","dogwood"]
# Art is independent of the harvest variant, which sets axe hits and yield.
@export_enum("auto", "oak","birch","willow","spruce","cherry","pine","apple","poplar","dogwood","tree_01","tree_02","forest_oak","tree_sapling","tree_spruce") var canopy_style := "auto"
@export var canopy_height := 0.0
const WINTER_ROW := Vector2(0, 443)
const TEX_CHEST_CLOSED := preload("res://assets/sprites/props/sunnyside/chest_closed.png")
const TEX_CHEST_OPEN := preload("res://assets/sprites/props/sunnyside/chest_open.png")
const TEX_GLINT_6 := preload("res://assets/sprites/vfx/glint_01_strip6.png")
const TEX_GLINT_4 := preload("res://assets/sprites/vfx/glint_02_strip4.png")
const TEX_SANDTIMER := preload("res://assets/ui/tools/sandtimer.png")
const TEX_SEARCH := preload("res://assets/ui/tools/search.png")

const TEX_BRANCH_TWIG := preload("res://assets/sprites/vfx/tools/branch_twig.png")
const TEX_LEAF_CLUSTER := preload("res://assets/sprites/vfx/tools/leaf_cluster.png")
const TEX_WOOD_CHIP := preload("res://assets/sprites/vfx/tools/wood_chip.png")
const TEX_LOG_PIECE := preload("res://assets/sprites/vfx/tools/log_piece.png")
const TEX_STONE_CHIP := preload("res://assets/sprites/vfx/tools/stone_chip.png")
const TEX_DIRT_CLOD := preload("res://assets/sprites/vfx/tools/dirt_clod.png")
const TEX_BOBBER_FLOAT := preload("res://assets/sprites/vfx/tools/bobber_float.png")
const TEX_ALERT := preload("res://assets/ui/sunnyside/emotes/expression_alerted.png")
const SoftShadow := preload("res://scripts/utils/soft_shadow.gd")

@export var node_id: String = ""
@export var kind: String = "forage"
@export var variant: String = ""
@export var reward_item: String = "wood"
@export var reward_amount: int = 1
@export var cooldown_sec: float = 40.0
@export var facility_story_id: String = ""
@export var prompt_title: String = ""
@export var custom_scale: Vector2 = Vector2.ONE
@export var solid_obstacle: bool = false
@export var one_shot: bool = false

var max_hits: int = 1
var hits_left: int = 1
var is_felling: bool = false
var is_busy: bool = false
var _wood_given_so_far: int = 0
# One facility activation per gesture: the hold-to-repeat tool path re-fires the
# fallback interact every 400 ms, which used to repeat the festival toast (and
# any other refused facility use) for as long as the key was held.
const FACILITY_REPRESS_MSEC := 250
var _last_facility_use_msec: int = -FACILITY_REPRESS_MSEC
# The fishing overlay answers through an await; a teardown that skips `finished`
# would strand the spot, so the instance is tracked and settled when it leaves.
var _fishing_mini: Node = null
var _fishing_player_ref: WeakRef = null
# Client chest opens are settled by the server a round trip later. Without this
# window a double tap sent a second RPC and came back with "已经被同伴开启过了"
# about the player's own chest.
const CHEST_OPEN_REPLY_MSEC := 2500
var _chest_open_sent_msec: int = -CHEST_OPEN_REPLY_MSEC
var _fish_rng := RandomNumberGenerator.new()
var _green_bars: Array[Texture2D] = []
var _bar_hide_tween: Tween = null
var _shake_tween: Tween = null
var _fall_tween: Tween = null
var _world_season_mat: Material = null

@onready var stump_sprite: Sprite2D = $StumpSprite
@onready var main_sprite: AnimatedSprite2D = $MainSprite
@onready var sparkle_sprite: AnimatedSprite2D = $SparkleSprite
@onready var hit_bar_sprite: Sprite2D = $HitBarSprite
@onready var obstacle_body: StaticBody2D = $ObstacleBody
@onready var obstacle_shape: CollisionShape2D = $ObstacleBody/CollisionShape2D
@onready var gather_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	_fish_rng.seed = hash(_effective_id()) ^ 0x5A17
	_preload_bars()
	max_hits = _compute_max_hits()
	hits_left = max_hits
	_setup_visuals()
	_add_ground_shadow()
	GameState.state_changed.connect(_refresh_state)
	GameState.season_changed.connect(_on_season_changed)
	_refresh_state()

func _exit_tree() -> void:
	if is_felling and not NetworkManager.is_multiplayer():
		var eff_id := _effective_id()
		var total_wood := _compute_total_tree_wood()
		var rem_wood := maxi(0, total_wood - _wood_given_so_far)
		if rem_wood > 0:
			GameState.add_item("wood", rem_wood)
			# Only the unrefunded felling counts as a chop: when the impact already
			# paid out (_wood_given_so_far == total) the fall callback advanced the
			# quest, and counting again here made one tree progress two chops.
			GameState.advance_quests("chop", 1)
		GameState.set_gather_cooldown(eff_id, cooldown_sec if cooldown_sec > 0.0 else 45.0)
		is_felling = false


func _effective_id() -> String:
	return node_id if not node_id.is_empty() else ("gather_" + str(name))


func _preload_bars() -> void:
	_green_bars.clear()
	for i in range(7):
		var path := "res://assets/ui/sunnyside/bars/greenbar_%02d.png" % i
		if ResourceLoader.exists(path):
			var gt := load(path) as Texture2D
			if gt != null:
				_green_bars.append(gt)


func _compute_max_hits() -> int:
	match kind:
		"tree":
			if variant in ["tall_oak", "oak_tree", "tall_pine", "tall_cherry", "cherry_tree", "tall_broadleaf"]:
				return 4
			return 3
		"ore":
			return 3
		"boulder":
			if variant in ["boulder_med", "iron_boulder", "stone_ruin_pillar"]:
				return 3
			return 2
		"bramble":
			return 2
		_:
			return 1


func _add_ground_shadow() -> void:
	if (kind not in ["tree", "boulder", "bramble"] and variant != "dining_table") or get_node_or_null("Shadow") != null:
		return
	var shadow := SoftShadow.new()
	shadow.name = "Shadow"
	shadow.position = Vector2(0, 1)
	match kind:
		"tree":
			shadow.radius = Vector2(18, 6) * maxf(0.5, custom_scale.x)
			if canopy_height>0:
				shadow.radius = Vector2(0.14 if canopy_style in ["poplar","tree_sapling"] else 0.24,0.07)*canopy_height
			if variant.begins_with("tall_"):
				shadow.radius *= 1.2
		"boulder":
			shadow.radius = Vector2(10, 4)
		"facility":
			shadow.radius = Vector2(17, 4)
			shadow.position.y = 0
		_:
			shadow.radius = Vector2(8, 3)
	add_child(shadow)


func _compute_total_tree_wood() -> int:
	var wood_amt := maxi(3, maxi(1, reward_amount))
	if variant in ["tall_oak", "oak_tree", "tall_pine", "tall_broadleaf", "forest_oak"]:
		wood_amt = maxi(4, wood_amt)
	return wood_amt


func _make_strip_frames(tex: Texture2D, count: int, fps: float = 5.0, loop: bool = true) -> SpriteFrames:
	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")
	sf.add_animation("default")
	sf.set_animation_speed("default", fps)
	sf.set_animation_loop("default", loop)
	if tex == null or count <= 0:
		return sf
	var fw := maxi(1, int(tex.get_width() / count))
	var fh := tex.get_height()
	for i in range(count):
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(i * fw, 0, fw, fh)
		sf.add_frame("default", at)
	return sf


func _tree_ready_offset() -> Vector2:
	match variant:
		"tall_pine":
			return Vector2(0, -95)
		"tall_oak", "tall_cypress", "tall_broadleaf", "tall_cherry":
			return Vector2(0, -87)
		"oak_tree":
			return Vector2(0, -64)
		"cherry_tree":
			return Vector2(0, -62)
		"tree_02":
			return Vector2(0, -18.5)
		"tree_01":
			return Vector2(0, -17)
		"forest_oak":
			return Vector2(0, -16.5)
		"tree_spruce", "tree_sapling":
			return Vector2(0, -16)
		_:
			return Vector2(0, -16)


func _tree_canopy_height() -> float:
	if canopy_height>0:
		return canopy_height*0.56
	match variant:
		"tall_pine":
			return clampf(192.0 * custom_scale.y * 0.56, 40.0, 80.0)
		"tall_oak", "tall_cypress", "tall_broadleaf", "tall_cherry":
			return clampf(176.0 * custom_scale.y * 0.54, 38.0, 74.0)
		"oak_tree", "cherry_tree":
			return clampf(128.0 * custom_scale.y * 0.54, 34.0, 62.0)
		"tree_02":
			return 24.0 * custom_scale.y
		_:
			return 22.0 * custom_scale.y


func _leaf_tint_for_tree() -> Color:
	if GameState.current_season == "winter":
		return Color(0.90, 0.96, 1.0, 0.94)
	if canopy_style=="cherry" or (canopy_style=="auto" and variant in ["cherry_tree", "tall_cherry"]):
		return Color(1.0, 0.72, 0.84, 0.96)
	match GameState.current_season:
		"autumn":
			return Color(0.96, 0.68, 0.30, 0.96)
		"summer":
			return Color(0.38, 0.78, 0.42, 0.96)
		_:
			return Color(0.56, 0.88, 0.48, 0.96)


func _add_frames_to_anim(sf: SpriteFrames, anim_name: String, tex: Texture2D, count: int, fps: float, loop: bool) -> void:
	if tex == null or count <= 0:
		return
	if sf.has_animation(anim_name):
		sf.remove_animation(anim_name)
	sf.add_animation(anim_name)
	sf.set_animation_speed(anim_name, fps)
	sf.set_animation_loop(anim_name, loop)
	var fw := maxi(1, int(tex.get_width() / count))
	var fh := tex.get_height()
	for i in range(count):
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(i * fw, 0, fw, fh)
		sf.add_frame(anim_name, at)

func _canopy_id() -> String:
	if canopy_style != "auto":
		return canopy_style
	return "tree_01" if variant.is_empty() else variant

func _canopy_region(tree_id: String) -> Rect2:
	var cell := GROVE.find(tree_id)
	if cell<0:
		return WOODLAND_REGIONS.get(tree_id,Rect2())
	return Rect2(Vector2(cell%3,floori(cell/3.0))*GROVE_CELL,GROVE_CELL)

func _woodland_frames(region: Rect2) -> SpriteFrames:
	var grove := canopy_style in GROVE
	var atlas := load("res://assets/sprites/props/grove_seasons.png" if grove else "res://assets/sprites/props/woodland_trees.png") as Texture2D
	var winter_shift := Vector2(0,3*GROVE_CELL.y) if grove else WINTER_ROW
	var frames := SpriteFrames.new()
	frames.add_animation("winter")
	# Retain the two orchard trees' four-frame idle motion and seasonal pace.
	var step := 1 if grove else 2
	var sway := [0, step, 0, -step] if variant in ["tree_01", "tree_02", ""] else [0]
	for anim in ["default", "winter"]:
		frames.set_animation_speed(anim, 3.2 if anim == "winter" else 4.5)
		for dx in sway:
			var sprite := AtlasTexture.new()
			sprite.atlas = atlas
			sprite.region = Rect2(region.position + (winter_shift if anim == "winter" else Vector2.ZERO), region.size)
			sprite.margin = Rect2(2 + dx, 0, 4, 0)
			frames.add_frame(anim, sprite)
	return frames


func _setup_visuals() -> void:
	main_sprite.scale = custom_scale
	if stump_sprite != null:
		stump_sprite.texture = TEX_STUMP
		stump_sprite.visible = false
	if hit_bar_sprite != null:
		hit_bar_sprite.visible = false

	match kind:
		"tree":
			var sf: SpriteFrames
			var tree_id := _canopy_id()
			if tree_id in GROVE or WOODLAND_REGIONS.has(tree_id):
				sf = _woodland_frames(_canopy_region(tree_id))
			else:
				var tree_paths := {
					"tall_pine": "res://assets/sprites/props/tall/tall_pine.png",
					"tall_oak": "res://assets/sprites/props/tall/tall_oak.png",
					"tall_cypress": "res://assets/sprites/props/tall/tall_cypress.png",
					"tall_broadleaf": "res://assets/sprites/props/tall/tall_broadleaf.png",
					"tall_cherry": "res://assets/sprites/props/tall/tall_cherry.png",
					"oak_tree": "res://assets/sprites/props/oak_tree.png",
					"cherry_tree": "res://assets/sprites/props/cherry_tree.png",
				}
				var eff_var := variant if tree_paths.has(variant) else "tall_pine"
				var t_path := str(tree_paths[eff_var])
				var t_tex := load(t_path) as Texture2D
				sf = _make_strip_frames(t_tex, 1, 1.0, false)
				var win_path := "res://assets/sprites/props/winter/%s_winter.png" % eff_var
				if ResourceLoader.exists(win_path):
					_add_frames_to_anim(sf, "winter", load(win_path) as Texture2D, 1, 1.0, false)
			sf.add_animation("stump")
			sf.set_animation_speed("stump", 1.0)
			sf.set_animation_loop("stump", false)
			sf.add_frame("stump", TEX_STUMP)
			main_sprite.sprite_frames = sf
			main_sprite.offset = _tree_ready_offset()
			solid_obstacle = true
			if hit_bar_sprite != null:
				hit_bar_sprite.position = Vector2(0, -34)
		"ore":
			var v := variant if variant in ["stone", "iron", "crystal", "gold"] else "stone"
			var tex := load("res://assets/sprites/props/sunnyside/vein_%s.png" % v) as Texture2D
			main_sprite.sprite_frames = _make_strip_frames(tex, 1, 1.0, false)
			main_sprite.offset = Vector2(0, -12)
			sparkle_sprite.sprite_frames = _make_strip_frames(TEX_GLINT_6, 6, 7.0, true)
			sparkle_sprite.scale = Vector2(1.4, 1.4)
			sparkle_sprite.position = Vector2(0, -14)
			sparkle_sprite.play("default")
			solid_obstacle = true
			if hit_bar_sprite != null:
				hit_bar_sprite.position = Vector2(0, -24)
		"boulder":
			var boulder_paths := {
				"boulder_med": "res://assets/sprites/props/sunnyside/boulder_med.png",
				"rubble_stone": "res://assets/sprites/props/sunnyside/rubble_stone.png",
				"iron_boulder": "res://assets/sprites/props/sunnyside/iron_boulder.png",
				"iron_rubble": "res://assets/sprites/props/sunnyside/iron_rubble.png",
				"stone_ruin_pillar": "res://assets/sprites/props/sunnyside/stone_ruin_pillar.png",
			}
			var b_path := str(boulder_paths.get(variant, "res://assets/sprites/props/sunnyside/boulder_med.png"))
			var b_tex := load(b_path) as Texture2D
			main_sprite.sprite_frames = _make_strip_frames(b_tex, 1, 1.0, false)
			if variant == "stone_ruin_pillar":
				main_sprite.offset = Vector2(0, -6)
			elif variant == "rubble_stone" or variant == "iron_rubble":
				main_sprite.offset = Vector2(0, -8)
			else:
				main_sprite.offset = Vector2(0, -10)
			if variant == "iron_boulder" or variant == "iron_rubble":
				sparkle_sprite.sprite_frames = _make_strip_frames(TEX_GLINT_4, 4, 5.5, true)
				sparkle_sprite.scale = Vector2(1.2, 1.2)
				sparkle_sprite.position = Vector2(0, -10)
				sparkle_sprite.play("default")
			solid_obstacle = (variant != "rubble_stone" and variant != "iron_rubble")
			if hit_bar_sprite != null:
				hit_bar_sprite.position = Vector2(0, -22)
		"bramble":
			var bramble_paths := {
				"round_shrub": "res://assets/sprites/props/sunnyside/round_shrub.png",
				"bramble_bush": "res://assets/sprites/props/sunnyside/bramble_bush.png",
			}
			var br_path := str(bramble_paths.get(variant, "res://assets/sprites/props/sunnyside/bramble_bush.png"))
			var br_tex := load(br_path) as Texture2D
			main_sprite.sprite_frames = _make_strip_frames(br_tex, 1, 1.0, false)
			main_sprite.offset = Vector2(0, -10 if variant == "round_shrub" else -6)
			solid_obstacle = true
			if hit_bar_sprite != null:
				hit_bar_sprite.position = Vector2(0, -20)
		"dig":
			main_sprite.visible = false
			sparkle_sprite.sprite_frames = _make_strip_frames(TEX_GLINT_4, 4, 6.0, true)
			sparkle_sprite.scale = Vector2(1.6, 1.6)
			sparkle_sprite.position = Vector2(0, -2)
			sparkle_sprite.play("default")
			solid_obstacle = false
		"forage":
			if variant.begins_with("mushroom_"):
				var m_tex := load("res://assets/sprites/plants/%s.png" % variant) as Texture2D
				main_sprite.sprite_frames = _make_strip_frames(m_tex, 4, 4.5, true)
				main_sprite.offset = Vector2(0, -6)
			elif variant == "apple_bush":
				var b_tex := load("res://assets/sprites/props/sunnyside/apple_bush.png") as Texture2D
				main_sprite.sprite_frames = _make_strip_frames(b_tex, 1, 1.0, false)
				main_sprite.offset = Vector2(0, -12)
				solid_obstacle = true
			else:
				var f_path := "res://assets/sprites/items/%s.png" % (variant if not variant.is_empty() else reward_item)
				if ResourceLoader.exists(f_path):
					main_sprite.sprite_frames = _make_strip_frames(load(f_path) as Texture2D, 1, 1.0, false)
				main_sprite.offset = Vector2(0, -4)
		"fish_spot":
			main_sprite.visible = false
			sparkle_sprite.sprite_frames = _make_strip_frames(TEX_GLINT_6, 6, 6.5, true)
			sparkle_sprite.scale = Vector2(1.8, 1.8)
			sparkle_sprite.position = Vector2(0, 0)
			sparkle_sprite.play("default")
			solid_obstacle = false
			if gather_shape != null and gather_shape.shape is CircleShape2D:
				var cs := (gather_shape.shape as CircleShape2D).duplicate() as CircleShape2D
				cs.radius = 28.0
				gather_shape.shape = cs
		"chest":
			var sf := SpriteFrames.new()
			if sf.has_animation("default"):
				sf.remove_animation("default")
			sf.add_animation("closed")
			sf.add_frame("closed", TEX_CHEST_CLOSED)
			sf.add_animation("open")
			sf.add_frame("open", TEX_CHEST_OPEN)
			main_sprite.sprite_frames = sf
			main_sprite.offset = Vector2(0, -6)
			sparkle_sprite.sprite_frames = _make_strip_frames(TEX_GLINT_6, 6, 6.5, true)
			sparkle_sprite.scale = Vector2(1.4, 1.4)
			sparkle_sprite.position = Vector2(0, -12)
			sparkle_sprite.play("default")
			solid_obstacle = (variant != "water_chest")
			if variant == "water_chest" and gather_shape != null and gather_shape.shape is CircleShape2D:
				var cs := (gather_shape.shape as CircleShape2D).duplicate() as CircleShape2D
				cs.radius = 26.0
				gather_shape.shape = cs
		"facility":
			var tex_map := {
				"well_roofed": "res://assets/sprites/props/sunnyside/well_roofed.png",
				"anvil": "res://assets/sprites/props/sunnyside/anvil.png",
				"furnace": "res://assets/sprites/props/sunnyside/furnace.png",
				"campfire": "res://assets/sprites/props/sunnyside/campfire_ring.png",
				"statue": "res://assets/sprites/props/sunnyside/hero_statue.png",
				"water_trough": "res://assets/sprites/props/sunnyside/water_trough.png",
				"bed_red": "res://assets/sprites/interior/bed_red.png",
				"wardrobe": "res://assets/sprites/interior/wardrobe.png",
				"dining_table": "res://assets/sprites/interior/tea_table.png",
				"bookshelf": "res://assets/sprites/interior/bookshelf.png",
				"ski_snowman": "res://assets/sprites/ski/ski_snowman.png",
				"community_chest": "res://assets/sprites/props/sunnyside/chest_closed.png",
				"mailbox": "res://assets/sprites/props/mailbox.png",
				"quest_board": "res://assets/sprites/props/quest_board.png",
				"festival_stall": "res://assets/sprites/props/festival_stall.png",
				"seed_shop": "res://assets/sprites/props/seed_shop.png",
				"bakery": "res://assets/sprites/props/bakery.png",
				"fish_market": "res://assets/sprites/props/fish_market.png",
				"player_stall": "res://assets/sprites/props/market_stall.png",
				"retro_tv": "res://assets/sprites/interior/retro_tv.png",
				"minecart": "res://assets/sprites/props/sunnyside/minecart.png",
			}
			var f_path := str(tex_map.get(variant, ""))
			if not f_path.is_empty() and ResourceLoader.exists(f_path):
				var f_tex := load(f_path) as Texture2D
				main_sprite.sprite_frames = _make_strip_frames(f_tex, 1, 1.0, false)
				var stall := variant in ["festival_stall", "seed_shop", "bakery", "fish_market", "player_stall"]
				var f_scale := 0.5 if stall else 1.0
				main_sprite.scale = Vector2(f_scale, f_scale)
				main_sprite.offset = Vector2(0, -float(f_tex.get_height()) * 0.45 * f_scale)
				if stall:
					main_sprite.offset = Vector2(0, -34)
					var counter := RectangleShape2D.new()
					counter.size = Vector2(38, 10)
					obstacle_shape.shape = counter
				if variant == "dining_table":
					main_sprite.scale = Vector2.ONE * 0.25
					main_sprite.offset = Vector2(0, -32)
					# Other facilities share the original obstacle shape.
					var table_base := RectangleShape2D.new()
					table_base.size = Vector2(28, 10)
					obstacle_shape.shape = table_base
				solid_obstacle = true
			else:
				main_sprite.visible = false
				solid_obstacle = false

	if main_sprite.visible and main_sprite.sprite_frames != null:
		var init_anim := _active_tree_anim() if kind == "tree" else "default"
		if main_sprite.sprite_frames.has_animation(init_anim):
			main_sprite.play(init_anim)
	if obstacle_shape != null:
		obstacle_shape.disabled = not solid_obstacle


func _apply_tree_ready_transform() -> void:
	var anim := _active_tree_anim()
	var tree_id := _canopy_id()
	if tree_id in GROVE or WOODLAND_REGIONS.has(tree_id):
		var region := _canopy_region(tree_id)
		var size := Vector2.ONE*canopy_height if canopy_height>0 else custom_scale*(-2.0*_tree_ready_offset().y)
		main_sprite.scale = size/region.size.y
		main_sprite.offset = Vector2(0, -region.size.y * 0.5)
	else:
		main_sprite.scale = custom_scale
		main_sprite.offset = _tree_ready_offset()
	main_sprite.play(anim)


func bind_season_material(mat: Material) -> void:
	_world_season_mat = mat
	_sync_tree_material()
	if kind == "tree" and not is_felling and not is_busy and not is_on_cooldown():
		_apply_tree_ready_transform()


func _active_tree_anim() -> String:
	if GameState.current_season == "winter" and main_sprite != null and main_sprite.sprite_frames != null and main_sprite.sprite_frames.has_animation("winter"):
		return "winter"
	return "default"

func _sync_tree_material() -> void:
	if main_sprite == null:
		return
	if kind == "tree":
		if GameState.current_season == "winter" and not is_on_cooldown():
			main_sprite.material = null
		else:
			main_sprite.material = _world_season_mat


func _on_season_changed(_new_season: String) -> void:
	if kind == "tree":
		_sync_tree_material()
		if not is_felling and not is_busy:
			_refresh_state()

func is_on_cooldown() -> bool:
	if kind == "chest" or kind == "facility":
		return false
	return is_felling or GameState.get_gather_cooldown(_effective_id()) > 0.0


func get_hits_suffix() -> String:
	if max_hits > 1 and not is_on_cooldown():
		return "(%d/%d)" % [hits_left, max_hits]
	return ""


func _refresh_state() -> void:
	if is_felling or is_busy:
		return
	var eff_id := _effective_id()
	if kind == "chest":
		var opened := GameState.is_chest_opened(eff_id)
		if opened:
			# The server's sync landed: the next press is its own gesture again.
			_chest_open_sent_msec = -CHEST_OPEN_REPLY_MSEC
		main_sprite.play("open" if opened else "closed")
		sparkle_sprite.visible = not opened
		return
	if kind == "facility":
		return

	var rem := GameState.get_gather_cooldown(eff_id)
	var ready := (rem <= 0.0)
	if ready and hits_left <= 0:
		hits_left = max_hits
		_wood_given_so_far = 0

	match kind:
		"tree":
			if ready:
				main_sprite.visible = true
				main_sprite.rotation = 0.0
				main_sprite.modulate = Color.WHITE
				main_sprite.z_index = 0
				_apply_tree_ready_transform()
				_sync_tree_material()
				if stump_sprite != null:
					stump_sprite.visible = false
				if obstacle_shape != null:
					obstacle_shape.disabled = false
			else:
				main_sprite.visible = true
				main_sprite.rotation = 0.0
				main_sprite.modulate = Color.WHITE
				main_sprite.z_index = 0
				main_sprite.scale = Vector2.ONE
				main_sprite.offset = Vector2(0, -6)
				main_sprite.play("stump")
				main_sprite.material = _world_season_mat
				if stump_sprite != null:
					stump_sprite.visible = false
				if obstacle_shape != null:
					obstacle_shape.disabled = true
				if hit_bar_sprite != null:
					hit_bar_sprite.visible = false
		"ore":
			main_sprite.modulate = Color.WHITE if ready else Color(0.55, 0.55, 0.6, 0.85)
			sparkle_sprite.visible = ready
			if not ready and hit_bar_sprite != null:
				hit_bar_sprite.visible = false
		"boulder":
			main_sprite.modulate = Color.WHITE if ready else Color(0.55, 0.55, 0.6, 0.35)
			sparkle_sprite.visible = ready and (variant == "iron_boulder" or variant == "iron_rubble")
			if obstacle_shape != null:
				obstacle_shape.disabled = not (ready and solid_obstacle)
			if not ready and hit_bar_sprite != null:
				hit_bar_sprite.visible = false
		"bramble":
			visible = ready
			monitorable = ready
			if obstacle_shape != null:
				obstacle_shape.disabled = not ready
			if not ready and hit_bar_sprite != null:
				hit_bar_sprite.visible = false
		"dig":
			visible = ready
			monitorable = ready
			sparkle_sprite.visible = ready
		"forage":
			if variant == "apple_bush":
				main_sprite.modulate = Color.WHITE if ready else Color(0.7, 0.75, 0.7, 0.88)
			else:
				main_sprite.modulate = Color.WHITE if ready else Color(0.6, 0.6, 0.65, 0.35)
		"fish_spot":
			sparkle_sprite.visible = ready


func get_interaction_prompt() -> String:
	var eff_id := _effective_id()
	if kind == "facility" and facility_story_id == "facility_festival_stall":
		var festival := GameState.get_today_festival()
		if festival.is_empty():
			var next: Dictionary = GameState.FESTIVALS.get(GameState.current_season, {})
			return "%s筹备中（%s %d日）" % [str(next.get("name", "祭典")), GameState.get_season_name(), int(next.get("day", 1))]
		return "参加%s · 领取祭典礼物" % str(festival["name"])
	if kind == "chest":
		if GameState.is_chest_opened(eff_id):
			return "已开启的宝箱"
		return prompt_title if not prompt_title.is_empty() else "开启秘宝木箱"
	if kind == "facility":
		return prompt_title if not prompt_title.is_empty() else "使用设施"

	if is_felling:
		return "树木倾倒中..."
	if GameState.get_gather_cooldown(eff_id) > 0.0:
		return "%s恢复中" % (prompt_title if not prompt_title.is_empty() else "资源")

	var base := prompt_title
	if base.is_empty():
		match kind:
			"tree":
				base = "砍伐林木"
			"ore":
				base = "开采矿脉"
			"boulder":
				base = "敲碎古石柱" if variant == "stone_ruin_pillar" else "砸碎乱石"
			"bramble":
				base = "挥剑清理荆棘"
			"dig":
				base = "挖掘闪光点"
			"fish_spot":
				base = "抛竿垂钓"
			_:
				base = "采集%s" % str(GameState.ITEM_NAMES.get(reward_item, "山货"))
	if max_hits > 1:
		return "%s (%d/%d)" % [base, hits_left, max_hits]
	return base


func get_interaction_icon() -> Texture2D:
	var eff_id := _effective_id()
	if kind != "chest" and kind != "facility" and GameState.get_gather_cooldown(eff_id) > 0.0:
		return TEX_SANDTIMER
	match kind:
		"tree":
			return load("res://assets/ui/tools/axe.png") as Texture2D
		"ore", "boulder":
			return load("res://assets/ui/tools/pickaxe.png") as Texture2D
		"bramble":
			return load("res://assets/ui/tools/sword.png") as Texture2D
		"dig":
			return load("res://assets/ui/tools/shovel.png") as Texture2D
		"fish_spot":
			return load("res://assets/ui/tools/rod.png") as Texture2D
		"chest":
			return TEX_SEARCH
		"facility":
			if facility_story_id == "facility_anvil":
				return load("res://assets/ui/tools/hammer.png") as Texture2D
			if facility_story_id == "facility_well" or facility_story_id == "facility_trough":
				return load("res://assets/ui/tools/water.png") as Texture2D
			return TEX_SEARCH
		_:
			return load("res://assets/ui/tools/harvest.png") as Texture2D


func _open_shop(scene_path: String) -> void:
	# A missing path used to hit load() every press (engine error spam) and a
	# scene without open_shop() stayed in the tree as an invisible full-screen
	# control nobody could close.
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		return
	var scene_res := load(scene_path) as PackedScene
	if scene_res == null:
		return
	var shop := scene_res.instantiate()
	if not shop.has_method("open_shop"):
		shop.free()
		return
	_top_world_node().add_child(shop)
	shop.call("open_shop")
	AudioManager.play_sfx("ui_click")


func _can_activate_facility() -> bool:
	# A scene change cleared the pause/modal locks before the fade even started:
	# building a shop there opened it over the fade and paused the map that was
	# being swapped in.
	if SceneManager.is_transitioning:
		return false
	# Another screen owns the input. The shops refuse too, but they only find out
	# after being instantiated, and the festival / anvil / bed paths would still
	# fire behind the overlay.
	if DialogueManager.is_active or get_tree().paused or GameState.has_open_modal():
		return false
	var now := Time.get_ticks_msec()
	if now - _last_facility_use_msec < FACILITY_REPRESS_MSEC:
		return false
	_last_facility_use_msec = now
	return true


func _required_tool_for_kind() -> String:
	match kind:
		"tree":
			return "axe"
		"ore", "boulder":
			return "pickaxe"
		"bramble":
			return "sword"
		"dig":
			return "shovel"
		"fish_spot":
			return "rod"
		_:
			return "harvest"


func _energy_cost() -> float:
	if kind == "bramble":
		return 0.0
	return GameState.get_tool_energy_cost(_required_tool_for_kind())


func _show_hit_bar() -> void:
	if hit_bar_sprite == null or _green_bars.is_empty() or max_hits <= 1:
		return
	var ratio := clampf(float(hits_left) / float(max_hits), 0.0, 1.0)
	var idx := clampi(int(round(ratio * float(_green_bars.size() - 1))), 0, _green_bars.size() - 1)
	hit_bar_sprite.texture = _green_bars[idx]
	hit_bar_sprite.modulate.a = 1.0
	hit_bar_sprite.visible = true
	if _bar_hide_tween != null and _bar_hide_tween.is_valid():
		_bar_hide_tween.kill()
	_bar_hide_tween = create_tween()
	_bar_hide_tween.tween_interval(2.6)
	_bar_hide_tween.tween_property(hit_bar_sprite, "modulate:a", 0.0, 0.35)
	_bar_hide_tween.tween_callback(func() -> void:
		if hit_bar_sprite != null:
			hit_bar_sprite.visible = false
	)


func _spawn_world_float_text(text: String, col: Color = Color(1.0, 0.96, 0.82, 1.0)) -> void:
	if text.is_empty() or not is_inside_tree():
		return
	var host: Node = get_parent() if get_parent() != null else self
	var lbl := Label.new()
	lbl.text = text
	lbl.z_index = 40
	lbl.top_level = true
	lbl.global_position = global_position + Vector2(-28.0, -26.0)
	lbl.custom_minimum_size = Vector2(56.0, 14.0)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.scale = Vector2(0.42, 0.42)
	lbl.pivot_offset = Vector2(28.0, 7.0)
	lbl.add_theme_font_size_override("font_size", 18)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", Color(0.18, 0.11, 0.06, 0.95))
	lbl.add_theme_constant_override("outline_size", 4)
	host.add_child(lbl)
	var tw := lbl.create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "global_position:y", lbl.global_position.y - 18.0, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.65).set_delay(0.18)
	tw.chain().tween_callback(lbl.queue_free)


func _play_hit_shake(sway_rad: float, shake_px: float, hit_dir: float) -> void:
	if main_sprite == null:
		return
	if _shake_tween != null and _shake_tween.is_valid():
		_shake_tween.kill()
	main_sprite.modulate = Color(1.55, 1.50, 1.38, 1.0)
	_shake_tween = create_tween()
	_shake_tween.set_parallel(true)
	_shake_tween.tween_property(main_sprite, "modulate", Color.WHITE, 0.14)
	if sway_rad > 0.001:
		_shake_tween.tween_property(main_sprite, "rotation", sway_rad * hit_dir, 0.07).set_trans(Tween.TRANS_SINE)
		_shake_tween.chain().tween_property(main_sprite, "rotation", -sway_rad * 0.72 * hit_dir, 0.10).set_trans(Tween.TRANS_SINE)
		_shake_tween.chain().tween_property(main_sprite, "rotation", sway_rad * 0.35 * hit_dir, 0.09).set_trans(Tween.TRANS_SINE)
		_shake_tween.chain().tween_property(main_sprite, "rotation", 0.0, 0.10).set_trans(Tween.TRANS_SINE)
	if shake_px > 0.01:
		_shake_tween.tween_property(main_sprite, "position:x", shake_px * hit_dir, 0.05)
		_shake_tween.chain().tween_property(main_sprite, "position:x", -shake_px * 0.7 * hit_dir, 0.06)
		_shake_tween.chain().tween_property(main_sprite, "position:x", 0.0, 0.06)


func _vfx_parent() -> Node:
	return get_parent() if get_parent() != null else self


func _item_icon_texture(item_id: String) -> Texture2D:
	var p := GameState.get_item_icon(item_id)
	if ResourceLoader.exists(p):
		return load(p) as Texture2D
	return null


func _play_tree_fall_sequence(player_node: Node2D, eff_id: String) -> void:
	is_felling = true
	is_busy = true
	if hit_bar_sprite != null:
		hit_bar_sprite.visible = false
	if obstacle_shape != null:
		obstacle_shape.disabled = true
	if stump_sprite != null:
		stump_sprite.texture = TEX_STUMP
		stump_sprite.visible = true
	main_sprite.z_index = 2

	var fall_dir := 1.0
	if player_node != null and player_node.global_position.x > global_position.x:
		fall_dir = -1.0

	var vfx_p := _vfx_parent()
	ToolVfxHelper.spawn_arc_debris(vfx_p, TEX_WOOD_CHIP, global_position + Vector2(0, -10), 5, 22.0, 14.0, 16.0, 0.40, Color.WHITE, 6.0)
	AudioManager.play_sfx("axe_chop", 0.88, 1.04)

	if _shake_tween != null and _shake_tween.is_valid():
		_shake_tween.kill()
	if _fall_tween != null and _fall_tween.is_valid():
		_fall_tween.kill()
	main_sprite.modulate = Color.WHITE
	main_sprite.position = Vector2.ZERO

	_fall_tween = create_tween()
	_fall_tween.tween_property(main_sprite, "rotation", deg_to_rad(12.0) * fall_dir, 0.30).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_fall_tween.tween_property(main_sprite, "rotation", deg_to_rad(84.0) * fall_dir, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_fall_tween.tween_callback(func() -> void:
		if not is_instance_valid(self):
			return
		AudioManager.play_sfx("tree_fall", 0.92, 1.06, 2.0)
		ToolVfxHelper.trigger_camera_shake(get_tree(), 3.0, 0.16)
		var canopy_h := _tree_canopy_height()
		var impact_pos := global_position + Vector2(fall_dir * canopy_h * 0.85, -4.0)
		var trunk_pos := global_position + Vector2(fall_dir * clampf(canopy_h * 0.42, 14.0, 32.0), -6.0)
		var leaf_tint := _leaf_tint_for_tree()
		ToolVfxHelper.spawn_arc_debris(vfx_p, TEX_BRANCH_TWIG, impact_pos, 6, 30.0, 18.0, 18.0, 0.68, Color.WHITE, 5.0)
		ToolVfxHelper.spawn_arc_debris(vfx_p, TEX_LEAF_CLUSTER, impact_pos, 10, 38.0, 22.0, 20.0, 0.85, leaf_tint, 4.5)
		ToolVfxHelper.spawn_arc_debris(vfx_p, TEX_WOOD_CHIP, trunk_pos, 5, 24.0, 16.0, 16.0, 0.44, Color.WHITE, 6.0)

		var total_wood := _compute_total_tree_wood()
		var rem_wood := maxi(1, total_wood - _wood_given_so_far)
		_notify_server_gathered("wood", rem_wood, eff_id)
		for idx in range(mini(3, rem_wood)):
			ToolVfxHelper.spawn_bouncing_pickup(vfx_p, TEX_LOG_PIECE, trunk_pos + Vector2((idx - 1) * 7.0, -4.0), player_node)
		# Online the server grants the logs and prints its own 获得 toast; the
		# client banking them first showed a payout the server could refuse.
		var solo_tree_loot := not NetworkManager.is_client()
		if solo_tree_loot:
			GameState.add_item("wood", rem_wood)
			ToolVfxHelper.spawn_floating_text(vfx_p, trunk_pos + Vector2(0, -14), "+%d 木材" % rem_wood, Color(1.0, 0.92, 0.62, 1.0), 12)
		GameState.advance_quests("chop", 1)
		# Settle the payout now, not after the fade: _exit_tree() refunds
		# (total - _wood_given_so_far) whenever is_felling is still set, so unloading
		# the scene during the 0.4 s fade paid the same logs out a second time.
		_wood_given_so_far = total_wood
		GameState.set_gather_cooldown(eff_id, cooldown_sec if cooldown_sec > 0.0 else 45.0)

		if variant in ["cherry_tree", "tall_cherry"]:
			GameState.add_item("wildflower", 1)
			ToolVfxHelper.spawn_bouncing_pickup(vfx_p, _item_icon_texture("wildflower"), impact_pos, player_node)
			if solo_tree_loot:
				GameState.toast_requested.emit("大树轰然倒地！木材 (+%d) · 山野花 (+1)" % rem_wood)
		elif (variant == "tree_02" and _fish_rng.randf() < 0.35) or reward_item == "apple_berry":
			GameState.add_item("apple_berry", 1)
			ToolVfxHelper.spawn_bouncing_pickup(vfx_p, _item_icon_texture("apple_berry"), impact_pos, player_node)
			if solo_tree_loot:
				GameState.toast_requested.emit("大树轰然倒地！木材 (+%d) · 果香红莓 (+1)" % rem_wood)
		else:
			if solo_tree_loot:
				GameState.toast_requested.emit("大树轰然倒地！木材 (+%d)" % rem_wood)

		var fade_tw := create_tween()
		fade_tw.tween_property(main_sprite, "modulate:a", 0.0, 0.40)
		fade_tw.tween_callback(func() -> void:
			if not is_instance_valid(self):
				return
			is_felling = false
			is_busy = false
			_wood_given_so_far = 0
			main_sprite.rotation = 0.0
			main_sprite.modulate = Color.WHITE
			main_sprite.z_index = 0
			_refresh_state()
		)
	)


func _play_dig_sequence(player_node: Node2D, eff_id: String, amt: int) -> void:
	is_busy = true
	var vfx_p := _vfx_parent()
	AudioManager.play_sfx("hoe_dig", 0.92, 1.08)
	ToolVfxHelper.spawn_arc_debris(vfx_p, TEX_DIRT_CLOD, global_position + Vector2(0, -4), 5, 18.0, 16.0, 16.0, 0.42, Color.WHITE, 5.0)
	var tw := create_tween()
	tw.tween_interval(0.26)
	tw.tween_callback(func() -> void:
		if not is_instance_valid(self):
			return
		AudioManager.play_sfx("hoe_dig", 1.02, 1.16)
		ToolVfxHelper.spawn_arc_debris(vfx_p, TEX_DIRT_CLOD, global_position + Vector2(0, -4), 5, 20.0, 18.0, 16.0, 0.44, Color.WHITE, 5.0)
	)
	tw.tween_interval(0.28)
	tw.tween_callback(func() -> void:
		if not is_instance_valid(self):
			return
		_notify_server_gathered(reward_item, amt, eff_id)
		if not NetworkManager.is_client():
			GameState.add_item(reward_item, amt)
			GameState.add_coins(3)
			GameState.toast_requested.emit("掘出闪光物：%s (+%d) · 金币 (+3)" % [str(GameState.ITEM_NAMES.get(reward_item, reward_item)), amt])
		ToolVfxHelper.spawn_bouncing_pickup(vfx_p, _item_icon_texture(reward_item), global_position + Vector2(0, -6), player_node)
		GameState.add_skill_xp("foraging", 6)
		is_busy = false
		GameState.set_gather_cooldown(eff_id, cooldown_sec if cooldown_sec > 0.0 else 40.0)
		_refresh_state()
	)


func _play_fish_sequence(player_node: Node2D, eff_id: String) -> void:
	is_busy = true
	if player_node != null and player_node.has_method("set_action_lock"):
		player_node.set_action_lock(1.25)
	var vfx_p := _vfx_parent()
	var bobber := Sprite2D.new()
	bobber.texture = TEX_BOBBER_FLOAT
	bobber.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bobber.z_index = 20
	var start_pos := player_node.global_position + Vector2(0, -10) if player_node != null else global_position + Vector2(0, -14)
	bobber.global_position = start_pos
	vfx_p.add_child(bobber)
	AudioManager.play_sfx("fish_cast", 0.94, 1.08)

	var mid_pos := Vector2(lerpf(start_pos.x, global_position.x, 0.5), minf(start_pos.y, global_position.y) - 18.0)
	var tw := bobber.create_tween()
	tw.set_parallel(true)
	tw.tween_property(bobber, "global_position:x", global_position.x, 0.24)
	tw.tween_property(bobber, "global_position:y", mid_pos.y, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.chain().tween_property(bobber, "global_position:y", global_position.y, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(func() -> void:
		ToolVfxHelper.spawn_water_droplets(vfx_p, global_position)
	)
	tw.chain().tween_property(bobber, "global_position:y", global_position.y - 2.0, 0.20)
	tw.chain().tween_property(bobber, "global_position:y", global_position.y + 1.0, 0.22)
	tw.chain().tween_callback(func() -> void:
		if not is_instance_valid(bobber):
			return
		AudioManager.play_sfx("fish_bite", 0.96, 1.06, -1.0)
		ToolVfxHelper.spawn_water_droplets(vfx_p, global_position)
		var alert := Sprite2D.new()
		alert.texture = TEX_ALERT
		alert.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		alert.z_index = 22
		alert.position = Vector2(0, -12)
		bobber.add_child(alert)
	)
	tw.chain().tween_property(bobber, "global_position:y", global_position.y + 5.0, 0.10)
	tw.chain().tween_property(bobber, "global_position:y", global_position.y - 2.0, 0.12)
	tw.chain().tween_interval(0.18)
	tw.chain().tween_callback(func() -> void:
		if is_instance_valid(bobber):
			bobber.queue_free()
		if not is_instance_valid(self):
			return
		AudioManager.play_sfx("pickup_flower", 0.92, 1.02)
		var used_bait := false
		if not NetworkManager.is_client() and GameState.get_item_count("bait") > 0:
			used_bait = GameState.consume_item("bait", 1)
		var catch_info := GameState.roll_fish_catch(GameState.current_scene_id, used_bait)
		var caught := str(catch_info.get("id", "fish"))
		var diff := float(catch_info.get("diff", 0.55))
		var cm := int(catch_info.get("cm", 28))
		_start_fishing_minigame(player_node, eff_id, caught, diff, cm)
	)


func _notify_server_gathered(item_id: String, amount: int, eff_id: String) -> void:
	if not NetworkManager.is_client():
		return
	# Mine rocks are settled through the mine-floor co-op RPC (authoritative ladder RNG).
	if eff_id.begins_with("mine_"):
		return
	var cd := cooldown_sec if cooldown_sec > 0.0 else 45.0
	if kind == "fish_spot":
		cd = cooldown_sec if cooldown_sec > 0.0 else 12.0
	elif kind == "dig":
		cd = cooldown_sec if cooldown_sec > 0.0 else 40.0
	NetworkManager.send_gather_complete(eff_id, kind, variant, item_id, maxi(1, amount), cd)


func _finish_one_shot() -> void:
	if not one_shot:
		return
	gathered.emit(kind, variant, global_position)
	queue_free()


func _top_world_node() -> Node:
	var top: Node = self
	while top.get_parent() != null and top.get_parent() != get_tree().root:
		top = top.get_parent()
	return top


func _start_fishing_minigame(player_node: Node2D, eff_id: String, caught: String, difficulty: float, fish_cm: int = 28) -> void:
	# One cast owns the spot: a second overlay stacked here left the first one
	# waiting on a signal nobody would ever emit.
	if _fishing_mini != null and is_instance_valid(_fishing_mini):
		return
	var scene_res := load("res://scenes/ui/fishing_minigame.tscn") as PackedScene
	if scene_res == null:
		is_busy = false
		return
	var mini := scene_res.instantiate()
	_top_world_node().add_child(mini)
	_fishing_mini = mini
	_fishing_player_ref = weakref(player_node) if player_node != null else null
	mini.tree_exited.connect(_on_fishing_mini_exited.bind(mini))
	if player_node != null and player_node.has_method("set_action_lock"):
		player_node.set_action_lock(16.0)
	var caught_name := str(GameState.ITEM_NAMES.get(caught, caught))
	mini.call("start", caught, caught_name, difficulty)
	var result: Array = await mini.finished
	if not is_instance_valid(self):
		return
	if _fishing_mini == mini:
		_fishing_mini = null
	_fishing_player_ref = null
	if player_node != null and is_instance_valid(player_node) and player_node.has_method("release_action_lock"):
		player_node.call("release_action_lock")
	var success := bool(result[0]) if result.size() > 0 else false
	var perfect := bool(result[2]) if result.size() > 2 else false
	if success:
		ToolVfxHelper.spawn_bouncing_pickup(_vfx_parent(), _item_icon_texture(caught), global_position, player_node)
		_notify_server_gathered(caught, 1, eff_id)
		if NetworkManager.is_client() and GameState.current_scene_id == "mirror_lake":
			NetworkManager.send_public_event_action("derby_catch", {
				"cm": fish_cm,
				"legend": caught in ["legend_koi", "glacier_trout", "star_jellyfish", "crimson_carp"],
			})
		# Online the server answers with the authoritative inventory delta and its
		# own "获得 …" toast. Banking the fish here first showed a catch the server
		# could refuse (a peer took the spot, or the RPC never left) and erased it
		# on the next sync, with a second toast on top.
		if not NetworkManager.is_client():
			GameState.add_item(caught, 1)
			var is_rec := GameState.record_fish_catch(caught, fish_cm)
			var perfect_txt := " · 完美收杆！" if perfect else ""
			var rec_txt := " · 新纪录 %dcm!" % fish_cm if is_rec else " · %dcm" % fish_cm
			GameState.toast_requested.emit("垂钓上钩：%s (+1)%s%s" % [caught_name, rec_txt, perfect_txt])
			ToolVfxHelper.spawn_floating_text(_vfx_parent(), global_position + Vector2(0, -16), ("新纪录 %dcm!" % fish_cm if is_rec else "+%s" % caught_name), Color(1.0, 0.92, 0.38, 1.0) if (perfect or is_rec) else Color(0.72, 0.96, 1.0, 1.0), 13)
			if bool(mini.get("got_treasure")):
				var t_pool: Array[String] = ["geode", "coal", "copper_ore", "iron_ore", "gold_ore", "crystal_gem", "omni_geode"]
				var t_item: String = t_pool[_fish_rng.randi_range(0, t_pool.size() - 1)]
				GameState.add_item(t_item, 1)
				GameState.add_coins(40)
				GameState.toast_requested.emit("开启钓鱼宝箱：%s ×1 + 40金币！" % str(GameState.ITEM_NAMES.get(t_item, t_item)))
		GameState.add_skill_xp("fishing", 25 if perfect else 15)
		GameState.advance_quests("fish", 1)
		GameState.set_gather_cooldown(eff_id, 0.6)
	else:
		GameState.toast_requested.emit("鱼儿挣脱了……调整节奏再试一次吧")
		GameState.set_gather_cooldown(eff_id, 0.4)
	is_busy = false
	_refresh_state()


func _on_fishing_mini_exited(mini: Node) -> void:
	if mini != _fishing_mini:
		return
	# The overlay left the tree without emitting `finished` (a scene swap, a
	# disconnect that clears overlay state, any teardown that skips the result).
	# The await in _start_fishing_minigame never resumes in that case, so the
	# spot stayed busy for the rest of the session: the prompt still offered the
	# cast and every press was swallowed. Settle the cast here instead.
	_fishing_mini = null
	var fisher: Node = _fishing_player_ref.get_ref() if _fishing_player_ref != null else null
	_fishing_player_ref = null
	if fisher != null and is_instance_valid(fisher) and fisher.has_method("release_action_lock"):
		fisher.call("release_action_lock")
	if not is_inside_tree():
		return
	is_busy = false
	GameState.set_gather_cooldown(_effective_id(), 4.0)
	_refresh_state()


func _catch_tip() -> String:
	var today := "%d_%s_%d" % [GameState.current_year, GameState.current_season, GameState.current_day]
	if str(GameState.get_flag("courier_order_day", "")) == today:
		return "今天已交单，剩余渔获可放进出货箱"
	if GameState.get_item_count("fish") == 0:
		return "去镜湖或溪谷钓鲜鱼，搭配小麦可交给晴空镇快递员"
	if GameState.get_item_count("wheat") == 0:
		return "再带一份小麦，到晴空镇找快递员交鲜食单可得 35 G"
	return "已备齐鲜鱼和小麦，去晴空镇找快递员可得 35 G"


func _catch_quote() -> String:
	var total := 0
	var prices := PackedStringArray()
	for item in ["fish", "seashell", "starfish"]:
		var price := int(GameState.ITEM_SELL_PRICES[item])
		total += price * GameState.get_item_count(item)
		prices.append("%s %d" % [GameState.ITEM_NAMES[item], price])
	return "%s · 随身渔获共 %d G" % [" / ".join(prices), total]


func interact(player_node: Node2D) -> void:
	var eff_id := _effective_id()
	if kind == "facility":
		if not _can_activate_facility():
			return
		if facility_story_id == "facility_quest_board":
			_open_shop("res://scenes/ui/quest_board.tscn")
			return
		if facility_story_id == "facility_community_center":
			_open_shop("res://scenes/ui/community_center.tscn")
			return
		if facility_story_id == "facility_fish_market":
			DialogueManager.show_monologue(_catch_quote() + "\n" + _catch_tip(), "鱼市 · 出货估价")
			return
		if facility_story_id == "facility_stove":
			_open_shop("res://scenes/ui/cooking_pot.tscn")
			return
		if facility_story_id == "facility_festival_stall":
			if GameState.is_festival_today() and DisplayServer.get_name() != "headless":
				var fm := preload("res://scripts/ui/festival_modal.gd").new()
				_top_world_node().add_child(fm)
				fm.call("open_festival")
				return
			var fest_result := GameState.claim_festival_gift()
			if bool(fest_result.get("ok", false)):
				if player_node != null and player_node.has_method("play_tool_action"):
					player_node.play_tool_action("harvest", 0.35)
				# Online the server owns the claim flag and the gift: the local
				# wildflower pickup was a lie on every refused press, and the
				# wrong icon whenever the festival gift was something else.
				if not NetworkManager.is_client():
					var gift_id := str(fest_result.get("gift", "wildflower"))
					ToolVfxHelper.spawn_bouncing_pickup(_vfx_parent(), _item_icon_texture(gift_id), global_position + Vector2(0, -10), player_node)
			return
		if facility_story_id == "facility_market_board":
			var mb := preload("res://scripts/ui/market_board_modal.gd").new()
			_top_world_node().add_child(mb)
			mb.call("open_market")
			return
		if facility_story_id.begins_with("facility_player_stall_"):
			var sid := "stall_" + facility_story_id.trim_prefix("facility_player_stall_")
			var ps := preload("res://scripts/ui/player_stall_modal.gd").new()
			_top_world_node().add_child(ps)
			ps.call("open_stall", sid)
			return
		if facility_story_id == "facility_shared_chest":
			if NetworkManager.is_client():
				var owner_u := GameState.current_farm_owner_uid if not GameState.current_farm_owner_uid.is_empty() else GameState.local_player_uid
				if owner_u == GameState.local_player_uid:
					var fp := preload("res://scripts/ui/farm_permissions_modal.gd").new()
					_top_world_node().add_child(fp)
					fp.call("open_modal")
				else:
					var sc := preload("res://scripts/ui/shared_chest_modal.gd").new()
					_top_world_node().add_child(sc)
					sc.call("open_chest", owner_u, GameState.local_player_uid, "农场主人")
			else:
				GameState.toast_requested.emit("联机模式下可在私人农场使用双人共享仓库")
			return
		if facility_story_id == "facility_fishing_derby":
			if NetworkManager.is_client():
				NetworkManager.send_public_event_action("start_fishing_derby", {})
			else:
				GameState.toast_requested.emit("联机模式下可在此开启镜湖多人钓鱼大赛")
			return
		if facility_story_id == "facility_seed_shop":
			_open_shop("res://scenes/ui/seed_shop.tscn")
			return
		if facility_story_id == "facility_anvil":
			if player_node != null and player_node.has_method("play_tool_action"):
				player_node.play_tool_action("hammer", 0.35)
			_open_shop("res://scenes/ui/tool_shop.tscn")
			return
		if facility_story_id == "facility_tv":
			var tv := preload("res://scripts/ui/tv_modal.gd").new()
			_top_world_node().add_child(tv)
			tv.call("open_tv")
			return
		if facility_story_id == "facility_mailbox" and DisplayServer.get_name() != "headless":
			var mb_mail := preload("res://scripts/ui/mailbox_modal.gd").new()
			_top_world_node().add_child(mb_mail)
			mb_mail.call("open_mailbox")
			return
		if facility_story_id == "facility_minecart":
			var mc := preload("res://scripts/ui/minecart_modal.gd").new()
			_top_world_node().add_child(mc)
			mc.call("open_minecart")
			return
		if variant == "bookshelf" or facility_story_id == "open_backpack":
			var cur: Node = self
			while cur != null:
				if cur.has_method("open_backpack"):
					cur.call("open_backpack")
					return
				cur = cur.get_parent()
			return
		if facility_story_id == "facility_well" or facility_story_id == "facility_trough":
			GameState.refill_water_can()
			GameState.toast_requested.emit("洒水壶已装满清泉 (%d/%d)" % [GameState.water_can_charges, GameState.get_water_can_max()])
			if player_node != null and player_node.has_method("play_tool_action"):
				player_node.play_tool_action("water", 0.35)
		elif facility_story_id == "facility_bed" and player_node != null:
			if bool(player_node.get("is_lying_in_bed")):
				if player_node.has_method("exit_seat"):
					player_node.call("exit_seat")
				return
			if player_node.has_method("enter_seat"):
				player_node.call("enter_seat", global_position + Vector2(0, 1.0), "down", self, true)
		if not facility_story_id.is_empty():
			DialogueManager.start_story(facility_story_id)
		return

	if kind == "chest":
		if GameState.is_chest_opened(eff_id):
			GameState.toast_requested.emit("宝箱已经收好啦")
			return
		if NetworkManager.is_client():
			var now_ms := Time.get_ticks_msec()
			# The server answers a round trip later. A second press inside that
			# window sent a second open that came back as "这个宝箱已经被同伴
			# 开启过了" about the player's own chest, plus a second pickup burst.
			if now_ms - _chest_open_sent_msec < CHEST_OPEN_REPLY_MSEC:
				return
			_chest_open_sent_msec = now_ms
			NetworkManager.send_open_chest(eff_id, reward_item, maxi(1, reward_amount), 25)
			AudioManager.play_sfx("affection_up", 1.02, 1.08)
			ToolVfxHelper.spawn_bouncing_pickup(_vfx_parent(), _item_icon_texture(reward_item), global_position + Vector2(0, -8), player_node)
			_refresh_state()
			return
		GameState.mark_chest_opened(eff_id)
		var amt := maxi(1, reward_amount)
		GameState.add_coins(25)
		GameState.add_item(reward_item, amt)
		AudioManager.play_sfx("affection_up", 1.02, 1.08)
		ToolVfxHelper.spawn_bouncing_pickup(_vfx_parent(), _item_icon_texture(reward_item), global_position + Vector2(0, -8), player_node)
		var r_name := str(GameState.ITEM_NAMES.get(reward_item, reward_item))
		GameState.toast_requested.emit("开启宝箱：%s (+%d) · 金币 (+25)" % [r_name, amt])
		_refresh_state()
		return

	if is_felling or is_busy:
		return

	var rem := GameState.get_gather_cooldown(eff_id)
	if rem > 0.0:
		GameState.toast_requested.emit("这处资源正在恢复，还需 %d 秒" % maxi(1, ceili(rem)))
		return

	var req_tool := _required_tool_for_kind()
	var cost := _energy_cost()
	if not GameState.can_spend_energy(cost):
		GameState.toast_requested.emit("体力不足，按 [X] 吃点东西再干活吧")
		return
	if player_node != null and player_node.has_method("play_tool_action"):
		var dur := 1.25 if kind == "fish_spot" else 0.34
		player_node.play_tool_action(req_tool, dur)

	apply_tool_hit(player_node, req_tool)


func apply_tool_hit(player_node: Node2D, _tool_id: String = "") -> void:
	if kind == "chest" or kind == "facility":
		interact(player_node)
		return
	if is_felling or is_busy:
		return
	var eff_id := _effective_id()
	var rem := GameState.get_gather_cooldown(eff_id)
	if rem > 0.0:
		GameState.toast_requested.emit("这处资源正在恢复，还需 %d 秒" % maxi(1, ceili(rem)))
		return

	var amt := maxi(1, reward_amount)
	var vfx_p := _vfx_parent()
	if not GameState.spend_energy(_energy_cost()):
		return
	var power := GameState.get_tool_power(_required_tool_for_kind())
	var hit_dir := 1.0
	if player_node != null and player_node.global_position.x > global_position.x:
		hit_dir = -1.0

	match kind:
		"tree":
			GameState.add_skill_xp("foraging", 3)
			var tree_remaining := hits_left - power
			if tree_remaining > 0:
				hits_left = tree_remaining
				_show_hit_bar()
				AudioManager.play_sfx("axe_chop", 0.90, 1.08)
				if player_node != null and player_node.has_method("trigger_impact_juice"):
					player_node.trigger_impact_juice(1.8, 0.025)
				_play_hit_shake(0.11, 2.0, hit_dir)
				var canopy_h := _tree_canopy_height()
				var canopy_pos := global_position + Vector2(0, -canopy_h)
				var leaf_tint := _leaf_tint_for_tree()
				ToolVfxHelper.spawn_arc_debris(vfx_p, TEX_BRANCH_TWIG, canopy_pos, 2, 22.0, 8.0, canopy_h + 4.0, 0.72, Color.WHITE, 4.5)
				ToolVfxHelper.spawn_arc_debris(vfx_p, TEX_LEAF_CLUSTER, canopy_pos, 5, 28.0, 10.0, canopy_h + 6.0, 0.88, leaf_tint, 4.0)
				ToolVfxHelper.spawn_arc_debris(vfx_p, TEX_WOOD_CHIP, global_position + Vector2(0, -10), 4, 20.0, 14.0, 16.0, 0.38, Color.WHITE, 5.5)

				var hits_done := max_hits - hits_left
				if hits_done >= 2:
					# The fall settles the tree's whole wood payout with the server, so
					# online the branch wood is not banked here (it would be paid twice).
					if not NetworkManager.is_client():
						GameState.add_item("wood", 1)
						_spawn_world_float_text("木材 +1", Color(1.0, 0.92, 0.72, 1.0))
						# Only a granted log counts as paid. Online the server settles the
						# tree once at the fall, so counting these locally made it grant
						# only total-minus-branches: the player silently lost the branches.
						_wood_given_so_far += 1
					ToolVfxHelper.spawn_bouncing_pickup(vfx_p, TEX_LOG_PIECE, global_position + Vector2(0, -10), player_node)
				else:
					_spawn_world_float_text("%d/%d" % [hits_left, max_hits], Color(0.95, 0.95, 0.85, 0.95))
			else:
				hits_left = 0
				# Mark the tree busy BEFORE any state_changed emit: _refresh_state()
				# resets hits_left/_wood_given_so_far the moment it sees hits_left <= 0
				# on a ready tree, which made the fall payout count the branch wood twice.
				_play_tree_fall_sequence(player_node, eff_id)
				GameState.add_skill_xp("foraging", 8)

		"ore":
			GameState.add_skill_xp("mining", 3)
			if NetworkManager.is_client():
				NetworkManager.send_ore_hit(eff_id)
			var ore_remaining := hits_left - power
			if ore_remaining > 0:
				hits_left = ore_remaining
				_show_hit_bar()
				AudioManager.play_sfx("pickaxe_hit", 0.92, 1.12)
				if player_node != null and player_node.has_method("trigger_impact_juice"):
					player_node.trigger_impact_juice(2.0, 0.026)
				_play_hit_shake(0.0, 2.5, hit_dir)
				ToolVfxHelper.spawn_arc_debris(vfx_p, TEX_STONE_CHIP, global_position + Vector2(0, -10), 5, 20.0, 16.0, 18.0, 0.40, Color.WHITE, 6.0)
				_spawn_world_float_text("%d/%d" % [hits_left, max_hits], Color(0.92, 0.95, 1.0, 0.95))
			else:
				hits_left = 0
				# Hold the busy flag until the cooldown is armed: add_item() below
				# emits state_changed, and _refresh_state() resets hits_left to
				# max_hits the moment it sees 0 on a node whose cooldown is still
				# empty, so the felled vein advertised a full hit bar for its whole
				# cooldown.
				is_busy = true
				if hit_bar_sprite != null:
					hit_bar_sprite.visible = false
				AudioManager.play_sfx("rock_break", 0.92, 1.08, 1.0)
				ToolVfxHelper.trigger_camera_shake(get_tree(), 2.6, 0.14)
				_play_hit_shake(0.0, 3.0, hit_dir)
				ToolVfxHelper.spawn_arc_debris(vfx_p, TEX_STONE_CHIP, global_position + Vector2(0, -10), 8, 26.0, 20.0, 20.0, 0.45, Color.WHITE, 7.0)
				var ore_amt := 2 if reward_item == "rock" else amt
				_notify_server_gathered(reward_item, ore_amt, eff_id)
				# Online the server owns the loot and answers with an absolute
				# inventory delta. Banking it here first put stone in the backpack
				# for a rock the server refused (a peer broke the vein first) or never
				# heard about (no welcome yet), and the count vanished again on the
				# next delta; only single player is the authority for its own payout.
				if not NetworkManager.is_client():
					GameState.add_item(reward_item, ore_amt)
				GameState.add_skill_xp("mining", 8)
				GameState.advance_quests("mine", 1)
				ToolVfxHelper.spawn_bouncing_pickup(vfx_p, _item_icon_texture(reward_item), global_position + Vector2(0, -10), player_node)
				GameState.set_gather_cooldown(eff_id, cooldown_sec if cooldown_sec > 0.0 else 50.0)
				if not NetworkManager.is_client():
					_spawn_world_float_text("%s +%d" % [str(GameState.ITEM_NAMES.get(reward_item, reward_item)), ore_amt], Color(1.0, 0.92, 0.64, 1.0))
				is_busy = false
				_refresh_state()
				_finish_one_shot()

		"boulder":
			GameState.add_skill_xp("mining", 3)
			var boulder_remaining := hits_left - power
			if boulder_remaining > 0:
				hits_left = boulder_remaining
				_show_hit_bar()
				AudioManager.play_sfx("pickaxe_hit", 0.95, 1.14)
				if player_node != null and player_node.has_method("trigger_impact_juice"):
					player_node.trigger_impact_juice(1.9, 0.024)
				_play_hit_shake(0.0, 2.5, hit_dir)
				ToolVfxHelper.spawn_arc_debris(vfx_p, TEX_STONE_CHIP, global_position + Vector2(0, -8), 5, 20.0, 16.0, 18.0, 0.40, Color.WHITE, 6.0)
				_spawn_world_float_text("%d/%d" % [hits_left, max_hits], Color(0.96, 0.96, 0.92, 0.95))
			else:
				hits_left = 0
				is_busy = true
				if hit_bar_sprite != null:
					hit_bar_sprite.visible = false
				AudioManager.play_sfx("rock_break", 0.94, 1.10, 1.0)
				ToolVfxHelper.trigger_camera_shake(get_tree(), 2.4, 0.13)
				ToolVfxHelper.spawn_arc_debris(vfx_p, TEX_STONE_CHIP, global_position + Vector2(0, -8), 8, 26.0, 20.0, 20.0, 0.46, Color.WHITE, 7.0)
				var rock_amt := maxi(2, amt)
				_notify_server_gathered("rock", rock_amt, eff_id)
				# Same rule as the vein: online the server grants the stone (and it
				# never grants the iron/coin bonus of a rich variant), so banking them
				# here paid a reward the server could refuse or overwrite.
				var solo_loot := not NetworkManager.is_client()
				if solo_loot:
					GameState.add_item("rock", rock_amt)
				GameState.add_skill_xp("mining", 8)
				GameState.advance_quests("mine", 1)
				ToolVfxHelper.spawn_bouncing_pickup(vfx_p, _item_icon_texture("rock"), global_position + Vector2(0, -8), player_node)
				if variant == "iron_boulder" or variant == "iron_rubble":
					if solo_loot:
						GameState.add_item("iron_ore", 1)
					ToolVfxHelper.spawn_bouncing_pickup(vfx_p, _item_icon_texture("iron_ore"), global_position + Vector2(6, -10), player_node)
					if solo_loot:
						_spawn_world_float_text("石+%d 铁+1" % rock_amt, Color(1.0, 0.92, 0.68, 1.0))
				elif variant == "stone_ruin_pillar":
					if solo_loot:
						GameState.add_coins(4)
						_spawn_world_float_text("石+%d +4G" % rock_amt, Color(1.0, 0.92, 0.54, 1.0))
				elif solo_loot:
					_spawn_world_float_text("石材 +%d" % rock_amt, Color(0.96, 0.94, 0.86, 1.0))
				GameState.set_gather_cooldown(eff_id, cooldown_sec if cooldown_sec > 0.0 else 45.0)
				is_busy = false
				_refresh_state()
				_finish_one_shot()

		"bramble":
			var slash_facing := (global_position - player_node.global_position).normalized() if player_node != null else Vector2.UP
			ToolVfxHelper.spawn_slash_arc(vfx_p, global_position + Vector2(0, 4), slash_facing, Color(0.95, 1.0, 0.72, 0.95))
			GameState.add_skill_xp("combat", 3)
			var bramble_remaining := hits_left - power
			if bramble_remaining > 0:
				hits_left = bramble_remaining
				_show_hit_bar()
				AudioManager.play_sfx("sword_swing", 0.96, 1.14)
				_play_hit_shake(0.08, 2.0, hit_dir)
				ToolVfxHelper.spawn_arc_debris(vfx_p, TEX_LEAF_CLUSTER, global_position + Vector2(0, -8), 4, 20.0, 14.0, 16.0, 0.48, Color(0.46, 0.80, 0.42, 0.96), 4.5)
				_spawn_world_float_text("%d/%d" % [hits_left, max_hits], Color(0.84, 1.0, 0.78, 0.95))
			else:
				hits_left = 0
				is_busy = true
				if hit_bar_sprite != null:
					hit_bar_sprite.visible = false
				AudioManager.play_sfx("sword_swing", 0.92, 1.08)
				ToolVfxHelper.spawn_arc_debris(vfx_p, TEX_LEAF_CLUSTER, global_position + Vector2(0, -8), 8, 26.0, 18.0, 20.0, 0.56, Color(0.46, 0.80, 0.42, 0.96), 5.0)
				ToolVfxHelper.spawn_arc_debris(vfx_p, TEX_BRANCH_TWIG, global_position + Vector2(0, -8), 3, 20.0, 14.0, 16.0, 0.50, Color.WHITE, 4.5)
				var drop_id := reward_item if (reward_item == "apple_berry" or reward_item == "wildflower") else ("apple_berry" if variant == "round_shrub" else "wildflower")
				_notify_server_gathered(drop_id, 1, eff_id)
				if not NetworkManager.is_client():
					GameState.add_item(drop_id, 1)
					GameState.add_coins(2)
					_spawn_world_float_text("%s +1" % str(GameState.ITEM_NAMES.get(drop_id, drop_id)), Color(0.88, 1.0, 0.74, 1.0))
				GameState.add_skill_xp("combat", 5)
				ToolVfxHelper.spawn_bouncing_pickup(vfx_p, _item_icon_texture(drop_id), global_position + Vector2(0, -8), player_node)
				GameState.set_gather_cooldown(eff_id, cooldown_sec if cooldown_sec > 0.0 else 40.0)
				is_busy = false
				_refresh_state()

		"dig":
			_play_dig_sequence(player_node, eff_id, amt)

		"fish_spot":
			_play_fish_sequence(player_node, eff_id)

		_:
			AudioManager.play_sfx("pickup_flower", 1.0, 1.08)
			_notify_server_gathered(reward_item, amt, eff_id)
			if not NetworkManager.is_client():
				GameState.add_item(reward_item, amt)
				GameState.toast_requested.emit("采集获得：%s (+%d)" % [str(GameState.ITEM_NAMES.get(reward_item, reward_item)), amt])
			ToolVfxHelper.spawn_bouncing_pickup(vfx_p, _item_icon_texture(reward_item), global_position + Vector2(0, -6), player_node)
			GameState.set_gather_cooldown(eff_id, cooldown_sec if cooldown_sec > 0.0 else 35.0)
			_refresh_state()
