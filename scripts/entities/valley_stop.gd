extends Area2D

const Art := preload("res://scripts/world/world_art.gd")
const Journal := preload("res://scripts/world/valley_journal.gd")
const DELIVERY := "station_late_delivery"


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	monitoring = false
	var shape := CircleShape2D.new()
	shape.radius = 10
	var hit := CollisionShape2D.new()
	hit.shape = shape
	add_child(hit)
	if name != "WaterMark":
		var stand := StaticBody2D.new()
		stand.collision_mask = 0
		var foot := CollisionShape2D.new()
		var base := RectangleShape2D.new()
		base.size = Vector2(21, 6)
		foot.shape = base
		foot.position.y = -2
		stand.add_child(foot)
		add_child(stand)
	GameState.state_changed.connect(queue_redraw)
	GameState.day_started.connect(func(_report: Dictionary) -> void: queue_redraw())


func _delivery() -> Dictionary:
	return GameState.get_story_event_state(DELIVERY)


func _reply_ready() -> bool:
	return GameState.is_story_event_completed(DELIVERY) and GameState.get_absolute_day() > int(str(_delivery().get("step", "0")).get_slice("|", 0))


func get_interaction_prompt() -> String:
	if name == "WaterMark":
		return "辨认石阶上的刻线"
	var soup: bool = Journal.entry(0).get("choice") == "0"
	if name == "DepotShelf":
		if _delivery().get("step") == "carrying":
			return "把汤放进保温格" if soup else "把请柬夹在货单上"
		return "查看货运签"
	if _reply_ready():
		return "重读阿速的回条" if str(_delivery().get("step", "")).ends_with("|read") else "读阿速的回条"
	if not Journal.entry(0).is_empty() and _delivery().is_empty():
		return "提上周伯的汤罐" if soup else "取走下周的餐券"
	return "查看候车室餐签"


func interact(_actor: Node2D) -> void:
	if DialogueManager.is_active:
		return
	if name == "WaterMark":
		var note := Journal.entry(1)
		var line := "最下面一级刻着一只燕子，翅尖跟桥柱的白线一般高。东岸温室里，沈墨留了半张画纸。"
		if not note.is_empty():
			line = Journal.reading(1)
		DialogueManager.show_monologue(line, "青石阶")
		return
	var state := _delivery()
	var soup: bool = Journal.entry(0).get("choice") == "0"
	var line := ""
	if name == "DepotShelf":
		if state.get("step") == "carrying":
			GameState.advance_story_event(DELIVERY, str(GameState.get_absolute_day()), "soup" if soup else "ticket", true, true)
			line = "保温格里垫着一块旧围巾，汤罐刚好放得下。" if soup else "把餐券夹在明早第一张货单上。阿速肯定看得见。"
			line += " 明天去候车室西边看看回条吧。"
		elif state.is_empty():
			line = "阿速的末班货单，送达时间比晚饭迟了半小时。西边候车室还亮着灯。"
		else:
			line = "只剩一小截麻绳。阿速已经来过了。" if _reply_ready() else "货单下方写着「收工后取」。"
	elif Journal.entry(0).is_empty():
		line = "一张没撕过的餐券。周伯在背面写了「阿速还在送货」。进候车室，给他留点什么吧。"
	elif state.is_empty():
		GameState.advance_story_event(DELIVERY, "carrying", "soup" if soup else "ticket")
		line = "周伯把汤罐包进格子布里。" if soup else "周伯在餐券上画了两双筷子。"
		line += " 沿村道向东，过了北岔口，把它送到货运棚前的红旗架。"
	elif state.get("step") == "carrying":
		line = "过了村道北岔口，往东北找货运棚。架子上插着一面红旗。"
	elif _reply_ready():
		if not str(state.get("step", "")).ends_with("|read"):
			GameState.advance_story_event(DELIVERY, str(state.get("step", "0")) + "|read", str(state.get("choice", "")), true, true)
		line = "「汤还是热的。我在最后一站喝完了，回来一路都暖和。——阿速」" if soup else "「下周日我先跑东线，五点前就到。碗筷留给我摆！——阿速」"
	else:
		line = "回条夹还空着，明天再来吧。"
	DialogueManager.show_monologue(line, "货运签" if name == "DepotShelf" else "候车室餐签")


func _draw() -> void:
	if name == "WaterMark":
		return
	var depot := name == "DepotShelf"
	var loaded: bool = _delivery().get("step") == "carrying"
	var ready_here: bool = loaded if depot else ((_reply_ready() and not str(_delivery().get("step", "")).ends_with("|read")) or (not Journal.entry(0).is_empty() and _delivery().is_empty()))
	draw_texture_rect(Art.texture("notice"), Rect2(-10, -27, 20, 27), false)
	if depot:
		draw_rect(Rect2(9, -27, 2, 16), Color("663b24"))
		draw_rect(Rect2(11, -27, 10, 6), Color("c4422a"))
		draw_rect(Rect2(11, -27, 10, 1), Color("ffaf5d"))
	if ready_here:
		draw_colored_polygon(PackedVector2Array([Vector2(0,-30), Vector2(3,-24), Vector2(0,-19), Vector2(-3,-24)]), Color("ffcf49"))
		draw_rect(Rect2(-1,-26,2,4), Color("fffce1"))
