class_name MailCatalog
extends RefCounted

# 36 handcrafted pastoral letters covering Days 1-5 milestones, festival eves,
# main story acts, bundle celebrations, and heart-tier letters from all villagers.
const LETTERS: Array[Dictionary] = [
	# --- Opening & Essential Milestone Letters (Days 1-5) ---
	{
		"id": "mail_grandpa_welcome",
		"sender_id": "station_master",
		"sender_name": "老站长·周伯",
		"title": "欢迎来到微风山谷！",
		"body": "{player_name}：\n\n外公当年离开山谷前，把橡树小屋的备用钥匙和这袋小积蓄交给了我。他说总有一天，他的孩子会回到这片风很轻的地方。\n\n门前那几块老田已经为你腾出来了，行囊里也备好了锄头、斧头、矿镐和春播种子。先去集市或花谷逛逛吧，大家都很想见你！\n\n—— 周伯",
		"min_day": 1,
		"reward_coins": 50,
		"reward_items": {"parsnip_seed": 5},
	},
	{
		"id": "mail_angler_rod",
		"sender_id": "angler",
		"sender_name": "钓客·柳叔",
		"title": "送你一把顺手的旧竹竿",
		"body": "{player_name}：\n\n听说外公的孩子回来了，我高兴得昨晚多钓了两条鲫鱼！我年轻时用顺手的那根竹制垂钓竿就留在信里托人捎给你啦。\n\n有空来「溪流花谷」或「镜湖浅滩」，看到水面冒小水花就可以抛竿试试手气。下雨天河里还有稀罕大家伙哦！\n\n—— 柳叔",
		"min_day": 2,
		"unlock_tool": "rod",
		"reward_items": {"bait": 5},
	},
	{
		"id": "mail_grandma_pastry",
		"sender_id": "grandma",
		"sender_name": "茶点奶奶·梅婶",
		"title": "别饿着肚子干活呀",
		"body": "乖孩子：\n\n刚搬来一定忙得脚不沾地吧？我烤了点蜂蜜茶点，顺便把家里常做的《蜜汁烤胡萝卜》食谱写下来寄给你。\n\n记住啦，在田里挥锄头之前吃得饱饱的，身体会更轻松省力！\n\n—— 梅婶",
		"min_day": 3,
		"reward_items": {"honey_pastry": 2},
		"unlock_recipe": "glazed_carrot",
	},
	{
		"id": "mail_blacksmith_mine",
		"sender_id": "blacksmith",
		"sender_name": "铁匠·阿锻",
		"title": "松林矿洞的消息与防身木剑",
		"body": "{player_name}：\n\n微风松林北边的旧矿洞最近又松动开了。里面有不少铜矿、铁矿和值钱的晶球，但也有些捣蛋的史莱姆。\n\n顺手把门边多削的一把练习木剑和几块煤炭塞进信包给你。想升级农具或者砸晶球，随时来风车集市铁匠铺找我。\n\n—— 阿锻",
		"min_day": 4,
		"unlock_tool": "sword",
		"reward_items": {"coal": 5},
	},
	{
		"id": "mail_hall_key",
		"sender_id": "station_master",
		"sender_name": "老站长·周伯",
		"title": "【主线】林间旧礼堂的铜钥匙",
		"body": "{player_name}：\n\n有件藏在我心底很久的事，我想该告诉你了。林间小站旁那座荒废多年的旧礼堂，过去曾是全山谷最温暖的地方，大家在那儿办茶会、存收成、迎列车。\n\n昨晚我看见礼堂檐下有微弱的星光在闪烁……仿佛有什么小生命在等你去看看。我把铜钥匙托风带给你，有空去林间小站走一遭吧。\n\n—— 周伯",
		"min_day": 5,
		"set_flag": "act1_hall_unlocked",
		"reward_items": {"wildflower": 2},
	},
	{
		"id": "mail_farmer_tip",
		"sender_id": "farmer",
		"sender_name": "农场姑娘·阿禾",
		"title": "种田小贴士：关于出货箱",
		"body": "{player_name}：\n\n我看见你这两天起早贪黑翻地啦！悄悄告诉你：防风草和樱桃萝卜长得最快，前几天多攒点钱买种子滚雪球最划算。\n\n每天把想卖的蔬菜和矿石丢进门前的出货箱，睡一觉第二天清晨就能叮当收钱。祝你丰收！\n\n—— 阿禾",
		"min_day": 3,
		"reward_items": {"carrot_seed": 4},
	},
	{
		"id": "mail_companion_day6",
		"sender_id": "companion",
		"sender_name": "{companion_name}",
		"title": "樱树下的约定还记得吗",
		"body": "{player_name}：\n\n这几天看你把庭院收拾得越来越有生气，连我每天经过院门心情都会变好。\n\n如果忙累了，记得去溪流花谷或者樱树长椅歇一歇。我烤了两块小点心放在信封里，别忘了吃。\n\n—— {companion_name}",
		"min_day": 6,
		"reward_items": {"honey_pastry": 2},
	},
	{
		"id": "mail_painter_bridge",
		"sender_id": "painter",
		"sender_name": "画师·沈墨",
		"title": "关于光线与溪谷写生",
		"body": "{player_name}：\n\n我总觉得外公以前画山谷的时候，笔触里有一种我现在还画不出来的安宁。也许等季节再转一圈，我就能看懂吧。\n\n附上一张我随手画的小明信片，傍晚木桥的光影很好看，路过不妨停十秒钟。\n\n—— 沈墨",
		"min_day": 8,
		"reward_items": {"city_coffee": 1},
	},
	# --- Festival Eve Invitations (date sourced dynamically from GameState.FESTIVALS) ---
	{
		"id": "mail_fest_spring_eve",
		"sender_id": "florist",
		"sender_name": "花匠·杏儿",
		"title": "明日通知：春季花祭开幕！",
		"body": "亲爱的 {player_name}：\n\n明天（春 {festival_day} 日）就是一年一度的「春季花祭」啦！林间小站会挂满樱色彩旗，记得过来一起赏花、领节日花束与限定小礼哦。\n\n—— 杏儿",
		"season": "spring",
		"festival_eve_season": "spring",
		"min_day": 12,
		"reward_items": {"wildflower": 1},
	},
	{
		"id": "mail_fest_summer_eve",
		"sender_id": "angler",
		"sender_name": "钓客·柳叔",
		"title": "明日通知：夏夜镜湖灯会！",
		"body": "{player_name}：\n\n明天（夏 {festival_day} 日）镜湖浅滩要举办「夏夜灯会」啦！满湖荷灯随波漂流，晚风凉爽得很，别忘了过来乘凉打卡领礼物！\n\n—— 柳叔",
		"season": "summer",
		"festival_eve_season": "summer",
		"min_day": 10,
		"reward_items": {"bait": 3},
	},
	{
		"id": "mail_fest_autumn_eve",
		"sender_id": "blacksmith",
		"sender_name": "铁匠·阿锻",
		"title": "明日通知：风车集市丰收祭！",
		"body": "{player_name}：\n\n明天（秋 {festival_day} 日）风车集市举办「丰收祭」，把你最得意的收成带去逛一圈，还有丰收金杯和好礼等你拿！\n\n—— 阿锻",
		"season": "autumn",
		"festival_eve_season": "autumn",
		"min_day": 15,
		"reward_items": {"pumpkin_seed": 2},
	},
	{
		"id": "mail_fest_winter_eve",
		"sender_id": "yeti",
		"sender_name": "雪山雪怪·白团",
		"title": "明日通知：星光夜点灯",
		"body": "呜呜……你好呀 {player_name}：\n\n明天（冬 {festival_day} 日）星光山丘有「星光夜」。我提前在山下搓了雪球灯，如果能看见你带着热可可上来，我会很开心的。\n\n—— 白团",
		"season": "winter",
		"festival_eve_season": "winter",
		"min_day": 7,
		"reward_items": {"hot_cocoa": 1},
	},
	# --- Main Story Act & Bundle Celebration Letters ---
	{
		"id": "mail_bundle_first",
		"sender_id": "station_master",
		"sender_name": "老站长·周伯",
		"title": "礼堂里的星光亮起来了！",
		"body": "{player_name}：\n\n你真的办到了！昨晚风一吹，旧礼堂东角的花圃居然自己开出了向日葵，连空气都亮了几分。\n\n外公当年在《四季手账》里记过一句话——“人心聚起来，石头也会开花。”继续点亮剩下的四季心石吧，全山谷都在为你加油！\n\n—— 周伯",
		"min_bundles": 1,
		"reward_coins": 80,
	},
	{
		"id": "mail_act2_crisis",
		"sender_id": "station_master",
		"sender_name": "老站长·周伯",
		"title": "【第二幕】晴空收购团的来信",
		"body": "{player_name}，有点棘手的事情：\n\n晴空小镇的商行负责人昨天送来一份意向书，说只要旧礼堂还没完全恢复，就出高价买下来改建成中转货运仓。\n\n大伙儿心里都不舍得，却也担心山谷一直冷清下去。只要我们能再点亮更多心石、让邻里彼此的心更近，就一定能守住这里！\n\n—— 周伯",
		"min_bundles": 2,
		"set_flag": "act2_crisis_started",
		"reward_coins": 120,
	},
	{
		"id": "mail_bundle_four",
		"sender_id": "city_courier",
		"sender_name": "快递员·阿速",
		"title": "晴空小镇都在传你们山谷的事！",
		"body": "{player_name}：\n\n这周往山谷方向寄来的明信片翻了三倍！连镇上咖啡馆老板都在问“微风山谷是不是重新开张了”。\n\n照这个势头下去，收购团那边怕是得自己撤回报价咯！给你塞了杯冰爽咖啡提提神。\n\n—— 阿速",
		"min_bundles": 4,
		"reward_items": {"city_coffee": 2},
	},
	{
		"id": "mail_act3_train_return",
		"sender_id": "station_master",
		"sender_name": "老站长·周伯",
		"title": "【终章】蒸汽汽笛，就要重新响起了！",
		"body": "{player_name}：\n\n六枚四季心石全部点亮的那一刻，老站台的铁轨自己泛出了金光！铁路总局刚刚回电——下班蒸汽观光列车确定恢复停靠林间小站！\n\n我在外公遗物里找到了《四季手账》最后被封存的那一页。快去任务日志看看你的山谷复兴评定吧，全村都为你骄傲！\n\n—— 永远以你为荣的周伯",
		"min_bundles": 6,
		"set_flag": "act3_train_returned",
		"reward_coins": 500,
		"reward_items": {"festival_trophy": 1},
	},
	# --- NPC Heart-Level Letters (personal stories + recipes + gifts) ---
	{
		"id": "mail_companion_2h",
		"sender_id": "companion",
		"sender_name": "{companion_name}",
		"title": "一点私房点心",
		"body": "{player_name}：\n\n昨晚试着照梅婶的方子多烤了一份小茶点，第一个想到的就是你。今天有空的话，来庭院打个招呼吧？\n\n—— {companion_name}",
		"npc_id": "companion",
		"min_hearts": 2,
		"reward_items": {"floral_tea": 1, "honey_pastry": 1},
	},
	{
		"id": "mail_companion_4h",
		"sender_id": "companion",
		"sender_name": "{companion_name}",
		"title": "其实我以前一直挺怕孤单的",
		"body": "{player_name}：\n\n山谷很大，以前我常常一个人坐在樱树长椅上看天色暗下来。\n\n谢谢你来了这里，现在每天天刚亮我就开始期待听见你的脚步声。随信放了两颗向日葵种子，希望它们也像你一样明亮。\n\n—— {companion_name}",
		"npc_id": "companion",
		"min_hearts": 4,
		"reward_items": {"sunflower_seed": 3},
	},
	{
		"id": "mail_companion_6h",
		"sender_id": "companion",
		"sender_name": "{companion_name}",
		"title": "悄悄夹在信里的花瓣",
		"body": "{player_name}：\n\n如果你愿意的话，未来的春天、夏天、秋天、冬天，都让我陪你一起过吧。\n\n对了，风车集市有时能买到「心意花束」，听到这个消息的我莫名心跳好快呢……\n\n—— {companion_name}",
		"npc_id": "companion",
		"min_hearts": 6,
		"reward_items": {"wildflower": 3},
	},
	{
		"id": "mail_painter_2h",
		"sender_id": "painter",
		"sender_name": "画师·沈墨",
		"title": "旧画室里找到的颜料与咖啡",
		"body": "{player_name}：\n\n谢谢你上次陪我聊了那么久。其实我逃离城市画展，是因为不想再画违心的东西了。\n\n在溪谷遇到你之后，我终于又愿意拿起画笔。这是我最爱喝的镇上咖啡，分你一杯。\n\n—— 沈墨",
		"npc_id": "painter",
		"min_hearts": 2,
		"reward_items": {"city_coffee": 1},
	},
	{
		"id": "mail_painter_4h",
		"sender_id": "painter",
		"sender_name": "画师·沈墨",
		"title": "关于阿锻的悄悄话",
		"body": "{player_name}：\n\n闲聊小秘密：铁匠阿锻嘴上凶巴巴的，其实最喜欢金锭和香煎太阳蛋，每次看到我画的矿火速写都会偷偷笑。\n\n送你一幅小草稿兑换来的颜料礼金，创作顺利！\n\n—— 沈墨",
		"npc_id": "painter",
		"min_hearts": 4,
		"reward_coins": 60,
	},
	{
		"id": "mail_florist_2h",
		"sender_id": "florist",
		"sender_name": "花匠·杏儿",
		"title": "花房里多出来的种子",
		"body": "{player_name}：\n\n你的庭院越来越漂亮了！我替你留了几袋甜菜和草莓苗，浇水时别忘了和它们小声打招呼，花草听得见呢。\n\n—— 杏儿",
		"npc_id": "florist",
		"min_hearts": 2,
		"reward_items": {"strawberry_seed": 2},
	},
	{
		"id": "mail_florist_4h",
		"sender_id": "florist",
		"sender_name": "花匠·杏儿",
		"title": "暖阳葵花果挞的秘方",
		"body": "{player_name}：\n\n把向日葵花瓣晾干和果酱揉在一起烤，香气能飘半条街！我把做法誊下来寄给你，心情低落时烤一块立刻就好起来。\n\n—— 杏儿",
		"npc_id": "florist",
		"min_hearts": 4,
		"unlock_recipe": "sunflower_tart",
	},
	{
		"id": "mail_grandma_2h",
		"sender_id": "grandma",
		"sender_name": "茶点奶奶·梅婶",
		"title": "多喝热水，也多喝鲜鱼汤",
		"body": "孩子：\n\n天早晚凉，干农活回来喝一碗热腾腾的鲜鱼奶油烩汤最养人啦。我写好了方子，也顺手塞了两只土鸡蛋给你。\n\n—— 梅婶",
		"npc_id": "grandma",
		"min_hearts": 2,
		"unlock_recipe": "fish_chowder",
		"reward_items": {"egg": 2},
	},
	{
		"id": "mail_grandma_4h",
		"sender_id": "grandma",
		"sender_name": "茶点奶奶·梅婶",
		"title": "关于我家小孙子",
		"body": "{player_name}：\n\n其实我孙子前年去了远海工作，好久没回来过秋节了。幸好你常来院子里陪我说话，让老婆子觉得屋子又热热闹闹的。\n\n—— 梅婶",
		"npc_id": "grandma",
		"min_hearts": 4,
		"reward_items": {"pumpkin_soup": 1},
	},
	{
		"id": "mail_farmer_2h",
		"sender_id": "farmer",
		"sender_name": "农场姑娘·阿禾",
		"title": "祖传土壤配方分享",
		"body": "{player_name}：\n\n我一直以为守住农场只能靠硬扛，直到看你把每一寸土地都照料得这么温柔。这两份高级肥料拿去试试，祝你收获金星大南瓜！\n\n—— 阿禾",
		"npc_id": "farmer",
		"min_hearts": 2,
		"reward_items": {"quality_fertilizer": 2},
	},
	{
		"id": "mail_farmer_4h",
		"sender_id": "farmer",
		"sender_name": "农场姑娘·阿禾",
		"title": "今年秋天的南瓜一定很甜",
		"body": "{player_name}：\n\n这是我留给家里最饱满的南瓜种子。如果哪天你想扩大菜园，来找我一起规划田埂吧！\n\n—— 阿禾",
		"npc_id": "farmer",
		"min_hearts": 4,
		"reward_items": {"pumpkin_seed": 4, "retaining_soil": 2},
	},
	{
		"id": "mail_blacksmith_2h",
		"sender_id": "blacksmith",
		"sender_name": "铁匠·阿锻",
		"title": "多余的红铜矿",
		"body": "{player_name}：\n\n炉边清出几块多下来的红铜矿和煤炭，放着占地方，拿去熔炉练手吧。下次下矿记得多带点补血的汤。\n\n—— 阿锻",
		"npc_id": "blacksmith",
		"min_hearts": 2,
		"reward_items": {"copper_ore": 4, "coal": 4},
	},
	{
		"id": "mail_blacksmith_4h",
		"sender_id": "blacksmith",
		"sender_name": "铁匠·阿锻",
		"title": "关于我师父的那柄锻锤",
		"body": "{player_name}：\n\n其实我脾气硬，是因为总怕手艺不如师父。当年他为了抢修矿轨，把家族铜锤落在了矿洞深层……如果你哪天见到了，记得帮我留意一声。\n\n—— 阿锻",
		"npc_id": "blacksmith",
		"min_hearts": 4,
		"reward_items": {"iron_bar": 1},
	},
	{
		"id": "mail_angler_2h",
		"sender_id": "angler",
		"sender_name": "钓客·柳叔",
		"title": "镜湖大鱼的秘密",
		"body": "{player_name}：\n\n悄悄跟你说，镜湖晴天有时会冒出「黄金锦鲤」，溪流下雨天则是「大鲶鱼」和传说翠鳞鱼王的好时机。这把好鱼饵送你！\n\n—— 柳叔",
		"npc_id": "angler",
		"min_hearts": 2,
		"reward_items": {"bait": 8},
	},
	{
		"id": "mail_lumberjack_2h",
		"sender_id": "lumberjack",
		"sender_name": "樵夫·阿木",
		"title": "多砍的松木料",
		"body": "{player_name}：\n\n林子里昨夜吹倒一棵枯松，木质结实着呢。给你留了十块木料，搭箱子、做机器都用得上。\n\n—— 阿木",
		"npc_id": "lumberjack",
		"min_hearts": 2,
		"reward_items": {"wood": 12},
	},
	{
		"id": "mail_goblin_2h",
		"sender_id": "goblin",
		"sender_name": "蘑菇哥布林·咕噜",
		"title": "咕噜噜！亮晶晶的谢礼",
		"body": "好朋友 {player_name}：\n\n你从来不嫌弃咕噜住树洞里，咕噜好开心！捡到一颗亮蓝蓝的石头送给你，要藏好别让乌鸦叼走咯！\n\n—— 咕噜",
		"npc_id": "goblin",
		"min_hearts": 2,
		"reward_items": {"crystal_gem": 1, "mushroom_blue": 2},
	},
	{
		"id": "mail_skeleton_2h",
		"sender_id": "skeleton",
		"sender_name": "矿洞小骷髅·咔咔",
		"title": "咔咔！矿洞护身符",
		"body": "{player_name}：\n\n跟你切磋真痛快！这是我在 10 层矿脉缝里摸到的晶球，拿去铁匠铺说不定能砸出好宝贝！\n\n—— 咔咔",
		"npc_id": "skeleton",
		"min_hearts": 2,
		"reward_items": {"geode": 2},
	},
	{
		"id": "mail_city_grocer_2h",
		"sender_id": "city_grocer",
		"sender_name": "杂货店长·小城",
		"title": "小镇店长的新品试喝",
		"body": "{player_name}：\n\n你带进城里的山谷蔬果卖得特别火！寄你一份我特调的浓缩咖啡配方，跑大地图再也不嫌腿酸啦。\n\n—— 小城",
		"npc_id": "city_grocer",
		"min_hearts": 2,
		"reward_items": {"city_coffee": 2},
	},
	{
		"id": "mail_city_courier_2h",
		"sender_id": "city_courier",
		"sender_name": "快递员·阿速",
		"title": "加急谢谢信！",
		"body": "{player_name}：\n\n多亏你按时帮我准备木艺礼盒，客户给我发了五星好评！分你一半小费，下次有单子我还第一个通知你。\n\n—— 阿速",
		"npc_id": "city_courier",
		"min_hearts": 2,
		"reward_coins": 75,
	},
	{
		"id": "mail_yeti_2h",
		"sender_id": "yeti",
		"sender_name": "雪山雪怪·白团",
		"title": "雪人做的小饼干",
		"body": "{player_name}：\n\n山下的人以前看见我就跑，只有你愿意陪我滑雪还跟我打招呼。冬天冷，多喝热可可呀。\n\n—— 白团",
		"npc_id": "yeti",
		"min_hearts": 2,
		"reward_items": {"hot_cocoa": 2},
	},
	{
		"id": "mail_wenjing_1",
		"sender_id": "wenjing",
		"sender_name": "手账旅人·文静",
		"title": "镜湖边刚写下的第一页",
		"body": "{player_name}：\n\n嗨！我背着小本子逛到镜湖浅滩啦，今天水光亮晶晶的，裙摆被风吹起来像一朵晃动的云。\n\n顺手塞了两瓶鲜牛奶和野花给你——要是你在灶台边试出桂花珍珠奶茶，记得留我半杯呀！\n\n—— 文静",
		"min_day": 2,
		"reward_items": {"milk": 2, "wildflower": 2},
	},
	{
		"id": "mail_wenjing_2",
		"sender_id": "wenjing",
		"sender_name": "手账旅人·文静",
		"title": "风里的梧桐和桂花香",
		"body": "{player_name}：\n\n下午经过花谷，风忽然带着一点甜甜的桂花香，让我一下子想起以前走过的那条长长的梧桐树荫。\n\n傍晚河面亮起一盏盏暖黄灯火的时候，总觉得走慢一点也没关系。\n\n—— 文静",
		"npc_id": "wenjing",
		"min_hearts": 2,
		"reward_items": {"wildflower": 2},
	},
	{
		"id": "mail_wenjing_3",
		"sender_id": "wenjing",
		"sender_name": "手账旅人·文静",
		"title": "甜度刚好的备忘录",
		"body": "{player_name}：\n\n偷偷记了一笔：今天的好心情，一半是奶茶给的，一半是你给的。\n\n手账这页的页脚我只写了五个字——且行且珍惜。希望我们一直都这么轻松又开心。\n\n—— 文静",
		"npc_id": "wenjing",
		"min_hearts": 4,
		"reward_items": {"milk_tea": 1},
	},
	{
		"id": "mail_wenjing_4",
		"sender_id": "wenjing",
		"sender_name": "手账旅人·文静",
		"title": "星光长椅一直留给你",
		"body": "{player_name}：\n\n那天在星光山丘听风吹过草坪，我觉得整座山谷都把那一刻替我们收好了。\n\n往后不管哪一天、什么天气，只要想歇脚了，随时来长椅旁坐一会儿吧。我把那一页夹在最显眼的地方了。\n\n—— 文静",
		"npc_id": "wenjing",
		"min_hearts": 6,
		"require_flag": "wenjing_m4_done",
		"reward_items": {"honey_pastry": 1},
	},
]


static func get_letter(mail_id: String) -> Dictionary:
	for m in LETTERS:
		if str(m["id"]) == mail_id:
			var resolved: Dictionary = m.duplicate(true)
			var f_season := str(resolved.get("festival_eve_season", ""))
			if not f_season.is_empty():
				var f_day: int = GameState.get_festival_day(f_season)
				if f_day > 0:
					resolved["min_day"] = maxi(1, f_day - 1)
					resolved["body"] = str(resolved.get("body", "")).replace("{festival_day}", str(f_day))
			return resolved
	return {}


static func is_eligible(m: Dictionary, gs: Node) -> bool:
	var season_req := str(m.get("season", ""))
	if not season_req.is_empty() and str(gs.current_season) != season_req:
		return false
	var f_season := str(m.get("festival_eve_season", ""))
	if not f_season.is_empty():
		var f_day := int(gs.get_festival_day(f_season))
		if f_day <= 0 or int(gs.current_day) < maxi(1, f_day - 1):
			return false
	elif m.has("min_day"):
		var total_day := int(gs.current_day) + (int(gs.current_year) - 1) * 112
		if not season_req.is_empty():
			if int(gs.current_day) < int(m["min_day"]):
				return false
		elif total_day < int(m["min_day"]):
			return false
	if m.has("min_bundles"):
		if (gs.bundles_completed as Array).size() < int(m["min_bundles"]):
			return false
	if m.has("npc_id") and m.has("min_hearts"):
		if int(gs.get_npc_hearts(str(m["npc_id"]))) < int(m["min_hearts"]):
			return false
	var req_flag := str(m.get("require_flag", ""))
	if not req_flag.is_empty() and not bool(gs.get_flag(req_flag, false)):
		return false
	return true
