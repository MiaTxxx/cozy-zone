extends SceneTree

# Render the paper-doll rig offline. Runtime only needs ordinary SpriteFrames.
const Motion := preload("res://scripts/utils/character_motion.gd")
const BASE := "res://assets/sprites/characters/"
const SOURCE := "res://tools/character_art/"
const DIR := ["down", "up", "left", "right"]
const HAIR := ["bowlhair","shorthair","mophair","spikeyhair","curlyhair","longhair"]
const ACTIONS := Motion.TOOLS
const EXTRA := ["sit", "sleep", "row", "ski"]
const CAST := {
	"station_master":["town",0,"service",0], "painter":["town",1,"service",1],
	"florist":["town",2,"service",2], "grandma":["town",3,"kit",1],
	"farmer":["town",4,"kit",2,"water"], "angler":["town",5,"trades",1,"rod"],
	"blacksmith":["craft",0,"trades",0,"hammer"], "lumberjack":["craft",1,"trades",0,"axe"],
	"city_grocer":["craft",2,"service",2,"harvest"], "city_courier":["craft",3,"trades",2,"wave"],
	"goblin":["craft",4,"winter",0,"wave"], "skeleton":["craft",5,"winter",1,"sword"],
	"yeti":["frost",0,"winter",2,"wave"], "city_boy":["frost",1,"trades",2,"wave"],
	"skier_pink":["frost",2,"kit",1,"ski"], "skier_green":["frost",3,"kit",0,"ski"],
}
var crisp := ShaderMaterial.new()
var parts := {}
var stage: SubViewport
var look: Array
var who: String
var output := BASE

func _initialize() -> void:
	crisp.shader = Shader.new()
	crisp.shader.code = """shader_type canvas_item;
	varying vec4 tint;
	void vertex() { tint = COLOR; }
	void fragment() { COLOR = tint * texture(TEXTURE,UV,-1.02); }
	"""
	_bake.call_deferred()

func _load_parts(id: String, columns: Array, rows: Array) -> void:
	var im := Image.load_from_file(ProjectSettings.globalize_path(SOURCE+id+".png"))
	assert(im != null, id)
	parts[id] = []
	columns.append(im.get_width())
	rows.append(im.get_height())
	for y in range(rows.size()-1):
		var line := []
		for x in range(columns.size()-1):
			var rect := Rect2i(columns[x],rows[y],columns[x+1]-columns[x],rows[y+1]-rows[y])
			var cell := im.get_region(rect)
			# Ignore very faint alpha in the gutters when locating each joint.
			var bounds := BitMap.new()
			bounds.create_from_image_alpha(cell, 0.35)
			var box := Rect2i()
			for poly in bounds.opaque_to_polygons(Rect2i(Vector2i.ZERO,cell.get_size()),1.0):
				if poly.size()<6:
					continue
				var outline := Rect2(poly[0],Vector2.ZERO)
				for point in poly:
					outline = outline.expand(point)
				if outline.get_area()>box.get_area():
					box = Rect2i(outline)
			assert(box.has_area(),id)
			var sprite := cell.get_region(box)
			sprite.fix_alpha_edges()
			sprite.generate_mipmaps()
			line.append(ImageTexture.create_from_image(sprite))
		parts[id].append(line)

func _stage(size: Vector2i) -> void:
	stage = SubViewport.new()
	stage.size = size
	stage.transparent_bg = true
	stage.render_target_update_mode = SubViewport.UPDATE_ONCE
	stage.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	root.add_child(stage)

func _save(file: String) -> void:
	await RenderingServer.frame_post_draw
	var path := ProjectSettings.globalize_path(file)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var err := stage.get_texture().get_image().save_png(path)
	assert(err == OK, file)
	stage.queue_free()
	await process_frame

func _part(parent: Node2D, src: String, row: int, col: int, at: Vector2, size: Vector2, angle := 0.0,
		pivot := Vector2(0.5,0.5), tint := Color.WHITE) -> Sprite2D:
	var s := Sprite2D.new()
	s.material = crisp
	s.texture = parts[src][row][col]
	s.centered = false
	s.offset = -pivot * s.texture.get_size()
	s.scale = size / s.texture.get_size()
	s.position = at
	s.rotation_degrees = angle
	s.modulate = tint
	parent.add_child(s)
	return s

func _slot(pos: Vector2, dir: String) -> Node2D:
	var n := Node2D.new()
	n.position = pos
	if dir == "left":
		n.scale.x = -1
	stage.add_child(n)
	return n

# Coordinates in character pixels, soles at (0, 0). A separate upper and lower
# limb rotate about the knee, with the toe planted through contact and recoil.
func _leg(n: Node2D, side: bool, hip: Vector2, foot: Vector2, near: bool, bend: float, shade: Color, seated := false) -> void:
	var col := 5 if side else 4
	var tex: Texture2D = parts[look[2]][look[3]][col]
	var joint := hip.lerp(foot,0.43) + Vector2(bend, -absf(bend)*0.28)
	if seated and side:
		# The thigh rests on the seat. The shin hangs beyond the front edge.
		joint = Vector2(foot.x-1.5,hip.y+0.6)
	var width := 11.0 if side else 9.0
	if who == "yeti":
		width += 1.0
	var light := Color.WHITE if near else shade
	var root_leg := _part(n,look[2],look[3],col,hip,Vector2(width,1),0,Vector2.ZERO,light)
	var boot := _part(n,look[2],look[3],col,joint,Vector2(width,1),0,Vector2.ZERO,light)
	var ratio := 0.38 if side else 0.5
	var d := joint-hip
	root_leg.region_enabled = true
	root_leg.region_rect = Rect2(0,0,tex.get_width(),tex.get_height()*0.49)
	root_leg.offset = Vector2(-tex.get_width()*ratio,0)
	root_leg.scale.y = (d.length()+2.2)/root_leg.region_rect.size.y
	root_leg.rotation = d.angle()-PI/2
	d = foot-joint
	boot.region_enabled = true
	boot.region_rect = Rect2(0,tex.get_height()*0.38,tex.get_width(),tex.get_height()*0.62)
	boot.offset = Vector2(-tex.get_width()*ratio,-tex.get_height()*0.02)
	boot.scale.y = (d.length()+0.3)/boot.region_rect.size.y
	boot.rotation = d.angle()-PI/2

func _arm(n: Node2D, shoulder: Vector2, hand: Vector2, bend: float, light: Color) -> void:
	var elbow := shoulder.lerp(hand,0.47)+Vector2(bend,absf(bend)*0.52)
	var width := 9.0 if who in ["yeti","blacksmith","lumberjack"] else 8.0
	var sleeve := _part(n,look[2],look[3],3,shoulder,Vector2(width,1),0,Vector2.ZERO,light)
	var tex := sleeve.texture
	var d := elbow-shoulder
	sleeve.region_enabled = true
	sleeve.region_rect = Rect2(0,0,tex.get_width(),tex.get_height()*0.57)
	sleeve.offset = Vector2(-tex.get_width()*0.5,-tex.get_height()*0.14)
	sleeve.scale.y = (d.length()+4.0)/sleeve.region_rect.size.y
	sleeve.rotation = d.angle()-PI/2
	var wrist := _part(n,look[2],look[3],3,elbow,Vector2(width,1),0,Vector2.ZERO,light)
	d = hand-elbow
	wrist.region_enabled = true
	wrist.region_rect = Rect2(0,tex.get_height()*0.48,tex.get_width(),tex.get_height()*0.52)
	wrist.offset = Vector2(-tex.get_width()*0.5,-tex.get_height()*0.04)
	wrist.scale.y = (d.length()+3.5)/wrist.region_rect.size.y
	wrist.rotation = d.angle()-PI/2

func _gear(n: Node2D, action: String, f: int, dir: String, with_gear: bool) -> void:
	var i := ACTIONS.find(action)
	var hand := Motion.grip(action,f,dir)
	var a := Motion.angle(action,f,dir)
	if with_gear:
		_part(n,"props",i/3,i%3,hand,Motion.gear_size(action),rad_to_deg(a),Motion.pivot(action))
	if action in ["water","seed"] and f >= 4 and f <= 6:
		var watering := action == "water"
		var spout := hand + (Vector2(16,-3) if watering else Vector2(4,-5)).rotated(a)
		for j in range(3 if watering else 1):
			var drop := spout + Vector2(1+j*1.8,(f-4)*3+j%2*3)
			_part(n,"outdoors",1,1 if watering else 2,drop,Vector2(2,3))

func _pose(n: Node2D, dir: String, mode: String, f: int, with_gear := true) -> void:
	var side := dir in ["left","right"]
	var back:= dir == "up"
	var view := 1 if side else (2 if back else 0)
	var stride := cos(f*PI/4) if mode=="walk" else 0.0
	var lift := sin(f*PI/4) if mode=="walk" else 0.0
	var breathe := sin(f*PI/2) if mode=="idle" else 0.0
	var tool := mode in ACTIONS
	var lean := 0.0
	var dip := breathe*0.85 - absf(lift)*1.85
	var twist := stride*1.6
	var knee := 0.0
	var reach := 0.0
	var eyes := mode=="sleep" or (mode=="idle" and f==3)
	var swing := sin(f*PI/4)
	if tool:
		var low := mode in ["seed","harvest","shovel","water"]
		lean = [0,-1,2,10,19,17,10,3][f] if low else [0,-8,-14,-4,13,19,11,4][f]
		dip = [0,1,2,4,7,7,4,1][f] if low else [0,1,-1,-2,3,5,4,1][f]
		if mode == "rod" or mode == "water":
			dip *= 0.65
			lean *= 0.65
		knee = maxf(0,dip)*0.5
		reach = [0,1,2,4,5,5,3,1][f]
		twist = lean * 0.36
	elif mode == "hurt":
		lean = -swing*19
		dip = -swing*3
		twist = -swing*12
		eyes = f in [2,3,4,5]
	elif mode == "row":
		dip = 6 + swing*0.8
		knee = 5
		lean = swing*10
	elif mode == "sit":
		lean = 4.0 if side else 0.0
	elif mode == "sleep":
		dip = swing
	elif mode == "ski":
		twist = swing*8
		lean = 16+swing*5
		dip = 5+1.8*swing
		knee = 4
	elif mode == "wave":
		twist = swing*6
		eyes = f in [3,4,5]
	var shade := Color("b9aba4")
	var shift := (lean*0.12 if side else sin(deg_to_rad(twist))*6)
	var hip := Vector2(shift,-15+dip*0.68)
	var neck := hip+Vector2(0,-16+dip*0.32).rotated(deg_to_rad(lean if side else twist))
	if mode == "sit":
		hip = Vector2(0,-15)
		neck = hip+Vector2(1.0 if side else 0.0,-16+0.62*swing)
		eyes = f == 6
	var width := 1.13 if who in ["blacksmith","lumberjack","yeti"] else 1.0
	if mode == "ski":
		for j in [-1,1]:
			if side:
				_part(n,"outdoors",0,1,Vector2(j*2,j*1.2),Vector2(5,40),90)
			else:
				_part(n,"outdoors",0,0,Vector2(j*6,-6),Vector2(5,24),180+twist if not back else twist)
	if tool and back:
		_gear(n,mode,f,dir,with_gear)
	for j in [-1,1]:
		var step: float = stride*j
		var sole := Vector2(j*5,0)
		var origin := hip+Vector2(j*4,-1)
		if side:
			origin.x = hip.x+j*1.6
			sole.x = j*(1.7+reach) + step*8.0
			sole.y = -maxf(0,lift*j)*5.8 - (1 if j<0 else 0) - absf(step)*2.45
			if mode == "row":
				sole.x += 8.0
				sole.y -= 3.0
			if mode == "ski":
				sole.y = j*1.2
		else:
			sole.x += j*reach*0.75
			sole.y = -maxf(0,lift*j)*5 - maxf(0,step if back else -step)*3.5
			if mode == "row":
				sole.y -= 4
		if mode == "sit":
			if side:
				origin = hip+Vector2(0,0 if j>0 else -2)
				sole = Vector2(13 if j>0 else 17,0 if j>0 else -3)
			else:
				sole = Vector2(j*5.8,-1)
		_leg(n,side,origin,sole,j>0 if side else step>=0,(knee+absf(lift)*1.7) if side else j*knee*0.5,shade,mode=="sit")
	var shoulder := neck+Vector2(0,6)
	var far := shoulder+Vector2(3 if side else -9*width,0)
	var near := shoulder+Vector2(-2 if side else 9*width,0)
	var free := far+Vector2(stride*10+1,11-absf(stride)*3) if side else far+Vector2(-2,-stride*3+10)
	var hand := near+Vector2(-stride*10+1,11-absf(stride)*3) if side else near+Vector2(2,stride*3+10)
	var bend := -1.0 if side else 1.0
	if tool:
		hand = Motion.grip(mode,f,dir)
		if side and mode not in ["seed","harvest","sword"]:
			free = hand+Vector2(1,-3)
		elif not side:
			free = far+Vector2(-3-absf(lean)*0.17,11-dip)
		else:
			free.x -= reach*2.4
		bend = -3.0 if side else 3.0
	elif mode=="wave":
		hand = near+Vector2(9+swing*4,9-24*absf(swing))
	elif mode=="row":
		hand = near+Vector2(6+swing*6,6-swing*5)
		free = far+Vector2(7+swing*5,7+swing*3)
		bend = -2
	elif mode=="ski":
		hand += Vector2(-6 if side else 4,-6)
		free += Vector2(6 if side else -4,-5)
		for p in [hand, free]:
			_part(n,"outdoors",0,2,p,Vector2(3,22),38 if side else (-12 if p.x>0 else 12),Vector2(0.5,0.1))
	elif mode=="sit":
		hand = hip+Vector2(9 if side else 4,-3)
		free = hip+Vector2(12 if side else -4,-4)
		bend = -4.5 if side else 2.0
	elif mode=="sleep":
		hand += Vector2(8 if side else -4,-3)
		free += Vector2(6,-3)
	elif mode=="hurt":
		hand += Vector2(6,-10)*swing
		free += Vector2(-6,-10)*swing
	_arm(n,far,free,-2,shade if side else Color.WHITE)
	if back:
		_arm(n,near,hand,bend,Color.WHITE)
	var dress: bool = (look[2]=="kit" and look[3]==1) or (look[2]=="service" and look[3]==2)
	var coat := Vector2(17 if side else 20,20)
	if dress:
		coat = Vector2(20 if side else 25,23)
	if mode=="sit":
		coat.y -= swing*0.62
	coat.x *= width
	_part(n,look[2],look[3],view,neck-Vector2(0,1),coat,lean if side else twist,Vector2(0.5,0.0))
	var h := Vector2(34,29)
	if who in ["farmer","angler","station_master","goblin","skeleton","yeti"]:
		h.x = 38
	if who in ["blacksmith","lumberjack","city_grocer","farmer","yeti"] or (look[0]=="heroine_heads" and look[1]==4):
		h.y += 1
	var chin := neck+Vector2(-1 if side else 0,3)
	var tilt := lean*0.74 if side else twist*0.62
	if mode=="walk":
		tilt += 1.8*lift
		chin.y += lift*0.7
	if mode=="sleep":
		tilt = -6
	_part(n,look[0],3 if eyes and view==0 else view,look[1],chin,h,tilt,Vector2(0.5,1))
	if not back:
		_arm(n,near,hand,bend,Color.WHITE)
	if tool and not back:
		_gear(n,mode,f,dir,with_gear)
	elif mode=="row":
		_part(n,"outdoors",1,0,hand,Vector2(6,25),32+swing*33 if side else -20+swing*24,Vector2(0.5,0.25))

func _actor() -> void:
	var player := not CAST.has(who)
	var feet := 61 if look[0]=="pixel_heads" else 62
	if who in ["city_boy","skier_pink","skier_green"]:
		_stage(Vector2i(8*48,64))
		for i in 8:
			var moving := "walk" if who=="city_boy" else "ski"
			var node := _slot(Vector2(i*48+24,56),"right")
			node.scale *= 0.82
			_pose(node,"right",moving,i)
		await _save(output+who+"_stroll.png")
		return
	_stage(Vector2i(384,512))
	for r in 8:
		for i in (4 if r<4 else 8):
			_pose(_slot(Vector2(i*48+24,r*64+feet),DIR[r%4]),DIR[r%4],"idle" if r<4 else "walk",i)
	await _save(output+who+"_full_sheet.png")
	if who in ["boy","girl","station_master","painter","florist","grandma"] or look[0]=="pixel_heads":
		_stage(Vector2i(192,256))
		for r in 4:
			for i in 4:
				_pose(_slot(Vector2(i*48+24,r*64+feet),DIR[r]),DIR[r],"idle" if i==0 else "walk",maxi(i*2-2,0))
		await _save(output+who+"_sheet.png")
	_stage(Vector2i(128,128))
	var bust := _slot(Vector2(64,187),"down")
	bust.scale *= 3.15
	_pose(bust,"down","idle",0)
	var portrait := output+who+"_portrait.png"
	if output==BASE:
		if who.begins_with("city_"):
			portrait = "res://assets/sprites/city/"+who+"_portrait.png"
		elif who=="yeti":
			portrait = "res://assets/sprites/ski/ski_yeti_portrait.png"
	await _save(portrait)
	if player:
		_stage(Vector2i(96*8,88*3*ACTIONS.size()))
		for r in ACTIONS.size():
			for d in 3:
				var dir: String = Motion.DIRECTIONS[d]
				for i in 8:
					var n := _slot(Vector2(96*i+48,88*(r*3+d)+feet+12),dir)
					_pose(n,dir,ACTIONS[r],i,look[0]=="pixel_heads")
		await _save(output+who+"_actions.png")
		_stage(Vector2i(96*8,88*EXTRA.size()*4))
		for r in EXTRA.size():
			for d in 4:
				for i in 8:
					var n := _slot(Vector2(96*i+48,88*(r*4+d)+(74 if EXTRA[r]=="sit" else feet+12)),DIR[d])
					_pose(n,DIR[d],EXTRA[r],i)
		await _save(output+who+"_poses.png")
	elif look.size()>4:
		_stage(Vector2i(96*8,88*2))
		for i in 8:
			var dir := "down" if look[4]=="wave" else "right"
			_pose(_slot(Vector2(96*i+48,74),dir),dir,look[4],i)
			_pose(_slot(Vector2(96*i+48,162),"down"),"down","hurt",i)
		await _save(output+who+"_work.png")

func _bake() -> void:
	var args := OS.get_cmdline_user_args()
	if "--draft" in args:
		output = "res://.godot/map_review/rig/"
	for id in ["hero_heads","heroine_heads","pixel_heads","town","craft","frost"]:
		_load_parts(id,[0,256,512,768,1005 if id=="town" else 1022,1280],[0,256,512,768])
	for id in ["kit","service","trades","winter"]:
		_load_parts(id,[0,309,548,848,1041,1265],[0,350,657])
	_load_parts("props",[0,418,836],[0,418,839])
	_load_parts("outdoors",[0,512,1024],[0,550])
	# Bake the seat and its matching table at four pixels per world unit.
	_load_parts("dining",[0,400],[0])
	for i in 2:
		var size := Vector2i(54,80) if i==0 else Vector2i(128,80)
		_stage(size)
		_part(_slot(Vector2.ZERO,"down"),"dining",0,i,Vector2(size)*0.5,size)
		var folder := "res://assets/sprites/interior/" if output==BASE else output
		await _save(folder+["dining_chair.png","tea_table.png"][i])
	for i in ACTIONS.size():
		var sz := Vector2i(Motion.gear_size(ACTIONS[i]))
		_stage(sz)
		_part(_slot(Vector2.ZERO,"down"),"props",i/3,i%3,Vector2(sz)*0.5,sz)
		await _save(output+"gear/"+ACTIONS[i]+".png")
	for j in 3:
		for i in 6:
			who = ["boy","girl","sunnyside"][j]
			if j==2:
				who += "_"+HAIR[i]
			elif i!=4:
				who = "classic_"+who+"_"+HAIR[i]
			if not args.is_empty() and not who in args:
				continue
			look = [["hero_heads","heroine_heads","pixel_heads"][j],i,"kit",j]
			await _actor()
			print(who)
	for k in CAST:
		if not args.is_empty() and not k in args:
			continue
		who = k
		look = CAST[who]
		await _actor()
		print(who)
	print("Character rig complete")
	quit()

