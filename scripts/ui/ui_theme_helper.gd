class_name UiThemeHelper
extends RefCounted

const ROW_CARD_TEX := preload("res://assets/ui/row_card_9slice.png")
const SLOT_IDLE_TEX := preload("res://assets/ui/hud_slot_idle_9slice.png")
const SLOT_ACTIVE_TEX := preload("res://assets/ui/hud_slot_active_9slice.png")

static var _row_card_style: StyleBoxTexture = null


static func get_row_card_style() -> StyleBoxTexture:
	if _row_card_style == null:
		var style := StyleBoxTexture.new()
		style.texture = ROW_CARD_TEX
		style.texture_margin_left = 8.0
		style.texture_margin_top = 8.0
		style.texture_margin_right = 8.0
		style.texture_margin_bottom = 8.0
		style.content_margin_left = 12.0
		style.content_margin_top = 8.0
		style.content_margin_right = 12.0
		style.content_margin_bottom = 8.0
		_row_card_style = style
	return _row_card_style


static func wrap_row_card(content: Control, pad_h: int = 12, pad_v: int = 8) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var style: StyleBoxTexture
	if pad_h == 12 and pad_v == 8:
		style = get_row_card_style()
	else:
		style = get_row_card_style().duplicate() as StyleBoxTexture
		style.content_margin_left = float(pad_h)
		style.content_margin_right = float(pad_h)
		style.content_margin_top = float(pad_v)
		style.content_margin_bottom = float(pad_v)
	panel.add_theme_stylebox_override("panel", style)
	content.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	panel.add_child(content)
	return panel


static func make_slot_bg(active: bool = false) -> NinePatchRect:
	var bg := NinePatchRect.new()
	bg.name = "Disc"
	bg.texture = SLOT_ACTIVE_TEX if active else SLOT_IDLE_TEX
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.patch_margin_left = 8
	bg.patch_margin_top = 8
	bg.patch_margin_right = 8
	bg.patch_margin_bottom = 8
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return bg
