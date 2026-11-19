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
		NetworkManager.send_ship_all()
		AudioManager.play_sfx("ui_click")
		return
	var moved := GameState.ship_all_sellable()
	AudioManager.play_sfx("ui_click" if moved <= 0 else "pickup_flower", 0.98, 1.04)
