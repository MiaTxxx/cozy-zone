# 参与 Cozy Zone 开发

[运行客户端](#运行客户端) · [自建服务器](#自建服务器) · [回归测试](#回归测试) · [提交改动](#提交改动) · [返回游戏首页](README.md)

## 运行客户端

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

## 自建服务器

先按[运行客户端](#运行客户端)中的步骤克隆仓库，再从仓库根目录运行下列命令。两种服务端任选其一。切换服务端时，请分别指定存档目录。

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

## 回归测试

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
> [多客户端测试](tools/verify_multiplayer.gd) 会启动本机 Godot 服务端和多个客户端。请预留 UDP `17777`，避免同时启动两轮测试。脚本会检查私人农场浇水、公共地图采集、睡眠投票、出货结算与重启后的存档。遇到洒水器或出货金额断言失败时，先对照[庭院布局](scenes/world/cottage_yard.tscn)和 [ITEM_SELL_PRICES](scripts/autoload/game_state.gd) 检查测试数据。

### 官网测试

在 Windows 上安装 Node.js、npm 和 Microsoft Edge 后，从仓库根目录运行以下 PowerShell 命令。测试使用本地网页，依赖安装在 Git 忽略的目录里。

```powershell
npm.cmd install --prefix .godot/site-review --no-save playwright-core
$env:NODE_PATH = (Resolve-Path .godot/site-review/node_modules).Path
$env:BROWSER_CHANNEL = "msedge"
node tools/verify_website.cjs
```

## 更新数据与打包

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

## 提交改动

- 用制表符缩进 GDScript，文件和函数用 `snake_case`，类名用 `PascalCase`。改过的 Go 文件请运行 `gofmt`。
- 修复问题时补一个能复现它的测试。Godot 检查用 `verify_*.gd`，场景试玩用 `playtest_*.gd`，Go 测试放在 `*_test.go`。更多约定见 [AGENTS.md](AGENTS.md)。
- 每次提交聚焦一项改动，例如 `fix(server): preserve farm permissions`。PR 中说明玩家能看到的变化，列出测试结果，关联相关 Issue。界面改动请附截图。
- 修改 README 时，在窄屏和深色模式下检查排版。横幅和演示保存在 [.github/readme/](.github/readme/)，发布新版本时同步核对[中文首页](README.md)和[英文首页](README.en.md)的下载链接、版本摘要和安装提示。发行版、下载次数、最近提交和星标由 Shields.io 读取 GitHub 数据。
