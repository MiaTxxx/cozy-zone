extends "res://scripts/entities/trade_service.gd"

const Family := preload("res://scripts/utils/family_visits.gd")


func get_interaction_prompt() -> String:
	match action:
		"exit": return "回到樱桃树下"
		"album": return "翻开压花册" if GameState.current_scene_id == "xing_home" else "摸摸拼布被"
		"hearth": return "凑近炉边"
		"cardigan": return "看看床上的毛衣"
		"tea":
			if Family.together(GameState, GameState.current_scene_id):
				if GameState.is_story_event_completed("family_return"):
					return "坐下来喝晚茶"
				return "试试新茶方" if _ready_to_taste() else "听祖孙俩聊茶方"
	return "看看窗边的茶具"


func _ready_to_taste() -> bool:
	var record := GameState.get_story_event_state("family_tea")
	return not record.is_empty() and int(record.get("step", 0)) < GameState.get_absolute_day()


func interact(player: Node2D) -> void:
	if GameState.has_open_modal() or get_tree().paused or DialogueManager.is_active or SceneManager.is_transitioning:
		return
	if player.is_sitting or player.is_lying_in_bed:
		return
	match action:
		"exit":
			SceneManager.transition_to("windmill_market", "FromMei" if GameState.current_scene_id == "mei_home" else "FromXing")
		"tea":
			_tea()
		"album":
			if GameState.current_scene_id == "xing_home":
				var seed := GameState.get_story_event_state("shop_seedling")
				var line := "第一张标本是歪歪扭扭的小手印。底下有两行字。\n「杏儿，五岁。外婆说，伸开手也是朵花。」"
				if not seed.is_empty() and int(seed.step) < GameState.get_absolute_day():
					line += "\n最新一页画着两片向日葵嫩叶，旁边写着你的名字。"
				DialogueManager.show_monologue(line, "杏儿的压花册")
			else:
				DialogueManager.show_monologue("一块小方格上还留着半个口袋。里面藏着张字条。\n「外婆，我长高了，裙子给你盖腿。——杏儿」", "拼布被")
		"hearth":
			var taste := str(GameState.get_story_event_state("bakery_first_taste").get("choice", ""))
			var line := "炉边有高低两道刻痕。杏儿第一次够得着壶把时，梅婶把壶又挪高了一截。"
			if taste != "":
				line += "\n旁边给你留了烤脆的面包边。" if taste == "crust" else "\n旁边温着你喜欢的面包汤。"
			DialogueManager.show_monologue(line, "绿瓷炉")
		"cardigan":
			DialogueManager.show_monologue("一边袖口有点儿长，向里折了两折。\n「外婆每年都说，再长高一点儿就合身了。」", "杏儿的毛衣")


func _tea() -> void:
	if not Family.together(GameState, GameState.current_scene_id):
		DialogueManager.show_monologue(Family.invitation(GameState), "压在茶壶下的便条")
	elif GameState.is_story_event_completed("family_return"):
		var spoon: bool = GameState.get_story_event_state("family_return").get("choice") == "spoon"
		var line := "小勺今天又要借去对门了。" if spoon else "杯垫上绣了五片花瓣，杏儿那只多一片。"
		var seasons := {"spring": "杯沿沾了一点新蜜。", "summer": "茶放在井水里镇过，杯壁沁出水珠。", "autumn": "梅婶往你手里塞了颗刚剥好的栗子。", "winter": "杏儿替你把杯子烫过两遍。"}
		DialogueManager.show_monologue(line + "\n" + seasons[GameState.current_season], GameState.player_name + "的老位置")
	elif _ready_to_taste():
		DialogueManager.start_story("family_return")
	elif GameState.is_story_event_completed("family_tea"):
		DialogueManager.show_monologue("新方子已经记好了。改天晚上八点，找门前亮着两盏灯的那家试茶吧。", "茶桌")
	else:
		DialogueManager.start_story("family_tea")


func _draw() -> void:
	if action == "exit":
		draw_polyline(PackedVector2Array([Vector2(-5,-10), Vector2(0,-7), Vector2(5,-10)]), Color("ffda8b"), 2)
