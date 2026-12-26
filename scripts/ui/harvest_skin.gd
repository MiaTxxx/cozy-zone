extends RefCounted

const ICONS := preload("res://assets/ui/field_icons.png")
const INK := Color("502f24")
const PAPER := Color("fff1ce")
const PINE := Color("355d47")

static func icon(i:int) -> AtlasTexture:
	var tex := AtlasTexture.new()
	tex.atlas = ICONS
	var xs := [0,422,824,1254]
	var ys := [0,412,812,1254]
	var col := i%3
	var row := floori(i/3.0)
	tex.region = Rect2(xs[col],ys[row],xs[col+1]-xs[col],ys[row+1]-ys[row])
	tex.filter_clip = true
	return tex

static func place(node:Control,x:float,y:float,w:float,h:float) -> void:
	node.set_anchors_preset(Control.PRESET_TOP_LEFT)
	node.custom_minimum_size = Vector2.ZERO
	node.size = Vector2(w,h)
	node.position = Vector2(x,y)

static func stamp(parent:Control,i:int,x:float,y:float,d:float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = icon(i)
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(t)
	place(t,x,y,d,d)
	return t

static func box(color:Color,edge:Color,r:=9,b:=2,shade:=0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.border_color = edge
	s.set_border_width_all(b)
	s.set_corner_radius_all(r)
	s.corner_detail = 4
	s.shadow_size = shade
	s.shadow_offset = Vector2(0,shade*0.6)
	s.shadow_color = Color("3e201c55")
	return s

static func paper(node:Control, dark:=false, inset:=false) -> Panel:
	if node is NinePatchRect:
		node.texture = null
	var p := Panel.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_child(p)
	node.move_child(p,0)
	p.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := Color("533325f7") if dark else (Color("efd7a8") if inset else PAPER)
	p.add_theme_stylebox_override("panel",box(bg,Color("b88450") if inset else INK,7 if inset else 13,2 if inset else 3,0 if inset else 4))
	if not inset:
		var line := Panel.new()
		p.add_child(line)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		line.offset_left=5
		line.offset_top=5
		line.offset_bottom=-5
		line.offset_right=-5
		line.add_theme_stylebox_override("panel",box(Color.TRANSPARENT,Color("e3b474"),8,1))
	return p

static func button(btn:Button,accent:=false,fs:=17) -> void:
	btn.flat = false
	btn.add_theme_font_size_override("font_size",fs)
	btn.add_theme_constant_override("outline_size",0)
	btn.add_theme_constant_override("icon_max_width",24)
	btn.add_theme_constant_override("h_separation",6)
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	for mode in ["normal","hover","pressed","hover_pressed","disabled"]:
		var active: bool = mode in ["pressed","hover_pressed"] or accent
		var bg := PINE if active else Color("ffedbd")
		if mode=="hover":
			bg = Color("47795a") if accent else Color("ffda84")
		if mode=="disabled":
			bg = Color("dfcaaa")
		var style := box(bg,Color("693d24"),8,2)
		style.border_width_bottom = 4 if mode!="pressed" else 2
		style.content_margin_left=7
		style.content_margin_right=7
		btn.add_theme_stylebox_override(mode,style)
		var key: String = "font_color" if mode=="normal" else "font_"+mode+"_color"
		btn.add_theme_color_override(key,Color("886e50") if mode=="disabled" else (PAPER if active else INK))
	btn.add_theme_color_override("font_focus_color",PAPER if accent else INK)
	var focus := box(Color.TRANSPARENT,Color("edab36"),10,2)
	focus.set_expand_margin_all(2)
	btn.add_theme_stylebox_override("focus",focus)

static func font(label:Label,fs:int,color:=INK) -> void:
	label.add_theme_font_size_override("font_size",fs)
	label.add_theme_color_override("font_color",color)
	label.add_theme_constant_override("outline_size",0)
	label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

static func label(parent:Control,words:String,x:int,y:int,w:int,h:int,fs:int,color:=INK) -> Label:
	var l := Label.new()
	l.text = words
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	font(l,fs,color)
	place(l,x,y,w,h)
	return l

static func skin_modal(root:Node) -> void:
	for n in root.find_children("*","NinePatchRect",true,false):
		if n.name in ["Panel","CenterPanel","RibbonBanner","TitleBanner","StageCard","GridBoard","HotbarBoard","OutfitBoard","DetailBoard","SkillsBoard"]:
			paper(n,false,n.name not in ["Panel","CenterPanel"])
	for btn in root.find_children("*","Button",true,false):
		button(btn,btn.name in ["StartButton","MPConnectButton","EatButton","ConfirmButton"],clampi(btn.get_theme_font_size("font_size"),14,18))
	for l in root.find_children("*","Label",true,false):
		font(l,clampi(l.get_theme_font_size("font_size"),15,26))
	for input in root.find_children("*","LineEdit",true,false):
		input.add_theme_stylebox_override("normal",box(Color("fffae6"),Color("bb854b"),6))
		input.add_theme_stylebox_override("focus",box(Color("fffaf0"),PINE,6))
		input.add_theme_color_override("font_color",INK)
		input.add_theme_font_size_override("font_size",18)
static func slot(disc:NinePatchRect,selected:bool) -> void:
	var face := disc.get_node_or_null("Face") as Panel
	if face and face.get_meta("active",false)==selected:
		return
	if not face:
		disc.self_modulate.a = 0
		face = Panel.new()
		face.name = "Face"
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		disc.add_child(face)
		face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	face.set_meta("active",selected)
	face.add_theme_stylebox_override("panel",box(Color("fff3b9") if selected else Color("f4dba9"),Color("e99230") if selected else Color("a96d3d"),7,3 if selected else 2))
	if selected and face.is_inside_tree():
		face.pivot_offset = face.size*0.5
		face.scale = Vector2.ONE*0.89
		face.create_tween().tween_property(face,"scale",Vector2.ONE,0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

