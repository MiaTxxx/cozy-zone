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
	var hdr := close_btn.get_parent()
	if hdr != null and hdr.get_node_or_null("CarpenterShortcutButton") == null:
		var carp_btn := Button.new()
		carp_btn.name = "CarpenterShortcutButton"
		carp_btn.text = "木匠工坊"
		carp_btn.custom_minimum_size = Vector2(106, 32)
		carp_btn.pressed.connect(func() -> void:
			var host := get_parent()
			_close()
			if host != null:
				var cm := preload("res://scripts/ui/carpenter_modal.gd").new()
				host.add_child(cm)
				cm.call("open_shop", "house")
		)
		hdr.add_child(carp_btn)
		hdr.move_child(carp_btn, close_btn.get_index())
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
		var crop_id := seed_id.trim_suffix("_seed")
		var price := int(entry["price"])
		var sell_price := int(GameState.ITEM_SELL_PRICES.get(crop_id, 8))
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(276, 66)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.expand_icon = true
		var icon_path := GameState.get_item_icon(crop_id)
		if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
			btn.icon = load(icon_path) as Texture2D
		btn.add_theme_constant_override("icon_max_width", 30)
		btn.add_theme_constant_override("h_separation", 10)
		btn.add_theme_font_size_override("font_size", 13)
		var card_normal := StyleBoxFlat.new()
		card_normal.bg_color = Color(0.98, 0.94, 0.84, 1.0)
		card_normal.border_color = Color(0.62, 0.42, 0.24, 0.95)
		card_normal.set_border_width_all(2)
		card_normal.set_corner_radius_all(6)
		card_normal.content_margin_left = 10
		card_normal.content_margin_right = 8
		card_normal.content_margin_top = 6
		card_normal.content_margin_bottom = 6
		var card_hover := card_normal.duplicate() as StyleBoxFlat
		card_hover.bg_color = Color(1.0, 0.97, 0.89, 1.0)
		card_hover.border_color = Color(0.84, 0.56, 0.20, 1.0)
		var card_dis := card_normal.duplicate() as StyleBoxFlat
		card_dis.bg_color = Color(0.88, 0.84, 0.76, 0.82)
		card_dis.border_color = Color(0.64, 0.56, 0.46, 0.65)
		btn.add_theme_stylebox_override("normal", card_normal)
		btn.add_theme_stylebox_override("hover", card_hover)
		btn.add_theme_stylebox_override("focus", card_hover)
		btn.add_theme_stylebox_override("pressed", card_hover)
		btn.add_theme_stylebox_override("disabled", card_dis)
		btn.add_theme_color_override("font_color", Color(0.24, 0.14, 0.08, 1.0))
		btn.add_theme_color_override("font_hover_color", Color(0.18, 0.10, 0.04, 1.0))
		btn.add_theme_color_override("font_focus_color", Color(0.18, 0.10, 0.04, 1.0))
		btn.add_theme_color_override("font_pressed_color", Color(0.18, 0.10, 0.04, 1.0))
		btn.add_theme_color_override("font_disabled_color", Color(0.50, 0.44, 0.36, 0.85))
		var season_text := str(entry["season_name"]) + ("" if bool(entry["in_season"]) else "·温室")
		btn.text = "%s · %s · %d天/售%dG\n%d金币 · 持有 x%d" % [
			str(entry["name"]),
			season_text,
			GameState.FARM_MAX_STAGE,
			sell_price,
			price,
			int(entry["owned"]),
		]
		btn.disabled = GameState.coins < price
		btn.focus_mode = Control.FOCUS_NONE if btn.disabled else Control.FOCUS_ALL
		btn.tooltip_text = "点击购买 1 包（按住 Shift 点击购买 5 包）"
		btn.pressed.connect(_on_buy.bind(seed_id, price))
		_buy_buttons[seed_id] = btn
		grid.add_child(btn)
	for raw_fid in GameState.FERTILIZER_DEFS.keys():
		var fid := str(raw_fid)
		var fdef: Dictionary = GameState.FERTILIZER_DEFS[raw_fid]
		var fprice := int(fdef.get("price", 12))
		var fbtn := Button.new()
		fbtn.custom_minimum_size = Vector2(276, 66)
		fbtn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		fbtn.expand_icon = true
		var ficon := GameState.get_item_icon(fid)
		if not ficon.is_empty() and ResourceLoader.exists(ficon):
			fbtn.icon = load(ficon) as Texture2D
		fbtn.add_theme_constant_override("icon_max_width", 30)
		fbtn.add_theme_constant_override("h_separation", 10)
		fbtn.add_theme_font_size_override("font_size", 13)
		var f_norm := StyleBoxFlat.new()
		f_norm.bg_color = Color(0.94, 0.97, 0.92, 1.0)
		f_norm.border_color = Color(0.42, 0.58, 0.36, 0.95)
		f_norm.set_border_width_all(2)
		f_norm.set_corner_radius_all(6)
		f_norm.content_margin_left = 10
		f_norm.content_margin_right = 8
		f_norm.content_margin_top = 6
		f_norm.content_margin_bottom = 6
		var f_hov := f_norm.duplicate() as StyleBoxFlat
		f_hov.bg_color = Color(0.97, 1.0, 0.95, 1.0)
		f_hov.border_color = Color(0.56, 0.78, 0.36, 1.0)
		var f_dis := f_norm.duplicate() as StyleBoxFlat
		f_dis.bg_color = Color(0.88, 0.84, 0.76, 0.82)
		f_dis.border_color = Color(0.64, 0.56, 0.46, 0.65)
		fbtn.add_theme_stylebox_override("normal", f_norm)
		fbtn.add_theme_stylebox_override("hover", f_hov)
		fbtn.add_theme_stylebox_override("focus", f_hov)
		fbtn.add_theme_stylebox_override("pressed", f_hov)
		fbtn.add_theme_stylebox_override("disabled", f_dis)
		fbtn.add_theme_color_override("font_color", Color(0.18, 0.24, 0.14, 1.0))
		fbtn.add_theme_color_override("font_hover_color", Color(0.14, 0.20, 0.10, 1.0))
		fbtn.add_theme_color_override("font_focus_color", Color(0.14, 0.20, 0.10, 1.0))
		fbtn.add_theme_color_override("font_disabled_color", Color(0.50, 0.44, 0.36, 0.85))
		fbtn.text = "%s · 肥料\n%d金币 · 持有 x%d" % [
			str(fdef.get("name", fid)),
			fprice,
			GameState.get_item_count(fid),
		]
		fbtn.tooltip_text = "%s（Shift+点击购入 5 袋）" % str(fdef.get("desc", ""))
		fbtn.disabled = GameState.coins < fprice
		fbtn.focus_mode = Control.FOCUS_NONE if fbtn.disabled else Control.FOCUS_ALL
		fbtn.pressed.connect(_on_buy_fertilizer.bind(fid, fprice))
		_buy_buttons[fid] = fbtn
		grid.add_child(fbtn)
	# Visual cafe shelf items (milk & milk tea) so buying for Wenjing needs no dry dialogue.
	var cafe_items := [
		{"id": "milk", "name": "鲜牛奶", "sub": "饮品原料", "price": 15, "tip": "做桂花珍珠奶茶与料理的鲜牛奶"},
		{"id": "milk_tea", "name": "桂花珍珠奶茶", "sub": "暖心饮品", "price": 55, "tip": "半糖温热，文静最爱的味道"},
	]
	for cdef in cafe_items:
		var cid := str(cdef["id"])
		var cprice := int(cdef["price"])
		var cbtn := Button.new()
		cbtn.custom_minimum_size = Vector2(276, 66)
		cbtn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		cbtn.expand_icon = true
		var cicon := GameState.get_item_icon(cid)
		if not cicon.is_empty() and ResourceLoader.exists(cicon):
			cbtn.icon = load(cicon) as Texture2D
		cbtn.add_theme_constant_override("icon_max_width", 30)
		cbtn.add_theme_constant_override("h_separation", 10)
		cbtn.add_theme_font_size_override("font_size", 13)
		var c_norm := StyleBoxFlat.new()
		c_norm.bg_color = Color(1.0, 0.94, 0.91, 1.0)
		c_norm.border_color = Color(0.76, 0.46, 0.42, 0.95)
		c_norm.set_border_width_all(2)
		c_norm.set_corner_radius_all(6)
		c_norm.content_margin_left = 10
		c_norm.content_margin_right = 8
		c_norm.content_margin_top = 6
		c_norm.content_margin_bottom = 6
		var c_hov := c_norm.duplicate() as StyleBoxFlat
		c_hov.bg_color = Color(1.0, 0.97, 0.95, 1.0)
		c_hov.border_color = Color(0.90, 0.52, 0.46, 1.0)
		var c_dis := c_norm.duplicate() as StyleBoxFlat
		c_dis.bg_color = Color(0.88, 0.84, 0.76, 0.82)
		c_dis.border_color = Color(0.64, 0.56, 0.46, 0.65)
		cbtn.add_theme_stylebox_override("normal", c_norm)
		cbtn.add_theme_stylebox_override("hover", c_hov)
		cbtn.add_theme_stylebox_override("focus", c_hov)
		cbtn.add_theme_stylebox_override("pressed", c_hov)
		cbtn.add_theme_stylebox_override("disabled", c_dis)
		cbtn.add_theme_color_override("font_color", Color(0.28, 0.14, 0.12, 1.0))
		cbtn.add_theme_color_override("font_hover_color", Color(0.22, 0.10, 0.08, 1.0))
		cbtn.add_theme_color_override("font_focus_color", Color(0.22, 0.10, 0.08, 1.0))
		cbtn.add_theme_color_override("font_disabled_color", Color(0.50, 0.44, 0.36, 0.85))
		cbtn.text = "%s · %s\n%d金币 · 持有 x%d" % [str(cdef["name"]), str(cdef["sub"]), cprice, GameState.get_item_count(cid)]
		cbtn.tooltip_text = str(cdef["tip"])
		cbtn.disabled = GameState.coins < cprice
		cbtn.focus_mode = Control.FOCUS_NONE if cbtn.disabled else Control.FOCUS_ALL
		cbtn.pressed.connect(_on_buy_cafe_item.bind(cid, cprice, str(cdef["name"])))
		_buy_buttons[cid] = cbtn
		grid.add_child(cbtn)
	hint_label.text = "种子、肥料与饮品均可在此直接购买 · Shift+点击购买 5 份 · B / Esc 关闭。"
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
	var batch := 5 if Input.is_key_pressed(KEY_SHIFT) else 1
	if NetworkManager.is_client():
		for _i in range(batch):
			if GameState.coins < price:
				break
			NetworkManager.send_player_action("buy_seed", {"seed_id": seed_id})
		_refresh()
	else:
		for _i in range(batch):
			if not GameState.buy_seed(seed_id, price):
				break


func _on_buy_fertilizer(fert_id: String, price: int) -> void:
	var now := Time.get_ticks_msec()
	if fert_id == _last_buy_seed and now - _last_buy_msec < BUY_LOCK_MSEC:
		return
	_last_buy_seed = fert_id
	_last_buy_msec = now
	var batch := 5 if Input.is_key_pressed(KEY_SHIFT) else 1
	for _i in range(batch):
		if not GameState.buy_fertilizer(fert_id, price):
			break


func _on_buy_cafe_item(item_id: String, price: int, label: String) -> void:
	var now := Time.get_ticks_msec()
	if item_id == _last_buy_seed and now - _last_buy_msec < BUY_LOCK_MSEC:
		return
	_last_buy_seed = item_id
	_last_buy_msec = now
	var batch := 5 if Input.is_key_pressed(KEY_SHIFT) else 1
	var bought := 0
	for _i in range(batch):
		if GameState.coins < price:
			if bought == 0:
				GameState.toast_requested.emit("金币不足，需要 %d G" % price)
			break
		GameState.spend_coins(price)
		GameState.add_item(item_id, 1)
		bought += 1
	if bought > 0:
		AudioManager.play_sfx("pickup_flower", 1.0, 1.08)
		GameState.toast_requested.emit("购得%s ×%d（-%d G）" % [label, bought, bought * price])
		_refresh()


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
