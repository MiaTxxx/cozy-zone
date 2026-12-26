extends SceneTree

# Live UI Playtest & Visual Screenshot Capture for Hybrid Multiplayer Modals & Windmill Market Stalls.

const OUT_DIR := "tools/_playtest"


func _initialize() -> void:
	call_deferred("_run")


func _snap(filename: String) -> void:
	await process_frame
	await process_frame
	await process_frame
	var img := root.get_texture().get_image()
	var full_path := ProjectSettings.globalize_path("res://" + OUT_DIR + "/" + filename)
	DirAccess.make_dir_recursive_absolute(full_path.get_base_dir())
	img.save_png(full_path)
	print("[SNAP] saved %s (%dx%d)" % [filename, img.get_width(), img.get_height()])


func _run() -> void:
	var gs: Node = root.get_node("GameState")
	var nm: Node = root.get_node("NetworkManager")

	gs.reset_new_game("阿云", "boy")
	gs.local_player_uid = "uid_owner_0001"
	gs.local_friend_code = "CZ-7K4M-9P2Q"
	gs.coins = 360
	gs.inventory["pumpkin"] = 8
	gs.inventory["strawberry"] = 12
	gs.inventory["iron_ore"] = 6
	gs.local_claim_box = [
		{"entry_id": "cb_1", "source": "market_sale", "note": "离线寄售：南瓜 ×2（买家：小雨）", "coins": 36, "items": {}},
		{"entry_id": "cb_2", "source": "farm_split", "note": "好友小雨在你农场收获的份额与留种", "coins": 7, "items": {"pumpkin": 7, "pumpkin_seed": 10}},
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

	var packed := load("res://scenes/world/windmill_market.tscn") as PackedScene
	var world := packed.instantiate()
	root.add_child(world)
	await process_frame
	await process_frame
	var player := world.get_node_or_null("YSortRoot/Player") as Node2D
	if player != null:
		player.global_position = Vector2(856, 616)
	await _snap("mp_01_windmill_stalls.png")

	var social = (load("res://scripts/ui/social_hub_modal.gd") as GDScript).new()
	world.add_child(social)
	social.open_modal()
	await _snap("mp_02_social_hub.png")
	social.close()

	var fperm = (load("res://scripts/ui/farm_permissions_modal.gd") as GDScript).new()
	world.add_child(fperm)
	fperm.open_modal(nm.cached_farm_config)
	await _snap("mp_03_farm_perms.png")
	fperm.close()

	var chest = (load("res://scripts/ui/shared_chest_modal.gd") as GDScript).new()
	world.add_child(chest)
	chest.open_chest("uid_owner_0001", "uid_xiaoyu_0002", "小雨", {
		"ok": true,
		"items": [
			{"item_id": "pumpkin", "total": 10, "shared_harvest": 5, "owner_dep": 2, "friend_dep": 3},
			{"item_id": "strawberry", "total": 6, "shared_harvest": 4, "owner_dep": 2, "friend_dep": 0},
		],
	})
	await _snap("mp_04_shared_chest.png")
	chest.close()

	var mkt = (load("res://scripts/ui/market_board_modal.gd") as GDScript).new()
	world.add_child(mkt)
	mkt.open_market({
		"listings": [
			{"listing_id": "L1", "seller_uid": "uid_xiaoyu_0002", "seller_name": "小雨", "item_id": "pumpkin", "qty": 6, "unit_price": 18, "ref_price": 11, "stall_id": "stall_0"},
			{"listing_id": "L2", "seller_uid": "uid_aming_0003", "seller_name": "阿明", "item_id": "iron_ore", "qty": 10, "unit_price": 14, "ref_price": 9, "stall_id": "stall_2"},
			{"listing_id": "L3", "seller_uid": "uid_owner_0001", "seller_name": "阿云", "item_id": "strawberry", "qty": 4, "unit_price": 22, "ref_price": 15, "stall_id": "stall_1"},
		],
	})
	await _snap("mp_05_market_board.png")
	mkt.close()

	var ft = (load("res://scripts/ui/face_trade_modal.gd") as GDScript).new()
	world.add_child(ft)
	ft.open_trade({
		"trade_id": "T1",
		"uid_a": "uid_owner_0001", "name_a": "阿云", "coins_a": 0, "items_a": {"pumpkin": 3}, "confirmed_a": true,
		"uid_b": "uid_xiaoyu_0002", "name_b": "小雨", "coins_b": 54, "items_b": {"strawberry": 2}, "confirmed_b": false,
	})
	await _snap("mp_06_face_trade.png")
	ft.close()

	print("HYBRID UI PLAYTEST SCREENSHOTS COMPLETE!")
	quit(0)
