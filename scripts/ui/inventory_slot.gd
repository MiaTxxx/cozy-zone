extends Button

signal swap_requested(from_kind: String, from_index: int, to_kind: String, to_index: int, dragged_item_id: String)

var slot_kind: String = "item"
var slot_index: int = 0
var item_id: String = ""
var item_count: int = 0


func configure(kind: String, index: int, id: String, count: int) -> void:
	slot_kind = kind
	slot_index = index
	item_id = id
	item_count = count


func _get_drag_data(_at_position: Vector2) -> Variant:
	if item_id.is_empty() or item_count <= 0:
		return null
	var payload := {"kind": slot_kind, "index": slot_index, "item_id": item_id}
	# Only a live drag transfers ownership of the preview to the viewport.
	if not is_inside_tree() or not get_viewport().gui_is_dragging():
		return payload
	var preview := PanelContainer.new()
	preview.custom_minimum_size = Vector2(44, 44)
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(32, 32)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var icon_path := GameState.get_item_icon(item_id)
	if ResourceLoader.exists(icon_path):
		icon.texture = load(icon_path) as Texture2D
	preview.add_child(icon)
	set_drag_preview(preview)
	return payload


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return typeof(data) == TYPE_DICTIONARY and data.has("kind") and data.has("index")


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	# The dragged slot's own item id travels with the payload: the receiving side
	# must not derive the item from a grid index (see _on_swap_requested).
	var payload: Dictionary = data
	swap_requested.emit(
		str(payload["kind"]),
		int(payload["index"]),
		slot_kind,
		slot_index,
		str(payload.get("item_id", ""))
	)
