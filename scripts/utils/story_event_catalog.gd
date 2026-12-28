class_name StoryEventCatalog
extends RefCounted

# Lightweight declarative catalog for Chapter 1 (S01-S08, 3 priority NPC arcs,
# and 3 supporting neighbor short events = 17 standalone Spring events).
# Keeps stable event IDs, prerequisites, choices, world changes, and player-facing
# tracking copy in one place.

const BENCH_WOOD_COST := 8

const EVENTS := {
	"spring_s01_arrival": {
		"id": "spring_s01_arrival",
		"code": "S01",
		"category": "main",
		"chapter": 1,
		"scope": "personal",
		"title": "临时停靠 · 摆正旧站牌",
		"location": "林间小站",
		"scene_id": "station_path",
		"hint": "和老站长周伯打声招呼，顺手帮他把斜放的旧站牌摆回屋檐下",
		"npc": "station_master",
		"requires": [],
		"facility_key": "station_sign_fixed",
	},
	"spring_s02_three_plots": {
		"id": "spring_s02_three_plots",
		"code": "S02",
		"category": "main",
		"chapter": 1,
		"scope": "personal",
		"title": "留下三格田",
		"location": "橡树小屋庭院",
		"scene_id": "cottage_yard",
		"hint": "在庭院种下并浇水 3 格春季种子；要是种子不够，可向阿禾一次性补领",
		"npc": "companion",
		"requires": ["spring_s01_arrival"],
	},
	"spring_s03_bench": {
		"id": "spring_s03_bench",
		"code": "S03",
		"category": "main",
		"chapter": 1,
		"scope": "public_facility",
		"title": "借来的长凳",
		"location": "林间小站",
		"scene_id": "station_path",
		"hint": "二选一：带 8 份木材请阿木修好凳脚，或找梅婶搬来一张闲置旧凳",
		"npc": "station_master",
		"requires": ["spring_s02_three_plots"],
		"branches": ["wood_repair", "mei_bench"],
		"facility_key": "station_bench_style",
	},
	"spring_s04_first_harvest": {
		"id": "spring_s04_first_harvest",
		"code": "S04",
		"category": "main",
		"chapter": 1,
		"scope": "personal",
		"title": "第一份收成",
		"location": "橡树小屋庭院",
		"scene_id": "cottage_yard",
		"hint": "收获任意一株作物，决定留 1 份蔬菜共餐，其余放进出货箱",
		"npc": "farmer",
		"requires": ["spring_s03_bench"],
	},
	"spring_s05_duty_roster": {
		"id": "spring_s05_duty_roster",
		"code": "S05",
		"category": "main",
		"chapter": 1,
		"scope": "personal",
		"title": "一张轮值表",
		"location": "林间小站",
		"scene_id": "station_path",
		"hint": "和周伯、伙伴、阿禾商量分工，你只需认领一项（供菜 / 修整 / 备鲜）",
		"npc": "station_master",
		"requires": ["spring_s04_first_harvest"],
		"branches": ["veggies", "timber", "river_fresh"],
	},
	"spring_s06_eaves_meal": {
		"id": "spring_s06_eaves_meal",
		"code": "S06",
		"category": "main",
		"chapter": 1,
		"scope": "public_facility",
		"title": "屋檐下开饭",
		"location": "林间小站",
		"scene_id": "station_path",
		"hint": "随时回到林间小站屋檐下，选择「今天开饭」或「另约一天」",
		"npc": "grandma",
		"requires": ["spring_s05_duty_roster"],
		"facility_key": "communal_table_stage",
	},
	"spring_s07_festival_seat": {
		"id": "spring_s07_festival_seat",
		"code": "S07",
		"category": "main",
		"chapter": 1,
		"scope": "public_facility",
		"title": "花祭的空位",
		"location": "林间小站",
		"scene_id": "station_path",
		"hint": "春 13 日花祭或随时找周伯补办，为一位不常来的邻居留一个座位",
		"npc": "station_master",
		"requires": ["spring_s06_eaves_meal"],
		"branches": ["painter", "lumberjack", "skeleton"],
		"facility_key": "festival_seat_guest",
	},
	"spring_s08_table_future": {
		"id": "spring_s08_table_future",
		"code": "S08",
		"category": "main",
		"chapter": 1,
		"scope": "public_facility",
		"title": "下周还开吗",
		"location": "林间小站",
		"scene_id": "station_path",
		"hint": "与周伯商量固定公共长桌的常设用途（茶角 / 种子交换格），修缮礼堂门廊",
		"npc": "station_master",
		"requires": ["spring_s07_festival_seat"],
		"branches": ["tea_corner", "seed_swap"],
		"facility_key": "communal_table_fixture",
	},
	"arc_zhoubo_2_lostfound": {
		"id": "arc_zhoubo_2_lostfound",
		"code": "周伯·二",
		"category": "arc",
		"chapter": 1,
		"scope": "personal",
		"title": "失物招领的归处",
		"location": "林间小站",
		"scene_id": "station_path",
		"hint": "帮周伯把两件旧失物整理好，决定无人认领的旧物放展格还是留值班桌",
		"npc": "station_master",
		"requires": ["spring_s05_duty_roster"],
		"branches": ["display_shelf", "keep_desk"],
		"facility_key": "station_lostfound_display",
	},
	"arc_zhoubo_3_dayoff": {
		"id": "arc_zhoubo_3_dayoff",
		"code": "周伯·三",
		"category": "arc",
		"chapter": 1,
		"scope": "public_facility",
		"title": "把钥匙交出去",
		"location": "林间小站",
		"scene_id": "station_path",
		"hint": "和周伯确认轮值表，让他第一次放心去溪流花谷喝茶歇脚",
		"npc": "station_master",
		"requires": ["arc_zhoubo_2_lostfound", "spring_s06_eaves_meal"],
		"facility_key": "zhoubo_dayoff_active",
	},
	"arc_companion_2_notes": {
		"id": "arc_companion_2_notes",
		"code": "伙伴·二",
		"category": "arc",
		"chapter": 1,
		"scope": "personal",
		"title": "植物观察记录",
		"location": "橡树小屋庭院",
		"scene_id": "cottage_yard",
		"hint": "帮伙伴准备短期园艺课程的观察页（花谷笔记 / 庭院样本 / 速写图页任选）",
		"npc": "companion",
		"requires": ["spring_s04_first_harvest"],
		"branches": ["valley_notes", "farm_sample", "painter_sketch"],
	},
	"arc_companion_3_course": {
		"id": "arc_companion_3_course",
		"code": "伙伴·三",
		"category": "arc",
		"chapter": 1,
		"scope": "personal",
		"title": "自己的那一页",
		"location": "橡树小屋庭院",
		"scene_id": "cottage_yard",
		"hint": "听伙伴说出外出短期学习的打算，给出你的回应（友情与恋爱各自完整）",
		"npc": "companion",
		"requires": ["arc_companion_2_notes", "spring_s06_eaves_meal"],
		"branches": ["support", "miss_you", "keep_writing"],
		"facility_key": "companion_study_notes_on_table",
	},
	"arc_ahe_2_trial_order": {
		"id": "arc_ahe_2_trial_order",
		"code": "阿禾·二",
		"category": "arc",
		"chapter": 1,
		"scope": "personal",
		"title": "三筐蔬菜的小试单",
		"location": "橡树小屋庭院",
		"scene_id": "cottage_yard",
		"hint": "和阿禾分工试单（交一份蔬菜 / 改菜单 / 请梅婶搭把手均可）",
		"npc": "farmer",
		"requires": ["spring_s04_first_harvest"],
		"branches": ["deliver_crop", "swap_recipe", "ask_neighbor"],
	},
	"arc_ahe_3_shared_sign": {
		"id": "arc_ahe_3_shared_sign",
		"code": "阿禾·三",
		"category": "arc",
		"chapter": 1,
		"scope": "personal",
		"title": "写着两个名字的木牌",
		"location": "橡树小屋庭院",
		"scene_id": "cottage_yard",
		"hint": "回访阿禾，聊聊约定好的有限互助与集市双名牌",
		"npc": "farmer",
		"requires": ["arc_ahe_2_trial_order", "spring_s06_eaves_meal"],
		"facility_key": "ahe_dual_sign",
	},
	"short_mei_letter": {
		"id": "short_mei_letter",
		"code": "梅婶",
		"category": "short",
		"chapter": 1,
		"scope": "public_facility",
		"title": "没有催促的家常信",
		"location": "橡树小屋庭院",
		"scene_id": "cottage_yard",
		"hint": "帮梅婶整理寄给远方孙子的家常信，为长桌多添一把可借用的椅子",
		"npc": "grandma",
		"requires": ["spring_s03_bench"],
		"facility_key": "mei_guest_chair",
	},
	"short_amu_timber": {
		"id": "short_amu_timber",
		"code": "阿木",
		"category": "short",
		"chapter": 1,
		"scope": "public_facility",
		"title": "留一段旧木纹",
		"location": "微风松林",
		"scene_id": "whispering_woods",
		"hint": "帮阿木比较两段木料，决定站台长凳保留旧木纹还是换新板",
		"npc": "lumberjack",
		"requires": ["spring_s03_bench"],
		"branches": ["keep_old_grain", "fresh_plank"],
		"facility_key": "amu_timber_seam",
	},
	"short_shenmo_album": {
		"id": "short_shenmo_album",
		"code": "沈墨",
		"category": "short",
		"chapter": 1,
		"scope": "public_facility",
		"title": "保留修改痕迹的画册",
		"location": "溪流花谷",
		"scene_id": "stream_valley",
		"hint": "和沈墨聊旧照片的三种说法，把共同画册挂进小站礼堂",
		"npc": "painter",
		"requires": ["spring_s05_duty_roster"],
		"facility_key": "hall_shared_album",
	},
	# Chapter 2 — Summer ("雨停以前")
	"summer_c2_01_storm_choice": {
		"id": "summer_c2_01_storm_choice",
		"code": "夏·一",
		"category": "main",
		"chapter": 2,
		"scope": "public_facility",
		"title": "暴雨前先顾哪一头",
		"location": "林间小站",
		"scene_id": "station_path",
		"hint": "与周伯商量先修排水沟还是先修旧屋檐（暴雨不会毁坏作物与机器）",
		"npc": "station_master",
		"requires": ["spring_s08_table_future"],
		"branches": ["drainage_first", "eaves_first"],
		"facility_key": "summer_first_repair",
	},
	"summer_c2_02_second_repair": {
		"id": "summer_c2_02_second_repair",
		"code": "夏·二",
		"category": "main",
		"chapter": 2,
		"scope": "public_facility",
		"title": "补上另一处屋檐与水沟",
		"location": "橡树小屋庭院",
		"scene_id": "cottage_yard",
		"hint": "找阿禾或周伯收尾另一处修缮，铺通雨天短路木板",
		"npc": "farmer",
		"requires": ["summer_c2_01_storm_choice"],
		"facility_key": "summer_both_repaired",
	},
	"summer_c2_03_lantern_wish": {
		"id": "summer_c2_03_lantern_wish",
		"code": "夏·三",
		"category": "main",
		"chapter": 2,
		"scope": "public_facility",
		"title": "河灯照见今天想做的事",
		"location": "镜湖浅滩",
		"scene_id": "mirror_lake",
		"hint": "夏 11 日灯会或随时找杏儿/周伯补办，帮一位邻居布置河灯",
		"npc": "florist",
		"requires": ["summer_c2_02_second_repair"],
		"branches": ["zhoubo", "ahe", "liushu"],
		"facility_key": "summer_lantern_guest",
	},
	"summer_c2_04_after_rain": {
		"id": "summer_c2_04_after_rain",
		"code": "夏·四",
		"category": "main",
		"chapter": 2,
		"scope": "public_facility",
		"title": "雨停以后",
		"location": "林间小站",
		"scene_id": "station_path",
		"hint": "回到林间小站看看通畅的雨天短路，收束第二章并迎来秋季试单",
		"npc": "station_master",
		"requires": ["summer_c2_03_lantern_wish"],
		"facility_key": "chapter2_summer_completed",
	},
	# Summer supporting short events
	"short_xinger_flower_bed": {
		"id": "short_xinger_flower_bed",
		"code": "杏儿",
		"category": "short",
		"chapter": 2,
		"scope": "public_facility",
		"title": "花摊旁的小格试种区",
		"location": "溪流花谷",
		"scene_id": "stream_valley",
		"hint": "帮杏儿挑一种颜色不稳定的新花试种在花摊角落",
		"npc": "florist",
		"requires": ["spring_s08_table_future"],
		"branches": ["blue_bell", "sunset_daisy"],
		"facility_key": "florist_trial_bed",
	},
	"short_liushu_fish_board": {
		"id": "short_liushu_fish_board",
		"code": "柳叔",
		"category": "short",
		"chapter": 2,
		"scope": "public_facility",
		"title": "河边鱼情牌与放流点",
		"location": "溪流花谷",
		"scene_id": "stream_valley",
		"hint": "陪柳叔记下三处水纹，选定一处河边放流观察点",
		"npc": "angler",
		"requires": ["summer_c2_01_storm_choice"],
		"branches": ["upper_bend", "lake_reed"],
		"facility_key": "river_fish_board",
	},
	"short_gulu_mushroom_stall": {
		"id": "short_gulu_mushroom_stall",
		"code": "咕噜",
		"category": "short",
		"chapter": 2,
		"scope": "public_facility",
		"title": "咕噜的低矮蘑菇摊",
		"location": "微风松林",
		"scene_id": "whispering_woods",
		"hint": "帮容易算错账的咕噜挑个安心的小摊位置",
		"npc": "goblin",
		"requires": ["spring_s08_table_future"],
		"branches": ["quiet_edge", "market_corner"],
		"facility_key": "gulu_mushroom_stall",
	},
	# Chapter 3 — Autumn ("把名字写在箱子上")
	"autumn_c3_01_trial_terms": {
		"id": "autumn_c3_01_trial_terms",
		"code": "秋·一",
		"category": "main",
		"chapter": 3,
		"scope": "public_facility",
		"title": "小批量试单的约定",
		"location": "晴空微缩小镇",
		"scene_id": "tiny_city",
		"hint": "与杂货店长小城敲定山谷小试单的品类与宽限条款",
		"npc": "city_grocer",
		"requires": ["summer_c2_04_after_rain"],
		"branches": ["fresh_veg", "artisan_jar", "mixed_crate"],
		"facility_key": "autumn_trial_contract",
	},
	"autumn_c3_02_flexible_delivery": {
		"id": "autumn_c3_02_flexible_delivery",
		"code": "秋·二",
		"category": "main",
		"chapter": 3,
		"scope": "public_facility",
		"title": "装不满也能商量",
		"location": "橡树小屋庭院",
		"scene_id": "cottage_yard",
		"hint": "找阿禾选择履约方式：减量、加工品补足或顺延一班",
		"npc": "farmer",
		"requires": ["autumn_c3_01_trial_terms"],
		"branches": ["reduce_order", "artisan_substitute", "defer_shipment"],
		"facility_key": "autumn_delivery_mode",
	},
	"autumn_c3_03_harvest_names": {
		"id": "autumn_c3_03_harvest_names",
		"code": "秋·三",
		"category": "main",
		"chapter": 3,
		"scope": "public_facility",
		"title": "写着名字的丰收摊",
		"location": "风车集市",
		"scene_id": "windmill_market",
		"hint": "秋 16 日丰收祭或随时找周伯补办，介绍三件写着生产者名字的物产",
		"npc": "station_master",
		"requires": ["autumn_c3_02_flexible_delivery"],
		"branches": ["farm_and_artisan", "forage_and_fish", "coop_bundle"],
		"facility_key": "autumn_harvest_showcase",
	},
	"autumn_c3_04_crate_names_done": {
		"id": "autumn_c3_04_crate_names_done",
		"code": "秋·四",
		"category": "main",
		"chapter": 3,
		"scope": "public_facility",
		"title": "把名字写在箱子上",
		"location": "晴空微缩小镇",
		"scene_id": "tiny_city",
		"hint": "与小城确认季节轮换小订单，收束第三章并开启冬季班车筹备",
		"npc": "city_grocer",
		"requires": ["autumn_c3_03_harvest_names"],
		"facility_key": "chapter3_autumn_completed",
	},
	# Autumn supporting short events
	"short_aduan_copper_hammer": {
		"id": "short_aduan_copper_hammer",
		"code": "阿锻",
		"category": "short",
		"chapter": 3,
		"scope": "public_facility",
		"title": "师父的旧铜锤",
		"location": "风车集市",
		"scene_id": "windmill_market",
		"hint": "陪铁匠阿锻完成一次旧铜锤短试验，把它摆上工作台",
		"npc": "blacksmith",
		"requires": ["summer_c2_04_after_rain"],
		"branches": ["keep_old_handle", "rebalance_head"],
		"facility_key": "aduan_repaired_hammer",
	},
	"short_xiaocheng_producer_shelf": {
		"id": "short_xiaocheng_producer_shelf",
		"code": "小城",
		"category": "short",
		"chapter": 3,
		"scope": "public_facility",
		"title": "写着姓名的货架签",
		"location": "晴空微缩小镇",
		"scene_id": "tiny_city",
		"hint": "帮小城把山谷生产者姓名写进杂货铺货架签",
		"npc": "city_grocer",
		"requires": ["autumn_c3_01_trial_terms"],
		"facility_key": "grocer_producer_shelf",
	},
	"short_asu_pickup_cubbies": {
		"id": "short_asu_pickup_cubbies",
		"code": "阿速",
		"category": "short",
		"chapter": 3,
		"scope": "public_facility",
		"title": "没人签收的那排代收格",
		"location": "晴空微缩小镇",
		"scene_id": "tiny_city",
		"hint": "和快递员阿速挑一处代收格位置，让他午后也能歇口气",
		"npc": "city_courier",
		"requires": ["autumn_c3_01_trial_terms"],
		"branches": ["station_eaves", "market_board"],
		"facility_key": "station_pickup_cubbies",
	},
	# Chapter 4 — Winter ("这一站有人接")
	"winter_c4_01_shuttle_prep": {
		"id": "winter_c4_01_shuttle_prep",
		"code": "冬·一",
		"category": "main",
		"chapter": 4,
		"scope": "public_facility",
		"title": "试行班车发车前",
		"location": "林间小站",
		"scene_id": "station_path",
		"hint": "和周伯一起看看阿锻检查的零件、梅婶备的路餐和邻里轮值安排",
		"npc": "station_master",
		"requires": ["autumn_c3_04_crate_names_done"],
		"branches": ["check_parts_aduan", "pack_lunch_mei", "help_roster_neighbors"],
		"facility_key": "winter_shuttle_prep",
	},
	"winter_c4_02_shift_trust": {
		"id": "winter_c4_02_shift_trust",
		"code": "冬·二",
		"category": "main",
		"chapter": 4,
		"scope": "public_facility",
		"title": "把值班牌翻到休息面",
		"location": "林间小站",
		"scene_id": "station_path",
		"hint": "找梅婶或周伯完成轮值交接，让他放心交出站台钥匙去坐一趟车",
		"npc": "grandma",
		"requires": ["winter_c4_01_shuttle_prep"],
		"facility_key": "zhoubo_duty_sign_rest",
	},
	"winter_c4_03_starlight_sendoff": {
		"id": "winter_c4_03_starlight_sendoff",
		"code": "冬·三",
		"category": "main",
		"chapter": 4,
		"scope": "public_facility",
		"title": "星光夜的小小送行",
		"location": "星光山丘",
		"scene_id": "starlight_hill",
		"hint": "冬 8 日星光夜或随时找周伯补办，为试行班车送上一份暖意",
		"npc": "station_master",
		"requires": ["winter_c4_02_shift_trust"],
		"branches": ["warm_cocoa_toast", "station_bell_ring", "lantern_keepsake"],
		"facility_key": "winter_starlight_sendoff",
	},
	"winter_c4_04_trial_train_finale": {
		"id": "winter_c4_04_trial_train_finale",
		"code": "冬·四",
		"category": "main",
		"chapter": 4,
		"scope": "public_facility",
		"title": "这一站有人接",
		"location": "林间小站",
		"scene_id": "station_path",
		"hint": "送周伯第一次以乘客身份登车，选择随行或留站迎接下一位来客",
		"npc": "station_master",
		"requires": ["winter_c4_03_starlight_sendoff"],
		"branches": ["ride_along", "stay_greet_next"],
		"facility_key": "chapter4_winter_completed",
	},
	# Winter supporting short events (completing all 11 valley neighbors)
	"short_kaka_safety_signs": {
		"id": "short_kaka_safety_signs",
		"code": "咔咔",
		"category": "short",
		"chapter": 4,
		"scope": "public_facility",
		"title": "矿口的两块安全路牌",
		"location": "微风松林",
		"scene_id": "whispering_woods",
		"hint": "帮认真纠结字体的咔咔画好矿口路牌，让它也能偶尔来参加共餐",
		"npc": "skeleton",
		"requires": ["autumn_c3_04_crate_names_done"],
		"branches": ["neat_font", "big_arrow"],
		"facility_key": "mine_safety_signs",
	},
	"short_baituan_beginner_slope": {
		"id": "short_baituan_beginner_slope",
		"code": "白团",
		"category": "short",
		"chapter": 4,
		"scope": "public_facility",
		"title": "慢行雪道与暖汤屋",
		"location": "云顶滑雪场",
		"scene_id": "tiny_ski",
		"hint": "帮雪山教练白团布置新手也能安心来的慢行雪道与暖汤休息点",
		"npc": "yeti",
		"requires": ["autumn_c3_04_crate_names_done"],
		"branches": ["warm_soup_hut", "gentle_flags"],
		"facility_key": "ski_beginner_slope",
	},
}

const ORDERED_PILOT_IDS: Array[String] = [
	"spring_s01_arrival",
	"spring_s02_three_plots",
	"spring_s03_bench",
	"spring_s04_first_harvest",
	"spring_s05_duty_roster",
	"spring_s06_eaves_meal",
]

const ORDERED_MAIN_SPRING_IDS: Array[String] = [
	"spring_s01_arrival",
	"spring_s02_three_plots",
	"spring_s03_bench",
	"spring_s04_first_harvest",
	"spring_s05_duty_roster",
	"spring_s06_eaves_meal",
	"spring_s07_festival_seat",
	"spring_s08_table_future",
]

const ORDERED_MAIN_SUMMER_IDS: Array[String] = [
	"summer_c2_01_storm_choice",
	"summer_c2_02_second_repair",
	"summer_c2_03_lantern_wish",
	"summer_c2_04_after_rain",
]

const ORDERED_MAIN_AUTUMN_IDS: Array[String] = [
	"autumn_c3_01_trial_terms",
	"autumn_c3_02_flexible_delivery",
	"autumn_c3_03_harvest_names",
	"autumn_c3_04_crate_names_done",
]

const ORDERED_MAIN_WINTER_IDS: Array[String] = [
	"winter_c4_01_shuttle_prep",
	"winter_c4_02_shift_trust",
	"winter_c4_03_starlight_sendoff",
	"winter_c4_04_trial_train_finale",
]

const ORDERED_MAIN_ALL_IDS: Array[String] = [
	"spring_s01_arrival",
	"spring_s02_three_plots",
	"spring_s03_bench",
	"spring_s04_first_harvest",
	"spring_s05_duty_roster",
	"spring_s06_eaves_meal",
	"spring_s07_festival_seat",
	"spring_s08_table_future",
	"summer_c2_01_storm_choice",
	"summer_c2_02_second_repair",
	"summer_c2_03_lantern_wish",
	"summer_c2_04_after_rain",
	"autumn_c3_01_trial_terms",
	"autumn_c3_02_flexible_delivery",
	"autumn_c3_03_harvest_names",
	"autumn_c3_04_crate_names_done",
	"winter_c4_01_shuttle_prep",
	"winter_c4_02_shift_trust",
	"winter_c4_03_starlight_sendoff",
	"winter_c4_04_trial_train_finale",
]

const PRIORITY_ARC_IDS: Array[String] = [
	"arc_zhoubo_2_lostfound",
	"arc_zhoubo_3_dayoff",
	"arc_companion_2_notes",
	"arc_companion_3_course",
	"arc_ahe_2_trial_order",
	"arc_ahe_3_shared_sign",
]

const SHORT_EVENT_IDS: Array[String] = [
	"short_mei_letter",
	"short_amu_timber",
	"short_shenmo_album",
	"short_xinger_flower_bed",
	"short_liushu_fish_board",
	"short_gulu_mushroom_stall",
	"short_aduan_copper_hammer",
	"short_xiaocheng_producer_shelf",
	"short_asu_pickup_cubbies",
	"short_kaka_safety_signs",
	"short_baituan_beginner_slope",
]


static func get_events_by_chapter(chapter: int) -> Array[String]:
	var out: Array[String] = []
	for eid in EVENTS.keys():
		if int((EVENTS[eid] as Dictionary).get("chapter", 1)) == chapter:
			out.append(str(eid))
	return out


static func get_event(event_id: String) -> Dictionary:
	return (EVENTS.get(event_id, {}) as Dictionary).duplicate(true)


static func is_season_reached(chapter: int, gs: Node) -> bool:
	if chapter <= 1 or int(gs.current_year) >= 2:
		return true
	var season := str(gs.current_season)
	match chapter:
		2:
			return season in ["summer", "autumn", "winter"]
		3:
			return season in ["autumn", "winter"]
		4:
			return season == "winter"
		_:
			return true


static func _count_villagers_at_hearts(gs: Node, min_hearts: int) -> int:
	var cnt := 0
	for nid in ["station_master", "grandma", "farmer", "companion", "florist", "painter", "blacksmith", "angler", "lumberjack"]:
		if gs.get_npc_hearts(nid) >= min_hearts:
			cnt += 1
	return cnt


static func evaluate_event_gate(event_id: String, gs: Node) -> Dictionary:
	var ev: Dictionary = EVENTS.get(event_id, {})
	if ev.is_empty():
		return {"ok": false, "summary": "", "missing": [] as Array[String]}
	var ch := int(ev.get("chapter", 1))
	var missing: Array[String] = []
	var summary := ""
	if not is_season_reached(ch, gs):
		var s_names := {2: "夏季", 3: "秋季", 4: "冬季"}
		var need_s := str(s_names.get(ch, "下个季节"))
		missing.append("等待进入%s（或第 2 年起开放补办）" % need_s)
		return {"ok": false, "summary": "待进入%s解锁" % need_s, "missing": missing}
	var cur_yr := int(gs.current_year)
	var cur_s := str(gs.current_season)
	var cur_d := int(gs.current_day)
	match event_id:
		"spring_s02_three_plots":
			var w := int(gs.count_watered_spring_plots())
			summary = "浇水春田 %d/3" % mini(w, 3)
			if w < 3:
				missing.append(summary)
		"spring_s03_bench":
			var wood := int(gs.get_item_count("wood"))
			var style := str(gs.public_facilities.get("station_bench_style", ""))
			summary = "木材 %d/8 或拜访梅婶借凳" % mini(wood, 8)
			if style.is_empty() and wood < 8 and str(gs.get_story_event_state("spring_s03_bench").get("step", "")) != "ask_mei":
				missing.append(summary)
		"spring_s04_first_harvest":
			var has_crop := not str(gs.find_first_unreserved_in_category("crop")).is_empty()
			var h := int(gs.total_harvests)
			summary = "收获作物 %d/1" % mini(h, 1)
			if h < 1 and not has_crop:
				missing.append("亲手收获并留 1 份作物")
		"spring_s06_eaves_meal":
			var role := str(gs.get_story_event_state("spring_s05_duty_roster").get("choice", "veggies"))
			if role == "timber":
				var wc := int(gs.get_item_count("wood"))
				summary = "木材 %d/4" % mini(wc, 4)
				if wc < 4:
					missing.append("带 4 份木材整理桌面")
			elif role == "river_fresh":
				var has_f := not str(gs.find_first_unreserved_in_category("fish")).is_empty()
				summary = "鲜鱼 %d/1" % (1 if has_f else 0)
				if not has_f:
					missing.append("带 1 条鲜鱼或河畔渔获")
			else:
				var has_c := not str(gs.find_first_unreserved_in_category("crop")).is_empty()
				summary = "当季蔬菜 %d/1" % (1 if has_c else 0)
				if not has_c:
					missing.append("带 1 份当季作物")
		"spring_s07_festival_seat":
			var fest_ok := (cur_yr >= 2 or cur_s != "spring" or cur_d >= 13)
			summary = "春 13 日花祭起可办（当前 %d 日）" % cur_d if not fest_ok else "可参与花祭留座"
			if not fest_ok:
				missing.append(summary)
		"spring_s08_table_future":
			var ship := int(gs.total_shipped_gold)
			var ok_s8 := (ship >= 120 or int(gs.total_cooked_dishes) >= 1 or int(gs.total_crafted_items) >= 1 or (gs.bundles_completed as Array).size() >= 1)
			summary = "出货 %d/120G 或完成 1 次料理/手作" % mini(ship, 120)
			if not ok_s8:
				missing.append(summary)
		"summer_c2_01_storm_choice":
			var rk := int(gs.get_item_count("rock"))
			var wd := int(gs.get_item_count("wood"))
			summary = "石块 %d/6 或木材 %d/8" % [mini(rk, 6), mini(wd, 8)]
			if rk < 6 and wd < 8:
				missing.append(summary)
		"summer_c2_02_second_repair":
			var first := str(gs.public_facilities.get("summer_first_repair", "drainage_first"))
			var need_ok := (int(gs.get_item_count("wood")) >= 6 if first == "drainage_first" else int(gs.get_item_count("rock")) >= 6) or int(gs.get_item_count("copper_bar")) >= 1
			summary = "补修材料 %s 或铜锭×1" % ("木材×6" if first == "drainage_first" else "石块×6")
			if not need_ok:
				missing.append(summary)
		"summer_c2_03_lantern_wish":
			var fest_ok2 := (cur_yr >= 2 or cur_s != "summer" or cur_d >= 11)
			var mat_ok := int(gs.get_item_count("wildflower")) >= 1 or int(gs.get_item_count("wood")) >= 2
			summary = "夏 11 日灯会起 · 野花×1 或木材×2"
			if not fest_ok2:
				missing.append("等待夏 11 日灯会（当前 %d 日）" % cur_d)
			if not mat_ok:
				missing.append("准备野花×1 或木材×2 扎河灯")
		"summer_c2_04_after_rain":
			var ok_c2 := (int(gs.total_harvests) >= 4 or int(gs.total_fish_caught) >= 2 or int(gs.total_crafted_items) >= 2 or int(gs.total_cooked_dishes) >= 2)
			summary = "收获 %d/4 · 钓鱼 %d/2 · 手作/料理 %d/2" % [mini(int(gs.total_harvests), 4), mini(int(gs.total_fish_caught), 2), mini(int(gs.total_crafted_items) + int(gs.total_cooked_dishes), 2)]
			if not ok_c2:
				missing.append(summary)
		"autumn_c3_01_trial_terms":
			var sg := int(gs.total_shipped_gold)
			summary = "累计出货 %d/300G" % mini(sg, 300)
			if sg < 300:
				missing.append(summary)
		"autumn_c3_02_flexible_delivery":
			var ok_c32 := (not str(gs.find_first_unreserved_in_category("crop")).is_empty() or not str(gs.find_first_unreserved_in_category("artisan")).is_empty() or not str(gs.find_first_unreserved_in_category("cooked")).is_empty())
			summary = "准备 1 份作物或加工/料理"
			if not ok_c32:
				missing.append(summary)
		"autumn_c3_03_harvest_names":
			var fest_ok3 := (cur_yr >= 2 or cur_s != "autumn" or cur_d >= 16)
			summary = "秋 16 日丰收祭起可办" if not fest_ok3 else "丰收祭署名展台已备好"
			if not fest_ok3:
				missing.append(summary)
		"autumn_c3_04_crate_names_done":
			var ok_c34 := (int(gs.standing_orders_completed) >= 1 or int(gs.total_shipped_gold) >= 500 or int(gs.total_harvests) >= 8)
			summary = "持续订单 %d/1 或出货 %d/500G" % [mini(int(gs.standing_orders_completed), 1), mini(int(gs.total_shipped_gold), 500)]
			if not ok_c34:
				missing.append(summary)
		"winter_c4_01_shuttle_prep":
			var ok_c41 := (int(gs.get_item_count("copper_bar")) >= 1 or int(gs.get_item_count("iron_bar")) >= 1 or not str(gs.find_first_unreserved_in_category("cooked")).is_empty() or int(gs.duty_shifts_completed) >= 1)
			summary = "铜/铁锭×1、料理×1 或轮值×1"
			if not ok_c41:
				missing.append(summary)
		"winter_c4_02_shift_trust":
			var ok_c42 := (int(gs.duty_shifts_completed) >= 1 or bool(gs.public_facilities.get("zhoubo_dayoff_active", false)) or _count_villagers_at_hearts(gs, 2) >= 2)
			summary = "轮值 %d/1 或 2 位村民 ≥2 心" % mini(int(gs.duty_shifts_completed), 1)
			if not ok_c42:
				missing.append(summary)
		"winter_c4_03_starlight_sendoff":
			var fest_ok4 := (cur_yr >= 2 or cur_d >= 8)
			var warm_ok := (not str(gs.find_first_unreserved_in_category("warm_drink")).is_empty() or int(gs.get_item_count("honey_pastry")) >= 1)
			summary = "冬 8 日星光夜起 · 热饮/热汤/茶点×1"
			if not fest_ok4:
				missing.append("等待冬 8 日星光夜（当前 %d 日）" % cur_d)
			if not warm_ok:
				missing.append("准备热茶/热汤/茶点/矿晶×1")
		"winter_c4_04_trial_train_finale":
			var c43_done := bool(gs.is_story_event_completed("winter_c4_03_starlight_sendoff"))
			summary = "完成冬 8 日星光夜送行"
			if not c43_done:
				missing.append("先完成冬 8 日星光夜送行")
	return {"ok": missing.is_empty(), "summary": summary, "missing": missing}


static func is_unlocked(event_id: String, gs: Node) -> bool:
	var ev: Dictionary = EVENTS.get(event_id, {})
	if ev.is_empty():
		return false
	if not is_season_reached(int(ev.get("chapter", 1)), gs):
		return false
	for req in (ev.get("requires", []) as Array):
		if not gs.is_story_event_completed(str(req)):
			return false
	return true


static func get_pending_event_for_npc(npc_id: String, gs: Node) -> String:
	# Priority: current main beat -> priority character arcs -> supporting short events.
	for eid in ORDERED_MAIN_ALL_IDS:
		var ev: Dictionary = EVENTS.get(eid, {})
		if not is_unlocked(eid, gs) or gs.is_story_event_completed(eid):
			continue
		if str(ev.get("npc", "")) == npc_id:
			return eid
		# S03 bench can also be advanced at Grandma (mei_bench) or Lumberjack (wood_repair).
		if eid == "spring_s03_bench" and npc_id in ["grandma", "lumberjack"]:
			return eid
		# Chapter 2 second repair, lantern wish & Chapter 4 shift trust allow Zhou Bo fallback.
		if eid in ["summer_c2_02_second_repair", "summer_c2_03_lantern_wish", "winter_c4_02_shift_trust"] and npc_id == "station_master":
			return eid
	for eid in PRIORITY_ARC_IDS:
		var ev: Dictionary = EVENTS.get(eid, {})
		if str(ev.get("npc", "")) == npc_id and is_unlocked(eid, gs) and not gs.is_story_event_completed(eid):
			return eid
	for eid in SHORT_EVENT_IDS:
		var ev: Dictionary = EVENTS.get(eid, {})
		if str(ev.get("npc", "")) == npc_id and is_unlocked(eid, gs) and not gs.is_story_event_completed(eid):
			return eid
	return ""


static func get_active_primary_goal(gs: Node) -> Dictionary:
	for eid in ORDERED_MAIN_ALL_IDS:
		if not gs.is_story_event_completed(eid):
			var ev: Dictionary = EVENTS[eid]
			var gate := evaluate_event_gate(eid, gs)
			return {
				"id": eid,
				"code": str(ev.get("code", "")),
				"title": str(ev.get("title", "")),
				"location": str(ev.get("location", "")),
				"hint": str(ev.get("hint", "")),
				"progress_text": str(gate.get("summary", "")),
			}
	var act_info: Dictionary = gs.get_story_act_info()
	return {
		"id": "main_act_%d" % int(act_info.get("act_num", 1)),
		"code": "主线",
		"title": str(act_info.get("act_title", "山谷日常")),
		"location": "林间小站",
		"hint": str(act_info.get("objective", "")),
	}


static func get_optional_goals(gs: Node) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for eid in PRIORITY_ARC_IDS:
		if out.size() >= 2:
			return out
		if is_unlocked(eid, gs) and not gs.is_story_event_completed(eid):
			var ev: Dictionary = EVENTS[eid]
			out.append({
				"id": eid,
				"title": "%s · %s" % [str(ev.get("code", "人物")), str(ev.get("title", ""))],
				"hint": str(ev.get("hint", "")),
			})
	for eid in SHORT_EVENT_IDS:
		if out.size() >= 2:
			return out
		if is_unlocked(eid, gs) and not gs.is_story_event_completed(eid):
			var ev: Dictionary = EVENTS[eid]
			out.append({
				"id": eid,
				"title": "%s · %s" % [str(ev.get("code", "邻里")), str(ev.get("title", ""))],
				"hint": str(ev.get("hint", "")),
			})
	var unread: int = gs.get_unread_mail_count() if gs.has_method("get_unread_mail_count") else 0
	if unread > 0 and out.size() < 2:
		out.append({
			"id": "opt_mail",
			"title": "拆阅门前信箱",
			"hint": "有 %d 封未读来信" % unread,
		})
	var act_q: Array = gs.active_quests if "active_quests" in gs else []
	if act_q.size() > 0 and out.size() < 2:
		var q0: Dictionary = act_q[0]
		out.append({
			"id": "opt_quest",
			"title": str(q0.get("title", "集市委托")),
			"hint": "进度 %d/%d" % [int(q0.get("progress", 0)), int(q0.get("target", 1))],
		})
	elif out.size() < 2:
		out.append({
			"id": "opt_explore",
			"title": "去周边散步",
			"hint": "溪流花谷可垂钓，微风松林可采集木材",
		})
	return out.slice(0, 2)


static func get_tomorrow_preview(gs: Node) -> String:
	var next_day: int = int(gs.current_day)
	var days_left: int = int(gs.DAYS_PER_SEASON) - next_day
	var season_warn := ""
	if days_left >= 0 and days_left <= 2:
		season_warn = " ｜ 换季提醒：距离换季还剩 %d 天（户外未熟作物将枯萎，已成熟作物享有 3 天收尾期）" % (days_left + 1)
	var f_day: int = gs.get_festival_day(str(gs.current_season))
	if f_day > 0 and next_day == f_day:
		var f_info: Dictionary = gs.get_festival_info(str(gs.current_season))
		return "明天期待：今日正是「%s」庆典，记得前往指定会场！%s" % [str(f_info.get("name", "季节庆典")), season_warn]
	if f_day > 0 and next_day == f_day - 1:
		var f_info2: Dictionary = gs.get_festival_info(str(gs.current_season))
		return "明日期待：明天将迎来「%s」，今晚记得早些休息！%s" % [str(f_info2.get("name", "季节庆典")), season_warn]
	var table_stage := int(gs.public_facilities.get("communal_table_stage", 0))
	if gs.is_story_event_completed("spring_s04_first_harvest") and table_stage >= 1 and not gs.is_story_event_completed("spring_s06_eaves_meal"):
		return "明日期待：梅婶已在林间小站屋檐下摆好备餐用品，随时可以约大家开饭。%s" % season_warn
	if gs.is_story_event_completed("spring_s02_three_plots") and not gs.is_story_event_completed("spring_s03_bench"):
		return "明日期待：周伯还在屋檐下惦记那张缺腿长凳，去林间小站帮他想想办法吧。%s" % season_warn
	if gs.is_story_event_completed("summer_c2_01_storm_choice") and not gs.is_story_event_completed("summer_c2_02_second_repair"):
		return "明日期待：邻居已经搭起了临时方案，抽空去把另一处屋檐或水沟补修好吧。%s" % season_warn
	if gs.is_story_event_completed("autumn_c3_01_trial_terms") and not gs.is_story_event_completed("autumn_c3_02_flexible_delivery"):
		return "明日期待：小城在等咱们的小批量试单回信，去和阿禾商量怎么搭配吧。%s" % season_warn
	if gs.is_story_event_completed("winter_c4_02_shift_trust") and not gs.is_story_event_completed("winter_c4_04_trial_train_finale"):
		return "明日期待：周伯的值班牌已经翻到休息面，试行班车就要到站啦！%s" % season_warn
	var watered_cnt := 0
	for k in gs.farm_plots.keys():
		var p: Variant = gs.farm_plots[k]
		if typeof(p) == TYPE_DICTIONARY and not str((p as Dictionary).get("crop", "")).is_empty() and int((p as Dictionary).get("stage", 0)) < 4:
			watered_cnt += 1
	if watered_cnt > 0:
		return "明日期待：庭院里有 %d 株作物正在成长，记得清晨去照料与看看门前信箱。%s" % [watered_cnt, season_warn]
	var goal := get_active_primary_goal(gs)
	return "明日期待：%s —— %s%s" % [str(goal.get("title", "")), str(goal.get("location", "山谷")), season_warn]


static func get_year_journal_summary(gs: Node) -> Dictionary:
	var pf: Dictionary = gs.public_facilities if "public_facilities" in gs else {}
	var done_cnt := 0
	for eid in EVENTS.keys():
		if gs.is_story_event_completed(str(eid)):
			done_cnt += 1
	var chapters := 0
	if gs.is_story_event_completed("spring_s08_table_future"):
		chapters += 1
	if gs.is_story_event_completed("summer_c2_04_after_rain"):
		chapters += 1
	if gs.is_story_event_completed("autumn_c3_04_crate_names_done"):
		chapters += 1
	var finale_done: bool = gs.is_story_event_completed("winter_c4_04_trial_train_finale") or bool(pf.get("chapter4_winter_completed", false))
	if finale_done:
		chapters += 1
	var highlights: Array[String] = []
	var bench := str(pf.get("station_bench_style", ""))
	if bench == "wood_repair":
		highlights.append("长凳：阿木修好的新木接缝")
	elif bench == "mei_bench":
		highlights.append("长凳：梅婶借来的旧布坐垫")
	var fix := str(pf.get("communal_table_fixture", ""))
	if fix == "tea_corner":
		highlights.append("长桌常设：公共茶角")
	elif fix == "seed_swap":
		highlights.append("长桌常设：种子交换格")
	var s_first := str(pf.get("summer_first_repair", ""))
	if s_first == "drainage_first":
		highlights.append("夏雨：先疏通排水沟，后补修屋檐")
	elif s_first == "eaves_first":
		highlights.append("夏雨：先修补旧屋檐，后疏通水沟")
	var deliv := str(pf.get("autumn_delivery_mode", ""))
	if deliv == "reduce_order":
		highlights.append("秋试单：协商减量稳品质")
	elif deliv == "artisan_substitute":
		highlights.append("秋试单：以加工品补足")
	elif deliv == "defer_shipment":
		highlights.append("秋试单：宽限顺延一班")
	if bool(pf.get("zhoubo_duty_sign_rest", false)):
		highlights.append("值班牌：第一次翻到了休息面")
	var w_choice := str(gs.get_story_event_state("winter_c4_04_trial_train_finale").get("choice", ""))
	if w_choice == "ride_along":
		highlights.append("试行班车：陪周伯随行体验一程")
	elif w_choice == "stay_greet_next":
		highlights.append("试行班车：留在站台迎接下一位到站的人")
	var summary_line := "本年度合影已收入《四季手账》 · 经历 %d/%d 件山谷小事（未完成的支线依然可以慢慢继续）" % [done_cnt, EVENTS.size()]
	if not finale_done:
		summary_line = "已完成 %d/4 章 · 经历 %d/%d 件山谷小事" % [chapters, done_cnt, EVENTS.size()]
	return {
		"completed_chapters": chapters,
		"events_done": done_cnt,
		"events_total": EVENTS.size(),
		"finale_done": finale_done,
		"highlights": highlights,
		"summary_line": summary_line,
	}
