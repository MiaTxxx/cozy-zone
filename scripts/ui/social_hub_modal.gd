extends CanvasLayer

var _paused_world: bool = false
var _modal_open: bool = false
var _tree: SceneTree = null
var _tab: String = "friends"

var _my_code_lbl: Label = null
var _search_input: LineEdit = null
var _body: VBoxContainer = null
var _tab_btns: Dictionary = {}
var _search_results: Array = []


func _ready() -> void:
	layer = 62
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tree = get_tree()
	_build_ui()
	if NetworkManager.has_signal("social_synced"):
		NetworkManager.social_synced.connect(_on_social_synced)
	if NetworkManager.has_signal("lookup_result_received"):
		NetworkManager.lookup_result_received.connect(_on_lookup_results)


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("pause_menu") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE)):
		_close()
		get_viewport().set_input_as_handled()


func _build_ui() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)

	var dim := ColorRect.new()
	dim.color = Color(0.08, 0.05, 0.03, 0.56)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -410.0
	panel.offset_right = 410.0
	panel.offset_top = -280.0
	panel.offset_bottom = 280.0
	var pst := StyleBoxFlat.new()
	pst.bg_color = Color(0.98, 0.94, 0.85, 1.0)
	pst.border_color = Color(0.46, 0.28, 0.14, 1.0)
	pst.set_border_width_all(3)
	pst.set_corner_radius_all(12)
	panel.add_theme_stylebox_override("panel", pst)
	root.add_child(panel)

	var margin := MarginContainer.new()
	for s in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + s, 18)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	vbox.add_child(header)

	var title := Label.new()
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", Color(0.24, 0.13, 0.06, 1.0))
	title.text = "联机好友与农场串门"
	header.add_child(title)

	_my_code_lbl = Label.new()
	_my_code_lbl.add_theme_font_size_override("font_size", 14)
	_my_code_lbl.add_theme_color_override("font_color", Color(0.18, 0.44, 0.24, 1.0))
	_my_code_lbl.text = "我的好友码：---"
	header.add_child(_my_code_lbl)

	var close_btn := Button.new()
	close_btn.text = "关闭"
	close_btn.custom_minimum_size = Vector2(78, 34)
	close_btn.pressed.connect(_close)
	header.add_child(close_btn)

	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	vbox.add_child(tabs)
	for td in [["friends", "好友列表"], ["requests", "好友申请"], ["search", "添加好友 / 名片"]]:
		var b := Button.new()
		b.text = td[1]
		b.custom_minimum_size = Vector2(142, 34)
		b.pressed.connect(_switch_tab.bind(td[0]))
		tabs.add_child(b)
		_tab_btns[td[0]] = b

	var perms_btn := Button.new()
	perms_btn.text = "我家农场权限"
	perms_btn.custom_minimum_size = Vector2(124, 34)
	perms_btn.pressed.connect(_open_my_farm_perms)
	tabs.add_child(perms_btn)

	var claim_btn := Button.new()
	claim_btn.text = "个人待领箱"
	claim_btn.custom_minimum_size = Vector2(110, 34)
	claim_btn.pressed.connect(_open_claim_box)
	tabs.add_child(claim_btn)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 8)
	scroll.add_child(_body)


func open_modal(initial_tab: String = "friends") -> void:
	open_hub(initial_tab)


func close() -> void:
	_close()


func open_hub(initial_tab: String = "friends") -> void:
	if visible:
		return
	if GameState.has_open_modal():
		queue_free()
		return
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open("SocialHubModal", true)
		_modal_open = true
		NetworkManager.send_social_refresh()
	else:
		_paused_world = true
		get_tree().paused = true
	_switch_tab(initial_tab)
	AudioManager.play_sfx("dialogue_open", 1.0, 1.05, -3.0)


func _close() -> void:
	if not visible:
		return
	visible = false
	if _modal_open:
		_modal_open = false
		GameState.set_modal_open("SocialHubModal", false)
	if _paused_world:
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false
	AudioManager.play_sfx("ui_cancel")
	queue_free()


func _exit_tree() -> void:
	if _modal_open:
		_modal_open = false
		GameState.set_modal_open("SocialHubModal", false)
	if _paused_world:
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false


func _open_my_farm_perms() -> void:
	var host := get_parent()
	_close()
	if host != null and ResourceLoader.exists("res://scripts/ui/farm_permissions_modal.gd"):
		var fm: Node = (load("res://scripts/ui/farm_permissions_modal.gd") as GDScript).new()
		host.add_child(fm)
		fm.call("open_permissions")


func _open_claim_box() -> void:
	var host := get_parent()
	_close()
	if host != null:
		var cm: Node = (load("res://scripts/ui/claim_box_modal.gd") as GDScript).new()
		host.add_child(cm)
		cm.call("open_claim_box")


func _on_social_synced(_data: Dictionary) -> void:
	if visible:
		_refresh()


func _on_lookup_results(cards: Array) -> void:
	_search_results = cards.duplicate(true)
	if visible and _tab == "search":
		_refresh()


func _switch_tab(tab_id: String) -> void:
	_tab = tab_id
	for k in _tab_btns.keys():
		var b := _tab_btns[k] as Button
		var active: bool = (k == tab_id)
		b.disabled = active
		if active:
			var ast := StyleBoxFlat.new()
			ast.bg_color = Color(0.24, 0.50, 0.30, 1.0)
			ast.border_color = Color(0.96, 0.80, 0.36, 1.0)
			ast.set_border_width_all(2)
			ast.set_corner_radius_all(6)
			b.add_theme_stylebox_override("disabled", ast)
			b.add_theme_color_override("font_disabled_color", Color.WHITE)
		else:
			b.remove_theme_stylebox_override("disabled")
			b.remove_theme_color_override("font_disabled_color")
	_refresh()


func _refresh() -> void:
	var snap: Dictionary = NetworkManager.cached_social_snapshot
	var my_code := str(snap.get("my_code", GameState.local_friend_code))
	_my_code_lbl.text = "我的好友码：%s" % (my_code if not my_code.is_empty() else "仅联机可用")
	for ch in _body.get_children():
		_body.remove_child(ch)
		ch.queue_free()
	if _tab == "friends":
		_render_friends(snap.get("friends", []))
	elif _tab == "requests":
		_render_requests(snap.get("incoming_requests", []))
	else:
		_render_search()


func _portrait_for_card(card: Dictionary) -> Texture2D:
	var gender := str(card.get("gender", "boy"))
	var style := str(card.get("outfit_style", "classic"))
	var hair := str(card.get("hair_style", "curlyhair"))
	var path := "res://assets/sprites/characters/%s_portrait.png" % gender
	if style == "sunnyside":
		var sp := "res://assets/sprites/characters/sunnyside_%s_portrait.png" % hair
		if ResourceLoader.exists(sp):
			path = sp
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


func _render_card_row(card: Dictionary, actions: Array[Control]) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var tex := _portrait_for_card(card)
	if tex != null:
		var pr := TextureRect.new()
		pr.texture = tex
		pr.custom_minimum_size = Vector2(44, 44)
		pr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		row.add_child(pr)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var nm := Label.new()
	var online_tag := "  [在线]" if bool(card.get("online", false)) else "  [离线]"
	nm.text = "%s%s" % [str(card.get("display_name", "旅人")), online_tag]
	nm.add_theme_font_size_override("font_size", 15)
	nm.add_theme_color_override("font_color", Color(0.24, 0.14, 0.06, 1.0))
	col.add_child(nm)
	var sub := Label.new()
	var g_txt := "少女" if str(card.get("gender", "boy")) == "girl" else "少年"
	var st_txt := "阳光画风" if str(card.get("outfit_style", "classic")) == "sunnyside" else "经典画风"
	sub.text = "好友码：%s · %s · %s" % [str(card.get("friend_code", "---")), g_txt, st_txt]
	sub.add_theme_font_size_override("font_size", 12)
	sub.add_theme_color_override("font_color", Color(0.46, 0.30, 0.18, 1.0))
	col.add_child(sub)
	row.add_child(col)
	for a in actions:
		row.add_child(a)
	return UiThemeHelper.wrap_row_card(row, 12, 8)


func _render_friends(list: Array) -> void:
	if list.is_empty():
		var empty := Label.new()
		empty.text = "还没有好友。切换到「添加好友 / 名片」，输入好友码、搜索昵称或在公共地图点击玩家即可添加！"
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.add_theme_color_override("font_color", Color(0.44, 0.28, 0.16, 1.0))
		_body.add_child(empty)
		return
	for raw in list:
		var card: Dictionary = raw
		var fid := str(card.get("player_uid", ""))
		var acts: Array[Control] = []
		var visit_b := Button.new()
		visit_b.text = "拜访农场"
		visit_b.custom_minimum_size = Vector2(92, 34)
		visit_b.pressed.connect(func() -> void:
			NetworkManager.send_visit_farm(fid)
			_close()
		)
		acts.append(visit_b)
		var del_b := Button.new()
		del_b.text = "删除"
		del_b.custom_minimum_size = Vector2(64, 34)
		del_b.pressed.connect(func() -> void:
			NetworkManager.send_friend_action("remove", fid)
		)
		acts.append(del_b)
		_body.add_child(_render_card_row(card, acts))


func _render_requests(list: Array) -> void:
	if list.is_empty():
		var empty := Label.new()
		empty.text = "当前没有待处理的好友申请。"
		empty.add_theme_color_override("font_color", Color(0.44, 0.28, 0.16, 1.0))
		_body.add_child(empty)
		return
	for raw in list:
		var card: Dictionary = raw
		var fid := str(card.get("player_uid", ""))
		var ok_b := Button.new()
		ok_b.text = "同意"
		ok_b.custom_minimum_size = Vector2(72, 34)
		ok_b.pressed.connect(func() -> void:
			NetworkManager.send_friend_action("accept", fid)
		)
		var no_b := Button.new()
		no_b.text = "拒绝"
		no_b.custom_minimum_size = Vector2(72, 34)
		no_b.pressed.connect(func() -> void:
			NetworkManager.send_friend_action("reject", fid)
		)
		_body.add_child(_render_card_row(card, [ok_b, no_b]))


func _render_search() -> void:
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	_search_input = LineEdit.new()
	_search_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search_input.placeholder_text = "输入好友码（如 CZ-ABCD-2345）或玩家昵称…"
	bar.add_child(_search_input)
	var by_code := Button.new()
	by_code.text = "按好友码查找"
	by_code.custom_minimum_size = Vector2(118, 36)
	by_code.pressed.connect(func() -> void:
		NetworkManager.send_lookup_player("code", _search_input.text)
	)
	bar.add_child(by_code)
	var by_name := Button.new()
	by_name.text = "按昵称搜索"
	by_name.custom_minimum_size = Vector2(106, 36)
	by_name.pressed.connect(func() -> void:
		NetworkManager.send_lookup_player("name", _search_input.text)
	)
	bar.add_child(by_name)
	_body.add_child(bar)

	for raw in _search_results:
		var card: Dictionary = raw
		var tid := str(card.get("player_uid", ""))
		var rel := str(card.get("relation", "none"))
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(106, 34)
		if rel == "self":
			btn.text = "这是你自己"
			btn.disabled = true
		elif rel == "friend":
			btn.text = "已是好友"
			btn.disabled = true
		elif rel == "outgoing":
			btn.text = "已发申请"
			btn.disabled = true
		elif rel == "incoming":
			btn.text = "同意申请"
			btn.pressed.connect(func() -> void:
				NetworkManager.send_friend_action("accept", tid)
			)
		else:
			btn.text = "发送申请"
			btn.pressed.connect(func() -> void:
				NetworkManager.send_friend_action("request", tid)
			)
		_body.add_child(_render_card_row(card, [btn]))
