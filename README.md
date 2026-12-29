<p align="center"><strong>简体中文</strong> · <a href="README.en.md">English</a> · <a href="https://miatxxx.github.io/cozy-zone/">游戏官网</a></p>

<p align="center">
  <a href="https://miatxxx.github.io/cozy-zone/"><picture><source media="(prefers-reduced-motion: reduce)" srcset=".github/readme/breeze.jpg"><img width="100%" src=".github/readme/breeze.webp" alt="Cozy Zone · 温柔田园，微风山谷的四季"></picture></a>
</p>

<p align="center">
  <strong>同一座山谷，各自一座农场</strong><br>
  <sub>Windows 64 位 · 单人 / 好友联机 · v0.7.1</sub>
</p>

<p align="center">
  <a href="#下载与存档"><img src=".github/readme/download.svg" alt="免费下载"></a>
  <a href="https://miatxxx.github.io/cozy-zone/trailer.mp4?v=2"><img src=".github/readme/watch.svg" alt="观看 24 秒有声宣传片"></a>
</p>

**Cozy Zone · 温柔田园** 是一款像素田园 RPG。外公把小屋和《四季手账》留给了你。清晨给菜苗浇水，午后去镜湖划船，周日傍晚记得回小站吃饭。朋友住在同一座山谷，有自己的田，也能来你家帮忙。

<p align="center">
  <a href="#初到微风山谷">新手指南</a> · <a href="#和好友一起玩">好友联机</a> · <a href="CONTRIBUTING.md">源码运行</a>
</p>

## 下载与存档

**[v0.7.1 · 邻里四季](https://github.com/MiaTxxx/cozy-zone/releases/tag/v0.7.1)**　Windows 64 位，免费游玩，无需安装 Godot。

- **[安装版](https://github.com/MiaTxxx/cozy-zone/releases/download/v0.7.1/CozyZone_Setup_v0.7.1.exe)** · 191.9 MiB　运行 EXE，按向导安装。首次游玩推荐。
- **[免安装版](https://github.com/MiaTxxx/cozy-zone/releases/download/v0.7.1/CozyZone_Portable_v0.7.1_win64.zip)** · 204.2 MiB　解压 ZIP 到新文件夹，双击 `CozyZone.exe`。

安装包未签名，可在[下载页核对 SHA-256](https://miatxxx.github.io/cozy-zone/download.html)。macOS 和 Linux 用户可尝试[从源码启动](CONTRIBUTING.md#运行客户端)。

<details>
<summary><strong>更新游戏、卸载或换电脑，进度会丢吗？</strong></summary>

安装程序默认保留存档和联机身份，卸载也会保留存档目录。升级或换电脑前，先退出游戏，备份整个 `%APPDATA%\Godot\app_userdata\Cozy Zone` 文件夹。

- **单人进度**保存在本机。首次迁移格式版本低于 7 的存档时，游戏会尝试创建 `.pre_v7.bak` 备份。
- **联机进度**由服务器保存。换电脑后，请保留原来的 `player_identity.json` 并连接原服务器。不要把身份文件发给别人。

</details>

## 朋友来串门

“这排我来浇！”阿云说完，小满眼前的胡萝卜地就湿了。紧接着，旁边那畦卷心菜也浇好了。

<p align="center">
  <a href="https://miatxxx.github.io/cozy-zone/multiplayer.html#visit"><picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/preview/friends.webp"><img width="100%" src=".github/readme/neighbors.webp" alt="阿云来小满的院子浇水，两块田地依次变深"></picture></a>
</p>

<sub>开发预览 · 新庭院尚未随 v0.7.1 发布。画面录自连接同一独立服的两个游戏客户端，移动、聊天和浇水由脚本控制。</sub>

[看六段实机短片](https://miatxxx.github.io/cozy-zone/#life) · [看 24 秒开发预告](https://miatxxx.github.io/cozy-zone/preview/trailer.mp4) · [逛新版地图](https://miatxxx.github.io/cozy-zone/explore.html?edition=preview) · [对照正式版实景](https://miatxxx.github.io/cozy-zone/explore.html#gallery)

## 微风山谷的四季

> “花祭热闹过一阵子，大家反而问我最多的是同一个问题：「这屋檐下的长桌，下周还开吗？」”
>
> —— 老站长周伯

[![春季剧情插画，邻居们在林间小站的屋檐下分享第一顿饭](docs/art/journal-spring.webp)](https://miatxxx.github.io/cozy-zone/explore.html#story)

**春天，小站缺一张能坐稳的长凳。** 攒够 8 份木材，请[阿木](https://miatxxx.github.io/cozy-zone/villagers.html?who=lumberjack)修好凳脚，或者找梅婶搬来一张旧凳。她还会给你塞个碎花布垫子。

等大家吃过第一顿饭，每周日傍晚就有了固定的聚餐。长桌旁空出来的一角，留给路人喝茶，还是给邻居交换种子？你可以先选一种，往后再换。

<details>
<summary><strong>翻到夏、秋、冬（含少量剧情提示）</strong></summary>

- **夏天**，暴雨要来了。和周伯商量先疏通排水沟，还是先修漏雨的屋檐。
- **秋天**，接下小镇的第一笔订单。收成不够时，可以用加工品补足，也可以商量晚一班再送。
- **冬天**，试行班车要出发了。守了这么多年站台的周伯，这次能当一回乘客吗？

年末的合影可以保存为 PNG。没做完的邻里小事，来年还能接着做。

</details>

### 星光山丘上的文静

**开发预览** · 初见那天，文静在镜湖边分给你一杯半糖的桂花奶茶。傍晚再遇见她时，摊开的手账里夹着一枚梧桐叶书签。

[![文静系着豆沙色发带，捧着奶茶在月下的长椅上回眸](docs/art/wenjing-starlight.webp)](https://miatxxx.github.io/cozy-zone/villagers.html?who=wenjing)

<p align="center">
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=wenjing"><img width="12%" src="docs/portraits/wenjing_portrait.png" alt="文静"></a>
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=station_master"><img width="12%" src="docs/portraits/station_master_portrait.png" alt="周伯"></a>
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=companion"><img width="12%" src="docs/portraits/girl_portrait.png" alt="苏晴"></a>
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=florist"><img width="12%" src="docs/portraits/florist_portrait.png" alt="杏儿"></a>
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=blacksmith"><img width="12%" src="docs/portraits/blacksmith_portrait.png" alt="阿锻"></a>
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=goblin"><img width="12%" src="docs/portraits/goblin_portrait.png" alt="咕噜"></a>
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=yeti"><img width="12%" src="docs/portraits/ski_yeti_portrait.png" alt="白团"></a>
  <br>
  <sub>点头像读故事 · <a href="https://miatxxx.github.io/cozy-zone/villagers.html">认识全部 15 位邻居</a></sub>
</p>

<p align="center">
  <a href="https://miatxxx.github.io/cozy-zone/explore.html#story">读六幕开场故事</a> · <a href="https://miatxxx.github.io/cozy-zone/#journal">翻开四季手账</a> · <a href="https://miatxxx.github.io/cozy-zone/">去官网看四季全景、听配乐</a>
</p>

## 和好友一起玩

你们各自拥有一座农场。想让朋友趁你下线时收南瓜，可以只给这位好友开放收获权限，再勾选「主人离线可进入」。

[查看农场权限](docs/screenshots/mp_farm_perms.webp) · [打开双人共享仓库](docs/screenshots/mp_shared_chest.webp)

**收成怎么分？** 约好朋友拿三成，哪怕分几次收完 10 个南瓜，朋友也能拿到 3 个。想攒着一起用，就把共同收成放进共享仓库。

<details>
<summary><strong>第一次联机，怎么找到朋友？</strong></summary>

1. 在标题界面选「联机共游」。公共服地址为 `8.139.5.28`，端口 `7778`，口令留空。两人都点「连接并进入世界」。
2. 打开「好友」→「添加好友 / 名片」，输入好友码或昵称。对方在「好友申请」中同意后，从[好友列表](docs/screenshots/mp_social_hub.webp)选择「拜访农场」。
3. 新农场默认需要申请访问。主人在「农场权限」中按好友开放参观、浇水、种植或收获。

只想和熟人一起玩，可以[自建服务器](CONTRIBUTING.md#自建服务器)并设置口令。农场的「仅限邀请」只控制谁能进入这座农场。

</details>

<details>
<summary><strong>交易、组队下矿和离线时间怎么算？</strong></summary>

- 在[风车集市](docs/screenshots/mp_windmill_stalls.webp)摆摊，商品会同步到[同服市场](docs/screenshots/mp_market_board.webp)。离线期间也能成交，回来后去「待领箱」取货款。
- 一起下矿打首领，参战玩家各自领取掉落。想交换材料，可以发起[面对面交易](docs/screenshots/mp_face_trade.webp)。
- 服务器无人在线时，每过一小时结算一个游戏日，最多三天。遇到节日，公共日历会停下来等大家，私人农场仍会在这三天内结算。

</details>

[公共服状态](https://miatxxx.github.io/cozy-zone/multiplayer.html) · [分成计算器](https://miatxxx.github.io/cozy-zone/multiplayer.html#simulators) · [自建服务器](CONTRIBUTING.md#自建服务器)

## 初到微风山谷

在空存档槽选择「新的故事」。按 `M` 可以随时查看地图。

1. **回家。** [正式版 v0.7.1](https://miatxxx.github.io/cozy-zone/explore.html) 从林间小站向东穿过溪流花谷就到庭院。[开发预览](https://miatxxx.github.io/cozy-zone/explore.html?edition=preview&place=stream_valley) 需要在花谷之后先经过风车集市。
2. **拆信。** 站在[红色信箱](docs/screenshots/feat_mailbox.webp)旁按 `E`，点「收取随信附赠」，领 50 金币和 5 袋防风草种子。
3. **种第一块田。** 面向空苗床，按 `Q` 选种，按 `1`、`F` 播种，再按 `2`、`F` 浇水。回屋睡觉进入下一天。中途退出前按 `Esc` 选择「保存进度」。

[新手七日指南](https://miatxxx.github.io/cozy-zone/guide.html) · [操作速查](https://miatxxx.github.io/cozy-zone/guide.html#keys) · [常见问题](https://miatxxx.github.io/cozy-zone/guide.html#faq) · [探索 11 张地图](https://miatxxx.github.io/cozy-zone/explore.html)

<p align="center">
  <img width="12%" src="assets/sprites/crops/sunflower_00.png" alt="">
  <img width="12%" src="assets/sprites/crops/sunflower_01.png" alt="">
  <img width="12%" src="assets/sprites/crops/sunflower_02.png" alt="">
  <img width="12%" src="assets/sprites/crops/sunflower_03.png" alt="">
  <img width="12%" src="assets/sprites/crops/sunflower_04.png" alt="">
  <img width="12%" src="assets/sprites/crops/sunflower_05.png" alt="">
  <br>
  <strong>夏天的第一朵向日葵，你会留给谁？</strong>
</p>

放进[出货箱](docs/screenshots/feat_shipping_bin.webp)，夜里能结算 **34 金币**。送给[阿禾](https://miatxxx.github.io/cozy-zone/villagers.html?who=farmer)，正好是她喜欢的礼物。也可以在电视美食频道学会食谱，加一份小麦和一枚鸡蛋，做成能恢复 **95 点体力**的暖阳葵花果挞。

<p align="center"><a href="https://miatxxx.github.io/cozy-zone/atlas.html">查 20 种作物、食谱与邻居喜好 →</a></p>

## 开发与验证

Godot 4.7.2 客户端从 [标题界面](scenes/ui/title_screen.tscn) 启动。[世界场景](scenes/world/) 与 [地图脚本](scripts/world/) 负责探索和交互，[Go 1.24+ 独立服](server/go/) 通过 WebSocket 同步玩家、农场和公共世界。

- **导入并启动**　先运行 `godot --headless --path . --import`，再运行 `godot --path .`。
- **核心回归**　`godot --headless --max-fps 60 --path . -s res://tools/verify_game.gd`
- **服务端测试**　`go -C server/go test ./...`

[本轮地图验证记录](tools/world_quality.md) · [测试与贡献指南](CONTRIBUTING.md) · [官网源码](docs/)

## 版本与社区

**[v0.7.1 · 邻里四季](https://miatxxx.github.io/cozy-zone/updates.html)** 修复了小站长桌、共同画册、代收格和值班牌的互动问题。联机过夜后，日期和天气会同步刷新。四季主线的材料消耗、剧情跳过和暂停也已修正。

[晒晒你的小院](https://miatxxx.github.io/cozy-zone/community.html) · [查看开发日志](https://miatxxx.github.io/cozy-zone/community.html#journal) · [历次发布](https://github.com/MiaTxxx/cozy-zone/releases)

- **[常见问题](https://miatxxx.github.io/cozy-zone/guide.html#faq) · [反馈问题](https://github.com/MiaTxxx/cozy-zone/issues/new)**　请附上版本、系统、单人或联机模式、复现步骤和实际结果。请勿上传存档、身份文件或口令。

感谢 [Godot](https://godotengine.org/)、[Gorilla WebSocket](https://github.com/gorilla/websocket) 和[霞鹜文楷](https://github.com/lxgw/LxgwWenKai)项目。仓库暂未指定统一许可证。如需复用代码、美术或音乐，请先向维护者确认授权范围。

<p align="center"><a href="https://github.com/MiaTxxx/cozy-zone/releases/latest">下载最新正式版</a> · <a href="https://miatxxx.github.io/cozy-zone/">回到微风山谷</a></p>
