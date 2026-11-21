# Cozy Zone 2核2G Linux 独立服部署指南

状态权威 headless 服只持有 `GameState` 世界数据 + 玩家档案，不加载任何地图、TileMap 或贴图，
因此常驻内存实测约 **150–170 MB**（Linux 空服加载 world.json 后约 164 MB；Windows 16 人持续状态流压测中 RSS 不增长），空闲时单核 CPU < 5%（16 人同图走动见第 6 节）。

## 1. 放行 UDP 端口

云端安全组与系统防火墙都必须放行 **7777/udp**（ENet 走 UDP 单端口）。

```bash
# 云厂商控制台：安全组入方向添加 UDP:7777
sudo ufw allow 7777/udp          # Debian/Ubuntu
sudo firewall-cmd --add-port=7777/udp --permanent && sudo firewall-cmd --reload   # CentOS/RHEL
```

端口连通性自测（在服务器上监听、在本地发包）：

```bash
ss -lunp | grep 7777
nc -u -v  <服务器IP> 7777
```

## 2. 免模板部署（推荐，无需本机 Linux 导出模板）

Godot 4 的 `--dedicated_server` 导出会剥离贴图/音频，但生成 Linux 可执行文件仍需要 Linux 导出模板。
如果暂时没有安装模板，可以直接在服务器上用官方 Linux 版 Godot 加载 Windows 导出的 `.pck`：

```bash
# 服务器上
mkdir -p /opt/cozyzone && cd /opt/cozyzone
wget https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_linux.x86_64.zip
python3 -c "import zipfile,glob,os,shutil;z=zipfile.ZipFile('Godot_v4.7.2-stable_linux.x86_64.zip');z.extractall('_x');b=glob.glob('_x/*linux.x86_64')[0];os.replace(b,'godot');shutil.rmtree('_x')"
chmod +x godot

# 本地导出（Windows）：Godot --headless --path . \
#   --export-pack "Linux Dedicated Server" build/server/cozyzone_server.pck
# 再上传 cozyzone_server.pck 到 /opt/cozyzone/
```

上传与重启（**注意**：默认的 `id_ed25519` 会被服务器拒绝，部署走 `id_yun_deploy`，
漏掉 `-i` 只会卡在 `Permission denied (publickey,password)`）：

```bash
scp -i ~/.ssh/id_yun_deploy build/server/cozyzone_server.pck root@8.139.5.28:/opt/cozyzone/
ssh -i ~/.ssh/id_yun_deploy root@8.139.5.28 \
  'systemctl restart cozyzone-server; sleep 3; journalctl -u cozyzone-server -n 4 --no-pager'
# 期望末行出现 "listening on UDP 7777"；mc.service 不得被连带重启
```

启动（注意 `--` 之后才是游戏参数）：

```bash
/opt/cozyzone/godot --headless --rendering-driver dummy \
  --main-pack /opt/cozyzone/cozyzone_server.pck \
  -- --dedicated-server --port=7777 --max-players=16 --save-dir=/var/lib/cozyzone
```

> `dedicated_server=true` 预设会剥离贴图/音频，PCK 约 17 MB，冷启动 < 1 秒。
> 若本机已装 Linux 导出模板，也可直接导出单文件 `cozyzone_server.x86_64`
> （此时 systemd 里把 `ExecStart` 换成该文件、去掉 `--main-pack` 即可）。

## 3. systemd 守护

```bash
sudo useradd --system --home /opt/cozyzone --shell /usr/sbin/nologin cozyzone
sudo mkdir -p /var/lib/cozyzone && sudo chown -R cozyzone:cozyzone /opt/cozyzone /var/lib/cozyzone
sudo cp deploy/cozyzone-server.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now cozyzone-server
systemctl status cozyzone-server
journalctl -u cozyzone-server -f
```

服务端行为：

- 无人在线时**暂停游戏时钟**，农田不会在空服期间枯死。
- 有玩家在线时每 **30 秒**自动刷盘一次（`world.json` + 全部在线玩家档案）；
  最后一人离开时立即再刷一次；空服期间世界状态不可能变化，因此不再周期性写盘。
- ⚠️ `SIGTERM`（`systemctl stop/restart`）在 headless 下**不会**触发保存钩子，
  进程被直接结束；因此重启最多丢 30 秒的进度，别再改大这个间隔。
  要彻底无损失，得先在退出前手动停服（当前无此入口）。
- 内存超过 `MemoryMax=320M`（`MemoryHigh=256M` 时开始施压）会被内核回收并由 `Restart=always` 拉起。

## 4. 存档与备份

```
/var/lib/cozyzone/
├── world.json                 # 共享世界：日历/天气/农田/设备/采集冷却/收集包
└── players/
    ├── <player_uid>.json      # 各自钱包、背包、技能、好感、坐标
    └── ...
```

所有写入都是「先写 `.tmp` 再原子替换」，断电不会产生半截 JSON。

每日备份（保留 14 天）：

```bash
sudo crontab -e -u cozyzone
30 4 * * * tar -czf /var/backups/cozyzone-$(date +\%F).tar.gz -C /var/lib cozyzone && find /var/backups -name 'cozyzone-*.tar.gz' -mtime +14 -delete
```

恢复：`systemctl stop cozyzone-server && tar -xzf <备份>.tar.gz -C /var/lib && systemctl start cozyzone-server`

## 5. 客户端连接

标题画面 → 「联机共游」→ 填写服务器 IP 与端口 7777、房间口令 → 连接并进入世界。
客户端首次连接会在 `user://player_identity.json` 生成持久身份，重连自动恢复原角色。
同一身份重复登录会把旧连接优雅踢下线（顶号保护），旧连接进度先落盘。

显示名规则：

- 服务端保证显示名在**整个存档目录内唯一**（含离线档案，防止冒充离线好友）。
  重名不拒绝登录，第二个及以后自动变成 `小明#2`、`小明#3`……；
  重名时客户端会弹提示（`名字已被占用，已改为 X`）。
- 名字上限 16 字符，`#` 被禁用（它是后缀分隔符）。
- 身份文件里缓存了服务端最后接受的名字与外观，**重连不会改名**；
  只有在大厅里真的改过姓名框/性别/画风/发型，才会把新值推给服务端。
- 删除 `user://player_identity.json` 等于换新身份：会得到全新角色（旧存档按 uid 保留）。

### 服务端信任边界（重要）

这套联机是"单机世界 + 同步"的结构，**很多规则在客户端计算**。服务端能挡的和不能挡的：

已经挡住的（改了客户端也刷不出来）：

- 奖励类 RPC 不再采信客户端的物品/数量：采集 ≤5、矿石/史莱姆 ≤3、宝箱物品 ≤5 / 金币 ≤300，
  且**每类各自**每人每 10 秒最多 12 次发放（超限丢弃并写日志 `Reward rate limit hit`）。
- 采花单独给 30 次/10 秒（花丛密集，12 次会误伤正常玩法），每次固定 1 朵野花。
- **采集冷却夹在 5–120 秒**：冷却会广播给所有人并写进 `world.json`，否则一个客户端
  传 `1e9` 就能把某个节点永久锁死（H10 回归）。
- `sync_personal_snapshot` 只能小幅推进：单次金币 +300、每件物品 +8、好感 +5、
  每项技能 XP +500、每 NPC 友情 +5、**每快照最多解锁 1 件新工具**；
  任务列表最多保留 10 条（超出裁剪、单条 reward ≤500），剧情标记最多 400 个，
  送礼/照料记录各最多 64 个键；
  `active_tool` 必须是已拥有的工具。超出部分按服务器数值裁剪并回推给客户端。
- 体力/生命也是客户端上报：消耗随时接受，单次快照最多**回填 +120 体力 / +50 生命**
  （最大份料理回复 90，正常吃饭不会被裁）。
- 滑雪最佳成绩（`best_ski_time`）是**世界共享记录**：快照里只接受 5–3600 秒，且只允许
  变得更小（更好）；否则客户端可以把自己的成绩写成 0.01 秒。
- 快照里的背包按**游戏自带的物品表重建**：客户端塞进来的未知物品键会被丢弃
  （否则可以靠伪造键把档案撑大），金币/体力/好感等数字字段先校验类型再取值。
- **农田的 plot_id 也必须是场景里真实存在的田块**（`resources/valid_nodes.json` 里对应场景条目的 `plots` 列表），
  否则客户端能在虚构 id 上"种田"（非 market 前缀一律被当成温室，任何季节都能长）。
- **采集/开箱/采花的 id 必须是场景里真实存在的节点**（服务端按 `resources/valid_nodes.json`
  校验发送者当前场景的节点表；矿层岩石必须匹配当前层号与索引范围）。
- **矿洞岩石必须匹配当前层与编号**（`mine_<层>_rock_<0..63>`），产物只能是
  `rock / iron_ore / gold_ore / crystal_gem`；梯子什么时候出现由服务端按自家计数决定
  （至少清理 4 块，最后两块必出），客户端上报的 `remaining_rocks` 不再参与判定。
- **梯子与设备的坐标都被钳制**：设备的世界坐标夹在 `±100000`，梯子则被钳进矿洞内圈（并避开出生点与出口）；
  否则一台设备可以被摆到 1e30，所有同场景玩家都要去加载它。
- **物品必须与节点匹配**：校验用的是**节点 id 在表里的真实类型**（不是客户端自称的类型），
  所以把树标成"矿"也掉不出宝石；同一张表还记录了每种类型（树/岩/藤/矿/钓点/挖掘）
  可能产出的物品，所以"从树上采集一颗宝石"会被直接拒绝；运行时随机的产出
  （星鱼/贝壳/浆果/岩石）在白名单里额外放行。
  伪造 `node_id` 直接拒绝（日志 `Unknown gather id`），不再只是"有上限"。
  ⚠️ 改过世界场景里的采集/花朵节点后必须重跑 `python tools/generate_valid_nodes.py`，
  `verify_game` 会检查"场景节点数 = 表项数"，并逐个断言每个 `node_id` 都在表里
  （依赖脚本默认 `kind = "forage"` 的节点也会被收录；设施与宝箱不进采集白名单）。
- 世界集合容量上限：采过的花 4000、开过的宝箱 4000、摆放设备 400、农田记录 400、每层岩石/史莱姆记录各 2000；
  到上限时给玩家明确提示而不是静默丢弃。
- 矿洞：楼层号夹在 1..9999，服务端最多同时跟踪 64 层（超出淘汰最旧一层）。
- 名字、身份、满员（含 4 个传输层预留槽位，满员时明确回「服务器已满（x/y）」）、顶号、损坏存档隔离见上文。

**挡不住的**（属于设计取舍，不是"没修"）：

- **贴墙穿行**：位移速率已校验（超过 `260 px/s` 的组合位移会被回退），但服务端
  没有地形/碰撞数据，所以仍能在**合法步长内**贴着墙挪过去。跨层已被"每次只能 +1 层"限制。
- **单次上限内的虚报**：技能每快照最多 +500 XP、每快照最多解锁 1 件工具、任务/剧情标记
  可小幅伪造。要让这些完全可信，必须把结算搬到服务端（新增 RPC）。
- **技能增量只增不减**：奖励包回传的是服务器记录里的旧值，客户端取 `max(本地, 服务器)`，
  所以正常游玩不会出现经验条倒退；只有反作弊裁剪（`skills_strict`）会把虚报值压回去。
- **本机单机存档**：可以随意编辑，只影响自己的单机进度。

结论：**这套服适合和朋友一起玩，不适合陌生人或带竞争/交易的环境**。若要防作弊到底，
需要把上述判定搬到服务端（服务端维护节点/可达性/技能表），那是协议级改造。

## 6. 资源实测目标

| 指标 | 目标 |
|---|---|
| 服务端 RSS | < 200 MB（实测 150–170 MB；16 人压力下不增长） |
| 服务端 CPU | 单核 < 10%（16 人同图走动 + 农作） |
| 冷启动 | < 1 秒（无贴图加载） |
