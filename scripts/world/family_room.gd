extends "res://scripts/world/market_room.gd"

const Family := preload("res://scripts/utils/family_visits.gd")
const Keepsake := preload("res://scripts/entities/family_keepsake.gd")
const VILLAGER := preload("res://scenes/entities/villager_npc.tscn")
const ART := {
	"mei_home": preload("res://assets/sprites/interior/market/mei_home.png"),
	"xing_home": preload("res://assets/sprites/interior/market/xing_home.png"),
}
var residents := {}
@onready var room := Sprite2D.new()
@onready var keepsakes := Node2D.new()


func _ready() -> void:
	room.texture = ART[scene_id]
	room.centered = false
	room.scale = Vector2(320, 192) / room.texture.get_size()
	room.texture_filter = TEXTURE_FILTER_LINEAR
	room.z_index = -5
	add_child(room)
	keepsakes.z_index = -4
	keepsakes.draw.connect(_draw_table)
	add_child(keepsakes)
	_solid("West", Rect2(0, 0, 6, 192))
	_solid("East", Rect2(314, 0, 6, 192))
	_solid("South", Rect2(0, 177, 320, 15))
	_solid("Furniture", Rect2(0, 0, 320, 104))
	_point("ExitDoor", 160, 172, "exit")
	_point("FamilyTea", 160, 105, "tea")
	if scene_id == "mei_home":
		_point("Album", 43, 105, "album")
		_point("Hearth", 274, 105, "hearth")
	else:
		_solid("Chair", Rect2(40, 104, 28, 10))
		_solid("Bed", Rect2(230, 104, 84, 6))
		_point("Album", 54, 115, "album")
		_point("Cardigan", 282, 111, "cardigan")
	for who in Family.HOMES:
		var actor := VILLAGER.instantiate()
		actor.name = "Resident_" + who
		actor.npc_id = who
		actor.position = Vector2(160, 158)
		residents[who] = actor
		$YSortRoot.add_child(actor)
	super._ready()
	GameState.clock_changed.connect(_update_house)
	GameState.day_started.connect(_update_house)
	GameState.weather_changed.connect(_update_house)
	GameState.state_changed.connect(keepsakes.queue_redraw)
	DialogueManager.dialogue_finished.connect(_update_house)
	_update_house(null, true)


func _point(key: String, x: int, y: int, action: String) -> void:
	var point := Keepsake.new()
	point.name = key
	point.position = Vector2(x, y)
	point.action = action
	$YSortRoot.add_child(point)


func _update_house(_value = null, initial := false) -> void:
	if DialogueManager.is_active and not initial:
		return
	var together := Family.together(GameState, scene_id)
	for who in residents:
		var actor = residents[who]
		var here := Family.present(GameState, scene_id, who)
		var leaving: bool = not initial and not here and actor.visible
		var target := Vector2(209 if who == "grandma" else 111, 121)
		if not together:
			target.x = 237 if who == "grandma" else 86
		if leaving:
			target = Vector2(160, 163)
		if initial or (here and not actor.visible):
			actor.position = target if initial else Vector2(181 if who == "grandma" else 139, 158)
		var facing := "left" if who == "grandma" else "right"
		actor.set_meta("family_visit", facing if together else "down")
		actor.set_meta("work_target", target)
		actor.set_meta("walking_out", leaving)
		actor.visible = here or leaving
		actor.process_mode = Node.PROCESS_MODE_INHERIT if actor.visible else Node.PROCESS_MODE_DISABLED
		actor.interact_area.monitorable = here
	room.modulate = Color.WHITE if Family.present(GameState, scene_id, Family.HOSTS[scene_id]) else Color("bbb3cb")
	keepsakes.queue_redraw()


func _process(delta: float) -> void:
	super._process(delta)
	for actor in residents.values():
		if actor.visible and actor.get_meta("walking_out", false) and actor.position.distance_to(Vector2(160, 163)) < 3:
			actor.hide()
			actor.process_mode = Node.PROCESS_MODE_DISABLED


# Tiny, hand-pixelled props are layered onto the illustration in room coordinates.
const INKS := {
	"d": Color("492321"), "b": Color("945235"), "h": Color("cc8842"),
	"y": Color("f7c66c"), "w": Color("ffefc9"), "c": Color("dfac76"),
	"r": Color("b23f37"), "p": Color("f5835c"), "g": Color("326267"),
	"t": Color("6daf9f"), "s": Color("561e2077"),
}
const CUP := [
	"....dddddddd....",
	"...dwwwwwwwwd...",
	"...dwbhhhhbcddd.",
	"...dcwwwwwwcdbwd",
	"...dctgwwgtcd.cd",
	".dddccwggwccdcd.",
	"dgttdbccccbdgd..",
	"dgtttddddddttgd.",
	".dggttttttttggd.",
	"..sddddddddddss.",
]
const RECIPE := [
	".ddddddddddddd..",
	"dbwwwwwwwwwwwcd.",
	"dcwccwwrpwwwcbd.",
	"dcwwwpwwwwrpwcd.",
	"dcwwrwwhywwwwcd.",
	"dcwwwwwwwwwwccd.",
	"dbwwwrpwwrpwwbd.",
	".dbcwwwwwwccbd..",
	"..dddddddddddss.",
]
const SPOON := [
	"............ddd.",
	".........dddyhd.",
	"..dddddddyhhdd..",
	".dcyyhyyydddss..",
	"dwybhbhddsss....",
	"dybhbbdss.......",
	".dhhhdss........",
	"..dddss.........",
]


func _stamp(center: Vector2, rows: Array) -> void:
	var step := 0.8
	for y in rows.size():
		for x in rows[y].length():
			var ink: String = rows[y][x]
			if ink != ".":
				var offset := Vector2(x - 8, y - 5) * step
				keepsakes.draw_rect(Rect2(center + offset, Vector2.ONE * step), INKS[ink])


func _draw_table() -> void:
	var memory := GameState.get_story_event_state("family_tea")
	if memory.is_empty():
		return
	var p := Vector2(163, 67) if scene_id == "mei_home" else Vector2(178, 69)
	_stamp(p, SPOON if memory.get("choice") == "spoon" else RECIPE)
	if GameState.is_story_event_completed("family_return"):
		_stamp(p + Vector2(-13, -1), CUP)
