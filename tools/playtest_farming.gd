extends SceneTree

# Run with -- 30, or -- 0 to continue until interrupted. Uses in-memory
# state only. Each cycle exercises one authored bed and the actual player.
var gs
var errors := 0
var round_no := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, what: String) -> void:
	if not ok:
		push_error("Farm loop %d: %s" % [round_no,what])
		errors += 1

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty() and (not args[0].is_valid_int() or int(args[0])<0):
		quit(2)
		return
	var limit := 30 if args.is_empty() else int(args[0])
	root.get_node("AudioManager").set("_server_audio_disabled", true)
	gs = root.get_node("GameState")
	var ids: Array = gs.FARM_CROPS.keys()
	while limit == 0 or round_no < limit:
		var crop: String = ids[round_no%ids.size()]
		var before := errors
		round_no += 1
		var scene := "cottage_yard" if crop in gs.FARM_PLOT_ORDER else "windmill_market"
		var season: String = gs.FARM_CROPS[crop].season
		gs.reset_new_game("田园巡检","boy" if round_no%2 else "girl",season,"sunny")
		gs.set_flag("intro_seen")
		gs.player_outfit_style = "sunnyside" if round_no%3==0 else "classic"
		gs.player_hair_style = gs.SUNNYSIDE_HAIRS[round_no%6]
		var map = load("res://scenes/world/"+scene+".tscn").instantiate()
		root.add_child(map)
		current_scene=map
		await physics_frame
		var player = map.get_node("YSortRoot/Player")
		var plot
		var plots := get_nodes_in_group("farm_plots")
		for candidate in plots:
			if candidate.crop_id==crop:
				plot=candidate
				break
		if not plot and not plots.is_empty():
			plot = plots[0]
		if not plot:
			push_error("No authored bed for "+crop)
			quit(1)
			return
		var key: String = plot.plot_id
		var seed_id := crop+"_seed"
		gs.add_item(seed_id,1)
		gs.set_active_seed(seed_id)
		var inventory: int = gs.get_item_count(crop)
		var seeds: int = gs.get_item_count(seed_id)
		player.global_position = plot.global_position+Vector2(0,16)
		player.facing_dir_name="up"
		player.facing=Vector2.UP
		await physics_frame
		plot.interact(player)
		check(gs.get_item_count(seed_id)==seeds-1,"seed cost")
		check(plot.crop_sprite.visible,"seedling hidden")
		check(not gs.advance_farm_day(),"dry plot grew")
		for stage in 5:
			var state: Dictionary = gs.get_farm_plot(key)
			check(state.get("stage",-1)==stage and not state.get("watered",true),"dry stage "+str(stage))
			plot.interact(player)
			check(gs.get_farm_plot(key).get("watered",false),"water "+str(stage))
			check(plot.soil_sprite.texture==plot.TEX_SOIL_WET,"wet soil")
			var energy: float = gs.energy
			plot.interact(player)
			check(is_equal_approx(energy,gs.energy),"duplicate energy cost")
			check(gs.advance_farm_day(),"watered bed failed to advance")
			await process_frame
			await process_frame
			check(plot.crop_sprite.texture.resource_path.ends_with("%s_%02d.png"%[crop,stage+1]),"growth art "+str(stage+1))
		check(plot.get_interaction_prompt().begins_with("收获"),"ripe prompt")
		plot.interact(player)
		check(gs.get_item_count(crop)==inventory+1,"missing produce")
		check(gs.get_item_count(seed_id)==seeds,"missing returned seed")
		plot.interact(player)
		check(gs.get_item_count(seed_id)==seeds,"immediate repeat consumed seed")
		if int(gs.FARM_CROPS[crop].get("regrow", 0)) > 0:
			check(gs.get_farm_plot(key).get("stage",0)==3, crop + " regrowth")
		else:
			check(gs.get_farm_plot(key).is_empty() and not plot.crop_sprite.visible,"bed did not clear")
		print("FARM %d %s %s %s %s +%d errors=%d" % [round_no,scene,crop,season,gs.player_outfit_style,gs.get_item_count(crop)-inventory,errors-before])
		current_scene=null
		map.queue_free()
		await process_frame
	print("Farm loops complete: %d, failures: %d" % [round_no,errors])
	quit(1 if errors else 0)

