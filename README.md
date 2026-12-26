<div align="center">

# 🌾 Cozy Zone · 温柔田园

**一款基于 Godot 4.7.2 打造的 2D 像素风田园生活模拟与混合联机 RPG**

*私人农场隔离串门 · 公共世界公平共游 · 实体摆摊与离线寄售 · 四季生态与山谷奇遇*

<p>
  <a href="https://github.com/MiaTxxx/cozy-zone/releases/latest"><img src="https://img.shields.io/badge/Download-Windows%20v0.5.0-16A34A?style=for-the-badge&logo=windows&logoColor=white" alt="Download Windows v0.5.0" /></a>
  <a href="https://miatxxx.github.io/cozy-zone/"><img src="https://img.shields.io/badge/Website-miatxxx.github.io%2Fcozy--zone-E6A23C?style=for-the-badge&logo=githubpages&logoColor=white" alt="Official Website" /></a>
  <img src="https://img.shields.io/badge/Engine-Godot%204.7.2-478CBF?style=for-the-badge&logo=godotengine&logoColor=white" alt="Godot 4.7.2" />
  <img src="https://img.shields.io/badge/Server-Go%201.27%20%7C%20200%20Players%20%7C%207.5MB-00ADD8?style=for-the-badge&logo=go&logoColor=white" alt="Go Server" />
  <img src="https://img.shields.io/badge/World-11%20Maps%20%7C%204%20Seasons-D97706?style=for-the-badge" alt="11 Maps" />
</p>

<p>
  <a href="https://github.com/MiaTxxx/cozy-zone/releases/download/v0.5.0/CozyZone_Setup_v0.5.0.exe"><b>⬇️ 下载 Windows 安装包 (v0.5.0)</b></a> •
  <a href="https://miatxxx.github.io/cozy-zone/"><b>🌐 访问官网（GitHub Pages）</b></a> •
  <a href="#-实机画面一览">实机画面</a> •
  <a href="#-核心玩法系统">核心玩法</a> •
  <a href="#-混合联机模式m1m5">混合联机</a> •
  <a href="#-系统架构与数据流">系统架构</a> •
  <a href="#-世界地图总览11-张场景">11 张地图</a> •
  <a href="#-操作按键">操作按键</a> •
  <a href="#-快速开始与自建独立服">开服指南</a> •
  <a href="#-自动化测试与构建">测试与构建</a>
</p>

<img src="docs/screenshots/world_cottage_yard.webp" width="92%" alt="Cozy Zone 橡树小屋庭院实机画面" />

</div>

---

## ✨ 项目简介

**Cozy Zone（温柔田园）** 是一座没有外部引擎插件、不依赖重型数据库、开箱即跑的纯手写 2D 田园 RPG。

- **单人模式**：体验完整的四季二十八日山谷生活——开垦种田、垂钓图鉴、炉灶料理、矿洞冒险、农舍扩建、社区中心修复、村民好感与恋爱求婚、四季祭典趣味赛与雪山回转滑雪。
- **混合联机模式**：玩家各自拥有**独立存档的私人农场**，同时可以在**风车集市、镜湖、森林、矿洞、节日广场与雪山**等公共世界自由探索、组队打首领、摆摊寄售与跨服市场交易，并随时去好友家串门协作。

---

## 🖼️ 实机画面一览

### 山谷四季与公共世界

<table>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/world_cottage_yard.webp" alt="橡树小屋庭院" /><br/>
      <sub><b>橡树小屋庭院（私人农场）</b>：极简竖条 HUD、实景小地图、农田与牧场围栏</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/world_cottage_interior.webp" alt="橡树小屋室内" /><br/>
      <sub><b>橡树小屋室内</b>：手绘原木地板、石砌壁炉、窗边阳光、灶台与电视</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/world_mine.webp" alt="松林矿洞" /><br/>
      <sub><b>松林矿洞</b>：岩壁木梁、摇曳火把光晕、复古电梯与蓝色矿晶</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/mp_windmill_stalls.webp" alt="风车集市实体摊位" /><br/>
      <sub><b>风车集市</b>：8 个玩家实体摆摊位、全服交易市场板与委托板</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/feat_mailbox.webp" alt="每日橡木信箱" /><br/>
      <sub><b>每日橡木信箱</b>：36 封手写山谷来信与随信附赠（鱼竿 / 木剑 / 旧礼堂钥匙）</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/cg_04_train.webp" alt="6 幕像素开场剧情" /><br/>
      <sub><b>星露谷式 6 幕像素 CG 开场</b>：拆开外公信封，搭乘清晨蒸汽列车回到山谷</sub>
    </td>
  </tr>
</table>

### 混合联机核心面板

<table>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/mp_social_hub.webp" alt="好友中心与名片" /><br/>
      <sub><b>M1 好友与串门中心</b>：唯一好友码（CZ-XXXX-XXXX）、名片检索与待领箱入口</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/mp_farm_perms.webp" alt="私人农场权限与收获分成" /><br/>
      <sub><b>M2 私人农场权限面板</b>：访问模式、6 项细粒度权限、10 秒请离与按好友收获分成</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="docs/screenshots/mp_shared_chest.webp" alt="独立双人共享仓库" /><br/>
      <sub><b>M2 独立双人共享仓库</b>：同格物品区分共同收成 / 主人存入 / 好友存入，解除前可预览清算</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/screenshots/mp_market_board.webp" alt="全服交易市场" /><br/>
      <sub><b>M5 全服交易市场</b>：与实体摊位共用托管库存，标注最新出货参考价（南瓜 48 G）</sub>
    </td>
  </tr>
  <tr>
    <td colspan="2" align="center">
      <img src="docs/screenshots/mp_face_trade.webp" width="66%" alt="面对面安全交易" /><br/>
      <sub><b>M5 面对面防骗交易</b>：双方透明核对金币与物品，任意修改立即重置双方确认状态，双确认原子交换</sub>
    </td>
  </tr>
</table>

---

## 🌱 核心玩法系统

### 1. 八件成长工具（5 阶强化）

新开局直接携带 **100 G、10 防风草种子、10 胡萝卜种子、10 木材、3 蜂蜜茶点** 及前 6 件基础农具；垂钓竿与练习木剑分别于**第 2 天 / 第 4 天由门前信箱寄送解锁**，并可在铁匠铺逐级强化：**木制 → 铜制 → 铁制 → 金制 → 铱制**。

| 槽位 | 工具 | 获取途径 | 铁匠铺补买 | 核心能力 |
| :---: | --- | --- | :---: | --- |
| `1` | 播种袋 | 开局自带 | — | 播种当季种子 / 施用肥料 |
| `2` | 洒水壶 | 开局自带 | — | 浇灌作物；升级后支持直线/大范围连片浇水 |
| `3` | 采收篮 | 开局自带 | — | 采收成熟作物与牧场产出 |
| `4` | 伐木斧 | 开局自带 | 120 G | 砍伐树木获取木材与林果、清理荆棘 |
| `5` | 采矿镐 | 开局自带 | 150 G | 敲碎岩石矿脉、复原自由开垦草地 |
| `6` | 开垦锄 | 开局自带 | 100 G | 自由开垦草地为农田、挖掘闪光宝藏 |
| `7` | 垂钓竿 | 第 2 天信箱获赠（钓客柳叔） | 140 G | 河湖垂钓 21 种鱼类、挑战传奇鱼王与钓鱼宝箱 |
| `8` | 练习木剑 | 第 4 天信箱获赠（守矿咔咔） | 80 G | 矿洞挥砍击退怪物与每 5 层首领 |

### 2. 农耕生态、牧场与工坊加工

- **20 种四季作物**：含单收作物与多季连收作物（标注 🔁 为收获后自动再生），支持草地自由开垦与 3 种肥料（生长加速肥、保湿土壤、优质肥料）。
- **牧场与工坊**：鸡、牛、羊、猪每日照料产出蛋/奶/羊毛/松露菇；支持熔炉、酿造桶、腌制罐、蛋黄酱机、奶酪机、织布机、蜂箱、种子机、优质洒水器等工坊设备，以及农舍升级与鸡舍/畜棚/筒仓/温室建造。
- **21 种鱼类图鉴**：覆盖溪流、镜湖与矿洞水域，按季节/时段/天气刷新，记录个人最大体长纪录（cm），支持完美收杆与钓鱼宝箱掉落。
- **12 种料理与限时 Buff**：包含 4 道初始菜谱、4 道电视「美食频道」解锁菜谱及 4 道带速度/幸运/钓鱼/采矿防御加成的增益料理，按 `X` 一键食用。
- **6 件装备饰品 + 6 大社区收集包**：微光/磁铁/红宝石/吸血戒指与皮革/星界战靴；完成社区中心收集包可实景修复林间小站并解锁温室、矿车快速传送与淘金加成。

<details>
<summary><b>📋 点击展开：20 种作物、12 种料理、6 件装备与 6 大收集包完整速查表</b></summary>

#### 四季作物（20 种）
| 季节 | 作物列表 |
| --- | --- |
| **春季（9 种）** | 胡萝卜、卷心菜、花椰菜、防风草、土豆、樱桃萝卜、草莓 🔁、大蒜 |
| **夏季（8 种）** | 向日葵、甜菜、羽衣甘蓝 🔁、小麦、蓝莓 🔁、甜瓜、番茄 🔁、玉米 🔁 |
| **秋季（4 种）** | 南瓜、蔓越莓 🔁、茄子 🔁、山药 |

#### 料理与 Buff（12 种）
| 菜品 | 解锁方式 | 体力恢复 | 特殊增益 Buff |
| --- | --- | :---: | --- |
| 香煎太阳蛋 / 鲜菇奶香浓汤 / 暖心蜂蜜茶点 / 清香花草茶 | 初始解锁 | +35 ~ +90 | 基础体力与饱腹恢复 |
| 金秋南瓜浓汤 / 蜜汁烤胡萝卜 / 鲜鱼奶油烩汤 / 暖阳葵花果挞 | 电视机「美食频道」 | +75 ~ +125 | 高效回体与高额出货价 |
| 三倍浓缩咖啡 | 初始/制作 | +45 | 移速 +25%（180s） |
| 香辣熔岩鳗 | 制作 | +115 | 移速 +20%、幸运 +8%（240s） |
| 海浪布丁 | 制作/祭典 | +95 | 钓鱼等级 +2（240s） |
| 矿工能量餐 | 制作 | +105 | 采矿 +2、防御 +2（240s） |

#### 饰品与靴子（6 件）
`微光戒指`（矿洞扩光） · `磁铁戒指`（击杀怪物额外 +2G） · `红宝石戒指`（武器伤害 +15%） · `吸血戒指`（击杀回血 +4） · `皮革长靴`（防御 +2 / 移速 +5%） · `星界战靴`（防御 +5 / 移速 +10%）

#### 社区中心收集包（6 组）
`春季作物包`（解锁温室） · `矿工的工具包`（矿车特快养护） · `河畔鱼篓`（渔获售价 +15%） · `森林采集包` · `工艺工坊包` · `金库筹建包`

</details>

### 3. 四季祭典、村民社交与多存档
- **6 种动态天气**：晴天、阴天、下雨天、雷阵雨、小雪、大雪；雨雪天自动触发村民避雨日程与露天农田降雨浇灌。
- **四大季节祭典**：春季花祭（春 13 · 林间小站）、夏夜灯会（夏 11 · 镜湖浅滩）、丰收祭（秋 16 · 风车集市）、星光夜（冬 8 · 星光山丘）——均含祭典限定商店、礼盒领取与趣味小游戏（联机同步至多人积分榜）。
- **村民情感与日程**：250 好感/心（满 10 心），支持喜好礼物、生日双倍、多阶段心事件、6 心定情花束与 10 心求婚。
- **体验细节**：智能聚焦交互提示（仅在 NPC、商店服务台、门/梯子处浮现头顶提示，告别靠近每块地/草丛弹窗刷屏）；全地图围栏与建筑真实物理碰撞 + 读档/运行时自动防卡死脱困。

---

## 🌐 混合联机模式（M1–M5）

《Cozy Zone》采用**「私人农场实例 + 公共世界共享」**混合联机架构，所有经济、权限、库存与掉落均由无界面独立服务器（Dedicated Server）权威校验并原子落盘。

| 模块 | 核心特性 | 关键规则与验收标准 |
| :--- | :--- | :--- |
| **M1 身份与好友** | 唯一好友码（`CZ-XXXX-XXXX`）<br/>三入口加好友 + 个人待领箱 | 好友码查找 / 公共地图点玩家 / 昵称搜索均先展示名片（昵称、外观、好友码）；好友关系绑定 `player_uid`，改名保留；离线货款/清算/代收/赛奖统一发往个人待领箱（`claim_box`） |
| **M2 私人农场与串门** | 独立存档 `farms/<uid>.json`<br/>访问模式 + 6 项权限 + 10 秒请离<br/>精确余数分成 + 独立双人共享仓库 | 新农场默认「申请访问」；长期通行不自动授予离线访问；「禁止访问」仅暂停通行权、重开自动恢复；撤销进门立即禁操并关仓，10 秒倒计时后送回自家（断线重连直返自家），保留已获物品 |
| **M3 离线与空服推进** | 离线作物跨季保护<br/>全服离线缓慢推进 + 节日暂停 | 露天受雨与跨季保护解耦；离线作物有水继续长、缺水暂停、跨季不枯萎；全服空服起现实每满 **1 小时 = 1 游戏日**（连续空服上限 **3 天**），跨入节日自动停于 `06:00`（节日中途退出保留当时时刻），私人农场共用 3 天上限且上线后不重复结算 |
| **M4 公共世界与赛事** | 个人结算资源 + 合作稀有矿<br/>服务端权威矿洞怪物 & 5 层首领<br/>钓鱼大赛 / 滑雪榜 / 祭典榜 | 钓鱼、花草、木材与公共宝箱按个人独立结算（互不抢占）；稀有矿石与矿洞怪物/每 5 层首领仅向实际敲击/造成伤害的参与者独立发奖，旁观者 0 掉落；镜湖钓鱼大赛奖励发往待领箱，雪山 Top-20 成绩持久化 |
| **M5 多形态玩家交易** | 风车集市 8 实体摊位 + 离线寄售<br/>全服交易市场 + 面对面防骗交易 | 实体摊位与全服市场共用服务端托管库存；卖家离开或下线后仍可成交；并发抢购最后 1 件仅首笔成交、次笔 0 扣款；展示 `ITEM_SELL_PRICES` 出货参考价，低于基础价上架弹出二次确认；面对面交易任意改价重置双方确认 |

<details>
<summary><b>📐 点击展开：关键联机数值示例与防作弊边界</b></summary>

1. **按比例分成（余数累计）示例**：好友分成 `30%`，分两次各帮主人摘 `5` 个南瓜（共 `10` 个南瓜 + `10` 枚品质金币）→ 好友精确获得 **3 个南瓜 + 3 金币**，农场主人获得 **7 个南瓜 + 7 金币 + 全部 10 份留种**；耕种经验与个人收获委托进度归实际劳作的好友。两位好友并发摘同一株成熟作物时，仅首位成功结算。
2. **双人共享仓库隔离与清算示例**：小雨与主人共享仓库 A，阿明与主人共享仓库 B，两人严格互不可见；仓库内同种物品分三桶记录（`共同收成 / 主人存入 / 好友存入`），取出按「共同收成 → 本人存入」扣减，严禁取走对方个人存入；解除共享或删除好友前预览清单，确认后个人存入原路退回，共同收成平分（奇数多出 1 件归农场主人），发往双方待领箱。
3. **空服缓慢推进与节日暂停示例**：春季 12 日最后一名玩家离开，现实 8 小时后有人回到服务器 → 公共日历自动停在 **春季 13 日 `06:00`（花祭）**，连续有水/喷头的私人农田最多推进 **3 天生长**；恢复正常计时后，已结算的天数不再重复扣减。若最后一人在春季 13 日 `11:40` 离开，回来后仍停在 `11:40`。
4. **市场定价与并发抢购示例**：南瓜基础出货箱参考价 `48 G`，卖家在风车集市摊位标价 `65 G`（若低于 `48 G` 会触发低价确认弹窗）；摊位与全服交易市场共用该笔托管库存；卖家下线后两位买家并发抢购最后 1 件，仅第 1 位成交扣款 `65 G`，第 2 位失败且 `0` 扣款，货款自动落盘至卖家待领箱。

</details>

---

## 🏗️ 系统架构与数据流

### 混合联机服务端架构

```mermaid
flowchart LR
    subgraph Clients["多端 Godot 客户端"]
        C1["玩家 A（自家私人农场）"]
        C2["玩家 B（串门访问 A 的农场）"]
        C3["玩家 C（风车集市 / 矿洞 / 镜湖）"]
    end

    subgraph Server["Cozy Zone 无界面独立服 · UDP 7777 (ENet)"]
        DS["DedicatedServer<br/>时钟 / 空服3天缓慢推进 / 30s 自动刷盘"]
        NM["NetworkManager<br/>鉴权 / Zone 与 peer_farm_owner 隔离 / RPC 路由"]
        subgraph Services["6 大状态权威服务 (scripts/net/)"]
            S1["SocialService<br/>好友码 / 名片 / 关系"]
            S2["ClaimBoxService<br/>在线与离线待领箱"]
            S3["PrivateFarmService<br/>权限 / 10s请离 / 余数分成 / 双人仓"]
            S4["MineCombatService<br/>权威怪物 / 5层首领 / 合作稀有矿"]
            S5["PublicEventsService<br/>钓鱼赛 / 滑雪榜 / 祭典榜"]
            S6["TradeMarketService<br/>8摊位 / 全服托管 / 面对面交易"]
        end
    end

    subgraph Disk["原子写盘存档 (/var/lib/cozyzone)"]
        D1["world.json"]
        D2["social.json / market.json / events.json"]
        D3["players/&lt;uid&gt;.json"]
        D4["farms/&lt;owner_uid&gt;.json"]
    end

    C1 & C2 & C3 <-->|ENet UDP 7777| NM
    DS --> NM
    NM --> S1 & S2 & S3 & S4 & S5 & S6
    S1 & S2 & S3 & S4 & S5 & S6 --> Disk
```

### 私人农场权限、收获分配与共享仓库清算流

```mermaid
flowchart TD
    A["好友发起收获 / 串门请求"] --> B{"服务端校验权限<br/>& 是否处于 10s 请离倒计时"}
    B -->|被撤权 / 未授权| X["拒绝操作并自动关闭共享仓 UI<br/>10s 后送回自家（已获物品保留）"]
    B -->|通过| C["耕种经验 & 个人委托 → 实际劳作者<br/>留种 100% → 农场主人"]
    C --> D{"主人对该好友的收获规则"}
    D -->|代收 proxy| E["作物 + 品质金币 → 主人待领箱"]
    D -->|按比例 split| F["整数余数累计结算<br/>好友份额入背包 · 主人份额入待领箱"]
    D -->|完全共享 shared| G["存入「主人 ↔ 该好友」独立双人共享仓库<br/>(三桶记录：shared_harvest / owner_dep / friend_dep)"]
    G -->|解除共享或删好友| H["清算预览 → 确认清算<br/>个人存入原路退回 · 共同收成平分(奇数+1归主人)<br/>发往双方个人待领箱"]
```

---

## 🗺️ 世界地图总览（11 张场景）

| 区域 | 场景 ID | 定位 | 特色内容与联机玩法 |
| --- | --- | :---: | --- |
| **橡树小屋庭院** | `cottage_yard` | 私人农场 | 联机按人隔离、自由开垦农田、牧场动物、出货箱、双人共享仓库 |
| **橡树小屋室内** | `cottage_interior` | 私人室内 | 睡觉日结、料理灶台、电视机（天气/运势/食谱）、衣橱换装与室内装修 |
| **林间小站** | `station_path` | 公共枢纽 | 社区中心 6 大收集包修复区、矿车枢纽、**春季花祭**会场 |
| **风车集市** | `windmill_market` | 公共商业区 | **8 个玩家实体摊位**、**全服交易市场板**、铁匠铺、种子铺、每日委托板、**丰收祭**会场 |
| **溪流花谷** | `stream_valley` | 公共野外 | 沿河个人垂钓点、野花采集、钓客柳叔与采风画师 |
| **微风松林** | `whispering_woods` | 公共森林 | 多人探索、个人木材/蘑菇采集、合作稀有矿脉、清除荆棘、木工坊 |
| **松林矿洞** | `mine` | 公共副本 | 土岩/冰晶/熔岩多层矿洞、电梯/梯子、权威怪物与**每 5 层组队首领** |
| **镜湖浅滩** | `mirror_lake` | 公共水域 | 共同钓鱼、**镜湖钓鱼大赛报名板**、圆舟湖心寻宝、**夏夜灯会**会场 |
| **星光山丘** | `starlight_hill` | 公共高地 | 水晶矿脉、观景长椅、**冬季星光夜**会场 |
| **晴空微缩小镇** | `tiny_city` | 公共小镇 | 杂货铺（浓缩咖啡与精选种子）、城乡鲜食快递订单 |
| **云顶滑雪场** | `tiny_ski` | 公共雪山 | 索道缆车登顶、6 道红蓝回转旗门计时赛、**全服 Top-20 滑雪排行榜** |

---

## 🎮 操作按键

| 按键 / 输入 | 功能说明 |
| --- | --- |
| `W A S D` / 方向键 / 手柄左摇杆 | 角色移动 |
| `E` / `Space` / 小键盘 `Enter` / 手柄 `A` | 智能交互、打开设施、推进对话 |
| `F` / 鼠标左键 | 使用当前选中工具；联机时左键点击公共地图其他玩家可弹出名片（加好友/串门/交易） |
| `1`–`8` | 切换 8 格工具带 |
| `9` `0` `-` `=` | 使用 4 格快捷物品栏 |
| `B` / `I` | 打开行囊（背包、热键栏、五维技能、好感、鱼类/物品图鉴、换装） |
| `J` | 打开委托日志 |
| `C` | 打开制作与工坊菜单 |
| `G` | 向身边最近的村民赠送礼物 |
| `X` | 快捷食用背包内回复最高的食物 |
| `Enter` | 菜单确认；联机在世界内打开聊天输入框（0.5s 限流，上限 120 字） |
| `Esc` / 手柄 `Start` / `B` | 暂停菜单 / 关闭弹窗 / 退出对话 |

---

## 🚀 快速开始与自建独立服

### 0. 普通玩家直接下载（无需安装 Godot）
- **Windows 安装包（推荐）**：[CozyZone_Setup_v0.5.0.exe](https://github.com/MiaTxxx/cozy-zone/releases/download/v0.5.0/CozyZone_Setup_v0.5.0.exe)（含中文向导与桌面快捷方式，默认直连 Go 200 人独立服 `8.139.5.28:7778`）
- **Windows 绿色免安装版**：[CozyZone_Portable_v0.5.0_win64.zip](https://github.com/MiaTxxx/cozy-zone/releases/download/v0.5.0/CozyZone_Portable_v0.5.0_win64.zip)（解压直接双击 `CozyZone.exe` 运行）
- **全部发布版本**：[GitHub Releases](https://github.com/MiaTxxx/cozy-zone/releases)

### 1. 开发者本地源码运行
- **Godot 4.7.2**（GL Compatibility / OpenGL 3.3，默认 `1280×720`）

```bash
git clone https://github.com/MiaTxxx/cozy-zone.git
cd cozy-zone
godot --path .
```

### 2. 加入联机服务器
打开游戏 → 标题画面点击 **「联机共游」** → 已预填公网 Go 高并发独立服 `8.139.5.28`（端口 `7778`，口令留空），一键直连进入自己的私人农场或公共世界。
- 首次连服会在 `user://player_identity.json` 生成持久角色身份，断线重连自动恢复原角色、好友码与私人农场；**卸载或删除该文件前请先备份**。

### 3. 本机一键开服（同机双开 / 局域网 / 异地组网）

```bash
# 直接以源码启动无界面独立服（监听本机 UDP 7777）
godot --headless --path . -- \
  --dedicated-server --port=7777 --max-players=16 --save-dir=user://local_mp_server
```

### 4. Linux 2核2G 云服务器生产部署
独立服不加载任何地图贴图与音频，实测常驻内存仅 **~155–200 MB**、空闲单核 CPU < 5%，完整放行 `UDP 7777`、免模板导出 `.pck` 与 `systemd` 守护教程请阅读 **[deploy/README_SERVER.md](deploy/README_SERVER.md)**。

```bash
# 生产环境启动命令（由 deploy/cozyzone-server.service 托管）
/opt/cozyzone/godot --headless --rendering-driver dummy \
  --main-pack /opt/cozyzone/cozyzone_server.pck \
  -- --dedicated-server --port=7777 --max-players=16 --save-dir=/var/lib/cozyzone
```

<details>
<summary><b>💾 点击展开：服务端原子写盘存档结构</b></summary>

```text
/var/lib/cozyzone/
├── world.json                 # 公共世界：日历/天气/空服时钟/社区中心/公共设备
├── social.json                # 全服好友目录、唯一好友码映射、好友关系与待处理申请
├── market.json                # 风车集市 8 个实体摊位与全服托管寄售挂单
├── events.json                # 雪山 Top-20 滑雪榜与四季祭典多人积分榜
├── players/
│   └── <player_uid>.json      # 钱包、背包、五维技能、好感、待领箱、个人采集冷却与宝箱记录
└── farms/
    └── <owner_uid>.json       # 私人农场田块、施肥、设备、访问模式、6项权限、分成余数与双人共享仓库
```

所有持久化文件均采用「先写 `.tmp` 再原子重命名」策略，避免异常断电造成存档损坏。

</details>

---

## 🧪 自动化测试与构建

> 修改任意 `scenes/world/*.tscn` 中的可交互节点后，请先执行 `python tools/generate_valid_nodes.py` 刷新服务端节点白名单 `resources/valid_nodes.json`。

| 验证脚本 | 覆盖范围 | 通过标准 |
| --- | --- | --- |
| `tools/verify_game.gd` | 全量核心回归（场景、剧情、工具、经济、四季、旧存档迁移、安全边界） | `ALL VERIFICATION CHECKS PASSED!`（退出码 `0`） |
| `tools/verify_hybrid_mp.gd` | 混合联机 M1–M5 全部 56 项规则与数值示例专项验收 | `passed=56 failed=0`（退出码 `0`） |
| `tools/verify_multiplayer.gd` | 多人并发、重名/顶号、反作弊与握手压测 | `ALL MULTIPLAYER VERIFICATION CHECKS PASSED!` |
| `tools/playtest_scene_targets.gd` | 全 11 张地图 BFS 寻路与所有交互目标可达性验证 | `SCENE ACCESS failures=0` |
| `tools/playtest_hybrid_ui.gd` | 1280×720 联机界面与风车集市摊位实机渲染截图回归 | 输出 6 张完整渲染图 |

```bash
# 运行核心回归与混合联机专项验收
godot --headless --path . -s res://tools/verify_game.gd
godot --headless --path . -s res://tools/verify_hybrid_mp.gd
godot --headless --path . -s res://tools/playtest_scene_targets.gd
```

### 导出与打包

```bash
# 1. 导出 Linux 无界面独立服数据包
godot --headless --path . --export-pack "Linux Dedicated Server" build/server/cozyzone_server.pck

# 2. 导出 Windows 便携版客户端
godot --headless --path . --export-release "Windows Desktop" build/windows/CozyZone.exe

# 3. 构建 Windows 安装程序（需 Inno Setup 6.3+）
ISCC.exe tools/installer/cozyzone.iss
```

---

## 📂 项目目录结构

```text
Cozy Zone/
├── assets/                   # 地图底图、角色/作物/道具/怪物精灵、UI 皮肤与音效 BGM
├── deploy/                   # Linux 独立服部署指南（README_SERVER.md）与 systemd 守护配置
├── docs/screenshots/         # README 实机展示截图（世界场景 + 混合联机 UI）
├── resources/                # 全局主题、季节着色器、TileSet 与合法节点白名单（valid_nodes.json）
├── scenes/                   # 11 张世界地图、交互实体预制体与 UI 场景
├── scripts/
│   ├── autoload/             # GameState / SaveManager / SceneManager / DialogueManager / AudioManager / NetworkManager
│   ├── entities/             # 玩家、远程玩家名片、农田、采集物、怪物/首领、NPC、滑雪与工坊设备
│   ├── net/                  # DedicatedServer 与 6 大混合联机服务（Social/ClaimBox/PrivateFarm/MineCombat/PublicEvents/TradeMarket）
│   ├── ui/                   # HUD、行囊、商店、祭典、好友中心、待领箱、农场权限、双人仓库、交易市场、实体摊位、面对面交易
│   └── world/                # 地图基类、围栏物理碰撞与自动防卡死、矿洞生成、光影与季节联动
└── tools/                    # 美术/音频/场景构建脚本、自动化无头验收脚本与 Inno Setup 安装脚本
```

---

<div align="center">
  <sub>Made with ❤️ and Godot 4.7.2 · 欢迎在 <a href="https://github.com/MiaTxxx/cozy-zone/issues">Issues</a> 提交反馈与建议</sub>
</div>
