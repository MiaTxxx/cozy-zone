# 全地图制作记录

完整方案已获准实施。本文件记录本轮实际完成项，逐图后续工作见 `plans/game-design/07-map-checklists.md`。

## 本轮完成

- 11 图的固定物件、出生点和 29 个场景出口已导出到 `resources/world_layout_baseline.json`。矿洞出口由运行时代码生成，总常规出口仍为 30。
- 建立共享透明像素素材图集和底部中心对齐方式。显示缩放独立于交互宿主，场景 ID 和存档字段保持，新增碰撞另行复测。
- 替换花谷石阶、水位尺、小站餐签、雨棚与排水槽的粗略绘图。各地图接入少量按地区选择的低矮植物或陈设，尚未完成整图重新布置。
- 山丘新增俯视草地底图，保留原插画文件。第一批道路与石台沿原 TileMap 单元绘制。第二轮改为曲线路网与不规则铺装，地形层继续负责水域碰撞并同步路面类型。
- 修复运行时来访 NPC 未注册天气行走器的问题，雨伞与礼物标记现在使用统一的显示节点。
- 生成 11 图总览与正常镜头截图，以及可切图、叠加出生点出口、拖动比较的本地对照页。

## 第二轮空间调整

- 范围为小站、花谷、山丘。小站采用新候车屋与货运屋，重新安排长桌、代收格、雨棚和餐签，补齐墙脚、门廊立柱及家具碰撞。
- 三图用曲线路网连接既有出口与功能区域，花谷保留原位河流、三桥和涨水石阶，山丘采用不规则石台与低矮草坡。
- 开路时同步处理围栏画面和碰撞，绕开保留的树根、房屋、矿点、路牌与长椅。道路双向扫掠共1694个采样点通过，起点定位不代表完整首次玩家试玩。
- 花谷花景按片布置，秋冬改为枯草种穗，春夏花景与现有见闻分别保存和表现。新增地面采用世界坐标积雪，支持晴雨雪切换。
- `scripts/world/map_composition.gd` 为三图配置来源。现有场景已用 `tools/apply_map_composition.gd` 更新，生成器保存时调用相同配置，避免重建后设施退回旧布局。
- 本轮检查包括核心回归、30条出口、完整升级交互、天气和见闻、建筑与家具碰撞，以及56项联机规则。真实双人旧档与完整性能对比仍待验证。

## 继续制作的内容

第二轮之后继续制作的八图现已接入下述第三轮。真实新玩家首次探索、两名真人长时间游玩、弱网与完整性能对比仍未完成，自动化结果不作为最终审美与体验评分。

## 重现检查

从项目根目录使用 Godot 4.7.2。为工具运行设置独立用户数据目录，避免改动日常游玩存档。

```powershell
$env:APPDATA = (New-Item -ItemType Directory -Force .godot/world-quality/manual-profile).FullName
godot --headless --path . --import
python tools/export_world_layout.py --check
godot --path . --resolution 1280x720 --audio-driver Dummy -s res://tools/capture_map_quality.gd -- --output=res://.godot/world-quality/after
godot --path . --resolution 1280x720 --audio-driver Dummy -s res://tools/capture_map_quality.gd -- --detail --output=res://.godot/world-quality/details
python tools/build_map_review.py
```

对照页输出为 `build/world-review/index.html`，可直接在浏览器打开。构建器需要本轮改动前保留的 `.godot/world-quality/before/` 截图，缺失时会明确报错。新检出若需要建立另一轮比较，应先在改动前用相同捕获器输出 `before`，再修改地图。`--only=starlight_hill` 可单独捕获一图，`--layout` 可查看地形与道路布局。

场景锚点变更后运行 `python tools/export_world_layout.py` 更新固定基线，运行时设施另用实际场景捕获核对。捕获脚本会定位镜头，不能充当连续走行证据。

本轮已运行核心回归、56 项联机规则、地图交互可达性、季节见闻、天气表面、花谷与小站检查，以及 Go 测试与构建。具体日志保留在 `.godot/world-quality/`，最终视觉与体验验收继续分别记录。


## 第二轮对照页

本轮截图在 `.godot/composition-v2/`。`before` 保留上一批画面，`after` 为当前总览，`details` 为正常镜头。生成对照页使用以下命令。

```sh
python tools/build_map_review.py --capture-dir .godot/composition-v2
godot --headless --fixed-fps 60 --path . -s res://tools/playtest_composed_walk.gd
godot --headless --fixed-fps 60 --path . -s res://tools/verify_composed_layout.gd
```

`playtest_composed_walk.gd` 使用玩家实际碰撞体按曲线连续移动，逐路起点定位，覆盖双向主路和支路。它能发现道路中心线受阻，不能证明全部路缘、真实玩家寻路或多人网络表现。

## 第三轮其余八图

| 地图 | 实际调整与保留项 |
| --- | --- |
| 小屋室内 | 木地板、与物理墙体一致的木框灰泥隔断，重绘床、衣柜和边柜，补厨房陈设，减少相同餐桌地毯。床、衣柜、料理桌、椅子、电视与阁楼 ID 保持。 |
| 私人庭院 | 主入口连接家门、农田、出货与两侧工作区，取消巨大外围方框路，门前独立铺地，补育苗与收纳细节。生产格、作物、机器、肥料和归属不搬迁。 |
| 风车集市 | 村道、日常服务广场与八摊位区域分开组织，支路连接工匠和温室，围栏开口随道路同步。沿用原生产校验与旧档迁移规则。 |
| 微风松林 | 自然土路代替可见的方框木栈道，现有树木按林缘与林下群落调整，增加蕨丛、松针地表过渡。资源 ID、冷却、矿洞入口与秘密通路保持。 |
| 镜湖浅滩 | 岸路串联船屋、三片水域与停留点，岸线采用不规则曲线，芦苇形成疏密变化。水面和步行碰撞共用轮廓并扣除码头与石阶，保留七钓点及原船只活动范围。 |
| 晴空小镇 | 重绘四间印章房门面，用苹果、书本、信封与钟表标识各自身份，增加门名与门前花箱。四房顺序、印章及茶室关联保持，侧街保留原画面。 |
| 松林矿洞 | 采用可复用矿层地表与边缘，晶洞入口增加支架及立柱碰撞。矿层随机数、矿石/怪物 ID、出口、电梯和梯子生成逻辑不重排。 |
| 云顶雪场 | 补底站、休息点、顶站及西入口的步行连接，步行支线绕开营火。保留原雪山、压雪道与旗门中心，不改变缆车、竞速与领奖规则。 |

`scripts/world/district_composition.gd` 管理八图的静态配置，`district_surface.gd` 管理分层地表，`interior_furniture.gd` 管理家具表现与占地。场景生成器与当前场景使用同一配置入口。新道路脚步声直接查询可见路面，避免为声音改动旧生产格。

新美术使用内置 ImageGen，原始 PNG、透明度及完整提示词保存在 `assets/sprites/props/world_quality/`，入口见该目录的 `README.md`。

## 联机与旧档验证

- `tools/verify_map_coop.py` 启动一个 Go WebSocket 服务器与两个独立 Godot 进程。54 项检查覆盖九个公共地图的互见与移动同步、庭院和室内拜访、浇水、断线移除、重连、服务器重启，以及资产、权限与个人进度保留。访客浇水时，测试会核对院主画面中的水壶动作只播放一次，并检查两端的地块状态。客户端日志同时检查脚本错误和资源泄漏。JSON 控制文件只协调测试阶段，游戏数据通过生产网络协议传输。
- `tools/verify_legacy_map_saves.gd` 完成 28 个代表性兼容用例，覆盖版本 1–8，版本 7、8 逐图载入。比较达到全局上限的 180 块自定义生产格、作物状态、肥料、温室、机器计时/输入输出、公共选择和个人剧情，检查迁移备份、原文件未覆盖及再次读档。
- `tools/verify_district_polish.gd` 检查新床铺使用与起身、旧床边落点恢复、四店入口及实体墙、路面脚步声，并检查矿洞 1、16、31、999 层读档后已采矿石不复活、剩余矿点不漂移和梯子规则。
- 全路双向扫掠为 5222 个采样点，30 条有向出口、全图交互可达性、56 项联机规则、天气表面与完整 ENet 多进程集成均通过。Go 测试与构建通过。
- 修复拜访农场换图和昏倒返屋分支调用不存在的 `SceneManager.change_scene`，改用现有 `transition_to`。洒水器集成检查改为等候跨日事件，避免固定 3.5 秒采样早于真实结算。

上述旧档使用隔离目录中的代表性历史格式测试副本，并非用户提供的真实历史存档。未修改日常存档或连接线上公共服。弱网、跨设备和两名真人的体验验收另行进行。

```powershell
$env:GODOT = '你的 Godot 控制台程序绝对路径'
python tools/verify_map_coop.py
godot --headless --path . -s res://tools/verify_legacy_map_saves.gd
godot --headless --path . -s res://tools/verify_district_polish.gd
godot --headless --max-fps 60 --path . -s res://tools/verify_game.gd
```

运行 Godot 检查前仍应设置独立 `APPDATA`。完整核心回归包含音频真实时钟及输入检查，应使用限帧运行，避免 `--fixed-fps` 让模拟时间远快于音频设备。

第三轮对照输入保存在 `.godot/composition-v3/`，页面生成命令为 `python tools/build_map_review.py --capture-dir .godot/composition-v3`。联机逐步报告与原始测试副本保存在 `.godot/map-coop/<本次时间>/`。
