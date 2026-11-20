extends Area2D

const TEX_LADDER := preload("res://assets/sprites/props/sunnyside/mine_ladder.png")
# GameState.enter_mine_floor() clamps at 999; a ladder that keeps offering
# "floor 1000" only reloaded 999 with a toast claiming progress, forever.
const MAX_MINE_FLOOR := 999


func get_interaction_prompt() -> String:
	if GameState.mine_floor >= MAX_MINE_FLOOR:
		return "矿洞最深处（无法继续向下）"
	return "沿梯子下到第 %d 层" % (GameState.mine_floor + 1)


func get_interaction_icon() -> Texture2D:
	return TEX_LADDER


func interact(_player_node: Node2D) -> void:
	# While a scene change is fading in/out the ladder is still in the tree for a
	# moment. Transitioning would be refused but the floor counter below would
	# still move, leaving GameState.mine_floor pointing at a floor that never
	# loaded (probe: floor 8 -> 9, deepest 8 -> 9, scene still floor 8).
	if SceneManager.is_transitioning:
		return
	var next_floor := mini(GameState.mine_floor + 1, MAX_MINE_FLOOR)
	if next_floor <= GameState.mine_floor:
		# Also covers a loaded save whose floor is already past the cap: descending
		# must never teleport the player *up* to the clamped 999.
		GameState.toast_requested.emit("这已经是矿洞最深的一层了")
		return
	AudioManager.play_sfx("step_wood_stone", 0.9, 1.0)
	GameState.enter_mine_floor(next_floor)
	GameState.toast_requested.emit("你顺着木梯下到了矿洞第 %d 层" % GameState.mine_floor)
	SceneManager.transition_to("mine", "DefaultSpawn")
