# 环游与农场试玩

在项目根目录运行。使用 Godot 4.7 控制台程序，下面的 godot 可换为本机可执行文件路径。推荐为自动试玩设置独立的用户数据目录。在 Windows 的单独 PowerShell 窗口中可先运行以下命令。

```powershell
$env:APPDATA = (New-Item -ItemType Directory -Force -Path .godot/playtest_profile).FullName
```

```sh
godot --headless --path . --import
godot --headless --path . --script res://tools/playtest_scene_targets.gd
godot --headless --path . --script res://tools/playtest_routes.gd -- 33
godot --headless --path . --script res://tools/playtest_farming.gd -- 33
godot --path . --minimized --resolution 1280x720 --audio-driver Dummy --script res://tools/playtest_driver.gd
```

环游和农场各自默认运行 30 轮。末尾的 33 可换成 0 持续循环，按 Ctrl+C 停止。环游遇到失败会在当轮结束后退出。检查退出码、日志里的 SCRIPT ERROR 和结尾统计。图形试玩输出到 tools/_playtest，自动按键和直接设置位置、调用界面动作混合使用，完成标记为 PLAYTEST DONE。

## 覆盖范围

每轮环游重新创建内存中的春季存档，交替使用男女角色。从车站出发，按场景出口记录的目的地及出生点加载下一张地图，途中多次折返。按顺序轮换第 1 至 30 层矿洞。随机委托只接当轮能完成的赠礼或采矿，实际完成数因抽取结果而异。种子、食材等测试物资由脚本补给。

| 地图 | 环游检查 |
| --- | --- |
| 车站 | 站长收礼、友情和可用委托 |
| 溪谷 | 花匠收礼和同日重复送礼 |
| 小屋院子 | 胡萝卜播种、浇水、返回后保留状态 |
| 小屋室内 | 两把椅子都能落座和起身 |
| 风车集市 | 面包坊开关料理台、种子扣款、鱼市估价和交单提示 |
| 镜湖 | 上船、栈桥靠岸、船体恢复显示 |
| 晴空小镇 | 快递员收货，小麦和鲜鱼各扣一份，奖励 35 G，当日限一次 |
| 星光山丘 | 晶矿开采入包 |
| 滑雪场 | 通过旗门、冲线、同成绩重复比赛不重复付奖 |
| 森林 | 宝箱重访不重复发钱 |
| 矿洞 | 逐块采矿、掉落、生成梯子、重进同一层后位置不变 |

环游脚本直接定位到目标旁调用游戏逻辑，跳过转场动画和自动存档。可达性脚本另用玩家碰撞形状，在 4 像素网格检查默认出生点到其他出生点和出口的连通性，再从可达点用角色的实际交互探测器核对目标。网格采样不能证明所有连续移动路径或动态 NPC 时序。农场脚本详见 [农场美术](farm_art.md)。

## 集市资源

透明原图 `farm_art/stalls.png` 由 ImageGen 参考原有木摊绘制，左上绿芽种子铺、右上星形祭典摊、左下面包坊、右下蓝色鱼市。重新导出用以下命令。

```sh
godot --path . --minimized --audio-driver Dummy --script res://tools/bake_market_stalls.gd
godot --headless --path . --import
```

改动设施时同时更新场景和 `build_world_scenes.gd`，运行 `python tools/generate_valid_nodes.py` 同步联机节点表。
