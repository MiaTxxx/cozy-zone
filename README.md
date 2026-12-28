<p align="center"><strong>简体中文</strong> · <a href="README.en.md">English</a> · <a href="https://miatxxx.github.io/cozy-zone/">游戏官网</a></p>

<p align="center">
  <a href="https://miatxxx.github.io/cozy-zone/"><picture><source media="(prefers-reduced-motion: reduce)" srcset=".github/readme/cover.jpg"><img width="100%" src=".github/readme/seasons.webp" alt="Cozy Zone · 温柔田园，微风山谷的四季"></picture></a>
</p>

<p align="center">
  <strong>第一茬菜，留一份给邻居</strong><br>
  <sub>田园 RPG · Windows 64 位 · 单人 / 联机</sub>
</p>

<p align="center">
  <a href="#下载与存档"><img src=".github/readme/download.svg" alt="免费下载"></a>
  <a href="https://miatxxx.github.io/cozy-zone/trailer.mp4?v=2"><img src=".github/readme/watch.svg" alt="观看 24 秒有声宣传片"></a>
</p>

**Cozy Zone · 温柔田园** 是一款像素风田园 RPG。搭上清晨的列车，回到外公留下的小屋，续写他的《四季手账》。你可以独自打理菜地，和邻居一起修复旧礼堂，也可以拎上洒水壶去朋友家串门。

## 下载与存档

**[v0.7.1 · 邻里四季](https://github.com/MiaTxxx/cozy-zone/releases/tag/v0.7.1)**　免费游玩，无需安装 Godot。

- **[安装版 EXE](https://github.com/MiaTxxx/cozy-zone/releases/download/v0.7.1/CozyZone_Setup_v0.7.1.exe)**（191.9 MiB）　首次游玩推荐。按向导安装，默认保留已有存档和联机身份。
- **[免安装版 ZIP](https://github.com/MiaTxxx/cozy-zone/releases/download/v0.7.1/CozyZone_Portable_v0.7.1_win64.zip)**（204.2 MiB）　完整解压到新文件夹，双击 `CozyZone.exe`。

[文件校验与备份](https://miatxxx.github.io/cozy-zone/download.html) · [新手七日指南](https://miatxxx.github.io/cozy-zone/guide.html) · [好友联机](#和好友一起玩) · [从源码运行](CONTRIBUTING.md)

<details>
<summary><strong>升级或换电脑，如何保留进度？</strong></summary>

退出游戏，备份整个 `%APPDATA%\Godot\app_userdata\Cozy Zone` 文件夹。单人进度保存在本机，联机进度由服务器保存。换电脑时请一并迁移联机身份文件 `player_identity.json`，不要把它发给别人。

卸载游戏会保留存档目录。只有首次迁移格式版本低于 7 的存档时，游戏才会尝试创建 `.pre_v7.bak` 备份。这里的数字指存档格式，与游戏发布版本号分开计算。

</details>

## 在山谷过一天

<table>
  <tr>
    <td width="50%" valign="top"><a href="https://miatxxx.github.io/cozy-zone/#life"><picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/clips/harvest.webp"><img width="100%" src=".github/readme/valley.webp" alt="田园经营"></picture></a><br><strong>田园经营</strong><br>浇水、收菜，留一篮给朋友。</td>
    <td width="50%" valign="top"><a href="docs/screenshots/world_mirror_lake.webp"><img src="docs/screenshots/world_mirror_lake.webp" width="100%" alt="镜湖垂钓"></a><br><strong>镜湖垂钓</strong><br>收到柳叔的钓竿后，去湖边找水花。</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="docs/screenshots/world_mine.webp"><img src="docs/screenshots/world_mine.webp" width="100%" alt="矿洞探险"></a><br><strong>矿洞探险</strong><br>带上镐和木剑，下矿找矿石、打首领。</td>
    <td width="50%" valign="top"><a href=".github/readme/market.webp"><picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/screenshots/mp_windmill_stalls.webp"><img width="100%" src=".github/readme/market.webp" alt="好友联机"></picture></a><br><strong>好友联机</strong><br>在风车集市碰面，摆摊卖菜。</td>
  </tr>
</table>

<sub>农场动图压缩了生长时间，访客由游戏模拟。集市动图由本机的两个游戏客户端连接同一独立服录制，走位和聊天由脚本控制。<a href="https://miatxxx.github.io/cozy-zone/#life">看有声短片 ↗</a> · <a href="https://miatxxx.github.io/cozy-zone/explore.html#gallery">查看 18 张实机截图</a></sub>

## 微风山谷的四季

> “花祭热闹过一阵子，大家反而问我最多的是同一个问题：「这屋檐下的长桌，下周还开吗？」”
>
> —— 老站长周伯

[![春季剧情插画，邻居们在林间小站的屋檐下分享第一顿饭](assets/sprites/cutscenes/story_spring_eaves_meal.png)](https://miatxxx.github.io/cozy-zone/explore.html#story)

春天，长凳坏了。你可以攒 **8 份木材**，请[阿木](https://miatxxx.github.io/cozy-zone/villagers.html?who=lumberjack)修好凳脚，也可以找梅婶借一张闲置的旧凳。等大家坐到一起吃过第一顿饭，每周日傍晚，小站的屋檐下就有了固定的饭局。

- **夏天**，暴雨要来了。和周伯商量先疏通排水沟，还是先修漏雨的屋檐。
- **秋天**，接下小镇的第一笔订单。收成不够时，可以用加工品补足，也可以商量晚一班再送。
- **冬天**，试行班车要出发了。守了这么多年站台的周伯，这次能当一回乘客吗？

每季 28 天，你可以慢慢走完 11 张地图，试种 20 种作物。年末的合影可以保存为 PNG，没做完的邻里小事，来年还能接着做。

[读六幕开场故事](https://miatxxx.github.io/cozy-zone/explore.html#story) · [查作物与礼物](https://miatxxx.github.io/cozy-zone/atlas.html) · [去官网听四季配乐](https://miatxxx.github.io/cozy-zone/)

<sub>在官网首页点季节栏最右侧的展开按钮，进入赏景模式。左右拖动画面看全景，点音符开启配乐。</sub>

<p align="center">
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=station_master"><img width="13%" src="docs/portraits/station_master_portrait.png" alt="周伯"></a>
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=companion"><img width="13%" src="docs/portraits/girl_portrait.png" alt="苏晴"></a>
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=florist"><img width="13%" src="docs/portraits/florist_portrait.png" alt="杏儿"></a>
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=blacksmith"><img width="13%" src="docs/portraits/blacksmith_portrait.png" alt="阿锻"></a>
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=goblin"><img width="13%" src="docs/portraits/goblin_portrait.png" alt="咕噜"></a>
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=yeti"><img width="13%" src="docs/portraits/ski_yeti_portrait.png" alt="白团"></a>
  <br>
  <sub>点头像读故事 · <a href="https://miatxxx.github.io/cozy-zone/villagers.html">认识全部 14 位邻居</a></sub>
</p>

## 和好友一起玩

在标题界面选择「联机共游」，和朋友进入同一台服务器。每人一座农场，主人可以单独设置谁能进门、浇水和收获。

- **主人下线也能串门。** 勾选「主人离线可进入」。约好朋友拿三成，分几次收完 10 个南瓜，朋友也能分到 3 个。还可以把收成放进[共享仓库](docs/screenshots/mp_shared_chest.webp)。
- **收成可以挂在集市。** 去[风车集市](docs/screenshots/mp_windmill_stalls.webp)摆摊，下线后照样能成交。回来记得到「待领箱」取货款。
- **一起下矿打首领。** 参与战斗的玩家各自领取掉落，多出来的材料可以[当面交易](docs/screenshots/mp_face_trade.webp)。

<details>
<summary><strong>联机步骤 · 连接公共服、交换好友码、设置分成</strong></summary>

1. **进入同一台服务器。** 首次打开时预填的地址是 `8.139.5.28`，端口是 `7778`。使用默认配置时口令留空，点击「连接并进入世界」。联机进度由服务器保存，与单人存档分开。
2. **交换好友码。** 打开「好友」→「添加好友 / 名片」，输入对方的好友码或昵称。对方在「好友申请」中同意后，就能从「好友列表」选择「拜访农场」。
3. **开放农场权限。** 新农场默认需要申请访问。主人打开[农场权限](docs/screenshots/mp_farm_perms.webp)，按好友设置参观、浇水、种植和收获权限。
4. **商量怎么分收成。** 可以让朋友代收、按比例分成，或把共同收成放入两人的[共享仓库](docs/screenshots/mp_shared_chest.webp)。分成时会累计余数，可以先用[分成计算器](https://miatxxx.github.io/cozy-zone/multiplayer.html#simulators)试算。

[查看好友列表](docs/screenshots/mp_social_hub.webp) · [同服市场](docs/screenshots/mp_market_board.webp)

**下线后会怎样？** 所有人都离开后，现实每过一小时，游戏日历推进一天，最多推进三天。遇到节日，日历会停下来等大家回来。

</details>

[公共服状态](https://miatxxx.github.io/cozy-zone/multiplayer.html) · [分成计算器](https://miatxxx.github.io/cozy-zone/multiplayer.html#simulators) · [自建服务器](CONTRIBUTING.md#自建服务器)

## 初到微风山谷

第一次玩，先到家门口的红色信箱旁按 `E`。收下周伯寄来的种子和金币，再去田里试试。需要查按键时，可以打开[操作速查](https://miatxxx.github.io/cozy-zone/guide.html#keys)。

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

**[v0.7.1 · 邻里四季](https://miatxxx.github.io/cozy-zone/updates.html)** 修复了小站长桌、共同画册、代收格和值班牌的互动问题。联机过夜后，日期和天气会同步刷新。四季主线的材料消耗、剧情跳过和暂停也已修正。

[晒晒你的小院](https://miatxxx.github.io/cozy-zone/community.html) · [查看开发日志](https://miatxxx.github.io/cozy-zone/community.html#journal) · [历次发布](https://github.com/MiaTxxx/cozy-zone/releases)

- **[常见问题](https://miatxxx.github.io/cozy-zone/guide.html#faq) · [反馈问题](https://github.com/MiaTxxx/cozy-zone/issues/new)**　请附上版本、系统、单人或联机模式、复现步骤和实际结果。请勿上传存档、身份文件或口令。
- **[参与开发](CONTRIBUTING.md)**　查看 Godot 4.7.2 客户端、Go 1.24+ 服务端和官网的[回归测试](CONTRIBUTING.md#回归测试)与[提交约定](CONTRIBUTING.md#提交改动)。

感谢 [Godot](https://godotengine.org/)、[Gorilla WebSocket](https://github.com/gorilla/websocket) 和[霞鹜文楷](https://github.com/lxgw/LxgwWenKai)项目。仓库暂未指定统一许可证。如需复用代码、美术或音乐，请先向维护者确认授权范围。

<p align="center">
  <a href="https://github.com/MiaTxxx/cozy-zone/releases/latest"><img src="https://img.shields.io/github/v/release/MiaTxxx/cozy-zone?style=flat&amp;color=337654" alt="Release"></a>
  <a href="https://github.com/MiaTxxx/cozy-zone/releases"><img src="https://img.shields.io/github/downloads/MiaTxxx/cozy-zone/total?style=flat&amp;color=86522a" alt="Downloads"></a>
</p>
