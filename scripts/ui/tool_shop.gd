extends CanvasLayer

const TOOL_IDS: Array[String] = ["axe", "pickaxe", "water", "rod", "shovel", "sword"]

# Every purchase/upgrade rebuilds the rows in place, so the second click of a
# double click lands on the fresh button in that slot and pays for the next
# tier (or for the upgrade of the tool just bought). One gesture, one trade.
# The lock is keyed to the tool, not to the whole panel: a row keeps its tool
# for the whole session (only 购买 flips to 升级), so a fast click on another
# tool is a different trade and used to be swallowed silently.
const ACTION_LOCK_MSEC := 300
# Focus key for the header's close button and the craft action; every other key
# is a tool id, so a gamepad player can reach the whole panel.
const FOCUS_CLOSE := "#close"
const FOCUS_CRAFT := "#craft"

var _last_action_id := ""
var _last_action_msec := -ACTION_LOCK_MSEC
# Every row was FOCUS_NONE and nothing grabbed focus on open, so a keyboard or
# gamepad player could open the smithy and neither buy nor upgrade anything.
var _action_buttons: Dictionary = {}   # tool_id -> Button
# Only we may undo the pause we set: closing a stacked shop must never resume
# the world behind another overlay.
var _paused_world := false
# What open_*() actually took: a server drop flips the client to single player
# while the panel is open, and a close that asks the mode now then leaks the
# modal key, blocking every overlay for the rest of the session.
var _modal_open := false
var _tree: SceneTree = null

@onready var coin_label: Label = $Root/Panel/Margin/VBox/Header/CoinLabel
@onready var rows: VBoxContainer = $Root/Panel/Margin/VBox/Rows
@onready var close_btn: Button = $Root/Panel/Margin/VBox/Header/CloseButton
@onready var status_label: Label = $Root/Panel/Margin/VBox/StatusLabel
@onready var craft_btn: Button = $Root/Panel/Margin/VBox/CraftButton


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tree = get_tree()
	close_btn.pressed.connect(_close)
	craft_btn.pressed.connect(_on_craft)
	GameState.coins_changed.connect(func(_c: int) -> void: _refresh_if_open())
	GameState.inventory_changed.connect(func(_i: String, _n: int) -> void: _refresh_if_open())
	GameState.tools_changed.connect(_refresh_if_open)
	# A server tool_levels delta (NetworkManager.rpc_sync_player_delta) writes the
	# level and emits tool_changed, not tools_changed: without this the row kept
	# offering the tier the tool had already reached, and at the cap it offered an
	# upgrade that silently never lands.
	GameState.tool_changed.connect(func(_tool_id: String) -> void: _refresh_if_open())
	_refresh()


func open_shop() -> void:
	if visible:
		return
	if get_tree().paused or GameState.has_open_modal():
		# Another overlay (pause menu, fishing, chat, shop) already owns the
		# screen. Stacking here used to leave the world paused behind the second
		# menu once the first one closed. Callers instantiate us per trigger, so
		# a refused shop frees itself instead of lingering invisible.
		queue_free()
		return
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, true)
		_modal_open = true
	else:
		_paused_world = true
		get_tree().paused = true
	_last_action_id = ""
	_last_action_msec = Time.get_ticks_msec() - ACTION_LOCK_MSEC
	# Static hint lives here: _refresh() runs after every buy/craft/upgrade and
	# used to overwrite the result line it had just written.
	status_label.text = "铁匠阿锻：带够矿石与金币就能把工具升到铱制。升级立即生效。"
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


# One gesture, one trade. The rows are rebuilt in place under the cursor, so a
# second press inside the lock window must only be dropped when it lands on the
# row that was just traded — a different tool is a separate purchase.
func _same_gesture(action_id: String) -> bool:
	if action_id != _last_action_id:
		return false
	return Time.get_ticks_msec() - _last_action_msec < ACTION_LOCK_MSEC


func _mark_gesture(action_id: String) -> void:
	_last_action_id = action_id
	_last_action_msec = Time.get_ticks_msec()


func _effect_text(tool_id: String) -> String:
	var lv := GameState.get_tool_level(tool_id)
	match tool_id:
		"axe":
			return "每击伐木伤害 %d（倒树更快）" % (1 + lv)
		"pickaxe":
			return "每击碎石伤害 %d" % (1 + lv)
		"sword":
			return "切磋每剑伤害 %d" % (1 + lv)
		"water":
			return "浇水体力 %.1f" % GameState.get_tool_energy_cost("water")
		"rod":
			return "抛竿体力 %.1f" % GameState.get_tool_energy_cost("rod")
		"shovel":
			return "挖土体力 %.1f" % GameState.get_tool_energy_cost("shovel")
		_:
			return ""


func _refresh() -> void:
	if rows == null:
		return
	var focused_action := _focused_action()
	coin_label.text = "金币 %d" % GameState.coins
	for child in rows.get_children():
		# GameState emits coins_changed/inventory_changed in the middle of the
		# pressed signal, so this rebuild can run two or three times in one
		# frame. queue_free alone left every copy stacked in the VBox until the
		# frame ended (12 rows for 6 tools); detach now, delete at frame end.
		rows.remove_child(child)
		child.queue_free()
	_action_buttons.clear()
	for tool_id in TOOL_IDS:
		var owned := GameState.has_tool(tool_id)
		var info: Dictionary = GameState.get_tool_upgrade_info(tool_id)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		row.custom_minimum_size = Vector2(0, 44)

		var name_lbl := Label.new()
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name_lbl.add_theme_font_size_override("font_size", 15)
		name_lbl.add_theme_color_override("font_color", Color(0.26, 0.15, 0.09, 1))
		name_lbl.text = "%s\n%s" % [
			GameState.get_tool_display_name(tool_id),
			_effect_text(tool_id) if owned else GameState.get_tool_unlock_hint(tool_id),
		]
		row.add_child(name_lbl)

		var btn := Button.new()
		btn.custom_minimum_size = Vector2(250, 38)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		btn.add_theme_font_size_override("font_size", 13)
		if not owned:
			var price := GameState.get_tool_price(tool_id)
			btn.text = "购买  %d金币" % price
			btn.disabled = GameState.coins < price
			if btn.disabled:
				btn.tooltip_text = "金币不足：还差 %d" % maxi(0, price - GameState.coins)
			btn.pressed.connect(_on_buy.bind(tool_id))
		elif bool(info.get("maxed", false)):
			btn.text = "已达最高等级"
			btn.disabled = true
		else:
			btn.text = "升级为%s  %d金币 + %d×%s" % [
				str(info.get("next_name", "")),
				int(info.get("coin_cost", 0)),
				int(info.get("ore_count", 0)),
				str(info.get("ore_name", "")),
			]
			btn.disabled = not bool(info.get("ok", false))
			if not bool(info.get("ok", false)):
				btn.tooltip_text = str(info.get("reason", ""))
			btn.pressed.connect(_on_upgrade.bind(tool_id))
		btn.focus_mode = Control.FOCUS_NONE if btn.disabled else Control.FOCUS_ALL
		_action_buttons[tool_id] = btn
		row.add_child(btn)
		rows.add_child(UiThemeHelper.wrap_row_card(row, 12, 6))
	craft_btn.disabled = GameState.get_item_count("wood") < 2 or GameState.get_item_count("iron_ore") < 2
	craft_btn.focus_mode = Control.FOCUS_NONE if craft_btn.disabled else Control.FOCUS_ALL
	craft_btn.text = "锻造工匠徽章（木材2 + 铁矿2）  持有木材%d / 铁矿%d" % [
		GameState.get_item_count("wood"), GameState.get_item_count("iron_ore")
	]
	if not focused_action.is_empty():
		_focus_action(focused_action)


# Which actionable control owns focus right now, so the rebuild that a trade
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
	if owner == craft_btn:
		return FOCUS_CRAFT
	for raw_id in _action_buttons.keys():
		if _action_buttons[raw_id] == owner:
			return str(raw_id)
	return ""


func _focus_action(preferred: String) -> void:
	if not visible or not is_inside_tree():
		return
	var target: Button = null
	if preferred == FOCUS_CLOSE:
		target = close_btn
	elif preferred == FOCUS_CRAFT:
		target = craft_btn
	elif not preferred.is_empty():
		target = _action_buttons.get(preferred, null) as Button
	if target == null or target.disabled or target.focus_mode == Control.FOCUS_NONE:
		target = null
		for tool_id in TOOL_IDS:
			var cand: Button = _action_buttons.get(tool_id, null) as Button
			if cand != null and not cand.disabled and cand.focus_mode != Control.FOCUS_NONE:
				target = cand
				break
	if target == null and not craft_btn.disabled and craft_btn.focus_mode != Control.FOCUS_NONE:
		target = craft_btn
	if target == null and close_btn.focus_mode != Control.FOCUS_NONE:
		target = close_btn
	if target == null or target == get_viewport().gui_get_focus_owner():
		return
	target.grab_focus()


func _on_craft() -> void:
	if _same_gesture("craft"):
		return
	if GameState.get_item_count("wood") < 2 or GameState.get_item_count("iron_ore") < 2:
		status_label.text = "材料不足：需要木材2 + 黑铁矿2。"
		return
	if NetworkManager.is_client():
		_mark_gesture("craft")
		NetworkManager.send_player_action("craft_artisan_toolset", {})
		status_label.text = "锻造请求已发送…"
		_refresh()
		return
	GameState.consume_item("wood", 2)
	GameState.consume_item("iron_ore", 2)
	GameState.add_item("artisan_toolset", 1)
	GameState.set_flag("crafted_artisan_toolset", true)
	_mark_gesture("craft")
	AudioManager.play_sfx("affection_up", 1.02, 1.08)
	status_label.text = "锻造成功：精锻工匠徽章 ×1"
	_refresh()


func _on_buy(tool_id: String) -> void:
	if _same_gesture(tool_id):
		return
	var tool_name := GameState.get_tool_display_name(tool_id)
	if NetworkManager.is_client():
		_mark_gesture(tool_id)
		NetworkManager.send_player_action("buy_tool", {"tool_id": tool_id})
		status_label.text = "已向铁匠请求购入 %s" % tool_name
		_refresh()
		return
	if GameState.buy_tool(tool_id):
		_mark_gesture(tool_id)
		AudioManager.play_sfx("affection_up", 1.02, 1.08)
		status_label.text = "购入 %s，已放进工具带" % tool_name
	else:
		status_label.text = "金币不够：%s 需要 %d 金币" % [tool_name, GameState.get_tool_price(tool_id)]
	_refresh()


func _on_upgrade(tool_id: String) -> void:
	if _same_gesture(tool_id):
		return
	if NetworkManager.is_client():
		_mark_gesture(tool_id)
		NetworkManager.send_player_action("upgrade_tool", {"tool_id": tool_id})
		status_label.text = "已向铁匠请求升级工具"
		_refresh()
		return
	# upgrade_tool returns the *next* tier's info, whose "level" is the tool's
	# level after the attempt (1+ for any upgraded tool), not a success flag.
	var before_level := GameState.get_tool_level(tool_id)
	var result := GameState.upgrade_tool(tool_id)
	var upgraded := GameState.get_tool_level(tool_id) > before_level
	if upgraded:
		_mark_gesture(tool_id)
	status_label.text = "升级结果：%s" % ("成功" if upgraded else str(result.get("reason", "")))
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	# ui_cancel is the gamepad B button (pause_menu only has Esc / Start): the
	# smithy had no B at all, so a controller had to D-pad to 关闭.
	var key_b: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_B
	if event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel") or key_b:
		_close()
		get_viewport().set_input_as_handled()
