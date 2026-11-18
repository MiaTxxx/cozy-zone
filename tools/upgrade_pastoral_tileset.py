#!/usr/bin/env python3
"""Deterministic Pastoral Tileset Expander & Detail Upgrader (256x192 -> 256x288, 8x9 32px tiles).

Preserves existing prop tiles in rows 0..5 while upgrading grass, dirt, cobblestone, water banks,
and wooden fences, and adding:
- Row 6: Dirt road outer corners (0..3, 6) & inner crossroad corners (4..7, 6)
- Row 7: Water bank outer corners (0..3, 7) & lush ground flora tiles (4..7, 7)
- Row 8: Fence south-end & NW/NE corner posts (0..2, 8) + stone/wood garden path accents (3..7, 8)
"""

from __future__ import annotations

import math
import random
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
TILESET_PATH = ROOT / "assets" / "tilesets" / "pastoral_tileset.png"
TILE = 32

OUTLINE_DARK = (62, 43, 38, 255)
SHADOW_SOFT = (66, 98, 52, 135)

# Harmonious warm pastoral meadow palette
G_BASE = (134, 184, 102, 255)
G_LIGHT = (154, 202, 114, 255)
G_SUN = (168, 212, 122, 255)
G_SHADE = (114, 164, 86, 255)
G_DEEP = (92, 140, 70, 255)

D_BASE = (214, 174, 124, 255)
D_LIGHT = (230, 192, 144, 255)
D_SHADE = (192, 150, 104, 255)
D_RUT = (178, 136, 92, 255)
D_BORDER = (158, 118, 78, 255)

S_MORTAR = (120, 114, 112, 255)
S_BASE = (182, 176, 168, 255)
S_LIGHT = (208, 202, 192, 255)
S_SHADE = (150, 144, 138, 255)

W_BASE = (98, 176, 208, 255)
W_DEEP = (82, 156, 192, 255)
W_LIGHT = (148, 210, 232, 255)
W_FOAM = (234, 248, 252, 255)

WOOD_D = (108, 68, 44, 255)
WOOD_M = (162, 108, 68, 255)
WOOD_L = (196, 142, 94, 255)
WOOD_H = (222, 172, 120, 255)


def dirt_edge_depth(i: int) -> int:
    # Periodic over 32px with exact value 7 at i=0 and i=31 for seamless corner joins!
    return int(round(7.0 + 2.1 * math.sin((i + 0.5) * 2.0 * math.pi / 32.0)))


def bank_edge_depth(i: int) -> int:
    # Periodic over 32px with exact value 9 at i=0 and i=31
    return int(round(9.0 + 1.8 * math.sin((i + 0.5) * 2.0 * math.pi / 32.0)))


def make_grass(seed: int) -> Image.Image:
    t = Image.new("RGBA", (TILE, TILE), G_BASE)
    px = t.load()
    rng = random.Random(300 + seed * 17)

    # Soft multi-pixel organic moss/sunlight patches (seamless modulo wrap)
    for _ in range(14):
        cx, cy = rng.randrange(0, TILE), rng.randrange(0, TILE)
        r_roll = rng.random()
        col = G_LIGHT if r_roll < 0.48 else (G_SHADE if r_roll < 0.88 else G_SUN)
        pw = rng.choice([2, 3, 4])
        ph = rng.choice([2, 2, 3])
        for dx in range(pw):
            for dy in range(ph):
                if (dx == pw - 1 and dy == ph - 1) and pw >= 3:
                    continue
                px[(cx + dx) % TILE, (cy + dy) % TILE] = col

    # Tiny 3-leaf clovers & blade tufts
    tuft_count = 4 if seed in (2, 5) else 2
    for _ in range(tuft_count):
        tx, ty = rng.randrange(4, TILE - 4), rng.randrange(5, TILE - 4)
        px[tx, ty] = G_DEEP
        px[tx - 1, ty - 1] = G_DEEP
        px[tx + 1, ty - 1] = G_SHADE
        px[tx, ty - 1] = G_LIGHT
        px[tx, ty - 2] = G_SUN

    if seed == 5:
        # Extra lush tall meadow tuft accents
        for tx, ty in [(9, 13), (22, 24), (17, 7)]:
            px[tx, ty] = G_DEEP
            px[tx - 1, ty] = G_DEEP
            px[tx + 1, ty] = G_DEEP
            px[tx - 2, ty - 1] = G_SHADE
            px[tx + 2, ty - 1] = G_SHADE
            px[tx, ty - 1] = G_LIGHT
            px[tx - 1, ty - 2] = G_SUN
            px[tx + 1, ty - 2] = G_LIGHT

    return t


def draw_flower_cluster(base: Image.Image, petal: tuple, hi: tuple, center: tuple, coords: list[tuple[int, int]]) -> Image.Image:
    out = base.copy()
    px = out.load()
    for fx, fy in coords:
        px[fx - 1, fy + 2] = G_DEEP
        px[fx + 1, fy + 2] = G_DEEP
        px[fx, fy + 2] = (84, 134, 66, 255)
        for dx, dy in [(-1, 0), (1, 0), (0, -1), (0, 1), (-1, -1), (1, -1)]:
            px[fx + dx, fy + dy] = hi if dy < 0 else petal
        px[fx, fy] = center
    return out


def make_dirt(seed: int) -> Image.Image:
    t = Image.new("RGBA", (TILE, TILE), D_BASE)
    px = t.load()
    rng = random.Random(500 + seed * 23)
    # Soft warm earth patches & subtle footpath texture
    for _ in range(14):
        cx, cy = rng.randrange(0, TILE), rng.randrange(0, TILE)
        col = D_LIGHT if rng.random() < 0.52 else D_SHADE
        pw = rng.choice([2, 3, 4])
        for dx in range(pw):
            px[(cx + dx) % TILE, cy] = col
            if dx < pw - 1:
                px[(cx + dx) % TILE, (cy + 1) % TILE] = col
    # Subtle warm pebbles
    pebbles = [(6, 9), (21, 7), (13, 22), (25, 24)] if seed == 1 else [(10, 14), (24, 19)]
    for sx, sy in pebbles:
        px[sx, sy] = S_BASE if seed == 1 else D_RUT
        px[sx + 1, sy] = S_LIGHT if seed == 1 else D_LIGHT
        px[sx, sy + 1] = D_BORDER
    return t


def make_dirt_outer_corner(dirt: Image.Image, grass: Image.Image, corner: str) -> Image.Image:
    """corner in ('nw', 'ne', 'sw', 'se'): two adjacent sides are grass, opposite corner is dirt."""
    out = dirt.copy()
    opx = out.load()
    gpx = grass.load()
    # Center of the dirt quarter-circle
    cx = 31.0 if corner in ("nw", "sw") else 0.0
    cy = 31.0 if corner in ("nw", "ne") else 0.0
    r_base = 31.0 - 7.0  # 24.0 -> matches depth=7 at both tile borders!

    for y in range(TILE):
        for x in range(TILE):
            dx = x - cx
            dy = y - cy
            dist = math.hypot(dx, dy)
            ang = math.atan2(abs(dy), abs(dx))  # 0 .. pi/2, 0 at both axes!
            # Smooth scallop wave that vanishes to 0 at ang=0 and ang=pi/2 so borders match exact 7px!
            taper = math.sin(2.0 * ang)
            wobble = 1.1 * math.sin(6.0 * ang) * taper
            r_eff = r_base - wobble
            if dist > r_eff + 0.5:
                opx[x, y] = gpx[x, y]
            elif dist > r_eff - 0.6:
                opx[x, y] = G_DEEP
            elif dist > r_eff - 1.7:
                opx[x, y] = D_BORDER
    return out


def make_dirt_inner_corner(dirt: Image.Image, grass: Image.Image, corner: str) -> Image.Image:
    """corner in ('nw', 'ne', 'sw', 'se'): crossroad/T-junction inner grass nibble of radius 7px."""
    out = dirt.copy()
    opx = out.load()
    gpx = grass.load()
    cx = 0.0 if corner in ("nw", "sw") else 31.0
    cy = 0.0 if corner in ("nw", "ne") else 31.0
    r_base = 6.6  # matches indices 0..6 (7px) along both edges!

    for y in range(TILE):
        for x in range(TILE):
            dx = x - cx
            dy = y - cy
            dist = math.hypot(dx, dy)
            ang = math.atan2(abs(dy), abs(dx))
            wobble = 0.6 * math.sin(4.0 * ang) * math.sin(2.0 * ang)
            r_eff = r_base + wobble
            if dist < r_eff:
                opx[x, y] = gpx[x, y]
            elif dist < r_eff + 1.1:
                opx[x, y] = G_DEEP
            elif dist < r_eff + 2.2:
                opx[x, y] = D_BORDER
    return out


def make_bank_outer_corner(water: Image.Image, grass: Image.Image, corner: str) -> Image.Image:
    """Lake/stream outer bank corner: water in inner quadrant, grass wrapping outer corner."""
    out = water.copy()
    opx = out.load()
    gpx = grass.load()
    cx = 31.0 if corner in ("nw", "sw") else 0.0
    cy = 31.0 if corner in ("nw", "ne") else 0.0
    r_base = 31.0 - 9.0  # 22.0 -> matches bank depth=9 at edges!

    for y in range(TILE):
        for x in range(TILE):
            dist = math.hypot(x - cx, y - cy)
            ang = math.atan2(abs(y - cy), abs(x - cx))
            wobble = 0.9 * math.sin(6.0 * ang) * math.sin(2.0 * ang)
            r_eff = r_base - wobble
            if dist > r_eff:
                opx[x, y] = gpx[x, y]
            elif dist > r_eff - 1.8:
                opx[x, y] = D_BORDER
            elif dist > r_eff - 3.0:
                opx[x, y] = W_FOAM
    return out


def _draw_post_box(px, x0: int, y0: int, w: int, h: int) -> None:
    """Draw a 3D wooden fence post with beveled cap and woodgrain."""
    for y in range(y0, y0 + h):
        for x in range(x0, x0 + w):
            if x in (x0, x0 + w - 1) or y in (y0, y0 + h - 1):
                px[x, y] = OUTLINE_DARK
            elif y == y0 + 1:
                px[x, y] = WOOD_H
            elif y == y0 + 2:
                px[x, y] = WOOD_L
            elif y == y0 + 3:
                px[x, y] = WOOD_D  # carved cap groove!
            elif x < x0 + w // 2:
                px[x, y] = WOOD_H if (y % 5 == 0) else WOOD_L
            else:
                px[x, y] = WOOD_M if x < x0 + w - 2 else WOOD_D


def _draw_soft_shadow(img: Image.Image, x0: int, y0: int, w: int, h: int) -> None:
    sh = Image.new("RGBA", img.size, (0, 0, 0, 0))
    spx = sh.load()
    for y in range(max(0, y0), min(TILE, y0 + h)):
        for x in range(max(0, x0), min(TILE, x0 + w)):
            if (x in (x0, x0 + w - 1) and y in (y0, y0 + h - 1)):
                continue
            spx[x, y] = (38, 46, 30, 96)
    img.alpha_composite(sh)


def main() -> None:
    src = Image.open(TILESET_PATH).convert("RGBA")
    # Preserve existing prop tiles from rows 0..5 before rebuilding
    preserved = {
        (7, 3): src.crop((7 * TILE, 3 * TILE, 8 * TILE, 4 * TILE)),  # bush_tile
        (3, 4): src.crop((3 * TILE, 4 * TILE, 4 * TILE, 5 * TILE)),  # crate
        (4, 4): src.crop((4 * TILE, 4 * TILE, 5 * TILE, 5 * TILE)),  # mailbox
        (3, 5): src.crop((3 * TILE, 5 * TILE, 4 * TILE, 6 * TILE)),  # flowerpot
        (7, 5): src.crop((7 * TILE, 5 * TILE, 8 * TILE, 6 * TILE)),  # wildflower
    }

    atlas = Image.new("RGBA", (TILE * 8, TILE * 9), (0, 0, 0, 0))

    def put(col: int, row: int, tile_img: Image.Image) -> None:
        atlas.paste(tile_img, (col * TILE, row * TILE))

    # --- Row 0: Enriched grass & cobblestone ---
    g0 = make_grass(0)
    g1 = make_grass(1)
    g2 = make_grass(2)
    g5 = make_grass(5)
    put(0, 0, g0)
    put(1, 0, g1)
    put(2, 0, g2)
    put(3, 0, draw_flower_cluster(g0, (246, 242, 232, 255), (255, 255, 250, 255), (246, 204, 84, 255), [(8, 9), (22, 19), (13, 25)]))
    put(4, 0, draw_flower_cluster(g1, (246, 206, 82, 255), (255, 234, 122, 255), (228, 136, 58, 255), [(9, 8), (23, 15), (11, 23)]))
    put(5, 0, g5)

    stone = Image.new("RGBA", (TILE, TILE), S_MORTAR)
    spx = stone.load()
    blocks = [
        (1, 1, 14, 9), (17, 1, 14, 9),
        (1, 12, 9, 8), (12, 12, 11, 8), (25, 12, 6, 8),
        (1, 22, 13, 9), (16, 22, 15, 9),
    ]
    for bx, by, bw, bh in blocks:
        for yy in range(by, by + bh):
            for xx in range(bx, bx + bw):
                if yy == by or xx == bx:
                    spx[xx, yy] = S_LIGHT
                elif yy == by + bh - 1 or xx == bx + bw - 1:
                    spx[xx, yy] = S_SHADE
                else:
                    spx[xx, yy] = S_BASE
    # Tiny moss specks in mortar joints
    for mx, my in [(15, 5), (10, 16), (24, 15), (14, 26)]:
        spx[mx, my] = (108, 142, 86, 255)

    stone_edge = stone.copy()
    epx = stone_edge.load()
    for x in range(TILE):
        epx[x, 25] = S_LIGHT
        epx[x, 26] = S_BASE
        for y in range(27, 31):
            epx[x, y] = (108, 100, 98, 255) if y < 29 else (86, 78, 78, 255)
        epx[x, 31] = OUTLINE_DARK
    put(6, 0, stone_edge)
    put(7, 0, stone)

    # --- Row 1: Enriched warm dirt & periodic scalloped edges ---
    d0 = make_dirt(0)
    d1 = make_dirt(1)
    put(0, 1, d0)
    put(1, 1, d1)

    for idx, side in enumerate(["top", "bottom", "left", "right"]):
        t = d0.copy()
        tp = t.load()
        gp = g0.load()
        for i in range(TILE):
            depth = dirt_edge_depth(i)
            for j in range(TILE):
                if side == "top":
                    if j < depth:
                        tp[i, j] = gp[i, j]
                    elif j == depth:
                        tp[i, j] = G_DEEP
                    elif j == depth + 1:
                        tp[i, j] = D_BORDER
                elif side == "bottom":
                    if j >= TILE - depth:
                        tp[i, j] = gp[i, j]
                    elif j == TILE - depth - 1:
                        tp[i, j] = G_DEEP
                    elif j == TILE - depth - 2:
                        tp[i, j] = D_BORDER
                elif side == "left":
                    if j < depth:
                        tp[j, i] = gp[j, i]
                    elif j == depth:
                        tp[j, i] = G_DEEP
                    elif j == depth + 1:
                        tp[j, i] = D_BORDER
                elif side == "right":
                    if j >= TILE - depth:
                        tp[j, i] = gp[j, i]
                    elif j == TILE - depth - 1:
                        tp[j, i] = G_DEEP
                    elif j == TILE - depth - 2:
                        tp[j, i] = D_BORDER
        put(2 + idx, 1, t)

    board = Image.new("RGBA", (TILE, TILE), WOOD_M)
    bpx = board.load()
    for y in range(TILE):
        plank_row = y % 8
        for x in range(TILE):
            if plank_row == 0:
                bpx[x, y] = WOOD_D
            elif plank_row == 1:
                bpx[x, y] = WOOD_H
            else:
                bpx[x, y] = WOOD_L if (x // 16 + y // 8) % 2 == 0 else WOOD_M
    put(6, 1, board)

    soil = Image.new("RGBA", (TILE, TILE), (128, 86, 58, 255))
    s_px = soil.load()
    for ry in [4, 12, 20, 28]:
        for x in range(2, TILE - 2):
            s_px[x, ry - 1] = (152, 106, 72, 255)
            s_px[x, ry] = (102, 66, 44, 255)
            s_px[x, ry + 1] = (102, 66, 44, 255)
    put(7, 1, soil)

    # --- Row 2: 3-frame animated water + periodic grassy banks + stepping stone ---
    for f in range(3):
        wt = Image.new("RGBA", (TILE, TILE), W_BASE)
        wpx = wt.load()
        shift = f * 4
        for y in range(TILE):
            for x in range(TILE):
                if ((x + y * 2 + shift) % 16) in (0, 1):
                    wpx[x, y] = W_DEEP
        for ry, ox in [(6, 3), (15, 16), (25, 7)]:
            for dx in range(7):
                wpx[(ox + dx + shift) % TILE, ry] = W_LIGHT
            for dx in range(2, 5):
                wpx[(ox + dx + shift) % TILE, ry] = W_FOAM
        put(f, 2, wt)

    w0 = atlas.crop((0, 2 * TILE, TILE, 3 * TILE))
    for idx, side in enumerate(["top", "bottom", "left", "right"]):
        t = w0.copy()
        tp = t.load()
        gp = g0.load()
        for i in range(TILE):
            depth = bank_edge_depth(i)
            for j in range(TILE):
                if side == "top":
                    if j < depth:
                        tp[i, j] = gp[i, j]
                    elif j < depth + 2:
                        tp[i, j] = D_BORDER
                    elif j == depth + 2:
                        tp[i, j] = W_FOAM
                elif side == "bottom":
                    if j >= TILE - depth:
                        tp[i, j] = gp[i, j]
                    elif j >= TILE - depth - 2:
                        tp[i, j] = D_BORDER
                    elif j == TILE - depth - 3:
                        tp[i, j] = W_FOAM
                elif side == "left":
                    if j < depth:
                        tp[j, i] = gp[j, i]
                    elif j < depth + 2:
                        tp[j, i] = D_BORDER
                    elif j == depth + 2:
                        tp[j, i] = W_FOAM
                elif side == "right":
                    if j >= TILE - depth:
                        tp[j, i] = gp[j, i]
                    elif j >= TILE - depth - 2:
                        tp[j, i] = D_BORDER
                    elif j == TILE - depth - 3:
                        tp[j, i] = W_FOAM
        put(3 + idx, 2, t)

    step_st = w0.copy()
    step_st.paste(stone.crop((6, 6, 26, 24)), (6, 7))
    put(7, 2, step_st)

    # --- Row 3: Bridge, railings, upgraded 3D wooden fences with shadows, stone edge, bush ---
    bridge = Image.new("RGBA", (TILE, TILE), WOOD_M)
    brp = bridge.load()
    for x in range(TILE):
        plank_col = x % 8
        for y in range(TILE):
            if y in (0, TILE - 1):
                brp[x, y] = OUTLINE_DARK
            elif y in (1, TILE - 2):
                brp[x, y] = WOOD_H
            elif plank_col == 0:
                brp[x, y] = WOOD_D
            elif plank_col == 1:
                brp[x, y] = WOOD_H
            else:
                brp[x, y] = WOOD_L
    put(0, 3, bridge)

    rail_top = Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0))
    rtp = rail_top.load()
    for x in range(TILE):
        for y in range(18, 25):
            rtp[x, y] = OUTLINE_DARK if y in (18, 24) else (WOOD_H if y < 21 else WOOD_M)
    for px_x in [5, 21]:
        _draw_post_box(rtp, px_x, 9, 6, 23)
    put(1, 3, rail_top)

    rail_bot = Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0))
    rbp = rail_bot.load()
    for x in range(TILE):
        for y in range(6, 13):
            rbp[x, y] = OUTLINE_DARK if y in (6, 12) else (WOOD_H if y < 9 else WOOD_M)
    for px_x in [5, 21]:
        _draw_post_box(rbp, px_x, 0, 6, 20)
    put(2, 3, rail_bot)

    # Upgraded 3D fence post (3,3) with ground contact shadow
    f_post = Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0))
    _draw_soft_shadow(f_post, 9, 25, 15, 5)
    _draw_post_box(f_post.load(), 11, 5, 10, 24)
    put(3, 3, f_post)

    # Upgraded 3D horizontal fence (4,3) with contact shadow & mortise joints
    f_h = Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0))
    _draw_soft_shadow(f_h, 0, 26, TILE, 4)
    fhp = f_h.load()
    for ry in [11, 19]:
        for x in range(TILE):
            for dy in range(5):
                if dy in (0, 4):
                    fhp[x, ry + dy] = OUTLINE_DARK
                elif dy == 1:
                    fhp[x, ry + dy] = WOOD_H
                else:
                    fhp[x, ry + dy] = WOOD_L if dy == 2 else WOOD_M
    for px_x in [3, 19]:
        _draw_post_box(fhp, px_x, 5, 8, 24)
    put(4, 3, f_h)

    # Upgraded 3D vertical fence (5,3) with post cap, side tenons, & ground shadow
    f_v = Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0))
    _draw_soft_shadow(f_v, 15, 0, 7, TILE)
    fvp = f_v.load()
    for y in range(TILE):
        for x in range(12, 20):
            if x in (12, 19):
                fvp[x, y] = OUTLINE_DARK
            elif x < 15:
                fvp[x, y] = WOOD_H
            elif x < 18:
                fvp[x, y] = WOOD_L
            else:
                fvp[x, y] = WOOD_M
    # Post cap + tenon crossbars at y=4..10 and y=20..26
    _draw_post_box(fvp, 11, 2, 10, 12)
    for ry in [14, 24]:
        for x in range(10, 22):
            fvp[x, ry] = OUTLINE_DARK
            fvp[x, ry + 1] = WOOD_H
            fvp[x, ry + 2] = OUTLINE_DARK
    put(5, 3, f_v)

    put(6, 3, stone_edge)
    put(7, 3, preserved[(7, 3)])

    # --- Row 4: Flowers, wheat, crate, mailbox, lamp base & head, grass ---
    flw_pink = draw_flower_cluster(Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0)), (246, 140, 172, 255), (255, 196, 214, 255), (252, 232, 118, 255), [(8, 9), (22, 8), (13, 21), (24, 22)])
    flw_blue = draw_flower_cluster(Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0)), (118, 172, 242, 255), (176, 214, 255, 255), (252, 248, 238, 255), [(9, 10), (22, 11), (14, 22)])
    put(0, 4, flw_pink)
    put(1, 4, flw_blue)

    wheat = Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0))
    whp = wheat.load()
    for gx in [6, 13, 20, 26]:
        for y in range(13, 27):
            whp[gx, y] = G_DEEP
            whp[gx + 1, y] = (118, 168, 84, 255)
        for y in range(6, 14):
            whp[gx, y] = (248, 214, 98, 255)
            whp[gx + 1, y] = (224, 174, 68, 255)
    put(2, 4, wheat)
    put(3, 4, preserved[(3, 4)])
    put(4, 4, preserved[(4, 4)])

    lamp_b = Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0))
    _draw_soft_shadow(lamp_b, 8, 26, 16, 5)
    lbp = lamp_b.load()
    for y in range(24, 30):
        for x in range(10, 22):
            lbp[x, y] = OUTLINE_DARK if (x in (10, 21) or y in (24, 29)) else ((136, 140, 152, 255) if x < 15 else (92, 96, 108, 255))
    for y in range(0, 25):
        for x in range(14, 18):
            lbp[x, y] = OUTLINE_DARK if x in (14, 17) else (122, 126, 138, 255)
    put(5, 4, lamp_b)

    lamp_h = Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0))
    lhp = lamp_h.load()
    for y in range(19, TILE):
        for x in range(14, 18):
            lhp[x, y] = OUTLINE_DARK if x in (14, 17) else (122, 126, 138, 255)
    # Iron lantern roof cap
    for x in range(8, 24):
        lhp[x, 6] = OUTLINE_DARK
        lhp[x, 7] = (92, 96, 108, 255)
    for x in range(11, 21):
        lhp[x, 4] = OUTLINE_DARK
        lhp[x, 5] = (118, 122, 136, 255)
    # Warm glowing glass panes
    for y in range(8, 19):
        for x in range(10, 22):
            if x in (10, 21) or y == 18:
                lhp[x, y] = OUTLINE_DARK
            elif x in (14, 15, 16, 17) and y in (11, 12, 13, 14):
                lhp[x, y] = (255, 252, 214, 255)
            else:
                lhp[x, y] = (255, 228, 136, 255)
    put(6, 4, lamp_h)
    put(7, 4, g2)

    # --- Row 5: Fence aliases, flowerpot, doormat, stone, wildflower ---
    put(0, 5, f_h)
    put(1, 5, f_h)
    put(2, 5, f_post)
    put(3, 5, preserved[(3, 5)])

    doormat = d0.copy()
    dmp = doormat.load()
    for y in range(8, 24):
        for x in range(5, 27):
            dmp[x, y] = OUTLINE_DARK if (x in (5, 26) or y in (8, 23)) else ((214, 114, 98, 255) if y < 12 else (192, 94, 82, 255))
    put(4, 5, doormat)
    put(5, 5, f_h)
    put(6, 5, stone)
    put(7, 5, preserved[(7, 5)])

    # --- Row 6 (NEW): Dirt Outer Corners (0..3) & Inner Crossroad Corners (4..7) ---
    for i, c_name in enumerate(["nw", "ne", "sw", "se"]):
        put(i, 6, make_dirt_outer_corner(d0, g0, c_name))
        put(4 + i, 6, make_dirt_inner_corner(d0, g0, c_name))

    # --- Row 7 (NEW): Bank Outer Corners (0..3) & Lush Ground Flora (4..7) ---
    for i, c_name in enumerate(["nw", "ne", "sw", "se"]):
        put(i, 7, make_bank_outer_corner(w0, g0, c_name))

    # (4,7) T_CLOVER_PATCH
    clover = g1.copy()
    cpx = clover.load()
    for cx, cy in [(8, 9), (15, 12), (23, 10), (11, 21), (20, 23), (15, 17)]:
        for dx, dy in [(-2, 0), (2, 0), (0, -2), (0, 2), (-1, -1), (1, -1), (-1, 1), (1, 1)]:
            cpx[cx + dx, cy + dy] = G_DEEP if dy > 0 else (98, 168, 76, 255)
        cpx[cx - 1, cy - 1] = G_SUN
        cpx[cx + 1, cy - 1] = G_LIGHT
        cpx[cx, cy] = (74, 128, 56, 255)
    put(4, 7, clover)

    # (5,7) T_PETAL_CARPET (sakura blossoms scattered on grass)
    petals = g0.copy()
    ppx = petals.load()
    for px_x, py_y in [(6, 7), (14, 6), (24, 9), (10, 16), (19, 15), (26, 20), (8, 25), (17, 26)]:
        ppx[px_x, py_y] = (252, 172, 196, 255)
        ppx[px_x + 1, py_y] = (255, 224, 236, 255)
        ppx[px_x, py_y + 1] = (238, 138, 168, 255)
    put(5, 7, petals)

    # (6,7) T_MOSS_PEBBLE (mossy pebbles on grass)
    peb = g2.copy()
    pbx = peb.load()
    for sx, sy, sw_i in [(7, 10, 4), (19, 8, 3), (13, 21, 5), (24, 23, 3)]:
        for dy in range(3):
            for dx in range(sw_i):
                pbx[sx + dx, sy + dy] = S_LIGHT if dy == 0 else (S_BASE if dy == 1 else G_DEEP)
    put(6, 7, peb)

    # (7,7) T_FERN_TUFT (lush woodland fern cluster)
    fern = g1.copy()
    fnx = fern.load()
    for fx, fy in [(10, 14), (22, 22)]:
        for arm_dx, arm_dy in [(-1, -1), (1, -1), (-1, 0), (1, 0), (0, -1)]:
            for step in range(1, 5):
                x = fx + arm_dx * step
                y = fy + arm_dy * (step // 2)
                fnx[x, y] = G_SUN if step >= 3 else G_LIGHT
                if y + 1 < TILE:
                    fnx[x, y + 1] = G_DEEP
        fnx[fx, fy] = (72, 122, 54, 255)
    put(7, 7, fern)

    # --- Row 8 (NEW): Fence End/Corners (0..2) & Stone/Wood Garden Accents (3..7) ---
    # (0,8) T_FENCE_END_S: vertical rail coming from north + solid square end post + ground shadow
    f_end_s = Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0))
    _draw_soft_shadow(f_end_s, 9, 25, 15, 5)
    fesp = f_end_s.load()
    for y in range(0, 12):
        for x in range(12, 20):
            fesp[x, y] = OUTLINE_DARK if x in (12, 19) else (WOOD_H if x < 16 else WOOD_M)
    _draw_post_box(fesp, 11, 6, 10, 23)
    put(0, 8, f_end_s)

    # (1,8) T_FENCE_CORNER_NW: connects east horizontal rail + south vertical rail
    f_cnw = Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0))
    _draw_soft_shadow(f_cnw, 10, 25, 22, 5)
    cnwp = f_cnw.load()
    for ry in [11, 19]:
        for x in range(16, TILE):
            for dy in range(5):
                cnwp[x, ry + dy] = OUTLINE_DARK if dy in (0, 4) else (WOOD_H if dy == 1 else WOOD_L)
    for y in range(16, TILE):
        for x in range(12, 20):
            cnwp[x, y] = OUTLINE_DARK if x in (12, 19) else (WOOD_H if x < 16 else WOOD_M)
    _draw_post_box(cnwp, 11, 5, 10, 24)
    put(1, 8, f_cnw)

    # (2,8) T_FENCE_CORNER_NE: connects west horizontal rail + south vertical rail
    f_cne = Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0))
    _draw_soft_shadow(f_cne, 0, 25, 22, 5)
    cnep = f_cne.load()
    for ry in [11, 19]:
        for x in range(0, 16):
            for dy in range(5):
                cnep[x, ry + dy] = OUTLINE_DARK if dy in (0, 4) else (WOOD_H if dy == 1 else WOOD_L)
    for y in range(16, TILE):
        for x in range(12, 20):
            cnep[x, y] = OUTLINE_DARK if x in (12, 19) else (WOOD_H if x < 16 else WOOD_M)
    _draw_post_box(cnep, 11, 5, 10, 24)
    put(2, 8, f_cne)

    # (3..5, 8) Stone terrace top/left/right edges
    for idx, side in enumerate(["top", "left", "right"]):
        st_b = stone.copy()
        stbp = st_b.load()
        for k in range(TILE):
            if side == "top":
                stbp[k, 0] = OUTLINE_DARK
                stbp[k, 1] = S_LIGHT
            elif side == "left":
                stbp[0, k] = OUTLINE_DARK
                stbp[1, k] = S_LIGHT
            else:
                stbp[31, k] = OUTLINE_DARK
                stbp[30, k] = S_SHADE
        put(3 + idx, 8, st_b)

    # (6,8) T_STONE_PATH (flagstones set in grass)
    st_path = g0.copy()
    sppx = st_path.load()
    stones = [(5, 4, 10, 9), (18, 6, 9, 8), (8, 17, 11, 10), (21, 19, 7, 8)]
    for bx, by, bw, bh in stones:
        for yy in range(by, by + bh):
            for xx in range(bx, bx + bw):
                if (xx in (bx, bx + bw - 1) and yy in (by, by + bh - 1)):
                    continue
                if yy == by + bh - 1:
                    sppx[xx, yy] = G_DEEP
                elif yy == by:
                    sppx[xx, yy] = S_LIGHT
                else:
                    sppx[xx, yy] = S_BASE
    put(6, 8, st_path)

    # (7,8) T_WOOD_STEP (warm timber garden plank step)
    w_step = d0.copy()
    wspx = w_step.load()
    for y in range(6, 26):
        if y in (6, 15, 16, 25):
            for x in range(4, 28):
                wspx[x, y] = OUTLINE_DARK
        else:
            for x in range(4, 28):
                wspx[x, y] = OUTLINE_DARK if x in (4, 27) else (WOOD_H if y in (7, 17) else WOOD_L)
    put(7, 8, w_step)

    atlas.save(TILESET_PATH, "PNG")
    print("Saved expanded & upgraded pastoral_tileset.png (256x288, 8x9 tiles)")


if __name__ == "__main__":
    main()
