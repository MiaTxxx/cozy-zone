extends RefCounted

const DIRECTIONS: Array[String] = ["down", "up", "left", "right"]


# A seated frame is 96x88. The underside of the thighs sits at y=63,
# six and a half world units above the player's floor anchor.
const SEATED_OFFSET := Vector2(0, -35)
const BED_OFFSET := Vector2(0, -31)


static func apply_rest_pose(sprite: AnimatedSprite2D, lying: bool) -> void:
	sprite.rotation = 0.0
	sprite.offset = BED_OFFSET if lying else SEATED_OFFSET
	sprite.scale = Vector2(0.38, 0.36) if lying else Vector2.ONE * 0.4


static func load_gender_frames(gender: String) -> SpriteFrames:
	var g := "girl" if gender == "girl" else "boy"
	var full_path := "res://assets/sprites/characters/%s_full_sheet.png" % g
	if ResourceLoader.exists(full_path):
		var full_tex := load(full_path) as Texture2D
		if full_tex != null:
			return build_full_player_frames(full_tex)
	var tex := load("res://assets/sprites/characters/%s_sheet.png" % g) as Texture2D
	return build_sprite_frames(tex)

static func player_key(gender: String, outfit_style: String, hair_style: String) -> String:
	var g := "girl" if gender=="girl" else "boy"
	if hair_style not in ["bowlhair","shorthair","mophair","spikeyhair","curlyhair","longhair"]:
		return g
	if outfit_style=="sunnyside":
		return "sunnyside_"+hair_style
	return g if hair_style=="curlyhair" else "classic_%s_%s" % [g,hair_style]


static func load_actor_frames(gender: String, outfit_style: String, hair_style: String) -> SpriteFrames:
	var frames := load_player_frames(gender,outfit_style,hair_style)
	var key := player_key(gender,outfit_style,hair_style)
	var poses := load("res://assets/sprites/characters/%s_poses.png" % key) as Texture2D
	var states := ["sit","sleep","row","ski"]
	for i in states.size():
		for d in DIRECTIONS.size():
			add_pose(frames,states[i]+"_"+DIRECTIONS[d],poses,i*4+d,[3.5,2.8,10.0,9.0][i],true)
	return frames


static func add_pose(frames: SpriteFrames, anim: String, tex: Texture2D, row: int, speed: float, loop: bool) -> void:
	frames.add_animation(anim)
	frames.set_animation_speed(anim,speed)
	frames.set_animation_loop(anim,loop)
	for col in 8:
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(col*96,row*88,96,88)
		frames.add_frame(anim,at)


static func load_worker_frames(id: String, work_name: String = "work") -> SpriteFrames:
	var frames := load_character_frames(id)
	frames.rename_animation("idle_down","idle")
	var work := load("res://assets/sprites/characters/%s_work.png" % id) as Texture2D
	add_pose(frames,work_name,work,0,8.0,false)
	add_pose(frames,"hurt",work,1,14.0,false)
	return frames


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
			frames.add_frame(idle_anim, idle_atlas, [3.7, 2.2, 3.6, 0.52][col])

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
