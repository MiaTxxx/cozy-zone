extends Area2D

const TEX_ELEVATOR := preload("res://assets/sprites/props/sunnyside/mine_elevator.png")


func get_interaction_prompt() -> String:
	return "乘坐矿洞升降梯（最深 %d 层）" % GameState.mine_deepest


func get_interaction_icon() -> Texture2D:
	return TEX_ELEVATOR


func interact(_player_node: Node2D) -> void:
	# Opening the panel in a scene that is already being replaced would mount the
	# CanvasLayer on a node that is about to be freed (and leave its modal/pause
	# ownership dangling), so wait for the transition to finish.
	if SceneManager.is_transitioning:
		return
	var top: Node = self
	while top.get_parent() != null and top.get_parent() != get_tree().root:
		top = top.get_parent()
	var scene_res := load("res://scenes/ui/mine_elevator_ui.tscn") as PackedScene
	if scene_res == null:
		return
	var ui := scene_res.instantiate()
	top.add_child(ui)
	if ui.has_method("open_shop"):
		ui.call("open_shop")
