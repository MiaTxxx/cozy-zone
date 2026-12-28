<p align="center"><a href="README.md">简体中文</a> · <strong>English</strong></p>

<p align="center">
  <a href="https://miatxxx.github.io/cozy-zone/"><picture><source media="(prefers-reduced-motion: reduce)" srcset=".github/readme/cover.jpg"><img width="100%" src=".github/readme/seasons.webp" alt="Cozy Zone · 温柔田园"></picture></a>
</p>

<p align="center">
  <strong>Find your way back to Breeze Valley</strong><br>
  <sub>Windows x64 · Solo or multiplayer · Godot 4.7.2 · Game text in Simplified Chinese</sub>
</p>

<p align="center">
  <a href="https://github.com/MiaTxxx/cozy-zone/releases/latest"><img src="https://img.shields.io/github/v/release/MiaTxxx/cozy-zone?style=flat&amp;color=337654" alt="Release"></a>
  <a href="https://github.com/MiaTxxx/cozy-zone/releases"><img src="https://img.shields.io/github/downloads/MiaTxxx/cozy-zone/total?style=flat&amp;color=86522a" alt="Downloads"></a>
  <a href="https://github.com/MiaTxxx/cozy-zone/commits/main/"><img src="https://img.shields.io/github/last-commit/MiaTxxx/cozy-zone?style=flat&amp;color=445877" alt="Last commit"></a>
  <a href="https://github.com/MiaTxxx/cozy-zone/stargazers"><img src="https://img.shields.io/github/stars/MiaTxxx/cozy-zone?style=flat&amp;color=995928" alt="Stars"></a>
</p>

<p align="center">
  <a href="#download-and-save-files"><strong>Download</strong></a> · <a href="https://miatxxx.github.io/cozy-zone/trailer.mp4?v=2">Watch the trailer</a> · <a href="https://miatxxx.github.io/cozy-zone/">Visit the website</a>
</p>

**Cozy Zone** is a pixel art farming RPG. Your grandfather left you a cottage, a few garden beds and a half-finished journal. Take the morning train home, meet your neighbors and bring the old community hall back to life.

## A day in the valley

<table>
  <tr>
    <td width="50%" valign="top"><a href="https://miatxxx.github.io/cozy-zone/#life"><picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/clips/harvest.webp"><img width="100%" src=".github/readme/valley.webp" alt="Farming"></picture></a><br><strong>Farming</strong><br>Sow, water and harvest your first crop.</td>
    <td width="50%" valign="top"><a href="docs/screenshots/world_mirror_lake.webp"><img src="docs/screenshots/world_mirror_lake.webp" width="100%" alt="Fishing"></a><br><strong>Fishing</strong><br>Look for ripples after your rod arrives.</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="docs/screenshots/world_mine.webp"><img src="docs/screenshots/world_mine.webp" width="100%" alt="Mining"></a><br><strong>Mining</strong><br>Bring a pick and sword for ore and bosses.</td>
    <td width="50%" valign="top"><a href=".github/readme/market.webp"><picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/screenshots/mp_windmill_stalls.webp"><img width="100%" src=".github/readme/market.webp" alt="Multiplayer"></picture></a><br><strong>Multiplayer</strong><br>Meet at the market and plan a fishing trip.</td>
  </tr>
  <tr>
    <td width="50%" valign="top"><a href="docs/screenshots/mp_windmill_stalls.webp"><img src="docs/screenshots/mp_windmill_stalls.webp" width="100%" alt="Trading"></a><br><strong>Trading</strong><br>Your stall can sell goods while you’re away.</td>
    <td width="50%" valign="top"><a href="docs/screenshots/world_tiny_ski.webp"><img src="docs/screenshots/world_tiny_ski.webp" width="100%" alt="Exploration"></a><br><strong>Exploration</strong><br>Explore 11 maps and race down the ski slope.</td>
  </tr>
</table>

<sub>The farm clip speeds up crop growth and features a simulated guest. The market clip shows two game clients on a local dedicated server with scripted movement and chat. <a href="https://miatxxx.github.io/cozy-zone/#life">Watch with sound ↗</a></sub>

## Download and save files

**[v0.7.1 · Four Seasons Hotfix](https://github.com/MiaTxxx/cozy-zone/releases/tag/v0.7.1)** includes the release notes and SHA-256 checksums. Neither package requires Godot.

- **[Portable ZIP](https://github.com/MiaTxxx/cozy-zone/releases/download/v0.7.1/CozyZone_Portable_v0.7.1_win64.zip)** (204.2 MiB) — Extract all files to a fresh folder and launch `CozyZone.exe`.
- **[Windows installer](https://github.com/MiaTxxx/cozy-zone/releases/download/v0.7.1/CozyZone_Setup_v0.7.1.exe)** (191.9 MiB) — Keeps existing saves and multiplayer identity by default; uninstalling does not wipe the save directory.

> [!TIP]
> **Automatic save backup:** Loading an older save automatically creates a `.pre_v7.bak` backup and protects existing free-tilled crops. Still back up `%APPDATA%\Godot\app_userdata\Cozy Zone` (including `player_identity.json`) before upgrading or moving PCs.

## Play together

Everyone gets a separate farm. Give a friend permission to visit, water, plant or harvest. You can split the harvest or use a [shared chest](docs/screenshots/mp_shared_chest.webp). A 30% share gives your friend three out of ten pumpkins even if you pick them in small batches.

<details>
<summary><strong>Join the public server and visit a friend</strong></summary>

1. Choose **联机共游** on the title screen. Use `8.139.5.28`, port `7778`, with a blank password. Select **连接并进入世界**. The server saves your progress separately from solo play.
2. Under **好友 → 添加好友 / 名片**, enter a friend code or nickname. Once your friend accepts, choose **拜访农场** from the [friends list](docs/screenshots/mp_social_hub.webp).
3. In [farm permissions](docs/screenshots/mp_farm_perms.webp), enable **主人离线可进入** to let a friend visit while you are offline.
4. Trade [face to face](docs/screenshots/mp_face_trade.webp) or leave goods at a market stall. Collect proceeds from **待领箱** when you return.

When everyone leaves, the calendar advances by one game day per real hour for up to three days. It stops at festivals.

[Public server status](https://miatxxx.github.io/cozy-zone/multiplayer.html) · [Host your own server](CONTRIBUTING.md#自建服务器)

</details>

## Four seasons in Breeze Valley

<p align="center">
  <a href="docs/art/spring.webp"><img width="49%" src="docs/art/spring.webp" alt="Spring at the cottage"></a>
  <a href="docs/art/summer.webp"><img width="49%" src="docs/art/summer.webp" alt="Summer on the lake"></a><br>
  <a href="docs/art/autumn.webp"><img width="49%" src="docs/art/autumn.webp" alt="Autumn at the windmill"></a>
  <a href="docs/art/winter.webp"><img width="49%" src="docs/art/winter.webp" alt="Winter at the station"></a>
  <br>
  <sub>Seasonal website illustrations · <a href="https://miatxxx.github.io/cozy-zone/">Listen to the four soundtracks</a> · <a href="https://miatxxx.github.io/cozy-zone/explore.html#gallery">Game screenshots</a></sub>
</p>

Each season lasts 28 days. Plan around 20 crops, catch the summer lantern festival at the lake and save a few favorite gifts for your neighbors.

<p align="center">
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=station_master"><img width="13%" src="docs/portraits/station_master_portrait.png" alt="周伯"></a>
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=companion"><img width="13%" src="docs/portraits/girl_portrait.png" alt="苏晴"></a>
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=florist"><img width="13%" src="docs/portraits/florist_portrait.png" alt="杏儿"></a>
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=blacksmith"><img width="13%" src="docs/portraits/blacksmith_portrait.png" alt="阿锻"></a>
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=goblin"><img width="13%" src="docs/portraits/goblin_portrait.png" alt="咕噜"></a>
  <a href="https://miatxxx.github.io/cozy-zone/villagers.html?who=yeti"><img width="13%" src="docs/portraits/ski_yeti_portrait.png" alt="白团"></a>
  <br>
  <sub>Select a portrait to read a story in Chinese · <a href="https://miatxxx.github.io/cozy-zone/villagers.html">Meet all 14 neighbors</a></sub>
</p>

## Your first spring

Choose **新的故事** in an empty slot. Walk east from the station through the valley to your cottage. Press `E` by the red mailbox and select **收取随信附赠** for 50 coins and five bags of parsnip seeds.

<details>
<summary><strong>Plant your first crop and unlock the greenhouse</strong></summary>

Face an empty bed. Press `Q` to pick a seed, then `1` and `F` to sow it. Switch to the watering can with `2` and press `F`. Refill at the market well. Sleep to start the next day. Use the basket (`3`) when the crop ripens and place produce in the shipping bin for overnight payment.

Check your mail for a fishing rod on day 2, a recipe on day 3, a wooden sword on day 4 and a key on day 5. Keep one carrot, cabbage, cauliflower and parsnip for the community center’s spring bundle to unlock the greenhouse.

</details>

<details>
<summary><strong>Keyboard and controller</strong></summary>

- Move with `WASD` or the arrow keys and hold `Shift` to sprint. Interact with `E` or Space.
- Choose a tool with `1`–`8`, then press `F` or left-click. Use `G` to give a gift or `X` to eat.
- Open your bag with `B`, crafting with `C`, quests with `J` and the map with `M`. Toggle the minimap with `Tab`.
- Press `Enter` for chat and `Esc` for the pause menu. Select **保存进度** to save a solo game.
- On a controller, use the left stick to move, A to interact, X to use a tool, shoulder buttons to switch tools and Y to eat.

</details>

## Development and community

[v0.4.1](https://miatxxx.github.io/cozy-zone/updates.html) introduced dedicated servers, friend codes and shared storage. v0.5.0 added six opening illustrations and 36 letters. v0.7.0 completed the four-season main storyline driven by real farm and village routines, weekly communal meals, standing orders, pixel-art public facilities, five seasonal CG cutscenes, the year-end group photo, and server protocol parity. v0.7.1 fixes public facility interaction layers, online day-rollover sync keys, dialogue-layer story gates, cutscene skip/pause handling, and multiplayer crafting/cooking counters and tool-upgrade validation. More co-op activities and farm decoration are [open for feedback](https://miatxxx.github.io/cozy-zone/community.html) with no scheduled dates.

- [Report an issue](https://github.com/MiaTxxx/cozy-zone/issues/new) with your version, OS, mode, steps and actual result. Keep saves, identity files and passwords private.
- [Build, host and test](CONTRIBUTING.md) using Godot 4.7.2 and Go 1.24+. The detailed guide is in Chinese.

Thanks to [Godot](https://godotengine.org/), [Gorilla WebSocket](https://github.com/gorilla/websocket) and [LXGW WenKai](https://github.com/lxgw/LxgwWenKai). No repository-wide license is specified. Contact the maintainer before reusing code, art or music.
