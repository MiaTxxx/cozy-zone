extends Node2D

const Art := preload("res://scripts/world/world_art.gd")
const BEDS := {
	"station_path": [[468,425,28],[490,438,25],[521,433,27],[650,420,25],[744,411,26],[765,422,22]],
	"stream_valley": [[686,370,29],[720,363,31],[748,383,33],[775,369,24],[704,398,27],[746,402,30],[898,470,29],[909,450,24],[957,477,32],[978,451,33],[1007,441,28],[987,580,31],[1025,600,35],[1058,622,30],[1098,609,29]],
	"starlight_hill": [[684,359,21],[717,338,20],[901,355,21],[924,440,24],[1191,565,22],[1197,636,23],[1379,663,23]],
}
var world: Node2D
var hosts: Array[Node2D] = []


func _ready() -> void:
	world = get_parent()
	for entry in BEDS.get(world.scene_id, []):
		var host := Node2D.new()
		host.position = Vector2(entry[0], entry[1])
		host.z_index = -1
		world.get_node("YSortRoot").add_child(host)
		hosts.append(host)
	GameState.season_changed.connect(_refresh)
	_refresh(GameState.current_season)


func _refresh(season: String) -> void:
	var rows: Array = BEDS.get(world.scene_id, [])
	for i in hosts.size():
		var kind := "reeds" if season in ["autumn", "winter"] else "wildflowers"
		var width: float = rows[i][2] * (0.65 if season == "winter" else 1.0)
		var sprite := Art.install(hosts[i], kind, width)
		sprite.flip_h = i % 2 == 1
		sprite.material = world._season_material
		sprite.set_instance_shader_parameter("snow_surface", 1)
