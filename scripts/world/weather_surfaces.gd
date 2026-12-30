extends Node2D

const Art := preload("res://scripts/world/world_art.gd")
const SNOW := preload("res://scripts/world/eave_snow.gd")
const POOL := preload("res://resources/shaders/rain_pool.gdshader")
# Depression centres and full bounding sizes. Keep them off rivers, bridges,
# cultivated beds, cabin foundations and the slalom course.
const BASINS := {
	"station_path":[[556,472,44,15],[680,487,38,14],[749,467,26,12],[839,481,49,17],[974,490,36,16],[815,380,20,25],[630,390,36,15],[586,535,28,13],[160,478,44,15],[340,482,42,14],[1180,476,46,15],[1380,484,42,16],[420,712,48,16],[840,716,44,15],[1180,714,42,15],[260,236,38,14]],
	"stream_valley":[[602,519,41,16],[714,505,34,16],[773,522,26,14],[917,507,40,16],[979,521,29,14],[1083,511,55,17],[750,619,45,19],[1002,566,34,18],[180,508,42,16],[380,508,40,14],[1260,510,44,15],[1480,508,46,16],[380,204,40,15],[1180,204,42,15],[440,828,42,15],[1140,828,44,15]],
	"cottage_yard":[[851,589,52,18],[1020,598,39,16],[1090,568,22,15],[1084,622,25,18],[1093,727,18,32],[1193,599,42,14],[1331,587,31,14],[1436,600,40,14],[1542,589,51,17],[1318,751,46,19],[1042,550,21,11],[180,590,48,16],[420,588,44,15],[1760,590,48,16],[2080,590,46,16],[420,236,42,15],[1780,268,46,16],[480,876,46,16],[1680,906,46,16],[1132,160,26,22]],
	"windmill_market":[[570,510,38,16],[653,517,38,14],[749,513,23,12],[817,542,39,14],[898,486,28,16],[957,506,33,12],[1055,521,45,18],[1122,507,38,13],[767,411,21,27],[845,571,36,11],[180,510,42,15],[380,510,40,15],[1240,510,44,15],[1460,510,44,15],[460,236,44,15],[1180,236,44,15],[460,842,42,15],[1080,842,42,15]],
	"mirror_lake":[[600,444,35,15],[712,453,37,14],[781,404,18,24],[822,442,35,16],[934,450,44,14],[1043,496,25,16],[1042,604,24,20],[611,542,39,14],[340,204,44,15],[620,204,40,14],[1180,204,44,15],[1380,510,42,15],[1560,510,42,15],[520,876,44,15],[980,876,44,15],[1320,876,42,15]],
	"starlight_hill":[[578,466,48,17],[674,476,36,15],[741,424,26,13],[828,443,25,11],[926,468,39,15],[1014,455,40,15],[798,519,21,23],[807,597,20,18],[180,476,44,16],[360,476,42,15],[804,760,24,22],[1004,148,22,22],[1180,236,42,15],[1240,444,40,15],[420,660,38,15]],
	"whispering_woods":[[560,446,31,14],[699,446,25,12],[768,497,29,14],[846,523,25,11],[796,541,23,9],[1017,487,23,13],[639,621,40,17],[960,645,43,14],[320,236,34,14],[520,236,32,14],[1180,236,34,14],[340,796,38,14],[1180,796,38,14],[1360,508,36,14],[808,880,26,22]],
	"tiny_city":[[572,425,45,14],[676,406,33,12],[754,435,48,14],[853,433,26,12],[923,416,35,13],[1022,434,44,14],[613,480,45,11],[923,484,40,9],[716,514,31,14],[988,580,47,16],[220,428,46,14],[420,428,44,14],[1180,428,44,14],[1420,428,44,14],[320,564,46,14],[1240,564,46,14],[640,210,44,14],[960,210,44,14]],
	"tiny_ski":[[627,547,34,15],[550,664,33,13],[682,706,52,14],[973,522,39,16],[1023,572,45,18],[992,705,33,13],[180,648,40,15],[340,648,40,15],[1180,648,42,15],[1380,648,40,15],[260,340,38,14],[1320,340,38,14]]
}
const WALKS := {
	"stream_valley":[[932,454,918,502]],
	"whispering_woods":[[962,428,943,497]],
	"cottage_yard":[[1418,500,1454,520],[1454,520,1452,579]],
	"windmill_market":[[692,571,727,556],[682,474,678,501]],
	"tiny_ski":[[960,484,915,540]]
}
var walkers: Array[Node2D] = []
var tracks := preload("res://scripts/world/snow_tracks.gd").new()
var season: ShaderMaterial
var pools: Array[ColorRect] = []
var roofs: Array[Node2D] = []
var water := 0.0
var frost := 0.0
var area: String
var player: Node2D
var tea_stall: Node2D
var step_cooldown := 0.0
var last_step := Vector2.INF

func register_walker(actor: Node2D) -> void:
	if actor.has_node("Umbrella"):
		return
	var walker := preload("res://scripts/world/weather_walker.gd").new()
	walker.attach(actor,actor==player)
	walkers.append(walker)
	actor.tree_exiting.connect(func(): walkers.erase(walker), CONNECT_ONE_SHOT)

func setup(world: Node2D) -> void:
	area = world.scene_id
	tea_stall = world.get_node_or_null("YSortRoot/MarketStall_East1") as Node2D
	player = world.get_node_or_null("YSortRoot/Player")
	z_index = -1
	season = world._season_material
	var terrain := world.get_node("TerrainArt") as CanvasItem
	if area == "tiny_city":
		season.set_shader_parameter("sun_dapple",0.0)
		terrain.material = season
	terrain.set_instance_shader_parameter("snow_surface",3 if area=="tiny_city" else 1)
	for data in BASINS.get(area,[]):
		var pool := ColorRect.new()
		pool.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pool.size = Vector2(data[2],data[3])
		pool.position = Vector2(data[0],data[1])-pool.size*0.5
		var mat := ShaderMaterial.new()
		mat.shader = POOL
		mat.set_shader_parameter("extent",pool.size)
		mat.set_shader_parameter("seed",float(pools.size())+0.3)
		pool.material = mat
		add_child(pool)
		pools.append(pool)
	add_child(tracks)
	for node in world.get_node("YSortRoot").get_children():
		if node == player or node.is_in_group("giftable_npcs") or node.name == "CityStrollingBoy":
			register_walker(node)
		if node.get("kind") == "tree":
			node.get_node("MainSprite").set_instance_shader_parameter("snow_surface",2)
		var key := str(node.name)
		if key in ["MarketSeedShop","MarketStall_1","MarketStall_2"] or key.ends_with("FestivalStall"):
			key = "Stall"
		if SNOW.LINES.has(key):
			_roof(node,key,Vector2.ZERO)
	if area=="tiny_city":
		for x in [604,876]:
			_roof(self,"Brick",Vector2(x,398))
			_roof(self,"Slate",Vector2(x+124,398))
	update_weather(GameState.current_weather,0,true)

func _roof(parent: Node, key: String, at: Vector2) -> void:
	var snow := SNOW.new()
	snow.profile = key
	snow.position = at
	snow.name = "EaveSnow"+str(roofs.size())
	parent.add_child(snow)
	roofs.append(snow)

func update_weather(weather: String, delta: float, immediate := false) -> void:
	var rain := 1.0 if weather=="thunderstorm" else (0.68 if weather=="rainy" else 0.0)
	var snow := GameState.get_snow_weather_intensity(weather)
	var old_water := water
	var old_frost := frost
	water = rain if immediate else move_toward(water,rain,delta*(0.23 if rain>water else 0.085))
	frost = snow if immediate else move_toward(frost,snow,delta*(0.18 if snow>frost else 0.10))
	if immediate or frost!=old_frost:
		season.set_shader_parameter("accumulation",frost)
		queue_redraw()
		for roof in roofs:
			roof.coat(frost)
	var depth := maxf(frost,0.65 if area=="tiny_ski" or (GameState.current_season=="winter" and area!="tiny_city") else 0.0)
	tracks.advance(delta,depth)
	for walker in walkers:
		var under_awning := false
		if rain > 0 and is_instance_valid(tea_stall):
			under_awning = preload("res://scripts/entities/market_tea_stall.gd").DRY.has_point(tea_stall.to_local(walker.actor.global_position))
		walker.advance(delta, rain > 0 and not under_awning, depth, tracks, immediate)
	if not immediate and water==0 and old_water==0:
		return
	step_cooldown -= delta
	for pool in pools:
		var mat := pool.material as ShaderMaterial
		if immediate or old_water!=water:
			pool.visible = water>0.02
			mat.set_shader_parameter("fill",water)
			mat.set_shader_parameter("rainfall",rain)
		if not pool.visible:
			continue
		var age: float = pool.get_meta("age",1.0)
		if age<0.55:
			age += delta
			pool.set_meta("age",age)
			mat.set_shader_parameter("step_age",age)
		if not is_instance_valid(player) or step_cooldown>0:
			continue
		var foot := player.global_position-pool.position
		if (foot/pool.size-Vector2.ONE*0.5).length()<0.37*sqrt(water) and last_step.distance_to(player.global_position)>5:
			last_step = player.global_position
			step_cooldown = 0.17
			pool.set_meta("age",0.0)
			mat.set_shader_parameter("step_at",foot)
			mat.set_shader_parameter("step_age",0.0)

func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 54
	if area=="windmill_market":
		draw_rect(Rect2(628,439,102,36),Color("74614b"))
		for row in 5:
			for col in 9:
				var pos := Vector2(628+col*11+(row%2)*3,440+row*7)
				_stone(pos,Vector2(11,7),rng)
	for path in WALKS.get(area,[]):
		var a := Vector2(path[0],path[1])
		var b := Vector2(path[2],path[3])
		var count := ceili(a.distance_to(b)/7.0)
		for i in count:
			var pos := a.lerp(b,float(i)/count).round()
			pos.x += (i%2)*4-2
			_stone(pos-Vector2(5,2),Vector2(rng.randi_range(8,13),5),rng)

func _stone(pos: Vector2, size: Vector2, _rng: RandomNumberGenerator) -> void:
	var tint := Color.WHITE.lerp(Color("c6d9e7"), frost * 0.7)
	draw_texture_rect(Art.texture("steps"), Rect2(pos - Vector2(1, 1), size + Vector2(3, 2)), false, tint)
