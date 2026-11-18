#!/usr/bin/env python3
"""Deterministic Stardew-style Pixel UI, Wooden Plaque Title Logo, Status Icon Atlas,
and 8-Frame Walk + 4-Frame Breathing Idle Character Sprite Sheet Generator.

Pure Python + Pillow (no external network API, 100% deterministic & idempotent).
"""

from __future__ import annotations

import math
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
UI_DIR = ROOT / "assets" / "ui"
CHAR_DIR = ROOT / "assets" / "sprites" / "characters"

OUTLINE = (62, 43, 38, 255)       # #3E2B26 deep warm walnut outline
SHADOW_DROP = (58, 32, 22, 255)   # #3A2016 3D drop shadow

# Wood & parchment palette
WOOD_DARK = (90, 52, 30, 255)
WOOD_MID = (154, 96, 52, 255)
WOOD_BASE = (184, 118, 62, 255)
WOOD_LIGHT = (218, 156, 92, 255)
WOOD_HI = (242, 194, 124, 255)
WOOD_FACE_D = (96, 56, 33, 255)
WOOD_FACE_M = (114, 68, 40, 255)

PARCH_BG = (247, 235, 210, 255)   # #F7EBD2
PARCH_EDGE = (234, 216, 182, 255)
SLOT_BG = (223, 201, 163, 255)    # #DFC9A3
SLOT_SHADE = (181, 150, 107, 255) # #B5966B
SLOT_DARK = (140, 108, 72, 255)
SLOT_HI = (252, 243, 222, 255)

BRASS_DARK = (148, 98, 34, 255)
BRASS_MID = (224, 174, 68, 255)
BRASS_HI = (255, 242, 168, 255)


def add_1px_outline(img: Image.Image, outline_col: tuple[int, int, int, int] = OUTLINE) -> Image.Image:
    out = img.copy()
    w, h = out.size
    px = out.load()
    to_set: list[tuple[int, int]] = []
    for y in range(h):
        for x in range(w):
            if px[x, y][3] == 0:
                for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h and px[nx, ny][3] >= 200:
                        to_set.append((x, y))
                        break
    for x, y in to_set:
        px[x, y] = outline_col
    return out


# ---------------------------------------------------------------------------
# 1. Carved Wood Frame, Recessed Slot & Wood Button 9-Slice Textures
# ---------------------------------------------------------------------------

def build_9slices() -> None:
    UI_DIR.mkdir(parents=True, exist_ok=True)

    # A) hud_wood_frame_9slice.png (24x24, patch_margin = 6)
    w, h = 24, 24
    frame = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = frame.load()
    for y in range(h):
        for x in range(w):
            # Rounded pixel corners (cut extreme 4 corners)
            if (x in (0, w - 1) and y in (0, h - 1)):
                continue
            dist = min(x, y, w - 1 - x, h - 1 - y)
            if dist == 0:
                px[x, y] = OUTLINE
            elif dist == 1:
                px[x, y] = WOOD_DARK if (x == w - 2 or y == h - 2) else WOOD_LIGHT
            elif dist in (2, 3):
                if y <= 3 and x < w - 3:
                    px[x, y] = WOOD_HI if dist == 2 else WOOD_LIGHT
                elif x <= 3 and y < h - 3:
                    px[x, y] = WOOD_LIGHT if dist == 2 else WOOD_BASE
                elif y >= h - 4 or x >= w - 4:
                    px[x, y] = WOOD_MID if dist == 3 else WOOD_DARK
                else:
                    px[x, y] = WOOD_BASE
            elif dist == 4:
                px[x, y] = OUTLINE
            elif dist == 5:
                px[x, y] = PARCH_EDGE if (y == 5 or x == 5) else (252, 244, 226, 255)
            else:
                px[x, y] = PARCH_BG

    # Corner 2x2 brass rivets at (2,2), (20,2), (2,20), (20,20)
    for rx, ry in [(2, 2), (w - 4, 2), (2, h - 4), (w - 4, h - 4)]:
        px[rx, ry] = BRASS_HI
        px[rx + 1, ry] = BRASS_MID
        px[rx, ry + 1] = BRASS_MID
        px[rx + 1, ry + 1] = BRASS_DARK
    # Ensure corner outline continuity at cut corners
    for cx, cy in [(1, 0), (0, 1), (w - 2, 0), (w - 1, 1), (0, h - 2), (1, h - 1), (w - 1, h - 2), (w - 2, h - 1)]:
        px[cx, cy] = OUTLINE

    frame.save(UI_DIR / "hud_wood_frame_9slice.png", "PNG")

    # B) hud_recess_slot_9slice.png (18x18, patch_margin = 4)
    sw, sh = 18, 18
    slot = Image.new("RGBA", (sw, sh), (0, 0, 0, 0))
    spx = slot.load()
    for y in range(sh):
        for x in range(sw):
            if x in (0, sw - 1) and y in (0, sh - 1):
                continue
            if x == 0 or y == 0:
                spx[x, y] = SLOT_DARK
            elif x == sw - 1 or y == sh - 1:
                spx[x, y] = SLOT_HI
            elif y in (1, 2):
                spx[x, y] = SLOT_SHADE
            elif x == 1:
                spx[x, y] = SLOT_SHADE
            elif y == sh - 2 or x == sw - 2:
                spx[x, y] = (234, 215, 180, 255)
            else:
                spx[x, y] = SLOT_BG
    for cx, cy in [(1, 0), (0, 1), (sw - 2, 0), (sw - 1, 1), (0, sh - 2), (1, sh - 1)]:
        spx[cx, cy] = SLOT_DARK
    for cx, cy in [(sw - 1, sh - 2), (sw - 2, sh - 1)]:
        spx[cx, cy] = SLOT_HI
    slot.save(UI_DIR / "hud_recess_slot_9slice.png", "PNG")

    # C) Wood buttons: normal, hover, pressed (24x24, patch_margin = 6)
    button_specs = [
        ("wood_button_normal_9slice.png", (230, 174, 106, 255), (188, 124, 66, 255), (154, 94, 48, 255), (112, 64, 34, 255), 0),
        ("wood_button_hover_9slice.png",  (252, 212, 134, 255), (214, 148, 80, 255), (178, 114, 58, 255), (132, 78, 40, 255), 0),
        ("wood_button_pressed_9slice.png", (128, 78, 44, 255),  (156, 98, 52, 255),  (174, 114, 62, 255), (198, 138, 80, 255), 1),
    ]
    for fname, c_top, c_body, c_side, c_bot, y_off in button_specs:
        btn = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
        bpx = btn.load()
        for y in range(y_off, 24):
            for x in range(24):
                if (x in (0, 23) and y in (y_off, 23)):
                    continue
                if x == 0 or x == 23 or y == y_off or y == 23:
                    bpx[x, y] = OUTLINE
                elif y == y_off + 1:
                    bpx[x, y] = c_top
                elif y == y_off + 2:
                    bpx[x, y] = c_top if x < 21 else c_side
                elif y >= 21:
                    bpx[x, y] = c_bot
                elif x in (1, 2):
                    bpx[x, y] = c_top if y_off == 0 else c_side
                elif x in (21, 22):
                    bpx[x, y] = c_bot if y_off == 0 else c_side
                else:
                    bpx[x, y] = c_body
        for cx, cy in [(1, y_off), (0, y_off + 1), (22, y_off), (23, y_off + 1), (0, 22), (1, 23), (23, 22), (22, 23)]:
            bpx[cx, cy] = OUTLINE
        # Tiny corner pins
        pin_col = BRASS_HI if "hover" in fname else BRASS_MID
        for rx, ry in [(3, y_off + 3), (20, y_off + 3), (3, 20), (20, 20)]:
            bpx[rx, ry] = pin_col
        btn.save(UI_DIR / fname, "PNG")


# ---------------------------------------------------------------------------
# 2. Title Wooden Plaque Logo (320x112)
# ---------------------------------------------------------------------------

GLYPHS_9X13: dict[str, list[str]] = {
    "C": [
        "  #####  ",
        " ####### ",
        "###   ###",
        "###     #",
        "###      ",
        "###      ",
        "###      ",
        "###      ",
        "###      ",
        "###     #",
        "###   ###",
        " ####### ",
        "  #####  ",
    ],
    "O": [
        "  #####  ",
        " ####### ",
        "###   ###",
        "###   ###",
        "###   ###",
        "###   ###",
        "###   ###",
        "###   ###",
        "###   ###",
        "###   ###",
        "###   ###",
        " ####### ",
        "  #####  ",
    ],
    "Z": [
        "#########",
        "#########",
        "#    ### ",
        "    ###  ",
        "   ###   ",
        "   ###   ",
        "  ###    ",
        "  ###    ",
        " ###     ",
        " ###     ",
        "###    # ",
        "#########",
        "#########",
    ],
    "Y": [
        "###   ###",
        "###   ###",
        "###   ###",
        " ### ### ",
        " ### ### ",
        "  #####  ",
        "   ###   ",
        "   ###   ",
        "   ###   ",
        "   ###   ",
        "   ###   ",
        "  #####  ",
        "  #####  ",
    ],
    "N": [
        "###   ###",
        "####  ###",
        "####  ###",
        "##### ###",
        "##### ###",
        "#########",
        "### #####",
        "### #####",
        "###  ####",
        "###  ####",
        "###   ###",
        "###   ###",
        "###   ###",
    ],
    "E": [
        "#########",
        "#########",
        "###     #",
        "###      ",
        "###      ",
        "#######  ",
        "#######  ",
        "###      ",
        "###      ",
        "###      ",
        "###     #",
        "#########",
        "#########",
    ],
}


def _draw_blossom(px, cx: int, cy: int, w: int, h: int, pink_main, pink_hi) -> None:
    petals = [(-2, -1), (-1, -2), (1, -2), (2, -1), (-2, 1), (2, 1), (-1, 2), (1, 2), (0, -2), (0, 2), (-2, 0), (2, 0), (-1, -1), (1, -1), (-1, 1), (1, 1)]
    for dx, dy in petals:
        x, y = cx + dx, cy + dy
        if 0 <= x < w and 0 <= y < h:
            px[x, y] = pink_hi if dy < 0 else pink_main
    if 0 <= cx < w and 0 <= cy < h:
        px[cx, cy] = (252, 214, 88, 255)


def _draw_leaf(px, cx: int, cy: int, dx_dir: int, dy_dir: int, w: int, h: int) -> None:
    g_hi = (162, 218, 114, 255)
    g_mid = (112, 180, 78, 255)
    g_dk = (74, 134, 58, 255)
    for step in range(6):
        lx = cx + dx_dir * step
        ly = cy + dy_dir * (step // 2)
        for ox in range(-1, 2):
            for oy in range(-1, 2):
                if step in (0, 5) and (ox != 0 and oy != 0):
                    continue
                x, y = lx + ox, ly + oy
                if 0 <= x < w and 0 <= y < h:
                    px[x, y] = g_hi if oy < 0 else (g_dk if oy > 0 else g_mid)


def build_title_logo() -> None:
    w, h = 320, 112
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = img.load()

    # Main carved oak board (x = 18..301, y = 14..84)
    x0, y0, x1, y1 = 18, 14, 301, 84
    # Drop shadow under board
    for y in range(y0 + 3, y1 + 4):
        for x in range(x0 + 2, x1 + 3):
            if (x in (x0 + 2, x1 + 2) and y in (y0 + 3, y1 + 3)):
                continue
            px[x, y] = (36, 20, 14, 155)

    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            # Decorative notched corners
            in_corner = (x - x0 + y - y0 < 4) or (x1 - x + y - y0 < 4) or (x - x0 + y1 - y < 4) or (x1 - x + y1 - y < 4)
            if in_corner:
                continue
            on_edge = (
                x in (x0, x1) or y in (y0, y1)
                or (x - x0 + y - y0 == 4) or (x1 - x + y - y0 == 4)
                or (x - x0 + y1 - y == 4) or (x1 - x + y1 - y == 4)
            )
            if on_edge:
                px[x, y] = OUTLINE
                continue
            # Outer oak bevel frame (thickness 6px)
            d = min(x - x0, x1 - x, y - y0, y1 - y)
            if d <= 5:
                if y - y0 <= 2:
                    col = WOOD_HI if d == 1 else WOOD_LIGHT
                elif y1 - y <= 2:
                    col = WOOD_DARK
                elif x - x0 <= 2:
                    col = WOOD_LIGHT
                elif x1 - x <= 2:
                    col = WOOD_MID
                else:
                    # Subtle horizontal oak grain
                    grain = ((x // 9 + y * 3) % 7 == 0)
                    col = WOOD_LIGHT if grain else WOOD_BASE
                px[x, y] = col
            elif d == 6:
                px[x, y] = OUTLINE
            elif d == 7:
                px[x, y] = (76, 42, 24, 255) if (y - y0 < 12 or x - x0 < 12) else (142, 88, 48, 255)
            else:
                # Warm dark walnut face with subtle plank lines & woodgrain
                plank_sep = (y in (38, 61))
                grain = ((x // 14 + y * 5) % 11 == 0)
                if plank_sep:
                    px[x, y] = (80, 46, 26, 255)
                elif grain:
                    px[x, y] = (124, 76, 44, 255)
                else:
                    px[x, y] = WOOD_FACE_M if ((y // 23) % 2 == 0) else WOOD_FACE_D

    # Four brass corner rivets on the oak rim
    for rx, ry in [(26, 21), (290, 21), (26, 74), (290, 74)]:
        for dy in range(-2, 3):
            for dx in range(-2, 3):
                if abs(dx) == 2 and abs(dy) == 2:
                    continue
                if abs(dx) == 2 or abs(dy) == 2:
                    px[rx + dx, ry + dy] = OUTLINE
                elif dx <= 0 and dy <= 0:
                    px[rx + dx, ry + dy] = BRASS_HI
                elif dx > 0 and dy > 0:
                    px[rx + dx, ry + dy] = BRASS_DARK
                else:
                    px[rx + dx, ry + dy] = BRASS_MID

    # Hanging bottom wooden sub-plaque (x = 78..241, y = 85..109) with brass chains
    for cx in [100, 219]:
        for cy in range(81, 88):
            px[cx - 1, cy] = OUTLINE
            px[cx, cy] = BRASS_HI if cy % 2 == 0 else BRASS_MID
            px[cx + 1, cy] = BRASS_DARK
            px[cx + 2, cy] = OUTLINE

    # Subtle drop shadow under sub-plaque
    sx0, sy0, sx1, sy1 = 78, 86, 241, 109
    for y in range(sy0 + 2, sy1 + 3):
        for x in range(sx0 + 2, sx1 + 2):
            if y < h and x < w:
                px[x, y] = (36, 20, 14, 130)

    for y in range(sy0, sy1 + 1):
        for x in range(sx0, sx1 + 1):
            if (x in (sx0, sx1) and y in (sy0, sy1)):
                continue
            if x in (sx0, sx1) or y in (sy0, sy1):
                px[x, y] = OUTLINE
            elif y == sy0 + 1:
                px[x, y] = WOOD_HI
            elif y == sy1 - 1:
                px[x, y] = WOOD_DARK
            elif x in (sx0 + 1, sx0 + 2, sx1 - 1, sx1 - 2) or y in (sy0 + 2, sy1 - 2):
                px[x, y] = WOOD_BASE
            elif y == sy0 + 3:
                px[x, y] = SLOT_SHADE
            else:
                px[x, y] = (246, 232, 204, 255)
    for cx, cy in [(sx0 + 1, sy0), (sx0, sy0 + 1), (sx1 - 1, sy0), (sx1, sy0 + 1), (sx0, sy1 - 1), (sx0 + 1, sy1), (sx1, sy1 - 1), (sx1 - 1, sy1)]:
        px[cx, cy] = OUTLINE

    # Delicate left/right brass & sprout pins at plaque ends (center kept clean for "且行且珍惜")
    for ex, dir_s in [(87, 1), (232, -1)]:
        px[ex, 97] = BRASS_HI
        px[ex + dir_s, 97] = BRASS_MID
        px[ex, 98] = BRASS_DARK
        px[ex + dir_s * 3, 97] = (126, 174, 82, 255)
        px[ex + dir_s * 4, 96] = (162, 212, 110, 255)
        px[ex + dir_s * 4, 98] = (92, 146, 64, 255)
    # Hand-crafted 3x scale bold pixel lettering "COZY ZONE" on main plaque
    text = "COZY ZONE"
    scale = 3  # 9*3=27px wide, 13*3=39px tall!
    char_adv = 9 * scale + 3
    space_adv = 12
    total_w = sum(space_adv if ch == " " else char_adv for ch in text) - 3
    start_x = (w - total_w) // 2
    start_y = 30

    letter_mask = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    lpx = letter_mask.load()
    cur_x = start_x
    for ch in text:
        if ch == " ":
            cur_x += space_adv
            continue
        glyph = GLYPHS_9X13[ch]
        for gy, row_str in enumerate(glyph):
            for gx, cell in enumerate(row_str):
                if cell != "#":
                    continue
                for sy in range(scale):
                    for sx in range(scale):
                        py = start_y + gy * scale + sy
                        px_x = cur_x + gx * scale + sx
                        # Vertical warm cream -> honey gold -> amber gradient
                        rel_y = (gy * scale + sy) / float(13 * scale - 1)
                        if rel_y < 0.22:
                            col = (255, 251, 234, 255)
                        elif rel_y < 0.58:
                            col = (255, 244, 208, 255)  # #FFF6DC warm cream
                        elif rel_y < 0.82:
                            col = (248, 212, 128, 255)
                        else:
                            col = (226, 166, 78, 255)   # amber lower bevel
                        lpx[px_x, py] = col
        cur_x += char_adv

    # Cute sprout leaf growing out of top of 'O' in COZY
    sprout_x = start_x + char_adv + 13
    sprout_y = start_y - 2
    for step in range(5):
        lpx[sprout_x, sprout_y - step] = (118, 188, 82, 255)
    _draw_leaf(lpx, sprout_x - 1, sprout_y - 5, -1, -1, w, h)
    _draw_leaf(lpx, sprout_x + 1, sprout_y - 4, 1, -1, w, h)

    # 2px 3D drop shadow (#3A2016) + 1px crisp dark outline around letters
    outlined_letters = add_1px_outline(letter_mask, OUTLINE)
    olpx = outlined_letters.load()
    for y in range(h - 3):
        for x in range(w - 3):
            if olpx[x, y][3] > 0:
                if px[x + 2, y + 2][3] > 0:
                    px[x + 2, y + 2] = SHADOW_DROP
                if px[x + 1, y + 2][3] > 0:
                    px[x + 1, y + 2] = SHADOW_DROP
    img = Image.alpha_composite(img, outlined_letters)

    # Cascading ivy vines, leaves & pink sakura blossoms on top-left and top-right corners
    garland = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gpx = garland.load()
    for bx, by, dx_d in [(28, 14, 1), (42, 11, 1), (58, 13, 1), (20, 26, 1), (292, 14, -1), (278, 11, -1), (262, 13, -1), (300, 26, -1)]:
        _draw_leaf(gpx, bx, by, dx_d, 1, w, h)
        _draw_leaf(gpx, bx - dx_d * 3, by + 2, -dx_d, 1, w, h)
    for sx, sy in [(34, 13), (50, 11), (22, 22), (286, 13), (270, 11), (298, 22)]:
        _draw_blossom(gpx, sx, sy, w, h, (248, 158, 184, 255), (255, 226, 236, 255))
    # Golden wheat ears flanking lower corners
    for side_x, dir_s in [(42, 1), (278, -1)]:
        for k in range(10):
            wx = side_x + dir_s * k * 2
            wy = 82 - (k // 3)
            gpx[wx, wy] = (246, 206, 88, 255)
            gpx[wx, wy + 1] = (218, 162, 58, 255)
            gpx[wx + dir_s, wy - 1] = (255, 232, 138, 255)

    garland = add_1px_outline(garland, OUTLINE)
    img = Image.alpha_composite(img, garland)
    img.save(UI_DIR / "title_logo.png", "PNG")


# ---------------------------------------------------------------------------
# 3. Calendar Weather & Season/Luck Status Icons (96x32, 16x16 x 6 cols x 2 rows)
# ---------------------------------------------------------------------------

def _make_icon_cell(draw_fn) -> Image.Image:
    cell = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    px = cell.load()
    draw_fn(px)
    return add_1px_outline(cell, OUTLINE)


def build_status_icons() -> None:
    atlas = Image.new("RGBA", (96, 32), (0, 0, 0, 0))

    # Row 0: WEATHERS = ["sunny", "overcast", "rainy", "thunderstorm", "light_snow", "heavy_snow"]
    def ic_sunny(px):
        for y in range(5, 11):
            for x in range(5, 11):
                if (x - 7.5) ** 2 + (y - 7.5) ** 2 <= 9.5:
                    px[x, y] = (255, 242, 156, 255) if (x + y < 15) else (246, 186, 58, 255)
        for rx, ry in [(7, 2), (8, 2), (7, 13), (8, 13), (2, 7), (2, 8), (13, 7), (13, 8), (3, 3), (12, 3), (3, 12), (12, 12)]:
            px[rx, ry] = (252, 204, 72, 255)

    def _cloud_body(px, top_c, mid_c, bot_c, y_shift: int = 0):
        blobs = [(6, 7 + y_shift, 3.2), (10, 6 + y_shift, 3.6), (8, 8 + y_shift, 3.5), (11, 8 + y_shift, 2.6)]
        for y in range(2, 14):
            for x in range(2, 14):
                if any((x - bx) ** 2 + (y - by) ** 2 <= r * r for bx, by, r in blobs):
                    if y <= 5 + y_shift:
                        px[x, y] = top_c
                    elif y >= 9 + y_shift:
                        px[x, y] = bot_c
                    else:
                        px[x, y] = mid_c

    def ic_overcast(px):
        _cloud_body(px, (248, 250, 252, 255), (214, 222, 232, 255), (168, 180, 196, 255), 1)

    def ic_rainy(px):
        _cloud_body(px, (218, 228, 240, 255), (166, 184, 206, 255), (124, 144, 172, 255), -1)
        for rx, ry in [(5, 11), (4, 12), (8, 11), (7, 12), (11, 11), (10, 12)]:
            px[rx, ry] = (108, 198, 248, 255)

    def ic_thunder(px):
        _cloud_body(px, (152, 162, 182, 255), (108, 118, 140, 255), (78, 86, 108, 255), -1)
        for bx, by in [(8, 9), (7, 10), (8, 10), (9, 11), (8, 12), (7, 13)]:
            px[bx, by] = (255, 228, 78, 255)

    def ic_light_snow(px):
        _cloud_body(px, (236, 244, 252, 255), (196, 214, 232, 255), (158, 182, 206, 255), -1)
        for sx, sy in [(5, 12), (9, 11), (11, 13)]:
            px[sx, sy] = (238, 250, 255, 255)

    def ic_heavy_snow(px):
        for cx, cy in [(6, 6), (10, 10)]:
            for d in range(-3, 4):
                if 1 <= cx + d < 15 and 1 <= cy < 15:
                    px[cx + d, cy] = (236, 248, 255, 255)
                if 1 <= cx < 15 and 1 <= cy + d < 15:
                    px[cx, cy + d] = (236, 248, 255, 255)
            for dx, dy in [(-2, -2), (2, -2), (-2, 2), (2, 2)]:
                px[cx + dx, cy + dy] = (168, 220, 250, 255)

    row0 = [ic_sunny, ic_overcast, ic_rainy, ic_thunder, ic_light_snow, ic_heavy_snow]
    for i, fn in enumerate(row0):
        atlas.paste(_make_icon_cell(fn), (i * 16, 0))

    # Row 1: spring, summer, autumn, winter, luck_good, luck_neutral_or_bad
    def ic_spring(px):
        _draw_blossom(px, 8, 8, 16, 16, (250, 154, 184, 255), (255, 218, 232, 255))
        for dx, dy in [(-3, -1), (3, -1), (-1, -3), (1, -3), (-3, 1), (3, 1), (-1, 3), (1, 3)]:
            px[8 + dx, 8 + dy] = (246, 136, 170, 255)

    def ic_summer(px):
        for y in range(2, 14):
            for x in range(2, 14):
                d2 = (x - 7.5) ** 2 + (y - 7.5) ** 2
                if d2 <= 5.0:
                    px[x, y] = (128, 72, 36, 255) if (x + y) % 2 == 0 else (98, 52, 26, 255)
                elif d2 <= 21.0:
                    px[x, y] = (255, 218, 68, 255) if y < 8 else (242, 174, 42, 255)

    def ic_autumn(px):
        pts = [
            (8, 2), (7, 3), (8, 3), (9, 3),
            (4, 5), (5, 5), (7, 4), (8, 4), (9, 4), (11, 5), (12, 5),
            (3, 6), (5, 6), (6, 6), (7, 6), (8, 6), (9, 6), (10, 6), (11, 6), (13, 6),
            (5, 7), (6, 7), (7, 7), (8, 7), (9, 7), (10, 7), (11, 7),
            (4, 8), (6, 8), (7, 8), (8, 8), (9, 8), (10, 8), (12, 8),
            (6, 9), (7, 9), (8, 9), (9, 9), (10, 9),
            (7, 10), (8, 10), (9, 10),
        ]
        for x, y in pts:
            px[x, y] = (248, 142, 56, 255) if y <= 6 else (222, 76, 42, 255)
        for y in range(11, 14):
            px[8, y] = (138, 76, 42, 255)

    def ic_winter(px):
        for d in range(-5, 6):
            px[8 + d, 8] = (224, 246, 255, 255)
            px[8, 8 + d] = (224, 246, 255, 255)
        for d in range(-3, 4):
            px[8 + d, 8 + d] = (164, 220, 252, 255)
            px[8 + d, 8 - d] = (164, 220, 252, 255)

    def ic_luck_good(px):
        # 4-leaf clover + golden sparkle center
        leaves = [(6, 6), (10, 6), (6, 10), (10, 10)]
        for lx, ly in leaves:
            for dy in range(-2, 2):
                for dx in range(-2, 2):
                    if abs(dx) == 2 and abs(dy) == 2:
                        continue
                    px[lx + dx, ly + dy] = (138, 226, 92, 255) if dy < 0 else (84, 182, 62, 255)
        px[8, 8] = (255, 236, 112, 255)
        px[8, 12] = (74, 152, 54, 255)
        px[9, 13] = (74, 152, 54, 255)

    def ic_luck_neutral(px):
        # Calm star / crystal charm
        for y in range(3, 13):
            for x in range(3, 13):
                if abs(x - 8) + abs(y - 8) <= 4:
                    px[x, y] = (226, 208, 252, 255) if (x + y < 16) else (176, 142, 232, 255)
        px[8, 7] = (255, 250, 255, 255)

    row1 = [ic_spring, ic_summer, ic_autumn, ic_winter, ic_luck_good, ic_luck_neutral]
    for i, fn in enumerate(row1):
        atlas.paste(_make_icon_cell(fn), (i * 16, 16))

    atlas.save(UI_DIR / "hud_status_icons.png", "PNG")


# ---------------------------------------------------------------------------
# 4. 8-Frame Stardew Walk + 4-Frame Breathing Idle Character Sheet Synthesizer
# ---------------------------------------------------------------------------

CHAR_CONFIG = {
    "boy":            {"skirt": False, "leg_y": 50, "neck_y": 36},
    "girl":           {"skirt": True,  "leg_y": 53, "neck_y": 37},
    "station_master": {"skirt": False, "leg_y": 50, "neck_y": 36},
    "painter":        {"skirt": False, "leg_y": 50, "neck_y": 35},
    "florist":        {"skirt": True,  "leg_y": 53, "neck_y": 36},
    "grandma":        {"skirt": True,  "leg_y": 54, "neck_y": 35},
}


def _tint(col: tuple[int, int, int, int], factor: float) -> tuple[int, int, int, int]:
    return (
        max(0, min(255, int(round(col[0] * factor)))),
        max(0, min(255, int(round(col[1] * factor)))),
        max(0, min(255, int(round(col[2] * factor)))),
        col[3],
    )


def _strip_outer_outline(cell: Image.Image) -> Image.Image:
    w, h = cell.size
    out = cell.copy()
    px = out.load()
    src = cell.load()
    for y in range(h):
        for x in range(w):
            c = src[x, y]
            if c[3] == 0:
                continue
            # Check if dark outline pixel touching transparent space
            is_dark = (c[0] < 78 and c[1] < 58 and c[2] < 52)
            if is_dark:
                touches_empty = False
                for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                    nx, ny = x + dx, y + dy
                    if nx < 0 or nx >= w or ny < 0 or ny >= h or src[nx, ny][3] == 0:
                        touches_empty = True
                        break
                if touches_empty:
                    px[x, y] = (0, 0, 0, 0)
    return out


def _sample_character_palette(core: Image.Image, leg_y: int) -> dict[str, tuple[int, int, int, int]]:
    px = core.load()
    w, h = core.size

    def dominant_in_box(x0: int, y0: int, x1: int, y1: int, fallback: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
        counts: dict[tuple[int, int, int], int] = {}
        for y in range(max(0, y0), min(h, y1)):
            for x in range(max(0, x0), min(w, x1)):
                c = px[x, y]
                if c[3] >= 200 and not (c[0] < 75 and c[1] < 55 and c[2] < 50):
                    counts[c[:3]] = counts.get(c[:3], 0) + 1
        if not counts:
            return fallback
        best_rgb = max(counts.items(), key=lambda kv: kv[1])[0]
        return (best_rgb[0], best_rgb[1], best_rgb[2], 255)

    boot_col = dominant_in_box(12, h - 7, 36, h - 1, (96, 58, 42, 255))
    leg_col = dominant_in_box(15, leg_y - 1, 33, leg_y + 4, (78, 86, 108, 255))
    sleeve_col = dominant_in_box(18, 39, 30, 47, (226, 206, 178, 255))
    # Find warm bright skin pixel from face region (y=20..32)
    skin_candidates: list[tuple[int, int, int]] = []
    for y in range(20, 33):
        for x in range(12, 36):
            c = px[x, y]
            if c[3] >= 200 and c[0] > 210 and c[1] > 165 and c[2] > 135 and (c[0] - c[2]) > 20:
                skin_candidates.append(c[:3])
    if skin_candidates:
        sr = sum(c[0] for c in skin_candidates) // len(skin_candidates)
        sg = sum(c[1] for c in skin_candidates) // len(skin_candidates)
        sb = sum(c[2] for c in skin_candidates) // len(skin_candidates)
        skin_col = (sr, sg, sb, 255)
    else:
        skin_col = (246, 208, 178, 255)

    return {
        "boot": boot_col,
        "boot_hi": _tint(boot_col, 1.22),
        "boot_dk": _tint(boot_col, 0.72),
        "leg": leg_col,
        "sleeve": sleeve_col,
        "sleeve_dk": _tint(sleeve_col, 0.80),
        "skin": skin_col,
    }


def _paste_shifted(dst: Image.Image, src: Image.Image, dx: int, dy: int) -> None:
    tmp = Image.new("RGBA", dst.size, (0, 0, 0, 0))
    tmp.paste(src, (dx, dy), src)
    dst.alpha_composite(tmp)


def _draw_side_leg(
    canvas: Image.Image,
    cx: int,
    hip_y: int,
    foot_dx: int,
    foot_dy: int,
    dir_sign: int,
    pal: dict[str, tuple[int, int, int, int]],
    is_back: bool,
) -> None:
    """Draw a clean, articulated chibi pixel leg + boot for side-view scissor stride."""
    px = canvas.load()
    w, h = canvas.size
    shade = 0.80 if is_back else 1.0
    leg_c = _tint(pal["leg"], shade)
    boot_c = _tint(pal["boot"], shade)
    boot_hi = _tint(pal["boot_hi"], shade)
    boot_dk = _tint(pal["boot_dk"], shade)

    foot_base_y = min(61, max(hip_y + 3, 60 + foot_dy))
    shin_h = max(2, foot_base_y - hip_y - 3)

    # Interpolate horizontal stride from hip (cx) down to ankle (cx + foot_dx)
    for sy in range(shin_h + 1):
        t = sy / float(max(1, shin_h))
        lx = int(round(cx + foot_dx * t))
        ly = hip_y + sy
        if 0 <= ly < h:
            for ox in range(-2, 2):
                if 0 <= lx + ox < w:
                    px[lx + ox, ly] = leg_c

    # Boot (4px tall, 6px wide with toe pointing toward dir_sign)
    ankle_x = cx + foot_dx
    toe_extra = 2 if dir_sign > 0 else 0
    heel_extra = 2 if dir_sign < 0 else 0
    bx0 = ankle_x - 2 - heel_extra
    bx1 = ankle_x + 2 + toe_extra
    for by_off in range(4):
        by = foot_base_y - 3 + by_off
        if not (0 <= by < h):
            continue
        for bx in range(bx0, bx1 + 1):
            if not (0 <= bx < w):
                continue
            # Round top toe corner
            if by_off == 0 and ((dir_sign > 0 and bx == bx1) or (dir_sign < 0 and bx == bx0)):
                continue
            if by_off == 3:
                px[bx, by] = boot_dk
            elif by_off == 1 and ((dir_sign > 0 and bx >= bx1 - 2) or (dir_sign < 0 and bx <= bx0 + 2)):
                px[bx, by] = boot_hi
            else:
                px[bx, by] = boot_c


def _draw_side_arm(
    canvas: Image.Image,
    shoulder_x: int,
    shoulder_y: int,
    swing_dx: int,
    pal: dict[str, tuple[int, int, int, int]],
    is_back: bool,
) -> None:
    """Draw swinging chibi arm + cuff + hand on side view with 1px dark separation."""
    px = canvas.load()
    w, h = canvas.size
    shade = 0.78 if is_back else 1.0
    slv = _tint(pal["sleeve"], shade)
    slv_dk = _tint(pal["sleeve_dk"], shade)
    skin = _tint(pal["skin"], shade)

    arm_len = 8
    for step in range(arm_len):
        t = step / float(arm_len - 1)
        ax = int(round(shoulder_x + swing_dx * t))
        ay = shoulder_y + step - (1 if abs(swing_dx) >= 3 and step >= 5 else 0)
        if not (0 <= ay < h):
            continue
        for ox in range(-2, 2):
            x = ax + ox
            if not (0 <= x < w):
                continue
            if not is_back and ox in (-2, 1) and step >= 2 and abs(swing_dx) >= 2:
                # Subtle crease outline so arm stands out against coat/dress
                if (swing_dx > 0 and ox == -2) or (swing_dx < 0 and ox == 1):
                    px[x, ay] = OUTLINE
                    continue
            if step >= arm_len - 2:
                px[x, ay] = skin
            elif step == arm_len - 3:
                px[x, ay] = slv_dk
            else:
                px[x, ay] = slv


def _make_idle_frame(base_cell: Image.Image, core: Image.Image, neck_y: int, leg_y: int, frame_idx: int) -> Image.Image:
    if frame_idx in (0, 2):
        return base_cell.copy()
    w, h = core.size
    cpx = core.load()
    head = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    torso = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    legs = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    hpx, tpx, lpx = head.load(), torso.load(), legs.load()
    for y in range(h):
        for x in range(w):
            c = cpx[x, y]
            if c[3] == 0:
                continue
            if y <= neck_y:
                hpx[x, y] = c
            elif y < leg_y:
                tpx[x, y] = c
            else:
                lpx[x, y] = c

    out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    if frame_idx == 1:
        # Gentle inhale: head & shoulders rise 1px, feet stay planted (bridge 1px waist seam)
        _paste_shifted(out, legs, 0, 0)
        _paste_shifted(out, torso, 0, 0)
        _paste_shifted(out, torso, 0, -1)
        _paste_shifted(out, head, 0, -1)
    else:
        # Soft exhale: head/hair settles +1px, body grounded
        _paste_shifted(out, legs, 0, 0)
        _paste_shifted(out, torso, 0, 0)
        _paste_shifted(out, head, 0, 1)
    return add_1px_outline(out, OUTLINE)


def _make_side_walk_frame(
    core: Image.Image,
    dir_name: str,
    neck_y: int,
    leg_y: int,
    skirt: bool,
    pal: dict[str, tuple[int, int, int, int]],
    f_idx: int,
) -> Image.Image:
    w, h = core.size
    dir_sign = -1 if dir_name == "left" else 1

    # Measure torso horizontal center at hip
    cpx = core.load()
    hip_xs = [x for y in range(leg_y - 4, leg_y + 1) for x in range(w) if cpx[x, y][3] >= 200]
    cx = (min(hip_xs) + max(hip_xs)) // 2 if hip_xs else 24

    head = core.crop((0, 0, w, neck_y + 1))
    upper_torso = core.crop((0, neck_y + 1, w, leg_y))
    # Trim extreme static outstretched hand pixels on trouser torso so swinging arms read cleanly
    if not skirt:
        ut_px = upper_torso.load()
        for ty in range(4, upper_torso.height):
            for tx in range(w):
                if abs(tx - cx) > 6:
                    ut_px[tx, ty] = (0, 0, 0, 0)

    # 8-frame Stardew side-view walk cycle:
    # (near_leg_dx, near_leg_dy, far_leg_dx, far_leg_dy, body_dy, head_dy, near_arm_dx, far_arm_dx, hem_shift)
    S = dir_sign
    table = [
        (+5 * S,  0, -4 * S, -1, +1, +1, -4 * S, +3 * S, +1 * S),  # f0 Contact A
        (+4 * S,  0, -3 * S, -3, +1, +2, -4 * S, +4 * S, +1 * S),  # f1 Recoil A
        ( 0,      0, +1 * S, -4, -2, -2, -1 * S, +1 * S,  0),      # f2 Passing A
        (-2 * S,  0, +3 * S, -2, -1, -1, +1 * S, -1 * S,  0),      # f3 High-Point A
        (-4 * S, -1, +5 * S,  0, +1, +1, +4 * S, -3 * S, -1 * S),  # f4 Contact B (opposite!)
        (-3 * S, -3, +4 * S,  0, +1, +2, +4 * S, -4 * S, -1 * S),  # f5 Recoil B
        (+1 * S, -4,  0,      0, -2, -2, +1 * S, -1 * S,  0),      # f6 Passing B
        (+3 * S, -2, -2 * S,  0, -1, -1, -1 * S, +1 * S,  0),      # f7 High-Point B
    ]
    nl_dx, nl_dy, fl_dx, fl_dy, body_dy, head_dy, n_arm_dx, f_arm_dx, hem_dx = table[f_idx]

    out = Image.new("RGBA", (w, h), (0, 0, 0, 0))

    # 1) Far arm & far leg (behind torso, shaded for clear foreground/background separation)
    if (f_arm_dx * dir_sign) > 0:
        _draw_side_arm(out, cx + dir_sign * 2, neck_y + 4 + body_dy, f_arm_dx, pal, is_back=True)
    _draw_side_leg(out, cx, leg_y - 1 + body_dy, fl_dx, fl_dy, dir_sign, pal, is_back=True)

    # 2) Torso (with subtle skirt/coat lower-hem sway on stride extremes)
    if skirt and hem_dx != 0:
        t_top = upper_torso.crop((0, 0, w, max(1, upper_torso.height - 4)))
        t_hem = upper_torso.crop((0, max(1, upper_torso.height - 4), w, upper_torso.height))
        _paste_shifted(out, t_top, 0, neck_y + 1 + body_dy)
        _paste_shifted(out, t_hem, hem_dx, neck_y + 1 + max(1, upper_torso.height - 4) + body_dy)
    else:
        _paste_shifted(out, upper_torso, 0, neck_y + 1 + body_dy)

    # 3) Near leg (in front when stepping or lifting knee)
    _draw_side_leg(out, cx, leg_y - 1 + body_dy, nl_dx, nl_dy, dir_sign, pal, is_back=False)

    # 4) Near arm swinging across torso
    _draw_side_arm(out, cx - dir_sign * 1, neck_y + 4 + body_dy, n_arm_dx, pal, is_back=False)

    # 5) Head + hair/hat bounce on top
    _paste_shifted(out, head, 0, head_dy)

    return add_1px_outline(out, OUTLINE)


def _tint_image(img: Image.Image, factor: float) -> Image.Image:
    out = img.copy()
    px = out.load()
    w, h = out.size
    for y in range(h):
        for x in range(w):
            c = px[x, y]
            if c[3] > 0:
                px[x, y] = _tint(c, factor)
    return out


def _make_front_back_walk_frame(
    core: Image.Image,
    neck_y: int,
    leg_y: int,
    f_idx: int,
) -> Image.Image:
    w, h = core.size
    cpx = core.load()

    # Find horizontal center & outer arm bounds
    torso_xs = [x for y in range(neck_y + 2, leg_y) for x in range(w) if cpx[x, y][3] >= 200]
    min_tx = min(torso_xs) if torso_xs else 13
    max_tx = max(torso_xs) if torso_xs else 34
    cx = (min_tx + max_tx + 1) // 2
    arm_w = max(4, (max_tx - min_tx + 1) // 5)

    head = core.crop((0, 0, w, neck_y + 1))

    # Split torso into left sleeve, central chest/dress, right sleeve
    left_arm = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    right_arm = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    mid_torso = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    la_px, ra_px, mt_px = left_arm.load(), right_arm.load(), mid_torso.load()

    for y in range(neck_y + 1, leg_y):
        for x in range(w):
            c = cpx[x, y]
            if c[3] == 0:
                continue
            if x < min_tx + arm_w and y < leg_y - 2:
                la_px[x, y] = c
            elif x > max_tx - arm_w and y < leg_y - 2:
                ra_px[x, y] = c
            else:
                mt_px[x, y] = c

    left_leg = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    right_leg = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ll_px, rl_px = left_leg.load(), right_leg.load()
    for y in range(leg_y, h):
        for x in range(w):
            c = cpx[x, y]
            if c[3] == 0:
                continue
            if x < cx:
                ll_px[x, y] = c
            else:
                rl_px[x, y] = c

    # 8-frame Stardew front/back perspective stride:
    # (l_leg_dx, l_leg_dy, l_tint, r_leg_dx, r_leg_dy, r_tint, l_arm_dy, r_arm_dy, body_dy, head_dy)
    fb_table = [
        (-1, +2, 1.08,  0, -3, 0.82, -2, +3, +1, +1),  # f0 Contact L
        (-1, +1, 1.05,  0, -4, 0.78, -2, +3, +1, +2),  # f1 Recoil L
        ( 0,  0, 1.00,  0, -3, 0.86, -1, +1, -2, -2),  # f2 Passing L
        ( 0, -1, 0.96, +1, +1, 1.04, +1, -1, -1, -1),  # f3 High-Point L
        ( 0, -3, 0.82, +1, +2, 1.08, +3, -2, +1, +1),  # f4 Contact R
        ( 0, -4, 0.78, +1, +1, 1.05, +3, -2, +1, +2),  # f5 Recoil R
        ( 0, -3, 0.86,  0,  0, 1.00, +1, -1, -2, -2),  # f6 Passing R
        (-1, +1, 1.04,  0, -1, 0.96, -1, +1, -1, -1),  # f7 High-Point R
    ]
    lldx, lldy, llt, rldx, rldy, rlt, lady, rady, body_dy, head_dy = fb_table[f_idx]

    out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    # Draw recessed leg first, forward leg second
    ll_img = _tint_image(left_leg, llt)
    rl_img = _tint_image(right_leg, rlt)
    if lldy <= rldy:
        _paste_shifted(out, ll_img, lldx, lldy)
        _paste_shifted(out, rl_img, rldx, rldy)
    else:
        _paste_shifted(out, rl_img, rldx, rldy)
        _paste_shifted(out, ll_img, lldx, lldy)

    # Arms that swing back go slightly behind torso; forward arm goes in front
    la_img = _tint_image(left_arm, 0.88 if lady < 0 else 1.06)
    ra_img = _tint_image(right_arm, 0.88 if rady < 0 else 1.06)
    if lady < 0:
        _paste_shifted(out, la_img, 0, body_dy + lady)
    if rady < 0:
        _paste_shifted(out, ra_img, 0, body_dy + rady)

    _paste_shifted(out, mid_torso, 0, body_dy)

    if lady >= 0:
        _paste_shifted(out, la_img, 0, body_dy + lady)
    if rady >= 0:
        _paste_shifted(out, ra_img, 0, body_dy + rady)

    _paste_shifted(out, head, 0, head_dy)
    return add_1px_outline(out, OUTLINE)


def build_character_sheets() -> None:
    directions = ["down", "up", "left", "right"]
    cw, ch = 48, 64

    for char_id, cfg in CHAR_CONFIG.items():
        src_path = CHAR_DIR / f"{char_id}_sheet.png"
        if not src_path.exists():
            raise FileNotFoundError(f"Missing character sheet: {src_path}")

        src_sheet = Image.open(src_path).convert("RGBA")
        full_sheet = Image.new("RGBA", (cw * 8, ch * 8), (0, 0, 0, 0))
        compat_sheet = Image.new("RGBA", (cw * 4, ch * 4), (0, 0, 0, 0))

        leg_y = int(cfg["leg_y"])
        neck_y = int(cfg["neck_y"])
        skirt = bool(cfg["skirt"])

        for row_idx, dir_name in enumerate(directions):
            # Extract clean neutral base pose from col 0 (kept unmodified in compat_sheet col 0 for 100% idempotency!)
            base_cell = src_sheet.crop((0, row_idx * ch, cw, (row_idx + 1) * ch))
            core = _strip_outer_outline(base_cell)
            pal = _sample_character_palette(core, leg_y)

            # Rows 0..3: 4-frame breathing idle
            for col in range(4):
                idle_f = _make_idle_frame(base_cell, core, neck_y, leg_y, col)
                full_sheet.paste(idle_f, (col * cw, row_idx * ch))

            # Rows 4..7: 8-frame lively Stardew walk cycle
            walk_frames: list[Image.Image] = []
            for col in range(8):
                if dir_name in ("left", "right"):
                    wf = _make_side_walk_frame(core, dir_name, neck_y, leg_y, skirt, pal, col)
                else:
                    wf = _make_front_back_walk_frame(core, neck_y, leg_y, col)
                walk_frames.append(wf)
                full_sheet.paste(wf, (col * cw, (row_idx + 4) * ch))

            # Write 4-col compat_sheet: col 0 MUST remain exact base_cell for idempotency!
            compat_sheet.paste(base_cell, (0, row_idx * ch))
            compat_sheet.paste(walk_frames[0], (1 * cw, row_idx * ch))
            compat_sheet.paste(walk_frames[2], (2 * cw, row_idx * ch))
            compat_sheet.paste(walk_frames[4], (3 * cw, row_idx * ch))

        full_out = CHAR_DIR / f"{char_id}_full_sheet.png"
        full_sheet.save(full_out, "PNG")
        compat_sheet.save(src_path, "PNG")
        print(f"Generated {full_out.name} (384x512) & updated {src_path.name} (192x256)")


def main() -> None:
    build_9slices()
    build_title_logo()
    build_status_icons()
    print("Generated Stardew UI 9-slices, title_logo.png (320x112), and hud_status_icons.png (96x32)")
    build_character_sheets()


if __name__ == "__main__":
    main()
