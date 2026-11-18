#!/usr/bin/env python3
"""Deterministic Winter Tree & Crisp Foliage Outline Generator.

1. Upgrades lineless Sunnyside tree/shrub sprites (tree_01_strip4, tree_02_strip4, tree_spruce,
   tree_sapling, forest_oak, round_shrub, bramble_bush, apple_bush) by stripping muddy baked
   grey shadow rings and adding a clean 1px #3E2B26 dark pixel outline (100% idempotent).
2. Generates dedicated Stardew-style winter tree textures in assets/sprites/props/winter/:
   - Conifers (tall_pine, tree_spruce, tall_cypress): deep frosted winter spruce-green needles
     with sculpted multi-tone white snow ledges resting on upper bough tiers.
   - Deciduous (oak_tree, cherry_tree, tall_oak, tall_cherry, tall_broadleaf, forest_oak,
     tree_01, tree_02, tree_sapling): bare sculpted woody branches & twigs radiating from the
     original trunk, topped with puffy scalloped winter snow cushions (zero flat white blobs,
     zero summer apples in winter).
"""

from __future__ import annotations

import math
import random
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
WINTER_DIR = ROOT / "assets" / "sprites" / "props" / "winter"
OUTLINE = (62, 43, 38, 255)  # #3E2B26

SNOW_TOP = (250, 253, 255, 255)
SNOW_MID = (224, 238, 250, 255)
SNOW_SHADE = (168, 194, 222, 255)
SNOW_DEEP = (128, 156, 190, 255)

PINE_HI = (68, 112, 104, 255)
PINE_MID = (48, 86, 82, 255)
PINE_DARK = (32, 62, 62, 255)
PINE_DEEP = (22, 44, 48, 255)

BARK_HI = (142, 98, 74, 255)
BARK_MID = (108, 72, 54, 255)
BARK_DARK = (78, 50, 38, 255)


def has_dark_outline(img: Image.Image) -> bool:
    px = img.load()
    w, h = img.size
    lums: list[float] = []
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a >= 200:
                if any(
                    nx < 0 or nx >= w or ny < 0 or ny >= h or px[nx, ny][3] < 40
                    for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1))
                ):
                    lums.append((0.299 * r + 0.587 * g + 0.114 * b) / 255.0)
    return (sum(lums) / max(1, len(lums))) < 0.23


def strip_outer_outline(img: Image.Image) -> Image.Image:
    w, h = img.size
    out = img.copy()
    px = out.load()
    src = img.load()
    for y in range(h):
        for x in range(w):
            r, g, b, a = src[x, y]
            if a == 0:
                continue
            lum = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0
            if lum < 0.24:
                if any(
                    nx < 0 or nx >= w or ny < 0 or ny >= h or src[nx, ny][3] < 40
                    for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1))
                ):
                    px[x, y] = (0, 0, 0, 0)
    return out


def add_1px_outline_clamped(img: Image.Image) -> Image.Image:
    """Add a crisp 1px OUTLINE around opaque pixels, eroding 1px only where touching canvas border."""
    w, h = img.size
    work = img.copy()
    wpx = work.load()
    # Clear any opaque pixel directly on extreme border so 1px outline fits inside canvas without clipping
    for x in range(w):
        if wpx[x, 0][3] > 0 and wpx[x, 0] != OUTLINE:
            wpx[x, 0] = OUTLINE
        if wpx[x, h - 1][3] > 0 and wpx[x, h - 1] != OUTLINE:
            wpx[x, h - 1] = OUTLINE
    for y in range(h):
        if wpx[0, y][3] > 0 and wpx[0, y] != OUTLINE:
            wpx[0, y] = OUTLINE
        if wpx[w - 1, y][3] > 0 and wpx[w - 1, y] != OUTLINE:
            wpx[w - 1, y] = OUTLINE

    out = work.copy()
    opx = out.load()
    to_outline: list[tuple[int, int]] = []
    for y in range(h):
        for x in range(w):
            if wpx[x, y][3] == 0:
                for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h and wpx[nx, ny][3] >= 200 and wpx[nx, ny] != OUTLINE:
                        to_outline.append((x, y))
                        break
    for x, y in to_outline:
        opx[x, y] = OUTLINE
    return out


def clean_and_outline_cell(cell: Image.Image) -> Image.Image:
    """Strip semi-transparent / grey ground shadow ring and add crisp 1px #3E2B26 outline."""
    w, h = cell.size
    cleaned = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    src = cell.load()
    dst = cleaned.load()
    for y in range(h):
        for x in range(w):
            r, g, b, a = src[x, y]
            if a < 185:
                continue
            # Remove flat neutral-grey baked ground ring near bottom of Sunnyside shrubs/trees
            is_neutral_grey = (abs(r - g) <= 14 and abs(g - b) <= 16 and abs(r - b) <= 20 and r > 90 and y >= int(h * 0.58))
            if is_neutral_grey:
                continue
            dst[x, y] = (r, g, b, 255)
    return add_1px_outline_clamped(cleaned)


def upgrade_sunnyside_outlines() -> None:
    single_targets = [
        ROOT / "assets/sprites/props/sunnyside/tree_spruce.png",
        ROOT / "assets/sprites/props/sunnyside/tree_sapling.png",
        ROOT / "assets/sprites/props/sunnyside/forest_oak.png",
        ROOT / "assets/sprites/props/sunnyside/round_shrub.png",
        ROOT / "assets/sprites/props/sunnyside/bramble_bush.png",
        ROOT / "assets/sprites/props/sunnyside/apple_bush.png",
    ]
    for path in single_targets:
        if not path.exists():
            continue
        im = Image.open(path).convert("RGBA")
        if has_dark_outline(im):
            continue
        # Ensure tree_spruce has a visible 3px trunk stub at bottom before outlining
        if path.name == "tree_spruce.png":
            px = im.load()
            for y in range(26, 31):
                for x in range(14, 18):
                    px[x, y] = BARK_HI if x == 15 else BARK_MID
        out = clean_and_outline_cell(im)
        out.save(path, "PNG")
        print(f"Added crisp 1px outline to {path.name}")

    strip_targets = [
        (ROOT / "assets/sprites/plants/tree_01_strip4.png", 4),
        (ROOT / "assets/sprites/plants/tree_02_strip4.png", 4),
    ]
    for path, frames in strip_targets:
        if not path.exists():
            continue
        im = Image.open(path).convert("RGBA")
        fw = im.width // frames
        fh = im.height
        first_cell = im.crop((0, 0, fw, fh))
        if has_dark_outline(first_cell):
            continue
        out_strip = Image.new("RGBA", im.size, (0, 0, 0, 0))
        for i in range(frames):
            cell = im.crop((i * fw, 0, (i + 1) * fw, fh))
            out_strip.paste(clean_and_outline_cell(cell), (i * fw, 0))
        out_strip.save(path, "PNG")
        print(f"Added crisp 1px outline to {path.name} ({frames} frames)")


def _is_bark_pixel(r: int, g: int, b: int, y: int, h: int) -> bool:
    if r > g + 8 and g >= b - 6 and r < 185:
        # Exclude pink/red blossoms/apples high in canopy unless dark wood
        if y < int(h * 0.42) and r > 135:
            return False
        return True
    # Grey-brown trunk on tall_cypress
    if y > int(h * 0.80) and abs(r - g) < 22 and r < 140:
        return True
    return False


def make_winter_conifer(src_img: Image.Image, snow_cap_depth: int = 5) -> Image.Image:
    """Build a snow-laden winter pine/spruce/cypress: deep evergreen needles + snow ledges on upper ridges."""
    core = strip_outer_outline(src_img)
    w, h = core.size
    cpx = core.load()
    out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    opx = out.load()

    # Precompute foliage mask & luminances
    is_foliage = [[False] * h for _ in range(w)]
    lum_map = [[0.0] * h for _ in range(w)]
    for y in range(h):
        for x in range(w):
            r, g, b, a = cpx[x, y]
            if a < 180:
                continue
            # Skip flat baked grey ground oval if present (like oak_tree)
            if y > int(h * 0.86) and abs(r - g) <= 10 and abs(g - b) <= 10 and r > 140:
                continue
            lum = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0
            lum_map[x][y] = lum
            if _is_bark_pixel(r, g, b, y, h) and y > int(h * 0.62):
                # Frosted winter bark
                opx[x, y] = BARK_HI if lum > 0.36 else (BARK_MID if lum > 0.24 else BARK_DARK)
            else:
                is_foliage[x][y] = True

    # Measure foliage luminance percentiles so snow caps adapt cleanly to any sprite palette!
    fol_lums = sorted(lum_map[x][y] for x in range(w) for y in range(h) if is_foliage[x][y])
    if not fol_lums:
        return add_1px_outline_clamped(out)
    p30 = fol_lums[int(len(fol_lums) * 0.30)]
    p62 = fol_lums[int(len(fol_lums) * 0.62)]
    p80 = fol_lums[int(len(fol_lums) * 0.80)]

    for y in range(h):
        for x in range(w):
            if not is_foliage[x][y]:
                continue
            lum = lum_map[x][y]
            # Distance from top sky / upper tier notch directly above (x, y)
            sky_dist = 99
            for dy in range(1, snow_cap_depth + 3):
                if y - dy < 0 or not is_foliage[x][y - dy]:
                    sky_dist = dy
                    break
                # Also detect dark tier-underhang crease right above a bright lower bough!
                if dy <= snow_cap_depth and lum - lum_map[x][y - dy] > 0.14:
                    sky_dist = dy + 1
                    break

            scallop = int(round(1.2 * math.sin(x * 0.55 + y * 0.15)))
            eff_cap = max(2, snow_cap_depth + scallop)

            if sky_dist <= eff_cap or lum >= p80:
                if sky_dist <= 2 or lum >= p80 + 0.05:
                    opx[x, y] = SNOW_TOP
                elif sky_dist <= eff_cap - 1 or lum >= p80:
                    opx[x, y] = SNOW_MID
                else:
                    opx[x, y] = SNOW_SHADE
            else:
                # Deep frosted evergreen pine needles underneath snow ledges!
                if lum >= p62:
                    opx[x, y] = PINE_HI
                elif lum >= p30:
                    opx[x, y] = PINE_MID
                elif lum >= p30 * 0.72:
                    opx[x, y] = PINE_DARK
                else:
                    opx[x, y] = PINE_DEEP

    return add_1px_outline_clamped(out)


def _draw_branch_seg(px, w: int, h: int, x0: float, y0: float, x1: float, y1: float, r0: float, r1: float, mask=None) -> None:
    steps = max(4, int(math.hypot(x1 - x0, y1 - y0) * 2.0))
    for i in range(steps + 1):
        t = i / float(steps)
        cx = x0 + (x1 - x0) * t
        cy = y0 + (y1 - y0) * t
        rad = r0 + (r1 - r0) * t
        ir = int(math.ceil(rad))
        for dy in range(-ir, ir + 1):
            for dx in range(-ir, ir + 1):
                if dx * dx + dy * dy <= rad * rad + 0.25:
                    ix, iy = int(round(cx + dx)), int(round(cy + dy))
                    if 1 <= ix < w - 1 and 1 <= iy < h - 1:
                        if mask is not None and not mask[ix][iy]:
                            continue
                        if dx < 0 and dy <= 0 and rad >= 1.2:
                            px[ix, iy] = BARK_HI
                        elif dx > 0 or dy > 0:
                            px[ix, iy] = BARK_DARK
                        else:
                            px[ix, iy] = BARK_MID


def _draw_snow_pillow(px, w: int, h: int, cx: float, cy: float, rx: float, ry: float, mask=None) -> None:
    """Draw a puffy scalloped winter snow cushion resting on top of a winter branch fork."""
    x_min = max(1, int(cx - rx - 1))
    x_max = min(w - 2, int(cx + rx + 1))
    y_min = max(1, int(cy - ry - 1))
    y_max = min(h - 2, int(cy + ry + 1))
    for y in range(y_min, y_max + 1):
        for x in range(x_min, x_max + 1):
            if mask is not None and not mask[x][y]:
                continue
            nx = (x - cx) / max(1.0, rx)
            # Flatter bottom, puffier dome top + subtle scallop
            scallop = 0.10 * math.sin(x * 0.65)
            ny = (y - cy) / max(1.0, ry * (1.05 if y < cy else 0.72))
            if nx * nx + (ny + scallop) ** 2 <= 1.0:
                if ny < -0.25:
                    px[x, y] = SNOW_TOP
                elif ny < 0.30:
                    px[x, y] = SNOW_MID
                elif ny < 0.68:
                    px[x, y] = SNOW_SHADE
                else:
                    px[x, y] = SNOW_DEEP


def make_winter_deciduous(src_img: Image.Image, seed: int) -> Image.Image:
    """Build a Stardew-style winter deciduous tree: bare woody branches + sculpted snow cushions on forks."""
    core = strip_outer_outline(src_img)
    w, h = core.size
    cpx = core.load()
    out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    opx = out.load()

    canopy_mask = [[False] * h for _ in range(w)]
    trunk_pts: list[tuple[int, int]] = []
    canopy_ys: list[int] = []
    canopy_xs: list[int] = []

    for y in range(h):
        for x in range(w):
            r, g, b, a = cpx[x, y]
            if a < 180:
                continue
            # Skip flat grey baked shadow oval at bottom of oak_tree / cherry_tree
            if y > int(h * 0.85) and abs(r - g) <= 12 and abs(g - b) <= 12 and r > 145:
                continue
            lum = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0
            max_dx = w * 0.13 if y < int(h * 0.88) else w * 0.26
            in_trunk_column = (abs(x - w * 0.5) <= max_dx and y >= int(h * 0.72))
            if _is_bark_pixel(r, g, b, y, h) and in_trunk_column:
                opx[x, y] = BARK_HI if lum > 0.38 else (BARK_MID if lum > 0.24 else BARK_DARK)
                trunk_pts.append((x, y))
            else:
                canopy_mask[x][y] = True
                canopy_xs.append(x)
                canopy_ys.append(y)

    if not canopy_xs:
        return add_1px_outline_clamped(out)

    min_cx, max_cx = min(canopy_xs), max(canopy_xs)
    min_cy, max_cy = min(canopy_ys), max(canopy_ys)
    cw = max(6, max_cx - min_cx)
    ch = max(6, max_cy - min_cy)
    mid_x = (min_cx + max_cx) * 0.5

    # Find trunk fork origin (weld 12px deep inside top of preserved trunk!)
    if trunk_pts:
        top_trunk_y = min(y for _, y in trunk_pts)
        max_trunk_y = max(y for _, y in trunk_pts)
        fork_y = min(max_trunk_y - 3, top_trunk_y + 10)
        fork_xs = [x for x, y in trunk_pts if abs(y - fork_y) <= 5]
        fork_x = sum(fork_xs) / len(fork_xs) if fork_xs else mid_x
    else:
        fork_x = mid_x
        fork_y = max_cy
        _draw_branch_seg(opx, w, h, mid_x, h - 2, mid_x, max_cy - 2, max(1.5, cw * 0.09), max(1.2, cw * 0.07))

    # Allow branches & snow cushions slightly inside/around canopy mask
    rng = random.Random(700 + seed * 31)
    is_small = (w <= 42)

    if is_small:
        # Compact 16px-36px pixel tree: crisp Y-branches + 3 cute snow puffs on crown & side forks!
        trunk_r = 1.6 if w >= 28 else 1.1
        _draw_branch_seg(opx, w, h, fork_x, min(h - 3, fork_y + 4), fork_x, min_cy + ch * 0.52, trunk_r, 1.0)
        boughs = [
            (min_cx + cw * 0.22, min_cy + ch * 0.44),
            (mid_x,              min_cy + ch * 0.22),
            (max_cx - cw * 0.22, min_cy + ch * 0.44),
        ]
        for bx, by in boughs:
            _draw_branch_seg(opx, w, h, fork_x, min_cy + ch * 0.58, bx, by, 1.1, 0.7)
        # Snow pillows on top of the 3 branch tips (leaving bare wood forks clearly visible below!)
        _draw_snow_pillow(opx, w, h, min_cx + cw * 0.24, min_cy + ch * 0.36, max(2.6, cw * 0.22), max(2.0, ch * 0.16), canopy_mask)
        _draw_snow_pillow(opx, w, h, max_cx - cw * 0.24, min_cy + ch * 0.36, max(2.6, cw * 0.22), max(2.0, ch * 0.16), canopy_mask)
        _draw_snow_pillow(opx, w, h, mid_x,              min_cy + ch * 0.18, max(3.2, cw * 0.30), max(2.2, ch * 0.18), canopy_mask)
    else:
        # Large expressive oak / cherry / broadleaf (96x128 .. 128x176):
        # 1) Main trunk extension up into central heart of crown
        core_y = min_cy + ch * 0.56
        _draw_branch_seg(opx, w, h, fork_x, fork_y, mid_x, core_y, cw * 0.072, cw * 0.048)
        # 2) 5 primary boughs radiating to left, upper-left, crown, upper-right, right
        primary_targets = [
            (min_cx + cw * 0.16, min_cy + ch * 0.54, cw * 0.038),
            (min_cx + cw * 0.27, min_cy + ch * 0.28, cw * 0.036),
            (mid_x + rng.uniform(-2, 2), min_cy + ch * 0.16, cw * 0.038),
            (max_cx - cw * 0.27, min_cy + ch * 0.28, cw * 0.036),
            (max_cx - cw * 0.16, min_cy + ch * 0.54, cw * 0.038),
        ]
        twig_tips: list[tuple[float, float, float]] = []
        for idx, (tx, ty, r_mid) in enumerate(primary_targets):
            start_y = core_y + (4.0 if idx in (0, 4) else 0.0)
            mid_bx = (fork_x + tx) * 0.5 + rng.uniform(-3.0, 3.0)
            mid_by = (start_y + ty) * 0.5 - 3.0
            _draw_branch_seg(opx, w, h, mid_x, start_y, mid_bx, mid_by, r_mid * 1.15, r_mid, canopy_mask)
            _draw_branch_seg(opx, w, h, mid_bx, mid_by, tx, ty, r_mid, max(1.1, r_mid * 0.58), canopy_mask)
            twig_tips.append((tx, ty, 1.0))

            # Secondary fork twigs off each primary bough!
            for s_dir in (-1, 1):
                fx = tx + s_dir * cw * 0.085 + rng.uniform(-2.0, 2.0)
                fy = ty - ch * 0.09 + rng.uniform(-2.0, 2.0)
                _draw_branch_seg(opx, w, h, (mid_bx + tx) * 0.5, (mid_by + ty) * 0.5, fx, fy, max(1.2, r_mid * 0.62), 0.9, canopy_mask)
                twig_tips.append((fx, fy, 0.72))

        # 3) Sculpted snow cushions resting on upper crown & bough forks (open gaps let bare branches shine through!)
        for tx, ty, scale_k in twig_tips:
            rx = cw * 0.135 * scale_k
            ry = ch * 0.085 * scale_k
            _draw_snow_pillow(opx, w, h, tx, ty - ry * 0.35, rx, ry, canopy_mask)

        # Grand top snow crest along the very top rim of the canopy + snow notch in main trunk fork!
        _draw_snow_pillow(opx, w, h, mid_x, min_cy + ch * 0.12, cw * 0.22, ch * 0.095, canopy_mask)
        _draw_snow_pillow(opx, w, h, mid_x, core_y - 2.0, cw * 0.09, 3.2, canopy_mask)

    return add_1px_outline_clamped(out)


def make_sculpted_young_spruce_winter() -> Image.Image:
    """Build a crisp 64x64 3-tier snow-laden young pine with exposed trunk."""
    w, h = 64, 64
    out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = out.load()
    cx = 32
    # Exposed warm wooden trunk (y = 48..61)
    for y in range(48, 62):
        half_tw = 4 if y < 58 else 5
        for x in range(cx - half_tw, cx + half_tw):
            px[x, y] = BARK_HI if x < cx - 1 else (BARK_MID if x <= cx + 1 else BARK_DARK)

    # 3 overlapping evergreen bough tiers (bottom -> middle -> top) with scalloped snow caps
    tiers = [
        (28, 51, 4, 21),  # bottom tier
        (17, 38, 3, 17),  # middle tier
        ( 6, 24, 1, 12),  # top crown tier
    ]
    for y_top, y_bot, w_top, w_bot in tiers:
        span = max(1, y_bot - y_top)
        for y in range(y_top, y_bot + 1):
            t = (y - y_top) / float(span)
            half_w = int(round(w_top + (w_bot - w_top) * (t ** 0.88)))
            for x in range(cx - half_w, cx + half_w + 1):
                dx_norm = abs(x - cx) / float(max(1, half_w))
                # Scalloped bottom skirt of bough
                skirt_drop = int(round(2.2 * math.cos(dx_norm * math.pi * 2.5)))
                if y > y_bot - 2 + skirt_drop:
                    continue
                # Upper slope of tier holds thick white snow cap!
                snow_rim = y_top + int(round((span * 0.48) * (0.45 + 0.55 * dx_norm) + 1.2 * math.sin(x * 0.6)))
                if y <= snow_rim - 2:
                    px[x, y] = SNOW_TOP
                elif y <= snow_rim:
                    px[x, y] = SNOW_MID
                elif y == snow_rim + 1:
                    px[x, y] = SNOW_SHADE
                else:
                    px[x, y] = PINE_HI if (x < cx - 2 and y < y_bot - 3) else (PINE_MID if x <= cx + 3 else PINE_DARK)
    return add_1px_outline_clamped(out)


def build_all_winter_trees() -> None:
    WINTER_DIR.mkdir(parents=True, exist_ok=True)

    conifers = {
        "tall_pine":    (ROOT / "assets/sprites/props/tall/tall_pine.png", 5),
        "tall_cypress": (ROOT / "assets/sprites/props/tall/tall_cypress.png", 4),
    }
    for name, (src_path, depth) in conifers.items():
        src = Image.open(src_path).convert("RGBA")
        win = make_winter_conifer(src, snow_cap_depth=depth)
        win.save(WINTER_DIR / f"{name}_winter.png", "PNG")
        print(f"Generated winter conifer: {name}_winter.png {win.size}")

    spruce_win = make_sculpted_young_spruce_winter()
    spruce_win.save(WINTER_DIR / "tree_spruce_winter.png", "PNG")
    print(f"Generated winter conifer: tree_spruce_winter.png {spruce_win.size}")
    deciduous_single = {
        "oak_tree":       (ROOT / "assets/sprites/props/oak_tree.png", 1, 1),
        "cherry_tree":    (ROOT / "assets/sprites/props/cherry_tree.png", 2, 1),
        "tall_oak":       (ROOT / "assets/sprites/props/tall/tall_oak.png", 3, 1),
        "tall_cherry":    (ROOT / "assets/sprites/props/tall/tall_cherry.png", 4, 1),
        "tall_broadleaf": (ROOT / "assets/sprites/props/tall/tall_broadleaf.png", 5, 1),
        "forest_oak":     (ROOT / "assets/sprites/props/sunnyside/forest_oak.png", 6, 2),
        "tree_sapling":   (ROOT / "assets/sprites/props/sunnyside/tree_sapling.png", 7, 2),
    }
    for name, (src_path, seed, up_k) in deciduous_single.items():
        src = Image.open(src_path).convert("RGBA")
        if up_k > 1:
            src = src.resize((src.width * up_k, src.height * up_k), Image.Resampling.NEAREST)
        win = make_winter_deciduous(src, seed=seed)
        win.save(WINTER_DIR / f"{name}_winter.png", "PNG")
        print(f"Generated winter deciduous: {name}_winter.png {win.size}")

    # 4-frame strip winter trees at 2x native density (zero chunky blocks, zero summer apples!)
    for name, rel_path, seed in [
        ("tree_01", "assets/sprites/plants/tree_01_strip4.png", 8),
        ("tree_02", "assets/sprites/plants/tree_02_strip4.png", 9),
    ]:
        src_strip = Image.open(ROOT / rel_path).convert("RGBA")
        fw = (src_strip.width // 4) * 2
        fh = src_strip.height * 2
        base_cell = src_strip.crop((0, 0, src_strip.width // 4, src_strip.height)).resize((fw, fh), Image.Resampling.NEAREST)
        win_f0 = make_winter_deciduous(base_cell, seed=seed)
        out_strip = Image.new("RGBA", (fw * 4, fh), (0, 0, 0, 0))
        for i in range(4):
            if i in (0, 2):
                out_strip.paste(win_f0, (i * fw, 0))
            else:
                sway = 1 if i == 1 else -1
                cell = Image.new("RGBA", (fw, fh), (0, 0, 0, 0))
                top_half = win_f0.crop((0, 0, fw, fh // 2))
                bot_half = win_f0.crop((0, fh // 2, fw, fh))
                cell.paste(bot_half, (0, fh // 2))
                cell.paste(top_half, (sway, 0))
                out_strip.paste(cell, (i * fw, 0))
        out_strip.save(WINTER_DIR / f"{name}_winter_strip4.png", "PNG")
        print(f"Generated winter strip: {name}_winter_strip4.png {out_strip.size}")


def main() -> None:
    upgrade_sunnyside_outlines()
    build_all_winter_trees()


if __name__ == "__main__":
    main()
