extends RefCounted

# The order also defines the four cells in each art sheet, read by row.
const ROOMS := [
	["station_path",600,372,"候车室","月台钟停了。先给它上发条，再挂好提灯，最后剪票。","提灯|车票|发条","201","钟敲了十三下。一张没有终点的车票从座位底下滑了出来。"],
	["stream_valley",932,448,"花谷温室","园丁的便条写着，先松土，埋下种子，最后才轮到雨。","花种|水壶|小铲","201","一朵透明的小花开了。透过花瓣，你看见明天的朝霞。"],
	["windmill_market",856,460,"风车磨坊","先让风进来，再转动磨盘，最后用布袋接住麦粉。","风闸|布袋|磨盘","021","麦粉里印出一串小脚印。原来夜里有人替磨坊主揉面！"],
	["tiny_city",874,398,"晴空邮局","给未来的自己写一封信。落笔之后，封好信口，再贴邮票。","钢笔|封蜡|邮票","012","信箱立刻回了一封信。里面只有一句话，记得抬头看星星。"],
	["tiny_ski",960,476,"雪松暖屋","雪怪把冻硬的手套放在炉边。先添柴点火，再把手套晾起来。","火柴|木柴|手套","102","手套里掉出一枚雪花。握在手里，竟然一点也不凉。"],
	["starlight_hill",1304,580,"星光观测室","打开天窗，对照星图，然后调好镜头，寻找第十三颗星。","镜头|星图|天窗","210","星星连成了列车的轮廓，一道光正沿山脊向车站驶去。"],
	["mirror_lake",472,642,"镜湖船屋","先把船系牢，收好桨，再听听贝壳里的声音。","船桨|缆绳|贝壳","102","贝壳里传来两次汽笛声。湖面上多了一道没有船的波纹。"],
	["whispering_woods",962,422,"巡林人木屋","先查地图，再校准方向，最后吹响集合的哨子。","木哨|地图|罗盘","120","窗外响起三声回应。是一排松鼠，正捧着松果向你敬礼。"],
	["mine",508,136,"回声晶洞","敲出由低到高的和弦。石头低沉，铜铃清亮，水晶最高。","岩石|水晶|铜铃","021","洞顶亮起一条发光的矿脉，像藏在地底的银河。"],
	["cottage_yard",1418,494,"橡树地窖","把收获留到冬天。洗净罐子，装入果酱，拧紧盖子。","罐盖|玻璃罐|果酱","120","最里面的罐子装着去年夏天的蝉鸣，一打开就响个不停。"],
	["cottage_interior",384,30,"小屋阁楼","玩偶想看旧照片。先给它戴帽子，再拉开窗帘，最后翻相册。","窗帘|绒帽|相册","102","照片里的两个人正坐在楼下喝茶。你离开时，他们挥了挥手。"],
	["",0,0,"星夜列车","终点站不是地名。先检票，再拉响汽笛，最后打开车窗。","汽笛|车窗|检票钳","201","银河在窗外铺开，一颗小星星跳进了你的口袋。从今以后，它会陪你旅行。"],
	["tiny_city",600,398,"街角杂货铺","店长要打包一份礼物。先铺纸，再装苹果，最后扎丝带。","彩纸|苹果|丝带","012","包装纸上浮出一行小字。四家店的印章，能换一杯花茶。"],
	["tiny_city",728,398,"蓝顶书屋","先点阅读灯，翻开书，再把书签夹进故事结尾。","书签|书本|台灯","210","书的最后一页空着。合上时，封面多了你的名字。"],
	["tiny_city",1001,398,"钟表工坊","钟匠从里到外装钟。先齿轮，后表盘，最后是指针。","表盘|指针|齿轮","201","所有钟表同时慢了一秒。那一秒里，整座小镇飘起了花瓣。"],
	["",0,0,"花影茶室","店主留了三样东西。先放花瓣，注入热水，最后加蜜。","蜂蜜|花瓣|热水","120","杯底的花瓣拼成一张车票。集齐十四处印章，回林间小站看看吧。"]
]
const TRAIN := 11
const TEA := 15
const CITY := [3,12,13,14]
const STOPS := [0,1,2,3,4,5,6,7,8,9,10,12,13,14]

static func key(index: int) -> String:
	return "secret_stamp_"+str(index)

static func stamped(index: int) -> bool:
	return GameState.get_flag(key(index),false) == true

static func count(group: Array = STOPS) -> int:
	var n := 0
	for i in group:
		if stamped(i):
			n += 1
	return n

static func bonus(index: int) -> int:
	if index == 0 and count() == STOPS.size():
		return TRAIN
	if index in CITY and count(CITY) == CITY.size():
		return TEA
	return -1

static func next_hint() -> String:
	for i in STOPS:
		if not stamped(i):
			return SceneManager.get_scene_title(ROOMS[i][0])+" · "+ROOMS[i][3]
	if not stamped(TRAIN):
		return "回林间小站，登上星夜列车"
	if not stamped(TEA):
		return "在小镇任一家店寻找茶室"
	return "十六枚印章已集齐！"


# Visiting each end on foot first preserves the discovery of the two rooms.
static func trail_exit(index: int) -> int:
	var other: int = {6: 7, 7: 5, 5: 6}.get(index, -1)
	return other if other >= 0 and stamped(index) and stamped(other) else -1


static func trail_hint(index: int) -> String:
	match index:
		6:
			if GameState.current_season == "autumn" and GameState.current_weather in ["rainy", "thunderstorm"]:
				return "秋雨打湿了桨柄。北岸冒出一串水泡，大眼梭鲈来了。"
			return "船桨刻着一只松鼠。去松林的巡林人木屋，找另一半刻痕。"
		7:
			if GameState.mushroom_site() == "market_corner":
				return "咕噜留下木牌：「今天在风车集市摆摊。」背面画着山丘的星图。"
			return "木牌背面写着「欢迎光临」。咕噜练了好久。旁边的星图指向山丘观测室。"
	return "镜头里映着湖面的两圈涟漪。循着西岸的脚印去镜湖船屋。"
