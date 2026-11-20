extends CanvasLayer

@onready var rows: VBoxContainer = $Root/Panel/Margin/VBox/Scroll/Rows
@onready var close_btn: Button = $Root/Panel/Margin/VBox/Header/CloseButton
@onready var coin_label: Label = $Root/Panel/Margin/VBox/Header/CoinLabel
@onready var status_label: Label = $Root/Panel/Margin/VBox/StatusLabel


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	close_btn.pressed.connect(_close)
	GameState.state_changed.connect(func() -> void:
		if visible:
			_refresh()
	)


func open_shop() -> void:
	visible = true
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, true)
	else:
		get_tree().paused = true
	_refresh()
	AudioManager.play_sfx("dialogue_open", 1.0, 1.06, -3.0)


func _close() -> void:
	if not visible:
		return
	visible = false
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, false)
	else:
		get_tree().paused = false
	AudioManager.play_sfx("ui_cancel")
	queue_free()


func _exit_tree() -> void:
	if NetworkManager.is_multiplayer():
		GameState.set_modal_open(name, false)

func _cost_text(recipe: Dictionary) -> String:
	var cost: Dictionary = recipe.get("cost", {})
	var parts: Array[String] = []
	for raw_id in cost.keys():
		var need := int(cost[raw_id])
		var have := GameState.get_item_count(str(raw_id))
		parts.append("%s %d/%d" % [str(GameState.ITEM_NAMES.get(str(raw_id), raw_id)), have, need])
	return "  ".join(parts)


func _refresh() -> void:
	if rows == null:
		return
	coin_label.text = "金币 %d" % GameState.coins
	for child in rows.get_children():
		# The craft button is still emitting "pressed" when GameState's signals
		# land back here; free() would be refused mid-signal and leak rows.
		rows.remove_child(child)
		child.queue_free()
	for raw in GameState.CRAFT_RECIPES:
		var recipe: Dictionary = raw
		var recipe_id := str(recipe.get("id", ""))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.custom_minimum_size = Vector2(0, 68)
		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(42, 42)
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var icon_path := GameState.get_item_icon(recipe_id)
		if ResourceLoader.exists(icon_path):
			icon.texture = load(icon_path) as Texture2D
		row.add_child(icon)
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.add_theme_color_override("font_color", Color(0.3, 0.22, 0.14, 1))
		lbl.text = "%s\n%s   ·   %s   已造 x%d" % [
			str(recipe.get("name", recipe_id)),
			str(recipe.get("desc", "")),
			_cost_text(recipe),
			GameState.get_item_count(recipe_id),
		]
		row.add_child(lbl)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(104, 40)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		btn.focus_mode = Control.FOCUS_NONE
		btn.text = "制作"
		btn.disabled = not GameState.can_craft_recipe(recipe_id)
		btn.pressed.connect(_on_craft.bind(recipe_id))
		row.add_child(btn)
		rows.add_child(UiThemeHelper.wrap_row_card(row))
	status_label.text = "制作出的熔炉/酿造桶/腌制罐/洒水器会进入背包，选中后点“放置设备”摆到庭院里。"


func _on_craft(recipe_id: String) -> void:
	if NetworkManager.is_client():
		NetworkManager.send_player_action("craft_item", {"recipe_id": recipe_id})
	else:
		GameState.craft_item(recipe_id)
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause_menu") or (event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_B or event.keycode == KEY_C)):
		_close()
		get_viewport().set_input_as_handled()
