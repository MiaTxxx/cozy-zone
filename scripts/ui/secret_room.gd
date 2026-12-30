extends CanvasLayer

const Journal := preload("res://scripts/world/valley_journal.gd")
const Places := preload("res://scripts/world/secret_places.gd")
const SHEETS := [
	preload("res://assets/secret/sheet0.png"), preload("res://assets/secret/sheet1.png"),
	preload("res://assets/secret/sheet2.png"), preload("res://assets/secret/sheet3.png")
]
const ITEMS := [preload("res://assets/secret/objects0.png"),preload("res://assets/secret/objects1.png")]
const PAPER := preload("res://assets/ui/panel_9patch.png")
const POINTS := [Vector2(188,435),Vector2(486,340),Vector2(784,435),Vector2(486,595)]
const INK := Color("532c22")
const GOLD := Color("975123")
const GREEN := Color("386348")
const LOCK := "secret_room"
var origin: int
var frames: SpriteFrames
var index: int
var stage: Control
var picture: TextureRect
var hero: AnimatedSprite2D
var feet: Node2D
var title: Label
var story: Label
var status: Label
var hint: Label
var tally: Label
var icons: Array[TextureRect] = []
var tags: Array[Label] = []
var step := 0
var direction := "up"
var destination := -1
var target := -1
var paused_here := false
var closing := false
var phase := 0.0
var dots: Node2D

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 97
	GameState.set_modal_open(LOCK,true)
	if not NetworkManager.is_multiplayer():
		paused_here = true
		get_tree().paused = true
	var shade := ColorRect.new()
	shade.color = Color("1d1420")
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage = Control.new()
	add_child(stage)
	get_viewport().size_changed.connect(_fit)
	_fit()
	_paper(Rect2(8,24,996,672))
	picture = TextureRect.new()
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.position = Vector2(20,36)
	picture.size = Vector2(972,648)
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage.add_child(picture)
	_paper(Rect2(1008,24,264,672))
	_label(Rect2(1032,53,208,30),16,GOLD,"旅  行  印  记")
	title = _label(Rect2(1032,90,220,45),26,INK)
	tally = _label(Rect2(1032,139,218,32),17,GREEN)
	story = _label(Rect2(1032,190,213,166),19,INK)
	status = _label(Rect2(1032,366,213,108),18,GREEN)
	hint = _label(Rect2(1032,485,213,81),16,GOLD)
	_label(Rect2(1032,572,218,94),15,INK,"移动   WASD / 摇杆\n调查   E / A / 点击物件\n离开   Esc / B / 门口")
	dots = Node2D.new()
	picture.add_child(dots)
	dots.draw.connect(_sparkles)
	feet = Node2D.new()
	picture.add_child(feet)
	feet.draw.connect(func():
		feet.draw_set_transform(Vector2.ZERO,0,Vector2(1,0.3))
		feet.draw_circle(Vector2.ZERO,32,Color(0.12,0.04,0.02,0.36)))
	hero = AnimatedSprite2D.new()
	hero.sprite_frames = frames
	hero.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hero.offset = Vector2(0,-30)
	hero.scale = Vector2.ONE * 1.55
	feet.add_child(hero)
	for point in POINTS:
		var tag := _label(Rect2(point+Vector2(-60,-42),Vector2(120,36)),18,Color.WHITE)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var box := StyleBoxFlat.new()
		box.set_corner_radius_all(7)
		box.set_border_width_all(2)
		tag.add_theme_stylebox_override("normal",box)
		if tags.size()<3:
			tag.size = Vector2(140,48)
			box.content_margin_left = 44
			var icon := TextureRect.new()
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			icon.position = Vector2(5,5)
			icon.size = Vector2(38,38)
			tag.add_child(icon)
			icons.append(icon)
		tags.append(tag)
	_load_room(origin)
	AudioManager.play_sfx("dialogue_open")

func _fit() -> void:
	var size := get_viewport().get_visible_rect().size
	var scale_factor := minf(size.x/1280,size.y/720)
	stage.scale = Vector2.ONE*scale_factor
	stage.position = (size-Vector2(1280,720)*scale_factor)*0.5

func _paper(rect: Rect2) -> void:
	var panel := NinePatchRect.new()
	panel.texture = PAPER
	panel.position = rect.position
	panel.size = rect.size
	for side in 4:
		panel.set_patch_margin(side,12)
	stage.add_child(panel)

func _label(rect: Rect2,font_size: int,color: Color,content := "") -> Label:
	var label := Label.new()
	label.position = rect.position
	label.size = rect.size
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_color",color)
	label.add_theme_constant_override("line_spacing",5)
	label.text = content
	stage.add_child(label)
	return label

func _load_room(id: int) -> void:
	index = id
	var sheet: Texture2D = SHEETS[id/4]
	var cell := sheet.get_size()/2
	var art := AtlasTexture.new()
	art.atlas = sheet
	art.region = Rect2(Vector2(id%2,(id%4)/2)*cell,cell).grow(-4)
	art.filter_clip = true
	picture.texture = art
	feet.position = Vector2(486,520)
	hero.play("idle_up")
	direction = "up"
	destination = -1
	target = -1
	step = 3 if Places.stamped(id) else clampi(int(GameState.get_flag("secret_step_"+str(id),0)),0,2)
	_refresh()

func _refresh() -> void:
	var row: Array = Places.ROOMS[index]
	title.text = row[3]
	tally.text = "足迹 %d/14    秘境 %d/2" % [Places.count(),Places.count([Places.TEA,Places.TRAIN])]
	story.text = row[7] if step==3 else row[4]
	var names: PackedStringArray = row[5].split("|")
	for i in 3:
		tags[i].text = names[i]
		var slot := (index%8)*3+i
		var icon := AtlasTexture.new()
		icon.atlas = ITEMS[index/8]
		var size := icon.atlas.get_size()/Vector2(6,4)
		icon.region = Rect2(Vector2(slot%6,slot/6)*size,size).grow(-2)
		icon.filter_clip = true
		icons[i].texture = icon
		icons[i].visible = true
		var style := tags[i].get_theme_stylebox("normal") as StyleBoxFlat
		style.content_margin_left = 44
	tags[3].text = "返回" if index!=origin else "出门"
	if step < 3:
		status.text = "找到三件物品，按线索依次调查。\n已完成  %d / 3" % step
		hint.text = "靠近发光处，或直接点击物件名称。"
	else:
		status.text = "已收藏这枚印章"
		hint.text = "旅行手册\n"+Places.next_hint()
		if index in [5, 6, 7]:
			hint.text = Places.trail_hint(index)
			if Places.trail_exit(index) >= 0:
				tags[1].text = "走隐径"
				status.text = "暗门通往" + Places.ROOMS[Places.trail_exit(index)][3]
		elif Places.bonus(index)>=0:
			tags[1].text = Places.ROOMS[Places.bonus(index)][3]
			status.text = "暗门打开了！到房间中央调查新入口。"
		elif index==Places.TRAIN:
			tags[1].text = "收起星星" if GameState.get_flag("travel_star",true) else "唤出星星"
			hint.text = "靠近中央可切换随行星星。"
		elif index in Places.CITY:
			status.text = "小镇印章  %d / 4\n集齐四枚，寻找茶室。" % Places.count(Places.CITY)
		elif index==Places.TEA:
			status.text = "花茶的香气留在了旅行手册里。"
	if step==3 and (Places.bonus(index)>=0 or index==Places.TRAIN or Places.trail_exit(index)>=0):
		icons[1].hide()
		var center := tags[1].get_theme_stylebox("normal") as StyleBoxFlat
		center.content_margin_left = 0
	if step == 3 and Journal.available(index):
		var row_note: Array = Journal.NOTES[index]
		var blank := Journal.entry(index).is_empty()
		status.text = str(row_note[0]) + "\n" + ("选左右物件留下心意" if blank else "已记在个人手账")
		if Places.bonus(index) >= 0 or Places.trail_exit(index) >= 0:
			status.text += "\n中央 · " + str(tags[1].text)
		story.text = Journal.reading(index)
		if index == 2:
			tags[3].text = "离开磨盘"
			if not GameState.is_story_event_completed("bakery_first_taste"):
				hint.text = "粉已送到面包坊。八点到五点，从摊位右侧进店试吃。"
		for i in [0, 2]:
			icons[i].hide()
			var box := tags[i].get_theme_stylebox("normal") as StyleBoxFlat
			box.content_margin_left = 0
			tags[i].text = row_note[2 + i / 2] if blank else ("重读手账" if i == 0 else "印章回忆")
	_paint_tags()

func _paint_tags() -> void:
	for i in 4:
		var done: bool = i<3 and Places.ROOMS[index][6].substr(0,step).contains(str(i))
		var box := tags[i].get_theme_stylebox("normal") as StyleBoxFlat
		box.bg_color = Color("28614e") if done else Color("40201cee")
		box.border_color = Color("ffdc74") if target==i else Color("c18b50")
		tags[i].modulate = Color.WHITE if target==i else Color(1,1,1,0.88)
		var y := -54.0 if i==3 else -90.0
		if target==i:
			y = -159.0
		tags[i].position = POINTS[i]+picture.position+Vector2(-tags[i].size.x*0.5,y)

func _sparkles() -> void:
	for i in 3:
		var at: Vector2 = POINTS[i]+Vector2(0,-7+sin(phase*3+i)*4)
		var tint := Color("fff197")
		dots.draw_circle(at,15,Color(1,0.77,0.3,0.22))
		dots.draw_colored_polygon(PackedVector2Array([at+Vector2(0,-10),at+Vector2(4,0),at+Vector2(0,10),at-Vector2(4,0)]),tint)
		dots.draw_line(at-Vector2(8,0),at+Vector2(8,0),tint,2)
	if step==3:
		for j in 30:
			var p := Vector2(48+fmod(j*87.0+sin(phase+j)*16,880),620-fmod(j*67+phase*22,560))
			dots.draw_circle(p,1.7+sin(phase*3+j),Color(1,0.95,0.6,0.8))

func _process(delta: float) -> void:
	if closing:
		return
	if SceneManager.is_transitioning or not GameState.has_open_modal():
		_close()
		return
	phase += delta
	dots.queue_redraw()
	var input := Input.get_vector("move_left","move_right","move_up","move_down")
	var speed := 310.0 * delta
	if input.length()>0.05:
		destination = -1
	elif destination>=0:
		input = feet.position.direction_to(POINTS[destination])
		speed = minf(speed,feet.position.distance_to(POINTS[destination]))
	feet.position = (feet.position+input*speed).clamp(Vector2(154,332),Vector2(818,612))
	if absf(input.x)>absf(input.y):
		direction = "right" if input.x>0 else "left"
	elif input.y!=0:
		direction = "down" if input.y>0 else "up"
	hero.play(("walk_" if input.length()>0.05 else "idle_")+direction)
	var near := -1
	for i in 4:
		if feet.position.distance_to(POINTS[i])<69:
			near = i
	if target!=near:
		target = near
		_paint_tags()
	if destination>=0 and feet.position.distance_to(POINTS[destination])<8:
		destination = -1
		_use()

func _input(event: InputEvent) -> void:
	if closing:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause_menu"):
		_close()
	elif event.is_action_pressed("interact"):
		destination = -1
		_use()
	elif event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		var local := stage.get_global_transform_with_canvas().affine_inverse() * (event as InputEventMouseButton).position
		for i in 4:
			if tags[i].get_rect().has_point(local) or (local-picture.position).distance_to(POINTS[i])<54:
				destination = i
	get_viewport().set_input_as_handled()

func _use() -> void:
	if target<0:
		status.text = "再靠近一点，亮起金边时就能调查。"
		return
	if target==3:
		_close()
		return
	if step==3:
		if target in [0, 2] and Journal.available(index):
			if Journal.entry(index).is_empty():
				Journal.record(index, target)
				_refresh()
			else:
				story.text = Journal.reading(index) if target == 0 else Places.ROOMS[index][7]
			return
		var bonus := Places.bonus(index)
		var link := Places.trail_exit(index)
		if target == 1 and link >= 0 and not SceneManager.is_transitioning:
			var row: Array = Places.ROOMS[link]
			_close()
			GameState.pending_saved_pos = Vector2(row[1], row[2] + 24)
			SceneManager.transition_to(row[0], "DefaultSpawn", true)
		elif target==1 and bonus>=0:
			_load_room(bonus)
		elif target==1 and index==Places.TRAIN:
			GameState.set_flag("travel_star",not GameState.get_flag("travel_star",true))
			_refresh()
		else:
			story.text = Places.ROOMS[index][4] if story.text==Places.ROOMS[index][7] else Places.ROOMS[index][7]
		return
	var order: String = Places.ROOMS[index][6]
	if str(target)!=order[step]:
		status.text = "这一步还用不上它。" if not order.substr(0,step).contains(str(target)) else "已经调查过这里了。"
		hint.text = "线索  下一件是"+Places.ROOMS[index][5].split("|")[int(order[step])]
		return
	step += 1
	GameState.set_flag("secret_step_"+str(index),step)
	if step==3:
		GameState.set_flag(Places.key(index))
		AudioManager.play_sfx("affection_up")
	else:
		AudioManager.play_sfx("pickup_flower")
	_refresh()

func _close() -> void:
	if index!=origin and not SceneManager.is_transitioning and GameState.has_open_modal():
		_load_room(origin)
		return
	closing = true
	_release()
	queue_free()

func _release() -> void:
	GameState.set_modal_open(LOCK,false)
	if paused_here:
		get_tree().paused = false
		paused_here = false

func _exit_tree() -> void:
	if not closing:
		_release()

