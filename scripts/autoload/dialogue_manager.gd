extends Node

signal dialogue_started(story_id: String)
signal dialogue_finished(story_id: String)
signal bench_moment_triggered

const StoryData := preload("res://scripts/utils/story_data.gd")

const DIALOGUE_BOX_SCENE := "res://scenes/ui/dialogue_box.tscn"
const NPC_META := {
	"station_master": {
		"name": "老站长·周伯",
		"portrait": "res://assets/sprites/characters/station_master_portrait.png",
		"voice": "elder_m",
	},
	"painter": {
		"name": "画师·沈墨",
		"portrait": "res://assets/sprites/characters/painter_portrait.png",
		"voice": "boy",
	},
	"florist": {
		"name": "花匠·杏儿",
		"portrait": "res://assets/sprites/characters/florist_portrait.png",
		"voice": "girl",
	},
	"grandma": {
		"name": "茶点奶奶·梅婶",
		"portrait": "res://assets/sprites/characters/grandma_portrait.png",
		"voice": "elder_f",
	},
	"farmer": {
		"name": "农场姑娘·阿禾",
		"portrait": "res://assets/sprites/characters/farmer_portrait.png",
		"voice": "girl",
	},
	"blacksmith": {
		"name": "铁匠·阿锻",
		"portrait": "res://assets/sprites/characters/blacksmith_portrait.png",
		"voice": "boy",
	},
	"angler": {
		"name": "钓客·柳叔",
		"portrait": "res://assets/sprites/characters/angler_portrait.png",
		"voice": "elder_m",
	},
	"lumberjack": {
		"name": "樵夫·阿木",
		"portrait": "res://assets/sprites/characters/lumberjack_portrait.png",
		"voice": "boy",
	},
	"goblin": {
		"name": "蘑菇哥布林·咕噜",
		"portrait": "res://assets/sprites/characters/goblin_portrait.png",
		"voice": "boy",
	},
	"skeleton": {
		"name": "矿洞小骷髅·咔咔",
		"portrait": "res://assets/sprites/characters/skeleton_portrait.png",
		"voice": "boy",
	},
	"city_grocer": {
		"name": "杂货店长·小城",
		"portrait": "res://assets/sprites/city/city_grocer_portrait.png",
		"voice": "girl",
	},
	"city_courier": {
		"name": "快递员·阿速",
		"portrait": "res://assets/sprites/city/city_courier_portrait.png",
		"voice": "boy",
	},
	"yeti": {
		"name": "雪山雪怪·白团",
		"portrait": "res://assets/sprites/ski/ski_yeti_portrait.png",
		"voice": "elder_m",
	},
	"wenjing": {
		"name": "文静",
		"portrait": "res://assets/sprites/characters/wenjing_portrait.png",
		"voice": "girl",
	},
}

var is_active: bool = false
var _box: CanvasLayer = null
var _current_root_id: String = ""
var _current_story_id: String = ""
var _current_node: Dictionary = {}
var _page_index: int = 0
# The choices the box is actually showing. money/inventory can change while the
# box is open (multiplayer snapshots, machines), so selection must index this
# snapshot instead of re-filtering the node.
var _page_choices: Array = []
var _waiting_for_unpause: bool = false
var _last_choice_action_ok: bool = true


func _process(_delta: float) -> void:
	# The day summary pauses the tree; show the queued page once it closes.
	if not _waiting_for_unpause or get_tree().paused:
		return
	_waiting_for_unpause = false
	if is_active:
		_show_current_page()


func _ensure_box() -> CanvasLayer:
	if _box != null and is_instance_valid(_box):
		return _box
	var packed := load(DIALOGUE_BOX_SCENE) as PackedScene
	if packed == null:
		push_error("DialogueManager: failed to load " + DIALOGUE_BOX_SCENE)
		return null
	_box = packed.instantiate() as CanvasLayer
	add_child(_box)
	_box.hide_box()
	_box.advance_requested.connect(_on_box_advance_requested)
	_box.choice_selected.connect(_on_box_choice_selected)
	_box.cancel_requested.connect(force_close)
	return _box


func start_story(story_id: String) -> void:
	if is_active:
		return
	var box := _ensure_box()
	if box == null:
		return

	_current_root_id = story_id
	is_active = true
	AudioManager.play_sfx("dialogue_open")
	dialogue_started.emit(story_id)
	_load_node(story_id)


func show_monologue(text: String, speaker_name: String = "路牌") -> void:
	if is_active:
		return
	var box := _ensure_box()
	if box == null:
		return

	_current_root_id = "monologue"
	_current_story_id = "monologue"
	_current_node = {
		"pages": [
			{
				"speaker": speaker_name,
				"portrait": "",
				"text": text,
			}
		],
		"choices": [],
	}
	_page_index = 0
	is_active = true
	AudioManager.play_sfx("dialogue_open")
	dialogue_started.emit("monologue")
	_present_current_page()


func _load_node(story_id: String) -> void:
	_current_story_id = story_id
	_current_node = StoryData.get_story(story_id)
	_page_index = 0
	_page_choices.clear()
	if story_id == "bench_sunset_moment" or story_id == "bench_four_seasons_promise":
		bench_moment_triggered.emit()
	_present_current_page()


# A modal (day summary, pause menu) may own the screen: keep the box hidden and
# show the queued page once the tree unpauses instead of drawing over the modal.
func _present_current_page() -> void:
	if get_tree().paused:
		_waiting_for_unpause = true
		if _box != null and is_instance_valid(_box):
			_box.hide_box()
		return
	_show_current_page()


func _resolve_speaker_name(speaker_key: String) -> String:
	match speaker_key:
		"narrator":
			return "旁白"
		"player":
			return GameState.player_name
		"companion":
			return GameState.get_companion_name()
		_:
			if NPC_META.has(speaker_key):
				return str(NPC_META[speaker_key]["name"])
			return GameState.format_story_text(speaker_key)


func _resolve_voice_kind(speaker_key: String) -> String:
	if speaker_key == "player":
		return GameState.player_gender
	if speaker_key == "companion":
		return GameState.get_companion_gender()
	if NPC_META.has(speaker_key):
		return str(NPC_META[speaker_key]["voice"])
	return "narrator"


func _resolve_portrait_path(portrait_key: String) -> String:
	if portrait_key == "player":
		if GameState.player_outfit_style == "sunnyside":
			return "res://assets/sprites/characters/sunnyside_%s_portrait.png" % GameState.player_hair_style
		if GameState.player_hair_style != "curlyhair":
			var classic_p := "res://assets/sprites/characters/classic_%s_%s_portrait.png" % [
				GameState.player_gender, GameState.player_hair_style
			]
			if ResourceLoader.exists(classic_p):
				return classic_p
		return "res://assets/sprites/characters/%s_portrait.png" % GameState.player_gender
	if portrait_key == "companion":
		return "res://assets/sprites/characters/%s_portrait.png" % GameState.get_companion_gender()
	if NPC_META.has(portrait_key):
		return str(NPC_META[portrait_key]["portrait"])
	return ""

func _is_choice_affordable(ch: Dictionary) -> bool:
	if ch.has("spend_coins") and GameState.coins < int(ch["spend_coins"]):
		return false
	if ch.has("consume_item"):
		var req: Dictionary = ch["consume_item"]
		if GameState.get_item_count(str(req.get("id", ""))) < int(req.get("amount", 1)):
			return false
	if ch.has("consume_items"):
		for raw_req in (ch["consume_items"] as Array):
			if typeof(raw_req) == TYPE_DICTIONARY:
				var req := raw_req as Dictionary
				if GameState.get_item_count(str(req.get("id", ""))) < int(req.get("amount", 1)):
					return false
	if ch.has("requires_item") and typeof(ch["requires_item"]) == TYPE_DICTIONARY:
		var req_i: Dictionary = ch["requires_item"]
		if GameState.get_item_count(str(req_i.get("id", ""))) < int(req_i.get("amount", 1)):
			return false
	if ch.has("requires_items") and typeof(ch["requires_items"]) == TYPE_ARRAY:
		for raw_ri in (ch["requires_items"] as Array):
			if typeof(raw_ri) == TYPE_DICTIONARY:
				var ri := raw_ri as Dictionary
				if GameState.get_item_count(str(ri.get("id", ""))) < int(ri.get("amount", 1)):
					return false
	if ch.has("requires_flag"):
		var req_flag := str(ch["requires_flag"])
		if not req_flag.is_empty() and not bool(GameState.get_flag(req_flag, false)):
			return false
	if ch.has("requires_min_harvests"):
		if GameState.total_harvests < int(ch["requires_min_harvests"]):
			return false
	if bool(ch.get("requires_any_crop", false)):
		if GameState.find_first_unreserved_in_category("crop").is_empty():
			return false
	if ch.has("consume_any_from"):
		var cat := str(ch["consume_any_from"])
		if not cat.is_empty() and GameState.find_first_unreserved_in_category(cat).is_empty():
			return false
	if ch.has("requires_event_gate"):
		var gate_id := str(ch["requires_event_gate"])
		if not gate_id.is_empty():
			var cat := preload("res://scripts/utils/story_event_catalog.gd")
			var gate: Dictionary = cat.evaluate_event_gate(gate_id, GameState)
			if not bool(gate.get("ok", true)):
				return false
	return true


func _get_filtered_choices() -> Array:
	var raw: Array = _current_node.get("choices", [])
	var out: Array = []
	for entry in raw:
		if typeof(entry) == TYPE_DICTIONARY and _is_choice_affordable(entry as Dictionary):
			out.append(entry)
	return out


func _show_current_page() -> void:
	var pages: Array = _current_node.get("pages", [])
	if _page_index >= pages.size():
		_finish_node_or_show_choices()
		return

	var page: Dictionary = pages[_page_index]
	var speaker_key := str(page.get("speaker", "narrator"))
	var speaker_label := _resolve_speaker_name(speaker_key)
	var voice_kind := _resolve_voice_kind(speaker_key)
	var portrait_path := _resolve_portrait_path(str(page.get("portrait", "")))
	var formatted_text := GameState.format_story_text(str(page.get("text", "")))
	var is_last_page := (_page_index == pages.size() - 1)
	var choices := _get_filtered_choices()
	_page_choices = choices if (is_last_page and choices.size() > 0) else []

	var formatted_choices: Array[String] = []
	for ch in _page_choices:
		formatted_choices.append(GameState.format_story_text(str(ch.get("text", ""))))

	var is_seen := GameState.is_dialogue_seen(_current_story_id)
	if _box.has_method("set_seen_flag"):
		_box.call("set_seen_flag", is_seen)
	_box.display_page(speaker_label, portrait_path, formatted_text, formatted_choices, voice_kind)


func _on_box_advance_requested() -> void:
	var pages: Array = _current_node.get("pages", [])
	if _page_index < pages.size() - 1:
		_page_index += 1
		_show_current_page()
		return

	# Only advance when the box is not showing choices we already rendered.
	if not _page_choices.is_empty():
		return

	_apply_node_effects(_current_node)
	_close_dialogue()


func _on_box_choice_selected(index: int) -> void:
	if index < 0 or index >= _page_choices.size():
		return
	var choice: Dictionary = _page_choices[index]
	if not _is_choice_affordable(choice):
		# Costs changed after the buttons were drawn. Re-render the page so the
		# player sees the choice disappear instead of running the wrong branch.
		_show_current_page()
		return

	_apply_node_effects(_current_node)
	_page_choices.clear()
	_last_choice_action_ok = true
	apply_choice_effects(choice)
	if not _last_choice_action_ok:
		_close_dialogue()
		return
	var next_id := str(choice.get("next_id", ""))
	if not next_id.is_empty():
		_load_node(next_id)
	else:
		_close_dialogue()


func _finish_node_or_show_choices() -> void:
	_apply_node_effects(_current_node)
	_close_dialogue()


func _grant_gift_dict(gift: Dictionary, toast_prefix: String = "获得信物") -> void:
	var item_id := str(gift.get("id", ""))
	var amount := int(gift.get("amount", 1))
	if item_id.is_empty() or amount <= 0:
		return
	GameState.add_item(item_id, amount)
	AudioManager.play_sfx("pickup_flower", 1.02, 1.06)
	var item_label := str(GameState.ITEM_NAMES.get(item_id, item_id))
	GameState.toast_requested.emit("%s：%s (+%d)" % [toast_prefix, item_label, amount])


func _apply_effects_dict(d: Dictionary) -> void:
	if d.has("spend_coins"):
		GameState.spend_coins(int(d["spend_coins"]))
	if d.has("add_coins"):
		var c_amt := int(d["add_coins"])
		if c_amt != 0:
			GameState.add_coins(c_amt)
			if c_amt > 0:
				GameState.toast_requested.emit("获得金币 (+%d)" % c_amt)
	if d.has("consume_item"):
		var req: Dictionary = d["consume_item"]
		GameState.consume_item(str(req.get("id", "")), int(req.get("amount", 1)))
	if d.has("consume_items"):
		for raw_req in (d["consume_items"] as Array):
			if typeof(raw_req) == TYPE_DICTIONARY:
				var req := raw_req as Dictionary
				GameState.consume_item(str(req.get("id", "")), int(req.get("amount", 1)))
	if d.has("give_item") or d.has("give_items"):
		var ev_key := _current_root_id if not _current_root_id.is_empty() else _current_story_id
		var is_unique_story := (
			ev_key.contains("_heart_")
			or ev_key.begins_with("story_")
			or ev_key.begins_with("spring_")
			or ev_key.begins_with("summer_")
			or ev_key.begins_with("autumn_")
			or ev_key.begins_with("winter_")
			or ev_key.begins_with("arc_")
			or ev_key.begins_with("short_")
		)
		var already_rewarded := is_unique_story and bool(GameState.rewarded_events.get(ev_key, false))
		if not already_rewarded:
			if d.has("give_item"):
				_grant_gift_dict(d["give_item"] as Dictionary)
			if d.has("give_items"):
				for gift in (d["give_items"] as Array):
					if typeof(gift) == TYPE_DICTIONARY:
						_grant_gift_dict(gift as Dictionary, "获得")
			if is_unique_story:
				GameState.rewarded_events[ev_key] = true
	if bool(d.get("sell_surplus", false)):
		var sold := GameState.sell_surplus_produce()
		var units := int(sold.get("items_sold", 0))
		var earned := int(sold.get("coins_earned", 0))
		if units > 0:
			AudioManager.play_sfx("affection_up", 1.02, 1.08)
			GameState.toast_requested.emit("出货完成：售出 %d 件物产，入账 %d 金币！" % [units, earned])
		else:
			GameState.toast_requested.emit("背包里暂时没有多余的可售物产")
	if bool(d.get("ship_surplus", false)):
		GameState.ship_all_sellable()
	if d.has("set_appearance") and typeof(d["set_appearance"]) == TYPE_DICTIONARY:
		var ap := d["set_appearance"] as Dictionary
		GameState.set_player_appearance(str(ap.get("style", "sunnyside")), str(ap.get("hair", GameState.player_hair_style)))
	if d.has("add_npc_friendship") and typeof(d["add_npc_friendship"]) == TYPE_DICTIONARY:
		var friend_effect: Dictionary = d["add_npc_friendship"]
		GameState.add_npc_friendship(str(friend_effect.get("npc_id", "companion")), int(friend_effect.get("points", 0)))
	var delta := int(d.get("affection_delta", 0))
	if delta != 0:
		GameState.add_story_affection(_story_npc_id(d), delta)
	if d.has("give_tool"):
		GameState.unlock_tool(str(d["give_tool"]))
	if d.has("advance_story_event") and typeof(d["advance_story_event"]) == TYPE_DICTIONARY:
		var ev_eff := d["advance_story_event"] as Dictionary
		GameState.advance_story_event(
			str(ev_eff.get("id", "")),
			str(ev_eff.get("step", "active")),
			str(ev_eff.get("choice", "")),
			bool(ev_eff.get("completed", false)),
			bool(ev_eff.get("delivered", false))
		)
	if d.has("set_public_facility") and typeof(d["set_public_facility"]) == TYPE_DICTIONARY:
		var pf_eff := d["set_public_facility"] as Dictionary
		GameState.set_public_facility(str(pf_eff.get("key", "")), pf_eff.get("value", true))
	if d.has("set_public_facilities") and typeof(d["set_public_facilities"]) == TYPE_DICTIONARY:
		var pfs := d["set_public_facilities"] as Dictionary
		for pf_k in pfs.keys():
			GameState.set_public_facility(str(pf_k), pfs[pf_k])
	if d.has("consume_any_from"):
		var cat := str(d["consume_any_from"])
		if not cat.is_empty():
			var consumed := GameState.consume_first_unreserved_in_category(cat)
			if consumed.is_empty():
				_last_choice_action_ok = false
				GameState.toast_requested.emit("背包里没有符合要求且未保留的物品")
				return
			var cname := str(GameState.ITEM_NAMES.get(consumed, consumed))
			GameState.toast_requested.emit("已交付：%s ×1" % cname)
	if d.has("spring_bench_action"):
		var bench_res := GameState.complete_spring_bench(str(d["spring_bench_action"]))
		if not bool(bench_res.get("ok", false)):
			_last_choice_action_ok = false
			return
	if bool(d.get("wenjing_sit_together", false)):
		GameState.sit_beside_wenjing()
	if bool(d.get("open_wenjing_epilogue", false)) and DisplayServer.get_name() != "headless":
		var wm := preload("res://scripts/ui/wenjing_epilogue_modal.gd").new()
		get_tree().root.add_child(wm)
		wm.call("open_modal")
	if d.has("routine_action"):
		var vr := preload("res://scripts/utils/valley_routines_service.gd")
		var r_act := str(d["routine_action"])
		var r_res := {"ok": true}
		match r_act:
			"join_meal":
				r_res = vr.join_weekly_meal(GameState, false)
			"join_meal_donate":
				r_res = vr.join_weekly_meal(GameState, true)
			"tea_corner":
				r_res = vr.use_tea_corner(GameState)
			"seed_swap":
				r_res = vr.use_seed_swap(GameState)
			"duty_tidy":
				r_res = vr.complete_duty_shift(GameState, "tidy")
			"duty_tea":
				r_res = vr.complete_duty_shift(GameState, "tea")
			"order_deliver":
				r_res = vr.deliver_standing_order_item(GameState, false)
			"order_substitute":
				r_res = vr.deliver_standing_order_item(GameState, true)
			"order_settle":
				r_res = vr.settle_standing_order(GameState)
		if not bool(r_res.get("ok", false)):
			_last_choice_action_ok = false
			return
	if bool(d.get("claim_ahe_seeds", false)):
		GameState.claim_ahe_starter_seeds_once()
	var flags: Dictionary = d.get("set_flags", {})
	for k in flags.keys():
		GameState.set_flag(str(k), flags[k])
	if bool(d.get("start_sparring", false)):
		for actor in get_tree().get_nodes_in_group("sunnyside_actors"):
			if str(actor.get("actor_id")) == "skeleton" and actor.has_method("begin_sparring"):
				actor.call("begin_sparring")
				break
	if bool(d.get("start_ski_slalom", false)):
		for ctrl in get_tree().get_nodes_in_group("ski_slalom_controllers"):
			if ctrl.has_method("start_race"):
				ctrl.call("start_race")
				break
	if bool(d.get("open_carpenter", false)):
		call_deferred("_open_carpenter_deferred")
	if d.has("play_cutscene"):
		var cid := str(d["play_cutscene"])
		if not cid.is_empty() and DisplayServer.get_name() != "headless":
			call_deferred("_play_cutscene_deferred", cid)
	if bool(d.get("open_year_photo", false)) and DisplayServer.get_name() != "headless":
		call_deferred("_open_year_photo_deferred")
	if bool(d.get("sleep_next_day", false)):
		if NetworkManager.is_client():
			NetworkManager.request_sleep_ready(true)
			GameState.toast_requested.emit("已就寝，等待所有同伴都入睡…")
		else:
			GameState.sleep_to_next_day()
	if NetworkManager.is_client():
		NetworkManager.push_local_personal_snapshot()


func _story_npc_id(node: Dictionary = {}) -> String:
	const NPC_IDS := [
		"companion", "station_master", "painter", "florist", "grandma", "farmer",
		"blacksmith", "angler", "lumberjack", "goblin", "skeleton",
		"city_grocer", "city_courier", "yeti",
	]
	for raw_page in (node.get("pages", []) as Array):
		if typeof(raw_page) != TYPE_DICTIONARY:
			continue
		var speaker := str((raw_page as Dictionary).get("speaker", ""))
		if speaker in NPC_IDS:
			return speaker
	var sid := _current_root_id if not _current_root_id.is_empty() else _current_story_id
	for npc_id in NPC_IDS:
		if sid.contains(npc_id):
			return npc_id
	return "companion"


func _apply_node_effects(node: Dictionary) -> void:
	_apply_effects_dict(node)


func apply_choice_effects(choice: Dictionary) -> void:
	_apply_effects_dict(choice)


# Every exit (last page, choice pick, Esc, forced close) funnels through here so
# `dialogue_finished` fires exactly once per started dialogue and the box state
# is cleared even when two exits race in the same frame.
func _end_dialogue() -> void:
	if _box != null and is_instance_valid(_box):
		_box.hide_box()
	if not is_active:
		return
	if not _current_root_id.is_empty() and _current_root_id != "monologue":
		GameState.mark_dialogue_seen(_current_root_id)
	if not _current_story_id.is_empty() and _current_story_id != "monologue":
		GameState.mark_dialogue_seen(_current_story_id)
	is_active = false
	_waiting_for_unpause = false
	_page_choices.clear()
	var finished_id := _current_root_id
	_current_root_id = ""
	_current_story_id = ""
	_current_node = {}
	# Aborting is still "the dialogue is over": the HUD bottom bar, NPC markers
	# and the player's interact cooldown all listen for this.
	dialogue_finished.emit(finished_id)


func _close_dialogue() -> void:
	_end_dialogue()


func force_close() -> void:
	_end_dialogue()


func _open_carpenter_deferred() -> void:
	if DisplayServer.get_name() == "headless" or is_active or get_tree().paused or GameState.has_open_modal():
		return
	var root_scene := get_tree().current_scene
	if root_scene == null:
		root_scene = get_tree().root
	var cm := preload("res://scripts/ui/carpenter_modal.gd").new()
	root_scene.add_child(cm)
	cm.call("open_shop", "house")


func _play_cutscene_deferred(cutscene_id: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var ov := preload("res://scripts/ui/story_cutscene_overlay.gd").new()
	get_tree().root.add_child(ov)
	ov.call("play_cutscene", cutscene_id)


func _open_year_photo_deferred() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var pm := preload("res://scripts/ui/year_photo_modal.gd").new()
	get_tree().root.add_child(pm)
	pm.call("open_modal")
