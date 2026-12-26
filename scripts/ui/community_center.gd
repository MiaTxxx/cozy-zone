extends CanvasLayer

# Submitting rebuilds the row list in place, so the second click of a double
# click lands on the fresh button and fires a second submission (a duplicate
# RPC online, a refused submit locally). One gesture must be one submission.
const SUBMIT_LOCK_MSEC := 300
# Online the server owns the bag and the completed list, so the row keeps
# looking ready for a whole round trip: the button stays live, and a second
# press past the gesture lock sent a second req_submit_bundle whose answer came
# back as "这个收集包已经完成了" about the player's own submit. Hold the bundle
# from press to verdict, like the online chest does.
const SUBMIT_REPLY_MSEC := 2500
# Focus key for the header's close button; every other key is a bundle id.
const FOCUS_CLOSE := "#close"

@onready var rows: VBoxContainer = $Root/Panel/Margin/VBox/Scroll/Rows
@onready var coin_label: Label = $Root/Panel/Margin/VBox/Header/CoinLabel
@onready var summary_label: Label = $Root/Panel/Margin/VBox/Header/SummaryLabel
@onready var close_btn: Button = $Root/Panel/Margin/VBox/Header/CloseButton
@onready var hint_label: Label = $Root/Panel/Margin/VBox/HintLabel

var _last_submit_id := ""
var _last_submit_msec := -SUBMIT_LOCK_MSEC
# bundle_id -> msec the request went to the server. Cleared by the verdict (the
# bundle moves) or when the reply window lapses, so a refused submit re-arms the
# row instead of wedging it as 提交中 forever.
var _submit_sent_msec: Dictionary = {}
# Every row is authored FOCUS_NONE, so a keyboard/gamepad player could open the
# center and then had nothing that would take focus or fire: bundles were
# submit-only with a mouse. Keep the actionable buttons focusable, remember
# which one the player was on, and re-seat focus after the rebuild every submit
# and sync triggers (the old button is freed under the focus owner).
var _submit_buttons: Dictionary = {}   # bundle_id -> Button
# Only we may undo the pause we set: closing a stacked center must never resume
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
	GameState.state_changed.connect(func() -> void:
		if visible:
			_refresh()
	)


func open_shop() -> void:
	if visible:
		return
	if get_tree().paused or GameState.has_open_modal():
		# Another overlay (shop, board, fishing, chat) already owns the screen.
		# Stacking here used to leave the world paused behind the second center
		# once the first one closed. Callers instantiate us per trigger, so a
		# refused center frees itself instead of lingering invisible.
		queue_free()
		return
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, true)
		_modal_open = true
	else:
		_paused_world = true
		get_tree().paused = true
	_last_submit_id = ""
	_last_submit_msec = Time.get_ticks_msec() - SUBMIT_LOCK_MSEC
	_submit_sent_msec.clear()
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
		# clock frozen behind a center that no longer exists.
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false

func _refresh() -> void:
	if rows == null:
		return
	var focused_action := _focused_action()
	coin_label.text = "金币 %d" % GameState.coins
	summary_label.text = GameState.get_bundle_summary()
	_submit_buttons.clear()
	for child in rows.get_children():
		# A submit button in these rows is still emitting "pressed" while
		# GameState replays its signals into this refresh.
		rows.remove_child(child)
		child.queue_free()
	for raw in GameState.BUNDLE_DEFS:
		var def: Dictionary = raw
		var bundle_id := str(def.get("id", ""))
		var completed := GameState.is_bundle_completed(bundle_id)
		var pending := _is_submit_pending(bundle_id)
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 3)
		box.custom_minimum_size = Vector2(0, 82)
		var title := Label.new()
		title.add_theme_font_size_override("font_size", 17)
		title.add_theme_color_override("font_color", Color(0.26, 0.4, 0.2, 1) if completed else Color(0.34, 0.2, 0.12, 1))
		title.text = "%s · %s%s" % [
			str(def.get("name", "收集包")),
			str(def.get("room", "")),
			"   ✓ 已完成" if completed else "",
		]
		box.add_child(title)
		var req_row := HFlowContainer.new()
		req_row.add_theme_constant_override("h_separation", 8)
		req_row.add_theme_constant_override("v_separation", 4)
		for raw_req in GameState.get_bundle_requirements(bundle_id):
			var req: Dictionary = raw_req
			var r_id := str(req.get("id", ""))
			var need := int(req["need"])
			var donated := int(req.get("donated", need if completed else 0))
			var have := int(req["have"])
			var is_done_slot := completed or donated >= need
			var can_donate := (not is_done_slot) and have > 0 and not NetworkManager.is_client()
			var r_btn := Button.new()
			r_btn.custom_minimum_size = Vector2(0, 28)
			var r_icon_path := GameState.get_item_icon(r_id)
			if not r_icon_path.is_empty() and ResourceLoader.exists(r_icon_path):
				r_btn.icon = load(r_icon_path) as Texture2D
				r_btn.expand_icon = true
				r_btn.add_theme_constant_override("icon_max_width", 20)
			r_btn.add_theme_font_size_override("font_size", 12)
			r_btn.disabled = not can_donate
			var r_st := StyleBoxFlat.new()
			r_st.set_border_width_all(1)
			r_st.set_corner_radius_all(5)
			r_st.content_margin_left = 6
			r_st.content_margin_right = 6
			if is_done_slot:
				r_st.bg_color = Color(0.84, 0.94, 0.82, 1.0)
				r_st.border_color = Color(0.28, 0.56, 0.30, 1.0)
				r_btn.text = "✓ %s %d/%d" % [str(req["name"]), need, need]
			elif can_donate:
				r_st.bg_color = Color(1.0, 0.95, 0.78, 1.0)
				r_st.border_color = Color(0.80, 0.52, 0.16, 1.0)
				r_btn.text = "+投入 %s (%d/%d·包%d)" % [str(req["name"]), donated, need, have]
			else:
				r_st.bg_color = Color(0.94, 0.90, 0.82, 1.0)
				r_st.border_color = Color(0.68, 0.58, 0.46, 0.8)
				r_btn.text = "%s %d/%d" % [str(req["name"]), donated, need]
			r_btn.add_theme_stylebox_override("normal", r_st)
			r_btn.add_theme_stylebox_override("hover", r_st)
			r_btn.add_theme_stylebox_override("disabled", r_st)
			r_btn.add_theme_color_override("font_color", Color(0.22, 0.14, 0.06, 1.0))
			r_btn.add_theme_color_override("font_disabled_color", Color(0.18, 0.42, 0.20, 1.0) if is_done_slot else Color(0.46, 0.34, 0.24, 1.0))
			if can_donate:
				r_btn.pressed.connect(func() -> void:
					GameState.donate_bundle_item(bundle_id, r_id)
					_refresh()
				)
			req_row.add_child(r_btn)
		box.add_child(req_row)
		var unlock_desc := str(def.get("unlock_desc", ""))
		if not unlock_desc.is_empty():
			var u_lbl := Label.new()
			u_lbl.add_theme_font_size_override("font_size", 12)
			u_lbl.add_theme_color_override("font_color", Color(0.18, 0.44, 0.28, 1.0) if completed else Color(0.46, 0.32, 0.18, 1.0))
			u_lbl.text = "%s %s" % ["★ 已解锁：" if completed else "完成解锁：", unlock_desc]
			box.add_child(u_lbl)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var rew_id := str(def.get("item", ""))
		var rew_icon_path := GameState.get_item_icon(rew_id)
		if not rew_icon_path.is_empty() and ResourceLoader.exists(rew_icon_path):
			var rew_ic := TextureRect.new()
			rew_ic.texture = load(rew_icon_path) as Texture2D
			rew_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			rew_ic.custom_minimum_size = Vector2(24, 24)
			rew_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			rew_ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			row.add_child(rew_ic)
		var reward := Label.new()
		reward.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		reward.add_theme_font_size_override("font_size", 13)
		reward.add_theme_color_override("font_color", Color(0.56, 0.34, 0.1, 1))
		reward.text = "奖励：%d 金币 + %s×%d" % [
			int(def.get("coins", 0)),
			str(GameState.ITEM_NAMES.get(rew_id, rew_id)),
			int(def.get("amount", 0)),
		]
		row.add_child(reward)
		var submit := Button.new()
		submit.custom_minimum_size = Vector2(108, 32)
		submit.text = "已完成" if completed else ("提交中…" if pending else "提交收集包")
		submit.disabled = completed or pending or not GameState.is_bundle_ready(bundle_id)
		submit.focus_mode = Control.FOCUS_NONE if submit.disabled else Control.FOCUS_ALL
		submit.pressed.connect(_on_submit.bind(bundle_id))
		_submit_buttons[bundle_id] = submit
		row.add_child(submit)
		box.add_child(row)
		rows.add_child(UiThemeHelper.wrap_row_card(box))
	if not focused_action.is_empty():
		_focus_action(focused_action)


# Which actionable control owns focus right now, so the rebuild that a submit
# (or a synced state change) triggers can hand focus to its replacement instead
# of dropping a keyboard/gamepad player on a freed button.
func _focused_action() -> String:
	if not visible or not is_inside_tree():
		return ""
	var owner := get_viewport().gui_get_focus_owner()
	if owner == null or not is_ancestor_of(owner):
		return ""
	if owner == close_btn:
		return FOCUS_CLOSE
	for raw_id in _submit_buttons.keys():
		if _submit_buttons[raw_id] == owner:
			return str(raw_id)
	return ""


func _focus_action(preferred: String) -> void:
	if not visible or not is_inside_tree():
		return
	var target: Button = null
	if preferred == FOCUS_CLOSE:
		target = close_btn
	elif not preferred.is_empty():
		target = _submit_buttons.get(preferred, null) as Button
	if target == null or target.disabled or target.focus_mode == Control.FOCUS_NONE:
		target = null
		for raw in GameState.BUNDLE_DEFS:
			var def: Dictionary = raw
			var cand: Button = _submit_buttons.get(str(def.get("id", "")), null) as Button
			if cand != null and not cand.disabled and cand.focus_mode != Control.FOCUS_NONE:
				target = cand
				break
	if target == null and close_btn.focus_mode != Control.FOCUS_NONE:
		target = close_btn
	if target == null or target == get_viewport().gui_get_focus_owner():
		return
	target.grab_focus()


func _on_submit(bundle_id: String) -> void:
	if _is_submit_pending(bundle_id):
		# The server still owns this bundle: a second press must not become a
		# second request (the row keeps looking ready until the answer lands).
		return
	# Rows never move, so only the same row can be hit twice by one gesture;
	# a quick click on a different bundle must still go through.
	if bundle_id == _last_submit_id and Time.get_ticks_msec() - _last_submit_msec < SUBMIT_LOCK_MSEC:
		return
	var acted := false
	if NetworkManager.is_client():
		acted = GameState.is_bundle_ready(bundle_id)
		if acted:
			NetworkManager.send_submit_bundle(bundle_id)
			_submit_sent_msec[bundle_id] = Time.get_ticks_msec()
			_schedule_submit_recheck()
	else:
		acted = GameState.submit_bundle(bundle_id)
	if acted:
		_last_submit_id = bundle_id
		_last_submit_msec = Time.get_ticks_msec()
	_refresh()


# True while the server still owes an answer for this bundle. The hold ends the
# moment the verdict moves the bundle (completed, or its ingredients gone from
# the bag) and, for a refusal that moves nothing locally, when the window lapses.
func _is_submit_pending(bundle_id: String) -> bool:
	if not _submit_sent_msec.has(bundle_id):
		return false
	if GameState.is_bundle_completed(bundle_id) or not GameState.is_bundle_ready(bundle_id):
		_submit_sent_msec.erase(bundle_id)
		return false
	if Time.get_ticks_msec() - int(_submit_sent_msec[bundle_id]) >= SUBMIT_REPLY_MSEC:
		_submit_sent_msec.erase(bundle_id)
		return false
	return true


# A refusal changes nothing local, so no signal would repaint the row when the
# hold lapses: re-render once, off the clock.
func _schedule_submit_recheck() -> void:
	if _tree == null:
		return
	var timer := _tree.create_timer(SUBMIT_REPLY_MSEC / 1000.0, true, false, true)
	timer.timeout.connect(_refresh)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	# ui_cancel is the gamepad B button (pause_menu only has Esc / Start).
	var key_b: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_B
	if event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel") or key_b:
		_close()
		get_viewport().set_input_as_handled()
