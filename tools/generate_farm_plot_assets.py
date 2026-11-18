#!/usr/bin/env python3
"""Deterministic Farm Plot / Furrow & Crop-Specific Stage-0 Seed/Sprout Generator.

- Generates Sunnyside-palette 16x12 tilled soil beds (soil, soil_planted, soil_wet, soil_wet_alt)
  with a crisp central seed-nest hollow when planted.
- Generates 11 crop-distinct 16x12 Stage-0 sprites (<crop>_seed0.png) aligned 1:1 with the
  16x12 soil bed so sown seeds & baby sprouts sit centered *inside* the dirt hollow
  (never protruding off the top rim or looking identical across crop species).
"""

from __future__ import annotations
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
FARM_DIR = ROOT / "assets/sprites/farm"
CROP_DIR = ROOT / "assets/sprites/crops"

# Sunnyside earth palette (sampled from soil_00.png / soil_01.png)
EARTH_HI = (228, 166, 114, 255)
EARTH_MID = (194, 133, 105, 255)
EARTH_LO = (184, 111, 80, 255)
EARTH_HOLLOW = (138, 82, 56, 255)

# Damp earth palette for watered beds
WET_HI = (196, 142, 112, 255)
WET_MID = (166, 110, 86, 255)
WET_LO = (146, 92, 70, 255)
WET_HOLLOW = (108, 64, 44, 255)

# Sunnyside sprout greens & seed accents
LEAF_HI = (128, 218, 96, 255)
LEAF_MID = (99, 199, 77, 255)
LEAF_LO = (62, 137, 72, 255)
LEAF_DEEP = (38, 92, 66, 255)
LEAF_TEAL = (77, 167, 111, 255)

SEED_GOLD = (242, 206, 112, 255)
SEED_CREAM = (246, 234, 196, 255)
SEED_ORANGE = (232, 136, 74, 255)
SEED_PURPLE = (182, 92, 146, 255)
SEED_CRIMSON = (196, 68, 76, 255)
SEED_DARK = (62, 54, 62, 255)
SEED_WHITE = (236, 240, 244, 255)

# Same silhouette rows as Sunnyside soil_00/soil_01 (inclusive x ranges, 16x12)
SOIL_ROWS = [
    (5, 10),
    (4, 11),
    (2, 13),
    (1, 14),
    (0, 15),
    (0, 15),
    (0, 15),
    (1, 14),
    (2, 13),
    (3, 12),
    (4, 11),
    (5, 10),
]


def _perimeter(x: int, y: int) -> bool:
    xl, xr = SOIL_ROWS[y]
    if x == xl or x == xr:
        return True
    if y - 1 < 0 or y + 1 >= len(SOIL_ROWS):
        return True
    return not (SOIL_ROWS[y - 1][0] <= x <= SOIL_ROWS[y - 1][1]) or not (
        SOIL_ROWS[y + 1][0] <= x <= SOIL_ROWS[y + 1][1]
    )


def make_soil(wet: bool, planted: bool, mature: bool = False) -> Image.Image:
    im = Image.new("RGBA", (16, 12), (0, 0, 0, 0))
    px = im.load()
    hi = WET_HI if wet else EARTH_HI
    mid = WET_MID if wet else EARTH_MID
    lo = WET_LO if wet else EARTH_LO
    hol = WET_HOLLOW if wet else EARTH_HOLLOW

    for y, (xl, xr) in enumerate(SOIL_ROWS):
        for x in range(xl, xr + 1):
            px[x, y] = lo if _perimeter(x, y) else mid

    # Raked furrow dashes on empty soil
    if not planted:
        for y in (4, 7):
            for x in range(5, 11):
                px[x, y] = lo
            for x in range(6, 10):
                px[x, y - 1] = hi
    else:
        # Neat dark seed-nest hollow centered inside the bed (x=5..10, y=5..8)
        for x in range(5, 11):
            px[x, 6] = hol
        for x in range(6, 10):
            px[x, 7] = hol
            px[x, 5] = lo
            px[x, 8] = hi

    if wet:
        for x, y in ((4, 3), (11, 8), (7, 2), (9, 9)):
            if px[x, y] == mid:
                px[x, y] = hi
    if mature:
        for x, y in ((3, 5), (12, 6), (8, 9)):
            if px[x, y] in (mid, hi):
                px[x, y] = hi
    return im


def _base_seed_canvas() -> Image.Image:
    """Create a 16x12 canvas with tiny dark earth crumbs around the bed center (y=6..7)."""
    im = Image.new("RGBA", (16, 12), (0, 0, 0, 0))
    px = im.load()
    # Subtle inner earth pocket directly around (7..8, 6..7) so seeds look nestled *in* the soil
    for x in (6, 7, 8, 9):
        px[x, 7] = EARTH_HOLLOW
    px[5, 7] = EARTH_LO
    px[10, 7] = EARTH_LO
    return im


def make_crop_seed0(crop_id: str) -> Image.Image:
    im = _base_seed_canvas()
    px = im.load()

    if crop_id == "carrot":
        # Tiny orange-speckled carrot seeds tucked in hollow + feathery 3-tip fern sprout
        px[6, 7] = SEED_ORANGE
        px[9, 7] = SEED_GOLD
        for x, y, c in [
            (7, 6, LEAF_LO), (8, 6, LEAF_LO),
            (6, 5, LEAF_MID), (7, 5, LEAF_HI), (8, 5, LEAF_HI), (9, 5, LEAF_MID),
            (5, 4, LEAF_MID), (7, 4, LEAF_HI), (10, 4, LEAF_MID),
        ]:
            px[x, y] = c
    elif crop_id == "cabbage":
        # Plump twin round cabbage cotyledons with signature purple-rose stem vein
        for x, y, c in [
            (7, 6, SEED_PURPLE), (8, 6, SEED_PURPLE),
            (5, 6, LEAF_LO), (6, 6, LEAF_MID), (9, 6, LEAF_MID), (10, 6, LEAF_LO),
            (5, 5, LEAF_MID), (6, 5, LEAF_HI), (9, 5, LEAF_HI), (10, 5, LEAF_MID),
            (6, 4, LEAF_HI), (9, 4, LEAF_HI),
        ]:
            px[x, y] = c
    elif crop_id == "pumpkin":
        # Cream oval pumpkin seed shell peeking out + broad curling vine-heart leaf
        for x, y, c in [
            (6, 7, SEED_CREAM), (7, 7, SEED_GOLD),
            (8, 6, LEAF_LO), (9, 6, LEAF_LO),
            (6, 5, LEAF_MID), (7, 5, LEAF_HI), (9, 5, LEAF_MID), (10, 5, LEAF_HI), (11, 5, LEAF_MID),
            (6, 4, LEAF_HI), (10, 4, LEAF_HI), (7, 4, LEAF_MID),
        ]:
            px[x, y] = c
    elif crop_id == "sunflower":
        # Striped black-white sunflower seed hull splitting open + bright golden-green shoot
        for x, y, c in [
            (6, 7, SEED_DARK), (7, 7, SEED_WHITE), (8, 7, SEED_DARK),
            (7, 6, LEAF_LO), (8, 6, LEAF_LO),
            (6, 5, LEAF_MID), (7, 5, LEAF_HI), (8, 5, SEED_GOLD), (9, 5, LEAF_HI),
            (7, 4, LEAF_HI), (8, 4, LEAF_HI),
        ]:
            px[x, y] = c
    elif crop_id == "beetroot":
        # Deep crimson beet seed & ruby stem + twin leaves
        for x, y, c in [
            (7, 7, SEED_CRIMSON), (8, 7, SEED_PURPLE),
            (7, 6, SEED_CRIMSON), (8, 6, SEED_CRIMSON),
            (6, 5, LEAF_LO), (7, 5, LEAF_MID), (8, 5, LEAF_MID), (9, 5, LEAF_LO),
            (6, 4, LEAF_HI), (9, 4, LEAF_HI),
        ]:
            px[x, y] = c
    elif crop_id == "cauliflower":
        # Cool teal-green florets & curled baby leaves
        for x, y, c in [
            (7, 6, LEAF_DEEP), (8, 6, LEAF_DEEP),
            (5, 6, LEAF_TEAL), (6, 6, LEAF_TEAL), (9, 6, LEAF_TEAL), (10, 6, LEAF_TEAL),
            (6, 5, LEAF_HI), (7, 5, SEED_WHITE), (8, 5, SEED_WHITE), (9, 5, LEAF_HI),
        ]:
            px[x, y] = c
    elif crop_id == "kale":
        # Curly deep-emerald zigzag leaves
        for x, y, c in [
            (7, 6, LEAF_DEEP), (8, 6, LEAF_DEEP),
            (5, 5, LEAF_LO), (6, 5, LEAF_MID), (7, 5, LEAF_TEAL), (8, 5, LEAF_MID), (10, 5, LEAF_LO),
            (4, 4, LEAF_HI), (7, 4, LEAF_HI), (9, 4, LEAF_HI),
        ]:
            px[x, y] = c
    elif crop_id == "parsnip":
        # Cream root-tip + 3-blade parsnip tuft
        for x, y, c in [
            (7, 7, SEED_CREAM), (8, 7, SEED_CREAM),
            (7, 6, LEAF_LO), (8, 6, LEAF_LO),
            (5, 5, LEAF_MID), (7, 5, LEAF_HI), (8, 5, LEAF_HI), (10, 5, LEAF_MID),
            (8, 4, LEAF_HI),
        ]:
            px[x, y] = c
    elif crop_id == "potato":
        # Small buried golden tuber bump + two sturdy shoots
        for x, y, c in [
            (6, 7, SEED_GOLD), (7, 7, EARTH_HI), (8, 7, SEED_GOLD), (9, 7, EARTH_HI),
            (6, 6, LEAF_LO), (9, 6, LEAF_LO),
            (5, 5, LEAF_MID), (6, 5, LEAF_HI), (9, 5, LEAF_HI), (10, 5, LEAF_MID),
        ]:
            px[x, y] = c
    elif crop_id == "radish":
        # Rosy radish crown + round twin baby leaves
        for x, y, c in [
            (7, 7, SEED_CRIMSON), (8, 7, SEED_CRIMSON),
            (7, 6, SEED_CRIMSON), (8, 6, LEAF_LO),
            (5, 5, LEAF_MID), (6, 5, LEAF_HI), (9, 5, LEAF_HI), (10, 5, LEAF_MID),
            (6, 4, LEAF_HI), (9, 4, LEAF_HI),
        ]:
            px[x, y] = c
    else:  # wheat
        # Three slender golden-green wheat blades + golden grain kernels in hollow
        for x, y, c in [
            (6, 7, SEED_GOLD), (9, 7, SEED_GOLD),
            (5, 6, LEAF_LO), (7, 6, LEAF_MID), (10, 6, LEAF_LO),
            (5, 5, LEAF_MID), (7, 5, LEAF_HI), (10, 5, LEAF_MID),
            (4, 4, LEAF_HI), (7, 4, SEED_GOLD), (11, 4, LEAF_HI),
        ]:
            px[x, y] = c
    return im


def main() -> None:
    FARM_DIR.mkdir(parents=True, exist_ok=True)
    CROP_DIR.mkdir(parents=True, exist_ok=True)
    make_soil(False, False).save(FARM_DIR / "soil.png")
    make_soil(False, True).save(FARM_DIR / "soil_planted.png")
    make_soil(True, True).save(FARM_DIR / "soil_wet.png")
    make_soil(True, True, mature=True).save(FARM_DIR / "soil_wet_alt.png")

    crops = (
        "carrot", "cabbage", "pumpkin", "sunflower",
        "beetroot", "cauliflower", "kale", "parsnip", "potato", "radish", "wheat",
    )
    for c in crops:
        make_crop_seed0(c).save(CROP_DIR / f"{c}_seed0.png")
    print(f"Generated soil beds & {len(crops)} distinct 16x12 <crop>_seed0.png textures")


if __name__ == "__main__":
    main()
