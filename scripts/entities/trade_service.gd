extends Area2D

const PROMPTS := {
	"tools": "使用铁砧 · 购买或升级工具",
	"fire": "看看炉火",
	"hopper": "查看淬火槽",
	"seeds": "翻开种子簿 · 选购种子",
	"tray": "照看窗边的育苗盘",
	"stock": "查看本季种子与价格",
	"horse": "看看没上色的小木马",
	"bed": "看看星纹被角",
	"apron": "看围裙上的补丁",
	"street": "推门回到风车集市",
	"down": "下楼回铁匠铺",
}
const TOOLS := preload("res://scenes/ui/tool_shop.tscn")
const SEEDS := preload("res://scenes/ui/seed_shop.tscn")
@export var action: String


func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	monitoring = false
	var hit := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 10
	hit.shape = shape
	add_child(hit)


static func home_visit() -> bool:
	return GameState.clock_minutes >= 1140 and GameState.clock_minutes < 1320 and GameState.get_npc_current_location("blacksmith").scene == "smith_loft"


func get_interaction_prompt() -> String:
	match action:
		"up":
			return "上楼拜访阿锻" if home_visit() else "轻敲阁楼门 · 19:00–22:00"
		"horse":
			var record := GameState.get_story_event_state("loft_ribbon")
			if not record.is_empty():
				return "看看新刻的小马" if int(record.step) < GameState.get_absolute_day() else "看看系上缎带的小木马"
		"tray":
			if GameState.is_story_event_completed("shop_seedling"):
				return "看看你照料的向日葵"
	return PROMPTS.get(action, "")


func interact(player: Node2D) -> void:
	if not is_instance_valid(player) or GameState.has_open_modal() or get_tree().paused or SceneManager.is_transitioning or DialogueManager.is_active:
		return
	if player.is_sitting or player.is_lying_in_bed or player.is_boating or player.is_skiing:
		return
	match action:
		"street":
			SceneManager.transition_to("windmill_market", "FromSmithy" if GameState.current_scene_id == "market_smithy" else "FromSeeds")
		"up":
			if home_visit():
				SceneManager.transition_to("smith_loft")
			else:
				var line := "晚七点到十点，我在楼上给木马上色。想来就敲门，别把楼下的煤灰带上来。"
				if GameState.is_festival_today():
					line = "今天去过节啦。门上的马蹄铁替我看家，改天再来坐坐！"
				DialogueManager.show_monologue(line, "楼梯口的木牌")
		"down":
			SceneManager.transition_to("market_smithy", "FromLoft")
		"tools", "seeds":
			var shop := (TOOLS if action == "tools" else SEEDS).instantiate()
			if action == "tools":
				player.play_tool_action("hammer", 0.35)
			get_tree().current_scene.add_child(shop)
			shop.open_shop()
			AudioManager.play_sfx("ui_click")
		"fire":
			var repaired := not str(GameState.public_facilities.get("aduan_repaired_hammer", "")).is_empty()
			var line := "炉边挂着一把旧铜锤。木柄磨得发亮，只有锤头还裹着软布。"
			if repaired:
				line = "旧铜锤已经拆了裹布。锤柄上刻了两道并排的小印子，阿锻说那是一起修好它的两个人。"
			DialogueManager.show_monologue(line, "炉边的旧锤")
		"hopper":
			DialogueManager.show_monologue("水面倒映着一扇阁楼窗。槽沿搁着一小截木头，已经能看出两只尖耳朵。", "淬火槽")
		"horse":
			var memory := GameState.get_story_event_state("loft_ribbon")
			if not memory.is_empty() and int(memory.step) < GameState.get_absolute_day():
				DialogueManager.show_monologue("桌上又多了一匹小马，这回两只耳朵一样高了。\n「系着缎带的那匹，今天已经摆在林间小站候车室的左窗台上了。」", "木马")
			elif not memory.is_empty():
				var color := "麦穗黄" if memory.choice == "gold" else "星夜蓝"
				DialogueManager.show_monologue("小马脖子上的%s缎带打了个歪歪的结。底座多了一行小字。\n「选颜色的人，%s。」" % [color, GameState.player_name], "窗前的木马")
			elif home_visit():
				DialogueManager.start_story("loft_horse")
			else:
				DialogueManager.show_monologue("阿锻已经收起了刻刀。下次趁他在家，问问这匹小马的事吧。", "木马")
		"bed":
			DialogueManager.show_monologue("被角缝着几颗歪歪扭扭的星星。线脚一颗比一颗细，最后那颗仔细看才发现是枚马蹄铁。", "星纹被")
		"apron":
			DialogueManager.show_monologue("厚围裙上叠着三块补丁。最小的口袋里，一支削得只剩指节长的铅笔还套着铜帽。", "工作围裙")
		"stock":
			var offers := PackedStringArray()
			for crop in GameState.get_seed_shop_stock():
				if crop.in_season:
					offers.append("%s %dG" % [crop.name, crop.price])
				if offers.size() >= 4:
					break
			var note := "这季的菜种暂时缺货。庭院温室里，别的季节的种子也能种。" if offers.is_empty() else "、".join(offers)
			DialogueManager.show_monologue(note, "杏儿的选种笺 · " + GameState.get_season_name())
		"tray":
			var memory := GameState.get_story_event_state("shop_seedling")
			var line := "你替杏儿浇透了靠窗的小盆，插上一块写着自己名字的木签。明天再来看看吧。"
			if memory.is_empty():
				GameState.advance_story_event("shop_seedling", str(GameState.get_absolute_day()), "sunflower", true)
			elif GameState.get_absolute_day() > int(memory.step):
				line = "两片新叶顶开了种皮。木签下面添了一行小字。\n「%s，今天这盆已经会跟着太阳转了。——杏儿」" % GameState.player_name
			else:
				line = "土还是湿的。小小的种子在土里安静地吸着水。"
			DialogueManager.show_monologue(line, "窗边的育苗盘")


func _draw() -> void:
	if action in ["street", "down"]:
		var arrow := PackedVector2Array([Vector2(-5,-23), Vector2(0,-20), Vector2(5,-23)])
		draw_polyline(arrow, Color("733b22"), 3)
		draw_polyline(arrow, Color("ffdf8c"), 1.4)
