extends Node

signal state_changed
signal affection_changed(new_value: int)
signal wenjing_moment_requested
signal inventory_changed(item_id: String, count: int)
signal toast_requested(text: String)
signal season_changed(new_season: String)
signal weather_changed(new_weather: String)
signal farm_changed
signal date_changed(year: int, season: String, day: int)
signal tool_changed(tool_id: String)
signal outfit_changed
signal coins_changed(new_coins: int)
signal codex_changed
signal clock_changed(minutes: int)
signal fullness_changed(value: float)
signal energy_changed(value: float, max_value: float)
signal day_started(report: Dictionary)
signal passed_out(gold_lost: int)
signal skill_changed(skill_id: String, level: int, xp: int)
signal friendship_changed(npc_id: String, points: int, hearts: int)
signal quest_completed(quest: Dictionary)
signal health_changed(value: float, max_value: float)
signal bundle_completed(bundle_id: String)
signal tools_changed
signal accessibility_changed
const ACCESSIBILITY_SETTINGS_PATH := "user://cozy_zone_accessibility.json"
const BASE_GREENHOUSE_SLOTS := 12
const INDOOR_TRAY_PLOTS: Array[String] = ["indoor_tray_1", "indoor_tray_2", "indoor_tray_3"]
const STARTER_GREENHOUSE_PLOTS: Array[String] = ["yard_plot_carrot", "yard_plot_cabbage", "yard_plot_pumpkin", "yard_plot_sunflower"]
const MATURE_SEASON_GRACE_DAYS := 3
const GAME_TITLE := "Cozy Zone"
const DEFAULT_BOY_NAME := "林阳"
const DEFAULT_GIRL_NAME := "苏晴"
const SEASONS: Array[String] = ["spring", "summer", "autumn", "winter"]
const DAYS_PER_SEASON := 28
const DAY_DURATION_SEC := 12.0
# --- Stardew-style day clock ---------------------------------------------
const CLOCK_START_MINUTES := 6 * 60          # 6:00 AM
const CLOCK_END_MINUTES := 26 * 60           # 2:00 AM next day
const CLOCK_TICK_MINUTES := 10
const REAL_SECONDS_PER_CLOCK_TICK := 6.0     # 20 in-game hours = 12 real minutes
const WEEKDAY_NAMES: Array[String] = ["周一", "周二", "周三", "周四", "周五", "周六", "周日"]
const MAX_HEALTH := 100.0
const StoryEventCatalog := preload("res://scripts/utils/story_event_catalog.gd")
const ValleyRoutinesService := preload("res://scripts/utils/valley_routines_service.gd")
const MAX_ENERGY := 270.0
const ENERGY_COLLAPSE := -15.0
const PASS_OUT_GOLD_CAP := 1000
const SKILL_NAMES := {
	"farming": "耕种", "mining": "采矿", "foraging": "采集", "fishing": "钓鱼", "combat": "战斗",
}
const SKILL_XP_THRESHOLDS: Array[int] = [0, 100, 380, 770, 1300, 2150, 3300, 4800, 6900, 10000, 15000]
const SKILL_MAX_LEVEL := 10
const HOTBAR_SIZE := 4
const MAX_TRACKED_MINE_FLOORS := 64
const FRIENDSHIP_PER_HEART := 250
const FRIENDSHIP_MAX_HEARTS := 10
# Fallback gift order when the NPC has no loved item in the bag. Shared with the
# dedicated server's gift handler so both sides pick the same item.
const GIFT_CANDIDATES := [
	"wildflower", "apple_berry", "honey_pastry", "floral_tea", "carrot", "cabbage",
	"pumpkin", "sunflower", "fish", "mushroom_red", "mushroom_blue", "wood", "rock",
]
const NPC_DISPLAY_NAMES := {
	"blacksmith": "铁匠阿锻", "skeleton": "矿洞咔咔", "goblin": "蘑菇咕噜",
	"lumberjack": "樵夫阿木", "angler": "钓客柳叔", "station_master": "站长",
	"painter": "画家", "florist": "花匠", "grandma": "梅婶", "companion": "伙伴",
	"farmer": "农场姑娘阿禾",
	# 晴空小镇与滑雪场的三位可赠礼 NPC：缺了这三项时 get_npc_name() 会把英文
	# actor_id 直接写进送礼弹条（「把喜欢的山野花送给city_grocer」）。
	"city_grocer": "杂货店长小城", "city_courier": "快递员阿速", "yeti": "雪怪白团",
	"wenjing": "手账旅人文静",
}
const NPC_LOVED_GIFTS := {
	"blacksmith": ["iron_ore", "gold_ore", "crystal_gem"],
	"angler": ["fish", "seashell", "starfish"],
	"florist": ["wildflower", "floral_tea"],
	"grandma": ["honey_pastry", "floral_tea", "apple_berry"],
	"painter": ["wildflower", "season_sketch"],
	"lumberjack": ["wood", "mushroom_red"],
	"goblin": ["mushroom_blue", "mushroom_red"],
	"station_master": ["valley_postcard", "city_coffee"],
	"skeleton": ["crystal_gem"],
	"companion": ["wildflower", "honey_pastry", "floral_tea"],
	"farmer": ["carrot", "sunflower", "honey_pastry"],
	"city_grocer": ["city_coffee", "wheat", "pumpkin"],
	"city_courier": ["town_crate_gift", "city_coffee", "valley_postcard"],
	"yeti": ["ski_medal", "apple_berry", "mushroom_stew"],
	"wenjing": ["milk_tea", "honey_pastry", "strawberry", "floral_tea", "wildflower"],
}
# Completed commissions kept as journal history (oldest dropped first).
const MAX_QUEST_HISTORY := 24

const QUEST_TEMPLATES := [
	{"type": "ship", "title": "周伯的车站补给", "requester": "老站长·周伯", "requester_id": "station_master", "flavor": "候车亭茶水间快见底了，能帮忙出货几件新鲜山谷特产吗？", "target": 6, "unit": "件物产", "coins": 90, "item": "carrot_seed", "amount": 2},
	{"type": "ship", "title": "小城的橱窗上新", "requester": "杂货店长·小城", "requester_id": "city_grocer", "flavor": "晴空小镇的客人都在点名找微风山谷的好货，多出点货吧！", "target": 5, "unit": "件物产", "coins": 95, "item": "city_coffee", "amount": 1},
	{"type": "ship", "title": "阿速的加急货箱", "requester": "快递员·阿速", "requester_id": "city_courier", "flavor": "今天有一批乡村礼盒要打包发进城，拜托帮我凑齐货源！", "target": 4, "unit": "件物产", "coins": 85, "item": "parsnip_seed", "amount": 3},
	{"type": "harvest", "title": "梅婶的鲜蔬浓汤", "requester": "茶点奶奶·梅婶", "requester_id": "grandma", "flavor": "厨房里少了点刚摘下来的嫩菜，摘几份给我熬汤吧！", "target": 2, "unit": "份作物", "coins": 75, "item": "cabbage_seed", "amount": 2},
	{"type": "harvest", "title": "阿禾的田园巡查", "requester": "农场姑娘·阿禾", "requester_id": "farmer", "flavor": "一起比比看谁今天的收成更水灵，收获完记得找我记分！", "target": 2, "unit": "份作物", "coins": 80, "item": "quality_fertilizer", "amount": 1},
	{"type": "harvest", "title": "杏儿的花露试炼", "requester": "花匠·杏儿", "requester_id": "florist", "flavor": "想试着把新鲜蔬菜和花瓣混着做香露，能帮我收获一点吗？", "target": 2, "unit": "份作物", "coins": 80, "item": "sunflower_seed", "amount": 2},
	{"type": "chop", "title": "阿木的修桥木料", "requester": "樵夫·阿木", "requester_id": "lumberjack", "flavor": "溪谷边有块护栏松动了，帮忙去松林伐棵树补点木料！", "target": 1, "unit": "棵大树", "coins": 80, "item": "wood", "amount": 6},
	{"type": "chop", "title": "梅婶的壁炉柴火", "requester": "茶点奶奶·梅婶", "requester_id": "grandma", "flavor": "夜里山谷起了凉风，帮忙准备点结实的柴火暖暖屋子。", "target": 1, "unit": "棵大树", "coins": 75, "item": "honey_pastry", "amount": 1},
	{"type": "chop", "title": "阿锻的风箱木框", "requester": "铁匠·阿锻", "requester_id": "blacksmith", "flavor": "炉边木架有点烤焦了，砍棵树给我换根新梁木！", "target": 1, "unit": "棵大树", "coins": 90, "item": "coal", "amount": 3},
	{"type": "fish", "title": "柳叔的鱼篓", "requester": "钓客·柳叔", "requester_id": "angler", "flavor": "老夫今天光顾着打盹啦，帮我去溪边或镜湖钓条鲜鱼交差吧！", "target": 1, "unit": "条鱼", "coins": 85, "item": "bait", "amount": 3},
	{"type": "fish", "title": "咕噜的河鲜加餐", "requester": "蘑菇哥布林·咕噜", "requester_id": "goblin", "flavor": "咕噜噜！好想尝尝亮晶晶的小鱼干，钓到一条就给你发大奖励！", "target": 1, "unit": "条鱼", "coins": 85, "item": "mushroom_blue", "amount": 2},
	{"type": "fish", "title": "白团的雪山鱼汤", "requester": "雪山雪怪·白团", "requester_id": "yeti", "flavor": "白团在雪山上从来没见过活蹦乱跳的鱼呢，好想看一条呀。", "target": 1, "unit": "条鱼", "coins": 95, "item": "hot_cocoa", "amount": 1},
	{"type": "mine", "title": "阿锻的矿石样本", "requester": "铁匠·阿锻", "requester_id": "blacksmith", "flavor": "最近想试试新的锻造配比，帮我去砸两块矿岩取点样本。", "target": 2, "unit": "处矿岩", "coins": 95, "item": "iron_ore", "amount": 2},
	{"type": "mine", "title": "咔咔的清障巡逻", "requester": "矿洞小骷髅·咔咔", "requester_id": "skeleton", "flavor": "咔咔！矿口又滚下几块大石头挡路啦，帮忙挥镐敲碎吧！", "target": 2, "unit": "处矿岩", "coins": 90, "item": "geode", "amount": 1},
	{"type": "mine", "title": "沈墨的矿物颜料", "requester": "画师·沈墨", "requester_id": "painter", "flavor": "听说矿岩里研碎的石粉能调出最通透的灰蓝色，拜托帮我采点。", "target": 2, "unit": "处矿岩", "coins": 95, "item": "crystal_gem", "amount": 1},
	{"type": "gift", "title": "友情的问候", "requester": "花匠·杏儿", "requester_id": "florist", "flavor": "把一朵花或一份小礼物送给任意一位邻居，让今天变得更温柔吧！", "target": 1, "unit": "份礼物", "coins": 65, "item": "wildflower", "amount": 2},
	{"type": "gift", "title": "传递山谷温度", "requester": "老站长·周伯", "requester_id": "station_master", "flavor": "大伙儿平时都忙着各自的小日子，你去送份小礼替大家联络感情呗。", "target": 1, "unit": "份礼物", "coins": 70, "item": "floral_tea", "amount": 1},
	{"type": "gift", "title": "晴空人情调研", "requester": "快递员·阿速", "requester_id": "city_courier", "flavor": "替我试试看山谷里哪位邻里最爱收惊喜礼物，回头写进我的派件日记！", "target": 1, "unit": "份礼物", "coins": 70, "item": "city_coffee", "amount": 1},
]

const SPECIAL_STORY_QUESTS := [
	{"id": "sq_zhou_watch", "title": "【剧情】周伯的旧怀表", "npc": "老站长·周伯", "desc": "与周伯达到 2 心，听他讲述最后一班蒸汽列车的往事并点亮至少 1 枚心石。"},
	{"id": "sq_shen_sketch", "title": "【剧情】沈墨的四季写生", "npc": "画师·沈墨", "desc": "在溪流花谷把旧站台明信片拿给沈墨看，帮助他找回动笔的初心。"},
	{"id": "sq_forge_hammer", "title": "【剧情】阿锻的赤铜锻锤", "npc": "铁匠·阿锻", "desc": "深入松林矿洞到达 5 层以上，并将阿锻的好感度提升至 4 心了解师父旧事。"},
	{"id": "sq_xinger_flower", "title": "【剧情】杏儿的星露花束", "npc": "花匠·杏儿", "desc": "将杏儿好感度提升至 4 心并收到她寄来的《暖阳葵花果挞》秘方信件。"},
	{"id": "sq_yeti_soup", "title": "【剧情】白团的山下暖汤", "npc": "雪山雪怪·白团", "desc": "带一份暖呼呼的料理前往云顶滑雪场送给白团，成为雪山守护者的朋友。"},
]
const MACHINE_ITEMS: Array[String] = [
	"furnace", "keg", "preserves_jar", "sprinkler", "scarecrow", "wood_chest",
	"mayo_machine", "cheese_press", "loom", "bee_house", "seed_maker", "quality_sprinkler",
	"decor_bookshelf", "decor_plant_fern", "decor_fireplace", "decor_plush_bear",
	"decor_lamp_warm", "decor_rug_floral", "decor_painting_valley", "decor_aquarium",
]
const FERTILIZER_DEFS := {
	"speed_gro": {"name": "生长激素", "price": 12, "desc": "每日35%概率额外加速1阶段"},
	"retaining_soil": {"name": "保湿土壤", "price": 10, "desc": "次日50%概率保持湿润免浇水"},
	"quality_fertilizer": {"name": "高级肥料", "price": 15, "desc": "收获银/金质作物概率+25%"},
}
const FARM_GRID_SIZE := Vector2(32.0, 24.0)
const MAX_FREE_TILLED_PLOTS := 180
const ARTISAN_CROPS: Array[String] = [
	"carrot", "cabbage", "pumpkin", "sunflower", "beetroot", "cauliflower",
	"kale", "parsnip", "potato", "radish", "wheat",
	"strawberry", "garlic", "blueberry", "melon", "tomato", "corn",
	"cranberry", "eggplant", "yam",
]
const CRAFT_RECIPES := [
	{"id": "furnace", "name": "熔炉", "cost": {"rock": 20, "wood": 5}, "desc": "把铜/铁/金/铱矿熔炼成金属锭"},
	{"id": "keg", "name": "酿造桶", "cost": {"wood": 30, "iron_ore": 5}, "desc": "把作物酿成高价葡萄酒（3天）"},
	{"id": "preserves_jar", "name": "腌制罐", "cost": {"wood": 20, "rock": 10}, "desc": "把作物腌成果酱（2天）"},
	{"id": "sprinkler", "name": "洒水器", "cost": {"iron_ore": 2, "crystal_gem": 1}, "desc": "每天清晨自动浇灌附近苗床"},
	{"id": "scarecrow", "name": "稻草人", "cost": {"wood": 10, "wildflower": 3}, "desc": "守护田园的可爱装饰"},
	{"id": "wood_chest", "name": "储物木箱", "cost": {"wood": 25}, "desc": "放在庭院或室内，提供 24 格独立储物与快速堆叠"},
	{"id": "speed_gro", "name": "生长激素", "cost": {"wood": 3, "apple_berry": 2}, "desc": "施于耕地，每日35%概率额外加速1阶段"},
	{"id": "retaining_soil", "name": "保湿土壤", "cost": {"rock": 4, "wildflower": 2}, "desc": "施于耕地，次日50%概率保持湿润免浇水"},
	{"id": "quality_fertilizer", "name": "高级肥料", "cost": {"wood": 4, "fish": 1}, "desc": "施于耕地，收获银/金质作物概率+25%"},
	{"id": "mayo_machine", "name": "蛋黄酱机", "cost": {"wood": 15, "rock": 15, "copper_ore": 2}, "desc": "把鸡蛋加工成蛋黄酱（1天）"},
	{"id": "cheese_press", "name": "奶酪压机", "cost": {"wood": 25, "rock": 20, "iron_ore": 2}, "desc": "把鲜牛奶压制成奶酪（1天）"},
	{"id": "loom", "name": "织布机", "cost": {"wood": 30, "wildflower": 5, "iron_ore": 2}, "desc": "把软羊毛织成布匹（1天）"},
	{"id": "bee_house", "name": "蜂箱", "cost": {"wood": 25, "coal": 4, "iron_ore": 2}, "desc": "非冬季每3天自动产出野蜂蜜"},
	{"id": "seed_maker", "name": "种子制造机", "cost": {"wood": 20, "coal": 5, "gold_ore": 1}, "desc": "将任意作物转换为2份同种种子"},
	{"id": "quality_sprinkler", "name": "高级洒水器", "cost": {"iron_bar": 1, "gold_bar": 1, "crystal_gem": 1}, "desc": "清晨自动浇灌大范围（96px）苗床"},
	{"id": "bait", "name": "鱼饵", "cost": {"wood": 1, "apple_berry": 1}, "desc": "垂钓时自动消耗，加快咬钩并提升宝箱概率"},
	{"id": "glow_ring", "name": "微光戒指", "cost": {"copper_bar": 2, "crystal_gem": 1}, "desc": "装备后在矿洞中扩大照明范围"},
	{"id": "ruby_ring", "name": "红宝石戒指", "cost": {"gold_bar": 2, "crystal_gem": 1}, "desc": "装备后战斗攻击力 +15%"},
	{"id": "leather_boots", "name": "皮革长靴", "cost": {"wool": 4, "wood": 5}, "desc": "装备后防御 +2，移动更轻快"},
	{"id": "starlight_ring", "name": "星光求婚戒", "cost": {"gold_bar": 2, "crystal_gem": 2, "iridium_bar": 1}, "desc": "在 8 心恋人关系下赠予伙伴，结为相守一生的伴侣"},
	{"id": "town_crate_gift", "name": "手作木艺礼盒", "cost": {"wood": 3}, "desc": "城乡快递的订单：交给快递站换 35 金币（出货箱只给 20）"},
]
const MACHINE_DEFS := {
	"furnace": {"name": "熔炉", "sprite": "res://assets/sprites/props/machines/furnace.png", "kind": "processor"},
	"keg": {"name": "酿造桶", "sprite": "res://assets/sprites/props/machines/keg.png", "kind": "processor"},
	"preserves_jar": {"name": "腌制罐", "sprite": "res://assets/sprites/props/machines/preserves_jar.png", "kind": "processor"},
	"sprinkler": {"name": "洒水器", "sprite": "res://assets/sprites/props/machines/sprinkler.png", "kind": "sprinkler"},
	"scarecrow": {"name": "稻草人", "sprite": "res://assets/sprites/props/machines/scarecrow.png", "kind": "decor"},
	"wood_chest": {"name": "储物木箱", "sprite": "res://assets/sprites/props/sunnyside/chest_closed.png", "kind": "storage"},
	"mayo_machine": {"name": "蛋黄酱机", "sprite": "res://assets/sprites/props/machines/mayo_machine.png", "kind": "processor"},
	"cheese_press": {"name": "奶酪压机", "sprite": "res://assets/sprites/props/machines/cheese_press.png", "kind": "processor"},
	"loom": {"name": "织布机", "sprite": "res://assets/sprites/props/machines/loom.png", "kind": "processor"},
	"bee_house": {"name": "蜂箱", "sprite": "res://assets/sprites/props/machines/bee_house.png", "kind": "auto"},
	"seed_maker": {"name": "种子制造机", "sprite": "res://assets/sprites/props/machines/seed_maker.png", "kind": "processor"},
	"quality_sprinkler": {"name": "高级洒水器", "sprite": "res://assets/sprites/props/machines/quality_sprinkler.png", "kind": "sprinkler"},
	"decor_bookshelf": {"name": "橡木书架", "sprite": "res://assets/sprites/interior/furniture/decor_bookshelf.png", "kind": "furniture"},
	"decor_plant_fern": {"name": "翠蕨盆栽", "sprite": "res://assets/sprites/interior/furniture/decor_plant_fern.png", "kind": "furniture"},
	"decor_fireplace": {"name": "暖炉壁炉", "sprite": "res://assets/sprites/interior/furniture/decor_fireplace.png", "kind": "furniture"},
	"decor_plush_bear": {"name": "软绒小熊", "sprite": "res://assets/sprites/interior/furniture/decor_plush_bear.png", "kind": "furniture"},
	"decor_lamp_warm": {"name": "暖光落地灯", "sprite": "res://assets/sprites/interior/furniture/decor_lamp_warm.png", "kind": "furniture"},
	"decor_rug_floral": {"name": "碎花织毯", "sprite": "res://assets/sprites/interior/furniture/decor_rug_floral.png", "kind": "furniture"},
	"decor_painting_valley": {"name": "溪谷油画", "sprite": "res://assets/sprites/interior/furniture/decor_painting_valley.png", "kind": "furniture"},
	"decor_aquarium": {"name": "迷你鱼缸", "sprite": "res://assets/sprites/interior/furniture/decor_aquarium.png", "kind": "furniture"},
}
const FESTIVALS := {
	"spring": {"day": 13, "name": "春季花祭", "scene": "station_path", "gift": "floral_tea", "desc": "林间小站摆满山花与茶点"},
	"summer": {"day": 11, "name": "夏夜灯会", "scene": "mirror_lake", "gift": "starfish", "desc": "镜湖岸边点亮一盏盏河灯"},
	"autumn": {"day": 16, "name": "丰收祭", "scene": "windmill_market", "gift": "farm_basket", "desc": "风车集市堆满新收的麦穗与南瓜"},
	"winter": {"day": 8, "name": "星光夜", "scene": "starlight_hill", "gift": "starlight_lantern", "desc": "星光山丘的夜空亮起漫天灯火"},
}

static func get_festival_info(season: String) -> Dictionary:
	return FESTIVALS.get(season, {})

static func get_festival_day(season: String) -> int:
	var info: Dictionary = FESTIVALS.get(season, {})
	return int(info.get("day", 0))
const STARTER_COOK_RECIPES: Array[String] = ["fried_egg", "mushroom_stew", "honey_pastry", "floral_tea", "milk_tea", "triple_espresso", "spicy_eel", "seafoam_pudding", "miners_treat"]
const COOK_RECIPES := [
	{"id": "fried_egg", "name": "香煎太阳蛋", "cost": {"egg": 1, "milk": 1}, "energy": 60},
	{"id": "mushroom_stew", "name": "鲜菇奶香浓汤", "cost": {"mushroom_red": 1, "mushroom_blue": 1, "milk": 1}, "energy": 90},
	{"id": "honey_pastry", "name": "暖心蜂蜜茶点", "cost": {"wheat": 1, "egg": 1, "apple_berry": 1}, "energy": 45},
	{"id": "floral_tea", "name": "清香花草茶", "cost": {"wildflower": 2, "wheat": 1}, "energy": 35},
	{"id": "milk_tea", "name": "桂花珍珠奶茶", "cost": {"milk": 1, "wildflower": 1}, "energy": 75, "desc": "半糖温热的桂花珍珠奶茶，文静最爱的味道"},
	{"id": "pumpkin_soup", "name": "金秋南瓜浓汤", "cost": {"pumpkin": 1, "milk": 1}, "energy": 110, "tv_unlock": true},
	{"id": "glazed_carrot", "name": "蜜汁烤胡萝卜", "cost": {"carrot": 2, "apple_berry": 1}, "energy": 75, "tv_unlock": true},
	{"id": "fish_chowder", "name": "鲜鱼奶油烩汤", "cost": {"fish": 1, "potato": 1, "milk": 1}, "energy": 125, "tv_unlock": true},
	{"id": "sunflower_tart", "name": "暖阳葵花果挞", "cost": {"sunflower": 1, "wheat": 1, "egg": 1}, "energy": 95, "tv_unlock": true},
	{"id": "triple_espresso", "name": "三倍浓缩咖啡", "cost": {"city_coffee": 2}, "energy": 45, "buff": {"speed": 0.25, "duration": 180.0}},
	{"id": "spicy_eel", "name": "香辣熔岩鳗", "cost": {"lava_eel": 1, "garlic": 1}, "energy": 115, "buff": {"speed": 0.20, "luck": 0.08, "duration": 240.0}},
	{"id": "seafoam_pudding", "name": "海浪布丁", "cost": {"fish": 2, "milk": 1}, "energy": 95, "buff": {"fishing": 2.0, "duration": 240.0}},
	{"id": "miners_treat", "name": "矿工能量餐", "cost": {"potato": 2, "milk": 1}, "energy": 105, "buff": {"mining": 2.0, "defense": 2.0, "duration": 240.0}},
]
const BUNDLE_DEFS := [
	{
		"id": "spring_crops", "name": "春季作物包", "room": "储藏室",
		"requires": {"carrot": 1, "cabbage": 1, "cauliflower": 1, "parsnip": 1},
		"coins": 300, "item": "pumpkin_seed", "amount": 3,
		"unlock": "greenhouse", "unlock_desc": "解锁四季温室（全图冬季可种植）",
	},
	{
		"id": "mining", "name": "矿工的工具包", "room": "锅炉房",
		"requires": {"rock": 10, "iron_ore": 5, "crystal_gem": 1},
		"coins": 500, "item": "gold_ore", "amount": 3,
		"unlock": "minecart", "unlock_desc": "矿车特快养护（矿石售价与掉落加成）",
	},
	{
		"id": "fishing", "name": "河畔鱼篓", "room": "鱼缸房",
		"requires": {"fish": 3, "seashell": 2, "starfish": 1},
		"coins": 400, "item": "crystal_gem", "amount": 1,
		"unlock": "panning", "unlock_desc": "河岸淘金祝福（渔获售价 +15%）",
	},
	{
		"id": "forage", "name": "森林采集包", "room": "工艺室",
		"requires": {"wildflower": 5, "mushroom_red": 3, "mushroom_blue": 3, "apple_berry": 3},
		"coins": 350, "item": "starlight_lantern", "amount": 1,
		"unlock": "quarry_bridge", "unlock_desc": "古道采石桥修缮（林间采集加成）",
	},
	{
		"id": "artisan", "name": "工艺工坊包", "room": "工坊厅",
		"requires": {"mayonnaise": 1, "cheese": 1, "wild_honey": 1, "cloth": 1},
		"coins": 600, "item": "quality_sprinkler", "amount": 2,
		"unlock": "artisan_bonus", "unlock_desc": "全品类工坊加工售价额外 +10%",
	},
	{
		"id": "vault", "name": "金库筹建包", "room": "金库室",
		"requires": {"gold_bar": 2, "iridium_bar": 1, "crystal_gem": 2},
		"coins": 1200, "item": "starlight_ring", "amount": 1,
		"unlock": "deluxe_valley", "unlock_desc": "豪华家居 8 折 + 全村友情祝福 +50",
	},
]
const NPC_DISLIKED_GIFTS := {
	"blacksmith": ["wildflower"],
	"angler": ["rock", "coal"],
	"florist": ["rock", "coal", "slime_gel"],
	"grandma": ["rock", "coal"],
	"painter": ["rock", "coal"],
	"lumberjack": ["crystal_gem"],
	"goblin": ["rock"],
	"station_master": ["rock", "coal"],
	"skeleton": ["wildflower"],
	"companion": ["rock", "coal"],
	"farmer": ["rock", "coal"],
	"city_grocer": ["rock", "coal"],
	"city_courier": ["rock", "coal"],
	"yeti": ["rock", "coal"],
}
const FARMHOUSE_UPGRADES := {
	2: {"name": "温馨二居农舍", "coins": 500, "cost": {"wood": 30}, "perk": "料理体力恢复 +15%"},
	3: {"name": "阳光庄园宅邸", "coins": 1500, "cost": {"wood": 60, "iron_bar": 10}, "perk": "料理体力恢复 +30% · 冬季作物保温"},
}
const FARM_BUILDING_DEFS := {
	"silo": {"name": "牧草筒仓", "coins": 300, "cost": {"wood": 20, "rock": 15}, "perk": "蛋/奶/羊毛售价永久 +25%"},
	"greenhouse": {"name": "四季温室", "coins": 1200, "cost": {"wood": 40, "iron_bar": 10, "crystal_gem": 3}, "perk": "全图耕地无视季节、冬季照常生长"},
	"coop_deluxe": {"name": "豪华禽畜棚", "coins": 800, "cost": {"wood": 35, "iron_bar": 5}, "perk": "畜牧加工品售价永久 +20%"},
}
const FURNITURE_CATALOG := [
	{"id": "decor_bookshelf", "price": 120, "desc": "装满故事书的温暖橡木书架"},
	{"id": "decor_plant_fern", "price": 80, "desc": "四季常青的陶盆蕨类绿植"},
	{"id": "decor_fireplace", "price": 260, "desc": "柴火噼啪作响的石砌暖炉"},
	{"id": "decor_plush_bear", "price": 110, "desc": "系着红丝带的软绒抱抱熊"},
	{"id": "decor_lamp_warm", "price": 140, "desc": "散发琥珀色柔光的黄铜落地灯"},
	{"id": "decor_rug_floral", "price": 100, "desc": "手作碎花流苏棉麻地毯"},
	{"id": "decor_painting_valley", "price": 180, "desc": "描绘星谷晴空的装裱油画"},
	{"id": "decor_aquarium", "price": 240, "desc": "养着珊瑚与小金鱼的迷你鱼缸"},
]
const FamilyVisits := preload("res://scripts/utils/family_visits.gd")
const NPC_SCHEDULES := {
	"florist": {
		"home": "station_path",
		"afternoon_scene": "windmill_market", "afternoon_start": 720, "afternoon_end": 1020,
		"morning_act": "打理花摊", "afternoon_act": "集市卖鲜花", "evening_act": "浇花收摊",
	},
	"painter": {
		"home": "station_path",
		"morning_scene": "stream_valley", "morning_end": 720,
		"afternoon_scene": "mirror_lake", "afternoon_start": 720, "afternoon_end": 1020,
		"morning_act": "溪谷采风", "afternoon_act": "镜湖写生", "evening_act": "灯下调色",
	},
	"blacksmith": {
		"home": "windmill_market",
		"evening_scene": "station_path", "evening_start": 1050, "evening_end": 1260,
		"morning_act": "锻造农具", "afternoon_act": "淬火打铁", "evening_act": "社区茶叙",
	},
	"angler": {
		"home": "mirror_lake",
		"morning_scene": "stream_valley", "morning_end": 720,
		"morning_act": "溪边晨钓", "afternoon_act": "湖畔垂钓", "evening_act": "收竿看晚霞",
	},
	"wenjing": {
		"home": "mirror_lake",
		"morning_scene": "mirror_lake", "morning_end": 720,
		"afternoon_scene": "windmill_market", "afternoon_start": 720, "afternoon_end": 1020,
		"evening_scene": "starlight_hill", "evening_start": 1020, "evening_end": 1440,
		"morning_act": "湖畔写手账", "afternoon_act": "逛街寻奶茶", "evening_act": "长椅看星光",
	},
	"grandma": {
		"home": "cottage_yard",
		"afternoon_scene": "windmill_market", "afternoon_start": 780, "afternoon_end": 1020,
		"morning_act": "烘焙茶点", "afternoon_act": "集市采购", "evening_act": "庭前摇扇",
	},
	"companion": {
		"home": "cottage_yard",
		"afternoon_scene": "station_path", "afternoon_start": 780, "afternoon_end": 1020,
		"morning_act": "打理庭院", "afternoon_act": "散步看风景", "evening_act": "院门等你回家",
	},
	"farmer": {"home": "cottage_yard", "morning_act": "照料菜畦", "afternoon_act": "修剪花枝", "evening_act": "收拾农具"},
	"lumberjack": {"home": "whispering_woods", "morning_act": "巡林伐木", "afternoon_act": "打磨木料", "evening_act": "工坊歇息"},
	"goblin": {"home": "whispering_woods", "morning_act": "收集荧光菇", "afternoon_act": "摆弄奇货", "evening_act": "数亮晶晶"},
	"skeleton": {"home": "whispering_woods", "morning_act": "擦拭木剑", "afternoon_act": "守望矿洞", "evening_act": "矿口练剑"},
	"station_master": {"home": "station_path", "morning_act": "核对车次", "afternoon_act": "看守站台", "evening_act": "点亮站灯"},
	"city_grocer": {"home": "tiny_city", "morning_act": "冲泡手冲咖啡", "afternoon_act": "招呼小镇顾客", "evening_act": "盘点货架"},
	"city_courier": {"home": "tiny_city", "morning_act": "分拣快递", "afternoon_act": "骑车派件", "evening_act": "整理邮袋"},
	"yeti": {"home": "tiny_ski", "morning_act": "平整雪道", "afternoon_act": "巡视旗门", "evening_act": "堆雪人赏星"},
}
const NPC_BIRTHDAYS := {
	"blacksmith": ["spring", 12], "florist": ["spring", 8], "grandma": ["autumn", 3],
	"painter": ["summer", 20], "angler": ["summer", 5], "lumberjack": ["autumn", 18],
	"goblin": ["winter", 10], "station_master": ["winter", 22], "skeleton": ["autumn", 24],
	"companion": ["spring", 21], "farmer": ["spring", 16], "city_grocer": ["summer", 14],
	"city_courier": ["autumn", 9], "yeti": ["winter", 4],
}
const ENERGY_FOOD_RESTORE := {
	"mushroom_stew": 90,
	"fried_egg": 60,
	"honey_pastry": 45,
	"city_coffee": 30,
	"apple_berry": 15,
	"mushroom_red": 12,
	"mushroom_blue": 12,
	"floral_tea": 35,
	"milk_tea": 75,
	"pumpkin_soup": 110,
	"glazed_carrot": 75,
	"fish_chowder": 125,
	"sunflower_tart": 95,
	"triple_espresso": 45,
	"spicy_eel": 115,
	"seafoam_pudding": 95,
	"miners_treat": 105,
	"hot_cocoa": 70,
}
const SEASON_DURATION_SEC := float(DAYS_PER_SEASON) * DAY_DURATION_SEC
const SEASON_META := {
	"spring": {"name": "春季", "badge": "🌸 春季", "short": "🌸 春"},
	"summer": {"name": "夏季", "badge": "🌿 夏季", "short": "🌿 夏"},
	"autumn": {"name": "秋季", "badge": "🍁 秋季", "short": "🍁 秋"},
	"winter": {"name": "冬季", "badge": "❄️ 冬季", "short": "❄️ 冬"},
}
const WEATHERS: Array[String] = ["sunny", "overcast", "rainy", "thunderstorm", "light_snow", "heavy_snow"]
const WEATHER_META := {
	"sunny": {"name": "晴天", "badge": "☀️ 晴天", "short": "☀️ 晴", "weight": 0.34},
	"overcast": {"name": "阴天", "badge": "☁️ 阴天", "short": "☁️ 阴", "weight": 0.20},
	"rainy": {"name": "下雨天", "badge": "🌧️ 下雨天", "short": "🌧️ 雨", "weight": 0.16},
	"thunderstorm": {"name": "雷阵雨", "badge": "⛈️ 雷阵雨", "short": "⛈️ 雷雨", "weight": 0.08},
	"light_snow": {"name": "小雪", "badge": "❄️ 小雪", "short": "❄️ 小雪", "weight": 0.14},
	"heavy_snow": {"name": "大雪", "badge": "🌨️ 大雪", "short": "🌨️ 大雪", "weight": 0.08},
}
const DEFAULT_INVENTORY := {
	"wildflower": 0,
	"valley_postcard": 0,
	"floral_tea": 0,
	"season_sketch": 0,
	"honey_pastry": 0,
	"carrot_seed": 0,
	"cabbage_seed": 0,
	"pumpkin_seed": 0,
	"sunflower_seed": 0,
	"carrot": 0,
	"cabbage": 0,
	"pumpkin": 0,
	"sunflower": 0,
	"farm_basket": 0,
	"beetroot_seed": 0,
	"cauliflower_seed": 0,
	"kale_seed": 0,
	"parsnip_seed": 0,
	"potato_seed": 0,
	"radish_seed": 0,
	"wheat_seed": 0,
	"beetroot": 0,
	"cauliflower": 0,
	"kale": 0,
	"parsnip": 0,
	"potato": 0,
	"radish": 0,
	"wheat": 0,
	"egg": 0,
	"milk": 0,
	"wool": 0,
	"fish": 0,
	"wood": 0,
	"rock": 0,
	"iron_ore": 0,
	"crystal_gem": 0,
	"gold_ore": 0,
	"mushroom_blue": 0,
	"mushroom_red": 0,
	"apple_berry": 0,
	"seashell": 0,
	"starfish": 0,
	"fried_egg": 0,
	"mushroom_stew": 0,
	"artisan_toolset": 0,
	"starlight_lantern": 0,
	"town_crate_gift": 0,
	"city_coffee": 0,
	"alpine_ski_medal": 0,
	"furnace": 0,
	"keg": 0,
	"preserves_jar": 0,
	"sprinkler": 0,
	"scarecrow": 0,
	"iron_bar": 0,
	"gold_bar": 0,
	"wine": 0,
	"jelly": 0,
	"wood_chest": 0,
	"speed_gro": 0,
	"retaining_soil": 0,
	"quality_fertilizer": 0,
	"pumpkin_soup": 0,
	"glazed_carrot": 0,
	"fish_chowder": 0,
	"sunflower_tart": 0,
	"triple_espresso": 0, "spicy_eel": 0, "seafoam_pudding": 0, "miners_treat": 0,
	"river_carp": 0, "sunfish": 0, "catfish": 0, "salmon": 0, "rainbow_trout": 0,
	"lake_bass": 0, "bullhead": 0, "sturgeon": 0, "walleye": 0, "midnight_carp": 0, "golden_koi": 0,
	"ghostfish": 0, "ice_pip": 0, "lava_eel": 0,
	"legend_spring_king": 0, "legend_crimson_fin": 0, "legend_autumn_emperor": 0, "legend_glacier_leviathan": 0,
	"bait": 0,
	"copper_ore": 0, "coal": 0, "iridium_ore": 0, "copper_bar": 0, "iridium_bar": 0, "geode": 0, "omni_geode": 0,
	"glow_ring": 0, "magnet_ring": 0, "ruby_ring": 0, "vampire_ring": 0, "leather_boots": 0, "space_boots": 0,
	"strawberry_seed": 0, "garlic_seed": 0, "blueberry_seed": 0, "melon_seed": 0, "tomato_seed": 0, "corn_seed": 0, "cranberry_seed": 0, "eggplant_seed": 0, "yam_seed": 0,
	"strawberry": 0, "garlic": 0, "blueberry": 0, "melon": 0, "tomato": 0, "corn": 0, "cranberry": 0, "eggplant": 0, "yam": 0,
	"mayo_machine": 0, "cheese_press": 0, "loom": 0, "bee_house": 0, "seed_maker": 0, "quality_sprinkler": 0,
	"mayonnaise": 0, "cheese": 0, "cloth": 0, "wild_honey": 0,
	"flower_bouquet": 0, "starlight_ring": 0, "hot_cocoa": 0, "festival_trophy": 0,
	"milk_tea": 0, "wutong_bookmark": 0, "starlight_musicbox": 0,
	"decor_bookshelf": 0, "decor_plant_fern": 0, "decor_fireplace": 0, "decor_plush_bear": 0,
	"decor_lamp_warm": 0, "decor_rug_floral": 0, "decor_painting_valley": 0, "decor_aquarium": 0,
}
const ITEM_NAMES := {
	"wildflower": "山野花",
	"valley_postcard": "旧站台明信片",
	"floral_tea": "清香花草茶",
	"season_sketch": "四季溪谷速写",
	"honey_pastry": "暖心蜂蜜茶点",
	"carrot_seed": "胡萝卜种子",
	"cabbage_seed": "卷心菜种子",
	"pumpkin_seed": "南瓜种子",
	"sunflower_seed": "向日葵种子",
	"carrot": "胡萝卜",
	"cabbage": "卷心菜",
	"pumpkin": "南瓜",
	"sunflower": "向日葵",
	"farm_basket": "四色丰收篮",
	"beetroot_seed": "甜菜种子",
	"cauliflower_seed": "花椰菜种子",
	"kale_seed": "羽衣甘蓝种子",
	"parsnip_seed": "防风草种子",
	"potato_seed": "土豆种子",
	"radish_seed": "樱桃萝卜种子",
	"wheat_seed": "小麦种子",
	"beetroot": "甜菜",
	"cauliflower": "花椰菜",
	"kale": "羽衣甘蓝",
	"parsnip": "防风草",
	"potato": "土豆",
	"radish": "樱桃萝卜",
	"wheat": "小麦",
	"egg": "鸡蛋",
	"milk": "鲜牛奶",
	"wool": "软羊毛",
	"fish": "鲜鱼",
	"wood": "木材",
	"rock": "石材",
	"iron_ore": "黑铁矿",
	"crystal_gem": "蓝晶宝石",
	"gold_ore": "金矿石",
	"mushroom_blue": "荧光蓝菇",
	"mushroom_red": "松林红菇",
	"apple_berry": "果香红莓",
	"seashell": "扇贝壳",
	"starfish": "橙海星",
	"well_water": "甘甜井水",
	"fried_egg": "香煎太阳蛋",
	"mushroom_stew": "鲜菇奶香浓汤",
	"artisan_toolset": "精锻工匠徽章",
	"starlight_lantern": "星辉矿晶提灯",
	"town_crate_gift": "手作木艺礼盒",
	"city_coffee": "晴空手冲咖啡",
	"alpine_ski_medal": "云顶雪绒奖章",
	"furnace": "熔炉",
	"keg": "酿造桶",
	"preserves_jar": "腌制罐",
	"sprinkler": "洒水器",
	"scarecrow": "稻草人",
	"iron_bar": "铁锭",
	"gold_bar": "金锭",
	"wine": "田园葡萄酒",
	"jelly": "水果果酱",
	"wood_chest": "储物木箱",
	"speed_gro": "生长激素",
	"retaining_soil": "保湿土壤",
	"quality_fertilizer": "高级肥料",
	"pumpkin_soup": "金秋南瓜浓汤",
	"glazed_carrot": "蜜汁烤胡萝卜",
	"fish_chowder": "鲜鱼奶油烩汤",
	"sunflower_tart": "暖阳葵花果挞",
	"triple_espresso": "三倍浓缩咖啡", "spicy_eel": "香辣熔岩鳗", "seafoam_pudding": "海浪布丁", "miners_treat": "矿工能量餐",
	"river_carp": "溪流鲤鱼", "sunfish": "太阳鱼", "catfish": "大鲶鱼", "salmon": "秋洄鲑鱼", "rainbow_trout": "虹鳟",
	"lake_bass": "镜湖鲈鱼", "bullhead": "牛头鱼", "sturgeon": "远古鲟鱼", "walleye": "大眼梭鲈", "midnight_carp": "午夜鲤鱼", "golden_koi": "黄金锦鲤",
	"ghostfish": "幽灵鱼", "ice_pip": "冰霜鱼", "lava_eel": "熔岩鳗",
	"legend_spring_king": "【传说】翠鳞鱼王", "legend_crimson_fin": "【传说】赤焰鱼皇", "legend_autumn_emperor": "【传说】金秋帝鱼", "legend_glacier_leviathan": "【传说】极寒巨鲲",
	"bait": "鱼饵",
	"copper_ore": "红铜矿", "coal": "煤炭", "iridium_ore": "铱矿石", "copper_bar": "铜锭", "iridium_bar": "铱锭", "geode": "矿晶原石", "omni_geode": "万象晶球",
	"glow_ring": "微光戒指", "magnet_ring": "磁铁戒指", "ruby_ring": "红宝石戒指", "vampire_ring": "吸血戒指", "leather_boots": "皮革长靴", "space_boots": "星界战靴",
	"strawberry_seed": "草莓种子", "garlic_seed": "大蒜种子", "blueberry_seed": "蓝莓种子", "melon_seed": "甜瓜种子", "tomato_seed": "番茄种子", "corn_seed": "玉米种子", "cranberry_seed": "蔓越莓种子", "eggplant_seed": "茄子种子", "yam_seed": "山药种子",
	"strawberry": "草莓", "garlic": "大蒜", "blueberry": "蓝莓", "melon": "甜瓜", "tomato": "番茄", "corn": "玉米", "cranberry": "蔓越莓", "eggplant": "茄子", "yam": "山药",
	"mayo_machine": "蛋黄酱机", "cheese_press": "奶酪压机", "loom": "织布机", "bee_house": "蜂箱", "seed_maker": "种子制造机", "quality_sprinkler": "高级洒水器",
	"mayonnaise": "蛋黄酱", "cheese": "奶酪", "cloth": "布匹", "wild_honey": "野蜂蜜",
	"flower_bouquet": "心意花束", "starlight_ring": "星光求婚戒", "hot_cocoa": "暖冬热可可", "festival_trophy": "丰收祭金杯",
	"milk_tea": "桂花珍珠奶茶", "wutong_bookmark": "梧桐叶书签", "starlight_musicbox": "星光录音盒",
	"decor_bookshelf": "橡木书架", "decor_plant_fern": "翠蕨盆栽", "decor_fireplace": "暖炉壁炉", "decor_plush_bear": "软绒小熊",
	"decor_lamp_warm": "暖光落地灯", "decor_rug_floral": "碎花织毯", "decor_painting_valley": "溪谷油画", "decor_aquarium": "迷你鱼缸",
}
const ITEM_ICONS := {
	"wildflower": "res://assets/ui/tools/plant.png",
	"valley_postcard": "res://assets/ui/sunnyside/confirm.png",
	"floral_tea": "res://assets/ui/meal_floral_tea.png",
	"season_sketch": "res://assets/sprites/interior/wall_painting.png",
	"honey_pastry": "res://assets/ui/meal_honey_pastry.png",
	"carrot_seed": "res://assets/ui/tools/seed.png",
	"cabbage_seed": "res://assets/ui/tools/seed.png",
	"pumpkin_seed": "res://assets/ui/tools/seed.png",
	"sunflower_seed": "res://assets/ui/tools/seed.png",
	"carrot": "res://assets/sprites/crops/carrot_05.png",
	"cabbage": "res://assets/sprites/crops/cabbage_05.png",
	"pumpkin": "res://assets/sprites/crops/pumpkin_05.png",
	"sunflower": "res://assets/sprites/crops/sunflower_05.png",
	"farm_basket": "res://assets/ui/tools/harvest.png",
	"beetroot_seed": "res://assets/ui/tools/seed.png",
	"cauliflower_seed": "res://assets/ui/tools/seed.png",
	"kale_seed": "res://assets/ui/tools/seed.png",
	"parsnip_seed": "res://assets/ui/tools/seed.png",
	"potato_seed": "res://assets/ui/tools/seed.png",
	"radish_seed": "res://assets/ui/tools/seed.png",
	"wheat_seed": "res://assets/ui/tools/seed.png",
	"beetroot": "res://assets/sprites/crops/beetroot_05.png",
	"cauliflower": "res://assets/sprites/crops/cauliflower_05.png",
	"kale": "res://assets/sprites/crops/kale_05.png",
	"parsnip": "res://assets/sprites/crops/parsnip_05.png",
	"potato": "res://assets/sprites/crops/potato_05.png",
	"radish": "res://assets/sprites/crops/radish_05.png",
	"wheat": "res://assets/sprites/crops/wheat_05.png",
	"egg": "res://assets/sprites/items/egg.png",
	"milk": "res://assets/sprites/items/milk.png",
	"wool": "res://assets/sprites/items/wool.png",
	"fish": "res://assets/sprites/items/fish.png",
	"wood": "res://assets/sprites/items/wood.png",
	"rock": "res://assets/sprites/items/rock.png",
	"iron_ore": "res://assets/sprites/items/iron_ore.png",
	"crystal_gem": "res://assets/sprites/items/crystal_gem.png",
	"gold_ore": "res://assets/sprites/items/gold_ore.png",
	"mushroom_blue": "res://assets/ui/meal_mushroom_blue.png",
	"mushroom_red": "res://assets/ui/meal_mushroom_red.png",
	"apple_berry": "res://assets/ui/meal_apple_berry.png",
	"seashell": "res://assets/sprites/items/seashell.png",
	"starfish": "res://assets/sprites/items/starfish.png",
	"well_water": "res://assets/ui/tools/water.png",
	"fried_egg": "res://assets/ui/meal_fried_egg.png",
	"mushroom_stew": "res://assets/ui/meal_mushroom_stew.png",
	"artisan_toolset": "res://assets/ui/tools/hammer.png",
	"starlight_lantern": "res://assets/sprites/items/crystal_gem.png",
	"town_crate_gift": "res://assets/sprites/farm/shipping_crate.png",
	"city_coffee": "res://assets/ui/meal_city_coffee.png",
	"alpine_ski_medal": "res://assets/ui/tools/stopwatch.png",
	"furnace": "res://assets/sprites/props/machines/furnace.png",
	"keg": "res://assets/sprites/props/machines/keg.png",
	"preserves_jar": "res://assets/sprites/props/machines/preserves_jar.png",
	"sprinkler": "res://assets/sprites/props/machines/sprinkler.png",
	"scarecrow": "res://assets/sprites/props/machines/scarecrow.png",
	"iron_bar": "res://assets/sprites/items/iron_bar.png",
	"gold_bar": "res://assets/sprites/items/gold_bar.png",
	"wine": "res://assets/sprites/items/wine.png",
	"jelly": "res://assets/sprites/items/jelly.png",
	"wood_chest": "res://assets/sprites/props/sunnyside/chest_closed.png",
	"speed_gro": "res://assets/sprites/items/speed_gro.png",
	"retaining_soil": "res://assets/sprites/items/retaining_soil.png",
	"quality_fertilizer": "res://assets/sprites/items/quality_fertilizer.png",
	"pumpkin_soup": "res://assets/ui/meal_pumpkin_soup.png",
	"glazed_carrot": "res://assets/ui/meal_glazed_carrot.png",
	"fish_chowder": "res://assets/ui/meal_fish_chowder.png",
	"sunflower_tart": "res://assets/ui/meal_sunflower_tart.png",
	"triple_espresso": "res://assets/ui/meal_triple_espresso.png",
	"spicy_eel": "res://assets/ui/meal_spicy_eel.png",
	"seafoam_pudding": "res://assets/ui/meal_seafoam_pudding.png",
	"miners_treat": "res://assets/ui/meal_miners_treat.png",
	"river_carp": "res://assets/sprites/items/river_carp.png",
	"sunfish": "res://assets/sprites/items/sunfish.png",
	"catfish": "res://assets/sprites/items/catfish.png",
	"salmon": "res://assets/sprites/items/salmon.png",
	"rainbow_trout": "res://assets/sprites/items/rainbow_trout.png",
	"lake_bass": "res://assets/sprites/items/lake_bass.png",
	"bullhead": "res://assets/sprites/items/bullhead.png",
	"sturgeon": "res://assets/sprites/items/sturgeon.png",
	"walleye": "res://assets/sprites/items/walleye.png",
	"midnight_carp": "res://assets/sprites/items/midnight_carp.png",
	"golden_koi": "res://assets/sprites/items/golden_koi.png",
	"ghostfish": "res://assets/sprites/items/ghostfish.png",
	"ice_pip": "res://assets/sprites/items/ice_pip.png",
	"lava_eel": "res://assets/sprites/items/lava_eel.png",
	"legend_spring_king": "res://assets/sprites/items/legend_spring_king.png",
	"legend_crimson_fin": "res://assets/sprites/items/legend_crimson_fin.png",
	"legend_autumn_emperor": "res://assets/sprites/items/legend_autumn_emperor.png",
	"legend_glacier_leviathan": "res://assets/sprites/items/legend_glacier_leviathan.png",
	"bait": "res://assets/sprites/items/bait.png",
	"copper_ore": "res://assets/sprites/items/copper_ore.png",
	"coal": "res://assets/sprites/items/coal.png",
	"iridium_ore": "res://assets/sprites/items/iridium_ore.png",
	"copper_bar": "res://assets/sprites/items/copper_bar.png",
	"iridium_bar": "res://assets/sprites/items/iridium_bar.png",
	"geode": "res://assets/sprites/items/geode.png",
	"omni_geode": "res://assets/sprites/items/omni_geode.png",
	"glow_ring": "res://assets/sprites/items/glow_ring.png",
	"magnet_ring": "res://assets/sprites/items/magnet_ring.png",
	"ruby_ring": "res://assets/sprites/items/ruby_ring.png",
	"vampire_ring": "res://assets/sprites/items/vampire_ring.png",
	"leather_boots": "res://assets/sprites/items/leather_boots.png",
	"space_boots": "res://assets/sprites/items/space_boots.png",
	"strawberry_seed": "res://assets/ui/tools/seed.png",
	"garlic_seed": "res://assets/ui/tools/seed.png",
	"blueberry_seed": "res://assets/ui/tools/seed.png",
	"melon_seed": "res://assets/ui/tools/seed.png",
	"tomato_seed": "res://assets/ui/tools/seed.png",
	"corn_seed": "res://assets/ui/tools/seed.png",
	"cranberry_seed": "res://assets/ui/tools/seed.png",
	"eggplant_seed": "res://assets/ui/tools/seed.png",
	"yam_seed": "res://assets/ui/tools/seed.png",
	"strawberry": "res://assets/sprites/crops/strawberry_05.png",
	"garlic": "res://assets/sprites/crops/garlic_05.png",
	"blueberry": "res://assets/sprites/crops/blueberry_05.png",
	"melon": "res://assets/sprites/crops/melon_05.png",
	"tomato": "res://assets/sprites/crops/tomato_05.png",
	"corn": "res://assets/sprites/crops/corn_05.png",
	"cranberry": "res://assets/sprites/crops/cranberry_05.png",
	"eggplant": "res://assets/sprites/crops/eggplant_05.png",
	"yam": "res://assets/sprites/crops/yam_05.png",
	"mayo_machine": "res://assets/sprites/props/machines/mayo_machine.png",
	"cheese_press": "res://assets/sprites/props/machines/cheese_press.png",
	"loom": "res://assets/sprites/props/machines/loom.png",
	"bee_house": "res://assets/sprites/props/machines/bee_house.png",
	"seed_maker": "res://assets/sprites/props/machines/seed_maker.png",
	"quality_sprinkler": "res://assets/sprites/props/machines/quality_sprinkler.png",
	"mayonnaise": "res://assets/sprites/items/mayonnaise.png",
	"cheese": "res://assets/sprites/items/cheese.png",
	"cloth": "res://assets/sprites/items/cloth.png",
	"wild_honey": "res://assets/sprites/items/wild_honey.png",
	"flower_bouquet": "res://assets/sprites/items/flower_bouquet.png",
	"starlight_ring": "res://assets/sprites/items/starlight_ring.png",
	"hot_cocoa": "res://assets/sprites/items/hot_cocoa.png",
	"festival_trophy": "res://assets/sprites/items/festival_trophy.png",
	"milk_tea": "res://assets/ui/meal_milk_tea.png",
	"wutong_bookmark": "res://assets/ui/items/wutong_bookmark.png",
	"starlight_musicbox": "res://assets/ui/items/starlight_musicbox.png",
	"decor_bookshelf": "res://assets/sprites/interior/furniture/decor_bookshelf.png",
	"decor_plant_fern": "res://assets/sprites/interior/furniture/decor_plant_fern.png",
	"decor_fireplace": "res://assets/sprites/interior/furniture/decor_fireplace.png",
	"decor_plush_bear": "res://assets/sprites/interior/furniture/decor_plush_bear.png",
	"decor_lamp_warm": "res://assets/sprites/interior/furniture/decor_lamp_warm.png",
	"decor_rug_floral": "res://assets/sprites/interior/furniture/decor_rug_floral.png",
	"decor_painting_valley": "res://assets/sprites/interior/furniture/decor_painting_valley.png",
	"decor_aquarium": "res://assets/sprites/interior/furniture/decor_aquarium.png",
}
const ITEM_SELL_PRICES := {
	"carrot": 24,
	"cabbage": 30,
	"pumpkin": 48,
	"sunflower": 34,
	"beetroot": 30,
	"cauliflower": 52,
	"kale": 32,
	"parsnip": 20,
	"potato": 28,
	"radish": 22,
	"wheat": 26,
	"egg": 6,
	"milk": 8,
	"wool": 9,
	"fish": 10,
	"wood": 4,
	"rock": 4,
	"iron_ore": 12,
	"crystal_gem": 22,
	"gold_ore": 18,
	"mushroom_blue": 9,
	"mushroom_red": 7,
	"apple_berry": 6,
	"seashell": 8,
	"starfish": 10,
	# well_water is deliberately absent: the well/trough hands out a bucket on
	# every interact, and selling it made a flavour item an unbounded coin faucet.
	"fried_egg": 16,
	"mushroom_stew": 24,
	"town_crate_gift": 20,
	"city_coffee": 15,
	"iron_bar": 68,
	"gold_bar": 120,
	"wine": 195,
	"jelly": 130,
	"pumpkin_soup": 42,
	"glazed_carrot": 30,
	"fish_chowder": 48,
	"sunflower_tart": 38,
	"triple_espresso": 55, "spicy_eel": 165, "seafoam_pudding": 55, "miners_treat": 50,
	"river_carp": 16, "sunfish": 18, "catfish": 42, "salmon": 32, "rainbow_trout": 28,
	"lake_bass": 34, "bullhead": 26, "sturgeon": 68, "walleye": 38, "midnight_carp": 44, "golden_koi": 95,
	"ghostfish": 36, "ice_pip": 78, "lava_eel": 110,
	"legend_spring_king": 240, "legend_crimson_fin": 260, "legend_autumn_emperor": 280, "legend_glacier_leviathan": 320,
	"copper_ore": 9, "coal": 8, "iridium_ore": 55, "copper_bar": 48, "iridium_bar": 240, "geode": 18, "omni_geode": 45,
	"strawberry": 54, "garlic": 30, "blueberry": 46, "melon": 64, "tomato": 36, "corn": 38, "cranberry": 50, "eggplant": 36, "yam": 40,
	"mayonnaise": 65, "cheese": 85, "cloth": 110, "wild_honey": 85,
	"hot_cocoa": 36, "festival_trophy": 180,
	"milk_tea": 18,
}
const KEEPSAKE_SHORT_NAMES := {
	"valley_postcard": "明信片",
	"floral_tea": "花草茶",
	"honey_pastry": "蜂蜜茶点",
	"season_sketch": "溪谷速写",
	"farm_basket": "丰收篮",
	"artisan_toolset": "工匠徽章",
	"starlight_lantern": "星辉提灯",
	"alpine_ski_medal": "雪绒奖章",
	"wutong_bookmark": "梧桐书签",
	"starlight_musicbox": "星光录音盒",
}
const TOOL_ORDER: Array[String] = ["seed", "water", "harvest", "axe", "pickaxe", "shovel", "rod", "sword"]
const TOOL_META := {
	"seed": {"name": "播种袋", "icon": "res://assets/ui/tools/seed.png", "desc": "对空苗床播撒对应种子"},
	"water": {"name": "洒水壶", "icon": "res://assets/ui/tools/water.png", "desc": "为已播种未湿润作物浇水"},
	"harvest": {"name": "采收篮", "icon": "res://assets/ui/tools/harvest.png", "desc": "采收成熟作物、野果或照料动物"},
	"axe": {"name": "伐木斧", "icon": "res://assets/ui/tools/axe.png", "desc": "连续挥斧砍伐高大树木 (3~4击倒树)"},
	"pickaxe": {"name": "采矿镐", "icon": "res://assets/ui/tools/pickaxe.png", "desc": "挥镐敲碎乱石、石柱与矿脉 (2~3击)"},
	"shovel": {"name": "开垦锄", "icon": "res://assets/ui/tools/shovel.png", "desc": "开垦农田或挖掘闪光土坑寻宝"},
	"rod": {"name": "垂钓竿", "icon": "res://assets/ui/tools/rod.png", "desc": "向闪光水面抛竿垂钓上钩"},
	"sword": {"name": "练习木剑", "icon": "res://assets/ui/tools/sword.png", "desc": "挥剑劈砍荆棘灌木或切磋骷髅"},
}
const STARTER_TOOLS: Array[String] = ["seed", "water", "harvest"]
const TOOL_PURCHASE_PRICES := {"axe": 120, "pickaxe": 150, "rod": 140, "shovel": 100, "sword": 80}
const TOOL_SOURCES := {
	"axe": "松林·樵夫阿木",
	"pickaxe": "风车集市·铁匠阿锻",
	"shovel": "小屋庭院·阿禾",
	"rod": "溪流花谷·钓客柳叔",
	"sword": "松林矿洞口·咔咔",
}
const TOOL_TIER_NAMES: Array[String] = ["木制", "铜制", "铁制", "金制", "铱制"]
const TOOL_UPGRADE_COINS: Array[int] = [200, 600, 1500, 4000]
const TOOL_UPGRADE_ORES: Array[String] = ["rock", "iron_ore", "gold_ore", "crystal_gem"]
const TOOL_UPGRADE_ORE_COUNT: Array[int] = [5, 5, 5, 3]
const SEED_PRICES := {
	"carrot_seed": 5, "cabbage_seed": 6, "pumpkin_seed": 8, "sunflower_seed": 8,
	"beetroot_seed": 6, "cauliflower_seed": 8, "kale_seed": 6, "parsnip_seed": 5,
	"potato_seed": 6, "radish_seed": 5, "wheat_seed": 6,
	"strawberry_seed": 14, "garlic_seed": 7, "blueberry_seed": 16, "melon_seed": 18,
	"tomato_seed": 10, "corn_seed": 14, "cranberry_seed": 18, "eggplant_seed": 9, "yam_seed": 10,
}
const SUNNYSIDE_HAIRS: Array[String] = ["bowlhair", "shorthair", "mophair", "spikeyhair", "curlyhair", "longhair"]
const HAIR_NAMES := {
	"bowlhair": "蘑菇圆发",
	"shorthair": "清爽短发",
	"mophair": "蓬松绒发",
	"spikeyhair": "利落刺发",
	"curlyhair": "田园卷发",
	"longhair": "温柔长发",
}
const FARM_MAX_STAGE := 5
const FARM_CROPS := {
	"carrot": {"name": "胡萝卜", "short": "🥕", "seed_item": "carrot_seed", "produce_item": "carrot", "season": "spring"},
	"cabbage": {"name": "卷心菜", "short": "🥬", "seed_item": "cabbage_seed", "produce_item": "cabbage", "season": "spring"},
	"pumpkin": {"name": "南瓜", "short": "🎃", "seed_item": "pumpkin_seed", "produce_item": "pumpkin", "season": "autumn"},
	"sunflower": {"name": "向日葵", "short": "🌻", "seed_item": "sunflower_seed", "produce_item": "sunflower", "season": "summer"},
	"beetroot": {"name": "甜菜", "short": "🫜", "seed_item": "beetroot_seed", "produce_item": "beetroot", "season": "summer"},
	"cauliflower": {"name": "花椰菜", "short": "🥦", "seed_item": "cauliflower_seed", "produce_item": "cauliflower", "season": "spring"},
	"kale": {"name": "羽衣甘蓝", "short": "🥬", "seed_item": "kale_seed", "produce_item": "kale", "season": "summer", "regrow": 2},
	"parsnip": {"name": "防风草", "short": "🥕", "seed_item": "parsnip_seed", "produce_item": "parsnip", "season": "spring", "fast_grow": true},
	"potato": {"name": "土豆", "short": "🥔", "seed_item": "potato_seed", "produce_item": "potato", "season": "spring"},
	"radish": {"name": "樱桃萝卜", "short": "🌶️", "seed_item": "radish_seed", "produce_item": "radish", "season": "spring", "fast_grow": true},
	"wheat": {"name": "小麦", "short": "🌾", "seed_item": "wheat_seed", "produce_item": "wheat", "season": "summer"},
	"strawberry": {"name": "草莓", "short": "🍓", "seed_item": "strawberry_seed", "produce_item": "strawberry", "season": "spring", "regrow": 2},
	"garlic": {"name": "大蒜", "short": "🧄", "seed_item": "garlic_seed", "produce_item": "garlic", "season": "spring", "fast_grow": true},
	"blueberry": {"name": "蓝莓", "short": "🫐", "seed_item": "blueberry_seed", "produce_item": "blueberry", "season": "summer", "regrow": 2},
	"melon": {"name": "甜瓜", "short": "🍈", "seed_item": "melon_seed", "produce_item": "melon", "season": "summer"},
	"tomato": {"name": "番茄", "short": "🍅", "seed_item": "tomato_seed", "produce_item": "tomato", "season": "summer", "regrow": 2},
	"corn": {"name": "玉米", "short": "🌽", "seed_item": "corn_seed", "produce_item": "corn", "season": "summer", "regrow": 2},
	"cranberry": {"name": "蔓越莓", "short": "🍒", "seed_item": "cranberry_seed", "produce_item": "cranberry", "season": "autumn", "regrow": 2},
	"eggplant": {"name": "茄子", "short": "🍆", "seed_item": "eggplant_seed", "produce_item": "eggplant", "season": "autumn", "regrow": 2},
	"yam": {"name": "山药", "short": "🍠", "seed_item": "yam_seed", "produce_item": "yam", "season": "autumn"},
}
const FARM_PLOT_ORDER: Array[String] = ["carrot", "cabbage", "pumpkin", "sunflower"]
const MARKET_CROP_ORDER: Array[String] = [
	"beetroot", "cauliflower", "kale", "parsnip", "potato", "radish", "wheat",
	"strawberry", "garlic", "blueberry", "melon", "tomato", "corn", "cranberry", "eggplant", "yam",
]
const FISH_CATALOG := {
	"fish": {"name": "鲜鱼", "locs": ["stream_valley", "mirror_lake"], "seasons": ["spring", "summer", "autumn", "winter"], "weather": "any", "diff": 0.45, "min_cm": 18, "max_cm": 48, "leg": false},
	"seashell": {"name": "扇贝壳", "locs": ["mirror_lake"], "seasons": ["spring", "summer", "autumn", "winter"], "weather": "any", "diff": 0.34, "min_cm": 6, "max_cm": 16, "leg": false},
	"starfish": {"name": "橙海星", "locs": ["mirror_lake"], "seasons": ["spring", "summer", "autumn", "winter"], "weather": "any", "diff": 0.66, "min_cm": 10, "max_cm": 24, "leg": false},
	"river_carp": {"name": "溪流鲤鱼", "locs": ["stream_valley"], "seasons": ["spring", "summer", "autumn", "winter"], "weather": "any", "diff": 0.36, "min_cm": 22, "max_cm": 60, "leg": false},
	"sunfish": {"name": "太阳鱼", "locs": ["stream_valley"], "seasons": ["spring", "summer"], "weather": "sunny", "diff": 0.42, "min_cm": 14, "max_cm": 32, "leg": false},
	"catfish": {"name": "大鲶鱼", "locs": ["stream_valley"], "seasons": ["spring", "autumn"], "weather": "rain", "diff": 0.68, "min_cm": 35, "max_cm": 88, "leg": false},
	"salmon": {"name": "秋洄鲑鱼", "locs": ["stream_valley"], "seasons": ["autumn"], "weather": "any", "diff": 0.54, "min_cm": 32, "max_cm": 76, "leg": false},
	"rainbow_trout": {"name": "虹鳟", "locs": ["stream_valley"], "seasons": ["summer"], "weather": "sunny", "diff": 0.50, "min_cm": 24, "max_cm": 56, "leg": false},
	"lake_bass": {"name": "镜湖鲈鱼", "locs": ["mirror_lake"], "seasons": ["spring", "summer", "autumn", "winter"], "weather": "any", "diff": 0.48, "min_cm": 26, "max_cm": 62, "leg": false},
	"bullhead": {"name": "牛头鱼", "locs": ["mirror_lake"], "seasons": ["spring", "summer", "autumn"], "weather": "any", "diff": 0.44, "min_cm": 20, "max_cm": 48, "leg": false},
	"sturgeon": {"name": "远古鲟鱼", "locs": ["mirror_lake"], "seasons": ["summer", "winter"], "weather": "any", "diff": 0.78, "min_cm": 65, "max_cm": 148, "leg": false},
	"walleye": {"name": "大眼梭鲈", "locs": ["mirror_lake", "stream_valley"], "seasons": ["autumn"], "weather": "rain", "diff": 0.60, "min_cm": 28, "max_cm": 68, "leg": false},
	"midnight_carp": {"name": "午夜鲤鱼", "locs": ["mirror_lake"], "seasons": ["autumn", "winter"], "weather": "any", "diff": 0.64, "min_cm": 26, "max_cm": 66, "leg": false},
	"golden_koi": {"name": "黄金锦鲤", "locs": ["mirror_lake"], "seasons": ["spring", "summer", "autumn"], "weather": "sunny", "diff": 0.74, "min_cm": 34, "max_cm": 74, "leg": false},
	"ghostfish": {"name": "幽灵鱼", "locs": ["mine"], "seasons": ["spring", "summer", "autumn", "winter"], "weather": "any", "diff": 0.56, "min_cm": 18, "max_cm": 44, "leg": false},
	"ice_pip": {"name": "冰霜鱼", "locs": ["mine"], "seasons": ["spring", "summer", "autumn", "winter"], "weather": "any", "diff": 0.78, "min_cm": 20, "max_cm": 50, "leg": false},
	"lava_eel": {"name": "熔岩鳗", "locs": ["mine"], "seasons": ["spring", "summer", "autumn", "winter"], "weather": "any", "diff": 0.86, "min_cm": 40, "max_cm": 96, "leg": false},
	"legend_spring_king": {"name": "【传说】翠鳞鱼王", "locs": ["stream_valley"], "seasons": ["spring"], "weather": "rain", "diff": 0.90, "min_cm": 88, "max_cm": 145, "leg": true},
	"legend_crimson_fin": {"name": "【传说】赤焰鱼皇", "locs": ["mirror_lake"], "seasons": ["summer"], "weather": "sunny", "diff": 0.92, "min_cm": 92, "max_cm": 152, "leg": true},
	"legend_autumn_emperor": {"name": "【传说】金秋帝鱼", "locs": ["stream_valley"], "seasons": ["autumn"], "weather": "any", "diff": 0.93, "min_cm": 95, "max_cm": 160, "leg": true},
	"legend_glacier_leviathan": {"name": "【传说】极寒巨鲲", "locs": ["mirror_lake"], "seasons": ["winter"], "weather": "any", "diff": 0.95, "min_cm": 110, "max_cm": 195, "leg": true},
}
const EQUIPMENT_DEFS := {
	"glow_ring": {"slot": "ring", "name": "微光戒指", "glow_bonus": 0.45, "desc": "在矿洞中显著扩大照明光圈"},
	"magnet_ring": {"slot": "ring", "name": "磁铁戒指", "coin_bonus": 2, "desc": "击败怪物额外掉落 +2 金币"},
	"ruby_ring": {"slot": "ring", "name": "红宝石戒指", "damage_mult": 0.15, "desc": "武器攻击伤害 +15%"},
	"vampire_ring": {"slot": "ring", "name": "吸血戒指", "vampire_hp": 4.0, "desc": "击败怪物恢复 4 点生命"},
	"leather_boots": {"slot": "boots", "name": "皮革长靴", "defense": 2, "speed_mult": 0.05, "desc": "防御 +2 · 移速 +5%"},
	"space_boots": {"slot": "boots", "name": "星界战靴", "defense": 5, "speed_mult": 0.10, "desc": "防御 +5 · 移速 +10%"},
}
const SKILL_PROFESSIONS := {
	"farming": {
		5: [
			{"id": "tiller", "name": "农耕者", "desc": "所有作物售价 +15%"},
			{"id": "rancher", "name": "牧场主", "desc": "动物产物与乳蛋售价 +25%"},
		],
		10: [
			{"id": "artisan", "name": "工匠大师", "desc": "酒、果酱、奶酪、布匹、蜂蜜售价 +30%"},
			{"id": "agriculturist", "name": "农业学家", "desc": "作物生长时额外加速 15%"},
		],
	},
	"fishing": {
		5: [
			{"id": "fisher", "name": "垂钓者", "desc": "所有鱼类售价 +25%"},
			{"id": "treasure_hunter", "name": "寻宝钓客", "desc": "钓起宝箱的概率翻倍"},
		],
		10: [
			{"id": "angler", "name": "钓王", "desc": "鱼类售价额外 +25%"},
			{"id": "mariner", "name": "海员", "desc": "咬钩速度提升且钓竿体力消耗减半"},
		],
	},
	"mining": {
		5: [
			{"id": "miner", "name": "矿工", "desc": "每次采矿额外获得 1 份矿石概率 +25%"},
			{"id": "geologist", "name": "地质学家", "desc": "砸开晶球有概率双倍出产"},
		],
		10: [
			{"id": "blacksmith", "name": "铁匠传人", "desc": "金属锭售价 +30%"},
			{"id": "prospector", "name": "勘探专家", "desc": "煤炭与晶球掉率翻倍"},
		],
	},
	"foraging": {
		5: [
			{"id": "forester", "name": "林务官", "desc": "伐木获得更多木材"},
			{"id": "gatherer", "name": "采集家", "desc": "采集野果/蘑菇有概率双倍"},
		],
		10: [
			{"id": "lumberjack", "name": "伐木大师", "desc": "砍树体力消耗减少"},
			{"id": "botanist", "name": "植物学家", "desc": "野外采集品品质更好"},
		],
	},
	"combat": {
		5: [
			{"id": "fighter", "name": "战士", "desc": "伤害 +10% 且最大生命 +15"},
			{"id": "scout", "name": "斥候", "desc": "暴击率 +20%"},
		],
		10: [
			{"id": "brute", "name": "狂战士", "desc": "伤害额外 +15%"},
			{"id": "desperado", "name": "决斗者", "desc": "暴击伤害翻倍"},
		],
	},
}
var game_title: String = GAME_TITLE
var player_name: String = DEFAULT_BOY_NAME
var player_gender: String = "boy"
var current_scene_id: String = "station_path"
var pending_spawn_name: String = "DefaultSpawn"
var pending_saved_pos: Vector2 = Vector2.ZERO
var use_saved_pos: bool = false

var affection: int = 0
var story_flags: Dictionary = {}
var inventory: Dictionary = DEFAULT_INVENTORY.duplicate()
var picked_flower_ids: Array[String] = []
var farm_plots: Dictionary = {}
var tilled_plots: Dictionary = {}
var plot_fertilizers: Dictionary = {}
var active_seed_id: String = ""
var active_fertilizer_id: String = ""
var water_can_charges: int = 40
var chest_inventories: Dictionary = {}
var unlocked_recipes: Array[String] = STARTER_COOK_RECIPES.duplicate()
var tv_watched_day: String = ""
var fish_records: Dictionary = {}
var equipped_ring_1: String = ""
var equipped_ring_2: String = ""
var equipped_boots: String = ""
var chosen_professions: Dictionary = {}
var active_buffs: Dictionary = {}
var coins: int = 20
var active_tool: String = "seed"
var owned_tools: Array[String] = ["seed", "water", "harvest"]
var player_outfit_style: String = "classic"
var player_hair_style: String = "curlyhair"
var unlocked_codex: Array[String] = []
var gather_cooldowns: Dictionary = {}
var opened_chests: Array[String] = []
var best_ski_time: float = 0.0
var current_season: String = "spring"
var auto_season_cycle: bool = true
var _season_timer: float = 0.0
var current_year: int = 1
var current_day: int = 1
var _day_timer: float = 0.0
var current_weather: String = "sunny"
var auto_weather_cycle: bool = true
var tomorrow_weather: String = "sunny"
var _weather_rng := RandomNumberGenerator.new()

# --- Stardew-style clock / stamina / shipping ----------------------------
var clock_minutes: int = CLOCK_START_MINUTES
var _clock_tick_accum: float = 0.0
const FOOD_FULLNESS := {
	"apple_berry":15, "mushroom_red":12, "mushroom_blue":12, "honey_pastry":30,
	"mushroom_stew":50, "fried_egg":35, "city_coffee":5, "floral_tea":8,
	"pumpkin_soup":55, "glazed_carrot":40, "fish_chowder":60, "sunflower_tart":45,
	"triple_espresso":10, "spicy_eel":55, "seafoam_pudding":45, "miners_treat":50,
	"hot_cocoa":28, "milk_tea":35,
}
const HUNGER_PER_TICK := 1.5 * CLOCK_TICK_MINUTES / 60.0
var fullness := 100.0:
	set(value):
		var old := fullness
		fullness = clampf(value,0,100) if is_finite(value) else 100.0
		if old != fullness:
			fullness_changed.emit(fullness)
			if old > 20 and fullness <= 20:
				toast_requested.emit("有点饿了 · 吃点料理可以快速恢复体力与增益状态")

func effort_cost(base: float, _fed: float) -> float:
	return base

func food_message(item: String, stamina: float, fed: float) -> String:
	return "%s · 体力 +%s  增益饱腹 +%s" % [ITEM_NAMES.get(item,item),snappedf(stamina,0.01),snappedf(fed,0.01)]

var max_energy: float = MAX_ENERGY
var energy: float = MAX_ENERGY
var max_health: float = MAX_HEALTH
var health: float = MAX_HEALTH
var mine_floor: int = 1
var mine_deepest: int = 1
# floor(int) -> Vector2 of the day's already-revealed ladder. Broken mine rocks
# persist for the whole day via gather_cooldowns, so without this a floor that
# was cleared once could never reveal its ladder again today.
var mine_ladders: Dictionary = {}
var daily_luck: float = 0.0
var festival_claims: Dictionary = {}
var festival_reward_claims: Dictionary = {}
var rewarded_events: Dictionary = {}
var story_events: Dictionary = {}
var public_facilities: Dictionary = {}
var greenhouse_plots: Array[String] = []
var greenhouse_bonus_slots: int = 0
var reserved_items: Dictionary = {}
var seen_dialogue_ids: Dictionary = {}
var ui_font_scale: String = "normal"
var text_speed_mode: String = "normal"
var skip_read_dialogue: bool = false
var reduce_motion: bool = false
var inventory_order: Array[String] = []
var hotbar_ids: Array[String] = []
var placed_machines: Array[Dictionary] = []
var heart_events_seen: Array[String] = []
var received_mails: Array[String] = []
var read_mails: Dictionary = {}
var claimed_mails: Dictionary = {}
var discovered_npc_tastes: Dictionary = {}
var machine_counter: int = 0
var shipping_bin: Dictionary = {}
var last_shipping_report: Dictionary = {}
var times_passed_out: int = 0
var total_shipped_gold: int = 0
var total_harvests: int = 0
var total_fish_caught: int = 0
var total_cooked_dishes: int = 0
var total_crafted_items: int = 0
var duty_shifts_completed: int = 0
var communal_meals_attended: int = 0
var standing_orders_completed: int = 0
var story_event_days: Dictionary = {}
var last_communal_meal_week: int = -1
var last_tea_corner_day: int = -1
var last_seed_swap_day: int = -1
var last_duty_shift_week: int = -1
var current_standing_order: Dictionary = {}
var valley_reputation: int = 0
var _applying_remote_story_sync: bool = false
var auto_day_cycle: bool = true
var skills: Dictionary = {"farming": 0, "mining": 0, "foraging": 0, "fishing": 0, "combat": 0}
var npc_friendship: Dictionary = {}
var npc_gifts_today: Dictionary = {}
var animals_cared_today: Dictionary = {}
var available_quests: Array[Dictionary] = []
var active_quests: Array[Dictionary] = []
var bundles_completed: Array[String] = []
var bundle_donations: Dictionary = {}
var curated_core_mode: bool = true
var companion_dating: bool = false
var companion_married: bool = false
var farmhouse_level: int = 1
var farm_buildings: Dictionary = {}
var festival_scores: Dictionary = {}
# --- Hybrid Multiplayer client/server state ---
var local_player_uid: String = ""
var local_friend_code: String = ""
var local_claim_box: Array = []
var current_farm_owner_uid: String = ""
var current_farm_perms: Dictionary = {}
var farm_eviction_seconds: float = 0.0
var server_empty_since_unix: int = 0
var server_offline_days_settled: int = 0
var server_festival_paused: bool = false
var tool_levels: Dictionary = {
	"axe": 0, "pickaxe": 0, "water": 0, "rod": 0, "shovel": 0, "sword": 0,
}
var _open_modals: Dictionary = {}


func set_modal_open(modal_key: String, opened: bool) -> void:
	if modal_key.is_empty():
		return
	if opened:
		_open_modals[modal_key] = true
	else:
		_open_modals.erase(modal_key)


func has_open_modal() -> bool:
	return not _open_modals.is_empty()


func clear_open_modals() -> void:
	_open_modals.clear()


func _ready() -> void:
	_weather_rng.randomize()
	load_accessibility_settings()
	_update_window_title()

func get_companion_name() -> String:
	return DEFAULT_GIRL_NAME if player_gender == "boy" else DEFAULT_BOY_NAME


func get_companion_gender() -> String:
	return "girl" if player_gender == "boy" else "boy"


func _update_window_title() -> void:
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_title(GAME_TITLE)


func reset_new_game(p_name: String, gender: String, start_season: String = current_season, start_weather: String = "", grant_starter_kit: bool = false) -> void:
	var g := "girl" if gender == "girl" else "boy"
	player_gender = g
	game_title = GAME_TITLE
	current_season = start_season if (start_season in SEASONS) else "spring"
	_season_timer = 0.0
	current_year = 1
	current_day = 1
	_day_timer = 0.0
	current_weather = start_weather if (start_weather in WEATHERS) else pick_random_weather(false)
	tomorrow_weather = pick_random_weather(false)
	# A new game must not inherit the previous session's frozen toggles
	# (pause menu can turn weather/seasons off; those live outside reset scope).
	auto_season_cycle = true
	auto_weather_cycle = true
	auto_day_cycle = true
	var cleaned_name := p_name.strip_edges()
	if cleaned_name.is_empty():
		player_name = DEFAULT_BOY_NAME if g == "boy" else DEFAULT_GIRL_NAME
	else:
		player_name = cleaned_name

	current_scene_id = "station_path"
	pending_spawn_name = "DefaultSpawn"
	pending_saved_pos = Vector2.ZERO
	use_saved_pos = false
	affection = 0
	_open_modals.clear()
	story_flags = {}
	inventory = DEFAULT_INVENTORY.duplicate()
	inventory_order.clear()
	for order_key in DEFAULT_INVENTORY.keys():
		inventory_order.append(str(order_key))
	hotbar_ids.clear()
	for _i in range(HOTBAR_SIZE):
		hotbar_ids.append("")
	placed_machines.clear()
	heart_events_seen.clear()
	rewarded_events.clear()
	festival_reward_claims.clear()
	story_events.clear()
	public_facilities.clear()
	greenhouse_plots.clear()
	greenhouse_bonus_slots = 0
	reserved_items.clear()
	seen_dialogue_ids.clear()
	received_mails.clear()
	read_mails.clear()
	claimed_mails.clear()
	discovered_npc_tastes.clear()
	machine_counter = 0
	if grant_starter_kit:
		inventory["carrot_seed"] = 10
		inventory["parsnip_seed"] = 10
		inventory["wood"] = 10
		inventory["honey_pastry"] = 3
		inventory["milk"] = 2
		inventory["wildflower"] = 2
	inventory_order.sort_custom(func(a: String, b: String) -> bool:
		var ca := int(inventory.get(a, 0)) > 0
		var cb := int(inventory.get(b, 0)) > 0
		if ca != cb:
			return ca
		return false
	)
	picked_flower_ids = []
	farm_plots = {}
	tilled_plots = {}
	plot_fertilizers = {}
	active_seed_id = ""
	active_fertilizer_id = ""
	water_can_charges = 40
	chest_inventories = {}
	unlocked_recipes = STARTER_COOK_RECIPES.duplicate()
	tv_watched_day = ""
	fish_records = {}
	equipped_ring_1 = ""
	equipped_ring_2 = ""
	equipped_boots = ""
	chosen_professions = {}
	active_buffs = {}
	coins = 100 if grant_starter_kit else 20
	active_tool = "seed"
	player_outfit_style = "classic"
	player_hair_style = "curlyhair"
	unlocked_codex = []
	gather_cooldowns = {}
	mine_ladders.clear()
	opened_chests = []
	best_ski_time = 0.0
	clock_minutes = CLOCK_START_MINUTES
	_clock_tick_accum = 0.0
	fullness = 100.0
	max_energy = MAX_ENERGY
	energy = MAX_ENERGY
	max_health = MAX_HEALTH
	health = MAX_HEALTH
	mine_floor = 1
	mine_deepest = 1
	daily_luck = _roll_daily_luck()
	festival_claims = {}
	shipping_bin = {}
	last_shipping_report = {}
	times_passed_out = 0
	total_shipped_gold = 0
	total_harvests = 0
	total_fish_caught = 0
	total_cooked_dishes = 0
	total_crafted_items = 0
	duty_shifts_completed = 0
	communal_meals_attended = 0
	standing_orders_completed = 0
	story_event_days.clear()
	last_communal_meal_week = -1
	last_tea_corner_day = -1
	last_seed_swap_day = -1
	last_duty_shift_week = -1
	current_standing_order = {}
	valley_reputation = 0
	tool_levels = {"axe": 0, "pickaxe": 0, "water": 0, "rod": 0, "shovel": 0, "sword": 0}
	owned_tools = (["seed", "water", "harvest", "axe", "pickaxe", "shovel"] as Array[String]).duplicate() if grant_starter_kit else STARTER_TOOLS.duplicate()
	skills = {"farming": 0, "mining": 0, "foraging": 0, "fishing": 0, "combat": 0}
	npc_friendship = {}
	npc_gifts_today = {}
	animals_cared_today = {}
	available_quests.clear()
	active_quests.clear()
	bundles_completed.clear()
	bundle_donations = {}
	companion_dating = false
	companion_married = false
	farmhouse_level = 1
	farm_buildings = {}
	festival_scores = {}
	local_claim_box = []
	current_farm_owner_uid = ""
	current_farm_perms = {}
	farm_eviction_seconds = 0.0
	server_empty_since_unix = 0
	server_offline_days_settled = 0
	server_festival_paused = false
	generate_daily_quests(true)
	check_and_deliver_daily_mail(false)
	_update_window_title()
	affection_changed.emit(affection)
	coins_changed.emit(coins)
	tool_changed.emit(active_tool)
	tools_changed.emit()
	outfit_changed.emit()
	codex_changed.emit()
	inventory_changed.emit("wildflower", 0)
	season_changed.emit(current_season)
	date_changed.emit(current_year, current_season, current_day)
	weather_changed.emit(current_weather)
	clock_changed.emit(clock_minutes)
	energy_changed.emit(energy, max_energy)
	health_changed.emit(health, max_health)
	state_changed.emit()
func add_affection(delta: int, play_sound: bool = true) -> void:
	affection = maxi(0, affection + delta)
	if delta > 0 and play_sound:
		AudioManager.play_sfx("affection_up", 1.0, 1.0)
	affection_changed.emit(affection)
	state_changed.emit()


func add_story_affection(npc_id: String, delta: int) -> void:
	# Story/gift choices feed the same heart currency every NPC uses. The companion
	# also keeps the legacy `affection` counter that gates its dialogue tiers.
	if delta == 0:
		return
	var target := npc_id if not npc_id.is_empty() else "companion"
	if target == "companion":
		add_affection(delta, false)
	add_npc_friendship(target, delta * 25)
	affection_changed.emit(affection)
	state_changed.emit()


func set_flag(flag_name: String, value: Variant = true) -> void:
	story_flags[flag_name] = value
	state_changed.emit()


func get_flag(flag_name: String, default_value: Variant = false) -> Variant:
	return story_flags.get(flag_name, default_value)


func add_item(item_id: String, amount: int = 1) -> void:
	var current := int(inventory.get(item_id, 0))
	var updated := maxi(0, current + amount)
	inventory[item_id] = updated
	if not (item_id in inventory_order):
		inventory_order.append(item_id)
	if amount > 0 and not (item_id in unlocked_codex):
		unlocked_codex.append(item_id)
		codex_changed.emit()
	inventory_changed.emit(item_id, updated)
	state_changed.emit()
func consume_item(item_id: String, amount: int = 1) -> bool:
	# amount -5 used to pass the `current < amount` test and *create* five items
	# (current - (-5)); consuming nothing is the only sane reading of <= 0.
	if amount <= 0:
		return true
	var current := int(inventory.get(item_id, 0))
	if current < amount:
		return false
	var updated := current - amount
	inventory[item_id] = updated
	inventory_changed.emit(item_id, updated)
	state_changed.emit()
	return true


func get_item_count(item_id: String) -> int:
	return int(inventory.get(item_id, 0))
func get_item_icon(item_id: String) -> String:
	return str(ITEM_ICONS.get(item_id, "res://assets/ui/tools/seed.png"))


func add_coins(amount: int) -> void:
	if amount == 0:
		return
	coins = maxi(0, coins + amount)
	coins_changed.emit(coins)
	state_changed.emit()


func spend_coins(amount: int) -> bool:
	if amount < 0 or coins < amount:
		return false
	if amount > 0:
		coins -= amount
		coins_changed.emit(coins)
		state_changed.emit()
	return true


func set_active_tool(tool_id: String) -> bool:
	if not (tool_id in TOOL_ORDER):
		return false
	if not has_tool(tool_id):
		var lock_name := str(TOOL_META.get(tool_id, {}).get("name", tool_id))
		toast_requested.emit("还没有%s——%s" % [lock_name, get_tool_unlock_hint(tool_id)])
		return false
	active_tool = tool_id
	tool_changed.emit(active_tool)
	return true


func has_tool(tool_id: String) -> bool:
	return tool_id in owned_tools


func unlock_tool(tool_id: String) -> bool:
	if not (tool_id in TOOL_ORDER) or has_tool(tool_id):
		return false
	owned_tools.append(tool_id)
	toast_requested.emit("获得%s！" % str(TOOL_META[tool_id]["name"]))
	tools_changed.emit()
	state_changed.emit()
	return true


func get_tool_price(tool_id: String) -> int:
	return int(TOOL_PURCHASE_PRICES.get(tool_id, 0))


func buy_tool(tool_id: String) -> bool:
	if has_tool(tool_id):
		return false
	var price := get_tool_price(tool_id)
	if price <= 0:
		return false
	var buy_name := str(TOOL_META.get(tool_id, {}).get("name", tool_id))
	if coins < price:
		toast_requested.emit("金币不够：%s 需要 %d 金币" % [buy_name, price])
		return false
	coins -= price
	coins_changed.emit(coins)
	AudioManager.play_sfx("coin_clink", 0.96, 1.06)
	unlock_tool(tool_id)
	return true


func get_tool_unlock_hint(tool_id: String) -> String:
	return "尚未获得 · %s" % str(TOOL_SOURCES.get(tool_id, "村民或铁匠铺"))


func set_player_appearance(style: String, hair: String = player_hair_style) -> void:
	var next_style := "sunnyside" if style == "sunnyside" else "classic"
	var next_hair := hair if hair in SUNNYSIDE_HAIRS else player_hair_style
	var changed := next_style != player_outfit_style or next_hair != player_hair_style
	player_outfit_style = next_style
	player_hair_style = next_hair
	outfit_changed.emit()
	state_changed.emit()
	# Re-selecting the current outfit/hair is common in the wardrobe UI; it must
	# not broadcast a no-op reliable RPC to every nearby player.
	if changed and NetworkManager.is_client():
		NetworkManager.send_appearance_change(player_gender, player_outfit_style, player_hair_style)


func set_gather_cooldown(node_id: String, seconds: float) -> void:
	if node_id.is_empty():
		return
	if seconds <= 0.0:
		gather_cooldowns.erase(node_id)
	else:
		gather_cooldowns[node_id] = seconds
	state_changed.emit()


func get_gather_cooldown(node_id: String) -> float:
	return maxf(0.0, float(gather_cooldowns.get(node_id, 0.0)))


func tick_gatherables(delta: float) -> void:
	if delta <= 0.0 or gather_cooldowns.is_empty():
		return
	var expired: Array[String] = []
	for k in gather_cooldowns.keys():
		var rem := float(gather_cooldowns[k]) - delta
		if rem <= 0.0:
			expired.append(str(k))
		else:
			gather_cooldowns[k] = rem
	if not expired.is_empty():
		for k in expired:
			gather_cooldowns.erase(k)
		state_changed.emit()


func mark_chest_opened(chest_id: String) -> void:
	if chest_id.is_empty() or (chest_id in opened_chests):
		return
	opened_chests.append(chest_id)
	state_changed.emit()


func is_chest_opened(chest_id: String) -> bool:
	return chest_id in opened_chests


func record_ski_time(seconds: float) -> bool:
	if seconds <= 0.0:
		return false
	if best_ski_time <= 0.0 or seconds < best_ski_time:
		best_ski_time = seconds
		state_changed.emit()
		return true
	return false


func sell_surplus_produce() -> Dictionary:
	var total_units := 0
	var earned := 0
	for item_id in ITEM_SELL_PRICES.keys():
		var key := str(item_id)
		if KEEPSAKE_SHORT_NAMES.has(key) or key.ends_with("_seed") or key == "wildflower":
			continue
		var cnt := get_item_count(key)
		if cnt <= 0:
			continue
		var unit_price := get_effective_sell_price(key)
		total_units += cnt
		earned += cnt * unit_price
		inventory[key] = 0
		inventory_changed.emit(key, 0)
	if earned > 0:
		AudioManager.play_sfx("coin_clink", 0.94, 1.06)
		add_coins(earned)
	elif total_units > 0:
		state_changed.emit()
	return {"items_sold": total_units, "coins_earned": earned}

func mark_flower_picked(flower_id: String) -> void:
	if not (flower_id in picked_flower_ids):
		picked_flower_ids.append(flower_id)
	add_item("wildflower", 1)
	toast_requested.emit("采摘了山野花 (+1)")


func is_flower_picked(flower_id: String) -> bool:
	return flower_id in picked_flower_ids


func get_farm_plot(plot_id: String) -> Dictionary:
	var plot: Variant = farm_plots.get(plot_id, null)
	if typeof(plot) != TYPE_DICTIONARY:
		return {}
	return (plot as Dictionary).duplicate(true)


func plant_crop(plot_id: String, crop_id: String) -> bool:
	if not FARM_CROPS.has(crop_id) or farm_plots.has(plot_id):
		return false
	if plot_id.strip_edges().is_empty():
		return false
	var crop: Dictionary = FARM_CROPS[crop_id]
	var crop_name := str(crop["name"])
	var crop_season := str(crop.get("season", "spring"))
	if crop_season != current_season and not is_greenhouse_plot(plot_id):
		toast_requested.emit("%s只能在%s户外播种，或种在庭院有限温室/室内育苗盘中" % [crop_name, get_season_name(crop_season)])
		return false
	var seed_item := str(crop["seed_item"])
	if not consume_item(seed_item, 1):
		toast_requested.emit("没有%s种子了，去找阿禾领取吧" % crop_name)
		return false
	farm_plots[plot_id] = {
		"crop": crop_id,
		"stage": 0,
		"growth": 0.0,
		"watered": false,
		"fertilizer": str(plot_fertilizers.get(plot_id, "")),
	}
	toast_requested.emit("播下了%s种子，再按 E/F 浇水" % crop_name)
	farm_changed.emit()
	return true


func snap_farm_pos(pos: Vector2) -> Vector2:
	return Vector2(
		round(pos.x / FARM_GRID_SIZE.x) * FARM_GRID_SIZE.x,
		round(pos.y / FARM_GRID_SIZE.y) * FARM_GRID_SIZE.y
	)


func make_free_plot_id(scene_id: String, snapped_pos: Vector2) -> String:
	return "free_%s_%d_%d" % [
		scene_id,
		int(round(snapped_pos.x / FARM_GRID_SIZE.x)),
		int(round(snapped_pos.y / FARM_GRID_SIZE.y)),
	]


func on_village_road(scene_id: String, pos: Vector2) -> bool:
	return scene_id == "windmill_market" and (absf(pos.y - 236) < 28 or absf(pos.x - 760) < 24)


func till_ground(scene_id: String, world_pos: Vector2) -> String:
	if on_village_road(scene_id, snap_farm_pos(world_pos)):
		return ""
	if not (scene_id in ["cottage_yard", "windmill_market"]):
		return ""
	if tilled_plots.size() >= MAX_FREE_TILLED_PLOTS:
		toast_requested.emit("已达到开垦上限（%d 块），先清理闲置耕地吧" % MAX_FREE_TILLED_PLOTS)
		return ""
	var sp := snap_farm_pos(world_pos)
	var pid := make_free_plot_id(scene_id, sp)
	if tilled_plots.has(pid):
		return ""
	tilled_plots[pid] = {"scene_id": scene_id, "x": sp.x, "y": sp.y}
	farm_changed.emit()
	state_changed.emit()
	return pid


func untill_ground(plot_id: String) -> bool:
	if not plot_id.begins_with("free_") or farm_plots.has(plot_id):
		return false
	if not tilled_plots.has(plot_id):
		return false
	tilled_plots.erase(plot_id)
	plot_fertilizers.erase(plot_id)
	farm_changed.emit()
	state_changed.emit()
	return true


func set_active_seed(seed_id: String) -> void:
	if seed_id.is_empty():
		active_seed_id = ""
	elif seed_id.ends_with("_seed") and FARM_CROPS.has(seed_id.trim_suffix("_seed")):
		active_seed_id = seed_id
		active_fertilizer_id = ""
	state_changed.emit()


func get_owned_seeds() -> Array[String]:
	var out: Array[String] = []
	for crop_id in FARM_CROPS.keys():
		var sid := str(FARM_CROPS[crop_id].get("seed_item", "%s_seed" % crop_id))
		if get_item_count(sid) > 0:
			out.append(sid)
	return out


func cycle_active_seed(step: int = 1) -> String:
	var owned := get_owned_seeds()
	if owned.is_empty():
		active_seed_id = ""
		return ""
	var idx := owned.find(active_seed_id)
	if idx < 0:
		idx = 0
	else:
		idx = (idx + step + owned.size()) % owned.size()
	active_seed_id = owned[idx]
	active_fertilizer_id = ""
	state_changed.emit()
	return active_seed_id


func resolve_seed_for_plot(plot_id: String, fallback_crop: String = "") -> String:
	var gh := is_greenhouse_plot(plot_id)
	if not active_seed_id.is_empty():
		var act_crop := active_seed_id.trim_suffix("_seed")
		if FARM_CROPS.has(act_crop) and get_item_count(active_seed_id) > 0:
			var act_season := str(FARM_CROPS[act_crop].get("season", "spring"))
			if gh or act_season == current_season:
				return act_crop
	if not fallback_crop.is_empty() and FARM_CROPS.has(fallback_crop):
		var fb_seed := "%s_seed" % fallback_crop
		if get_item_count(fb_seed) > 0:
			var fb_season := str(FARM_CROPS[fallback_crop].get("season", "spring"))
			if gh or fb_season == current_season:
				return fallback_crop
	for raw_cid in FARM_CROPS.keys():
		var cid := str(raw_cid)
		var sid := str(FARM_CROPS[cid].get("seed_item", "%s_seed" % cid))
		if get_item_count(sid) <= 0:
			continue
		var c_season := str(FARM_CROPS[cid].get("season", "spring"))
		if gh or c_season == current_season:
			return cid
	return ""


func get_plot_fertilizer(plot_id: String) -> String:
	if farm_plots.has(plot_id) and typeof(farm_plots[plot_id]) == TYPE_DICTIONARY:
		var pf := str((farm_plots[plot_id] as Dictionary).get("fertilizer", ""))
		if not pf.is_empty():
			return pf
	return str(plot_fertilizers.get(plot_id, ""))


func apply_fertilizer(plot_id: String, fert_id: String) -> bool:
	if not FERTILIZER_DEFS.has(fert_id) or get_item_count(fert_id) <= 0:
		return false
	if get_plot_fertilizer(plot_id) == fert_id:
		toast_requested.emit("这块耕地已经施过同样的肥料了")
		return false
	if farm_plots.has(plot_id) and typeof(farm_plots[plot_id]) == TYPE_DICTIONARY:
		var p := farm_plots[plot_id] as Dictionary
		if int(p.get("stage", 0)) >= FARM_MAX_STAGE:
			toast_requested.emit("作物已经成熟，不需要施肥啦")
			return false
		p["fertilizer"] = fert_id
	if not consume_item(fert_id, 1):
		return false
	plot_fertilizers[plot_id] = fert_id
	var f_name := str((FERTILIZER_DEFS[fert_id] as Dictionary).get("name", fert_id))
	toast_requested.emit("已施撒%s！" % f_name)
	farm_changed.emit()
	return true


func buy_fertilizer(fert_id: String, price: int) -> bool:
	if not FERTILIZER_DEFS.has(fert_id):
		return false
	if coins < price:
		toast_requested.emit("金币不足，还需 %d 金币" % (price - coins))
		AudioManager.play_sfx("ui_cancel")
		return false
	spend_coins(price)
	add_item(fert_id, 1)
	toast_requested.emit("购买了 %s ×1（-%d 金币）" % [str(ITEM_NAMES.get(fert_id, fert_id)), price])
	AudioManager.play_sfx("coin_clink", 0.96, 1.08)
	return true


func get_water_can_max() -> int:
	return 40 + 15 * get_tool_level("water")


func refill_water_can() -> void:
	water_can_charges = get_water_can_max()
	state_changed.emit()


func use_water_can_charge(amount: int = 1) -> void:
	if amount <= 0:
		return
	water_can_charges = maxi(0, water_can_charges - amount)
	state_changed.emit()


func water_crop(plot_id: String) -> bool:
	var plot: Variant = farm_plots.get(plot_id, null)
	if typeof(plot) != TYPE_DICTIONARY:
		return false
	var plots: Dictionary = plot as Dictionary
	if int(plots.get("stage", 0)) >= FARM_MAX_STAGE or bool(plots.get("watered", false)):
		return false
	plots["watered"] = true
	var crop: Dictionary = FARM_CROPS.get(str(plots.get("crop", "")), {})
	toast_requested.emit("给%s浇了水" % str(crop.get("name", "作物")))
	if is_story_event_completed("spring_s01_arrival") and not is_story_event_completed("spring_s02_three_plots"):
		var watered_cnt := 0
		for raw_k in farm_plots.keys():
			var pv: Variant = farm_plots[raw_k]
			if typeof(pv) == TYPE_DICTIONARY and bool((pv as Dictionary).get("watered", false)):
				watered_cnt += 1
		if watered_cnt >= 3:
			advance_story_event("spring_s02_three_plots", "done", "watered_three", true, true)
			toast_requested.emit("已照料满 3 格春田！周伯还在林间小站惦记那张缺腿长凳")
	farm_changed.emit()
	return true


func advance_farm_day() -> bool:
	# One farm day: watered crops advance a stage, then every bed dries out so the
	# player must walk back and water again each morning (Stardew-style ritual).
	var advanced := _advance_watered_crops()
	for plot_id in farm_plots.keys():
		var raw: Variant = farm_plots[plot_id]
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var plot := raw as Dictionary
		var fert := str(plot.get("fertilizer", plot_fertilizers.get(str(plot_id), "")))
		if fert == "retaining_soil" and int(plot.get("stage", 0)) < FARM_MAX_STAGE and _weather_rng.randf() < 0.50:
			plot["watered"] = true
		else:
			plot["watered"] = false
		plot["growth"] = 0.0
	return advanced


func get_farm_plot_days_left(plot_id: String) -> int:
	var plot := get_farm_plot(plot_id)
	if plot.is_empty():
		return 0
	return maxi(0, FARM_MAX_STAGE - int(plot.get("stage", 0)))


func harvest_crop(plot_id: String) -> bool:
	var plot: Variant = farm_plots.get(plot_id, null)
	if typeof(plot) != TYPE_DICTIONARY:
		return false
	var plots: Dictionary = plot as Dictionary
	if int(plots.get("stage", 0)) < FARM_MAX_STAGE:
		return false
	var crop: Dictionary = FARM_CROPS.get(str(plots.get("crop", "")), {})
	if crop.is_empty():
		return false
	var crop_name := str(crop["name"])
	var regrow_days := int(crop.get("regrow", 0))
	var fert := str(plots.get("fertilizer", plot_fertilizers.get(plot_id, "")))
	if regrow_days > 0:
		farm_plots[plot_id] = {
			"crop": str(plots.get("crop", "")),
			"stage": maxi(0, FARM_MAX_STAGE - regrow_days),
			"growth": 0.0,
			"watered": false,
			"fertilizer": fert,
		}
	else:
		farm_plots.erase(plot_id)
		plot_fertilizers.erase(plot_id)
	total_harvests += 1
	if not is_story_event_completed("spring_s04_first_harvest") and is_story_event_completed("spring_s03_bench"):
		advance_story_event("spring_s04_first_harvest", "harvested", "keep_or_ship", false, false)
	var quality_bonus := 0
	var quality_tag := ""
	var farming_lv := get_skill_level("farming")
	var quality_roll := clampf(_weather_rng.randf() - daily_luck - (0.25 if fert == "quality_fertilizer" else 0.0), 0.0, 1.0)
	if quality_roll < 0.02 * float(farming_lv):
		quality_bonus = 8
		quality_tag = "（金质 +8金币）"
	elif quality_roll < 0.08 + 0.02 * float(farming_lv):
		quality_bonus = 3
		quality_tag = "（银质 +3金币）"
	add_item(str(crop["produce_item"]), 1)
	add_item(str(crop["seed_item"]), 1)
	if quality_bonus > 0:
		add_coins(quality_bonus)
	advance_quests("harvest", 1)
	toast_requested.emit("收获：%s ×1%s（留种 ×1）" % [crop_name, quality_tag])
	farm_changed.emit()
	return true


func get_farm_summary() -> String:
	var counts: Array[int] = []
	for crop_id in FARM_PLOT_ORDER:
		var crop: Dictionary = FARM_CROPS[crop_id]
		counts.append(get_item_count(str(crop["produce_item"])))
	return "田园：🥕 %d · 🥬 %d · 🎃 %d · 🌻 %d" % [counts[0], counts[1], counts[2], counts[3]]


func is_farm_bundle_ready() -> bool:
	if get_available_harvest_item().is_empty():
		return false
	for crop_id in FARM_PLOT_ORDER:
		var crop: Dictionary = FARM_CROPS[crop_id]
		if get_item_count(str(crop["produce_item"])) < 1:
			return false
	return true


func get_available_harvest_item() -> String:
	for crop_id in FARM_PLOT_ORDER:
		var crop: Dictionary = FARM_CROPS[crop_id]
		if get_item_count(str(crop["produce_item"])) > 0:
			return str(crop["produce_item"])
	return ""


func format_story_text(raw: String) -> String:
	return raw.replace("{game_title}", GAME_TITLE) \
		.replace("{player_name}", player_name) \
		.replace("{companion_name}", get_companion_name()) \
		.replace("{season_name}", get_season_name()) \
		.replace("{weather_name}", get_weather_name()) \
		.replace("{date_text}", get_date_text())
func get_keepsake_summary() -> String:
	var owned: Array[String] = []
	for k in [
		"valley_postcard",
		"floral_tea",
		"honey_pastry",
		"season_sketch",
		"farm_basket",
		"artisan_toolset",
		"starlight_lantern",
		"alpine_ski_medal",
	]:
		var cnt := get_item_count(k)
		if cnt > 0:
			var label := str(KEEPSAKE_SHORT_NAMES.get(k, k))
			owned.append(label if cnt == 1 else "%s×%d" % [label, cnt])
	if owned.is_empty():
		return "信物：暂无"
	return "信物：" + " · ".join(owned)


func get_current_wish_hint() -> String:
	if not bool(get_flag("met_companion", false)):
		return "心愿：在林间小站与等候的%s打招呼" % get_companion_name()
	if not bool(get_flag("got_postcard", false)):
		return "心愿：在林间小站找老站长周伯聊聊山谷往事"
	if not bool(get_flag("got_floral_tea", false)):
		return "心愿：采摘山野花，去溪流花谷请花匠杏儿调配花草茶"
	if not bool(get_flag("got_pastry", false)):
		return "心愿：把清香花草茶送给橡树小屋庭院的梅婶品尝"
	if not bool(get_flag("tea_party_done", false)):
		return "心愿：带着蜂蜜茶点去庭院找%s举办茶话会" % get_companion_name()
	if not bool(get_flag("got_sketch", false)):
		return "心愿：去溪流花谷木桥畔找画师沈墨聊聊四季写生"
	if not bool(get_flag("gave_sketch", false)) and get_item_count("season_sketch") > 0:
		return "心愿：把沈墨画的溪谷速写拿给庭院的%s看看" % get_companion_name()
	if not bool(get_flag("season_promise_made", false)):
		return "心愿：与%s在庭院樱树长椅小憩，许下四季约定" % get_companion_name()
	return "心愿：四季常伴 · 切换春夏秋冬去听听大家的新话题吧"

func get_season_name(season_id: String = current_season) -> String:
	var meta: Dictionary = SEASON_META.get(season_id, SEASON_META["spring"])
	return str(meta["name"])


func get_season_badge(season_id: String = current_season) -> String:
	var meta: Dictionary = SEASON_META.get(season_id, SEASON_META["spring"])
	return str(meta["badge"])


func get_season_short(season_id: String = current_season) -> String:
	var meta: Dictionary = SEASON_META.get(season_id, SEASON_META["spring"])
	return str(meta["short"])


func get_season_weights(season_id: String = current_season) -> Vector4:
	match season_id:
		"summer":
			return Vector4(0.0, 1.0, 0.0, 0.0)
		"autumn":
			return Vector4(0.0, 0.0, 1.0, 0.0)
		"winter":
			return Vector4(0.0, 0.0, 0.0, 1.0)
		_:
			return Vector4(1.0, 0.0, 0.0, 0.0)


func get_date_text() -> String:
	return "第 %d 年 · %s %d 日" % [current_year, get_season_name(), current_day]


func get_weekday_name() -> String:
	return WEEKDAY_NAMES[(current_day - 1) % WEEKDAY_NAMES.size()]


func get_clock_text() -> String:
	var total := clock_minutes % 1440
	var h := int(total / 60)
	var m := total % 60
	var suffix := " 次日" if clock_minutes >= 1440 else ""
	return "%02d:%02d%s" % [h, m, suffix]


func get_clock_phase_text() -> String:
	if clock_minutes < 480:
		return "清晨"
	if clock_minutes < 720:
		return "上午"
	if clock_minutes < 840:
		return "正午"
	if clock_minutes < 1080:
		return "下午"
	if clock_minutes < 1200:
		return "傍晚"
	if clock_minutes < 1380:
		return "夜晚"
	return "深夜"


func get_clock_ratio() -> float:
	return clampf(
		float(clock_minutes - CLOCK_START_MINUTES) / float(CLOCK_END_MINUTES - CLOCK_START_MINUTES),
		0.0, 1.0
	)


func is_late_night() -> bool:
	return clock_minutes >= 24 * 60


func set_clock(minutes: int) -> void:
	clock_minutes = clampi(minutes, CLOCK_START_MINUTES, CLOCK_END_MINUTES)
	clock_changed.emit(clock_minutes)
	state_changed.emit()


func tick_clock(delta: float) -> void:
	if not auto_day_cycle or delta <= 0.0:
		return
	_clock_tick_accum += delta
	while _clock_tick_accum >= REAL_SECONDS_PER_CLOCK_TICK:
		_clock_tick_accum -= REAL_SECONDS_PER_CLOCK_TICK
		clock_minutes += CLOCK_TICK_MINUTES
		if not NetworkManager.is_client():
			fullness -= HUNGER_PER_TICK
		if clock_minutes >= CLOCK_END_MINUTES:
			clock_minutes = CLOCK_END_MINUTES
			clock_changed.emit(clock_minutes)
			_pass_out_at_two_am()
			return
		clock_changed.emit(clock_minutes)


func can_spend_energy(amount: float) -> bool:
	return amount <= 0.0 or energy > 0.0


func spend_energy(amount: float) -> bool:
	if amount <= 0.0:
		return true
	if energy <= 0.0:
		toast_requested.emit("体力耗尽了……按 [X] 吃点东西恢复体力")
		return false
	energy = maxf(0.0, energy - effort_cost(amount,fullness))
	if NetworkManager.is_client():
		NetworkManager.send_player_action("effort", {"base":amount})
	else:
		fullness -= amount * 0.25
	energy_changed.emit(energy, max_energy)
	if energy <= 0.0:
		toast_requested.emit("体力见底！再勉强活动会累倒的")
	return true


func restore_energy(amount: float) -> float:
	var before := energy
	energy = clampf(energy + amount, 0.0, max_energy)
	var gained := energy - before
	if not is_zero_approx(gained):
		energy_changed.emit(energy, max_energy)
		state_changed.emit()
	return gained


func eat_best_food() -> Dictionary:
	var best := ""
	var best_gain := -1.0
	for key in ENERGY_FOOD_RESTORE:
		if get_item_count(key) <= 0:
			continue
		var gain := minf(max_energy-energy, ENERGY_FOOD_RESTORE[key]) + minf(100.0-fullness, FOOD_FULLNESS[key])
		if gain > best_gain:
			best = key
			best_gain = gain
	if best.is_empty():
		toast_requested.emit("没有食物 · 溪谷有红莓可采")
		return {}
	return _eat(best)


func set_health(value: float) -> void:
	health = clampf(value, 0.0, max_health)
	health_changed.emit(health, max_health)
	state_changed.emit()


func damage_health(amount: float) -> float:
	if amount <= 0.0:
		return health
	set_health(health - amount)
	return health


func heal_health(amount: float) -> float:
	var before := health
	set_health(health + amount)
	return health - before


func handle_player_death() -> int:
	if NetworkManager.is_client():
		# The server owns coins; deducting locally would only be undone by the
		# next delta. Let the server settle the loss and toast, revive locally.
		NetworkManager.send_player_action("player_died", {})
		health = maxf(1.0, max_health * 0.6)
		health_changed.emit(health, max_health)
		state_changed.emit()
		return 0
	var loss := mini(PASS_OUT_GOLD_CAP, int(round(float(coins) * 0.10)))
	if loss > 0:
		coins = maxi(0, coins - loss)
		coins_changed.emit(coins)
	health = maxf(1.0, max_health * 0.6)
	health_changed.emit(health, max_health)
	toast_requested.emit("你被击倒了……损失 %d 金币，被送回小屋庭院" % loss)
	state_changed.emit()
	return loss


func enter_mine_floor(floor_num: int) -> void:
	mine_floor = clampi(floor_num, 1, 999)
	mine_deepest = maxi(mine_deepest, mine_floor)
	state_changed.emit()


func record_mine_ladder(floor_num: int, pos: Vector2) -> void:
	if floor_num < 1:
		return
	mine_ladders[floor_num] = Vector2(
		clampf(pos.x, -100000.0, 100000.0),
		clampf(pos.y, -100000.0, 100000.0)
	)
	while mine_ladders.size() > MAX_TRACKED_MINE_FLOORS:
		var floors: Array = mine_ladders.keys()
		floors.sort()
		mine_ladders.erase(floors[0])


func eat_item(item_id: String) -> float:
	return float(_eat(item_id).get("energy",0.0))


func _eat(item_id: String) -> Dictionary:
	if not ENERGY_FOOD_RESTORE.has(item_id) or get_item_count(item_id) <= 0:
		return {}
	if energy >= max_energy and fullness >= 100.0:
		toast_requested.emit("体力和饱腹已满")
		return {}
	if NetworkManager.is_client() and NetworkManager.client_welcome_received:
		NetworkManager.send_player_action("eat_item", {"item_id":item_id})
		return {"item":item_id,"energy":0.0}
	if not consume_item(item_id,1):
		return {}
	var before := fullness
	fullness += float(FOOD_FULLNESS[item_id])
	var house_bonus := 1.0 + (0.30 if farmhouse_level >= 3 else (0.15 if farmhouse_level >= 2 else 0.0))
	var gained := restore_energy(float(ENERGY_FOOD_RESTORE[item_id]) * house_bonus)
	var buff_applied := _apply_food_buff(item_id)
	if item_id == "hot_cocoa":
		active_buffs["speed"] = {"value": 0.15, "remaining": 180.0, "label": "暖身+15%"}
		buff_applied = true
		state_changed.emit()
	AudioManager.play_sfx("eat_crunch", 0.94, 1.08)
	var extra_buff := " · 获得增益！" if buff_applied else ""
	toast_requested.emit(food_message(item_id,gained,fullness-before) + extra_buff)
	AudioManager.play_sfx("pickup_flower",1.04,1.12)
	return {"item":item_id,"energy":gained,"fullness":fullness-before}


func _apply_food_buff(item_id: String) -> bool:
	var rec := get_cook_recipe(item_id)
	if rec.is_empty() or not rec.has("buff"):
		return false
	var buff: Dictionary = rec["buff"]
	var dur := float(buff.get("duration", 180.0))
	var applied := false
	for raw_k in buff.keys():
		var k := str(raw_k)
		if k == "duration":
			continue
		var v := float(buff[raw_k])
		var lbl := k
		match k:
			"speed": lbl = "移速+%d%%" % int(round(v * 100.0))
			"luck": lbl = "运气+%.2f" % v
			"fishing": lbl = "钓鱼+%d" % int(v)
			"mining": lbl = "采矿+%d" % int(v)
			"defense": lbl = "防御+%d" % int(v)
		active_buffs[k] = {"value": v, "remaining": dur, "label": lbl}
		applied = true
	if applied:
		state_changed.emit()
	return applied


func tick_buffs(delta: float) -> void:
	if delta <= 0.0 or active_buffs.is_empty():
		return
	var expired: Array[String] = []
	for raw_k in active_buffs.keys():
		var k := str(raw_k)
		var b: Dictionary = active_buffs[raw_k]
		var rem := float(b.get("remaining", 0.0)) - delta
		if rem <= 0.0:
			expired.append(k)
		else:
			b["remaining"] = rem
	if not expired.is_empty():
		for k in expired:
			active_buffs.erase(k)
		state_changed.emit()


func get_buff_value(buff_key: String) -> float:
	if not active_buffs.has(buff_key):
		return 0.0
	return float((active_buffs[buff_key] as Dictionary).get("value", 0.0))


func get_effective_luck() -> float:
	return clampf(daily_luck + get_buff_value("luck"), -0.1, 0.25)


func get_fishing_buff_levels() -> int:
	return int(round(get_buff_value("fishing")))


func get_move_speed_multiplier() -> float:
	var mult := 1.0 + get_buff_value("speed")
	if not equipped_boots.is_empty() and EQUIPMENT_DEFS.has(equipped_boots):
		mult += float((EQUIPMENT_DEFS[equipped_boots] as Dictionary).get("speed_mult", 0.0))
	return mult


func get_equipped_stat(stat_name: String) -> float:
	var total := 0.0
	for eq_id in [equipped_ring_1, equipped_ring_2, equipped_boots]:
		if not eq_id.is_empty() and EQUIPMENT_DEFS.has(eq_id):
			total += float((EQUIPMENT_DEFS[eq_id] as Dictionary).get(stat_name, 0.0))
	return total


func equip_item(item_id: String) -> bool:
	if not EQUIPMENT_DEFS.has(item_id) or get_item_count(item_id) <= 0:
		return false
	var slot := str((EQUIPMENT_DEFS[item_id] as Dictionary).get("slot", ""))
	if slot == "boots":
		equipped_boots = item_id
	elif slot == "ring":
		if equipped_ring_1 == item_id or equipped_ring_2 == item_id:
			return true
		if equipped_ring_1.is_empty():
			equipped_ring_1 = item_id
		elif equipped_ring_2.is_empty():
			equipped_ring_2 = item_id
		else:
			equipped_ring_1 = item_id
	else:
		return false
	state_changed.emit()
	toast_requested.emit("已装备：%s" % str(ITEM_NAMES.get(item_id, item_id)))
	return true


func unequip_item(item_id: String) -> bool:
	if item_id.is_empty():
		return false
	var removed := false
	if equipped_ring_1 == item_id:
		equipped_ring_1 = ""
		removed = true
	if equipped_ring_2 == item_id:
		equipped_ring_2 = ""
		removed = true
	if equipped_boots == item_id:
		equipped_boots = ""
		removed = true
	if removed:
		state_changed.emit()
	return removed


func is_item_equipped(item_id: String) -> bool:
	return (not item_id.is_empty()) and (equipped_ring_1 == item_id or equipped_ring_2 == item_id or equipped_boots == item_id)


func has_profession(prof_id: String) -> bool:
	for k in chosen_professions.keys():
		if str(chosen_professions[k]) == prof_id:
			return true
	return false


func choose_profession(skill_id: String, tier: int, prof_id: String) -> bool:
	if not SKILL_PROFESSIONS.has(skill_id):
		return false
	if get_skill_level(skill_id) < tier:
		return false
	var opts: Array = (SKILL_PROFESSIONS[skill_id] as Dictionary).get(tier, [])
	var valid := false
	var prof_name := prof_id
	for raw in opts:
		if str((raw as Dictionary).get("id", "")) == prof_id:
			valid = true
			prof_name = str((raw as Dictionary).get("name", prof_id))
			break
	if not valid:
		return false
	chosen_professions["%s_%d" % [skill_id, tier]] = prof_id
	if prof_id == "fighter":
		max_health = MAX_HEALTH + float(get_skill_level("combat")) * 5.0 + 15.0
		health = minf(max_health, health + 15.0)
		health_changed.emit(health, max_health)
	toast_requested.emit("已选择专精：【%s】！" % prof_name)
	AudioManager.play_sfx("affection_up", 1.0, 1.08)
	state_changed.emit()
	return true


func get_combat_attack() -> Dictionary:
	var base := float(get_tool_power("sword") * 8 + get_skill_level("combat") * 2)
	var mult := 1.0 + get_equipped_stat("damage_mult")
	if has_profession("fighter"):
		mult += 0.10
	if has_profession("brute"):
		mult += 0.15
	var crit_chance := 0.06 + float(get_skill_level("combat")) * 0.02 + get_effective_luck() * 0.5
	if has_profession("scout"):
		crit_chance += 0.20
	var is_crit := _weather_rng.randf() < clampf(crit_chance, 0.0, 0.65)
	if is_crit:
		mult *= 2.5 if has_profession("desperado") else 1.75
	return {"damage": maxi(1, int(round(base * mult))), "crit": is_crit}


func get_player_defense() -> int:
	return int(round(get_equipped_stat("defense") + get_buff_value("defense") + float(get_skill_level("combat")) / 3.0))


func get_effective_sell_price(item_id: String) -> int:
	var base := int(ITEM_SELL_PRICES.get(item_id, 0))
	if base <= 0:
		return 0
	var mult := 1.0
	if has_profession("tiller") and FARM_CROPS.has(item_id):
		mult += 0.15
	if has_profession("rancher") and (item_id in ["egg", "milk", "wool", "mayonnaise", "cheese", "cloth"]):
		mult += 0.25
	if has_profession("artisan") and (item_id in ["wine", "jelly", "mayonnaise", "cheese", "cloth", "wild_honey"]):
		mult += 0.30
	if has_profession("fisher") and FISH_CATALOG.has(item_id):
		mult += 0.25
	if has_profession("angler") and FISH_CATALOG.has(item_id):
		mult += 0.25
	if has_profession("blacksmith") and (item_id in ["copper_bar", "iron_bar", "gold_bar", "iridium_bar"]):
		mult += 0.30
	if has_cc_unlock("panning") and FISH_CATALOG.has(item_id):
		mult += 0.15
	if has_cc_unlock("artisan_bonus") and (item_id in ["wine", "jelly", "mayonnaise", "cheese", "cloth", "wild_honey"]):
		mult += 0.10
	if has_cc_unlock("minecart") and (item_id in ["copper_ore", "iron_ore", "gold_ore", "iridium_ore", "crystal_gem"]):
		mult += 0.15
	if bool(farm_buildings.get("silo", false)) and (item_id in ["egg", "milk", "wool"]):
		mult += 0.25
	if bool(farm_buildings.get("coop_deluxe", false)) and (item_id in ["mayonnaise", "cheese", "cloth"]):
		mult += 0.20
	return maxi(1, int(round(float(base) * mult)))


func roll_fish_catch(scene_id: String, used_bait: bool = false) -> Dictionary:
	var loc := scene_id if scene_id in ["stream_valley", "mirror_lake", "mine"] else "stream_valley"
	var raining := current_weather in ["rainy", "thunderstorm"]
	var candidates: Array[String] = []
	for raw_id in FISH_CATALOG.keys():
		var fid := str(raw_id)
		var f: Dictionary = FISH_CATALOG[raw_id]
		if not (loc in (f["locs"] as Array)):
			continue
		if not (current_season in (f["seasons"] as Array)):
			continue
		var w_req := str(f.get("weather", "any"))
		if w_req == "rain" and not raining:
			continue
		if w_req == "sunny" and raining:
			continue
		if bool(f.get("leg", false)):
			var leg_chance := 0.05 + (0.04 if used_bait else 0.0) + maxf(0.0, get_effective_luck()) * 0.3
			if _weather_rng.randf() > leg_chance:
				continue
		candidates.append(fid)
	if candidates.is_empty():
		candidates.append("fish")
	var picked: String = candidates[_weather_rng.randi_range(0, candidates.size() - 1)]
	var meta: Dictionary = FISH_CATALOG.get(picked, FISH_CATALOG["fish"])
	var cm := _weather_rng.randi_range(int(meta.get("min_cm", 15)), int(meta.get("max_cm", 45)))
	return {
		"id": picked,
		"name": str(meta.get("name", ITEM_NAMES.get(picked, picked))),
		"diff": float(meta.get("diff", 0.5)),
		"cm": cm,
		"legendary": bool(meta.get("leg", false)),
	}


func record_fish_catch(fish_id: String, cm: int) -> bool:
	var prev: Dictionary = fish_records.get(fish_id, {"count": 0, "max_cm": 0})
	var is_record := cm > int(prev.get("max_cm", 0))
	fish_records[fish_id] = {
		"count": int(prev.get("count", 0)) + 1,
		"max_cm": maxi(int(prev.get("max_cm", 0)), cm),
	}
	total_fish_caught += 1
	state_changed.emit()
	return is_record


func crack_geode(geode_id: String = "") -> Dictionary:
	var target := geode_id
	if target.is_empty():
		if get_item_count("omni_geode") > 0:
			target = "omni_geode"
		elif get_item_count("geode") > 0:
			target = "geode"
	if target.is_empty() or get_item_count(target) <= 0:
		toast_requested.emit("背包里没有矿晶原石或万象晶球")
		return {"ok": false, "reason": "no_geode"}
	if coins < 25:
		toast_requested.emit("铁匠敲开晶球需要 25 金币")
		return {"ok": false, "reason": "no_coins"}
	spend_coins(25)
	consume_item(target, 1)
	var pool: Array[String] = ["coal", "copper_ore", "iron_ore", "rock", "crystal_gem", "gold_ore"]
	if target == "omni_geode":
		pool = ["iron_ore", "gold_ore", "crystal_gem", "iridium_ore", "coal", "copper_ore"]
	var reward: String = pool[_weather_rng.randi_range(0, pool.size() - 1)]
	var amt := 2 if (reward in ["coal", "rock", "copper_ore"]) else 1
	if has_profession("geologist") and _weather_rng.randf() < 0.35:
		amt *= 2
	add_item(reward, amt)
	add_skill_xp("mining", 4)
	AudioManager.play_sfx("rock_break", 0.96, 1.12)
	var r_name := str(ITEM_NAMES.get(reward, reward))
	toast_requested.emit("砸开%s：获得 %s ×%d！" % [str(ITEM_NAMES.get(target, target)), r_name, amt])
	return {"ok": true, "item": reward, "count": amt, "name": r_name}


func ship_item(item_id: String, count: int = 0) -> int:
	if item_id in KEEPSAKE_SHORT_NAMES or item_id.ends_with("_seed"):
		toast_requested.emit("这件物品更适合珍藏或留作种子，不放进出货箱")
		return 0
	if not ITEM_SELL_PRICES.has(item_id):
		toast_requested.emit("这件物品不能出货")
		return 0
	var have := get_item_count(item_id)
	var move_count := have if count <= 0 else mini(count, have)
	if move_count <= 0:
		return 0
	shipping_bin[item_id] = int(shipping_bin.get(item_id, 0)) + move_count
	inventory[item_id] = have - move_count
	inventory_changed.emit(item_id, have - move_count)
	advance_quests("ship", move_count)
	toast_requested.emit("已将 %s ×%d 放入出货箱，明早结算" % [str(ITEM_NAMES.get(item_id, item_id)), move_count])
	state_changed.emit()
	return move_count


func get_hotbar_id(index: int) -> String:
	if index < 0 or index >= hotbar_ids.size():
		return ""
	return str(hotbar_ids[index])


func set_hotbar_slot(index: int, item_id: String) -> void:
	if index < 0 or index >= HOTBAR_SIZE:
		return
	while hotbar_ids.size() < HOTBAR_SIZE:
		hotbar_ids.append("")
	hotbar_ids[index] = item_id
	state_changed.emit()


func use_hotbar_slot(index: int) -> bool:
	var item_id := get_hotbar_id(index)
	if item_id.is_empty() or get_item_count(item_id) <= 0:
		toast_requested.emit("这个快捷栏格子里没有可用的物品")
		return false
	if ENERGY_FOOD_RESTORE.has(item_id):
		return not _eat(item_id).is_empty()
	if item_id.ends_with("_seed"):
		set_active_seed(item_id)
		set_active_tool("seed")
		toast_requested.emit("已装填种子：%s（靠近空耕地按 E/F 播种，按 Q 切换）" % str(ITEM_NAMES.get(item_id, item_id)))
		return true
	if FERTILIZER_DEFS.has(item_id):
		active_fertilizer_id = item_id
		set_active_tool("seed")
		toast_requested.emit("已选中肥料：%s（靠近耕地按 E/F 施肥）" % str(ITEM_NAMES.get(item_id, item_id)))
		return true
	if is_machine_item(item_id):
		var cur_scene := get_tree().current_scene if get_tree() != null else null
		if cur_scene != null and cur_scene.has_method("place_machine_near_player"):
			return bool(cur_scene.call("place_machine_near_player", item_id))
		toast_requested.emit("请到空地处点击快捷栏放置%s" % str(ITEM_NAMES.get(item_id, item_id)))
		return false
	GameState.toast_requested.emit("%s ×%d：可在背包中食用或出货" % [str(ITEM_NAMES.get(item_id, item_id)), get_item_count(item_id)])
	return false


func swap_hotbar_slots(a: int, b: int) -> void:
	if a < 0 or b < 0 or a >= hotbar_ids.size() or b >= hotbar_ids.size() or a == b:
		return
	var tmp := hotbar_ids[a]
	hotbar_ids[a] = hotbar_ids[b]
	hotbar_ids[b] = tmp
	state_changed.emit()


func swap_inventory_order(a: int, b: int) -> void:
	if a < 0 or b < 0 or a >= inventory_order.size() or b >= inventory_order.size() or a == b:
		return
	var tmp := inventory_order[a]
	inventory_order[a] = inventory_order[b]
	inventory_order[b] = tmp
	state_changed.emit()


func get_shipping_pending_count() -> int:
	var total := 0
	for raw_id in shipping_bin.keys():
		total += int(shipping_bin[raw_id])
	return total


func get_shipping_pending_value() -> int:
	var total := 0
	for raw_id in shipping_bin.keys():
		total += int(shipping_bin[raw_id]) * int(ITEM_SELL_PRICES.get(str(raw_id), 0))
	return total


func ship_all_sellable() -> int:
	var moved := 0
	for raw_id in inventory.keys():
		var item_id := str(raw_id)
		if item_id in KEEPSAKE_SHORT_NAMES:
			continue
		if item_id.ends_with("_seed"):
			continue
		var price := int(ITEM_SELL_PRICES.get(item_id, 0))
		if price <= 0:
			continue
		var cnt := int(inventory.get(item_id, 0))
		if cnt <= 0:
			continue
		shipping_bin[item_id] = int(shipping_bin.get(item_id, 0)) + cnt
		inventory[item_id] = 0
		inventory_changed.emit(item_id, 0)
		moved += cnt
	if moved > 0:
		advance_quests("ship", moved)
		toast_requested.emit("已将 %d 件物产放入出货箱，明早结算（预计 %d 金币）" % [moved, get_shipping_pending_value()])
		state_changed.emit()
	else:
		toast_requested.emit("背包里没有可出货的农产、矿石或山货")
	return moved


func process_shipping() -> Dictionary:
	var report := {
		"day": get_date_text(),
		"items": [],
		"total": 0,
		"count": 0,
		"slept": false,
		"pass_out": false,
		"gold_lost": 0,
	}
	if shipping_bin.is_empty():
		last_shipping_report = report
		return report
	var total := 0
	var count := 0
	var sorted_ids: Array[String] = []
	for raw_id in shipping_bin.keys():
		sorted_ids.append(str(raw_id))
	sorted_ids.sort()
	for item_id in sorted_ids:
		var cnt := int(shipping_bin.get(item_id, 0))
		var price := get_effective_sell_price(item_id)
		if cnt <= 0 or price <= 0:
			continue
		var line_total := price * cnt
		report["items"].append({
			"id": item_id,
			"name": str(ITEM_NAMES.get(item_id, item_id)),
			"count": cnt,
			"price": price,
			"total": line_total,
		})
		total += line_total
		count += cnt
	report["total"] = total
	report["count"] = count
	shipping_bin.clear()
	if total > 0:
		coins += total
		total_shipped_gold += total
		coins_changed.emit(coins)
	last_shipping_report = report
	state_changed.emit()
	return report


func _advance_watered_crops() -> bool:
	var crop_updated := false
	var matured: Array[String] = []
	for plot_id in farm_plots.keys():
		var plot: Variant = farm_plots[plot_id]
		if typeof(plot) != TYPE_DICTIONARY:
			continue
		var plots := plot as Dictionary
		if bool(plots.get("watered", false)) and int(plots.get("stage", 0)) < FARM_MAX_STAGE:
			var crop_info: Dictionary = FARM_CROPS.get(str(plots.get("crop", "")), {})
			var step := 2 if bool(crop_info.get("fast_grow", false)) else 1
			var fert := str(plots.get("fertilizer", plot_fertilizers.get(str(plot_id), "")))
			if fert == "speed_gro" and _weather_rng.randf() < 0.35:
				step += 1
			var next_stage := mini(int(plots.get("stage", 0)) + step, FARM_MAX_STAGE)
			plots["stage"] = next_stage
			plots["growth"] = 0.0
			if next_stage >= FARM_MAX_STAGE:
				plots["watered"] = false
				var crop: Dictionary = FARM_CROPS.get(str(plots.get("crop", "")), {})
				matured.append(str(crop.get("name", "作物")))
			crop_updated = true
	if not matured.is_empty():
		toast_requested.emit("田园里的%s成熟了！" % "、".join(matured))
	if crop_updated:
		farm_changed.emit()
	return crop_updated


func _begin_new_day(report: Dictionary) -> void:
	clock_minutes = CLOCK_START_MINUTES
	_clock_tick_accum = 0.0
	energy = max_energy
	fullness = maxf(60.0,fullness)
	health = max_health
	gather_cooldowns.clear()
	mine_ladders.clear()
	npc_gifts_today.clear()
	animals_cared_today.clear()
	daily_luck = _roll_daily_luck()
	_day_timer = 0.0
	advance_day(1, false)
	generate_daily_quests(true)
	advance_farm_day()
	if auto_weather_cycle:
		apply_tomorrow_weather()
	_apply_rain_and_sprinklers_on_new_day()
	clock_changed.emit(clock_minutes)
	energy_changed.emit(energy, max_energy)
	date_changed.emit(current_year, current_season, current_day)
	_tick_machines()
	ValleyRoutinesService.ensure_weekly_standing_order(self)
	state_changed.emit()
	day_started.emit(report)
	var festival := get_today_festival()
	if not festival.is_empty():
		toast_requested.emit("今天是%s！去%s参加祭典吧" % [str(festival["name"]), str(festival["desc"])])
	elif DAYS_PER_SEASON - current_day <= 2:
		toast_requested.emit("清晨 6:00 · %s（距换季还剩 %d 天：成熟作物享 3 天收尾期）" % [get_date_text(), DAYS_PER_SEASON - current_day + 1])
	else:
		toast_requested.emit("清晨 6:00 · %s" % get_date_text())


func _pass_out_at_two_am() -> void:
	times_passed_out += 1
	var loss := mini(PASS_OUT_GOLD_CAP, int(round(float(coins) * 0.10)))
	if loss > 0:
		coins = maxi(0, coins - loss)
		coins_changed.emit(coins)
	var report := process_shipping()
	report["pass_out"] = true
	report["gold_lost"] = loss
	passed_out.emit(loss)
	_begin_new_day(report)


func is_outdoor_rain_exposed(scene_id: String, plot_id: String, _has_greenhouse_building: bool = false) -> bool:
	# Decoupled from cross-season protection: outdoor yard & market plots always
	# receive natural rainfall on rainy/thunderstorm days!
	if scene_id == "cottage_interior" or scene_id == "mine":
		return false
	return not plot_id.begins_with("indoor_")


func is_cross_season_protected(plot_id: String, owner_offline: bool = false, has_greenhouse: bool = false) -> bool:
	if owner_offline or has_greenhouse:
		return true
	return is_greenhouse_plot(plot_id)


func get_greenhouse_slot_cap() -> int:
	return BASE_GREENHOUSE_SLOTS + maxi(0, greenhouse_bonus_slots)


func register_greenhouse_plot(plot_id: String) -> bool:
	if plot_id.strip_edges().is_empty() or plot_id.begins_with("market_plot_") or plot_id.begins_with("free_windmill_market_"):
		return false
	if plot_id in STARTER_GREENHOUSE_PLOTS or plot_id in INDOOR_TRAY_PLOTS:
		return true
	if plot_id in greenhouse_plots:
		return true
	var max_extra := maxi(0, get_greenhouse_slot_cap() - STARTER_GREENHOUSE_PLOTS.size())
	if greenhouse_plots.size() >= max_extra:
		toast_requested.emit("有限温室额度已满（%d 格），请先移除空地登记" % get_greenhouse_slot_cap())
		return false
	greenhouse_plots.append(plot_id)
	state_changed.emit()
	return true


func is_greenhouse_plot(plot_id: String) -> bool:
	if plot_id in STARTER_GREENHOUSE_PLOTS or plot_id in INDOOR_TRAY_PLOTS:
		return true
	if plot_id in greenhouse_plots:
		return true
	if plot_id.begins_with("greenhouse_plot_"):
		var idx := int(plot_id.trim_prefix("greenhouse_plot_"))
		return idx >= 1 and idx <= maxi(0, get_greenhouse_slot_cap() - STARTER_GREENHOUSE_PLOTS.size())
	var raw_p: Variant = farm_plots.get(plot_id, null)
	if typeof(raw_p) == TYPE_DICTIONARY and bool((raw_p as Dictionary).get("legacy_protected", false)):
		return true
	return false


# Pure server-authoritative daily settlement for one private farm (works identically
# for online and offline owners without requiring any player to load the map!).
func settle_farm_day(farm: Dictionary, season: String, weather: String, owner_offline: bool, rng: RandomNumberGenerator) -> Dictionary:
	var plots: Dictionary = farm.get("farm_plots", {})
	var tilled: Dictionary = farm.get("tilled_plots", {})
	var machines: Array = farm.get("placed_machines", [])
	var buildings: Dictionary = farm.get("farm_buildings", {})
	var has_gh := bool(buildings.get("greenhouse", false)) or int(farm.get("farmhouse_level", 1)) >= 3 or has_cc_unlock("greenhouse")
	var grew := 0
	var withered := 0
	var rain_watered := 0
	var sprinkler_watered := 0
	var retained := 0

	# 1. Advance growth on yesterday's watered crops; unwatered crops pause cleanly.
	# Mature crops stay preserved indefinitely until harvested.
	for raw_pid in plots.keys():
		var pid := str(raw_pid)
		var entry: Variant = plots[raw_pid]
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var p := entry as Dictionary
		var crop_id := str(p.get("crop", ""))
		if crop_id.is_empty() or not FARM_CROPS.has(crop_id):
			continue
		var st := int(p.get("stage", 0))
		if bool(p.get("watered", false)) and st < FARM_MAX_STAGE:
			var step := 1
			if str(p.get("fertilizer", "")) == "speed_gro" and rng.randf() < 0.35:
				step = 2
			p["stage"] = mini(FARM_MAX_STAGE, st + step)
			grew += 1
		# Retaining soil keeps 50% chance of staying watered for the new day.
		if str(p.get("fertilizer", "")) == "retaining_soil" and bool(p.get("watered", false)) and rng.randf() < 0.50:
			p["watered"] = true
			retained += 1
		else:
			p["watered"] = false

	# 2. Cross-season withering check (offline owners & legacy-protected crops NEVER wither;
	# mature outdoor crops receive a 3-day harvest grace period).
	for raw_pid in plots.keys():
		var pid := str(raw_pid)
		var entry: Variant = plots[raw_pid]
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var p := entry as Dictionary
		if is_cross_season_protected(pid, owner_offline, has_gh) or bool(p.get("legacy_protected", false)):
			continue
		var crop: Dictionary = FARM_CROPS.get(str(p.get("crop", "")), {})
		if not crop.is_empty() and str(crop.get("season", "spring")) != season:
			if int(p.get("stage", 0)) >= FARM_MAX_STAGE:
				var grace := int(p.get("grace_days_left", -1))
				if grace < 0:
					p["grace_days_left"] = MATURE_SEASON_GRACE_DAYS
					continue
				grace -= 1
				if grace > 0:
					p["grace_days_left"] = grace
					continue
			plots.erase(raw_pid)
			withered += 1

	# 3. Morning watering: outdoor rain + farm sprinklers (56px / 96px).
	var is_raining := weather in ["rainy", "thunderstorm"]
	if is_raining:
		for raw_pid in plots.keys():
			var pid := str(raw_pid)
			if not is_outdoor_rain_exposed("cottage_yard", pid, has_gh):
				continue
			var p: Dictionary = plots[raw_pid]
			if not bool(p.get("watered", false)) and int(p.get("stage", 0)) < FARM_MAX_STAGE:
				p["watered"] = true
				rain_watered += 1

	var beds := _get_scene_plot_positions("cottage_yard")
	for raw_tid in tilled.keys():
		var td: Variant = tilled[raw_tid]
		if typeof(td) == TYPE_DICTIONARY:
			beds[str(raw_tid)] = Vector2(float((td as Dictionary).get("x", 0.0)), float((td as Dictionary).get("y", 0.0)))
	for raw_m in machines:
		if typeof(raw_m) != TYPE_DICTIONARY:
			continue
		var m := raw_m as Dictionary
		var mid := str(m.get("machine_id", ""))
		if not (mid in ["sprinkler", "quality_sprinkler"]):
			continue
		var rad := 96.0 if mid == "quality_sprinkler" else 56.0
		var origin := Vector2(float(m.get("x", 0.0)), float(m.get("y", 0.0)))
		for raw_pid in beds.keys():
			var pid := str(raw_pid)
			if not plots.has(pid):
				continue
			if origin.distance_to(beds[pid] as Vector2) <= rad:
				var p: Dictionary = plots[pid]
				if not bool(p.get("watered", false)) and int(p.get("stage", 0)) < FARM_MAX_STAGE:
					p["watered"] = true
					sprinkler_watered += 1

	# 4. Tick farm processing machines & bee houses (non-winter).
	for raw_m in machines:
		if typeof(raw_m) != TYPE_DICTIONARY:
			continue
		var m := raw_m as Dictionary
		var mid := str(m.get("machine_id", ""))
		if bool(m.get("working", false)):
			var left := maxi(0, int(m.get("days_left", 1)) - 1)
			m["days_left"] = left
			if left <= 0:
				m["working"] = false
		elif mid == "bee_house" and season != "winter" and str(m.get("output", "")).is_empty():
			m["working"] = true
			m["days_left"] = 3
			m["output"] = "wild_honey"
			m["output_count"] = 1

	farm["farm_plots"] = plots
	farm["placed_machines"] = machines
	return {
		"grew": grew,
		"withered": withered,
		"rain_watered": rain_watered,
		"sprinkler_watered": sprinkler_watered,
		"retained": retained,
	}


func _tick_out_of_season_grace_crops() -> void:
	var withered: Array[String] = []
	for plot_id in farm_plots.keys():
		var entry: Variant = farm_plots[plot_id]
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var p := entry as Dictionary
		if not p.has("grace_days_left"):
			continue
		if is_greenhouse_plot(str(plot_id)) or bool(p.get("legacy_protected", false)):
			p.erase("grace_days_left")
			continue
		var crop: Dictionary = FARM_CROPS.get(str(p.get("crop", "")), {})
		if crop.is_empty() or str(crop.get("season", "spring")) == current_season:
			p.erase("grace_days_left")
			continue
		var grace := int(p.get("grace_days_left", 0)) - 1
		if grace > 0:
			p["grace_days_left"] = grace
			farm_plots[plot_id] = p
		else:
			withered.append(str(crop.get("name", "作物")))
			farm_plots.erase(plot_id)
	if not withered.is_empty():
		farm_changed.emit()
		toast_requested.emit("3 天收尾期已结束，%s 枯萎在田里……" % "、".join(withered))


func _wither_out_of_season_crops() -> void:
	var withered: Array[String] = []
	var graced: Array[String] = []
	for plot_id in farm_plots.keys():
		if is_greenhouse_plot(str(plot_id)):
			continue
		var entry: Variant = farm_plots[plot_id]
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var plots := entry as Dictionary
		if bool(plots.get("legacy_protected", false)):
			continue
		var crop: Dictionary = FARM_CROPS.get(str(plots.get("crop", "")), {})
		if crop.is_empty():
			continue
		if str(crop.get("season", "spring")) != current_season:
			if int(plots.get("stage", 0)) >= FARM_MAX_STAGE:
				var grace := int(plots.get("grace_days_left", -1))
				if grace < 0:
					plots["grace_days_left"] = MATURE_SEASON_GRACE_DAYS
					farm_plots[plot_id] = plots
					graced.append(str(crop.get("name", "作物")))
					continue
				grace -= 1
				if grace > 0:
					plots["grace_days_left"] = grace
					farm_plots[plot_id] = plots
					continue
			withered.append(str(crop.get("name", "作物")))
			farm_plots.erase(plot_id)
	if not graced.is_empty():
		toast_requested.emit("换季保护：已成熟的 %s 享有 3 天收尾期，请尽快收获" % "、".join(graced))
	if not withered.is_empty():
		farm_changed.emit()
		toast_requested.emit("换季了，%s 枯萎在田里……" % "、".join(withered))


func _quest_rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	var season_idx := maxi(0, SEASONS.find(current_season))
	rng.seed = hash("%d_%d_%d_%d" % [current_year, season_idx, current_day, 7331])
	return rng


func generate_daily_quests(force: bool = false) -> void:
	if not force and not available_quests.is_empty():
		return
	available_quests.clear()
	var rng := _quest_rng()
	var pool: Array = QUEST_TEMPLATES.duplicate(true)
	pool.shuffle()
	var active_types: Dictionary = {}
	for q in active_quests:
		if str(q.get("status", "active")) == "active":
			active_types[str(q.get("type", ""))] = true
	var picked := 0
	var day_scale := int((current_day - 1) / 7)
	for raw in pool:
		if picked >= 3:
			break
		var tpl: Dictionary = raw
		var qtype := str(tpl["type"])
		if active_types.has(qtype):
			continue
		var target := int(tpl["target"]) + day_scale
		var coins_reward := int(tpl["coins"]) + day_scale * 10
		var quest := {
			"id": "quest_%d_%d_%d_%s" % [current_year, maxi(0, SEASONS.find(current_season)), current_day, qtype],
			"type": qtype,
			"title": str(tpl["title"]),
			"requester": str(tpl.get("requester", "山谷邻里")),
			"requester_id": str(tpl.get("requester_id", "")),
			"desc": ("%s — 交付 %d %s" % [str(tpl.get("flavor", "")), target, str(tpl["unit"])]) if not str(tpl.get("flavor", "")).is_empty() else ("交付 %d %s" % [target, str(tpl["unit"])]),
			"target": target,
			# Also write the co-op schema. The server's snapshot sanitizer only
			# knows goal/reward, so a synced local quest used to be clipped to
			# "1 unit / 0 coins" and was marked ready after a single action.
			"goal": target,
			"progress": 0,
			"status": "available",
			"reward_coins": coins_reward,
			"reward": coins_reward,
			"reward_item": str(tpl["item"]),
			"reward_amount": int(tpl["amount"]),
		}
		available_quests.append(quest)
		active_types[qtype] = true
		picked += 1
	_prioritize_active_quests()
	state_changed.emit()


func _prioritize_active_quests() -> void:
	# `active_quests` keeps completed rows as journal history. Co-op snapshots
	# are capped to MAX_SNAPSHOT_QUESTS (10) in list order, so a long history
	# pushed newly accepted quests out of the sync entirely (they silently
	# vanished on reconnect). Unfinished work always stays in the first block;
	# the relative order inside each block is preserved.
	var ordered: Array[Dictionary] = []
	for raw in active_quests:
		var q: Dictionary = raw
		if str(q.get("status", "active")) == "active":
			ordered.append(q)
	var history: Array[Dictionary] = []
	for raw in active_quests:
		var q: Dictionary = raw
		if str(q.get("status", "active")) != "active":
			history.append(q)
	# Completed rows are only a journal log, and nothing capped them: a player
	# finishing the daily board for a few months grew the save and the journal
	# list without bound. Keep the newest MAX_QUEST_HISTORY, drop the oldest.
	if history.size() > MAX_QUEST_HISTORY:
		history = history.slice(history.size() - MAX_QUEST_HISTORY)
	ordered.append_array(history)
	active_quests = ordered


func accept_quest(quest_id: String) -> bool:
	for i in range(available_quests.size()):
		var q: Dictionary = available_quests[i]
		if str(q.get("id", "")) != quest_id:
			continue
		# A quest loaded from an older save only has target/reward_coins; fill in
		# the co-op keys before it can reach a server snapshot.
		if not q.has("goal"):
			q["goal"] = maxi(1, int(q.get("target", 1)))
		if not q.has("reward"):
			q["reward"] = maxi(0, int(q.get("reward_coins", 0)))
		q["status"] = "active"
		_prioritize_active_quests()
		var insert_at := 0
		for raw in active_quests:
			if str((raw as Dictionary).get("status", "active")) != "active":
				break
			insert_at += 1
		active_quests.insert(insert_at, q)
		available_quests.remove_at(i)
		toast_requested.emit("已接受委托：%s" % str(q.get("title", "")))
		AudioManager.play_sfx("ui_click")
		state_changed.emit()
		return true
	return false


func get_quest_reward_text(quest: Dictionary) -> String:
	# Server-issued quest records name the coin payout "reward"; local daily
	# quests use "reward_coins". Reading only the local key printed
	# "0金币 + ×0" for every online quest.
	var coins_reward := int(quest.get("reward_coins", quest.get("reward", 0)))
	var item_id := str(quest.get("reward_item", ""))
	var item_amount := int(quest.get("reward_amount", 0))
	if item_id.is_empty() or item_amount <= 0:
		return "%d金币" % coins_reward
	return "%d金币 + %s×%d" % [
		coins_reward,
		str(ITEM_NAMES.get(item_id, item_id)),
		item_amount,
	]


func advance_quests(type: String, amount: int = 1) -> void:
	if amount <= 0:
		return
	for raw in active_quests:
		var q: Dictionary = raw
		if str(q.get("status", "active")) != "active":
			continue
		if str(q.get("type", "")) != type:
			continue
		# Server records carry "goal"/"reward"; local ones "target"/"reward_coins".
		# Without the fallback a 4-unit online quest completed on the first action
		# and paid nothing (the journal still advertised the reward).
		var target := maxi(1, int(q.get("target", q.get("goal", 1))))
		var progress := mini(target, int(q.get("progress", 0)) + amount)
		q["progress"] = progress
		if progress >= target:
			q["status"] = "completed"
			# Co-op: the server advances its own record and pays the reward in
			# the same action. Paying locally too meant a server-only completion
			# (shipping) never paid at all, while a local one could be lost if the
			# socket dropped before the next snapshot. The server's full delta
			# below is authoritative and triggers the single completion toast.
			if not NetworkManager.is_client():
				var coins_reward := int(q.get("reward_coins", q.get("reward", 0)))
				if coins_reward > 0:
					add_coins(coins_reward)
				var item_id := str(q.get("reward_item", ""))
				var item_amount := int(q.get("reward_amount", 0))
				if not item_id.is_empty() and item_amount > 0:
					add_item(item_id, item_amount)
				var req_id := str(q.get("requester_id", ""))
				if not req_id.is_empty():
					add_npc_friendship(req_id, 25)
				toast_requested.emit("委托完成：%s！奖励 %s" % [str(q.get("title", "")), get_quest_reward_text(q)])
				quest_completed.emit(q)
				AudioManager.play_sfx("affection_up", 1.0, 1.08)
	_prioritize_active_quests()
	state_changed.emit()


func get_active_quest_hint() -> String:
	for raw in active_quests:
		var q: Dictionary = raw
		if str(q.get("status", "active")) == "active":
			# Same goal/target split as advance_quests: a server record without
			# "target" used to render as "（2/1）" in the HUD.
			var target := maxi(1, int(q.get("target", q.get("goal", 1))))
			return "委托：%s（%d/%d）" % [str(q.get("title", "")), int(q.get("progress", 0)), target]
	if not available_quests.is_empty():
		return "风车集市 · %d 份新委托 [J] 查看" % available_quests.size()
	return "委托：今天没有新的委托"


func _roll_daily_luck() -> float:
	return clampf(_weather_rng.randf_range(-0.1, 0.1), -0.1, 0.1)


func get_today_festival() -> Dictionary:
	var entry: Dictionary = FESTIVALS.get(current_season, {})
	if entry.is_empty() or int(entry.get("day", 0)) != current_day:
		return {}
	return entry


func is_festival_today() -> bool:
	return not get_today_festival().is_empty()


func get_festival_hint() -> String:
	var festival := get_today_festival()
	if festival.is_empty():
		return "祭典：本季祭典筹备中"
	return "祭典：%s · %s" % [str(festival["name"]), str(festival["desc"])]


func claim_festival_gift() -> Dictionary:
	var festival := get_today_festival()
	if NetworkManager.is_client():
		# The server settles the gift and the once-per-festival claim flag;
		# the result arrives as a delta/toast.
		NetworkManager.send_player_action("claim_festival", {})
		return {"ok": true, "reason": "sent"}
	if festival.is_empty():
		toast_requested.emit("今天不是祭典日，摊位还在筹备中")
		return {"ok": false, "reason": "not_festival"}
	var key := "%d_%s_%d" % [current_year, current_season, current_day]
	if bool(festival_claims.get(key, false)):
		toast_requested.emit("今天的祭典礼物已经领过了")
		return {"ok": false, "reason": "claimed"}
	festival_claims[key] = true
	var gift := str(festival.get("gift", "wildflower"))
	add_item(gift, 1)
	add_affection(2)
	add_npc_friendship("companion", 50)
	toast_requested.emit("%s快乐！获得祭典礼物：%s ×1 · 好感 +2" % [str(festival["name"]), str(ITEM_NAMES.get(gift, gift))])
	AudioManager.play_sfx("affection_up", 1.0, 1.08)
	return {"ok": true, "gift": gift, "festival": str(festival["name"])}


func get_luck_badge() -> String:
	if daily_luck >= 0.05:
		return "运气：大吉"
	if daily_luck <= -0.05:
		return "运气：不顺"
	return "运气：平稳"


func get_cook_recipe(recipe_id: String) -> Dictionary:
	for raw in COOK_RECIPES:
		var entry: Dictionary = raw
		if str(entry.get("id", "")) == recipe_id:
			return entry
	return {}


func is_recipe_unlocked(recipe_id: String) -> bool:
	return (recipe_id in STARTER_COOK_RECIPES) or (recipe_id in unlocked_recipes)


func unlock_next_tv_recipe() -> Dictionary:
	for raw in COOK_RECIPES:
		var entry: Dictionary = raw
		var rid := str(entry.get("id", ""))
		if bool(entry.get("tv_unlock", false)) and not (rid in unlocked_recipes):
			unlocked_recipes.append(rid)
			state_changed.emit()
			return entry
	return {}


func get_tv_weather_text() -> String:
	var t_name := get_weather_name(tomorrow_weather)
	var extra := "记得明天给庭院作物浇水喔。"
	if tomorrow_weather in ["rainy", "thunderstorm"]:
		extra = "明天露天作物会被雨水自动浇灌，可以安心去矿洞或钓鱼！"
	elif tomorrow_weather in ["light_snow", "heavy_snow"]:
		extra = "记得多穿一点，山谷里要下雪啦。"
	elif tomorrow_weather == "overcast":
		extra = "微风凉爽，很适合去森林采摘。"
	return "天气播报（%s）\n\n明日预测：%s\n%s" % [get_date_text(), t_name, extra]


func get_tv_fortune_text() -> String:
	var title := "平稳"
	var desc := "今天星灵心情平和，一切都会按部就班。"
	if daily_luck >= 0.05:
		title = "大吉"
		desc = "今日好运满盈！下矿更容易挖出矿石和梯子，收获作物更容易出金/银品质！"
	elif daily_luck <= -0.05:
		title = "小厄"
		desc = "星灵们今天有些犯困，采矿和收获运气稍弱，但依然可以安稳种田和社交。"
	return "星灵占卜（%s）\n\n今日运势：%s（%.2f）\n%s" % [get_date_text(), title, daily_luck, desc]


func get_tv_sauce_broadcast() -> Dictionary:
	var today_key := "%d_%s_%d" % [current_year, current_season, current_day]
	var has_locked_tv := false
	for raw in COOK_RECIPES:
		var entry: Dictionary = raw
		if bool(entry.get("tv_unlock", false)) and not (str(entry.get("id", "")) in unlocked_recipes):
			has_locked_tv = true
			break
	var is_air_day := (current_day % 7 == 3) or (current_day % 7 == 0)
	if has_locked_tv and (is_air_day or unlocked_recipes.size() == STARTER_COOK_RECIPES.size()) and tv_watched_day != today_key:
		tv_watched_day = today_key
		var unlocked := unlock_next_tv_recipe()
		if not unlocked.is_empty():
			var r_name := str(unlocked.get("name", ""))
			var cost_txt := get_cook_cost_text(str(unlocked.get("id", "")))
			return {
				"unlocked": true,
				"recipe_id": str(unlocked.get("id", "")),
				"text": "《酱料女皇》新节目！\n\n恭喜学会新食谱：【%s】\n所需食材：%s\n快去餐桌/面包坊料理台试试手艺吧！" % [r_name, cost_txt],
			}
	if not has_locked_tv:
		return {
			"unlocked": false,
			"text": "《酱料女皇》特别重播\n\n你已经学会了全部电视秘传食谱！去厨房把山谷收获做成暖心佳肴吧。",
		}
	return {
		"unlocked": false,
		"text": "《酱料女皇》花絮时间\n\n本频道每周三、周日首播秘传新食谱，记得常回小屋看看电视哦！",
	}


func get_onboarding_status() -> Dictionary:
	if curated_core_mode:
		if tilled_plots.is_empty() and farm_plots.is_empty():
			return {"done": false, "step_index": 1, "total": 4, "title": "① 橡树小屋清晨", "hint": "在门前种下第一批作物（[1] 播种 · [2] 浇水）"}
		if not bool(get_flag("met_wenjing", false)):
			return {"done": false, "step_index": 2, "total": 4, "title": "② 遇见文静", "hint": "上午去镜湖、午后去集市、傍晚去星光山丘找她聊聊"}
		if total_shipped_gold <= 0 and shipping_bin.is_empty():
			return {"done": false, "step_index": 3, "total": 4, "title": "③ 甜点与收成", "hint": "回屋灶台做杯桂花珍珠奶茶，或把收成放进出货箱睡觉日结"}
		if not bool(get_flag("wenjing_m4_done", false)):
			return {"done": false, "step_index": 4, "total": 4, "title": "④ 星光山丘的约定", "hint": "常陪文静并肩坐坐、送她热奶茶，解锁星光长椅的秘密页"}
		return {"done": true, "step_index": 4, "total": 4, "title": "星光回忆已解锁", "hint": ""}
	if not bool(get_flag("met_companion", false)):
		return {"done": false, "step_index": 1, "total": 5, "title": "① 初抵山谷", "hint": "在林间小站与等候的伙伴打招呼"}
	if tilled_plots.is_empty() and farm_plots.is_empty():
		return {"done": false, "step_index": 2, "total": 5, "title": "② 自由耕作", "hint": "去小屋庭院找阿禾领种子与寻宝铲，按 [6] 开垦、[1]+[Q] 自由播种"}
	if total_shipped_gold <= 0 and shipping_bin.is_empty():
		return {"done": false, "step_index": 3, "total": 5, "title": "③ 物产寄售", "hint": "把农产或山货放进出货箱，回小屋睡觉结算第一桶金"}
	if owned_tools.size() <= 3 and get_tool_level("axe") == 0 and get_tool_level("water") == 0:
		return {"done": false, "step_index": 4, "total": 5, "title": "④ 集市与工坊", "hint": "南下风车集市逛种子铺、找铁匠阿锻升级工具或按 [C] 制作"}
	if mine_deepest <= 1 and bundles_completed.is_empty():
		return {"done": false, "step_index": 5, "total": 5, "title": "⑤ 探索矿洞与社区", "hint": "北上微风松林深入矿洞，或回林间小站捐赠收集包开通矿车"}
	return {"done": true, "step_index": 5, "total": 5, "title": "新手引导已完成", "hint": ""}


func can_cook_recipe(recipe_id: String) -> bool:
	var recipe := get_cook_recipe(recipe_id)
	if recipe.is_empty() or not is_recipe_unlocked(recipe_id):
		return false
	var cost: Dictionary = recipe.get("cost", {})
	for raw_id in cost.keys():
		if get_item_count(str(raw_id)) < int(cost[raw_id]):
			return false
	return true


func cook_recipe(recipe_id: String) -> bool:
	var recipe := get_cook_recipe(recipe_id)
	if recipe.is_empty() or not can_cook_recipe(recipe_id):
		toast_requested.emit("食材不足，无法烹饪这道料理")
		return false
	var cost: Dictionary = recipe.get("cost", {})
	for raw_id in cost.keys():
		consume_item(str(raw_id), int(cost[raw_id]))
	add_item(recipe_id, 1)
	total_cooked_dishes += 1
	add_skill_xp("farming", 1)
	toast_requested.emit("烹饪完成：%s ×1（食用可恢复体力）" % str(recipe.get("name", recipe_id)))
	AudioManager.play_sfx("pickup_flower", 1.02, 1.1)
	return true


func get_cook_cost_text(recipe_id: String) -> String:
	var recipe := get_cook_recipe(recipe_id)
	var cost: Dictionary = recipe.get("cost", {})
	var parts: Array[String] = []
	for raw_id in cost.keys():
		parts.append("%s×%d" % [str(ITEM_NAMES.get(str(raw_id), raw_id)), int(cost[raw_id])])
	return " + ".join(parts)


func try_heart_events(scene_id: String) -> String:
	var events := [
		{"id": "companion_heart_2", "scene": "cottage_yard", "npc": "companion", "hearts": 2},
		{"id": "companion_heart_4", "scene": "cottage_yard", "npc": "companion", "hearts": 4},
		{"id": "companion_heart_6", "scene": "cottage_yard", "npc": "companion", "hearts": 6},
		{"id": "companion_heart_8", "scene": "starlight_hill", "npc": "companion", "hearts": 8},
		{"id": "blacksmith_heart_4", "scene": "windmill_market", "npc": "blacksmith", "hearts": 4},
		{"id": "florist_heart_4", "scene": "stream_valley", "npc": "florist", "hearts": 4},
		{"id": "angler_heart_4", "scene": "mirror_lake", "npc": "angler", "hearts": 4},
		{"id": "farmer_heart_4", "scene": "cottage_yard", "npc": "farmer", "hearts": 4},
	]
	for raw in events:
		var event: Dictionary = raw
		var event_id := str(event["id"])
		if event_id in heart_events_seen:
			continue
		if str(event["scene"]) != scene_id:
			continue
		if get_npc_hearts(str(event["npc"])) < int(event["hearts"]):
			continue
		heart_events_seen.append(event_id)
		state_changed.emit()
		return event_id
	return ""


func get_craft_recipe(recipe_id: String) -> Dictionary:
	for raw in CRAFT_RECIPES:
		var entry: Dictionary = raw
		if str(entry.get("id", "")) == recipe_id:
			return entry
	return {}


func can_craft_recipe(recipe_id: String) -> bool:
	var recipe := get_craft_recipe(recipe_id)
	if recipe.is_empty():
		return false
	var cost: Dictionary = recipe.get("cost", {})
	for raw_id in cost.keys():
		if get_item_count(str(raw_id)) < int(cost[raw_id]):
			return false
	return true


func craft_item(recipe_id: String) -> bool:
	var recipe := get_craft_recipe(recipe_id)
	if recipe.is_empty() or not can_craft_recipe(recipe_id):
		toast_requested.emit("材料不足，无法制作%s" % str(recipe.get("name", "物品")))
		return false
	var cost: Dictionary = recipe.get("cost", {})
	for raw_id in cost.keys():
		consume_item(str(raw_id), int(cost[raw_id]))
	add_item(recipe_id, 1)
	total_crafted_items += 1
	if is_machine_item(recipe_id):
		for i in range(HOTBAR_SIZE):
			if get_hotbar_id(i).is_empty():
				set_hotbar_slot(i, recipe_id)
				break
	add_skill_xp("farming", 2)
	if is_machine_item(recipe_id):
		toast_requested.emit("制作完成：%s ×1（已放入快捷栏，可选中放置）" % str(recipe.get("name", recipe_id)))
	else:
		toast_requested.emit("制作完成：%s ×1" % str(recipe.get("name", recipe_id)))
	AudioManager.play_sfx("pickup_flower", 1.02, 1.1)
	return true


func is_machine_item(item_id: String) -> bool:
	return item_id in MACHINE_ITEMS


func get_machine_def(machine_id: String) -> Dictionary:
	return MACHINE_DEFS.get(machine_id, {})


func place_machine(machine_id: String, scene_id: String, pos: Vector2) -> String:
	if on_village_road(scene_id, pos):
		toast_requested.emit("请留出公共村道")
		return ""
	if not is_machine_item(machine_id):
		return ""
	machine_counter += 1
	var uid := "machine_%d" % machine_counter
	var record := {
		"uid": uid,
		"machine_id": machine_id,
		"scene_id": scene_id,
		"x": pos.x,
		"y": pos.y,
		"working": false,
		"days_left": 0,
		"output": "",
		"output_count": 0,
		"input": "",
	}
	placed_machines.append(record)
	state_changed.emit()
	return uid


func get_machine(uid: String) -> Dictionary:
	for raw in placed_machines:
		var record: Dictionary = raw
		if str(record.get("uid", "")) == uid:
			return record
	return {}


func is_item_reserved(item_id: String) -> bool:
	return bool(reserved_items.get(item_id, false))


func set_item_reserved(item_id: String, reserved: bool) -> void:
	if item_id.is_empty():
		return
	if reserved:
		reserved_items[item_id] = true
	else:
		reserved_items.erase(item_id)
	state_changed.emit()


func _first_artisan_crop(skip_reserved: bool = true) -> String:
	for crop_id in ARTISAN_CROPS:
		if get_item_count(crop_id) > 0:
			if skip_reserved and is_item_reserved(crop_id):
				continue
			return crop_id
	return ""


func get_machine_candidates(uid: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var record := get_machine(uid)
	if record.is_empty():
		return out
	var machine_id := str(record.get("machine_id", ""))
	match machine_id:
		"furnace":
			var specs := [
				{"in": "copper_ore", "req": 5, "ex": "wood", "ex_req": 1, "out": "copper_bar", "days": 1},
				{"in": "iron_ore", "req": 5, "ex": "wood", "ex_req": 1, "out": "iron_bar", "days": 1},
				{"in": "gold_ore", "req": 5, "ex": "wood", "ex_req": 1, "out": "gold_bar", "days": 2},
				{"in": "iridium_ore", "req": 5, "ex": "coal", "ex_req": 1, "out": "iridium_bar", "days": 3},
			]
			for s in specs:
				var iid := str(s["in"])
				var ex := str(s["ex"])
				var owned := get_item_count(iid)
				var ex_owned := get_item_count(ex)
				var out_id := str(s["out"])
				out.append({
					"input_id": iid,
					"input_name": str(ITEM_NAMES.get(iid, iid)),
					"owned": owned,
					"req_count": int(s["req"]),
					"extra_req_id": ex,
					"extra_req_name": str(ITEM_NAMES.get(ex, ex)),
					"extra_req_count": int(s["ex_req"]),
					"extra_owned": ex_owned,
					"output_id": out_id,
					"output_name": str(ITEM_NAMES.get(out_id, out_id)),
					"output_count": 1,
					"output_category": "金属锭",
					"days": int(s["days"]),
					"use_hint": "工具升级、设备制造或高价出货",
					"reserved": is_item_reserved(iid),
					"can_start": owned >= int(s["req"]) and ex_owned >= int(s["ex_req"]),
				})
		"keg", "preserves_jar", "seed_maker":
			var out_cat := "发酵饮品" if machine_id == "keg" else ("果酱/腌制品" if machine_id == "preserves_jar" else "作物种子")
			var days := 3 if machine_id == "keg" else (2 if machine_id == "preserves_jar" else 1)
			var use_h := "送礼与高价出货" if machine_id != "seed_maker" else "扩充下轮播种种子"
			for crop_id in ARTISAN_CROPS:
				var owned := get_item_count(crop_id)
				if owned <= 0 and not is_item_reserved(crop_id):
					continue
				var out_id := "wine" if machine_id == "keg" else ("jelly" if machine_id == "preserves_jar" else ("%s_seed" % crop_id))
				var out_cnt := 2 if machine_id == "seed_maker" else 1
				out.append({
					"input_id": crop_id,
					"input_name": str(ITEM_NAMES.get(crop_id, crop_id)),
					"owned": owned,
					"req_count": 1,
					"extra_req_id": "",
					"extra_req_name": "",
					"extra_req_count": 0,
					"extra_owned": 0,
					"output_id": out_id,
					"output_name": str(ITEM_NAMES.get(out_id, out_id)),
					"output_count": out_cnt,
					"output_category": out_cat,
					"days": days,
					"use_hint": use_h,
					"reserved": is_item_reserved(crop_id),
					"can_start": owned >= 1,
				})
		"mayo_machine":
			var owned := get_item_count("egg")
			out.append({"input_id": "egg", "input_name": str(ITEM_NAMES.get("egg", "鸡蛋")), "owned": owned, "req_count": 1, "extra_req_id": "", "extra_req_name": "", "extra_req_count": 0, "extra_owned": 0, "output_id": "mayonnaise", "output_name": str(ITEM_NAMES.get("mayonnaise", "蛋黄酱")), "output_count": 1, "output_category": "乳制品", "days": 1, "use_hint": "出货与料理", "reserved": is_item_reserved("egg"), "can_start": owned >= 1})
		"cheese_press":
			var owned := get_item_count("milk")
			out.append({"input_id": "milk", "input_name": str(ITEM_NAMES.get("milk", "鲜牛奶")), "owned": owned, "req_count": 1, "extra_req_id": "", "extra_req_name": "", "extra_req_count": 0, "extra_owned": 0, "output_id": "cheese", "output_name": str(ITEM_NAMES.get("cheese", "奶酪")), "output_count": 1, "output_category": "乳制品", "days": 1, "use_hint": "出货与送礼", "reserved": is_item_reserved("milk"), "can_start": owned >= 1})
		"loom":
			var owned := get_item_count("wool")
			out.append({"input_id": "wool", "input_name": str(ITEM_NAMES.get("wool", "羊毛")), "owned": owned, "req_count": 1, "extra_req_id": "", "extra_req_name": "", "extra_req_count": 0, "extra_owned": 0, "output_id": "cloth", "output_name": str(ITEM_NAMES.get("cloth", "布料")), "output_count": 1, "output_category": "布料", "days": 1, "use_hint": "高价出货与委托", "reserved": is_item_reserved("wool"), "can_start": owned >= 1})
	return out


func start_machine(uid: String, chosen_input_id: String = "") -> Dictionary:
	var record := get_machine(uid)
	if record.is_empty():
		return {"ok": false, "message": "机器不存在"}
	if bool(record.get("working", false)):
		return {"ok": false, "message": "这台机器正在工作"}
	if not str(record.get("output", "")).is_empty():
		return {"ok": false, "message": "先收取产物再放入原料"}
	var machine_id := str(record.get("machine_id", ""))
	var input_id := ""
	var output_id := ""
	var days := 1
	match machine_id:
		"furnace":
			var ore_specs := [
				{"in": "copper_ore", "ex": "wood", "out": "copper_bar", "days": 1},
				{"in": "iron_ore", "ex": "wood", "out": "iron_bar", "days": 1},
				{"in": "gold_ore", "ex": "wood", "out": "gold_bar", "days": 2},
				{"in": "iridium_ore", "ex": "coal", "out": "iridium_bar", "days": 3},
			]
			var picked_spec: Dictionary = {}
			for sp in ore_specs:
				var oid := str(sp["in"])
				if not chosen_input_id.is_empty() and oid != chosen_input_id:
					continue
				if chosen_input_id.is_empty() and is_item_reserved(oid):
					continue
				if get_item_count(oid) >= 5 and get_item_count(str(sp["ex"])) >= 1:
					picked_spec = sp
					break
			if picked_spec.is_empty():
				return {"ok": false, "message": machine_prompt(uid)}
			input_id = str(picked_spec["in"])
			consume_item(input_id, 5)
			consume_item(str(picked_spec["ex"]), 1)
			output_id = str(picked_spec["out"])
			days = int(picked_spec["days"])
		"keg", "preserves_jar":
			if not chosen_input_id.is_empty():
				if not (chosen_input_id in ARTISAN_CROPS) or get_item_count(chosen_input_id) < 1:
					return {"ok": false, "message": "所选作物数量不足"}
				input_id = chosen_input_id
			else:
				input_id = _first_artisan_crop(true)
				if input_id.is_empty():
					if not _first_artisan_crop(false).is_empty():
						return {"ok": false, "message": "背包中的可用原料已全部标记预留，请在加工窗口手动选择或取消预留"}
					return {"ok": false, "message": "需要放入任意一种作物"}
			consume_item(input_id, 1)
			output_id = "wine" if machine_id == "keg" else "jelly"
			days = 3 if machine_id == "keg" else 2
		"mayo_machine":
			if chosen_input_id.is_empty() and is_item_reserved("egg"):
				return {"ok": false, "message": "鸡蛋已标记预留，请在加工窗口确认后再投入"}
			if get_item_count("egg") < 1:
				return {"ok": false, "message": "需要放入 1 个鸡蛋"}
			input_id = "egg"
			consume_item("egg", 1)
			output_id = "mayonnaise"
			days = 1
		"cheese_press":
			if chosen_input_id.is_empty() and is_item_reserved("milk"):
				return {"ok": false, "message": "鲜牛奶已标记预留，请在加工窗口确认后再投入"}
			if get_item_count("milk") < 1:
				return {"ok": false, "message": "需要放入 1 份鲜牛奶"}
			input_id = "milk"
			consume_item("milk", 1)
			output_id = "cheese"
			days = 1
		"loom":
			if chosen_input_id.is_empty() and is_item_reserved("wool"):
				return {"ok": false, "message": "羊毛已标记预留，请在加工窗口确认后再投入"}
			if get_item_count("wool") < 1:
				return {"ok": false, "message": "需要放入 1 份软羊毛"}
			input_id = "wool"
			consume_item("wool", 1)
			output_id = "cloth"
			days = 1
		"seed_maker":
			if not chosen_input_id.is_empty():
				if not (chosen_input_id in ARTISAN_CROPS) or get_item_count(chosen_input_id) < 1:
					return {"ok": false, "message": "所选作物数量不足"}
				input_id = chosen_input_id
			else:
				input_id = _first_artisan_crop(true)
				if input_id.is_empty():
					if not _first_artisan_crop(false).is_empty():
						return {"ok": false, "message": "背包中的可用原料已全部标记预留，请在加工窗口手动选择或取消预留"}
					return {"ok": false, "message": "需要放入任意一种作物"}
			consume_item(input_id, 1)
			output_id = "%s_seed" % input_id
			days = 1
			record["working"] = true
			record["days_left"] = days
			record["output"] = output_id
			record["output_count"] = 2
			record["input"] = input_id
			state_changed.emit()
			return {"ok": true, "message": "开始制种：%s → %s ×2（1天）" % [str(ITEM_NAMES.get(input_id, input_id)), str(ITEM_NAMES.get(output_id, output_id))]}
		_:
			return {"ok": false, "message": "这台设备不需要原料"}
	record["working"] = true
	record["days_left"] = days
	record["output"] = output_id
	record["output_count"] = 1
	record["input"] = input_id
	state_changed.emit()
	return {"ok": true, "message": "开始加工：%s → %s（%d天）" % [str(ITEM_NAMES.get(input_id, input_id)), str(ITEM_NAMES.get(output_id, output_id)), days]}


func collect_machine(uid: String) -> Dictionary:
	var record := get_machine(uid)
	if record.is_empty():
		return {"ok": false, "message": "机器不存在"}
	if bool(record.get("working", false)):
		return {"ok": false, "message": "还在加工中"}
	var output_id := str(record.get("output", ""))
	# A machine finished under an older build may carry no output_count; the
	# product is still there, so treat a missing/zero count as one item instead
	# of dead-locking the machine ("收取X ×0" + "先收取产物再放入原料").
	var output_count := maxi(1, int(record.get("output_count", 0)))
	if output_id.is_empty():
		return {"ok": false, "message": "没有可收取的产物"}
	add_item(output_id, output_count)
	record["output"] = ""
	record["output_count"] = 0
	record["input"] = ""
	state_changed.emit()
	return {"ok": true, "item": output_id, "count": output_count}


func machine_prompt(uid: String) -> String:
	var record := get_machine(uid)
	if record.is_empty():
		return "设备"
	var machine_id := str(record.get("machine_id", ""))
	var def := get_machine_def(machine_id)
	var display := str(def.get("name", machine_id))
	if bool(record.get("working", false)):
		return "%s加工中（剩 %d 天）" % [display, int(record.get("days_left", 0))]
	var output_id := str(record.get("output", ""))
	if not output_id.is_empty():
		return "收取%s ×%d" % [str(ITEM_NAMES.get(output_id, output_id)), maxi(1, int(record.get("output_count", 0)))]
	match machine_id:
		"furnace":
			return "熔炉：%s×5 或 %s×5，另需%s×1" % [
				str(ITEM_NAMES.get("iron_ore", "黑铁矿")),
				str(ITEM_NAMES.get("gold_ore", "金矿石")),
				str(ITEM_NAMES.get("wood", "木材")),
			]
		"keg":
			return "酿造桶：放入任意作物酿酒"
		"preserves_jar":
			return "腌制罐：放入任意作物做果酱"
		"sprinkler":
			return "洒水器：每天清晨自动浇灌附近苗床"
		"scarecrow":
			return "稻草人：守护田园的装饰"
		"wood_chest":
			return "储物木箱（存放 %d 种物品）" % get_chest_items(uid).size()
		"mayo_machine":
			return "蛋黄酱机：放入鸡蛋制作蛋黄酱"
		"cheese_press":
			return "奶酪压机：放入鲜牛奶压制奶酪"
		"loom":
			return "织布机：放入软羊毛织造布匹"
		"bee_house":
			return "蜂箱：非冬季每 3 天自动产出野蜂蜜"
		"seed_maker":
			return "种子制造机：放入作物转换为 2 份种子"
		"quality_sprinkler":
			return "高级洒水器：每天清晨自动浇灌 96px 内苗床"
		_:
			return display


func remove_machine(uid: String) -> Dictionary:
	var idx := -1
	for i in range(placed_machines.size()):
		if str((placed_machines[i] as Dictionary).get("uid", "")) == uid:
			idx = i
			break
	if idx < 0:
		return {"ok": false, "message": "设备不存在"}
	var record: Dictionary = placed_machines[idx]
	if bool(record.get("working", false)):
		return {"ok": false, "message": "设备正在加工中，无法回收"}
	if not str(record.get("output", "")).is_empty():
		return {"ok": false, "message": "请先收取产物再回收设备"}
	var machine_id := str(record.get("machine_id", ""))
	if machine_id == "wood_chest" and not get_chest_items(uid).is_empty():
		return {"ok": false, "message": "请先清空储物木箱再回收"}
	placed_machines.remove_at(idx)
	chest_inventories.erase(uid)
	if not machine_id.is_empty():
		add_item(machine_id, 1)
	state_changed.emit()
	return {"ok": true, "machine_id": machine_id}


func get_chest_items(uid: String) -> Dictionary:
	var raw: Variant = chest_inventories.get(uid, {})
	if typeof(raw) != TYPE_DICTIONARY:
		return {}
	var out: Dictionary = {}
	for k in (raw as Dictionary).keys():
		var cnt := int((raw as Dictionary)[k])
		if cnt > 0:
			out[str(k)] = cnt
	return out


func chest_deposit(uid: String, item_id: String, count: int = 1) -> int:
	if item_id.is_empty() or count <= 0:
		return 0
	var have := get_item_count(item_id)
	var move := mini(count, have)
	if move <= 0:
		return 0
	var chest: Dictionary = get_chest_items(uid)
	if not chest.has(item_id) and chest.size() >= 24:
		toast_requested.emit("储物木箱已满（最多 24 种物品）")
		return 0
	if not consume_item(item_id, move):
		return 0
	chest[item_id] = int(chest.get(item_id, 0)) + move
	chest_inventories[uid] = chest
	state_changed.emit()
	return move


func chest_withdraw(uid: String, item_id: String, count: int = 1) -> int:
	if item_id.is_empty() or count <= 0:
		return 0
	var chest: Dictionary = get_chest_items(uid)
	var have := int(chest.get(item_id, 0))
	var move := mini(count, have)
	if move <= 0:
		return 0
	var left := have - move
	if left <= 0:
		chest.erase(item_id)
	else:
		chest[item_id] = left
	chest_inventories[uid] = chest
	add_item(item_id, move)
	state_changed.emit()
	return move


func chest_quick_stack(uid: String) -> int:
	var chest: Dictionary = get_chest_items(uid)
	var moved := 0
	for raw_id in chest.keys():
		var iid := str(raw_id)
		var have := get_item_count(iid)
		if have > 0:
			moved += chest_deposit(uid, iid, have)
	return moved


func _tick_machines() -> void:
	var finished: Array[String] = []
	for raw in placed_machines:
		var record: Dictionary = raw
		var mid := str(record.get("machine_id", ""))
		if mid == "bee_house" and current_season != "winter" and str(record.get("output", "")).is_empty():
			if not bool(record.get("working", false)):
				record["working"] = true
				record["days_left"] = 3
				record["output"] = "wild_honey"
				record["output_count"] = 1
				continue
		if not bool(record.get("working", false)):
			continue
		var left := int(record.get("days_left", 0)) - 1
		record["days_left"] = left
		if left <= 0:
			record["working"] = false
			record["days_left"] = 0
			finished.append(str(get_machine_def(mid).get("name", "设备")))
	if not finished.is_empty():
		toast_requested.emit("加工完成：%s 可以收取产物了" % "、".join(finished))
		state_changed.emit()


func get_bundle_def(bundle_id: String) -> Dictionary:
	for raw in BUNDLE_DEFS:
		var entry: Dictionary = raw
		if str(entry.get("id", "")) == bundle_id:
			return entry
	return {}


func is_bundle_completed(bundle_id: String) -> bool:
	return bundle_id in bundles_completed


func has_cc_unlock(unlock_id: String) -> bool:
	for raw in BUNDLE_DEFS:
		var def: Dictionary = raw
		if str(def.get("unlock", "")) == unlock_id:
			return str(def.get("id", "")) in bundles_completed
	return false


func get_bundle_donated(bundle_id: String, item_id: String) -> int:
	if not bundle_donations.has(bundle_id):
		return 0
	var d: Dictionary = bundle_donations[bundle_id]
	return maxi(0, int(d.get(item_id, 0)))


func get_bundle_requirements(bundle_id: String) -> Array:
	var def := get_bundle_def(bundle_id)
	var out: Array = []
	var requires: Dictionary = def.get("requires", {})
	for raw_id in requires.keys():
		var item_id := str(raw_id)
		var need := int(requires[raw_id])
		var donated := mini(need, get_bundle_donated(bundle_id, item_id))
		var have := get_item_count(item_id)
		out.append({
			"id": item_id,
			"name": str(ITEM_NAMES.get(item_id, item_id)),
			"need": need,
			"donated": donated,
			"have": have,
			"ok": (donated >= need) or (donated + have >= need),
		})
	return out


func is_bundle_ready(bundle_id: String) -> bool:
	if is_bundle_completed(bundle_id):
		return false
	for raw in get_bundle_requirements(bundle_id):
		var entry: Dictionary = raw
		if not bool(entry["ok"]):
			return false
	return true


func _finalize_bundle(bundle_id: String, def: Dictionary) -> void:
	if bundle_id in bundles_completed:
		return
	bundles_completed.append(bundle_id)
	var coins_reward := int(def.get("coins", 0))
	if coins_reward > 0:
		add_coins(coins_reward)
	var reward_item := str(def.get("item", ""))
	var reward_amount := int(def.get("amount", 0))
	if not reward_item.is_empty() and reward_amount > 0:
		add_item(reward_item, reward_amount)
	if str(def.get("unlock", "")) == "deluxe_valley":
		for nid in NPC_DISPLAY_NAMES.keys():
			add_npc_friendship(str(nid), 50)
	toast_requested.emit("收集包完成：%s！奖励 %d 金币 + %s×%d" % [
		str(def.get("name", "")), coins_reward,
		str(ITEM_NAMES.get(reward_item, reward_item)), reward_amount,
	])
	if bundles_completed.size() == BUNDLE_DEFS.size():
		add_coins(2000)
		add_item("artisan_toolset", 1)
		toast_requested.emit("社区中心全部收集包完成！奖励 2000 金币 + 精锻工匠徽章，小镇焕然一新！")
	bundle_completed.emit(bundle_id)
	AudioManager.play_sfx("affection_up", 1.0, 1.08)
	state_changed.emit()


func donate_bundle_item(bundle_id: String, item_id: String) -> bool:
	var def := get_bundle_def(bundle_id)
	if def.is_empty() or is_bundle_completed(bundle_id):
		return false
	var requires: Dictionary = def.get("requires", {})
	if not requires.has(item_id):
		return false
	var need := int(requires[item_id])
	var already := get_bundle_donated(bundle_id, item_id)
	var remain := need - already
	if remain <= 0:
		return false
	var have := get_item_count(item_id)
	if have <= 0:
		return false
	var take := mini(remain, have)
	consume_item(item_id, take)
	if not bundle_donations.has(bundle_id):
		bundle_donations[bundle_id] = {}
	(bundle_donations[bundle_id] as Dictionary)[item_id] = already + take
	toast_requested.emit("已向「%s」投入 %s ×%d" % [str(def.get("name", "")), str(ITEM_NAMES.get(item_id, item_id)), take])
	AudioManager.play_sfx("pickup_flower", 1.0, 1.1)
	var all_done := true
	for req_id in requires.keys():
		if get_bundle_donated(bundle_id, str(req_id)) < int(requires[req_id]):
			all_done = false
			break
	if all_done:
		_finalize_bundle(bundle_id, def)
	else:
		state_changed.emit()
	return true


func submit_bundle(bundle_id: String) -> bool:
	var def := get_bundle_def(bundle_id)
	if def.is_empty() or is_bundle_completed(bundle_id) or not is_bundle_ready(bundle_id):
		toast_requested.emit("这个收集包还没有凑齐")
		return false
	var requires: Dictionary = def.get("requires", {})
	for raw_id in requires.keys():
		var iid := str(raw_id)
		var remain := maxi(0, int(requires[raw_id]) - get_bundle_donated(bundle_id, iid))
		if remain > 0:
			consume_item(iid, remain)
		if not bundle_donations.has(bundle_id):
			bundle_donations[bundle_id] = {}
		(bundle_donations[bundle_id] as Dictionary)[iid] = int(requires[raw_id])
	_finalize_bundle(bundle_id, def)
	return true


func get_bundle_summary() -> String:
	return "社区收集包：%d / %d 完成" % [bundles_completed.size(), BUNDLE_DEFS.size()]


func get_npc_name(npc_id: String) -> String:
	return str(NPC_DISPLAY_NAMES.get(npc_id, npc_id))


func can_care_animal(animal_key: String) -> bool:
	return not bool(animals_cared_today.get(animal_key, false))


func mark_animal_cared(animal_key: String) -> void:
	animals_cared_today[animal_key] = true
	state_changed.emit()


func get_npc_friendship(npc_id: String) -> int:
	return maxi(0, int(npc_friendship.get(npc_id, 0)))


func get_npc_hearts(npc_id: String) -> int:
	return mini(FRIENDSHIP_MAX_HEARTS, int(get_npc_friendship(npc_id) / FRIENDSHIP_PER_HEART))


func get_npc_heart_text(npc_id: String) -> String:
	var hearts := get_npc_hearts(npc_id)
	return "♥%d" % hearts


func add_npc_friendship(npc_id: String, points: int) -> int:
	if npc_id.is_empty() or points == 0:
		return get_npc_friendship(npc_id)
	var before := get_npc_hearts(npc_id)
	npc_friendship[npc_id] = clampi(get_npc_friendship(npc_id) + points, 0, FRIENDSHIP_PER_HEART * FRIENDSHIP_MAX_HEARTS)
	var after := get_npc_hearts(npc_id)
	friendship_changed.emit(npc_id, get_npc_friendship(npc_id), after)
	if after > before:
		toast_requested.emit("与%s的友情提升到 %d 颗心！" % [get_npc_name(npc_id), after])
		AudioManager.play_sfx("affection_up", 1.0, 1.08)
	state_changed.emit()
	return get_npc_friendship(npc_id)


func is_npc_birthday(npc_id: String) -> bool:
	if not NPC_BIRTHDAYS.has(npc_id):
		return false
	var entry: Array = NPC_BIRTHDAYS[npc_id]
	return str(entry[0]) == current_season and int(entry[1]) == current_day


func can_gift_npc(npc_id: String) -> bool:
	return not bool(npc_gifts_today.get(npc_id, false))


func _pick_gift_item(npc_id: String) -> Dictionary:
	var loved: Array = NPC_LOVED_GIFTS.get(npc_id, [])
	for raw_id in loved:
		var item_id := str(raw_id)
		if get_item_count(item_id) > 0:
			return {"id": item_id, "loved": true}
	var candidates: Array = GIFT_CANDIDATES
	for item_id in candidates:
		if get_item_count(item_id) > 0:
			return {"id": item_id, "loved": false}
	return {}


func get_npc_gift_reaction(npc_id: String, item_id: String) -> Dictionary:
	var bank := preload("res://scripts/utils/npc_dialogue_bank.gd")
	var loved: Array = NPC_LOVED_GIFTS.get(npc_id, [])
	if item_id in loved:
		discover_npc_taste(npc_id, item_id)
		return {"tier": "loved", "points": 80, "line": format_story_text(bank.get_gift_line(npc_id, "loved"))}
	var disliked: Array = NPC_DISLIKED_GIFTS.get(npc_id, [])
	if item_id in disliked:
		return {"tier": "disliked", "points": -20, "line": format_story_text(bank.get_gift_line(npc_id, "disliked"))}
	if item_id in GIFT_CANDIDATES or ENERGY_FOOD_RESTORE.has(item_id) or FARM_CROPS.has(item_id) or FISH_CATALOG.has(item_id):
		return {"tier": "liked", "points": 45, "line": format_story_text(bank.get_gift_line(npc_id, "liked"))}
	return {"tier": "neutral", "points": 20, "line": format_story_text(bank.get_gift_line(npc_id, "neutral"))}


func discover_npc_taste(npc_id: String, item_id: String) -> void:
	if npc_id.is_empty() or item_id.is_empty():
		return
	var cur: Array = discovered_npc_tastes.get(npc_id, [])
	if not (item_id in cur):
		cur.append(item_id)
		discovered_npc_tastes[npc_id] = cur


func get_discovered_loved_gifts(npc_id: String) -> Array:
	return discovered_npc_tastes.get(npc_id, [])


func check_and_deliver_daily_mail(show_toast: bool = true) -> int:
	var cat := preload("res://scripts/utils/mail_catalog.gd")
	var delivered := 0
	for m in cat.LETTERS:
		var mid := str(m.get("id", ""))
		if mid.is_empty() or (mid in received_mails):
			continue
		if cat.is_eligible(m, self):
			received_mails.append(mid)
			var set_fl := str(m.get("set_flag", ""))
			if not set_fl.is_empty():
				story_flags[set_fl] = true
			delivered += 1
	if delivered > 0:
		if show_toast:
			toast_requested.emit("叮咚！橡木信箱收到了 %d 封新来信" % delivered)
		state_changed.emit()
	return delivered


func get_unread_mail_count() -> int:
	var cat := preload("res://scripts/utils/mail_catalog.gd")
	var n := 0
	for mid in received_mails:
		var m: Dictionary = cat.get_letter(mid)
		if m.is_empty():
			continue
		var has_att := int(m.get("reward_coins", 0)) > 0 or not (m.get("reward_items", {}) as Dictionary).is_empty() or not str(m.get("unlock_tool", "")).is_empty() or not str(m.get("unlock_recipe", "")).is_empty()
		if not bool(read_mails.get(mid, false)) or (has_att and not bool(claimed_mails.get(mid, false))):
			n += 1
	return n


func mark_mail_read(mail_id: String) -> void:
	if mail_id.is_empty() or not (mail_id in received_mails):
		return
	if not bool(read_mails.get(mail_id, false)):
		read_mails[mail_id] = true
		state_changed.emit()


func claim_mail_attachment(mail_id: String) -> Dictionary:
	if not (mail_id in received_mails) or bool(claimed_mails.get(mail_id, false)):
		return {"ok": false}
	var cat := preload("res://scripts/utils/mail_catalog.gd")
	var m: Dictionary = cat.get_letter(mail_id)
	if m.is_empty():
		return {"ok": false}
	claimed_mails[mail_id] = true
	read_mails[mail_id] = true
	var c := int(m.get("reward_coins", 0))
	if c > 0:
		add_coins(c)
	var ut := str(m.get("unlock_tool", ""))
	if not ut.is_empty() and not has_tool(ut):
		unlock_tool(ut)
	var ur := str(m.get("unlock_recipe", ""))
	if not ur.is_empty() and not (ur in unlocked_recipes):
		unlocked_recipes.append(ur)
		toast_requested.emit("学会新食谱：%s！" % ur)
	var items: Dictionary = m.get("reward_items", {})
	for k in items.keys():
		add_item(str(k), int(items[k]))
	var set_fl := str(m.get("set_flag", ""))
	if not set_fl.is_empty():
		story_flags[set_fl] = true
	state_changed.emit()
	return {"ok": true, "coins": c, "items": items, "tool": ut, "recipe": ur}


func get_story_act_info() -> Dictionary:
	var arcs := preload("res://scripts/utils/main_story_arcs.gd")
	return arcs.get_act_info(self)


# ---------------------------------------------------------------------------
# Chapter 1 Story Events (S01-S06 pilot) & Public Facility State (idempotent)
# ---------------------------------------------------------------------------

func get_story_event_state(event_id: String) -> Dictionary:
	var raw: Variant = story_events.get(event_id, {})
	if typeof(raw) == TYPE_DICTIONARY:
		return (raw as Dictionary).duplicate(true)
	return {}


func is_story_event_completed(event_id: String) -> bool:
	var st := get_story_event_state(event_id)
	return bool(st.get("completed", false))


func count_watered_spring_plots() -> int:
	var cnt := 0
	for raw_k in farm_plots.keys():
		var pv: Variant = farm_plots[raw_k]
		if typeof(pv) == TYPE_DICTIONARY and not str((pv as Dictionary).get("crop", "")).is_empty() and bool((pv as Dictionary).get("watered", false)):
			cnt += 1
	return cnt


func get_all_crop_produce_ids() -> Array[String]:
	var out: Array[String] = []
	for cid in FARM_CROPS.keys():
		var cdef: Dictionary = FARM_CROPS[cid]
		var pid := str(cdef.get("produce_item", ""))
		if not pid.is_empty() and not (pid in out):
			out.append(pid)
	return out


func get_items_for_category(cat: String) -> Array[String]:
	var out: Array[String] = []
	match cat:
		"crop":
			return get_all_crop_produce_ids()
		"fish":
			for fid in FISH_CATALOG.keys():
				out.append(str(fid))
		"artisan":
			out.assign(["wine", "jelly", "mayonnaise", "cheese", "cloth", "wild_honey", "copper_bar", "iron_bar", "gold_bar", "iridium_bar"])
		"cooked":
			for r in COOK_RECIPES:
				var rid := str((r as Dictionary).get("id", ""))
				if not rid.is_empty():
					out.append(rid)
		"warm_drink":
			out.assign(["floral_tea", "milk_tea", "hot_cocoa", "city_coffee", "triple_espresso", "pumpkin_soup", "mushroom_stew", "fish_chowder", "crystal_gem"])
	return out


func find_first_unreserved_in_category(cat: String) -> String:
	var candidates := get_items_for_category(cat)
	for iid in candidates:
		if get_item_count(iid) > 0 and not is_item_reserved(iid):
			return iid
	return ""


func consume_first_unreserved_in_category(cat: String) -> String:
	var iid := find_first_unreserved_in_category(cat)
	if iid.is_empty():
		return ""
	if consume_item(iid, 1):
		return iid
	return ""


func get_absolute_day() -> int:
	var s_idx := maxi(0, SEASONS.find(current_season))
	return (current_year - 1) * 112 + s_idx * DAYS_PER_SEASON + current_day


func advance_story_event(event_id: String, step: String, choice: String = "", mark_completed: bool = false, delivered: bool = false) -> void:
	var st := get_story_event_state(event_id)
	st["step"] = step
	if not choice.is_empty():
		st["choice"] = choice
	if delivered:
		st["delivered"] = true
	if mark_completed:
		st["completed"] = true
		if not story_event_days.has(event_id):
			story_event_days[event_id] = get_absolute_day()
	story_events[event_id] = st
	if not _applying_remote_story_sync and NetworkManager.is_client() and NetworkManager.client_welcome_received:
		NetworkManager.send_player_action("advance_story_event", {
			"id": event_id,
			"step": step,
			"choice": choice,
			"completed": mark_completed,
			"delivered": delivered,
		})
	state_changed.emit()


const FACILITY_CHOICES := {
	"station_bench_style": ["wood_repair", "mei_bench"],
	"communal_table_fixture": ["tea_corner", "seed_swap"],
	"gulu_mushroom_stall": ["quiet_edge", "market_corner"],
}


func merge_facility(key: String, value: Variant, shared: bool) -> void:
	if key in ["gulu_rotate_day", "gulu_first_site"]:
		return
	if key == "communal_table_stage":
		value = maxi(int(public_facilities.get(key, 0)), clampi(int(value), 0, 2))
	if shared and FACILITY_CHOICES.has(key):
		var prior := str(public_facilities.get(key, ""))
		if not value in FACILITY_CHOICES[key] or prior == "both":
			return
		if prior in FACILITY_CHOICES[key] and prior != value:
			if key == "gulu_mushroom_stall":
				public_facilities["gulu_rotate_day"] = get_absolute_day() + 1
				public_facilities["gulu_first_site"] = prior
			value = "both"
	public_facilities[key] = value


func has_table_service(service: String) -> bool:
	return str(public_facilities.get("communal_table_fixture", "")) in [service, "both"]


func mushroom_site() -> String:
	var site := str(public_facilities.get("gulu_mushroom_stall", ""))
	if site != "both":
		return site
	if get_absolute_day() < int(public_facilities.get("gulu_rotate_day", 0)):
		return str(public_facilities.get("gulu_first_site", "quiet_edge"))
	return "market_corner" if current_day % 7 == 6 else "quiet_edge"


func set_public_facility(key: String, value: Variant) -> void:
	merge_facility(key, value, NetworkManager.is_multiplayer())
	if not _applying_remote_story_sync and NetworkManager.is_client() and NetworkManager.client_welcome_received:
		NetworkManager.send_player_action("set_public_facility", {
			"key": key,
			"value": value,
		})
	state_changed.emit()


func claim_ahe_starter_seeds_once() -> bool:
	if bool(get_flag("ahe_emergency_seeds_claimed", false)):
		toast_requested.emit("阿禾说：新手补领种子已经给过一次啦，去风车集市种子铺逛逛吧")
		return false
	set_flag("ahe_emergency_seeds_claimed", true)
	add_item("parsnip_seed", 4)
	toast_requested.emit("阿禾塞给你 4 袋防风草种子：先从这几格开始试试手吧！")
	return true


func complete_spring_bench(branch: String) -> Dictionary:
	const WOOD_COST := 8
	var ev := get_story_event_state("spring_s03_bench")
	if bool(ev.get("delivered", false)) and bool(ev.get("completed", false)):
		return {"ok": true, "already_done": true, "branch": str(ev.get("choice", branch))}
	var chosen := "mei_bench" if branch == "mei_bench" else "wood_repair"
	if chosen == "wood_repair" and not bool(ev.get("delivered", false)):
		if get_item_count("wood") < WOOD_COST:
			toast_requested.emit("修凳脚需要 %d 份木材，也可以先问问梅婶能不能借张旧凳" % WOOD_COST)
			return {"ok": false, "reason": "insufficient_wood"}
		consume_item("wood", WOOD_COST)
		ev["delivered"] = true
	else:
		ev["delivered"] = true
	ev["step"] = "done"
	ev["choice"] = chosen
	ev["completed"] = true
	var got_reward := false
	if not bool(ev.get("rewarded", false)):
		ev["rewarded"] = true
		rewarded_events["spring_s03_bench"] = true
		add_npc_friendship("station_master", 50)
		if chosen == "wood_repair":
			add_npc_friendship("lumberjack", 35)
		else:
			add_npc_friendship("grandma", 35)
		got_reward = true
	advance_story_event("spring_s03_bench", "done", chosen, true, true)
	if got_reward:
		var ev_synced := get_story_event_state("spring_s03_bench")
		ev_synced["rewarded"] = true
		story_events["spring_s03_bench"] = ev_synced
	if NetworkManager.is_multiplayer() or str(public_facilities.get("station_bench_style", "")).is_empty():
		set_public_facility("station_bench_style", chosen)
	else:
		state_changed.emit()
	var msg := "阿木替长凳换上了新木接缝！以后随时可以坐下歇脚" if chosen == "wood_repair" else "梅婶送来一张旧布坐垫长凳！以后随时可以坐下歇脚"
	toast_requested.emit(msg)
	return {"ok": true, "already_done": false, "branch": chosen, "rewarded": got_reward}


func mark_dialogue_seen(story_id: String) -> void:
	if story_id.is_empty() or story_id == "monologue":
		return
	seen_dialogue_ids[story_id] = true


func is_dialogue_seen(story_id: String) -> bool:
	return bool(seen_dialogue_ids.get(story_id, false))


func get_ui_font_scale_factor() -> float:
	match ui_font_scale:
		"large":
			return 1.15
		"xlarge":
			return 1.30
		_:
			return 1.0


func get_dialogue_chars_per_sec() -> float:
	match text_speed_mode:
		"fast":
			return 84.0
		"instant":
			return 0.0
		_:
			return 42.0


func set_accessibility_setting(key: String, value: Variant, persist: bool = true, path: String = ACCESSIBILITY_SETTINGS_PATH) -> void:
	match key:
		"ui_font_scale":
			var s := str(value)
			ui_font_scale = s if s in ["normal", "large", "xlarge"] else "normal"
		"text_speed_mode":
			var sp := str(value)
			text_speed_mode = sp if sp in ["normal", "fast", "instant"] else "normal"
		"skip_read_dialogue":
			skip_read_dialogue = bool(value)
		"reduce_motion":
			reduce_motion = bool(value)
		_:
			return
	if persist:
		save_accessibility_settings(path)
	accessibility_changed.emit()


func save_accessibility_settings(path: String = ACCESSIBILITY_SETTINGS_PATH) -> bool:
	var payload := {
		"ui_font_scale": ui_font_scale,
		"text_speed_mode": text_speed_mode,
		"skip_read_dialogue": skip_read_dialogue,
		"reduce_motion": reduce_motion,
	}
	var abs_path := ProjectSettings.globalize_path(path)
	var tmp_path := abs_path + ".tmp"
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	file.flush()
	file.close()
	var err := DirAccess.rename_absolute(tmp_path, abs_path)
	if err != OK and FileAccess.file_exists(abs_path):
		var bak := abs_path + ".bak"
		DirAccess.remove_absolute(bak)
		if DirAccess.rename_absolute(abs_path, bak) == OK:
			err = DirAccess.rename_absolute(tmp_path, abs_path)
			if err != OK:
				DirAccess.rename_absolute(bak, abs_path)
			else:
				DirAccess.remove_absolute(bak)
	return err == OK


func load_accessibility_settings(path: String = ACCESSIBILITY_SETTINGS_PATH) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return false
	var d := json.data as Dictionary
	var fs := str(d.get("ui_font_scale", ui_font_scale))
	if fs in ["normal", "large", "xlarge"]:
		ui_font_scale = fs
	var ts := str(d.get("text_speed_mode", text_speed_mode))
	if ts in ["normal", "fast", "instant"]:
		text_speed_mode = ts
	if d.has("skip_read_dialogue"):
		skip_read_dialogue = bool(d["skip_read_dialogue"])
	if d.has("reduce_motion"):
		reduce_motion = bool(d["reduce_motion"])
	accessibility_changed.emit()
	return true


func get_npc_current_location(npc_id: String) -> Dictionary:
	var sched: Dictionary = NPC_SCHEDULES.get(npc_id, {"home": "station_path", "morning_act": "散步", "afternoon_act": "小憩", "evening_act": "归家"})
	var home := str(sched.get("home", "station_path"))
	var fest := get_today_festival()
	if not fest.is_empty() and npc_id in ["florist", "grandma", "painter", "blacksmith", "angler", "farmer", "companion"]:
		var fscene := str(fest.get("scene", home))
		return {
			"npc_id": npc_id,
			"scene": fscene,
			"home": home,
			"activity": "参加%s" % str(fest.get("name", "祭典")),
			"is_visiting": fscene != home,
			"is_festival": true,
		}
	var visit := FamilyVisits.location(self, npc_id)
	if not visit.is_empty():
		return visit
	var bad_w := current_weather in ["rainy", "thunderstorm", "light_snow", "heavy_snow"]
	var m := clock_minutes
	if npc_id == "blacksmith":
		if m >= 1140 or m < 480:
			var act := "雕刻小木马" if m >= 1140 and m < 1320 else "熄灯休息"
			return {"npc_id": npc_id, "scene": "smith_loft", "home": home, "activity": act, "is_visiting": true, "is_festival": false}
		if m < 720 or (m >= 780 and m < 1050):
			var act := "修整农具" if m < 720 else "淬火试刃"
			return {"npc_id": npc_id, "scene": "market_smithy", "home": home, "activity": act, "is_visiting": true, "is_festival": false}
		if m >= 720 and m < 780:
			return {"npc_id": npc_id, "scene": home, "home": home, "activity": "午休时看顾露天铁砧", "is_visiting": false, "is_festival": false}
	if npc_id == "florist" and m >= 900 and m < 1020 and not ValleyRoutinesService.is_communal_meal_time(self):
		return {"npc_id": npc_id, "scene": "market_seeds", "home": home, "activity": "整理种子和幼苗", "is_visiting": true, "is_festival": false}
	if npc_id == "grandma" and m >= 480 and m < 620:
		var post := "desk"
		var task := "分装早茶点心"
		if m >= 610:
			post = "handover"
			task = "和磨坊掌柜交班"
		elif m >= 550 and m < 570:
			post = "shelf"
			task = "整理面包架"
		elif m >= 500 and m < 520:
			post = "oven"
			task = "照看第一炉面包"
		return {"npc_id": npc_id, "scene": "market_bakery", "home": home, "activity": task, "post": post, "is_visiting": true, "is_festival": false}
	if npc_id == "goblin" and mushroom_site() == "market_corner":
		return {"npc_id": npc_id, "scene": "windmill_market", "home": home, "activity": "在街角摆蘑菇摊", "is_visiting": true, "is_festival": false}
	if npc_id == "wenjing":
		if m < 720:
			return {"npc_id": npc_id, "scene": "mirror_lake", "home": home, "activity": "湖畔写手账", "is_visiting": true, "is_festival": false}
		if m < 1020:
			if curated_core_mode:
				var act_cur := "集市屋檐听雨" if current_weather in ["rainy", "thunderstorm"] else "逛街寻奶茶"
				return {"npc_id": npc_id, "scene": "windmill_market", "home": home, "activity": act_cur, "is_visiting": true, "is_festival": false}
			if current_weather in ["rainy", "thunderstorm"]:
				return {"npc_id": npc_id, "scene": "station_path", "home": home, "activity": "屋檐听雨", "is_visiting": true, "is_festival": false}
			if posmod(current_day, 2) == 0:
				return {"npc_id": npc_id, "scene": "windmill_market", "home": home, "activity": "逛街寻奶茶", "is_visiting": true, "is_festival": false}
			return {"npc_id": npc_id, "scene": "stream_valley", "home": home, "activity": "溪边看花", "is_visiting": true, "is_festival": false}
		return {"npc_id": npc_id, "scene": "starlight_hill", "home": home, "activity": "长椅看星光", "is_visiting": true, "is_festival": false}
	if npc_id == "painter" and current_weather == "rainy" and 480 <= m and m < 1020:
		return {"npc_id": npc_id, "scene": "stream_valley", "home": home, "activity": "对照旧石阶画水位", "is_visiting": true, "is_festival": false}
	if bad_w:
		if int(public_facilities.get("communal_table_stage", 0)) >= 2 and npc_id in ["grandma", "station_master"] and m >= 780 and m < 1020:
			return {"npc_id": npc_id, "scene": "station_path", "home": home, "activity": "屋檐下避雨喝热茶", "is_visiting": home != "station_path", "is_festival": false}
		if npc_id == "companion" and companion_married:
			return {"npc_id": npc_id, "scene": "cottage_interior", "home": home, "activity": "在屋里等你躲雨", "is_visiting": true, "is_festival": false}
		return {"npc_id": npc_id, "scene": home, "home": home, "activity": "屋檐躲雨", "is_visiting": false, "is_festival": false}
	var target := home
	var act := str(sched.get("morning_act", "散步"))
	var dow := posmod(current_day, 7)
	if ValleyRoutinesService.is_communal_meal_time(self):
		var attendees := ValleyRoutinesService.get_meal_attendees(self)
		if npc_id in attendees or npc_id in ["florist", "painter"]:
			return {"npc_id": npc_id, "scene": "station_path", "home": home, "activity": "参加每周屋檐聚餐", "is_visiting": home != "station_path", "is_festival": false}
	if dow == 6 and m >= 540 and m < 780 and npc_id in ["florist", "grandma", "farmer", "lumberjack"]:
		return {"npc_id": npc_id, "scene": "windmill_market", "home": home, "activity": "赶周六风车集市", "is_visiting": home != "windmill_market", "is_festival": false}
	if dow in [2, 4] and m >= 480 and m < 720 and npc_id == "florist":
		return {"npc_id": npc_id, "scene": "stream_valley", "home": home, "activity": "陪沈墨在溪谷采风选花色", "is_visiting": true, "is_festival": false}
	if dow == 5 and m >= 780 and m < 960 and npc_id == "lumberjack":
		return {"npc_id": npc_id, "scene": "windmill_market", "home": home, "activity": "和阿锻核对木柄与铁器", "is_visiting": true, "is_festival": false}
	if npc_id == "companion" and companion_married and m < 720:
		return {"npc_id": npc_id, "scene": "cottage_interior", "home": home, "activity": "准备早茶与点心", "is_visiting": true, "is_festival": false}
	if npc_id == "station_master" and bool(public_facilities.get("zhoubo_dayoff_active", false)) and m >= 780 and m < 960:
		return {"npc_id": npc_id, "scene": "stream_valley", "home": home, "activity": "去溪流花谷喝茶歇脚", "is_visiting": true, "is_festival": false}
	if npc_id == "city_courier" and not str(public_facilities.get("station_pickup_cubbies", "")).is_empty() and m >= 840 and m < 960:
		return {"npc_id": npc_id, "scene": "station_path", "home": home, "activity": "在小站代收格旁歇脚喝茶", "is_visiting": true, "is_festival": false}
	if npc_id == "skeleton" and not str(public_facilities.get("mine_safety_signs", "")).is_empty() and m >= 1020 and m < 1140:
		return {"npc_id": npc_id, "scene": "station_path", "home": home, "activity": "偶尔来小站参加屋檐共餐", "is_visiting": true, "is_festival": false}
	if m < 720:
		target = str(sched.get("morning_scene", home))
		act = str(sched.get("morning_act", act))
	elif m < int(sched.get("afternoon_end", 1080)) and m >= int(sched.get("afternoon_start", 720)):
		target = str(sched.get("afternoon_scene", home))
		act = str(sched.get("afternoon_act", "散步"))
	else:
		if sched.has("evening_scene") and m >= int(sched.get("evening_start", 1050)) and m < int(sched.get("evening_end", 1260)):
			target = str(sched.get("evening_scene", home))
		else:
			target = home
		act = str(sched.get("evening_act", "回家休息"))
	return {
		"npc_id": npc_id,
		"scene": target,
		"home": home,
		"activity": act,
		"is_visiting": target != home,
		"is_festival": false,
	}


func sit_beside_wenjing() -> Dictionary:
	var today := get_absolute_day()
	var prev_day := int(get_flag("wenjing_sit_day", -1))
	var first_today := prev_day != today
	var energy_gain := 25.0
	energy = minf(max_energy, energy + energy_gain)
	energy_changed.emit(energy, max_energy)
	var fr_gain := 0
	if first_today:
		set_flag("wenjing_sit_day", today)
		fr_gain = 25
		add_npc_friendship("wenjing", fr_gain)
	state_changed.emit()
	wenjing_moment_requested.emit()
	toast_requested.emit("和文静并肩坐了一会儿 · 体力 +25" + (" · 好感 +25" if first_today else ""))
	return {"ok": true, "first_today": first_today, "energy_gain": energy_gain, "friendship_gain": fr_gain}


func get_npcs_in_scene(scene_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for nid in NPC_SCHEDULES.keys():
		var info := get_npc_current_location(str(nid))
		if str(info.get("scene", "")) == scene_id:
			out.append(info)
	return out


func get_valley_npc_directory() -> Array[Dictionary]:
	var bank := preload("res://scripts/utils/npc_dialogue_bank.gd")
	var out: Array[Dictionary] = []
	for raw_id in NPC_SCHEDULES.keys():
		var nid := str(raw_id)
		var loc := get_npc_current_location(nid)
		var sc := str(loc.get("scene", "station_path"))
		out.append({
			"npc_id": nid,
			"name": get_companion_name() if nid == "companion" else get_npc_name(nid),
			"scene_id": sc,
			"scene_name": SceneManager.get_scene_title(sc),
			"activity": str(loc.get("activity", "散步")),
			"hearts": get_npc_hearts(nid),
			"relation_note": bank.get_relationship_note(nid),
		})
	return out


func get_furniture_price(item_id: String) -> int:
	for raw in FURNITURE_CATALOG:
		var entry: Dictionary = raw
		if str(entry.get("id", "")) == item_id:
			var base := int(entry.get("price", 100))
			return int(round(float(base) * 0.8)) if has_cc_unlock("deluxe_valley") else base
	return 100


func upgrade_farmhouse() -> Dictionary:
	var next_lv := farmhouse_level + 1
	if not FARMHOUSE_UPGRADES.has(next_lv):
		return {"ok": false, "reason": "max_level"}
	var req: Dictionary = FARMHOUSE_UPGRADES[next_lv]
	var price := int(req.get("coins", 0))
	if coins < price:
		toast_requested.emit("金币不足，需要 %d 金币" % price)
		return {"ok": false, "reason": "coins"}
	var cost: Dictionary = req.get("cost", {})
	for k in cost.keys():
		if get_item_count(str(k)) < int(cost[k]):
			toast_requested.emit("材料不足：缺少 %s" % str(ITEM_NAMES.get(str(k), str(k))))
			return {"ok": false, "reason": "materials"}
	spend_coins(price)
	for k in cost.keys():
		consume_item(str(k), int(cost[k]))
	farmhouse_level = next_lv
	toast_requested.emit("农舍扩建完成！现为：%s" % str(req.get("name", "")))
	AudioManager.play_sfx("affection_up", 1.0, 1.06)
	state_changed.emit()
	return {"ok": true, "level": farmhouse_level}


func build_farm_building(bid: String) -> Dictionary:
	if not FARM_BUILDING_DEFS.has(bid):
		return {"ok": false, "reason": "unknown"}
	if bool(farm_buildings.get(bid, false)):
		return {"ok": false, "reason": "already_built"}
	var req: Dictionary = FARM_BUILDING_DEFS[bid]
	var price := int(req.get("coins", 0))
	if coins < price:
		toast_requested.emit("金币不足，需要 %d 金币" % price)
		return {"ok": false, "reason": "coins"}
	var cost: Dictionary = req.get("cost", {})
	for k in cost.keys():
		if get_item_count(str(k)) < int(cost[k]):
			toast_requested.emit("材料不足：缺少 %s" % str(ITEM_NAMES.get(str(k), str(k))))
			return {"ok": false, "reason": "materials"}
	spend_coins(price)
	for k in cost.keys():
		consume_item(str(k), int(cost[k]))
	farm_buildings[bid] = true
	toast_requested.emit("建成农场建筑：%s！" % str(req.get("name", bid)))
	AudioManager.play_sfx("affection_up", 1.0, 1.08)
	state_changed.emit()
	return {"ok": true, "building": bid}


func buy_furniture(item_id: String) -> Dictionary:
	if not (item_id in MACHINE_ITEMS):
		return {"ok": false, "reason": "unknown"}
	var price := get_furniture_price(item_id)
	if not spend_coins(price):
		toast_requested.emit("金币不足，需要 %d 金币" % price)
		return {"ok": false, "reason": "coins"}
	add_item(item_id, 1)
	toast_requested.emit("购买家具：%s ×1（回小屋打开行囊即可摆放）" % str(ITEM_NAMES.get(item_id, item_id)))
	AudioManager.play_sfx("pickup_flower", 1.0, 1.08)
	return {"ok": true, "item": item_id, "price": price}


func give_gift(npc_id: String, npc_label: String = "", chosen_item_id: String = "") -> Dictionary:
	var display := npc_label if not npc_label.is_empty() else get_npc_name(npc_id)
	# Special romance items for companion bypass the daily gift cap.
	if npc_id == "companion" and chosen_item_id == "flower_bouquet":
		if get_item_count("flower_bouquet") <= 0:
			return {"ok": false, "reason": "no_item"}
		if get_npc_hearts("companion") < 6:
			toast_requested.emit("需要至少 6 颗心才能送出定情花束")
			return {"ok": false, "reason": "hearts_low", "line": "谢谢你……不过我们再多熟悉一段时间好吗？（需要 6 颗心）"}
		consume_item("flower_bouquet", 1)
		companion_dating = true
		add_npc_friendship("companion", 120)
		toast_requested.emit("心意相通！你和%s正式成为恋人关系 ♥" % display)
		AudioManager.play_sfx("affection_up", 1.0, 1.15)
		return {"ok": true, "item": "flower_bouquet", "tier": "loved", "romance": "dating", "points": 120, "birthday": false, "hearts": get_npc_hearts("companion"), "line": "这束花好美……我也早就想告诉你，我一直都很喜欢你！"}
	if npc_id == "companion" and chosen_item_id == "starlight_ring":
		if get_item_count("starlight_ring") <= 0:
			return {"ok": false, "reason": "no_item"}
		if not companion_dating or get_npc_hearts("companion") < 8:
			toast_requested.emit("需要先成为恋人且达到 8 颗心才能求婚")
			return {"ok": false, "reason": "hearts_low", "line": "这戒指真闪亮……等我们更了解彼此再说吧。（需先送花束恋爱且达 8 心）"}
		consume_item("starlight_ring", 1)
		companion_married = true
		add_npc_friendship("companion", 250)
		toast_requested.emit("恭喜！你与%s结为相守一生的伴侣！" % display)
		AudioManager.play_sfx("affection_up", 1.0, 1.2)
		return {"ok": true, "item": "starlight_ring", "tier": "loved", "romance": "married", "points": 250, "birthday": false, "hearts": get_npc_hearts("companion"), "line": "我愿意！从今以后，四季轮转，我们都在同一间暖暖的小屋里一起度过。"}
	if not can_gift_npc(npc_id):
		toast_requested.emit("%s今天已经收过礼物了，明天再来吧" % display)
		return {"ok": false, "reason": "already_gifted"}
	var item_id := ""
	var tier := "liked"
	var points := 45
	var line := ""
	if chosen_item_id.is_empty():
		var pick := _pick_gift_item(npc_id)
		if pick.is_empty():
			toast_requested.emit("背包里没有适合送人的礼物（野花、水果、料理、矿石都可以）")
			return {"ok": false, "reason": "no_gift"}
		item_id = str(pick["id"])
		var loved_auto := bool(pick["loved"])
		tier = "loved" if loved_auto else "liked"
		points = 80 if loved_auto else 45
		line = "哇！这正是我最喜欢的！" if loved_auto else "谢谢你的礼物，我很喜欢！"
	else:
		if get_item_count(chosen_item_id) <= 0:
			return {"ok": false, "reason": "no_item"}
		item_id = chosen_item_id
		var react := get_npc_gift_reaction(npc_id, item_id)
		tier = str(react["tier"])
		points = int(react["points"])
		line = str(react["line"])
	consume_item(item_id, 1)
	var birthday := is_npc_birthday(npc_id)
	if birthday and points > 0:
		points *= 3
	npc_gifts_today[npc_id] = true
	add_npc_friendship(npc_id, points)
	advance_quests("gift", 1)
	var item_name := str(ITEM_NAMES.get(item_id, item_id))
	var taste_txt := "最爱的" if tier == "loved" else ("喜欢的" if tier == "liked" else ("普通的" if tier == "neutral" else "不太喜欢的"))
	var birthday_txt := " · 生日加成×3！" if (birthday and points > 0) else ""
	var sign_txt := "+%d" % points if points >= 0 else "%d" % points
	toast_requested.emit("把%s%s送给%s：友情 %s%s" % [taste_txt, item_name, display, sign_txt, birthday_txt])
	return {
		"ok": true, "item": item_id, "loved": (tier == "loved"), "tier": tier, "line": line, "points": points,
		"birthday": birthday, "hearts": get_npc_hearts(npc_id),
	}


func get_npc_friendship_summary() -> String:
	var parts: Array[String] = []
	for npc_id in ["companion", "farmer", "blacksmith", "florist", "grandma", "painter", "angler", "lumberjack", "goblin", "skeleton", "station_master", "city_grocer", "city_courier", "yeti"]:
		parts.append("%s ♥%d" % [get_npc_name(npc_id), get_npc_hearts(npc_id)])
	return " · ".join(parts)


func get_skill_level(skill_id: String) -> int:
	var xp := int(skills.get(skill_id, 0))
	var level := 0
	for i in range(SKILL_XP_THRESHOLDS.size()):
		if xp >= SKILL_XP_THRESHOLDS[i]:
			level = i
	return mini(level, SKILL_MAX_LEVEL)


func get_skill_xp(skill_id: String) -> int:
	return maxi(0, int(skills.get(skill_id, 0)))


func get_skill_progress_text(skill_id: String) -> String:
	var level := get_skill_level(skill_id)
	var xp := get_skill_xp(skill_id)
	var skill_name := str(SKILL_NAMES.get(skill_id, skill_id))
	if level >= SKILL_MAX_LEVEL:
		return "%s Lv%d 满级" % [skill_name, level]
	var cur_base := SKILL_XP_THRESHOLDS[level]
	var next_base := SKILL_XP_THRESHOLDS[level + 1]
	return "%s Lv%d %d/%d" % [skill_name, level, xp - cur_base, next_base - cur_base]


func add_skill_xp(skill_id: String, amount: int) -> void:
	if not skills.has(skill_id) or amount <= 0:
		return
	var old_level := get_skill_level(skill_id)
	skills[skill_id] = int(skills.get(skill_id, 0)) + amount
	var new_level := get_skill_level(skill_id)
	skill_changed.emit(skill_id, new_level, int(skills[skill_id]))
	if new_level > old_level:
		if skill_id == "combat":
			max_health = MAX_HEALTH + float(new_level) * 5.0 + (15.0 if has_profession("fighter") else 0.0)
			health = minf(max_health, health + float(new_level - old_level) * 5.0)
			health_changed.emit(health, max_health)
		toast_requested.emit("%s等级提升到 Lv%d！" % [str(SKILL_NAMES.get(skill_id, skill_id)), new_level])
		AudioManager.play_sfx("affection_up", 1.0, 1.08)
	state_changed.emit()


func _skill_for_tool(tool_id: String) -> String:
	match tool_id:
		"axe":
			return "foraging"
		"pickaxe":
			return "mining"
		"water", "shovel", "seed", "harvest":
			return "farming"
		"rod":
			return "fishing"
		"sword":
			return "combat"
		_:
			return "farming"


func get_tool_level(tool_id: String) -> int:
	return clampi(int(tool_levels.get(tool_id, 0)), 0, TOOL_TIER_NAMES.size() - 1)


func get_tool_tier_name(tool_id: String) -> String:
	return TOOL_TIER_NAMES[get_tool_level(tool_id)]


func get_tool_display_name(tool_id: String) -> String:
	var meta: Dictionary = TOOL_META.get(tool_id, {})
	var base := str(meta.get("name", tool_id))
	if tool_id in ["seed", "harvest"]:
		return base
	return "%s%s" % [get_tool_tier_name(tool_id), base]


func get_tool_power(tool_id: String) -> int:
	if tool_id in ["axe", "pickaxe", "sword"]:
		return 1 + get_tool_level(tool_id)
	return 1


func get_tool_energy_cost(tool_id: String) -> float:
	var skill_lv := get_skill_level(_skill_for_tool(tool_id))
	var discount := 0.1 * float(skill_lv)
	match tool_id:
		"water":
			return maxf(0.5, 2.0 - 0.35 * float(get_tool_level("water")) - discount)
		"rod":
			return maxf(2.0, 8.0 - 1.2 * float(get_tool_level("rod")) - discount)
		"shovel":
			return maxf(0.5, 2.0 - 0.3 * float(get_tool_level("shovel")) - discount)
		"axe", "pickaxe":
			return maxf(0.5, 2.0 - discount)
		_:
			return 0.0


func get_tool_upgrade_info(tool_id: String) -> Dictionary:
	if not TOOL_META.has(tool_id) or tool_id in ["seed", "harvest"]:
		return {"ok": false, "reason": "该工具无法升级", "maxed": true}
	var level := get_tool_level(tool_id)
	if level >= TOOL_TIER_NAMES.size() - 1:
		return {"ok": false, "reason": "已达最高等级", "maxed": true, "level": level}
	var ore_id := TOOL_UPGRADE_ORES[level]
	var ore_count := TOOL_UPGRADE_ORE_COUNT[level]
	var coin_cost := TOOL_UPGRADE_COINS[level]
	var have_ore := get_item_count(ore_id)
	var ok := coins >= coin_cost and have_ore >= ore_count
	var reason := "可升级"
	if coins < coin_cost:
		reason = "金币不足"
	elif have_ore < ore_count:
		reason = "%s不足" % str(ITEM_NAMES.get(ore_id, ore_id))
	return {
		"ok": ok, "reason": reason, "maxed": false, "level": level,
		"next_level": level + 1,
		"next_name": TOOL_TIER_NAMES[level + 1],
		"coin_cost": coin_cost, "ore_id": ore_id, "ore_count": ore_count,
		"ore_name": str(ITEM_NAMES.get(ore_id, ore_id)), "have_ore": have_ore,
	}


func upgrade_tool(tool_id: String) -> Dictionary:
	var info := get_tool_upgrade_info(tool_id)
	if not bool(info.get("ok", false)):
		toast_requested.emit("无法升级%s：%s" % [str(TOOL_META.get(tool_id, {}).get("name", tool_id)), str(info.get("reason", ""))])
		return info
	var coin_cost := int(info["coin_cost"])
	var ore_id := str(info["ore_id"])
	var ore_count := int(info["ore_count"])
	spend_coins(coin_cost)
	consume_item(ore_id, ore_count)
	tool_levels[tool_id] = int(info["next_level"])
	tool_changed.emit(active_tool)
	state_changed.emit()
	toast_requested.emit("升级成功：%s！" % get_tool_display_name(tool_id))
	AudioManager.play_sfx("coin_clink", 0.98, 1.08)
	AudioManager.play_sfx("affection_up", 1.0, 1.08)
	return get_tool_upgrade_info(tool_id)


func buy_seed(seed_id: String, price: int) -> bool:
	if not SEED_PRICES.has(seed_id):
		return false
	if coins < price:
		toast_requested.emit("金币不足，还需 %d 金币" % (price - coins))
		AudioManager.play_sfx("ui_cancel")
		return false
	spend_coins(price)
	add_item(seed_id, 1)
	toast_requested.emit("购买了 %s ×1（-%d 金币）" % [str(ITEM_NAMES.get(seed_id, seed_id)), price])
	AudioManager.play_sfx("coin_clink", 0.96, 1.08)
	return true


func get_seed_shop_stock() -> Array:
	var out: Array = []
	for crop_id in FARM_CROPS.keys():
		var crop: Dictionary = FARM_CROPS[crop_id]
		var seed_id := str(crop.get("seed_item", ""))
		if not SEED_PRICES.has(seed_id):
			continue
		out.append({
			"crop_id": crop_id,
			"seed_id": seed_id,
			"name": str(crop.get("name", crop_id)),
			"season": str(crop.get("season", "spring")),
			"season_name": get_season_name(str(crop.get("season", "spring"))),
			"price": int(SEED_PRICES[seed_id]),
			"owned": get_item_count(seed_id),
			"in_season": str(crop.get("season", "spring")) == current_season,
		})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if bool(a["in_season"]) != bool(b["in_season"]):
			return bool(a["in_season"])
		return int(a["price"]) < int(b["price"])
	)
	return out


func advance_day(days: int = 1, show_notice: bool = true) -> void:
	if days <= 0:
		return
	var season_wrapped := false
	for _i in range(days):
		current_day += 1
		if current_day > DAYS_PER_SEASON:
			current_day = 1
			# The pause menu's 四季自动流转 lock freezes the season, not the
			# calendar: the date loops 28 -> 1 inside the locked season instead
			# of flipping it and withering the beds the player locked it for.
			if not auto_season_cycle:
				continue
			var idx := SEASONS.find(current_season)
			var next_idx := (idx + 1) % SEASONS.size() if idx >= 0 else 0
			var prev_season := current_season
			current_season = SEASONS[next_idx]
			if prev_season == "winter" and current_season == "spring":
				current_year += 1
			_season_timer = 0.0
			season_wrapped = true
			season_changed.emit(current_season)
	if season_wrapped:
		_wither_out_of_season_crops()
	else:
		_tick_out_of_season_grace_crops()
	check_and_deliver_daily_mail(show_notice or true)
	date_changed.emit(current_year, current_season, current_day)
	state_changed.emit()
	if show_notice:
		toast_requested.emit("新的一天：%s" % get_date_text())
	elif season_wrapped:
		toast_requested.emit("季节变换：%s" % get_season_badge(current_season))


func sleep_to_next_day() -> void:
	var report := process_shipping()
	report["slept"] = true
	_begin_new_day(report)

func set_season(season_id: String, show_notice: bool = true) -> void:
	var target := season_id if (season_id in SEASONS) else "spring"
	_season_timer = 0.0
	if current_season == target:
		return
	current_season = target
	season_changed.emit(current_season)
	date_changed.emit(current_year, current_season, current_day)
	state_changed.emit()
	if show_notice:
		toast_requested.emit("季节变换：%s" % get_season_badge(current_season))


func cycle_next_season(show_notice: bool = true) -> void:
	var idx := SEASONS.find(current_season)
	var next_idx := (idx + 1) % SEASONS.size() if idx >= 0 else 0
	set_season(SEASONS[next_idx], show_notice)


func set_auto_season_cycle(enabled: bool) -> void:
	auto_season_cycle = enabled
	_season_timer = 0.0
	_day_timer = 0.0
	state_changed.emit()


func tick_season(_delta: float) -> void:
	# Days now advance on the 2:00 AM clock boundary (see tick_clock).
	# Kept as a no-op so older call sites remain harmless.
	pass

const SEASON_WEATHER_WEIGHTS := {
	"spring": {"sunny": 0.42, "overcast": 0.24, "rainy": 0.24, "thunderstorm": 0.10},
	"summer": {"sunny": 0.46, "overcast": 0.18, "rainy": 0.18, "thunderstorm": 0.18},
	"autumn": {"sunny": 0.36, "overcast": 0.32, "rainy": 0.24, "thunderstorm": 0.08},
	"winter": {"sunny": 0.28, "overcast": 0.24, "light_snow": 0.30, "heavy_snow": 0.18},
}


func _tomorrow_season() -> String:
	if current_day >= DAYS_PER_SEASON:
		var idx := SEASONS.find(current_season)
		return SEASONS[(idx + 1) % SEASONS.size()] if idx >= 0 else current_season
	return current_season


func pick_random_weather(exclude_current: bool = false, season_override: String = "") -> String:
	var target_season := season_override if (season_override in SEASONS) else current_season
	var table: Dictionary = SEASON_WEATHER_WEIGHTS.get(target_season, {})
	var pool: Array = table.keys() if not table.is_empty() else WEATHERS
	var candidates: Array[String] = []
	var total_weight := 0.0
	for raw_w in pool:
		var w := str(raw_w)
		if exclude_current and w == current_weather:
			continue
		candidates.append(w)
		var wt := float(table.get(w, float((WEATHER_META.get(w, {}) as Dictionary).get("weight", 0.25))))
		total_weight += wt
	if candidates.is_empty():
		return "sunny"
	var roll := _weather_rng.randf() * total_weight
	var acc := 0.0
	for w in candidates:
		var wt := float(table.get(w, float((WEATHER_META.get(w, {}) as Dictionary).get("weight", 0.25))))
		acc += wt
		if roll <= acc:
			return w
	return candidates[candidates.size() - 1]


func get_weather_name(w: String = current_weather) -> String:
	var meta: Dictionary = WEATHER_META.get(w, WEATHER_META["sunny"])
	return str(meta["name"])


func get_weather_badge(w: String = current_weather) -> String:
	var meta: Dictionary = WEATHER_META.get(w, WEATHER_META["sunny"])
	return str(meta["badge"])


func get_weather_short(w: String = current_weather) -> String:
	var meta: Dictionary = WEATHER_META.get(w, WEATHER_META["sunny"])
	return str(meta["short"])


func get_snow_weather_intensity(w: String = current_weather) -> float:
	match w:
		"light_snow":
			return 0.48
		"heavy_snow":
			return 1.0
		_:
			return 0.0


func get_weather_weights(w: String = current_weather) -> Vector4:
	match w:
		"overcast":
			return Vector4(0.0, 1.0, 0.0, 0.0)
		"rainy":
			return Vector4(0.0, 0.0, 1.0, 0.0)
		"thunderstorm":
			return Vector4(0.0, 0.0, 0.0, 1.0)
		"light_snow", "heavy_snow":
			return Vector4(0.0, 0.35, 0.0, 0.0)
		_:
			return Vector4(1.0, 0.0, 0.0, 0.0)

func set_weather(weather_id: String, show_notice: bool = true) -> void:
	var target := weather_id if (weather_id in WEATHERS) else "sunny"
	if current_weather == target:
		return
	current_weather = target
	weather_changed.emit(current_weather)
	state_changed.emit()
	if show_notice:
		toast_requested.emit("天气变化：%s" % get_weather_badge(current_weather))


func apply_tomorrow_weather() -> void:
	# One weather per day: the forecast rolled yesterday becomes today's sky, and a
	# fresh forecast is rolled for tomorrow (shown in the day summary / HUD tooltip).
	var next_weather := tomorrow_weather if (tomorrow_weather in WEATHERS) else pick_random_weather(false)
	set_weather(next_weather, false)
	tomorrow_weather = pick_random_weather(false, _tomorrow_season())
	state_changed.emit()


var _plot_pos_cache: Dictionary = {}


func _get_scene_plot_positions(scene_id: String) -> Dictionary:
	var beds: Dictionary = {}
	if not _plot_pos_cache.has(scene_id):
		var static_beds: Dictionary = {}
		if SceneManager.SCENES.has(scene_id):
			var packed := load(str(SceneManager.SCENES[scene_id]["path"])) as PackedScene
			if packed != null:
				var st := packed.get_state()
				for i in range(st.get_node_count()):
					var inst := st.get_node_instance(i)
					if inst == null or inst.resource_path != "res://scenes/entities/farm_plot.tscn":
						continue
					var bed := inst.instantiate()
					var id := str(bed.get("plot_id"))
					bed.free()
					var pos := Vector2.INF
					for j in range(st.get_node_property_count(i)):
						match st.get_node_property_name(i, j):
							&"plot_id": id = str(st.get_node_property_value(i, j))
							&"position": pos = st.get_node_property_value(i, j)
					if not id.is_empty() and pos.is_finite():
						static_beds[id] = pos
		_plot_pos_cache[scene_id] = static_beds
	for raw_id in (_plot_pos_cache[scene_id] as Dictionary).keys():
		beds[str(raw_id)] = (_plot_pos_cache[scene_id] as Dictionary)[raw_id]
	for raw_tid in tilled_plots.keys():
		var tid := str(raw_tid)
		var entry: Variant = tilled_plots[raw_tid]
		if typeof(entry) == TYPE_DICTIONARY and str((entry as Dictionary).get("scene_id", "")) == scene_id:
			beds[tid] = Vector2(float((entry as Dictionary).get("x", 0.0)), float((entry as Dictionary).get("y", 0.0)))
	return beds


func _apply_rain_and_sprinklers_on_new_day() -> void:
	if NetworkManager.is_client():
		return
	var rain_watered := 0
	var sprinkler_watered := 0
	var is_raining := current_weather in ["rainy", "thunderstorm"]
	if is_raining:
		for raw_pid in farm_plots.keys():
			var pid := str(raw_pid)
			if not is_outdoor_rain_exposed("cottage_yard", pid):
				continue
			var entry: Variant = farm_plots[pid]
			if typeof(entry) != TYPE_DICTIONARY:
				continue
			var plot := entry as Dictionary
			if str(plot.get("crop", "")).is_empty():
				continue
			if bool(plot.get("watered", false)) or int(plot.get("stage", 0)) >= FARM_MAX_STAGE:
				continue
			plot["watered"] = true
			rain_watered += 1
	for raw_m in placed_machines:
		if typeof(raw_m) != TYPE_DICTIONARY:
			continue
		var m := raw_m as Dictionary
		var s_mid := str(m.get("machine_id", ""))
		if not (s_mid in ["sprinkler", "quality_sprinkler"]):
			continue
		var radius := 96.0 if s_mid == "quality_sprinkler" else 56.0
		var m_scene := str(m.get("scene_id", ""))
		if m_scene.is_empty():
			continue
		var origin := Vector2(float(m.get("x", 0.0)), float(m.get("y", 0.0)))
		var beds := _get_scene_plot_positions(m_scene)
		for raw_pid in beds.keys():
			var pid := str(raw_pid)
			if not farm_plots.has(pid):
				continue
			var pos: Vector2 = beds[pid]
			if origin.distance_to(pos) > radius:
				continue
			var plot: Dictionary = farm_plots[pid]
			if str(plot.get("crop", "")).is_empty():
				continue
			if bool(plot.get("watered", false)) or int(plot.get("stage", 0)) >= FARM_MAX_STAGE:
				continue
			plot["watered"] = true
			sprinkler_watered += 1
	if rain_watered > 0 or sprinkler_watered > 0:
		farm_changed.emit()
	if rain_watered > 0:
		toast_requested.emit("雨露自动浇灌了 %d 块露天苗床" % rain_watered)
	if sprinkler_watered > 0:
		toast_requested.emit("洒水器自动浇灌了 %d 块苗床" % sprinkler_watered)


func get_tomorrow_weather_name() -> String:
	return get_weather_name(tomorrow_weather)


func randomize_weather(exclude_current: bool = true, show_notice: bool = true) -> String:
	var picked := pick_random_weather(exclude_current)
	set_weather(picked, show_notice)
	return current_weather


func cycle_next_weather(show_notice: bool = true) -> void:
	var idx := WEATHERS.find(current_weather)
	var next_idx := (idx + 1) % WEATHERS.size() if idx >= 0 else 0
	set_weather(WEATHERS[next_idx], show_notice)


func set_auto_weather_cycle(enabled: bool) -> void:
	auto_weather_cycle = enabled
	state_changed.emit()

var using_pad := false

func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value)>0.4):
		using_pad = true
	elif event is InputEventKey or event is InputEventMouseButton:
		using_pad = false
