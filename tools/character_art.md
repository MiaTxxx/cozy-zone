# Cozy Zone 人物美术与动作

人物使用内置 ImageGen 绘制。原始透明图集放在 `tools/character_art/`，不参与运行时导入。Godot 的 `tools/bake_character_sprites.gd` 使用不同朝向的头部、服装、肢体和道具制作逐帧动作。游戏直接读取已导出的 PNG。正常运行游戏无需生图或执行制作脚本。

## 预览

在项目根目录执行以下命令。预览用 Godot 4.7.2 图形渲染器生成，动态 PNG 打包脚本使用 Node 22.2 或更高版本。

```sh
godot --path . --minimized --audio-driver Dummy --script res://tools/preview_characters.gd
node tools/pack_character_preview.mjs
```

在浏览器打开 `tools/_preview/characters/index.html` 可逐帧查看人物和工具。预览页为方便观察会放慢动作，游戏实际出手速度受操作时长控制。人物手册为同一目录中的 `lineup.png`，支持 APNG 的查看器会自动播放。

## 重新导出

```sh
godot --path . --minimized --audio-driver Dummy --script res://tools/bake_character_sprites.gd -- --draft girl farmer
godot --path . --minimized --audio-driver Dummy --script res://tools/bake_character_sprites.gd
godot --headless --path . --import
godot --headless --path . --script res://tools/verify_game.gd
```

第一条只试制女主角和农场姑娘，输出到 `.godot/map_review/rig/`。第二条会重写正式的角色图集、工具和头像。原有素材生成脚本可能覆盖同名资源，重建全部美术时请最后导出人物。

- 经典造型的男生、女生各有六种发型。像素背带装沿用原有存档规则，男女共享六种发型。共 24 个可选组合、18 套独立人物图集。
- `*_full_sheet.png` 每格 48×64，前四行依次朝下、上、左、右待机，后四行是对应的八帧行走。`*_portrait.png` 是 128×128 对话头像。旧版四列图集保留相同的路径和规格。
- `*_actions.png` 每格 96×88，每种工具占三行，顺序为正面、背面、右侧，向左时镜像。经典外观的工具由 `scripts/utils/character_motion.gd` 按手部位置叠加，背带装的工具一起导出。修改握点、转角或工具顺序后重新导出全部人物。
- `*_poses.png` 包含坐下、睡眠、划桨和滑雪。村民的 `*_work.png` 包含工作或招手以及受击反应，路人使用 `*_stroll.png`。原有旧工作条保留供兼容性检查使用。
- 图集切分位置位于导出脚本的 `_bake`。换原图后需复查每格边界、衣领与下巴的交接、脚底以及手握工具的位置。

## 家具与坐姿

- 餐椅的侧面坐姿用固定的髋部、水平大腿和下垂的小腿呈现。坐下与站立时的角色缩放比例均为 0.4。坐姿图集每帧 96×88，臀部接触点为 (48, 63)，精灵偏移为 (0, -35)，接触点位于玩家原点上方 6.4 个世界单位。
- 小屋两把椅子分别面向右、左，软垫表面位于椅子原点上方约 7.5 个单位。长凳的前沿位于其原点。各自的交互脚本调整玩家落点，本地与联机角色共享相同的姿势及比例。坐下时保持腿部位置不动，只有头和肩膀随呼吸轻微起伏。
- 原始家具图集为 `tools/character_art/dining.png`。角色导出脚本也会写出 `assets/sprites/interior/dining_chair.png` 和 `tea_table.png`。正式场景的桌椅均按四个素材像素对应一个世界单位显示。编辑家具布局时，请同步修改 `tools/build_world_scenes.gd`。

## 实际生图提示词

### hero_heads.png

```text
Use case: stylized-concept. Production sprite atlas for Cozy Zone, an original 2D top-down pastoral RPG. Style: exquisite Japanese handheld pixel art with a storybook feel, warm walnut ink outlines, deliberate square pixel clusters and crisp readable silhouettes. Detailed but graphic shading in 4 or 5 values, bright highlights and colorful secondary light, softly sunlit from upper left, no noise, no blur. True transparent alpha background. Exact uniform sprite grid with generous fully transparent gutters separating every cell. No visible grid or shadow, no text, no labels, no floor or scenery. Keep each sprite completely inside its cell; never crop or touch another cell. Landscape 3:2 sprite sheet of EXACTLY 24 isolated HEAD sprites. EXACTLY 6 equal columns and 4 rows. Heads ONLY, terminate at chin, no neck, no shoulders, no body. Cute chibi young adult with rounded cheeks, tiny ears and nose, expressive big glossy warm coffee eyes with white glints, pink blush, small friendly mouth. Keep whole head including hair round and nearly square. Highly readable as a 32x32 sprite. Same face and size throughout, natural warm peach skin. Each COLUMN is one distinct haircut and hair color maintained in all rows.
ROW 1: all six face straight forward, eyes OPEN and smiling.
ROW 2: same six in perfect right-facing side PROFILE (nose on the RIGHT, ONE eye), eyes open.
ROW 3: same six facing AWAY, show BACK of head only, no faces or eyes.
ROW 4: same six again facing straight forward, eyes CLOSED in a happy blink, matching row one.
All columns identically spaced, margins on all sides, fully separate, no clipping. Male farmer hero. The six columns from left to right: 1 neat dark espresso bowl-cut with smooth fringe, 2 short side-swept golden blond, 3 fluffy ash brown tousled mop, 4 spiky short dark navy-black windswept, 5 shiny warm chestnut tousled curls with a cowlick, 6 long dark auburn hair tied into compact low ponytail, loose side locks. No hats. Cute and adventurous.
```

### heroine_heads.png

```text
Use case: stylized-concept. Production sprite atlas for Cozy Zone, an original 2D top-down pastoral RPG. Style: exquisite Japanese handheld pixel art with a storybook feel, warm walnut ink outlines, deliberate square pixel clusters and crisp readable silhouettes. Detailed but graphic shading in 4 or 5 values, bright highlights and colorful secondary light, softly sunlit from upper left, no noise, no blur. True transparent alpha background. Exact uniform sprite grid with generous fully transparent gutters separating every cell. No visible grid or shadow, no text, no labels, no floor or scenery. Keep each sprite completely inside its cell; never crop or touch another cell. Landscape 3:2 sprite sheet of EXACTLY 24 isolated HEAD sprites. EXACTLY 6 equal columns and 4 rows. Heads ONLY, terminate at chin, no neck, no shoulders, no body. Cute chibi young adult with rounded cheeks, tiny ears and nose, expressive big glossy warm coffee eyes with white glints, pink blush, small friendly mouth. Keep whole head including hair round and nearly square. Highly readable as a 32x32 sprite. Same face and size throughout, natural warm peach skin. Each COLUMN is one distinct haircut and hair color maintained in all rows.
ROW 1: all six face straight forward, eyes OPEN and smiling.
ROW 2: same six in perfect right-facing side PROFILE (nose on the RIGHT, ONE eye), eyes open.
ROW 3: same six facing AWAY, show BACK of head only, no faces or eyes.
ROW 4: same six again facing straight forward, eyes CLOSED in a happy blink, matching row one.
All columns identically spaced, margins on all sides, fully separate, no clipping. Female farmer heroine. The six columns from left to right: 1 neat dark espresso mushroom bob with fringe, 2 short side-swept sandy blond pixie cut with tiny red clip, 3 fluffy peach brown tousled bob, 4 short spiked midnight navy pixie hair with a little cowlick, 5 warm chestnut tousled curls in twin low bunches with small scarlet ribbons, 6 long dark auburn hair tied in a plump high ponytail, gold band and loose side locks. No hats. Charming and determined.
```

### pixel_heads.png

```text
Use case: stylized-concept. Production sprite atlas for Cozy Zone, an original 2D top-down pastoral RPG. Style: exquisite Japanese handheld pixel art with a storybook feel, warm walnut ink outlines, deliberate square pixel clusters and crisp readable silhouettes. Detailed but graphic shading in 4 or 5 values, bright highlights and colorful secondary light, softly sunlit from upper left, no noise, no blur. True transparent alpha background. Exact uniform sprite grid with generous fully transparent gutters separating every cell. No visible grid or shadow, no text, no labels, no floor or scenery. Keep each sprite completely inside its cell; never crop or touch another cell. Landscape 3:2 sprite sheet of EXACTLY 24 isolated HEAD sprites. EXACTLY 6 equal columns and 4 rows. Heads ONLY, terminate at chin, no neck, no shoulders, no body. Cute chibi young adult with rounded cheeks, tiny ears and nose, expressive big glossy warm coffee eyes with white glints, pink blush, small friendly mouth. Keep whole head including hair round and nearly square. Highly readable as a 32x32 sprite. Same face and size throughout, natural warm peach skin. Each COLUMN is one distinct haircut and hair color maintained in all rows.
ROW 1: all six face straight forward, eyes OPEN and smiling.
ROW 2: same six in perfect right-facing side PROFILE (nose on the RIGHT, ONE eye), eyes open.
ROW 3: same six facing AWAY, show BACK of head only, no faces or eyes.
ROW 4: same six again facing straight forward, eyes CLOSED in a happy blink, matching row one.
All columns identically spaced, margins on all sides, fully separate, no clipping. Androgynous young adventurer, extra chunky retro pixel art. Clearly stepped pixel edges, classic 16 bit. The six columns from left to right: 1 rounded mushroom haircut in walnut brown, 2 side-swept short honey blond hair, 3 fluffy unruly sandy brown mop, 4 spiky black-blue hair, 5 tousled warm copper-red curls, 6 deep brown soft long hair tied in a high ponytail with a green ribbon. No hats.
```

### kit.png

```text
A game developer's modular sprite parts sheet, genuine transparent alpha, landscape 3:2 aspect. Adorable hand-pixelled premium cozy JRPG chibi villagers' tiny clothing and limbs kit, detailed jewel tones, strong sepia outlines, playful rounded chunky forms, clear highlights. STRICT GRID OF 6 COLUMNS x 3 ROWS, 18 separated individual sprites equally spaced with lots of clear padding, invisible cells. No captions or background, NO HEADS, NO MANNEQUIN, NO SHADOW, no complete bodies, no skin above collar.
In EVERY ROW the 6 cells left to right are:
1. Front-facing armless sleeveless torso only, ending at hips, with belt.
2. Exact same armless torso RIGHT FACING PROFILE, side view.
3. Same armless torso BACK VIEW, facing away. 
4. A single detached arm with its sleeve and peach skin, round closed fist at bottom, resting vertically, no body.
5. One single trouser leg with a chunky brown leather short boot, front view, upright. SINGLE leg only. 
6. One single trouser leg with matching boot, pure side view toes pointing RIGHT, upright. 
Row 1: adventurer jade green little vest over ivory, rustic leather chest strap, mustard neckerchief, tiny satchel at back, ivory rolled sleeve on arm, navy trousers.
Row 2: country girl's strawberry coral red flared pinafore frock skirt, ivory lace, turquoise neck brooch, ivory puff sleeve on arm, cream stockings under chestnut boots.
Row 3: farmer's denim blue bib overalls, red bandanna, sunflower yellow shirt, short gold sleeve, denim pants. 
Crisp cohesive pixel art with bright warm light. Precisely 18 isolated elements on transparent canvas.
```

### town.png

```text
Use case: stylized-concept. Production sprite atlas for Cozy Zone, an original 2D top-down pastoral RPG. Style: exquisite Japanese handheld pixel art with a storybook feel, warm walnut ink outlines, deliberate square pixel clusters and crisp readable silhouettes. Detailed but graphic shading in 4 or 5 values, bright highlights and colorful secondary light, softly sunlit from upper left, no noise, no blur. True transparent alpha background. Exact uniform sprite grid with generous fully transparent gutters separating every cell. No visible grid or shadow, no text, no labels, no floor or scenery. Keep each sprite completely inside its cell; never crop or touch another cell. Landscape 3:2 sprite sheet of EXACTLY 24 isolated HEAD sprites. EXACTLY 6 equal columns and 4 rows. Heads ONLY, terminate at chin, no neck, no shoulders, no body. Cute chibi characters with rounded cheeks, tiny ears and nose, expressive big glossy warm coffee eyes with white glints, pink blush, small friendly mouth. Keep whole head including hair round and nearly square. Highly readable as a 32x32 sprite. Keep each column's character identical throughout, natural warm peach skin. Each COLUMN is one distinct haircut and hair color maintained in all rows.
ROW 1: all six face straight forward, eyes OPEN and smiling.
ROW 2: same six in perfect right-facing side PROFILE (nose on the RIGHT, ONE eye), eyes open.
ROW 3: same six facing AWAY, show BACK of head only, no faces or eyes.
ROW 4: same six again facing straight forward, eyes CLOSED in a happy blink, matching row one.
All columns identically spaced, margins on all sides, fully separate, no clipping. Each of these SIX distinct adult characters wears their own characteristic accessory in ALL 4 rows, keep consistent.
Columns left to right: 1 elderly stationmaster with thick white mustache, navy train conductor cap with gold badge. 2 sensitive young male painter, wavy black hair, golden ochre beret. 3 florist with short rose auburn bob and a big white daisy in hair. 4 grandmother with silver hair bun, round spectacles. 5 farm girl with straw hat, red ribbon, dark brown braids. 6 grizzled old angler with white beard, weathered sage green fishing bucket hat.
```

### craft.png

```text
Use case: stylized-concept. Production sprite atlas for Cozy Zone, an original 2D top-down pastoral RPG. Style: exquisite Japanese handheld pixel art with a storybook feel, warm walnut ink outlines, deliberate square pixel clusters and crisp readable silhouettes. Detailed but graphic shading in 4 or 5 values, bright highlights and colorful secondary light, softly sunlit from upper left, no noise, no blur. True transparent alpha background. Exact uniform sprite grid with generous fully transparent gutters separating every cell. No visible grid or shadow, no text, no labels, no floor or scenery. Keep each sprite completely inside its cell; never crop or touch another cell. Landscape 3:2 sprite sheet of EXACTLY 24 isolated HEAD sprites. EXACTLY 6 equal columns and 4 rows. Heads ONLY, terminate at chin, no neck, no shoulders, no body. Cute chibi characters with rounded cheeks, tiny ears and nose, expressive big glossy warm coffee eyes with white glints, pink blush, small friendly mouth. Keep whole head including hair round and nearly square. Highly readable as a 32x32 sprite. Keep each column's character identical throughout, natural warm peach skin. Each COLUMN is one distinct haircut and hair color maintained in all rows.
ROW 1: all six face straight forward, eyes OPEN and smiling.
ROW 2: same six in perfect right-facing side PROFILE (nose on the RIGHT, ONE eye), eyes open.
ROW 3: same six facing AWAY, show BACK of head only, no faces or eyes.
ROW 4: same six again facing straight forward, eyes CLOSED in a happy blink, matching row one.
All columns identically spaced, margins on all sides, fully separate, no clipping. Each of these SIX distinct adult characters wears their own characteristic accessory in ALL 4 rows, keep consistent.
Columns left to right: 1 robust male blacksmith, red swept hair, thick copper beard, brass safety goggles resting on forehead. 2 lumberjack with big black beard, red plaid fur hat. 3 city grocer, dark braided hair, mint green tied headscarf. 4 courier, brown hair and a blue newsboy cap. 5 small friendly green goblin, pointed ears, rust red hood. 6 cute little round ivory cartoon skull, big black eyesockets and a blue medieval hood. NO SHOULDERS for any.
```

### service.png

参考图为 `kit.png`。

```text
A game developer's modular sprite parts sheet, genuine transparent alpha, landscape 3:2 aspect. Adorable hand-pixelled premium cozy JRPG chibi villagers' tiny clothing and limbs kit, detailed jewel tones, strong sepia outlines, playful rounded chunky forms, clear highlights. STRICT GRID OF 6 COLUMNS x 3 ROWS, 18 separated individual sprites equally spaced with lots of clear padding, invisible cells. No captions or background, NO HEADS, NO MANNEQUIN, NO SHADOW, no complete bodies, no skin above collar.
In EVERY ROW the 6 cells left to right are:
1. Front-facing armless sleeveless torso only, ending at hips, with belt.
2. Exact same armless torso RIGHT FACING PROFILE, side view.
3. Same armless torso BACK VIEW, facing away. 
4. A single detached arm with its sleeve and peach skin, round closed fist at bottom, resting vertically, no body.
5. One single trouser leg with a chunky brown leather short boot, front view, upright. SINGLE leg only. 
6. One single trouser leg with matching boot, pure side view toes pointing RIGHT, upright. 
Maintain the reference image's identical alignment, proportions, art style, shading, and layout, ONLY replace outfit designs and colors as follows (these new designs override any descriptions above). Each row shows ONE of these three NEW outfits, preserve the grid and spacing.
1. Navy/gold buttoned station master uniform dark blue jacket brass trim white shirt red tie, dark blue sleeves, navy trousers.
2. Artist's indigo smock cream scarf, leather apron with paint brushes in pocket, rolled ivory sleeve, ochre pants.
3. Florist sage green flared folksy dress with white floral lace apron and pink bows, ivory puff sleeve, cream stocking.
```

### trades.png

参考图为 `kit.png`。

```text
A game developer's modular sprite parts sheet, genuine transparent alpha, landscape 3:2 aspect. Adorable hand-pixelled premium cozy JRPG chibi villagers' tiny clothing and limbs kit, detailed jewel tones, strong sepia outlines, playful rounded chunky forms, clear highlights. STRICT GRID OF 6 COLUMNS x 3 ROWS, 18 separated individual sprites equally spaced with lots of clear padding, invisible cells. No captions or background, NO HEADS, NO MANNEQUIN, NO SHADOW, no complete bodies, no skin above collar.
In EVERY ROW the 6 cells left to right are:
1. Front-facing armless sleeveless torso only, ending at hips, with belt.
2. Exact same armless torso RIGHT FACING PROFILE, side view.
3. Same armless torso BACK VIEW, facing away. 
4. A single detached arm with its sleeve and peach skin, round closed fist at bottom, resting vertically, no body.
5. One single trouser leg with a chunky brown leather short boot, front view, upright. SINGLE leg only. 
6. One single trouser leg with matching boot, pure side view toes pointing RIGHT, upright. 
Maintain the reference image's identical alignment, proportions, art style, shading, and layout, ONLY replace outfit designs and colors as follows (these new designs override any descriptions above). Each row shows ONE of these three NEW outfits, preserve the grid and spacing.
1. Artisan dark leather apron with bronze buckles, red plaid under shirt, strong red plaid sleeved arm, dark brown pants. 
2. Fisherman's olive waders and cream striped shirt, rolled striped sleeves, olive trousers with black rubber boot.
3. Courier in cornflower blue shirt, red silk scarf, tan satchel, blue short sleeve, charcoal pants.
```

### winter.png

参考图为 `kit.png`。

```text
A game developer's modular sprite parts sheet, genuine transparent alpha, landscape 3:2 aspect. Adorable hand-pixelled premium cozy JRPG chibi villagers' tiny clothing and limbs kit, detailed jewel tones, strong sepia outlines, playful rounded chunky forms, clear highlights. STRICT GRID OF 6 COLUMNS x 3 ROWS, 18 separated individual sprites equally spaced with lots of clear padding, invisible cells. No captions or background, NO HEADS, NO MANNEQUIN, NO SHADOW, no complete bodies, no skin above collar.
In EVERY ROW the 6 cells left to right are:
1. Front-facing armless sleeveless torso only, ending at hips, with belt.
2. Exact same armless torso RIGHT FACING PROFILE, side view.
3. Same armless torso BACK VIEW, facing away. 
4. A single detached arm with its sleeve and peach skin, round closed fist at bottom, resting vertically, no body.
5. One single trouser leg with a chunky brown leather short boot, front view, upright. SINGLE leg only. 
6. One single trouser leg with matching boot, pure side view toes pointing RIGHT, upright. 
Maintain the reference image's identical alignment, proportions, art style, shading, and layout, ONLY replace outfit designs and colors as follows (these new designs override any descriptions above). Each row shows ONE of these three NEW outfits, preserve the grid and spacing.
1. Little goblin, rust red tunic, leather belts and coin pouch, little green arm with dark brown glove, brown pants with little shoes.
2. Little skeleton knight in steel armor with cobalt blue cape, steel arm with gauntlet, leg with armored boots.
3. Snow Yeti! Entirely fluffy white fur and a long red scarf at the neck, round furry white arm ending in shaggy paw, short furry white leg and large bare white furry feet.
```

### props.png

```text
Use case: stylized-concept. Production sprite atlas for Cozy Zone, an original 2D top-down pastoral RPG. Style: exquisite Japanese handheld pixel art with a storybook feel, warm walnut ink outlines, deliberate square pixel clusters and crisp readable silhouettes. Detailed but graphic shading in 4 or 5 values, bright highlights and colorful secondary light, softly sunlit from upper left, no noise, no blur. True transparent alpha background. Exact uniform sprite grid with generous fully transparent gutters separating every cell. No visible grid or shadow, no text, no labels, no floor or scenery. Keep each sprite completely inside its cell; never crop or touch another cell. A square 3 by 3 grid of 9 individual high-detail pixel art farm tool inventory sprites. Keep all handles VERTICAL, pointing straight down for animation. Warm sepia outlines and shiny metal. Each separate with large margins. Absolutely NO text or other images.
Row 1: single-bladed steel lumber axe with blade to the right, iron pickaxe with wood handle, straight short spade with steel scoop on TOP and handle DOWN.
Row 2: giant smith hammer with bronze inlay, straight upright silver fantasy sword with blue hilt at bottom, long fishing pole with reel and hook hanging right.
Row 3: sky blue watering can with spout pointing RIGHT, small open packet of seed with green sprout motif, wicker basket piled with ripe vegetables and carrots. No hands or people.
```

### frost.png

参考图为 `hero_heads.png`。

```text
Use case: stylized-concept. Production sprite atlas for Cozy Zone, an original 2D top-down pastoral RPG. Style: exquisite Japanese handheld pixel art with a storybook feel, warm walnut ink outlines, deliberate square pixel clusters and crisp readable silhouettes. Detailed but graphic shading in 4 or 5 values, bright highlights and colorful secondary light, softly sunlit from upper left, no noise, no blur. True transparent alpha background. Exact uniform sprite grid with generous fully transparent gutters separating every cell. No visible grid or shadow, no text, no labels, no floor or scenery. Keep each sprite completely inside its cell; never crop or touch another cell. A landscape 3:2 grid of 6 by 4 head sprites as in reference, no bodies no shoulders. Replace entire cast with six friendly chibi fantasy characters. Each column has four heads. Row ONE all front facing, row TWO all profile facing RIGHT, row THREE all BACK of heads, row FOUR all front facing eyes CLOSED. Column 1 cute round white furry snow yeti with little curved tan horns, blue face and kind large eyes. Column 2 young boy with straw blond hair in baseball cap. Column 3 young woman with pink ski cap and goggles. Column 4 young man with green knit ski cap and goggles. Column 5 little polar bear cub. Column 6 little tan puppy. Keep separate with generous margins.
```

### outdoors.png

```text
Use case: stylized-concept. Production sprite atlas for Cozy Zone, an original 2D top-down pastoral RPG. Style: exquisite Japanese handheld pixel art with a storybook feel, warm walnut ink outlines, deliberate square pixel clusters and crisp readable silhouettes. Detailed but graphic shading in 4 or 5 values, bright highlights and colorful secondary light, softly sunlit from upper left, no noise, no blur. True transparent alpha background. Exact uniform sprite grid with generous fully transparent gutters separating every cell. No visible grid or shadow, no text, no labels, no floor or scenery. Keep each sprite completely inside its cell; never crop or touch another cell. A 3 columns x 2 rows landscape 3:2 grid of six carefully separated individual pixel art item sprites. All six objects isolated and UPRIGHT, tall and narrow with wide margins. No characters, no text, no scenery. First row: 1. a single lacquer red wooden alpine ski with white stripe seen from above standing vertically, pointed tip up; 2. a single alpine ski seen in side profile, turned 90 degrees so it stands vertically with the slightly curled point bending left at top; 3. single long slim straight ski pole with tiny handgrip top and basket at bottom. Second row: 1. a wooden canoe paddle, vertical, long handle up and blade down; 2. a small blue sparkling water droplet; 3. a small gold seed. 
```

### dining.png

```text
Use case: stylized-concept. Production sprite atlas for Cozy Zone, an original 2D top-down pastoral RPG. Style: exquisite Japanese handheld pixel art with a storybook feel, warm walnut ink outlines, deliberate square pixel clusters and crisp readable silhouettes. Detailed but graphic shading in 4 or 5 values, bright highlights and colorful secondary light, softly sunlit from upper left, no noise, no blur. True transparent alpha background. Exact uniform sprite grid with generous fully transparent gutters separating every cell. No visible grid or shadow, no text, no labels, no floor or scenery. Keep each sprite completely inside its cell; never crop or touch another cell. Landscape 3:2 aspect ratio, a cozy cottage dining set, exactly TWO separate isolated individual miniature furniture sprites on transparent background. Warm honey oak, golden edge highlights, sturdy chestnut timber legs, soft cream and muted sage-green accents. Clean readable at tiny game resolution. Orthographic 2D RPG projection, seen from slightly above at about 30 degrees, zero horizontal skew. All lines run vertical or horizontal. NOT isometric, NOT turned diagonally. No floor shadows. Leave a wide transparent gap between the two separate objects. 
Left third of the canvas: ONE small wooden dining chair seen in exact side view, facing RIGHT with the tall narrow backrest rising vertically at the extreme LEFT edge. The right side is completely open for dangling legs. A simple pale sage green plump seat cushion with a bright cream stitched rim is on the flat horizontal seat. Show the top surface of the cushion as an axis-aligned rounded rectangle. Its center is at 60% of the chair height measured from the top. Clear upright wooden slat back, four short legs, no armrests. Bold simple silhouette. No perspective skew. 
Right two thirds of the canvas: ONE matching broad rectangular kitchen dining table. Freestanding, exactly front facing, tabletop as a horizontal rounded rectangle, gold edge and visible oak planks, a cream linen runner down the center with a little sage stripe, a tiny ceramic teapot with a lid and two cups. Two sturdy carved legs in front with the rear legs partly visible. Flat horizontal front edge, no diagonal lines. The width is about 1.55 times its height. Objects separate and fully visible, NO person, no other furniture, no room. Make the two objects fill frame but never touch edges.
```

