extends Area2D

const TEX_ROD := preload("res://assets/ui/tools/rod.png")

## 镜湖的默认水域：water_bounds 忘了配置（0 尺寸）时用它兜底。
## 玩家代码只有在 rect 尺寸 > 0 时才夹取位置，所以这里绝不能把空矩形传下去，
## 否则划船会失去边界、直接划出地图。
const DEFAULT_WATER_BOUNDS := Rect2(43.8 * 16.0, 30.8 * 16.0, 17.4 * 16.0, 9.4 * 16.0)
## 木栈桥（镜湖 row34 x672..832）的范围，只有木头本身。水瓦片是实心的，
## 落点压到水面上会把人塞进地形里，所以下船只认这块板子。
const DEFAULT_DOCK_EXIT_RECT := Rect2(42.0 * 16.0, 34.0 * 16.0, 10.0 * 16.0, 2.0 * 16.0)
## 锚点附近这一圈也能下船（保留原来的手感）。
const DOCK_REACH := 42.0

@export var dock_pos: Vector2 = Vector2(51.5 * 16.0, 34.2 * 16.0)
@export var land_exit_pos: Vector2 = Vector2(50.5 * 16.0, 34.5 * 16.0)
@export var water_bounds: Rect2 = DEFAULT_WATER_BOUNDS
@export var dock_exit_rect: Rect2 = DEFAULT_DOCK_EXIT_RECT

@onready var sprite: Sprite2D = $Sprite2D

## 当前坐在船上的人。船是划船状态的持有者：如果船在有人划船时被移出场景树
## （局部卸载/重建地图、只释放船的脚本或测试），is_boating、collision_mask = 0
## 和划船贴图会全部留在玩家身上——玩家之后无法与任何东西碰撞，头顶还飘着一条
## 已经不存在的船。退出场景树时用它把人送回岸上。
var _rower: Node2D = null


func _ready() -> void:
	if dock_pos == Vector2.ZERO:
		dock_pos = global_position
	global_position = dock_pos
	monitorable = true


func _process(_delta: float) -> void:
	var player := _find_player()
	var aboard := player != null and bool(player.get("is_boating"))
	if not aboard:
		_rower = null
		global_position = dock_pos
		if sprite != null:
			sprite.visible = true
		monitorable = true
		return
	_rower = player
	if sprite != null:
		sprite.visible = false
	# 圆舟始终跟着船上的人：这样一划回栈桥就能按 E 下船（不用等逐帧吸附），
	# 船也不会被丢在湖心变成一个够不到的出口。
	global_position = player.global_position + _facing_offset(player)
	monitorable = is_landing_spot(player.global_position)


## 船离开场景树时仍有人坐在船上，说明是"只拆了船、玩家还活着"的部分卸载。
## 此时把划船状态交还给玩家，避免 collision_mask 0 的划船态永远留在身上。
## 整张地图一起销毁时玩家已经不在树里（is_inside_tree() 为 false），这里是空操作，
## 不会去动正在释放的节点。
func _exit_tree() -> void:
	var rower := _rower
	_rower = null
	if rower == null or not is_instance_valid(rower):
		return
	if not rower.is_inside_tree() or not bool(rower.get("is_boating")):
		return
	if not rower.has_method("exit_boat"):
		return
	var land := land_exit_pos if land_exit_pos != Vector2.ZERO else dock_pos
	rower.call("exit_boat", land)


func get_interaction_prompt() -> String:
	var player := _find_player()
	if player != null and bool(player.get("is_boating")):
		return "靠岸下船"
	return "乘圆舟游湖"


func get_interaction_icon() -> Texture2D:
	return TEX_ROD


func interact(player_node: Node2D) -> void:
	if player_node == null or not is_instance_valid(player_node):
		return
	# 场景正在替换时再上下船，会把 is_boating 留在即将释放的玩家节点上。
	if SceneManager.is_transitioning:
		return
	if bool(player_node.get("is_boating")):
		if not player_node.has_method("exit_boat"):
			return
		var exit_pos := land_exit_pos
		# 已经划到栈桥木板上就原地落脚，免得把人从栈桥一头拽到另一头。
		if _resolved_dock_exit_rect().has_point(player_node.global_position):
			exit_pos = player_node.global_position
		player_node.call("exit_boat", exit_pos)
		_rower = null
		global_position = dock_pos
		if sprite != null:
			sprite.visible = true
		monitorable = true
		AudioManager.play_sfx("step_wood_stone", 0.95, 1.05)
		GameState.toast_requested.emit("圆舟稳稳停靠在镜湖栈桥边")
		return
	if not player_node.has_method("enter_boat"):
		return
	# 还坐着/躺着就上船会留下 is_sitting + is_boating 的死状态：走不动也划不动，
	# 按 E 只会起身，船还挂着。先起身再上船。
	if bool(player_node.get("is_sitting")) or bool(player_node.get("is_lying_in_bed")):
		if player_node.has_method("exit_seat"):
			player_node.call("exit_seat", true)
	if sprite != null:
		sprite.visible = false
	player_node.call("enter_boat", _resolved_water_bounds())
	_rower = player_node
	AudioManager.play_sfx("step_wood_stone", 1.05, 1.15)
	GameState.toast_requested.emit("乘上圆舟！划向湖心宝藏或栈桥边按 E 靠岸")


## 栈桥木板上任意一点都能下船；锚点附近一小圈保留旧行为。
func is_landing_spot(world_pos: Vector2) -> bool:
	return _resolved_dock_exit_rect().has_point(world_pos) or world_pos.distance_to(dock_pos) <= DOCK_REACH


func _find_player() -> Node2D:
	return get_tree().get_first_node_in_group("player") as Node2D


func _resolved_water_bounds() -> Rect2:
	if water_bounds.size.x > 0.0 and water_bounds.size.y > 0.0:
		return water_bounds
	push_warning("CoracleBoat: water_bounds 尺寸为 0，改用镜湖默认水域，避免划出世界。")
	return DEFAULT_WATER_BOUNDS


func _resolved_dock_exit_rect() -> Rect2:
	if dock_exit_rect.size.x > 0.0 and dock_exit_rect.size.y > 0.0:
		return dock_exit_rect
	return Rect2(dock_pos, Vector2.ZERO)


func _facing_offset(player: Node2D) -> Vector2:
	var f_vec: Variant = player.get("facing")
	if typeof(f_vec) == TYPE_VECTOR2:
		return (f_vec as Vector2) * 10.0
	return Vector2(0.0, 10.0)
