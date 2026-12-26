extends SceneTree

const FONT := preload("res://assets/fonts/LXGWWenKaiLite-Medium.ttf")
const OUT := "res://tools/_preview/farm/"
var view: SubViewport

func _initialize():
	run.call_deferred()

func label_at(x,y,title):
	var label := Label.new()
	label.position = Vector2(x,y)
	label.text = title
	label.add_theme_font_override("font",FONT)
	label.add_theme_font_size_override("font_size",21)
	label.add_theme_color_override("font_color",Color("314834"))
	view.add_child(label)

func run():
	var plot_scene = load("res://scenes/entities/farm_plot.tscn")
	var gs = root.get_node("GameState")
	gs.reset_new_game("田园","girl","spring","sunny")
	gs.set_flag("intro_seen")
	gs.set_clock(580)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	view=SubViewport.new()
	view.size=Vector2i(854,1210)
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var bg=ColorRect.new()
	bg.size=view.size
	bg.color=Color("f8f2dd")
	view.add_child(bg)
	for i in 6:
		label_at(149+i*118,12,["播种","幼苗","生长","发育","将熟","收获"][i])
	var row=0
	for crop in gs.FARM_CROPS:
		label_at(15,98+row*103,gs.FARM_CROPS[crop].name)
		for stage in 6:
			var plot=plot_scene.instantiate()
			plot.plot_id="preview_%s%d"%[crop,stage]
			plot.crop_id=crop
			gs.farm_plots[plot.plot_id]={"crop":crop,"stage":stage,"watered":stage%2==1}
			plot.scale=Vector2.ONE*3
			plot.position=Vector2(172+118*stage,110+row*103)
			view.add_child(plot)
		row+=1
	await create_timer(0.55).timeout
	await RenderingServer.frame_post_draw
	view.get_texture().get_image().save_png(OUT+"growth.png")
	view.queue_free()
	await process_frame
	for scene in ["cottage_yard","windmill_market"]:
		var room=load("res://scenes/world/"+scene+".tscn").instantiate()
		root.add_child(room)
		current_scene=room
		await physics_frame
		var center=Vector2.ZERO
		var plots=get_nodes_in_group("farm_plots")
		for plot in plots:
			gs.farm_plots[plot.plot_id]={"crop":plot.crop_id,"stage":5,"watered":false}
			center+=plot.position
		gs.farm_changed.emit()
		var p=room.get_node("YSortRoot/Player")
		p.position=center/plots.size()+Vector2(0,45)
		p.camera.reset_smoothing()
		room._hud.hide()
		await create_timer(0.6).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OUT+scene+".png")
		current_scene=null
		room.queue_free()
		await process_frame
	quit()

