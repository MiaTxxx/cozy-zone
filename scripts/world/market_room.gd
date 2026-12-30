extends "res://scripts/world/world_map_base.gd"


func _solid(key: String, rect: Rect2) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.name = key
	body.collision_mask = 0
	body.position = Vector2(rect.get_center().x, rect.end.y)
	var hit := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	hit.shape = box
	hit.position.y = -rect.size.y * 0.5
	body.add_child(hit)
	$YSortRoot.add_child(body)
	return body


func place_machine_near_player(_item_id: String) -> bool:
	GameState.toast_requested.emit("请把机器放回自己的农场。")
	return false
