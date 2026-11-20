extends Area2D

@export var flower_id: String = "flower_1"

# A pick request is in flight to the server: re-picking the same node in that
# window would only earn a "flower already taken" refusal.
var _requested: bool = false
# The server answers a request with either sync_flower_picked (node freed) or a
# refusal delta (too far / rate-limited / unknown id). A refusal leaves this node
# alive, so the flag must expire or the flower stays "there but unpickable" for the
# rest of the session.
const REQUEST_TIMEOUT_SEC := 3.0
var _request_left: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	if GameState.is_flower_picked(flower_id):
		queue_free()
		return

	# Clients learn a pick only when the server approves it. Without this the
	# flower a friend picked stayed on screen as an unpickable ghost.
	if not NetworkManager.flower_picked_synced.is_connected(_on_flower_picked_synced):
		NetworkManager.flower_picked_synced.connect(_on_flower_picked_synced)

	var tw := create_tween().set_loops()
	tw.tween_property(sprite, "position:y", -1.5, 0.9).set_trans(Tween.TRANS_SINE)
	tw.tween_property(sprite, "position:y", 0.5, 0.9).set_trans(Tween.TRANS_SINE)


func _on_flower_picked_synced(picked_id: String) -> void:
	if picked_id == flower_id and not is_queued_for_deletion():
		queue_free()


func _process(delta: float) -> void:
	if _requested:
		_request_left -= delta
		if _request_left <= 0.0:
			_requested = false


func get_interaction_prompt() -> String:
	return "采摘山野花"


func interact(_player: Node2D) -> void:
	# queue_free() only lands at the end of the frame: a second interact in the
	# same frame (E plus the tool swing) used to award a second wildflower.
	if _requested or is_queued_for_deletion() or GameState.is_flower_picked(flower_id):
		return
	AudioManager.play_sfx("pickup_flower", 0.98, 1.03)
	if NetworkManager.is_client():
		if not NetworkManager.client_welcome_received:
			return
		# The server decides: the flower vanishes when sync_flower_picked comes
		# back, so a refused pick no longer eats it with no flower awarded.
		_requested = true
		_request_left = REQUEST_TIMEOUT_SEC
		NetworkManager.send_pick_flower(flower_id)
		return
	GameState.mark_flower_picked(flower_id)
	queue_free()
