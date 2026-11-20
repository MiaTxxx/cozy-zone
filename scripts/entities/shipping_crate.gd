extends StaticBody2D

const TEX_HARVEST := preload("res://assets/ui/tools/harvest.png")


func get_interaction_prompt() -> String:
	var pending := GameState.get_shipping_pending_count()
	if pending > 0:
		return "出货箱 · 待结算 %d 件（%d 金币）" % [pending, GameState.get_shipping_pending_value()]
	return "出货箱 · 存入今日农产与矿石"


func get_interaction_icon() -> Texture2D:
	return TEX_HARVEST


func interact(_player_node: Node2D) -> void:
	if NetworkManager.is_client():
		# The server owns shipping in multiplayer; the local menu's sell/buy
		# choices would fork the inventory and coins, so keep the one-click RPC.
		NetworkManager.send_ship_all()
		AudioManager.play_sfx("ui_click")
		return
	# The authored 田园出货与补给木箱 node (instant sell + the one-time 7-seed
	# bundle + its paid refill) had no caller: the crate shipped silently and the
	# content was unreachable. In single player the crate *is* that menu.
	DialogueManager.start_story("facility_shipping_crate")
