extends AnimatedSprite2D

# Shared by the offline rig and the local/remote hand sprites. Angles are
# clockwise from vertical. Row order is part of the baked atlas format.
const TOOLS := ["axe", "pickaxe", "shovel", "hammer", "sword", "rod", "water", "seed", "harvest"]
const DIRECTIONS := ["down", "up", "right"]
const CELL := Vector2(96, 88)
const GEAR := "res://assets/sprites/characters/gear/"
const ARC := {
	"axe": [50,-44,-110,28,113,121,87,46],
	"pickaxe": [51,-49,-109,25,108,115,82,40],
	"hammer": [48,-45,-108,29,110,116,70,34],
	"shovel": [44,75,116,144,154,120,74,43],
	"sword": [44,-56,-104,15,72,111,96,59],
	"rod": [46,-54,-106,17,64,79,62,43],
	"water": [0,-6,-5,11,32,42,28,8],
	"harvest": [0,6,16,21,9,0,-7,0],
	"seed": [0,5,20,52,95,109,70,21],
}
const GRIP_X := [8,1,-6,13,17,18,15,12]
const GRIP_Y := [-14,-19,-26,-28,-15,-12,-12,-14]

static func grip(tool: String, f: int, dir: String) -> Vector2:
	var p := Vector2(GRIP_X[f], GRIP_Y[f])
	match tool:
		"shovel":
			p = Vector2([10,12,13,11,9,12,15,11][f],[-14,-19,-20,-18,-16,-16,-22,-17][f])
		"seed","water","harvest":
			p = Vector2([11,13,16,18,19,18,15,12][f],[-14,-16,-15,-12,-9,-10,-14,-15][f])
			if tool == "water":
				p.y -= 4
		"sword":
			p.y -= 2
		"rod":
			p.y -= 1
	if dir == "down":
		p.x = lerpf(p.x,10,0.58)
		if f in [1,2] and tool in ["axe","pickaxe","hammer","sword","rod"]:
			p.x = -10
		p.y += 2
	elif dir == "up":
		p.x = lerpf(p.x,14,0.48)
		p.y -= 3
	return p

static func angle(tool: String, f: int, dir: String) -> float:
	var a := float(ARC[tool][f])
	if dir == "up":
		a *= 0.55 if a>0.0 else 1.0
	elif dir == "down" and tool in ["axe","pickaxe","hammer","sword","shovel"]:
		a = minf(158,a*1.22+10)
	return deg_to_rad(a)

static func pivot(tool: String) -> Vector2:
	match tool:
		"water": return Vector2(0.18,0.4)
		"seed","harvest": return Vector2(0.37,0.48)
		"axe": return Vector2(0.29,0.82)
		"rod": return Vector2(0.23,0.84)
		_: return Vector2(0.5,0.82)

static func gear_size(tool: String) -> Vector2:
	match tool:
		"water": return Vector2(21,14)
		"seed": return Vector2(11,13)
		"harvest": return Vector2(18,15)
		"axe": return Vector2(14,27)
		"pickaxe": return Vector2(22,26)
		"shovel": return Vector2(11,24)
		"sword": return Vector2(12,32)
		"rod": return Vector2(14,35)
		_: return Vector2(18,24)

var body: AnimatedSprite2D
var held: Sprite2D
var tool_id := ""
var direction := ""
var embedded := false
var _sheet: Texture2D
var _row := -1

func _ready() -> void:
	visible = false
	frame_changed.connect(_place_tool)
	animation_finished.connect(finish)

func start(actor: AnimatedSprite2D, prop: Sprite2D, key: String, tool: String, dir: String, duration: float) -> bool:
	if not tool in TOOLS:
		return false
	var path := "res://assets/sprites/characters/%s_actions.png" % key
	if not ResourceLoader.exists(path):
		return false
	var sheet := load(path) as Texture2D
	var right := "right" if dir=="left" else dir
	var row := TOOLS.find(tool)*3+DIRECTIONS.find(right)
	stop()
	body = actor
	held = prop
	direction = right
	tool_id = tool
	embedded = key.begins_with("sunnyside_")
	flip_h = dir=="left"
	scale = actor.scale
	offset = actor.offset
	body.visible = false
	held.visible = not embedded
	visible = true
	if not embedded:
		held.texture = load(GEAR + tool + ".png")
	if sheet != _sheet or row != _row:
		_sheet = sheet
		_row = row
		var frames := SpriteFrames.new()
		frames.set_animation_loop("default",false)
		frames.set_animation_speed("default",8.0)
		for col in 8:
			var at := AtlasTexture.new()
			at.atlas = sheet
			at.region = Rect2(Vector2(col,row)*CELL,CELL)
			frames.add_frame("default",at,0.84 if col<4 else 1.16)
		sprite_frames = frames
	# Put the contact frame at 42% of the action for the existing hit timer.
	speed_scale = 1.0/maxf(0.22,duration)
	_place_tool()
	play("default")
	return true

func _place_tool() -> void:
	if not visible or embedded or tool_id.is_empty() or not held:
		return
	var sign_x := -1.0 if flip_h else 1.0
	var p := grip(tool_id,frame,direction)
	held.position = (Vector2(p.x*sign_x,p.y+30)+offset)*scale
	held.flip_h = flip_h
	held.offset = (Vector2(0.5,0.5)-pivot(tool_id))*gear_size(tool_id)*Vector2(sign_x,1)
	held.scale = scale
	held.rotation = angle(tool_id,frame,direction)*sign_x
	held.z_index = -1 if direction=="up" else 1

func finish() -> void:
	if not visible:
		return
	visible = false
	stop()
	body.visible = true
	held.offset = Vector2.ZERO
	held.visible = false
	tool_id = ""

