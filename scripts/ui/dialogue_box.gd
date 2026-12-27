extends CanvasLayer

signal advance_requested
signal choice_selected(index: int)
signal cancel_requested

const CHARS_PER_SEC := 42.0
const SILENT_BLIP_CHARS := [" ", "\n", "\t", "，", "。", "！", "？", "…", "—", "「", "」", "（", "）"]

var _is_typing: bool = false
var _char_accum: float = 0.0
var _pending_choices: Array[String] = []
var _voice_kind: String = "narrator"
var _prev_shown_chars: int = 0
var _sentence_start := true
var _choices_scroll: ScrollContainer = null
var _current_page_seen: bool = false

@onready var root_control: Control = $RootControl
@onready var panel: NinePatchRect = $RootControl/BottomMargin/Panel
@onready var portrait_frame: NinePatchRect = $RootControl/BottomMargin/Panel/Margin/HBox/PortraitFrame
@onready var portrait_rect: TextureRect = $RootControl/BottomMargin/Panel/Margin/HBox/PortraitFrame/PortraitRect
@onready var speaker_label: Label = $RootControl/BottomMargin/Panel/Margin/HBox/ContentVBox/SpeakerLabel
@onready var body_label: Label = $RootControl/BottomMargin/Panel/Margin/HBox/ContentVBox/BodyLabel
@onready var choices_box: VBoxContainer = $RootControl/BottomMargin/Panel/Margin/HBox/ContentVBox/ChoicesBox
@onready var continue_hint: Label = $RootControl/BottomMargin/Panel/Margin/HBox/ContentVBox/ContinueHint


const Harvest = preload("res://scripts/ui/harvest_skin.gd")

func _ready() -> void:
	Harvest.paper(panel)
	_apply_font_scale()
	body_label.add_theme_constant_override("line_spacing",4)
	panel.gui_input.connect(_on_panel_gui_input)
	if not GameState.accessibility_changed.is_connected(_apply_font_scale):
		GameState.accessibility_changed.connect(_apply_font_scale)
	_wrap_choices_in_scroll()
	hide_box()


func _apply_font_scale() -> void:
	var sf := GameState.get_ui_font_scale_factor()
	Harvest.font(speaker_label, int(round(21.0 * sf)), Harvest.PINE)
	Harvest.font(body_label, int(round(19.0 * sf)))
	Harvest.font(continue_hint, int(round(16.0 * sf)), Harvest.PINE)


func set_seen_flag(seen: bool) -> void:
	_current_page_seen = seen


func _wrap_choices_in_scroll() -> void:
	# The companion might offer eleven gifts/chats at once (full bag, evening).
	# Eleven rows ran ~58 px past the 380 px panel, so the bottom options were
	# drawn outside the dialogue box on top of the HUD. The list scrolls once it
	# no longer fits; with few choices the container is only as tall as the rows,
	# so every other page keeps its exact old geometry.
	if _choices_scroll != null and is_instance_valid(_choices_scroll):
		return
	var parent := choices_box.get_parent()
	if parent == null:
		return
	var index := choices_box.get_index()
	_choices_scroll = ScrollContainer.new()
	_choices_scroll.name = "ChoicesScroll"
	_choices_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_choices_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_choices_scroll.follow_focus = true
	_choices_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(_choices_scroll)
	parent.move_child(_choices_scroll, index)
	parent.remove_child(choices_box)
	_choices_scroll.add_child(choices_box)
	choices_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _choices_budget() -> float:
	# Space the choice list may use: whatever the panel leaves after the speaker,
	# the body text and the separator gaps are laid out.
	if _choices_scroll == null or not is_instance_valid(_choices_scroll):
		return 0.0
	var content := choices_box.get_parent().get_parent() as Control
	if content == null:
		return 0.0
	var used := 0.0
	var visible_count := 0
	for child in content.get_children():
		var ctrl := child as Control
		if ctrl == null or not ctrl.visible:
			continue
		visible_count += 1
		if ctrl != _choices_scroll:
			used += ctrl.get_combined_minimum_size().y
	used += float(content.get_theme_constant("separation")) * maxf(0.0, float(visible_count - 1))
	# Never collapse the list to nothing: a page whose body text alone overflows
	# the panel still keeps a scrollable two-row window instead of hiding every
	# option behind a zero-height container.
	return maxf(72.0, content.size.y - used)


func _fit_choices_to_panel() -> void:
	if _choices_scroll == null or not is_instance_valid(_choices_scroll):
		return
	if not visible or not choices_box.visible:
		_choices_scroll.custom_minimum_size.y = 0.0
		return
	var needed := choices_box.get_combined_minimum_size().y
	_choices_scroll.custom_minimum_size.y = minf(needed, _choices_budget())


func hide_box() -> void:
	visible = false
	_is_typing = false
	_pending_choices.clear()
	_clear_choices()
	if _choices_scroll != null and is_instance_valid(_choices_scroll):
		_choices_scroll.custom_minimum_size.y = 0.0


func display_page(speaker: String, portrait_path: String, text: String, choices: Array[String], voice_kind: String = "narrator") -> void:
	visible = true
	speaker_label.text = speaker
	body_label.text = text
	body_label.visible_characters = 0
	_char_accum = 0.0
	_prev_shown_chars = 0
	_sentence_start = true
	_voice_kind = voice_kind
	_is_typing = true
	_pending_choices = choices.duplicate()

	_clear_choices()
	choices_box.visible = false
	continue_hint.visible = false
	if _choices_scroll != null and is_instance_valid(_choices_scroll):
		_choices_scroll.custom_minimum_size.y = 0.0

	if not portrait_path.is_empty() and ResourceLoader.exists(portrait_path):
		portrait_rect.texture = load(portrait_path) as Texture2D
		portrait_frame.visible = true
	else:
		portrait_rect.texture = null
		portrait_frame.visible = false
	_apply_font_scale()
	if GameState.get_dialogue_chars_per_sec() <= 0.0 or (GameState.skip_read_dialogue and _current_page_seen):
		_finish_typing()


func _process(delta: float) -> void:
	if visible and continue_hint.visible:
		var base_hint := "A 继续    B 离开" if GameState.using_pad else "E / 空格 继续    Esc 离开"
		continue_hint.text = ("%s  （已读）" % base_hint) if _current_page_seen else base_hint
	if not visible or not _is_typing:
		return
	var cps := GameState.get_dialogue_chars_per_sec()
	if cps <= 0.0:
		_finish_typing()
		return
	_char_accum += delta * cps
	var total := body_label.get_total_character_count()
	var shown := int(_char_accum)
	var check_idx := mini(shown, body_label.text.length())
	if check_idx > _prev_shown_chars and check_idx > 0:
		# Scan all newly revealed letters so a slow frame cannot skip punctuation.
		for i in range(_prev_shown_chars, check_idx):
			var ch := body_label.text[i]
			if ch in ["。", "！", "？", "\n", "!", "?"]:
				_sentence_start = true
			elif _sentence_start and not (ch in SILENT_BLIP_CHARS):
				AudioManager.play_dialogue_blip(_voice_kind)
				_sentence_start = false
		_prev_shown_chars = check_idx
	if shown >= total:
		_finish_typing()
	else:
		body_label.visible_characters = shown

func _finish_typing() -> void:
	_is_typing = false
	body_label.visible_characters = -1
	if _pending_choices.size() > 0:
		_populate_choices()
	else:
		continue_hint.visible = true


func _clear_choices() -> void:
	# queue_free() alone keeps the old buttons as children until the frame ends,
	# so re-populating choices in the same frame stacked the previous rows on top
	# of the new ones. Those ghosts were still pressable and their bound index
	# pointed into the *new* choice list, so a click could pick a different
	# option than the one under the cursor. Detach before freeing.
	for child in choices_box.get_children():
		choices_box.remove_child(child)
		child.queue_free()


func _populate_choices() -> void:
	_clear_choices()
	choices_box.visible = true
	continue_hint.visible = false
	if _choices_scroll != null and is_instance_valid(_choices_scroll):
		# The previous page may have been scrolled to the bottom; a fresh list
		# must open at its first row.
		_choices_scroll.scroll_vertical = 0
	var dense := _pending_choices.size() >= 4
	choices_box.add_theme_constant_override("separation", 4 if dense else 6)
	for i in range(_pending_choices.size()):
		var btn := Button.new()
		Harvest.button(btn,false,16)
		btn.text = "▸ " + _pending_choices[i]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0, 27 if dense else 32)
		var sf := GameState.get_ui_font_scale_factor()
		btn.add_theme_font_size_override("font_size", int(round((15.0 if dense else 17.0) * sf)))
		btn.set_meta("choice_index", i)
		btn.pressed.connect(_on_choice_pressed.bind(i))
		choices_box.add_child(btn)
		if i == 0:
			_grab_focus_if_current.call_deferred(btn)
	# The rows only have their final minimum sizes once they are children.
	_fit_choices_to_panel.call_deferred()


func _grab_focus_if_current(btn: Button) -> void:
	# The list is cleared before the deferred call lands when the page advances in
	# the same frame; grabbing focus on a detached button spams
	# "Condition !is_inside_tree() is true".
	if is_instance_valid(btn) and btn.is_inside_tree() and visible:
		btn.grab_focus()


func _on_choice_pressed(index: int) -> void:
	# A button can outlive its page by one frame (focus press racing a page
	# change); never forward an index the current page no longer has.
	if index < 0 or index >= _pending_choices.size():
		return
	AudioManager.play_sfx("choice_select", 1.0, 1.0)
	choice_selected.emit(index)


func _on_panel_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_advance()


func _input(event: InputEvent) -> void:
	# An open dialogue owns Esc: leave the conversation instead of opening the pause
	# menu underneath it. _input runs before _unhandled_input, so this wins.
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		AudioManager.play_sfx("ui_cancel", 0.96, 1.04)
		cancel_requested.emit()
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("interact"):
		if _handle_advance():
			get_viewport().set_input_as_handled()
			return
		# Mouse, Space, Enter and gamepad A reach the focused row through the
		# Button itself, but the interact key (E) is bound to no action a Button
		# answers. So after E skipped the typewriter, the freshly highlighted
		# first row did nothing when the player pressed E again — the same key
		# that advanced every page up to that point suddenly went dead. Forward
		# it to the focused row instead of swallowing it.
		var focused := _focused_choice_index()
		if focused >= 0:
			_on_choice_pressed(focused)
			get_viewport().set_input_as_handled()


func _focused_choice_index() -> int:
	# -1 when focus is anywhere but our rows (a HUD button, the chat line, or
	# nothing at all), so pressing E there keeps its old no-op behaviour.
	var focus := get_viewport().gui_get_focus_owner()
	if focus == null or not (focus is Button) or not choices_box.is_ancestor_of(focus):
		return -1
	return int((focus as Button).get_meta("choice_index", -1))


func _handle_advance() -> bool:
	if _is_typing:
		_finish_typing()
		return true
	if _pending_choices.is_empty():
		AudioManager.play_sfx("ui_click", 1.02, 1.08, -3.0)
		advance_requested.emit()
		return true
	return false
