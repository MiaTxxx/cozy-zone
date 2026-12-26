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
var _sway_phase: float = 0.0
var _plant_tween: Tween = null
var _soil_tween: Tween = null

@onready var soil_sprite: Sprite2D = $SoilSprite
@onready var crop_sprite: Sprite2D = $CropSprite
func _ready() -> void:
	add_to_group("farm_plots")
	_sway_phase = float(abs(hash(plot_id)) % 100) * 0.0628
	GameState.farm_changed.connect(_refresh_visual)
	_refresh_visual()


func _process(delta: float) -> void:
	if _plot_drifted():
		_refresh_visual()
	if crop_sprite == null or not crop_sprite.visible or _last_stage <= 0:
		if crop_sprite != null and crop_sprite.rotation != 0.0:
			crop_sprite.rotation = 0.0
		return
	_sway_phase += delta * 2.2
	crop_sprite.rotation = sin(_sway_phase) * 0.035


func _plot_drifted() -> bool:
	# advance_farm_day() clears "watered" after the only farm_changed emit, so the bed
	# would keep its wet sprite until the next action or scene reload. Compare cheaply.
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


func _refresh_visual() -> void:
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
		return "播种%s" % _crop_name()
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


func apply_tool_hit(player_node: Node2D, _tool_id: String = "") -> void:
	_execute_farm_action(player_node)


func _execute_farm_action(player_node: Node2D) -> Dictionary:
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
			var seed_mp := "%s_seed" % crop_id
			if GameState.get_item_count(seed_mp) <= 0:
				GameState.toast_requested.emit("需要[%s]才能播种，可去集市购买或领取种子" % str(GameState.ITEM_NAMES.get(seed_mp, seed_mp)))
				return {"acted": false, "tool": "seed"}
		if used_tool_mp == "harvest":
			# The server has not echoed the empty bed yet; a second tap would be
			# read server-side as "sow" and eat the seed the harvest just granted.
			_next_action_ms = now + HARVEST_REPEAT_GUARD_MSEC
		NetworkManager.send_farm_action(plot_id, crop_id)
		return {"acted": true, "tool": used_tool_mp}
	var plot := GameState.get_farm_plot(plot_id)
	var acted := false
	var used_tool := "seed"
	var vfx_p: Node = get_parent() if get_parent() != null else self
	if plot.is_empty():
		var seed_id := "%s_seed" % crop_id
		if GameState.get_item_count(seed_id) <= 0:
			GameState.toast_requested.emit("需要[%s]才能播种，可去集市购买或领取种子" % str(GameState.ITEM_NAMES.get(seed_id, seed_id)))
			return {"acted": false, "tool": "seed"}
		if not GameState.can_spend_energy(1.0):
			GameState.toast_requested.emit("体力不足，按 [X] 吃点东西再播种吧")
			return {"acted": false, "tool": "seed"}
		if GameState.plant_crop(plot_id, crop_id):
			GameState.spend_energy(1.0)
			GameState.add_skill_xp("farming", 2)
			AudioManager.play_sfx("step_dirt", 1.15, 1.25, -3.0)
			ToolVfxHelper.spawn_seed_scatter(vfx_p, global_position + Vector2(0, 4))
			used_tool = "seed"
			acted = true
	else:
		var crop := str(plot.get("crop", crop_id))
		var stage := int(plot.get("stage", 0))
		if stage >= GameState.FARM_MAX_STAGE:
			if GameState.harvest_crop(plot_id):
				GameState.add_skill_xp("farming", 8)
				AudioManager.play_sfx("pickup_flower", 0.98, 1.03)
				ToolVfxHelper.spawn_bouncing_pickup(vfx_p, _stage_texture(crop, GameState.FARM_MAX_STAGE), global_position + Vector2(0, -6), player_node, Color.WHITE, 0.24)
				used_tool = "harvest"
				acted = true
				_next_action_ms = now + HARVEST_REPEAT_GUARD_MSEC
		elif not bool(plot.get("watered", false)):
			# Charge the advertised tool cost (it drops with watering-can upgrades
			# and farming skill); a flat 2.0 made every upgrade worthless here.
			var water_cost := GameState.get_tool_energy_cost("water")
			if not GameState.can_spend_energy(water_cost):
				GameState.toast_requested.emit("体力不足，按 [X] 吃点东西再浇水吧")
				return {"acted": false, "tool": "water"}
			if GameState.water_crop(plot_id):
				GameState.spend_energy(water_cost)
				GameState.add_skill_xp("farming", 1)
				AudioManager.play_sfx("step_dirt", 1.40, 1.50, -5.0)
				ToolVfxHelper.spawn_water_droplets(vfx_p, global_position + Vector2(0, 4))
				used_tool = "water"
				acted = true
		else:
			var remaining_days := maxi(1, GameState.FARM_MAX_STAGE - stage)
			GameState.toast_requested.emit(
				"%s还在长大，还需 %d 天（每天浇一次水）" % [_crop_name(crop), remaining_days]
			)
	_refresh_visual()
	return {"acted": acted, "tool": used_tool}
