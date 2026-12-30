extends Node2D

const HUD_SCENE_PATH := "res://scenes/ui/hud.tscn"
const PAUSE_SCENE_PATH := "res://scenes/ui/pause_menu.tscn"
const BACKPACK_SCENE_PATH := "res://scenes/ui/backpack_modal.tscn"
const SEASONAL_SHADER := preload("res://resources/shaders/seasonal_world.gdshader")
const Sightings := preload("res://scripts/world/seasonal_sightings.gd")
const SeasonalWeatherFX := preload("res://scripts/world/seasonal_weather_fx.gd")
const WORLD_GRADE_SHADER := preload("res://resources/shaders/world_grade.gdshader")
const SoftShadow := preload("res://scripts/utils/soft_shadow.gd")
const TILE_PIXELS := 16

@export var scene_id: String = "station_path"
@export var map_width_tiles: int = 36
@export var map_height_tiles: int = 22
@export var trigger_intro_if_unseen: bool = false
@export var indoor_scene: bool = false
@export var disable_ground_season_shader: bool = false
@export var camera_zoom: float = 2.65

var _hud: CanvasLayer = null
var _cc_restore_nodes: Dictionary = {}
var _pause_menu: CanvasLayer = null
var _backpack_modal: CanvasLayer = null
var _player: CharacterBody2D = null
var _weather_fx: CanvasLayer = null
var _surfaces: Node2D
var _season_material: ShaderMaterial = null
var _season_weights: Vector4 = Vector4(1.0, 0.0, 0.0, 0.0)
var _target_season_weights: Vector4 = Vector4(1.0, 0.0, 0.0, 0.0)
var _anim_time: float = 0.0
var _wetness: float = 0.0
var _target_wetness: float = 0.0
var _cloud_dim: float = 0.0
var _target_cloud_dim: float = 0.0
var _snow_frost: float = 0.0
var _target_snow_frost: float = 0.0
var _night_tint: CanvasModulate = null
var _day_summary: CanvasLayer = null
var _grade_material: ShaderMaterial = null
# Weather lerps smoothly but the grade only used to be refreshed on a clock tick,
# so the sunbeam/dusk grade kept the old weather value for up to a full tick (and
# forever when the day cycle is disabled). Track the value actually pushed.
var _grade_cloud_applied: float = -1.0
# The seasonal material only exists to shade ground/decor/tree canvases; indoor
# and shader-disabled maps bind it to nothing, so their per-frame uniform writes
# were pure waste.
var _season_shader_live: bool = false
var _season_applied_weights: Vector4 = Vector4(-1.0, -1.0, -1.0, -1.0)
var _season_applied_wet: float = -1.0
var _season_applied_cloud: float = -1.0
var _season_applied_snow: float = -1.0
var _season_applied_dapple: float = -1.0
var _world_lights_root: Node2D = null
var _world_lights: Array[Dictionary] = []
var _glow_tex: Texture2D = null
var _glow_mat: CanvasItemMaterial = null
const DAY_SUMMARY_SCENE := preload("res://scenes/ui/day_summary.tscn")
const MACHINE_SCENE := preload("res://scenes/entities/machine_node.tscn")
const FARM_PLOT_SCENE := preload("res://scenes/entities/farm_plot.tscn")
const REMOTE_PLAYER_SCENE := preload("res://scenes/entities/remote_player.tscn")
var _remote_players_root: Node2D = null
var _remote_players: Dictionary = {} # peer_id -> Node2D
var _ambient_chatter_timer: float = 7.0
var _ambient_chatter_seed: int = 0


func _ready() -> void:
	GameState.current_scene_id = scene_id
	preload("res://scripts/world/map_composition.gd").configure(self)
	AudioManager.set_scene_audio(scene_id)
	_player = get_node_or_null("YSortRoot/Player") as CharacterBody2D
	_place_player()
	_setup_decor_collisions()
	_install_secret_places()
	if _player != null:
		add_child(preload("res://scripts/world/valley_landmarks.gd").new())
		if Sightings.SPOTS.has(scene_id):
			var sightings := Sightings.new()
			sightings.name = "SeasonalSightings"
			add_child(sightings)
		if scene_id in ["station_path", "stream_valley"]:
			var crossing := preload("res://scripts/world/river_crossing.gd").new()
			crossing.name = "RiverCrossing"
			add_child(crossing)

	_apply_camera_bounds()
	# The painted yard already includes the mailbox. Keep the Area2D and its
	# obstacle active so the letter prompt and interaction still use this spot.
	if has_node("TerrainArt") and $TerrainArt.visible and has_node("YSortRoot/YardMailbox/MainSprite"):
		$YSortRoot/YardMailbox/MainSprite.hide()
	GameState.state_changed.connect(_on_story_facility_state_changed)
	_apply_station_story_visuals()
	_setup_seasonal_world()
	_setup_world_grade()
	_setup_world_lights()
	_add_actor_shadows()
	_apply_overhead_label_scale()

	if ResourceLoader.exists(HUD_SCENE_PATH):
		var hud_packed := load(HUD_SCENE_PATH) as PackedScene
		if hud_packed != null:
			_hud = hud_packed.instantiate() as CanvasLayer
			add_child(_hud)
			if _hud.has_method("show_area_banner"):
				_hud.show_area_banner(SceneManager.get_scene_title(scene_id))
			if _hud.has_signal("settings_requested"):
				_hud.connect("settings_requested", _on_settings_requested)
			if _hud.has_signal("backpack_requested"):
				_hud.connect("backpack_requested", toggle_backpack)
			if _hud.has_signal("quest_journal_requested"):
				_hud.connect("quest_journal_requested", _on_quest_journal_requested)
	if ResourceLoader.exists(PAUSE_SCENE_PATH):
		var pause_packed := load(PAUSE_SCENE_PATH) as PackedScene
		if pause_packed != null:
			_pause_menu = pause_packed.instantiate() as CanvasLayer
			add_child(_pause_menu)
			if _pause_menu.has_method("bind_player") and _player != null:
				_pause_menu.bind_player(_player)
			# The pause menu is the only screen a gamepad can open by itself
			# (Start), so it carries the 委托/行囊 entries the mouse-only HUD
			# buttons offer. Both handlers run after close_menu() unpauses.
			if _pause_menu.has_signal("backpack_requested"):
				_pause_menu.connect("backpack_requested", toggle_backpack)
			if _pause_menu.has_signal("journal_requested"):
				_pause_menu.connect("journal_requested", _on_quest_journal_requested)

	if ResourceLoader.exists(BACKPACK_SCENE_PATH):
		var bp_packed := load(BACKPACK_SCENE_PATH) as PackedScene
		if bp_packed != null:
			_backpack_modal = bp_packed.instantiate() as CanvasLayer
			add_child(_backpack_modal)
			if _backpack_modal.has_method("bind_player") and _player != null:
				_backpack_modal.bind_player(_player)

	DialogueManager.bench_moment_triggered.connect(_on_bench_moment_triggered)
	GameState.wenjing_moment_requested.connect(_on_wenjing_moment_requested)
	GameState.season_changed.connect(_on_season_changed)
	GameState.weather_changed.connect(_on_weather_changed)
	GameState.clock_changed.connect(_on_clock_changed)
	GameState.day_started.connect(_on_day_started)
	_setup_day_night()
	if not preload("res://scripts/world/map_layout.gd").recover_market(self):
		GameState.toast_requested.emit("村道旁没有足够空地，已保留原来的耕地和设备位置。")
	_spawn_placed_machines()
	_spawn_tilled_plots()
	_setup_community_restoration()
	_setup_visiting_npcs()
	_setup_festival_banners()
	_setup_mailbox_badge()
	_apply_curated_visual_polish()
	var dressing := preload("res://scripts/world/world_dressing.gd").new()
	dressing.name = "WorldDressing"
	add_child(dressing)
	_setup_singleplayer_visibility()
	_setup_multiplayer_world()
	call_deferred("_unstuck_player_if_embedded")
	call_deferred("_try_heart_event")

	if trigger_intro_if_unseen and not bool(GameState.get_flag("intro_seen", false)):
		if ResourceLoader.exists("res://scenes/ui/dialogue_box.tscn"):
			call_deferred("_start_intro")


func _start_intro() -> void:
	# _ready runs while SceneManager is still fading in, so is_transitioning is
	# true here and the single deferred call always bailed out: the intro never
	# played on a new game. Wait for the transition to settle instead.
	while SceneManager.is_transitioning:
		if not is_inside_tree():
			return
		await get_tree().process_frame
	if not is_inside_tree():
		return
	if not DialogueManager.is_active:
		DialogueManager.start_story("intro_arrival")


const CC_ANCHOR := Vector2(712, 499)
const CC_RESTORATION := {
	"spring_crops": [
		{"tex": "res://assets/sprites/interior/potted_sunflower.png", "offset": Vector2(-46, -10), "scale": 1.0},
		{"tex": "res://assets/sprites/interior/potted_sunflower.png", "offset": Vector2(46, -10), "scale": 1.0},
	],
	"mining": [
		{"tex": "res://assets/sprites/props/stone_lantern.png", "offset": Vector2(50, 26), "scale": 0.9},
	],
	"fishing": [
		{"tex": "res://assets/sprites/props/wooden_bench.png", "offset": Vector2(-56, 26), "scale": 0.9},
	],
	"forage": [
		{"tex": "res://assets/sprites/props/wildflower_pickable.png", "offset": Vector2(-22, 30), "scale": 1.0},
	],
	"artisan": [
		{"tex": "res://assets/sprites/props/machines/bee_house.png", "offset": Vector2(-72, 6), "scale": 0.9},
	],
	"vault": [
		{"tex": "res://assets/sprites/items/festival_trophy.png", "offset": Vector2(0, 26), "scale": 0.9},
	],
}


func _setup_community_restoration() -> void:
	# Each finished bundle physically restores a corner of the community center, so
	# collection progress is something you can walk past instead of only a checklist.
	if scene_id != "station_path":
		return
	var ysort := get_node_or_null("YSortRoot")
	if ysort == null:
		return
	for bundle_id in CC_RESTORATION.keys():
		var idx := 0
		for spec in (CC_RESTORATION[bundle_id] as Array):
			var spr := Sprite2D.new()
			spr.name = "CC_Restore_%s_%d" % [bundle_id, idx]
			spr.texture = load(str(spec["tex"])) as Texture2D
			spr.position = CC_ANCHOR + (spec["offset"] as Vector2)
			spr.scale = Vector2.ONE * float(spec.get("scale", 1.0))
			spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			ysort.add_child(spr)
			_cc_restore_nodes[spr] = bundle_id
			idx += 1
	GameState.bundle_completed.connect(_on_bundle_completed)
	_refresh_community_restoration()


func _on_bundle_completed(_bundle_id: String) -> void:
	_refresh_community_restoration()


func _refresh_community_restoration() -> void:
	for raw_node in _cc_restore_nodes.keys():
		if not is_instance_valid(raw_node):
			continue
		var spr := raw_node as Sprite2D
		if spr == null:
			continue
		var bundle_id := str(_cc_restore_nodes[spr])
		spr.visible = GameState.is_bundle_completed(bundle_id)


const VISITING_SPOTS := {
	"station_path": [Vector2(660, 520), Vector2(730, 528), Vector2(580, 505), Vector2(780, 500), Vector2(695, 558), Vector2(615, 555), Vector2(815, 542), Vector2(876, 493)],
	"windmill_market": [Vector2(760, 500), Vector2(820, 515), Vector2(885, 510), Vector2(730, 560), Vector2(910, 565), Vector2(1012, 582), Vector2(1150, 524), Vector2(652, 514)],
	"mirror_lake": [Vector2(745, 445), Vector2(815, 455), Vector2(880, 440), Vector2(972, 440), Vector2(1018, 448), Vector2(1100, 451), Vector2(650, 437), Vector2(518, 438)],
	"stream_valley": [Vector2(560, 495), Vector2(620, 515), Vector2(675, 495)],
	"starlight_hill": [Vector2(765, 445), Vector2(815, 455), Vector2(865, 440), Vector2(790, 490), Vector2(845, 485), Vector2(740, 475), Vector2(941, 478), Vector2(1030, 462)],
	"cottage_interior": [Vector2(384, 210)],
}


func _apply_curated_visual_polish() -> void:
	if not GameState.curated_core_mode:
		return
	if not (scene_id in ["cottage_yard", "windmill_market", "mirror_lake", "starlight_hill"]):
		return
	if scene_id == "starlight_hill":
		var decor := get_node_or_null("DecorLayer") as TileMapLayer
		if decor != null:
			decor.collision_enabled = false
	var ysort := get_node_or_null("YSortRoot")
	if ysort == null:
		return
	# Hide duplicated low-detail clutter clones so the hand-painted pixel map breathes.
	for ch in ysort.get_children():
		var nm := str(ch.name)
		if nm.begins_with("DecoWell_") or nm.begins_with("BushLarge_"):
			if ch is CanvasItem:
				(ch as CanvasItem).visible = false
			if ch is CollisionObject2D:
				(ch as CollisionObject2D).collision_layer = 0
				(ch as CollisionObject2D).collision_mask = 0
			for sub in ch.get_children():
				if sub is CollisionShape2D:
					(sub as CollisionShape2D).set_deferred("disabled", true)
				elif sub is Area2D:
					(sub as Area2D).set_deferred("monitorable", false)
					(sub as Area2D).set_deferred("monitoring", false)


func _on_wenjing_moment_requested() -> void:
	if _player != null:
		var cam := _player.get_node_or_null("Camera2D") as Camera2D
		if cam != null:
			var orig_z := cam.zoom
			var tw := create_tween()
			tw.tween_property(cam, "zoom", orig_z + Vector2(0.45, 0.45), 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			tw.tween_interval(1.6)
			tw.tween_property(cam, "zoom", orig_z, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var ysort := get_node_or_null("YSortRoot")
	var wen := ysort.get_node_or_null("VisitingNPC_wenjing") as Node2D if ysort != null else null
	var origin := wen.global_position if wen != null else (_player.global_position if _player != null else Vector2.ZERO)
	if ysort != null and origin != Vector2.ZERO:
		for i in range(6):
			var sp := Label.new()
			sp.text = "♥" if i % 2 == 0 else "✦"
			sp.z_index = 45
			sp.top_level = true
			sp.global_position = origin + Vector2(randf_range(-16.0, 16.0), randf_range(-26.0, -10.0))
			sp.scale = Vector2(0.45, 0.45)
			sp.add_theme_font_size_override("font_size", 18)
			sp.add_theme_color_override("font_color", Color(1.0, 0.68, 0.78, 1.0) if i % 2 == 0 else Color(1.0, 0.94, 0.62, 1.0))
			ysort.add_child(sp)
			var ptw := sp.create_tween()
			ptw.set_parallel(true)
			ptw.tween_property(sp, "global_position:y", sp.global_position.y - randf_range(18.0, 32.0), 1.6).set_delay(float(i) * 0.12)
			ptw.tween_property(sp, "modulate:a", 0.0, 1.5).set_delay(0.25 + float(i) * 0.12)
			ptw.chain().tween_callback(sp.queue_free)


var _visitor_slot := ""
var _visitor_refresh_pending := false


func _refresh_visitors() -> void:
	var slot := "%s/%s/%s/%s" % [GameState.get_absolute_day(), GameState.current_weather, GameState.mushroom_site(), _schedule_period()]
	if slot == _visitor_slot or _visitor_refresh_pending:
		return
	if DialogueManager.is_active:
		_visitor_refresh_pending = true
		DialogueManager.dialogue_finished.connect(_resume_visitors, CONNECT_ONE_SHOT)
		return
	_setup_visiting_npcs()


func _schedule_period() -> int:
	var t := GameState.clock_minutes
	return [480, 540, 620, 720, 780, 840, 900, 960, 1020, 1050, 1080, 1140, 1200, 1260].bsearch(t, false)


func _resume_visitors(_id: String) -> void:
	_visitor_refresh_pending = false
	_refresh_visitors.call_deferred()


func _setup_visiting_npcs() -> void:
	var ysort := get_node_or_null("YSortRoot")
	if ysort == null:
		return
	_visitor_slot = "%s/%s/%s/%s" % [GameState.get_absolute_day(), GameState.current_weather, GameState.mushroom_site(), _schedule_period()]
	var tea_stall := ysort.get_node_or_null("MarketStall_East1") as Node2D
	for visitor in ysort.get_children():
		# A change of weather redirects the same walker, including her umbrella.
		if tea_stall != null and visitor.name == "VisitingNPC_wenjing":
			var loc := GameState.get_npc_current_location("wenjing")
			if loc.scene == scene_id:
				visitor.activity = loc.activity
				continue
		if visitor.name.begins_with("VisitingNPC_") or visitor.name == "SpouseCompanion":
			ysort.remove_child(visitor)
			visitor.queue_free()
	var goblin := ysort.get_node_or_null("GoblinNPC") as Node2D
	if goblin != null:
		if not goblin.has_meta("original_post"):
			goblin.set_meta("original_post", goblin.position)
		goblin.set_work_post(Vector2(524, 484) if GameState.mushroom_site() == "quiet_edge" else goblin.get_meta("original_post"))
		goblin.visible = GameState.mushroom_site() != "market_corner"
		goblin.process_mode = Node.PROCESS_MODE_INHERIT if goblin.visible else Node.PROCESS_MODE_DISABLED
	var smith := ysort.get_node_or_null("BlacksmithNPC") as CharacterBody2D
	if smith != null:
		smith.visible = GameState.get_npc_current_location("blacksmith").scene == scene_id
		smith.process_mode = Node.PROCESS_MODE_INHERIT if smith.visible else Node.PROCESS_MODE_DISABLED
	var florist := ysort.get_node_or_null("VillagerFlorist") as CharacterBody2D
	if florist != null:
		florist.visible = GameState.get_npc_current_location("florist").scene not in ["market_seeds", "mei_home", "xing_home"]
		florist.process_mode = Node.PROCESS_MODE_INHERIT if florist.visible else Node.PROCESS_MODE_DISABLED
	var grandma := ysort.get_node_or_null("VillagerGrandma") as CharacterBody2D
	if grandma != null:
		var home: bool = GameState.get_npc_current_location("grandma").scene == scene_id
		grandma.visible = home
		grandma.process_mode = Node.PROCESS_MODE_INHERIT if home else Node.PROCESS_MODE_DISABLED
		var note := ysort.get_node_or_null("GrandmaNote") as Area2D
		if note == null:
			note = preload("res://scripts/entities/market_service.gd").new()
			note.name = "GrandmaNote"
			note.action = "grandma_note"
			note.position = grandma.position
			ysort.add_child(note)
		note.visible = not home
		note.process_mode = Node.PROCESS_MODE_DISABLED if home else Node.PROCESS_MODE_INHERIT
	var existing_ids: Dictionary = {}
	for ch in ysort.get_children():
		if ch.has_method("get_npc_id"):
			existing_ids[str(ch.call("get_npc_id"))] = true
	var spots: Array = VISITING_SPOTS.get(scene_id, [])
	var slot_idx := 0
	var VisitingScript := preload("res://scripts/entities/visiting_npc.gd")
	for info in GameState.get_npcs_in_scene(scene_id):
		if not bool(info.get("is_visiting", false)):
			continue
		var nid := str(info.get("npc_id", ""))
		if nid.is_empty() or existing_ids.has(nid):
			continue
		if slot_idx >= spots.size() and not (tea_stall != null and nid == "wenjing"):
			continue
		var v := CharacterBody2D.new()
		v.set_script(VisitingScript)
		var is_sp := (scene_id == "cottage_interior" and nid == "companion" and GameState.companion_married)
		v.name = "SpouseCompanion" if is_sp else ("VisitingNPC_" + nid)
		v.position = spots[slot_idx] as Vector2 if slot_idx < spots.size() else tea_stall.position
		if nid == "goblin" and scene_id == "windmill_market":
			v.position = Vector2(540, 590)
		if nid == "wenjing" and tea_stall != null:
			v.set("tea_stall", tea_stall)
			v.position = tea_stall.position + preload("res://scripts/entities/market_tea_stall.gd").QUEUE
		elif nid == "wenjing":
			v.position = {"mirror_lake": Vector2(568, 454), "starlight_hill": Vector2(830, 446)}.get(scene_id, v.position)
		v.call("setup", nid, str(info.get("activity", "散步")), is_sp)
		ysort.add_child(v)
		if _surfaces != null:
			_surfaces.register_walker(v)
		existing_ids[nid] = true
		slot_idx += 1


var _mailbox_badge: Label = null


func _setup_mailbox_badge() -> void:
	if scene_id != "cottage_yard":
		return
	var ysort := get_node_or_null("YSortRoot")
	if ysort == null:
		return
	for ch in ysort.get_children():
		if str(ch.get("facility_story_id")) == "facility_mailbox" and ch is Node2D:
			var lbl := Label.new()
			lbl.name = "UnreadMailBadge"
			lbl.text = "✉"
			lbl.position = Vector2(-7, -30)
			lbl.add_theme_font_size_override("font_size", 14)
			lbl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.72, 1.0))
			lbl.add_theme_color_override("font_outline_color", Color(0.32, 0.16, 0.06, 1.0))
			lbl.add_theme_constant_override("outline_size", 3)
			ch.add_child(lbl)
			_mailbox_badge = lbl
			GameState.state_changed.connect(_refresh_mailbox_badge)
			_refresh_mailbox_badge()
			break


func _refresh_mailbox_badge() -> void:
	if _mailbox_badge == null or not is_instance_valid(_mailbox_badge):
		return
	var cnt := GameState.get_unread_mail_count()
	_mailbox_badge.visible = cnt > 0
	if cnt > 0:
		_mailbox_badge.text = "✉%d" % cnt


func _setup_singleplayer_visibility() -> void:
	if NetworkManager.is_multiplayer():
		return
	var ysort := get_node_or_null("YSortRoot")
	if ysort == null:
		return
	for ch in ysort.get_children():
		var fid_v: Variant = ch.get("facility_story_id")
		if fid_v == null:
			continue
		var fid := str(fid_v)
		if fid in ["facility_market_board", "facility_shared_chest", "facility_fishing_derby"] or fid.begins_with("facility_player_stall_"):
			if ch is CanvasItem:
				(ch as CanvasItem).visible = false
			if ch is Area2D:
				(ch as Area2D).monitoring = false
				(ch as Area2D).monitorable = false
			if ch is CollisionObject2D:
				(ch as CollisionObject2D).collision_layer = 0
				(ch as CollisionObject2D).collision_mask = 0
			var obstacle := ch.get_node_or_null("ObstacleBody/CollisionShape2D") as CollisionShape2D
			if obstacle != null:
				obstacle.set_deferred("disabled", true)


func _setup_festival_banners() -> void:
	var ysort := get_node("YSortRoot")
	var active := str(GameState.get_today_festival().get("scene", "")) == scene_id
	var stall: Node2D
	for child in ysort.get_children():
		if child.has_meta("festival_banner"):
			child.queue_free()
		if child.name.ends_with("FestivalStall"):
			stall = child
	if stall == null:
		return
	stall.visible = active
	stall.process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
	stall.set_deferred("monitorable", active)
	stall.get_node("ObstacleBody/CollisionShape2D").set_deferred("disabled", not active)
	if not active:
		return
	var tex := preload("res://assets/sprites/props/festival_banner.png")
	var base := stall.position
	for off in [Vector2(-46, -28), Vector2(46, -28), Vector2(0, -48)]:
		var sp := Sprite2D.new()
		sp.set_meta("festival_banner", true)
		sp.texture = tex
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = base + off
		sp.z_index = 4
		ysort.add_child(sp)


func _process(delta: float) -> void:
	_anim_time += delta
	if _surfaces != null:
		_surfaces.update_weather(GameState.current_weather,delta)
	_season_weights = _season_weights.lerp(_target_season_weights, clampf(delta * 1.8, 0.0, 1.0))
	_wetness = lerpf(_wetness, _target_wetness, clampf(delta * 2.0, 0.0, 1.0))
	_cloud_dim = lerpf(_cloud_dim, _target_cloud_dim, clampf(delta * 2.0, 0.0, 1.0))
	_snow_frost = lerpf(_snow_frost, _target_snow_frost, clampf(delta * 2.0, 0.0, 1.0))
	_sync_season_shader()
	# The grade's warmth is weather-coupled through _cloud_dim. The clock may not
	# tick again for six real seconds (or ever, with the day cycle off), so follow
	# the weather lerp here instead of waiting for the next clock tick.
	if _grade_material != null and is_instance_valid(_grade_material) and absf(_cloud_dim - _grade_cloud_applied) > 0.002:
		_apply_grade_params(GameState.clock_minutes)
	_update_world_lights(GameState.clock_minutes)
	if not DialogueManager.is_active and not SceneManager.is_transitioning:
		# The clock is server-driven in multiplayer, but gather cooldowns are a
		# local UI timer: without ticking them here an MP client keeps a node
		# "harvested" for the whole session. (The dedicated server ticks its own
		# copy in dedicated_server.gd.)
		if not NetworkManager.is_multiplayer() or NetworkManager.is_client():
			GameState.tick_gatherables(delta)
		if not NetworkManager.is_multiplayer():
			GameState.tick_clock(delta)
		GameState.tick_buffs(delta)
		if DisplayServer.get_name() != "headless":
			_ambient_chatter_timer -= delta
			if _ambient_chatter_timer <= 0.0:
				_ambient_chatter_timer = 11.0
				try_trigger_ambient_pair_chatter()


func _show_npc_bubble(host: Node2D, text: String, delay_sec: float, hold_sec: float) -> void:
	if host == null or not is_instance_valid(host) or text.is_empty():
		return
	var old := host.get_node_or_null("AmbientBubble")
	if old != null:
		old.queue_free()
	var lbl := Label.new()
	lbl.name = "AmbientBubble"
	lbl.text = text
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.z_index = 25
	var inv_z := 1.0 / maxf(0.01, _camera_zoom())
	lbl.scale = Vector2(inv_z, inv_z)
	lbl.position = Vector2(-42, -38)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.99, 0.96, 0.89, 0.94)
	sb.border_color = Color(0.66, 0.48, 0.28, 0.92)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	lbl.add_theme_stylebox_override("normal", sb)
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", Color(0.28, 0.18, 0.10, 1.0))
	host.add_child(lbl)
	if DisplayServer.get_name() == "headless":
		return
	lbl.modulate.a = 0.0 if delay_sec > 0.0 else 1.0
	var tw := lbl.create_tween()
	if delay_sec > 0.0:
		tw.tween_interval(delay_sec)
		tw.tween_property(lbl, "modulate:a", 1.0, 0.22)
	tw.tween_interval(hold_sec)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.35)
	tw.tween_callback(lbl.queue_free)


func try_trigger_ambient_pair_chatter() -> Dictionary:
	var ysort := get_node_or_null("YSortRoot")
	if ysort == null:
		return {"ok": false}
	var bank := preload("res://scripts/utils/npc_dialogue_bank.gd")
	var npcs: Array[Node2D] = []
	for ch in ysort.get_children():
		if ch is Node2D and (ch as Node2D).visible and ch.has_method("get_npc_id"):
			npcs.append(ch as Node2D)
	for i in range(npcs.size()):
		var na := npcs[i]
		var ida := str(na.call("get_npc_id"))
		for j in range(i + 1, npcs.size()):
			var nb := npcs[j]
			if na.position.distance_to(nb.position) > 160.0:
				continue
			var idb := str(nb.call("get_npc_id"))
			var chat: Dictionary = bank.get_pair_chatter(ida, idb, GameState, _ambient_chatter_seed)
			if chat.is_empty():
				continue
			_ambient_chatter_seed += 1
			var first_node: Node2D = na if str(chat["speaker_a"]) == ida else nb
			var second_node: Node2D = nb if first_node == na else na
			_show_npc_bubble(first_node, str(chat["line_a"]), 0.0, 3.2)
			_show_npc_bubble(second_node, str(chat["line_b"]), 1.4, 3.2)
			return {"ok": true, "npc_a": str(chat["speaker_a"]), "npc_b": str(chat["speaker_b"]), "line_a": str(chat["line_a"]), "line_b": str(chat["line_b"])}
	return {"ok": false}


func _setup_seasonal_world() -> void:
	_season_weights = GameState.get_season_weights(GameState.current_season)
	_target_season_weights = _season_weights
	var w_params := _get_weather_shader_targets(GameState.current_weather)
	_wetness = w_params.x
	_target_wetness = w_params.x
	_cloud_dim = w_params.y
	_target_cloud_dim = w_params.y
	_snow_frost = GameState.get_snow_weather_intensity(GameState.current_weather)
	_target_snow_frost = _snow_frost
	_season_material = ShaderMaterial.new()
	_season_material.shader = SEASONAL_SHADER
	_season_applied_weights = Vector4(-1.0, -1.0, -1.0, -1.0)
	_season_applied_wet = -1.0
	_season_applied_cloud = -1.0
	_season_applied_snow = -1.0
	_season_applied_dapple = -1.0
	# Only maps that actually bind the material below can show a uniform change;
	# indoor / shader-disabled maps must not pay for nine writes per frame.
	_season_shader_live = not disable_ground_season_shader and not indoor_scene
	_sync_season_shader()

	if _season_shader_live:
		for layer_name in ["TerrainArt", "GroundLayer", "DecorLayer"]:
			var layer := get_node_or_null(layer_name) as CanvasItem
			if layer != null:
				layer.material = _season_material
				if layer_name == "TerrainArt" and scene_id in ["stream_valley", "mirror_lake"]:
					layer.set_instance_shader_parameter("flowing_water", true)

		var ysort := get_node_or_null("YSortRoot")
		if ysort != null:
			for child in ysort.get_children():
				if child is CharacterBody2D:
					continue
				if "flower" in str(child.name).to_lower():
					continue
				if child.has_method("bind_season_material") and str(child.get("kind")) == "tree":
					child.call("bind_season_material", _season_material)
					continue
				var spr := child.get_node_or_null("Sprite2D") as CanvasItem
				var c_kind := str(child.get("kind"))
				if spr == null and (c_kind in ["boulder", "bramble"] or (c_kind == "forage" and str(child.get("variant")) == "apple_bush")):
					spr = child.get_node_or_null("MainSprite") as CanvasItem
				if spr != null:
					spr.material = _season_material
	var legacy_petals := get_node_or_null("PetalParticles") as GPUParticles2D
	if legacy_petals != null:
		legacy_petals.emitting = false
		legacy_petals.visible = false

	if not indoor_scene:
		_surfaces = preload("res://scripts/world/weather_surfaces.gd").new()
		_surfaces.name = "WeatherSurfaces"
		add_child(_surfaces)
		_surfaces.setup(self)
		_weather_fx = SeasonalWeatherFX.new()
		_weather_fx.name = "SeasonalWeatherFX"
		add_child(_weather_fx)

func _apply_camera_bounds() -> void:
	# A Camera2D cannot clamp an axis whose visible span is wider than its limit
	# rect: it centres the view instead and half the void shows on each side
	# (the 18x13 cottage room at zoom 4 shows 16 px of background past both
	# walls at 1280x720; on a 21:9 window the same room shows ~48 px per side).
	# Keep the authored zoom while the ground can contain the LIVE view and only
	# raise it as far as needed, so the limits can clamp at every corner.
	# The live canvas is the reference: stretch is canvas_items/expand, so a
	# wider-than-16:9 window makes the same world px span wider and would show
	# void unless the zoom follows it. Re-applied on viewport resize.
	if _player == null:
		return
	var cam := _player.get_node_or_null("Camera2D") as Camera2D
	if cam == null:
		return
	var map_size := Vector2(map_width_tiles * TILE_PIXELS, map_height_tiles * TILE_PIXELS)
	var view := Vector2(1280.0, 720.0)
	if is_inside_tree():
		var live := get_viewport().get_visible_rect().size
		if live.x > 0.0 and live.y > 0.0:
			view = live
	if map_size.x <= 0.0 or map_size.y <= 0.0 or view.x <= 0.0 or view.y <= 0.0:
		return
	if is_inside_tree() and not get_viewport().size_changed.is_connected(_on_viewport_size_changed):
		get_viewport().size_changed.connect(_on_viewport_size_changed)
	if _player.has_method("set_camera_limits"):
		_player.set_camera_limits(0, 0, int(map_size.x), int(map_size.y))
	var base_zoom := float(camera_zoom) if camera_zoom > 0.0 else cam.zoom.x
	var fit_zoom := maxf(view.x / map_size.x, view.y / map_size.y)
	var zoom := maxf(base_zoom, fit_zoom)
	if is_equal_approx(cam.zoom.x, zoom):
		return
	cam.zoom = Vector2(zoom, zoom)
	# Prompt/reticle sizing was computed from the authored zoom in the player's
	# own _ready; re-derive it from the zoom the camera actually runs now.
	if _player.has_method("_apply_camera_scale"):
		_player.call("_apply_camera_scale")


func _on_viewport_size_changed() -> void:
	if not is_inside_tree():
		return
	var before := _camera_zoom()
	_apply_camera_bounds()
	var after := _camera_zoom()
	if not is_equal_approx(before, after):
		# Name tags, chat bubbles and remote tool props counter-scale against
		# the camera, so they must follow a resize too.
		for pid in _remote_players.keys():
			var remote = _remote_players[pid]
			if is_instance_valid(remote) and remote.has_method("apply_zoom_scale"):
				remote.call("apply_zoom_scale", after)

func _camera_zoom() -> float:
	if _player == null:
		return 4.0
	var cam := _player.get_node_or_null("Camera2D") as Camera2D
	return cam.zoom.x if cam != null else 4.0


func _setup_world_grade() -> void:
	if indoor_scene or get_node_or_null("WorldGradeLayer") != null:
		return
	var grade_layer := CanvasLayer.new()
	grade_layer.name = "WorldGradeLayer"
	grade_layer.layer = 14
	add_child(grade_layer)
	var grade_rect := ColorRect.new()
	grade_rect.name = "GradeRect"
	grade_rect.color = Color.WHITE
	grade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_grade_material = ShaderMaterial.new()
	_grade_material.shader = WORLD_GRADE_SHADER
	grade_rect.material = _grade_material
	grade_layer.add_child(grade_rect)


func _get_warm_glow_texture() -> Texture2D:
	if _glow_tex != null:
		return _glow_tex
	var sz := 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var center := Vector2(31.5, 31.5)
	for y in range(sz):
		for x in range(sz):
			var d := center.distance_to(Vector2(float(x), float(y))) / 31.5
			if d >= 1.0:
				img.set_pixel(x, y, Color(1.0, 0.85, 0.55, 0.0))
			else:
				var falloff := pow(1.0 - d, 2.35)
				var core := pow(maxf(0.0, 1.0 - d * 1.6), 2.0) * 0.35
				img.set_pixel(x, y, Color(1.0, clampf(0.82 + core, 0.0, 1.0), clampf(0.50 + core, 0.0, 1.0), clampf(falloff, 0.0, 1.0)))
	_glow_tex = ImageTexture.create_from_image(img)
	return _glow_tex


func _add_warm_glow(world_pos: Vector2, radius_scale: float, base_color: Color, always_warm: bool = false) -> void:
	if _world_lights_root == null:
		return
	if _glow_mat == null:
		_glow_mat = CanvasItemMaterial.new()
		_glow_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_glow_mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	var sp := Sprite2D.new()
	sp.texture = _get_warm_glow_texture()
	sp.material = _glow_mat
	sp.position = world_pos
	sp.scale = Vector2(radius_scale, radius_scale * 0.88)
	sp.modulate = Color(base_color.r, base_color.g, base_color.b, 0.05)
	_world_lights_root.add_child(sp)
	_world_lights.append({
		"node": sp,
		"color": base_color,
		"always_warm": always_warm,
		"seed": float(_world_lights.size()) * 1.73,
	})


func _setup_world_lights() -> void:
	if indoor_scene or get_node_or_null("WorldLights") != null:
		return
	_world_lights_root = Node2D.new()
	_world_lights_root.name = "WorldLights"
	_world_lights_root.z_index = 18
	add_child(_world_lights_root)
	_world_lights.clear()
	if scene_id == "windmill_market":
		_add_warm_glow(Vector2(1104, 209), 0.48, Color("ffb864"))

	var decor := get_node_or_null("DecorLayer") as TileMapLayer
	if decor != null:
		for cell in decor.get_used_cells():
			var ac := decor.get_cell_atlas_coords(cell)
			var is_pastoral_lamp := (not disable_ground_season_shader and ac == Vector2i(6, 4))
			var is_city_lamp := (scene_id == "tiny_city" and ac == Vector2i(2, 7))
			if is_pastoral_lamp or is_city_lamp:
				var lpos := decor.to_global(decor.map_to_local(cell))
				_add_warm_glow(lpos, 1.35 if is_pastoral_lamp else 1.05, Color(1.0, 0.80, 0.40, 1.0), false)

	var ysort := get_node_or_null("YSortRoot")
	if ysort != null:
		for child in ysort.get_children():
			if not (child is Node2D):
				continue
			var n2d := child as Node2D
			var cname := str(child.name)
			if cname.begins_with("Cottage"):
				_add_warm_glow(n2d.position + Vector2(-16.0, -24.0), 0.92, Color(1.0, 0.78, 0.38, 1.0), false)
				_add_warm_glow(n2d.position + Vector2(16.0, -24.0), 0.92, Color(1.0, 0.78, 0.38, 1.0), false)
				_add_warm_glow(n2d.position + Vector2(0.0, -10.0), 0.78, Color(1.0, 0.82, 0.46, 1.0), false)
			elif cname.begins_with("StationShelter"):
				_add_warm_glow(n2d.position + Vector2(-14.0, -18.0), 0.88, Color(1.0, 0.80, 0.42, 1.0), false)
				_add_warm_glow(n2d.position + Vector2(14.0, -18.0), 0.88, Color(1.0, 0.80, 0.42, 1.0), false)
			elif cname.begins_with("StoneLantern"):
				_add_warm_glow(n2d.position + Vector2(0.0, -13.0), 0.90, Color(1.0, 0.78, 0.38, 1.0), false)
			elif cname in ["WoodsCampfire", "HillCampfire", "Furnace"] or cname.begins_with("Campfire"):
				_add_warm_glow(n2d.position + Vector2(0.0, -6.0), 1.20, Color(1.0, 0.66, 0.28, 1.0), true)
			elif cname.begins_with("WoodPavilion"):
				_add_warm_glow(n2d.position + Vector2(0.0, -24.0), 1.05, Color(1.0, 0.80, 0.44, 1.0), false)
			elif cname.begins_with("Windmill"):
				_add_warm_glow(n2d.position + Vector2(0.0, -22.0), 0.95, Color(1.0, 0.78, 0.40, 1.0), false)
			elif cname.begins_with("Cabin") or cname.begins_with("Lodge") or cname.begins_with("Greenhouse"):
				_add_warm_glow(n2d.position + Vector2(0.0, -22.0), 1.05, Color(1.0, 0.80, 0.42, 1.0), false)

	_update_world_lights(GameState.clock_minutes)


func _get_evening_lamp_factor(minutes: int) -> float:
	if minutes < 1020:
		return 0.0
	if minutes < 1140:
		return clampf(float(minutes - 1020) / 120.0, 0.0, 1.0)
	return 1.0


func _update_world_lights(minutes: int) -> void:
	if _world_lights.is_empty():
		return
	var lamp_k := _get_evening_lamp_factor(minutes)
	var i := 0
	while i < _world_lights.size():
		var entry: Dictionary = _world_lights[i]
		var raw: Variant = entry.get("node")
		# `row["node"] as Sprite2D` raises "Trying to cast a freed object" every
		# frame once a glow sprite is gone (the old guard ran after the cast), so
		# validate the Variant first and drop the dead entry.
		if not is_instance_valid(raw):
			_world_lights.remove_at(i)
			continue
		var sp: Sprite2D = raw
		var base_col: Color = entry["color"]
		var is_fire := bool(entry["always_warm"])
		var seed_v := float(entry["seed"])
		var pulse := sin(_anim_time * (5.2 if is_fire else 2.8) + seed_v) * (0.045 if is_fire else 0.025)
		var day_alpha := 0.20 if is_fire else 0.045
		var night_alpha := 0.48 if is_fire else 0.42
		var alpha := clampf(lerpf(day_alpha, night_alpha, lamp_k) + pulse * maxf(0.25, lamp_k), 0.0, 0.62)
		sp.modulate = Color(base_col.r, base_col.g, base_col.b, alpha)
		i += 1


func _add_actor_shadows() -> void:
	var ysort := get_node_or_null("YSortRoot")
	if ysort == null:
		return
	for child in ysort.get_children():
		if not (child is CharacterBody2D) or str(child.name) == "Player":
			continue
		if child.get_node_or_null("Shadow") != null:
			continue
		var shadow := SoftShadow.new()
		shadow.name = "Shadow"
		shadow.position = Vector2(0, 1)
		shadow.radius = Vector2(7, 2.8)
		child.add_child(shadow)


func _apply_overhead_label_scale() -> void:
	var ysort := get_node_or_null("YSortRoot")
	if ysort == null:
		return
	var inv_zoom := 1.0 / maxf(0.01, _camera_zoom())
	for child in ysort.get_children():
		var label := child.get_node_or_null("MarkerLabel") as Label
		if label != null:
			label.scale = Vector2(inv_zoom, inv_zoom)


func _get_weather_shader_targets(weather_id: String) -> Vector2:
	match weather_id:
		"overcast":
			return Vector2(0.08, 0.36)
		"rainy":
			return Vector2(0.58, 0.55)
		"thunderstorm":
			return Vector2(0.88, 0.78)
		"light_snow":
			return Vector2(0.0, 0.18)
		"heavy_snow":
			return Vector2(0.0, 0.34)
		_:
			return Vector2(0.0, 0.0)


func _on_story_facility_state_changed() -> void:
	_refresh_visitors()
	_apply_station_story_visuals()


func _ensure_story_sprite(parent: Node, node_name: String, pos: Vector2, tex_path: String, show_it: bool, z_ord: int = 0) -> Sprite2D:
	var sp := parent.get_node_or_null(node_name) as Sprite2D
	if not show_it:
		if sp != null:
			sp.visible = false
			var tr_hide := sp.get_node_or_null("InteractTrigger") as Area2D
			if tr_hide != null:
				tr_hide.monitoring = false
				tr_hide.monitorable = false
		return sp
	if sp == null:
		sp = Sprite2D.new()
		sp.name = node_name
		sp.position = pos
		sp.z_index = z_ord
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		parent.add_child(sp)
	if ResourceLoader.exists(tex_path):
		sp.texture = load(tex_path) as Texture2D
	sp.position = pos
	sp.visible = true
	var tr_show := sp.get_node_or_null("InteractTrigger") as Area2D
	if tr_show != null:
		tr_show.monitoring = true
		tr_show.monitorable = true
	return sp


func _ensure_story_trigger(host: Node2D, story_id: String, prompt_label: String, radius: float = 24.0) -> void:
	if host == null:
		return
	var tr := host.get_node_or_null("InteractTrigger") as Area2D
	if tr == null:
		var TriggerScript := preload("res://scripts/entities/story_facility_trigger.gd")
		tr = Area2D.new()
		tr.name = "InteractTrigger"
		tr.set_script(TriggerScript)
		tr.collision_layer = 4
		tr.collision_mask = 0
		var col := CollisionShape2D.new()
		var circ := CircleShape2D.new()
		circ.radius = radius
		col.shape = circ
		tr.add_child(col)
		host.add_child(tr)
	tr.set("story_id", story_id)
	tr.set("prompt_label", prompt_label)


func _apply_station_story_visuals() -> void:
	const SP_DIR := "res://assets/sprites/props/story/"
	var ysort := get_node_or_null("YSortRoot")
	if ysort == null:
		return
	if scene_id == "stream_valley":
		var trial_bed := str(GameState.public_facilities.get("florist_trial_bed", ""))
		var bed_tex := SP_DIR + ("florist_bed_blue_bell.png" if trial_bed == "blue_bell" else "florist_bed_sunset_daisy.png")
		_ensure_story_sprite(ysort, "FloristTrialBed", Vector2(624, 486), bed_tex, not trial_bed.is_empty())
		var fish_board := str(GameState.public_facilities.get("river_fish_board", ""))
		_ensure_story_sprite(ysort, "RiverFishBoard", Vector2(549, 527), SP_DIR + "river_fish_board.png", not fish_board.is_empty())
		return
	if scene_id in ["whispering_woods", "windmill_market"]:
		var site := "quiet_edge" if scene_id == "whispering_woods" else "market_corner"
		var stall_pos := Vector2(502, 467) if site == "quiet_edge" else Vector2(522, 561)
		_ensure_story_sprite(ysort, "GuluMushroomStall", stall_pos, SP_DIR + "gulu_mushroom_stall.png", GameState.mushroom_site() == site)
	if scene_id == "whispering_woods":
		var mine_signs := str(GameState.public_facilities.get("mine_safety_signs", ""))
		var sign_tex := SP_DIR + ("mine_safety_signs_arrow.png" if mine_signs == "big_arrow" else "mine_safety_signs_neat.png")
		_ensure_story_sprite(ysort, "MineSafetySigns", Vector2(570, 436), sign_tex, not mine_signs.is_empty())
		return
	if scene_id == "tiny_ski":
		var ski_rest := str(GameState.public_facilities.get("ski_beginner_slope", ""))
		var ski_tex := SP_DIR + ("ski_gentle_flags.png" if ski_rest == "gentle_flags" else "ski_soup_hut.png")
		_ensure_story_sprite(ysort, "SkiBeginnerSlopeRest", Vector2(533, 427), ski_tex, not ski_rest.is_empty())
		return
	if scene_id == "windmill_market":
		var hammer_ok := not str(GameState.public_facilities.get("aduan_repaired_hammer", "")).is_empty()
		_ensure_story_sprite(ysort, "AduanHammerDisplay", Vector2(667, 475), SP_DIR + "aduan_hammer_display.png", hammer_ok)
		var showcase_ok := (not str(GameState.public_facilities.get("autumn_harvest_showcase", "")).is_empty()) or bool(GameState.public_facilities.get("chapter3_autumn_completed", false))
		_ensure_story_sprite(ysort, "MarketProducerSign", Vector2(749, 511), SP_DIR + "market_producer_sign.png", showcase_ok)
		return
	if scene_id == "starlight_hill":
		var hill_bench := ysort.get_node_or_null("HillBench") as Node2D
		var base_pos := hill_bench.position if hill_bench != null else Vector2(867.2, 419.2)
		var m2 := bool(GameState.get_flag("wenjing_m2_done", false))
		var m3 := bool(GameState.get_flag("wenjing_m3_done", false))
		var m4 := bool(GameState.get_flag("wenjing_m4_done", false)) or bool(GameState.public_facilities.get("wenjing_starlight_keepsake", false))
		_ensure_story_sprite(ysort, "WenjingWildflowerPatch", base_pos + Vector2(-34, 14), SP_DIR + "wenjing_wildflower_patch.png", m2 or m3 or m4)
		_ensure_story_sprite(ysort, "WenjingStarlightLantern", base_pos + Vector2(36, 4), SP_DIR + "wenjing_starlight_lantern.png", m3 or m4, 1)
		var plaque := _ensure_story_sprite(ysort, "WenjingMemoryPlaque", base_pos + Vector2(0, 22), SP_DIR + "wenjing_memory_plaque.png", m4, 1)
		if plaque != null and m4:
			_ensure_story_trigger(plaque, "facility_wenjing_epilogue", "星光纪念木牌 · 翻开那一页", 22.0)
		return
	if scene_id != "station_path":
		return
	# S01: Old station sign tilts until fixed with Zhou Bo.
	var sign_node := ysort.get_node_or_null("StationSign") as Node2D
	if sign_node != null:
		var sign_fixed := bool(GameState.public_facilities.get("station_sign_fixed", false)) or GameState.is_story_event_completed("spring_s01_arrival")
		sign_node.rotation_degrees = 0.0 if sign_fixed else -9.0
	# S03: StationParkBench_1 shows crooked / wood_repair / mei_bench pixel sprite (no collision change!).
	var bench := ysort.get_node_or_null("StationParkBench_1") as Node2D
	if bench != null:
		var style := str(GameState.public_facilities.get("station_bench_style", ""))
		bench.rotation_degrees = 0.0 if not style.is_empty() else -6.5
		var patch_tex := SP_DIR + ("bench_wood_patch.png" if style in ["wood_repair", "both"] else "bench_mei_cushion.png")
		_ensure_story_sprite(bench, "StoryBenchPatch", Vector2(0, -6), patch_tex, not style.is_empty(), 1)
		_ensure_story_sprite(bench, "SharedCushion", Vector2(6, -9), SP_DIR + "bench_mei_cushion.png", style == "both", 2)
	# S04/S06/S08: Communal meal table sprite beside shelter (non-blocking interactive trigger).
	var shelter := ysort.get_node_or_null("StationShelter") as Node2D
	if shelter != null:
		var stage := int(GameState.public_facilities.get("communal_table_stage", 0))
		var tbl_tex := SP_DIR + ("communal_table_stage2.png" if stage >= 2 else "communal_table_stage1.png")
		var tbl := _ensure_story_sprite(ysort, "StationCommunalTable", shelter.position + Vector2(99, 21), tbl_tex, stage > 0)
		if tbl != null and stage > 0:
			_ensure_story_trigger(tbl, "facility_communal_table", "屋檐长桌 · 聚餐/茶角/换种", 17.0)
			# S08 fixture badge: tea_corner vs seed_swap
			var fixture := str(GameState.public_facilities.get("communal_table_fixture", ""))
			var f_tex := SP_DIR + ("table_tea_corner.png" if fixture in ["tea_corner", "both"] else "table_seed_swap.png")
			_ensure_story_sprite(tbl, "FixtureBadge", Vector2(14, -10), f_tex, not fixture.is_empty(), 2)
			_ensure_story_sprite(tbl, "SeedDrawer", Vector2(-10, 1), SP_DIR + "table_seed_swap.png", fixture == "both", 2)
			# Mei's borrowable guest chair sprite
			var mei_chair := bool(GameState.public_facilities.get("mei_guest_chair", false))
			_ensure_story_sprite(tbl, "MeiGuestChair", Vector2(-30, 0), SP_DIR + "mei_guest_chair.png", mei_chair, 1)
	# S08: Restored hall porch sprite (non-blocking)
	var porch_ok := bool(GameState.public_facilities.get("hall_porch_repaired", false))
	_ensure_story_sprite(ysort, "HallPorchRestored", CC_ANCHOR + Vector2(0, 32), SP_DIR + "hall_porch_restored.png", porch_ok)
	# Shen Mo shared album easel (non-blocking interactive trigger)
	var album_ok := bool(GameState.public_facilities.get("hall_shared_album", false))
	var album := _ensure_story_sprite(ysort, "HallSharedAlbum", CC_ANCHOR + Vector2(46, 18), SP_DIR + "hall_shared_album.png", album_ok)
	if album != null and album_ok:
		_ensure_story_trigger(album, "facility_shared_album", "翻阅共同画册与手账", 22.0)
	# Chapter 2 — Summer rain shelter, drainage channel & temporary measures (non-blocking)
	var s_first := str(GameState.public_facilities.get("summer_first_repair", ""))
	var s_both := bool(GameState.public_facilities.get("summer_both_repaired", false))
	if shelter != null:
		var show_shelter := s_both or not s_first.is_empty()
		var shelter_tex := SP_DIR + ("summer_eaves_repaired.png" if (s_both or s_first == "eaves_first") else "summer_temp_awning.png")
		_ensure_story_sprite(ysort, "SummerRainShelter", shelter.position + Vector2(-88, 29), shelter_tex, show_shelter)
		var drain_tex := SP_DIR + ("summer_drainage_stone.png" if (s_both or s_first == "drainage_first") else "summer_plank_walkway.png")
		_ensure_story_sprite(ysort, "SummerDrainageChannel", shelter.position + Vector2(-96, 50), drain_tex, show_shelter)
		# Chapter 3 — A-Su pickup cubbies beside shelter (non-blocking interactive trigger)
		var cubbies_ok := not str(GameState.public_facilities.get("station_pickup_cubbies", "")).is_empty()
		var cubbies := _ensure_story_sprite(ysort, "StationPickupCubbies", shelter.position + Vector2(-40, 17), SP_DIR + "station_pickup_cubbies.png", cubbies_ok)
		if cubbies != null and cubbies_ok:
			_ensure_story_trigger(cubbies, "facility_pickup_cubbies", "代收格 · 持续订单", 13.0)
		# Chapter 4 — Zhou Bo's duty sign flipped to rest side & Trial train banner
		var duty_rest_ok := bool(GameState.public_facilities.get("zhoubo_duty_sign_rest", false))
		var duty_sign := _ensure_story_sprite(ysort, "ZhouboDutySignRest", shelter.position + Vector2(74, 1), SP_DIR + "zhoubo_duty_sign_rest.png", duty_rest_ok)
		if duty_sign != null and duty_rest_ok:
			_ensure_story_trigger(duty_sign, "facility_duty_sign", "站台值班牌 · 轮值", 12.0)
		var train_ok := bool(GameState.public_facilities.get("trial_train_running", false)) or bool(GameState.public_facilities.get("year_epilogue_photo", false))
		_ensure_story_sprite(ysort, "TrialTrainBanner", shelter.position + Vector2(0, -42), SP_DIR + "trial_train_banner.png", train_ok, 2)


func _on_season_changed(new_season: String) -> void:
	_target_season_weights = GameState.get_season_weights(new_season)


func _try_heart_event() -> void:
	# Same arrival timing as _start_intro: the deferred call lands during the
	# fade-in, so a heart event waiting for this map used to be skipped for the
	# whole visit (until the player left and came back).
	while SceneManager.is_transitioning:
		if not is_inside_tree():
			return
		await get_tree().process_frame
	if not is_inside_tree() or DialogueManager.is_active:
		return
	if is_instance_valid(self) and not is_inside_tree():
		return
	# Act 1 Hall Awakening: fires once when player arrives at station_path after claiming mail_hall_key.
	if scene_id == "station_path" and bool(GameState.get_flag("act1_hall_unlocked", false)) and not bool(GameState.get_flag("act1_awakening_seen", false)):
		DialogueManager.start_story("story_act1_hall_awakening")
		return
	var event_id := GameState.try_heart_events(scene_id)
	if event_id.is_empty():
		return
	# try_heart_events records the event at trigger time; if the player aborts with
	# Esc the choice never pays out, so drop the record and let it be offered again.
	DialogueManager.dialogue_finished.connect(_on_heart_story_finished.bind(event_id), CONNECT_ONE_SHOT)
	DialogueManager.start_story(event_id)


func _on_heart_story_finished(_story_id: String, event_id: String) -> void:
	if bool(GameState.get_flag(event_id + "_seen", false)):
		return
	GameState.heart_events_seen.erase(event_id)


func _spawn_placed_machines() -> void:
	var ysort := get_node_or_null("YSortRoot")
	if ysort == null:
		return
	for raw in GameState.placed_machines:
		var record: Dictionary = raw
		if str(record.get("scene_id", "")) != scene_id:
			continue
		var node := MACHINE_SCENE.instantiate()
		node.name = "Machine_" + str(record.get("uid", "x"))
		node.set("uid", str(record.get("uid", "")))
		node.position = Vector2(float(record.get("x", 0.0)), float(record.get("y", 0.0)))
		ysort.add_child(node)


func _spawn_tilled_plots() -> void:
	var ysort := get_node_or_null("YSortRoot")
	if ysort == null:
		return
	for raw_pid in GameState.tilled_plots.keys():
		var pid := str(raw_pid)
		var entry: Variant = GameState.tilled_plots[raw_pid]
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var rec := entry as Dictionary
		if str(rec.get("scene_id", "")) != scene_id:
			continue
		if ysort.get_node_or_null("FreePlot_" + pid) != null:
			continue
		var plot := FARM_PLOT_SCENE.instantiate()
		plot.name = "FreePlot_" + pid
		plot.set("plot_id", pid)
		plot.set("crop_id", "")
		plot.position = Vector2(float(rec.get("x", 0.0)), float(rec.get("y", 0.0)))
		ysort.add_child(plot)


func can_till_world_pos(world_pos: Vector2) -> Dictionary:
	if not (scene_id in ["cottage_yard", "windmill_market"]):
		return {"ok": false, "reason": ""}
	var sp := GameState.snap_farm_pos(world_pos)
	var px_w := float(map_width_tiles * TILE_PIXELS)
	var px_h := float(map_height_tiles * TILE_PIXELS)
	if sp.x < 32.0 or sp.y < 32.0 or sp.x > px_w - 32.0 or sp.y > px_h - 32.0:
		return {"ok": false, "reason": "这里太靠近地图边缘了"}
	if GameState.on_village_road(scene_id, sp):
		return {"ok": false, "reason": "请留出公共村道"}
	var ground := get_node_or_null("GroundLayer") as TileMapLayer
	if ground != null:
		var cell := ground.local_to_map(ground.to_local(sp))
		var c := ground.get_cell_atlas_coords(cell)
		if c.y == 2 or c.y == 3:
			return {"ok": false, "reason": "这里不能开垦"}
		if c in [Vector2i(6, 0), Vector2i(7, 0), Vector2i(6, 1), Vector2i(3, 8), Vector2i(4, 8), Vector2i(5, 8), Vector2i(6, 8), Vector2i(7, 8)]:
			return {"ok": false, "reason": "石板地面无法开垦"}
	var decor := get_node_or_null("DecorLayer") as TileMapLayer
	if decor != null:
		var dcell := decor.local_to_map(decor.to_local(sp))
		var dc := decor.get_cell_atlas_coords(dcell)
		if dc != Vector2i(-1, -1) and dc.y in [3, 4, 5, 8] and not (dc in [Vector2i(0, 4), Vector2i(1, 4), Vector2i(2, 4)]):
			return {"ok": false, "reason": "这里有栅栏或装饰物"}
	var query := PhysicsPointQueryParameters2D.new()
	query.position = sp
	query.collision_mask = 1
	query.collide_with_areas = false
	var hits := get_world_2d().direct_space_state.intersect_point(query, 1)
	if not hits.is_empty():
		return {"ok": false, "reason": "这里被挡住了"}
	for raw_plot in get_tree().get_nodes_in_group("farm_plots"):
		if raw_plot is Node2D and (raw_plot as Node2D).global_position.distance_to(sp) < 24.0:
			return {"ok": false, "reason": ""}
	for raw_m in GameState.placed_machines:
		var m := raw_m as Dictionary
		if str(m.get("scene_id", "")) == scene_id and sp.distance_to(Vector2(float(m.get("x", 0.0)), float(m.get("y", 0.0)))) < 20.0:
			return {"ok": false, "reason": "这里有设备"}
	return {"ok": true, "pos": sp, "plot_id": GameState.make_free_plot_id(scene_id, sp)}


func try_till_at(world_pos: Vector2, _player_node: Node2D) -> bool:
	var check := can_till_world_pos(world_pos)
	if not bool(check.get("ok", false)):
		return false
	var cost := GameState.get_tool_energy_cost("shovel")
	if not GameState.can_spend_energy(cost):
		GameState.toast_requested.emit("体力不足，按 [X] 吃点东西再开垦吧")
		return false
	var sp: Vector2 = check["pos"]
	var pid := GameState.till_ground(scene_id, sp)
	if pid.is_empty():
		return false
	GameState.spend_energy(cost)
	GameState.add_skill_xp("farming", 1)
	var ysort := get_node_or_null("YSortRoot")
	if ysort != null:
		var plot := FARM_PLOT_SCENE.instantiate()
		plot.name = "FreePlot_" + pid
		plot.set("plot_id", pid)
		plot.set("crop_id", "")
		plot.position = sp
		ysort.add_child(plot)
		ToolVfxHelper.spawn_floating_text(ysort, sp + Vector2(0, -10), "开垦新田", Color(0.95, 0.88, 0.56, 1.0), 11)
	AudioManager.play_sfx("hoe_dig", 0.94, 1.08, -2.0)
	return true


func is_near_water_source(world_pos: Vector2) -> bool:
	var ground := get_node_or_null("GroundLayer") as TileMapLayer
	if ground != null:
		var base_cell := ground.local_to_map(ground.to_local(world_pos))
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				if ground.get_cell_atlas_coords(base_cell + Vector2i(dx, dy)).y == 2:
					return true
	var ysort := get_node_or_null("YSortRoot")
	if ysort != null:
		for child in ysort.get_children():
			if not (child is Node2D):
				continue
			if (child as Node2D).global_position.distance_to(world_pos) > 38.0:
				continue
			var k := str(child.get("kind")) if child.get("kind") != null else ""
			var fsid := str(child.get("facility_story_id")) if child.get("facility_story_id") != null else ""
			if k == "fish_spot" or fsid in ["facility_well", "facility_trough"]:
				return true
	return false



func _setup_multiplayer_world() -> void:
	if not NetworkManager.is_client():
		return
	var ysort := get_node_or_null("YSortRoot")
	if ysort != null:
		_remote_players_root = Node2D.new()
		_remote_players_root.name = "RemotePlayers"
		_remote_players_root.y_sort_enabled = true
		ysort.add_child(_remote_players_root)
	if not NetworkManager.remote_peer_joined.is_connected(_on_remote_peer_joined):
		NetworkManager.remote_peer_joined.connect(_on_remote_peer_joined)
	if not NetworkManager.remote_peer_updated.is_connected(_on_remote_peer_updated):
		NetworkManager.remote_peer_updated.connect(_on_remote_peer_updated)
	if not NetworkManager.remote_peer_left.is_connected(_on_remote_peer_left):
		NetworkManager.remote_peer_left.connect(_on_remote_peer_left)
	if not NetworkManager.remote_peer_tool_swung.is_connected(_on_remote_peer_tool_swung):
		NetworkManager.remote_peer_tool_swung.connect(_on_remote_peer_tool_swung)
	if not NetworkManager.remote_peer_appearance_changed.is_connected(_on_remote_peer_appearance_changed):
		NetworkManager.remote_peer_appearance_changed.connect(_on_remote_peer_appearance_changed)
	if not NetworkManager.chat_message_received.is_connected(_on_mp_chat_received):
		NetworkManager.chat_message_received.connect(_on_mp_chat_received)
	if not NetworkManager.machine_added_synced.is_connected(_on_mp_machine_added):
		NetworkManager.machine_added_synced.connect(_on_mp_machine_added)
	if not NetworkManager.disconnected_from_server.is_connected(_on_mp_disconnected):
		NetworkManager.disconnected_from_server.connect(_on_mp_disconnected)

	# Spawn peers already known in this zone, then notify server of exact spawn pos.
	# The cache still belongs to the previous zone when a portal just moved us:
	# materialising those peer nodes here creates ghosts, because the server only
	# sends peer_left to the zone being left and the zone snapshot that replaces
	# the cache never emits it for peers of another zone. The snapshot requested
	# below is authoritative whenever the scene's zone does not match the cache.
	var floor_num := GameState.mine_floor if scene_id == "mine" else -1
	if NetworkManager.current_zone_key != NetworkManager.get_zone_key(scene_id, floor_num):
		NetworkManager.remote_peers_in_zone.clear()
	for pid in NetworkManager.remote_peers_in_zone.keys():
		_on_remote_peer_joined(int(pid), NetworkManager.remote_peers_in_zone[pid])
	var spawn_pos := _player.global_position if _player != null else Vector2(240.0, 190.0)
	NetworkManager.notify_zone_entered(scene_id, spawn_pos, floor_num)


func _exit_tree() -> void:
	if NetworkManager.remote_peer_joined.is_connected(_on_remote_peer_joined):
		NetworkManager.remote_peer_joined.disconnect(_on_remote_peer_joined)
	if NetworkManager.remote_peer_updated.is_connected(_on_remote_peer_updated):
		NetworkManager.remote_peer_updated.disconnect(_on_remote_peer_updated)
	if NetworkManager.remote_peer_left.is_connected(_on_remote_peer_left):
		NetworkManager.remote_peer_left.disconnect(_on_remote_peer_left)
	if NetworkManager.remote_peer_tool_swung.is_connected(_on_remote_peer_tool_swung):
		NetworkManager.remote_peer_tool_swung.disconnect(_on_remote_peer_tool_swung)
	if NetworkManager.remote_peer_appearance_changed.is_connected(_on_remote_peer_appearance_changed):
		NetworkManager.remote_peer_appearance_changed.disconnect(_on_remote_peer_appearance_changed)
	if NetworkManager.chat_message_received.is_connected(_on_mp_chat_received):
		NetworkManager.chat_message_received.disconnect(_on_mp_chat_received)
	if NetworkManager.machine_added_synced.is_connected(_on_mp_machine_added):
		NetworkManager.machine_added_synced.disconnect(_on_mp_machine_added)
	if NetworkManager.disconnected_from_server.is_connected(_on_mp_disconnected):
		NetworkManager.disconnected_from_server.disconnect(_on_mp_disconnected)


func _on_remote_peer_joined(peer_id: int, peer_state: Dictionary) -> void:
	if _remote_players_root == null or not is_instance_valid(_remote_players_root):
		return
	if _remote_players.has(peer_id) and is_instance_valid(_remote_players[peer_id]):
		var existing := _remote_players[peer_id] as Node2D
		if existing.has_method("setup"):
			existing.call("setup", peer_id, peer_state, _camera_zoom())
		return
	var rp := REMOTE_PLAYER_SCENE.instantiate() as Node2D
	rp.name = "RemotePeer_%d" % peer_id
	_remote_players_root.add_child(rp)
	if _surfaces:
		_surfaces.register_walker(rp)
	if rp.has_method("setup"):
		rp.call("setup", peer_id, peer_state, _camera_zoom())
	_remote_players[peer_id] = rp


func _on_remote_peer_updated(peer_id: int, state: Dictionary) -> void:
	if not _remote_players.has(peer_id):
		return
	var rp := _remote_players[peer_id] as Node2D
	if rp != null and is_instance_valid(rp) and rp.has_method("apply_network_state"):
		rp.call("apply_network_state", state, false)


func _on_remote_peer_left(peer_id: int) -> void:
	if not _remote_players.has(peer_id):
		return
	var rp := _remote_players[peer_id] as Node2D
	_remote_players.erase(peer_id)
	if rp != null and is_instance_valid(rp):
		rp.queue_free()


func _on_remote_peer_tool_swung(peer_id: int, tool_id: String, facing: Vector2) -> void:
	if not _remote_players.has(peer_id):
		return
	var rp := _remote_players[peer_id] as Node2D
	if rp != null and is_instance_valid(rp) and rp.has_method("play_tool_swing"):
		rp.call("play_tool_swing", tool_id, facing)


func _on_remote_peer_appearance_changed(peer_id: int, gender: String, outfit: String, hair: String) -> void:
	if not _remote_players.has(peer_id):
		return
	var rp := _remote_players[peer_id] as Node2D
	if rp != null and is_instance_valid(rp) and rp.has_method("apply_appearance"):
		rp.call("apply_appearance", gender, outfit, hair)


func _on_mp_chat_received(sender_peer_id: int, _sender_name: String, text: String, _zone_key: String) -> void:
	if _remote_players.has(sender_peer_id):
		var rp := _remote_players[sender_peer_id] as Node2D
		if rp != null and is_instance_valid(rp) and rp.has_method("show_chat_bubble"):
			rp.call("show_chat_bubble", text)


func _on_mp_machine_added(record: Dictionary) -> void:
	if str(record.get("scene_id", "")) != scene_id:
		return
	var ysort := get_node_or_null("YSortRoot")
	if ysort == null:
		return
	var node_name := "Machine_" + str(record.get("uid", "x"))
	if ysort.get_node_or_null(node_name) != null:
		return
	var node := MACHINE_SCENE.instantiate()
	node.name = node_name
	node.set("uid", str(record.get("uid", "")))
	node.position = Vector2(float(record.get("x", 0.0)), float(record.get("y", 0.0)))
	ysort.add_child(node)


func _on_mp_disconnected(reason: String) -> void:
	GameState.clear_open_modals()
	# clear_open_modals() unblocks input but leaves every overlay that owned a key
	# on screen, so for the 1.4 s before the title screen the player could walk,
	# fish or shop behind a panel that is no longer modal.
	_close_exit_overlays()
	var msg := reason if not reason.is_empty() else "已与服务器断开连接"
	GameState.toast_requested.emit(msg)
	# The title screen replaces this HUD, so without the pause the toast dies with
	# it and the player is dropped back with no explanation at all.
	NetworkManager.pending_lobby_notice = msg
	# Freeze the player for the exit window: touching a portal here starts a scene
	# change, and return_to_title() bails on an in-flight transition, leaving the
	# player in a serverless map with nothing but the toast.
	if _player != null and is_instance_valid(_player):
		_player.set("pause_open", true)
	if DisplayServer.get_name() != "headless":
		await get_tree().create_timer(1.4).timeout
		if is_inside_tree():
			SceneManager.return_to_title()


func _close_exit_overlays() -> void:
	# Every overlay we can be showing is a CanvasLayer child of this map (shops,
	# fishing minigame, elevator, pause menu, backpack, day summary).
	for child in get_children():
		if not (child is CanvasLayer) or child == _hud:
			continue
		if child.has_method("force_resolve"):
			child.call("force_resolve", false)
		elif child.has_method("close_menu"):
			child.call("close_menu")
		elif child.has_method("close_modal"):
			child.call("close_modal")
		elif child.has_method("_close"):
			child.call("_close")


func place_machine_near_player(item_id: String) -> bool:
	if not GameState.is_machine_item(item_id) or GameState.get_item_count(item_id) <= 0:
		return false
	if _player == null or not is_instance_valid(_player):
		return false
	var facing: Vector2 = _player.get("facing")
	if facing == Vector2.ZERO:
		facing = Vector2.DOWN
	var target_pos: Vector2 = _player.global_position + facing.normalized() * 20.0
	if GameState.on_village_road(scene_id, target_pos):
		GameState.toast_requested.emit("请留出公共村道")
		return false
	for raw in GameState.placed_machines:
		var record: Dictionary = raw
		if str(record.get("scene_id", "")) == scene_id and target_pos.distance_to(Vector2(float(record.get("x", 0.0)), float(record.get("y", 0.0)))) < 18.0:
			GameState.toast_requested.emit("这里已经有设备了，换个位置吧")
			return false
	var query := PhysicsPointQueryParameters2D.new()
	query.position = target_pos
	query.collision_mask = 1
	query.collide_with_areas = false
	var hits := get_world_2d().direct_space_state.intersect_point(query, 1)
	if not hits.is_empty():
		GameState.toast_requested.emit("这里被挡住了，面向空地再放置吧")
		return false
	if NetworkManager.is_client():
		NetworkManager.send_place_machine(item_id, scene_id, target_pos)
		return true
	var uid := GameState.place_machine(item_id, scene_id, target_pos)
	if uid.is_empty():
		return false
	GameState.consume_item(item_id, 1)
	var ysort := get_node_or_null("YSortRoot")
	if ysort != null:
		var node := MACHINE_SCENE.instantiate()
		node.name = "Machine_" + uid
		node.set("uid", uid)
		node.position = target_pos
		ysort.add_child(node)
	AudioManager.play_sfx("step_wood_stone", 0.9, 1.0)
	GameState.toast_requested.emit("已放置%s" % str(GameState.ITEM_NAMES.get(item_id, item_id)))
	return true


func _setup_day_night() -> void:
	if _night_tint != null and is_instance_valid(_night_tint):
		_apply_clock_tint(GameState.clock_minutes)
		return
	var existing := get_node_or_null("DayNightTint") as CanvasModulate
	if existing != null:
		# A second setup pass used to stack a second CanvasModulate on top of the
		# first, doubling the night darkening for the rest of the visit.
		_night_tint = existing
	else:
		_night_tint = CanvasModulate.new()
		_night_tint.name = "DayNightTint"
		add_child(_night_tint)
	_apply_clock_tint(GameState.clock_minutes)


func _tint_for_minutes(minutes: int) -> Color:
	var stops := [
		[360.0, Color(0.80, 0.82, 0.95)],
		[450.0, Color(0.96, 0.95, 0.97)],
		[510.0, Color(1.0, 0.98, 0.94)],
		[990.0, Color(1.0, 1.0, 1.0)],
		[1110.0, Color(1.0, 0.86, 0.70)],
		[1200.0, Color(0.78, 0.70, 0.84)],
		[1290.0, Color(0.62, 0.66, 0.88)],
		[1440.0, Color(0.52, 0.56, 0.80)],
		[1560.0, Color(0.46, 0.50, 0.74)],
	]
	var m := float(minutes)
	for i in range(stops.size() - 1):
		var a: Array = stops[i]
		var b: Array = stops[i + 1]
		if m >= float(a[0]) and m <= float(b[0]):
			var t := (m - float(a[0])) / maxf(1.0, float(b[0]) - float(a[0]))
			return (a[1] as Color).lerp(b[1] as Color, t)
	return stops[stops.size() - 1][1] as Color


func _apply_clock_tint(minutes: int) -> void:
	var tint := _tint_for_minutes(minutes)
	if indoor_scene:
		tint = tint.lerp(Color(1.0, 0.96, 0.9), 0.55)
	if _night_tint != null and is_instance_valid(_night_tint):
		_night_tint.color = tint
	_apply_grade_params(minutes)
	_update_world_lights(minutes)


func _apply_grade_params(minutes: int) -> void:
	if _grade_material == null or not is_instance_valid(_grade_material):
		return
	var day_warmth := clampf(1.0 - float(maxi(0, minutes - 990)) / 240.0, 0.15, 1.0) * (1.0 - _cloud_dim * 0.6)
	var dusk_f := 0.0
	if minutes >= 1000 and minutes <= 1220:
		dusk_f = 1.0 - absf(float(minutes - 1110)) / 110.0
	_grade_material.set_shader_parameter("daylight_warmth", day_warmth)
	_grade_material.set_shader_parameter("dusk_factor", clampf(dusk_f, 0.0, 1.0))
	_grade_cloud_applied = _cloud_dim

func _on_clock_changed(minutes: int) -> void:
	_refresh_visitors()
	_apply_clock_tint(minutes)


func _on_day_started(report: Dictionary) -> void:
	_setup_festival_banners()
	_refresh_visitors()
	_apply_station_story_visuals()
	_apply_clock_tint(GameState.clock_minutes)
	if DisplayServer.get_name() == "headless":
		return
	if not NetworkManager.is_multiplayer() and _player != null and is_instance_valid(_player):
		SaveManager.save_game(_player.global_position)
	if _day_summary != null and is_instance_valid(_day_summary):
		return
	_day_summary = DAY_SUMMARY_SCENE.instantiate() as CanvasLayer
	add_child(_day_summary)
	if _day_summary.has_method("show_report"):
		_day_summary.call("show_report", report, GameState.get_date_text(), GameState.get_weekday_name())
	if _day_summary.has_signal("closed"):
		var passed_out_here := bool(report.get("pass_out", false))
		_day_summary.connect("closed", func() -> void:
			_day_summary = null
			if passed_out_here and not NetworkManager.is_multiplayer() and scene_id != "cottage_interior":
				SceneManager.transition_to("cottage_interior", "FromYard")
		)


func _on_weather_changed(new_weather: String) -> void:
	_refresh_visitors()
	var w_params := _get_weather_shader_targets(new_weather)
	_target_wetness = w_params.x
	_target_cloud_dim = w_params.y
	_target_snow_frost = GameState.get_snow_weather_intensity(new_weather)


func _sync_season_shader() -> void:
	if _season_material == null or not _season_shader_live:
		return
	var day_sun := 1.0
	var m := GameState.clock_minutes
	if m >= 1050:
		day_sun = clampf(1.0 - float(m - 1050) / 180.0, 0.10, 1.0)
	elif m < 450:
		day_sun = clampf(0.45 + float(m - 360) / 160.0, 0.45, 1.0)
	var sun_dapple_val := clampf(day_sun * (1.0 - _wetness * 0.85 - _cloud_dim * 0.55 - _snow_frost * 0.50), 0.05, 1.0)
	_season_material.set_shader_parameter("anim_time", _anim_time)
	# Eight of the nine uniforms are identical on any frame where no season/weather
	# value moved; re-writing them re-dirtied the material (and re-uploaded its
	# parameters for every canvas sharing it) for nothing.
	if (
		absf(_season_applied_weights.x - _season_weights.x) < 0.001
		and absf(_season_applied_weights.y - _season_weights.y) < 0.001
		and absf(_season_applied_weights.z - _season_weights.z) < 0.001
		and absf(_season_applied_weights.w - _season_weights.w) < 0.001
		and absf(_season_applied_wet - _wetness) < 0.001
		and absf(_season_applied_cloud - _cloud_dim) < 0.001
		and absf(_season_applied_snow - _snow_frost) < 0.001
		and absf(_season_applied_dapple - sun_dapple_val) < 0.001
	):
		return
	_season_applied_weights = _season_weights
	_season_applied_wet = _wetness
	_season_applied_cloud = _cloud_dim
	_season_applied_snow = _snow_frost
	_season_applied_dapple = sun_dapple_val
	_season_material.set_shader_parameter("w_spring", _season_weights.x)
	_season_material.set_shader_parameter("w_summer", _season_weights.y)
	_season_material.set_shader_parameter("w_autumn", _season_weights.z)
	_season_material.set_shader_parameter("w_winter", _season_weights.w)
	_season_material.set_shader_parameter("wetness", _wetness)
	_season_material.set_shader_parameter("cloud_dim", _cloud_dim)
	_season_material.set_shader_parameter("snow_frost", _snow_frost)
	_season_material.set_shader_parameter("sun_dapple", sun_dapple_val)

func set_season_immediate(season_id: String) -> void:
	GameState.set_season(season_id, false)
	_season_weights = GameState.get_season_weights(season_id)
	_target_season_weights = _season_weights
	_sync_season_shader()
	if _weather_fx != null and _weather_fx.has_method("set_immediate_season"):
		_weather_fx.set_immediate_season(season_id)


func set_weather_immediate(weather_id: String) -> void:
	GameState.set_weather(weather_id, false)
	if _surfaces != null:
		_surfaces.update_weather(GameState.current_weather,0,true)
	var w_params := _get_weather_shader_targets(GameState.current_weather)
	_wetness = w_params.x
	_target_wetness = w_params.x
	_cloud_dim = w_params.y
	_target_cloud_dim = w_params.y
	_snow_frost = GameState.get_snow_weather_intensity(GameState.current_weather)
	_target_snow_frost = _snow_frost
	_sync_season_shader()
	if _weather_fx != null and _weather_fx.has_method("set_immediate_weather"):
		_weather_fx.set_immediate_weather(GameState.current_weather)
	AudioManager.set_scene_audio(scene_id)
func _setup_decor_collisions() -> void:
	if indoor_scene:
		return
	var decor := get_node_or_null("DecorLayer") as TileMapLayer
	if decor == null or decor.tile_set == null:
		return
	if not decor.tile_set.resource_path.ends_with("pastoral_tileset.tres"):
		return
	var clear_pts: Array[Dictionary] = []
	var portals := get_node_or_null("Portals")
	if portals != null:
		for ch in portals.get_children():
			if ch is Node2D:
				clear_pts.append({"pos": (ch as Node2D).global_position, "rad": 20.0})
	var spawns := get_node_or_null("Spawns")
	if spawns != null:
		for ch in spawns.get_children():
			if ch is Node2D:
				clear_pts.append({"pos": (ch as Node2D).global_position, "rad": 16.0})
	var sh_h := RectangleShape2D.new()
	sh_h.size = Vector2(16.0, 8.0)
	var sh_v := RectangleShape2D.new()
	sh_v.size = Vector2(8.0, 16.0)
	var sh_wall := RectangleShape2D.new()
	sh_wall.size = Vector2(16.0, 12.0)
	var sh_bush := RectangleShape2D.new()
	sh_bush.size = Vector2(12.0, 10.0)
	var sh_post := RectangleShape2D.new()
	sh_post.size = Vector2(8.0, 8.0)
	var body := StaticBody2D.new()
	body.name = "DecorFenceColliders"
	body.collision_layer = 1
	body.collision_mask = 0
	var added := 0
	for cell in decor.get_used_cells():
		var ac := decor.get_cell_atlas_coords(cell)
		var shape: RectangleShape2D = null
		var off := Vector2.ZERO
		if ac in [Vector2i(1, 3), Vector2i(2, 3), Vector2i(4, 3), Vector2i(0, 5), Vector2i(1, 5), Vector2i(5, 5), Vector2i(1, 8), Vector2i(2, 8)]:
			shape = sh_h
			off = Vector2(0.0, 2.0)
		elif ac in [Vector2i(3, 3), Vector2i(5, 3), Vector2i(2, 5), Vector2i(0, 8)]:
			shape = sh_v
		elif ac in [Vector2i(6, 3), Vector2i(6, 5)]:
			shape = sh_wall
			off = Vector2(0.0, 1.0)
		elif ac in [Vector2i(7, 3), Vector2i(7, 5), Vector2i(3, 4)]:
			shape = sh_bush
			off = Vector2(0.0, 2.0)
		elif ac in [Vector2i(5, 4), Vector2i(3, 5)]:
			shape = sh_post
			off = Vector2(0.0, 2.0)
		else:
			continue
		var wpos := decor.to_global(decor.map_to_local(cell)) + off
		var blocked := false
		for cp in clear_pts:
			if wpos.distance_to(cp["pos"] as Vector2) < float(cp["rad"]):
				blocked = true
				break
		if blocked:
			continue
		var cs := CollisionShape2D.new()
		cs.shape = shape
		cs.position = wpos
		body.add_child(cs)
		added += 1
	if added > 0:
		add_child(body)
	else:
		body.free()


func _unstuck_player_if_embedded() -> void:
	if _player == null or not is_instance_valid(_player) or not is_inside_tree():
		return
	var world := get_world_2d()
	if world == null:
		return
	var space := world.direct_space_state
	if space == null:
		return
	var inner := RectangleShape2D.new()
	inner.size = Vector2(8.0, 4.0)
	var q := PhysicsShapeQueryParameters2D.new()
	q.shape = inner
	q.collision_mask = 1
	q.collide_with_areas = false
	q.collide_with_bodies = true
	q.transform = Transform2D(0.0, _player.global_position + Vector2(0.0, 1.0))
	if space.intersect_shape(q, 1).is_empty():
		return
	var full := RectangleShape2D.new()
	full.size = Vector2(10.0, 6.0)
	q.shape = full
	var px_w := float(map_width_tiles * TILE_PIXELS)
	var px_h := float(map_height_tiles * TILE_PIXELS)
	var origin := _player.global_position
	var found := false
	for r in [6.0, 12.0, 18.0, 24.0, 32.0, 44.0, 56.0]:
		for i in range(16):
			var ang := TAU * float(i) / 16.0
			var cand := origin + Vector2(cos(ang), sin(ang)) * float(r)
			if cand.x < 16.0 or cand.y < 16.0 or cand.x > px_w - 16.0 or cand.y > px_h - 16.0:
				continue
			q.transform = Transform2D(0.0, cand + Vector2(0.0, 1.0))
			if space.intersect_shape(q, 1).is_empty():
				_player.global_position = cand
				found = true
				break
		if found:
			break
	if not found:
		var def_sp := get_node_or_null("Spawns/DefaultSpawn") as Node2D
		if def_sp != null:
			_player.global_position = def_sp.global_position
	var cam := _player.get_node_or_null("Camera2D") as Camera2D
	if cam != null:
		cam.reset_smoothing()


func _install_secret_places() -> void:
	if _player == null:
		return
	var places = preload("res://scripts/world/secret_places.gd")
	for i in places.STOPS:
		var row: Array = places.ROOMS[i]
		if row[0] != scene_id:
			continue
		var door := preload("res://scripts/entities/secret_door.gd").new()
		door.name = "SecretDoor%d" % i
		door.index = i
		door.position = Vector2(row[1],row[2])
		$YSortRoot.add_child(door)
	var star := preload("res://scripts/entities/travel_star.gd").new()
	_player.add_child(star)


func _place_player() -> void:
	if _player == null:
		return
	if GameState.use_saved_pos:
		var saved := GameState.pending_saved_pos
		var bounds := Rect2(0, 0, map_width_tiles * TILE_PIXELS, map_height_tiles * TILE_PIXELS)
		if not saved.is_finite() or not bounds.grow(-5).has_point(saved):
			saved = $Spawns/DefaultSpawn.global_position
		for portal in $Portals.get_children():
			if portal is Area2D and portal.get("portal_size") is Vector2:
				var size: Vector2 = portal.portal_size
				if Rect2(portal.position - size / 2, size).grow(5).has_point(saved):
					saved = portal.position + portal.position.direction_to(bounds.get_center()) * (size.length() + 12)
		_player.global_position = saved
		GameState.use_saved_pos = false
	else:
		var spawns := get_node_or_null("Spawns")
		if spawns != null:
			var target := spawns.get_node_or_null(GameState.pending_spawn_name) as Node2D
			if target == null:
				target = spawns.get_node_or_null("DefaultSpawn") as Node2D
			if target != null:
				_player.global_position = target.global_position
	var cam := _player.get_node_or_null("Camera2D") as Camera2D
	if cam != null:
		cam.reset_smoothing()

func _on_bench_moment_triggered() -> void:
	if bool(GameState.get_flag("sunset_bench_seen", false)):
		AudioManager.play_sfx("dialogue_open", 0.9, 0.95)
	# Extra flourish handled by camera & SeasonalWeatherFX
	if _player != null:
		var cam := _player.get_node_or_null("Camera2D") as Camera2D
		if cam != null:
			var tw := create_tween()
			tw.tween_property(cam, "offset", Vector2(0, -14), 0.8).set_trans(Tween.TRANS_SINE)
			tw.tween_property(cam, "offset", Vector2.ZERO, 1.2).set_trans(Tween.TRANS_SINE)


func _on_settings_requested() -> void:
	if SceneManager.is_transitioning or DialogueManager.is_active:
		return
	# A modal we do not own (fishing minigame, shop, day summary) keeps the pause menu away.
	if GameState.has_open_modal() and not _controls_any_open_modal():
		return
	if _backpack_modal != null and _backpack_modal.visible and _backpack_modal.has_method("close_modal"):
		_backpack_modal.close_modal()
	if _pause_menu != null and _pause_menu.has_method("toggle_menu"):
		_pause_menu.toggle_menu()


func _controls_any_open_modal() -> bool:
	if _backpack_modal != null and _backpack_modal.visible:
		return true
	if _pause_menu != null and _pause_menu.visible:
		return true
	return false


func open_backpack() -> void:
	if SceneManager.is_transitioning or DialogueManager.is_active:
		return
	# The bookshelf path used to stack the backpack over a shop / fishing overlay;
	# unlike toggle_backpack it had no foreign-modal guard.
	if GameState.has_open_modal() and not _controls_any_open_modal():
		return
	if _pause_menu != null and _pause_menu.visible and _pause_menu.has_method("close_menu"):
		_pause_menu.close_menu()
	if _backpack_modal != null and _backpack_modal.has_method("open_modal"):
		_backpack_modal.open_modal("bag")


func open_world_map() -> void:
	if SceneManager.is_transitioning or DialogueManager.is_active:
		return
	if GameState.has_open_modal() and not _controls_any_open_modal():
		return
	if _pause_menu != null and _pause_menu.visible and _pause_menu.has_method("close_menu"):
		_pause_menu.close_menu()
	if _backpack_modal != null and _backpack_modal.has_method("open_modal"):
		_backpack_modal.open_modal("map")


func toggle_backpack() -> void:
	if SceneManager.is_transitioning or DialogueManager.is_active:
		return
	if _pause_menu != null and _pause_menu.visible:
		return
	# Hotkey and HUD click share this path: while the fishing minigame (or any
	# other overlay we do not own) holds a modal, the backpack must not stack on
	# top of it. The backpack's own modal is exempt so its button can close it.
	if GameState.has_open_modal() and not (_backpack_modal != null and _backpack_modal.visible):
		return
	if _backpack_modal != null and _backpack_modal.has_method("toggle_modal"):
		_backpack_modal.toggle_modal()


func _on_quest_journal_requested() -> void:
	if SceneManager.is_transitioning or DialogueManager.is_active or GameState.has_open_modal() or get_tree().paused:
		return
	if _backpack_modal != null and _backpack_modal.visible and _backpack_modal.has_method("close_modal"):
		_backpack_modal.close_modal()
	var scene_res := load("res://scenes/ui/quest_board.tscn") as PackedScene
	if scene_res == null:
		return
	var board := scene_res.instantiate()
	add_child(board)
	if board.has_method("open_board"):
		board.call("open_board", "journal")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause_menu"):
		if SceneManager.is_transitioning:
			return
		# A modal we do not own (fishing minigame, shop, day summary) owns Esc.
		# Stacking the pause menu behind it froze the world with no visible menu:
		# both are CanvasLayer 60 and the later-added overlay draws on top.
		if GameState.has_open_modal() and not _controls_any_open_modal():
			return
		if _backpack_modal != null and _backpack_modal.visible and _backpack_modal.has_method("close_modal"):
			_backpack_modal.close_modal()
			get_viewport().set_input_as_handled()
			return
		if _pause_menu != null and _pause_menu.has_method("toggle_menu"):
			_pause_menu.toggle_menu()
			get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_B or event.keycode == KEY_I:
			if DialogueManager.is_active or SceneManager.is_transitioning:
				return
			toggle_backpack()
			get_viewport().set_input_as_handled()
