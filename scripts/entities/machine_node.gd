extends Area2D

# A collect leaves the machine idle with output cleared, so the very next press
# would read as "start a new batch" and silently consume the player's ore/crops.
# Ignore repeat presses for a moment so one intent cannot do both.
const REPEAT_GUARD_MSEC := 350

@export var uid: String = ""

var _sync_queued: bool = false
var _next_interact_ms: int = 0

@onready var sprite: Sprite2D = $Sprite2D
var _ready_icon: Sprite2D = null
var _ready_bubble: Sprite2D = null
var _icon_time: float = 0.0
var _icon_base_y: float = -44.0


func _ready() -> void:
	add_to_group("machines")
	_ready_bubble = Sprite2D.new()
	_ready_bubble.name = "ReadyBubble"
	_ready_bubble.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ready_bubble.z_index = 5
	_ready_bubble.position = Vector2(0, -44)
	_ready_bubble.scale = Vector2(0.55, 0.55)
	_ready_bubble.visible = false
	var bubble_path := "res://assets/ui/sunnyside/itemdisc_01.png"
	if ResourceLoader.exists(bubble_path):
		_ready_bubble.texture = load(bubble_path) as Texture2D
	add_child(_ready_bubble)
	_ready_icon = Sprite2D.new()
	_ready_icon.name = "ReadyIcon"
	_ready_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ready_icon.z_index = 6
	_ready_icon.position = Vector2(0, -44)
	_ready_icon.scale = Vector2(0.7, 0.7)
	_ready_icon.visible = false
	add_child(_ready_icon)
	GameState.state_changed.connect(_queue_sync)
	GameState.day_started.connect(_on_day_started)
	_sync()


func _queue_sync() -> void:
	if _sync_queued:
		return
	_sync_queued = true
	call_deferred("_sync")


func _sync() -> void:
	_sync_queued = false
	if not is_instance_valid(self):
		return
	var record := GameState.get_machine(uid)
	if record.is_empty():
		queue_free()
		return
	var machine_id := str(record.get("machine_id", ""))
	var def := GameState.get_machine_def(machine_id)
	var tex_path := str(def.get("sprite", ""))
	if sprite != null and ResourceLoader.exists(tex_path):
		sprite.texture = load(tex_path) as Texture2D
		if sprite.texture != null:
			sprite.offset = Vector2(0, -float(sprite.texture.get_height()) * 0.5)
			_icon_base_y = -float(sprite.texture.get_height()) - 4.0
			if _ready_icon != null:
				_ready_icon.position.y = _icon_base_y
			if _ready_bubble != null:
				_ready_bubble.position.y = _icon_base_y
	if sprite != null:
		sprite.modulate = Color(1.0, 0.9, 0.78, 1.0) if bool(record.get("working", false)) else Color.WHITE
	if _ready_icon != null:
		var output_id := str(record.get("output", ""))
		var ready := not bool(record.get("working", false)) and not output_id.is_empty()
		_ready_icon.visible = ready
		if _ready_bubble != null:
			_ready_bubble.visible = ready
		if ready:
			var icon_path := GameState.get_item_icon(output_id)
			if ResourceLoader.exists(icon_path):
				_ready_icon.texture = load(icon_path) as Texture2D


func _process(delta: float) -> void:
	if _ready_icon != null and _ready_icon.visible:
		_icon_time += delta
		var bob := sin(_icon_time * 3.0) * 2.0
		_ready_icon.position.y = _icon_base_y + bob
		if _ready_bubble != null:
			_ready_bubble.position.y = _icon_base_y + bob


func get_interaction_prompt() -> String:
	return GameState.machine_prompt(uid)


func get_interaction_icon() -> Texture2D:
	var record := GameState.get_machine(uid)
	var output_id := str(record.get("output", ""))
	var icon_path := GameState.get_item_icon(output_id) if not output_id.is_empty() else ""
	if ResourceLoader.exists(icon_path):
		return load(icon_path) as Texture2D
	var def := GameState.get_machine_def(str(record.get("machine_id", "")))
	var machine_path := str(def.get("sprite", ""))
	if ResourceLoader.exists(machine_path):
		return load(machine_path) as Texture2D
	return null


func interact(player_node: Node2D) -> void:
	var now := Time.get_ticks_msec()
	if now < _next_interact_ms:
		return
	if NetworkManager.is_client():
		var rec_mp := GameState.get_machine(uid)
		var mp_idle := not rec_mp.is_empty() and not bool(rec_mp.get("working", false))
		if mp_idle and str(rec_mp.get("output", "")).is_empty():
			if player_node != null and player_node.has_method("play_tool_action"):
				player_node.play_tool_action("hammer", 0.3)
		elif mp_idle:
			# The server settles the collect; hold the follow-up request back so a
			# double tap cannot become "collect + start a new batch" server-side.
			_next_interact_ms = now + REPEAT_GUARD_MSEC
		NetworkManager.send_machine_interact(uid)
		return
	var record := GameState.get_machine(uid)
	if record.is_empty():
		return
	var machine_id := str(record.get("machine_id", ""))
	if machine_id == "sprinkler" or machine_id == "scarecrow":
		GameState.toast_requested.emit(GameState.machine_prompt(uid))
		return
	if bool(record.get("working", false)):
		GameState.toast_requested.emit(GameState.machine_prompt(uid))
		return
	if not str(record.get("output", "")).is_empty():
		var result := GameState.collect_machine(uid)
		if bool(result.get("ok", false)):
			_next_interact_ms = now + REPEAT_GUARD_MSEC
			var item_id := str(result.get("item", ""))
			ToolVfxHelper.spawn_bouncing_pickup(get_parent(), _load_item_icon(item_id), global_position + Vector2(0, -10), player_node)
			GameState.toast_requested.emit("收取：%s ×%d" % [str(GameState.ITEM_NAMES.get(item_id, item_id)), int(result.get("count", 1))])
			AudioManager.play_sfx("pickup_flower", 1.0, 1.06)
		_sync()
		return
	var start_result := GameState.start_machine(uid)
	if bool(start_result.get("ok", false)):
		if player_node != null and player_node.has_method("play_tool_action"):
			player_node.play_tool_action("hammer", 0.3)
		AudioManager.play_sfx("step_wood_stone", 0.95, 1.05)
		GameState.toast_requested.emit(str(start_result.get("message", "开始加工")))
	else:
		GameState.toast_requested.emit(str(start_result.get("message", "无法加工")))
	_sync()


func _load_item_icon(item_id: String) -> Texture2D:
	var path := GameState.get_item_icon(item_id)
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


func _on_day_started(_report: Dictionary) -> void:
	var record := GameState.get_machine(uid)
	if record.is_empty():
		return
	# Farm plots belong to the server in multiplayer: watering them locally marks
	# the bed wet without telling the server, and that local flag then suppresses
	# the client's own water action for the whole day, so the crop never grows.
	if str(record.get("machine_id", "")) == "sprinkler":
		if NetworkManager.is_client():
			# The server has no farm-plot geometry (it never loads the world scenes),
			# so the client that sees the beds asks it to water the same dry ones.
			# Without this a co-op sprinkler never watered anything: the client
			# deliberately skips local watering and the server has no machine node.
			_water_nearby_plots_via_server()
		else:
			_water_nearby_plots()
	_sync()


func _water_nearby_plots_via_server() -> void:
	for raw_plot in get_tree().get_nodes_in_group("farm_plots"):
		if not (raw_plot is Node2D):
			continue
		var plot := raw_plot as Node2D
		if global_position.distance_to(plot.global_position) > 56.0:
			continue
		if not plot.has_method("water_by_sprinkler"):
			continue
		# Read the bed, never water it here: water_by_sprinkler() flips the local
		# `watered` flag, so a request the server refuses (or a lost RPC) would
		# leave this client with a bed that only *looks* wet -- its own water
		# press is then refused for the rest of the day and the crop stalls.
		var plot_id := str(plot.get("plot_id"))
		var local_plot := GameState.get_farm_plot(plot_id)
		if local_plot.is_empty():
			continue
		# Only ask for a dry, still-growing bed; the server's farm action would
		# otherwise harvest a matured plot instead of watering it.
		if bool(local_plot.get("watered", false)) or int(local_plot.get("stage", 0)) >= GameState.FARM_MAX_STAGE:
			continue
		NetworkManager.send_farm_action(plot_id, "",uid)


func _water_nearby_plots() -> int:
	var watered := 0
	for raw_plot in get_tree().get_nodes_in_group("farm_plots"):
		if not (raw_plot is Node2D):
			continue
		var plot := raw_plot as Node2D
		if global_position.distance_to(plot.global_position) > 56.0:
			continue
		if plot.has_method("water_by_sprinkler") and bool(plot.call("water_by_sprinkler")):
			watered += 1
	if watered > 0:
		GameState.toast_requested.emit("洒水器自动浇灌了 %d 块苗床" % watered)
	return watered
