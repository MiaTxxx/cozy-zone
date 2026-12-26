extends SceneTree

const Motion := preload("res://scripts/utils/character_motion.gd")
const Helper := preload("res://scripts/utils/character_sprite_helper.gd")
const Shadow := preload("res://scripts/utils/soft_shadow.gd")
const FONT := preload("res://assets/fonts/LXGWWenKaiLite-Medium.ttf")
const OUT := "res://tools/_preview/characters/"
const LINEUP := [
	["boy","walk_down","散步"],["girl","walk_right","迈步"],["sunnyside_curlyhair","axe","伐木"],
	["classic_girl_longhair","seed","播种"],["classic_boy_spikeyhair","pickaxe","采矿"],["classic_girl_shorthair","ski_right","滑雪"],
	["farmer","water","农场姑娘"],["blacksmith","work","铁匠"],["angler","work","钓客"],
	["skeleton","work","矿洞骷髅"],["city_grocer","work","杂货店主"],["goblin","work","蘑菇商人"],
	["station_master","walk_right","站长"],["painter","idle_down","画家"],["florist","walk_down","花艺师"],
	["grandma","idle_down","奶奶"],["city_courier","work","快递员"],["yeti","work","雪怪教练"]
]
var view: SubViewport
var actors: Array[AnimatedSprite2D] = []

func _initialize() -> void:
	_run.call_deferred()

func _band(y: int, h: int, color: String) -> void:
	var bg := ColorRect.new()
	bg.position = Vector2(0,y)
	bg.size = Vector2(1152,h)
	bg.color = Color(color)
	bg.z_index = -10
	view.add_child(bg)

func _title(s: String, x: int, y: int, w: int, size: int, color: String) -> void:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(x,y)
	l.size.x = w
	l.text = s
	l.add_theme_font_override("font",FONT)
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",Color(color))
	view.add_child(l)

func _actor(entry: Array, pos: Vector2) -> void:
	var key: String = entry[0]
	var action: String = entry[1]
	var node := Node2D.new()
	node.position = pos
	node.scale = Vector2.ONE * 2.42
	node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	view.add_child(node)
	var shadow := Shadow.new()
	shadow.radius = Vector2(16,3)
	node.add_child(shadow)
	var actor := AnimatedSprite2D.new()
	node.add_child(actor)
	actor.offset.y = -30
	if action in Motion.TOOLS and key not in ["farmer"]:
		var held := Sprite2D.new()
		node.add_child(held)
		var burst := Motion.new()
		node.add_child(burst)
		burst.start(actor,held,key,action,"right",0.8)
		burst.pause()
		actors.append(burst)
		return
	if action in ["work","water"]:
		actor.sprite_frames = Helper.load_worker_frames(key,action)
	elif action=="ski_right":
		actor.sprite_frames = Helper.load_actor_frames("girl","classic","shorthair")
	else:
		actor.sprite_frames = Helper.load_character_frames(key)
	actor.animation = action
	actors.append(actor)

func _viewer() -> void:
	var gear := {}
	for tool in Motion.TOOLS:
		var track := {}
		var pivot := Motion.pivot(tool)
		for dir in Motion.DIRECTIONS:
			var keys := []
			for f in 8:
				var grip := Motion.grip(tool,f,dir)
				keys.append([grip.x,grip.y,Motion.angle(tool,f,dir)])
			track[dir] = keys
		gear[tool] = {"pivot":[pivot.x,pivot.y],"track":track}
	var html := FileAccess.get_file_as_string("res://tools/character_art/viewer.html")
	var file := FileAccess.open(OUT+"index.html",FileAccess.WRITE)
	file.store_string(html.replace("/*KEYS*/{}",JSON.stringify(gear,"",false)))

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	_viewer()
	view = SubViewport.new()
	view.size = Vector2i(1152,738)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	_band(0,78,"304e46")
	_title("COZY ZONE    /    小镇人物手册",0,15,1152,32,"fff4d3")
	for r in 3:
		_band(78+r*220,220,["faf1d9","efe0c6","e2ebd8"][r])
		for c in 6:
			var entry: Array = LINEUP[r*6+c]
			_actor(entry,Vector2(c*192+90,78+r*220+160))
			_title(entry[2],c*192,r*220+254,192,21,"55452f")
	for f in 16:
		for a in actors:
			if a.animation.begins_with("idle"):
				a.frame = [0,0,0,1,1,1,1,2,2,2,3,0,0,0,0,0][f]
			elif a.animation.begins_with("walk") or a.animation.begins_with("ski"):
				a.frame = f%8
			else:
				a.frame = [0,0,0,1,2,2,3,4,5,5,5,6,6,7,7,0][f]
		await process_frame
		await RenderingServer.frame_post_draw
		var result := view.get_texture().get_image().save_png(OUT+"lineup_%02d.png" % f)
		assert(result==OK)
	quit()

