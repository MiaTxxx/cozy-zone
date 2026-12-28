extends CanvasLayer

@onready var title_label: Label = $Root/Panel/Margin/VBox/Header/TitleLabel
@onready var coin_label: Label = $Root/Panel/Margin/VBox/Header/CoinLabel
@onready var available_rows: VBoxContainer = $Root/Panel/Margin/VBox/AvailableTitle/AvailableRows
@onready var active_header: Label = $Root/Panel/Margin/VBox/ActiveHeader
@onready var active_scroll: ScrollContainer = $Root/Panel/Margin/VBox/ActiveScroll
@onready var active_rows: VBoxContainer = $Root/Panel/Margin/VBox/ActiveScroll/ActiveRows
@onready var hint_label: Label = $Root/Panel/Margin/VBox/HintLabel
@onready var close_btn: Button = $Root/Panel/Margin/VBox/Header/CloseButton

# Accepting rebuilds the row list in place, so the second click of a double click
# lands on the button that moved up into that slot and silently accepts the next
# quest too. A short lock keeps one gesture to exactly one quest.
const ACCEPT_LOCK_MSEC := 300
# A co-op accept is local-first: the panel moves the commission and uploads one
# personal snapshot. The server accepts three of those per 10 s and every ended
# dialogue spends one, so an accept can be dropped outright; the next personal
# delta then rewrites active_quests from the pre-accept record. This is how long
# we keep the taken commission around to put it back when that happens.
const ACCEPT_REPLY_MSEC := 5000
# One keyboard/gamepad tap of the journal list.
const SCROLL_STEP := 56

# "board" is the physical market board (accept buttons); "journal" is the
# anywhere hotkey view (J / the HUD button). The journal must not accept: the
# HUD hint advertises it as a place to *read* today's commissions, and letting
# it hand out contracts turned a log into a remote shop counter.
var _mode := "board"
var _last_accept_msec := -ACCEPT_LOCK_MSEC
# Accepting rebuilds the rows (accept_quest emits state_changed), which frees
# the button the player just pressed: focus fell to nothing, so the second A
# press of a gamepad session did nothing at all.
var _accept_buttons: Array[Button] = []
var _focus_slot := 0
# Commissions taken on a co-op client whose upload has not been echoed yet:
# quest id -> {"quest": Dictionary (pre-accept copy), "msec": int}.
var _pending_accepts: Dictionary = {}
# Only we may undo the pause we set: closing a stacked board must never resume
# the world behind another overlay.
var _paused_world := false
# What open_*() actually took: a server drop flips the client to single player
# while the panel is open, and a close that asks the mode now then leaks the
# modal key, blocking every overlay for the rest of the session.
var _modal_open := false
var _tree: SceneTree = null
var _story_banner: Control = null
var _story_banner_lbl: Label = null
var _story_photo_btn: Button = null
var _neighbor_toggle_btn: Button = null
var _neighbor_scroll: ScrollContainer = null
var _neighbor_rows: VBoxContainer = null
var _show_neighbors: bool = false


func _ready() -> void:
	preload("res://scripts/ui/harvest_skin.gd").paper($Root/Panel)
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tree = get_tree()
	close_btn.pressed.connect(_close)
	GameState.state_changed.connect(func() -> void:
		if visible:
			_refresh()
	)


func open_shop() -> void:
	open_board("board")


func open_board(mode: String = "board") -> void:
	if visible:
		return
	if get_tree().paused or GameState.has_open_modal():
		# Another overlay (shop, fishing, chat, pause menu) already owns the
		# screen. Stacking here used to leave the world paused behind the second
		# board after the first one closed. Callers instantiate us per trigger,
		# so a refused board frees itself instead of lingering invisible.
		queue_free()
		return
	visible = true
	_mode = "journal" if mode == "journal" else "board"
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, true)
		_modal_open = true
	else:
		_paused_world = true
		get_tree().paused = true
	_last_accept_msec = Time.get_ticks_msec() - ACCEPT_LOCK_MSEC
	_refresh()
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
		# Freed without _close (scene swap): never leave the world frozen.
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false

func _clear(node: Node) -> void:
	for child in node.get_children():
		# The button that opened this refresh is still emitting "pressed" inside
		# this subtree: free() is refused/mid-signal there ("Object is locked"),
		# leaving duplicated rows. Detach now, delete at frame end.
		node.remove_child(child)
		child.queue_free()


func _quest_reward_text(q: Dictionary) -> String:
	# Local daily quests carry reward_coins/reward_item/reward_amount. The
	# multiplayer server record only carries a coin `reward`, so the shared
	# GameState helper would print "0金币 + ×0" for every online quest.
	if q.has("reward_item") or q.has("reward_coins"):
		return GameState.get_quest_reward_text(q)
	var coins := maxi(0, int(q.get("reward", 0)))
	return "%d金币" % coins if coins > 0 else "无奖励"


func _quest_done(q: Dictionary) -> bool:
	# The server record marks a finished quest "ready" instead of "completed".
	var status := str(q.get("status", "active"))
	return status == "completed" or status == "ready"


func _quest_line(q: Dictionary) -> String:
	var status := str(q.get("status", "active"))
	var done := _quest_done(q)
	var is_available := status == "available"
	# Server records name the goal "goal"; local quests use "target".
	var target := maxi(1, int(q.get("target", q.get("goal", 1))))
	var progress := clampi(int(q.get("progress", 0)), 0, target)
	var tag := "已完成" if done else ("可接取" if is_available else "进行中")
	var progress_text := "" if is_available else "   进度 %d/%d" % [progress, target]
	return "%s%s · %s\n%s%s   奖励 %s" % [
		"✓ " if done else "",
		tag,
		str(q.get("title", "委托")),
		str(q.get("desc", "")),
		progress_text,
		_quest_reward_text(q),
	]


func _journal_order() -> Array:
	# Completed rows are kept as history but must not push today's work below
	# the fold of the journal scroll.
	var running: Array = []
	var history: Array = []
	for raw in GameState.active_quests:
		var q: Dictionary = raw
		if _quest_done(q):
			history.append(q)
		else:
			running.append(q)
	running.append_array(history)
	return running


func _ensure_story_banner() -> void:
	if _story_banner != null and is_instance_valid(_story_banner):
		return
	var vbox := get_node_or_null("Root/Panel/Margin/VBox") as VBoxContainer
	if vbox == null:
		return
	var box_inner := VBoxContainer.new()
	box_inner.add_theme_constant_override("separation", 6)
	_story_banner_lbl = Label.new()
	_story_banner_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_story_banner_lbl.add_theme_font_size_override("font_size", 14)
	_story_banner_lbl.add_theme_color_override("font_color", Color(0.46, 0.24, 0.08, 1))
	box_inner.add_child(_story_banner_lbl)
	var btn_bar := HBoxContainer.new()
	btn_bar.add_theme_constant_override("separation", 8)
	_story_photo_btn = Button.new()
	_story_photo_btn.text = "查看年度合影"
	_story_photo_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_story_photo_btn.visible = false
	_story_photo_btn.pressed.connect(func() -> void:
		var pm := preload("res://scripts/ui/year_photo_modal.gd").new()
		get_tree().root.add_child(pm)
		pm.call("open_modal")
	)
	btn_bar.add_child(_story_photo_btn)
	_neighbor_toggle_btn = Button.new()
	_neighbor_toggle_btn.text = "山谷邻里动态 (14)"
	_neighbor_toggle_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_neighbor_toggle_btn.pressed.connect(func() -> void:
		_show_neighbors = not _show_neighbors
		_refresh()
	)
	btn_bar.add_child(_neighbor_toggle_btn)
	box_inner.add_child(btn_bar)
	_story_banner = UiThemeHelper.wrap_row_card(box_inner)
	_story_banner.name = "StoryActBanner"
	vbox.add_child(_story_banner)
	vbox.move_child(_story_banner, mini(1, vbox.get_child_count() - 1))
	_neighbor_scroll = ScrollContainer.new()
	_neighbor_scroll.name = "NeighborDirectoryScroll"
	_neighbor_scroll.custom_minimum_size = Vector2(0, 128)
	_neighbor_scroll.visible = false
	_neighbor_rows = VBoxContainer.new()
	_neighbor_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_neighbor_rows.add_theme_constant_override("separation", 4)
	_neighbor_scroll.add_child(_neighbor_rows)
	vbox.add_child(_neighbor_scroll)
	vbox.move_child(_neighbor_scroll, mini(2, vbox.get_child_count() - 1))


func _refresh() -> void:
	if available_rows == null:
		return
	_reconcile_pending_accepts()
	var is_board := _mode == "board"
	title_label.text = "风车集市 · 委托板" if is_board else "任务日志 · 委托与进度"
	active_header.text = "进行中的委托" if is_board else "委托进度与历史"
	coin_label.text = "金币 %d" % GameState.coins
	_capture_focus_slot()
	_accept_buttons.clear()
	_clear(available_rows)
	_clear(active_rows)
	if not is_board:
		_ensure_story_banner()
		var cat := preload("res://scripts/utils/story_event_catalog.gd")
		var summary: Dictionary = cat.get_year_journal_summary(GameState)
		if bool(summary.get("finale_done", false)):
			var hl: Array = summary.get("highlights", [])
			var hl_txt := ("\n" + " · ".join(hl.slice(0, 4))) if not hl.is_empty() else ""
			_story_banner_lbl.text = "★ 《四季手账》年度纪念页\n%s%s" % [str(summary.get("summary_line", "")), hl_txt]
			if _story_photo_btn != null:
				_story_photo_btn.visible = true
		else:
			if _story_photo_btn != null:
				_story_photo_btn.visible = bool(GameState.public_facilities.get("year_epilogue_photo", false))
			var goal: Dictionary = cat.get_active_primary_goal(GameState)
			var prog := str(goal.get("progress_text", ""))
			var prog_line := ("   [%s]" % prog) if not prog.is_empty() else ""
			var vr := preload("res://scripts/utils/valley_routines_service.gd")
			var order_line := vr.get_order_status_line(GameState)
			var duty_line := ""
			if vr.is_duty_roster_unlocked(GameState):
				var duty: Dictionary = vr.get_today_station_duty(GameState)
				duty_line = "今日轮值：%s%s" % [str(duty.get("label", "")), "（你的值班日）" if bool(duty.get("is_player_day", false)) else ""]
			var extra_parts: Array[String] = []
			if not duty_line.is_empty():
				extra_parts.append(duty_line)
			if not order_line.is_empty():
				extra_parts.append(order_line)
			var opts: Array = cat.get_optional_goals(GameState)
			var opt_parts: Array[String] = []
			for o in opts:
				opt_parts.append("%s（%s）" % [str(o.get("title", "")), str(o.get("hint", ""))])
			var opt_line := ("\n可选：" + " · ".join(opt_parts)) if not opt_parts.is_empty() else ""
			var extra_line := ("\n" + " ｜ ".join(extra_parts)) if not extra_parts.is_empty() else ""
			_story_banner_lbl.text = "★ 当前[%s]：%s（%s）%s\n%s%s%s" % [
				str(goal.get("code", "主线")), str(goal.get("title", "")), str(goal.get("location", "山谷")),
				prog_line, str(goal.get("hint", "")), opt_line, extra_line
			]
		_story_banner.visible = true
	elif _story_banner != null:
		_story_banner.visible = false
	var avail: Array = GameState.available_quests
	if avail.is_empty():
		var none_lbl := Label.new()
		none_lbl.text = "今日的委托已经全部接下或完成，明天再来看看吧。"
		none_lbl.add_theme_font_size_override("font_size", 16)
		none_lbl.add_theme_color_override("font_color", Color(0.42, 0.32, 0.24, 1))
		available_rows.add_child(none_lbl)
	for raw in avail:
		var q: Dictionary = raw
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.custom_minimum_size = Vector2(0, 58)
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 16)
		lbl.add_theme_color_override("font_color", Color(0.3, 0.22, 0.14, 1))
		lbl.text = _quest_line(q)
		row.add_child(lbl)
		# Only the physical board hands out contracts. The journal still lists
		# today's commissions (the HUD hint sends players here to read them) but
		# accepting from anywhere bypassed walking to the market.
		if is_board:
			var btn := Button.new()
			btn.custom_minimum_size = Vector2(96, 40)
			btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			# Every control on this panel used to be FOCUS_NONE: the board opened,
			# read fine, and could never hand out a commission to a keyboard or
			# gamepad player.
			btn.focus_mode = Control.FOCUS_ALL
			btn.text = "接受"
			btn.pressed.connect(_on_accept.bind(str(q.get("id", ""))))
			_accept_buttons.append(btn)
			row.add_child(btn)
		available_rows.add_child(UiThemeHelper.wrap_row_card(row))
	if GameState.active_quests.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "还没有接受任何委托。"
		empty_lbl.add_theme_font_size_override("font_size", 16)
		empty_lbl.add_theme_color_override("font_color", Color(0.42, 0.32, 0.24, 1))
		active_rows.add_child(empty_lbl)
	for raw in _journal_order():
		var q: Dictionary = raw
		var lbl := Label.new()
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 15)
		lbl.add_theme_color_override("font_color", Color(0.26, 0.4, 0.2, 1) if _quest_done(q) else Color(0.34, 0.24, 0.16, 1))
		lbl.text = _quest_line(q)
		active_rows.add_child(UiThemeHelper.wrap_row_card(lbl))
	if not is_board and _neighbor_scroll != null and _neighbor_rows != null:
		_clear(_neighbor_rows)
		_neighbor_scroll.visible = _show_neighbors
		if _neighbor_toggle_btn != null:
			_neighbor_toggle_btn.text = "收起邻里动态" if _show_neighbors else "山谷邻里动态 (14)"
		if _show_neighbors:
			for info in GameState.get_valley_npc_directory():
				var d_lbl := Label.new()
				d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				d_lbl.add_theme_font_size_override("font_size", 13)
				d_lbl.add_theme_color_override("font_color", Color(0.36, 0.24, 0.14, 1))
				d_lbl.text = "%s（♥%d） · %s（%s）\n%s" % [
					str(info.get("name", "")),
					int(info.get("hearts", 0)),
					str(info.get("scene_name", "")),
					str(info.get("activity", "")),
					str(info.get("relation_note", "")),
				]
				_neighbor_rows.add_child(UiThemeHelper.wrap_row_card(d_lbl))
	elif _neighbor_scroll != null:
		_neighbor_scroll.visible = false
	hint_label.text = ("完成即领奖 · ↑↓ 选择    A / Enter 接受    B / Esc 关闭"
		if is_board else "到风车集市委托板接取 · ↑↓ 滚动    B / Esc 关闭")
	_restore_focus()


func _capture_focus_slot() -> void:
	# Remember which commission row the player is actually on before the list is
	# rebuilt underneath them, so focus does not jump back to the first one.
	if not is_inside_tree():
		return
	var focused := get_viewport().gui_get_focus_owner()
	if focused == null:
		return
	var idx := _accept_buttons.find(focused)
	if idx >= 0:
		_focus_slot = idx


func _restore_focus() -> void:
	# Journal mode stays unfocusable on purpose: its arrows scroll the log and
	# B / Esc closes it. On the board, hand focus to an accept button whenever no
	# control owns it (open, or after a rebuild freed the pressed one). Never
	# steal focus from a control that is still alive.
	if _mode != "board" or _accept_buttons.is_empty():
		return
	if not visible or not is_inside_tree():
		return
	if get_viewport().gui_get_focus_owner() != null:
		return
	var slot := clampi(_focus_slot, 0, _accept_buttons.size() - 1)
	var target := _accept_buttons[slot]
	if is_instance_valid(target) and target.is_inside_tree():
		target.grab_focus()


func _find_quest(quests: Array, quest_id: String) -> Dictionary:
	for raw in quests:
		if typeof(raw) == TYPE_DICTIONARY and str((raw as Dictionary).get("id", "")) == quest_id:
			return raw as Dictionary
	return {}


func _reconcile_pending_accepts() -> void:
	# A local-first accept that the server never stored is undone by the next
	# personal delta: active_quests is rewritten without the commission and, since
	# this panel already removed it, available_quests no longer has it either. The
	# commission then vanishes from the board and the journal for the whole day.
	# Within the reply window, put it back so the player can simply take it again.
	if _pending_accepts.is_empty():
		return
	var now := Time.get_ticks_msec()
	for raw_id in _pending_accepts.keys():
		var qid := str(raw_id)
		var rec: Dictionary = _pending_accepts[raw_id]
		if now - int(rec.get("msec", 0)) > ACCEPT_REPLY_MSEC:
			# The server has had time to echo the accept; trust whatever it says.
			_pending_accepts.erase(raw_id)
			continue
		if not _find_quest(GameState.active_quests, qid).is_empty():
			continue
		if not _find_quest(GameState.available_quests, qid).is_empty():
			# Already offered again (another client path restored it); nothing to do.
			_pending_accepts.erase(raw_id)
			continue
		var restored: Dictionary = (rec.get("quest", {}) as Dictionary).duplicate(true)
		restored["status"] = "available"
		restored["progress"] = 0
		GameState.available_quests.append(restored)
		_pending_accepts.erase(raw_id)
		# The undone gesture must not eat the next press of the recovered row.
		_last_accept_msec = Time.get_ticks_msec() - ACCEPT_LOCK_MSEC
		GameState.toast_requested.emit("网络不稳定，委托「%s」没能交给服务器，已放回委托板" % str(restored.get("title", "")))


func _on_accept(quest_id: String) -> void:
	if Time.get_ticks_msec() - _last_accept_msec < ACCEPT_LOCK_MSEC:
		return
	# accept_quest() mutates the offered record in place, so keep the pre-accept
	# copy for _reconcile_pending_accepts() before handing it over.
	var queued := _find_quest(GameState.available_quests, quest_id).duplicate(true)
	if GameState.accept_quest(quest_id):
		_last_accept_msec = Time.get_ticks_msec()
		# accept_quest emits state_changed, which rebuilds the rows already;
		# refreshing here again tore the pressed button down twice per click.
		# Online the server must learn about the acceptance, or the board keeps
		# re-offering it and the server-side copy never advances.
		if NetworkManager.is_client():
			if not queued.is_empty():
				_pending_accepts[quest_id] = {"quest": queued, "msec": Time.get_ticks_msec()}
			NetworkManager.push_local_personal_snapshot()
		return
	_refresh()


func _scroll_by(delta: int) -> void:
	# Every row is FOCUS_NONE (labels, not selectable cards), so the scroll
	# container never follows keyboard focus: a gamepad or arrow-key player had
	# no way past the first screenful of a long journal.
	var bar := active_scroll.get_v_scroll_bar()
	var limit := maxi(0, int(bar.max_value - bar.page))
	active_scroll.scroll_vertical = clampi(active_scroll.scroll_vertical + delta, 0, limit)
	get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	# ui_cancel also covers the gamepad B button (pause_menu only has Start);
	# the hint advertised "B" and gamepad players could not close the panel.
	if event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel"):
		_close()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_B or event.keycode == KEY_J):
		_close()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_down"):
		_scroll_by(SCROLL_STEP)
	elif event.is_action_pressed("ui_up"):
		_scroll_by(-SCROLL_STEP)
	elif event.is_action_pressed("ui_page_down"):
		_scroll_by(maxi(SCROLL_STEP, int(active_scroll.size.y) - SCROLL_STEP))
	elif event.is_action_pressed("ui_page_up"):
		_scroll_by(-maxi(SCROLL_STEP, int(active_scroll.size.y) - SCROLL_STEP))
