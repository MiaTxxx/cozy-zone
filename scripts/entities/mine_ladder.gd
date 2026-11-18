extends Area2D

const TEX_LADDER := preload("res://assets/sprites/props/sunnyside/mine_ladder.png")


func get_interaction_prompt() -> String:
	return "沿梯子下到第 %d 层" % (GameState.mine_floor + 1)


func get_interaction_icon() -> Texture2D:
	return TEX_LADDER


func interact(_player_node: Node2D) -> void:
	AudioManager.play_sfx("step_wood_stone", 0.9, 1.0)
	GameState.enter_mine_floor(GameState.mine_floor + 1)
	GameState.toast_requested.emit("你顺着木梯下到了矿洞第 %d 层" % GameState.mine_floor)
	SceneManager.transition_to("mine", "DefaultSpawn")
