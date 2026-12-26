extends "res://tools/bake_character_sprites.gd"

const FARM_ART := "res://tools/farm_art/"
const SPRITES := "res://assets/sprites/"
const CROPS := {
	"garden":["carrot","cabbage","pumpkin","sunflower"],
	"roots":["beetroot","cauliflower","kale","parsnip"],
	"field":["potato","radish","wheat"]
}

# Bound the entire cluster, including paired sprouts. Stop the root filaments
# at the furrow, preserving the edible portion of each root vegetable.
func _plant_texture(im: Image, box: Rect2i, cut: int) -> Texture2D:
	var crop := im.get_region(box)
	var bits := BitMap.new()
	bits.create_from_image_alpha(crop,0.40)
	var bounds := Rect2i()
	for poly in bits.opaque_to_polygons(Rect2i(Vector2i.ZERO,box.size),0.8):
		var outline := Rect2(poly[0],Vector2.ZERO)
		for point in poly:
			outline = outline.expand(point)
		if outline.get_area()>200:
			bounds = bounds.merge(Rect2i(outline)) if bounds.has_area() else Rect2i(outline)
	assert(bounds.has_area())
	if cut>0:
		bounds.size.y = mini(bounds.size.y,cut-box.position.y-bounds.position.y)
	assert(bounds.has_area())
	var art := crop.get_region(bounds)
	art.fix_alpha_edges()
	art.generate_mipmaps()
	return ImageTexture.create_from_image(art)

func _place(texture: Texture2D, size: Vector2, base: Vector2) -> void:
	var sp := Sprite2D.new()
	sp.texture = texture
	sp.material = crisp
	sp.scale = size/texture.get_size()
	sp.position = base-Vector2(0,size.y/2)
	stage.add_child(sp)

func _bake() -> void:
	var soil := Image.load_from_file(ProjectSettings.globalize_path(FARM_ART+"soil.png"))
	var dim := soil.get_width()/2
	for i in 4:
		var tile := _plant_texture(soil,Rect2i((i%2)*dim,(i/2)*dim,dim,dim),0)
		_stage(Vector2i(64,48))
		_place(tile,Vector2(64,40),Vector2(32,44))
		await _save(SPRITES+"farm/"+["soil","soil_planted","soil_wet","soil_wet_alt"][i]+".png")
	for atlas in CROPS:
		var im := Image.load_from_file(ProjectSettings.globalize_path(FARM_ART+"crop_"+atlas+".png"))
		var xs := [0,250,500,762,1024,1278,1536]
		if atlas=="roots":
			xs = [0,245,487,728,986,1250,1536]
		var ys := [0,260,506,755,1024]
		for r in CROPS[atlas].size():
			var id: String = CROPS[atlas][r]
			for f in 6:
				var rect := Rect2i(xs[f],ys[r],xs[f+1]-xs[f],ys[r+1]-ys[r])
				var cut: int = [199,450,704,960][r]
				if f==0:
					cut = [204,464,715,960][r]
				elif f>=3 and id in ["carrot","radish","potato","parsnip","beetroot"]:
					cut = [233,472,725,994][r]
				var tex := _plant_texture(im,rect,cut)
				var size := tex.get_size()
				var height := float([12,18,28,38,47,56][f])
				if id in ["sunflower","wheat"] and f>=3:
					height *= 1.26
				size *= minf(height/size.y,float([21,27,38,45,52,58][f])/size.x)
				_stage(Vector2i(64,48 if f==0 else 76))
				_place(tex,size,Vector2(32,30 if f==0 else 76))
				var prefix := SPRITES+"crops/"+id
				await _save(prefix+"_%02d.png"%f)
				if f==0:
					var err := DirAccess.copy_absolute(ProjectSettings.globalize_path(prefix+"_00.png"),ProjectSettings.globalize_path(prefix+"_seed0.png"))
					assert(err==OK)
			print("Baked ",id)
	quit()

