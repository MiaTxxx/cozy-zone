class_name NpcDialogueBank
extends RefCounted

# Rich personality-driven daily dialogue lines (at least 8 unique lines per NPC)
# rotating by season, weather, day, and heart tier, plus unique 4-tier gift reactions
# for all 14 Valley residents.
const DAILY_LINES := {
	"companion": [
		"早安，{player_name}！今天的山谷空气里有一股刚割过青草的甜味。",
		"外公以前总喜欢在樱树下修剪枝叶，他说只要土地被温柔对待，它也会记住你。",
		"忙农活的时候别忘了留点体力去溪流边坐一会儿，风景可不会等人呢。",
		"周伯最近精神好多了，自从你回来之后，他每天擦站牌都哼着小曲。",
		"听说镜湖浅滩晴天有时能钓到黄金锦鲤，改天我们一起去碰碰运气吧！",
		"风车集市的阿锻嘴上凶巴巴的，其实每次看见你买种子都会偷偷多瞅两眼。",
		"如果下雨了就别急着赶路啦，来小屋屋檐下躲雨喝杯花草茶吧。",
		"有时候我总觉得，微风山谷之所以叫这个名字，是因为它总能吹走心里的小烦恼。",
	],
	"station_master": [
		"当年最后班蒸汽列车驶离时，整条山谷都安静得只剩蝉鸣……还好你回来了。",
		"老站台的挂钟我每天清晨都要上一次发条，总觉得它停了，盼头也就停了。",
		"周伯我年轻时最爱吃梅婶烤的蜂蜜茶点，现在牙口没那么好了，闻着香味也开心。",
		"林间旧礼堂东侧以前挂着六枚四季心石，光亮一聚起来，连迷雾森林都会放晴。",
		"晴空小镇的商行老板上个月又寄信来问旧礼堂的价钱，哼，山谷可不是冷冰冰的仓库！",
		"听说阿禾家的农田今年收成不错，年轻人肯弯腰耕地，这地方就还有希望。",
		"雨天火车站石板有点滑，走路可得稳着点，别急着赶时间。",
		"你要是想去远处，记得常来盯一眼矿车快线，通车后省不少脚力呢。",
	],
	"florist": [
		"早上露水还没散的时候采花，花瓣能多鲜亮整整两天呢！",
		"向日葵喜欢晒太阳，就像{player_name}笑起来一样让人觉得暖暖的。",
		"其实杏儿有个小习惯：每天睡前都会把卖不完的小花插在玻璃罐里，不让它们寂寞。",
		"沈墨画画老是忘记喝水，你要是路过溪流木桥，顺手提醒他休息一下好不好？",
		"春季花祭是我一年里最忙也最开心的时候，彩旗挂起来，整座小站都香喷喷的。",
		"野花不只是好看哦，配点蜂蜜泡成花草茶，累了一天喝一口整个人都松快了。",
		"下雨天我最喜欢听雨滴打在花棚顶上的声音，嗒嗒嗒，像在替植物敲小鼓。",
		"如果能再多一间宽敞的花房，我想试着培育山谷里从没开过的蓝色风铃草。",
	],
	"painter": [
		"以前在城里画展，每个人都在问这幅画值多少钱，却没人问我画它时开不开心。",
		"木桥在清晨六点和傍晚五点半的光影完全不同，前者清透，后者像融化的琥珀。",
		"我把不满意的草稿全撕掉了……不过你上次说“留白也挺好看”，让我停手了一分钟。",
		"周伯那张旧明信片里的笔触，是我最想找回的“干净感”。",
		"杏儿调花露的颜色搭配天赋惊人，可惜她总笑说自己只懂种花不懂画画。",
		"山谷的四季变化比调色盘快得多，才刚记下新绿，转眼又成了满眼金黄。",
		"晴天出门写生时，总想找一杯热咖啡提提神，小镇小城的店里就卖得很好。",
		"要是哪天你成了山谷的大功臣，记得站在旧礼堂前让我给你画张肖像！",
	],
	"grandma": [
		"乖孩子，脸蛋晒红啦？歇会儿，炉子上的南瓜浓汤正咕嘟咕嘟响呢。",
		"我孙子前年去了远海工作，好久没回来过秋节……幸好有你常来陪我唠嗑。",
		"厨房的秘密就两样：舍得放黄油，还有做饭时心里想着要给谁吃。",
		"阿禾那丫头嘴上倔，其实天天早起帮邻居照看菜畦，你多和她亲近亲近。",
		"下雨天关节有点发酸，不过听见门外风铃响、有人来看我，立刻就不疼咯。",
		"想学什么新食谱别客气，等咱俩熟了，梅婶把压箱底的老方子全抄给你！",
		"出门下矿之前一定得往包里塞两块蜂蜜茶点，饿着肚子挥不动矿镐的。",
		"人这一辈子呀，就像腌果酱，急不得，慢慢熬才能熬出回甜。",
	],
	"farmer": [
		"土地是最诚实的伙伴，你今天给它一瓢水，过几天它就还你一颗饱满的瓜！",
		"防风草和樱桃萝卜长得最快，前几天靠它们滚雪球最划算，比乱花钱强多啦。",
		"以前爹妈总说农场撑不下去不如进城，但我偏要证明，靠这双手也能活得体面。",
		"如果能把庭院的洒水器排整齐，清晨就能多睡半个钟头啦，想想就美滋滋。",
		"南瓜在秋天长得最沉，每次抱起来都觉得腰快断了，但放进出货箱的时候真爽！",
		"听阿锻说，矿洞里的矿晶能做高级洒水器，你下矿时可要当心史莱姆。",
		"下雨天真是农场主的偷懒日——老天爷亲自帮咱们把所有田都浇透了！",
		"谢啦，有你在这片山谷一起种地，感觉自己不再是一个人硬扛了。",
	],
	"blacksmith": [
		"火候差一分，铁锭就脆一分。干打铁这一行，最忌讳心浮气躁。",
		"你那把农具若是敲得手疼，随时拿来铁匠铺找我升铜、升铁，干活省一半力！",
		"师父当年为了抢修矿轨，把家族铜锤落在了矿洞深层……哎，不说这些旧事了。",
		"挖出来的晶球别急着卖掉，拿到铁匠铺砸一砸，没准里面藏着稀罕宝石！",
		"外头人都觉得我说话冲，其实炉子边太吵，不喊大声点哪能听见呀？",
		"沈墨那小子上次偷画我挥锤子的样子，哼，画得倒还挺有几分精神。",
		"下矿记得带足煤炭和回血汤，别仗着木剑就往深层冲，会吃大亏的。",
		"只要矿车快线和旧礼堂能重新亮起来，这炉子我愿意再烧五十年。",
	],
	"angler": [
		"钓鱼讲究一个“静”字——鱼没咬钩的时候，其实是在考验谁的心更沉。",
		"溪流花谷晴天容易出太阳鱼，一下雨大鲶鱼和传说鱼王就爱往水面冒！",
		"镜湖浅滩水深鱼肥，晴天碰运气能遇上金闪闪的锦鲤，卖价高得吓人。",
		"老夫年轻时也是个急性子，后来坐河边坐了十年，脾气才被水流磨平了。",
		"要是觉得拉竿太费劲，多钓几条攒经验，控鱼条子会变得越来越宽稳！",
		"矿洞底层也有地下暗河，听说里头藏着幽灵鱼和熔岩鳗，一般人可不敢去。",
		"买点或者自制鱼饵挂上，咬钩速度快一倍，还有机会钩出神秘宝箱呢！",
		"今天风向不错，水波一圈一圈散开，正是抛竿的好时候。",
	],
	"lumberjack": [
		"松木清香、橡木结实，砍倒老树时记得听那声清脆的裂响，顺着倒势站稳！",
		"别小看木材，造储物箱、酿造桶、蜂箱哪样离得开？囤多点准没错。",
		"微风松林深处藏着不少蘑菇和红莓，采累了还能去森林小空地坐着歇口气。",
		"咕噜那小哥布林别看长得怪，其实可讲义气了，上次我还分给它半个烤红薯呢。",
		"下雨天木头湿滑，挥斧容易打偏，不过林子里的空气洗得格外清新。",
		"我最喜欢闻刚劈开的松树芯味道，比城里的什么香水都好闻一百倍。",
		"要是见到矿洞门口那只咔咔叫的小骷髅，别害怕，它只是太想找人切磋剑术了。",
		"以前山谷建旧礼堂的大梁还是我爷爷带队扛下山的，绝不能让它就这么塌了。",
	],
	"goblin": [
		"咕噜噜！你今天身上有青草和木头的味道，咕噜喜欢！",
		"别告诉阿锻，其实咕噜在树洞里偷偷藏了好多亮晶晶的蓝石头……",
		"荧光蓝菇晚上会一闪一闪的，像掉进草丛里的小星星，摘两朵给咕噜换金币吧！",
		"以前山谷里的人看到咕噜尖耳朵就吓得跑掉，只有你和阿木愿意跟咕噜说话。",
		"下雨了！蜗牛全都跑出来开派对咯，咕噜要去数它们背上的花纹！",
		"松林里的荆棘太讨厌啦，用木剑砍掉就能找到藏起来的小宝箱。",
		"咕噜最爱吃香喷喷的蘑菇浓汤，闻见味道口水都要流一地啦！",
		"记住哦，好朋友之间说话要拉钩，咕噜的宝贝摊位永远对你打折！",
	],
	"skeleton": [
		"咔咔！欢迎来到松林矿洞口！今天骨头架子活动得特别利索！",
		"虽然我只有一把木头骨头手，但我护着矿洞口三十年，没放一只坏史莱姆出来！",
		"每往矿洞深处走 5 层，电梯就会为你自动记录一次层数，下次不用重爬！",
		"红铜矿在前几层，黑铁和晶球在中间，再往下还有能烤化鞋底的熔岩层呢。",
		"蓝晶宝石光秃秃的放在手心凉丝丝的，对我们小骷髅来说是最棒的礼物！",
		"想练手的话随时挥木剑找我切磋，点到为止，输了我还请你喝矿泉呢！",
		"听说阿锻一直在找师父留下的铜锤，没准儿就在矿洞某个角落躺着。",
		"要是血条见底了可别硬撑，快点回城找梅婶喝口热汤保命要紧！",
	],
	"city_grocer": [
		"欢迎来到晴空杂货铺！店里刚烘好一批咖啡豆，满屋子都是焦糖香。",
		"其实城里人节奏太快了，喝咖啡都是为了熬夜，不像山谷里是为了看风景。",
		"听说微风山谷的蔬果越来越出名啦，连我家常客都吵着想尝你种的草莓！",
		"手冲咖啡除了提神，喝完还能让你跑得跟风一样快，逛大地图必备！",
		"我挺佩服你敢辞掉喧闹生活去种地的，有时候我也想背个画夹回乡下住两天。",
		"精选种子偶尔会补货，遇到当季稀罕品种别犹豫，买回去准稳赚不赔。",
		"下雨天店里生意清淡些，正好窝在柜台后面听唱片写账本。",
		"下次进城记得带点山谷特产，我给你泡一杯不收费的招牌浓缩！",
	],
	"city_courier": [
		"呼——刚才骑车拐过风车集市差点压到一只散步的小鸡，吓我一跳！",
		"城乡快递单子越跑越多，全靠大家喜欢微风山谷寄出来的手作木艺礼盒。",
		"你问我的梦想？就是有朝一日能把邮袋送到火车站，亲眼看蒸汽列车再发一次车！",
		"送快递最重要的是准时，第二重要的是——永远别忘记帮客户捎一句温暖的问候。",
		"阿锻寄往城里的铁器沉得像石头，但每次拆包客户都夸手艺天下第一。",
		"晴空收购团那帮人整天盯着地图算利益，切，真不懂山谷真正的宝贝是什么。",
		"喝口小城店的冰咖啡再上路，今天还剩十二个包裹等着我呢！",
		"明信片这种东西呀，哪怕现在走几步就能见面，收到纸质信的那一刻心跳还是会漏半拍。",
	],
	"yeti": [
		"呜呜……你好呀！云顶滑雪场的雪今天特别蓬松，滑起来软绵绵的！",
		"其实白团一点也不凶，只是毛茸茸的个子大了点，容易吓到刚上山的游客。",
		"6 道回转旗门只要顺着节奏拐过去，你很快就能刷新自己的最好成绩！",
		"山谷冬夜的星星比山下亮好多倍，我每晚都会数完星座再去睡觉。",
		"如果能尝到一杯滚烫的南瓜浓汤或者热可可，白团觉得冬天就不那么冷了。",
		"雪山的风有时呼呼作响，可只要听到山下朋友的笑声，整座山都暖洋洋的。",
		"我堆了个胡萝卜鼻子的小雪人，如果你替它扶正帽子，它也会冲你眨眼哦！",
		"下次来滑雪记得多穿一件毛衣，要是冻着了，白团可以把大毛爪借你捂手！",
	],
	"wenjing": [
		"早安呀！我刚把裙摆理好，镜湖今天的水光亮得像撒了一把碎星星。",
		"秘密告诉你哦，今天的心情刻度——半杯温热的桂花珍珠奶茶就够满分啦！",
		"风吹过来的时候带着一点桂花香，忽然让人想起从前走过的那条长长的梧桐树荫。",
		"嘿嘿，你是不是又忙着照顾田地？偶尔也停下来吹吹风嘛，云跑得可慢了。",
		"我把今天遇到的可爱小事都写进手账啦，不过最喜欢的一页，还是留给傍晚的星光山丘。",
		"雨天躲在屋檐下听雨其实挺舒服的，裙摆不会沾泥，还能顺便偷一会儿懒。",
		"有人说过，再普通的一天，只要慢慢走、好好看，都会变得很值得珍惜呢。",
		"如果晚上天晴，来星光山丘长椅找我吧？我给你留了一边最看得到月亮的位置。",
	],
}

const GIFT_LINES := {
	"companion": {
		"loved": "哇，你竟然一直记得我喜欢这个……谢谢你，{player_name}，我真的很开心！",
		"liked": "好棒的小礼物！闻着心情都变明亮了，我会好好珍惜的。",
		"neutral": "谢谢你想到我，{player_name}，随时欢迎来院子里坐坐呀。",
		"disliked": "唔……这个我平时用不太上，不过你的心意我还是收下啦。",
	},
	"station_master": {
		"loved": "哎呀呀！好久没收到这么合心意的东西了，周伯今天非得高兴得睡不着咯！",
		"liked": "真懂礼数的好孩子，这礼物放在候车亭桌子上正合适！",
		"neutral": "呵呵，有心啦，老头子替小站谢过你。",
		"disliked": "这玩意儿放站台上怕是要招虫子啰，不过还是谢谢你想着我。",
	},
	"florist": {
		"loved": "天哪！是我最最喜欢的！比清晨第一朵沾着露水的花还要让我心动！",
		"liked": "好香好可爱呀！谢谢{player_name}，今天花房里的花都会开心得绽开吧。",
		"neutral": "谢谢你的礼物，我先摆在花架旁边留作纪念啦。",
		"disliked": "呜……这个味道有点冲到小花们了，下次换朵花花好不好？",
	},
	"painter": {
		"loved": "这正是我构思了整整一周的灵感来源！谢谢你，你总能读懂我的心思。",
		"liked": "色彩和质感都很棒，放在画架旁边正好能当静物参考。",
		"neutral": "多谢，我会收进写生袋里的。",
		"disliked": "呃，这个材质实在不太好入画……还是谢谢你的好意。",
	},
	"grandma": {
		"loved": "哎哟乖孩子，怎么偏偏挑中梅婶最稀罕的！快坐下，奶奶再给你切块点心！",
		"liked": "真贴心呐，这东西做汤配茶再合适不过了。",
		"neutral": "谢谢你呀，常来院子里跟老婆子说说话就够开心啦。",
		"disliked": "这个奶奶牙口和肠胃不太习惯咯，下回留着自己用吧。",
	},
	"farmer": {
		"loved": "哇塞！这是农场主梦寐以求的顶级好物！{player_name}你太够意思了！",
		"liked": "不错嘛，看得出你越来越懂田园生活的门道了！",
		"neutral": "谢啦，我先塞进围裙口袋里，等干完活再瞧瞧。",
		"disliked": "这玩意儿对庄稼可没啥用处呀，不过谢谢你跑这一趟。",
	},
	"blacksmith": {
		"loved": "哼……算你有眼光！这成色连我这铁匠都挑不出半点毛病，多谢了！",
		"liked": "挺扎实的货色，打铁间隙派得上用场。",
		"neutral": "谢了，放工作台角上吧。",
		"disliked": "这东西丢炉子里只会冒黑烟，下回别往铺子里拿了。",
	},
	"angler": {
		"loved": "嚯！比钓起一条十斤重的黄金大鱼还痛快！谢啦好后生！",
		"liked": "不错不错，带去河边吹着风享用正好。",
		"neutral": "有心了，柳叔收下喽。",
		"disliked": "这味儿可会把河里的鱼儿全吓跑的！",
	},
	"lumberjack": {
		"loved": "哈哈！痛快！你送的这份礼够爷们儿，改天阿木请你喝树汁茶！",
		"liked": "好东西！放工坊木箱里肯定派得上用场。",
		"neutral": "多谢惦记，阿木收下啦。",
		"disliked": "这玩意儿既不能烧火也不能做木料，不太顺手呢。",
	},
	"goblin": {
		"loved": "咕噜噜！！！超——级大宝贝！你是咕噜全天下最好的朋友！",
		"liked": "哇哦，亮闪闪香喷喷的，咕噜好喜欢！",
		"neutral": "嘿嘿，谢啦，咕噜塞进树洞口袋里咯！",
		"disliked": "唔……咕噜鼻子痒痒的，不喜欢这个怪味道！",
	},
	"skeleton": {
		"loved": "咔咔咔！！骨头都兴奋得敲出响啦！太酷的宝物了！",
		"liked": "咔咔，不错不错，放在矿洞哨位旁特别气派！",
		"neutral": "谢了伙伴，收下啦！",
		"disliked": "咔……这个会卡住我的骨头缝呢，有点尴尬。",
	},
	"city_grocer": {
		"loved": "太赞了！这品质放晴空小镇的橱窗里绝对抢疯了！",
		"liked": "好东西呀，谢谢你特地给我带过来！",
		"neutral": "谢啦，我先记在店里的心意本上。",
		"disliked": "店长我挑货还挺挑剔的，这个稍微不太对胃口呢。",
	},
	"city_courier": {
		"loved": "五星好评！！这简直是跑遍全镇最棒的惊喜！",
		"liked": "谢啦兄弟/朋友！干完这单我就好好享用！",
		"neutral": "包裹签收！谢谢你的心意！",
		"disliked": "哎呀，这个装邮袋里有点容易洒呢……",
	},
	"yeti": {
		"loved": "呜呜……白团开心得想在雪地里打滚！这是冬天里最暖的礼物！",
		"liked": "好好闻呀，谢谢你爬这么高的雪山来看白团。",
		"neutral": "白团会小心藏在雪洞里的，谢谢！",
		"disliked": "呜……这个有点奇怪，白团不太敢碰呢。",
	},
	"wenjing": {
		"loved": "哇——！是刚刚好半糖的温度！你连我最喜欢的味道都记得这么清楚，今天开心到裙摆都要转圈啦！",
		"liked": "好甜好温柔的小礼物呀，谢谢你特地想到我！",
		"neutral": "收进我的小口袋啦，{player_name} 有空再来陪我聊聊天嘛。",
		"disliked": "唔……这个有点不太合我的口味呢，不过还是谢谢你呀！",
	},
}


static func get_daily_line(npc_id: String, seed_num: int) -> String:
	var list: Array = DAILY_LINES.get(npc_id, DAILY_LINES["companion"])
	if list.is_empty():
		return "今天天气真不错呢！"
	return str(list[posmod(seed_num, list.size())])


static func get_context_daily_line(npc_id: String, gs: Node, seed_num: int) -> String:
	# Strictly gated pool: NPCs only reference repairs, choices, and routines
	# that actually occurred in the current save; companion stays platonic
	# unless player explicitly entered dating/married state.
	var pool: Array[String] = []
	var pf: Dictionary = gs.public_facilities if "public_facilities" in gs else {}
	var bench_style := str(pf.get("station_bench_style", ""))
	var fixture := str(pf.get("communal_table_fixture", ""))
	var s03_done: bool = gs.is_story_event_completed("spring_s03_bench")
	var s06_done: bool = gs.is_story_event_completed("spring_s06_eaves_meal")
	var s08_done: bool = gs.is_story_event_completed("spring_s08_table_future")
	var zhoubo_off: bool = bool(pf.get("zhoubo_dayoff_active", false))
	var comp_notes: bool = bool(pf.get("companion_study_notes_on_table", false))
	var ahe_sign: bool = bool(pf.get("ahe_dual_sign", false))
	var mei_chair: bool = bool(pf.get("mei_guest_chair", false))
	var amu_seam: bool = bool(pf.get("amu_timber_seam", false))
	var hall_album: bool = bool(pf.get("hall_shared_album", false))
	var hall_porch: bool = bool(pf.get("hall_porch_repaired", false))
	var romantic: bool = bool(gs.companion_dating) or bool(gs.companion_married)

	if s03_done and npc_id in ["station_master", "grandma", "lumberjack"]:
		if bench_style == "wood_repair":
			pool.append("长凳换上阿木修的新木接缝后稳当多了，等车的人总爱在那儿歇一会儿。")
		elif bench_style == "mei_bench":
			pool.append("梅婶借来的旧布坐垫晒得暖洋洋的，大家都夸坐着舒坦。")
	if s06_done and npc_id in ["station_master", "grandma", "farmer", "companion"]:
		pool.append("上次屋檐下凑的那顿小饭，到现在大家提起来还笑眯眯的呢。")
	if s08_done and npc_id in ["station_master", "grandma", "companion", "farmer"]:
		if fixture == "tea_corner":
			pool.append("长桌边的公共茶角天天温着茶壶，过路歇脚的人多了起来。")
		elif fixture == "seed_swap":
			pool.append("长桌旁的种子交换格挺受欢迎，不少余种都找到了新地里。")
		if hall_porch:
			pool.append("礼堂门廊收拾利落以后，连雨天路过小站都让人觉得安心。")
	if zhoubo_off and npc_id == "station_master":
		pool.append("托你们的福，晴天下午一点到四点我也能安心去溪流花谷喝口茶喽。")
	elif zhoubo_off and npc_id in ["grandma", "farmer"]:
		pool.append("轮值表写得清清楚楚，周伯下午终于肯歇半天去花谷喝茶啦。")
	if comp_notes and npc_id == "companion":
		pool.append("那本植物观察手账我一直带在包里，等课程开始我就给你写第一封信！")
		if romantic:
			pool.append("出去上课那几天也会格外想你的，回来第一顿饭一定留给你。")
	if ahe_sign and npc_id == "farmer":
		pool.append("集市上那块写着两个人名字的木牌，每次路过我都要擦一遍呢！")
	if mei_chair and npc_id == "grandma":
		pool.append("长桌边那把可借用的椅子一直留着，谁累了坐下歇脚都行。")
	if amu_seam and npc_id == "lumberjack":
		pool.append("长凳上的新旧木纹接得挺结实，涂过桐油更耐用。")
	if hall_album and npc_id == "painter":
		pool.append("共同画册挂进礼堂以后，我总算不怕画里留着修改痕迹了。")

	# Chapter 2 — Summer ("雨停以前") gated memories
	var summer_first := str(pf.get("summer_first_repair", ""))
	var summer_both := bool(pf.get("summer_both_repaired", false))
	var ch2_done: bool = bool(pf.get("chapter2_summer_completed", false)) or bool(gs.is_story_event_completed("summer_c2_04_after_rain"))
	if gs.is_story_event_completed("summer_c2_01_storm_choice") and npc_id in ["station_master", "farmer", "angler"]:
		if summer_first == "drainage_first":
			pool.append("先疏通了排水沟，田埂稳当多了，候车亭旁暂时撑着临时雨棚也挺管用。")
		elif summer_first == "eaves_first":
			pool.append("先补好了旧屋檐，等车不用淋雨，水沟那边暂时铺着木板路好走得很。")
	if summer_both and npc_id in ["station_master", "farmer", "grandma"]:
		pool.append("屋檐和水沟都收拾利落了，那条雨天短路木板一到下雨天特别省脚力。")
	if ch2_done and npc_id in ["station_master", "florist"]:
		pool.append("灯会那晚河面上的光一直晃进心里，现在大家雨天也愿意往小站凑啦。")
	if not str(pf.get("florist_trial_bed", "")).is_empty() and npc_id == "florist":
		pool.append("花摊旁那小格试种区开得挺热闹，颜色每天都不太一样呢！")
	if not str(pf.get("river_fish_board", "")).is_empty() and npc_id == "angler":
		pool.append("河边新立的鱼情牌好使，连路过的孩子都会站着看两眼水纹。")
	if not str(pf.get("gulu_mushroom_stall", "")).is_empty() and npc_id == "goblin":
		pool.append("咕噜的新蘑菇摊摆好啦！昨天只算错了一颗红菇，比前天进步多咯！")

	# Chapter 3 — Autumn ("把名字写在箱子上") gated memories
	var delivery_mode := str(pf.get("autumn_delivery_mode", ""))
	var ch3_done: bool = bool(pf.get("chapter3_autumn_completed", false)) or bool(gs.is_story_event_completed("autumn_c3_04_crate_names_done"))
	if gs.is_story_event_completed("autumn_c3_02_flexible_delivery") and npc_id in ["farmer", "city_grocer"]:
		if delivery_mode == "reduce_order":
			pool.append("把试单数量减到刚刚好，大家交货轻松，品质反而更稳了。")
		elif delivery_mode == "artisan_substitute":
			pool.append("用果酱腌制品补足鲜菜差额这招真聪明，城里的熟客可喜欢了。")
		elif delivery_mode == "defer_shipment":
			pool.append("宽限顺延一班货之后，不用急着熬夜抢收，菜地也长得踏实。")
	if ch3_done and npc_id in ["city_grocer", "city_courier", "station_master"]:
		pool.append("箱子上写着山谷生产者名字以后，大家都开始期待冬天那趟试行班车了。")
	if not str(pf.get("aduan_repaired_hammer", "")).is_empty() and npc_id == "blacksmith":
		pool.append("师父那把旧铜锤修好摆上台面，干活的时候心里踏实多了。")
	if bool(pf.get("grocer_producer_shelf", false)) and npc_id == "city_grocer":
		pool.append("货架签写上大家的名字以后，客人买东西总爱问这是哪户种出来的。")
	if not str(pf.get("station_pickup_cubbies", "")).is_empty() and npc_id in ["city_courier", "station_master"]:
		pool.append("代收格一排排摆好以后，包裹不再扑空，下午两点到四点阿速还能喝口热茶歇歇脚。")

	# Chapter 4 — Winter ("这一站有人接") gated memories
	var duty_rest: bool = bool(pf.get("zhoubo_duty_sign_rest", false))
	var ch4_done: bool = bool(pf.get("chapter4_winter_completed", false)) or bool(gs.is_story_event_completed("winter_c4_04_trial_train_finale"))
	if duty_rest and npc_id in ["station_master", "grandma"]:
		pool.append("那块守了半辈子的值班牌，总算第一次翻到温暖的「休息面」啦。")
	if ch4_done and npc_id in ["station_master", "companion", "grandma", "farmer"]:
		var w_choice := str(gs.get_story_event_state("winter_c4_04_trial_train_finale").get("choice", ""))
		if w_choice == "ride_along":
			pool.append("试行班车发车那天，陪周伯坐上车看风景的感觉，到现在心里还暖烘烘的。")
		elif w_choice == "stay_greet_next":
			pool.append("试行班车发车那天，你留在站台迎接下一位到站的人，这站台总算一直有人接啦。")
	if not str(pf.get("mine_safety_signs", "")).is_empty() and npc_id == "skeleton":
		pool.append("咔咔！矿口的两块安全路牌挂得笔直，忙完傍晚我还能去小站屋檐下蹭顿共餐！")
	if not str(pf.get("ski_beginner_slope", "")).is_empty() and npc_id == "yeti":
		pool.append("慢行雪道旁边煮好了热腾腾的暖汤，不管滑得多慢，来到雪山都开心！")

	var base_list: Array = DAILY_LINES.get(npc_id, DAILY_LINES["companion"])
	if npc_id == "wenjing" and gs != null:
		var s := str(gs.current_season)
		var w := str(gs.current_weather)
		var m := int(gs.clock_minutes)
		if w in ["rainy", "thunderstorm"]:
			pool.append("雨滴落在屋檐上噼里啪啦的，幸好今天没有把新裙子弄湿呀。")
		elif m >= 1020:
			pool.append("星光山丘的晚风好轻，坐在长椅上看月亮，整个人都软绵绵的。")
		match s:
			"spring":
				pool.append("春风一吹，裙摆和花瓣一块儿飘起来，简直像住进了画里！")
			"summer":
				pool.append("夏天的镜湖亮晶晶的，要是再来一杯冰奶茶就更完美啦。")
			"autumn":
				pool.append("秋天的风里好像有桂花香，让人忍不住想起长长的梧桐树荫。")
			"winter":
				pool.append("冷飕飕的冬天最适合捧着温热的奶茶啦，快暖暖手吧！")
	for raw in base_list:
		var line := str(raw)
		# Keep baseline lines neutral about unfinished story milestones.
		if not s08_done and line.contains("旧礼堂能重新亮起来"):
			continue
		pool.append(line)
	if pool.is_empty():
		return "今天天气不错，照顾好自己呀。"
	return pool[posmod(seed_num, pool.size())]


const NPC_RELATIONSHIP_NOTES := {
	"companion": "与阿禾结伴打理庭院，常和梅婶、周伯在长桌商量山谷小事。",
	"station_master": "与梅婶互为多年老友，最近把站台轮值钥匙放心交给了年轻一辈。",
	"florist": "梅婶的外孙女，住集市西北的花窗屋。周二、周四陪沈墨写生。",
	"painter": "与杏儿志趣相投，常请教钓客柳叔关于水面光影的细节。",
	"grandma": "杏儿的外婆，和周伯是老街坊。晚八点祖孙俩轮流做东喝茶。",
	"farmer": "与伙伴分担庭院农活，也和梅婶、小城保持互助试单往来。",
	"blacksmith": "每周五下午和阿木核对木柄铁器，私下也惦记矿口的咔咔。",
	"angler": "常在溪谷木桥边陪沈墨聊水纹，偶与白团通信交换鱼干与雪松茶。",
	"lumberjack": "与阿锻、咕噜都很熟络，常顺手帮咔咔修补矿口路牌。",
	"goblin": "最信任阿木和咔咔，喜欢把亮晶晶的小石头拿来和大家比谁更圆。",
	"skeleton": "守护矿口三十年，和咕噜是安静搭档，忙完也会去小站蹭共餐。",
	"city_grocer": "与阿速合作运行城乡小订单，常向阿禾询问当季新收成。",
	"city_courier": "和周伯约好在候车亭设代收格，每天下午总算能歇一口气。",
	"yeti": "听说咔咔护矿很辛苦，总想邀请大家冬天上山喝碗暖汤。",
	"wenjing": "爱穿裙子、爱喝奶茶的手账旅人，总爱在镜湖写字、去星光山丘看星星。",
}

const PAIR_CHATTER := {
	"station_master|grandma": [
		{"a": "梅婶，今儿站台风挺软和，炉子上的热茶可别烧干啦。", "b": "放心吧周伯，早给你温在陶壶里咯！"},
		{"a": "长凳修稳以后，等车的人果然爱多坐两分钟。", "b": "可不是嘛，能歇脚的地方才留得住人。"},
	],
	"florist|painter": [
		{"a": "沈墨，你看这株风铃草配群青色是不是刚刚好？", "b": "嗯，再加一点暖黄高光，水彩就会亮起来。"},
		{"a": "你画画又忘了喝水吧，快歇五分钟！", "b": "好，收完这一笔我就歇。"},
	],
	"farmer|companion": [
		{"a": "南边三格土刚翻松，今儿露水挺足的。", "b": "那我把观察手账拿过来，顺手记一笔发芽日子。"},
		{"a": "小试单要是不够，记得先跟我说一声呀。", "b": "放心，咱俩从来不一个人硬扛。"},
	],
	"blacksmith|lumberjack": [
		{"a": "阿木，新刨的松木柄尺寸再给我看一眼。", "b": "嘿，刚上完桐油，握着顺手着呢！"},
		{"a": "等班车检查零件时，还得请你搭把手。", "b": "随时叫我，一顿热汤的事儿！"},
	],
	"goblin|skeleton": [
		{"a": "咔咔，你看这颗蓝菇是不是比昨天更亮？", "b": "咔咔！比我的安全路牌还要显眼！"},
		{"a": "咕噜数错账的时候，咔咔能帮忙数一遍吗？", "b": "没问题，一二三——慢慢数就行！"},
	],
	"city_grocer|city_courier": [
		{"a": "阿速，今天往山谷带的咖啡豆可别压扁了。", "b": "放心小城，放进代收格里稳稳当当！"},
		{"a": "听说这周箱子上又写了好几位邻居的名字。", "b": "嗯！熟客们收到的时候眼睛都亮了。"},
	],
	"station_master|city_courier": [
		{"a": "阿速，今天不用赶着跑空单了吧？", "b": "托周伯的福，代收格省了我一半脚力！"},
		{"a": "坐长凳上喝口炒大麦茶再走。", "b": "五星好评！我歇十分钟就发车！"},
	],
	"angler|painter": [
		{"a": "沈墨，今儿水纹从上游往芦苇荡走，颜色最清。", "b": "柳叔果然懂水，我正好把倒影补进草稿。"},
		{"a": "钓鱼跟画画一样，都得沉住气慢慢等。", "b": "这话说到我心坎里啦。"},
	],
	"grandma|florist": [
		{"a": "茶壶又长胖了？", "b": "外婆，那是我给它织的棉袄。"},
		{"a": "你小时候只肯喝甜的。", "b": "那时我还够不着蜂蜜罐呀。"},
		{"a": "回家我送你过树底下。", "b": "好，再换我送您回来。"},
	],
	"grandma|farmer": [
		{"a": "阿禾，刚出炉的小酥饼趁热塞两块进围裙！", "b": "哇谢梅婶！干完活配茶肯定香死了！"},
		{"a": "收成好归好，太阳落山前早点歇着。", "b": "知道啦，绝不熬夜抢收！"},
	],
	"station_master|farmer": [
		{"a": "阿禾，轮值表上写着明天你帮忙盯半天站台？", "b": "嗯！周伯您放心去花谷喝茶歇脚吧。"},
		{"a": "呵呵，年轻人在，站台比以前还要热闹。", "b": "那咱们一起把日子越过越稳当！"},
	],
}


static func get_relationship_note(npc_id: String) -> String:
	return str(NPC_RELATIONSHIP_NOTES.get(npc_id, "住在微风山谷的友善邻居。"))


static func get_pair_key(npc_a: String, npc_b: String) -> String:
	if npc_a.is_empty() or npc_b.is_empty() or npc_a == npc_b:
		return ""
	var k1 := "%s|%s" % [npc_a, npc_b]
	if PAIR_CHATTER.has(k1):
		return k1
	var k2 := "%s|%s" % [npc_b, npc_a]
	if PAIR_CHATTER.has(k2):
		return k2
	return ""


static func get_pair_chatter(npc_a: String, npc_b: String, gs: Node, seed_num: int) -> Dictionary:
	var key := get_pair_key(npc_a, npc_b)
	if key.is_empty():
		return {}
	var parts := key.split("|")
	var list: Array = PAIR_CHATTER[key]
	if list.is_empty():
		return {}
	var entry: Dictionary = list[posmod(seed_num, list.size())]
	var line_a := str(entry.get("a", ""))
	var line_b := str(entry.get("b", ""))
	if gs != null and str(gs.current_weather) in ["rainy", "thunderstorm"]:
		line_a = line_a.replace("风挺软和", "雨势不小")
	return {
		"pair_key": key,
		"speaker_a": str(parts[0]),
		"speaker_b": str(parts[1]),
		"line_a": line_a,
		"line_b": line_b,
	}


static func get_gift_line(npc_id: String, tier: String) -> String:
	var per_npc: Dictionary = GIFT_LINES.get(npc_id, GIFT_LINES["companion"])
	return str(per_npc.get(tier, "谢谢你的心意！"))
