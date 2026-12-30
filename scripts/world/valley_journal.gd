extends RefCounted

# Optional entries use the two side objects after the room puzzle. The middle
# object remains available for the train, tea room or a discovered trail.
const Places := preload("res://scripts/world/secret_places.gd")
const NOTES := {
	0: ["给迟到的人留一碗", "周伯收起碗筷，手里还攥着一张没用的餐券。送货的人还没回来。", "留一碗饭", "约下周见", "空碗底下压着字条。「汤还热着。谢谢你等我。」", "下一张餐券上多了一行小字。「这回换我来摆碗。」"],
	1: ["今天的水有多高", "沈墨的画纸只剩一角。桥柱上有两道水印，一深一浅。", "画下倒影", "标安全线", "纸上的桥底有另一座桥。沈墨在水里添了一只倒着飞的燕子。", "红线旁多了一行小字。「水没过这里，就从大桥走。」"],
	2: ["磨坊夜班", "面粉脚印停在风车下。掌柜丢的收据就贴在叶片背面。", "交给掌柜", "夹进账本", "面包袋上写着「留给{名}」。里面还有一只歪歪扭扭的小风车。", "账本里多了一笔。夜班工钱，一颗刚烤好的栗子。"],
	3: ["慢了一秒的钟", "阿速把四枚印章排成一只钟。少走的那一秒，够给下个季节的你写一句话。", "别忘抬头", "慢慢回家", "回信里夹了一颗纸星星。「抬头了。你看过的那朵云，现在在我这里。」", "信封里有一张车票。「不急，你到哪一站，我就去哪一站接你。」"],
	4: ["白团的慢车票", "白团递来一张没有发车时间的票。「慢慢走也算到过山顶。」", "烘干手套", "捧一碗汤", "票背面印出一片六角雪花。白团认真盖上了「平安到达」。", "碗底有一片雪花。白团说，喝完这一碗就能看见春天。"],
	5: ["第十三扇车窗", "镜筒里，两圈水纹沿山脊接成铁轨。列车最后一扇窗还暗着。", "画下车窗", "留一盏灯", "速写纸轻轻一抖，列车从纸的另一头开了出来。", "山脊上亮起一点暖黄。有人把灯举到了窗前。"],
	6: ["没有船的波纹", "贝壳里传来两声汽笛。第一圈水纹碰到船桨，第二圈往山上去了。", "描下水纹", "记下方位", "两圈水纹拼成了一个八字。把这页带到星光山丘的观测室吧。", "船桨指向山丘东侧。那里的小屋正好能望见这片水。"],
	7: ["咕噜的第一位客人", "木牌上「欢迎光临」四个字描了又描。咕噜探出头。「能不能装作第一次见我？」", "请问有菇吗", "一起吆喝", "「欢迎光临，{名}！」这一次，咕噜没有低头看木牌。", "「今天我先喊！」咕噜把小木牌翻了过来。背面画着你们俩。"],
	8: ["回声少了一声", "石壁只回了两声。第三道刻痕弯向出口，是老矿工留下的箭头。", "点归途灯", "描亮箭头", "灯芯噼啪一响。原来最后一声要等人平安回去才算数。", "箭头指向入口。旁边的小字写着「回头也算走完」。"],
	9: ["谁把春天装进了罐子", "阿禾在地窖盖上压了一张空标签。「把今天也装进去吧。」", "写下日期", "记下天气", "标签写着「{日}」。旋开盖子，风里还有那天的花香。", "「{天}」。罐子里装的，是那天晾在窗台上的一小片天空。"],
	10: ["照片里的空椅子", "相册里有一张没拍到人的合影。窗边的两把椅子还歪着。", "留一把空椅", "并排摆好", "照片里落了一束光。空着的那把椅子，留给下一个推门的人。", "椅背挨在一起。相纸背面写着「下次坐近一点」。"],
}


static func available(index: int) -> bool:
	return NOTES.has(index) and Places.stamped(index) and (index != 3 or Places.count(Places.CITY) == 4)


static func event_id(index: int) -> String:
	return "valley_note_%d" % index


static func entry(index: int) -> Dictionary:
	return GameState.story_events.get(event_id(index), {})


static func record(index: int, side: int) -> void:
	if not available(index) or side not in [0, 2] or not entry(index).is_empty():
		return
	var stamp := "%d|%s|%s" % [GameState.get_absolute_day(), GameState.get_date_text(), GameState.get_weather_name()]
	GameState.advance_story_event(event_id(index), stamp, str(side), true)


static func reading(index: int) -> String:
	var note := entry(index)
	var row: Array = NOTES[index]
	if note.is_empty():
		return row[1]
	var stamp := str(note.get("step", "")).split("|")
	if stamp.size() != 3:
		return row[1]
	var then := int(stamp[0])
	var today := GameState.get_absolute_day()
	if index == 3 and floori((today - 1) / 28.0) <= floori((then - 1) / 28.0):
		return "阿速把信放进最上层的邮格。「下一季，来邮局拆信吧。」"
	if index == 0:
		var shipment := GameState.get_story_event_state("station_late_delivery")
		if shipment.get("step") == "carrying":
			return "往东过村道北岔口，送到货运棚前的红旗架。"
		if shipment.is_empty():
			return "出门向左，到候车室西边的餐签架取走汤罐或餐券。"
		if shipment.get("completed", false) and today <= int(shipment.get("step", "0")):
			return "货单压好了。明天到候车室西边读阿速的回条。"
	if index in [2, 7] and today <= then:
		return "这一页还没干。明天再回来看看吧。"
	if index == 5 and GameState.get_flag("met_wenjing", false):
		return "文静借走了你的铅笔。还回来时，第十三扇窗里多了一盏小灯。"
	var line := str(row[4 if note.get("choice") == "0" else 5])
	return line.replace("{名}", GameState.player_name.left(10)).replace("{日}", stamp[1]).replace("{天}", stamp[2])
