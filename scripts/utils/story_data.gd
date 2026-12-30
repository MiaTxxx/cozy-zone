class_name StoryData
extends RefCounted

# Story node structure:
# {
#   "pages": [
#     {"speaker": "narrator" | "companion" | "player" | "station_master" | "painter" | "florist" | "grandma",
#      "portrait": "companion" | "player" | "station_master" | "painter" | "florist" | "grandma" | "",
#      "text": "..."}
#   ],
#   "set_flags": {"flag_name": true},
#   "affection_delta": 0,
#   "give_item": {"id": "...", "amount": 1},
#   "choices": [
#     {
#       "text": "...",
#       "consume_item": {"id": "wildflower", "amount": 1},
#       "give_item": {"id": "floral_tea", "amount": 1},
#       "affection_delta": 2,
#       "set_flags": {"met_companion": true},
#       "next_id": "..."
#     }
#   ]
# }

static func get_story(story_id: String) -> Dictionary:
	match story_id:
		# =====================================================================
		# 开场与林间小站伙伴初遇
		# =====================================================================
		"intro_arrival":
			return {
				"pages": [
					{
						"speaker": "narrator",
						"portrait": "",
						"text": "春季临时接驳车缓缓驶离，青草与樱瓣的香气漫过旧站台。你摸了摸口袋里外公留下的《橡木信封》与 100 金币启动积蓄，踏上了「{game_title} · 微风山谷」的第一页。"
					},
					{
						"speaker": "player",
						"portrait": "player",
						"text": "这里的风真温柔……我是{player_name}。行囊里装好了基础农具和春播种子，门前信箱也等着我去拆信。前面站台旁好像有人在等我？"
					}
				],
				"set_flags": {"intro_seen": true},
				"choices": []
			}

		"companion_station_first":
			return {
				"pages": [
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "啊，你好！你就是刚下车的{player_name}吧？我是住在这片山谷的{companion_name}。"
					},
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "欢迎来到「{game_title}」的世界！村长跟我说今天会有新朋友过来，我特意到林间小站来迎你。这一路坐车累不累？"
					}
				],
				"choices": [
					{
						"text": "看到这么美的田园风景，一点都不累！",
						"affection_delta": 2,
						"set_flags": {"met_companion": true},
						"next_id": "companion_station_reply_warm"
					},
					{
						"text": "有点小风尘，不过能遇见你真好。",
						"affection_delta": 1,
						"set_flags": {"met_companion": true},
						"next_id": "companion_station_reply_gentle"
					}
				]
			}

		"companion_station_reply_warm":
			return {
				"pages": [
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "哈哈，我就知道你会喜欢这里！站台东边穿海军蓝帽子的老爷爷是老站长周伯，他最爱给新邻居讲山谷的故事了。"
					},
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "往东穿过溪流花谷，就是我常打理的橡树小屋庭院。路上如果遇见山野花或者村民们，不妨多聊聊，我在庭院樱树下等你哦！"
					}
				],
				"choices": []
			}

		"companion_station_reply_gentle":
			return {
				"pages": [
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "能这么说我也很开心呢。站台旁边的老站长周伯人特别和气，去溪流花谷的路上还能遇到花匠杏儿和画师沈墨。"
					},
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "我先回橡树小屋庭院收拾茶桌，等会儿在庭院再聊！"
					}
				],
				"choices": []
			}

		"companion_station_repeat":
			return {
				"pages": [
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "往东走就能去「溪流花谷」了，再往东就是「橡树小屋庭院」。我在那边等你哦，{player_name}！"
					}
				],
				"choices": []
			}

		# =====================================================================
		# 伙伴庭院多阶段互动与四季茶话会
		# =====================================================================
		"companion_yard_greet":
			return _build_companion_yard_greet()

		"story_act1_hall_awakening":
			return {
				"pages": [
					{
						"speaker": "narrator",
						"portrait": "",
						"text": "铜钥匙轻轻转动，林间旧礼堂尘封的木门缓缓开启。几缕柔和的星光从屋梁缝隙落下，汇聚成一只跳跃的小光灵——那是山谷守护者「星谷灵」！"
					},
					{
						"speaker": "station_master",
						"portrait": "station_master",
						"text": "天哪……外公当年在《四季手账》里画过的传说竟然是真的！只要把六枚「四季心石」重新点亮，荒废的礼堂、温室、矿车和老站台蒸汽列车都会重新苏醒！"
					},
					{
						"speaker": "narrator",
						"portrait": "",
						"text": "【主线第一幕开启】前往「林间小站」旧礼堂贡献春耕、深矿、镜湖、林间、手作、星辉收集包，守护微风山谷吧！"
					}
				],
				"set_flags": {"act1_hall_unlocked": true, "act1_awakening_seen": true},
				"choices": []
			}

		# =====================================================================
		# M1 首小时试点主线：S01–S06《给明天留一个座位》
		# =====================================================================
		"spring_s01_arrival":
			return {
				"pages": [
					{"speaker": "station_master", "portrait": "station_master", "text": "临时接驳车刚走，风一吹旧站牌又歪啦……来，帮周伯扶一把。"},
					{"speaker": "narrator", "portrait": "", "text": "你和周伯把橡木站牌重新插稳在屋檐下。上面写着「微风山谷 · 林间小站」。"},
					{"speaker": "station_master", "portrait": "station_master", "text": "谢啦！往东穿过溪流花谷就是你外公留下的橡树小屋庭院。先安顿下来，明后天随时回站台坐坐。"},
				],
				"advance_story_event": {"id": "spring_s01_arrival", "step": "done", "choice": "fixed_sign", "completed": true, "delivered": true},
				"set_public_facility": {"key": "station_sign_fixed", "value": true},
				"choices": []
			}

		"spring_s02_three_plots":
			return _build_spring_s02_three_plots()

		"spring_s03_bench_start":
			return _build_spring_s03_bench_start()

		"spring_s03_bench_ask_mei":
			return {
				"pages": [
					{"speaker": "station_master", "portrait": "station_master", "text": "梅婶人最热心啦！她在橡树小屋庭院那边照看果木和烤炉，去问问她有没有闲置旧凳，顺便打声招呼吧。"},
				],
				"choices": []
			}

		"spring_s03_bench_mei_deliver":
			return {
				"pages": [
					{"speaker": "grandma", "portrait": "grandma", "text": "周伯托你来问旧凳呀？门口那张平时没人坐，梅婶给你塞个碎花布垫子，你替我搬回站台去吧！"},
				],
				"choices": [
					{"text": "接过旧凳与布垫，送回林间小站", "spring_bench_action": "mei_bench", "next_id": "spring_s03_bench_mei"},
					{"text": "等会儿再来取", "next_id": ""},
				]
			}

		"spring_s03_bench_wood":
			return {
				"pages": [
					{"speaker": "lumberjack", "portrait": "lumberjack", "text": "老木头纹路还好着呢，留着原凳面，我给你补一道榫卯新木接缝！"},
					{"speaker": "station_master", "portrait": "station_master", "text": "嘿，稳当多啦！下午闲着我就过来这儿歇会儿。"},
				],
				"choices": []
			}

		"spring_s03_bench_mei":
			return {
				"pages": [
					{"speaker": "grandma", "portrait": "grandma", "text": "门口那张旧凳平时没人坐，铺个碎花布垫子，软和又暖和！"},
					{"speaker": "station_master", "portrait": "station_master", "text": "坐着真舒服……明天等接驳车的人也有地方歇脚喽。"},
				],
				"choices": []
			}

		"spring_s03_bench_maintain":
			return {
				"pages": [
					{"speaker": "station_master", "portrait": "station_master", "text": "这张长凳早有热心邻居修稳啦！你要是愿意帮周伯擦擦凳面、记一笔轮值，这份心意我也记在手账里。"},
				],
				"advance_story_event": {"id": "spring_s03_bench", "step": "done", "choice": "maintained", "completed": true, "delivered": true},
				"choices": []
			}

		"spring_s04_first_harvest":
			return _build_spring_s04_first_harvest()

		"spring_s04_first_harvest_done":
			return {
				"pages": [
					{"speaker": "grandma", "portrait": "grandma", "text": "水灵灵的新鲜菜收到啦！我这就把菜单写下来，屋檐下已经支起备餐的小筐咯！"},
				],
				"choices": []
			}

		"spring_s05_duty_roster":
			return {
				"pages": [
					{"speaker": "farmer", "portrait": "farmer", "text": "三只空筐排好啦，最小的那只归你。装不满也告诉我，我能改菜单。"},
					{"speaker": "station_master", "portrait": "station_master", "text": "大伙儿各自认领一小件，屋檐下这顿饭就不累人了。你想负责哪一项？"},
				],
				"choices": [
					{"text": "我负责留一份当季蔬菜供餐", "advance_story_event": {"id": "spring_s05_duty_roster", "step": "done", "choice": "veggies", "completed": true}, "next_id": ""},
					{"text": "我负责带点木材整理桌面", "advance_story_event": {"id": "spring_s05_duty_roster", "step": "done", "choice": "timber", "completed": true}, "next_id": ""},
					{"text": "我去溪流边看一眼能不能添条鲜鱼", "advance_story_event": {"id": "spring_s05_duty_roster", "step": "done", "choice": "river_fresh", "completed": true}, "next_id": ""},
				]
			}

		"spring_s06_eaves_meal":
			return _build_spring_s06_eaves_meal()

		"spring_s06_eaves_meal_done":
			return {
				"pages": [
					{"speaker": "narrator", "portrait": "", "text": "几张矮凳拼起一张不太齐整的长桌。碗筷轻响，春风吹过屋檐——没人催着赶路，大家都留下来多坐了一会儿。"},
					{"speaker": "station_master", "portrait": "station_master", "text": "好久没这么热闹了。这张桌子就留在屋檐下吧——春季花祭那天，我们再多留一个空位。"},
				],
				"set_flags": {"first_communal_meal_done": true},
				"play_cutscene": "spring_eaves_meal",
				"choices": []
			}

		"spring_s07_festival_seat":
			return _build_spring_s07_festival_seat()

		"spring_s07_festival_seat_done":
			return {
				"pages": [
					{"speaker": "narrator", "portrait": "", "text": "长桌最靠外侧那张空凳被细心地擦干净，摆上了一只冒着热气的粗陶杯。春风拂过彩旗，客人们比预想中多坐了半个下午。"},
					{"speaker": "station_master", "portrait": "station_master", "text": "呵呵，你看，留一张空位并不费事，可愿意坐下来的人却会记好久呢。等忙完这一阵，咱们再商量这张桌子往后怎么用。"},
				],
				"give_item": {"id": "floral_tea", "amount": 1},
				"set_flags": {"spring_festival_seat_done": true},
				"choices": []
			}

		"spring_s08_table_future":
			return _gated_story_or_pending("spring_s08_table_future", "station_master", {
				"pages": [
					{"speaker": "station_master", "portrait": "station_master", "text": "花祭热闹过一阵子，大家反而问我最多的是同一个问题：「这屋檐下的长桌，下周还开吗？」"},
					{"speaker": "grandma", "portrait": "grandma", "text": "旧礼堂门廊的木檐也顺手补稳啦。往后每周咱们都留个固定饭点，你来替这张长桌挑个常设角落吧——以后想换也随时能换。"},
				],
				"choices": [
					{"text": "设为「公共茶角」（温热茶壶，过路都能歇脚）", "advance_story_event": {"id": "spring_s08_table_future", "step": "done", "choice": "tea_corner", "completed": true, "delivered": true}, "set_public_facility": {"key": "communal_table_fixture", "value": "tea_corner"}, "next_id": "spring_s08_table_future_done"},
					{"text": "设为「种子交换格」（分享余种，新手也能试种）", "advance_story_event": {"id": "spring_s08_table_future", "step": "done", "choice": "seed_swap", "completed": true, "delivered": true}, "set_public_facility": {"key": "communal_table_fixture", "value": "seed_swap"}, "next_id": "spring_s08_table_future_done"},
				]
			})

		"spring_s08_table_future_done":
			return {
				"pages": [
					{"speaker": "narrator", "portrait": "", "text": "新擦亮的木牌挂在屋檐边。旧礼堂的门廊终于不再显得空荡荡，每周的饭点与那张长桌，一起成了山谷里真正留得住人的地方。"},
					{"speaker": "station_master", "portrait": "station_master", "text": "第一章《给明天留一个座位》就先记在你的手账里吧。接下来夏天到了，雨水多起来，咱们再一起收拾屋檐和水沟！"},
				],
				"set_public_facility": {"key": "hall_porch_repaired", "value": true},
				"set_flags": {"chapter1_spring_completed": true, "weekly_meal_schedule": true},
				"add_npc_friendship": {"npc_id": "station_master", "points": 50},
				"add_coins": 60,
				"choices": []
			}

		"spring_s08_switch_fixture":
			return {
				"pages": [
					{"speaker": "station_master", "portrait": "station_master", "text": "想把长桌旁的常设角落换一换？随时都行，大家方便最要紧。"},
				],
				"choices": [
					{"text": "换成「公共茶角」", "set_public_facility": {"key": "communal_table_fixture", "value": "tea_corner"}, "next_id": ""},
					{"text": "换成「种子交换格」", "set_public_facility": {"key": "communal_table_fixture", "value": "seed_swap"}, "next_id": ""},
					{"text": "先维持现在的样子", "next_id": ""},
				]
			}

		"arc_zhoubo_2_lostfound":
			return {
				"pages": [
					{"speaker": "station_master", "portrait": "station_master", "text": "我收拾值班柜时翻出两件旧东西：阿木落下的铜尺，还有沈墨夹在旧时刻表里的半张速写。"},
					{"speaker": "station_master", "portrait": "station_master", "text": "我记得每一个失主住哪儿、爱喝什么茶……可翻到柜底那只没人认领的旧怀表壳，却发现自己好些年没离开过这站台半步了。"},
					{"speaker": "station_master", "portrait": "station_master", "text": "你说，这只无人认领的小旧物，摆在哪里更合适？"},
				],
				"choices": [
					{"text": "放到候车亭公共展格，让等车的人也看看", "advance_story_event": {"id": "arc_zhoubo_2_lostfound", "step": "done", "choice": "display_shelf", "completed": true, "delivered": true}, "set_public_facility": {"key": "station_lostfound_display", "value": "display_shelf"}, "next_id": "arc_zhoubo_2_done"},
					{"text": "留在值班桌上，陪着每天的值班本", "advance_story_event": {"id": "arc_zhoubo_2_lostfound", "step": "done", "choice": "keep_desk", "completed": true, "delivered": true}, "set_public_facility": {"key": "station_lostfound_display", "value": "keep_desk"}, "next_id": "arc_zhoubo_2_done"},
				]
			}

		"arc_zhoubo_2_done":
			return {
				"pages": [
					{"speaker": "station_master", "portrait": "station_master", "text": "成，就按你说的办。铜尺和速写我托阿速顺道捎回去，总算腾出了一格空地方。"},
				],
				"add_npc_friendship": {"npc_id": "station_master", "points": 45},
				"choices": []
			}

		"arc_zhoubo_3_dayoff":
			return {
				"pages": [
					{"speaker": "station_master", "portrait": "station_master", "text": "这张轮值表呀，我昨晚戴着老花镜看了三遍——下午一点到四点，阿禾和梅婶会帮忙顺手盯一眼候车亭。"},
					{"speaker": "station_master", "portrait": "station_master", "text": "这么多年了，我总以为钥匙一旦离手，车站就会冷清下去……结果你们比我还仔细。"},
				],
				"choices": [
					{"text": "「钥匙交给我们一下午，您安心去花谷喝茶吧」", "advance_story_event": {"id": "arc_zhoubo_3_dayoff", "step": "done", "choice": "tea_afternoon", "completed": true, "delivered": true}, "set_public_facility": {"key": "zhoubo_dayoff_active", "value": true}, "next_id": "arc_zhoubo_3_done"},
				]
			}

		"arc_zhoubo_3_done":
			return {
				"pages": [
					{"speaker": "station_master", "portrait": "station_master", "text": "哈哈，好！那就这么定了！从今天起，晴天午后一点到四点，我在溪流花谷木桥边喝茶歇脚，你路过记得来打声招呼！"},
				],
				"give_item": {"id": "honey_pastry", "amount": 1},
				"add_npc_friendship": {"npc_id": "station_master", "points": 60},
				"choices": []
			}

		"arc_companion_2_notes":
			return {
				"pages": [
					{"speaker": "companion", "portrait": "companion", "text": "我从手账底下翻出一张压平的短期园艺课程申请表。想顺便整理一份植物观察页寄过去，就是一个人怕记不全。"},
					{"speaker": "companion", "portrait": "companion", "text": "不用特意去采什么稀有东西，你觉得我们手头哪一份材料最合适？"},
				],
				"choices": [
					{"text": "记录溪流花谷的野花笔记", "advance_story_event": {"id": "arc_companion_2_notes", "step": "done", "choice": "valley_notes", "completed": true, "delivered": true}, "next_id": "arc_companion_2_done"},
					{"text": "夹入庭院新作物的生长样本", "advance_story_event": {"id": "arc_companion_2_notes", "step": "done", "choice": "farm_sample", "completed": true, "delivered": true}, "next_id": "arc_companion_2_done"},
					{"text": "请沈墨顺手添一张水彩图页", "advance_story_event": {"id": "arc_companion_2_notes", "step": "done", "choice": "painter_sketch", "completed": true, "delivered": true}, "next_id": "arc_companion_2_done"},
				]
			}

		"arc_companion_2_done":
			return {
				"pages": [
					{"speaker": "companion", "portrait": "companion", "text": "太好啦！我把这些压进手账夹层里，等长桌下次聚餐的时候，我想正式跟大家说说外出学习的打算。"},
				],
				"add_npc_friendship": {"npc_id": "companion", "points": 45},
				"choices": []
			}

		"arc_companion_3_course":
			return {
				"pages": [
					{"speaker": "companion", "portrait": "companion", "text": "开课那天，我可能得坐接驳车出去几天，没法天天在院子里帮你看花啦。"},
					{"speaker": "companion", "portrait": "companion", "text": "我以前总怕自己一出门，就没人照顾这些琐事……可现在看着你把日子安排得这么稳当，我突然也想把自己的那一页往下写一写。"},
				],
				"choices": [
					{"text": "「你的那页也该往下写了，放心去学吧」", "advance_story_event": {"id": "arc_companion_3_course", "step": "done", "choice": "support", "completed": true, "delivered": true}, "set_public_facility": {"key": "companion_study_notes_on_table", "value": true}, "next_id": "arc_companion_3_done"},
					{"text": "「我会想你的，回来记得给我讲讲」", "advance_story_event": {"id": "arc_companion_3_course", "step": "done", "choice": "miss_you", "completed": true, "delivered": true}, "set_public_facility": {"key": "companion_study_notes_on_table", "value": true}, "next_id": "arc_companion_3_done"},
					{"text": "「我们约好通信吧，我给你写院子里的近况」", "advance_story_event": {"id": "arc_companion_3_course", "step": "done", "choice": "keep_writing", "completed": true, "delivered": true}, "set_public_facility": {"key": "companion_study_notes_on_table", "value": true}, "next_id": "arc_companion_3_done"},
				]
			}

		"arc_companion_3_done":
			return _build_arc_companion_3_done()

		"arc_ahe_2_trial_order":
			return {
				"pages": [
					{"speaker": "farmer", "portrait": "farmer", "text": "阿禾把三只空筐排好，最小的那只推到你面前：「小城那头想试试咱们山谷的三筐蔬菜小试单。这筐归你，装不满也告诉我，我能改菜单。」"},
					{"speaker": "player", "portrait": "player", "text": "那你那两筐装不满呢？"},
					{"speaker": "farmer", "portrait": "farmer", "text": "……我也告诉你。这次不比谁干得快，咱们挑最稳妥的办法就行。"},
				],
				"choices": [
					{"text": "交付 1 份新鲜作物拼进试单", "requires_any_crop": true, "consume_any_from": "crop", "advance_story_event": {"id": "arc_ahe_2_trial_order", "step": "done", "choice": "deliver_crop", "completed": true, "delivered": true}, "next_id": "arc_ahe_2_done"},
					{"text": "一起调整菜单，换成当季更好凑的搭配", "advance_story_event": {"id": "arc_ahe_2_trial_order", "step": "done", "choice": "swap_recipe", "completed": true, "delivered": true}, "next_id": "arc_ahe_2_done"},
					{"text": "请梅婶搭把手，加一份家常配菜凑齐", "advance_story_event": {"id": "arc_ahe_2_trial_order", "step": "done", "choice": "ask_neighbor", "completed": true, "delivered": true}, "next_id": "arc_ahe_2_done"},
				]
			}

		"arc_ahe_2_done":
			return {
				"pages": [
					{"speaker": "farmer", "portrait": "farmer", "text": "呼……原来不用一个人硬扛完整份单子，肩膀能轻松这么多！这批试单我这就送去风车集市，过阵子回来跟你分享好消息。"},
				],
				"add_npc_friendship": {"npc_id": "farmer", "points": 45},
				"choices": []
			}

		"arc_ahe_3_shared_sign":
			return {
				"pages": [
					{"speaker": "farmer", "portrait": "farmer", "text": "试单客人夸咱们山谷的菜新鲜又实在！我在集市新钉了一块木名牌——写着两个人的名字。"},
					{"speaker": "farmer", "portrait": "farmer", "text": "以后咱们偶尔也能做这种约定好的有限互助：各自守好自己的地，忙不过来就提前打声招呼。要是联机请好友来帮忙，也可以按比例分成呢！"},
				],
				"advance_story_event": {"id": "arc_ahe_3_shared_sign", "step": "done", "choice": "dual_sign", "completed": true, "delivered": true},
				"set_public_facility": {"key": "ahe_dual_sign", "value": true},
				"set_flags": {"ahe_mutual_help_unlocked": true},
				"add_npc_friendship": {"npc_id": "farmer", "points": 60},
				"give_item": {"id": "carrot_seed", "amount": 2},
				"choices": []
			}

		"short_mei_letter":
			return {
				"pages": [
					{"speaker": "grandma", "portrait": "grandma", "text": "我给远方的孙子写了一封家常信，涂掉了三句催他回家的啰嗦话——就留一句「天凉记得多喝热汤」。"},
					{"speaker": "grandma", "portrait": "grandma", "text": "正好托阿速捎出去。长桌那边我也多备了一把椅子，以后谁路过饿了，都能借来坐一下。"},
				],
				"advance_story_event": {"id": "short_mei_letter", "step": "done", "choice": "sent_letter", "completed": true, "delivered": true},
				"set_public_facility": {"key": "mei_guest_chair", "value": true},
				"add_npc_friendship": {"npc_id": "grandma", "points": 40},
				"choices": []
			}

		"short_amu_timber":
			return {
				"pages": [
					{"speaker": "lumberjack", "portrait": "lumberjack", "text": "站台那张长凳我又检查了一遍，这两段木料都能用——一段留着老树纹，一段是刚刨平的新松木。你觉得留哪段更有味道？"},
				],
				"choices": [
					{"text": "保留旧木纹，补好接缝就好", "advance_story_event": {"id": "short_amu_timber", "step": "done", "choice": "keep_old_grain", "completed": true, "delivered": true}, "set_public_facility": {"key": "amu_timber_seam", "value": true}, "next_id": "short_amu_timber_done"},
					{"text": "换上光滑的新松木板", "advance_story_event": {"id": "short_amu_timber", "step": "done", "choice": "fresh_plank", "completed": true, "delivered": true}, "set_public_facility": {"key": "amu_timber_seam", "value": true}, "next_id": "short_amu_timber_done"},
				]
			}

		"short_amu_timber_done":
			return {
				"pages": [
					{"speaker": "lumberjack", "portrait": "lumberjack", "text": "痛快！木头和日子一样，新旧接在一块儿才结实。回头我给接缝上层桐油，能再陪咱们好多年！"},
				],
				"add_npc_friendship": {"npc_id": "lumberjack", "points": 40},
				"choices": []
			}

		"short_shenmo_album":
			return {
				"pages": [
					{"speaker": "painter", "portrait": "painter", "text": "同一张老站台照片，周伯记得钟响，阿禾记得暴雨，梅婶记得谁爱坐在靠柱子的位置。"},
					{"speaker": "painter", "portrait": "painter", "text": "以前我总想把修改痕迹全擦掉……现在我想把这些不同的说法和铅笔草线一块儿留下来，装成共同画册挂进小站礼堂。"},
				],
				"advance_story_event": {"id": "short_shenmo_album", "step": "done", "choice": "shared_album", "completed": true, "delivered": true},
				"set_public_facility": {"key": "hall_shared_album", "value": true},
				"add_npc_friendship": {"npc_id": "painter", "points": 40},
				"choices": []
			}

		# Chapter 2 — Summer ("雨停以前")
		"summer_c2_01_storm_choice":
			return _gated_story_or_pending("summer_c2_01_storm_choice", "station_master", {
				"pages": [
					{"speaker": "station_master", "portrait": "station_master", "text": "入夏的第一场大雨要来了！别担心，庄稼和加工设备都护得稳稳的，不会被暴雨冲毁。"},
					{"speaker": "farmer", "portrait": "farmer", "text": "只是人手有限——排水沟淤住了，旧屋檐也在滴水。柳叔说水流还会惊到河里的鱼群。今天咱们先收拾哪一头？另一头邻居会先搭个临时方案。"},
				],
				"choices": [
					{"text": "先疏通排水沟（交石块×6，屋檐先搭临时雨棚）", "consume_item": {"id": "rock", "amount": 6}, "advance_story_event": {"id": "summer_c2_01_storm_choice", "step": "done", "choice": "drainage_first", "completed": true, "delivered": true}, "set_public_facilities": {"summer_first_repair": "drainage_first", "summer_temp_measure": "temp_awning"}, "next_id": "summer_c2_01_drainage_done"},
					{"text": "先修补旧屋檐（交木材×8，水沟先铺木板路）", "consume_item": {"id": "wood", "amount": 8}, "advance_story_event": {"id": "summer_c2_01_storm_choice", "step": "done", "choice": "eaves_first", "completed": true, "delivered": true}, "set_public_facilities": {"summer_first_repair": "eaves_first", "summer_temp_measure": "plank_walkway"}, "next_id": "summer_c2_01_eaves_done"},
				]
			})

		"summer_c2_01_drainage_done":
			return {
				"pages": [
					{"speaker": "narrator", "portrait": "", "text": "石渠清出了一条畅通的水路，阿禾长舒一口气。候车亭另一边，周伯已经撑起了蓝灰色的临时雨棚。"},
					{"speaker": "station_master", "portrait": "station_master", "text": "稳当！先保住水路和农田，回头咱们再把旧屋檐也修彻底。"},
				],
				"add_npc_friendship": {"npc_id": "farmer", "points": 45},
				"choices": []
			}

		"summer_c2_01_eaves_done":
			return {
				"pages": [
					{"speaker": "narrator", "portrait": "", "text": "松动的旧瓦重新排齐，屋檐下终于不再滴水。另一侧的水沟上，阿木帮忙架起了临时木板路。"},
					{"speaker": "station_master", "portrait": "station_master", "text": "等车的人不会再淋湿啦！回头咱们再把水沟也疏通彻底。"},
				],
				"add_npc_friendship": {"npc_id": "station_master", "points": 45},
				"choices": []
			}

		"summer_c2_02_second_repair":
			return _build_summer_c2_02_second_repair()

		"summer_c2_02_done":
			return {
				"pages": [
					{"speaker": "narrator", "portrait": "", "text": "临时方案顺利收起，屋檐和水沟都补修完成。一条结实的雨天短路木板从站台一直通往花谷方向。"},
					{"speaker": "angler", "portrait": "angler", "text": "水流顺畅多了，河面上的鱼群也安稳下来！谢谢你们没顾此失彼。"},
				],
				"add_npc_friendship": {"npc_id": "station_master", "points": 40},
				"choices": []
			}

		"summer_c2_03_lantern_wish":
			return _gated_story_or_pending("summer_c2_03_lantern_wish", "florist", {
				"pages": [
					{"speaker": "florist", "portrait": "florist", "text": "夏夜灯会的水面真亮呀！一盏小小的河灯，刚好能照见一个人今天心里最想做的事。"},
					{"speaker": "florist", "portrait": "florist", "text": "你想帮哪位邻居一起把这盏灯放到湖面上？"},
				],
				"choices": [
					{"text": "帮周伯放灯（愿老站台常有人安心落座）", "advance_story_event": {"id": "summer_c2_03_lantern_wish", "step": "done", "choice": "zhoubo", "completed": true, "delivered": true}, "set_public_facility": {"key": "summer_lantern_guest", "value": "zhoubo"}, "add_npc_friendship": {"npc_id": "station_master", "points": 35}, "next_id": "summer_c2_03_done"},
					{"text": "帮阿禾放灯（愿小农场有人分担、不再硬扛）", "advance_story_event": {"id": "summer_c2_03_lantern_wish", "step": "done", "choice": "ahe", "completed": true, "delivered": true}, "set_public_facility": {"key": "summer_lantern_guest", "value": "ahe"}, "add_npc_friendship": {"npc_id": "farmer", "points": 35}, "next_id": "summer_c2_03_done"},
					{"text": "帮柳叔放灯（愿溪水清亮、大家慢下来听水声）", "advance_story_event": {"id": "summer_c2_03_lantern_wish", "step": "done", "choice": "liushu", "completed": true, "delivered": true}, "set_public_facility": {"key": "summer_lantern_guest", "value": "liushu"}, "add_npc_friendship": {"npc_id": "angler", "points": 35}, "next_id": "summer_c2_03_done"},
				]
			})

		"summer_c2_03_done":
			return {
				"pages": [
					{"speaker": "narrator", "portrait": "", "text": "暖黄的河灯晃晃悠悠漂向湖心，谁也没急着催散场。每个人心里念叨的小事，都被夏夜的风轻轻接住了。"},
				],
				"give_item": {"id": "seafoam_pudding", "amount": 1},
				"play_cutscene": "summer_lanterns",
				"choices": []
			}

		"summer_c2_04_after_rain":
			return _gated_story_or_pending("summer_c2_04_after_rain", "station_master", {
				"pages": [
					{"speaker": "station_master", "portrait": "station_master", "text": "第二场夏雨过去以后，小站屋檐没漏一滴水，雨天短路也走得干干净净。"},
					{"speaker": "station_master", "portrait": "station_master", "text": "第二章《雨停以前》就先记在手账里吧！听说晴空小镇的小城想谈一笔山谷小批量试单，秋天正合适去聊聊。"},
				],
				"advance_story_event": {"id": "summer_c2_04_after_rain", "step": "done", "choice": "completed", "completed": true, "delivered": true},
				"set_public_facility": {"key": "chapter2_summer_completed", "value": true},
				"set_flags": {"chapter2_summer_completed": true},
				"add_coins": 80,
				"add_npc_friendship": {"npc_id": "station_master", "points": 50},
				"choices": []
			})

		"short_xinger_flower_bed":
			return {
				"pages": [
					{"speaker": "florist", "portrait": "florist", "text": "我想在花摊角落试种一种颜色不太稳定的新花——就是怕开出来不整齐，不好意思摆卖。"},
					{"speaker": "florist", "portrait": "florist", "text": "要是留一小格专门写「试种区」，你觉得先挑哪种？"},
				],
				"choices": [
					{"text": "试试淡蓝色风铃草", "advance_story_event": {"id": "short_xinger_flower_bed", "step": "done", "choice": "blue_bell", "completed": true, "delivered": true}, "set_public_facility": {"key": "florist_trial_bed", "value": "blue_bell"}, "next_id": "short_xinger_flower_bed_done"},
					{"text": "试试落日橙雏菊", "advance_story_event": {"id": "short_xinger_flower_bed", "step": "done", "choice": "sunset_daisy", "completed": true, "delivered": true}, "set_public_facility": {"key": "florist_trial_bed", "value": "sunset_daisy"}, "next_id": "short_xinger_flower_bed_done"},
				]
			}

		"short_xinger_flower_bed_done":
			return {
				"pages": [
					{"speaker": "florist", "portrait": "florist", "text": "哇，就这么办！颜色不整齐也没关系，本来每一朵花都不一样嘛。"},
				],
				"add_npc_friendship": {"npc_id": "florist", "points": 40},
				"choices": []
			}

		"short_liushu_fish_board":
			return {
				"pages": [
					{"speaker": "angler", "portrait": "angler", "text": "这场夏雨以后水流变了不少，我打算在河边竖一块鱼情观察牌，再标个临时放流点。你看哪一处更稳？"},
				],
				"choices": [
					{"text": "上游缓弯处（水浅安静，适合小鱼）", "advance_story_event": {"id": "short_liushu_fish_board", "step": "done", "choice": "upper_bend", "completed": true, "delivered": true}, "set_public_facility": {"key": "river_fish_board", "value": "upper_bend"}, "next_id": "short_liushu_fish_board_done"},
					{"text": "湖口芦苇边（水草丰厚，好认路）", "advance_story_event": {"id": "short_liushu_fish_board", "step": "done", "choice": "lake_reed", "completed": true, "delivered": true}, "set_public_facility": {"key": "river_fish_board", "value": "lake_reed"}, "next_id": "short_liushu_fish_board_done"},
				]
			}

		"short_liushu_fish_board_done":
			return {
				"pages": [
					{"speaker": "angler", "portrait": "angler", "text": "好眼力！老记录留着，新水纹也添上去——这样后来的人钓鱼就有谱喽。"},
				],
				"add_npc_friendship": {"npc_id": "angler", "points": 40},
				"choices": []
			}

		"short_gulu_mushroom_stall":
			return {
				"pages": [
					{"speaker": "goblin", "portrait": "goblin", "text": "咕噜数了三遍蘑菇：一、二、三……咦，刚才多出来那颗是不是被我当成红帽子吃掉了？"},
					{"speaker": "goblin", "portrait": "goblin", "text": "咕噜想摆个矮矮的小摊卖蘑菇，就是怕人多的地方吵吵闹闹。帮咕噜挑个位置好不好？"},
				],
				"choices": [
					{"text": "摆在松林入口安静的树荫边", "advance_story_event": {"id": "short_gulu_mushroom_stall", "step": "done", "choice": "quiet_edge", "completed": true, "delivered": true}, "set_public_facility": {"key": "gulu_mushroom_stall", "value": "quiet_edge"}, "next_id": "short_gulu_mushroom_stall_done"},
					{"text": "摆在集市靠边的小转角，慢慢认识大家", "advance_story_event": {"id": "short_gulu_mushroom_stall", "step": "done", "choice": "market_corner", "completed": true, "delivered": true}, "set_public_facility": {"key": "gulu_mushroom_stall", "value": "market_corner"}, "next_id": "short_gulu_mushroom_stall_done"},
				]
			}

		"short_gulu_mushroom_stall_done":
			return {
				"pages": [
					{"speaker": "goblin", "portrait": "goblin", "text": "咕噜噜！太好啦，牌子写清楚「不还价，算错了会多送一颗」就行！"},
				],
				"add_npc_friendship": {"npc_id": "goblin", "points": 40},
				"choices": []
			}

		# Chapter 3 — Autumn ("把名字写在箱子上")
		"autumn_c3_01_trial_terms":
			return _gated_story_or_pending("autumn_c3_01_trial_terms", "city_grocer", {
				"pages": [
					{"speaker": "city_grocer", "portrait": "city_grocer", "text": "晴空小镇的熟客很喜欢山谷特产，就是每次都要稳定收到一样的货。我不想拿大单子压垮你们，先试一笔小单怎么样？"},
					{"speaker": "city_grocer", "portrait": "city_grocer", "text": "条款先说好：数量不大、允许替代品、也能宽限一班。你想先试哪一类？"},
				],
				"choices": [
					{"text": "当季鲜菜小试单", "advance_story_event": {"id": "autumn_c3_01_trial_terms", "step": "done", "choice": "fresh_veg", "completed": true, "delivered": true}, "set_public_facility": {"key": "autumn_trial_contract", "value": "fresh_veg"}, "next_id": "autumn_c3_01_done"},
					{"text": "果酱与发酵加工小试单", "advance_story_event": {"id": "autumn_c3_01_trial_terms", "step": "done", "choice": "artisan_jar", "completed": true, "delivered": true}, "set_public_facility": {"key": "autumn_trial_contract", "value": "artisan_jar"}, "next_id": "autumn_c3_01_done"},
					{"text": "鲜菜与山货混装箱", "advance_story_event": {"id": "autumn_c3_01_trial_terms", "step": "done", "choice": "mixed_crate", "completed": true, "delivered": true}, "set_public_facility": {"key": "autumn_trial_contract", "value": "mixed_crate"}, "next_id": "autumn_c3_01_done"},
				]
			})

		"autumn_c3_01_done":
			return {
				"pages": [
					{"speaker": "city_grocer", "portrait": "city_grocer", "text": "就这么定了！回去和阿禾商量一下怎么交货，不用为这一张单子把所有活动都停掉。"},
				],
				"add_npc_friendship": {"npc_id": "city_grocer", "points": 45},
				"choices": []
			}

		"autumn_c3_02_flexible_delivery":
			return _build_autumn_c3_02_flexible_delivery()

		"autumn_c3_02_done":
			return {
				"pages": [
					{"speaker": "farmer", "portrait": "farmer", "text": "能商量的订单才做得长久！箱子封面我也留好了空位，准备把生产者名字一起写上去。"},
				],
				"add_npc_friendship": {"npc_id": "farmer", "points": 45},
				"choices": []
			}

		"autumn_c3_03_harvest_names":
			return _gated_story_or_pending("autumn_c3_03_harvest_names", "station_master", {
				"pages": [
					{"speaker": "station_master", "portrait": "station_master", "text": "丰收祭的木箱摆满集市啦！今年咱们不只比谁种得大，还要替三件好物写上真正种它、照顾它的名字。"},
					{"speaker": "station_master", "portrait": "station_master", "text": "你想优先把哪一组放上署名展台？"},
				],
				"choices": [
					{"text": "庭院鲜菜与加工果酱（写上你与阿禾的名字）", "advance_story_event": {"id": "autumn_c3_03_harvest_names", "step": "done", "choice": "farm_and_artisan", "completed": true, "delivered": true}, "set_public_facility": {"key": "autumn_harvest_showcase", "value": "farm_and_artisan"}, "next_id": "autumn_c3_03_done"},
					{"text": "溪谷山货与鲜鱼（写上你与柳叔的名字）", "advance_story_event": {"id": "autumn_c3_03_harvest_names", "step": "done", "choice": "forage_and_fish", "completed": true, "delivered": true}, "set_public_facility": {"key": "autumn_harvest_showcase", "value": "forage_and_fish"}, "next_id": "autumn_c3_03_done"},
					{"text": "邻里协作礼盒（写上参与协助的伙伴们）", "advance_story_event": {"id": "autumn_c3_03_harvest_names", "step": "done", "choice": "coop_bundle", "completed": true, "delivered": true}, "set_public_facility": {"key": "autumn_harvest_showcase", "value": "coop_bundle"}, "next_id": "autumn_c3_03_done"},
				]
			})

		"autumn_c3_03_done":
			return {
				"pages": [
					{"speaker": "narrator", "portrait": "", "text": "每个木箱角上都多了一张工整的手写名牌。过往客人第一次记住了，这些味道来自哪一块土地、哪一双手。"},
				],
				"give_item": {"id": "pumpkin_soup", "amount": 1},
				"add_npc_friendship": {"npc_id": "station_master", "points": 40},
				"play_cutscene": "autumn_harvest",
				"choices": []
			}

		"autumn_c3_04_crate_names_done":
			return _gated_story_or_pending("autumn_c3_04_crate_names_done", "city_grocer", {
				"pages": [
					{"speaker": "city_grocer", "portrait": "city_grocer", "text": "试单反馈好得出奇！往后就按季节轮换这些小订单——既有持续经费，山谷里的人也守得住自己的节奏。"},
					{"speaker": "city_courier", "portrait": "city_courier", "text": "有稳定包裹来往，恢复冬季试行班车终于有充分理由啦！第三章《把名字写在箱子上》，圆满记入你的手账！"},
				],
				"advance_story_event": {"id": "autumn_c3_04_crate_names_done", "step": "done", "choice": "completed", "completed": true, "delivered": true},
				"set_public_facilities": {"chapter3_autumn_completed": true, "seasonal_rotation_orders": true},
				"set_flags": {"chapter3_autumn_completed": true},
				"add_coins": 100,
				"add_npc_friendship": {"npc_id": "city_grocer", "points": 50},
				"choices": []
			})

		"short_aduan_copper_hammer":
			return {
				"pages": [
					{"speaker": "blacksmith", "portrait": "blacksmith", "text": "哼……这把师父留下的旧铜锤，我一直不敢上手修，怕自己敲坏了。今天陪我做个短试验吧？"},
				],
				"choices": [
					{"text": "保留旧木柄，只加固锤头楔子", "advance_story_event": {"id": "short_aduan_copper_hammer", "step": "done", "choice": "keep_old_handle", "completed": true, "delivered": true}, "set_public_facility": {"key": "aduan_repaired_hammer", "value": "keep_old_handle"}, "next_id": "short_aduan_copper_hammer_done"},
					{"text": "重新校平衡，准备以后修班车零件", "advance_story_event": {"id": "short_aduan_copper_hammer", "step": "done", "choice": "rebalance_head", "completed": true, "delivered": true}, "set_public_facility": {"key": "aduan_repaired_hammer", "value": "rebalance_head"}, "next_id": "short_aduan_copper_hammer_done"},
				]
			}

		"short_aduan_copper_hammer_done":
			return {
				"pages": [
					{"speaker": "blacksmith", "portrait": "blacksmith", "text": "……清脆得很！就摆在工作台显眼处。等试行班车确定，检查零件的事交给我。"},
				],
				"add_npc_friendship": {"npc_id": "blacksmith", "points": 45},
				"choices": []
			}

		"short_xiaocheng_producer_shelf":
			return {
				"pages": [
					{"speaker": "city_grocer", "portrait": "city_grocer", "text": "我想在杂货铺货架上改用新木签——不再只写「产地：乡下」，而是老老实实写上山谷各位的名字。"},
					{"speaker": "city_grocer", "portrait": "city_grocer", "text": "多谢你帮忙核对这一排标签，客人们肯定会记住这群认真种东西的人。"},
				],
				"advance_story_event": {"id": "short_xiaocheng_producer_shelf", "step": "done", "choice": "producer_shelf", "completed": true, "delivered": true},
				"set_public_facility": {"key": "grocer_producer_shelf", "value": true},
				"add_npc_friendship": {"npc_id": "city_grocer", "points": 40},
				"choices": []
			}

		"short_asu_pickup_cubbies":
			return {
				"pages": [
					{"speaker": "city_courier", "portrait": "city_courier", "text": "呼——刚才又跑空一单，人不在家包裹没处签收。要是咱们设一排小代收格，我就不用来回急匆匆折腾了！"},
					{"speaker": "city_courier", "portrait": "city_courier", "text": "你觉得设在哪里最顺路？"},
				],
				"choices": [
					{"text": "放在林间小站候车亭屋檐旁", "advance_story_event": {"id": "short_asu_pickup_cubbies", "step": "done", "choice": "station_eaves", "completed": true, "delivered": true}, "set_public_facility": {"key": "station_pickup_cubbies", "value": "station_eaves"}, "next_id": "short_asu_pickup_cubbies_done"},
					{"text": "放在风车集市告示板旁边", "advance_story_event": {"id": "short_asu_pickup_cubbies", "step": "done", "choice": "market_board", "completed": true, "delivered": true}, "set_public_facility": {"key": "station_pickup_cubbies", "value": "market_board"}, "next_id": "short_asu_pickup_cubbies_done"},
				]
			}

		"short_asu_pickup_cubbies_done":
			return {
				"pages": [
					{"speaker": "city_courier", "portrait": "city_courier", "text": "五星好评！这样我每天下午两点到四点还能去小站歇脚喝杯茶，总算不是永远在赶路啦！"},
				],
				"add_npc_friendship": {"npc_id": "city_courier", "points": 45},
				"choices": []
			}

		# Chapter 4 — Winter ("这一站有人接")
		"winter_c4_01_shuttle_prep":
			return _build_winter_c4_01_shuttle_prep()

		"winter_c4_01_done":
			return {
				"pages": [
					{"speaker": "narrator", "portrait": "", "text": "站台上的冬日风铃被擦拭得发亮。每个人都按自己的方式，替即将出发的试行班车准备了一点小东西。"},
				],
				"add_npc_friendship": {"npc_id": "station_master", "points": 45},
				"choices": []
			}

		"winter_c4_02_shift_trust":
			return _build_winter_c4_02_shift_trust()

		"winter_c4_02_done":
			return {
				"pages": [
					{"speaker": "narrator", "portrait": "", "text": "值班牌轻轻转过半圈，第一次朝外亮出了温暖的「休息中」三个字。"},
					{"speaker": "station_master", "portrait": "station_master", "text": "……好。这一站既然有人接，那老头子我也放心当一回乘客！"},
				],
				"add_npc_friendship": {"npc_id": "station_master", "points": 50},
				"choices": []
			}

		"winter_c4_03_starlight_sendoff":
			return _gated_story_or_pending("winter_c4_03_starlight_sendoff", "station_master", {
				"pages": [
					{"speaker": "station_master", "portrait": "station_master", "text": "星光夜的山丘风有点凉，可看到大家围在一块儿替试行班车准备送行，心里头烫得很！"},
					{"speaker": "station_master", "portrait": "station_master", "text": "你想怎么为这趟车送上一份小小的暖意？"},
				],
				"choices": [
					{"text": "端起一杯热可可，敬大家这一年的奔忙", "advance_story_event": {"id": "winter_c4_03_starlight_sendoff", "step": "done", "choice": "warm_cocoa_toast", "completed": true, "delivered": true}, "set_public_facility": {"key": "winter_starlight_sendoff", "value": "warm_cocoa_toast"}, "next_id": "winter_c4_03_done"},
					{"text": "轻轻摇响老站台的铜铃，替班车报个平安", "advance_story_event": {"id": "winter_c4_03_starlight_sendoff", "step": "done", "choice": "station_bell_ring", "completed": true, "delivered": true}, "set_public_facility": {"key": "winter_starlight_sendoff", "value": "station_bell_ring"}, "next_id": "winter_c4_03_done"},
					{"text": "挂上一盏星辉纸灯，照亮下一位来客的路", "advance_story_event": {"id": "winter_c4_03_starlight_sendoff", "step": "done", "choice": "lantern_keepsake", "completed": true, "delivered": true}, "set_public_facility": {"key": "winter_starlight_sendoff", "value": "lantern_keepsake"}, "next_id": "winter_c4_03_done"},
				]
			})

		"winter_c4_03_done":
			return {
				"pages": [
					{"speaker": "narrator", "portrait": "", "text": "星光落在雪坡和每个人的肩头。有人愿意回来，也有人能够安心出发——微风山谷的故事，正停在最温暖的一页。"},
				],
				"give_item": {"id": "hot_cocoa", "amount": 1},
				"choices": []
			}

		"winter_c4_04_trial_train_finale":
			return _gated_story_or_pending("winter_c4_04_trial_train_finale", "station_master", {
				"pages": [
					{"speaker": "narrator", "portrait": "", "text": "呜——久违的汽笛声穿过林间雾气，试行班车稳稳停靠在微风山谷小站。"},
					{"speaker": "station_master", "portrait": "station_master", "text": "呵呵，头一回不是站在站台上摇旗子，而是提着小包袱上车！{player_name}，这一趟你想……"},
				],
				"choices": [
					{"text": "陪周伯一起上车，随行体验这一程风景", "advance_story_event": {"id": "winter_c4_04_trial_train_finale", "step": "done", "choice": "ride_along", "completed": true, "delivered": true}, "set_public_facilities": {"chapter4_winter_completed": true, "year_epilogue_photo": true, "trial_train_running": true}, "next_id": "winter_c4_04_done"},
					{"text": "留在站台挥手送行，迎接下一位到站的人", "advance_story_event": {"id": "winter_c4_04_trial_train_finale", "step": "done", "choice": "stay_greet_next", "completed": true, "delivered": true}, "set_public_facilities": {"chapter4_winter_completed": true, "year_epilogue_photo": true, "trial_train_running": true}, "next_id": "winter_c4_04_done"},
				]
			})

		"winter_c4_04_done":
			return _build_winter_c4_04_done()

		"short_kaka_safety_signs":
			return {
				"pages": [
					{"speaker": "skeleton", "portrait": "skeleton", "text": "咔咔！我正在给矿洞口画两块安全路牌——刚才纠结了半天，到底用哪种字体才最显眼呢？"},
				],
				"choices": [
					{"text": "工整正楷，一眼就看得清清楚楚", "advance_story_event": {"id": "short_kaka_safety_signs", "step": "done", "choice": "neat_font", "completed": true, "delivered": true}, "set_public_facility": {"key": "mine_safety_signs", "value": "neat_font"}, "next_id": "short_kaka_safety_signs_done"},
					{"text": "画个超大荧光箭头，闭着眼都不会走岔", "advance_story_event": {"id": "short_kaka_safety_signs", "step": "done", "choice": "big_arrow", "completed": true, "delivered": true}, "set_public_facility": {"key": "mine_safety_signs", "value": "big_arrow"}, "next_id": "short_kaka_safety_signs_done"},
				]
			}

		"short_kaka_safety_signs_done":
			return {
				"pages": [
					{"speaker": "skeleton", "portrait": "skeleton", "text": "咔咔咔！定稿挂上！阿木答应帮我盯一会儿岗，以后傍晚五点到七点，我也能去小站屋檐下蹭顿共餐啦！"},
				],
				"add_npc_friendship": {"npc_id": "skeleton", "points": 45},
				"choices": []
			}

		"short_baituan_beginner_slope":
			return {
				"pages": [
					{"speaker": "yeti", "portrait": "yeti", "text": "呼噜噜～大家都觉得雪山只有计时赛，可白团觉得雪道边的一碗暖汤跟纪录一样重要！"},
					{"speaker": "yeti", "portrait": "yeti", "text": "我想给第一次上山的新手多留一点安心空间，先布置哪一项？"},
				],
				"choices": [
					{"text": "在雪道旁支起暖汤休息点", "advance_story_event": {"id": "short_baituan_beginner_slope", "step": "done", "choice": "warm_soup_hut", "completed": true, "delivered": true}, "set_public_facility": {"key": "ski_beginner_slope", "value": "warm_soup_hut"}, "next_id": "short_baituan_beginner_slope_done"},
					{"text": "拉一条宽宽的慢行新手旗道", "advance_story_event": {"id": "short_baituan_beginner_slope", "step": "done", "choice": "gentle_flags", "completed": true, "delivered": true}, "set_public_facility": {"key": "ski_beginner_slope", "value": "gentle_flags"}, "next_id": "short_baituan_beginner_slope_done"},
				]
			}

		"short_baituan_beginner_slope_done":
			return {
				"pages": [
					{"speaker": "yeti", "portrait": "yeti", "text": "呜呜！开心得想在雪地里打滚！不管是来刷纪录的还是来看雪喝汤的，白团都欢迎！"},
				],
				"add_npc_friendship": {"npc_id": "yeti", "points": 45},
				"choices": []
			}

		"companion_yard_flower_thanks":
			return {
				"pages": [
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "哇……这是刚采来的山野花吗？花瓣上还带着清亮亮的露水呢！"
					},
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "谢谢你，{player_name}。我会把它插在窗台最显眼的小花瓶里，每次抬头都能想起今天。"
					}
				],
				"choices": []
			}

		"companion_tea_party":
			return {
				"pages": [
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "咦，这股甜甜的槐花蜜香气……是梅婶亲手烤的暖心蜂蜜茶点！你特地把大家的心意凑齐带过来了吗？"
					},
					{
						"speaker": "narrator",
						"portrait": "",
						"text": "{companion_name}欣喜地铺开亚麻格子桌布，斟满两杯热气袅袅的清香花草茶，金黄酥软的蜂蜜茶点在{season_name}微风中散发出温暖甜香。"
					},
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "以前我总是一个人对着院子喝茶，今天有{player_name}坐在对面，连风吹过树梢的声音都像在轻轻哼歌。等喝完这杯茶，我们去旁边的樱树长椅上坐坐好不好？"
					}
				],
				"choices": []
			}

		"companion_gift_sketch":
			return {
				"pages": [
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "这是……沈墨画的《四季溪谷速写》？你看木桥边并肩走着的两个小小背影，怎么越看越像我们俩呀！"
					},
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "{player_name}，谢谢你把这么珍贵的画带给我。我要把它夹在纪念册第一页，等以后每一个季节都在后面添上新的回忆。"
					}
				],
				"choices": []
			}

		"companion_yard_chat":
			return _build_companion_yard_chat()

		"companion_season_spring":
			var first_sp := not bool(GameState.get_flag("seen_comp_season_spring", false))
			return {
				"pages": _append_weather_flavor([
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "春天的风一吹，老樱树就像下了一场粉色的花瓣雨。你看，有一片正好落在你的肩头啦，{player_name}。"
					},
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "周伯说山谷里接住第一片春樱的人，这一整年都会顺遂温柔。能在这个春天遇见你，大概就是我的好运气吧。"
					}
				], "companion"),
				"set_flags": {"seen_comp_season_spring": true},
				"affection_delta": 1 if first_sp else 0,
				"choices": []
			}

		"companion_season_summer":
			var first_su := not bool(GameState.get_flag("seen_comp_season_summer", false))
			return {
				"pages": _append_weather_flavor([
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "夏天的溪流花谷特别凉快，傍晚草丛里还会升起一闪一闪的流萤，像把星星撒在了溪水里。"
					},
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "我已经冰好了两杯薄荷泉水，等太阳再偏西一点，我们就去木桥边听着蝉鸣吹晚风吧，{player_name}。"
					}
				], "companion"),
				"set_flags": {"seen_comp_season_summer": true},
				"affection_delta": 1 if first_su else 0,
				"choices": []
			}

		"companion_season_autumn":
			var first_au := not bool(GameState.get_flag("seen_comp_season_autumn", false))
			return {
				"pages": _append_weather_flavor([
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "秋天的山谷像打翻了沈墨的暖色颜料盘，橡树叶金灿灿的，连空气里都飘着桂花和烤栗子的甜香。"
					},
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "我挑了两片最红的枫叶做成了书签，一片归我，一片送给{player_name}，这样翻书的时候也会想起今天。"
					}
				], "companion"),
				"set_flags": {"seen_comp_season_autumn": true},
				"affection_delta": 1 if first_au else 0,
				"choices": []
			}

		"companion_season_winter":
			var first_wi := not bool(GameState.get_flag("seen_comp_season_winter", false))
			return {
				"pages": _append_weather_flavor([
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "哇，又开始下雪了！你看院子里的篱笆和屋顶都盖上了厚厚的白雪，踩上去咯吱咯吱响呢。"
					},
					{
						"speaker": "narrator",
						"portrait": "",
						"text": "细碎的雪花轻轻落在两人发梢，{companion_name}自然地捧起{player_name}微凉的双手哈了一口白气，掌心传来令人安心的暖意。"
					},
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "手这么凉可不行……再让我帮你捂一会儿吧。只要和{player_name}并肩站在一起，就算是最冷的雪天也觉得心里暖融融的。"
					}
				], "companion"),
				"set_flags": {"seen_comp_season_winter": true},
				"affection_delta": 1 if first_wi else 0,
				"choices": []
			}

		# =====================================================================
		# 樱树长椅：黄昏小憩 & 四季终章约定
		# =====================================================================
		"bench_sunset_moment":
			var is_first := not bool(GameState.get_flag("sunset_bench_seen", false))
			return {
				"pages": [
					{
						"speaker": "narrator",
						"portrait": "",
						"text": "微风吹动树梢缓缓摇曳，{player_name}和{companion_name}并肩坐在木长椅上，望着远处柔和光影下的山谷。"
					},
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "「{game_title}」的每一天，有你在身边好像都变得更温柔了一点呢，{player_name}。"
					}
				],
				"set_flags": {"sunset_bench_seen": true},
				"affection_delta": 2 if is_first else 0,
				"choices": []
			}

		"bench_four_seasons_promise":
			return _build_bench_four_seasons_promise()

		"bench_not_met":
			return {
				"pages": [
					{
						"speaker": "narrator",
						"portrait": "",
						"text": "一张干净的木长椅静静摆在樱树下。先去西边的「林间小站」转转，看看是谁在那里等待吧。"
					}
				],
				"choices": []
			}

		"bench_woods_glade", "bench_starlight_hill", "bench_mirror_lake", "bench_windmill_market", "bench_tiny_city", "bench_tiny_ski":
			return _build_scenic_bench_story(story_id)
		# =====================================================================
		# 村民 1：老站长·周伯（林间小站）
		# =====================================================================
		"npc_station_master_hub":
			return _build_station_master_hub()

		"npc_station_master_postcard":
			return {
				"pages": [
					{
						"speaker": "station_master",
						"portrait": "station_master",
						"text": "呵呵，说起这座林间小站呀，打我年轻时穿起这身藏青制服，它就守在山谷入口迎送旅人了。"
					},
					{
						"speaker": "station_master",
						"portrait": "station_master",
						"text": "那时候{companion_name}才这么点高，总爱趴在站台木栏杆上看蒸汽火车吐白烟。来，这张印着老站台与花谷木桥的旧明信片送给你留作纪念！"
					},
					{
						"speaker": "station_master",
						"portrait": "station_master",
						"text": "溪流花谷木桥边常有个背画夹的青年画师沈墨，你若是路过把这张老明信片拿给他瞧瞧，他准会高兴得眼睛发亮。"
					}
				],
				"give_item": {"id": "valley_postcard", "amount": 1},
				"set_flags": {"got_postcard": true},
				"affection_delta": 1,
				"choices": []
			}

		"npc_station_master_chat":
			return {
				"pages": [
					{
						"speaker": "station_master",
						"portrait": "station_master",
						"text": "山谷里住着的都是热心肠——花谷东岸的杏儿最懂花草茶，庭院那头的梅婶烤得一手好蜂蜜点心。"
					},
					{
						"speaker": "station_master",
						"portrait": "station_master",
						"text": "今早{companion_name}来站台接你的时候，提前半个钟头就在整理衣领啦。呵呵，年轻人的心意，老头子一眼就看穿喽。"
					}
				],
				"choices": []
			}

		"npc_station_master_season_spring":
			return {
				"pages": _append_weather_flavor([
					{
						"speaker": "station_master",
						"portrait": "station_master",
						"text": "春风一暖，站台边的樱花瓣就会飘进候车亭，连挂钟的铜摆上都沾着花香，让人舍不得催促发车铃。"
					}
				], "station_master"),
				"choices": []
			}

		"npc_station_master_season_summer":
			return {
				"pages": _append_weather_flavor([
					{
						"speaker": "station_master",
						"portrait": "station_master",
						"text": "盛夏午后树荫最浓，我在站台木桶里冰了井水西瓜，听着蝉鸣打个盹，比城里的空调房舒坦多啦。"
					}
				], "station_master"),
				"choices": []
			}

		"npc_station_master_season_autumn":
			return {
				"pages": _append_weather_flavor([
					{
						"speaker": "station_master",
						"portrait": "station_master",
						"text": "一入秋，金黄的落叶铺满石板站台，我每天清早扫地都特意留下一小圈给路过的孩子们踩着听响。"
					}
				], "station_master"),
				"choices": []
			}

		"npc_station_master_season_winter":
			return {
				"pages": _append_weather_flavor([
					{
						"speaker": "station_master",
						"portrait": "station_master",
						"text": "下雪天铁轨静悄悄的，我刚把站台石阶上的积雪扫出一条干净小路，免得大家伙儿脚底打滑。"
					},
					{
						"speaker": "station_master",
						"portrait": "station_master",
						"text": "值班室的小铁炉上正温着炒大麦茶，伴着窗外飘落的雪花喝上一口，从嗓子眼一直暖到脚后跟！"
					}
				], "station_master"),
				"choices": []
			}

		# =====================================================================
		# 村民 2：花匠少女·杏儿（溪流花谷东岸）
		# =====================================================================
		"npc_florist_hub":
			return _build_florist_hub()

		"npc_florist_tea_from_flowers":
			return {
				"pages": [
					{
						"speaker": "florist",
						"portrait": "florist",
						"text": "哇！这两朵山野花采得刚刚好，花蕊里的甜香一点儿都没散！"
					},
					{
						"speaker": "florist",
						"portrait": "florist",
						"text": "看我的手艺——配上一撮晒干的洋甘菊和柠檬草，这包「清香花草茶」就调配好啦！拿去橡树小屋庭院请梅婶尝尝，她最喜欢用花茶配刚出炉的点心了！"
					}
				],
				"choices": []
			}

		"npc_florist_tea_from_watering":
			return {
				"pages": [
					{
						"speaker": "narrator",
						"portrait": "",
						"text": "{player_name}提着小木桶从溪边打了两壶清泉，帮杏儿把东岸的一排幼苗浇得叶片晶亮。"
					},
					{
						"speaker": "florist",
						"portrait": "florist",
						"text": "呼——太谢谢你搭把手啦，{player_name}！作为回礼，这包我今早刚烘好的「清香花草茶」送给你，带去庭院给梅婶品尝准能换来好吃的茶点哦！"
					}
				],
				"choices": []
			}

		"npc_florist_chat":
			return {
				"pages": [
					{
						"speaker": "florist",
						"portrait": "florist",
						"text": "跟你说个小秘密，前两天{companion_name}特意跑来问我哪种野花插在窗台最耐看，耳朵尖都红扑扑的呢！"
					},
					{
						"speaker": "florist",
						"portrait": "florist",
						"text": "花儿跟人一样，只要有人用心惦记着，每天都会开得精神百倍！"
					}
				],
				"choices": []
			}

		"npc_florist_season_spring":
			return {
				"pages": _append_weather_flavor([
					{
						"speaker": "florist",
						"portrait": "florist",
						"text": "春天的花谷最热闹啦！粉雏菊和蓝风铃一天一个样，连蝴蝶都追着我的草帽转圈圈。"
					}
				], "florist"),
				"choices": []
			}

		"npc_florist_season_summer":
			return {
				"pages": _append_weather_flavor([
					{
						"speaker": "florist",
						"portrait": "florist",
						"text": "夏天的太阳亮晃晃的，我得趁清晨露水没干给花田松土，傍晚还能摘薄荷叶泡凉茶喝！"
					}
				], "florist"),
				"choices": []
			}

		"npc_florist_season_autumn":
			return {
				"pages": _append_weather_flavor([
					{
						"speaker": "florist",
						"portrait": "florist",
						"text": "秋天是收获花种和晒干花的季节，把桂花与金盏菊收进玻璃罐里，整个冬天打开盖子都是香甜的。"
					}
				], "florist"),
				"choices": []
			}

		"npc_florist_season_winter":
			return {
				"pages": _append_weather_flavor([
					{
						"speaker": "florist",
						"portrait": "florist",
						"text": "别看冬天下雪花田静悄悄的，我给地底下的球根都盖好了暖暖的麦秆被子，等来年开春就会冒芽啦！"
					},
					{
						"speaker": "florist",
						"portrait": "florist",
						"text": "而且古书上说收清晨枝头的干净白雪来雪水煮茶，泡出来的花草茶格外清甜呢，你也快去和{companion_name}试试吧！"
					}
				], "florist"),
				"choices": []
			}

		# =====================================================================
		# 村民 3：写生画师·沈墨（溪流花谷西岸木桥畔）
		# =====================================================================
		"npc_painter_hub":
			return _build_painter_hub()

		"npc_painter_sketch_gift":
			return {
				"pages": [
					{
						"speaker": "painter",
						"portrait": "painter",
						"text": "咦，这张泛黄的老站台明信片……原来三十年前溪流木桥边的老樱树就已经在了！你看这光影角度，真是绝妙的构图灵感。"
					},
					{
						"speaker": "painter",
						"portrait": "painter",
						"text": "明信片你好好留着纪念。刚才我在桥边正好画完这幅《四季溪谷速写》，还偷偷把你和{companion_name}走过山谷的身影添在了远景里，拿去给{companion_name}看看吧！"
					}
				],
				"choices": []
			}

		"npc_painter_chat":
			return {
				"pages": [
					{
						"speaker": "painter",
						"portrait": "painter",
						"text": "我走过很多喧闹的大城市，最后还是被这片山谷的溪水声留住了脚步。"
					},
					{
						"speaker": "painter",
						"portrait": "painter",
						"text": "比起名山大川，还是周伯清早擦亮的站牌、梅婶烟囱里的炊烟，还有你们并肩散步的画面最打动人。"
					}
				],
				"choices": []
			}

		"npc_painter_season_spring":
			return {
				"pages": _append_weather_flavor([
					{
						"speaker": "painter",
						"portrait": "painter",
						"text": "春天的嫩芽绿里透着鹅黄，溪水映着粉樱，调色盘上多加一分水彩都会显得太浓，最适合轻快的淡彩。"
					}
				], "painter"),
				"choices": []
			}

		"npc_painter_season_summer":
			return {
				"pages": _append_weather_flavor([
					{
						"speaker": "painter",
						"portrait": "painter",
						"text": "夏日的云朵又高又白，倒映在哗啦啦流淌的溪面上像流动的群青与碎银，站在树荫下画一整天都不会腻。"
					}
				], "painter"),
				"choices": []
			}

		"npc_painter_season_autumn":
			return {
				"pages": _append_weather_flavor([
					{
						"speaker": "painter",
						"portrait": "painter",
						"text": "秋天的光线是琥珀色的，木桥栏杆和远处的麦穗镀着一层暖金，每一笔落下去都像在画一首慢悠悠的诗。"
					}
				], "painter"),
				"choices": []
			}

		"npc_painter_season_winter":
			return {
				"pages": _append_weather_flavor([
					{
						"speaker": "painter",
						"portrait": "painter",
						"text": "很多人以为冬天色彩单调，其实落雪后的溪谷最考验留白——白雪覆在木桥栏杆上，溪水却依旧泛着清透的冰蓝。"
					},
					{
						"speaker": "painter",
						"portrait": "painter",
						"text": "你看漫天雪花落在画纸边缘，连天地都安静下来，只剩下溪水潺潺与温暖的人间灯火。"
					}
				], "painter"),
				"choices": []
			}

		# =====================================================================
		# 村民 4：茶点奶奶·梅婶（橡树小屋庭院）
		# =====================================================================
		"npc_grandma_hub":
			return _build_grandma_hub()

		"npc_grandma_pastry_gift":
			return {
				"pages": [
					{
						"speaker": "grandma",
						"portrait": "grandma",
						"text": "哎呀，这股清甜甘润的草木香，一看就是杏儿那丫头用心烘出来的花草茶！老婆子正好口渴呢。"
					},
					{
						"speaker": "grandma",
						"portrait": "grandma",
						"text": "来而不往非礼也，这篮刚出炉的「暖心蜂蜜茶点」还热乎着，外皮刷了山谷野花蜜，快端去给{companion_name}，你们俩热热闹闹办场茶话会吧！"
					}
				],
				"choices": []
			}

		"npc_grandma_chat":
			return {
				"pages": [
					{
						"speaker": "grandma",
						"portrait": "grandma",
						"text": "这橡树小屋的院子平时清静，自打你搬来以后，我隔着篱笆都能听见{companion_name}轻快的笑声。"
					},
					{
						"speaker": "grandma",
						"portrait": "grandma",
						"text": "日子嘛，就像文火慢烤的小酥饼，有人陪着一起等出炉，吃起来才格外香甜哟。"
					}
				],
				"choices": []
			}

		"npc_grandma_season_spring":
			return {
				"pages": _append_weather_flavor([
					{
						"speaker": "grandma",
						"portrait": "grandma",
						"text": "春天摘几朵盐渍樱花点缀在奶酥饼上，粉嫩嫩的，看着就让人胃口大开。"
					}
				], "grandma"),
				"choices": []
			}

		"npc_grandma_season_summer":
			return {
				"pages": _append_weather_flavor([
					{
						"speaker": "grandma",
						"portrait": "grandma",
						"text": "夏天暑气重，我熬了冰镇绿豆百合汤放在井水里镇着，走热了随时来盛一碗消消暑。"
					}
				], "grandma"),
				"choices": []
			}

		"npc_grandma_season_autumn":
			return {
				"pages": _append_weather_flavor([
					{
						"speaker": "grandma",
						"portrait": "grandma",
						"text": "秋风一起呀，院子里的桂花扑簌簌往下落，拿来做桂花糖藕和栗子糕最合适不过了。"
					}
				], "grandma"),
				"choices": []
			}

		"npc_grandma_season_winter":
			return {
				"pages": _append_weather_flavor([
					{
						"speaker": "grandma",
						"portrait": "grandma",
						"text": "外面下着雪呢，孩子，衣服穿厚实没？我在炭盆里埋了几个蜜心烤红薯，剥开皮直冒热气，甜得流油！"
					},
					{
						"speaker": "grandma",
						"portrait": "grandma",
						"text": "趁着雪天不出远门，我还多备了两团软乎乎的红毛线织围巾。看雪景虽美，可别冻红了鼻尖哟。"
					}
				], "grandma"),
				"choices": []
			}

		# =====================================================================
		# 四季农场·阿禾
		# =====================================================================
		"npc_farmer_hub":
			return _build_farmer_hub()

		"npc_farmer_seeds":
			return {
				"pages": [
					{
						"speaker": "farmer",
						"portrait": "farmer",
						"text": "这是你的四色种子包：胡萝卜、卷心菜、南瓜和向日葵各一份。东边四块苗床各有一种作物，走到苗床前按 E 就能播种。"
					},
					{
						"speaker": "farmer",
						"portrait": "farmer",
						"text": "播下后再按一次 E 浇水，等上约 3～5 个浇水日就会成熟。防风草和萝卜生长最快，记得每天起床先来照料田园哦！"
					}
				],
				"give_items": [
					{"id": "carrot_seed", "amount": 1},
					{"id": "cabbage_seed", "amount": 1},
					{"id": "pumpkin_seed", "amount": 1},
					{"id": "sunflower_seed", "amount": 1}
				],
				"set_flags": {"got_farm_seeds": true},
				"affection_delta": 1,
				"choices": []
			}

		"npc_farmer_harvest":
			return {
				"pages": [
					{
						"speaker": "farmer",
						"portrait": "farmer",
						"text": "哇，四色丰收都齐了！胡萝卜、卷心菜、南瓜和向日葵，每一颗都带着阳光和雨水的味道。"
					},
					{
						"speaker": "farmer",
						"portrait": "farmer",
						"text": "这只「四色丰收篮」送给你，放在窗台上，看到它就会想起我们一起照料过的四季农场。"
					}
				],
				"give_item": {"id": "farm_basket", "amount": 1},
				"set_flags": {"farm_bundle_done": true},
				"affection_delta": 3,
				"choices": []
			}

		"npc_farmer_chat":
			return _build_farmer_chat()

		"companion_harvest_gift":
			return {
				"pages": [
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "这是你刚从四季农场摘下来的新鲜蔬菜吗？颜色真漂亮，连叶子上的水汽都还亮晶晶的。"
					},
					{
						"speaker": "companion",
						"portrait": "companion",
						"text": "那我就不客气啦。等一下我把它切成细细的丝，拌进今晚的暖汤里，{player_name} 可要留下来一起吃。"
					}
				],
				"choices": []
			}

		"companion_heart_2":
			return _build_companion_heart_2()
		"companion_heart_4":
			return _build_companion_heart_4()
		"companion_heart_6":
			return _build_companion_heart_6()
		"companion_heart_8":
			return _build_companion_heart_8()
		"companion_wedding":
			return _build_companion_wedding()
		"blacksmith_heart_4":
			return _build_blacksmith_heart_4()
		"florist_heart_4":
			return _build_florist_heart_4()
		"angler_heart_4":
			return _build_angler_heart_4()
		"farmer_heart_4":
			return _build_farmer_heart_4()

		# =====================================================================
		# 设施与工坊：出货木箱、铁匠铁砧、小屋料理、换装衣橱、床铺、古井、雪人
		# =====================================================================
		"facility_shipping_crate":
			return _build_facility_shipping_crate()
		"facility_crate_sold":
			return {
				"pages": [{"speaker": "narrator", "portrait": "", "text": "木箱盖轻快合拢，整理好的田园物产已交由晴空微缩小镇的特快专车结算金币！"}],
				"choices": []
			}
		"facility_crate_seeds_ok":
			return {
				"pages": [{"speaker": "narrator", "portrait": "", "text": "打开七彩种子包，甜菜、花椰菜、羽衣甘蓝、防风草、土豆、樱桃萝卜与小麦种子各 1 份已收入背包！去风车集市南侧菜园试试吧。"}],
				"choices": []
			}
		"facility_anvil":
			return _build_facility_anvil()
		"facility_anvil_done":
			return {
				"pages": [{"speaker": "blacksmith", "portrait": "blacksmith", "text": "叮当——淬火收锤！你看这成色，拿去送人或留作纪念都倍儿体面！"}],
				"choices": []
			}
		"facility_stove":
			return _build_facility_stove()
		"facility_stove_done":
			return {
				"pages": [{"speaker": "narrator", "portrait": "", "text": "暖黄的餐桌上升起腾腾热气，刚出锅的田园料理香气扑鼻！"}],
				"choices": []
			}
		"facility_wardrobe":
			return _build_facility_wardrobe()
		"facility_wardrobe_done":
			return {
				"pages": [{"speaker": "player", "portrait": "player", "text": "换好新造型啦！对着橡木穿衣镜转一圈，心情都跟着明快起来。"}],
				"choices": []
			}
		"facility_bed":
			var first_nap := not bool(GameState.get_flag("cottage_bed_napped", false))
			var is_late := GameState.clock_minutes >= 22 * 60
			var bed_intro := "红格棉被晒得蓬松柔软，带着淡淡的阳光与橡木清香。当前是「{date_text}」，要休息到明天清晨吗？"
			if is_late:
				bed_intro = "夜已经很深了，窗外星光微凉，红格棉被却暖烘烘的。当前是「{date_text}」，困了就别再硬撑，先安心睡到明天清晨吧？"
			return {
				"pages": [
					{"speaker": "narrator", "portrait": "", "text": bed_intro}
				],
				"set_flags": {"cottage_bed_napped": true},
				"affection_delta": 1 if first_nap else 0,
				"choices": [
					{
						"text": "睡到明天清晨（推进 1 天，刷新全图资源并推进已浇水作物成长）",
						"sleep_next_day": true,
						"next_id": "facility_bed_slept"
					},
					{"text": "先小憩片刻就好", "next_id": ""}
				]
			}
		"facility_bed_slept":
			var wake_text := "一夜安眠，清晨的微光穿过木窗照进小屋。今天是「{date_text}」，快去看看门前信箱与田园吧！"
			return {
				"pages": [
					{"speaker": "narrator", "portrait": "", "text": wake_text}
				],
				"choices": []
			}
		"facility_well", "facility_trough":
			# well_water used to be granted on every interact but has no use, no sale
			# price and no recipe: the bag collected an endless dead stack. Keep the
			# flavour text; the item definition stays for old saves.
			return {
				"pages": [{"speaker": "narrator", "portrait": "", "text": "舀起一桶清冽甘甜的泉水，水珠在阳光下晶莹透亮。"}],
				"choices": []
			}
		"facility_communal_table":
			return _build_facility_communal_table()
		"facility_duty_sign":
			return _build_facility_duty_sign()
		"facility_pickup_cubbies":
			return _build_facility_pickup_cubbies()
		"facility_shared_album":
			return _build_facility_shared_album()
		"facility_campfire":
			return {
				"pages": [
					{"speaker": "narrator", "portrait": "", "text": "噼啪作响的松枝篝火散发出融融暖意，烤热了微凉的衣角，让人心情格外安宁。"}
				],
				"choices": []
			}
		"facility_statue":
			var pray_key := "statue_prayed_y%d_%s_d%d" % [GameState.current_year, GameState.current_season, GameState.current_day]
			var prayed_today := bool(GameState.get_flag(pray_key, false))
			if not prayed_today:
				return {
					"pages": [
						{"speaker": "narrator", "portrait": "", "text": "集市广场的石雕守护像底座刻着山谷先民的寄语：「耕耘四时，不负微风」。向雕像虔诚祈福，石座缝隙竟滑落了几枚闪亮金币！"}
					],
					"add_coins": 5,
					"set_flags": {pray_key: true},
					"choices": []
				}
			return {
				"pages": [
					{"speaker": "narrator", "portrait": "", "text": "山谷守护雕像静静矗立在集市旁，今天已经祈过福啦，明天再来沾沾好运吧。"}
				],
				"choices": []
			}
		"facility_mailbox":
			var unread_cnt := GameState.get_unread_mail_count()
			var mb_text := "打开橡木信箱，里面有 %d 封未读或含附赠的山谷来信！（已收 %d 封）" % [unread_cnt, GameState.received_mails.size()] if unread_cnt > 0 else "打开橡木信箱，所有山谷来信都已整齐读完啦。每天清晨记得再来看看。"
			return {
				"pages": [
					{"speaker": "narrator", "portrait": "", "text": mb_text}
				],
				"choices": [
					{"text": "合上信箱", "next_id": ""}
				]
			}
		"facility_snowman":
			var first_sm := not bool(GameState.get_flag("built_ski_snowman", false))
			return {
				"pages": [
					{"speaker": "narrator", "portrait": "", "text": "替圆滚滚的小雪人扶正胡萝卜鼻子和松果纽扣，它仿佛朝你眨了眨眼睛。"}
				],
				"set_flags": {"built_ski_snowman": true},
				"affection_delta": 1 if first_sm else 0,
				"choices": []
			}

		# =====================================================================
		# 新增 8 位奇遇与工匠城镇 NPC
		# =====================================================================
		"family_tea", "family_spoon", "family_petals", "family_return":
			return GameState.FamilyVisits.story(GameState, story_id)
		"loft_horse":
			return {
				"pages": [
					{"speaker": "blacksmith", "portrait": "blacksmith", "text": "我小时候一听见打雷，就钻到师父的工作台底下。第二天，台子底下多了一匹小木马。"},
					{"speaker": "blacksmith", "portrait": "blacksmith", "text": "我试着照样刻了一匹，想放在小站的窗台上。等车的小孩子也能摸摸它。你替我挑条缎带吧？"}
				],
				"choices": [
					{"text": "麦穗黄。阴天也亮堂。", "next_id": "loft_gold"},
					{"text": "星夜蓝。像你被角上的夜空。", "next_id": "loft_blue"},
					{"text": "我再想想。", "next_id": ""}
				]
			}
		"loft_gold", "loft_blue":
			var gold := story_id == "loft_gold"
			var line := "像刚收下来的那捆麦子。你扶好它，我来打结。" if gold else "你看到我缝的星星啦？那我再给缎带缝上一颗。"
			return {
				"pages": [{"speaker": "blacksmith", "portrait": "blacksmith", "text": line}],
				"advance_story_event": {"id": "loft_ribbon", "step": str(GameState.get_absolute_day()), "choice": "gold" if gold else "blue", "completed": true}
			}
		"npc_blacksmith_hub":
			return _build_blacksmith_hub()
		"npc_angler_hub":
			return _build_angler_hub()
		"npc_lumberjack_hub":
			return _build_lumberjack_hub()
		"npc_goblin_hub":
			return _build_goblin_hub()
		"npc_goblin_thanks":
			return {
				"pages": [{"speaker": "goblin", "portrait": "goblin", "text": "咕噜噜！好香的森林蘑菇！这些亮晶晶的金币和集市种子全都归你啦！"}],
				"choices": []
			}
		"npc_skeleton_hub":
			return _build_skeleton_hub()
		"npc_skeleton_spar_start":
			return {
				"pages": [{"speaker": "skeleton", "portrait": "skeleton", "text": "咔咔！架势摆好咯——靠近我按 3 次 [E] 挥木剑切磋，点到为止！"}],
				"start_sparring": true,
				"choices": []
			}
		"npc_skeleton_spar_win":
			return _build_skeleton_spar_win()
		"npc_city_grocer_hub":
			return _build_city_grocer_hub()
		"npc_city_grocer_bought":
			return {
				"pages": [{"speaker": "city_grocer", "portrait": "city_grocer", "text": "谢谢惠顾！刚装袋的镇店好物请拿稳，欢迎常来晴空小镇逛街！"}],
				"choices": []
			}
		"npc_city_courier_hub":
			return _build_city_courier_hub()
		"npc_city_courier_delivered":
			return {
				"pages": [{"speaker": "city_courier", "portrait": "city_courier", "text": "签收完毕！城里的老主顾最喜欢你们山谷捎来的手信了，这是加急派送奖金 35 金币！"}],
				"choices": []
			}
		"npc_yeti_hub":
			return _build_yeti_hub()
		"npc_wenjing_hub":
			return _build_wenjing_hub()
		"wenjing_daily_chat":
			return _build_wenjing_daily_chat()
		"wenjing_sit_together_scene":
			return _build_wenjing_sit_together_scene()
		"wenjing_m1_mirror_lake":
			return {
				"pages": [
					{"speaker": "wenjing", "portrait": "wenjing", "text": "呀，你好呀！我叫文静，背着小手账刚逛到镜湖浅滩——你有没有觉得，今天的风吹得裙摆刚刚好？"},
					{"speaker": "wenjing", "portrait": "wenjing", "text": "刚才买多了一杯温热的桂花珍珠奶茶，半糖刚刚好，分你一杯呀！以后在山谷里碰见了，记得打个招呼哦。"},
				],
				"give_item": {"id": "milk_tea", "amount": 1},
				"set_flags": {"met_wenjing": true, "wenjing_m1_done": true},
				"add_npc_friendship": {"npc_id": "wenjing", "points": 45},
				"choices": []
			}
		"wenjing_m2_nanjing_wutong":
			return {
				"pages": [
					{"speaker": "wenjing", "portrait": "wenjing", "text": "刚才风里飘过一阵甜甜的桂花香，我一下子想起以前一起走过的一条长长的梧桐树荫……"},
					{"speaker": "wenjing", "portrait": "wenjing", "text": "那天的晚风也是这样软软的，傍晚河面亮起好多暖黄的灯火，连路边买的小甜点都格外好吃。"},
					{"speaker": "wenjing", "portrait": "wenjing", "text": "这枚「梧桐叶书签」一直夹在我手账最前面，现在送给你替我收好呀。"},
				],
				"give_item": {"id": "wutong_bookmark", "amount": 1},
				"set_flags": {"wenjing_m2_done": true},
				"add_npc_friendship": {"npc_id": "wenjing", "points": 50},
				"choices": []
			}
		"wenjing_m3_milk_tea_cherish":
			return {
				"pages": [
					{"speaker": "wenjing", "portrait": "wenjing", "text": "哇——真的还有温热的桂花珍珠奶茶！你是偷偷记住了我最爱的半糖吗？"},
					{"speaker": "wenjing", "portrait": "wenjing", "text": "捧着热乎乎的杯子坐在微风里，忽然觉得……那些平时觉得平平淡淡的下午，其实都好珍贵。"},
					{"speaker": "wenjing", "portrait": "wenjing", "text": "就像以前说过的那五个字呀——「且行且珍惜」。不用急着赶路，身边有你慢慢走就很好啦。"},
				],
				"set_flags": {"wenjing_m3_done": true},
				"add_npc_friendship": {"npc_id": "wenjing", "points": 55},
				"choices": []
			}
		"wenjing_m3_need_milk_tea":
			return {
				"pages": [
					{"speaker": "wenjing", "portrait": "wenjing", "text": "嘿嘿，嘴馋想喝「桂花珍珠奶茶」啦～家里灶台用「鲜牛奶 ×1 + 山野花 ×1」就能做，晴空小镇小城店里也有卖哦！"},
				],
				"choices": []
			}
		"wenjing_m4_starlight_page":
			return {
				"pages": [
					{"speaker": "wenjing", "portrait": "wenjing", "text": "你真的来星光山丘找我啦！快坐下，今晚的月亮弯弯的，风刚好把裙摆吹起来一点点。"},
					{"speaker": "wenjing", "portrait": "wenjing", "text": "其实这本手账里最藏着的一页，不是哪处风景，而是「和你一起走过的每一步」。"},
					{"speaker": "wenjing", "portrait": "wenjing", "text": "这只「星光录音盒」留给你——里面装着微风、河灯、梧桐落叶，还有我没说完的那句话。"},
				],
				"give_item": {"id": "starlight_musicbox", "amount": 1},
				"set_flags": {"wenjing_m4_done": true},
				"set_public_facility": {"key": "wenjing_starlight_keepsake", "value": true},
				"add_npc_friendship": {"npc_id": "wenjing", "points": 60},
				"play_cutscene": "wenjing_starlight",
				"choices": []
			}
		"wenjing_m4_invite_hill":
			return {
				"pages": [
					{"speaker": "wenjing", "portrait": "wenjing", "text": "哎呀，这里人有点多，我想把最藏着的那一页留到安静一点的地方给你看～傍晚来「星光山丘」的长椅找我吧，我等你哦！"},
				],
				"choices": []
			}
		"facility_wenjing_epilogue":
			return {
				"pages": [
					{"speaker": "narrator", "portrait": "", "text": "星光长椅旁的小木牌被月色照得暖暖的，背面夹着一张摺得整整齐齐的手账页。"},
				],
				"choices": [
					{"text": "翻开给文静的星光信笺", "open_wenjing_epilogue": true, "next_id": ""},
					{"text": "重看星光山丘过场演出", "play_cutscene": "wenjing_starlight", "next_id": ""},
					{"text": "先轻轻放回去", "next_id": ""},
				]
			}
		"npc_yeti_race_go":
			return {
				"pages": [{"speaker": "yeti", "portrait": "yeti", "text": "呼噜噜——雪板打好蜡啦！顺着红蓝回转旗门一路滑向山脚终点，25 秒内冲线就有雪绒奖章拿！"}],
				"start_ski_slalom": true,
				"choices": []
			}
		"npc_yeti_medal_award":
			return {
				"pages": [
					{"speaker": "yeti", "portrait": "yeti", "text": "呼噜噜！太帅气的回转弧线了！你就是今年云顶雪场最闪亮的滑降健将！"},
					{"speaker": "yeti", "portrait": "yeti", "text": "来，收下这枚亲手雕琢的「云顶雪绒奖章」，愿风雪永远为你欢呼！"}
				],
				"give_item": {"id": "alpine_ski_medal", "amount": 1},
				"affection_delta": 3,
				"set_flags": {"got_alpine_ski_medal": true},
				"choices": []
			}
		"companion_share_delicacy":
			return {
				"pages": [
					{"speaker": "companion", "portrait": "companion", "text": "哇，是{player_name}亲手带来的暖心美味与礼物！我们快坐到树影下一起尝尝吧，心里甜滋滋的。"}
				],
				"choices": []
			}
		"story_midnight_goodnight":
			return _build_story_midnight_goodnight()

		_:
			return {
				"pages": [
					{
						"speaker": "narrator",
						"portrait": "",
						"text": "..."
					}
				],
				"choices": []
			}

static func _seasonal_weather_greeting(npc_id: String, base_text: String) -> String:
	var fest := GameState.get_today_festival()
	if not fest.is_empty():
		return "今天是%s！%s" % [str(fest.get("name", "祭典")), base_text]
	var w := GameState.current_weather
	var s := GameState.current_season
	var hearts := GameState.get_npc_hearts(npc_id)
	var prefix := ""
	if w in ["rainy", "thunderstorm"]:
		prefix = "听这淅沥沥的雨声，田里的作物都不用浇水啦。"
	elif w in ["light_snow", "heavy_snow"]:
		prefix = "雪花飘得真温柔，记得添衣喝口热茶呀。"
	elif s == "spring":
		prefix = "春风里满是新芽的味道，真是播撒希望的好时节。"
	elif s == "summer":
		prefix = "夏日阳光真热烈，累了就去镜湖边吹吹风。"
	elif s == "autumn":
		prefix = "金秋风爽，山谷里的每一株庄稼都沉甸甸的。"
	elif s == "winter":
		prefix = "冬日虽然微凉，山谷里的灯火却格外温暖。"
	var bond := ""
	if hearts >= 6:
		bond = "（你现在可是我最信赖的老朋友啦！）"
	elif hearts >= 3:
		bond = "（最近经常见到你，真开心！）"
	var bank := preload("res://scripts/utils/npc_dialogue_bank.gd")
	var already_met := bool(GameState.get_flag("met_" + npc_id, false))
	var line := base_text
	if already_met:
		var seed_n := GameState.current_day + GameState.current_year * 31 + int(GameState.clock_minutes / 240)
		line = bank.get_context_daily_line(npc_id, GameState, seed_n)
	return "%s%s\n%s" % [prefix, bond, line]


static func _build_companion_yard_greet() -> Dictionary:
	var aff := GameState.affection
	var greet_text := "欢迎来到橡树小屋庭院，{player_name}！这边的微风带着{season_name}草木的气息，站在这儿心情都会变轻快呢。"
	if GameState.companion_married:
		greet_text = "回来啦，亲爱的{player_name}！今天的山谷也格外温柔，无论忙到多晚，小屋的灯都会为你亮着。"
	elif GameState.companion_dating:
		greet_text = "{player_name}～看到你走进院子，心跳还是会偷偷加速呢！今天想一起散步还是照顾菜园呀？"
	if bool(GameState.get_flag("seen_midnight_goodnight", false)) and GameState.clock_minutes < 480:
		greet_text = "早安，{player_name}！我一醒来就过来找你，准备把昨晚没听完的那半截故事接上呢。"
	elif aff >= 8:
		greet_text = "{player_name}，看到你走进院子，我这一整天最期待的时刻就到了。快过来这边，我有好多话想跟你说。"
	elif aff >= 4:
		greet_text = "你来啦，{player_name}！刚才听见院门边的脚步声，我就猜一定是你。今天在山谷里遇到什么有趣的事了吗？"
	var choices: Array = []
	if GameState.get_item_count("wildflower") >= 1 and not bool(GameState.get_flag("gave_flower", false)):
		choices.append({
			"text": "把采来的山野花送给{companion_name}",
			"consume_item": {"id": "wildflower", "amount": 1},
			"affection_delta": 3,
			"set_flags": {"gave_flower": true},
			"next_id": "companion_yard_flower_thanks"
		})
	if GameState.get_item_count("honey_pastry") >= 1 and not bool(GameState.get_flag("tea_party_done", false)):
		choices.append({
			"text": "拿出梅婶烤的蜂蜜茶点，一起办茶话会！",
			"consume_item": {"id": "honey_pastry", "amount": 1},
			"affection_delta": 4,
			"set_flags": {"tea_party_done": true},
			"next_id": "companion_tea_party"
		})
	if GameState.get_item_count("season_sketch") >= 1 and not bool(GameState.get_flag("gave_sketch", false)):
		choices.append({
			"text": "把沈墨画的溪谷速写送给{companion_name}",
			"consume_item": {"id": "season_sketch", "amount": 1},
			"affection_delta": 3,
			"set_flags": {"gave_sketch": true},
			"next_id": "companion_gift_sketch"
		})

	var harvest_item_id := GameState.get_available_harvest_item()
	if not harvest_item_id.is_empty():
		choices.append({
			"text": "和{companion_name}分享刚收获的新鲜蔬菜",
			"consume_item": {"id": harvest_item_id, "amount": 1},
			"affection_delta": 1,
			"next_id": "companion_harvest_gift"
		})
	for extra_gift in [
		{"id": "fried_egg", "label": "请{companion_name}品尝刚煎好的香煎太阳蛋", "aff": 2},
		{"id": "mushroom_stew", "label": "与{companion_name}共饮热腾腾的鲜菇奶香浓汤", "aff": 3},
		{"id": "city_coffee", "label": "把晴空小镇买来的手冲咖啡分给{companion_name}", "aff": 2},
		{"id": "starlight_lantern", "label": "点亮星辉矿晶提灯送给{companion_name}", "aff": 4},
	]:
		var gid := str(extra_gift["id"])
		if GameState.get_item_count(gid) >= 1 and not bool(GameState.get_flag("shared_" + gid, false)):
			choices.append({
				"text": str(extra_gift["label"]),
				"consume_item": {"id": gid, "amount": 1},
				"affection_delta": int(extra_gift["aff"]),
				"set_flags": {("shared_" + gid): true},
				"next_id": "companion_share_delicacy"
			})
	choices.append({
		"text": "聊聊{season_name}的天色与心情",
		"next_id": "companion_season_" + GameState.current_season
	})
	choices.append({
		"text": "一起聊聊「{game_title}」未来的日子",
		"affection_delta": 0 if bool(GameState.get_flag("future_chat_done", false)) else 1,
		"set_flags": {"future_chat_done": true},
		"next_id": "companion_yard_chat"
	})
	_prepend_spring_event_choice(choices, "companion")

	return {
		"pages": [
			{
				"speaker": "companion",
				"portrait": "companion",
				"text": greet_text
			}
		],
		"choices": choices
	}


static func _build_spring_s07_festival_seat() -> Dictionary:
	var bench_style := str(GameState.public_facilities.get("station_bench_style", ""))
	var bench_line := "大家已经在长凳边坐满了一圈。"
	if bench_style == "wood_repair":
		bench_line = "阿木修好的那道新木接缝特别结实，连周伯都忍不住摸了两下。"
	elif bench_style == "mei_bench":
		bench_line = "梅婶借来的旧布坐垫被阳光晒得暖暖的，大家都争着坐那头呢。"
	var roster_choice := str(GameState.get_story_event_state("spring_s05_duty_roster").get("choice", ""))
	var callback_line := ""
	if roster_choice == "veggies":
		callback_line = "你上次留下的时令鲜菜，已经被梅婶摆成了今天最受欢迎的小盘。"
	elif roster_choice == "timber":
		callback_line = "你帮忙整理的桌面格外利落，连花瓶都放得稳稳当当。"
	elif roster_choice == "river_fresh":
		callback_line = "你惦记的河边鲜味也派上了用场，柳叔直夸你会挑日子。"
	return {
		"pages": [
			{"speaker": "station_master", "portrait": "station_master", "text": "春季花祭热闹得很！%s %s" % [bench_line, callback_line]},
			{"speaker": "station_master", "portrait": "station_master", "text": "桌角还空着一个位置，你想特意留给哪位平时不常凑热闹的邻居？"},
		],
		"choices": [
			{"text": "留给溪流花谷的画师·沈墨", "advance_story_event": {"id": "spring_s07_festival_seat", "step": "done", "choice": "painter", "completed": true, "delivered": true}, "set_public_facility": {"key": "festival_seat_guest", "value": "painter"}, "add_npc_friendship": {"npc_id": "painter", "points": 35}, "next_id": "spring_s07_festival_seat_done"},
			{"text": "留给微风松林的木匠·阿木", "advance_story_event": {"id": "spring_s07_festival_seat", "step": "done", "choice": "lumberjack", "completed": true, "delivered": true}, "set_public_facility": {"key": "festival_seat_guest", "value": "lumberjack"}, "add_npc_friendship": {"npc_id": "lumberjack", "points": 35}, "next_id": "spring_s07_festival_seat_done"},
			{"text": "留给矿洞守口的小骷髅·咔咔", "advance_story_event": {"id": "spring_s07_festival_seat", "step": "done", "choice": "skeleton", "completed": true, "delivered": true}, "set_public_facility": {"key": "festival_seat_guest", "value": "skeleton"}, "add_npc_friendship": {"npc_id": "skeleton", "points": 35}, "next_id": "spring_s07_festival_seat_done"},
		]
	}


static func _build_arc_companion_3_done() -> Dictionary:
	var pages: Array = [
		{"speaker": "companion", "portrait": "companion", "text": "好。第一天就给你写。要是没学会什么，也照写！"},
		{"speaker": "narrator", "portrait": "", "text": "公共长桌一角多了一本翻旧的植物观察手账，夹着一张还没寄出的课程回执。"},
	]
	if GameState.companion_dating or GameState.companion_married:
		pages.append({"speaker": "companion", "portrait": "companion", "text": "……等我回来，第一时间先告诉你。有你在等我，出去几天好像也没有那么远了。"})
	return {
		"pages": pages,
		"add_npc_friendship": {"npc_id": "companion", "points": 60},
		"give_item": {"id": "wildflower", "amount": 1},
		"choices": []
	}


static func _prepend_spring_event_choice(choices: Array, npc_id: String) -> void:
	var catalog := preload("res://scripts/utils/story_event_catalog.gd")
	var pending := catalog.get_pending_event_for_npc(npc_id, GameState)
	if pending.is_empty():
		return
	var target_node := pending
	if pending == "spring_s03_bench":
		var bench_style := str(GameState.public_facilities.get("station_bench_style", ""))
		if not bench_style.is_empty():
			target_node = "spring_s03_bench_maintain"
		elif npc_id == "grandma":
			target_node = "spring_s03_bench_mei_deliver"
		else:
			target_node = "spring_s03_bench_start"
	var ev := catalog.get_event(pending)
	choices.push_front({
		"text": "【%s】%s" % [str(ev.get("code", "剧情")), str(ev.get("title", ""))],
		"next_id": target_node,
	})


static func _build_spring_s02_three_plots() -> Dictionary:
	var watered_cnt := GameState.count_watered_spring_plots()
	if watered_cnt >= 3:
		return {
			"pages": [
				{"speaker": "companion", "portrait": "companion", "text": "哇，院子里已经浇透 %d 格春田啦！泥土亮晶晶的，明天一早肯定会发芽。" % watered_cnt},
				{"speaker": "companion", "portrait": "companion", "text": "周伯还在林间小站惦记那张缺腿长凳，你有空去看看吧！"},
			],
			"choices": [
				{"text": "好，我去林间小站帮周伯看看长凳", "advance_story_event": {"id": "spring_s02_three_plots", "step": "done", "choice": "planted", "completed": true, "delivered": true}, "next_id": ""},
			]
		}
	return {
		"pages": [
			{"speaker": "companion", "portrait": "companion", "text": "院子南边这几格松土正适合种春菜。我上午得去小站整理自己的园艺笔记本，不能一整天都守在院子里呢。"},
			{"speaker": "companion", "portrait": "companion", "text": "你先选三格播下防风草或胡萝卜并浇上水（当前已浇水 %d/3）。要是手头种子不够，阿禾留了一小包备用的。" % watered_cnt},
		],
		"choices": [
			{"text": "好，我这就去种满并浇水 3 格田", "advance_story_event": {"id": "spring_s02_three_plots", "step": "offered"}, "next_id": ""},
			{"text": "顺手向阿禾领取备用种子（限一次）", "claim_ahe_seeds": true, "advance_story_event": {"id": "spring_s02_three_plots", "step": "offered"}, "next_id": ""},
		]
	}


static func _build_spring_s03_bench_start() -> Dictionary:
	var wood_cnt := GameState.get_item_count("wood")
	var choices: Array = []
	if wood_cnt >= 8:
		choices.append({"text": "交 8 份木材，请阿木补好凳脚", "requires_item": {"id": "wood", "amount": 8}, "spring_bench_action": "wood_repair", "next_id": "spring_s03_bench_wood"})
	else:
		choices.append({"text": "先去微风松林砍够 8 份木材（当前 %d/8）" % wood_cnt, "advance_story_event": {"id": "spring_s03_bench", "step": "offered"}, "next_id": ""})
	choices.append({"text": "去问梅婶，帮忙借来一张闲置旧凳", "advance_story_event": {"id": "spring_s03_bench", "step": "ask_mei"}, "next_id": "spring_s03_bench_ask_mei"})
	choices.append({"text": "我先去准备一下", "advance_story_event": {"id": "spring_s03_bench", "step": "offered"}, "next_id": ""})
	return {
		"pages": [
			{"speaker": "narrator", "portrait": "", "text": "周伯把缺了半截脚的长凳转了半圈，又往阴影里挪。"},
			{"speaker": "station_master", "portrait": "station_master", "text": "这条腿短一点。坐左边就稳……可明天等车的人，不一定爱坐同一个位置。"},
		],
		"choices": choices
	}


static func _build_facility_communal_table() -> Dictionary:
	var vr := preload("res://scripts/utils/valley_routines_service.gd")
	var choices: Array = []
	var intro := "林间小站屋檐下的公共长桌，木纹擦得干干净净。"
	if vr.is_communal_meal_unlocked(GameState):
		if vr.can_join_weekly_meal(GameState):
			intro = "屋檐长桌每周日傍晚都会热热闹闹开饭！本周你还没和大家一起聚餐呢。"
			choices.append({"text": "参加本周屋檐聚餐（回满体力饱腹，在场友情+20）", "routine_action": "join_meal", "next_id": ""})
			choices.append({"text": "带一份菜或料理加入聚餐（友情额外+15）", "routine_action": "join_meal_donate", "next_id": ""})
		else:
			intro = "这周的屋檐聚餐已经吃过啦！大伙儿都在盼着下周日呢。"
	var fixture := str(GameState.public_facilities.get("communal_table_fixture", ""))
	if GameState.has_table_service("tea_corner"):
		choices.append({"text": "在「公共茶角」喝杯热茶（每日一次，体力+35）", "routine_action": "tea_corner", "next_id": ""})
	if GameState.has_table_service("seed_swap"):
		choices.append({"text": "使用「种子交换格」（1份作物或种子换2份当季种子）", "routine_action": "seed_swap", "next_id": ""})
	if fixture != "both" and GameState.is_story_event_completed("spring_s08_table_future"):
		choices.append({"text": "调整长桌常设用途（茶角 / 种子交换格）", "next_id": "spring_s08_switch_fixture"})
	choices.append({"text": "起身走走", "next_id": ""})
	return {"pages": [{"speaker": "narrator", "portrait": "", "text": intro}], "choices": choices}


static func _build_facility_duty_sign() -> Dictionary:
	var vr := preload("res://scripts/utils/valley_routines_service.gd")
	var duty: Dictionary = vr.get_today_station_duty(GameState)
	var duty_txt := "今日站台轮值：%s%s" % [str(duty.get("label", "周伯")), "（正是你的轮值日！）" if bool(duty.get("is_player_day", false)) else ""]
	if bool(GameState.public_facilities.get("zhoubo_duty_sign_rest", false)):
		duty_txt += "\n值班牌正温暖地亮着「休息中」那一面——这一站一直有人接着呢。"
	var choices: Array = []
	if vr.can_do_duty_shift(GameState):
		choices.append({"text": "完成本周轮值：擦拭站牌与失物格（+35G · 周伯友情+25）", "routine_action": "duty_tidy", "next_id": ""})
		choices.append({"text": "完成本周轮值：泡迎客热茶看守站台（+35G · 周伯友情+25）", "routine_action": "duty_tea", "next_id": ""})
	choices.append({"text": "先放着", "next_id": ""})
	return {"pages": [{"speaker": "narrator", "portrait": "", "text": duty_txt}], "choices": choices}


static func _build_facility_pickup_cubbies() -> Dictionary:
	var vr := preload("res://scripts/utils/valley_routines_service.gd")
	var choices: Array = []
	if not vr.is_standing_orders_unlocked(GameState):
		return {
			"pages": [{"speaker": "narrator", "portrait": "", "text": "一排整齐的小站木质代收格，阿速再也不用担心包裹扑空啦！完成秋季试单后会开启季节轮换署名订单。"}],
			"choices": []
		}
	var order: Dictionary = vr.ensure_weekly_standing_order(GameState)
	var desc := vr.get_order_status_line(GameState)
	if not bool(order.get("settled", false)):
		choices.append({"text": "装入 1 份「%s」" % str(order.get("primary_name", "")), "routine_action": "order_deliver", "next_id": ""})
		choices.append({"text": "用 1 份加工品/料理替代装入", "routine_action": "order_substitute", "next_id": ""})
		var min_p := int(ceil(float(int(order.get("target_qty", 3))) * 0.5))
		if int(order.get("delivered_qty", 0)) >= min_p:
			choices.append({"text": "协商减量提前结算（已装 %d 件）" % int(order.get("delivered_qty", 0)), "routine_action": "order_settle", "next_id": ""})
	choices.append({"text": "合上代收格", "next_id": ""})
	return {"pages": [{"speaker": "narrator", "portrait": "", "text": desc}], "choices": choices}


static func _build_facility_shared_album() -> Dictionary:
	var cat := preload("res://scripts/utils/story_event_catalog.gd")
	var summary: Dictionary = cat.get_year_journal_summary(GameState)
	var hl: Array = summary.get("highlights", [])
	var body := str(summary.get("summary_line", "沈墨装订的山谷共同画册，留着大家不同的回忆笔迹。"))
	if not hl.is_empty():
		body += "\n\n【手账摘录】\n· " + "\n· ".join(hl.slice(0, 6))
	var choices: Array = []
	if bool(summary.get("finale_done", false)) or bool(GameState.public_facilities.get("year_epilogue_photo", false)):
		choices.append({"text": "打开年度全员合影（可保存本地 PNG）", "open_year_photo": true, "next_id": ""})
	if GameState.is_story_event_completed("spring_s06_eaves_meal"):
		choices.append({"text": "重温「春季 · 屋檐下第一顿饭」演出", "play_cutscene": "spring_eaves_meal", "next_id": ""})
	if GameState.is_story_event_completed("summer_c2_03_lantern_wish"):
		choices.append({"text": "重温「夏季 · 镜湖河灯」演出", "play_cutscene": "summer_lanterns", "next_id": ""})
	if GameState.is_story_event_completed("autumn_c3_03_harvest_names"):
		choices.append({"text": "重温「秋季 · 写满名字的丰收箱」演出", "play_cutscene": "autumn_harvest", "next_id": ""})
	if GameState.is_story_event_completed("winter_c4_04_trial_train_finale"):
		choices.append({"text": "重温「冬季 · 试行班车到站」演出", "play_cutscene": "winter_trial_train", "next_id": ""})
	if bool(GameState.get_flag("wenjing_m4_done", false)):
		choices.append({"text": "翻开「星光山丘 · 写给文静的那一页」", "open_wenjing_epilogue": true, "next_id": ""})
	if not choices.is_empty():
		choices.append({"text": "合上画册", "next_id": ""})
	return {"pages": [{"speaker": "narrator", "portrait": "", "text": body}], "choices": choices}


static func _build_spring_s04_first_harvest() -> Dictionary:
	var has_crop := not GameState.find_first_unreserved_in_category("crop").is_empty()
	var harvested_once := GameState.total_harvests >= 1
	if not harvested_once and not has_crop:
		return {
			"pages": [
				{"speaker": "farmer", "portrait": "farmer", "text": "苗床里的春菜还在攒劲儿呢！等亲手收获第一份作物后，留 1 份拿来凑公共长桌的小饭吧。"},
			],
			"advance_story_event": {"id": "spring_s04_first_harvest", "step": "waiting_harvest"},
			"choices": []
		}
	var choices: Array = []
	if has_crop:
		choices.append({
			"text": "留 1 份当季作物凑公共长桌的小饭",
			"requires_any_crop": true,
			"consume_any_from": "crop",
			"advance_story_event": {"id": "spring_s04_first_harvest", "step": "done", "choice": "menu_ready", "completed": true, "delivered": true},
			"set_public_facility": {"key": "communal_table_stage", "value": 1},
			"next_id": "spring_s04_first_harvest_done",
		})
	choices.append({"text": "我先把作物整理好（记得留 1 份未保留的作物）", "advance_story_event": {"id": "spring_s04_first_harvest", "step": "waiting_harvest"}, "next_id": ""})
	return {
		"pages": [
			{"speaker": "farmer", "portrait": "farmer", "text": "哟，真种出来了！第一份收成最珍贵——留一份拿去凑公共长桌的小饭，剩下的放进出货箱换钱买下一轮种子。"},
			{"speaker": "grandma", "portrait": "grandma", "text": "只要交来一份菜，我这就把菜单写下来，明天屋檐下就支起备餐的小筐！"},
		],
		"choices": choices
	}


static func _build_summer_c2_02_second_repair() -> Dictionary:
	var first := str(GameState.public_facilities.get("summer_first_repair", "drainage_first"))
	var intro := "之前咱们先护住了水沟，临时雨棚也帮了好几天忙——今天把旧屋檐补修彻底吧！"
	if first == "eaves_first":
		intro = "之前咱们先护住了屋檐，临时木板路也派上了用场——今天把水沟彻底疏通吧！"
	return {
		"pages": [
			{"speaker": "farmer", "portrait": "farmer", "text": intro},
			{"speaker": "station_master", "portrait": "station_master", "text": "两处都修完以后，咱们顺手把雨天短路铺平，往后下雨出门就省事多啦。"},
		],
		"choices": [
			{"text": "一起收尾补修并铺通雨天短路", "advance_story_event": {"id": "summer_c2_02_second_repair", "step": "done", "choice": "completed", "completed": true, "delivered": true}, "set_public_facilities": {"summer_both_repaired": true, "rain_shortcut_open": true}, "next_id": "summer_c2_02_done"},
		]
	}


static func _build_autumn_c3_02_flexible_delivery() -> Dictionary:
	var contract := str(GameState.public_facilities.get("autumn_trial_contract", "mixed_crate"))
	var label := "混装箱"
	if contract == "fresh_veg":
		label = "当季鲜菜"
	elif contract == "artisan_jar":
		label = "果酱腌制品"
	return {
		"pages": [
			{"speaker": "farmer", "portrait": "farmer", "text": "这次的「%s」小试单，要是收成稍微差一点，也不用硬撑着停掉手头所有事。小城同意咱们灵活调整。" % label},
			{"speaker": "farmer", "portrait": "farmer", "text": "你想怎么完成这一班试单？"},
		],
		"choices": [
			{"text": "协商适当减量，保证品质稳当", "advance_story_event": {"id": "autumn_c3_02_flexible_delivery", "step": "done", "choice": "reduce_order", "completed": true, "delivered": true}, "set_public_facility": {"key": "autumn_delivery_mode", "value": "reduce_order"}, "next_id": "autumn_c3_02_done"},
			{"text": "用果酱或腌制品补足鲜菜差额", "advance_story_event": {"id": "autumn_c3_02_flexible_delivery", "step": "done", "choice": "artisan_substitute", "completed": true, "delivered": true}, "set_public_facility": {"key": "autumn_delivery_mode", "value": "artisan_substitute"}, "next_id": "autumn_c3_02_done"},
			{"text": "提前打招呼，顺延一班交付", "advance_story_event": {"id": "autumn_c3_02_flexible_delivery", "step": "done", "choice": "defer_shipment", "completed": true, "delivered": true}, "set_public_facility": {"key": "autumn_delivery_mode", "value": "defer_shipment"}, "next_id": "autumn_c3_02_done"},
		]
	}


static func _build_winter_c4_01_shuttle_prep() -> Dictionary:
	var pf: Dictionary = GameState.public_facilities
	var hammer_line := "阿锻已经带着工具去检查旧零件了。"
	if not str(pf.get("aduan_repaired_hammer", "")).is_empty():
		hammer_line = "阿锻带着那把修好的旧铜锤，把轨道连接件挨个敲查了一遍。"
	var comp_line := "伙伴也把这段时间的园艺笔记叠进了旅行袋。"
	if bool(pf.get("companion_study_notes_on_table", false)):
		comp_line = "伙伴也终于把那份外出学习的申请表放进了信封，准备跟班车一起出发。"
	return {
		"pages": [
			{"speaker": "station_master", "portrait": "station_master", "text": "试行班车的日子终于敲定了！%s %s" % [hammer_line, comp_line]},
			{"speaker": "station_master", "portrait": "station_master", "text": "梅婶正在厨房打包方便路上吃的饭盒。发车前你想先帮哪一边？"},
		],
		"choices": [
			{"text": "帮阿锻再复核一遍班车零件清单", "advance_story_event": {"id": "winter_c4_01_shuttle_prep", "step": "done", "choice": "check_parts_aduan", "completed": true, "delivered": true}, "set_public_facility": {"key": "winter_shuttle_prep", "value": "check_parts_aduan"}, "next_id": "winter_c4_01_done"},
			{"text": "帮梅婶把路上吃的饭盒与保温壶打包好", "advance_story_event": {"id": "winter_c4_01_shuttle_prep", "step": "done", "choice": "pack_lunch_mei", "completed": true, "delivered": true}, "set_public_facility": {"key": "winter_shuttle_prep", "value": "pack_lunch_mei"}, "next_id": "winter_c4_01_done"},
			{"text": "再确认一遍大家发车当天的轮值表", "advance_story_event": {"id": "winter_c4_01_shuttle_prep", "step": "done", "choice": "help_roster_neighbors", "completed": true, "delivered": true}, "set_public_facility": {"key": "winter_shuttle_prep", "value": "help_roster_neighbors"}, "next_id": "winter_c4_01_done"},
		]
	}


static func _build_winter_c4_02_shift_trust() -> Dictionary:
	var tea_callback := ""
	if bool(GameState.public_facilities.get("zhoubo_dayoff_active", false)):
		tea_callback = "上回您放心去溪流花谷喝了一下午茶，站台不是照样热热闹闹的嘛？"
	return {
		"pages": [
			{"speaker": "grandma", "portrait": "grandma", "text": "周伯还在站台门边来回踱步，总怕自己坐一趟车，回来就找不着钥匙。%s" % tea_callback},
			{"speaker": "grandma", "portrait": "grandma", "text": "咱们一起把值班牌翻到「休息中」那一面，告诉他这一站有人接着呢！"},
		],
		"choices": [
			{"text": "把周伯的值班牌翻到「休息面」", "advance_story_event": {"id": "winter_c4_02_shift_trust", "step": "done", "choice": "flipped_rest", "completed": true, "delivered": true}, "set_public_facility": {"key": "zhoubo_duty_sign_rest", "value": true}, "next_id": "winter_c4_02_done"},
		]
	}


static func _build_winter_c4_04_done() -> Dictionary:
	var cat := preload("res://scripts/utils/story_event_catalog.gd")
	var summary: Dictionary = cat.get_year_journal_summary(GameState)
	var w_choice := str(GameState.get_story_event_state("winter_c4_04_trial_train_finale").get("choice", ""))
	var epilogue := "列车稳稳驶出山谷，又在黄昏前把大家带回熟悉的站台。旧照片旁边，多了一张今年所有人的合影。"
	if w_choice == "stay_greet_next":
		epilogue = "你留在站台上朝车窗挥手，直到汽笛声散去。没过多久，风吹来下一位旅人的脚步——旧照片旁，多了一张属于今年的合影。"
	return {
		"pages": [
			{"speaker": "narrator", "portrait": "", "text": epilogue},
			{"speaker": "narrator", "portrait": "", "text": "《四季手账》第四章《这一站有人接》已记入纪念页（%d/%d 件山谷小事）。\n终章之后生活照常继续，所有未完成的支线与收集包都将完整保留。" % [int(summary.get("events_done", 0)), int(summary.get("events_total", 37))]},
		],
		"set_flags": {"chapter4_winter_completed": true},
		"add_npc_friendship": {"npc_id": "station_master", "points": 60},
		"add_coins": 120,
		"play_cutscene": "winter_trial_train",
		"choices": []
	}


static func _build_farmer_hub() -> Dictionary:
	var met := bool(GameState.get_flag("met_farmer", false))
	var pages: Array = []

	if not met:
		pages = [
			{
				"speaker": "farmer",
				"portrait": "farmer",
				"text": "你好呀，我是刚搬来照料东边农场的阿禾。这片四季农庄虽然不大，但泥土松软、阳光也足，正适合种点让人心里暖乎乎的东西。"
			},
			{
				"speaker": "farmer",
				"portrait": "farmer",
				"text": "只要按 E 播种、再浇水，作物会在你陪伴的时光里慢慢长大。要不要先领一份四色种子包？"
			}
		]
	else:
		pages = [
			{
				"speaker": "farmer",
				"portrait": "farmer",
				"text": "今天的田园也很有精神呢，{player_name}。苗床里的作物正等着你。"
			}
		]
		if GameState.get_npc_hearts("farmer") >= 2:
			pages.append({
				"speaker": "farmer",
				"portrait": "farmer",
				"text": "说起来，这块地我原本只打算自己慢慢折腾。现在倒好，每天都会想「{player_name}今天会种点什么」——有邻居一起盼着收成的感觉，真不错。"
			})

	var choices: Array = []
	if not bool(GameState.get_flag("got_farm_seeds", false)):
		choices.append({
			"text": "领取四色种子包",
			"next_id": "npc_farmer_seeds"
		})
	if GameState.is_farm_bundle_ready() and not bool(GameState.get_flag("farm_bundle_done", false)):
		choices.append({
			"text": "把四色丰收摆给阿禾看",
			"next_id": "npc_farmer_harvest"
		})
	choices.append({
		"text": "请教四季农事",
		"next_id": "npc_farmer_chat"
	})
	if GameState.is_story_event_completed("spring_s01_arrival") and not GameState.is_story_event_completed("spring_s02_three_plots") and not bool(GameState.get_flag("ahe_emergency_seeds_claimed", false)):
		choices.push_front({
			"text": "补领 4 袋防风草种子（新手限一次）",
			"claim_ahe_seeds": true,
			"next_id": ""
		})
	_prepend_spring_event_choice(choices, "farmer")

	return {
		"pages": pages,
		"set_flags": {"met_farmer": true},
		"give_tool": "shovel",
		"affection_delta": 0 if met else 1,
		"choices": choices
	}


static func _build_farmer_chat() -> Dictionary:
	var pages: Array = []
	match GameState.current_season:
		"summer":
			pages = [
				{
					"speaker": "farmer",
					"portrait": "farmer",
					"text": "夏天的作物长得最快，清晨浇一次水，傍晚就能看出叶片舒展了。"
				},
				{
					"speaker": "farmer",
					"portrait": "farmer",
					"text": "不过正午日头毒，你也要记得在树荫下歇一会儿。"
				}
			]
		"autumn":
			pages = [
				{
					"speaker": "farmer",
					"portrait": "farmer",
					"text": "秋天是农场最慷慨的时候，南瓜沉甸甸地趴在地里，向日葵也低下了金黄的脑袋。"
				},
				{
					"speaker": "farmer",
					"portrait": "farmer",
					"text": "收下来的每一颗果实，都是山谷给认真生活的人的礼物。"
				}
			]
		"winter":
			pages = [
				{
					"speaker": "farmer",
					"portrait": "farmer",
					"text": "冬天土地要休息，我们可以整理种子、修补篱笆，等来年春天再大干一场。"
				},
				{
					"speaker": "farmer",
					"portrait": "farmer",
					"text": "雪落在农场的木栅栏上，安静得像一幅画。"
				}
			]
		_:
			pages = [
				{
					"speaker": "farmer",
					"portrait": "farmer",
					"text": "春雨一落，土里的种子就像听见了起床铃。"
				},
				{
					"speaker": "farmer",
					"portrait": "farmer",
					"text": "等雨停了我们去看苗床，叶尖挂着的露水比宝石还好看。"
				}
			]

	return {
		"pages": _append_weather_flavor(pages, "farmer"),
		"choices": []
	}


static func _build_companion_yard_chat() -> Dictionary:
	var aff := GameState.affection
	var chat_choices := [
		{"text": "去樱树下看看今天的风", "next_id": ""}
	]
	if aff >= 8:
		return {
			"pages": [
				{
					"speaker": "companion",
					"portrait": "companion",
					"text": "以前觉得四季轮回不过是日历翻页，可现在一想到春樱、夏萤、秋叶和冬雪都有{player_name}陪在身边，连等待明天都变成了一件幸福的事。"
				},
				{
					"speaker": "companion",
					"portrait": "companion",
					"text": "要是走累了，我们随时去樱树下的木长椅并肩坐一会儿吧，什么都不用做就很美好。"
				}
			],
			"choices": chat_choices
		}
	elif aff >= 4:
		return {
			"pages": [
				{
					"speaker": "companion",
					"portrait": "companion",
					"text": "最近梅婶和杏儿见了我总笑眯眯地提起你，看来{player_name}已经彻底融入我们这座小山谷啦。"
				},
				{
					"speaker": "companion",
					"portrait": "companion",
					"text": "等凑齐了花茶和点心，我们就在院子里办一场热热闹闹的茶话会吧！"
				}
			],
			"choices": chat_choices
		}
	return {
		"pages": [
			{
				"speaker": "companion",
				"portrait": "companion",
				"text": "在这里不用赶时间，听听水声、看看云，就是「{game_title}」最棒的节奏。"
			},
			{
				"speaker": "companion",
				"portrait": "companion",
				"text": "要是在溪流花谷采到好看的山野花，或者遇到了村里的大家，都可以回来跟我分享哦。"
			}
		],
		"choices": chat_choices
	}


static func _build_story_midnight_goodnight() -> Dictionary:
	var is_first := not bool(GameState.get_flag("seen_midnight_goodnight", false))
	var pages: Array = [
		{
			"speaker": "枕边手记 · 凌晨两点的晚安",
			"portrait": "",
			"text": "我男朋友有一次困得连晚安都打错了，还在跟我说他不困。"
		},
		{
			"speaker": "枕边手记 · 凌晨两点的晚安",
			"portrait": "",
			"text": "那天快凌晨两点，我们原本只是打电话说说白天的事，后来聊到小时候，越扯越远。他的声音慢慢低下去，我讲完一件事，要等好几秒才能听见他应声。"
		},
		{
			"speaker": "枕边手记 · 凌晨两点的晚安",
			"portrait": "",
			"text": "我问：“你是不是睡着了？”\n“没有，你说。”\n又过了一会儿，电话那头突然“咚”的一声。“怎么了？”“手机砸脸上了。”"
		},
		{
			"speaker": "枕边手记 · 凌晨两点的晚安",
			"portrait": "",
			"text": "我笑得不行，让他赶紧睡。他却还惦记着：“你刚才是不是有件事没说完？”\n我说没有了，明天讲。他反复确认了两遍，才肯挂电话。"
		},
		{
			"speaker": "枕边手记 · 凌晨两点的晚安",
			"portrait": "",
			"text": "挂断以后我反而有点难过。明明喜欢我，明明已经累成这样，怎么还要撑着陪我？好像谁先说了晚安，谁就少喜欢一点似的。"
		},
		{
			"speaker": "枕边手记 · 凌晨两点的晚安",
			"portrait": "",
			"text": "第二天我跟他说，以后困了就直接睡，别再硬撑。聊天又不是赶末班车，错过今晚就没有下一班了。\n他说：“我怕你还想说话。”\n我说：“那我留着明天说啊。难道我们明天不见了？”"
		},
		{
			"speaker": "枕边手记 · 凌晨两点的晚安",
			"portrait": "",
			"text": "他笑了一下，后来再困，果然会老实承认。有时刚发来一句“我有点困”，后面还跟着一串打错的字。我让他去睡，他说好，隔天早上起床又来找我，把昨晚没听完的那半截故事接上。"
		},
		{
			"speaker": "枕边手记 · 凌晨两点的晚安",
			"portrait": "",
			"text": "我越来越喜欢这种感觉。"
		}
	]
	if bool(GameState.get_flag("met_companion", false)):
		pages.append({
			"speaker": "companion",
			"portrait": "companion",
			"text": "困了就安心去睡，{player_name}——聊天又不是赶末班车。明天早上醒来，我还在山谷里等着，把昨晚没听完的那半截故事接上呢。"
		})
	else:
		pages.append({
			"speaker": "player",
			"portrait": "player",
			"text": "“难道我们明天不见了？”读完这页手记，连夜色都跟着温柔起来。明天太阳升起时，所有未完的故事都会继续。"
		})
	return {
		"pages": pages,
		"set_flags": {"seen_midnight_goodnight": true},
		"affection_delta": 2 if is_first else 0,
		"choices": []
	}

static func _build_bench_four_seasons_promise() -> Dictionary:
	var is_first := not bool(GameState.get_flag("season_promise_made", false))
	var season_scene := "漫天纷飞的粉白春樱花瓣掠过肩头"
	match GameState.current_season:
		"summer":
			season_scene = "盛夏温柔的穿林晚风与点点流萤萦绕在身畔"
		"autumn":
			season_scene = "染满枫红与暖金的秋日斜阳静静洒在木长椅上"
		"winter":
			season_scene = "晶莹的冬雪静静飘落在树梢，两人并肩依偎的掌心格外温暖"

	return {
		"pages": [
			{
				"speaker": "narrator",
				"portrait": "",
				"text": "%s。刚刚结束茶话会的{player_name}与{companion_name}并肩坐在老樱树下的长椅上，远望宁静的山谷。" % season_scene
			},
			{
				"speaker": "companion",
				"portrait": "companion",
				"text": "周伯的旧明信片记录了山谷的过去，而从今天起，这里的春天赏樱、夏天听溪、秋天拾叶、冬日看雪……我都想和你一起慢慢走过。"
			},
			{
				"speaker": "companion",
				"portrait": "companion",
				"text": "拉钩约定好了哦，{player_name}——往后的岁岁四季，我们都要在「{game_title}」常相伴。"
			}
		],
		"set_flags": {"sunset_bench_seen": true, "season_promise_made": true},
		"affection_delta": 3 if is_first else 0,
		"choices": []
	}


static func _build_station_master_hub() -> Dictionary:
	var met := bool(GameState.get_flag("met_station_master", false))
	var pages: Array = []
	var node_flags: Dictionary = {}
	var node_aff := 0

	if not met:
		pages = [
			{
				"speaker": "station_master",
				"portrait": "station_master",
				"text": "哟，这不是刚乘早班车来的{player_name}吗？我是看守这座林间小站的周伯，欢迎你安家落户呀！"
			},
			{
				"speaker": "station_master",
				"portrait": "station_master",
				"text": "小站虽不大，却藏着整座山谷几十年的老故事。不赶时间的话，陪老头子聊两句？"
			}
		]
		node_flags = {"met_station_master": true}
		node_aff = 1
	else:
		pages = [
			{
				"speaker": "station_master",
				"portrait": "station_master",
				"text": "呵呵，是{player_name}呀！今天{season_name}的风吹在身上舒坦吧？站台这边一切平安。"
			}
		]
		if GameState.get_npc_hearts("station_master") >= 2:
			pages.append({
				"speaker": "station_master",
				"portrait": "station_master",
				"text": "说来也怪，老头子守了这么多年站台，最近听到你的脚步声就知道是你——像自家的孩子回家一样。候车亭的茶壶一直给你温着呢。"
			})

	var choices: Array = []
	if not bool(GameState.get_flag("got_postcard", false)):
		choices.append({
			"text": "听周伯讲老站台的故事",
			"next_id": "npc_station_master_postcard"
		})
	choices.append({
		"text": "聊聊{season_name}的山谷风景",
		"next_id": "npc_station_master_season_" + GameState.current_season
	})
	choices.append({
		"text": "聊聊山谷里的街坊邻里",
		"next_id": "npc_station_master_chat"
	})
	if GameState.is_story_event_completed("spring_s08_table_future"):
		choices.append({
			"text": "调整公共长桌常设角落（茶角 / 种子交换格）",
			"next_id": "spring_s08_switch_fixture"
		})
	var insert_at := 1 if (not bool(GameState.get_flag("got_postcard", false)) and choices.size() > 0) else 0
	var sm_tmp: Array = []
	_prepend_spring_event_choice(sm_tmp, "station_master")
	for ev_ch in sm_tmp:
		choices.insert(insert_at, ev_ch)

	return {
		"pages": pages,
		"set_flags": node_flags,
		"affection_delta": node_aff,
		"choices": choices
	}


static func _build_florist_hub() -> Dictionary:
	var met := bool(GameState.get_flag("met_florist", false))
	var pages: Array = []
	var node_flags: Dictionary = {}
	var node_aff := 0

	if not met:
		pages = [
			{
				"speaker": "florist",
				"portrait": "florist",
				"text": "呀，你好呀！你就是{companion_name}一直念叨的新朋友{player_name}吧？我是照看溪流花谷的花匠杏儿！"
			},
			{
				"speaker": "florist",
				"portrait": "florist",
				"text": "我最擅长用山谷里的鲜花调配花草茶啦，闻一口就能把旅途的疲惫统统吹跑哦！"
			}
		]
		node_flags = {"met_florist": true}
		node_aff = 1
	else:
		pages = [
			{
				"speaker": "florist",
				"portrait": "florist",
				"text": "{player_name}来花谷散步啦！今天{season_name}的花草长得可精神了，快来看看！"
			}
		]
		if GameState.get_npc_hearts("florist") >= 2:
			pages.append({
				"speaker": "florist",
				"portrait": "florist",
				"text": "对了，我留了一小束{season_name}的花在花棚里，用麻绳扎好了——就是给常来陪我说说话的人留的。别客气，拿回去吧。"
			})

	if GameState.current_scene_id in ["mei_home", "xing_home"]:
		pages[0 if met else 1].text = GameState.FamilyVisits.greeting(GameState, "florist")
	elif GameState.current_scene_id == "market_seeds":
		var seedling := GameState.get_story_event_state("shop_seedling")
		var line := "我从花谷捎来几粒向日葵籽。窗边还空着一个小盆，你来帮我浇第一遍水，好不好？晚上八点，来集市西北找我和外婆喝茶呀。"
		if not seedling.is_empty():
			line = "今天刚浇过，先别再浇啦。给根也留点透气的地方。" if int(seedling.step) == GameState.get_absolute_day() else "你那一盆最早探头。你不在的时候，我替它把盆转了半圈。"
		pages[0 if met else 1].text = line
	var choices: Array = []
	if not bool(GameState.get_flag("got_floral_tea", false)):
		if GameState.get_item_count("wildflower") >= 2:
			choices.append({
				"text": "递上两朵山野花，请杏儿调配花草茶",
				"consume_item": {"id": "wildflower", "amount": 2},
				"give_item": {"id": "floral_tea", "amount": 1},
				"set_flags": {"got_floral_tea": true},
				"affection_delta": 1,
				"next_id": "npc_florist_tea_from_flowers"
			})
		choices.append({
			"text": "帮杏儿给花苗浇水换取花草茶",
			"give_item": {"id": "floral_tea", "amount": 1},
			"set_flags": {"got_floral_tea": true},
			"affection_delta": 1,
			"next_id": "npc_florist_tea_from_watering"
		})
	choices.append({
		"text": "聊聊{season_name}的山谷风景",
		"next_id": "npc_florist_season_" + GameState.current_season
	})
	choices.append({
		"text": "请教杏儿打理花圃的小秘诀",
		"next_id": "npc_florist_chat"
	})
	var fl_idx := 1 if (not bool(GameState.get_flag("got_floral_tea", false)) and choices.size() > 0) else 0
	var fl_tmp: Array = []
	_prepend_spring_event_choice(fl_tmp, "florist")
	for ev_ch in fl_tmp:
		choices.insert(fl_idx, ev_ch)

	return {
		"pages": pages,
		"set_flags": node_flags,
		"affection_delta": node_aff,
		"choices": choices
	}


static func _build_painter_hub() -> Dictionary:
	var met := bool(GameState.get_flag("met_painter", false))
	var pages: Array = []
	var node_flags: Dictionary = {}
	var node_aff := 0

	if not met:
		pages = [
			{
				"speaker": "painter",
				"portrait": "painter",
				"text": "嘘……你看溪水映着云影的这一块颜色，是不是很安静？你好，{player_name}，我是来山谷写生的画师沈墨。"
			},
			{
				"speaker": "painter",
				"portrait": "painter",
				"text": "我打算把「{game_title}」春夏秋冬的四季变换全都收进画册里，最近正想参考些山谷过去的老照片或明信片呢。"
			}
		]
		node_flags = {"met_painter": true}
		node_aff = 1
	else:
		pages = [
			{
				"speaker": "painter",
				"portrait": "painter",
				"text": "又见面了，{player_name}。{season_name}溪桥边的光线每天都不一样，怎么画都画不够。"
			}
		]
		if GameState.get_npc_hearts("painter") >= 2:
			pages.append({
				"speaker": "painter",
				"portrait": "painter",
				"text": "别动——就这个角度。你站在桥头看水的时候，整个人比风景还安静。这幅我要留着，不卖。"
			})

	if GameState.current_scene_id == "stream_valley" and GameState.current_weather == "rainy":
		var sketch := preload("res://scripts/world/valley_journal.gd").entry(1)
		var line := "瞧，桥柱上的白漆刚好没进水里。雨停后去西岸的青石阶看看，最下面那一级也刻着一道线。我的画纸放在对岸温室里。"
		if not sketch.is_empty():
			line = "你画的那只燕子，涨水时飞得更高了。" if sketch.get("choice") == "0" else "你标的红线还在。今天我把画架往岸上挪了两步。"
		pages.append({"speaker": "painter", "portrait": "painter", "text": line})

	var choices: Array = []
	if bool(GameState.get_flag("got_postcard", false)) and not bool(GameState.get_flag("got_sketch", false)):
		choices.append({
			"text": "给沈墨看老站台的旧明信片",
			"give_item": {"id": "season_sketch", "amount": 1},
			"set_flags": {"got_sketch": true},
			"affection_delta": 1,
			"next_id": "npc_painter_sketch_gift"
		})
	choices.append({
		"text": "聊聊{season_name}的山谷风景",
		"next_id": "npc_painter_season_" + GameState.current_season
	})
	choices.append({
		"text": "看看沈墨画板上的风景草稿",
		"next_id": "npc_painter_chat"
	})
	_prepend_spring_event_choice(choices, "painter")

	return {
		"pages": pages,
		"set_flags": node_flags,
		"affection_delta": node_aff,
		"choices": choices
	}


static func _build_grandma_hub() -> Dictionary:
	var met := bool(GameState.get_flag("met_grandma", false))
	var pages: Array = []
	var node_flags: Dictionary = {}
	var node_aff := 0

	if not met:
		pages = [
			{
				"speaker": "grandma",
				"portrait": "grandma",
				"text": "哎哟，这就是新搬来的{player_name}吧？快让梅婶瞧瞧，真是个精神讨喜的好孩子！"
			},
			{
				"speaker": "grandma",
				"portrait": "grandma",
				"text": "我住在集市西北的红瓦屋，白天常在庭院照看果木和烤炉，平时最爱琢磨配茶的小点心。要是有好花茶，咱们就能凑一桌下午茶喽！"
			}
		]
		node_flags = {"met_grandma": true}
		node_aff = 1
	else:
		pages = [
			{
				"speaker": "grandma",
				"portrait": "grandma",
				"text": "来啦，{player_name}！闻见院子里的烘焙香了吧？今天{season_name}天气正好，多在院里坐坐。"
			}
		]
		if GameState.get_npc_hearts("grandma") >= 2:
			pages.append({
				"speaker": "grandma",
				"portrait": "grandma",
				"text": "我给你留了块最酥的蜂蜜茶点，就放在炉边那只蓝花小碟里——别跟别人说啊，梅婶偏心你。"
			})

	if GameState.current_scene_id in ["mei_home", "xing_home"]:
		pages[0 if met else 1].text = GameState.FamilyVisits.greeting(GameState, "grandma")
	elif GameState.current_scene_id == "market_bakery":
		var post := str(GameState.get_npc_current_location("grandma").get("post", ""))
		var greeting := "第一炉刚好。你听，面包凉下来的时候，外皮还会噼噼啪啪地响。晚上八点，来集市西北的樱桃树旁喝茶吧。"
		var memory := GameState.get_story_event_state("bakery_first_taste")
		if post == "handover":
			greeting = "掌柜，手上的粉先拍干净！上回你一接班，连取货单上都是白手印。"
		elif not memory.is_empty() and int(memory.get("step", 0)) < GameState.get_absolute_day():
			greeting = "左边那包是你的。趁还脆，先咬一口再跟我说话。" if memory.get("choice") == "crust" else "你那只碗我拿热水烫过了。面包掰小些，等汤浸到一半就捞起来。"
		elif GameState.current_weather in ["rainy", "thunderstorm"]:
			greeting = "袖口都湿了。过来，离炉子近些，等雨小了再走。"
		elif post == "shelf":
			greeting = "最底下一层给孩子们留着。他们踮起脚也够不到上面那排。"
		elif post == "oven":
			greeting = "再等一小会儿。面包底敲着空空响，才算烤透了。"
		pages[0 if met else 1].text = greeting
	elif met and GameState.current_scene_id != "cottage_yard":
		pages[0].text = "来得巧，{player_name}。帮我尝尝这壶茶，配蜂蜜点心会不会太甜？"
	var choices: Array = []
	if GameState.get_item_count("floral_tea") >= 1 and not bool(GameState.get_flag("got_pastry", false)):
		choices.append({
			"text": "送上清香花草茶请梅婶品尝",
			"consume_item": {"id": "floral_tea", "amount": 1},
			"give_item": {"id": "honey_pastry", "amount": 1},
			"set_flags": {"got_pastry": true},
			"affection_delta": 1,
			"next_id": "npc_grandma_pastry_gift"
		})
	choices.append({
		"text": "聊聊{season_name}的山谷风景",
		"next_id": "npc_grandma_season_" + GameState.current_season
	})
	choices.append({
		"text": "听梅婶聊聊烘焙与庭院日常",
		"next_id": "npc_grandma_chat"
	})
	_prepend_spring_event_choice(choices, "grandma")

	return {
		"pages": pages,
		"set_flags": node_flags,
		"affection_delta": node_aff,
		"choices": choices
	}


static func _append_weather_flavor(pages: Array, role_key: String) -> Array:
	var w := GameState.current_weather
	if not (w in ["overcast", "rainy", "thunderstorm", "light_snow", "heavy_snow"]):
		return pages

	var out := pages.duplicate(true)
	var extra_text := ""
	match role_key:
		"companion":
			match w:
				"overcast":
					extra_text = "今天虽然是阴天，薄薄的云影飘在草地上反而格外温柔。走吧，{player_name}，趁着微凉的风我们再去山谷转转！"
				"rainy":
					extra_text = "淅淅沥沥开始下雨了呢……来，站近一点，我们共撑这把木柄伞并肩听雨声敲打树叶，空气里全是湿润好闻的青草香。"
				"thunderstorm":
					extra_text = "呀，远处响起雷声，这场雷阵雨下得好急！快随我躲进小屋屋檐下避避雨吧，{player_name}，我去给你倒杯热腾腾的花草茶暖暖身子。"
				"light_snow":
					extra_text = "看呀，天空中飘起细细的小雪花了！{player_name}，雪花落在肩头轻轻化开的样子好浪漫呢。"
				"heavy_snow":
					extra_text = "这场大雪下得好密呀！快把围巾围紧一点，{player_name}，我们回小屋炉火旁或者去篝火边暖暖手吧。"
		"station_master":
			match w:
				"overcast":
					extra_text = "今儿个阴天云层厚，山风带着凉气，我已经把候车亭的挡风木窗关紧了一半，坐那儿歇脚正合适。"
				"rainy":
					extra_text = "下雨天站台石板湿漉漉的，我刚把候车亭屋檐下的黄铜提灯擦亮挂高，冒雨赶路也能一眼望见暖光。"
				"thunderstorm":
					extra_text = "听听这阵远山滚雷！雷阵雨天山路滑，老头子刚巡检完站台排水沟和提灯，你也在候车亭屋檐下避避雨再走吧！"
				"light_snow":
					extra_text = "飘小雪喽！我把站台台阶上的薄霜扫了一遍，候车亭里备着热茶呢。"
				"heavy_snow":
					extra_text = "大雪纷飞的日子铁轨上最需要留神，好在山谷风雪再大，小站的暖灯也会一直为你亮着。"
		"florist":
			match w:
				"overcast":
					extra_text = "阴天没有烈日晒着，花瓣上的水珠能留一整天，正是给花圃松土修枝的好时候呢！"
				"rainy":
					extra_text = "嘻嘻，这场细雨下得真及时！雨水把每一片花叶都洗得晶亮翠绿，花苗们喝饱了春雨，连我都省下挑水浇花的力气啦。"
				"thunderstorm":
					extra_text = "轰隆隆的雷阵雨来得真快！幸好我已经给娇嫩的花苗支起了防雨布，{player_name}快进花棚屋檐下歇会儿，别淋湿啦！"
				"light_snow":
					extra_text = "下小雪了呢！细碎的雪花挂在耐寒的花枝上，像撒了一层亮晶晶的糖霜！"
				"heavy_snow":
					extra_text = "好大的雪呀！我赶紧给花圃搭好了挡风草帘，等雪晴了花儿们又会开得漂漂亮亮。"
		"painter":
			match w:
				"overcast":
					extra_text = "阴天柔和的天光把生硬的阴影都化开了，你看远山一层层浮动的云影，最适合调出沉静的灰蓝水彩。"
				"rainy":
					extra_text = "细雨如烟，南边的镜湖和溪桥全都笼在雨雾与涟漪里。撑着伞画一幅烟雨镜湖，比晴天多了几分水墨画的留白韵味。"
				"thunderstorm":
					extra_text = "雷阵雨翻涌的乌云与偶尔掠过天际的电光太震撼了！我先把画夹收进凉亭屋檐下避雨，等雨过天晴再画湿润发亮的山谷。"
				"light_snow":
					extra_text = "稀疏的小雪让整个山谷多了一层轻纱般的银白留白，连画纸上的青绿都显得更清透了。"
				"heavy_snow":
					extra_text = "漫天飞雪把远山和屋顶都绘成了素雅的水墨雪景，这般壮阔的雪色可遇不可求啊！"
		"grandma":
			match w:
				"overcast":
					extra_text = "阴天风里带点潮气，我往烤炉里多添了两块果木柴，暖烘烘的奶香飘满院子才舒坦哟。"
				"rainy":
					extra_text = "外头正下着雨呢，泥路湿滑可得慢些走。快进廊下擦擦肩头的雨水，喝口热茶暖暖手！"
				"thunderstorm":
					extra_text = "外头雷阵雨下得正紧，雷声一阵接一阵的！好孩子别急着赶路，快留在屋檐下避避雷雨，尝块梅婶刚温好的热茶点！"
				"light_snow":
					extra_text = "外头飘着小雪花呢，进屋前拍拍肩上的雪，梅婶炉子上正温着桂花热奶呢！"
				"heavy_snow":
					extra_text = "这么大的雪天，出门可要多穿两件衣裳！快来尝块刚出炉的蜂蜜茶点暖暖胃。"
		"farmer":
			match w:
				"overcast":
					extra_text = "阴天的光线柔和，正适合给苗床松松土。作物不会晒蔫，我也能慢慢干活。"
				"rainy":
					extra_text = "下雨天不用挑水啦！雨水会把每片叶子洗得发亮，不过你走路可要当心泥地打滑。"
				"thunderstorm":
					extra_text = "雷阵雨来得急，先去屋檐下避一避吧。等雷声远了，泥土会冒出特别好闻的清香。"
				"light_snow":
					extra_text = "飘小雪了，瑞雪兆丰年呢！不过别忘了给浇过水的苗床多照看几眼。"
				"heavy_snow":
					extra_text = "哇，好大的雪！快回温暖的橡树小屋睡个好觉，睡到明天清晨作物照样会稳稳成长哦。"
	if not extra_text.is_empty():
		out.append({
			"speaker": role_key,
			"portrait": role_key,
			"text": extra_text,
		})
	return out


static func _build_scenic_bench_story(story_id: String) -> Dictionary:
	var flag_name := "seen_" + story_id
	# The bench latches nothing itself: this node effect sets the flag when the
	# vignette is actually completed, so an Esc abort still pays the affection on
	# the next visit instead of losing it forever.
	var met := bool(GameState.get_flag("met_companion", false))
	var w := GameState.current_weather

	var scene_desc := ""
	var comp_line := ""
	var solo_line := ""

	match story_id:
		"bench_woods_glade":
			match w:
				"overcast":
					scene_desc = "{season_name}的阴天薄雾轻笼微风松林，四座覆苔石灯笼在幽静林间泛着柔和暖光，木栈道旁草木清香沁人心脾。"
				"rainy":
					scene_desc = "{season_name}细雨沙沙穿过层叠林叶，雨珠顺着覆苔石灯笼滴落石板，激起一圈圈细碎清亮的水花。"
				"thunderstorm":
					scene_desc = "{season_name}雷阵雨掠过松林树冠，远山滚过低沉雷鸣，浓密树荫与石灯笼的暖黄微光在雨幕中撑起一方安稳角落。"
				_:
					scene_desc = "{season_name}晴朗的阳光穿过微风松林的枝叶缝隙，洒在覆苔石灯笼与石板空地上，光斑随林风轻轻摇晃。"
			comp_line = "听着松林里的风声和灯笼边的动静，总觉得时间都慢下来了呢，{player_name}。"
			solo_line = "微风松林真安静啊……坐在石灯笼旁深呼吸一口，整个人都放松下来了。"

		"bench_starlight_hill":
			match w:
				"overcast":
					scene_desc = "站在{season_name}星光山丘的高地露台上，{weather_name}流淌的云影掠过整座山谷，八角凉亭的飞檐在柔光下格外清朗。"
				"rainy":
					scene_desc = "{season_name}绵绵细雨轻拂星光山丘，从观景凉亭旁远眺，整座山谷与橡树小屋的红瓦屋顶都笼在温柔烟雨中。"
				"thunderstorm":
					scene_desc = "{season_name}雷阵雨翻涌在星光山丘天际，躲进八角观景凉亭宽大的屋檐下听急雨敲瓦、看远处电光掠过山脊，别有一番安心。"
				_:
					scene_desc = "{season_name}晴空万里，从星光山丘的石砌露台与八角凉亭凭栏远眺，金灿灿的阳光铺满整座山谷。"
			comp_line = "从星光山丘往下看，连我们常去的庭院和溪桥都变得小小的好可爱！等夜里天晴了，我再约{player_name}来这儿数星星。"
			solo_line = "原来站在高处俯瞰整座山谷是这种感觉，视野真开阔！"

		"bench_mirror_lake":
			match w:
				"overcast":
					scene_desc = "{season_name}阴天的云朵低垂在镜湖浅滩上方，平静的湖水宛如一面温润的青灰铜镜，静静映着木栈桥与岸边花草。"
				"rainy":
					scene_desc = "{season_name}淅沥雨丝落在镜湖浅滩宽阔的水面上，成百上千圈涟漪在木栈桥与汀步石畔交织荡漾。"
				"thunderstorm":
					scene_desc = "{season_name}雷阵雨激起镜湖满池银白水花，退到北岸凉亭屋檐下望去，急雨拍打木栈桥的声音格外痛快清亮。"
				_:
					scene_desc = "{season_name}晴光跃动在镜湖浅滩波光粼粼的湖面上，清风拂过木栈桥与浅滩汀步石，水声潺潺悦耳。"
			comp_line = "不管是晴天映着蓝天，还是雨天泛起涟漪，只要和{player_name}坐在镜湖边看水波，心情就会变得像湖水一样清澈呢。"
			solo_line = "湖面泛着细碎的水光，沿着木栈桥和汀步石散步真是太惬意了。"

		"bench_windmill_market":
			match w:
				"overcast":
					scene_desc = "{season_name}阴天的凉风稳稳吹动四叶大风车吱呀旋转，风车集市石板广场边的果蔬花摊与麦浪散发着质朴田园气息。"
				"rainy":
					scene_desc = "{season_name}细雨润湿了风车集市的石板广场，红白条纹遮阳篷滴落晶亮水珠，远处麦田在雨雾里泛着柔和金绿光泽。"
				"thunderstorm":
					scene_desc = "{season_name}雷阵雨带着劲风吹得大风车欢快飞转，躲在集市摊位的宽敞遮阳篷屋檐下听雷声滚过麦田，暖意融融。"
				_:
					scene_desc = "{season_name}晴朗微风中，高大的四叶田园风车悠然转动，集市广场的红白摊位与东南角金黄麦田在阳光下生机勃勃。"
			comp_line = "大风车一转起来，整座集市广场都热闹起来啦！等麦子熟透的时候，我们再来买新磨的面粉请梅婶烤点心吧，{player_name}。"
			solo_line = "看着大风车慢悠悠旋转，听着麦浪沙沙作响，这就是梦想中的田园集市呀。"
		"bench_tiny_city":
			scene_desc = "坐在晴空微缩小镇街角的木长椅上，斑马线旁穿梭巴士轻巧礼让行人，咖啡与烘焙面包的暖香随微风飘过红砖街区。"
			comp_line = "偶尔和{player_name}从宁静的山谷搭车来小镇逛逛橱窗、喝杯热咖啡，就像小小的周末约会一样开心呢。"
			solo_line = "整洁可爱的微缩小镇街景真让人放松，连过往小车都会礼貌停下来打招呼。"

		"bench_tiny_ski":
			scene_desc = "云顶滑雪场的长椅覆着松软白雪，远处登山缆车悠悠升向山巅，红蓝回转旗门在阳光雪坡上映出鲜亮色彩。"
			comp_line = "看{player_name}从雪道上飞驰下来的样子太耀眼啦！滑累了我们就靠在一起喝口热牛奶暖暖手吧。"
			solo_line = "清冽纯净的高山雪风迎面吹来，整片银白雪坡尽收眼底。"

	var pages: Array = [
		{
			"speaker": "narrator",
			"portrait": "",
			"text": scene_desc,
		}
	]
	if met:
		pages.append({
			"speaker": "companion",
			"portrait": "companion",
			"text": comp_line,
		})
	else:
		pages.append({
			"speaker": "player",
			"portrait": "player",
			"text": solo_line,
		})

	var bench_choices: Array = []
	if story_id == "bench_starlight_hill" and bool(GameState.get_flag("wenjing_m4_done", false)):
		bench_choices.append({"text": "翻开星光山丘的隐藏信笺", "open_wenjing_epilogue": true, "next_id": ""})
		bench_choices.append({"text": "就静静坐一会儿", "next_id": ""})
	return {
		"pages": pages,
		"set_flags": {flag_name: true},
		"affection_delta": 1,
		"choices": bench_choices,
	}


static func _market_seed_bundle_items() -> Array:
	var out: Array = []
	for cid in GameState.MARKET_CROP_ORDER:
		out.append({"id": cid + "_seed", "amount": 1})
	return out


static func _build_facility_shipping_crate() -> Dictionary:
	var free_claimed := bool(GameState.get_flag("got_market_starter_seeds", false))
	var choices: Array = [
		{
			"text": "一键出售背包中多余的农产、矿石与山货换取金币",
			"sell_surplus": true,
			"next_id": "facility_crate_sold"
		},
		{
			"text": "放入今日出货箱（明早日结并计入「出货达人」委托）",
			"ship_surplus": true,
			"next_id": ""
		}
	]
	if not free_claimed:
		choices.append({
			"text": "【首次免费】领取集市七彩种子礼包（7 种新作物种子各 1）",
			"give_items": _market_seed_bundle_items(),
			"set_flags": {"got_market_starter_seeds": true},
			"next_id": "facility_crate_seeds_ok"
		})
	else:
		choices.append({
			"text": "花费 15 金币补购集市七彩种子礼包（7 种新作物种子各 1）",
			"spend_coins": 15,
			"give_items": _market_seed_bundle_items(),
			"next_id": "facility_crate_seeds_ok"
		})
	choices.append({"text": "先不整理了", "next_id": ""})
	return {
		"pages": [
			{
				"speaker": "narrator",
				"portrait": "",
				"text": "【田园出货与补给木箱】当前持有金币：%d。可将丰收作物、鱼获、矿石与山货一键换算金币（纪念信物、种子与山野花会自动保留）。" % GameState.coins
			}
		],
		"choices": choices
	}


static func _build_facility_anvil() -> Dictionary:
	var choices: Array = [
		{
			"text": "锻造「精锻工匠徽章」（消耗 木材×2 + 黑铁矿×2）",
			"consume_items": [{"id": "wood", "amount": 2}, {"id": "iron_ore", "amount": 2}],
			"give_item": {"id": "artisan_toolset", "amount": 1},
			# The forge is its own interactable, so _story_npc_id() fell back to the
			# companion and the same craft credited the wrong NPC. Credit the smith.
			"add_npc_friendship": {"npc_id": "blacksmith", "points": 25},
			"next_id": "facility_anvil_done"
		},
		{
			"text": "锻造「星辉矿晶提灯」（消耗 蓝晶宝石×1 + 金矿石×1）",
			"consume_items": [{"id": "crystal_gem", "amount": 1}, {"id": "gold_ore", "amount": 1}],
			"give_item": {"id": "starlight_lantern", "amount": 1},
			"add_npc_friendship": {"npc_id": "blacksmith", "points": 50},
			"next_id": "facility_anvil_done"
		},
		{
			"text": "拼制「手作木艺礼盒」（消耗 木材×3）",
			"consume_items": [{"id": "wood", "amount": 3}],
			"give_item": {"id": "town_crate_gift", "amount": 1},
			"next_id": "facility_anvil_done"
		},
		{"text": "离开铁砧台", "next_id": ""}
	]
	return {
		"pages": [
			{
				"speaker": "narrator",
				"portrait": "",
				"text": "【风车集市·铁匠锻造台】炉火正旺！收集微风松林与星光山丘的木材、铁矿与晶石即可亲手打造纪念器物。"
			}
		],
		"choices": choices
	}


static func _build_facility_stove() -> Dictionary:
	var choices: Array = [
		{
			"text": "烹制「香煎太阳蛋」（消耗 鸡蛋×1 + 鲜牛奶×1）",
			"consume_items": [{"id": "egg", "amount": 1}, {"id": "milk", "amount": 1}],
			"give_item": {"id": "fried_egg", "amount": 1},
			"next_id": "facility_stove_done"
		},
		{
			"text": "熬制「鲜菇奶香浓汤」（消耗 荧光蓝菇×1 + 松林红菇×1 + 鲜牛奶×1）",
			"consume_items": [
				{"id": "mushroom_blue", "amount": 1},
				{"id": "mushroom_red", "amount": 1},
				{"id": "milk", "amount": 1}
			],
			"give_item": {"id": "mushroom_stew", "amount": 1},
			"next_id": "facility_stove_done"
		},
		{"text": "稍后再下厨", "next_id": ""}
	]
	return {
		"pages": [
			{
				"speaker": "narrator",
				"portrait": "",
				"text": "【橡树小屋·田园料理餐桌】用牧场新鲜收集的鸡蛋、牛奶与森林蘑菇即可烹制暖心家常菜。"
			}
		],
		"choices": choices
	}


static func _build_facility_wardrobe() -> Dictionary:
	var choices: Array = [
		{
			"text": "换回「经典田园四向外观」",
			"set_appearance": {"style": "classic", "hair": GameState.player_hair_style},
			"next_id": "facility_wardrobe_done"
		}
	]
	for hair_id in GameState.SUNNYSIDE_HAIRS:
		var h_label := str(GameState.HAIR_NAMES.get(hair_id, hair_id))
		choices.append({
			"text": "切换像素小人风造型 · %s" % h_label,
			"set_appearance": {"style": "sunnyside", "hair": hair_id},
			"next_id": "facility_wardrobe_done"
		})
	return {
		"pages": [
			{
				"speaker": "narrator",
				"portrait": "",
				"text": "【橡木换装衣橱】这里整齐挂着经典旅装与 6 款像素小人风手工发型，今天想换哪一身出门？"
			}
		],
		"choices": choices
	}


static func _build_blacksmith_hub() -> Dictionary:
	var met := bool(GameState.get_flag("met_blacksmith", false))
	var res_bs := {
		"pages": [
			{
				"speaker": "blacksmith",
				"portrait": "blacksmith",
				"text": _seasonal_weather_greeting("blacksmith", "嘿，{player_name}！我是看管集市炉台与风车齿轮的铁匠阿锻！要是去微风松林矿洞采到了黑铁矿、金矿或蓝晶，随时借用我身旁的铁砧开锤！")
			}
		],
		"set_flags": {"met_blacksmith": true},
		"give_tool": "pickaxe",
		"affection_delta": 1 if not met else 0,
		"choices": [
			{"text": "现在就使用铁匠锻造台", "next_id": "facility_anvil"},
			{"text": "回见，阿锻！", "next_id": ""}
		]
	}
	if GameState.current_scene_id == "smith_loft":
		res_bs.pages[0].text = "在家里就别叫我师傅了。你看桌上那匹小马，右耳朵比左边短了一点儿。"
		if GameState.is_story_event_completed("loft_ribbon"):
			res_bs.pages[0].text = "有人问我，为什么不多刻几匹。哪有两块木头长着一样的纹路呢？"
		res_bs.choices = [{"text": "早点休息，阿锻。", "next_id": ""}]
	elif GameState.current_scene_id == "market_smithy" and met:
		res_bs.pages[0].text = "听，锤子落下去，余音拖得长，铁里就没有裂纹。要试试左边的铁砧吗？" if GameState.clock_minutes < 720 else "一上午都盯着炉子，眼睛发花。你站远一点儿，我要淬火啦。"
	var bs_tmp: Array = []
	_prepend_spring_event_choice(bs_tmp, "blacksmith")
	for ev_ch in bs_tmp:
		(res_bs["choices"] as Array).insert(1, ev_ch)
	return res_bs


static func _build_angler_hub() -> Dictionary:
	var met := bool(GameState.get_flag("met_angler", false))
	var extra_gift: Dictionary = {}
	if not met:
		extra_gift = {"id": "fish", "amount": 1}
	var res := {
		"pages": [
			{
				"speaker": "angler",
				"portrait": "angler",
				"text": _seasonal_weather_greeting("angler", "嘘——轻点脚步，溪流花谷和南边镜湖的水波下全是大肥鱼。看见水面上亮晶晶的波光了吗？走过去按 [E] 就能抛竿垂钓，还能在镜湖乘圆舟去湖心寻宝呢！（这是给你的见面礼：鲜鱼×1）")
			}
		],
		"set_flags": {"met_angler": true},
		"give_tool": "rod",
		"affection_delta": 1 if not met else 0,
		"choices": []
	}
	_prepend_spring_event_choice(res["choices"], "angler")
	if not extra_gift.is_empty():
		res["give_item"] = extra_gift
	return res


static func _build_lumberjack_hub() -> Dictionary:
	var met := bool(GameState.get_flag("met_lumberjack", false))
	var res := {
		"pages": [
			{
				"speaker": "lumberjack",
				"portrait": "lumberjack",
				"text": _seasonal_weather_greeting("lumberjack", "哈哈，松林里的空气最养人！我是樵夫兼木匠阿木，林子里的小松树都能砍伐取材。想扩建农舍、建造温室筒仓或挑选家居摆件，随时找我开张木匠工坊！（见面礼：木材×2）")
			}
		],
		"set_flags": {"met_lumberjack": true},
		"give_tool": "axe",
		"affection_delta": 1 if not met else 0,
		"choices": [
			{"text": "打开木匠工坊（房屋扩建 / 农场建筑 / 家具商店）", "open_carpenter": true, "next_id": ""},
			{"text": "先去林子里逛逛", "next_id": ""}
		]
	}
	_prepend_spring_event_choice(res["choices"], "lumberjack")
	if not met:
		res["give_item"] = {"id": "wood", "amount": 2}
	return res


static func _build_goblin_hub() -> Dictionary:
	var met := bool(GameState.get_flag("met_goblin", false))
	var choices: Array = [
		{
			"text": "用 松林红菇×2 兑换 小麦种子×2 + 甜菜种子×1 + 16 金币",
			"consume_items": [{"id": "mushroom_red", "amount": 2}],
			"give_items": [{"id": "wheat_seed", "amount": 2}, {"id": "beetroot_seed", "amount": 1}],
			"add_coins": 16,
			"next_id": "npc_goblin_thanks"
		},
		{
			"text": "用 荧光蓝菇×1 兑换 花椰菜种子×2 + 14 金币",
			"consume_items": [{"id": "mushroom_blue", "amount": 1}],
			"give_items": [{"id": "cauliflower_seed", "amount": 2}],
			"add_coins": 14,
			"next_id": "npc_goblin_thanks"
		},
		{"text": "先去林子里采点蘑菇再来", "next_id": ""}
	]
	_prepend_spring_event_choice(choices, "goblin")
	return {
		"pages": [
			{
				"speaker": "goblin",
				"portrait": "goblin",
				"text": _seasonal_weather_greeting("goblin", "咕噜噜～别怕别怕，我是研究发光菌子的友善蘑菇商咕噜！要是你在林间采到了红菇或蓝菇，我拿私藏的稀有种子和亮金币跟你换！")
			}
		],
		"set_flags": {"met_goblin": true},
		"affection_delta": 1 if not met else 0,
		"choices": choices
	}


static func _build_skeleton_spar_win() -> Dictionary:
	var paid_before := bool(GameState.get_flag("won_skeleton_spar", false))
	return {
		"pages": [
			{"speaker": "skeleton", "portrait": "skeleton", "text": "咔咔咔，好利落的剑招！骨头架子都活动舒坦啦！"},
			{"speaker": "skeleton", "portrait": "skeleton", "text": "下次有空再来陪我过招呀！" if paid_before else "这颗矿洞深处攒下的蓝晶宝石和零花金币送给你，下次有空再来陪我过招呀！"}
		],
		"give_item": {} if paid_before else {"id": "crystal_gem", "amount": 1},
		"add_coins": 0 if paid_before else 15,
		"affection_delta": 0 if paid_before else 2,
		"set_flags": {"won_skeleton_spar": true},
		"choices": []
	}


static func _build_skeleton_hub() -> Dictionary:
	var met := bool(GameState.get_flag("met_skeleton", false))
	var res_sk := {
		"pages": [
			{
				"speaker": "skeleton",
				"portrait": "skeleton",
				"text": _seasonal_weather_greeting("skeleton", "咔咔！欢迎来到松林古矿洞口！我是守矿陪练咔咔，平时一个人在洞口待着可闷啦——要不要拿练习木剑跟我来场无伤友谊切磋？赢了送你蓝晶宝石！")
			}
		],
		"set_flags": {"met_skeleton": true},
		"give_tool": "sword",
		"affection_delta": 1 if not met else 0,
		"choices": [
			{"text": "来吧咔咔！开启 3 击木剑友谊切磋！", "next_id": "npc_skeleton_spar_start"},
			{"text": "我先采几块矿石热热身", "next_id": ""}
		]
	}
	var sk_tmp: Array = []
	_prepend_spring_event_choice(sk_tmp, "skeleton")
	for ev_ch in sk_tmp:
		(res_sk["choices"] as Array).insert(1, ev_ch)
	return res_sk


static func _build_city_grocer_hub() -> Dictionary:
	var met := bool(GameState.get_flag("met_city_grocer", false))
	var choices: Array = [
		{
			# Must stay above ITEM_SELL_PRICES["city_coffee"] (15): a cheaper shelf
			# price turned the shipping crate into an unlimited coin faucet.
			"text": "购买「晴空手冲咖啡」×1（18 金币）",
			"spend_coins": 18,
			"give_item": {"id": "city_coffee", "amount": 1},
			"next_id": "npc_city_grocer_bought"
		},
		{
			# Above ITEM_SELL_PRICES["milk_tea"] (18) to prevent arbitrage.
			"text": "购买「桂花珍珠奶茶」×1（55 金币）",
			"spend_coins": 55,
			"give_item": {"id": "milk_tea", "amount": 1},
			"next_id": "npc_city_grocer_bought"
		},
		{
			"text": "购买「小麦+甜菜+土豆种子组合」（10 金币）",
			"spend_coins": 10,
			"give_items": [
				{"id": "wheat_seed", "amount": 1},
				{"id": "beetroot_seed", "amount": 1},
				{"id": "potato_seed", "amount": 1}
			],
			"next_id": "npc_city_grocer_bought"
		},
		{
			"text": "购买「花椰菜+甘蓝+防风草+樱桃萝卜种子组合」（12 金币）",
			"spend_coins": 12,
			"give_items": [
				{"id": "cauliflower_seed", "amount": 1},
				{"id": "kale_seed", "amount": 1},
				{"id": "parsnip_seed", "amount": 1},
				{"id": "radish_seed", "amount": 1}
			],
			"next_id": "npc_city_grocer_bought"
		},
		{"text": "随便逛逛橱窗", "next_id": ""}
	]
	_prepend_spring_event_choice(choices, "city_grocer")
	return {
		"pages": [
			{
				"speaker": "city_grocer",
				"portrait": "city_grocer",
				"text": _seasonal_weather_greeting("city_grocer", "欢迎光临晴空微缩小镇杂货铺！我是店长小城，当前你持有 %d 金币——刚萃好的手冲咖啡和精选菜园种子今天都有现货哦！" % GameState.coins)
			}
		],
		"set_flags": {"met_city_grocer": true},
		"affection_delta": 1 if not met else 0,
		"choices": choices
	}


static func _build_city_courier_hub() -> Dictionary:
	var met := bool(GameState.get_flag("met_city_courier", false))
	# One paid delivery per day: every order paid 35 coins with no cap while the
	# cheapest ingredients cost ~12, so standing here was the fastest money faucet
	# in the game (3 wood per crate is renewable without limit).
	var order_day := "%d_%s_%d" % [GameState.current_year, GameState.current_season, GameState.current_day]
	var delivered_today := str(GameState.get_flag("courier_order_day", "")) == order_day
	var choices: Array = []
	if delivered_today:
		choices.append({"text": "今天的订单都已经送完了，明天再来吧", "next_id": ""})
	else:
		choices = [
			{
				"text": "交付「手作木艺礼盒×1」（立得 35 金币 + 好感 +2）",
				"consume_items": [{"id": "town_crate_gift", "amount": 1}],
				"add_coins": 35,
				"affection_delta": 2,
				"set_flags": {"completed_courier_order": true, "courier_order_day": order_day},
				"next_id": "npc_city_courier_delivered"
			},
			{
				"text": "交付「小麦×1 + 鲜鱼×1」城乡鲜食单（立得 35 金币 + 好感 +2）",
				"consume_items": [{"id": "wheat", "amount": 1}, {"id": "fish", "amount": 1}],
				"add_coins": 35,
				"affection_delta": 2,
				"set_flags": {"completed_courier_order": true, "courier_order_day": order_day},
				"next_id": "npc_city_courier_delivered"
			},
			{
				"text": "交付「胡萝卜×1 + 鲜牛奶×1」田园营养单（立得 35 金币 + 好感 +2）",
				"consume_items": [{"id": "carrot", "amount": 1}, {"id": "milk", "amount": 1}],
				"add_coins": 35,
				"affection_delta": 2,
				"set_flags": {"completed_courier_order": true, "courier_order_day": order_day},
				"next_id": "npc_city_courier_delivered"
			},
			{"text": "等凑齐货品再来交单", "next_id": ""}
		]
	var page_text := "嘀嘀——晴空速递员阿速随时待命！城里居民正求购山谷手作木艺礼盒与新鲜农牧特产，交一单立结 35 金币！"
	if delivered_today:
		page_text = "今天的货单都送完啦，明天还会有新的订单。送件人也要记得吃口热饭哦！"
	_prepend_spring_event_choice(choices, "city_courier")
	return {
		"pages": [
			{
				"speaker": "city_courier",
				"portrait": "city_courier",
				"text": _seasonal_weather_greeting("city_courier", page_text)
			}
		],
		"set_flags": {"met_city_courier": true},
		"affection_delta": 1 if not met else 0,
		"choices": choices
	}


static func _build_yeti_hub() -> Dictionary:
	var met := bool(GameState.get_flag("met_yeti", false))
	var rec_text := "尚未留下滑降纪录"
	if GameState.best_ski_time > 0.0:
		rec_text = "当前最佳纪录 %.1f 秒" % GameState.best_ski_time
	var choices: Array = [
		{"text": "立即站上起点开启「云顶回转滑雪挑战」！", "next_id": "npc_yeti_race_go"}
	]
	if GameState.best_ski_time > 0.0 and GameState.best_ski_time <= 25.0 and not bool(GameState.get_flag("got_alpine_ski_medal", false)):
		choices.append({
			"text": "【达标领奖】领取「云顶雪绒奖章」！",
			"next_id": "npc_yeti_medal_award"
		})
	choices.append({"text": "先在山顶看看雪景", "next_id": ""})
	var yt_tmp: Array = []
	_prepend_spring_event_choice(yt_tmp, "yeti")
	for ev_ch in yt_tmp:
		choices.insert(1, ev_ch)
	return {
		"pages": [
			{
				"speaker": "yeti",
				"portrait": "yeti",
				"text": _seasonal_weather_greeting("yeti", "呼噜噜～欢迎登上云顶滑雪场！我是这片雪坡的守护教练白团（%s）。穿过 6 道红蓝回转旗门并在 25 秒内冲线，我就把珍藏的雪绒奖章颁给你！" % rec_text)
			}
		],
		"set_flags": {"met_yeti": true},
		"affection_delta": 1 if not met else 0,
		"choices": choices
	}


static func _build_companion_heart_2() -> Dictionary:
	return {
		"pages": [
			{
				"speaker": "narrator",
				"portrait": "",
				"text": "傍晚的橡树小屋庭院被晚霞染成蜜色。{companion_name}抱着一只小竹篮，站在篱笆边等你回来。"
			},
			{
				"speaker": "companion",
				"portrait": "companion",
				"text": "今天路过花谷时采的，想着你刚搬来，屋里空空的，放一束花会暖和一点。"
			},
			{
				"speaker": "companion",
				"portrait": "companion",
				"text": "别急着道谢啦……以后在庭院忙到忘记吃饭的时候，记得也给自己留一点花香。"
			}
		],
		"choices": [
			{
				"text": "收下花束，认真道谢（好感 +3）",
				"give_item": {"id": "wildflower", "amount": 1},
				"affection_delta": 3,
				"add_npc_friendship": {"npc_id": "companion", "points": 30},
				"set_flags": {"companion_heart_2_seen": true},
				"next_id": ""
			}
		]
	}


static func _build_companion_heart_4() -> Dictionary:
	return {
		"pages": [
			{
				"speaker": "narrator",
				"portrait": "",
				"text": "庭院木长椅上，{companion_name}正望着远处山谷的晚霞发呆。夕阳把两个人的影子拉得很长。"
			},
			{
				"speaker": "companion",
				"portrait": "companion",
				"text": "我小时候总以为，长大后会坐上那班车去很远的地方。后来才发现，真正想留下的地方，其实就在这片山谷里。"
			},
			{
				"speaker": "companion",
				"portrait": "companion",
				"text": "所以……{player_name}，你愿意把这里当成家，也把我当成家人一样吗？"
			}
		],
		"choices": [
			{
				"text": "当然，这里就是我们的家（好感 +5）",
				"affection_delta": 5,
				"add_npc_friendship": {"npc_id": "companion", "points": 60},
				"set_flags": {"companion_heart_4_seen": true},
				"next_id": ""
			},
			{
				"text": "先一起把农场经营好吧（好感 +2）",
				"affection_delta": 2,
				"add_npc_friendship": {"npc_id": "companion", "points": 25},
				"set_flags": {"companion_heart_4_seen": true},
				"next_id": ""
			}
		]
	}


static func _build_companion_heart_6() -> Dictionary:
	return {
		"pages": [
			{
				"speaker": "narrator",
				"portrait": "",
				"text": "夜深了，庭院里只留下虫鸣与一盏暖黄的小灯。{companion_name}把一杯热茶递到你手里。"
			},
			{
				"speaker": "companion",
				"portrait": "companion",
				"text": "谢谢你今天也平安回来。农场、矿洞、湖边……不管去哪里，只要最后回到这里就好。"
			},
			{
				"speaker": "companion",
				"portrait": "companion",
				"text": "等春天再来的时候，我们在花树下拍一张合照吧。我想把它挂在客厅最显眼的地方。"
			}
		],
		"choices": [
			{
				"text": "握住她的手，约定春天（好感 +8）",
				"affection_delta": 8,
				"add_npc_friendship": {"npc_id": "companion", "points": 100},
				"set_flags": {"companion_heart_6_seen": true},
				"next_id": ""
			}
		]
	}


static func _build_companion_heart_8() -> Dictionary:
	return {
		"pages": [
			{"speaker": "narrator", "portrait": "", "text": "星光山丘的微风掠过漫天繁星。{companion_name}轻轻靠在栏杆上，望着山谷里零星亮起的暖灯。"},
			{"speaker": "companion", "portrait": "companion", "text": "你还记得刚下火车那天吗？那时候我还以为你只会短暂停留。没想到如今，这整片山谷都因为你变得鲜活起来。"},
			{"speaker": "companion", "portrait": "companion", "text": "……如果有一天你想递给我一束花，或者一枚星光戒指，我一定不会犹豫的。"}
		],
		"set_flags": {"companion_heart_8_seen": true},
		"choices": [
			{"text": "轻声约定一起看遍未来的四季（友情 +120）", "affection_delta": 10, "add_npc_friendship": {"npc_id": "companion", "points": 120}, "set_flags": {"companion_heart_8_seen": true}, "next_id": ""}
		]
	}


static func _build_companion_wedding() -> Dictionary:
	return {
		"pages": [
			{"speaker": "narrator", "portrait": "", "text": "钟声在林间小站清脆回响，全村的伙伴们齐聚花树下，为你们撒下漫天金色花瓣。"},
			{"speaker": "companion", "portrait": "companion", "text": "从今天起，橡树小屋的早茶、晚风、春夏秋冬，我都想与你一同分享。欢迎回家，我最爱的人。"}
		],
		"give_item": {"id": "floral_tea", "amount": 2},
		"choices": []
	}


static func _build_blacksmith_heart_4() -> Dictionary:
	return {
		"pages": [
			{"speaker": "blacksmith", "portrait": "blacksmith", "text": "哈哈，{player_name}！难得看炉火这么旺，给你瞧瞧我年轻时淬炼的第一块好铁锭。"},
			{"speaker": "blacksmith", "portrait": "blacksmith", "text": "收下这两块精炼铁锭，别客气！真正的好农夫和好铁匠，都是靠耐心磨出来的。"}
		],
		"give_item": {"id": "iron_bar", "amount": 2},
		"set_flags": {"blacksmith_heart_4_seen": true},
		"choices": []
	}


static func _build_florist_heart_4() -> Dictionary:
	return {
		"pages": [
			{"speaker": "florist", "portrait": "florist", "text": "溪谷的风最适合催开野花啦！谢谢你一直这么照顾花草，这束「心意花束」是我亲手扎的，送给你留念或转送心上人都好。"}
		],
		"give_item": {"id": "flower_bouquet", "amount": 1},
		"set_flags": {"florist_heart_4_seen": true},
		"choices": []
	}


static func _build_angler_heart_4() -> Dictionary:
	return {
		"pages": [
			{"speaker": "angler", "portrait": "angler", "text": "嘿，小友，你现在可是连镜湖大鲈鱼都敬佩的钓手咯！这几份秘制鱼饵送你，去挑战传说鱼王吧！"}
		],
		"give_item": {"id": "bait", "amount": 5},
		"set_flags": {"angler_heart_4_seen": true},
		"choices": []
	}


static func _build_farmer_heart_4() -> Dictionary:
	return {
		"pages": [
			{"speaker": "farmer", "portrait": "farmer", "text": "这阵子多亏了你把庭院照顾得生机勃勃！这两袋珍藏的草莓种子送给你，春天种下一定大丰收！"}
		],
		"give_item": {"id": "strawberry_seed", "amount": 2},
		"set_flags": {"farmer_heart_4_seen": true},
		"choices": []
	}


static func _build_wenjing_hub() -> Dictionary:
	var bank := preload("res://scripts/utils/npc_dialogue_bank.gd")
	var seed_n := int(GameState.current_day) + int(GameState.get_npc_hearts("wenjing")) * 3
	var greet: String = bank.get_context_daily_line("wenjing", GameState, seed_n)
	var hearts: int = GameState.get_npc_hearts("wenjing")
	var m1 := bool(GameState.get_flag("wenjing_m1_done", false))
	var m2 := bool(GameState.get_flag("wenjing_m2_done", false))
	var m3 := bool(GameState.get_flag("wenjing_m3_done", false))
	var m4 := bool(GameState.get_flag("wenjing_m4_done", false))
	var choices: Array = []

	if not m1:
		choices.append({"text": "和穿裙子的她打个招呼（初遇）", "next_id": "wenjing_m1_mirror_lake"})
	elif not m2 and hearts >= 2:
		choices.append({"text": "听她聊聊风里的桂花与梧桐", "next_id": "wenjing_m2_nanjing_wutong"})
	elif not m3 and hearts >= 4:
		if GameState.get_item_count("milk_tea") >= 1:
			choices.append({
				"text": "递给她一杯温热的桂花珍珠奶茶",
				"consume_item": {"id": "milk_tea", "amount": 1},
				"next_id": "wenjing_m3_milk_tea_cherish",
			})
		else:
			choices.append({"text": "问她今天想喝点什么甜的", "next_id": "wenjing_m3_need_milk_tea"})
	elif not m4 and hearts >= 6:
		if GameState.current_scene_id == "starlight_hill":
			choices.append({"text": "和她一起翻开手账最藏着的那一页", "next_id": "wenjing_m4_starlight_page"})
		else:
			choices.append({"text": "问她晚上要去哪里看星星", "next_id": "wenjing_m4_invite_hill"})

	if GameState.current_scene_id in ["mirror_lake", "starlight_hill"]:
		choices.append({
			"text": "陪她并肩坐一会儿（不耗时间 · 体力 +25）",
			"wenjing_sit_together": true,
			"next_id": "wenjing_sit_together_scene",
		})
	if m4:
		choices.append({"text": "翻开给文静的星光尾声", "open_wenjing_epilogue": true, "next_id": ""})
		choices.append({"text": "重看星光山丘过场演出", "play_cutscene": "wenjing_starlight", "next_id": ""})
	choices.append({"text": "随便聊聊今天的小事", "next_id": "wenjing_daily_chat"})
	choices.append({"text": "待会儿再来陪你（按 G 可送礼物）", "next_id": ""})
	return {
		"pages": [{"speaker": "wenjing", "portrait": "wenjing", "text": greet}],
		"set_flags": {"met_wenjing": true},
		"choices": choices,
	}


static func _build_wenjing_daily_chat() -> Dictionary:
	var lines: Array[String] = [
		"我最喜欢裙摆转起来的声音啦，还有吸管戳开珍珠奶茶封膜的那一声「噗」——超治愈！",
		"如果以后有机会，我想再沿着种满梧桐的长街慢慢走一次，不看地图、也不赶时间。",
		"有人总笑我挑甜度挑得认真，可半糖去冰温热——刚刚好就像刚刚好的日子呀。",
		"今天有没有遇到什么让你嘴角上扬的小事？讲给我听，我记在手账背面！",
	]
	var pick := lines[posmod(int(GameState.current_day) + int(GameState.clock_minutes / 60), lines.size())]
	return {
		"pages": [{"speaker": "wenjing", "portrait": "wenjing", "text": pick}],
		"choices": []
	}


static func _build_wenjing_sit_together_scene() -> Dictionary:
	var on_hill := GameState.current_scene_id == "starlight_hill"
	var text := "星光山丘的草坪很安静，她轻轻把裙摆收拢在身旁，和你并肩数着山谷里亮起的灯火。时间好像真的停了一小会儿。" if on_hill else "镜湖浅滩的风带着淡淡水汽，两人并肩坐着看波光晃动，谁也没有催着起身，只觉得整个人都轻盈了下来。"
	return {
		"pages": [
			{"speaker": "narrator", "portrait": "", "text": text},
			{"speaker": "wenjing", "portrait": "wenjing", "text": "呼……什么都不做、就这么吹一会儿风，也很开心呀。且行且珍惜嘛！"},
		],
		"choices": []
	}


static func _gated_story_or_pending(event_id: String, speaker: String, ready_node: Dictionary) -> Dictionary:
	var cat := preload("res://scripts/utils/story_event_catalog.gd")
	var gate: Dictionary = cat.evaluate_event_gate(event_id, GameState)
	if bool(gate.get("ok", true)):
		return ready_node
	var missing_arr: Array = gate.get("missing", [])
	var reason := ""
	if not missing_arr.is_empty():
		var parts: Array[String] = []
		for m in missing_arr:
			parts.append(str(m))
		reason = "、".join(parts)
	else:
		reason = str(gate.get("summary", "再准备一下吧"))
	return {
		"pages": [
			{"speaker": speaker, "portrait": speaker, "text": "不急着现在开场，还差一点准备：%s。备齐了再来找我吧！" % reason}
		],
		"choices": [
			{"text": "好，我先去准备", "next_id": ""}
		]
	}


static func _build_spring_s06_eaves_meal() -> Dictionary:
	var role := str(GameState.get_story_event_state("spring_s05_duty_roster").get("choice", "veggies"))
	var confirm_choice: Dictionary = {
		"text": "好呀，今天就在屋檐下开饭！",
		"advance_story_event": {"id": "spring_s06_eaves_meal", "step": "done", "choice": "dined_together", "completed": true, "delivered": true},
		"set_public_facility": {"key": "communal_table_stage", "value": 2},
		"add_npc_friendship": {"npc_id": "station_master", "points": 45},
		"next_id": "spring_s06_eaves_meal_done",
	}
	if role == "timber":
		confirm_choice["consume_item"] = {"id": "wood", "amount": 4}
	elif role == "river_fresh":
		confirm_choice["consume_any_from"] = "fish"
	else:
		confirm_choice["consume_any_from"] = "crop"
	return _gated_story_or_pending("spring_s06_eaves_meal", "grandma", {
		"pages": [
			{"speaker": "grandma", "portrait": "grandma", "text": "热汤已经端上来啦，周伯、阿禾和你的伙伴都在屋檐下留了座。现在就一起吃这顿小饭吗？"},
		],
		"choices": [
			confirm_choice,
			{"text": "今天还有农活，另约一天吧", "advance_story_event": {"id": "spring_s06_eaves_meal", "step": "rescheduled"}, "next_id": ""},
		]
	})
