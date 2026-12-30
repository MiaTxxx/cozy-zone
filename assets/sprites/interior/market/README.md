# 集市室内美术

这组原创像素风素材使用 ImageGen 生成。原图保留透明边距和绘制细节，由 Godot 运行时合成。

- `mill.png` 和 `bakery.png` 映射到 320 × 192 世界坐标。人物和交互点不在底图内。调整门垫、柜台、炉口或磨盘时，同步检查 `scripts/world/market_interior.gd` 的碰撞与 `scripts/entities/workshop_route.gd` 的行走折点。
- `service.png` 透明图集按阅读顺序放置脆边、热汤、麦袋和花架。裁切范围见 `scripts/world/market_carpentry.gd`。餐盘和便条跟随柜台排序，角色可以从柜台后经过。
- `resources/shaders/workshop.gdshader` 负责磨轮、炉火、窗外天气和光照。更换底图需要复查窗框、轮轴与地板光斑的范围。

用 `godot --path . --windowed --resolution 1280x720 -s res://tools/playtest_market_life.gd` 查看换班和次日雨天的实机截图，保存在 `.godot/living-*.png`。

## 铁匠铺、种子铺和阁楼

- `smithy.png`、`seed.png` 和 `loft.png` 共用 320 × 192 坐标。工作点、碰撞、炉火及个人故事标记由 `scripts/world/trade_room.gd` 管理。
- `facades.png` 左侧为铁匠铺，右侧为种子铺。门的位置决定交互和屋顶遮挡。调整门口请同步检查集市场景、生成器和回街出生点。
- [生成提示词](trade-prompts.md)保留四幅原图的制作说明。运行 `tools/playtest_trade_rooms.gd` 可查看白天开店、夜访阁楼和次日小站的截图。

## 樱桃树下的两户人家

- `neighbors.png` 左边为梅婶家，右边为杏儿家。图集由 `scripts/entities/house_door.gd` 取样。地图上的花窗屋在西，红瓦屋在东。
- `mei_home.png`、`xing_home.png` 使用 320 × 192 场景坐标。茶方与杯垫由 `scripts/world/family_room.gd` 绘制。更换底图时检查桌沿、交互位置及椅子碰撞。
- [素材与提示词](family-prompts.md)列出了三张原图。用 `tools/playtest_family_visits.gd` 在窗口模式下检查换户前后的画面。
