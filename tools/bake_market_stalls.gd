extends "res://tools/bake_character_sprites.gd"

func _bake() -> void:
	var source := Image.load_from_file("res://tools/farm_art/stalls.png")
	var cells := [Rect2i(51,21,604,535),Rect2i(720,16,633,540),
		Rect2i(51,570,604,533),Rect2i(717,572,643,536)]
	var names := ["seed_shop","festival_stall","bakery","fish_market"]
	for i in cells.size():
		var part := source.get_region(cells[i])
		part.fix_alpha_edges()
		part.generate_mipmaps()
		_stage(Vector2i(96,84))
		var sprite := Sprite2D.new()
		sprite.texture=ImageTexture.create_from_image(part)
		sprite.position=Vector2(48,42)
		sprite.scale=Vector2(96,84)/Vector2(part.get_size())
		sprite.material=crisp
		stage.add_child(sprite)
		await _save("res://assets/sprites/props/"+names[i]+".png")
	quit()
