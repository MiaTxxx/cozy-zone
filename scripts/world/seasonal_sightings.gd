extends Node2D

# A sighting is personal. Nothing here spawns a physics body or takes focus.
const SPOTS := {
	"stream_valley": Vector2(800, 454),
	"station_path": Vector2(512, 393),
	"mirror_lake": Vector2(815, 503),
	"whispering_woods": Vector2(914, 480),
	"starlight_hill": Vector2(1210, 614),
}
const PAGES := {
	"stream_valley": {
		"spring": ["主桥西北看新芽", "石阶旁第一对叶子，刚好托住一滴水。"],
		"summer": ["雨中去主桥西岸", "漂木又转了一圈，白线已经沉到水下。"],
		"autumn": ["西岸看芦花", "芦花朝下游倾，露出去年秋天的水痕。"],
		"winter": ["主桥西头看草绳", "桥栏上多了一圈草绳，握上去没那么凉了。"],
	},
	"station_path": {
		"spring": ["花祭当天去候车室", "有人把落花夹进了末班车的票根。"],
		"summer": ["下雨时看候车室西檐", "檐下的雨滴，一快一慢，正好像车轮。"],
		"autumn": ["候车室西侧看货箱", "货签上画着一只梨，旁边写着轻放。"],
		"winter": ["入夜去候车室等灯", "值班人走了，灯还在等最后一个人。"],
	},
	"mirror_lake": {
		"spring": ["北岸看鱼群", "小鱼排成一列，最后一条总是逆着游。"],
		"summer": ["夏11日傍晚去北岸", "河灯绕开了空船，像给谁留了个位置。"],
		"autumn": ["雨天去北岸看水纹", "三道水纹，是大眼梭鲈来觅食了。"],
		"winter": ["北岸找一处活水", "冰沿底下还有一小片春天。"],
	},
	"whispering_woods": {
		"spring": ["巡林木屋西南找蕨芽", "蕨芽卷得紧紧的，像一把没打开的小伞。"],
		"summer": ["雨中沿红菇找木屋", "最大的那朵菇底下，躲着两只避雨的蜗牛。"],
		"autumn": ["木屋外翻找松果", "巡林簿上写着「松鼠七只，偷笔的一只另算」。"],
		"winter": ["循雪地足迹走向木屋", "去时一行脚印，回时多了一排小爪印。"],
	},
	"starlight_hill": {
		"spring": ["观测室西坡看花", "星星落在草里，白天也能数出北斗。"],
		"summer": ["入夜循萤火找观测室", "萤火一盏接一盏，点亮了上山的路。"],
		"autumn": ["晴夜去观测室西坡", "速写纸上，七颗星刚好连成一把勺子。"],
		"winter": ["冬8日傍晚登观测室西坡", "星光夜，山上的灯和湖里的灯接上了。"],
	},
}
const DIPPER := [Vector2(-37, -4), Vector2(-22, -9), Vector2(-9, -6), Vector2(3, 1), Vector2(22, -4), Vector2(20, 9), Vector2(6, 12)]
var region: String
var actor: Node2D
var elapsed := 0.0
var wait := 0.0
var lingering := 0.0
var last_key := ""
var noted := false


static func page_id(scene: String) -> String:
	return "sighting_%s_%s" % [scene, GameState.current_season]


static func hint(scene: String) -> String:
	if not SPOTS.has(scene):
		return ""
	var found := 0
	for season in PAGES[scene]:
		if GameState.is_story_event_completed("sighting_%s_%s" % [scene, season]):
			found += 1
	var page: Array = PAGES[scene][GameState.current_season]
	return "  ·  见闻 %d/4  %s" % [found, page[1 if GameState.is_story_event_completed(page_id(scene)) else 0]]


static func active(scene: String) -> bool:
	var evening := GameState.clock_minutes >= 1080
	var wet := GameState.current_weather in ["rainy", "thunderstorm"]
	if scene == "station_path":
		match GameState.current_season:
			"spring":
				return GameState.get_today_festival().get("scene") == scene
			"summer":
				return wet
			"winter":
				return evening
		return true
	if scene == "stream_valley":
		return GameState.current_season != "summer" or wet
	match GameState.current_season:
		"summer":
			if scene == "whispering_woods":
				return wet
			return evening and (scene == "starlight_hill" or GameState.get_today_festival().get("scene") == scene)
		"autumn":
			if scene == "starlight_hill":
				return evening and GameState.current_weather == "sunny"
			return scene != "mirror_lake" or wet
		"winter":
			if scene == "starlight_hill":
				return evening and GameState.get_today_festival().get("scene") == scene
	return true


func _ready() -> void:
	region = get_parent().scene_id
	position = SPOTS[region]
	actor = get_parent().get_node("YSortRoot/Player")
	z_index = -1


func _process(delta: float) -> void:
	if not is_instance_valid(actor):
		return
	wait -= delta
	if wait > 0:
		return
	var dt := minf(0.15, 0.08 - wait)
	wait = 0.08
	var distance := actor.global_position.distance_squared_to(global_position)
	visible = distance < 560 * 560 and active(region)
	var key := page_id(region)
	if not visible:
		lingering = 0
		return
	if last_key != key:
		lingering = 0
		last_key = key
		noted = GameState.is_story_event_completed(key)
	elapsed = 1.5 if GameState.reduce_motion else elapsed + dt
	queue_redraw()
	if noted or distance > 60 * 60 or actor._is_control_blocked():
		lingering = 0
		return
	lingering += dt
	if lingering >= 0.65:
		noted = true
		if GameState.is_story_event_completed(key):
			return
		GameState.advance_story_event(key, GameState.get_date_text(), "", true)
		GameState.toast_requested.emit("山谷见闻 · " + PAGES[region][GameState.current_season][1])


func _draw() -> void:
	match region:
		"station_path":
			_platform()
		"stream_valley":
			_bank()
		"mirror_lake":
			_lake()
		"whispering_woods":
			_woods()
		"starlight_hill":
			_hill()


func _light(p: Vector2, size: float) -> void:
	for r in range(12, 0, -1):
		draw_circle(p, size * r * 0.25, Color(1, 0.76, 0.23, 0.052 - 0.004 * r))
	draw_rect(Rect2(p - Vector2.ONE, Vector2(2, 2)), Color("fff9bc"))


func _lake() -> void:
	match GameState.current_season:
		"spring":
			for i in 10:
				var t := elapsed * 0.6 + i * 0.33
				var p := Vector2(48 * sin(t), 10 + 9 * cos(t) + i % 3 * 4).round()
				var d := signf(cos(t))
				draw_rect(Rect2(p, Vector2(6, 2)), Color("174a49", 0.8))
				draw_rect(Rect2(p + Vector2(2 - d * 4, -1), Vector2(2, 4)), Color("26615a"))
				draw_line(p + Vector2(1, 0), p + Vector2(4, 0), Color("8edbbc"))
		"summer":
			for i in 8:
				var t := elapsed * 0.8 + i * 1.7
				var p := Vector2(-93 + i * 29 + 6 * sin(t), 4 + (i * i * 7 + i * 3) % 21 + cos(t) * 2).round()
				for j in 5:
					var w := 6 - j
					draw_rect(Rect2(p + Vector2(-w + sin(t + j) * 2, 3 + j * 2), Vector2(w * 2, 1)), Color(1, 0.68, 0.24, 0.6 - j * 0.1))
				draw_rect(Rect2(p + Vector2(-6, -2), Vector2(12, 3)), Color("8f362e"))
				draw_line(p + Vector2(-7, -3), p + Vector2(6, -3), Color("ffbc56"))
				draw_rect(Rect2(p + Vector2(-4, -9), Vector2(8, 8)), Color("f6803f"))
				draw_rect(Rect2(p + Vector2(-2, -8), Vector2(4, 5)), Color("ffe58a"))
				_light(p - Vector2(0, 5), 6)
		"autumn":
			for i in 3:
				var t := fmod(elapsed * 0.5 + i * 0.28, 1.0)
				draw_arc(Vector2(i * 25 - 20, 12 + i * 4), 3 + t * 13, 0, TAU, 24, Color(0.8, 1, 1, 1 - t))
		"winter":
			for i in 18:
				var p := Vector2(-90 + i * 11, -7 + sin(i * 2.3) * 3).round()
				draw_rect(Rect2(p, Vector2(12, 6)), Color("afe4ef", 0.84))
				draw_rect(Rect2(p, Vector2(11, 3)), Color("edfaff"))
			for i in 5:
				var p := Vector2(i * 9 - 20, 14 + sin(elapsed + i) * 3)
				draw_line(p, p + Vector2(7, 0), Color("92fff4"))


func _woods() -> void:
	for i in 9:
		var p := Vector2(-47 + i * 10, 26 - i * 7 + sin(i * 4.0) * 7).round()
		match GameState.current_season:
			"spring":
				for side in [-1, 1]:
					for j in 4:
						var tip := p + Vector2(side * (j + 2), -3 - j * 2)
						draw_line(p, tip, Color("347141"), 2)
						draw_rect(Rect2(tip, Vector2(3, 2)), Color("b6d760"))
			"summer":
				draw_rect(Rect2(p, Vector2(4, 5)), Color("ffe7c2"))
				draw_rect(Rect2(p - Vector2(3, 2), Vector2(10, 4)), Color("a43c2a"))
				draw_rect(Rect2(p - Vector2(1, 4), Vector2(6, 4)), Color("eb6042"))
				draw_rect(Rect2(p, Vector2(2, 1)), Color.WHITE)
			"autumn":
				draw_rect(Rect2(p, Vector2(5, 7)), Color("663c22"))
				for j in 3:
					draw_line(p + Vector2(j % 2, 2 * j), p + Vector2(4, 2 * j), Color("c68948"))
				if i == 4:
					draw_rect(Rect2(p - Vector2(9, 2), Vector2(9, 11)), Color("fff0c1"))
					for j in 3:
						draw_line(p + Vector2(-7, j * 2), p + Vector2(-3, j * 2), Color("945933"))
			"winter":
				draw_circle(p, 2, Color("627d90"))
				for j in 3:
					draw_circle(p + Vector2(j * 2, j - 4), 1, Color("627d90"))


func _hill() -> void:
	var season := GameState.current_season
	var prev := Vector2.ZERO
	for i in DIPPER.size():
		var p: Vector2 = DIPPER[i]
		if season == "spring":
			for d in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				draw_rect(Rect2(p + d * 2, Vector2(2, 2)), Color("fff1f3"))
			draw_rect(Rect2(p, Vector2(2, 2)), Color("efad28"))
		elif season == "summer":
			var t := elapsed * 1.6 + i * 2.7
			_light((p + Vector2(8 * cos(t), 7 * sin(t))).round(), 3 + sin(t))
		else:
			if i > 0 and season == "autumn":
				draw_line(prev, p, Color("fff1ac", 0.65))
			if season == "winter":
				p.y -= 10 + 8 * sin(elapsed * 0.6 + i)
				draw_rect(Rect2(p - Vector2(3, 4), Vector2(6, 8)), Color("ffb25b"))
			_light(p, 4 + sin(elapsed + i))
		prev = p


func _bank() -> void:
	match GameState.current_season:
		"spring":
			for i in 7:
				var p := Vector2(-7 - i % 3 * 4, -14 - i * 5)
				draw_line(p, p + Vector2(-3, -4), Color("3e732d"), 2)
				draw_rect(Rect2(p - Vector2(4, 5), Vector2(3, 2)), Color("b6ec69"))
				draw_rect(Rect2(p + Vector2(0, -4), Vector2(3, 2)), Color("fff8ab"))
		"summer":
			var p := Vector2(45 + 5 * sin(elapsed), -70 + fmod(elapsed * 14, 92))
			var d := Vector2(5, 7).rotated(sin(elapsed) * 0.8)
			draw_line(p - d, p + d, Color("754934"), 5)
			draw_line(p - d, p + d, Color("cea267"), 2)
			draw_line(p, p + d.orthogonal() * 0.6, Color("835436"), 2)
		"autumn":
			for i in 7:
				var p := Vector2(i * 2 - 4, 10 + i * 3)
				var tip := p + Vector2(3 + sin(elapsed + i * 0.2) * 2, -12 - i % 3 * 4)
				draw_line(p, tip, Color("88672f"))
				draw_line(tip, tip + Vector2(2, -4), Color("ffedb6"), 3)
		"winter":
			for i in 10:
				var p := Vector2(4 + i * 4, 33)
				draw_line(p, p + Vector2(2, 4), Color("c88c45"), 2)


func _platform() -> void:
	match GameState.current_season:
		"spring":
			for i in 13:
				var p := Vector2(-32 + i * 4, -8 + 3 * sin(i * 1.3 + elapsed))
				draw_rect(Rect2(p, Vector2(3, 2)), Color("ffafad") if i % 2 else Color("fff5d8"))
		"autumn":
			for x in [-12, 2]:
				draw_rect(Rect2(x, 11, 13, 11), Color("674026"))
				draw_rect(Rect2(x + 1, 12, 11, 9), Color("c08344"))
				draw_line(Vector2(x + 1, 20), Vector2(x + 11, 12), Color("925530"), 2)
				draw_rect(Rect2(x + 6, 12, 5, 4), Color("fff1ce"))
		"winter":
			draw_rect(Rect2(-7,-23,2,22), Color("654637"))
			draw_rect(Rect2(-9,-26,9,10), Color("673623"))
			draw_rect(Rect2(-8,-25,7,7), Color("ffbf5d"))
			_light(Vector2(-5,-21), 7)
