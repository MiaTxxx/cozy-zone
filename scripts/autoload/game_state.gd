extends Node

signal state_changed
signal affection_changed(new_value: int)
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
}
# Completed commissions kept as journal history (oldest dropped first).
const MAX_QUEST_HISTORY := 24

const QUEST_TEMPLATES := [
	{"type": "ship", "title": "出货达人", "target": 6, "unit": "件物产", "coins": 90, "item": "carrot_seed", "amount": 2},
	{"type": "harvest", "title": "新鲜收成", "target": 2, "unit": "份作物", "coins": 70, "item": "cabbage_seed", "amount": 2},
	{"type": "chop", "title": "木料补给", "target": 1, "unit": "棵大树", "coins": 80, "item": "wood", "amount": 5},
	{"type": "fish", "title": "柳叔的鱼篓", "target": 1, "unit": "条鱼", "coins": 85, "item": "fish", "amount": 1},
	{"type": "mine", "title": "碎石样本", "target": 2, "unit": "处矿岩", "coins": 95, "item": "iron_ore", "amount": 2},
	{"type": "gift", "title": "友情的问候", "target": 1, "unit": "份礼物", "coins": 60, "item": "wildflower", "amount": 2},
]
const MACHINE_ITEMS: Array[String] = ["furnace", "keg", "preserves_jar", "sprinkler", "scarecrow"]
const ARTISAN_CROPS: Array[String] = [
	"carrot", "cabbage", "pumpkin", "sunflower", "beetroot", "cauliflower",
	"kale", "parsnip", "potato", "radish", "wheat",
]
const CRAFT_RECIPES := [
	{"id": "furnace", "name": "熔炉", "cost": {"rock": 20, "wood": 5}, "desc": "把黑铁矿/金矿石熔炼成铁锭、金锭"},
	{"id": "keg", "name": "酿造桶", "cost": {"wood": 30, "iron_ore": 5}, "desc": "把作物酿成高价葡萄酒（3天）"},
	{"id": "preserves_jar", "name": "腌制罐", "cost": {"wood": 20, "rock": 10}, "desc": "把作物腌成果酱（2天）"},
	{"id": "sprinkler", "name": "洒水器", "cost": {"iron_ore": 2, "crystal_gem": 1}, "desc": "每天清晨自动浇灌附近苗床"},
	{"id": "scarecrow", "name": "稻草人", "cost": {"wood": 10, "wildflower": 3}, "desc": "守护田园的可爱装饰"},
	{"id": "town_crate_gift", "name": "手作木艺礼盒", "cost": {"wood": 3}, "desc": "城乡快递的订单：交给快递站换 35 金币（出货箱只给 20）"},
]
const MACHINE_DEFS := {
	"furnace": {"name": "熔炉", "sprite": "res://assets/sprites/props/machines/furnace.png", "kind": "processor"},
	"keg": {"name": "酿造桶", "sprite": "res://assets/sprites/props/machines/keg.png", "kind": "processor"},
	"preserves_jar": {"name": "腌制罐", "sprite": "res://assets/sprites/props/machines/preserves_jar.png", "kind": "processor"},
	"sprinkler": {"name": "洒水器", "sprite": "res://assets/sprites/props/machines/sprinkler.png", "kind": "sprinkler"},
	"scarecrow": {"name": "稻草人", "sprite": "res://assets/sprites/props/machines/scarecrow.png", "kind": "decor"},
}
const FESTIVALS := {
	"spring": {"day": 13, "name": "春季花祭", "scene": "station_path", "gift": "floral_tea", "desc": "林间小站摆满山花与茶点"},
	"summer": {"day": 11, "name": "夏夜灯会", "scene": "mirror_lake", "gift": "starfish", "desc": "镜湖岸边点亮一盏盏河灯"},
	"autumn": {"day": 16, "name": "丰收祭", "scene": "windmill_market", "gift": "farm_basket", "desc": "风车集市堆满新收的麦穗与南瓜"},
	"winter": {"day": 8, "name": "星光夜", "scene": "starlight_hill", "gift": "starlight_lantern", "desc": "星光山丘的夜空亮起漫天灯火"},
}
const COOK_RECIPES := [
	{"id": "fried_egg", "name": "香煎太阳蛋", "cost": {"egg": 1, "milk": 1}, "energy": 60},
	{"id": "mushroom_stew", "name": "鲜菇奶香浓汤", "cost": {"mushroom_red": 1, "mushroom_blue": 1, "milk": 1}, "energy": 90},
	{"id": "honey_pastry", "name": "暖心蜂蜜茶点", "cost": {"wheat": 1, "egg": 1, "apple_berry": 1}, "energy": 45},
	{"id": "floral_tea", "name": "清香花草茶", "cost": {"wildflower": 2, "wheat": 1}, "energy": 35},
]
const BUNDLE_DEFS := [
	{
		"id": "spring_crops", "name": "春季作物包", "room": "储藏室",
		"requires": {"carrot": 1, "cabbage": 1, "cauliflower": 1, "parsnip": 1},
		"coins": 300, "item": "pumpkin_seed", "amount": 3,
	},
	{
		"id": "mining", "name": "矿工的工具包", "room": "锅炉房",
		"requires": {"rock": 10, "iron_ore": 5, "crystal_gem": 1},
		"coins": 500, "item": "gold_ore", "amount": 3,
	},
	{
		"id": "fishing", "name": "河畔鱼篓", "room": "鱼缸房",
		"requires": {"fish": 3, "seashell": 2, "starfish": 1},
		"coins": 400, "item": "crystal_gem", "amount": 1,
	},
	{
		"id": "forage", "name": "森林采集包", "room": "工艺室",
		"requires": {"wildflower": 5, "mushroom_red": 3, "mushroom_blue": 3, "apple_berry": 3},
		"coins": 350, "item": "starlight_lantern", "amount": 1,
	},
]
const NPC_BIRTHDAYS := {
	"blacksmith": ["spring", 12], "florist": ["spring", 8], "grandma": ["autumn", 3],
	"painter": ["summer", 20], "angler": ["summer", 5], "lumberjack": ["autumn", 18],
	"goblin": ["winter", 10], "station_master": ["winter", 22], "skeleton": ["autumn", 24],
	"companion": ["spring", 21],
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
	"well_water": 0,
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
}
const ITEM_SELL_PRICES := {
	"carrot": 8,
	"cabbage": 9,
	"pumpkin": 11,
	"sunflower": 10,
	"beetroot": 9,
	"cauliflower": 12,
	"kale": 10,
	"parsnip": 8,
	"potato": 9,
	"radish": 8,
	"wheat": 10,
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
	"wine": 90,
	"jelly": 55,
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
}
const TOOL_ORDER: Array[String] = ["seed", "water", "harvest", "axe", "pickaxe", "shovel", "rod", "sword"]
const TOOL_META := {
	"seed": {"name": "播种袋", "icon": "res://assets/ui/tools/seed.png", "desc": "对空苗床播撒对应种子"},
	"water": {"name": "洒水壶", "icon": "res://assets/ui/tools/water.png", "desc": "为已播种未湿润作物浇水"},
	"harvest": {"name": "采收篮", "icon": "res://assets/ui/tools/harvest.png", "desc": "采收成熟作物、野果或照料动物"},
	"axe": {"name": "伐木斧", "icon": "res://assets/ui/tools/axe.png", "desc": "连续挥斧砍伐高大树木 (3~4击倒树)"},
	"pickaxe": {"name": "采矿镐", "icon": "res://assets/ui/tools/pickaxe.png", "desc": "挥镐敲碎乱石、石柱与矿脉 (2~3击)"},
	"shovel": {"name": "寻宝铲", "icon": "res://assets/ui/tools/shovel.png", "desc": "挖掘地面闪光土坑寻宝"},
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
	"parsnip": {"name": "防风草", "short": "🥕", "seed_item": "parsnip_seed", "produce_item": "parsnip", "season": "spring"},
	"potato": {"name": "土豆", "short": "🥔", "seed_item": "potato_seed", "produce_item": "potato", "season": "spring"},
	"radish": {"name": "樱桃萝卜", "short": "🌶️", "seed_item": "radish_seed", "produce_item": "radish", "season": "spring"},
	"wheat": {"name": "小麦", "short": "🌾", "seed_item": "wheat_seed", "produce_item": "wheat", "season": "summer"},
}
const FARM_PLOT_ORDER: Array[String] = ["carrot", "cabbage", "pumpkin", "sunflower"]
const MARKET_CROP_ORDER: Array[String] = ["beetroot", "cauliflower", "kale", "parsnip", "potato", "radish", "wheat"]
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
}
const HUNGER_PER_TICK := 3.0 * CLOCK_TICK_MINUTES / 60.0
var fullness := 100.0:
	set(value):
		var old := fullness
		fullness = clampf(value,0,100) if is_finite(value) else 100.0
		if old != fullness:
			fullness_changed.emit(fullness)
			if old > 20 and fullness <= 20:
				toast_requested.emit("有点饿了 · 按 X 进食，或到溪谷采摘红莓")

func effort_cost(base: float, fed: float) -> float:
	return base * (1.2 if fed <= 0 else 1.0)

func food_message(item: String, stamina: float, fed: float) -> String:
	return "%s · 体力 +%s  饱腹 +%s" % [ITEM_NAMES.get(item,item),snappedf(stamina,0.01),snappedf(fed,0.01)]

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
var inventory_order: Array[String] = []
var hotbar_ids: Array[String] = []
var placed_machines: Array[Dictionary] = []
var heart_events_seen: Array[String] = []
var machine_counter: int = 0
var shipping_bin: Dictionary = {}
var last_shipping_report: Dictionary = {}
var times_passed_out: int = 0
var total_shipped_gold: int = 0
var auto_day_cycle: bool = true
var skills: Dictionary = {"farming": 0, "mining": 0, "foraging": 0, "fishing": 0, "combat": 0}
var npc_friendship: Dictionary = {}
var npc_gifts_today: Dictionary = {}
var animals_cared_today: Dictionary = {}
var available_quests: Array[Dictionary] = []
var active_quests: Array[Dictionary] = []
var bundles_completed: Array[String] = []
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
	machine_counter = 0
	if grant_starter_kit:
		inventory["carrot_seed"] = 15
		inventory["wood"] = 5
		inventory["honey_pastry"] = 3
	inventory_order.sort_custom(func(a: String, b: String) -> bool:
		var ca := int(inventory.get(a, 0)) > 0
		var cb := int(inventory.get(b, 0)) > 0
		if ca != cb:
			return ca
		return false
	)
	picked_flower_ids = []
	farm_plots = {}
	coins = 20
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
	tool_levels = {"axe": 0, "pickaxe": 0, "water": 0, "rod": 0, "shovel": 0, "sword": 0}
	owned_tools = STARTER_TOOLS.duplicate()
	skills = {"farming": 0, "mining": 0, "foraging": 0, "fishing": 0, "combat": 0}
	npc_friendship = {}
	npc_gifts_today = {}
	animals_cared_today = {}
	available_quests.clear()
	active_quests.clear()
	bundles_completed.clear()
	generate_daily_quests(true)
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
		var unit_price := int(ITEM_SELL_PRICES[key])
		total_units += cnt
		earned += cnt * unit_price
		inventory[key] = 0
		inventory_changed.emit(key, 0)
	if earned > 0:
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
		toast_requested.emit("%s只能在%s播种，现在是%s（庭院苗床为四季温室，不受限制）" % [crop_name, get_season_name(crop_season), get_season_name()])
		return false
	var seed_item := str(crop["seed_item"])
	if not consume_item(seed_item, 1):
		toast_requested.emit("没有%s种子了，去找阿禾领取吧" % crop_name)
		return false
	farm_plots[plot_id] = {"crop": crop_id, "stage": 0, "growth": 0.0, "watered": false}
	toast_requested.emit("播下了%s种子，再按 E/F 浇水" % crop_name)
	farm_changed.emit()
	return true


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
	if regrow_days > 0:
		farm_plots[plot_id] = {
			"crop": str(crop["produce_item"]),
			"stage": maxi(0, FARM_MAX_STAGE - regrow_days),
			"growth": 0.0,
			"watered": false,
		}
		farm_plots[plot_id]["crop"] = str(plots.get("crop", ""))
	else:
		farm_plots.erase(plot_id)
	var quality_bonus := 0
	var quality_tag := ""
	var farming_lv := get_skill_level("farming")
	var quality_roll := clampf(_weather_rng.randf() - daily_luck, 0.0, 1.0)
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
	var gained := restore_energy(ENERGY_FOOD_RESTORE[item_id])
	toast_requested.emit(food_message(item_id,gained,fullness-before))
	AudioManager.play_sfx("pickup_flower",1.04,1.12)
	return {"item":item_id,"energy":gained,"fullness":fullness-before}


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
		set_active_tool("seed")
		toast_requested.emit("已选中%s，靠近空苗床按 E/F 播种" % str(ITEM_NAMES.get(item_id, item_id)))
		return true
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
		var price := int(ITEM_SELL_PRICES.get(item_id, 0))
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
			var next_stage := mini(int(plots.get("stage", 0)) + 1, FARM_MAX_STAGE)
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
	clock_changed.emit(clock_minutes)
	energy_changed.emit(energy, max_energy)
	date_changed.emit(current_year, current_season, current_day)
	_tick_machines()
	state_changed.emit()
	day_started.emit(report)
	var festival := get_today_festival()
	if not festival.is_empty():
		toast_requested.emit("今天是%s！去%s参加祭典吧" % [str(festival["name"]), str(festival["desc"])])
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


func is_greenhouse_plot(plot_id: String) -> bool:
	return not plot_id.begins_with("market_plot_")


func _wither_out_of_season_crops() -> void:
	var withered: Array[String] = []
	for plot_id in farm_plots.keys():
		if is_greenhouse_plot(str(plot_id)):
			continue
		var entry: Variant = farm_plots[plot_id]
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var plots := entry as Dictionary
		var crop: Dictionary = FARM_CROPS.get(str(plots.get("crop", "")), {})
		if crop.is_empty():
			continue
		if str(crop.get("season", "spring")) != current_season:
			withered.append(str(crop.get("name", "作物")))
			farm_plots.erase(plot_id)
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
			"desc": "交付 %d %s" % [target, str(tpl["unit"])],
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


func can_cook_recipe(recipe_id: String) -> bool:
	var recipe := get_cook_recipe(recipe_id)
	if recipe.is_empty():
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
	var hearts := get_npc_hearts("companion")
	var events := [
		{"id": "companion_heart_2", "scene": "cottage_yard", "hearts": 2},
		{"id": "companion_heart_4", "scene": "cottage_yard", "hearts": 4},
		{"id": "companion_heart_6", "scene": "cottage_yard", "hearts": 6},
	]
	for raw in events:
		var event: Dictionary = raw
		var event_id := str(event["id"])
		if event_id in heart_events_seen:
			continue
		if str(event["scene"]) != scene_id:
			continue
		if hearts < int(event["hearts"]):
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


func _first_artisan_crop() -> String:
	for crop_id in ARTISAN_CROPS:
		if get_item_count(crop_id) > 0:
			return crop_id
	return ""


func start_machine(uid: String) -> Dictionary:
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
			if get_item_count("iron_ore") >= 5 and get_item_count("wood") >= 1:
				input_id = "iron_ore"
				consume_item("iron_ore", 5)
				consume_item("wood", 1)
				output_id = "iron_bar"
				days = 1
			elif get_item_count("gold_ore") >= 5 and get_item_count("wood") >= 1:
				input_id = "gold_ore"
				consume_item("gold_ore", 5)
				consume_item("wood", 1)
				output_id = "gold_bar"
				days = 2
			else:
				# Same wording as the idle hint: two hand-written copies of the
				# recipe drifted apart (the refusal still said 铁矿石 while the
				# item is 黑铁矿) and only one of them mentioned gold.
				return {"ok": false, "message": machine_prompt(uid)}
		"keg", "preserves_jar":
			input_id = _first_artisan_crop()
			if input_id.is_empty():
				return {"ok": false, "message": "需要放入任意一种作物"}
			consume_item(input_id, 1)
			output_id = "wine" if machine_id == "keg" else "jelly"
			days = 3 if machine_id == "keg" else 2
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
		_:
			return display


func _tick_machines() -> void:
	var finished: Array[String] = []
	for raw in placed_machines:
		var record: Dictionary = raw
		if not bool(record.get("working", false)):
			continue
		var left := int(record.get("days_left", 0)) - 1
		record["days_left"] = left
		if left <= 0:
			record["working"] = false
			record["days_left"] = 0
			finished.append(str(get_machine_def(str(record.get("machine_id", ""))).get("name", "设备")))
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


func get_bundle_requirements(bundle_id: String) -> Array:
	var def := get_bundle_def(bundle_id)
	var out: Array = []
	var requires: Dictionary = def.get("requires", {})
	for raw_id in requires.keys():
		var item_id := str(raw_id)
		var need := int(requires[raw_id])
		var have := get_item_count(item_id)
		out.append({
			"id": item_id,
			"name": str(ITEM_NAMES.get(item_id, item_id)),
			"need": need,
			"have": have,
			"ok": have >= need,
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


func submit_bundle(bundle_id: String) -> bool:
	var def := get_bundle_def(bundle_id)
	if def.is_empty() or is_bundle_completed(bundle_id) or not is_bundle_ready(bundle_id):
		toast_requested.emit("这个收集包还没有凑齐")
		return false
	var requires: Dictionary = def.get("requires", {})
	for raw_id in requires.keys():
		consume_item(str(raw_id), int(requires[raw_id]))
	bundles_completed.append(bundle_id)
	var coins_reward := int(def.get("coins", 0))
	if coins_reward > 0:
		add_coins(coins_reward)
	var reward_item := str(def.get("item", ""))
	var reward_amount := int(def.get("amount", 0))
	if not reward_item.is_empty() and reward_amount > 0:
		add_item(reward_item, reward_amount)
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


func give_gift(npc_id: String, npc_label: String = "") -> Dictionary:
	var display := npc_label if not npc_label.is_empty() else get_npc_name(npc_id)
	if not can_gift_npc(npc_id):
		toast_requested.emit("%s今天已经收过礼物了，明天再来吧" % display)
		return {"ok": false, "reason": "already_gifted"}
	var pick := _pick_gift_item(npc_id)
	if pick.is_empty():
		toast_requested.emit("背包里没有适合送人的礼物（野花、水果、料理、矿石都可以）")
		return {"ok": false, "reason": "no_gift"}
	var item_id := str(pick["id"])
	var loved := bool(pick["loved"])
	consume_item(item_id, 1)
	var points := 80 if loved else 45
	var birthday := is_npc_birthday(npc_id)
	if birthday:
		points *= 3
	npc_gifts_today[npc_id] = true
	add_npc_friendship(npc_id, points)
	advance_quests("gift", 1)
	var item_name := str(ITEM_NAMES.get(item_id, item_id))
	var taste_txt := "最爱的" if loved else "喜欢的"
	var birthday_txt := " · 生日加成×3！" if birthday else ""
	toast_requested.emit("把%s%s送给%s：友情 +%d%s" % [taste_txt, item_name, display, points, birthday_txt])
	return {
		"ok": true, "item": item_id, "loved": loved, "points": points,
		"birthday": birthday, "hearts": get_npc_hearts(npc_id),
	}


func get_npc_friendship_summary() -> String:
	var parts: Array[String] = []
	for npc_id in ["companion", "farmer", "blacksmith", "florist", "grandma", "painter", "angler", "lumberjack", "goblin", "skeleton", "station_master"]:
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
	AudioManager.play_sfx("ui_click")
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

func pick_random_weather(exclude_current: bool = false) -> String:
	var candidates: Array[String] = []
	var total_weight := 0.0
	for w in WEATHERS:
		if exclude_current and w == current_weather:
			continue
		candidates.append(w)
		var meta: Dictionary = WEATHER_META.get(w, {})
		total_weight += float(meta.get("weight", 0.25))
	if candidates.is_empty():
		return "sunny"
	var roll := _weather_rng.randf() * total_weight
	var acc := 0.0
	for w in candidates:
		var meta: Dictionary = WEATHER_META.get(w, {})
		acc += float(meta.get("weight", 0.25))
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
	tomorrow_weather = pick_random_weather(false)
	state_changed.emit()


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
