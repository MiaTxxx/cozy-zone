class_name MailboxModal
extends CanvasLayer

const MailCatalogScript := preload("res://scripts/utils/mail_catalog.gd")

var _paused_world: bool = false
var _modal_open: bool = false
var _tree: SceneTree = null
var _list_box: VBoxContainer = null
var _selected_id: String = ""
var _hdr_lbl: Label = null
var _body_lbl: Label = null
var _sender_lbl: Label = null
var _claim_btn: Button = null


func _ready() -> void:
	name = "MailboxModal"
	layer = 60
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tree = get_tree()
	_build_ui()


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var dim := ColorRect.new()
	dim.color = Color(0.08, 0.05, 0.03, 0.58)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -410.0
	panel.offset_right = 410.0
	panel.offset_top = -255.0
	panel.offset_bottom = 255.0
	preload("res://scripts/ui/harvest_skin.gd").paper(panel)
	root.add_child(panel)

	var margin := MarginContainer.new()
	for s in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + s, 18)
	panel.add_child(margin)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	margin.add_child(outer)

	var top := HBoxContainer.new()
	outer.add_child(top)
	var title := Label.new()
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.text = "橡木信箱 · 山谷来信"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.24, 0.13, 0.06, 1.0))
	top.add_child(title)
	var close_btn := Button.new()
	close_btn.text = "关闭"
	close_btn.custom_minimum_size = Vector2(74, 34)
	close_btn.pressed.connect(_close)
	top.add_child(close_btn)

	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 14)
	outer.add_child(split)

	# Left mail list
	var left_scroll := ScrollContainer.new()
	left_scroll.custom_minimum_size = Vector2(265, 0)
	left_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_child(left_scroll)
	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 6)
	left_scroll.add_child(_list_box)

	# Right letter paper
	var paper := PanelContainer.new()
	paper.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	paper.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var pst := StyleBoxFlat.new()
	pst.bg_color = Color(1.0, 0.98, 0.92, 1.0)
	pst.border_color = Color(0.76, 0.62, 0.40, 0.9)
	pst.set_border_width_all(2)
	pst.set_corner_radius_all(8)
	for s in ["left", "right", "top", "bottom"]:
		pst.set("content_margin_" + s, 16)
	paper.add_theme_stylebox_override("panel", pst)
	split.add_child(paper)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 10)
	paper.add_child(pv)

	_hdr_lbl = Label.new()
	_hdr_lbl.add_theme_font_size_override("font_size", 18)
	_hdr_lbl.add_theme_color_override("font_color", Color(0.24, 0.13, 0.06, 1.0))
	pv.add_child(_hdr_lbl)

	_sender_lbl = Label.new()
	_sender_lbl.add_theme_font_size_override("font_size", 13)
	_sender_lbl.add_theme_color_override("font_color", Color(0.52, 0.34, 0.18, 1.0))
	pv.add_child(_sender_lbl)

	var body_scroll := ScrollContainer.new()
	body_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pv.add_child(body_scroll)

	_body_lbl = Label.new()
	_body_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_lbl.add_theme_font_size_override("font_size", 15)
	_body_lbl.add_theme_color_override("font_color", Color(0.26, 0.18, 0.11, 1.0))
	body_scroll.add_child(_body_lbl)

	_claim_btn = Button.new()
	_claim_btn.custom_minimum_size = Vector2(0, 42)
	_claim_btn.pressed.connect(_on_claim)
	pv.add_child(_claim_btn)


func open_mailbox() -> void:
	if visible:
		return
	if get_tree().paused or GameState.has_open_modal():
		queue_free()
		return
	GameState.check_and_deliver_daily_mail(false)
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, true)
		_modal_open = true
	else:
		_paused_world = true
		get_tree().paused = true
	if _selected_id.is_empty() and not GameState.received_mails.is_empty():
		_selected_id = str(GameState.received_mails[GameState.received_mails.size() - 1])
	_refresh()
	AudioManager.play_sfx("dialogue_open", 0.98, 1.05, -3.0)


func _refresh() -> void:
	for ch in _list_box.get_children():
		_list_box.remove_child(ch)
		ch.queue_free()

	var mails: Array = GameState.received_mails.duplicate()
	mails.reverse()
	if mails.is_empty():
		_hdr_lbl.text = "信箱空空如也"
		_sender_lbl.text = ""
		_body_lbl.text = "暂时还没有收到新的来信。每天清晨多来看看吧！"
		_claim_btn.visible = false
		return

	if _selected_id.is_empty() or not (_selected_id in mails):
		_selected_id = str(mails[0])

	for raw_id in mails:
		var mid := str(raw_id)
		var m: Dictionary = MailCatalogScript.get_letter(mid)
		if m.is_empty():
			continue
		var unread := not bool(GameState.read_mails.get(mid, false))
		var has_unclaimed := _has_attachment(m) and not bool(GameState.claimed_mails.get(mid, false))
		var btn := Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0, 52)
		var dot := "● " if (unread or has_unclaimed) else "   "
		var sender := GameState.format_story_text(str(m.get("sender_name", "邻居")))
		btn.text = "%s%s\n   来自：%s" % [dot, str(m.get("title", "来信")), sender]
		btn.pressed.connect(_select_mail.bind(mid))
		_list_box.add_child(btn)

	GameState.mark_mail_read(_selected_id)
	var cur: Dictionary = MailCatalogScript.get_letter(_selected_id)
	_hdr_lbl.text = str(cur.get("title", "来信"))
	_sender_lbl.text = "寄信人：%s" % GameState.format_story_text(str(cur.get("sender_name", "山谷邻居")))
	_body_lbl.text = GameState.format_story_text(str(cur.get("body", "")))

	if _has_attachment(cur):
		_claim_btn.visible = true
		var claimed := bool(GameState.claimed_mails.get(_selected_id, false))
		_claim_btn.disabled = claimed
		_claim_btn.text = "✓ 已领取随信附赠" if claimed else ("收取随信附赠：" + _attachment_summary(cur))
	else:
		_claim_btn.visible = false


func _has_attachment(m: Dictionary) -> bool:
	return int(m.get("reward_coins", 0)) > 0 or not (m.get("reward_items", {}) as Dictionary).is_empty() or not str(m.get("unlock_tool", "")).is_empty() or not str(m.get("unlock_recipe", "")).is_empty()


func _attachment_summary(m: Dictionary) -> String:
	var parts: Array[String] = []
	var c := int(m.get("reward_coins", 0))
	if c > 0:
		parts.append("%dG" % c)
	var ut := str(m.get("unlock_tool", ""))
	if not ut.is_empty():
		parts.append("工具[%s]" % str(GameState.TOOL_META.get(ut, {}).get("name", ut)))
	var ur := str(m.get("unlock_recipe", ""))
	if not ur.is_empty():
		parts.append("新食谱")
	var items: Dictionary = m.get("reward_items", {})
	for k in items.keys():
		parts.append("%s×%d" % [str(GameState.ITEM_NAMES.get(k, k)), int(items[k])])
	return " · ".join(parts)


func _select_mail(mid: String) -> void:
	_selected_id = mid
	AudioManager.play_sfx("ui_click", 0.96, 1.04)
	_refresh()


func _on_claim() -> void:
	var res := GameState.claim_mail_attachment(_selected_id)
	if bool(res.get("ok", false)):
		AudioManager.play_sfx("affection_up", 1.0, 1.06)
	_refresh()


func _input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		_close()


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
	queue_free()


func _exit_tree() -> void:
	if _modal_open:
		_modal_open = false
		GameState.set_modal_open(name, false)
	if _paused_world and is_instance_valid(_tree):
		_paused_world = false
		_tree.paused = false
