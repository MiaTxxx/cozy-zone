extends Area2D

# A personal keepsake, with no physical obstacle in the shared station.
const PIXELS := [
	"...d..d........",
	"..daddd........",
	".dyaawwd.......",
	"dydaawwd.......",
	"daaaabbdd....d.",
	".dddabbbddddawd",
	"...drraaaaaadwd",
	"..drdraayyyadwd",
	"....daaaaaaad.d",
	"....dwadddwad..",
	"....dad..dad...",
	"...dwwd.dwwd...",
	".ddddddddddddd.",
	".dayaaaaaayawd.",
	"..ddddddddddd..",
]
const PALETTE := {"d":Color("452220"), "a":Color("d88542"), "y":Color("ffd890"), "w":Color("8a4329"), "b":Color("f1b45b")}
var ribbon := ""


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	monitoring = false
	var hit := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 9
	hit.shape = shape
	add_child(hit)
	GameState.state_changed.connect(_refresh)
	GameState.day_started.connect(_refresh)
	_refresh()


func _refresh(_report = null) -> void:
	var record := GameState.get_story_event_state("loft_ribbon")
	var day := int(record.get("step", 0))
	ribbon = str(record.get("choice", ""))
	visible = ribbon in ["blue", "gold"] and day > 0 and GameState.get_absolute_day() > day
	monitorable = visible
	queue_redraw()


func get_interaction_prompt() -> String:
	return "轻轻推一推窗台上的木马"


func interact(_player: Node2D) -> void:
	if not visible or GameState.has_open_modal() or get_tree().paused or SceneManager.is_transitioning or DialogueManager.is_active:
		return
	var color := "星夜蓝" if ribbon == "blue" else "麦穗黄"
	var line := "木马晃了两下，%s缎带蹭过你的手背。\n周伯在底座上贴了张小纸条。「%s，今早有个孩子一直捏着它的耳朵。火车进站的时候，他没捂耳朵。」" % [color, GameState.player_name]
	DialogueManager.show_monologue(line, "候车室窗台")


func _draw() -> void:
	var hue := Color("5987f2") if ribbon == "blue" else Color("ffdb32")
	for row in PIXELS.size():
		for col in PIXELS[row].length():
			var code: String = PIXELS[row][col]
			if code != ".":
				draw_rect(Rect2(col - 7, row - 20, 1, 1), hue if code == "r" else PALETTE[code])
