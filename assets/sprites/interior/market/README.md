# 集市室内美术

这组原创像素风素材使用 ImageGen 生成。原图保留透明边距和绘制细节，由 Godot 运行时合成。

- `mill.png` 和 `bakery.png` 映射到 320 × 192 世界坐标。人物和交互点不在底图内。调整门垫、柜台、炉口或磨盘时，同步检查 `scripts/world/market_interior.gd` 的碰撞与 `scripts/entities/workshop_route.gd` 的行走折点。
- `service.png` 透明图集按阅读顺序放置脆边、热汤、麦袋和花架。裁切范围见 `scripts/world/market_carpentry.gd`。餐盘和便条跟随柜台排序，角色可以从柜台后经过。
- `resources/shaders/workshop.gdshader` 负责磨轮、炉火、窗外天气和光照。更换底图需要复查窗框、轮轴与地板光斑的范围。

用 `godot --path . --windowed --resolution 1280x720 -s res://tools/playtest_market_life.gd` 查看换班和次日雨天的实机截图，保存在 `.godot/living-*.png`。
