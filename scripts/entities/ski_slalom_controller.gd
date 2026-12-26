extends Node2D

const TEX_GONDOLA := preload("res://assets/sprites/ski/ski_gondola.png")
const TEX_BANNER_START := preload("res://assets/sprites/ski/ski_banner_start.png")
const TEX_BANNER_FINISH := preload("res://assets/sprites/ski/ski_banner_finish.png")
const TEX_FLAG_RED := preload("res://assets/sprites/ski/ski_flag_red.png")
const TEX_FLAG_BLUE := preload("res://assets/sprites/ski/ski_flag_blue.png")
const TEX_STOPWATCH := preload("res://assets/ui/tools/stopwatch.png")

@export var gondola_bottom: Vector2 = Vector2(37.0 * 16.0, 60.0 * 16.0)
@export var gondola_top: Vector2 = Vector2(37.0 * 16.0, 8.5 * 16.0)
@export var summit_drop_pos: Vector2 = Vector2(46.5 * 16.0, 8.2 * 16.0)
@export var race_start_pos: Vector2 = Vector2(49.5 * 16.0, 8.8 * 16.0)
@export var finish_y: float = 61.5 * 16.0

# Distance from a gate's centre to each of its two flag posts. Detection must use
# the same span: a wider box (it used to be 28) overlapped the neighbouring
# alternating gate, so the plain centre line between the two rows collected both
# gates without steering through either.
const GATE_HALF_WIDTH := 18.0

var race_active: bool = false
var elapsed_time: float = 0.0
var gates_passed: int = 0
var _gate_centers: Array[Vector2] = []
var _gate_triggered: Array[bool] = []
var _gate_pairs: Array[Array] = []
var _gondola_sprite: Sprite2D = null
var _gondola_up: bool = true

# Sub-interactables use lightweight Area2D helper nodes
class SlalomInteractArea extends Area2D:
	var controller: Node = null
	var mode: String = "start"

	func get_interaction_prompt() -> String:
		if mode == "gondola":
			return "乘索道缆车登顶"
		return "开启云顶回转计时赛"

	func get_interaction_icon() -> Texture2D:
		return preload("res://assets/ui/tools/stopwatch.png")

	func interact(player_node: Node2D) -> void:
		if controller == null:
			return
		if mode == "gondola":
			controller.call("ride_gondola_to_summit", player_node)
		else:
			controller.call("start_race", player_node)


func _ready() -> void:
	add_to_group("ski_slalom_controllers")
	y_sort_enabled = true
	_build_course_nodes()


func _build_course_nodes() -> void:
	# Bind sibling YSortRoot/SkiGondola if placed by scene builder, else create own cab
	if get_parent() != null:
		_gondola_sprite = get_parent().get_node_or_null("SkiGondola") as Sprite2D
	if _gondola_sprite == null:
		_gondola_sprite = Sprite2D.new()
		_gondola_sprite.name = "SkiGondola"
		_gondola_sprite.texture = TEX_GONDOLA
		_gondola_sprite.z_index = 8
		_gondola_sprite.position = gondola_bottom - position
		add_child(_gondola_sprite)
	else:
		_gondola_sprite.global_position = gondola_bottom
	var gondola_area := SlalomInteractArea.new()
	gondola_area.name = "GondolaBoardArea"
	gondola_area.controller = self
	gondola_area.mode = "gondola"
	gondola_area.collision_layer = 4
	gondola_area.collision_mask = 0
	gondola_area.position = (gondola_bottom + Vector2(18, 4)) - position
	var g_shape := CollisionShape2D.new()
	var g_circle := CircleShape2D.new()
	g_circle.radius = 24.0
	g_shape.shape = g_circle
	gondola_area.add_child(g_shape)
	add_child(gondola_area)

	# Start Banner + trigger
	var start_banner := Sprite2D.new()
	start_banner.name = "StartBanner"
	start_banner.texture = TEX_BANNER_START
	start_banner.position = Vector2(49.5 * 16.0, 8.0 * 16.0) - position
	start_banner.offset = Vector2(0, -6)
	add_child(start_banner)

	var start_area := SlalomInteractArea.new()
	start_area.name = "StartRaceArea"
	start_area.controller = self
	start_area.mode = "start"
	start_area.collision_layer = 4
	start_area.collision_mask = 0
	start_area.position = Vector2(49.5 * 16.0, 8.2 * 16.0) - position
	var s_shape := CollisionShape2D.new()
	var s_circle := CircleShape2D.new()
	s_circle.radius = 24.0
	s_shape.shape = s_circle
	start_area.add_child(s_shape)
	add_child(start_area)

	# 6 alternating red/blue slalom gates across the grand piste
	var gate_coords := [
		Vector2(48.2 * 16.0, 14.5 * 16.0),
		Vector2(50.8 * 16.0, 22.5 * 16.0),
		Vector2(48.0 * 16.0, 30.5 * 16.0),
		Vector2(50.6 * 16.0, 38.5 * 16.0),
		Vector2(48.4 * 16.0, 46.5 * 16.0),
		Vector2(50.2 * 16.0, 54.5 * 16.0),
	]
	_gate_centers.clear()
	_gate_triggered.clear()
	_gate_pairs.clear()
	for idx in range(gate_coords.size()):
		var center: Vector2 = gate_coords[idx]
		_gate_centers.append(center)
		_gate_triggered.append(false)
		var tex := TEX_FLAG_RED if (idx % 2 == 0) else TEX_FLAG_BLUE
		var left_flag := Sprite2D.new()
		left_flag.name = "Gate%d_L" % (idx + 1)
		left_flag.texture = tex
		left_flag.position = (center + Vector2(-GATE_HALF_WIDTH, 0)) - position
		left_flag.offset = Vector2(0, -6)
		add_child(left_flag)

		var right_flag := Sprite2D.new()
		right_flag.name = "Gate%d_R" % (idx + 1)
		right_flag.texture = tex
		right_flag.position = (center + Vector2(GATE_HALF_WIDTH, 0)) - position
		right_flag.offset = Vector2(0, -6)
		add_child(right_flag)
		_gate_pairs.append([left_flag, right_flag])

	# Finish Banner
	var finish_banner := Sprite2D.new()
	finish_banner.name = "FinishBanner"
	finish_banner.texture = TEX_BANNER_FINISH
	finish_banner.position = Vector2(49.5 * 16.0, finish_y) - position
	finish_banner.offset = Vector2(0, -6)
	add_child(finish_banner)


func ride_gondola_to_summit(player_node: Node2D = null) -> void:
	var p := player_node if player_node != null else (get_tree().get_first_node_in_group("player") as Node2D)
	if p == null:
		return
	if race_active:
		# Boarding the lift abandons the run: without this the stopwatch banner kept
		# counting off the course and the finish line could be crossed on foot.
		race_active = false
		_sync_hud_timer(false)
	p.set("is_skiing", false)
	p.global_position = summit_drop_pos
	AudioManager.play_sfx("portal_transition", 1.02, 1.08)
	GameState.toast_requested.emit("乘云顶缆车抵达山巅！可在起点横幅或雪怪白团处开启回转赛")


func start_race(player_node: Node2D = null) -> void:
	var p := player_node if player_node != null else (get_tree().get_first_node_in_group("player") as Node2D)
	if p == null:
		return
	race_active = true
	elapsed_time = 0.0
	gates_passed = 0
	for i in range(_gate_triggered.size()):
		_gate_triggered[i] = false
		for flag_spr in _gate_pairs[i]:
			(flag_spr as Sprite2D).modulate = Color.WHITE
	p.global_position = race_start_pos
	p.set("is_skiing", true)
	AudioManager.play_sfx("affection_up", 1.05, 1.12)
	_sync_hud_timer(true)
	GameState.toast_requested.emit("回转赛开始！顺坡穿过 6 道红蓝旗门冲向终点吧！")


func _process(delta: float) -> void:
	if _gondola_sprite != null:
		var target_world := gondola_top if _gondola_up else gondola_bottom
		_gondola_sprite.global_position = _gondola_sprite.global_position.move_toward(target_world, 28.0 * delta)
		if _gondola_sprite.global_position.distance_to(target_world) <= 1.5:
			_gondola_up = not _gondola_up
	if not race_active:
		return
	var p := get_tree().get_first_node_in_group("player") as Node2D
	if p == null or GameState.current_scene_id != "tiny_ski":
		race_active = false
		_sync_hud_timer(false)
		return
	if DialogueManager.is_active or get_tree().paused:
		return

	elapsed_time += delta
	for i in range(_gate_centers.size()):
		if _gate_triggered[i]:
			continue
		var gc := _gate_centers[i]
		# Between this gate's own two posts — not merely within a row band.
		if absf(p.global_position.y - gc.y) <= 14.0 and absf(p.global_position.x - gc.x) <= GATE_HALF_WIDTH:
			_gate_triggered[i] = true
			gates_passed += 1
			for flag_spr in _gate_pairs[i]:
				(flag_spr as Sprite2D).modulate = Color(1.3, 1.25, 0.75, 1.0)
			AudioManager.play_sfx("pickup_flower", 1.05 + float(gates_passed) * 0.04, 1.12 + float(gates_passed) * 0.04)

	_sync_hud_timer(true)
	if p.global_position.y >= finish_y:
		finish_race(p)


func finish_race(player_node: Node2D = null) -> float:
	var p := player_node if player_node != null else (get_tree().get_first_node_in_group("player") as Node2D)
	if p != null:
		p.set("is_skiing", false)
	race_active = false
	_sync_hud_timer(false)
	var missed := maxi(0, _gate_centers.size() - gates_passed)
	var final_time := maxf(1.0, elapsed_time + float(missed) * 2.5)
	var is_new_best := GameState.record_ski_time(final_time)
	# 18 G per run with an instant gondola join and a ~300 px downhill is a money
	# faucet (~130 G/min, zero cost). Pay once per day, and again only for a new
	# personal best so the reward stays tied to improving.
	var today_key := "%d_%s_%d" % [GameState.current_year, GameState.current_season, GameState.current_day]
	var paid_today := str(GameState.get_flag("ski_reward_day", "")) == today_key
	var paid := false
	if not paid_today or is_new_best:
		GameState.add_coins(18)
		GameState.set_flag("ski_reward_day", today_key)
		paid = true
	if NetworkManager.is_client():
		# The coins and the shared best time are client-side until a snapshot is
		# uploaded. Co-op used to rely on the player triggering a dialogue/quest
		# snapshot later; closing the game right after a run lost both.
		NetworkManager.push_local_personal_snapshot()
		NetworkManager.send_public_event_action("ski_finish", {"time_sec": final_time})
	AudioManager.play_sfx("affection_up", 1.02, 1.1)
	var rec_tag := "（新纪录！）" if is_new_best else ""
	var pay_tag := " · 金币 (+18)" if paid else " · 今日奖励已领，刷新纪录仍可获得"
	GameState.toast_requested.emit(
		"冲线成绩 %.1f 秒%s · 旗门 %d/%d%s" % [final_time, rec_tag, gates_passed, _gate_centers.size(), pay_tag]
	)
	return final_time


func _sync_hud_timer(active: bool) -> void:
	var cur: Node = get_parent()
	while cur != null:
		var hud := cur.get_node_or_null("HUD")
		if hud != null and hud.has_method("set_ski_timer_state"):
			hud.call("set_ski_timer_state", active, elapsed_time, gates_passed, _gate_centers.size())
			return
		cur = cur.get_parent()
