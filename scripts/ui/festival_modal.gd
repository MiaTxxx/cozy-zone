extends CanvasLayer

const FESTIVAL_SHOPS := {
	"spring": [
		{"id": "strawberry_seed", "price": 12, "note": "春季限定高收益连收浆果"},
		{"id": "flower_bouquet", "price": 120, "note": "6心可送给伙伴定情恋爱"},
		{"id": "floral_tea", "price": 32, "note": "花祭限定清香茶饮"},
		{"id": "decor_plant_fern", "price": 68, "note": "祭典特惠绿植摆件"},
	],
	"summer": [
		{"id": "blueberry_seed", "price": 14, "note": "夏季限定多收蓝莓"},
		{"id": "flower_bouquet", "price": 120, "note": "浪漫河灯夜定情花束"},
		{"id": "seafoam_pudding", "price": 60, "note": "钓鱼 +2 增益甜点"},
		{"id": "decor_aquarium", "price": 195, "note": "祭典特惠迷你鱼缸"},
	],
	"autumn": [
		{"id": "cranberry_seed", "price": 16, "note": "秋季限定高产蔓越莓"},
		{"id": "pumpkin_soup", "price": 48, "note": "暖心高能量秋日浓汤"},
		{"id": "festival_trophy", "price": 220, "note": "丰收祭限量金色奖杯"},
		{"id": "decor_painting_valley", "price": 145, "note": "祭典特惠山谷油画"},
	],
	"winter": [
		{"id": "hot_cocoa", "price": 35, "note": "恢复70体力并暖身提速"},
		{"id": "starlight_lantern", "price": 180, "note": "照亮矿洞的星辉提灯"},
		{"id": "decor_fireplace", "price": 210, "note": "祭典特惠石砌暖炉"},
		{"id": "flower_bouquet", "price": 120, "note": "星光夜的浪漫花束"},
	],
}

var _paused_world: bool = false
var _modal_open: bool = false
var _tree: SceneTree = null
var _season: String = "spring"
var _festival: Dictionary = {}
var _tab: String = "main"

var _coin_lbl: Label = null
var _body: VBoxContainer = null
var _tab_btns: Dictionary = {}
var _game_timer: float = 0.0
var _game_active: bool = false
var _game_score: int = 0
var _game_status_lbl: Label = null
var _game_grid: GridContainer = null
var _lantern_bar_pos: float = 0.0
var _lantern_dir: float = 1.0
var _lantern_fill: ColorRect = null


func _ready() -> void:
	layer = 62
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tree = get_tree()
	_build_ui()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("pause_menu") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE)):
		_close()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not visible or not _game_active:
		return
	if _season == "spring" or _season == "winter":
		_game_timer -= delta
		if _game_status_lbl != null:
			_game_status_lbl.text = "倒计时 %.1f 秒  ·  得分：%d" % [maxf(0.0, _game_timer), _game_score]
		if _game_timer <= 0.0:
			_finish_minigame()
	elif _season == "summer":
		_lantern_bar_pos += _lantern_dir * delta * 1.45
		if _lantern_bar_pos >= 1.0:
			_lantern_bar_pos = 1.0
			_lantern_dir = -1.0
		elif _lantern_bar_pos <= 0.0:
			_lantern_bar_pos = 0.0
			_lantern_dir = 1.0
		if _lantern_fill != null:
			_lantern_fill.position.x = 12.0 + _lantern_bar_pos * 460.0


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
	panel.offset_left = -390.0
	panel.offset_right = 390.0
	panel.offset_top = -270.0
	panel.offset_bottom = 270.0
	var pst := StyleBoxFlat.new()
	pst.bg_color = Color(0.98, 0.94, 0.85, 1.0)
	pst.border_color = Color(0.68, 0.34, 0.16, 1.0)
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
	title.name = "TitleLabel"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", Color(0.32, 0.16, 0.08, 1.0))
	title.text = "山谷祭典"
	header.add_child(title)

	_coin_lbl = Label.new()
	_coin_lbl.add_theme_font_size_override("font_size", 15)
	_coin_lbl.add_theme_color_override("font_color", Color(0.60, 0.36, 0.10, 1.0))
	header.add_child(_coin_lbl)

	var close_btn := Button.new()
	close_btn.text = "关闭"
	close_btn.custom_minimum_size = Vector2(78, 34)
	close_btn.pressed.connect(_close)
	header.add_child(close_btn)

	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 8)
	vbox.add_child(tab_row)
	for td in [["main", "祭典礼盒与来客"], ["shop", "限定祭典摊位"], ["game", "祭典趣味赛"]]:
		var b := Button.new()
		b.text = td[1]
		b.custom_minimum_size = Vector2(148, 34)
		b.pressed.connect(_switch_tab.bind(td[0]))
		tab_row.add_child(b)
		_tab_btns[td[0]] = b

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 10)
	scroll.add_child(_body)


func open_festival() -> void:
	if visible:
		return
	var fest := GameState.get_today_festival()
	if fest.is_empty():
		queue_free()
		return
	if get_tree().paused or GameState.has_open_modal():
		queue_free()
		return
	_season = GameState.current_season
	_festival = fest
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open("FestivalModal", true)
		_modal_open = true
	else:
		_paused_world = true
		get_tree().paused = true
	_switch_tab("main")
	AudioManager.play_sfx("affection_up", 1.0, 1.05, -2.0)


func _close() -> void:
	if not visible:
		return
	visible = false
	_game_active = false
	if _modal_open:
		_modal_open = false
		GameState.set_modal_open("FestivalModal", false)
	if _paused_world:
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false
	AudioManager.play_sfx("ui_cancel")
	queue_free()


func _exit_tree() -> void:
	if _modal_open:
		_modal_open = false
		GameState.set_modal_open("FestivalModal", false)
	if _paused_world:
		_paused_world = false
		if is_instance_valid(_tree):
			_tree.paused = false


func _switch_tab(tab_id: String) -> void:
	_tab = tab_id
	_game_active = false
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
	_coin_lbl.text = "金币 %d" % GameState.coins
	var t_lbl := find_child("TitleLabel", true, false) as Label
	if t_lbl != null:
		t_lbl.text = "🎉 %s · %s" % [str(_festival.get("name", "祭典")), GameState.get_season_name(_season)]
	for ch in _body.get_children():
		_body.remove_child(ch)
		ch.queue_free()
	if _tab == "main":
		_build_main_tab()
	elif _tab == "shop":
		_build_shop_tab()
	else:
		_build_game_tab()


func _build_main_tab() -> void:
	var desc := Label.new()
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("font_size", 15)
	desc.add_theme_color_override("font_color", Color(0.28, 0.16, 0.08, 1.0))
	desc.text = "%s\n全村的伙伴们都放下手头活计，换上好心情相聚在这里！" % str(_festival.get("desc", ""))
	_body.add_child(desc)

	var ev_catalog := preload("res://scripts/utils/story_event_catalog.gd")
	if _season == "spring" and ev_catalog.is_unlocked("spring_s07_festival_seat", GameState) and not GameState.is_story_event_completed("spring_s07_festival_seat"):
		var seat_btn := Button.new()
		seat_btn.text = "🪑 为不常来的邻居留一个座位（花祭剧情）"
		seat_btn.custom_minimum_size = Vector2(0, 38)
		seat_btn.pressed.connect(func() -> void:
			_close()
			DialogueManager.call_deferred("start_story", "spring_s07_festival_seat")
		)
		_body.add_child(seat_btn)
	elif _season == "summer" and ev_catalog.is_unlocked("summer_c2_03_lantern_wish", GameState) and not GameState.is_story_event_completed("summer_c2_03_lantern_wish"):
		var lantern_btn := Button.new()
		lantern_btn.text = "🏮 帮一位邻居布置河灯（灯会剧情）"
		lantern_btn.custom_minimum_size = Vector2(0, 38)
		lantern_btn.pressed.connect(func() -> void:
			_close()
			DialogueManager.call_deferred("start_story", "summer_c2_03_lantern_wish")
		)
		_body.add_child(lantern_btn)
	elif _season == "autumn" and ev_catalog.is_unlocked("autumn_c3_03_harvest_names", GameState) and not GameState.is_story_event_completed("autumn_c3_03_harvest_names"):
		var harvest_btn := Button.new()
		harvest_btn.text = "📦 在署名摊位介绍三件山谷物产（丰收祭剧情）"
		harvest_btn.custom_minimum_size = Vector2(0, 38)
		harvest_btn.pressed.connect(func() -> void:
			_close()
			DialogueManager.call_deferred("start_story", "autumn_c3_03_harvest_names")
		)
		_body.add_child(harvest_btn)
	elif _season == "winter" and ev_catalog.is_unlocked("winter_c4_03_starlight_sendoff", GameState) and not GameState.is_story_event_completed("winter_c4_03_starlight_sendoff"):
		var sendoff_btn := Button.new()
		sendoff_btn.text = "🚂 在星光夜为试行班车做小小送行（终章剧情）"
		sendoff_btn.custom_minimum_size = Vector2(0, 38)
		sendoff_btn.pressed.connect(func() -> void:
			_close()
			DialogueManager.call_deferred("start_story", "winter_c4_03_starlight_sendoff")
		)
		_body.add_child(sendoff_btn)

	var guest_names: Array[String] = []
	for gid in ["florist", "grandma", "painter", "blacksmith", "angler", "farmer", "companion"]:
		guest_names.append(GameState.get_npc_name(gid))
	var guests := Label.new()
	guests.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	guests.add_theme_font_size_override("font_size", 13)
	guests.add_theme_color_override("font_color", Color(0.42, 0.26, 0.14, 1.0))
	guests.text = "在场村民：" + " · ".join(guest_names)
	_body.add_child(guests)

	var key := "%d_%s_%d" % [GameState.current_year, GameState.current_season, GameState.current_day]
	var claimed := bool(GameState.festival_claims.get(key, false))
	var gift_id := str(_festival.get("gift", "wildflower"))
	var claim_btn := Button.new()
	claim_btn.custom_minimum_size = Vector2(280, 44)
	claim_btn.text = "✓ 已领取今日祭典礼盒" if claimed else ("领取祭典礼盒：%s ×1 + 好感 +2" % str(GameState.ITEM_NAMES.get(gift_id, gift_id)))
	claim_btn.disabled = claimed
	claim_btn.pressed.connect(func() -> void:
		GameState.claim_festival_gift()
		_refresh()
	)
	_body.add_child(claim_btn)

	var tip := Label.new()
	tip.add_theme_font_size_override("font_size", 12)
	tip.add_theme_color_override("font_color", Color(0.50, 0.32, 0.16, 1.0))
	tip.text = "提示：别忘了逛一逛「限定祭典摊位」购买季节特产与心意花束，也可以挑战「祭典趣味赛」赢取丰厚奖金！"
	_body.add_child(tip)


func _build_shop_tab() -> void:
	var stock: Array = FESTIVAL_SHOPS.get(_season, FESTIVAL_SHOPS["spring"])
	for raw in stock:
		var item: Dictionary = raw
		var iid := str(item["id"])
		var price := int(item["price"])
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		var ip := GameState.get_item_icon(iid)
		if not ip.is_empty() and ResourceLoader.exists(ip):
			var ic := TextureRect.new()
			ic.texture = load(ip) as Texture2D
			ic.custom_minimum_size = Vector2(36, 36)
			ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			row.add_child(ic)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var nm := Label.new()
		nm.text = "%s（持有 ×%d）" % [str(GameState.ITEM_NAMES.get(iid, iid)), GameState.get_item_count(iid)]
		nm.add_theme_font_size_override("font_size", 15)
		nm.add_theme_color_override("font_color", Color(0.24, 0.14, 0.06, 1.0))
		info.add_child(nm)
		var note := Label.new()
		note.text = str(item.get("note", ""))
		note.add_theme_font_size_override("font_size", 12)
		note.add_theme_color_override("font_color", Color(0.46, 0.30, 0.18, 1.0))
		info.add_child(note)
		row.add_child(info)
		var buy := Button.new()
		buy.custom_minimum_size = Vector2(116, 38)
		buy.text = "购买 %dG" % price
		buy.disabled = GameState.coins < price
		buy.pressed.connect(func() -> void:
			if GameState.spend_coins(price):
				GameState.add_item(iid, 1)
				AudioManager.play_sfx("pickup_flower", 1.0, 1.08)
				GameState.toast_requested.emit("购入祭典好物：%s ×1" % str(GameState.ITEM_NAMES.get(iid, iid)))
				_refresh()
		)
		row.add_child(buy)
		_body.add_child(UiThemeHelper.wrap_row_card(row, 12, 8))


func _build_game_tab() -> void:
	var best_key := "%d_%s" % [GameState.current_year, _season]
	var prev_best := int(GameState.festival_scores.get(best_key, 0))
	var intro := Label.new()
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.add_theme_font_size_override("font_size", 14)
	intro.add_theme_color_override("font_color", Color(0.28, 0.16, 0.08, 1.0))
	match _season:
		"spring":
			intro.text = "【花谷采花手速赛】10 秒内点击绽放的花朵，采满 8 朵即赢 180 金币 + 全村友情 +30！（本季最佳：%d）" % prev_best
		"summer":
			intro.text = "【河灯许愿节拍】当光点滑过中央金色祈愿区时点击「放飞河灯」，连续成功 3 次赢 200 金币！（本季最佳：%d）" % prev_best
		"autumn":
			intro.text = "【星谷丰收展示评比】自动选取背包中最珍贵的 3 件农产/工坊加工品参展，按总价值颁发金杯与最高 400 金币！（本季最佳：%d）" % prev_best
		_:
			intro.text = "【星光雪球靶心赛】10 秒内击中闪耀的星光靶心，命中 6 次赢 220 金币 + 暖冬热可可！（本季最佳：%d）" % prev_best
	_body.add_child(intro)

	_game_status_lbl = Label.new()
	_game_status_lbl.add_theme_font_size_override("font_size", 16)
	_game_status_lbl.add_theme_color_override("font_color", Color(0.72, 0.28, 0.10, 1.0))
	_body.add_child(_game_status_lbl)

	if _season == "autumn":
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(220, 44)
		btn.text = "提交背包最强 3 件参展评比"
		btn.pressed.connect(_run_autumn_showcase)
		_body.add_child(btn)
		return

	if _season == "summer":
		var track := ColorRect.new()
		track.custom_minimum_size = Vector2(500, 32)
		track.color = Color(0.20, 0.26, 0.36, 1.0)
		var zone := ColorRect.new()
		zone.color = Color(1.0, 0.80, 0.26, 0.85)
		zone.position = Vector2(205, 0)
		zone.size = Vector2(90, 32)
		track.add_child(zone)
		_lantern_fill = ColorRect.new()
		_lantern_fill.color = Color(1.0, 0.42, 0.32, 1.0)
		_lantern_fill.position = Vector2(12, 4)
		_lantern_fill.size = Vector2(18, 24)
		track.add_child(_lantern_fill)
		_body.add_child(track)
		var go_btn := Button.new()
		go_btn.custom_minimum_size = Vector2(200, 40)
		go_btn.text = "开始 / 放飞河灯"
		go_btn.pressed.connect(func() -> void:
			if not _game_active:
				_game_active = true
				_game_score = 0
				_game_status_lbl.text = "已放飞：0 / 3（看准金色区域点击！）"
				return
			if _lantern_bar_pos >= 0.40 and _lantern_bar_pos <= 0.60:
				_game_score += 1
				AudioManager.play_sfx("pickup_flower", 1.0, 1.15)
				_game_status_lbl.text = "✨ 许愿成功！已放飞：%d / 3" % _game_score
				if _game_score >= 3:
					_finish_minigame()
			else:
				_game_status_lbl.text = "偏了一点点，再看准金色区域吧（%d / 3）" % _game_score
		)
		_body.add_child(go_btn)
		return

	# Spring / Winter 3x3 click grid
	var start_btn := Button.new()
	start_btn.custom_minimum_size = Vector2(180, 38)
	start_btn.text = "开始 10 秒挑战"
	start_btn.pressed.connect(_start_grid_game)
	_body.add_child(start_btn)

	_game_grid = GridContainer.new()
	_game_grid.columns = 4
	_game_grid.add_theme_constant_override("h_separation", 8)
	_game_grid.add_theme_constant_override("v_separation", 8)
	_body.add_child(_game_grid)
	_spawn_grid_cells()


func _start_grid_game() -> void:
	_game_active = true
	_game_score = 0
	_game_timer = 10.0
	_spawn_grid_cells()


func _spawn_grid_cells() -> void:
	if _game_grid == null:
		return
	for ch in _game_grid.get_children():
		_game_grid.remove_child(ch)
		ch.queue_free()
	var target_idx := randi() % 8
	for i in range(8):
		var b := Button.new()
		b.custom_minimum_size = Vector2(110, 58)
		var is_t := (i == target_idx)
		if is_t:
			b.text = "🌸 采花!" if _season == "spring" else "⭐ 靶心!"
		else:
			b.text = "·"
		b.pressed.connect(func() -> void:
			if not _game_active:
				return
			if is_t:
				_game_score += 1
				AudioManager.play_sfx("pickup_flower", 1.0, 1.15)
				_spawn_grid_cells()
		)
		_game_grid.add_child(b)


func _run_autumn_showcase() -> void:
	var vals: Array[int] = []
	for raw_id in GameState.inventory.keys():
		var iid := str(raw_id)
		var cnt := GameState.get_item_count(iid)
		var p := GameState.get_effective_sell_price(iid)
		# festival_trophy is deliberately excluded: a trophy cannot enter the showcase to earn itself.
		if cnt > 0 and p > 0 and (GameState.FARM_CROPS.has(iid) or iid in ["wine", "jelly", "mayonnaise", "cheese", "cloth", "wild_honey", "pumpkin_soup"]):
			for _i in range(mini(cnt, 3)):
				vals.append(p)
	vals.sort()
	vals.reverse()
	var score := 0
	for i in range(mini(3, vals.size())):
		score += vals[i]
	_game_score = score
	var key := "%d_%s" % [GameState.current_year, _season]
	var prev := int(GameState.festival_scores.get(key, 0))
	if score > prev:
		GameState.festival_scores[key] = score

	var rec: Dictionary = (GameState.festival_reward_claims.get(key, {}) as Dictionary).duplicate()
	var prev_gold := int(rec.get("gold_claimed", 0))
	var trophy_claimed := bool(rec.get("trophy_claimed", false))
	var target_gold := 60
	var rank_lbl := "🥉 参与奖"
	var give_trophy := false
	if score >= 120:
		target_gold = 400
		rank_lbl = "🏆 冠军"
		give_trophy = true
	elif score >= 50:
		target_gold = 180
		rank_lbl = "🥈 亚军"

	var gold_delta := maxi(0, target_gold - prev_gold)
	if gold_delta > 0:
		GameState.add_coins(gold_delta)
		rec["gold_claimed"] = target_gold
	var got_trophy := false
	if give_trophy and not trophy_claimed:
		GameState.add_item("festival_trophy", 1)
		rec["trophy_claimed"] = true
		got_trophy = true
	GameState.festival_reward_claims[key] = rec

	if _game_status_lbl != null:
		if gold_delta > 0 or got_trophy:
			var parts: Array[String] = []
			if gold_delta > 0:
				parts.append("补发/获得赏金 %dG" % gold_delta)
			if got_trophy:
				parts.append("丰收祭金杯 ×1")
			_game_status_lbl.text = "%s！展品评分 %d（%s）" % [rank_lbl, score, " + ".join(parts)]
		else:
			_game_status_lbl.text = "%s！展品评分 %d（本届主要奖励已领，本次仅刷新最高分纪录）" % [rank_lbl, score]
	AudioManager.play_sfx("affection_up", 1.0, 1.1)
	if _coin_lbl != null:
		_coin_lbl.text = "金币 %d" % GameState.coins


func _finish_minigame() -> void:
	_game_active = false
	var key := "%d_%s" % [GameState.current_year, _season]
	if _game_score > int(GameState.festival_scores.get(key, 0)):
		GameState.festival_scores[key] = _game_score
	var won := false
	var target_gold := 60
	if _season == "spring" and _game_score >= 8:
		won = true
		target_gold = 180
	elif _season == "summer" and _game_score >= 3:
		won = true
		target_gold = 200
	elif _season == "winter" and _game_score >= 6:
		won = true
		target_gold = 220

	var rec: Dictionary = (GameState.festival_reward_claims.get(key, {}) as Dictionary).duplicate()
	var prev_gold := int(rec.get("gold_claimed", 0))
	var gold_delta := maxi(0, target_gold - prev_gold)
	if gold_delta > 0:
		GameState.add_coins(gold_delta)
		rec["gold_claimed"] = target_gold
	var got_item := false
	if won and _season == "winter" and not bool(rec.get("item_claimed", false)):
		GameState.add_item("hot_cocoa", 1)
		rec["item_claimed"] = true
		got_item = true
	var got_friendship := false
	if won and not bool(rec.get("friendship_claimed", false)):
		for nid in ["florist", "grandma", "painter", "blacksmith", "angler", "farmer", "companion"]:
			GameState.add_npc_friendship(nid, 30)
		rec["friendship_claimed"] = true
		got_friendship = true
	GameState.festival_reward_claims[key] = rec

	if won:
		if _game_status_lbl != null:
			if gold_delta > 0 or got_friendship or got_item:
				var parts: Array[String] = []
				if gold_delta > 0:
					parts.append("%d 金币" % gold_delta)
				if got_item:
					parts.append("热可可 ×1")
				if got_friendship:
					parts.append("全村友情 +30")
				_game_status_lbl.text = "🎉 挑战成功！得分 %d，获得 %s！" % [_game_score, " + ".join(parts)]
			else:
				_game_status_lbl.text = "🎉 挑战成功！得分 %d（本届主要奖励已领，本次仅刷新挑战纪录）" % _game_score
		AudioManager.play_sfx("affection_up", 1.0, 1.12)
	else:
		if _game_status_lbl != null:
			if gold_delta > 0:
				_game_status_lbl.text = "结束！得分 %d，获得参与安慰奖 %d 金币，再试一次吧！" % [_game_score, gold_delta]
			else:
				_game_status_lbl.text = "结束！得分 %d（本届参与奖已领，可继续挑战刷新纪录）" % _game_score
	if NetworkManager.is_client():
		NetworkManager.send_public_event_action("festival_score", {"score": _game_score})
	if _coin_lbl != null:
		_coin_lbl.text = "金币 %d" % GameState.coins
