#!/usr/bin/env python3
"""Cozy Pixel Art Overhaul Pipeline:
Fixes noisy nearest-neighbor downscaling from 1024x1024 AI images by:
1. Generating bold chibi pixel sprites & portraits via gpt-image-2.6 with large pixel-grid prompts.
2. Using BOX area-averaging to target pixel resolution + 32-color adaptive palette quantization (zero dithering)
   + clean 1px warm-brown pixel outline restoration so eyes, hair, clothes, and roofs are crisp and readable.
3. Building a harmonious Stardew/Fields-of-Mistria warm sage-meadow tileset with scalloped organic grass-dirt
   borders, soft shadows, gentle water ripples, and cohesive wooden fences/bridges.
"""

from __future__ import annotations

import base64
import io
import json
import math
import random
import urllib.request
import time
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
API_URL = "https://hub.linux.do/v1/images/generations"
API_KEY = "ah-b7c7c879bd1ba913dc25a4507450977949bb1dc44b299fbc5b4f2bbf5e8ba965"
MODEL = "gpt-image-2.6"

TILE = 32
OUTLINE_DARK = (62, 43, 38, 255)


def call_image_api(key: str, prompt: str, size: str = "1024x1024", transparent: bool = True) -> Image.Image:
    cache_dir = ROOT / "tools" / "_raw_cache"
    cache_dir.mkdir(parents=True, exist_ok=True)
    cache_file = cache_dir / f"{key}.png"
    if cache_file.exists():
        return Image.open(cache_file).convert("RGBA")

    payload: dict = {
        "model": MODEL,
        "prompt": prompt,
        "n": 1,
        "size": size,
    }
    if transparent:
        payload["background"] = "transparent"
        payload["output_format"] = "png"

    last_err: Exception | None = None
    for attempt in range(4):
        try:
            req = urllib.request.Request(
                API_URL,
                data=json.dumps(payload).encode("utf-8"),
                headers={
                    "Content-Type": "application/json",
                    "Authorization": f"Bearer {API_KEY}",
                },
            )
            with urllib.request.urlopen(req, timeout=120) as resp:
                data = json.loads(resp.read().decode("utf-8"))
            raw = base64.b64decode(data["data"][0]["b64_json"])
            img = Image.open(io.BytesIO(raw)).convert("RGBA")
            img.save(cache_file, "PNG")
            return img
        except Exception as e:
            last_err = e
            time.sleep(2.0 * (attempt + 1))
    raise RuntimeError(f"Failed to generate {key}: {last_err}")

def crisp_quantize_rgba(img: Image.Image, target_size: tuple[int, int], colors: int = 28, pad: int = 2, add_outline: bool = True, anchor_bottom: bool = False) -> Image.Image:
    """Convert high-res RGBA illustration/pixel-art into clean, non-noisy low-res pixel art."""
    # Strip faint alpha haze first
    r, g, b, a = img.split()
    a_clean = a.point(lambda v: 255 if v >= 140 else 0)
    img = Image.merge("RGBA", (r, g, b, a_clean))
    bbox = img.getbbox()
    if bbox:
        img = img.crop(bbox)

    tw, th = target_size
    avail_w = max(4, tw - pad * 2 - (2 if add_outline else 0))
    avail_h = max(4, th - pad * 2 - (2 if add_outline else 0))
    scale = min(avail_w / img.width, avail_h / img.height)
    nw = max(4, int(round(img.width * scale)))
    nh = max(4, int(round(img.height * scale)))

    # Premultiply onto warm neutral before BOX resize to avoid dark/white fringe bleeding
    bg = Image.new("RGBA", img.size, (180, 155, 135, 255))
    comp = Image.alpha_composite(bg, img).convert("RGB")
    small_rgb = comp.resize((nw, nh), Image.Resampling.BOX)
    small_a = img.getchannel("A").resize((nw, nh), Image.Resampling.BOX).point(lambda v: 255 if v >= 115 else 0)

    # Quantize RGB with MEDIANCUT and NO dithering for clean flat pixel clusters
    quant_rgb = small_rgb.quantize(colors=colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")
    small = Image.merge("RGBA", (*quant_rgb.split(), small_a))

    canvas = Image.new("RGBA", (tw, th), (0, 0, 0, 0))
    ox = (tw - nw) // 2
    oy = (th - pad - nh) if anchor_bottom else ((th - nh) // 2)
    canvas.paste(small, (ox, oy), small)

    if add_outline:
        px = canvas.load()
        to_outline: list[tuple[int, int]] = []
        for y in range(th):
            for x in range(tw):
                if px[x, y][3] == 0:
                    for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                        nx, ny = x + dx, y + dy
                        if 0 <= nx < tw and 0 <= ny < th and px[nx, ny][3] == 255:
                            to_outline.append((x, y))
                            break
        for x, y in to_outline:
            px[x, y] = OUTLINE_DARK

    return canvas


def crisp_quantize_opaque(img: Image.Image, target_size: tuple[int, int], colors: int = 40) -> Image.Image:
    tw, th = target_size
    src_ratio = img.width / img.height
    dst_ratio = tw / th
    if abs(src_ratio - dst_ratio) > 0.02:
        if src_ratio > dst_ratio:
            nw = int(img.height * dst_ratio)
            x0 = (img.width - nw) // 2
            img = img.crop((x0, 0, x0 + nw, img.height))
        else:
            nh = int(img.width / dst_ratio)
            y0 = (img.height - nh) // 2
            img = img.crop((0, y0, img.width, y0 + nh))
    small = img.convert("RGB").resize((tw, th), Image.Resampling.BOX)
    quant = small.quantize(colors=colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGBA")
    return quant


def make_walk_frame(base_cell: Image.Image, step_type: int) -> Image.Image:
    if step_type in (0, 2):
        return base_cell.copy()
    w, h = base_cell.size
    split_y = h - 10
    out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    upper = base_cell.crop((0, 0, w, split_y))
    out.paste(upper, (0, -1), upper)
    left_leg = base_cell.crop((0, split_y, w // 2, h))
    right_leg = base_cell.crop((w // 2, split_y, w, h))
    if step_type == 1:
        out.paste(left_leg, (0, split_y - 3), left_leg)
        out.paste(right_leg, (w // 2, split_y - 1), right_leg)
    else:
        out.paste(left_leg, (0, split_y - 1), left_leg)
        out.paste(right_leg, (w // 2, split_y - 3), right_leg)
    return out


def build_cozy_tileset(props: dict[str, Image.Image]) -> None:
    """Build a cohesive, soothing Fields-of-Mistria / Stardew warm pastel-meadow 256x192 tileset (32x32 cells).
    Avoids noisy AI grass speckles; uses clean hand-crafted pixel clusters + organic scalloped path/water borders.
    """
    atlas = Image.new("RGBA", (TILE * 8, TILE * 6), (0, 0, 0, 0))

    # Warm harmonious palette (soft olive-meadow greens, honey-ochre paths, slate cobblestones, sky-teal water)
    G_BASE = (134, 184, 102, 255)
    G_LIGHT = (152, 198, 114, 255)
    G_SHADE = (114, 164, 86, 255)
    G_DEEP = (94, 142, 72, 255)

    D_BASE = (214, 174, 124, 255)
    D_LIGHT = (228, 190, 142, 255)
    D_SHADE = (192, 150, 104, 255)
    D_BORDER = (162, 122, 82, 255)

    S_MORTAR = (124, 118, 116, 255)
    S_BASE = (182, 176, 168, 255)
    S_LIGHT = (206, 200, 190, 255)
    S_SHADE = (152, 146, 140, 255)

    W_BASE = (98, 176, 208, 255)
    W_DEEP = (82, 156, 192, 255)
    W_LIGHT = (148, 210, 232, 255)
    W_FOAM = (232, 248, 252, 255)

    WOOD_D = (108, 68, 44, 255)
    WOOD_M = (162, 108, 68, 255)
    WOOD_L = (194, 140, 92, 255)
    WOOD_H = (216, 166, 116, 255)

    def put(col: int, row: int, img: Image.Image) -> None:
        atlas.paste(img, (col * TILE, row * TILE))

    def make_grass(seed: int) -> Image.Image:
        t = Image.new("RGBA", (TILE, TILE), G_BASE)
        px = t.load()
        rng = random.Random(100 + seed)
        # Soft organic patches (2x2 / 3x2 clusters, never single-pixel noise!)
        for _ in range(10):
            cx, cy = rng.randrange(0, TILE - 3), rng.randrange(0, TILE - 2)
            col = G_LIGHT if rng.random() < 0.55 else G_SHADE
            for dx in range(rng.choice([2, 3])):
                for dy in range(2):
                    px[(cx + dx) % TILE, (cy + dy) % TILE] = col
        # Cute little 3-blade pixel grass tufts
        for _ in range(3 if seed > 0 else 1):
            tx, ty = rng.randrange(3, TILE - 4), rng.randrange(4, TILE - 3)
            px[tx, ty] = G_DEEP
            px[tx - 1, ty - 1] = G_DEEP
            px[tx + 1, ty - 1] = G_DEEP
            px[tx, ty - 1] = G_LIGHT
            px[tx, ty - 2] = G_LIGHT
        return t

    def draw_flower_cluster(t: Image.Image, petal: tuple, center: tuple, coords: list[tuple[int, int]]) -> Image.Image:
        out = t.copy()
        px = out.load()
        for fx, fy in coords:
            # Leaf base
            px[fx - 1, fy + 2] = G_DEEP
            px[fx + 1, fy + 2] = G_DEEP
            px[fx, fy + 2] = (84, 134, 66, 255)
            # 5-pixel blossom
            for dx, dy in [(-1, 0), (1, 0), (0, -1), (0, 1), (-1, -1), (1, -1)]:
                px[fx + dx, fy + dy] = petal
            px[fx, fy] = center
        return out

    g0 = make_grass(0)
    g1 = make_grass(1)
    g2 = make_grass(2)
    put(0, 0, g0)
    put(1, 0, g1)
    put(2, 0, g2)
    put(3, 0, draw_flower_cluster(g0, (252, 248, 238, 255), (246, 204, 84, 255), [(8, 9), (22, 19), (13, 25)]))
    put(4, 0, draw_flower_cluster(g1, (250, 216, 92, 255), (232, 142, 66, 255), [(9, 8), (23, 15), (11, 23)]))
    put(5, 0, make_grass(5))

    # Cobblestone platform (7,0) & edge (6,0)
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
                if yy == by:
                    spx[xx, yy] = S_LIGHT
                elif yy == by + bh - 1:
                    spx[xx, yy] = S_SHADE
                else:
                    spx[xx, yy] = S_BASE
    stone_edge = stone.copy()
    epx = stone_edge.load()
    for x in range(TILE):
        epx[x, 25] = S_LIGHT
        epx[x, 26] = S_LIGHT
        for y in range(27, TILE):
            epx[x, y] = (104, 96, 96, 255) if y < 31 else OUTLINE_DARK
    put(6, 0, stone_edge)
    put(7, 0, stone)

    # Row 1: Warm honey-ochre dirt & scalloped grass borders
    def make_dirt(seed: int) -> Image.Image:
        t = Image.new("RGBA", (TILE, TILE), D_BASE)
        px = t.load()
        rng = random.Random(200 + seed)
        for _ in range(8):
            cx, cy = rng.randrange(1, TILE - 3), rng.randrange(1, TILE - 3)
            col = D_LIGHT if rng.random() < 0.5 else D_SHADE
            px[cx, cy] = col
            px[cx + 1, cy] = col
        return t

    d0 = make_dirt(0)
    d1 = make_dirt(1)
    d1_px = d1.load()
    for sx, sy in [(6, 9), (21, 7), (13, 22), (25, 24)]:
        d1_px[sx, sy] = S_BASE
        d1_px[sx + 1, sy] = S_LIGHT
        d1_px[sx, sy + 1] = S_SHADE
    put(0, 1, d0)
    put(1, 1, d1)

    # Scalloped grass-over-dirt borders: top(2,1), bottom(3,1), left(4,1), right(5,1)
    for idx, side in enumerate(["top", "bottom", "left", "right"]):
        t = d0.copy()
        tp = t.load()
        gp = g0.load()
        for i in range(TILE):
            depth = int(7 + 2.5 * math.sin(i * math.pi / 8.0))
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

    # Boardwalk (6,1) & Tilled garden soil (7,1)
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
            s_px[x, ry - 1] = (148, 102, 70, 255)
            s_px[x, ry] = (102, 66, 44, 255)
            s_px[x, ry + 1] = (102, 66, 44, 255)
    put(7, 1, soil)

    # Row 2: 3-frame animated stream water (0..2) + scalloped grassy banks (3..6) + stepping stone (7)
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
            depth = int(9 + 2.0 * math.sin(i * math.pi / 8.0))
            for j in range(TILE):
                if side == "left":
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
                elif side == "top":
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
        put(3 + idx, 2, t)

    step_st = w0.copy()
    step_st.paste(stone.crop((6, 6, 26, 24)), (6, 7))
    put(7, 2, step_st)

    # Row 3: Bridge planks (0,3), bridge railings (1..2,3), clean pixel wooden fences (3..5,3), stone wall (6,3), small bush (7,3)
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
        for y in range(10, TILE):
            for dx in range(6):
                rtp[px_x + dx, y] = OUTLINE_DARK if (dx in (0, 5) or y == 10) else (WOOD_H if dx < 3 else WOOD_M)
    put(1, 3, rail_top)

    rail_bot = Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0))
    rbp = rail_bot.load()
    for x in range(TILE):
        for y in range(6, 13):
            rbp[x, y] = OUTLINE_DARK if y in (6, 12) else (WOOD_H if y < 9 else WOOD_M)
    for px_x in [5, 21]:
        for y in range(0, 20):
            for dx in range(6):
                rbp[px_x + dx, y] = OUTLINE_DARK if (dx in (0, 5) or y == 19) else (WOOD_H if dx < 3 else WOOD_M)
    put(2, 3, rail_bot)

    # Crisp pixel picket fence post (3,3), horizontal (4,3), vertical (5,3)
    f_post = Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0))
    fpp = f_post.load()
    for y in range(6, 28):
        for x in range(12, 20):
            fpp[x, y] = OUTLINE_DARK if (x in (12, 19) or y in (6, 27)) else (WOOD_H if x < 16 else WOOD_M)
    put(3, 3, f_post)

    f_h = Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0))
    fhp = f_h.load()
    for ry in [12, 20]:
        for x in range(TILE):
            for dy in range(4):
                fhp[x, ry + dy] = OUTLINE_DARK if dy in (0, 3) else WOOD_L
    for px_x in [4, 20]:
        for y in range(6, 28):
            for dx in range(6):
                fhp[px_x + dx, y] = OUTLINE_DARK if (dx in (0, 5) or y in (6, 27)) else (WOOD_H if dx < 3 else WOOD_M)
    put(4, 3, f_h)

    f_v = Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0))
    fvp = f_v.load()
    for y in range(TILE):
        for x in range(12, 20):
            fvp[x, y] = OUTLINE_DARK if x in (12, 19) else (WOOD_H if x < 16 else WOOD_M)
    for ry in [8, 22]:
        for x in range(10, 22):
            fvp[x, ry] = OUTLINE_DARK
            fvp[x, ry + 1] = WOOD_H
    put(5, 3, f_v)

    put(6, 3, stone_edge)
    put(7, 3, props["bush_tile"])

    # Row 4: Transparent flower overlays (0,4), (1,4), wheat (2,4), crate (3,4), mailbox (4,4), lamp (5,4)/(6,4)
    flw_pink = draw_flower_cluster(Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0)), (248, 146, 176, 255), (252, 232, 118, 255), [(8, 9), (22, 8), (13, 21), (24, 22)])
    flw_blue = draw_flower_cluster(Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0)), (126, 178, 242, 255), (252, 248, 238, 255), [(9, 10), (22, 11), (14, 22)])
    put(0, 4, flw_pink)
    put(1, 4, flw_blue)

    wheat = Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0))
    whp = wheat.load()
    for gx in [6, 13, 20, 26]:
        for y in range(13, 27):
            whp[gx, y] = G_DEEP
            whp[gx + 1, y] = (118, 168, 84, 255)
        for y in range(7, 14):
            whp[gx, y] = (246, 210, 96, 255)
            whp[gx + 1, y] = (224, 176, 72, 255)
    put(2, 4, wheat)
    put(3, 4, props["crate"])
    put(4, 4, props["mailbox"])

    lamp_b = Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0))
    lbp = lamp_b.load()
    for y in range(24, 30):
        for x in range(10, 22):
            lbp[x, y] = OUTLINE_DARK if (x in (10, 21) or y in (24, 29)) else (96, 98, 108, 255)
    for y in range(0, 25):
        for x in range(14, 18):
            lbp[x, y] = OUTLINE_DARK if x in (14, 17) else (118, 120, 132, 255)
    put(5, 4, lamp_b)

    lamp_h = Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0))
    lhp = lamp_h.load()
    for y in range(18, TILE):
        for x in range(14, 18):
            lhp[x, y] = OUTLINE_DARK if x in (14, 17) else (118, 120, 132, 255)
    for y in range(6, 19):
        for x in range(9, 23):
            if x in (9, 22) or y in (6, 18):
                lhp[x, y] = OUTLINE_DARK
            else:
                lhp[x, y] = (255, 232, 148, 255)
    put(6, 4, lamp_h)
    put(7, 4, g2)

    # Row 5: Bench tiles, signpost tile, flowerpot (3,5), doormat (4,5), gate (5,5), steps (6,5), flower (7,5)
    put(0, 5, f_h)
    put(1, 5, f_h)
    put(2, 5, f_post)
    put(3, 5, props["flowerpot"])

    doormat = d0.copy()
    dmp = doormat.load()
    for y in range(8, 24):
        for x in range(5, 27):
            dmp[x, y] = OUTLINE_DARK if (x in (5, 26) or y in (8, 23)) else (196, 98, 86, 255)
    put(4, 5, doormat)
    put(5, 5, f_h)
    put(6, 5, stone)
    put(7, 5, props["wildflower"])

    atlas.save(ROOT / "assets/tilesets/pastoral_tileset.png", "PNG")
    print("Saved cohesive pastoral_tileset.png (256x192)")


def main() -> None:
    ai_jobs = {
        "title_backdrop": {
            "prompt": (
                "Cozy Ghibli and Fields of Mistria inspired pastel pixel art countryside panorama, "
                "soft warm morning sunlight, gentle rolling sage-green meadow hills, blooming pink cherry blossom tree, "
                "charming small cottage with warm terracotta roof, clear sparkling brook, clean flat color clusters, "
                "no harsh contrast, no text, no UI"
            ),
            "size": "1536x1024",
            "transparent": False,
        },
        "boy_portrait": {
            "prompt": (
                "Fields of Mistria and Stardew Valley style anime pixel art character portrait bust, "
                "handsome gentle young country boy, fluffy warm dark-brown hair, expressive warm brown eyes, "
                "soft smile, sky-blue collared shirt under olive-green overalls, clean bold dark-brown lineart, "
                "flat cel-shaded pastel colors on solid warm cream-sage background, centered, no text"
            ),
            "size": "1024x1024",
            "transparent": False,
        },
        "girl_portrait": {
            "prompt": (
                "Fields of Mistria and Stardew Valley style anime pixel art character portrait bust, "
                "sweet cheerful young country girl, soft chestnut-brown hair with cute pink ribbon bow, "
                "sparkling warm brown eyes, gentle smile, coral-rose dress with cream pinafore apron, "
                "clean bold dark-brown lineart, flat cel-shaded pastel colors on solid soft peach-cream background, centered, no text"
            ),
            "size": "1024x1024",
            "transparent": False,
        },
        "boy_down": {
            "prompt": (
                "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character facing directly forward (front view), "
                "young boy with fluffy brown hair, large clear dark eyes, sky-blue shirt, olive overalls, brown boots, "
                "clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
            ),
            "size": "1024x1024",
            "transparent": True,
        },
        "boy_up": {
            "prompt": (
                "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character facing directly away (back view), "
                "showing back of fluffy brown hair, sky-blue sleeves, back of olive overalls, brown boots, "
                "clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
            ),
            "size": "1024x1024",
            "transparent": True,
        },
        "boy_right": {
            "prompt": (
                "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character walking/facing right (side profile view), "
                "young boy with fluffy brown hair, one clear eye, sky-blue sleeve, olive overalls, brown boots, "
                "clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
            ),
            "size": "1024x1024",
            "transparent": True,
        },
        "girl_down": {
            "prompt": (
                "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character facing directly forward (front view), "
                "young girl with chestnut hair and pink bow, large clear dark eyes, coral-pink dress with white apron, brown boots, "
                "clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
            ),
            "size": "1024x1024",
            "transparent": True,
        },
        "girl_up": {
            "prompt": (
                "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character facing directly away (back view), "
                "showing back of chestnut hair with pink ribbon bow, coral-pink dress and white apron ties, brown boots, "
                "clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
            ),
            "size": "1024x1024",
            "transparent": True,
        },
        "girl_right": {
            "prompt": (
                "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character facing right (side profile view), "
                "young girl with chestnut hair and pink bow, one clear eye, coral-pink dress with white apron, brown boots, "
                "clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
            ),
            "size": "1024x1024",
            "transparent": True,
        },
        "cottage": {
            "prompt": (
                "Top-down 3/4 RPG overworld building sprite, cozy fairytale pastoral cottage, warm terracotta roof tiles, "
                "cream timber-framed walls, arched wooden front door, flower window boxes, stone chimney, "
                "clean bold dark-brown outline, flat cel-shaded warm colors, isolated on transparent background, no ground grass, no text"
            ),
            "size": "1024x1024",
            "transparent": True,
        },
        "oak_tree": {
            "prompt": (
                "Top-down 3/4 RPG overworld tree sprite, cute round fluffy lush sage-green oak tree with warm brown trunk, "
                "clean clustered leaf shapes like Fields of Mistria, bold dark-brown outline, flat cel-shaded colors, "
                "isolated on transparent background, no ground grass, no text"
            ),
            "size": "1024x1024",
            "transparent": True,
        },
        "cherry_tree": {
            "prompt": (
                "Top-down 3/4 RPG overworld tree sprite, cute round fluffy blooming pastel-pink cherry blossom tree with warm brown trunk, "
                "clean clustered petal shapes like Fields of Mistria, bold dark-brown outline, flat cel-shaded colors, "
                "isolated on transparent background, no ground grass, no text"
            ),
            "size": "1024x1024",
            "transparent": True,
        },
        "station_shelter": {
            "prompt": (
                "Top-down 3/4 RPG overworld building sprite, charming tiny wooden countryside train stop pavilion shelter, "
                "warm terracotta tiled roof, wooden pillars, cozy bench inside, small clock/sign, "
                "clean bold dark-brown outline, flat cel-shaded warm colors, isolated on transparent background, no ground, no text"
            ),
            "size": "1024x1024",
            "transparent": True,
        },
        "bush_large": {
            "prompt": (
                "Top-down 3/4 RPG overworld shrub sprite, cute plump round green berry bush dotted with tiny pink blossoms, "
                "clean bold dark-brown outline, flat cel-shaded colors, isolated on transparent background, no text"
            ),
            "size": "1024x1024",
            "transparent": True,
        },
        "wooden_bench": {
            "prompt": (
                "Top-down 3/4 RPG overworld prop sprite, cozy warm oak park bench facing forward with wooden backrest and iron armrests, "
                "clean bold dark-brown outline, flat cel-shaded colors, isolated on transparent background, no text"
            ),
            "size": "1024x1024",
            "transparent": True,
        },
        "signpost": {
            "prompt": (
                "Top-down 3/4 RPG overworld prop sprite, cute rustic wooden arrow signpost on sturdy wooden post, "
                "clean bold dark-brown outline, flat cel-shaded colors, isolated on transparent background, no text"
            ),
            "size": "1024x1024",
            "transparent": True,
        },
        "wildflower": {
            "prompt": (
                "Top-down 3/4 RPG overworld prop sprite, charming little bouquet clump of blooming pink, yellow, and sky-blue wildflowers with green leaves, "
                "clean bold dark-brown outline, flat cel-shaded colors, isolated on transparent background, no text"
            ),
            "size": "1024x1024",
            "transparent": True,
        },
        "crate": {
            "prompt": (
                "Top-down 3/4 RPG overworld prop sprite, neat cute wooden storage crate box, warm honey wood planks, "
                "clean bold dark-brown outline, flat cel-shaded colors, isolated on transparent background, no text"
            ),
            "size": "1024x1024",
            "transparent": True,
        },
        "mailbox": {
            "prompt": (
                "Top-down 3/4 RPG overworld prop sprite, cute cozy red country mailbox on wooden post with little flag, "
                "clean bold dark-brown outline, flat cel-shaded colors, isolated on transparent background, no text"
            ),
            "size": "1024x1024",
            "transparent": True,
        },
        "flowerpot": {
            "prompt": (
                "Top-down 3/4 RPG overworld prop sprite, cute round terracotta flowerpot overflowing with pink and yellow blossoms, "
                "clean bold dark-brown outline, flat cel-shaded colors, isolated on transparent background, no text"
            ),
            "size": "1024x1024",
            "transparent": True,
        },
    }

    raw_results: dict[str, Image.Image] = {}
    with ThreadPoolExecutor(max_workers=3) as pool:
        futs = {
            pool.submit(call_image_api, key, spec["prompt"], spec["size"], spec["transparent"]): key
            for key, spec in ai_jobs.items()
        }
        for fut in as_completed(futs):
            k = futs[fut]
            raw_results[k] = fut.result()
            print(f"Generated: {k}", flush=True)

    # 1. Title backdrop (480x270 crisp quantized pastel pixel panorama)
    backdrop = crisp_quantize_opaque(raw_results["title_backdrop"], (480, 270), colors=48)
    backdrop.save(ROOT / "assets/ui/title_backdrop.png", "PNG")

    # 2. High-clarity 128x128 pixel portraits (eyes & expressions stay super sharp!)
    for g in ("boy", "girl"):
        port = crisp_quantize_opaque(raw_results[f"{g}_portrait"], (128, 128), colors=32)
        # Add clean pixel wood frame
        ppx = port.load()
        for i in range(128):
            for b in range(3):
                ppx[i, b] = OUTLINE_DARK if b == 0 else (162, 108, 68, 255)
                ppx[i, 127 - b] = OUTLINE_DARK if b == 0 else (162, 108, 68, 255)
                ppx[b, i] = OUTLINE_DARK if b == 0 else (162, 108, 68, 255)
                ppx[127 - b, i] = OUTLINE_DARK if b == 0 else (162, 108, 68, 255)
        port.save(ROOT / f"assets/sprites/characters/{g}_portrait.png", "PNG")

    # 3. Crisp 48x64 per-frame character sprite sheets (192x256 total) with 1px dark-warm outline
    cw, ch = 48, 64
    for g in ("boy", "girl"):
        c_down = crisp_quantize_rgba(raw_results[f"{g}_down"], (cw, ch), colors=20, pad=2, add_outline=True, anchor_bottom=True)
        c_up = crisp_quantize_rgba(raw_results[f"{g}_up"], (cw, ch), colors=20, pad=2, add_outline=True, anchor_bottom=True)
        c_right = crisp_quantize_rgba(raw_results[f"{g}_right"], (cw, ch), colors=20, pad=2, add_outline=True, anchor_bottom=True)
        c_left = c_right.transpose(Image.Transpose.FLIP_LEFT_RIGHT)

        sheet = Image.new("RGBA", (cw * 4, ch * 4), (0, 0, 0, 0))
        for r_idx, pose in enumerate((c_down, c_up, c_left, c_right)):
            for c_idx in range(4):
                frame = make_walk_frame(pose, c_idx)
                sheet.paste(frame, (c_idx * cw, r_idx * ch))
        sheet.save(ROOT / f"assets/sprites/characters/{g}_sheet.png", "PNG")
        print(f"Saved crisp {g}_sheet.png -> {sheet.size}")

    # 4. Crisp 2x world props with soft ground shadow & clean pixel outlines
    def add_ground_shadow(sp: Image.Image, sw: int, sh: int) -> Image.Image:
        out = Image.new("RGBA", sp.size, (0, 0, 0, 0))
        spx = out.load()
        cx, cy = sp.width // 2, sp.height - sh // 2 - 1
        for y in range(cy - sh // 2, cy + sh // 2 + 1):
            for x in range(cx - sw // 2, cx + sw // 2 + 1):
                if 0 <= x < sp.width and 0 <= y < sp.height:
                    if ((x - cx) / max(1, sw / 2)) ** 2 + ((y - cy) / max(1, sh / 2)) ** 2 <= 1.0:
                        spx[x, y] = (46, 62, 42, 85)
        out.paste(sp, (0, 0), sp)
        return out

    cottage = add_ground_shadow(crisp_quantize_rgba(raw_results["cottage"], (160, 160), colors=32, pad=3, add_outline=True, anchor_bottom=True), 136, 18)
    cottage.save(ROOT / "assets/sprites/props/cottage.png", "PNG")

    oak = add_ground_shadow(crisp_quantize_rgba(raw_results["oak_tree"], (96, 128), colors=24, pad=3, add_outline=True, anchor_bottom=True), 56, 14)
    oak.save(ROOT / "assets/sprites/props/oak_tree.png", "PNG")

    cherry = add_ground_shadow(crisp_quantize_rgba(raw_results["cherry_tree"], (96, 128), colors=24, pad=3, add_outline=True, anchor_bottom=True), 56, 14)
    cherry.save(ROOT / "assets/sprites/props/cherry_tree.png", "PNG")

    shelter = add_ground_shadow(crisp_quantize_rgba(raw_results["station_shelter"], (128, 96), colors=28, pad=3, add_outline=True, anchor_bottom=True), 108, 14)
    shelter.save(ROOT / "assets/sprites/props/station_shelter.png", "PNG")

    bush = add_ground_shadow(crisp_quantize_rgba(raw_results["bush_large"], (64, 48), colors=20, pad=2, add_outline=True, anchor_bottom=True), 48, 10)
    bush.save(ROOT / "assets/sprites/props/bush_large.png", "PNG")

    bench = add_ground_shadow(crisp_quantize_rgba(raw_results["wooden_bench"], (64, 48), colors=20, pad=2, add_outline=True, anchor_bottom=True), 52, 10)
    bench.save(ROOT / "assets/sprites/props/wooden_bench.png", "PNG")

    sign = add_ground_shadow(crisp_quantize_rgba(raw_results["signpost"], (32, 48), colors=16, pad=2, add_outline=True, anchor_bottom=True), 20, 6)
    sign.save(ROOT / "assets/sprites/props/signpost.png", "PNG")

    flw = crisp_quantize_rgba(raw_results["wildflower"], (32, 32), colors=18, pad=2, add_outline=True, anchor_bottom=True)
    flw.save(ROOT / "assets/sprites/props/wildflower_pickable.png", "PNG")

    tile_props = {
        "bush_tile": crisp_quantize_rgba(raw_results["bush_large"], (32, 32), colors=16, pad=2, add_outline=True, anchor_bottom=True),
        "crate": crisp_quantize_rgba(raw_results["crate"], (32, 32), colors=16, pad=2, add_outline=True, anchor_bottom=True),
        "mailbox": crisp_quantize_rgba(raw_results["mailbox"], (32, 32), colors=16, pad=2, add_outline=True, anchor_bottom=True),
        "flowerpot": crisp_quantize_rgba(raw_results["flowerpot"], (32, 32), colors=18, pad=2, add_outline=True, anchor_bottom=True),
        "wildflower": flw,
    }
    build_cozy_tileset(tile_props)
    print("Cozy pixel art overhaul completed!")


if __name__ == "__main__":
    main()
