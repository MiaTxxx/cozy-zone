# Cozy Zone 2核2G Linux 独立服部署指南

状态权威 headless 服只持有 `GameState` 世界数据 + 玩家档案，不加载任何地图、TileMap 或贴图，
因此常驻内存约 60–100 MB，单核 CPU < 5%。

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
- 每 **30 秒**自动刷盘一次（`world.json` + 全部在线玩家档案）。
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

## 6. 资源实测目标

| 指标 | 目标 |
|---|---|
| 服务端 RSS | < 150 MB（典型 60–100 MB） |
| 服务端 CPU | 单核 < 10%（16 人同图走动 + 农作） |
| 冷启动 | < 1 秒（无贴图加载） |
