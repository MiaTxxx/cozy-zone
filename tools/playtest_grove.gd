extends SceneTree

var errors := 0

func _initialize():
	run.call_deferred()

func check(ok: bool, context: String):
	if not ok:
		errors += 1
		push_error(context)

func run():
	var gs = root.get_node("GameState")
	root.get_node("AudioManager").set("_server_audio_disabled", true)
	gs.reset_new_game("林间巡检", "girl", "spring", "sunny")
	gs.set_flag("intro_seen")
	var total := 0
	var styles := {}
	for id in ["cottage_yard","mirror_lake","station_path","windmill_market","stream_valley","starlight_hill","whispering_woods"]:
		gs.set_season("spring", false)
		gs.set_clock(600)
		var map = load("res://scenes/world/"+id+".tscn").instantiate()
		root.add_child(map)
		current_scene = map
		await physics_frame
		var trees := {}
		for tree in map.get_node("YSortRoot").get_children():
			if tree.get("kind") == "tree":
				trees[tree] = tree.global_position
				styles[tree.canopy_style] = true
		total += trees.size()
		for season in ["summer","autumn","winter","spring"]:
			gs.set_season(season, false)
			await process_frame
			for tree in trees:
				var sprite = tree.main_sprite
				var anim = "winter" if season=="winter" else "default"
				var label = id+" "+str(tree.name)+" "+season
				check(sprite.animation == anim, label+" animation")
				for i in sprite.sprite_frames.get_frame_count(anim):
					var tex = sprite.sprite_frames.get_frame_texture(anim,i)
					check(Rect2(Vector2.ZERO,tex.atlas.get_size()).encloses(tex.region), label+" atlas")
					check(is_equal_approx(tex.get_height()*sprite.scale.y,tree.canopy_height), label+" height")
					check(sprite.to_global(sprite.offset+Vector2(0,tex.get_height()*0.5)).distance_to(trees[tree])<0.1,label+" root")
		if id=="whispering_woods":
			var npc = map.get_node("YSortRoot/LumberjackNPC")
			root.get_node("DialogueManager").force_close()
			for hour in [14,19]:
				gs.set_clock(hour*60)
				var target = npc.get_schedule_target()
				for frame in 270:
					await physics_frame
					if npc.position.distance_to(target)<0.5:
						break
				print("Lumberjack ",hour," target=",target," reached=",npc.position)
				check(npc.position.distance_to(target)<0.5,"Lumberjack route "+str(hour))
		current_scene = null
		map.queue_free()
		await process_frame
	print("GROVE trees=", total, " styles=",styles.size()," failures=", errors)
	quit(1 if errors else 0)
