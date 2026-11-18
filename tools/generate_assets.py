#!/usr/bin/env python3
"""Procedural crisp 16x16 pastoral pixel art asset generator for Cozy Zone."""

from __future__ import annotations

import math
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent

# Warm pastoral palette (RGBA)
TRANSPARENT = (0, 0, 0, 0)
OUTLINE = (58, 42, 39, 255)
SHADOW_SOFT = (44, 58, 42, 95)

# Grass & Foliage
GRASS_1 = (126, 178, 96, 255)
GRASS_2 = (114, 165, 86, 255)
GRASS_3 = (142, 194, 108, 255)
GRASS_DARK = (92, 140, 72, 255)
LEAF_1 = (78, 128, 66, 255)
LEAF_2 = (102, 156, 82, 255)
LEAF_3 = (132, 184, 98, 255)

# Sakura / Cherry blossom
SAKURA_DARK = (212, 122, 148, 255)
SAKURA_MID = (239, 162, 182, 255)
SAKURA_LIGHT = (252, 206, 218, 255)
SAKURA_HIGH = (255, 234, 240, 255)

# Earth & Wood
DIRT_1 = (206, 164, 118, 255)
DIRT_2 = (188, 144, 100, 255)
DIRT_3 = (218, 180, 134, 255)
SOIL_1 = (132, 92, 66, 255)
SOIL_2 = (112, 76, 54, 255)

WOOD_DARK = (108, 68, 46, 255)
WOOD_MID = (152, 100, 66, 255)
WOOD_LIGHT = (188, 132, 88, 255)
WOOD_HIGH = (212, 162, 114, 255)

# Stone & Slate
STONE_DARK = (118, 118, 124, 255)
STONE_MID = (156, 154, 152, 255)
STONE_LIGHT = (194, 190, 182, 255)
STONE_HIGH = (224, 220, 210, 255)

# Water
WATER_DEEP = (84, 156, 198, 255)
WATER_MID = (108, 182, 218, 255)
WATER_LIGHT = (156, 214, 236, 255)
WATER_FOAM = (224, 246, 252, 255)

# Flowers & Accents
WHITE = (250, 246, 236, 255)
CREAM = (246, 232, 198, 255)
YELLOW = (246, 212, 92, 255)
ORANGE = (232, 146, 74, 255)
PINK = (242, 142, 168, 255)
BLUE = (116, 168, 236, 255)
RED_ROOF_1 = (178, 82, 72, 255)
RED_ROOF_2 = (206, 104, 88, 255)
RED_ROOF_3 = (228, 134, 112, 255)
WALL_CREAM = (242, 228, 198, 255)
WALL_SHADE = (214, 194, 162, 255)
WARM_GLOW = (255, 226, 138, 255)
WINDOW_BLUE = (146, 196, 218, 255)

# Character colors
SKIN_1 = (248, 210, 178, 255)
SKIN_2 = (228, 182, 148, 255)
BOY_HAIR_1 = (74, 56, 48, 255)
BOY_HAIR_2 = (104, 78, 66, 255)
BOY_SHIRT_1 = (88, 144, 178, 255)
BOY_SHIRT_2 = (118, 174, 206, 255)
BOY_OVERALL_1 = (82, 102, 72, 255)
BOY_OVERALL_2 = (108, 132, 94, 255)

GIRL_HAIR_1 = (138, 78, 56, 255)
GIRL_HAIR_2 = (176, 108, 76, 255)
GIRL_DRESS_1 = (222, 126, 132, 255)
GIRL_DRESS_2 = (242, 164, 168, 255)
GIRL_APRON = (248, 238, 222, 255)
BOOT_COLOR = (92, 60, 44, 255)


def new_img(w: int, h: int, fill=TRANSPARENT) -> Image.Image:
    return Image.new("RGBA", (w, h), fill)


def px(img: Image.Image, x: int, y: int, color: tuple[int, int, int, int]) -> None:
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), color)


def rect(img: Image.Image, x: int, y: int, w: int, h: int, color: tuple[int, int, int, int]) -> None:
    for yy in range(y, y + h):
        for xx in range(x, x + w):
            px(img, xx, yy, color)


def disk(img: Image.Image, cx: int, cy: int, r: float, color: tuple[int, int, int, int]) -> None:
    r2 = r * r
    for yy in range(int(cy - r - 1), int(cy + r + 2)):
        for xx in range(int(cx - r - 1), int(cx + r + 2)):
            if (xx - cx) ** 2 + (yy - cy) ** 2 <= r2:
                px(img, xx, yy, color)


def save_img(img: Image.Image, rel_path: str) -> None:
    out = ROOT / rel_path
    out.parent.mkdir(parents=True, exist_ok=True)
    img.save(out, "PNG")


def draw_grass_base(tile: Image.Image, seed: int = 0) -> None:
    rect(tile, 0, 0, 16, 16, GRASS_1)
    for y in range(16):
        for x in range(16):
            h = (x * 37 + y * 17 + seed * 53) % 19
            if h == 0:
                px(tile, x, y, GRASS_2)
            elif h == 7:
                px(tile, x, y, GRASS_3)


def draw_dirt_base(tile: Image.Image, seed: int = 0) -> None:
    rect(tile, 0, 0, 16, 16, DIRT_1)
    for y in range(16):
        for x in range(16):
            h = (x * 29 + y * 43 + seed * 31) % 17
            if h in (1, 5):
                px(tile, x, y, DIRT_2)
            elif h == 11:
                px(tile, x, y, DIRT_3)


def draw_water_frame(tile: Image.Image, frame: int) -> None:
    rect(tile, 0, 0, 16, 16, WATER_MID)
    for y in range(16):
        for x in range(16):
            if (x + y * 2 + frame * 2) % 9 == 0:
                px(tile, x, y, WATER_DEEP)
    shift = frame * 2
    for row_y, ox in [(3, 1), (8, 7), (13, 3)]:
        for dx in range(4):
            px(tile, (ox + dx + shift) % 16, row_y, WATER_LIGHT)
        px(tile, (ox + 1 + shift) % 16, row_y, WATER_FOAM)


def build_tileset() -> None:
    atlas = new_img(128, 96)

    def put_tile(col: int, row: int, tile: Image.Image) -> None:
        atlas.paste(tile, (col * 16, row * 16))

    # Row 0: Grass & Platform
    for c in range(6):
        t = new_img(16, 16)
        draw_grass_base(t, c + 1)
        if c == 1:
            for bx, by in [(3, 5), (10, 11), (12, 4)]:
                px(t, bx, by, GRASS_DARK)
                px(t, bx, by - 1, GRASS_3)
                px(t, bx + 1, by, GRASS_3)
        elif c == 2:
            for bx, by in [(5, 4), (4, 12), (11, 8)]:
                px(t, bx, by, GRASS_DARK)
                px(t, bx - 1, by - 1, GRASS_3)
                px(t, bx + 1, by - 1, GRASS_3)
        elif c == 3:  # white flowers
            for fx, fy in [(4, 5), (11, 10), (7, 13)]:
                px(t, fx, fy, YELLOW)
                for dx, dy in [(-1, 0), (1, 0), (0, -1), (0, 1)]:
                    px(t, fx + dx, fy + dy, WHITE)
        elif c == 4:  # yellow flowers
            for fx, fy in [(5, 4), (11, 7), (4, 12)]:
                px(t, fx, fy, ORANGE)
                for dx, dy in [(-1, 0), (1, 0), (0, -1), (0, 1)]:
                    px(t, fx + dx, fy + dy, YELLOW)
        elif c == 5:  # grass tuft accent
            for tx, ty in [(6, 9), (7, 8), (8, 9), (9, 8), (10, 9)]:
                px(t, tx, ty, GRASS_DARK)
                px(t, tx, ty - 1, GRASS_3)
        put_tile(c, 0, t)

    # (6,0) station platform edge, (7,0) station stone tile
    t = new_img(16, 16)
    rect(t, 0, 0, 16, 12, STONE_LIGHT)
    rect(t, 0, 12, 16, 4, STONE_DARK)
    rect(t, 0, 11, 16, 1, STONE_HIGH)
    for x in range(0, 16, 4):
        px(t, x, 5, STONE_MID)
        px(t, x, 12, OUTLINE)
    put_tile(6, 0, t)

    t = new_img(16, 16)
    rect(t, 0, 0, 16, 16, STONE_MID)
    for y in range(0, 16, 8):
        rect(t, 0, y, 16, 1, STONE_DARK)
        rect(t, 1, y + 1, 14, 6, STONE_LIGHT)
    for x in [7, 15]:
        rect(t, x, 1, 1, 6, STONE_DARK)
    for x in [3, 11]:
        rect(t, x, 9, 1, 6, STONE_DARK)
    put_tile(7, 0, t)

    # Row 1: Dirt paths, edges, boardwalk, tilled soil
    t = new_img(16, 16)
    draw_dirt_base(t, 1)
    put_tile(0, 1, t)

    t = new_img(16, 16)
    draw_dirt_base(t, 2)
    for sx, sy in [(3, 4), (10, 3), (6, 10), (12, 12)]:
        px(t, sx, sy, STONE_MID)
        px(t, sx + 1, sy, STONE_LIGHT)
    put_tile(1, 1, t)

    # Dirt-grass edges: top(2), bottom(3), left(4), right(5)
    for idx, side in enumerate(["top", "bottom", "left", "right"]):
        t = new_img(16, 16)
        draw_dirt_base(t, idx + 3)
        if side == "top":
            rect(t, 0, 0, 16, 4, GRASS_1)
            for x in range(16):
                if x % 3 != 0:
                    px(t, x, 4, GRASS_DARK)
        elif side == "bottom":
            rect(t, 0, 12, 16, 4, GRASS_1)
            for x in range(16):
                if x % 3 != 1:
                    px(t, x, 11, GRASS_DARK)
        elif side == "left":
            rect(t, 0, 0, 4, 16, GRASS_1)
            for y in range(16):
                if y % 3 != 0:
                    px(t, 4, y, GRASS_DARK)
        elif side == "right":
            rect(t, 12, 0, 4, 16, GRASS_1)
            for y in range(16):
                if y % 3 != 1:
                    px(t, 11, y, GRASS_DARK)
        put_tile(2 + idx, 1, t)

    # (6,1) wooden boardwalk
    t = new_img(16, 16)
    rect(t, 0, 0, 16, 16, WOOD_MID)
    for y in range(0, 16, 4):
        rect(t, 0, y, 16, 1, WOOD_DARK)
        rect(t, 0, y + 1, 16, 1, WOOD_LIGHT)
        px(t, 2, y + 2, WOOD_DARK)
        px(t, 13, y + 2, WOOD_DARK)
    put_tile(6, 1, t)

    # (7,1) flowerbed tilled soil
    t = new_img(16, 16)
    rect(t, 0, 0, 16, 16, SOIL_1)
    for y in [2, 6, 10, 14]:
        rect(t, 1, y, 14, 2, SOIL_2)
    put_tile(7, 1, t)

    # Row 2: Water frames (0..2), water banks (3..6), stepping stone (7)
    for f in range(3):
        t = new_img(16, 16)
        draw_water_frame(t, f)
        put_tile(f, 2, t)

    for idx, side in enumerate(["top", "bottom", "left", "right"]):
        t = new_img(16, 16)
        draw_water_frame(t, 0)
        if side == "top":
            rect(t, 0, 0, 16, 5, GRASS_1)
            rect(t, 0, 5, 16, 2, DIRT_2)
            rect(t, 0, 7, 16, 1, WATER_FOAM)
        elif side == "bottom":
            rect(t, 0, 11, 16, 5, GRASS_1)
            rect(t, 0, 9, 16, 2, DIRT_2)
            rect(t, 0, 8, 16, 1, WATER_FOAM)
        elif side == "left":
            rect(t, 0, 0, 5, 16, GRASS_1)
            rect(t, 5, 0, 2, 16, DIRT_2)
            rect(t, 7, 0, 1, 16, WATER_FOAM)
        elif side == "right":
            rect(t, 11, 0, 5, 16, GRASS_1)
            rect(t, 9, 0, 2, 16, DIRT_2)
            rect(t, 8, 0, 1, 16, WATER_FOAM)
        put_tile(3 + idx, 2, t)

    # (7,2) stepping stone
    t = new_img(16, 16)
    draw_water_frame(t, 1)
    rect(t, 3, 4, 10, 8, STONE_MID)
    rect(t, 4, 3, 8, 1, STONE_HIGH)
    rect(t, 4, 5, 8, 5, STONE_LIGHT)
    rect(t, 3, 11, 10, 1, STONE_DARK)
    put_tile(7, 2, t)

    # Row 3: Bridge, railings, fences, stone wall, bush
    # (0,3) wooden bridge plank
    t = new_img(16, 16)
    rect(t, 0, 0, 16, 16, WOOD_MID)
    for x in range(0, 16, 4):
        rect(t, x, 0, 1, 16, WOOD_DARK)
        rect(t, x + 1, 1, 2, 14, WOOD_LIGHT)
    rect(t, 0, 0, 16, 1, WOOD_HIGH)
    rect(t, 0, 15, 16, 1, WOOD_DARK)
    put_tile(0, 3, t)

    # (1,3) bridge railing top
    t = new_img(16, 16)
    draw_water_frame(t, 0)
    rect(t, 0, 10, 16, 6, WOOD_MID)
    rect(t, 0, 8, 16, 3, WOOD_LIGHT)
    rect(t, 0, 7, 16, 1, OUTLINE)
    for x in [2, 10]:
        rect(t, x, 5, 3, 11, WOOD_HIGH)
        rect(t, x, 5, 3, 1, OUTLINE)
    put_tile(1, 3, t)

    # (2,3) bridge railing bottom
    t = new_img(16, 16)
    draw_water_frame(t, 0)
    rect(t, 0, 0, 16, 6, WOOD_MID)
    rect(t, 0, 5, 16, 3, WOOD_LIGHT)
    rect(t, 0, 8, 16, 1, OUTLINE)
    for x in [2, 10]:
        rect(t, x, 0, 3, 10, WOOD_HIGH)
        rect(t, x, 10, 3, 1, OUTLINE)
    put_tile(2, 3, t)

    # (3,3) wooden fence post
    t = new_img(16, 16)
    draw_grass_base(t, 10)
    rect(t, 6, 3, 4, 11, WOOD_MID)
    rect(t, 7, 3, 2, 10, WOOD_LIGHT)
    rect(t, 6, 2, 4, 1, WOOD_HIGH)
    rect(t, 6, 14, 4, 1, OUTLINE)
    put_tile(3, 3, t)

    # (4,3) fence horizontal
    t = new_img(16, 16)
    draw_grass_base(t, 11)
    rect(t, 0, 6, 16, 2, WOOD_LIGHT)
    rect(t, 0, 10, 16, 2, WOOD_MID)
    for x in [2, 11]:
        rect(t, x, 3, 3, 11, WOOD_MID)
        rect(t, x + 1, 3, 1, 10, WOOD_HIGH)
    put_tile(4, 3, t)

    # (5,3) fence vertical
    t = new_img(16, 16)
    draw_grass_base(t, 12)
    rect(t, 6, 0, 4, 16, WOOD_MID)
    rect(t, 7, 0, 2, 16, WOOD_LIGHT)
    rect(t, 5, 4, 6, 2, WOOD_HIGH)
    rect(t, 5, 11, 6, 2, WOOD_HIGH)
    put_tile(5, 3, t)

    # (6,3) low stone wall
    t = new_img(16, 16)
    draw_grass_base(t, 13)
    rect(t, 0, 4, 16, 10, STONE_MID)
    rect(t, 0, 4, 16, 3, STONE_HIGH)
    rect(t, 0, 13, 16, 2, STONE_DARK)
    for x in [4, 12]:
        rect(t, x, 7, 1, 6, STONE_DARK)
    put_tile(6, 3, t)

    # (7,3) small bush
    t = new_img(16, 16)
    draw_grass_base(t, 14)
    disk(t, 8, 9, 5.5, LEAF_1)
    disk(t, 7, 8, 4.5, LEAF_2)
    disk(t, 9, 7, 3.0, LEAF_3)
    px(t, 5, 8, PINK)
    px(t, 10, 9, YELLOW)
    put_tile(7, 3, t)

    # Row 4: Decor & props on tiles
    # (0,4) pink wildflower cluster
    t = new_img(16, 16)
    draw_grass_base(t, 15)
    for fx, fy in [(4, 6), (10, 5), (7, 11), (12, 11)]:
        px(t, fx, fy + 2, LEAF_1)
        px(t, fx, fy, YELLOW)
        for dx, dy in [(-1, 0), (1, 0), (0, -1), (0, 1)]:
            px(t, fx + dx, fy + dy, PINK)
    put_tile(0, 4, t)

    # (1,4) bluebell cluster
    t = new_img(16, 16)
    draw_grass_base(t, 16)
    for fx, fy in [(5, 5), (10, 6), (6, 11)]:
        px(t, fx, fy + 2, LEAF_1)
        px(t, fx, fy, WHITE)
        for dx, dy in [(-1, 0), (1, 0), (0, -1), (0, 1)]:
            px(t, fx + dx, fy + dy, BLUE)
    put_tile(1, 4, t)

    # (2,4) wheat/tall grass
    t = new_img(16, 16)
    draw_grass_base(t, 17)
    for gx in [3, 6, 9, 12]:
        rect(t, gx, 6, 1, 7, LEAF_2)
        rect(t, gx, 4, 2, 2, YELLOW)
    put_tile(2, 4, t)

    # (3,4) wooden crate
    t = new_img(16, 16)
    draw_grass_base(t, 18)
    rect(t, 2, 3, 12, 11, WOOD_MID)
    rect(t, 3, 4, 10, 9, WOOD_LIGHT)
    rect(t, 2, 3, 12, 1, OUTLINE)
    rect(t, 2, 13, 12, 1, OUTLINE)
    for i in range(8):
        px(t, 4 + i, 4 + i, WOOD_DARK)
    put_tile(3, 4, t)

    # (4,4) mailbox
    t = new_img(16, 16)
    draw_grass_base(t, 19)
    rect(t, 7, 8, 2, 6, WOOD_DARK)
    rect(t, 4, 3, 8, 6, RED_ROOF_1)
    rect(t, 5, 2, 6, 2, RED_ROOF_2)
    rect(t, 5, 5, 6, 2, WHITE)
    put_tile(4, 4, t)

    # (5,4) lamp post base
    t = new_img(16, 16)
    draw_grass_base(t, 20)
    rect(t, 6, 12, 4, 3, STONE_DARK)
    rect(t, 7, 0, 2, 13, OUTLINE)
    put_tile(5, 4, t)

    # (6,4) warm lamp head
    t = new_img(16, 16)
    rect(t, 7, 9, 2, 7, OUTLINE)
    rect(t, 4, 3, 8, 6, OUTLINE)
    rect(t, 5, 4, 6, 4, WARM_GLOW)
    rect(t, 6, 2, 4, 1, STONE_DARK)
    put_tile(6, 4, t)

    # (7,4) slope shadow
    t = new_img(16, 16)
    draw_grass_base(t, 21)
    rect(t, 0, 12, 16, 4, GRASS_DARK)
    put_tile(7, 4, t)

    # Row 5: Station bench, signpost, flower pot, doormat, fence gate, stone steps, pebbles
    for idx in range(2):
        t = new_img(16, 16)
        rect(t, 0, 0, 16, 16, STONE_MID)
        rect(t, 0, 4, 16, 7, WOOD_MID)
        rect(t, 0, 5, 16, 2, WOOD_LIGHT)
        rect(t, 2 if idx == 0 else 11, 11, 2, 4, WOOD_DARK)
        put_tile(idx, 5, t)

    # (2,5) signpost tile
    t = new_img(16, 16)
    draw_grass_base(t, 22)
    rect(t, 7, 8, 2, 6, WOOD_DARK)
    rect(t, 3, 3, 10, 5, WOOD_LIGHT)
    rect(t, 4, 5, 8, 1, WOOD_DARK)
    put_tile(2, 5, t)

    # (3,5) flower pot
    t = new_img(16, 16)
    draw_grass_base(t, 23)
    rect(t, 5, 9, 6, 5, RED_ROOF_1)
    rect(t, 4, 8, 8, 2, RED_ROOF_2)
    disk(t, 8, 6, 3.0, LEAF_2)
    px(t, 7, 5, PINK)
    px(t, 9, 6, YELLOW)
    put_tile(3, 5, t)

    # (4,5) doormat
    t = new_img(16, 16)
    draw_dirt_base(t, 24)
    rect(t, 2, 4, 12, 8, WOOD_LIGHT)
    rect(t, 3, 5, 10, 6, RED_ROOF_2)
    put_tile(4, 5, t)

    # (5,5) fence gate
    t = new_img(16, 16)
    draw_dirt_base(t, 25)
    rect(t, 1, 3, 3, 11, WOOD_DARK)
    rect(t, 12, 3, 3, 11, WOOD_DARK)
    rect(t, 4, 7, 8, 2, WOOD_HIGH)
    put_tile(5, 5, t)

    # (6,5) stone steps
    t = new_img(16, 16)
    rect(t, 0, 0, 16, 16, STONE_MID)
    for y in [2, 7, 12]:
        rect(t, 1, y, 14, 3, STONE_LIGHT)
        rect(t, 1, y + 3, 14, 1, STONE_DARK)
    put_tile(6, 5, t)

    # (7,5) bank corner pebbles
    t = new_img(16, 16)
    draw_grass_base(t, 26)
    for sx, sy in [(3, 4), (9, 6), (5, 11), (11, 12)]:
        rect(t, sx, sy, 3, 2, STONE_LIGHT)
        px(t, sx + 2, sy + 1, STONE_DARK)
    put_tile(7, 5, t)

    save_img(atlas, "assets/tilesets/pastoral_tileset.png")


def build_props() -> None:
    # oak_tree.png (48x64)
    oak = new_img(48, 64)
    rect(oak, 14, 52, 20, 6, SHADOW_SOFT)
    rect(oak, 19, 34, 10, 22, WOOD_DARK)
    rect(oak, 21, 35, 6, 20, WOOD_MID)
    rect(oak, 22, 36, 2, 18, WOOD_LIGHT)
    disk(oak, 24, 24, 18, LEAF_1)
    disk(oak, 16, 26, 11, LEAF_1)
    disk(oak, 32, 26, 11, LEAF_1)
    disk(oak, 24, 20, 15, LEAF_2)
    disk(oak, 17, 22, 9, LEAF_2)
    disk(oak, 31, 22, 9, LEAF_2)
    disk(oak, 22, 15, 10, LEAF_3)
    disk(oak, 29, 17, 7, LEAF_3)
    save_img(oak, "assets/sprites/props/oak_tree.png")

    # cherry_tree.png (48x64)
    cherry = new_img(48, 64)
    rect(cherry, 14, 52, 20, 6, SHADOW_SOFT)
    rect(cherry, 19, 34, 10, 22, WOOD_DARK)
    rect(cherry, 21, 35, 6, 20, WOOD_MID)
    disk(cherry, 24, 24, 18, SAKURA_DARK)
    disk(cherry, 15, 26, 10, SAKURA_DARK)
    disk(cherry, 33, 26, 10, SAKURA_DARK)
    disk(cherry, 24, 20, 15, SAKURA_MID)
    disk(cherry, 17, 21, 8, SAKURA_MID)
    disk(cherry, 31, 21, 8, SAKURA_MID)
    disk(cherry, 22, 14, 10, SAKURA_LIGHT)
    disk(cherry, 28, 16, 7, SAKURA_HIGH)
    for px_, py_ in [(12, 24), (35, 22), (20, 30), (29, 28)]:
        px(cherry, px_, py_, WHITE)
    save_img(cherry, "assets/sprites/props/cherry_tree.png")

    # bush_large.png (32x24)
    bush = new_img(32, 24)
    rect(bush, 4, 18, 24, 4, SHADOW_SOFT)
    disk(bush, 10, 13, 8, LEAF_1)
    disk(bush, 22, 13, 8, LEAF_1)
    disk(bush, 16, 10, 9, LEAF_2)
    disk(bush, 15, 8, 6, LEAF_3)
    for fx, fy in [(9, 11), (18, 8), (23, 13)]:
        px(bush, fx, fy, PINK)
        px(bush, fx + 1, fy, WHITE)
    save_img(bush, "assets/sprites/props/bush_large.png")

    # cottage.png (80x80)
    cot = new_img(80, 80)
    rect(cot, 6, 70, 68, 6, SHADOW_SOFT)
    # Walls
    rect(cot, 10, 38, 60, 34, WALL_CREAM)
    rect(cot, 10, 38, 60, 4, WALL_SHADE)
    rect(cot, 10, 68, 60, 4, STONE_MID)
    # Timber framing
    rect(cot, 10, 38, 3, 34, WOOD_DARK)
    rect(cot, 67, 38, 3, 34, WOOD_DARK)
    rect(cot, 34, 48, 12, 24, WOOD_MID)
    rect(cot, 36, 50, 8, 22, WOOD_LIGHT)
    px(cot, 42, 60, YELLOW)  # doorknob
    # Windows
    for wx in [17, 53]:
        rect(cot, wx, 48, 10, 10, WOOD_DARK)
        rect(cot, wx + 1, 49, 8, 8, WINDOW_BLUE)
        rect(cot, wx + 4, 49, 2, 8, WOOD_LIGHT)
        rect(cot, wx + 1, 52, 8, 2, WOOD_LIGHT)
    # Chimney
    rect(cot, 54, 8, 10, 20, STONE_MID)
    rect(cot, 53, 6, 12, 3, STONE_DARK)
    # Pitched warm terracotta roof
    for ry in range(28):
        inset = max(0, 26 - ry)
        x0 = 4 + inset // 2
        w = 72 - inset
        c = RED_ROOF_1 if ry % 4 == 0 else (RED_ROOF_2 if ry < 18 else RED_ROOF_3)
        rect(cot, x0, 12 + ry, w, 1, c)
    rect(cot, 4, 38, 72, 2, OUTLINE)
    save_img(cot, "assets/sprites/props/cottage.png")

    # station_shelter.png (64x48)
    stn = new_img(64, 48)
    rect(stn, 4, 42, 56, 4, SHADOW_SOFT)
    rect(stn, 8, 18, 48, 24, WALL_SHADE)
    rect(stn, 10, 20, 44, 20, WOOD_DARK)
    for px_ in [8, 22, 40, 52]:
        rect(stn, px_, 16, 4, 28, WOOD_MID)
    # Bench inside shelter
    rect(stn, 15, 32, 34, 4, WOOD_LIGHT)
    # Roof
    rect(stn, 4, 8, 56, 10, RED_ROOF_1)
    rect(stn, 6, 6, 52, 4, RED_ROOF_2)
    rect(stn, 4, 18, 56, 2, OUTLINE)
    # Station board
    rect(stn, 22, 12, 20, 5, CREAM)
    rect(stn, 24, 14, 16, 1, OUTLINE)
    save_img(stn, "assets/sprites/props/station_shelter.png")

    # wooden_bench.png (32x24)
    bench = new_img(32, 24)
    rect(bench, 3, 18, 26, 3, SHADOW_SOFT)
    for lx in [5, 24]:
        rect(bench, lx, 6, 3, 14, WOOD_DARK)
    rect(bench, 3, 7, 26, 4, WOOD_MID)
    rect(bench, 4, 8, 24, 2, WOOD_LIGHT)
    rect(bench, 3, 13, 26, 4, WOOD_HIGH)
    rect(bench, 3, 17, 26, 1, WOOD_DARK)
    save_img(bench, "assets/sprites/props/wooden_bench.png")

    # signpost.png (16x24)
    sign = new_img(16, 24)
    rect(sign, 5, 20, 6, 3, SHADOW_SOFT)
    rect(sign, 7, 10, 2, 12, WOOD_DARK)
    rect(sign, 2, 4, 12, 7, WOOD_MID)
    rect(sign, 3, 5, 10, 5, WOOD_LIGHT)
    rect(sign, 4, 7, 8, 1, WOOD_DARK)
    save_img(sign, "assets/sprites/props/signpost.png")

    # wildflower_pickable.png (16x16)
    flw = new_img(16, 16)
    rect(flw, 5, 13, 6, 2, SHADOW_SOFT)
    rect(flw, 7, 8, 2, 5, LEAF_1)
    px(flw, 5, 10, LEAF_2)
    px(flw, 10, 9, LEAF_2)
    for fx, fy, col in [(8, 5, PINK), (5, 7, YELLOW), (11, 7, BLUE)]:
        for dx, dy in [(-1, 0), (1, 0), (0, -1), (0, 1)]:
            px(flw, fx + dx, fy + dy, col)
        px(flw, fx, fy, WHITE)
    save_img(flw, "assets/sprites/props/wildflower_pickable.png")

    # petal_particle.png (4x4)
    petal = new_img(4, 4)
    px(petal, 1, 0, SAKURA_LIGHT)
    px(petal, 2, 1, SAKURA_MID)
    px(petal, 1, 1, SAKURA_HIGH)
    px(petal, 0, 2, SAKURA_MID)
    px(petal, 1, 2, SAKURA_LIGHT)
    save_img(petal, "assets/sprites/props/petal_particle.png")


def draw_char_frame(img: Image.Image, ox: int, oy: int, direction: int, step: int, gender: str) -> None:
    """Draw a 16x24 pixel character frame at (ox, oy). direction: 0=down,1=up,2=left,3=right."""
    hair_1 = BOY_HAIR_1 if gender == "boy" else GIRL_HAIR_1
    hair_2 = BOY_HAIR_2 if gender == "boy" else GIRL_HAIR_2
    top_1 = BOY_SHIRT_1 if gender == "boy" else GIRL_DRESS_1
    top_2 = BOY_SHIRT_2 if gender == "boy" else GIRL_DRESS_2
    bot_1 = BOY_OVERALL_1 if gender == "boy" else GIRL_APRON

    bob = 1 if step in (1, 3) else 0
    # Shadow
    rect(img, ox + 5, oy + 21, 6, 2, SHADOW_SOFT)

    # Legs / boots
    left_y = oy + 18 - (1 if step == 1 else 0)
    right_y = oy + 18 - (1 if step == 3 else 0)
    if direction in (0, 1):
        rect(img, ox + 5, left_y, 2, 4, BOOT_COLOR)
        rect(img, ox + 9, right_y, 2, 4, BOOT_COLOR)
    else:
        stride = -1 if step == 1 else (1 if step == 3 else 0)
        rect(img, ox + 6 + stride, oy + 18, 2, 4, BOOT_COLOR)
        rect(img, ox + 8 - stride, oy + 18, 2, 4, BOOT_COLOR)

    # Torso
    ty = oy + 12 + bob
    rect(img, ox + 4, ty, 8, 6, top_1)
    rect(img, ox + 5, ty + 1, 6, 4, top_2)
    if gender == "boy":
        rect(img, ox + 5, ty + 3, 6, 3, bot_1)
    else:
        rect(img, ox + 4, ty + 4, 8, 3, top_1)
        rect(img, ox + 6, ty + 3, 4, 3, bot_1)

    # Arms
    arm_off = 1 if step == 1 else (-1 if step == 3 else 0)
    if direction in (0, 1):
        rect(img, ox + 3, ty + 1 + arm_off, 1, 4, SKIN_1)
        rect(img, ox + 12, ty + 1 - arm_off, 1, 4, SKIN_1)
    else:
        rect(img, ox + 7, ty + 1, 2, 4, SKIN_1)

    # Head
    hy = oy + 3 + bob
    rect(img, ox + 4, hy, 8, 9, hair_1)
    rect(img, ox + 5, hy + 1, 6, 2, hair_2)
    if direction == 0:  # down
        rect(img, ox + 5, hy + 3, 6, 6, SKIN_1)
        px(img, ox + 6, hy + 5, OUTLINE)
        px(img, ox + 9, hy + 5, OUTLINE)
        px(img, ox + 5, hy + 7, PINK)
        px(img, ox + 10, hy + 7, PINK)
    elif direction == 1:  # up
        rect(img, ox + 4, hy + 2, 8, 7, hair_1)
        rect(img, ox + 5, hy + 2, 6, 4, hair_2)
    elif direction == 2:  # left
        rect(img, ox + 4, hy + 3, 4, 6, SKIN_1)
        px(img, ox + 5, hy + 5, OUTLINE)
        rect(img, ox + 8, hy + 2, 4, 7, hair_1)
    else:  # right
        rect(img, ox + 8, hy + 3, 4, 6, SKIN_1)
        px(img, ox + 10, hy + 5, OUTLINE)
        rect(img, ox + 4, hy + 2, 4, 7, hair_1)

    if gender == "girl":
        # Hair ribbon / side locks
        rect(img, ox + 4, hy + 1, 2, 2, PINK)
        if direction != 1:
            px(img, ox + 4, hy + 8, hair_1)
            px(img, ox + 11, hy + 8, hair_1)


def draw_portrait(gender: str) -> Image.Image:
    p = new_img(48, 48)
    bg = (232, 240, 224, 255) if gender == "boy" else (248, 232, 234, 255)
    rect(p, 0, 0, 48, 48, bg)
    rect(p, 0, 0, 48, 2, WOOD_MID)
    rect(p, 0, 46, 48, 2, WOOD_MID)
    rect(p, 0, 0, 2, 48, WOOD_MID)
    rect(p, 46, 0, 2, 48, WOOD_MID)

    hair_1 = BOY_HAIR_1 if gender == "boy" else GIRL_HAIR_1
    hair_2 = BOY_HAIR_2 if gender == "boy" else GIRL_HAIR_2
    top_1 = BOY_SHIRT_1 if gender == "boy" else GIRL_DRESS_1
    top_2 = BOY_SHIRT_2 if gender == "boy" else GIRL_DRESS_2

    # Shoulders
    rect(p, 10, 32, 28, 14, top_1)
    rect(p, 14, 34, 20, 12, top_2)
    rect(p, 20, 28, 8, 6, SKIN_2)
    # Hair back
    disk(p, 24, 18, 13, hair_1)
    if gender == "girl":
        rect(p, 11, 18, 6, 20, hair_1)
        rect(p, 31, 18, 6, 20, hair_1)
    # Face
    disk(p, 24, 21, 9.5, SKIN_1)
    # Hair bangs
    rect(p, 14, 9, 20, 6, hair_1)
    rect(p, 16, 10, 16, 4, hair_2)
    rect(p, 15, 15, 4, 3, hair_1)
    rect(p, 29, 15, 4, 3, hair_1)
    # Eyes & blush
    rect(p, 18, 20, 3, 3, OUTLINE)
    rect(p, 27, 20, 3, 3, OUTLINE)
    px(p, 19, 20, WHITE)
    px(p, 28, 20, WHITE)
    rect(p, 16, 24, 3, 2, PINK)
    rect(p, 29, 24, 3, 2, PINK)
    rect(p, 22, 26, 4, 1, RED_ROOF_2)
    if gender == "girl":
        rect(p, 12, 10, 5, 4, PINK)
        px(p, 14, 11, WHITE)
    return p


def build_characters() -> None:
    for gender in ("boy", "girl"):
        sheet = new_img(64, 96)
        for d in range(4):
            for s in range(4):
                draw_char_frame(sheet, s * 16, d * 24, d, s, gender)
        save_img(sheet, f"assets/sprites/characters/{gender}_sheet.png")
        save_img(draw_portrait(gender), f"assets/sprites/characters/{gender}_portrait.png")


def build_ui() -> None:
    # panel_9patch.png (24x24)
    panel = new_img(24, 24)
    rect(panel, 0, 0, 24, 24, OUTLINE)
    rect(panel, 1, 1, 22, 22, WOOD_MID)
    rect(panel, 2, 2, 20, 20, WOOD_HIGH)
    rect(panel, 3, 3, 18, 18, CREAM)
    save_img(panel, "assets/ui/panel_9patch.png")

    # heart_icon.png (16x16)
    heart = new_img(16, 16)
    coords = [
        "....xxx..xxx....",
        "...xRRRxxRRRx...",
        "..xRRRRRRRRRRx..",
        "..xRWRRRRRRRRx..",
        "..xRRRRRRRRRRx..",
        "..xRRRRRRRRRRx..",
        "...xRRRRRRRRx...",
        "....xRRRRRRx....",
        ".....xRRRRx.....",
        "......xRRx......",
        ".......xx.......",
    ]
    for y, row in enumerate(coords, start=2):
        for x, ch in enumerate(row):
            if ch == "x":
                px(heart, x, y, OUTLINE)
            elif ch == "R":
                px(heart, x, y, RED_ROOF_2)
            elif ch == "W":
                px(heart, x, y, SAKURA_HIGH)
    save_img(heart, "assets/ui/heart_icon.png")

    # flower_icon.png (16x16)
    flower = new_img(16, 16)
    disk(flower, 8, 4, 2.2, PINK)
    disk(flower, 5, 7, 2.2, PINK)
    disk(flower, 11, 7, 2.2, PINK)
    disk(flower, 6, 10, 2.2, PINK)
    disk(flower, 10, 10, 2.2, PINK)
    disk(flower, 8, 7, 2.0, YELLOW)
    rect(flower, 7, 11, 2, 4, LEAF_1)
    save_img(flower, "assets/ui/flower_icon.png")

    # title_backdrop.png (320x180)
    bg = new_img(320, 180)
    # Warm sky gradient bands (crisp pixel bands)
    sky_bands = [
        (0, 35, (164, 212, 236, 255)),
        (35, 70, (194, 228, 240, 255)),
        (70, 102, (236, 238, 214, 255)),
        (102, 124, (248, 226, 194, 255)),
    ]
    for y0, y1, col in sky_bands:
        rect(bg, 0, y0, 320, y1 - y0, col)
    # Sun glow
    disk(bg, 250, 48, 18, (255, 244, 198, 255))
    disk(bg, 250, 48, 12, (255, 250, 224, 255))
    # Fluffy clouds
    for cx, cy in [(60, 34), (145, 26), (220, 58)]:
        disk(bg, cx, cy, 10, WHITE)
        disk(bg, cx + 10, cy + 2, 8, WHITE)
        disk(bg, cx - 10, cy + 3, 7, WHITE)
    # Distant hills
    for x in range(320):
        h1 = int(96 + 10 * math.sin(x * 0.02))
        rect(bg, x, h1, 1, 180 - h1, (148, 186, 152, 255))
        h2 = int(112 + 8 * math.cos(x * 0.025 + 1.1))
        rect(bg, x, h2, 1, 180 - h2, GRASS_2)
    # Foreground meadow & dirt path
    rect(bg, 0, 124, 320, 56, GRASS_1)
    for y in range(124, 180):
        t = (y - 124) / 56.0
        px_center = int(160 - 45 * math.sin(t * 1.4))
        w = int(14 + 34 * t)
        rect(bg, px_center - w // 2, y, w, 1, DIRT_1)
    # Little distant cottage & cherry trees on horizon
    rect(bg, 218, 106, 24, 16, WALL_CREAM)
    rect(bg, 215, 100, 30, 7, RED_ROOF_2)
    rect(bg, 227, 113, 5, 9, WOOD_MID)
    for tx, ty in [(38, 112), (72, 118), (275, 116)]:
        rect(bg, tx - 2, ty, 4, 14, WOOD_DARK)
        disk(bg, tx, ty - 4, 12, SAKURA_MID)
        disk(bg, tx - 3, ty - 7, 7, SAKURA_LIGHT)
    # Scattered foreground flowers
    for fx, fy, col in [(25, 145, WHITE), (48, 162, YELLOW), (92, 150, PINK), (242, 155, WHITE), (286, 146, PINK), (264, 166, YELLOW)]:
        px(bg, fx, fy, col)
        px(bg, fx + 1, fy, col)
        px(bg, fx, fy + 1, LEAF_2)
    save_img(bg, "assets/ui/title_backdrop.png")


def main() -> None:
    build_tileset()
    build_props()
    build_characters()
    build_ui()
    print("Generated all 18 pixel art assets successfully.")


if __name__ == "__main__":
    main()
