# Cozy Zone · 温柔田园

凌晨一点，你从办公桌的抽屉里翻出外公留下的那封信。第二天清晨，你坐上了开往微风山谷的蒸汽列车。

**Cozy Zone** 是一款支持单人和多人游玩的 2D 像素风田园 RPG。外公留给你一间橡树小屋、几块田，还有一本没写完的《四季手账》。在山谷的 11 张地图里，你可以沿溪钓鱼、下矿探险，和邻居一起修复旧礼堂。联机时，每个人都有自己的农场，也能去好友家帮忙，或在风车集市摆摊。

**[下载 Windows 版](#下载与存档)** · [游戏官网](https://miatxxx.github.io/cozy-zone/) · [新手指南](#初到微风山谷) · [操作速查](#操作速查) · [好友联机](#和好友一起玩) · [自建服务器](#自建服务器) · [开发与测试](#开发与测试)

![开场插画，蒸汽列车穿过微风山谷的石拱桥](docs/screenshots/cg_04_train.webp)

## 下载与存档

以下是 [v0.5.0](https://github.com/MiaTxxx/cozy-zone/releases/tag/v0.5.0) 的 Windows 64 位下载，两种版本都无需安装 Godot。其他版本见 [GitHub Releases](https://github.com/MiaTxxx/cozy-zone/releases)。

| 下载 | 如何启动 |
| --- | --- |
| [Windows 安装包（EXE）](https://github.com/MiaTxxx/cozy-zone/releases/download/v0.5.0/CozyZone_Setup_v0.5.0.exe) | 运行安装向导，可选创建桌面快捷方式。已有进度时，取消勾选「删除旧版本的全部存档数据」。 |
| [免安装版（ZIP）](https://github.com/MiaTxxx/cozy-zone/releases/download/v0.5.0/CozyZone_Portable_v0.5.0_win64.zip) | 完整解压后双击 `CozyZone.exe`。 |

> [!WARNING]
> **安装版卸载时会删除整个用户数据目录。** 两种版本共用 `%APPDATA%\Godot\app_userdata\Cozy Zone`。升级、卸载或换电脑前，请退出游戏，把这个文件夹复制到别处。里面的 `player_identity.json` 用于识别你的联机角色，请一并保留。

## 初到微风山谷

在标题界面的三个存档槽中选一个空槽，点击「新的故事」。带「●」的槽位已有进度。第一次玩建议从春季开始，随身的胡萝卜和防风草种子正好能种。

1. **从车站回家。** 从「林间小站」向东走，穿过「溪流花谷」，继续向东就到「橡树小屋庭院」。按 `M` 随时查看世界地图。
2. **拆开第一封信。** 走到门前的[红色信箱](docs/screenshots/feat_mailbox.webp)旁按 `E`，选中周伯的来信，点击「收取随信附赠」，领到 50 金币和 5 袋防风草种子。
3. **种下第一块田。** 面向空苗床，按 `Q` 选种子。按 `1` 选播种袋，再按 `F` 播种。按 `2` 换洒水壶，用 `F` 浇水。水用完了，可以去风车集市的水井或蓄水槽旁按 `F` 补满。
4. **回屋休息。** 上床睡觉进入下一天。想中途存档，按 `Esc` 选择「保存进度」。等作物成熟后，用 `3` 号采收篮收获。放进[出货箱](docs/screenshots/feat_shipping_bin.webp)的物品会在夜间结算。

| [橡树小屋庭院](docs/screenshots/world_cottage_yard.webp) | [风车集市](docs/screenshots/mp_windmill_stalls.webp) |
| :---: | :---: |
| ![小屋门口的红色信箱和苗床](docs/screenshots/world_cottage_yard.webp) | ![风车下的摊位与集市广场](docs/screenshots/mp_windmill_stalls.webp) |

### 接下来的四封信

| 时间 | 拆信后可以做什么 |
| --- | --- |
| 第 2 天 | 柳叔捎来了钓竿和鱼饵。带上它们，去溪流花谷或镜湖浅滩找水花。 |
| 第 3 天 | 梅婶寄来蜂蜜茶点和「蜜汁烤胡萝卜」食谱。 |
| 第 4 天 | 铁匠阿锻寄来练习木剑和煤炭。穿过微风松林，就能到松林矿洞。 |
| 第 5 天 | 周伯寄来旧礼堂铜钥匙。回林间小站看看，按 `J` 可以查看主线进度。 |

**第一份收集包可以提前准备。** 胡萝卜、卷心菜、花椰菜和防风草各留一个，交给林间小站的社区中心，完成「春季作物包」就能解锁四季温室。修复旧礼堂一共需要六份收集包。

<details>
<summary><strong>山谷日历与其他去处</strong></summary>

每季 28 天。到节日当天，可以去会场领礼物、参加小游戏。

| 日期 | 节日 | 地点 |
| --- | --- | --- |
| 春 13 日 | 春季花祭 | [林间小站](docs/screenshots/world_station_path.webp) |
| 夏 11 日 | 夏夜灯会 | [镜湖浅滩](docs/screenshots/world_mirror_lake.webp) |
| 秋 16 日 | 丰收祭 | [风车集市](docs/screenshots/mp_windmill_stalls.webp) |
| 冬 8 日 | 星光夜 | [星光山丘](docs/screenshots/world_starlight_hill.webp) |

- **经营农场**　20 种作物各有适合的播种季节。养牛、养羊后可以把牛奶做成奶酪，把羊毛织成布。在[小屋](docs/screenshots/world_cottage_interior.webp)里看电视学食谱，再到灶台做饭。
- **认识邻居**　打开行囊的「社交」页查看村民的行踪。在生日送上喜欢的礼物，或帮忙完成委托，慢慢了解每个人的故事。
- **探索山谷**　去[松林](docs/screenshots/world_whispering_woods.webp)采蘑菇，到[矿洞](docs/screenshots/world_mine.webp)挖矿。春天下雨时，带上钓竿去[溪流花谷](docs/screenshots/world_stream_valley.webp)，有机会钓到翠鳞鱼王。
- **换个节奏**　去[晴空微缩小镇](docs/screenshots/world_tiny_city.webp)接快递订单，或到[云顶滑雪场](docs/screenshots/world_tiny_ski.webp)挑战回转计时赛。

</details>

## 操作速查

| 按键 | 操作 |
| --- | --- |
| `WASD` 或方向键 | 移动，按住 `Shift` 冲刺 |
| `E` 或空格 | 对话、开门、使用身边的设施 |
| `F` 或鼠标左键 | 使用当前工具，播种前按 `Q` 切换种子 |
| `1` 至 `8` | 依次选择播种袋、洒水壶、采收篮、斧、镐、锄、钓竿、木剑 |
| `9` `0` `-` `=` | 使用对应快捷栏物品 |
| `B` 或 `I` | 打开行囊，查看物品、技能和社交信息 |
| `C` / `J` | 打开制作菜单 / 查看委托和主线 |
| `M` | 打开世界地图 |
| `Tab` / `Shift + Tab` | 显示或隐藏小地图 / 展开小地图 |
| `G` / `X` | 给附近村民送礼 / 吃背包里恢复体力最多的食物 |
| `Enter` / `Esc` | 联机聊天 / 关闭当前界面或打开暂停菜单 |

用手柄时，左摇杆移动，`A` 互动，`X` 使用工具，左右肩键切换工具，`Y` 吃东西。

## 和好友一起玩

1. **进入同一台服务器。** 在标题界面选「联机共游」。首次打开时预填的地址是 `8.139.5.28`，端口是 `7778`。使用默认配置时口令留空，点击「连接并进入世界」。联机进度由服务器保存，与单人存档分开。
2. **交换好友码。** 打开「好友」→「添加好友 / 名片」，输入对方的好友码或昵称。对方在「好友申请」中同意后，就能从「好友列表」选择「拜访农场」。
3. **开放农场权限。** 新农场默认需要申请访问。主人在「农场权限」中可以分别开放参观、浇水、种植和收获。想让朋友在你下线后也能进门，记得单独勾选「主人离线可进入」。
4. **商量怎么分收成。** 可以让朋友代收、按比例分成，或把共同收成放入两人的[共享仓库](docs/screenshots/mp_shared_chest.webp)。分成时会累计余数。比如约定给好友三成，即使分几次收完 10 个南瓜，好友也能分到 3 个。

| [好友与农场串门](docs/screenshots/mp_social_hub.webp) | [农场权限与收获分成](docs/screenshots/mp_farm_perms.webp) |
| :---: | :---: |
| ![好友列表中的拜访农场按钮](docs/screenshots/mp_social_hub.webp) | ![按好友配置浇水、种植、收获和离线访问权限](docs/screenshots/mp_farm_perms.webp) |

**一起出门。** 可以去矿洞合力打首领，参与战斗的玩家各自领取掉落。想交换物品时，发起[面对面交易](docs/screenshots/mp_face_trade.webp)，双方确认后成交。也可以在风车集市摆摊，摊位和[同服市场](docs/screenshots/mp_market_board.webp)共用库存，下线后仍能成交，货款到「待领箱」领取。

**下线后会怎样？** 所有人都离开后，现实每过一小时，游戏日历推进一天，最多推进三天。遇到节日，日历会停下来等大家回来。

## 自建服务器

先[获取源码](#运行客户端)，再从仓库根目录运行下列命令。两种服务端任选其一。切换服务端时，请分别指定存档目录。

### Go 服（默认，WebSocket）

需要 Go 1.24 或更高版本。服务端默认监听 TCP `7778`。以下命令适合本地试玩，存档写入 `build/server-data/`。

```sh
go -C server/go run ./cmd/cozyzone-server -port 7778 -save-dir ../../build/server-data
```

- 同机游玩时，服务器地址填 `127.0.0.1`，端口填 `7778`。局域网好友填写开服电脑的局域网 IP。
- 用浏览器打开 [本机健康检查](http://127.0.0.1:7778/health)，返回的 JSON 中应有 `"status":"ok"`。需要房间口令时，在启动命令末尾加上 `-password "你的房间口令"`。
- **自定义端口**需要显式指定协议。例如改用 `-port 9000` 时，地址栏填 `ws://127.0.0.1:9000/ws`，端口栏填 `9000`。只填普通 IP 并使用非 `7778` 端口时，客户端会走 ENet。

长期运行时，把 `-save-dir` 指向 `build/` 之外的持久目录，避免清理构建产物时丢失进度。备份时先停服，复制整个目录，包括 `players/`、`farms/` 和世界、好友、市场、活动的 JSON 文件。Linux 配置见 [Go systemd 示例](deploy/cozyzone-go-server.service)。

### Godot 服（ENet）

使用 Godot 4.7.2 启动无界面服务端。首次运行前先[导入项目资源](#运行客户端)。客户端填写主机 IP 和端口 `7777`，使用 UDP。

```sh
godot --headless --path . -- --dedicated-server --port=7777 --max-players=16 --save-dir=user://local_mp_server
```

Linux 导出、部署和备份见 [Godot 独立服指南](deploy/README_SERVER.md)。

## 开发与测试

### 运行客户端

使用 Godot 4.7.2 打开 [project.godot](project.godot)，按 `F5` 运行。也可以在终端执行以下命令。如果系统找不到 `godot`，请换成本机 Godot 可执行文件的路径。

```sh
git clone https://github.com/MiaTxxx/cozy-zone.git
cd cozy-zone
godot --headless --path . --import
godot --path .
```

| 要改的内容 | 从这里开始 |
| --- | --- |
| 地图、角色和界面 | [场景](scenes/)与[对应脚本](scripts/)，美术和音频在 [assets/](assets/)，主题与着色器在 [resources/](resources/) |
| 游戏规则、存档和联机连接 | [GameState](scripts/autoload/game_state.gd)、[SaveManager](scripts/autoload/save_manager.gd)、[NetworkManager](scripts/autoload/network_manager.gd) |
| 服务器逻辑 | [Go 服务端](server/go/internal/)与 [Godot 联机服务](scripts/net/) |
| 官网与截图 | [docs/](docs/) |

### 回归测试

从仓库根目录按改动范围运行测试。检查退出码，并查看日志中是否有断言失败或脚本错误。自动试玩建议使用[独立的用户数据目录](tools/playtest_routes.md)。

```sh
# 单人玩法、场景、界面与存档迁移
godot --headless --path . -s res://tools/verify_game.gd

# 好友、农场、公共活动和交易规则
godot --headless --path . -s res://tools/verify_hybrid_mp.gd

# Godot 服务端与多个客户端通信、重启后读档
godot --headless --path . -s res://tools/verify_multiplayer.gd

# 地图出口与交互目标可达性
godot --headless --path . -s res://tools/playtest_scene_targets.gd

# Go 服务端逻辑与 WebSocket 并发测试
go -C server/go test ./...
```

> [!NOTE]
> [多客户端测试](tools/verify_multiplayer.gd) 会在本机启动 Godot 服务端，占用 UDP `17777`。当前脚本中的洒水器位置和预期出货价仍沿用旧数据。排查失败时，先对照[庭院布局](scenes/world/cottage_yard.tscn)和 [`ITEM_SELL_PRICES`](scripts/autoload/game_state.gd) 检查测试用例。

<details>
<summary><strong>同步地图节点、作物与物价数据</strong></summary>

修改世界设施时，同时更新 [scenes/world/](scenes/world/) 和 [场景生成脚本](tools/build_world_scenes.gd)。交互节点 ID 变化后先重新生成节点表。作物、物价等配置变化时，可直接从第二步开始。

```powershell
python tools/generate_valid_nodes.py
python tools/export_server_catalog.py
Copy-Item server/data/catalog.json server/go/internal/catalog/catalog.json
go -C server/go test ./...
```

Go 服务端在编译时嵌入 [catalog.json](server/go/internal/catalog/catalog.json)。同步后重新构建并重启服务，使新数据生效。

</details>

<details>
<summary><strong>构建 Windows 客户端与安装包</strong></summary>

安装与 Godot 版本匹配的导出模板，创建 `build/windows/`，再使用 [Windows Desktop 预设](export_presets.cfg) 导出。若要制作安装包，安装 Inno Setup 6.3 或更高版本后执行最后一行。

```powershell
New-Item -ItemType Directory -Force -Path build/windows
godot --headless --path . --export-release "Windows Desktop" build/windows/CozyZone.exe
ISCC.exe tools/installer/cozyzone.iss
```

安装程序输出到 `build/installer/`。发布前请核对三处版本号，避免标题页、Windows 文件属性和安装包显示不同版本。

- 标题页右下角读取 [project.godot](project.godot) 的 `config/version`。
- Windows 文件属性使用 [export_presets.cfg](export_presets.cfg) 的 `application/file_version` 和 `application/product_version`。
- 安装程序名称使用 [cozyzone.iss](tools/installer/cozyzone.iss) 的 `AppVersion`。

</details>

---

遇到问题时，欢迎[提交 Issue](https://github.com/MiaTxxx/cozy-zone/issues)。请附上游戏版本、操作系统、单人或联机模式、复现步骤和实际结果。联机问题请注明服务端类型，避免上传身份文件和房间口令。
