extends StaticBody2D

@export var custom_story_id: String = ""
@export var hide_prompt_icon: bool = true


func get_interaction_prompt() -> String:
	return "坐上长椅歇息"


func interact(player_node: Node2D) -> void:
	if player_node != null and (bool(player_node.get("is_sitting")) or bool(player_node.get("is_lying_in_bed"))):
		if player_node.has_method("exit_seat"):
			player_node.call("exit_seat")
		return

	if player_node != null and player_node.has_method("enter_seat"):
		# The front slat is level with the bench origin. Put the thighs on
		# that edge so boots hang over the slat instead of resting on top.
		player_node.call("enter_seat", global_position + Vector2(0, 6.4), "down", self, false)
		# enter_seat refuses while boating/skiing. The sit toast and the vignette
		# below must not run for a seat the player never took: a racer skiing past
		# the bench would otherwise play (and pay the one-shot of) a sit story
		# while still on the slope, burning the vignette for a real visit.
		if not bool(player_node.get("is_sitting")):
			GameState.toast_requested.emit("现在没法坐下歇息")
			return

	if not custom_story_id.is_empty():
		var seen_key := "seen_" + custom_story_id
		if not bool(GameState.get_flag(seen_key, false)):
			# Do not latch before the story runs: its close node sets this flag as
			# part of the one-shot affection effect, so aborting with Esc leaves the
			# vignette replayable instead of silently eating the reward.
			DialogueManager.start_story(custom_story_id)
		else:
			GameState.toast_requested.emit("坐在长椅上吹吹微风 · 按 [E] 或移动键起身")
		return

	if bool(GameState.get_flag("tea_party_done", false)) and not bool(GameState.get_flag("season_promise_made", false)):
		DialogueManager.start_story("bench_four_seasons_promise")
	elif bool(GameState.get_flag("met_companion", false)) and not bool(GameState.get_flag("sunset_bench_seen", false)):
		DialogueManager.start_story("bench_sunset_moment")
	elif not bool(GameState.get_flag("met_companion", false)) and not bool(GameState.get_flag("seen_bench_not_met", false)):
		GameState.set_flag("seen_bench_not_met", true)
		DialogueManager.start_story("bench_not_met")
	else:
		GameState.toast_requested.emit("坐在长椅上歇息片刻 · 按 [E] 或移动键起身")
