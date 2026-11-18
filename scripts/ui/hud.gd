extends CanvasLayer

signal settings_requested
signal backpack_requested
signal quest_journal_requested

const DISC_ACTIVE_TEX := preload("res://assets/ui/sunnyside/itemdisc_01.png")
const DISC_IDLE_TEX := preload("res://assets/ui/sunnyside/itemdisc_02.png")
const INDICATOR_TEX := preload("res://assets/ui/sunnyside/indicator.png")
const SKI_FONT_ATLAS := preload("res://assets/sprites/ski/ski_font_atlas.png")
const STATUS_ICON_ATLAS := preload("res://assets/ui/hud_status_icons.png")
const InventorySlotScript := preload("res://scripts/ui/inventory_slot.gd")

var _banner_tween: Tween = null
var _toast_tween: Tween = null
var _tool_slots: Array[Dictionary] = []
var _ski_slash_tex: Texture2D = null
var _quest_pulse: float = 0.0
@onready var title_area_label: Label = $Root/TopLeftCard/Margin/VBox/TitleAreaLabel
@onready var date_label: Label = $Root/TopLeftCard/Margin/VBox/DateLabel
@onready var player_label: Label = $Root/TopLeftCard/Margin/VBox/PlayerLabel
@onready var affection_label: Label = $Root/TopLeftCard/Margin/VBox/StatsRow/AffectionLabel
@onready var flower_label: Label = $Root/TopLeftCard/Margin/VBox/StatsRow/FlowerLabel
@onready var keepsake_label: Label = $Root/TopLeftCard/Margin/VBox/StatsRow/KeepsakeLabel
@onready var coin_label: Label = $Root/TopLeftCard/Margin/VBox/StatsRow/CoinLabel
@onready var wish_label: Label = $Root/TopLeftCard/Margin/VBox/WishLabel
@onready var farm_label: Label = $Root/TopLeftCard/Margin/VBox/FarmLabel
@onready var quest_label: Label = $Root/TopLeftCard/Margin/VBox/QuestLabel
@onready var area_banner: NinePatchRect = $Root/AreaBanner
@onready var area_banner_label: Label = $Root/AreaBanner/AreaBannerLabel
@onready var toast_pill: NinePatchRect = $Root/ToastPill
@onready var toast_label: Label = $Root/ToastPill/ToastLabel
@onready var quest_btn: Button = $Root/TopRightBar/QuestButton
@onready var backpack_btn: Button = $Root/TopRightBar/BackpackButton
@onready var settings_btn: Button = $Root/TopRightBar/SettingsButton
@onready var action_row: HBoxContainer = $Root/ActionRow
@onready var tool_belt: HBoxContainer = $Root/ActionRow/ToolBelt
@onready var tool_belt_bg: NinePatchRect = $Root/ToolBeltBg
@onready var active_tool_banner: NinePatchRect = $Root/ActiveToolBanner
@onready var active_tool_label: Label = $Root/ActiveToolBanner/ActiveToolLabel
@onready var ski_timer_banner: NinePatchRect = $Root/SkiTimerBanner
@onready var ski_glyph_row: HBoxContainer = $Root/SkiTimerBanner/HBox/GlyphRow
@onready var clock_time_label: Label = $Root/ClockPanel/MainRow/RightCol/ClockTimeSlot/ClockTimeLabel
@onready var clock_day_label: Label = $Root/ClockPanel/MainRow/RightCol/TopStatusRow/ClockDayLabel
@onready var season_icon: TextureRect = $Root/ClockPanel/MainRow/RightCol/TopStatusRow/SeasonIcon
@onready var weather_icon: TextureRect = $Root/ClockPanel/MainRow/RightCol/TopStatusRow/WeatherIcon
@onready var luck_icon: TextureRect = $Root/ClockPanel/MainRow/RightCol/TopStatusRow/LuckIcon
@onready var gold_digits_label: Label = $Root/ClockPanel/MainRow/RightCol/GoldTray/HBox/GoldDigitsLabel
@onready var clock_bar: DayClockBar = $Root/ClockPanel/MainRow/ClockBar
@onready var vitality_dock: HBoxContainer = $Root/VitalityDock
@onready var health_panel: Control = $Root/VitalityDock/HealthPanel
@onready var energy_label: Label = $Root/VitalityDock/EnergyPanel/EnergyLabel
@onready var energy_bar: StatBar = $Root/VitalityDock/EnergyPanel/EnergyBar
@onready var hotbar_row: HBoxContainer = $Root/ActionRow/HotbarRow
@onready var health_label: Label = $Root/VitalityDock/HealthPanel/HealthLabel
@onready var health_bar: StatBar = $Root/VitalityDock/HealthPanel/HealthBar
var _hotbar_slots: Array = []
var _hotbar_icon_cache: Dictionary = {}
func _ready() -> void:
	area_banner.modulate.a = 0.0
	toast_pill.modulate.a = 0.0
	_build_hotbar()

	GameState.state_changed.connect(_refresh)
	GameState.affection_changed.connect(_on_affection_changed)
	GameState.friendship_changed.connect(_on_friendship_changed)
	GameState.inventory_changed.connect(_on_inventory_changed)
	GameState.toast_requested.connect(show_toast)
	GameState.season_changed.connect(_on_season_changed)
	GameState.weather_changed.connect(_on_weather_changed)
	GameState.farm_changed.connect(_refresh)
	GameState.date_changed.connect(_on_date_changed)
	GameState.coins_changed.connect(_on_coins_changed)
	GameState.tool_changed.connect(_on_tool_changed)
	GameState.tools_changed.connect(_refresh_tool_belt)
	GameState.clock_changed.connect(_on_clock_changed)
	GameState.energy_changed.connect(_on_energy_changed)
	GameState.health_changed.connect(_on_health_changed)
	GameState.day_started.connect(_on_day_started)
	SceneManager.scene_changed.connect(_on_scene_changed)
	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.dialogue_finished.connect(_on_dialogue_finished)
	var show_bottom := not DialogueManager.is_active
	if action_row != null:
		action_row.visible = show_bottom
	if tool_belt_bg != null:
		tool_belt_bg.visible = show_bottom
	if active_tool_banner != null:
		active_tool_banner.visible = show_bottom
	if vitality_dock != null:
		vitality_dock.visible = show_bottom
	if tool_belt != null:
		_build_tool_belt()
	_refresh()
	if quest_btn != null:
		quest_btn.pressed.connect(_on_quest_pressed)
	if backpack_btn != null:
		backpack_btn.pressed.connect(_on_backpack_pressed)
	settings_btn.pressed.connect(_on_settings_pressed)
	set_process(true)


func _process(delta: float) -> void:
	if quest_btn != null:
		var has_quest := (not GameState.active_quests.is_empty()) or (not GameState.available_quests.is_empty())
		if has_quest:
			_quest_pulse += delta * 3.2
			var g := 0.94 + 0.08 * sin(_quest_pulse)
			quest_btn.modulate = Color(1.0, g, 0.88, 1.0)
		else:
			quest_btn.modulate = Color.WHITE


func _on_dialogue_started(_story_id: String) -> void:
	if action_row != null:
		action_row.visible = false
	if tool_belt_bg != null:
		tool_belt_bg.visible = false
	if active_tool_banner != null:
		active_tool_banner.visible = false
	if vitality_dock != null:
		vitality_dock.visible = false


func _on_dialogue_finished(_story_id: String) -> void:
	if action_row != null:
		action_row.visible = true
	if tool_belt_bg != null:
		tool_belt_bg.visible = true
	if active_tool_banner != null:
		active_tool_banner.visible = true
	if vitality_dock != null:
		vitality_dock.visible = true
func _on_affection_changed(_val: int) -> void:
	_refresh()


func _on_friendship_changed(_npc_id: String, _points: int, _hearts: int) -> void:
	_refresh()


func _on_inventory_changed(_id: String, _count: int) -> void:
	_refresh()


func _on_scene_changed(scene_id: String) -> void:
	_refresh()
	show_area_banner(SceneManager.get_scene_title(scene_id))


func _refresh() -> void:
	var area_name := SceneManager.get_scene_title(GameState.current_scene_id)
	title_area_label.text = area_name
	if date_label != null:
		date_label.text = "📅 " + GameState.get_date_text()
	player_label.text = "主角：%s   伙伴：%s" % [GameState.player_name, GameState.get_companion_name()]
	affection_label.text = "%s ♥%d" % [GameState.get_companion_name(), GameState.get_npc_hearts("companion")]
	flower_label.text = "野花 %d" % GameState.get_item_count("wildflower")
	if coin_label != null:
		coin_label.text = "金币 %d" % GameState.coins
	if gold_digits_label != null:
		gold_digits_label.text = "%d G" % GameState.coins
	if keepsake_label != null:
		keepsake_label.text = GameState.get_keepsake_summary()
	if wish_label != null:
		wish_label.text = GameState.get_current_wish_hint()
	if farm_label != null:
		farm_label.text = GameState.get_farm_summary()
	if quest_label != null:
		quest_label.text = GameState.get_active_quest_hint()
	_refresh_status_icons()
	_refresh_tool_belt()
	_refresh_hotbar()
	_refresh_clock()
	_refresh_energy()
	_refresh_health()

func _build_hotbar() -> void:
	if hotbar_row == null:
		return
	for child in hotbar_row.get_children():
		child.free()
	_hotbar_slots.clear()
	for i in range(GameState.HOTBAR_SIZE):
		var slot := InventorySlotScript.new()
		slot.name = "HotbarSlot_%d" % i
		slot.custom_minimum_size = Vector2(40, 42)
		slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slot.flat = true
		slot.focus_mode = Control.FOCUS_NONE
		slot.tooltip_text = "点击使用/选中；在背包中拖拽物品可放入快捷栏"
		slot.pressed.connect(_on_hotbar_slot_clicked.bind(i))
		var disc := TextureRect.new()
		disc.name = "Disc"
		disc.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		disc.set_anchors_preset(Control.PRESET_FULL_RECT)
		disc.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		disc.texture = DISC_IDLE_TEX
		slot.add_child(disc)
		var icon := TextureRect.new()
		icon.name = "Icon"
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.set_anchors_preset(Control.PRESET_CENTER)
		icon.offset_left = -12.0
		icon.offset_top = -12.0
		icon.offset_right = 12.0
		icon.offset_bottom = 12.0
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(icon)
		var count_lbl := Label.new()
		count_lbl.name = "Count"
		count_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		count_lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		count_lbl.offset_top = -16.0
		count_lbl.offset_right = -2.0
		count_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		count_lbl.add_theme_font_size_override("font_size", 12)
		count_lbl.add_theme_color_override("font_color", Color(1.0, 0.99, 0.94, 1.0))
		count_lbl.add_theme_color_override("font_outline_color", Color(0.18, 0.10, 0.06, 1.0))
		count_lbl.add_theme_constant_override("outline_size", 2)
		count_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(count_lbl)
		var key_lbl := Label.new()
		key_lbl.name = "KeyLabel"
		key_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		var hotbar_keys := ["9", "0", "-", "="]
		key_lbl.text = hotbar_keys[i] if i < hotbar_keys.size() else str(i + 1)
		key_lbl.position = Vector2(3, 24)
		key_lbl.add_theme_font_size_override("font_size", 12)
		key_lbl.add_theme_color_override("font_color", Color(1.0, 0.98, 0.88, 1.0))
		key_lbl.add_theme_color_override("font_outline_color", Color(0.18, 0.10, 0.06, 1.0))
		key_lbl.add_theme_constant_override("outline_size", 2)
		key_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(key_lbl)
		hotbar_row.add_child(slot)
		_hotbar_slots.append(slot)
	_refresh_hotbar()


func _refresh_hotbar() -> void:
	for i in range(_hotbar_slots.size()):
		var slot := _hotbar_slots[i] as Button
		if slot == null:
			continue
		var item_id := GameState.get_hotbar_id(i)
		var cnt := GameState.get_item_count(item_id) if not item_id.is_empty() else 0
		slot.configure("hotbar", i, item_id, cnt)
		var disc := slot.get_node_or_null("Disc") as TextureRect
		var icon := slot.get_node_or_null("Icon") as TextureRect
		var count_lbl := slot.get_node_or_null("Count") as Label
		if disc != null:
			disc.texture = DISC_ACTIVE_TEX if cnt > 0 else DISC_IDLE_TEX
			disc.modulate = Color(1, 1, 1, 1) if cnt > 0 else Color(0.8, 0.8, 0.84, 0.8)
		if icon != null:
			if cnt > 0:
				var icon_path := GameState.get_item_icon(item_id)
				if not _hotbar_icon_cache.has(icon_path):
					_hotbar_icon_cache[icon_path] = load(icon_path) as Texture2D if ResourceLoader.exists(icon_path) else null
				icon.texture = _hotbar_icon_cache.get(icon_path, null) as Texture2D
				icon.visible = icon.texture != null
			else:
				icon.visible = false
		if count_lbl != null:
			count_lbl.text = str(cnt) if cnt > 0 else ""
			count_lbl.visible = cnt > 0


func _on_hotbar_slot_clicked(index: int) -> void:
	GameState.use_hotbar_slot(index)
	_refresh_hotbar()


func _set_atlas_region(tex_rect: TextureRect, col: int, row: int) -> void:
	if tex_rect == null or STATUS_ICON_ATLAS == null:
		return
	var at := tex_rect.texture as AtlasTexture
	if at == null or at.atlas != STATUS_ICON_ATLAS:
		at = AtlasTexture.new()
		at.atlas = STATUS_ICON_ATLAS
		tex_rect.texture = at
	at.region = Rect2(col * 16, row * 16, 16, 16)


func _refresh_status_icons() -> void:
	var s_idx := maxi(0, GameState.SEASONS.find(GameState.current_season))
	_set_atlas_region(season_icon, s_idx, 1)
	if season_icon != null:
		season_icon.tooltip_text = GameState.get_season_name()

	var w_idx := maxi(0, GameState.WEATHERS.find(GameState.current_weather))
	_set_atlas_region(weather_icon, w_idx, 0)
	if weather_icon != null:
		weather_icon.tooltip_text = "今天：%s · 明天：%s" % [GameState.get_weather_name(), GameState.get_tomorrow_weather_name()]

	if luck_icon != null:
		var is_good := GameState.daily_luck >= 0.05
		var is_bad := GameState.daily_luck <= -0.05
		_set_atlas_region(luck_icon, 4 if is_good else 5, 1)
		luck_icon.modulate = Color(1, 1, 1, 1) if is_good else (Color(0.86, 0.62, 0.72, 1) if is_bad else Color(0.95, 0.94, 1.0, 1))
		luck_icon.tooltip_text = GameState.get_luck_badge()


func _refresh_clock() -> void:
	if clock_time_label == null:
		return
	clock_time_label.text = "%s %s" % [GameState.get_clock_text(), GameState.get_clock_phase_text()]
	clock_time_label.add_theme_color_override(
		"font_color",
		Color(0.68, 0.14, 0.12, 1.0) if GameState.is_late_night() else Color(0.28, 0.16, 0.10, 1.0)
	)
	if clock_day_label != null:
		var season_short := GameState.get_season_name().substr(0, 1)
		clock_day_label.text = "%s %d日·%s" % [season_short, GameState.current_day, GameState.get_weekday_name()]
		clock_day_label.tooltip_text = "%s · %s" % [GameState.get_date_text(), GameState.get_luck_badge()]
	if clock_bar != null:
		clock_bar.set_clock(GameState.get_clock_ratio(), GameState.get_clock_phase_text())


func _on_clock_changed(_minutes: int) -> void:
	_refresh_clock()


func _on_energy_changed(_value: float, _max_value: float) -> void:
	_refresh_energy()


func _refresh_health() -> void:
	if health_label == null or health_bar == null:
		return
	health_bar.set_values(GameState.health, GameState.max_health)
	var cur_h := int(round(GameState.health))
	var max_h := int(round(GameState.max_health))
	var ratio := clampf(GameState.health / maxf(1.0, GameState.max_health), 0.0, 1.0)
	health_label.text = "%d" % cur_h
	health_bar.tooltip_text = "生命 %d / %d" % [cur_h, max_h]
	health_label.add_theme_color_override("font_color", Color(1.0, 0.48, 0.44, 1.0) if ratio <= 0.3 else Color(1.0, 0.92, 0.90, 1.0))
	if health_panel != null:
		var in_danger := (cur_h < max_h) or (GameState.current_scene_id in ["mine", "whispering_woods"])
		health_panel.modulate.a = 1.0 if in_danger else 0.78
func _on_health_changed(_value: float, _max_value: float) -> void:
	_refresh_health()


func _on_day_started(_report: Dictionary) -> void:
	_refresh_clock()
	_refresh_energy()
	_refresh_health()
	_refresh()


func show_area_banner(area_name: String) -> void:
	area_banner_label.text = area_name
	if _banner_tween != null and _banner_tween.is_running():
		_banner_tween.kill()
	area_banner.modulate.a = 0.0
	_banner_tween = create_tween()
	_banner_tween.tween_property(area_banner, "modulate:a", 1.0, 0.35)
	_banner_tween.tween_interval(1.6)
	_banner_tween.tween_property(area_banner, "modulate:a", 0.0, 0.5)


func show_toast(msg: String) -> void:
	toast_label.text = msg
	if _toast_tween != null and _toast_tween.is_running():
		_toast_tween.kill()
	toast_pill.modulate.a = 0.0
	_toast_tween = create_tween()
	_toast_tween.tween_property(toast_pill, "modulate:a", 1.0, 0.2)
	_toast_tween.tween_interval(1.5)
	_toast_tween.tween_property(toast_pill, "modulate:a", 0.0, 0.4)


func _on_season_changed(_new_season: String) -> void:
	_refresh()


func _on_weather_changed(_new_weather: String) -> void:
	_refresh()


func _on_date_changed(_year: int, _season: String, _day: int) -> void:
	_refresh()


func _on_settings_pressed() -> void:
	settings_requested.emit()


func _on_quest_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	quest_journal_requested.emit()


func _on_backpack_pressed() -> void:
	AudioManager.play_sfx("ui_click")
	backpack_requested.emit()

func _on_coins_changed(_val: int) -> void:
	_refresh()


func _on_tool_changed(_tool_id: String) -> void:
	_refresh_tool_belt()


func _build_tool_belt() -> void:
	_tool_slots.clear()
	for child in tool_belt.get_children():
		child.queue_free()
	for idx in range(GameState.TOOL_ORDER.size()):
		var tool_id := GameState.TOOL_ORDER[idx]
		var meta: Dictionary = GameState.TOOL_META.get(tool_id, {})
		var slot := Button.new()
		slot.name = "ToolSlot_%s" % tool_id
		slot.custom_minimum_size = Vector2(48, 50)
		slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slot.flat = true
		slot.focus_mode = Control.FOCUS_NONE
		var base_tip := "%d · %s：%s" % [idx + 1, str(meta.get("name", tool_id)), str(meta.get("desc", ""))]
		slot.tooltip_text = base_tip
		slot.pressed.connect(_on_tool_slot_clicked.bind(tool_id))

		var disc := TextureRect.new()
		disc.name = "Disc"
		disc.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		disc.set_anchors_preset(Control.PRESET_FULL_RECT)
		disc.offset_top = 4.0
		disc.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		disc.texture = DISC_IDLE_TEX
		slot.add_child(disc)

		var icon_rect := TextureRect.new()
		icon_rect.name = "ToolIcon"
		icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon_rect.set_anchors_preset(Control.PRESET_CENTER)
		icon_rect.offset_left = -15.0
		icon_rect.offset_top = -14.0
		icon_rect.offset_right = 15.0
		icon_rect.offset_bottom = 16.0
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var icon_path := str(meta.get("icon", ""))
		if ResourceLoader.exists(icon_path):
			icon_rect.texture = load(icon_path) as Texture2D
		slot.add_child(icon_rect)

		var key_lbl := Label.new()
		key_lbl.name = "KeyLabel"
		key_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		key_lbl.text = str(idx + 1)
		key_lbl.position = Vector2(4, 27)
		key_lbl.add_theme_font_size_override("font_size", 12)
		key_lbl.add_theme_color_override("font_color", Color(1.0, 0.98, 0.88, 1.0))
		key_lbl.add_theme_color_override("font_outline_color", Color(0.18, 0.10, 0.06, 1.0))
		key_lbl.add_theme_constant_override("outline_size", 2)
		key_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(key_lbl)

		var ind := TextureRect.new()
		ind.name = "Indicator"
		ind.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ind.texture = INDICATOR_TEX
		ind.custom_minimum_size = Vector2(14, 10)
		ind.position = Vector2(17, -4)
		ind.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ind.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ind.visible = false
		slot.add_child(ind)

		tool_belt.add_child(slot)
		_tool_slots.append({"tool_id": tool_id, "disc": disc, "ind": ind, "slot": slot, "tip": base_tip})
	_refresh_tool_belt()


func _on_tool_slot_clicked(tool_id: String) -> void:
	AudioManager.play_sfx("ui_click")
	GameState.set_active_tool(tool_id)


func _refresh_tool_belt() -> void:
	for entry in _tool_slots:
		var tool_id := str(entry["tool_id"])
		var owned := GameState.has_tool(tool_id)
		var active := owned and tool_id == GameState.active_tool
		var disc := entry["disc"] as TextureRect
		var ind := entry["ind"] as TextureRect
		var slot := entry["slot"] as Button
		if disc != null:
			disc.texture = DISC_ACTIVE_TEX if active else DISC_IDLE_TEX
			disc.modulate = Color(1, 1, 1, 1) if active else Color(0.9, 0.88, 0.85, 0.92)
		if slot != null:
			slot.modulate = Color(1, 1, 1, 1) if owned else Color(1, 1, 1, 0.4)
			slot.tooltip_text = str(entry["tip"]) if owned else "%s\n%s" % [str(entry["tip"]), GameState.get_tool_unlock_hint(tool_id)]
		if ind != null:
			ind.visible = active
	if active_tool_label != null:
		var idx := GameState.TOOL_ORDER.find(GameState.active_tool)
		var meta: Dictionary = GameState.TOOL_META.get(GameState.active_tool, {})
		var tool_name := GameState.get_tool_display_name(GameState.active_tool)
		var tool_desc := str(meta.get("desc", ""))
		if tool_desc.is_empty():
			active_tool_label.text = "【%d】%s · [F/左键] 使用" % [idx + 1 if idx >= 0 else 1, tool_name]
		else:
			active_tool_label.text = "【%d】%s · %s · [F/左键] 使用" % [idx + 1 if idx >= 0 else 1, tool_name, tool_desc]

func _get_ski_slash_texture() -> Texture2D:
	if _ski_slash_tex != null:
		return _ski_slash_tex
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var outline := Color(0.24, 0.14, 0.16, 1.0)
	var fill := Color(1.0, 1.0, 1.0, 1.0)
	for i in range(10):
		var px := 11 - int(i * 0.8)
		var py := 3 + i
		for ox in range(-1, 3):
			for oy in range(-1, 2):
				img.set_pixel(clampi(px + ox, 0, 15), clampi(py + oy, 0, 15), outline)
	for i in range(10):
		var px := 11 - int(i * 0.8)
		var py := 3 + i
		img.set_pixel(px, py, fill)
		img.set_pixel(px + 1, py, fill)
	_ski_slash_tex = ImageTexture.create_from_image(img)
	return _ski_slash_tex


func _make_ski_glyph_rect(ch: String) -> Rect2:
	if ch.length() == 0:
		return Rect2()
	var code := ch.unicode_at(0)
	if code >= 48 and code <= 57:
		return Rect2((code - 48) * 16, 0, 16, 16)
	if ch == ":":
		return Rect2(10 * 16, 0, 16, 16)
	if code >= 65 and code <= 76:
		return Rect2((code - 65) * 16, 16, 16, 16)
	if code >= 77 and code <= 88:
		return Rect2((code - 77) * 16, 32, 16, 16)
	if ch == "Y":
		return Rect2(0, 48, 16, 16)
	if ch == "Z":
		return Rect2(16, 48, 16, 16)
	if ch == ".":
		return Rect2(11 * 16, 48, 16, 16)
	if ch == "-":
		return Rect2(7 * 16, 48, 16, 16)
	return Rect2()


func set_ski_timer_state(active: bool, elapsed: float = 0.0, gates_passed: int = 0, total_gates: int = 6) -> void:
	if ski_timer_banner == null or ski_glyph_row == null:
		return
	ski_timer_banner.visible = active
	if not active:
		return
	for child in ski_glyph_row.get_children():
		child.free()
	var text := ("TIME %04.1fS  GATES %d/%d" % [elapsed, gates_passed, total_gates]).to_upper()
	for idx in range(text.length()):
		var ch := text.substr(idx, 1)
		if ch == " ":
			var sp := Control.new()
			sp.custom_minimum_size = Vector2(7, 16)
			ski_glyph_row.add_child(sp)
			continue
		var tr := TextureRect.new()
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tr.custom_minimum_size = Vector2(14, 16)
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if ch == "/":
			tr.texture = _get_ski_slash_texture()
		else:
			var region := _make_ski_glyph_rect(ch)
			if region.size.x > 0 and SKI_FONT_ATLAS != null:
				var at := AtlasTexture.new()
				at.atlas = SKI_FONT_ATLAS
				at.region = region
				tr.texture = at
		ski_glyph_row.add_child(tr)


func _refresh_energy() -> void:
	if energy_label == null or energy_bar == null:
		return
	energy_bar.set_values(GameState.energy, GameState.max_energy)
	var cur_e := int(round(GameState.energy))
	var max_e := int(round(GameState.max_energy))
	var exhausted := GameState.energy <= 0.0
	var low_e := GameState.energy <= 54.0
	energy_label.text = "力竭" if exhausted else ("%d[X]" % cur_e if low_e else "%d" % cur_e)
	energy_bar.tooltip_text = "体力 %d / %d · 按 [X] 进食" % [cur_e, max_e]
	energy_label.add_theme_color_override(
		"font_color",
		Color(1.0, 0.45, 0.38, 1.0) if exhausted else (Color(1.0, 0.86, 0.44, 1.0) if low_e else Color(0.94, 1.0, 0.88, 1.0))
	)
