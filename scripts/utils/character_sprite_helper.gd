extends RefCounted

const DIRECTIONS: Array[String] = ["down", "up", "left", "right"]


static func load_gender_frames(gender: String) -> SpriteFrames:
	var g := "girl" if gender == "girl" else "boy"
	var full_path := "res://assets/sprites/characters/%s_full_sheet.png" % g
	if ResourceLoader.exists(full_path):
		var full_tex := load(full_path) as Texture2D
		if full_tex != null:
			return build_full_player_frames(full_tex)
	var tex := load("res://assets/sprites/characters/%s_sheet.png" % g) as Texture2D
	return build_sprite_frames(tex)

static func load_player_frames(gender: String, outfit_style: String, hair_style: String) -> SpriteFrames:
	var valid_hair := hair_style in [
		"bowlhair", "shorthair", "mophair", "spikeyhair", "curlyhair", "longhair"
	]
	if outfit_style == "sunnyside" and valid_hair:
		var full_path := "res://assets/sprites/characters/sunnyside_%s_full_sheet.png" % hair_style
		if ResourceLoader.exists(full_path):
			var full_tex := load(full_path) as Texture2D
			if full_tex != null:
				return build_full_player_frames(full_tex)
		var sun_path := "res://assets/sprites/characters/sunnyside_%s_sheet.png" % hair_style
		if ResourceLoader.exists(sun_path):
			var sun_tex := load(sun_path) as Texture2D
			if sun_tex != null:
				return build_sprite_frames(sun_tex)
	if outfit_style != "sunnyside" and valid_hair and hair_style != "curlyhair":
		var g := "girl" if gender == "girl" else "boy"
		var classic_path := "res://assets/sprites/characters/classic_%s_%s_full_sheet.png" % [g, hair_style]
		if ResourceLoader.exists(classic_path):
			var classic_tex := load(classic_path) as Texture2D
			if classic_tex != null:
				return build_full_player_frames(classic_tex)
	return load_gender_frames(gender)
static func load_character_frames(char_id: String) -> SpriteFrames:
	var full_path := "res://assets/sprites/characters/%s_full_sheet.png" % char_id
	if ResourceLoader.exists(full_path):
		var full_tex := load(full_path) as Texture2D
		if full_tex != null:
			return build_full_player_frames(full_tex)
	var path := "res://assets/sprites/characters/%s_sheet.png" % char_id
	if ResourceLoader.exists(path):
		var tex := load(path) as Texture2D
		if tex != null:
			return build_sprite_frames(tex)
	push_warning("CharacterSpriteHelper: missing sheet for '%s', falling back to 'boy'" % char_id)
	return load_gender_frames("boy")

static func build_sprite_frames(sheet: Texture2D) -> SpriteFrames:
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")

	if sheet == null:
		return frames

	var frame_w := maxi(1, int(sheet.get_width() / 4))
	var frame_h := maxi(1, int(sheet.get_height() / 4))

	for row in range(DIRECTIONS.size()):
		var dir_name := DIRECTIONS[row]

		var idle_anim := "idle_" + dir_name
		frames.add_animation(idle_anim)
		frames.set_animation_speed(idle_anim, 1.0)
		frames.set_animation_loop(idle_anim, false)
		var idle_atlas := AtlasTexture.new()
		idle_atlas.atlas = sheet
		idle_atlas.region = Rect2(0, row * frame_h, frame_w, frame_h)
		frames.add_frame(idle_anim, idle_atlas)

		var walk_anim := "walk_" + dir_name
		frames.add_animation(walk_anim)
		frames.set_animation_speed(walk_anim, 8.5)
		frames.set_animation_loop(walk_anim, true)
		# Legacy 4x4 sheets pack the standing pose in column 0 and the stride in
		# columns 1..3 (every other frame of the 8-frame walk row on the matching
		# full sheet). Walk used to start at column 0, so every loop replayed the
		# idle pose for one frame - the sprite froze for ~0.12 s each cycle.
		for col in range(1, 4):
			var walk_atlas := AtlasTexture.new()
			walk_atlas.atlas = sheet
			walk_atlas.region = Rect2(col * frame_w, row * frame_h, frame_w, frame_h)
			frames.add_frame(walk_anim, walk_atlas)

	return frames


static func build_full_player_frames(sheet: Texture2D) -> SpriteFrames:
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	if sheet == null:
		return frames

	var frame_w := maxi(1, int(sheet.get_width() / 8))
	var frame_h := maxi(1, int(sheet.get_height() / 8))

	for row in range(DIRECTIONS.size()):
		var dir_name := DIRECTIONS[row]
		var idle_anim := "idle_" + dir_name
		frames.add_animation(idle_anim)
		frames.set_animation_speed(idle_anim, 4.5)
		frames.set_animation_loop(idle_anim, true)
		for col in range(4):
			var idle_atlas := AtlasTexture.new()
			idle_atlas.atlas = sheet
			idle_atlas.region = Rect2(col * frame_w, row * frame_h, frame_w, frame_h)
			frames.add_frame(idle_anim, idle_atlas)

		var walk_anim := "walk_" + dir_name
		frames.add_animation(walk_anim)
		frames.set_animation_speed(walk_anim, 11.5)
		frames.set_animation_loop(walk_anim, true)
		for col in range(8):
			var walk_atlas := AtlasTexture.new()
			walk_atlas.atlas = sheet
			walk_atlas.region = Rect2(col * frame_w, (row + 4) * frame_h, frame_w, frame_h)
			frames.add_frame(walk_anim, walk_atlas)

	return frames
