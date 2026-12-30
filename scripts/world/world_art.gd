extends RefCounted

const ATLAS := preload("res://assets/sprites/props/world_quality/atlas_v1.png")
const REGIONS := {
	"awning": Rect2(37, 65, 236, 223),
	"drain": Rect2(340, 133, 254, 87),
	"steps": Rect2(654, 134, 261, 73),
	"gauge": Rect2(1045, 43, 100, 242),
	"notice": Rect2(71, 372, 168, 221),
	"crates": Rect2(341, 380, 254, 201),
	"seedlings": Rect2(654, 393, 256, 176),
	"planters": Rect2(981, 406, 238, 146),
	"ferns": Rect2(28, 707, 258, 169),
	"reeds": Rect2(350, 670, 236, 214),
	"shale": Rect2(648, 700, 272, 175),
	"mine_arch": Rect2(958, 675, 278, 207),
	"ski_flags": Rect2(64, 977, 209, 239),
	"bookshelf": Rect2(344, 1018, 249, 166),
	"wildflowers": Rect2(654, 1028, 260, 150),
	"lantern": Rect2(1011, 977, 172, 237),
}
static var _textures: Dictionary = {}


static func texture(kind: String) -> AtlasTexture:
	if not _textures.has(kind):
		var atlas := AtlasTexture.new()
		atlas.atlas = ATLAS
		atlas.region = REGIONS[kind]
		atlas.filter_clip = true
		_textures[kind] = atlas
	return _textures[kind]


static func install(host: Node2D, kind: String, width: float, foot: Vector2 = Vector2.ZERO) -> Sprite2D:
	var sprite := host.get_node_or_null("WorldArt") as Sprite2D
	if sprite == null:
		sprite = Sprite2D.new()
		sprite.name = "WorldArt"
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		host.add_child(sprite)
	sprite.texture = texture(kind)
	var size := sprite.texture.get_size()
	sprite.scale = Vector2.ONE * width / size.x
	sprite.offset = Vector2(0, -size.y * 0.5)
	sprite.position = foot
	return sprite
