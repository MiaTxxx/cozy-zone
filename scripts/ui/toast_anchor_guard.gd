extends Node

var hud_ref: WeakRef = null


func _process(_delta: float) -> void:
	if hud_ref == null:
		return
	var hud: Object = hud_ref.get_ref()
	if hud == null or not is_instance_valid(hud):
		return
	if hud.has_method("_position_toast_pill"):
		hud.call("_position_toast_pill")
