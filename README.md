<p align="center"><strong>简体中文</strong> · <a href="README.en.md">English</a></p>

<p align="center">
  <a href="https://miatxxx.github.io/cozy-zone/"><picture><source media="(prefers-reduced-motion: reduce)" srcset=".github/readme/cover.jpg"><img width="100%" src=".github/readme/seasons.webp" alt="Cozy Zone · 温柔田园"></picture></a>
</p>

<p align="center">
  <strong>在微风山谷，和好友一起种田收菜</strong><br>
  <sub>Windows 64 位 · 单人 / 联机 · Godot 4.7.2</sub>
</p>

<p align="center">
  <a href="https://github.com/MiaTxxx/cozy-zone/releases/latest"><img src="https://img.shields.io/github/v/release/MiaTxxx/cozy-zone?style=flat&amp;color=337654" alt="Release"></a>
  <a href="https://github.com/MiaTxxx/cozy-zone/releases"><img src="https://img.shields.io/github/downloads/MiaTxxx/cozy-zone/total?style=flat&amp;color=86522a" alt="Downloads"></a>
  <a href="https://github.com/MiaTxxx/cozy-zone/commits/main/"><img src="https://img.shields.io/github/last-commit/MiaTxxx/cozy-zone?style=flat&amp;color=445877" alt="Last commit"></a>
  <a href="https://github.com/MiaTxxx/cozy-zone/stargazers"><img src="https://img.shields.io/github/stars/MiaTxxx/cozy-zone?style=flat&amp;color=995928" alt="Stars"></a>
</p>

<p align="center">
  <a href="#下载与存档"><img src=".github/readme/download.svg" alt="免费下载"></a>
  <a href="https://miatxxx.github.io/cozy-zone/trailer.mp4?v=2"><img src=".github/readme/watch.svg" alt="观看 24 秒有声宣传片"></a>
  <a href="https://miatxxx.github.io/cozy-zone/"><img src=".github/readme/home.svg" alt="游戏官网"></a>
</p>

**Cozy Zone · 温柔田园** 是一款像素风田园 RPG。外公留下一间小屋、几块田，还有一本没写完的《四季手账》。你坐上清晨的蒸汽列车，回到山谷，和邻居们一起修复旧礼堂。

## 在山谷过一天

<table>
  <tr>
    <td width="50%" valign="top"><a href="https://miatxxx.github.io/cozy-zone/#life"><picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/clips/harvest.webp"><img width="100%" src=".github/readme/valley.webp" alt="田园经营"></picture></a><br><strong>田园经营</strong><br>播种浇水，等第一茬菜成熟。</td>
    <td width="50%" valign="top"><a href="docs/screenshots/world_mirror_lake.webp"><img src="docs/screenshots/world_mirror_lake.webp" width="100%" alt="镜湖垂钓"></a><br><strong>镜湖垂钓</strong><br>收到柳叔的钓竿后，去湖边找水花。</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="docs/screenshots/world_mine.webp"><img src="docs/screenshots/world_mine.webp" width="100%" alt="矿洞探险"></a><br><strong>矿洞探险</strong><br>带上镐和木剑，下矿找矿石、打首领。</td>
    <td width="50%" valign="top"><a href=".github/readme/market.webp"><picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/screenshots/mp_windmill_stalls.webp"><img width="100%" src=".github/readme/market.webp" alt="好友联机"></picture></a><br><strong>好友联机</strong><br>在风车集市碰面，约好一起去钓鱼。</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="docs/screenshots/mp_windmill_stalls.webp"><img src="docs/screenshots/mp_windmill_stalls.webp" width="100%" alt="自由交易"></a><br><strong>自由交易</strong><br>摆摊寄售，下线后也能做生意。</td>
    <td width="50%" valign="top"><a href="docs/screenshots/world_tiny_ski.webp"><img src="docs/screenshots/world_tiny_ski.webp" width="100%" alt="山谷探索"></a><br><strong>山谷探索</strong><br>走过 11 张地图，到雪场挑战回转赛。</td>
  </tr>
</table>

<sub>农场动图压缩了生长时间，访客由游戏模拟。集市动图由本机的两个游戏客户端连接同一独立服录制，走位和聊天由脚本控制。<a href="https://miatxxx.github.io/cozy-zone/#life">听配乐看短片 ↗</a></sub>

## 下载与存档

**Windows 64 位 · v0.7.1「邻里四季 · 体验修复版」**　[更新说明与文件校验值](https://github.com/MiaTxxx/cozy-zone/releases/tag/v0.7.1)

- **[下载免安装版 ZIP](https://github.com/MiaTxxx/cozy-zone/releases/download/v0.7.1/CozyZone_Portable_v0.7.1_win64.zip)**（204.2 MiB）　完整解压到新文件夹，双击 `CozyZone.exe` 即可玩。
- **[下载 Windows 安装包 EXE](https://github.com/MiaTxxx/cozy-zone/releases/download/v0.7.1/CozyZone_Setup_v0.7.1.exe)**（191.9 MiB）　默认保留旧存档与联机身份，卸载也不会清空存档目录。

> [!TIP]
> **旧存档自动备份保护：** 首次载入旧版本存档时会自动生成 `.pre_v7.bak` 原档备份并保护已有自由耕地作物。升级或换电脑前仍建议备份 `%APPDATA%\Godot\app_userdata\Cozy Zone` 文件夹（包含联机身份 `player_identity.json`）。

[新手七日指南](https://miatxxx.github.io/cozy-zone/guide.html) · [操作速查](https://miatxxx.github.io/cozy-zone/guide.html#keys) · [公共服状态](https://miatxxx.github.io/cozy-zone/multiplayer.html) · [自建服务器](CONTRIBUTING.md#自建服务器) · [从源码运行](CONTRIBUTING.md)

## 和好友一起玩

每个人都有自己的农场。今天你帮我浇水，明天我来收南瓜。约好三七分成，即使分几次收完 10 个南瓜，帮忙的朋友也能拿到 3 个。

- **主人下线也能串门。** 按好友开放浇水、种植或收获权限，额外勾选「主人离线可进入」。收成也能放进两人的[共享仓库](docs/screenshots/mp_shared_chest.webp)。
- **收成可以挂在集市。** 去[风车集市](docs/screenshots/mp_windmill_stalls.webp)摆摊，下线后照样能成交。回来记得到「待领箱」取货款。
- **一起下矿打首领。** 参与战斗的玩家各自领取掉落，多出来的材料可以[当面交易](docs/screenshots/mp_face_trade.webp)。

<details>
<summary><strong>联机步骤 · 连接公共服、交换好友码、设置分成</strong></summary>

1. **进入同一台服务器。** 在标题界面选「联机共游」。首次打开时预填的地址是 `8.139.5.28`，端口是 `7778`。使用默认配置时口令留空，点击「连接并进入世界」。联机进度由服务器保存，与单人存档分开。
2. **交换好友码。** 打开「好友」→「添加好友 / 名片」，输入对方的好友码或昵称。对方在「好友申请」中同意后，就能从「好友列表」选择「拜访农场」。
3. **开放农场权限。** 新农场默认需要申请访问。主人在「农场权限」中可以分别开放参观、浇水、种植和收获。想让朋友在你下线后也能进门，记得单独勾选「主人离线可进入」。
4. **商量怎么分收成。** 可以让朋友代收、按比例分成，或把共同收成放入两人的[共享仓库](docs/screenshots/mp_shared_chest.webp)。分成时会累计余数，可以先用[分成计算器](https://miatxxx.github.io/cozy-zone/multiplayer.html#simulators)试算。

[查看好友列表](docs/screenshots/mp_social_hub.webp) · [查看农场权限](docs/screenshots/mp_farm_perms.webp)

**一起出门。** 可以去矿洞合力打首领，参与战斗的玩家各自领取掉落。想交换物品时，发起[面对面交易](docs/screenshots/mp_face_trade.webp)，双方确认后成交。也可以在风车集市摆摊，摊位和[同服市场](docs/screenshots/mp_market_board.webp)共用库存，下线后仍能成交，货款到「待领箱」领取。

**下线后会怎样？** 所有人都离开后，现实每过一小时，游戏日历推进一天，最多推进三天。遇到节日，日历会停下来等大家回来。

</details>

## 微风山谷的四季

<p align="center">
  <a href="docs/art/spring.webp"><img width="49%" src="docs/art/spring.webp" alt="春 · 樱花溪畔的橡树小屋"></a>
  <a href="docs/art/summer.webp"><img width="49%" src="docs/art/summer.webp" alt="夏 · 镜湖边的灯火与小舟"></a><br>
  <a href="docs/art/autumn.webp"><img width="49%" src="docs/art/autumn.webp" alt="秋 · 金色麦田里的风车"></a>
  <a href="docs/art/winter.webp"><img width="49%" src="docs/art/winter.webp" alt="冬 · 雪夜抵达林间小站的列车"></a>
  <br>
  <sub>官网四季插画 · <a href="https://miatxxx.github.io/cozy-zone/">切换季节听音乐</a> · <a href="https://miatxxx.github.io/cozy-zone/explore.html#gallery">查看游戏实景</a></sub>
</p>

每季 28 天，**20 种作物**各有播种时节。春天集齐四种作物解锁温室，夏天去镜湖看灯。走遍 **11 张地图**，还可以到[微缩小镇](docs/screenshots/world_tiny_city.webp)送快递，去[云顶滑雪场](docs/screenshots/world_tiny_ski.webp)挑战回转计时赛。

<p align="center">
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=station_master"><img width="13%" src="docs/portraits/station_master_portrait.png" alt="周伯"></a>
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=companion"><img width="13%" src="docs/portraits/girl_portrait.png" alt="苏晴"></a>
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=florist"><img width="13%" src="docs/portraits/florist_portrait.png" alt="杏儿"></a>
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=blacksmith"><img width="13%" src="docs/portraits/blacksmith_portrait.png" alt="阿锻"></a>
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=goblin"><img width="13%" src="docs/portraits/goblin_portrait.png" alt="咕噜"></a>
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=yeti"><img width="13%" src="docs/portraits/ski_yeti_portrait.png" alt="白团"></a>
  <br>
  <sub>点头像读故事 · <a href="https://miatxxx.github.io/cozy-zone/villagers.html">认识全部 14 位邻居</a> · <a href="https://miatxxx.github.io/cozy-zone/atlas.html">查田园图鉴</a></sub>
</p>

> “老站台的挂钟我每天清晨都要上一次发条，总觉得它停了，盼头也就停了。”
>
> —— 老站长周伯

## 初到微风山谷

从林间小站一路向东，穿过溪流花谷就到家了。门前的红色信箱里有周伯的信，拆开它就能领到第一批种子。

<details>
<summary><strong>第一块田、头五天的来信与温室解锁</strong></summary>

在标题界面的三个存档槽中选一个空槽，点击「新的故事」。带「●」的槽位已有进度。第一次玩建议从春季开始，随身的胡萝卜和防风草种子正好能种。

1. **从车站回家。** 从「林间小站」向东走，穿过「溪流花谷」，继续向东就到「橡树小屋庭院」。按 `M` 随时查看世界地图。
2. **拆开第一封信。** 走到门前的[红色信箱](docs/screenshots/feat_mailbox.webp)旁按 `E`，选中周伯的来信，点击「收取随信附赠」，领到 50 金币和 5 袋防风草种子。
3. **种下第一块田。** 面向空苗床，按 `Q` 选种子。按 `1` 选播种袋，再按 `F` 播种。按 `2` 换洒水壶，用 `F` 浇水。水用完了，可以去风车集市的水井或蓄水槽旁按 `F` 补满。
4. **回屋休息。** 上床睡觉进入下一天。想中途存档，按 `Esc` 选择「保存进度」。等作物成熟后，用 `3` 号采收篮收获。放进[出货箱](docs/screenshots/feat_shipping_bin.webp)的物品会在夜间结算。

[查看庭院](docs/screenshots/world_cottage_yard.webp) · [看看集市](docs/screenshots/mp_windmill_stalls.webp)

### 接下来的四封信

| 时间 | 拆信后可以做什么 |
| --- | --- |
| 第 2 天 | 柳叔捎来了钓竿和鱼饵。带上它们，去溪流花谷或镜湖浅滩找水花。 |
| 第 3 天 | 梅婶寄来蜂蜜茶点和「蜜汁烤胡萝卜」食谱。 |
| 第 4 天 | 铁匠阿锻寄来练习木剑和煤炭。穿过微风松林，就能到松林矿洞。 |
| 第 5 天 | 周伯寄来旧礼堂铜钥匙。回林间小站看看，按 `J` 可以查看主线进度。 |

**第一份收集包可以提前准备。** 胡萝卜、卷心菜、花椰菜和防风草各留一个，交给林间小站的社区中心，完成「春季作物包」就能解锁四季温室。修复旧礼堂一共需要六份收集包。

</details>

<details>
<summary><strong>节日日历与山谷去处</strong></summary>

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

<details>
<summary><strong>操作速查 · 键鼠与手柄</strong></summary>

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

</details>

## 版本与社区

[v0.4.1 · 好友共游](https://miatxxx.github.io/cozy-zone/updates.html) 加入了独立服务器、好友码和共享仓库。**[v0.5.0 · 外公的来信](https://miatxxx.github.io/cozy-zone/updates.html)** 带来了六幕开场插画、三幕主线和 36 封来信。接下来，联机协作、村民故事和农场布置都在征求意见，尚未排期。[说说你最期待的玩法 →](https://miatxxx.github.io/cozy-zone/community.html)

- **[常见问题](https://miatxxx.github.io/cozy-zone/guide.html#faq) · [反馈问题](https://github.com/MiaTxxx/cozy-zone/issues/new)**　请附上版本、系统、单人或联机模式、复现步骤和实际结果。请勿上传存档、身份文件或口令。
- **[参与开发](CONTRIBUTING.md)**　查看 Godot 客户端、Go 服务端和官网的[回归测试](CONTRIBUTING.md#回归测试)与[提交约定](CONTRIBUTING.md#提交改动)。

感谢 [Godot](https://godotengine.org/)、[Gorilla WebSocket](https://github.com/gorilla/websocket) 和[霞鹜文楷](https://github.com/lxgw/LxgwWenKai)项目。仓库暂未指定统一许可证。如需复用代码、美术或音乐，请先向维护者确认授权范围。
