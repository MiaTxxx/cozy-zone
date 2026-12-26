extends "res://tools/bake_character_sprites.gd"

func _bake() -> void:
	for id in ["mill_tower","produce_bin"]:
		var art := Image.load_from_file("res://tools/farm_art/"+id+".png")
		art.fix_alpha_edges()
		art.generate_mipmaps()
		var mill: bool = id=="mill_tower"
		_stage(Vector2i(192,192) if mill else Vector2i(60,32))
		var sprite := Sprite2D.new()
		sprite.centered = false
		sprite.texture = ImageTexture.create_from_image(art)
		sprite.scale = Vector2(stage.size)/Vector2(art.get_size())
		sprite.material = crisp
		stage.add_child(sprite)
		await _save("res://assets/sprites/props/"+id+".png")
	quit()
