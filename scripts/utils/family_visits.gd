extends RefCounted

const Routines := preload("res://scripts/utils/valley_routines_service.gd")
const HOMES := {"grandma": "mei_home", "florist": "xing_home"}
const HOSTS := {"mei_home": "grandma", "xing_home": "florist"}
const TITLES := {"mei_home": "梅婶的红瓦屋", "xing_home": "杏儿的花窗屋"}


static func supper_house(gs: Node) -> String:
	return "mei_home" if gs.get_absolute_day() % 2 == 1 else "xing_home"


static func location(gs: Node, who: String) -> Dictionary:
	# Festival and communal meals take priority. Never use a player's story state
	# to decide the public location of either villager.
	var t: int = gs.clock_minutes
	if not HOMES.has(who) or (t >= 360 and t < 1080) or Routines.is_communal_meal_time(gs):
		return {}
	var home: String = HOMES[who]
	var room := supper_house(gs) if t >= 1200 and t < 1260 else home
	var activity := "熄灯休息"
	if t >= 1080 and t < 1320:
		activity = "给茶壶缝棉套" if who == "grandma" else "装订压花册"
		if t >= 1200 and t < 1260:
			activity = "和外孙女杏儿泡晚茶" if who == "grandma" else "和外婆梅婶泡晚茶"
		elif t >= 1260:
			activity = "收拾茶具" if who == "grandma" else "晾洗茶巾"
	return {"npc_id": who, "home": home, "scene": room, "activity": activity, "is_visiting": room != home, "is_festival": false}


static func present(gs: Node, room: String, who: String) -> bool:
	return gs.clock_minutes >= 1080 and gs.clock_minutes < 1320 and gs.get_npc_current_location(who).scene == room


static func together(gs: Node, room: String) -> bool:
	return present(gs, room, "grandma") and present(gs, room, "florist")


static func invitation(gs: Node) -> String:
	if gs.is_festival_today():
		return "今天去过节，改天再来喝茶吧。"
	var destination := supper_house(gs)
	var way := "樱桃树东边的红瓦屋" if destination == "mei_home" else "樱桃树西边的花窗屋"
	if gs.clock_minutes >= 1260:
		return "茶杯洗好啦。下个没有祭典的晚上八点，找门口亮着两盏灯的那家。"
	return "今晚八点到九点，在%s喝茶。我们替你留个座。" % way


static func greeting(gs: Node, who: String) -> String:
	var mei := who == "grandma"
	if together(gs, gs.current_scene_id):
		if gs.is_story_event_completed("family_return"):
			return "你的杯子我收在最外边，伸手就够得着。" if mei else "外婆把你的名字也绣上了。看，三个杯垫。"
		if not gs.get_story_event_state("family_tea").is_empty():
			return "帮我瞧瞧茶桌上的新方子。" if mei else "茶桌上的东西我跟外婆试过了。你来试一次？"
		return "杏儿嫌我的茶方没个准数。来茶桌边帮我评评理。" if mei else "外婆说只放一撮。你去茶桌边看看，她的手比我的大多少！"
	if gs.clock_minutes >= 1260:
		return "小姑娘把茶壶洗得锃亮，连我留的那口茶也给倒啦。" if mei else "我小时候够不到水池，外婆给我垫的木箱，我现在还拿来晒花。"
	if gs.current_weather in ["rainy", "thunderstorm"]:
		return "你把伞搁炉边。杏儿每回来都把湿伞往被子上搁。" if mei else "外婆的屋檐响得像炒豆子。我在这边也听得见。"
	return "我家杏儿八岁那年就敢往茶里添花。头一回，连花盆里的泥也带进来了。" if mei else "整条街都叫她梅婶。只有我一喊外婆，她隔着两扇窗也能答应。"


static func _say(who: String, line: String) -> Dictionary:
	return {"speaker": who, "portrait": who, "text": line}


static func story(gs: Node, key: String) -> Dictionary:
	var today := str(gs.get_absolute_day())
	match key:
		"family_tea":
			return {
				"pages": [
					_say("florist", "这张茶方是外婆搬家时塞给我的。花放一撮，水到这里。您比的那个「这里」，我回家怎么看得见呀？"),
					_say("grandma", "我还当你天天来问，是想我了呢。"),
					_say("florist", "想您跟想喝茶又不冲突。{player_name}，咱们怎么把这一撮带回家？")
				],
				"choices": [
					{"text": "用同一把小勺，互相借。", "next_id": "family_spoon"},
					{"text": "把花瓣摆在纸上，照着放。", "next_id": "family_petals"},
					{"text": "先听你们聊会儿。", "next_id": ""}
				]
			}
		"family_spoon", "family_petals":
			var spoon := key == "family_spoon"
			return {
				"pages": [
					_say("grandma", "拿这把。勺柄上的小牙印，是杏儿长第一颗牙时咬的。" if spoon else "我来摊开。咦，我每次都说一撮，原来每次都挑了五瓣。"),
					_say("florist", "那我今晚把勺带走。明晚八点，找门前亮两盏灯的那家，来尝我泡的茶！" if spoon else "我把这五瓣压好，再用铅笔描一张。明晚八点，亮两盏灯的那家见！")
				],
				"advance_story_event": {"id": "family_tea", "step": today, "choice": "spoon" if spoon else "petals", "completed": true}
			}
		"family_return":
			var choice := str(gs.get_story_event_state("family_tea").get("choice", ""))
			var spoon := choice == "spoon"
			return {
				"pages": [
					_say("florist", "外婆，我把勺子还你。明天我还得再去您家借一次。" if spoon else "外婆，您给我的那张图上，怎么又多画了一瓣？"),
					_say("grandma", "你这算盘打得好。一把勺子，一天能见两回。" if spoon else "那是给你留的。你爱喝浓一点的，我一直记得。"),
					_say("florist", "{player_name}，你怎么还站着？外婆昨晚又赶了一个杯垫。靠窗这个位置，往后归你了。")
				],
				"advance_story_event": {"id": "family_return", "step": today, "choice": choice, "completed": true}
			}
	return {}
