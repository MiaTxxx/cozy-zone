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

@onready var root_control: Control = $RootControl
@onready var panel: NinePatchRect = $RootControl/BottomMargin/Panel
@onready var portrait_frame: NinePatchRect = $RootControl/BottomMargin/Panel/Margin/HBox/PortraitFrame
@onready var portrait_rect: TextureRect = $RootControl/BottomMargin/Panel/Margin/HBox/PortraitFrame/PortraitRect
@onready var speaker_label: Label = $RootControl/BottomMargin/Panel/Margin/HBox/ContentVBox/SpeakerLabel
@onready var body_label: Label = $RootControl/BottomMargin/Panel/Margin/HBox/ContentVBox/BodyLabel
@onready var choices_box: VBoxContainer = $RootControl/BottomMargin/Panel/Margin/HBox/ContentVBox/ChoicesBox
@onready var continue_hint: Label = $RootControl/BottomMargin/Panel/Margin/HBox/ContentVBox/ContinueHint


func _ready() -> void:
	panel.gui_input.connect(_on_panel_gui_input)
	hide_box()


func hide_box() -> void:
	visible = false
	_is_typing = false
	_pending_choices.clear()
	_clear_choices()


func display_page(speaker: String, portrait_path: String, text: String, choices: Array[String], voice_kind: String = "narrator") -> void:
	visible = true
	speaker_label.text = speaker
	body_label.text = text
	body_label.visible_characters = 0
	_char_accum = 0.0
	_prev_shown_chars = 0
	_voice_kind = voice_kind
	_is_typing = true
	_pending_choices = choices.duplicate()

	_clear_choices()
	choices_box.visible = false
	continue_hint.visible = false

	if not portrait_path.is_empty() and ResourceLoader.exists(portrait_path):
		portrait_rect.texture = load(portrait_path) as Texture2D
		portrait_frame.visible = true
	else:
		portrait_rect.texture = null
		portrait_frame.visible = false


func _process(delta: float) -> void:
	if not visible or not _is_typing:
		return
	_char_accum += delta * CHARS_PER_SEC
	var total := body_label.get_total_character_count()
	var shown := int(_char_accum)
	var check_idx := mini(shown, body_label.text.length())
	if check_idx > _prev_shown_chars and check_idx > 0:
		var ch := body_label.text.substr(check_idx - 1, 1)
		if not (ch in SILENT_BLIP_CHARS):
			AudioManager.play_dialogue_blip(_voice_kind)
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
	var dense := _pending_choices.size() >= 4
	choices_box.add_theme_constant_override("separation", 4 if dense else 6)
	for i in range(_pending_choices.size()):
		var btn := Button.new()
		btn.text = "▸ " + _pending_choices[i]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0, 27 if dense else 32)
		btn.add_theme_font_size_override("font_size", 15 if dense else 17)
		btn.pressed.connect(_on_choice_pressed.bind(i))
		choices_box.add_child(btn)
		if i == 0:
			_grab_focus_if_current.call_deferred(btn)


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


func _handle_advance() -> bool:
	if _is_typing:
		_finish_typing()
		return true
	if _pending_choices.is_empty():
		AudioManager.play_sfx("ui_click", 1.02, 1.08, -3.0)
		advance_requested.emit()
		return true
	return false
