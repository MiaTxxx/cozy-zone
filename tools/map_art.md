# Cozy Zone 地图美术与生图提示词

11 张地图已全部扩建至原面积约 **7 倍**（宽×高约 `2.62×–2.67×`，保留原版核心区域并向外拓展）。原版 11 张底图备份于 `tools/_orig_maps/`（含 `.gdignore`），扩建后的底图保存在 `assets/maps/`，游戏运行时无需联网。

## 扩建后地图尺寸一览

| 场景 | 原尺寸（格） | 新尺寸（格） | 面积倍数 | 核心偏移 `(ox, oy)` | 底图分辨率（px） | 底图制作方式 |
|---|---|---|---|---|---|---|
| `station_path` | 36×22 | **96×58** | 7.0× | `(30, 18)` | `3072×1856` | 2×2 ImageGen 分块无缝拼接 |
| `stream_valley` | 40×24 | **106×64** | 7.1× | `(33, 20)` | `3392×2048` | 2×2 ImageGen 分块无缝拼接（南桥补丁修缝） |
| `cottage_yard` | 56×30 | **148×80** | 7.0× | `(46, 25)` | `3848×2080` | 原图中心保留 + PIL 拼贴合成 |
| `whispering_woods` | 38×24 | **100×64** | 7.0× | `(31, 20)` | `3200×2048` | 原图中心保留 + PIL 拼贴合成 |
| `starlight_hill` | 38×22 | **100×58** | 6.9× | `(31, 18)` | `3200×1856` | 原图中心保留 + PIL 拼贴合成 |
| `mirror_lake` | 40×24 | **106×64** | 7.1× | `(33, 20)` | `3392×2048` | 原图中心保留 + PIL 拼贴合成 |
| `windmill_market` | 40×24 | **106×64** | 7.1× | `(33, 20)` | `3392×2048` | 原图中心保留 + PIL 拼贴合成 |
| `tiny_city` | 38×22 | **100×58** | 6.9× | `(31, 18)` | `3200×1856` | 原图中心保留 + PIL 拼贴合成 |
| `tiny_ski` | 38×26 | **100×68** | 6.9× | `(31, 21)` | `3200×2176` | 原图元素提取 + PIL 拼贴合成 |
| `cottage_interior` | 18×13 | **48×34** | 7.0× | `(15, 11)` | `2304×1632` | 原图木板/窗墙提取 + PIL 拼贴合成 |
| `mine` | 26×18 | **68×48** | 7.0× | `(21, 15)` | `2720×1920` | 原图岩壁/砂岩地面提取 + PIL 拼贴合成 |

## 扩建与重绘工具

- `tools/expand_map_art.py slice [scene_id ...]`：将 `tools/_preview/maps/layout/*.png` 切片为带 20% 重叠的分块蓝图（`tools/_map_panels/<id>/blueprints/`），供后续若需要用 ImageGen 逐块重绘。
- `tools/expand_map_art.py stitch [scene_id ...]`：将分块生成的图（`tools/_map_panels/<id>/generated/`）用余弦羽化与原图中心融合拼接到 `assets/maps/<id>.png`。
- `tools/synth_expanded_maps.py [scene_id ...]`：无需生图配额，直接从 `tools/_orig_maps/` 的原版 ImageGen 像素画中提取草地、道路、木栈道、麦田、湖水、石台、商铺、雪道与岩壁并无缝拼贴合成。

## 预览与重绘

在项目根目录用 Godot 4.7.2 执行以下命令。第一条导出带实体的全景，第二条导出仅含瓦片的布局参考。两者均需要图形渲染器。

```sh
godot --path . --minimized --audio-driver Dummy --script res://tools/preview_world_maps.gd
godot --path . --minimized --audio-driver Dummy --script res://tools/preview_world_maps.gd -- --layout
```

全景保存在 `tools/_preview/maps/`，布局图保存在其 `layout/` 子目录。每格在预览里占 32 像素，在世界坐标中占 16 像素。预览使用春季晴天和临时游戏状态。矿洞的参考底图使用空旷地面和一圈边墙，预览的瓦片纹理由当前矿层种子决定。

场景中的 `TerrainArt` 覆盖整个地图。隐藏的 `GroundLayer` 和 `DecorLayer` 保留原始格子，为水域碰撞、脚步声及夜灯提供坐标。建筑、角色、采集物和农田仍由场景管理。庭院底图已经画了信箱，原位的 `YardMailbox` 负责检测和交互。矿洞各层共用一张底图，矿石、怪物和梯子按原规则生成。

修改道路、桥梁、地块或地图尺寸后，需要同步重绘底图。先更新 `tools/build_world_scenes.gd` 并重建场景，再导出布局参考。使用同名 PNG 作为输入图 1，保持画幅和通行位置。替换底图后在 Godot 里核对传送点、桥面、岸线、农田和路灯。运行 `tools/verify_game.gd` 可检查地图尺寸、路径、碰撞和季节绑定。

## 底图提示词

每张图使用「通用段」和该场景的专用段。前七张户外地图在两段之间还加入「草地段」。以下保留实际使用的英文提示词。

### 通用段

> Use case: style-transfer. Asset type: final playable full-bleed orthographic ground layer for Cozy Zone, a lush and peaceful 2D pixel-art farming RPG.
>
> Image 1 is the EXACT spatial blueprint to repaint. Match aspect ratio and keep all paths, junctions, clearings, exits, fixed decorations and landmarks at their EXACT normalized coordinates, scale and footprints. View straight down with a slight front view of upright details, static camera. Do not zoom, recenter, add perspective, crop, add a border or change the shape of the level. Paint right up to every edge.
>
> Art direction: premium hand-placed 16-bit pixel art, crisp visible square pixel clusters (roughly 2–3px per art pixel), controlled hue-shifted palette, charming intricate vignettes near the verges, lots of calm low-contrast walkable space between them. Soft sunny morning illumination from upper left. No blurry strokes, vector outlines, noisy stipple, gridded repetition or realism. No text, lettering, UI, logo, characters or animals. This is the empty playable ground before dynamic sprites.

### 草地段

> Fresh leaf-green meadow, varying patches of light pear and deeper clover and jade shade. Small asymmetrical drifts of white daisies, peach and butter-yellow wildflowers, fine blades of grass, occasional leafy low plants & tiny pebbles concentrated around margins. Dappled shadows of offscreen foliage at outer corners only. Warm honey sandy paths with irregular grassy edges and occasional inset irregular limestone pavers, no hard straight tiled seams. Leave wide quiet open lawn for game objects. Do not invent houses, tall trees, obstacles, crops, props or side trails.

### [橡树小屋庭院 · cottage_yard.png](../assets/maps/cottage_yard.png)

> Repaint this sunny homestead meadow in its exact wide 28:15 composition. At y 40% a thin dirt path runs horizontally from edge to edge, north path x 44.6%, south path x 39.3%, a short apron with two flagstone steps at (37%,29%). Keep low rustic split-rail fences at original locations and gaps, same little red mailbox, pots, and 2 vintage lamp posts (18.7%,33% and 52.7%,47%). Keep fenced areas very clear and grassy, the little lower right animal pen and large upper meadow will have animals, plots and house sprites overlaid. Pastoral accents of pink clover and golden grass, a few tiny leaves scattered in the breeze. Do NOT draw the cottage itself, farm plots, trees, animals or furniture.

### [溪流花谷 · stream_valley.png](../assets/maps/stream_valley.png)

> A bright wildflower valley stream, EXACT 5:3 image. Keep the narrow, sparkling turquoise river RUNNING STRAIGHT VERTICALLY x=43.5% to 54% of image, top to bottom. Worn mossy rock lips, thin layered banks, a few reeds, tiny ripples and bright glints. Honey wooden plank bridge at EXACT center (48.75%,50%), extends only x=42.5% to 55%, walkable deck y=46–54%, low railings. Left-right sandy path y 50% continues off both edges, branch from x=40% south along LEFT bank to bottom edge. Keep all path widths. Graceful scattered drifts of pink and lavender flower patches on east meadow.

### [林间小站 · station_path.png](../assets/maps/station_path.png)

> A rural woodland station approach in spring, exact 36:22 image. Keep raised rectangular stone platform in upper left (x 5.6–36%, y 9–32%), wide worn sandstone steps where it meets the road, small timber luggage crate, flowerpots and ornate brass lantern street lamps exactly where shown. Platform is empty except for those decorations. Horizontal dirt path at y 54.5% continues all the way off left and right, north path at x 58.3% continues through top border. A few pink petals drifting over grass. Tiny trimmed flowering hedges along outer edges where indicated. Do NOT add station building, trains, fences or railway. Open grass for overlay sprites.

### [镜湖浅滩 · mirror_lake.png](../assets/maps/mirror_lake.png)

> Crystal clear turquoise mountain lake, 5:3 image. Keep EXACT rounded rectangular lake footprint from x 23.4% to 74.2%, y=39% to 90%. Natural narrow eroded banks of mossy stones, a few reeds and lily pads along corners. Deep teal central pool, aqua shallows, tiny glints and pixel ripple lines. Keep one wooden pier x=22.5–47.5%, y=58–67%, extending from west bank HALFWAY into the lake. Continue EXACTLY with a single walkable horizontal line of 11 flat gray stepping stones reaching the east shore at y=64.6%, evenly spaced. Keep the inverted U shaped road on three sides as shown and north exit at x=40%. NO boat, building, fencing on land, fishing gear or island.

### [风车集市 · windmill_market.png](../assets/maps/windmill_market.png)

> Windmill market square in the countryside, exact 5:3. Preserve rectangular plaza x 32.5–70%, y 33.3–70.8%, refined warm pale cobblestones with a subtle inset windmill-rose mosaic at its center, stone trim and a couple steps to grass. Keep small brass light posts at two upper corners of square, two crates, four pots along bottom. A narrow strip of golden wheat and short wood fence at lower right exactly where shown. Preserve east-west dirt road y=50%, northbound trail x=37.5%. Keep square and other areas empty for game sprites. No windmill, buildings, stalls or carts.

### [微风松林 · whispering_woods.png](../assets/maps/whispering_woods.png)

> Microclimate: a shady emerald woodland clearing, exact 38:24, deeper and cooler greens than the farmland. Keep exactly the existing layout. Narrow rustic wooden boardwalk of honey chestnut planks connects through top at x50%, turns west, down and back east to meet the empty small central mossy flagstone pad and leads to exits at right y50% and bottom x52.6%. Keep the little L shaped branch and plank-to-dirt transitions. No rails. Replace tiny bush dots near outer edges with small organic clusters of ferns and low woodland shrubs. Moss, fallen maple leaves, pine needles and soft mottled leafy shade, fine detail near outer edges. Absolutely no trees or tall items to block the gameplay, no structures.

### [星光山丘 · starlight_hill.png](../assets/maps/starlight_hill.png)

> A breezy stargazing hilltop in DAYLIGHT, exact 38:22 ratio. Hints of blue and lavender cornflowers, tiny white star-shaped flowers, windswept meadow. Keep raised stone terrace x=34–68.4%, y=18–50%, lightly weathered pale silvery grey flagstones, a subtle inlaid eight-pointed brass compass star and little constellation patterns in the paving, two slim antique bronze lanterns and two planters at their exact original locations. No buildings or trees. West path y=54.5% leads below terrace, then bends down to exit at x=51%. Separate east terrace path turns north to exit at x84.2%. Do not connect those two roads or move them.

### [晴空微缩小镇 · tiny_city.png](../assets/maps/tiny_city.png)

> Sunny little country town, exact 38:22 aspect. Rebuild the four little shops across top as handsome, detailed cafe, bookshop, post office and bakery with orange brick and cream plaster, terracotta and slate-blue gable roofs, tiny dormer windows, striped fabric awnings, hanging flowerpots, chimney pots and small lit windows. Preserve four separate rectangular footprints, front doors at EXACT x=17%,38%,62%,83% y=31.8%. Pavement around buildings is continuous light warm stone with occasional patterned cobbles. Ignore the scattered dark blue checker artifacts and replace them with uninterrupted pale stone paving. One medium blue-grey asphalt road runs off both edges at y=45.5–59%; stripe down middle, two zebra crossings at x=27.6% and 72.4%. Narrow vertical street x=47.4–52.6% as shown. Preserve streetlamps, four small trees and four flower boxes below avenue, bus stop markers. Keep large pedestrian promenade walkable with decorated paving and small clipped garden beds at extreme edges. No text, cars, benches, signs with words, icons, lettering, characters, or new buildings.

### [云顶滑雪场 · tiny_ski.png](../assets/maps/tiny_ski.png)

> Alpine ski resort on a bright winter morning. Exact 38:26. Pure cool white snow with powdery pale blue and lavender shadow patches and delicate wind-carved snowbanks, occasional glitter. Central vertical race track MUST stay completely empty, centered and straight at x=39.5–60.5%, y=11–92% with a tiny jump at y=55%, pale icy blue corduroy textured snow and a few fine curving ski tracks. Keep red and blue safety nets at x=38% and 62% respectively and little snow-laden pines beyond them as shown. A single perfectly vertical thin black ski lift cable between metal support poles at x=17%, y=12% to 84%, NO cable car. Tiny clusters of snow-topped pines at extreme corners. Large open areas left and right, soft snow drifts. Easy open access from left edge at y71% and bottom at x83%. No buildings, skis, snowman, people, animals or signs.

### [橡树小屋室内 · cottage_interior.png](../assets/maps/cottage_interior.png)

> Exact 18:13 composition. EMPTY wooden cottage room, strictly top-down orthographic RPG interior floor, wall and windows ONLY. Large expanse of warm honey oak floorboards laid horizontally in staggered lengths with tiny nailheads, delicate knots, occasional thin gaps. Warm chestnut wainscoting and cream plaster top wall occupies ONLY top 15% of image. Two sunlit blue-paned timber framed windows, little gingham curtains at x=28% and 72%, very subtle soft golden rays on floor below them. Narrow overhead cutaway walls made of dark oak beams on left and right (5.5% width) and bottom (7.7% height) edges with darker contact shadows. Important: EXACT two open thresholds shown in reference, one at BOTTOM CENTER (gap x=44.4–55.6%) and a second in RIGHT WALL (gap y=46–61.5%), floor running all the way to the image edge through both gaps. No doors closing these exits. No furniture, rugs, pots, plants, painting, objects, staircases, fireplace or items anywhere, game will add its own. No black margin.

### [松林矿洞 · mine.png](../assets/maps/mine.png)

> Exact 26:18 ratio. Entire rectangular interior floor of a cozy underground copper mine chamber. Transform narrow grey perimeter into rough continuous chipped layered rock walls in cool slate, smoky purple, warm umber tones, bronze mineral seams, tiny glints of turquoise crystals embedded within walls. A few old timber supports nestled WITHIN edges. Keep perimeter thickness strictly one tile wide = 4% on left and right and 5.5% on top and bottom. Interior floor at least 90% open entirely FLAT, luminous warm ochre sandstone and dusky rose patches, tiny gravel, softly lit, softly cracked stone plates, a few scraped patches of earth. Leave all floor area clear and uncluttered, no mineable objects, rocks on floor, ladders, torches, rails or furniture, these will be gameplay sprites. Small worn stone steps through bottom wall only at x=50%, width 8% to mark exit. Medium-bright, will be darkened in game. No black margins.

## [四季树木图集 · woodland_trees.png](../assets/sprites/props/woodland_trees.png)

生成时启用透明背景，依次参考 [高橡树](../assets/sprites/props/tall/tall_oak.png) 和 [高松树](../assets/sprites/props/tall/tall_pine.png)。上排为春夏秋共用的绿叶，下排为冬季覆雪。重新生成后要在 `scripts/entities/gatherable_node.gd` 校对 `WOODLAND_REGIONS` 和 `WINTER_ROW`，保证树根位于每帧底边正中。

> Use case: stylized-concept. Asset type: production sprite atlas for the woodland scenery of a cozy pixel-art RPG.
>
> Images 1 and 2 are style examples only, for pixel cluster size, detailed silhouette, soft green shading and the root treatment. Draw TEN beautiful original matching tree sprites in a very strict 5-column by 2-row evenly spaced grid on a TRANSPARENT background. Each sprite must be a fully isolated upright tree, entirely visible from treetop to roots with generous transparent space and NO overlap. Wide landscape sheet, about 2:1. Same height in each cell. RPG front-facing slightly top-down view, crisp hand-pixelled 16-bit style, rich green highlights against dark forest-green shadows, dark thin pixel outlines, charming tiny leaf clusters, dimensional gnarled chestnut trunks and visible flaring roots. Upper left lighting.
>
> Top row exactly FIVE lush spring trees in this order: 1. a compact leafy deciduous maple with an irregular round broad canopy. 2. a taller pear-shaped apple tree with a few tiny red apples. 3. a deep green spruce, several pointed tiers of branches. 4. a slim young cypress with leafy tips. 5. broad old forest oak with spreading roots and knotted trunk.
>
> Bottom row exactly FIVE winter versions directly under the same species in the same order. Bare intricate brown branches with puffy clumps of cool white snow for deciduous trees in columns 1, 2 and 5; dark evergreen boughs with soft caps of snow in columns 3 and 4. No snow falling. NO ground, no scenery, no shadow on the ground, no grass or turf at the base, no frames, borders, dividing lines, text or labels. Genuine alpha.
