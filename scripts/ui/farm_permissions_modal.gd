extends CanvasLayer

# Private Farm Permissions & Harvest Split Configuration Modal (M2).

const MODAL_KEY := "farm_permissions"

var _body: VBoxContainer = null
var _mode_btns: Dictionary = {}
var _status_lbl: Label = null
var _preview_dialog: PanelContainer = null
var _preview_lbl: Label = null
var _preview_friend_uid: String = ""
var _farm_view: Dictionary = {}


func _ready() -> void:
	layer = 64
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	if not NetworkManager.private_farm_synced.is_connected(_on_farm_synced):
		NetworkManager.private_farm_synced.connect(_on_farm_synced)
	if not NetworkManager.social_synced.is_connected(_on_social_synced):
		NetworkManager.social_synced.connect(_on_social_synced)
	if not NetworkManager.chest_liquidation_preview_received.is_connected(_on_liquidation_preview):
		NetworkManager.chest_liquidation_preview_received.connect(_on_liquidation_preview)


func _exit_tree() -> void:
	if visible:
		GameState.set_modal_open(MODAL_KEY, false)
	if NetworkManager.private_farm_synced.is_connected(_on_farm_synced):
		NetworkManager.private_farm_synced.disconnect(_on_farm_synced)
	if NetworkManager.social_synced.is_connected(_on_social_synced):
		NetworkManager.social_synced.disconnect(_on_social_synced)
	if NetworkManager.chest_liquidation_preview_received.is_connected(_on_liquidation_preview):
		NetworkManager.chest_liquidation_preview_received.disconnect(_on_liquidation_preview)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause_menu") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE):
		close()
		get_viewport().set_input_as_handled()


func open_permissions() -> void:
	open_modal()


func open_modal(initial_farm_view: Dictionary = {}) -> void:
	visible = true
	GameState.set_modal_open(MODAL_KEY, true)
	_farm_view = initial_farm_view.duplicate(true) if not initial_farm_view.is_empty() else NetworkManager.cached_farm_config.duplicate(true)
	if NetworkManager.is_client():
		NetworkManager.send_farm_config("get", {})
		NetworkManager.send_social_refresh()
	_refresh()


func close() -> void:
	if _preview_dialog != null:
		_preview_dialog.visible = false
	visible = false
	GameState.set_modal_open(MODAL_KEY, false)
	queue_free()


func _panel_style(bg: Color, border: Color) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(2)
	st.set_corner_radius_all(10)
	st.content_margin_left = 12
	st.content_margin_right = 12
	st.content_margin_top = 8
	st.content_margin_bottom = 8
	return st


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
	panel.offset_left = -490.0
	panel.offset_right = 490.0
	panel.offset_top = -305.0
	panel.offset_bottom = 305.0
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.98, 0.94, 0.85, 1.0), Color(0.46, 0.28, 0.14, 1.0)))
	root.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)
	var title := Label.new()
	title.text = "私人农场权限与收获分成"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", Color(0.28, 0.16, 0.08, 1.0))
	header.add_child(title)
	var close_btn := Button.new()
	close_btn.text = "关闭"
	close_btn.custom_minimum_size = Vector2(76, 32)
	close_btn.pressed.connect(close)
	header.add_child(close_btn)

	# Access Mode selector
	var mode_card := PanelContainer.new()
	mode_card.add_theme_stylebox_override("panel", _panel_style(Color(0.94, 0.89, 0.77, 1.0), Color(0.66, 0.50, 0.30, 1.0)))
	vbox.add_child(mode_card)
	var mvb := VBoxContainer.new()
	mvb.add_theme_constant_override("separation", 6)
	mode_card.add_child(mvb)
	var mlbl := Label.new()
	mlbl.text = "进门访问模式（与浇水/种植/收获等操作权限独立控制；禁止访问仅暂停通行权，重新开放后自动恢复）"
	mlbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mlbl.add_theme_font_size_override("font_size", 13)
	mlbl.add_theme_color_override("font_color", Color(0.36, 0.22, 0.10, 1.0))
	mvb.add_child(mlbl)
	var mrow := HBoxContainer.new()
	mrow.add_theme_constant_override("separation", 8)
	mvb.add_child(mrow)
	for md in [["open_friends", "好友自由访问"], ["apply", "申请访问（默认）"], ["invite_only", "仅限邀请"], ["closed", "禁止访问"]]:
		var b := Button.new()
		b.text = md[1]
		b.custom_minimum_size = Vector2(150, 32)
		b.pressed.connect(func() -> void:
			_set_access_mode(md[0])
		)
		mrow.add_child(b)
		_mode_btns[md[0]] = b

	_status_lbl = Label.new()
	_status_lbl.add_theme_font_size_override("font_size", 13)
	_status_lbl.add_theme_color_override("font_color", Color(0.24, 0.42, 0.24, 1.0))
	vbox.add_child(_status_lbl)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)
	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 10)
	scroll.add_child(_body)

	# Liquidation preview confirmation overlay
	_preview_dialog = PanelContainer.new()
	_preview_dialog.visible = false
	_preview_dialog.set_anchors_preset(Control.PRESET_CENTER)
	_preview_dialog.offset_left = -280.0
	_preview_dialog.offset_right = 280.0
	_preview_dialog.offset_top = -170.0
	_preview_dialog.offset_bottom = 170.0
	_preview_dialog.add_theme_stylebox_override("panel", _panel_style(Color(0.99, 0.96, 0.89, 1.0), Color(0.72, 0.30, 0.16, 1.0)))
	root.add_child(_preview_dialog)
	var pvb := VBoxContainer.new()
	pvb.add_theme_constant_override("separation", 10)
	_preview_dialog.add_child(pvb)
	var pt := Label.new()
	pt.text = "解除共享并清算双人仓库"
	pt.add_theme_font_size_override("font_size", 18)
	pt.add_theme_color_override("font_color", Color(0.55, 0.18, 0.10, 1.0))
	pvb.add_child(pt)
	_preview_lbl = Label.new()
	_preview_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_preview_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_preview_lbl.add_theme_font_size_override("font_size", 13)
	_preview_lbl.add_theme_color_override("font_color", Color(0.26, 0.16, 0.08, 1.0))
	pvb.add_child(_preview_lbl)
	var pbrow := HBoxContainer.new()
	pbrow.alignment = BoxContainer.ALIGNMENT_END
	pbrow.add_theme_constant_override("separation", 10)
	pvb.add_child(pbrow)
	var cancel_p := Button.new()
	cancel_p.text = "取消"
	cancel_p.pressed.connect(func() -> void:
		_preview_dialog.visible = false
	)
	pbrow.add_child(cancel_p)
	var ok_p := Button.new()
	ok_p.text = "确认解除并清算至双方待领箱"
	ok_p.pressed.connect(func() -> void:
		_preview_dialog.visible = false
		if not _preview_friend_uid.is_empty():
			NetworkManager.send_farm_config("execute_liquidation", {"friend_uid": _preview_friend_uid})
	)
	pbrow.add_child(ok_p)


func _set_access_mode(m: String) -> void:
	var acc: Dictionary = _farm_view.get("access", {})
	acc["mode"] = m
	_farm_view["access"] = acc
	if NetworkManager.is_client():
		NetworkManager.send_farm_config("set_access_mode", {"mode": m})
	_refresh()


func _on_farm_synced(_owner_uid: String, farm_view: Dictionary) -> void:
	if bool(farm_view.get("is_owner", false)):
		_farm_view = farm_view.duplicate(true)
		_refresh()


func _on_social_synced(_snap: Dictionary) -> void:
	_refresh()


func _on_liquidation_preview(_owner_uid: String, friend_uid: String, preview: Dictionary) -> void:
	_preview_friend_uid = friend_uid
	if _preview_dialog == null or _preview_lbl == null:
		return
	var o_items: Dictionary = preview.get("owner_items", {})
	var f_items: Dictionary = preview.get("friend_items", {})
	var lines: Array[String] = ["解除共享后，个人存入物品原路退回，共同收成平分（奇数多出的 1 件归农场主人），全部发送至双方个人待领箱："]
	lines.append("• 农场主人将收到：" + _fmt_items(o_items))
	lines.append("• 好友将收到：" + _fmt_items(f_items))
	_preview_lbl.text = "\n".join(lines)
	_preview_dialog.visible = true


func _fmt_items(d: Dictionary) -> String:
	if d.is_empty():
		return "（无物品）"
	var parts: Array[String] = []
	for k in d.keys():
		parts.append("%s ×%d" % [str(GameState.ITEM_NAMES.get(str(k), str(k))), int(d[k])])
	return "、".join(parts)


func _refresh() -> void:
	if _body == null:
		return
	for ch in _body.get_children():
		ch.queue_free()
	var acc: Dictionary = _farm_view.get("access", {"mode": "apply", "permanent_passes": []})
	var cur_mode := str(acc.get("mode", "apply"))
	var passes: Array = acc.get("permanent_passes", [])
	for mk in _mode_btns.keys():
		var b: Button = _mode_btns[mk]
		b.modulate = Color(1.0, 0.92, 0.65, 1.0) if mk == cur_mode else Color.WHITE
	_status_lbl.text = "当前模式：%s  ·  离线作物跨季保护已开启（连续空服最多推进 3 个游戏日）" % cur_mode

	var friends: Array = NetworkManager.cached_social_snapshot.get("friends", [])
	if friends.is_empty():
		var empty := Label.new()
		empty.text = "暂无好友。先在「好友」面板通过好友码或昵称添加好友，即可分别配置串门与收获分成规则。"
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.add_theme_font_size_override("font_size", 14)
		empty.add_theme_color_override("font_color", Color(0.45, 0.34, 0.22, 1.0))
		_body.add_child(empty)
		return

	var all_fperms: Dictionary = _farm_view.get("friend_perms", {})
	var all_rules: Dictionary = _farm_view.get("harvest_rules", {})
	var owner_uid := str(_farm_view.get("owner_uid", GameState.local_player_uid))

	for raw in friends:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var fr := raw as Dictionary
		var fuid := str(fr.get("player_uid", fr.get("uid", "")))
		var fname := str(fr.get("display_name", fr.get("name", "好友")))
		var fcode := str(fr.get("friend_code", ""))
		var perms: Dictionary = all_fperms.get(fuid, {
			"can_visit": true, "can_water": true, "can_plant": false,
			"can_harvest": false, "can_decorate": false, "allow_offline": false,
		})
		var rule: Dictionary = all_rules.get(fuid, {"mode": "proxy", "visitor_pct": 0})
		var has_pass := fuid in passes

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _panel_style(Color(0.95, 0.91, 0.82, 1.0), Color(0.68, 0.52, 0.34, 1.0)))
		_body.add_child(card)
		var cvb := VBoxContainer.new()
		cvb.add_theme_constant_override("separation", 6)
		card.add_child(cvb)

		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 8)
		cvb.add_child(top)
		var nlbl := Label.new()
		nlbl.text = "%s  (%s)" % [fname, fcode]
		nlbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nlbl.add_theme_font_size_override("font_size", 15)
		nlbl.add_theme_color_override("font_color", Color(0.24, 0.14, 0.06, 1.0))
		top.add_child(nlbl)

		var pass_cb := CheckBox.new()
		pass_cb.text = "长期通行权"
		pass_cb.button_pressed = has_pass
		pass_cb.toggled.connect(func(on: bool) -> void:
			NetworkManager.send_farm_config("set_permanent_pass", {"friend_uid": fuid, "granted": on})
		)
		top.add_child(pass_cb)

		var revoke_btn := Button.new()
		revoke_btn.text = "撤销进门(10s请离)"
		revoke_btn.pressed.connect(func() -> void:
			NetworkManager.send_farm_config("set_friend_perms", {"friend_uid": fuid, "perms": {"can_visit": false}})
		)
		top.add_child(revoke_btn)

		# 6 granular permission checkboxes
		var prow := HBoxContainer.new()
		prow.add_theme_constant_override("separation", 10)
		cvb.add_child(prow)
		for pd in [
			["can_visit", "参观"], ["can_water", "浇水"], ["can_plant", "种植"],
			["can_harvest", "收获"], ["can_decorate", "装修"], ["allow_offline", "主人离线可进入"]
		]:
			var cb := CheckBox.new()
			cb.text = pd[1]
			cb.button_pressed = bool(perms.get(pd[0], false))
			cb.toggled.connect(func(on: bool) -> void:
				NetworkManager.send_farm_config("set_friend_perms", {"friend_uid": fuid, "perms": {pd[0]: on}})
			)
			prow.add_child(cb)

		# Harvest distribution rule row
		var hrow := HBoxContainer.new()
		hrow.add_theme_constant_override("separation", 8)
		cvb.add_child(hrow)
		var hlbl := Label.new()
		hlbl.text = "收获分配："
		hlbl.add_theme_font_size_override("font_size", 13)
		hlbl.add_theme_color_override("font_color", Color(0.32, 0.20, 0.10, 1.0))
		hrow.add_child(hlbl)

		var rule_opt := OptionButton.new()
		rule_opt.add_item("代收（全归主人待领箱）", 0)
		rule_opt.add_item("按比例分成", 1)
		rule_opt.add_item("完全共享（双人仓库）", 2)
		var rmode := str(rule.get("mode", "proxy"))
		rule_opt.select(2 if rmode == "shared" else (1 if rmode == "split" else 0))
		hrow.add_child(rule_opt)

		var pct_spin := SpinBox.new()
		pct_spin.min_value = 0
		pct_spin.max_value = 100
		pct_spin.step = 5
		pct_spin.value = int(rule.get("visitor_pct", 30))
		pct_spin.suffix = "%"
		pct_spin.custom_minimum_size = Vector2(92, 28)
		hrow.add_child(pct_spin)

		var save_rule := Button.new()
		save_rule.text = "应用"
		save_rule.pressed.connect(func() -> void:
			var idx := rule_opt.selected
			var m_str := "shared" if idx == 2 else ("split" if idx == 1 else "proxy")
			NetworkManager.send_farm_config("set_harvest_rule", {
				"friend_uid": fuid,
				"mode": m_str,
				"visitor_pct": int(pct_spin.value),
			})
		)
		hrow.add_child(save_rule)

		if rmode == "shared":
			var chest_btn := Button.new()
			chest_btn.text = "共享仓库"
			chest_btn.pressed.connect(func() -> void:
				var sc = preload("res://scripts/ui/shared_chest_modal.gd").new()
				get_parent().add_child(sc)
				sc.open_chest(owner_uid, fuid, fname)
			)
			hrow.add_child(chest_btn)

			var liq_btn := Button.new()
			liq_btn.text = "解除并清算"
			liq_btn.pressed.connect(func() -> void:
				NetworkManager.send_farm_config("preview_liquidation", {"friend_uid": fuid})
			)
			hrow.add_child(liq_btn)
