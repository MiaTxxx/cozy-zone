extends RefCounted

const VERSION := 2

# Plan all moves before rekeying anything. A crowded farm must remain intact.
static func recover_market(world: Node2D) -> bool:
	if world.scene_id != "windmill_market" or NetworkManager.is_multiplayer():
		return true
	var occupied := GameState._get_scene_plot_positions(world.scene_id).values()
	var changes: Array[Dictionary] = []
	for id in GameState.tilled_plots:
		var plot: Dictionary = GameState.tilled_plots[id]
		if plot.get("scene_id") == world.scene_id and _conflicts(Vector2(plot.x, plot.y)):
			changes.append({"id": id, "record": plot})
	for machine in GameState.placed_machines:
		if machine.get("scene_id") == world.scene_id:
			var pos := Vector2(machine.x, machine.y)
			occupied.append(pos)
			if _conflicts(pos):
				changes.append({"id": "", "record": machine})
	for change in changes:
		var origin := Vector2(change.record.x, change.record.y)
		var dest := _nearest(world, origin, occupied)
		if not dest.is_finite():
			push_warning("风车集市未找到安全空位，保留原有耕地和机器位置 %s" % origin)
			return false
		change.dest = dest
		occupied.append(dest)
	for change in changes:
		var old: String = change.id
		change.record.x = change.dest.x
		change.record.y = change.dest.y
		if old.is_empty():
			continue
		var id := GameState.make_free_plot_id(world.scene_id, change.dest)
		for records in [GameState.tilled_plots, GameState.farm_plots, GameState.plot_fertilizers]:
			if records.has(old):
				records[id] = records[old]
				records.erase(old)
		var idx := GameState.greenhouse_plots.find(old)
		if idx >= 0:
			GameState.greenhouse_plots[idx] = id
	return true


static func _conflicts(pos: Vector2) -> bool:
	return GameState.on_village_road("windmill_market", pos) or Rect2(766, 464, 68, 132).has_point(pos) or Rect2(963, 340, 90, 60).has_point(pos) or Rect2(1048, 542, 64, 48).has_point(pos)


static func _nearest(world: Node2D, origin: Vector2, occupied: Array) -> Vector2:
	var center := GameState.snap_farm_pos(origin)
	for ring in range(1, 13):
		for y in range(-ring, ring + 1):
			for x in range(-ring, ring + 1):
				if maxi(absi(x), absi(y)) != ring:
					continue
				var p := center + Vector2(x, y) * GameState.FARM_GRID_SIZE
				if _conflicts(p) or not world.can_till_world_pos(p).ok:
					continue
				var id := GameState.make_free_plot_id(world.scene_id, p)
				if GameState.tilled_plots.has(id) or GameState.farm_plots.has(id) or GameState.plot_fertilizers.has(id) or id in GameState.greenhouse_plots:
					continue
				if not occupied.any(func(other: Vector2) -> bool: return other.distance_to(p) < 24):
					return p
	return Vector2.INF
