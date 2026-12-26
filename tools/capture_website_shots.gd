extends SceneTree

# Capture fresh HD live screenshots of all 11 maps + 2 new feature modals
# + 5 updated hybrid multiplayer modals for the official website (docs/).

const OUT_DIR := "tools/_site_shots"


func _initialize() -> void:
	call_deferred("_run")


func _snap(filename: String, frames: int = 4) -> void:
	for _i in range(frames):
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var full_path := ProjectSettings.globalize_path("res://" + OUT_DIR + "/" + filename)
	DirAccess.make_dir_recursive_absolute(full_path.get_base_dir())
	var err := img.save_png(full_path)
	if err != OK:
		push_error("Failed saving %s (err=%d)" % [filename, err])
	else:
		print("[SHOT] %s (%dx%d)" % [filename, img.get_width(), img.get_height()])


func _prepare_world_state(gs: Node) -> void:
	gs.reset_new_game("阿云", "boy", "spring", "sunny", true)
	gs.set_flag("intro_seen")
	gs.set_flag("met_companion")
	gs.set_flag("act1_hall_unlocked")
	gs.set_clock(570) # 09:30 sunny morning
	gs.coins = 380
	gs.inventory["pumpkin"] = 6
	gs.inventory["strawberry"] = 8
	gs.inventory["carrot"] = 5
	gs.inventory["parsnip"] = 4
	gs.inventory["wildflower"] = 3
	gs.inventory["iron_ore"] = 6
	gs.inventory["wood"] = 18
	gs.inventory["honey_pastry"] = 3
	gs.unlock_tool("rod")
	gs.unlock_tool("sword")


func _plant_yard_showcase(gs: Node) -> void:
	var idx := 0
	for k in gs.farm_plots.keys():
		var p: Dictionary = gs.farm_plots[k]
		if idx == 0:
			p["crop"] = "carrot"
			p["stage"] = 4
			p["watered"] = true
		elif idx == 1:
			p["crop"] = "parsnip"
			p["stage"] = 3
			p["watered"] = true
		elif idx == 2:
			p["crop"] = "strawberry"
			p["stage"] = 2
			p["watered"] = true
		elif idx == 3:
			p["crop"] = "cabbage"
			p["stage"] = 1
			p["watered"] = true
		gs.farm_plots[k] = p
		idx += 1


func _load_world(scene_path: String, player_pos: Vector2 = Vector2.INF) -> Node:
	var packed := load(scene_path) as PackedScene
	var world := packed.instantiate()
	root.add_child(world)
	await process_frame
	await process_frame
	var player := world.get_node_or_null("YSortRoot/Player") as Node2D
	if player != null and player_pos != Vector2.INF:
		player.global_position = player_pos
	# Wait a moment for camera smoothing & minimap layout
	var cam := world.get_node_or_null("YSortRoot/Player/Camera2D") as Camera2D
	if cam != null:
		cam.reset_smoothing()
	# Suppress any stray auto-opened onboarding hint / toast banner
	var hud := world.get_node_or_null("HUD")
	if hud != null:
		var prompt := hud.get_node_or_null("PromptPill") as CanvasItem
		if prompt != null:
			prompt.visible = false
		var toast := hud.get_node_or_null("ToastLabel") as CanvasItem
		if toast != null:
			toast.visible = false
	await process_frame
	await process_frame
	return world


func _close_world(world: Node) -> void:
	if world != null and is_instance_valid(world):
		world.queue_free()
	await process_frame
	await process_frame


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("capture_website_shots requires a rendering driver!")
		quit(1)
		return
	root.get_node("AudioManager").set("_server_audio_disabled", true)
	var gs: Node = root.get_node("GameState")
	var nm: Node = root.get_node("NetworkManager")

	# Also run only the 2 re-framed shots fast? Keeping full run guarantees consistency.
	# Ensuredeterministic clean stream valley player framing
	var win := root as Window
	if win != null:
		win.size = Vector2i(1280, 720)

	# 1. All 11 world maps (with scenic camera coordinates!)
	var shots := [
		{"file": "world_cottage_yard.png", "scene": "res://scenes/world/cottage_yard.tscn", "season": "spring", "clock": 570, "pos": Vector2(820, 560), "yard": true, "zoom": 2.5},
		{"file": "world_cottage_interior.png", "scene": "res://scenes/world/cottage_interior.tscn", "season": "spring", "clock": 580, "pos": Vector2(384, 210), "zoom": 2.4},
		{"file": "world_mine.png", "scene": "res://scenes/world/mine.tscn", "season": "spring", "clock": 620, "pos": Vector2.INF, "zoom": 2.6},
		{"file": "world_mirror_lake.png", "scene": "res://scenes/world/mirror_lake.tscn", "season": "summer", "clock": 660, "pos": Vector2.INF, "zoom": 3.0},
		{"file": "world_station_path.png", "scene": "res://scenes/world/station_path.tscn", "season": "spring", "clock": 560, "pos": Vector2.INF, "zoom": 3.0},
		{"file": "world_whispering_woods.png", "scene": "res://scenes/world/whispering_woods.tscn", "season": "spring", "clock": 600, "pos": Vector2.INF, "zoom": 3.0},
		{"file": "world_stream_valley.png", "scene": "res://scenes/world/stream_valley.tscn", "season": "spring", "clock": 600, "pos": Vector2.INF, "zoom": 3.0},
		{"file": "world_starlight_hill.png", "scene": "res://scenes/world/starlight_hill.tscn", "season": "autumn", "clock": 1080, "pos": Vector2.INF, "zoom": 3.0},
		{"file": "world_tiny_city.png", "scene": "res://scenes/world/tiny_city.tscn", "season": "spring", "clock": 630, "pos": Vector2.INF, "zoom": 3.0},
		{"file": "world_tiny_ski.png", "scene": "res://scenes/world/tiny_ski.tscn", "season": "winter", "clock": 660, "pos": Vector2.INF, "zoom": 3.0},
		{"file": "mp_windmill_stalls.png", "scene": "res://scenes/world/windmill_market.tscn", "season": "spring", "clock": 610, "pos": Vector2(856, 520), "zoom": 2.7},
	]

	for s in shots:
		_prepare_world_state(gs)
		gs.set_season(str(s["season"]))
		gs.set_clock(int(s["clock"]))
		if bool(s.get("yard", false)):
			_plant_yard_showcase(gs)
		var w := await _load_world(str(s["scene"]), s["pos"])
		var cam := w.get_node_or_null("YSortRoot/Player/Camera2D") as Camera2D
		if cam != null:
			var z := float(s.get("zoom", 3.0))
			cam.zoom = Vector2(z, z)
			cam.reset_smoothing()
		if str(s["file"]) == "world_cottage_yard.png":
			var player_node := w.get_node_or_null("YSortRoot/Player") as Node2D
			var house_node := w.get_node_or_null("YSortRoot/YardMailbox") as Node2D
			if player_node != null and house_node != null:
				player_node.global_position = house_node.global_position + Vector2(-40, 26)
				if cam != null:
					cam.reset_smoothing()
		if str(s["file"]) == "world_cottage_interior.png":
			# Hide old mismatched stretched RugCrimson overlays so Nano Banana wood floor & woven rugs shine
			for ch in w.get_children():
				if ch.name.begins_with("RugCrimson") and ch is CanvasItem:
					ch.visible = false
			if cam != null:
				cam.position = Vector2(0, -10)
				cam.reset_smoothing()
		await _snap(str(s["file"]), 6)
		await _close_world(w)

	# 2. Two new feature showcase modals (Mailbox & Shipping Bin) on top of Cottage Yard
	_prepare_world_state(gs)
	_plant_yard_showcase(gs)
	# Deliver Day 1-3 letters so mailbox list looks lush and lived-in
	gs.advance_day(1, false)
	gs.advance_day(1, false)
	gs.set_clock(560)
	var yard := await _load_world("res://scenes/world/cottage_yard.tscn", Vector2.INF)

	var mailbox_cls := load("res://scripts/ui/mailbox_modal.gd") as GDScript
	var mailbox := mailbox_cls.new() as Node
	yard.add_child(mailbox)
	mailbox.call("open_mailbox")
	await _snap("feat_mailbox.png", 5)
	mailbox.call("_close")
	await process_frame

	var ship_cls := load("res://scripts/ui/shipping_bin_modal.gd") as GDScript
	var ship := ship_cls.new() as Node
	yard.add_child(ship)
	ship.call("open_bin")
	await _snap("feat_shipping_bin.png", 5)
	ship.call("_close")
	await _close_world(yard)

	# 3. 5 updated Hybrid Multiplayer UI screenshots (with updated 48G pumpkin ref price)
	_prepare_world_state(gs)
	gs.local_player_uid = "uid_owner_0001"
	gs.local_friend_code = "CZ-7K4M-9P2Q"
	gs.local_claim_box = [
		{"entry_id": "cb_1", "source": "market_sale", "note": "离线寄售：南瓜 ×2（买家：小雨）", "coins": 130, "items": {}},
		{"entry_id": "cb_2", "source": "farm_split", "note": "好友小雨在你农场收获的份额与留种", "coins": 28, "items": {"pumpkin": 7, "pumpkin_seed": 10}},
	]
	nm.cached_social_snapshot = {
		"my_code": "CZ-7K4M-9P2Q",
		"friends": [
			{"player_uid": "uid_xiaoyu_0002", "display_name": "小雨", "friend_code": "CZ-3N8R-5T6W", "gender": "girl", "outfit_style": "sunnyside", "hair_style": "longhair", "online": true},
			{"player_uid": "uid_aming_0003", "display_name": "阿明", "friend_code": "CZ-9B2D-4F7H", "gender": "boy", "outfit_style": "classic", "hair_style": "curlyhair", "online": false},
		],
		"incoming_requests": [
			{"player_uid": "uid_new_0004", "display_name": "星河旅人", "friend_code": "CZ-2C5G-8J3K", "gender": "boy", "outfit_style": "classic", "hair_style": "curlyhair", "online": true},
		],
	}
	nm.cached_farm_config = {
		"owner_uid": "uid_owner_0001",
		"owner_name": "阿云",
		"is_owner": true,
		"access": {"mode": "apply", "permanent_passes": ["uid_xiaoyu_0002"]},
		"friend_perms": {
			"uid_xiaoyu_0002": {"can_visit": true, "can_water": true, "can_plant": true, "can_harvest": true, "can_decorate": false, "allow_offline": true},
			"uid_aming_0003": {"can_visit": true, "can_water": true, "can_plant": false, "can_harvest": false, "can_decorate": false, "allow_offline": false},
		},
		"harvest_rules": {
			"uid_xiaoyu_0002": {"mode": "shared", "visitor_pct": 0},
			"uid_aming_0003": {"mode": "split", "visitor_pct": 30},
		},
	}

	var mkt_world := await _load_world("res://scenes/world/windmill_market.tscn", Vector2(856, 616))

	var social := (load("res://scripts/ui/social_hub_modal.gd") as GDScript).new() as Node
	mkt_world.add_child(social)
	social.call("open_modal")
	await _snap("mp_social_hub.png", 5)
	social.call("close")
	await process_frame

	var fperm := (load("res://scripts/ui/farm_permissions_modal.gd") as GDScript).new() as Node
	mkt_world.add_child(fperm)
	fperm.call("open_modal", nm.cached_farm_config)
	await _snap("mp_farm_perms.png", 5)
	fperm.call("close")
	await process_frame

	var chest := (load("res://scripts/ui/shared_chest_modal.gd") as GDScript).new() as Node
	mkt_world.add_child(chest)
	chest.call("open_chest", "uid_owner_0001", "uid_xiaoyu_0002", "小雨", {
		"ok": true,
		"items": [
			{"item_id": "pumpkin", "total": 10, "shared_harvest": 5, "owner_dep": 2, "friend_dep": 3},
			{"item_id": "strawberry", "total": 6, "shared_harvest": 4, "owner_dep": 2, "friend_dep": 0},
		],
	})
	await _snap("mp_shared_chest.png", 5)
	chest.call("close")
	await process_frame

	var mkt := (load("res://scripts/ui/market_board_modal.gd") as GDScript).new() as Node
	mkt_world.add_child(mkt)
	mkt.call("open_market", {
		"listings": [
			{"listing_id": "L1", "seller_uid": "uid_xiaoyu_0002", "seller_name": "小雨", "item_id": "pumpkin", "qty": 6, "unit_price": 65, "ref_price": 48, "stall_id": "stall_0"},
			{"listing_id": "L2", "seller_uid": "uid_aming_0003", "seller_name": "阿明", "item_id": "iron_ore", "qty": 10, "unit_price": 18, "ref_price": 12, "stall_id": "stall_2"},
			{"listing_id": "L3", "seller_uid": "uid_owner_0001", "seller_name": "阿云", "item_id": "strawberry", "qty": 4, "unit_price": 42, "ref_price": 30, "stall_id": "stall_1"},
		],
	})
	await _snap("mp_market_board.png", 5)
	mkt.call("close")
	await process_frame

	var ft := (load("res://scripts/ui/face_trade_modal.gd") as GDScript).new() as Node
	mkt_world.add_child(ft)
	ft.call("open_trade", {
		"trade_id": "T1",
		"uid_a": "uid_owner_0001", "name_a": "阿云", "coins_a": 0, "items_a": {"pumpkin": 3}, "confirmed_a": true,
		"uid_b": "uid_xiaoyu_0002", "name_b": "小雨", "coins_b": 195, "items_b": {"strawberry": 2}, "confirmed_b": false,
	})
	await _snap("mp_face_trade.png", 5)
	ft.call("close")
	await _close_world(mkt_world)

	print("WEBSITE SCREENSHOTS COMPLETE!")
	quit(0)
