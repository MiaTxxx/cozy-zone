extends CanvasLayer

const STATIONS := [
	{"scene": "station_path", "title": "林间小站", "desc": "社区中心 · 春季花祭广场"},
	{"scene": "whispering_woods", "title": "微风松林", "desc": "深邃矿洞入口 · 樵夫营地"},
	{"scene": "windmill_market", "title": "风车集市", "desc": "种子铺 · 铁匠铺 · 委托板"},
	{"scene": "tiny_city", "title": "晴空小镇", "desc": "杂货铺 · 城乡快递站"},
]
const REPAIR_COST := 300

var _paused_world: bool = false
var _modal_open: bool = false
var _tree: SceneTree = null
var _content_box: VBoxContainer = null


func _ready() -> void:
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
	dim.color = Color(0.08, 0.05, 0.03, 0.56)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -280.0
	panel.offset_right = 280.0
	panel.offset_top = -205.0
	panel.offset_bottom = 205.0
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.98, 0.94, 0.85, 1.0)
	st.border_color = Color(0.46, 0.28, 0.14, 1.0)
	st.set_border_width_all(3)
	st.set_corner_radius_all(12)
	panel.add_theme_stylebox_override("panel", st)
	root.add_child(panel)

	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 18)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)

	var title := Label.new()
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.text = "山谷矿车快线"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.24, 0.13, 0.06, 1.0))
	header.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "关闭"
	close_btn.custom_minimum_size = Vector2(76, 34)
	close_btn.pressed.connect(_close)
	header.add_child(close_btn)

	_content_box = VBoxContainer.new()
	_content_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content_box.add_theme_constant_override("separation", 10)
	vbox.add_child(_content_box)


func is_unlocked() -> bool:
	return GameState.is_bundle_completed("mining") or bool(GameState.get_flag("minecart_unlocked", false))


func open_minecart() -> void:
	if visible:
		return
	if get_tree().paused or GameState.has_open_modal():
		queue_free()
		return
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, true)
		_modal_open = true
	else:
		_paused_world = true
		get_tree().paused = true
	_refresh()
	AudioManager.play_sfx("dialogue_open", 0.98, 1.05, -3.0)


func _refresh() -> void:
	for child in _content_box.get_children():
		_content_box.remove_child(child)
		child.queue_free()

	if not is_unlocked():
		var notice := Label.new()
		notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		notice.add_theme_font_size_override("font_size", 14)
		notice.add_theme_color_override("font_color", Color(0.32, 0.18, 0.09, 1.0))
		notice.text = "矿车轨道尚未修复！\n完成社区中心【锅炉房 · 矿工的工具包】收集包可免费永久开通山谷矿车快线。\n\n或者也可以雇佣工匠立即抢修通车："
		_content_box.add_child(notice)

		var pay_btn := Button.new()
		pay_btn.custom_minimum_size = Vector2(0, 48)
		pay_btn.text = "花费 %d 金币立即抢修开通（当前 %d G）" % [REPAIR_COST, GameState.coins]
		pay_btn.disabled = GameState.coins < REPAIR_COST
		pay_btn.pressed.connect(_on_pay_repair)
		_content_box.add_child(pay_btn)
		return

	var sub := Label.new()
	sub.text = "选择目的地，乘坐矿车瞬间直达："
	sub.add_theme_font_size_override("font_size", 13)
	sub.add_theme_color_override("font_color", Color(0.36, 0.22, 0.12, 1.0))
	_content_box.add_child(sub)

	for st in STATIONS:
		var dest := str(st["scene"])
		var here := (dest == GameState.current_scene_id)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 56)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.add_theme_font_size_override("font_size", 15)
		btn.text = "%s%s\n%s" % [str(st["title"]), "（当前位置）" if here else "", str(st["desc"])]
		btn.disabled = here
		btn.pressed.connect(_on_travel.bind(dest))
		var normal := StyleBoxFlat.new()
		normal.bg_color = Color(0.92, 0.88, 0.80, 1.0) if here else Color(1.0, 0.96, 0.87, 1.0)
		normal.border_color = Color(0.62, 0.42, 0.24, 0.95)
		normal.set_border_width_all(2)
		normal.set_corner_radius_all(8)
		normal.content_margin_left = 14
		normal.content_margin_right = 12
		var hover := normal.duplicate() as StyleBoxFlat
		hover.bg_color = Color(1.0, 0.99, 0.93, 1.0)
		hover.border_color = Color(0.86, 0.56, 0.18, 1.0)
		btn.add_theme_stylebox_override("normal", normal)
		btn.add_theme_stylebox_override("hover", hover)
		btn.add_theme_stylebox_override("focus", hover)
		btn.add_theme_stylebox_override("disabled", normal)
		btn.add_theme_color_override("font_color", Color(0.24, 0.13, 0.06, 1.0))
		btn.add_theme_color_override("font_disabled_color", Color(0.52, 0.44, 0.36, 0.9))
		_content_box.add_child(btn)


func _on_pay_repair() -> void:
	if not GameState.spend_coins(REPAIR_COST):
		return
	GameState.set_flag("minecart_unlocked", true)
	AudioManager.play_sfx("coin_clink", 0.96, 1.08)
	AudioManager.play_sfx("affection_up", 1.0, 1.08)
	GameState.toast_requested.emit("矿车轨道抢修完毕！山谷快线已全线通车")
	_refresh()


func _on_travel(dest_scene: String) -> void:
	AudioManager.play_sfx("step_wood_stone", 0.82, 0.92, 1.0)
	_close()
	SceneManager.transition_to(dest_scene, "FromMinecart")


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
	if _paused_world:
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	var key_b: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_B
	if event.is_action_pressed("pause_menu") or event.is_action_pressed("ui_cancel") or key_b:
		_close()
		get_viewport().set_input_as_handled()
