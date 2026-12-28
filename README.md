<p align="center"><strong>简体中文</strong> · <a href="README.en.md">English</a> · <a href="https://miatxxx.github.io/cozy-zone/">游戏官网</a></p>

<p align="center">
  <a href="https://miatxxx.github.io/cozy-zone/"><picture><source media="(prefers-reduced-motion: reduce)" srcset=".github/readme/cover.jpg"><img width="100%" src=".github/readme/seasons.webp" alt="Cozy Zone · 温柔田园，微风山谷的四季"></picture></a>
</p>

<p align="center">
  <strong>同一座山谷，各自一座农场</strong><br>
  <sub>Windows 64 位 · 单人 / 好友联机 · v0.7.1</sub>
</p>

<p align="center">
  <a href="#下载与存档"><img src=".github/readme/download.svg" alt="免费下载"></a>
  <a href="https://miatxxx.github.io/cozy-zone/trailer.mp4?v=2"><img src=".github/readme/watch.svg" alt="观看 24 秒有声宣传片"></a>
</p>

**Cozy Zone · 温柔田园** 是一款可以和朋友一起玩的像素田园 RPG。外公留下的小屋还在，门口的信箱里多了一封信。你可以照着他的《四季手账》修复旧礼堂，也可以先拎上洒水壶，到朋友家串个门。

<p align="center">
  <a href="#初到微风山谷">新手指南</a> · <a href="#和好友一起玩">好友联机</a> · <a href="CONTRIBUTING.md">源码运行</a>
</p>

## 在山谷过一天

<table>
  <tr>
    <td width="50%" valign="top"><a href="https://miatxxx.github.io/cozy-zone/#life"><picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/clips/harvest.webp"><img width="100%" src=".github/readme/valley.webp" alt="庭院里的作物从发芽到成熟，访客来帮忙收获"></picture></a><br><strong>清晨 · 菜地</strong><br>给菜苗浇水，邀朋友来收菜。</td>
    <td width="50%" valign="top"><a href="docs/screenshots/world_mirror_lake.webp"><img src="docs/screenshots/world_mirror_lake.webp" width="100%" alt="镜湖浅滩的钓鱼水域"></a><br><strong>午后 · 镜湖</strong><br>拿上柳叔送的钓竿，朝水花抛钩。</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="docs/screenshots/world_mine.webp"><img src="docs/screenshots/world_mine.webp" width="100%" alt="松林矿洞的火把、矿石与木支架"></a><br><strong>傍晚 · 矿洞</strong><br>带上镐和木剑，和朋友一起打首领。</td>
    <td width="50%" valign="top"><a href=".github/readme/market.webp"><picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/screenshots/mp_windmill_stalls.webp"><img width="100%" src=".github/readme/market.webp" alt="两名联机玩家在风车集市碰面"></picture></a><br><strong>收工 · 集市</strong><br>把收成摆上摊，下线后也能成交。</td>
  </tr>
</table>

<sub>农场动图加速了作物生长，访客由游戏模拟。集市动图录自连接同一独立服的两个客户端，移动和聊天由脚本控制。</sub>

[看三段有声短片](https://miatxxx.github.io/cozy-zone/#life) · [浏览 18 张实机截图](https://miatxxx.github.io/cozy-zone/explore.html#gallery) · [探索 11 张地图](https://miatxxx.github.io/cozy-zone/explore.html)

## 下载与存档

**[v0.7.1 · 邻里四季](https://github.com/MiaTxxx/cozy-zone/releases/tag/v0.7.1)**　Windows 64 位，免费游玩，无需安装 Godot。

| 下载 | 打开方式 |
| --- | --- |
| **[安装版](https://github.com/MiaTxxx/cozy-zone/releases/download/v0.7.1/CozyZone_Setup_v0.7.1.exe)**<br><sub>191.9&nbsp;MiB</sub> | 运行 EXE，按向导安装。首次游玩推荐。 |
| **[免安装版](https://github.com/MiaTxxx/cozy-zone/releases/download/v0.7.1/CozyZone_Portable_v0.7.1_win64.zip)**<br><sub>204.2&nbsp;MiB</sub> | 解压 ZIP 到新文件夹，双击 `CozyZone.exe`。 |

安装包未签名，可在[下载页核对 SHA-256](https://miatxxx.github.io/cozy-zone/download.html)。macOS 和 Linux 用户可尝试[从源码启动](CONTRIBUTING.md#运行客户端)。

<details>
<summary><strong>更新游戏、卸载或换电脑，进度会丢吗？</strong></summary>

安装程序默认保留存档和联机身份，卸载也会保留存档目录。升级或换电脑前，先退出游戏，备份整个 `%APPDATA%\Godot\app_userdata\Cozy Zone` 文件夹。

- **单人进度**保存在本机。首次迁移格式版本低于 7 的存档时，游戏会尝试创建 `.pre_v7.bak` 备份。
- **联机进度**由服务器保存。换电脑后，请保留原来的 `player_identity.json` 并连接原服务器。不要把身份文件发给别人。

</details>

## 微风山谷的四季

> “花祭热闹过一阵子，大家反而问我最多的是同一个问题：「这屋檐下的长桌，下周还开吗？」”
>
> —— 老站长周伯

[![春季剧情插画，邻居们在林间小站的屋檐下分享第一顿饭](assets/sprites/cutscenes/story_spring_eaves_meal.png)](https://miatxxx.github.io/cozy-zone/explore.html#story)

**春天，小站缺一张能坐稳的长凳。** 攒够 8 份木材，请[阿木](https://miatxxx.github.io/cozy-zone/villagers.html?who=lumberjack)修好凳脚，或者找梅婶搬来一张旧凳。她还会给你塞个碎花布垫子。

等大家吃过第一顿饭，每周日傍晚就有了固定的聚餐。长桌旁空出来的一角，留给路人喝茶，还是给邻居交换种子？你可以先选一种，往后再换。

<details>
<summary><strong>翻到夏、秋、冬（含少量剧情提示）</strong></summary>

- **夏天**，暴雨要来了。和周伯商量先疏通排水沟，还是先修漏雨的屋檐。
- **秋天**，接下小镇的第一笔订单。收成不够时，可以用加工品补足，也可以商量晚一班再送。
- **冬天**，试行班车要出发了。守了这么多年站台的周伯，这次能当一回乘客吗？

年末的合影可以保存为 PNG。没做完的邻里小事，来年还能接着做。

</details>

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

<p align="center">
  <a href="https://miatxxx.github.io/cozy-zone/explore.html#story">读六幕开场故事</a> · <a href="https://miatxxx.github.io/cozy-zone/">去官网看四季全景、听配乐</a>
</p>

## 和好友一起玩

你们各自拥有一座农场。想让朋友趁你下线时收南瓜，可以只给这位好友开放收获权限，再勾选「主人离线可进入」。

<p align="center">
  <a href="docs/screenshots/mp_farm_perms.webp"><img width="49%" src="docs/screenshots/mp_farm_perms.webp" alt="农场权限，可为每位好友单独设置"></a>
  <a href="docs/screenshots/mp_shared_chest.webp"><img width="49%" src="docs/screenshots/mp_shared_chest.webp" alt="双人共享仓库，分别记录共同收成和个人存入"></a><br>
  <sub>农场权限与双人共享仓库 · 点击图片放大</sub>
</p>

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

单人游玩时，选一个空存档槽，点击「新的故事」。建议从春天开始。带「●」的槽位已有进度。

1. **找到家。** 从林间小站往东，穿过溪流花谷就是[橡树小屋庭院](docs/screenshots/world_cottage_yard.webp)。按 `M` 看地图。
2. **拆开周伯的信。** 在[红色信箱](docs/screenshots/feat_mailbox.webp)旁按 `E`，点「收取随信附赠」，领 50 金币和 5 袋防风草种子。
3. **种下第一块田。** 面向空苗床，按 `Q` 选种子，按 `1` 选播种袋，按 `F` 播种。再按 `2` 换洒水壶，按 `F` 浇水。
4. **回屋睡一觉。** 睡醒就到第二天。想中途离开，按 `Esc` 选择「保存进度」。作物成熟后，按 `3` 换采收篮，按 `F` 收获。

[新手七日指南](https://miatxxx.github.io/cozy-zone/guide.html) · [操作速查](https://miatxxx.github.io/cozy-zone/guide.html#keys) · [常见问题](https://miatxxx.github.io/cozy-zone/guide.html#faq)

<details>
<summary><strong>接下来的四封信与温室解锁</strong></summary>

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

每季 28 天。节日当天可以去会场领礼物、参加小游戏。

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

洒水壶空了，选中它，到风车集市的水井或蓄水槽旁按 `F` 补水。

用手柄时，左摇杆移动，`A` 互动，`X` 使用工具，左右肩键切换工具，`Y` 吃东西。

</details>

<p align="center">
  <img width="13%" src="assets/sprites/crops/sunflower_00.png" alt="">
  <img width="13%" src="assets/sprites/crops/sunflower_01.png" alt="">
  <img width="13%" src="assets/sprites/crops/sunflower_02.png" alt="">
  <img width="13%" src="assets/sprites/crops/sunflower_03.png" alt="">
  <img width="13%" src="assets/sprites/crops/sunflower_04.png" alt="">
  <img width="13%" src="assets/sprites/crops/sunflower_05.png" alt="">
  <br>
  <strong>夏天的第一朵向日葵，你会留给谁？</strong>
</p>

放进[出货箱](docs/screenshots/feat_shipping_bin.webp)，夜里能结算 **34 金币**。送给[阿禾](https://miatxxx.github.io/cozy-zone/villagers.html?who=farmer)，正好是她喜欢的礼物。也可以在电视美食频道学会食谱，加一份小麦和一枚鸡蛋，做成能恢复 **95 点体力**的暖阳葵花果挞。

<p align="center"><a href="https://miatxxx.github.io/cozy-zone/atlas.html">查 20 种作物、食谱与邻居喜好 →</a></p>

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
