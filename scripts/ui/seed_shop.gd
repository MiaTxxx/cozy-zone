extends CanvasLayer

@onready var coin_label: Label = $Root/Panel/Margin/VBox/Header/CoinLabel
@onready var grid: GridContainer = $Root/Panel/Margin/VBox/Scroll/Grid
@onready var close_btn: Button = $Root/Panel/Margin/VBox/Header/CloseButton
@onready var hint_label: Label = $Root/Panel/Margin/VBox/HintLabel


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	close_btn.pressed.connect(_close)
	GameState.coins_changed.connect(func(_c: int) -> void: _refresh_if_open())
	GameState.inventory_changed.connect(func(_i: String, _n: int) -> void: _refresh_if_open())
	_refresh()


func open_shop() -> void:
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, true)
	else:
		get_tree().paused = true
	_refresh()
	AudioManager.play_sfx("dialogue_open", 1.0, 1.06, -3.0)


func _close() -> void:
	if not visible:
		return
	visible = false
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, false)
	else:
		get_tree().paused = false
	AudioManager.play_sfx("ui_cancel")
	queue_free()


func _exit_tree() -> void:
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, false)

func _refresh_if_open() -> void:
	if visible:
		_refresh()


func _refresh() -> void:
	if grid == null:
		return
	coin_label.text = "金币 %d" % GameState.coins
	for child in grid.get_children():
		child.queue_free()
	var stock: Array = GameState.get_seed_shop_stock()
	for raw in stock:
		var entry: Dictionary = raw
		var seed_id := str(entry["seed_id"])
		var price := int(entry["price"])
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(270, 62)
		btn.focus_mode = Control.FOCUS_NONE
		btn.add_theme_font_size_override("font_size", 14)
		var season_text := str(entry["season_name"]) + ("" if bool(entry["in_season"]) else "（温室可种）")
		btn.text = "%s种子 · %s\n%d金币 · 持有 x%d" % [
			str(entry["name"]),
			season_text,
			price,
			int(entry["owned"]),
		]
		btn.disabled = GameState.coins < price
		btn.tooltip_text = "点击购买 1 包种子"
		btn.pressed.connect(_on_buy.bind(seed_id, price))
		grid.add_child(btn)
	hint_label.text = "庭院苗床是四季温室；集市苗床只能种当季作物。按 B / Esc 关闭商店。"


func _on_buy(seed_id: String, price: int) -> void:
	if NetworkManager.is_client():
		NetworkManager.send_player_action("buy_seed", {"seed_id": seed_id})
	else:
		GameState.buy_seed(seed_id, price)
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause_menu") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_B):
		_close()
		get_viewport().set_input_as_handled()
