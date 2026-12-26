# 农场美术和玩法验证

内置 ImageGen 绘制的透明原图位于 `tools/farm_art/`。导出脚本切出 11 种作物的 6 个阶段，按作物的植株和果实位置隐藏地下细根，合成 4 种耕地状态。field 原稿第 4 行保留作备选，当前游戏没有番茄种植规则。

```sh
godot --path . --minimized --audio-driver Dummy --script res://tools/bake_farm_sprites.gd
godot --headless --path . --import
godot --path . --minimized --resolution 1280x720 --audio-driver Dummy --script res://tools/preview_farm.gd
godot --headless --path . --script res://tools/playtest_farming.gd -- 33
```

图鉴和两张成熟场景预览会输出到 `tools/_preview/farm/`。土壤图为 64×48，场景中按 0.5 倍显示，田块占地保持 32×24。

最后一条命令在实际场景中依次调用田块的交互逻辑，每轮重新初始化内存中的玩家、季节、种子和田块，使用农场跨日函数推进生长。每轮核对干地停长、浇水、重复操作、贴图、收获数量、留种和再生。33 轮覆盖每种作物 3 次。参数 0 会一直循环直到手动停止。此脚本直接将玩家放在目标田块旁，路径和按键选择需要另外测试。

## 生图提示词

### garden

```text
Use case: stylized-concept. Production sprite atlas for Cozy Zone, an original 2D top-down pastoral RPG. Style: exquisite Japanese handheld pixel art with a storybook feel, warm walnut ink outlines, deliberate square pixel clusters and crisp readable silhouettes. Detailed but graphic shading in 4 or 5 values, bright highlights and colorful secondary light, softly sunlit from upper left, no noise, no blur. True transparent alpha background. Exact uniform sprite grid with generous fully transparent gutters separating every cell. No visible grid or shadow, no text, no labels, no floor or scenery. Keep each sprite completely inside its cell; never crop or touch another cell.  Landscape 1536x1024, EXACTLY 6 columns x 4 rows grid. 24 separate individual farm crop sprites, each centered and bottom aligned in an invisible square cell. Show a growing plant in six growth stages from left to right per row. Column 1: two tiny germinating seeds. Column 2: tiny two-leaf sprout. Column 3: small leafy plant. Column 4: medium plant immature buds. Column 5: nearly ripe produce, smaller and less colorful. Column 6: big fully ripe beautiful harvestable crop with visible produce at its base. Show the whole plant including roots. Four rows of different crops TOP TO BOTTOM: 1. carrot with feathery greens and brilliant orange carrot shoulders. 2. pale green round cabbage with ruffled dark outer leaves. 3. plump orange ribbed pumpkin with vines and yellow blossoms. 4. tall cheerful giant yellow sunflower with dark seed center. Bright saturated greens and jewel colors, chunky outlines, pixel art farm sprites seen slightly from above. NO SOIL PATCHES, no ground, no pots, no labels, isolated transparent sprites, ample separation.
```

### roots

```text
Use case: stylized-concept. Production sprite atlas for Cozy Zone, an original 2D top-down pastoral RPG. Style: exquisite Japanese handheld pixel art with a storybook feel, warm walnut ink outlines, deliberate square pixel clusters and crisp readable silhouettes. Detailed but graphic shading in 4 or 5 values, bright highlights and colorful secondary light, softly sunlit from upper left, no noise, no blur. True transparent alpha background. Exact uniform sprite grid with generous fully transparent gutters separating every cell. No visible grid or shadow, no text, no labels, no floor or scenery. Keep each sprite completely inside its cell; never crop or touch another cell.  Landscape 1536x1024, EXACTLY 6 columns x 4 rows grid. 24 separate individual farm crop sprites, each centered and bottom aligned in an invisible square cell. Show a growing plant in six growth stages from left to right per row. Column 1: two tiny germinating seeds. Column 2: tiny two-leaf sprout. Column 3: small leafy plant. Column 4: medium plant immature buds. Column 5: nearly ripe produce, smaller and less colorful. Column 6: big fully ripe beautiful harvestable crop with visible produce at its base. Show the whole plant including roots. Four rows of different crops TOP TO BOTTOM: 1. crimson beetroot with burgundy veined leaves. 2. cream white cauliflower nestled in long jade leaves. 3. fluffy dark blue green curly kale. 4. ivory tapered parsnip with parsley leaves. Bright saturated greens and jewel colors, chunky outlines, pixel art farm sprites seen slightly from above. NO SOIL PATCHES, no ground, no pots, no labels, isolated transparent sprites, ample separation.
```

### field

```text
Use case: stylized-concept. Production sprite atlas for Cozy Zone, an original 2D top-down pastoral RPG. Style: exquisite Japanese handheld pixel art with a storybook feel, warm walnut ink outlines, deliberate square pixel clusters and crisp readable silhouettes. Detailed but graphic shading in 4 or 5 values, bright highlights and colorful secondary light, softly sunlit from upper left, no noise, no blur. True transparent alpha background. Exact uniform sprite grid with generous fully transparent gutters separating every cell. No visible grid or shadow, no text, no labels, no floor or scenery. Keep each sprite completely inside its cell; never crop or touch another cell.  Landscape 1536x1024, EXACTLY 6 columns x 4 rows grid. 24 separate individual farm crop sprites, each centered and bottom aligned in an invisible square cell. Show a growing plant in six growth stages from left to right per row. Column 1: two tiny germinating seeds. Column 2: tiny two-leaf sprout. Column 3: small leafy plant. Column 4: medium plant immature buds. Column 5: nearly ripe produce, smaller and less colorful. Column 6: big fully ripe beautiful harvestable crop with visible produce at its base. Show the whole plant including roots. Four rows of different crops TOP TO BOTTOM: 1. potato plant with white flowers and plump golden potatoes at the base. 2. cherry red radish with white tip and vivid green leaves. 3. sheaf of golden wheat. 4. juicy red tomato vine with yellow blossoms. Bright saturated greens and jewel colors, chunky outlines, pixel art farm sprites seen slightly from above. NO SOIL PATCHES, no ground, no pots, no labels, isolated transparent sprites, ample separation.
```

### soil

```text
Use case: stylized-concept. Production sprite atlas for Cozy Zone, an original 2D top-down pastoral RPG. Style: exquisite Japanese handheld pixel art with a storybook feel, warm walnut ink outlines, deliberate square pixel clusters and crisp readable silhouettes. Detailed but graphic shading in 4 or 5 values, bright highlights and colorful secondary light, softly sunlit from upper left, no noise, no blur. True transparent alpha background. Exact uniform sprite grid with generous fully transparent gutters separating every cell. No visible grid or shadow, no text, no labels, no floor or scenery. Keep each sprite completely inside its cell; never crop or touch another cell. A SQUARE sprite sheet with exactly 4 tiny patches of tilled earth in a precise 2 x 2 grid. Cozy farm RPG, 3/4 top down view. Identical silhouette in all four cells: a small softly rounded rectangular plot of earth in horizontal alignment, width 1.5x height, earthy ragged clumps around the edge, 3 distinct horizontal furrows, a few little ochre stones and tiny blades of grass at OUTER corners only. NO crops, no tools, no sprouts, no visible seeds. No perspective skew. Top left: warm cinnamon dry empty soil. Top right: furrowed light brown dry planted soil with a tiny dark indentation in the middle. Bottom left: much darker cool dark chocolate freshly watered soil with small sky blue wet highlights. Bottom right: harvest-ready chocolate soil with warm golden edge flecks. These are four separate sprites, NO scenery. Cell center must be soil. Keep fully transparent gutters.
```

