extends SceneTree

# Render the two ImageGen sheets to the same cell grid. All pivots are at
# the trunk base, including asymmetric pines and the leaning cherry.
const ROOTS := [197,615,1044,201,603,1046,196,612,1021]
const ROWS := [[0,386],[413,797],[810,1238]]
const CELL := Vector2(288,216)

func _initialize():
	run.call_deferred()

func run():
	var view := SubViewport.new()
	view.size = Vector2i(CELL)*Vector2i(3,6)
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = """shader_type canvas_item;
	void fragment(){
		vec4 c=textureLod(TEXTURE,UV,0.65);
		COLOR=vec4(c.rgb,smoothstep(0.38,0.72,c.a));
	}"""
	for season in 2:
		var src = Image.load_from_file("res://tools/farm_art/grove"+("_winter" if season else "")+".png")
		assert(src.get_size()==Vector2i(1254,1254))
		src.generate_mipmaps()
		var sheet := ImageTexture.create_from_image(src)
		for i in 9:
			var row := int(i/3)
			var col := i%3
			var top: int = ROWS[row][0]
			var base: int = ROWS[row][1]
			if row == 2 and col != 1:
				base = 1225
			var left := col*418
			if row==2 and col==2:
				left=818
			var region := Rect2(left,top,418 if left!=818 else 436,base-top)
			if row==2 and col==1:
				region.size.x = 380
			var sprite := Sprite2D.new()
			sprite.material = mat
			sprite.texture = sheet
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			sprite.region_enabled = true
			sprite.region_rect = region
			sprite.centered = false
			sprite.offset = Vector2(left-ROOTS[i],top-base)
			sprite.position = Vector2(col+0.5,season*3+row+1)*CELL
			sprite.scale = Vector2.ONE*212/region.size.y
			view.add_child(sprite)
	await RenderingServer.frame_post_draw
	quit(view.get_texture().get_image().save_png("res://assets/sprites/props/grove_seasons.png"))

