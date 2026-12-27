extends Area2D

const TEX_SEED := preload("res://assets/ui/tools/seed.png")
const TEX_WATER := preload("res://assets/ui/tools/water.png")
const TEX_HARVEST := preload("res://assets/ui/tools/harvest.png")
const TEX_SOIL := preload("res://assets/sprites/farm/soil.png")
const TEX_SOIL_PLANTED := preload("res://assets/sprites/farm/soil_planted.png")
const TEX_SOIL_WET := preload("res://assets/sprites/farm/soil_wet.png")
const TEX_SOIL_WET_ALT := preload("res://assets/sprites/farm/soil_wet_alt.png")
const TEX_SEEDLING := preload("res://assets/sprites/crops/seedling_mound.png")

# Local-space Y of the soil bed's furrow centre (SoilSprite: 48px tall art, offset y=8, scale 0.5).
const ART_SCALE := 0.5
const SOIL_FURROW_CENTER_Y := 6.0
# Transparent rows baked below the mound inside fallback seedling_mound.png.
const SEEDLING_BASE_PAD := 2.0
# A harvest empties the bed, so the next press reads as "sow this plot" and spends
# a seed (plus energy) the player just earned. Ignore repeats so one tap cannot
# both harvest and replant -- the same guard the processors use after a collect.
const HARVEST_REPEAT_GUARD_MSEC := 350

@export var plot_id: String = "yard_plot_carrot"
@export var crop_id: String = "carrot"

var _stage_textures: Dictionary = {}
var _was_empty: bool = true
var _last_stage: int = -1
var _next_action_ms: int = 0
# Snapshot of what the sprites currently show, so _process can heal a silent
# GameState mutation (advance_farm_day dries the bed without emitting farm_changed).
var _rendered_crop: String = ""
var _rendered_watered: bool = false
var _rendered_fert: String = ""
var _fert_dot: Polygon2D = null
var _sway_phase: float = 0.0
var _plant_tween: Tween = null
var _soil_tween: Tween = null

@onready var soil_sprite: Sprite2D = $SoilSprite
@onready var crop_sprite: Sprite2D = $CropSprite
func _ready() -> void:
	add_to_group("farm_plots")
	_sway_phase = float(abs(hash(plot_id)) % 100) * 0.0628
	_fert_dot = Polygon2D.new()
	_fert_dot.name = "FertDot"
	_fert_dot.z_index = 2
	_fert_dot.polygon = PackedVector2Array([Vector2(0.0, -2.0), Vector2(2.0, 0.0), Vector2(0.0, 2.0), Vector2(-2.0, 0.0)])
	_fert_dot.position = Vector2(10.0, 11.0)
	_fert_dot.visible = false
	add_child(_fert_dot)
	GameState.farm_changed.connect(_refresh_visual)
	_refresh_visual()


func _process(delta: float) -> void:
	if _plot_drifted():
		_refresh_visual()
	if crop_sprite == null or not crop_sprite.visible or _last_stage <= 0 or GameState.reduce_motion:
		if crop_sprite != null and crop_sprite.rotation != 0.0:
			crop_sprite.rotation = 0.0
		return
	_sway_phase += delta * 2.2
	crop_sprite.rotation = sin(_sway_phase) * 0.035


func _plot_drifted() -> bool:
	# advance_farm_day() clears "watered" after the only farm_changed emit, so the bed
	# would keep its wet sprite until the next action or scene reload. Compare cheaply.
	var cur_fert := GameState.get_plot_fertilizer(plot_id)
	if cur_fert != _rendered_fert:
		return true
	var raw: Variant = GameState.farm_plots.get(plot_id, null)
	if typeof(raw) != TYPE_DICTIONARY:
		return not _was_empty
	if _was_empty:
		return true
	var plot := raw as Dictionary
	return (
		int(plot.get("stage", 0)) != _last_stage
		or bool(plot.get("watered", false)) != _rendered_watered
		or str(plot.get("crop", crop_id)) != _rendered_crop
	)


func _stage_texture(crop: String, stage: int) -> Texture2D:
	if stage <= 0:
		var s0_key := "%s_seed0" % crop
		if not _stage_textures.has(s0_key):
			var s0_path := "res://assets/sprites/crops/%s_seed0.png" % crop
			if ResourceLoader.exists(s0_path):
				_stage_textures[s0_key] = load(s0_path)
			else:
				_stage_textures[s0_key] = TEX_SEEDLING
		return _stage_textures[s0_key]
	var key := "%s_%d" % [crop, stage]
	if not _stage_textures.has(key):
		_stage_textures[key] = load(
			"res://assets/sprites/crops/%s_%02d.png" % [crop, clampi(stage, 0, GameState.FARM_MAX_STAGE)]
		)
	return _stage_textures[key]


func _anchor_crop_sprite(stage: int = 1) -> void:
	if crop_sprite == null or crop_sprite.texture == null:
		return
	if stage <= 0 and crop_sprite.texture != TEX_SEEDLING:
		# <crop>_seed0.png is 64x48 aligned 1:1 with SoilSprite so seeds/sprouts sit dead-center inside the bed!
		crop_sprite.offset = soil_sprite.offset
		return
	var tex_h := float(crop_sprite.texture.get_height())
	var base_pad := SEEDLING_BASE_PAD if crop_sprite.texture == TEX_SEEDLING else 0.0
	crop_sprite.offset = Vector2(0, SOIL_FURROW_CENTER_Y / ART_SCALE - tex_h * 0.5 + base_pad)
func _crop_name(crop: String = crop_id) -> String:
	var meta: Dictionary = GameState.FARM_CROPS.get(crop, {})
	return str(meta.get("name", crop))


func _update_fert_dot() -> void:
	_rendered_fert = GameState.get_plot_fertilizer(plot_id)
	if _fert_dot == null:
		return
	match _rendered_fert:
		"speed_gro":
			_fert_dot.color = Color(0.98, 0.44, 0.68, 0.96)
			_fert_dot.visible = true
		"retaining_soil":
			_fert_dot.color = Color(0.32, 0.78, 1.0, 0.96)
			_fert_dot.visible = true
		"quality_fertilizer":
			_fert_dot.color = Color(0.98, 0.84, 0.24, 0.96)
			_fert_dot.visible = true
		_:
			_fert_dot.visible = false


func _resolve_crop_to_plant() -> String:
	return GameState.resolve_seed_for_plot(plot_id, crop_id)


func _refresh_visual() -> void:
	_update_fert_dot()
	var plot := GameState.get_farm_plot(plot_id)
	if plot.is_empty():
		_was_empty = true
		_last_stage = -1
		_rendered_crop = ""
		_rendered_watered = false
		if soil_sprite != null:
			soil_sprite.texture = TEX_SOIL
		crop_sprite.visible = false
		return
	var crop := str(plot.get("crop", crop_id))
	var watered := bool(plot.get("watered", false))
	var stage := clampi(int(plot.get("stage", 0)), 0, GameState.FARM_MAX_STAGE)
	var just_planted := _was_empty and stage == 0
	var just_grew := (not _was_empty) and stage > _last_stage
	_was_empty = false
	_last_stage = stage
	_rendered_crop = crop
	_rendered_watered = watered
	if soil_sprite != null:
		if stage >= GameState.FARM_MAX_STAGE:
			soil_sprite.texture = TEX_SOIL_WET_ALT
		elif watered:
			soil_sprite.texture = TEX_SOIL_WET
		else:
			soil_sprite.texture = TEX_SOIL_PLANTED
	crop_sprite.texture = _stage_texture(crop, stage)
	_anchor_crop_sprite(stage)
	crop_sprite.visible = true
	if just_planted:
		_play_plant_animation()
	elif just_grew:
		_play_grow_pop()


func _play_plant_animation() -> void:
	if GameState.reduce_motion:
		if soil_sprite != null:
			soil_sprite.scale = Vector2.ONE * ART_SCALE
		if crop_sprite != null:
			crop_sprite.scale = Vector2.ONE * ART_SCALE
			crop_sprite.modulate.a = 1.0
		return
	if soil_sprite != null:
		if _soil_tween != null and _soil_tween.is_valid():
			_soil_tween.kill()
		soil_sprite.scale = Vector2(1.09, 0.9) * ART_SCALE
		_soil_tween = create_tween()
		_soil_tween.tween_property(soil_sprite, "scale", Vector2.ONE * ART_SCALE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if crop_sprite != null:
		if _plant_tween != null and _plant_tween.is_valid():
			_plant_tween.kill()
		crop_sprite.scale = Vector2(0.175, 0.125) * ART_SCALE
		crop_sprite.modulate.a = 0.0
		_plant_tween = create_tween()
		_plant_tween.set_parallel(true)
		_plant_tween.tween_property(crop_sprite, "scale", Vector2.ONE * ART_SCALE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_plant_tween.tween_property(crop_sprite, "modulate:a", 1.0, 0.14)


func _play_grow_pop() -> void:
	if crop_sprite == null:
		return
	if GameState.reduce_motion:
		crop_sprite.modulate.a = 1.0
		crop_sprite.scale = Vector2.ONE * ART_SCALE
		return
	if _plant_tween != null and _plant_tween.is_valid():
		_plant_tween.kill()
	# Killing the plant tween above leaves the sprite frozen wherever its fade reached
	# (often alpha 0), so a crop could stay invisible while still growing/harvestable.
	crop_sprite.modulate.a = 1.0
	crop_sprite.scale = Vector2(1.13, 0.89) * ART_SCALE
	_plant_tween = create_tween()
	_plant_tween.tween_property(crop_sprite, "scale", Vector2.ONE * ART_SCALE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func get_interaction_prompt() -> String:
	var plot := GameState.get_farm_plot(plot_id)
	if plot.is_empty():
		var fert_id := GameState.active_fertilizer_id
		if not fert_id.is_empty() and GameState.get_item_count(fert_id) > 0 and GameState.get_plot_fertilizer(plot_id) != fert_id:
			var f_name := str((GameState.FERTILIZER_DEFS.get(fert_id, {}) as Dictionary).get("name", fert_id))
			return "施撒%s" % f_name
		var resolved := _resolve_crop_to_plant()
		if not resolved.is_empty():
			return "播种%s" % _crop_name(resolved)
		return "空耕地（需购买或领取种子）"
	var crop := str(plot.get("crop", crop_id))
	if int(plot.get("stage", 0)) >= GameState.FARM_MAX_STAGE:
		return "收获%s" % _crop_name(crop)
	if not bool(plot.get("watered", false)):
		return "给%s浇水" % _crop_name(crop)
	return "等待%s成熟" % _crop_name(crop)


func get_interaction_icon() -> Texture2D:
	var plot := GameState.get_farm_plot(plot_id)
	if plot.is_empty():
		return TEX_SEED
	var crop := str(plot.get("crop", crop_id))
	var stage := clampi(int(plot.get("stage", 0)), 0, GameState.FARM_MAX_STAGE)
	if stage >= GameState.FARM_MAX_STAGE:
		return TEX_HARVEST
	if not bool(plot.get("watered", false)):
		return TEX_WATER
	return _stage_texture(crop, stage)


func water_by_sprinkler() -> bool:
	var raw: Variant = GameState.farm_plots.get(plot_id, null)
	if typeof(raw) != TYPE_DICTIONARY:
		return false
	var plot := raw as Dictionary
	if int(plot.get("stage", 0)) >= GameState.FARM_MAX_STAGE or bool(plot.get("watered", false)):
		return false
	plot["watered"] = true
	GameState.farm_plots[plot_id] = plot
	GameState.farm_changed.emit()
	_refresh_visual()
	return true


func interact(player_node: Node2D) -> void:
	var action_icon := get_interaction_icon()
	var res := _execute_farm_action(player_node)
	if bool(res.get("acted", false)) and player_node != null:
		var used_tool := str(res.get("tool", "seed"))
		if player_node.has_method("play_tool_action"):
			player_node.play_tool_action(used_tool, 0.35)
		elif player_node.has_method("play_tool_flash"):
			player_node.play_tool_flash(action_icon)


func apply_tool_hit(player_node: Node2D, tool_id: String = "") -> void:
	if tool_id == "pickaxe" and plot_id.begins_with("free_") and GameState.get_farm_plot(plot_id).is_empty():
		if GameState.untill_ground(plot_id):
			AudioManager.play_sfx("hoe_dig", 0.92, 1.08, -2.0)
			var vfx_p: Node = get_parent() if get_parent() != null else self
			ToolVfxHelper.spawn_floating_text(vfx_p, global_position + Vector2(0, -10), "复原草地", Color(0.92, 0.88, 0.72, 1.0), 11)
			queue_free()
		return
	_execute_farm_action(player_node, tool_id)


func _aoe_water_neighbors(player_node: Node2D, vfx_p: Node) -> int:
	var lv := GameState.get_tool_level("water")
	if lv <= 0 or player_node == null or GameState.water_can_charges <= 0:
		return 0
	var facing: Vector2 = player_node.get("facing")
	if facing == Vector2.ZERO:
		facing = Vector2.DOWN
	facing = facing.normalized()
	var candidates: Array[Node2D] = []
	for raw_p in get_tree().get_nodes_in_group("farm_plots"):
		if raw_p == self or not (raw_p is Node2D):
			continue
		var other := raw_p as Node2D
		var other_id := str(other.get("plot_id"))
		var other_data := GameState.get_farm_plot(other_id)
		if other_data.is_empty():
			continue
		if int(other_data.get("stage", 0)) >= GameState.FARM_MAX_STAGE or bool(other_data.get("watered", false)):
			continue
		var delta := other.global_position - global_position
		var hit := false
		match lv:
			1:
				var along := delta.dot(facing)
				var perp := absf(delta.cross(facing))
				hit = along > 8.0 and along <= 72.0 and perp <= 28.0
			2:
				var along2 := delta.dot(facing)
				var perp2 := absf(delta.cross(facing))
				hit = along2 > 8.0 and along2 <= 132.0 and perp2 <= 28.0
			3:
				hit = absf(delta.x) <= 40.0 and absf(delta.y) <= 32.0
			_:
				hit = absf(delta.x) <= 72.0 and absf(delta.y) <= 32.0
		if hit:
			candidates.append(other)
	var extra := 0
	var max_extra := 2 if lv == 1 else (4 if lv == 2 else (8 if lv == 3 else 14))
	for other in candidates:
		if extra >= max_extra or GameState.water_can_charges <= 0:
			break
		var oid := str(other.get("plot_id"))
		if GameState.water_crop(oid):
			GameState.use_water_can_charge(1)
			GameState.add_skill_xp("farming", 1)
			ToolVfxHelper.spawn_water_droplets(vfx_p, other.global_position + Vector2(0, 4))
			if other.has_method("_refresh_visual"):
				other.call("_refresh_visual")
			extra += 1
	return extra


func _execute_farm_action(player_node: Node2D, _tool_id: String = "") -> Dictionary:
	# Tool hits land from a delayed tween callback, so they can fire after a menu opened,
	# a dialogue started or a scene change began, while player input is already blocked.
	if get_tree().paused or GameState.has_open_modal() or DialogueManager.is_active or SceneManager.is_transitioning:
		return {"acted": false, "tool": "seed"}
	var now := Time.get_ticks_msec()
	if now < _next_action_ms:
		return {"acted": false, "tool": "seed"}
	if NetworkManager.is_client():
		var plot_mp := GameState.get_farm_plot(plot_id)
		var used_tool_mp := "seed"
		var chosen_crop_mp := crop_id
		if not plot_mp.is_empty():
			var st_mp := int(plot_mp.get("stage", 0))
			if st_mp >= GameState.FARM_MAX_STAGE:
				used_tool_mp = "harvest"
			elif not bool(plot_mp.get("watered", false)):
				used_tool_mp = "water"
			else:
				GameState.toast_requested.emit(
					"%s还在长大，还需 %d 天（每天浇一次水）" % [_crop_name(str(plot_mp.get("crop", crop_id))), maxi(1, GameState.FARM_MAX_STAGE - st_mp)]
				)
				return {"acted": false, "tool": "seed"}
		else:
			chosen_crop_mp = _resolve_crop_to_plant()
			if chosen_crop_mp.is_empty():
				GameState.toast_requested.emit("背包里没有当季可播的种子，可去集市购买或领取种子")
				return {"acted": false, "tool": "seed"}
		if used_tool_mp == "harvest":
			# The server has not echoed the empty bed yet; a second tap would be
			# read server-side as "sow" and eat the seed the harvest just granted.
			_next_action_ms = now + HARVEST_REPEAT_GUARD_MSEC
		if GameState.current_scene_id in ["cottage_yard", "cottage_interior"] and not GameState.current_farm_owner_uid.is_empty():
			NetworkManager.send_private_farm_action(GameState.current_farm_owner_uid, plot_id, chosen_crop_mp)
		else:
			NetworkManager.send_farm_action(plot_id, chosen_crop_mp)
		return {"acted": true, "tool": used_tool_mp}
	var plot := GameState.get_farm_plot(plot_id)
	var acted := false
	var used_tool := "seed"
	var vfx_p: Node = get_parent() if get_parent() != null else self
	if plot.is_empty():
		var fert_id := GameState.active_fertilizer_id
		if not fert_id.is_empty() and GameState.get_item_count(fert_id) > 0 and GameState.get_plot_fertilizer(plot_id) != fert_id:
			if GameState.apply_fertilizer(plot_id, fert_id):
				AudioManager.play_sfx("seed_plant", 0.98, 1.12, -2.0)
				ToolVfxHelper.spawn_seed_scatter(vfx_p, global_position + Vector2(0, 4))
				if GameState.get_item_count(fert_id) <= 0:
					GameState.active_fertilizer_id = ""
				_refresh_visual()
				return {"acted": true, "tool": "seed"}
		var target_crop := _resolve_crop_to_plant()
		if target_crop.is_empty():
			GameState.toast_requested.emit("背包里没有当季可播的种子，可去风车集市种子铺购买")
			return {"acted": false, "tool": "seed"}
		if not GameState.can_spend_energy(1.0):
			GameState.toast_requested.emit("体力不足，按 [X] 吃点东西再播种吧")
			return {"acted": false, "tool": "seed"}
		if GameState.plant_crop(plot_id, target_crop):
			GameState.spend_energy(1.0)
			GameState.add_skill_xp("farming", 2)
			AudioManager.play_sfx("seed_plant", 0.94, 1.08, -2.0)
			ToolVfxHelper.spawn_seed_scatter(vfx_p, global_position + Vector2(0, 4))
			used_tool = "seed"
			acted = true
	else:
		var crop := str(plot.get("crop", crop_id))
		var stage := int(plot.get("stage", 0))
		if stage >= GameState.FARM_MAX_STAGE:
			if GameState.harvest_crop(plot_id):
				GameState.add_skill_xp("farming", 8)
				AudioManager.play_sfx("harvest_pop", 0.96, 1.08)
				ToolVfxHelper.spawn_bouncing_pickup(vfx_p, _stage_texture(crop, GameState.FARM_MAX_STAGE), global_position + Vector2(0, -6), player_node, Color.WHITE, 0.24)
				ToolVfxHelper.spawn_floating_text(vfx_p, global_position + Vector2(0, -14), "+%s" % _crop_name(crop), Color(1.0, 0.92, 0.52, 1.0), 12)
				used_tool = "harvest"
				acted = true
				_next_action_ms = now + HARVEST_REPEAT_GUARD_MSEC
		elif not bool(plot.get("watered", false)):
			var fert_id_w := GameState.active_fertilizer_id
			if not fert_id_w.is_empty() and GameState.get_item_count(fert_id_w) > 0 and GameState.get_plot_fertilizer(plot_id) != fert_id_w:
				if GameState.apply_fertilizer(plot_id, fert_id_w):
					AudioManager.play_sfx("seed_plant", 0.98, 1.12, -2.0)
					if GameState.get_item_count(fert_id_w) <= 0:
						GameState.active_fertilizer_id = ""
					_refresh_visual()
					return {"acted": true, "tool": "seed"}
			if GameState.water_can_charges <= 0:
				GameState.toast_requested.emit("洒水壶没水了！去水井、蓄水槽或水边按左键/F 装满水")
				AudioManager.play_sfx("ui_cancel")
				return {"acted": false, "tool": "water"}
			# Charge the advertised tool cost (it drops with watering-can upgrades
			# and farming skill); a flat 2.0 made every upgrade worthless here.
			var water_cost := GameState.get_tool_energy_cost("water")
			if not GameState.can_spend_energy(water_cost):
				GameState.toast_requested.emit("体力不足，按 [X] 吃点东西再浇水吧")
				return {"acted": false, "tool": "water"}
			if GameState.water_crop(plot_id):
				GameState.spend_energy(water_cost)
				GameState.use_water_can_charge(1)
				GameState.add_skill_xp("farming", 1)
				AudioManager.play_sfx("water_splash", 0.94, 1.08, -3.0)
				ToolVfxHelper.spawn_water_droplets(vfx_p, global_position + Vector2(0, 4))
				var extra := _aoe_water_neighbors(player_node, vfx_p)
				if extra > 0:
					ToolVfxHelper.spawn_floating_text(vfx_p, global_position + Vector2(0, -16), "连片浇水 ×%d" % (extra + 1), Color(0.58, 0.92, 1.0, 1.0), 12)
				used_tool = "water"
				acted = true
		else:
			var remaining_days := maxi(1, GameState.FARM_MAX_STAGE - stage)
			GameState.toast_requested.emit(
				"%s还在长大，还需 %d 天（每天浇一次水）" % [_crop_name(crop), remaining_days]
			)
	_refresh_visual()
	return {"acted": acted, "tool": used_tool}
