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
		if GameState.reduce_motion:
			_ready_icon.position.y = _icon_base_y
			if _ready_bubble != null:
				_ready_bubble.position.y = _icon_base_y
			return
		_icon_time += delta
		var bob := sin(_icon_time * 3.0) * 2.0
		_ready_icon.position.y = _icon_base_y + bob
		if _ready_bubble != null:
			_ready_bubble.position.y = _icon_base_y + bob


func get_interaction_prompt() -> String:
	var rec := GameState.get_machine(uid)
	if not rec.is_empty():
		var m_def := GameState.get_machine_def(str(rec.get("machine_id", "")))
		if str(m_def.get("kind", "")) == "furniture":
			return "欣赏%s（用镐/斧可收回）" % str(m_def.get("name", "家具"))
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
	if machine_id == "wood_chest":
		var top: Node = self
		while top.get_parent() != null and top.get_parent() != get_tree().root:
			top = top.get_parent()
		var modal := preload("res://scripts/ui/chest_modal.gd").new()
		top.add_child(modal)
		modal.call("open_chest", uid)
		return
	var m_def := GameState.get_machine_def(machine_id)
	if str(m_def.get("kind", "")) == "furniture":
		GameState.toast_requested.emit("温馨家居：%s（用采矿镐/伐木斧挥击可收回行囊）" % str(m_def.get("name", machine_id)))
		return
	if machine_id == "sprinkler" or machine_id == "quality_sprinkler" or machine_id == "scarecrow":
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
	if DisplayServer.get_name() != "headless" and machine_id in ["furnace", "keg", "preserves_jar", "mayo_machine", "cheese_press", "loom", "seed_maker"]:
		var top: Node = self
		while top.get_parent() != null and top.get_parent() != get_tree().root:
			top = top.get_parent()
		var picker := preload("res://scripts/ui/machine_picker_modal.gd").new()
		top.add_child(picker)
		picker.call("open_picker", uid)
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


func apply_tool_hit(player_node: Node2D, tool_id: String = "") -> void:
	if tool_id in ["pickaxe", "axe"] and not NetworkManager.is_client():
		var res := GameState.remove_machine(uid)
		if bool(res.get("ok", false)):
			var mid := str(res.get("machine_id", ""))
			var m_name := str(GameState.ITEM_NAMES.get(mid, mid))
			AudioManager.play_sfx("axe_chop" if tool_id == "axe" else "rock_break", 0.94, 1.06)
			if get_parent() != null:
				ToolVfxHelper.spawn_floating_text(get_parent(), global_position + Vector2(0, -12), "+%s" % m_name, Color(1.0, 0.92, 0.56, 1.0), 12)
			GameState.toast_requested.emit("已回收：%s" % m_name)
			queue_free()
		else:
			GameState.toast_requested.emit(str(res.get("message", "无法回收")))
		return
	interact(player_node)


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
	var smid := str(record.get("machine_id", ""))
	if smid in ["sprinkler", "quality_sprinkler"]:
		var radius := 96.0 if smid == "quality_sprinkler" else 56.0
		if NetworkManager.is_client():
			# Private sprinklers are settled server-side, including while offline.
			if not uid.begins_with("farm_sprinkler_"):
				_water_nearby_plots_via_server(radius)
		else:
			_water_nearby_plots(radius)
	_sync()


func _water_nearby_plots_via_server(radius: float = 56.0) -> void:
	for raw_plot in get_tree().get_nodes_in_group("farm_plots"):
		if not (raw_plot is Node2D):
			continue
		var plot := raw_plot as Node2D
		if global_position.distance_to(plot.global_position) > radius:
			continue
		if not plot.has_method("water_by_sprinkler"):
			continue
		var plot_id := str(plot.get("plot_id"))
		var local_plot := GameState.get_farm_plot(plot_id)
		if local_plot.is_empty():
			continue
		if bool(local_plot.get("watered", false)) or int(local_plot.get("stage", 0)) >= GameState.FARM_MAX_STAGE:
			continue
		NetworkManager.send_farm_action(plot_id, "", uid)


func _water_nearby_plots(radius: float = 56.0) -> int:
	var watered := 0
	for raw_plot in get_tree().get_nodes_in_group("farm_plots"):
		if not (raw_plot is Node2D):
			continue
		var plot := raw_plot as Node2D
		if global_position.distance_to(plot.global_position) > radius:
			continue
		if plot.has_method("water_by_sprinkler") and bool(plot.call("water_by_sprinkler")):
			watered += 1
	if watered > 0:
		GameState.toast_requested.emit("洒水器自动浇灌了 %d 块苗床" % watered)
	return watered
