extends CanvasLayer

# Buying rebuilds the buttons in place, so the second click of a double click
# lands on the freshly built button in the same slot and charges a second stack
# the player never asked for. One gesture must cost exactly one seed.
# The lock is keyed to the seed under the cursor: every row keeps its crop for
# the whole session, so a fast click on a *different* seed is a different
# purchase and used to be swallowed (no charge, no toast, nothing happened).
const BUY_LOCK_MSEC := 300
# Focus key for the header's close button; every other key is a seed id.
const FOCUS_CLOSE := "#close"

@onready var coin_label: Label = $Root/Panel/Margin/VBox/Header/CoinLabel
@onready var grid: GridContainer = $Root/Panel/Margin/VBox/Scroll/Grid
@onready var close_btn: Button = $Root/Panel/Margin/VBox/Header/CloseButton
@onready var hint_label: Label = $Root/Panel/Margin/VBox/HintLabel

var _last_buy_seed := ""
var _last_buy_msec := -BUY_LOCK_MSEC
# Every row was authored FOCUS_NONE and nothing grabbed focus on open, so a
# keyboard/gamepad player could open the seed shop and buy nothing at all.
var _buy_buttons: Dictionary = {}   # seed_id -> Button
# Only we may undo the pause we set: closing a stacked shop must never resume
# the world behind another overlay.
var _paused_world := false
# What open_*() actually took: a server drop flips the client to single player
# while the panel is open, and a close that asks the mode now then leaks the
# modal key, blocking every overlay for the rest of the session.
var _modal_open := false
var _tree: SceneTree = null


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tree = get_tree()
	close_btn.pressed.connect(_close)
	GameState.coins_changed.connect(func(_c: int) -> void: _refresh_if_open())
	GameState.inventory_changed.connect(func(_i: String, _n: int) -> void: _refresh_if_open())
	_refresh()


func open_shop() -> void:
	if visible:
		return
	if get_tree().paused or GameState.has_open_modal():
		# Another overlay (shop, board, fishing, chat) already owns the screen.
		# Stacking here used to leave the world paused behind the second menu
		# once the first one closed. Callers instantiate us per trigger, so a
		# refused shop frees itself instead of lingering invisible.
		queue_free()
		return
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, true)
		_modal_open = true
	else:
		_paused_world = true
		get_tree().paused = true
	_last_buy_seed = ""
	_last_buy_msec = Time.get_ticks_msec() - BUY_LOCK_MSEC
	_refresh()
	_focus_action("")
	AudioManager.play_sfx("dialogue_open", 1.0, 1.06, -3.0)


func _close() -> void:
	if not visible:
		return
	visible = false
	if _modal_open:
		_modal_open = false
		GameState.set_modal_open(name, false)
	if _paused_world:
		_paused_world = false
		get_tree().paused = false
	AudioManager.play_sfx("ui_cancel")
	queue_free()


func _exit_tree() -> void:
	if _modal_open:
		_modal_open = false
		GameState.set_modal_open(name, false)
	if _paused_world:
		# Freed without _close (scene swap, world teardown): never leave the
		# clock frozen behind a shop that no longer exists.
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false

func _refresh_if_open() -> void:
	if visible:
		_refresh()


func _refresh() -> void:
	if grid == null:
		return
	var focused_action := _focused_action()
	coin_label.text = "金币 %d" % GameState.coins
	for child in grid.get_children():
		# The button that opened this refresh is still emitting "pressed" inside
		# this subtree: free() is refused/mid-signal there ("Object is locked"),
		# leaving duplicated rows. Detach now, delete at frame end.
		grid.remove_child(child)
		child.queue_free()
	_buy_buttons.clear()
	var stock: Array = GameState.get_seed_shop_stock()
	for raw in stock:
		var entry: Dictionary = raw
		var seed_id := str(entry["seed_id"])
		var price := int(entry["price"])
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(270, 62)
		btn.add_theme_font_size_override("font_size", 14)
		var season_text := str(entry["season_name"]) + ("" if bool(entry["in_season"]) else "（温室可种）")
		btn.text = "%s种子 · %s\n%d金币 · 持有 x%d" % [
			str(entry["name"]),
			season_text,
			price,
			int(entry["owned"]),
		]
		btn.disabled = GameState.coins < price
		btn.focus_mode = Control.FOCUS_NONE if btn.disabled else Control.FOCUS_ALL
		btn.tooltip_text = "点击购买 1 包种子"
		btn.pressed.connect(_on_buy.bind(seed_id, price))
		_buy_buttons[seed_id] = btn
		grid.add_child(btn)
	hint_label.text = "庭院苗床是四季温室；集市苗床只能种当季作物。按 B / Esc 关闭商店。"
	if not focused_action.is_empty():
		_focus_action(focused_action)


# Which actionable control owns focus right now, so the rebuild that a purchase
# (or a synced coin change) triggers can hand focus to its replacement instead
# of dropping a keyboard/gamepad player on a freed button.
func _focused_action() -> String:
	if not visible or not is_inside_tree():
		return ""
	var owner := get_viewport().gui_get_focus_owner()
	if owner == null or not is_ancestor_of(owner):
		return ""
	if owner == close_btn:
		return FOCUS_CLOSE
	for raw_id in _buy_buttons.keys():
		if _buy_buttons[raw_id] == owner:
			return str(raw_id)
	return ""


func _focus_action(preferred: String) -> void:
	if not visible or not is_inside_tree():
		return
	var target: Button = null
	if preferred == FOCUS_CLOSE:
		target = close_btn
	elif not preferred.is_empty():
		target = _buy_buttons.get(preferred, null) as Button
	if target == null or target.disabled or target.focus_mode == Control.FOCUS_NONE:
		target = null
		for raw in GameState.get_seed_shop_stock():
			var entry: Dictionary = raw
			var cand: Button = _buy_buttons.get(str(entry["seed_id"]), null) as Button
			if cand != null and not cand.disabled and cand.focus_mode != Control.FOCUS_NONE:
				target = cand
				break
	if target == null and close_btn.focus_mode != Control.FOCUS_NONE:
		target = close_btn
	if target == null or target == get_viewport().gui_get_focus_owner():
		return
	target.grab_focus()


func _on_buy(seed_id: String, price: int) -> void:
	var now := Time.get_ticks_msec()
	if seed_id == _last_buy_seed and now - _last_buy_msec < BUY_LOCK_MSEC:
		# Second click of the same gesture on the same seed: the grid was
		# rebuilt underneath the cursor, so this press must not become a second
		# purchase of the packet the player just bought.
		return
	_last_buy_seed = seed_id
	_last_buy_msec = now
	if NetworkManager.is_client():
		NetworkManager.send_player_action("buy_seed", {"seed_id": seed_id})
		_refresh()
	else:
		# buy_seed emits coins_changed/inventory_changed and the shop refreshes
		# from those signals; a third rebuild here only churns the grid.
		GameState.buy_seed(seed_id, price)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	# ui_cancel is the gamepad B button (pause_menu only has Esc / Start) and the
	# hint line below advertises "B / Esc", so a controller player could open the
	# stall and then had no key that closed it.
	var key_b: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_B
	if event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel") or key_b:
		_close()
		get_viewport().set_input_as_handled()
