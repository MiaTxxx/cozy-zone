extends CanvasLayer

signal settings_requested
signal backpack_requested
signal quest_journal_requested

const SLOT_ACTIVE_TEX := preload("res://assets/ui/hud_slot_active_9slice.png")
const SLOT_IDLE_TEX := preload("res://assets/ui/hud_slot_idle_9slice.png")
const INDICATOR_TEX := preload("res://assets/ui/sunnyside/indicator.png")
const SKI_FONT_ATLAS := preload("res://assets/sprites/ski/ski_font_atlas.png")
const STATUS_ICON_ATLAS := preload("res://assets/ui/orchard_status.png")
const InventorySlotScript := preload("res://scripts/ui/inventory_slot.gd")
# Toasts are the one HUD surface that must stay readable while a full-screen
# overlay is up: "金币不够" from a shop, the save/energy notices from the pause
# menu, the bag's "吃下…" line. They live in their own CanvasLayer (ToastLayer
# in hud.tscn, layer 90) above every overlay (<= 61) and below SceneManager's
# fade (100); inside the HUD layer (20) a modal's Dim painted straight over them.
const TOAST_HOLD_SEC := 1.5
const TOAST_QUEUE_MAX := 3
# Default lane sits above the hotbar; while a dialogue page owns the bottom
# third, a toast would cover the line the player is reading (choice effects
# grant items/coins while the next page loads). Lift it above the dialogue.
const TOAST_TOP_DEFAULT := -204.0
const TOAST_BOTTOM_DEFAULT := -132.0
const TOAST_TOP_DIALOGUE := -480.0
const TOAST_BOTTOM_DIALOGUE := -408.0
# The chat log lives for the whole visit and is never closed, so a rolling
# window keeps an evening of chatter from growing it without bound.
const MP_CHAT_MAX_PARAGRAPHS := 40

var _banner_tween: Tween = null
var _toast_tween: Tween = null
var _toast_queue: Array[String] = []
var _ski_glyphs: Array[TextureRect] = []
var _ski_glyph_tex: Dictionary = {}
var _tool_banner_tween: Tween = null
var _tool_slots: Array[Dictionary] = []
var _ski_slash_tex: Texture2D = null
var _quest_pulse: float = 0.0
var _quest_actionable: bool = false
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
@onready var toast_pill: NinePatchRect = $ToastLayer/ToastPill
@onready var toast_label: Label = $ToastLayer/ToastPill/ToastLabel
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
@onready var vitality_dock: Control = $Root/VitalityDock
@onready var health_panel: Control = $Root/VitalityDock/HealthPanel
@onready var energy_label: Label = $Root/VitalityDock/EnergyPanel/EnergyLabel
@onready var energy_bar: StatBar = $Root/VitalityDock/EnergyPanel/EnergyBar
@onready var hotbar_row: HBoxContainer = $Root/ActionRow/HotbarRow
@onready var health_label: Label = $Root/VitalityDock/HealthPanel/HealthLabel
@onready var health_bar: StatBar = $Root/VitalityDock/HealthPanel/HealthBar
var _hotbar_slots: Array = []
var _hotbar_icon_cache: Dictionary = {}
var _mp_chat_panel: PanelContainer = null
var _mp_chat_log: RichTextLabel = null
var _mp_chat_input: LineEdit = null
var _mp_chat_idle_timer: float = 0.0
var _mp_chat_typing: bool = false
var _pickup_feed: VBoxContainer = null
var _prev_inventory: Dictionary = {}
var _pickup_feed_armed: bool = false
var _onboarding_pill: PanelContainer = null
var _onboarding_lbl: Label = null
var _seed_badge_icon: TextureRect = null
var _water_gauge_fill: ColorRect = null
var _buff_bar: HBoxContainer = null
var _buff_bar_accum: float = 0.0
var _minimap: Control = null
var _sleep_vote_panel: PanelContainer = null
var _sleep_vote_label: Label = null
var _eviction_panel: PanelContainer = null
var _eviction_label: Label = null
var _mp_quick_bar: HBoxContainer = null
var _mp_claim_btn: Button = null
var _mp_farm_btn: Button = null
func _ready() -> void:
	area_banner.modulate.a = 0.0
	toast_pill.modulate.a = 0.0
	if active_tool_banner != null:
		active_tool_banner.modulate.a = 0.0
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
	_style_hud()
	_setup_multiplayer_hud()
	_setup_pickup_feed()
	_setup_onboarding_pill()
	_setup_buff_bar()
	_setup_minimap()
	_setup_toast_anchor_guard()
	set_process(true)


func _setup_pickup_feed() -> void:
	var root_ctrl := get_node_or_null("Root") as Control
	if root_ctrl == null:
		return
	_prev_inventory = GameState.inventory.duplicate()
	_pickup_feed = VBoxContainer.new()
	_pickup_feed.name = "PickupFeed"
	_pickup_feed.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pickup_feed.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_pickup_feed.offset_left = 14.0
	_pickup_feed.offset_right = 230.0
	_pickup_feed.offset_top = -310.0
	_pickup_feed.offset_bottom = -108.0
	_pickup_feed.alignment = BoxContainer.ALIGNMENT_END
	_pickup_feed.add_theme_constant_override("separation", 4)
	root_ctrl.add_child(_pickup_feed)
	GameState.inventory_changed.connect(_on_inventory_pickup_feed)
	_pickup_feed_armed = true


func _on_inventory_pickup_feed(item_id: String, new_count: int) -> void:
	var prev := int(_prev_inventory.get(item_id, 0))
	_prev_inventory[item_id] = new_count
	if not _pickup_feed_armed or _pickup_feed == null or not is_instance_valid(_pickup_feed):
		return
	if new_count <= prev or DialogueManager.is_active:
		return
	var gained := new_count - prev
	if gained > 30:
		return
	if _pickup_feed.get_child_count() >= 4:
		var oldest := _pickup_feed.get_child(0)
		_pickup_feed.remove_child(oldest)
		oldest.queue_free()
	var pill := PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.18, 0.12, 0.08, 0.84)
	st.border_color = Color(0.76, 0.56, 0.30, 0.92)
	st.set_border_width_all(1)
	st.set_corner_radius_all(6)
	st.content_margin_left = 7
	st.content_margin_right = 9
	st.content_margin_top = 4
	st.content_margin_bottom = 4
	pill.add_theme_stylebox_override("panel", st)
	var hb := HBoxContainer.new()
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_theme_constant_override("separation", 6)
	var ipath := GameState.get_item_icon(item_id)
	if not ipath.is_empty() and ResourceLoader.exists(ipath):
		var ic := TextureRect.new()
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ic.texture = load(ipath) as Texture2D
		ic.custom_minimum_size = Vector2(18, 18)
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hb.add_child(ic)
	var lb := Label.new()
	lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lb.add_theme_font_size_override("font_size", 12)
	lb.add_theme_color_override("font_color", Color(1.0, 0.95, 0.80, 1.0))
	lb.text = "%s +%d" % [str(GameState.ITEM_NAMES.get(item_id, item_id)), gained]
	hb.add_child(lb)
	pill.add_child(hb)
	_pickup_feed.add_child(pill)
	pill.modulate.a = 0.0
	var tw := pill.create_tween()
	tw.tween_property(pill, "modulate:a", 1.0, 0.16)
	tw.tween_interval(2.0)
	tw.tween_property(pill, "modulate:a", 0.0, 0.45)
	tw.tween_callback(pill.queue_free)


func _setup_minimap() -> void:
	var root_ctrl := get_node_or_null("Root") as Control
	if root_ctrl == null:
		return
	var mm := preload("res://scripts/ui/minimap_widget.gd").new()
	root_ctrl.add_child(mm)
	_minimap = mm


func _setup_toast_anchor_guard() -> void:
	if toast_pill == null:
		return
	var guard: Node = preload("res://scripts/ui/toast_anchor_guard.gd").new()
	guard.name = "ToastAnchorGuard"
	guard.process_mode = Node.PROCESS_MODE_ALWAYS
	guard.set("hud_ref", weakref(self))
	add_child(guard)


func _process(delta: float) -> void:
	if toast_pill != null and toast_pill.modulate.a > 0.01:
		_position_toast_pill()
	_buff_bar_accum += delta
	if _buff_bar_accum >= 0.5:
		_buff_bar_accum = 0.0
		_refresh_buff_bar()
	if quest_btn != null:
		# Cached in _refresh(): walking the quest ledger every frame grew into
		# per-frame work once completed quests piled up.
		if _quest_actionable:
			_quest_pulse += delta * 3.2
			var g := 0.94 + 0.08 * sin(_quest_pulse)
			quest_btn.modulate = Color(1.0, g, 0.88, 1.0)
		else:
			quest_btn.modulate = Color.WHITE
	if _mp_chat_panel != null and not _mp_chat_typing and _mp_chat_idle_timer > 0.0:
		_mp_chat_idle_timer -= delta
	if GameState.farm_eviction_seconds > 0.0:
		GameState.farm_eviction_seconds = maxf(0.0, GameState.farm_eviction_seconds - delta)
		if _eviction_panel != null and _eviction_label != null:
			_eviction_panel.visible = GameState.farm_eviction_seconds > 0.01
			_eviction_label.text = "⚠ 进门权限已撤销，%.0f 秒后返回自家农场（已获物品均保留）" % ceilf(GameState.farm_eviction_seconds)
	elif _eviction_panel != null and _eviction_panel.visible:
		_eviction_panel.visible = false
		if _mp_chat_idle_timer <= 0.0:
			_mp_chat_panel.modulate.a = 0.28


func _has_actionable_quest() -> bool:
	# Completed quests stay in active_quests (they are the payout ledger, and the
	# journal reads them), so testing the array for emptiness made the button
	# pulse forever over "今天没有新的委托". Mirror get_active_quest_hint instead.
	for raw in GameState.active_quests:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		if str((raw as Dictionary).get("status", "active")) == "active":
			return true
	return not GameState.available_quests.is_empty()


func _setup_buff_bar() -> void:
	var root_ctrl := get_node_or_null("Root") as Control
	if root_ctrl == null:
		return
	_buff_bar = HBoxContainer.new()
	_buff_bar.name = "BuffBar"
	_buff_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_buff_bar.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_buff_bar.offset_left = -360.0
	_buff_bar.offset_right = -14.0
	_buff_bar.offset_top = 200.0
	_buff_bar.offset_bottom = 228.0
	_buff_bar.alignment = BoxContainer.ALIGNMENT_END
	_buff_bar.add_theme_constant_override("separation", 6)
	root_ctrl.add_child(_buff_bar)
	_refresh_buff_bar()


func _refresh_buff_bar() -> void:
	if _buff_bar == null or not is_instance_valid(_buff_bar):
		return
	for ch in _buff_bar.get_children():
		_buff_bar.remove_child(ch)
		ch.queue_free()
	if GameState.active_buffs.is_empty() or DialogueManager.is_active:
		_buff_bar.visible = false
		return
	_buff_bar.visible = true
	for raw_k in GameState.active_buffs.keys():
		var b: Dictionary = GameState.active_buffs[raw_k]
		var rem := maxi(0, int(ceil(float(b.get("remaining", 0.0)))))
		var pill := PanelContainer.new()
		pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.18, 0.28, 0.22, 0.88)
		st.border_color = Color(0.56, 0.86, 0.58, 0.95)
		st.set_border_width_all(1)
		st.set_corner_radius_all(6)
		st.content_margin_left = 7
		st.content_margin_right = 7
		st.content_margin_top = 3
		st.content_margin_bottom = 3
		pill.add_theme_stylebox_override("panel", st)
		var lb := Label.new()
		lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lb.add_theme_font_size_override("font_size", 11)
		lb.add_theme_color_override("font_color", Color(0.92, 1.0, 0.90, 1.0))
		lb.text = "%s %d:%02d" % [str(b.get("label", "")), rem / 60, rem % 60]
		pill.add_child(lb)
		_buff_bar.add_child(pill)


func _setup_onboarding_pill() -> void:
	var root_ctrl := get_node_or_null("Root") as Control
	if root_ctrl == null:
		return
	_onboarding_pill = PanelContainer.new()
	_onboarding_pill.name = "OnboardingPill"
	_onboarding_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_onboarding_pill.position = Vector2(14.0, 250.0)
	_onboarding_pill.custom_minimum_size = Vector2(308.0, 0.0)
	_onboarding_pill.size = Vector2(308.0, 40.0)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.22, 0.14, 0.09, 0.80)
	st.border_color = Color(0.84, 0.66, 0.36, 0.90)
	st.set_border_width_all(1)
	st.set_corner_radius_all(7)
	st.content_margin_left = 10
	st.content_margin_right = 10
	st.content_margin_top = 5
	st.content_margin_bottom = 5
	_onboarding_pill.add_theme_stylebox_override("panel", st)
	_onboarding_lbl = Label.new()
	_onboarding_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_onboarding_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_onboarding_lbl.add_theme_font_size_override("font_size", 11)
	_onboarding_lbl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.82, 1.0))
	_onboarding_pill.add_child(_onboarding_lbl)
	root_ctrl.add_child(_onboarding_pill)
	_refresh_onboarding_pill()


func _refresh_onboarding_pill() -> void:
	if _onboarding_pill == null or _onboarding_lbl == null:
		return
	var st := GameState.get_onboarding_status()
	if bool(st.get("done", true)) or DialogueManager.is_active or (DisplayServer.get_name() != "headless" and bool(GameState.get_flag("met_companion", false))):
		_onboarding_pill.visible = false
		return
	_onboarding_pill.visible = true
	_onboarding_lbl.text = "%s\n%s" % [str(st.get("title", "")), str(st.get("hint", ""))]


func _on_dialogue_started(_story_id: String) -> void:
	if _onboarding_pill != null:
		_onboarding_pill.visible = false
	# A story can start on top of an open chatbox (arrival strolls, bench
	# moments). The focused LineEdit eats the interact key, so the dialogue could
	# not be advanced until the player clicked back into it.
	if _mp_chat_typing:
		_close_mp_chat_input()
	if _mp_chat_panel != null:
		_mp_chat_panel.visible = false
	if _minimap != null:
		_minimap.visible = false
	if _sleep_vote_panel != null:
		_sleep_vote_panel.visible = false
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
	if _mp_chat_panel != null:
		_mp_chat_panel.visible = true
	if _minimap != null:
		_minimap.visible = not bool(_minimap.call("is_user_hidden"))
	if _sleep_vote_panel != null:
		_on_mp_sleep_votes_changed(NetworkManager.sleep_ready_count, NetworkManager.sleep_total_online)
	_refresh_onboarding_pill()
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
		date_label.text = GameState.get_date_text()
	if NetworkManager.is_client():
		player_label.text = "主角：%s · 在线 %d 人" % [GameState.player_name, NetworkManager.get_online_player_count()]
	else:
		player_label.text = "主角：%s   伙伴：%s" % [GameState.player_name, GameState.get_companion_name()]
	affection_label.text = "%s  %d" % [GameState.get_companion_name(), GameState.get_npc_hearts("companion")]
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
		quest_label.tooltip_text = quest_label.text
		if quest_label.text.length() > 26:
			quest_label.text = "新委托 ×%d · J 查看" % GameState.available_quests.size() if quest_label.text.begins_with("风车集市") else quest_label.text.left(24) + "…"
	_quest_actionable = _has_actionable_quest()
	_refresh_status_icons()
	_refresh_tool_belt()
	_refresh_hotbar()
	_refresh_clock()
	_refresh_energy()
	_refresh_health()
	_refresh_onboarding_pill()

const BELT_EXTENT := Vector2(60, 66)
const TOOL_SHEET := preload("res://assets/ui/orchard_tools.png")
# Pixel bounds in the painted sheet. The gutters differ between columns.
const TOOL_REGIONS := {
	"seed": Rect2(35, 14, 352, 397),
	"water": Rect2(405, 26, 427, 379),
	"harvest": Rect2(853, 15, 388, 399),
	"axe": Rect2(22, 424, 388, 381),
	"pickaxe": Rect2(430, 435, 379, 371),
	"shovel": Rect2(863, 416, 373, 407),
	"rod": Rect2(18, 828, 372, 411),
	"sword": Rect2(432, 835, 371, 405),
	"lock": Rect2(869, 828, 348, 408),
}

func _belt_art(id: String, rect: Rect2) -> TextureRect:
	var atlas := AtlasTexture.new()
	atlas.atlas = TOOL_SHEET
	atlas.region = TOOL_REGIONS[id]
	atlas.filter_clip = true
	var art := TextureRect.new()
	art.texture = atlas
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	art.position = rect.position
	art.size = rect.size
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return art


func _belt_key(slot: Button, key: String) -> void:
	var cap := Label.new()
	cap.name = "KeyLabel"
	cap.text = key
	cap.position = Vector2(3, 2)
	cap.size = Vector2(21, 20)
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cap.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	Harvest.font(cap, 16, Color.WHITE)
	cap.add_theme_font_override("font", ThemeDB.fallback_font)
	cap.add_theme_stylebox_override("normal", Harvest.box(Color("483125"), Color.TRANSPARENT, 5, 0))
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(cap)


func _build_hotbar() -> void:
	if hotbar_row == null:
		return
	for child in hotbar_row.get_children():
		child.free()
	_hotbar_slots.clear()
	for i in range(GameState.HOTBAR_SIZE):
		var slot := InventorySlotScript.new()
		slot.name = "HotbarSlot_%d" % i
		slot.custom_minimum_size = BELT_EXTENT
		slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slot.flat = true
		slot.focus_mode = Control.FOCUS_NONE
		slot.tooltip_text = "点击使用/选中；在背包中拖拽物品可放入快捷栏"
		slot.pressed.connect(_on_hotbar_slot_clicked.bind(i))
		slot.swap_requested.connect(_on_hotbar_swap_requested)
		var disc := UiThemeHelper.make_slot_bg(false)
		slot.add_child(disc)
		var icon := TextureRect.new()
		icon.name = "Icon"
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.position = Vector2(10, 22)
		icon.size = Vector2(40, 40)
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(icon)
		var count_lbl := Label.new()
		count_lbl.name = "Count"
		count_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		count_lbl.position = Vector2(24, 2)
		count_lbl.size = Vector2(31, 20)
		count_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		Harvest.font(count_lbl, 15, Harvest.INK)
		count_lbl.add_theme_font_override("font", ThemeDB.fallback_font)
		count_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(count_lbl)
		_belt_key(slot, ["9", "0", "-", "="][i])
		hotbar_row.add_child(slot)
		_hotbar_slots.append(slot)
	_refresh_hotbar()


func _refresh_hotbar() -> void:
	for i in range(_hotbar_slots.size()):
		var slot := _hotbar_slots[i] as Button
		if slot == null:
			continue
		var item_id := GameState.get_hotbar_id(i)
		# get_item_icon() falls back to the seed art, so a slot holding an id that
		# no longer exists (renamed item in an old save) painted "3 seeds" with a
		# count while use_hotbar_slot() refused it. Draw it as the empty slot it is.
		if not item_id.is_empty() and not GameState.ITEM_NAMES.has(item_id):
			item_id = ""
		var cnt := GameState.get_item_count(item_id) if not item_id.is_empty() else 0
		slot.configure("hotbar", i, item_id, cnt)
		var disc := slot.get_node_or_null("Disc") as NinePatchRect
		var icon := slot.get_node_or_null("Icon") as TextureRect
		var count_lbl := slot.get_node_or_null("Count") as Label
		if disc != null:
			disc.texture = SLOT_ACTIVE_TEX if cnt > 0 else SLOT_IDLE_TEX
			Harvest.slot(disc,false)
			disc.modulate = Color.WHITE if cnt > 0 else Color(0.92, 0.88, 0.82, 0.65)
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


func _hotbar_input_blocked() -> bool:
	# The slots are plain buttons, so player.gd's _is_control_blocked() never sees
	# their clicks. While the MP chatbox (an overlay with no full-screen dim) owned
	# the mouse, a click still ran use_hotbar_slot(): it ate a food item and closed
	# nothing, even though 9/0/-/=/movement were all frozen for the same modal.
	# Mirror player.gd's block list so the bar is inert behind every overlay.
	return DialogueManager.is_active or SceneManager.is_transitioning or GameState.has_open_modal() or get_tree().paused


func _on_hotbar_slot_clicked(index: int) -> void:
	if _hotbar_input_blocked():
		return
	GameState.use_hotbar_slot(index)
	_refresh_hotbar()


func _on_hotbar_swap_requested(from_kind: String, from_index: int, to_kind: String, to_index: int, _dragged_item_id: String = "") -> void:
	# Dragging one HUD hotbar slot onto another swaps them (the backpack row does
	# the same); without this the drag preview promised an action that never ran.
	if from_kind == "hotbar" and to_kind == "hotbar":
		if _hotbar_input_blocked():
			return
		GameState.swap_hotbar_slots(from_index, to_index)
		_refresh_hotbar()


var _hud_face := SystemFont.new()
@onready var _weather_word := Label.new()
var _symbols := {}

func _symbol(index: int) -> AtlasTexture:
	if not _symbols.has(index):
		var art := AtlasTexture.new()
		art.atlas = STATUS_ICON_ATLAS
		var cell := STATUS_ICON_ATLAS.get_size() / 4.0
		art.region = Rect2(Vector2(index % 4, floori(index / 4.0)) * cell, cell)
		art.filter_clip = true
		_symbols[index] = art
	return _symbols[index]


func _set_symbol(node: TextureRect, index: int, side: int) -> void:
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	node.custom_minimum_size = Vector2(side, side)
	node.texture = _symbol(index)


func _readout(label: Label, pixels: int, color := Color("352016")) -> void:
	Harvest.font(label, pixels, color)
	label.add_theme_font_override("font", _hud_face)
	label.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)


func _refresh_status_icons() -> void:
	var s_idx := maxi(0, GameState.SEASONS.find(GameState.current_season))
	_set_symbol(season_icon, [3, 8, 15, 12][s_idx], 27)
	if season_icon != null:
		season_icon.tooltip_text = GameState.get_season_name()

	var w_idx := maxi(0, GameState.WEATHERS.find(GameState.current_weather))
	_set_symbol(weather_icon, 8 + w_idx, 29)
	_weather_word.text = ["晴天", "阴天", "下雨", "雷雨", "小雪", "大雪"][w_idx]
	if weather_icon != null:
		weather_icon.tooltip_text = "今天：%s · 明天：%s" % [GameState.get_weather_name(), GameState.get_tomorrow_weather_name()]

	if luck_icon != null:
		var is_good := GameState.daily_luck >= 0.05
		var is_bad := GameState.daily_luck <= -0.05
		_set_symbol(luck_icon, 14, 27)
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
	var max_h := maxf(1.0, GameState.max_health)
	# Same rule as the energy tube: the printed number and tooltip stay inside
	# [0, max] so they match the clamped fill.
	var cur_h := int(round(clampf(GameState.health, 0.0, max_h)))
	var max_h_text := int(round(max_h))
	health_bar.set_values(GameState.health, max_h)
	var ratio := clampf(float(cur_h) / max_h, 0.0, 1.0)
	health_label.text = "%d" % cur_h
	health_bar.tooltip_text = "生命 %d / %d" % [cur_h, max_h_text]
	health_label.add_theme_color_override("font_color", Color(1.0, 0.48, 0.44, 1.0) if ratio <= 0.3 else Color(1.0, 0.92, 0.90, 1.0))
	if health_panel != null:
		var in_danger := (cur_h < max_h_text) or (GameState.current_scene_id in ["mine", "whispering_woods"])
		health_panel.modulate.a = 1.0 if in_danger else 0.98
func _on_health_changed(_value: float, _max_value: float) -> void:
	_refresh_health()


func _on_day_started(_report: Dictionary) -> void:
	_refresh_clock()
	_refresh_energy()
	_refresh_health()
	_refresh_onboarding_pill()
	_refresh()


func show_area_banner(area_name: String) -> void:
	# The map scene shows the banner when it builds this HUD, then SceneManager
	# reports the same arrival two frames later. Restarting the fade there reset
	# the alpha mid-fade and made the arrival banner blink.
	if area_banner_label.text == area_name and _banner_tween != null and _banner_tween.is_running():
		return
	area_banner_label.text = area_name
	if _banner_tween != null and _banner_tween.is_running():
		_banner_tween.kill()
	area_banner.modulate.a = 0.0
	_banner_tween = create_tween()
	_banner_tween.tween_property(area_banner, "modulate:a", 1.0, 0.35)
	_banner_tween.tween_interval(1.6)
	_banner_tween.tween_property(area_banner, "modulate:a", 0.0, 0.5)


func show_toast(msg: String) -> void:
	var clean := msg.strip_edges()
	if clean.is_empty():
		return
	# Three toasts in one frame used to leave only the last one visible: each call
	# killed the running tween and reset the pill alpha. Queue them instead.
	if _toast_tween != null and _toast_tween.is_running():
		if clean == toast_label.text or clean in _toast_queue:
			return
		if _toast_queue.size() >= TOAST_QUEUE_MAX:
			_toast_queue.pop_front()
		_toast_queue.append(clean)
		return
	_play_toast(clean)


func _position_toast_pill() -> void:
	var over_dialogue := DialogueManager.is_active
	var over_modal := (not over_dialogue) and (GameState.has_open_modal() or get_tree().paused)
	if over_modal:
		if not is_equal_approx(toast_pill.anchor_top, 0.0):
			toast_pill.set_anchor_and_offset(SIDE_TOP, 0.0, 12.0)
			toast_pill.set_anchor_and_offset(SIDE_BOTTOM, 0.0, 72.0)
	else:
		var want_top := TOAST_TOP_DIALOGUE if over_dialogue else TOAST_TOP_DEFAULT
		var want_bot := TOAST_BOTTOM_DIALOGUE if over_dialogue else TOAST_BOTTOM_DEFAULT
		if not is_equal_approx(toast_pill.anchor_top, 1.0) or not is_equal_approx(toast_pill.offset_top, want_top):
			toast_pill.set_anchor_and_offset(SIDE_TOP, 1.0, want_top)
			toast_pill.set_anchor_and_offset(SIDE_BOTTOM, 1.0, want_bot)


func _play_toast(msg: String) -> void:
	_position_toast_pill()
	toast_label.text = msg
	if _toast_tween != null and _toast_tween.is_running():
		_toast_tween.kill()
	toast_pill.modulate.a = 0.0
	_toast_tween = create_tween()
	# A shop/pause/day-summary panel pauses the tree; the HUD is a pausable node,
	# so a bound tween would freeze at alpha 0 and the notice ("金币不够") only
	# appeared after closing the very panel it explains. Let the toast tween run
	# through pause; the toast layer (90) already draws above every overlay.
	_toast_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_toast_tween.tween_property(toast_pill, "modulate:a", 1.0, 0.2)
	_toast_tween.tween_interval(TOAST_HOLD_SEC)
	_toast_tween.tween_property(toast_pill, "modulate:a", 0.0, 0.4)
	_toast_tween.tween_callback(_on_toast_shown)


func _on_toast_shown() -> void:
	# The finished tween must not be killed by the next _play_toast().
	_toast_tween = null
	if _toast_queue.is_empty():
		return
	_play_toast(_toast_queue.pop_front())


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
	_flash_active_tool_banner()


func _flash_active_tool_banner() -> void:
	if active_tool_banner == null or not is_inside_tree():
		return
	if _tool_banner_tween != null and _tool_banner_tween.is_running():
		_tool_banner_tween.kill()
	_tool_banner_tween = create_tween()
	_tool_banner_tween.tween_property(active_tool_banner, "modulate:a", 1.0, 0.14)
	_tool_banner_tween.tween_interval(1.8)
	_tool_banner_tween.tween_property(active_tool_banner, "modulate:a", 0.0, 0.4)


func _build_tool_belt() -> void:
	_tool_slots.clear()
	for child in tool_belt.get_children():
		child.queue_free()
	for idx in range(GameState.TOOL_ORDER.size()):
		var tool_id := GameState.TOOL_ORDER[idx]
		var meta: Dictionary = GameState.TOOL_META.get(tool_id, {})
		var slot := Button.new()
		slot.name = "ToolSlot_%s" % tool_id
		slot.custom_minimum_size = BELT_EXTENT
		slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slot.flat = true
		slot.focus_mode = Control.FOCUS_NONE
		var base_tip := "%d · %s：%s" % [idx + 1, str(meta.get("name", tool_id)), str(meta.get("desc", ""))]
		slot.tooltip_text = base_tip
		slot.pressed.connect(_on_tool_slot_clicked.bind(tool_id))

		var disc := UiThemeHelper.make_slot_bg(false)
		slot.add_child(disc)

		var icon_rect := _belt_art(tool_id, Rect2(9, 22, 42, 41))
		icon_rect.name = "ToolIcon"
		slot.add_child(icon_rect)
		_belt_key(slot, str(idx + 1))
		var lock := _belt_art("lock", Rect2(39, 4, 17, 18))
		lock.name = "Lock"
		slot.add_child(lock)

		var ind := TextureRect.new()
		ind.name = "Indicator"
		ind.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ind.texture = INDICATOR_TEX
		ind.custom_minimum_size = Vector2(14, 10)
		ind.position = Vector2(23, -5)
		ind.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ind.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ind.visible = false
		slot.add_child(ind)

		if tool_id == "seed":
			_seed_badge_icon = TextureRect.new()
			_seed_badge_icon.name = "SeedBadge"
			_seed_badge_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_seed_badge_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			_seed_badge_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			_seed_badge_icon.position = Vector2(38, 44)
			_seed_badge_icon.size = Vector2(18, 18)
			_seed_badge_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_seed_badge_icon.visible = false
			slot.add_child(_seed_badge_icon)
		elif tool_id == "water":
			var w_bg := ColorRect.new()
			w_bg.name = "WaterGaugeBg"
			w_bg.color = Color(0.14, 0.10, 0.08, 0.85)
			w_bg.position = Vector2(8, 58)
			w_bg.size = Vector2(44, 4)
			w_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
			slot.add_child(w_bg)
			_water_gauge_fill = ColorRect.new()
			_water_gauge_fill.name = "WaterGaugeFill"
			_water_gauge_fill.color = Color(0.32, 0.78, 1.0, 0.96)
			_water_gauge_fill.position = Vector2(0, 0)
			_water_gauge_fill.size = Vector2(44, 4)
			_water_gauge_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
			w_bg.add_child(_water_gauge_fill)

		tool_belt.add_child(slot)
		_tool_slots.append({"tool_id": tool_id, "disc": disc, "ind": ind, "slot": slot, "tip": base_tip})
	_refresh_tool_belt()


func _on_tool_slot_clicked(tool_id: String) -> void:
	AudioManager.play_sfx("ui_click")
	if tool_id == "seed" and GameState.active_tool == "seed":
		var next_s := GameState.cycle_active_seed(1)
		if not next_s.is_empty():
			GameState.toast_requested.emit("当前种子：%s (×%d)" % [str(GameState.ITEM_NAMES.get(next_s, next_s)), GameState.get_item_count(next_s)])
		_refresh_tool_belt()
		return
	GameState.set_active_tool(tool_id)


func _refresh_tool_belt() -> void:
	for entry in _tool_slots:
		var tool_id := str(entry["tool_id"])
		var owned := GameState.has_tool(tool_id)
		var active := owned and tool_id == GameState.active_tool
		var disc := entry["disc"] as NinePatchRect
		var ind := entry["ind"] as TextureRect
		var slot := entry["slot"] as Button
		if disc != null:
			disc.texture = SLOT_ACTIVE_TEX if active else SLOT_IDLE_TEX
			Harvest.slot(disc,active)
			disc.modulate = Color.WHITE
		if slot != null:
			slot.get_node("Lock").visible = not owned
			disc.modulate = Color.WHITE if owned else Color("e3e7ec")
			slot.tooltip_text = str(entry["tip"]) if owned else "%s\n%s" % [str(entry["tip"]), GameState.get_tool_unlock_hint(tool_id)]
		if ind != null:
			ind.visible = active
		if tool_id == "seed" and _seed_badge_icon != null:
			var resolved := GameState.resolve_seed_for_plot("yard_free", "")
			if not resolved.is_empty():
				var ipath := GameState.get_item_icon(resolved)
				if ResourceLoader.exists(ipath):
					_seed_badge_icon.texture = load(ipath) as Texture2D
					_seed_badge_icon.visible = true
				else:
					_seed_badge_icon.visible = false
			else:
				_seed_badge_icon.visible = false
			if slot != null and owned:
				slot.tooltip_text = "%s\n按 [Q] 或再次点击切换种子" % str(entry["tip"])
		elif tool_id == "water" and _water_gauge_fill != null:
			var max_w := maxi(1, GameState.get_water_can_max())
			var ratio := clampf(float(GameState.water_can_charges) / float(max_w), 0.0, 1.0)
			_water_gauge_fill.size.x = 44.0 * ratio
			_water_gauge_fill.color = Color(0.96, 0.64, 0.22, 0.96) if ratio < 0.2 else Color(0.32, 0.78, 1.0, 0.96)
			if slot != null and owned:
				slot.tooltip_text = "%s\n水量：%d/%d（水井/水边补水）" % [str(entry["tip"]), GameState.water_can_charges, max_w]
	if active_tool_label != null:
		var idx := GameState.TOOL_ORDER.find(GameState.active_tool)
		var meta: Dictionary = GameState.TOOL_META.get(GameState.active_tool, {})
		var tool_name := GameState.get_tool_display_name(GameState.active_tool)
		var tool_desc := str(meta.get("desc", ""))
		if tool_desc.is_empty():
			active_tool_label.text = "【%d】%s · %s 使用" % [idx + 1 if idx >= 0 else 1, tool_name, "A" if GameState.using_pad else "F / 左键"]
		else:
			active_tool_label.text = "【%d】%s · %s · %s 使用" % [idx + 1 if idx >= 0 else 1, tool_name, tool_desc, "A" if GameState.using_pad else "F / 左键"]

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


func _ski_glyph_texture(ch: String) -> Texture2D:
	if _ski_glyph_tex.has(ch):
		return _ski_glyph_tex.get(ch, null) as Texture2D
	var tex: Texture2D = null
	if ch == "/":
		tex = _get_ski_slash_texture()
	else:
		var region := _make_ski_glyph_rect(ch)
		if region.size.x > 0 and SKI_FONT_ATLAS != null:
			var at := AtlasTexture.new()
			at.atlas = SKI_FONT_ATLAS
			at.region = region
			tex = at
	_ski_glyph_tex[ch] = tex
	return tex


func set_ski_timer_state(active: bool, elapsed: float = 0.0, gates_passed: int = 0, total_gates: int = 6) -> void:
	if ski_timer_banner == null or ski_glyph_row == null:
		return
	ski_timer_banner.visible = active
	if not active:
		return
	# The slalom controller calls this every frame while racing; rebuilding 20-odd
	# glyph nodes per call (free + new + atlas texture) churned allocations for a
	# timer that only changes one digit. Pool the rects and reuse them.
	var text := ("TIME %04.1fS  GATES %d/%d" % [elapsed, gates_passed, total_gates]).to_upper()
	while _ski_glyphs.size() < text.length():
		var tr := TextureRect.new()
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.visible = false
		ski_glyph_row.add_child(tr)
		_ski_glyphs.append(tr)
	for idx in range(_ski_glyphs.size()):
		var glyph := _ski_glyphs[idx]
		if idx >= text.length():
			glyph.visible = false
			continue
		var ch := text.substr(idx, 1)
		glyph.visible = true
		if ch == " ":
			glyph.texture = null
			glyph.custom_minimum_size = Vector2(7, 16)
			continue
		glyph.texture = _ski_glyph_texture(ch)
		glyph.custom_minimum_size = Vector2(14, 16)


func _refresh_energy() -> void:
	if energy_label == null or energy_bar == null:
		return
	var max_e := maxf(1.0, GameState.max_energy)
	# The bar clamps internally; the number and tooltip must agree with it instead
	# of printing raw state (a networked energy of -12 / 400 showed "-12" or "400"
	# next to a 0% or 100% tube).
	var cur_e := int(round(clampf(GameState.energy, 0.0, max_e)))
	var max_e_text := int(round(max_e))
	energy_bar.set_values(GameState.energy, max_e)
	var exhausted := cur_e <= 0
	var low_e := not exhausted and float(cur_e) / max_e <= energy_bar.low_threshold
	energy_label.text = "力竭" if exhausted else str(cur_e)
	energy_bar.tooltip_text = "体力 %d / %d · 按 [X] 进食" % [cur_e, max_e_text]
	energy_label.add_theme_color_override(
		"font_color",
		Color(1.0, 0.45, 0.38, 1.0) if exhausted else (Color(1.0, 0.86, 0.44, 1.0) if low_e else Color(0.94, 1.0, 0.88, 1.0))
	)


# ---------------------------------------------------------------------------
# Multiplayer HUD: minimal chatbox + sleep vote bar
# ---------------------------------------------------------------------------

func _setup_multiplayer_hud() -> void:
	if not NetworkManager.is_client():
		return
	var root_ctrl := get_node_or_null("Root") as Control
	if root_ctrl == null:
		return

	# Sleep vote banner. The bottom-center stack is already spoken for, from the
	# window edge up: hotbar (-86..-20), active-tool banner (-132..-98), toast
	# pill (-204..-132). The old -132..-96 slot drew this bar straight through
	# the upper half of the tool banner, so the vote text and the "【1】播种袋 ·
	# [F/左键] 挥动" line landed on top of each other whenever someone switched
	# tools while a vote was pending. Park it in the free band above the toasts
	# (12 px clear of both the pill and the window edge on every logical height).
	_sleep_vote_panel = PanelContainer.new()
	_sleep_vote_panel.name = "SleepVoteBar"
	_sleep_vote_panel.visible = false
	_sleep_vote_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sleep_vote_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_sleep_vote_panel.offset_left = -150.0
	_sleep_vote_panel.offset_right = 150.0
	_sleep_vote_panel.offset_top = -252.0
	_sleep_vote_panel.offset_bottom = -216.0
	var sv_style := StyleBoxFlat.new()
	sv_style.bg_color = Color(0.24, 0.16, 0.10, 0.90)
	sv_style.border_color = Color(0.86, 0.72, 0.44, 0.95)
	sv_style.set_border_width_all(2)
	sv_style.set_corner_radius_all(8)
	sv_style.content_margin_left = 12
	sv_style.content_margin_right = 12
	sv_style.content_margin_top = 4
	sv_style.content_margin_bottom = 4
	_sleep_vote_panel.add_theme_stylebox_override("panel", sv_style)
	_sleep_vote_label = Label.new()
	_sleep_vote_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sleep_vote_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sleep_vote_label.add_theme_font_size_override("font_size", 15)
	_sleep_vote_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.78, 1.0))
	_sleep_vote_panel.add_child(_sleep_vote_label)
	root_ctrl.add_child(_sleep_vote_panel)

	# Bottom-left minimal chat box
	_mp_chat_panel = PanelContainer.new()
	_mp_chat_panel.name = "MPChatPanel"
	_mp_chat_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_mp_chat_panel.offset_left = 14.0
	_mp_chat_panel.offset_right = 340.0
	_mp_chat_panel.offset_top = -246.0
	_mp_chat_panel.offset_bottom = -100.0
	_mp_chat_panel.modulate.a = 0.28
	# The log has nothing to click: a STOP panel here is an invisible 326x146
	# wall that swallows world clicks (hoeing, harvesting) on the lower-left
	# ground. Children still receive input, so the LineEdit keeps working.
	_mp_chat_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var chat_style := StyleBoxFlat.new()
	chat_style.bg_color = Color(0.16, 0.12, 0.08, 0.78)
	chat_style.border_color = Color(0.68, 0.54, 0.34, 0.85)
	chat_style.set_border_width_all(2)
	chat_style.set_corner_radius_all(8)
	chat_style.content_margin_left = 8
	chat_style.content_margin_right = 8
	chat_style.content_margin_top = 6
	chat_style.content_margin_bottom = 6
	_mp_chat_panel.add_theme_stylebox_override("panel", chat_style)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	# The container covers the same lower-left ground; it must not eat clicks
	# either (the LineEdit child keeps its own filter).
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mp_chat_panel.add_child(vbox)

	_mp_chat_log = RichTextLabel.new()
	_mp_chat_log.bbcode_enabled = true
	_mp_chat_log.scroll_following = true
	_mp_chat_log.fit_content = false
	_mp_chat_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_mp_chat_log.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mp_chat_log.add_theme_font_size_override("normal_font_size", 13)
	_mp_chat_log.append_text("[color=#d8c6a0]按 Enter 键输入聊天消息[/color]\n")
	vbox.add_child(_mp_chat_log)

	_mp_chat_input = LineEdit.new()
	_mp_chat_input.placeholder_text = "按 Enter 聊天…"
	_mp_chat_input.max_length = NetworkManager.MAX_CHAT_LEN
	_mp_chat_input.visible = false
	_mp_chat_input.add_theme_font_size_override("font_size", 13)
	_mp_chat_input.text_submitted.connect(_on_mp_chat_submitted)
	_mp_chat_input.focus_exited.connect(_on_mp_chat_focus_exited)
	_mp_chat_input.gui_input.connect(_on_mp_chat_input_gui_input)
	vbox.add_child(_mp_chat_input)

	root_ctrl.add_child(_mp_chat_panel)

	if not NetworkManager.chat_message_received.is_connected(_on_mp_chat_message):
		NetworkManager.chat_message_received.connect(_on_mp_chat_message)
	if not NetworkManager.sleep_votes_changed.is_connected(_on_mp_sleep_votes_changed):
		NetworkManager.sleep_votes_changed.connect(_on_mp_sleep_votes_changed)
	if not NetworkManager.online_count_changed.is_connected(_on_mp_online_count_changed):
		NetworkManager.online_count_changed.connect(_on_mp_online_count_changed)
	if not NetworkManager.farm_eviction_started.is_connected(_on_mp_eviction_started):
		NetworkManager.farm_eviction_started.connect(_on_mp_eviction_started)
	if not NetworkManager.claim_box_synced.is_connected(_on_mp_claim_box_synced):
		NetworkManager.claim_box_synced.connect(_on_mp_claim_box_synced)
	if not NetworkManager.face_trade_synced.is_connected(_on_mp_face_trade_synced):
		NetworkManager.face_trade_synced.connect(_on_mp_face_trade_synced)
	if not NetworkManager.private_farm_synced.is_connected(_on_mp_private_farm_synced):
		NetworkManager.private_farm_synced.connect(_on_mp_private_farm_synced)
	_on_mp_sleep_votes_changed(NetworkManager.sleep_ready_count, NetworkManager.sleep_total_online)

	# 10-second eviction countdown banner (M2)
	_eviction_panel = PanelContainer.new()
	_eviction_panel.name = "FarmEvictionBanner"
	_eviction_panel.visible = false
	_eviction_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_eviction_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_eviction_panel.offset_left = -260.0
	_eviction_panel.offset_right = 260.0
	_eviction_panel.offset_top = 18.0
	_eviction_panel.offset_bottom = 58.0
	var ev_st := StyleBoxFlat.new()
	ev_st.bg_color = Color(0.56, 0.14, 0.10, 0.94)
	ev_st.border_color = Color(1.0, 0.78, 0.42, 0.96)
	ev_st.set_border_width_all(2)
	ev_st.set_corner_radius_all(8)
	ev_st.content_margin_left = 14
	ev_st.content_margin_right = 14
	ev_st.content_margin_top = 6
	ev_st.content_margin_bottom = 6
	_eviction_panel.add_theme_stylebox_override("panel", ev_st)
	_eviction_label = Label.new()
	_eviction_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_eviction_label.add_theme_font_size_override("font_size", 15)
	_eviction_label.add_theme_color_override("font_color", Color(1.0, 0.96, 0.85, 1.0))
	_eviction_panel.add_child(_eviction_label)
	root_ctrl.add_child(_eviction_panel)

	# Compact MP social / claim box / farm permissions quick bar under TopRightBar
	_mp_quick_bar = HBoxContainer.new()
	_mp_quick_bar.name = "MPQuickBar"
	_mp_quick_bar.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_mp_quick_bar.offset_left = -336.0
	_mp_quick_bar.offset_right = -14.0
	_mp_quick_bar.offset_top = 192.0
	_mp_quick_bar.offset_bottom = 224.0
	_mp_quick_bar.alignment = BoxContainer.ALIGNMENT_END
	_mp_quick_bar.add_theme_constant_override("separation", 6)
	var btn_social := Button.new()
	btn_social.text = "好友"
	btn_social.custom_minimum_size = Vector2(72, 30)
	btn_social.pressed.connect(func() -> void:
		var m = preload("res://scripts/ui/social_hub_modal.gd").new()
		get_parent().add_child(m)
		m.open_modal()
	)
	_mp_quick_bar.add_child(btn_social)
	_mp_claim_btn = Button.new()
	_mp_claim_btn.text = "待领箱"
	_mp_claim_btn.custom_minimum_size = Vector2(84, 30)
	_mp_claim_btn.pressed.connect(func() -> void:
		var m = preload("res://scripts/ui/claim_box_modal.gd").new()
		get_parent().add_child(m)
		m.open_modal()
	)
	_mp_quick_bar.add_child(_mp_claim_btn)
	_mp_farm_btn = Button.new()
	_mp_farm_btn.text = "农场权限"
	_mp_farm_btn.custom_minimum_size = Vector2(92, 30)
	_mp_farm_btn.pressed.connect(func() -> void:
		if not GameState.current_farm_owner_uid.is_empty() and GameState.current_farm_owner_uid != GameState.local_player_uid:
			NetworkManager.send_visit_farm(GameState.local_player_uid, "cottage_yard")
		else:
			var m = preload("res://scripts/ui/farm_permissions_modal.gd").new()
			get_parent().add_child(m)
			m.open_modal()
	)
	_mp_quick_bar.add_child(_mp_farm_btn)
	root_ctrl.add_child(_mp_quick_bar)
	_on_mp_claim_box_synced(GameState.local_claim_box)

	# The welcome arrives before any world HUD exists, so the notice is queued
	# and flushed here (the first HUD that comes up for the joined world).
	if not NetworkManager.pending_join_notice.is_empty():
		GameState.toast_requested.emit(NetworkManager.pending_join_notice)
		NetworkManager.pending_join_notice = ""


func _exit_tree() -> void:
	if _mp_chat_typing:
		GameState.set_modal_open("mp_chat", false)
	if NetworkManager.chat_message_received.is_connected(_on_mp_chat_message):
		NetworkManager.chat_message_received.disconnect(_on_mp_chat_message)
	if NetworkManager.sleep_votes_changed.is_connected(_on_mp_sleep_votes_changed):
		NetworkManager.sleep_votes_changed.disconnect(_on_mp_sleep_votes_changed)
	if NetworkManager.online_count_changed.is_connected(_on_mp_online_count_changed):
		NetworkManager.online_count_changed.disconnect(_on_mp_online_count_changed)
	if NetworkManager.farm_eviction_started.is_connected(_on_mp_eviction_started):
		NetworkManager.farm_eviction_started.disconnect(_on_mp_eviction_started)
	if NetworkManager.claim_box_synced.is_connected(_on_mp_claim_box_synced):
		NetworkManager.claim_box_synced.disconnect(_on_mp_claim_box_synced)
	if NetworkManager.face_trade_synced.is_connected(_on_mp_face_trade_synced):
		NetworkManager.face_trade_synced.disconnect(_on_mp_face_trade_synced)
	if NetworkManager.private_farm_synced.is_connected(_on_mp_private_farm_synced):
		NetworkManager.private_farm_synced.disconnect(_on_mp_private_farm_synced)


func _on_mp_eviction_started(_owner_uid: String, seconds: float) -> void:
	GameState.farm_eviction_seconds = seconds


func _on_mp_claim_box_synced(entries: Array) -> void:
	if _mp_claim_btn != null:
		_mp_claim_btn.text = "待领箱(%d)" % entries.size() if entries.size() > 0 else "待领箱"


func _on_mp_private_farm_synced(owner_uid: String, _farm_view: Dictionary) -> void:
	if _mp_farm_btn != null:
		var visiting := (not owner_uid.is_empty() and owner_uid != GameState.local_player_uid)
		_mp_farm_btn.text = "回自家农场" if visiting else "农场权限"


func _on_mp_face_trade_synced(session: Dictionary) -> void:
	if bool(session.get("closed", false)):
		return
	if GameState.has_open_modal() and get_parent().get_node_or_null("ActiveFaceTradeModal") != null:
		return
	var ft = preload("res://scripts/ui/face_trade_modal.gd").new()
	ft.name = "ActiveFaceTradeModal"
	get_parent().add_child(ft)
	ft.open_trade(session)


func _on_mp_online_count_changed(_count: int) -> void:
	_refresh()


func _on_mp_sleep_votes_changed(ready_count: int, total_online: int) -> void:
	if _sleep_vote_panel == null or _sleep_vote_label == null:
		return
	if ready_count <= 0 or total_online <= 0:
		_sleep_vote_panel.visible = false
		return
	_sleep_vote_panel.visible = true
	_sleep_vote_label.text = "等待同伴入睡 (%d/%d)" % [ready_count, total_online]


func _on_mp_chat_message(_sender_peer_id: int, sender_name: String, text: String, _zone_key: String) -> void:
	if _mp_chat_log == null or _mp_chat_panel == null:
		return
	var safe_name := sender_name.replace("[", "[lb]")
	var safe_text := text.replace("[", "[lb]")
	_mp_chat_log.append_text("[color=#ffe39e]%s:[/color] [color=#fffaf0]%s[/color]\n" % [safe_name, safe_text])
	# Nothing ever closed or cleared the log, so every line of the visit was
	# kept: after a few hundred messages the label held that many paragraphs and
	# every append reflowed all of them. Drop the oldest lines off the top once
	# the window is full (scroll_following keeps the newest line in view).
	while _mp_chat_log.get_paragraph_count() > MP_CHAT_MAX_PARAGRAPHS:
		_mp_chat_log.remove_paragraph(0)
	_mp_chat_panel.modulate.a = 1.0
	_mp_chat_idle_timer = 6.0


func _open_mp_chat_input() -> void:
	if _mp_chat_input == null or _mp_chat_panel == null:
		return
	_mp_chat_typing = true
	_mp_chat_panel.modulate.a = 1.0
	_mp_chat_input.visible = true
	_mp_chat_input.text = ""
	GameState.set_modal_open("mp_chat", true)
	_mp_chat_input.grab_focus()


func _close_mp_chat_input() -> void:
	if _mp_chat_input == null:
		return
	_mp_chat_typing = false
	_mp_chat_input.visible = false
	_mp_chat_input.release_focus()
	GameState.set_modal_open("mp_chat", false)
	_mp_chat_idle_timer = 6.0


func _on_mp_chat_submitted(new_text: String) -> void:
	var trimmed := new_text.strip_edges()
	if not trimmed.is_empty() and not NetworkManager.send_chat_message(trimmed):
		# Rate-limited (or offline): keep the box open with the text so nothing
		# the player typed is silently thrown away.
		GameState.toast_requested.emit("发送失败，稍后再试")
		_mp_chat_input.text = trimmed
		return
	_close_mp_chat_input()


func _on_mp_chat_focus_exited() -> void:
	if _mp_chat_typing:
		_close_mp_chat_input()


# A focused LineEdit swallows every key before _unhandled_input sees it, so the
# Esc branch below never ran while the player was actually typing: the chat box
# stayed open (and the player stayed frozen) until Enter was pressed.
func _on_mp_chat_input_gui_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
		_close_mp_chat_input()
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).keycode
		if k == KEY_H and not DialogueManager.is_active and not GameState.has_open_modal():
			var tl := get_node_or_null("Root/TopLeftCard") as Control
			if tl != null:
				tl.visible = not tl.visible
				AudioManager.play_sfx("ui_click", 0.96, 1.04, -5.0)
			get_viewport().set_input_as_handled()
			return
		if k == KEY_TAB and _minimap != null and not DialogueManager.is_active and not GameState.has_open_modal():
			if (event as InputEventKey).shift_pressed and _minimap.has_method("toggle_expanded"):
				_minimap.call("toggle_expanded")
			elif _minimap.has_method("toggle_hidden"):
				_minimap.call("toggle_hidden")
				if bool(_minimap.call("is_user_hidden")):
					GameState.toast_requested.emit("已隐藏小地图（按 Tab 重新显示）")
			get_viewport().set_input_as_handled()
			return
		if k == KEY_ESCAPE and _minimap != null and _minimap.has_method("close_expanded") and bool(_minimap.call("close_expanded")):
			get_viewport().set_input_as_handled()
			return
	if not NetworkManager.is_client() or _mp_chat_input == null:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var kev := event as InputEventKey
		if _mp_chat_typing:
			if kev.keycode == KEY_ESCAPE:
				_close_mp_chat_input()
				get_viewport().set_input_as_handled()
			return
		if (kev.keycode == KEY_ENTER or kev.keycode == KEY_KP_ENTER):
			if not DialogueManager.is_active and not SceneManager.is_transitioning and not GameState.has_open_modal() and not get_tree().paused:
				_open_mp_chat_input()
				get_viewport().set_input_as_handled()

const Harvest = preload("res://scripts/ui/harvest_skin.gd")
@onready var food_bar := StatBar.new()
@onready var food_amount := Label.new()

func _style_hud() -> void:
	Harvest.paper(toast_pill)
	Harvest.font(toast_label,17,Harvest.PINE)
	_hud_face.font_names = PackedStringArray(["Microsoft YaHei UI", "Microsoft YaHei", "PingFang SC", "Noto Sans CJK SC", "Noto Sans SC"])
	_hud_face.font_weight = 700
	_hud_face.fallbacks = [preload("res://assets/fonts/LXGWWenKaiLite-Medium.ttf")]
	# Stardew-minimalist HUD: clear the entire top-left corner in live play
	# (press [H] anytime to toggle the detailed summary card), and render sleek
	# vertical glass energy/health tubes in the bottom-right corner!
	vitality_dock.anchor_left = 1.0
	vitality_dock.anchor_right = 1.0
	vitality_dock.anchor_top = 1.0
	vitality_dock.anchor_bottom = 1.0
	vitality_dock.offset_left = -126.0
	vitality_dock.offset_right = -14.0
	vitality_dock.offset_top = -172.0
	vitality_dock.offset_bottom = -14.0
	vitality_dock.remove_theme_stylebox_override("panel")
	if vitality_dock is NinePatchRect:
		(vitality_dock as NinePatchRect).texture = null
	var food := Control.new()
	food.name = "FullnessPanel"
	vitality_dock.add_child(food)
	food.add_child(food_bar)
	food_bar.name = "FullnessBar"
	food.add_child(food_amount)
	var tube_colors := [Color("ef6960"), Color("62c852"), Color("f6b846")]
	var emblems := ["H", "E", "F"]
	var panels_arr: Array[Control] = [health_panel, energy_label.get_parent(), food]
	var bars_arr: Array[StatBar] = [health_bar, energy_bar, food_bar]
	var labels_arr: Array[Label] = [health_label, energy_label, food_amount]
	for i in 3:
		var row: Control = panels_arr[i]
		var bar: StatBar = bars_arr[i]
		var amount: Label = labels_arr[i]
		Harvest.place(row, 4 + i * 36, 0, 34, 158)
		bar.vertical = true
		bar.emblem_text = emblems[i]
		bar.fill_color = tube_colors[i]
		bar.segment_count = 8
		Harvest.place(bar, 2, 0, 30, 134)
		Harvest.place(amount, -2, 136, 38, 20)
		amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_readout(amount, 12, Color.WHITE)
	var card := $Root/TopLeftCard
	Harvest.place(card, 14, 14, 308, 106)
	Harvest.paper(card)
	if DisplayServer.get_name() != "headless":
		card.visible = false
	_readout(title_area_label, 21, Color("224c38"))
	_readout(quest_label, 18)
	_readout(affection_label, 18)
	_readout(flower_label, 18)
	var stats := affection_label.get_parent()
	_set_symbol(stats.get_node("HeartIcon"), 0, 25)
	_set_symbol(stats.get_node("FlowerIcon"), 3, 25)
	stats.get_node("Spacer").custom_minimum_size.x = 18
	Harvest.paper($Root/ClockPanel)
	var col := $Root/ClockPanel/MainRow/RightCol
	_readout(clock_day_label, 19)
	_readout(clock_time_label, 23)
	_readout(gold_digits_label, 20)
	col.get_node("ClockTimeSlot").custom_minimum_size.y = 38
	col.get_node("GoldTray").custom_minimum_size.y = 30
	Harvest.paper(col.get_node("ClockTimeSlot"), false, true)
	col.get_node("GoldTray").texture = null
	_set_symbol(col.get_node("GoldTray/HBox/CoinIcon"), 7, 27)
	var forecast := HBoxContainer.new()
	forecast.alignment = BoxContainer.ALIGNMENT_CENTER
	clock_bar.add_child(forecast)
	Harvest.place(forecast, 0, 0, 90, 32)
	weather_icon.reparent(forecast, false)
	forecast.add_child(_weather_word)
	_readout(_weather_word, 18, Harvest.PINE)
	Harvest.paper(tool_belt_bg,true)
	for i in 3:
		var btn: Button = [quest_btn,backpack_btn,settings_btn][i]
		Harvest.button(btn,false,18)
		btn.add_theme_font_override("font", _hud_face)
		btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		btn.icon = _symbol(4+i)
		btn.expand_icon = true
		btn.custom_minimum_size = Vector2([110,114,94][i], 44)
		btn.add_theme_constant_override("icon_max_width",29)
		btn.text = ["委托 J","行囊 B","设置"][i]
	GameState.fullness_changed.connect(_food_changed)
	_food_changed(GameState.fullness)
	_refresh_energy()
	_refresh_health()

func _food_changed(amount:float) -> void:
	food_bar.set_values(amount,100)
	food_amount.text = str(ceili(amount)) if amount>0 else "空腹"
	food_bar.tooltip_text = "饱腹 %d / 100 · 按 X 进食" % ceili(amount)
	food_amount.add_theme_color_override("font_color",Color("ffac70") if amount<=20 else Harvest.PAPER)
