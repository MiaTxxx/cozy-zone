#!/usr/bin/env python3
"""Synthesize seamless expanded (~7x area) map textures for Cozy Zone directly
from each map's original ImageGen artwork in tools/_orig_maps/ (zero AI quota).
Also patches the bottom footbridge overlap ghost on stream_valley.png.

Usage:
    python tools/synth_expanded_maps.py [scene_id ...]
"""
import math
import os
import random
import sys
from PIL import Image, ImageChops, ImageDraw, ImageFilter

ORIG_DIR = "tools/_orig_maps"
OUT_DIR = "assets/maps"

SPECS = {
    "stream_valley": {"new": (106, 64), "old": (40, 24), "off": (33, 20), "out": (3392, 2048)},
    "cottage_yard": {"new": (148, 80), "old": (56, 30), "off": (46, 25), "out": (3848, 2080)},
    "windmill_market": {"new": (106, 64), "old": (40, 24), "off": (33, 20), "out": (3392, 2048)},
    "mirror_lake": {"new": (106, 64), "old": (40, 24), "off": (33, 20), "out": (3392, 2048)},
    "whispering_woods": {"new": (100, 64), "old": (38, 24), "off": (31, 20), "out": (3200, 2048)},
    "starlight_hill": {"new": (100, 58), "old": (38, 22), "off": (31, 18), "out": (3200, 1856)},
    "tiny_city": {"new": (100, 58), "old": (38, 22), "off": (31, 18), "out": (3200, 1856)},
    "tiny_ski": {"new": (100, 68), "old": (38, 26), "off": (31, 21), "out": (3200, 2176)},
    "cottage_interior": {"new": (48, 34), "old": (18, 13), "off": (15, 11), "out": (2304, 1632)},
    "mine": {"new": (68, 48), "old": (26, 18), "off": (21, 15), "out": (2720, 1920)},
}


def ncrop(img: Image.Image, box_norm) -> Image.Image:
    w, h = img.size
    x0, y0, x1, y1 = box_norm
    return img.crop((int(round(x0 * w)), int(round(y0 * h)), int(round(x1 * w)), int(round(y1 * h))))


def _cosine_ramp(n: int):
    if n <= 1:
        return [1.0] * max(1, n)
    return [0.5 - 0.5 * math.cos(math.pi * i / (n - 1)) for i in range(n)]


def feather_mask(w: int, h: int, fx: int = 0, fy: int = 0) -> Image.Image:
    wx = [1.0] * w
    wy = [1.0] * h
    if fx > 0:
        fx = min(fx, w // 2)
        r = _cosine_ramp(fx)
        for i, v in enumerate(r):
            wx[i] = min(wx[i], v)
            wx[w - 1 - i] = min(wx[w - 1 - i], v)
    if fy > 0:
        fy = min(fy, h // 2)
        r = _cosine_ramp(fy)
        for i, v in enumerate(r):
            wy[i] = min(wy[i], v)
            wy[h - 1 - i] = min(wy[h - 1 - i], v)
    bx = bytes(max(0, min(255, int(round(v * 255)))) for v in wx)
    rx = Image.frombytes("L", (w, 1), bx).resize((w, h), Image.Resampling.NEAREST)
    if fy <= 0:
        return rx
    by = bytes(max(0, min(255, int(round(v * 255)))) for v in wy)
    ry = Image.frombytes("L", (1, h), by).resize((w, h), Image.Resampling.NEAREST)
    return ImageChops.multiply(rx, ry)


def edge_fade_mask(w: int, h: int, left=0, right=0, top=0, bottom=0) -> Image.Image:
    wx = [1.0] * w
    wy = [1.0] * h
    if left > 0:
        r = _cosine_ramp(min(left, w))
        for i, v in enumerate(r):
            wx[i] = min(wx[i], v)
    if right > 0:
        r = _cosine_ramp(min(right, w))
        for i, v in enumerate(r):
            wx[w - 1 - i] = min(wx[w - 1 - i], v)
    if top > 0:
        r = _cosine_ramp(min(top, h))
        for i, v in enumerate(r):
            wy[i] = min(wy[i], v)
    if bottom > 0:
        r = _cosine_ramp(min(bottom, h))
        for i, v in enumerate(r):
            wy[h - 1 - i] = min(wy[h - 1 - i], v)
    bx = bytes(max(0, min(255, int(round(v * 255)))) for v in wx)
    by = bytes(max(0, min(255, int(round(v * 255)))) for v in wy)
    rx = Image.frombytes("L", (w, 1), bx).resize((w, h), Image.Resampling.NEAREST)
    ry = Image.frombytes("L", (1, h), by).resize((w, h), Image.Resampling.NEAREST)
    return ImageChops.multiply(rx, ry)


def paste_feathered(canvas: Image.Image, patch: Image.Image, x: int, y: int, fx=8, fy=8, mask=None):
    if mask is None:
        mask = feather_mask(patch.width, patch.height, fx, fy)
    canvas.paste(patch, (int(round(x)), int(round(y))), mask)


def quilt_bg(out_w: int, out_h: int, patches: list, seed: int, scale: float = 1.0, overlap: float = 0.35, allow_hflip: bool = True) -> Image.Image:
    """Tile overlapping jittered patches with cosine alpha masks for a lush, seam-free background."""
    rng = random.Random(seed)
    scaled = []
    for p in patches:
        sw = max(32, int(round(p.width * scale)))
        sh = max(32, int(round(p.height * scale)))
        scaled.append(p.resize((sw, sh), Image.Resampling.LANCZOS))

    # Start with average fill color from first patch
    avg_sample = scaled[0].resize((1, 1), Image.Resampling.BOX).getpixel((0, 0))
    canvas = Image.new("RGB", (out_w, out_h), avg_sample)

    base_w = min(p.width for p in scaled)
    base_h = min(p.height for p in scaled)
    step_x = max(24, int(round(base_w * (1.0 - overlap))))
    step_y = max(24, int(round(base_h * (1.0 - overlap))))

    # First pass: solid coverage row by row
    y = -step_y // 3
    row_i = 0
    while y < out_h:
        x = -step_x // 3
        while x < out_w:
            p = rng.choice(scaled)
            if allow_hflip and rng.random() < 0.45:
                p = p.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
            # Subtle crop sub-jitter inside patch for extra organic variety
            jx = rng.randint(-step_x // 8, step_x // 8)
            jy = rng.randint(-step_y // 8, step_y // 8)
            fx = max(12, int(p.width * 0.24))
            fy = max(12, int(p.height * 0.24))
            if row_i == 0 and x < 0:
                canvas.paste(p, (x + jx, y + jy))
            else:
                paste_feathered(canvas, p, x + jx, y + jy, fx, fy)
            x += step_x
        y += step_y
        row_i += 1
    return canvas


def blend_clean_center(canvas: Image.Image, orig: Image.Image, spec: dict, trim_t: float = 2.0, fade_t: float = 2.4) -> None:
    out_w, out_h = spec["out"]
    nw, nh = spec["new"]
    old_w, old_h = spec["old"]
    ox, oy = spec["off"]
    tx, ty = out_w / nw, out_h / nh
    ow, oh = orig.size

    cx0 = int(round(ow * (trim_t / old_w)))
    cy0 = int(round(oh * (trim_t / old_h)))
    cx1 = int(round(ow * ((old_w - trim_t) / old_w)))
    cy1 = int(round(oh * ((old_h - trim_t) / old_h)))
    dx0 = int(round((ox + trim_t) * tx))
    dy0 = int(round((oy + trim_t) * ty))
    dx1 = int(round((ox + old_w - trim_t) * tx))
    dy1 = int(round((oy + old_h - trim_t) * ty))
    center = orig.crop((cx0, cy0, cx1, cy1)).resize((dx1 - dx0, dy1 - dy0), Image.Resampling.LANCZOS)
    fade = max(20, int(round(fade_t * min(tx, ty))))
    fade = min(fade, center.width // 4, center.height // 4)
    paste_feathered(canvas, center, dx0, dy0, fade, fade)


def stamp_corners(canvas: Image.Image, orig: Image.Image, frac_x: float = 0.14, frac_y: float = 0.18, scale: float = 1.0) -> None:
    ow, oh = orig.size
    cw = int(round(ow * frac_x))
    ch = int(round(oh * frac_y))
    sw = max(48, int(round(cw * scale)))
    sh = max(48, int(round(ch * scale)))
    fx = int(sw * 0.48)
    fy = int(sh * 0.48)
    out_w, out_h = canvas.size

    tl = orig.crop((0, 0, cw, ch)).resize((sw, sh), Image.Resampling.LANCZOS)
    tr = orig.crop((ow - cw, 0, ow, ch)).resize((sw, sh), Image.Resampling.LANCZOS)
    bl = orig.crop((0, oh - ch, cw, oh)).resize((sw, sh), Image.Resampling.LANCZOS)
    br = orig.crop((ow - cw, oh - ch, ow, oh)).resize((sw, sh), Image.Resampling.LANCZOS)

    canvas.paste(tl, (0, 0), edge_fade_mask(sw, sh, right=fx, bottom=fy))
    canvas.paste(tr, (out_w - sw, 0), edge_fade_mask(sw, sh, left=fx, bottom=fy))
    canvas.paste(bl, (0, out_h - sh), edge_fade_mask(sw, sh, right=fx, top=fy))
    canvas.paste(br, (out_w - sw, out_h - sh), edge_fade_mask(sw, sh, left=fx, top=fy))


def tile_h_strip(canvas: Image.Image, strip: Image.Image, x0: int, y0: int, x1: int, h_out: int, feather_x: int = 12, feather_y: int = 8) -> None:
    total_w = x1 - x0
    if total_w <= 0 or h_out <= 0:
        return
    ratio = h_out / strip.height
    tile_w = max(24, int(round(strip.width * ratio)))
    tile = strip.resize((tile_w, h_out), Image.Resampling.LANCZOS)
    tile_flip = tile.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    buf = Image.new("RGB", (total_w, h_out))
    ov = min(feather_x, tile_w // 3)
    cx = 0
    idx = 0
    while cx < total_w:
        t = tile if idx % 2 == 0 else tile_flip
        if cx == 0:
            buf.paste(t, (0, 0))
        else:
            m = edge_fade_mask(t.width, h_out, left=ov)
            buf.paste(t, (cx, 0), m)
        cx += max(12, tile_w - ov)
        idx += 1
    paste_feathered(canvas, buf, x0, y0, min(feather_x, total_w // 4), min(feather_y, h_out // 3))


def tile_v_strip(canvas: Image.Image, strip: Image.Image, x0: int, y0: int, w_out: int, y1: int, feather_x: int = 8, feather_y: int = 12) -> None:
    total_h = y1 - y0
    if total_h <= 0 or w_out <= 0:
        return
    ratio = w_out / strip.width
    tile_h = max(24, int(round(strip.height * ratio)))
    tile = strip.resize((w_out, tile_h), Image.Resampling.LANCZOS)
    tile_flip = tile.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
    buf = Image.new("RGB", (w_out, total_h))
    ov = min(feather_y, tile_h // 3)
    cy = 0
    idx = 0
    while cy < total_h:
        t = tile if idx % 2 == 0 else tile_flip
        if cy == 0:
            buf.paste(t, (0, 0))
        else:
            m = edge_fade_mask(w_out, t.height, top=ov)
            buf.paste(t, (0, cy), m)
        cy += max(12, tile_h - ov)
        idx += 1
    paste_feathered(canvas, buf, x0, y0, min(feather_x, w_out // 3), min(feather_y, total_h // 4))


def tile_2d_patch(canvas: Image.Image, patch: Image.Image, x0: int, y0: int, x1: int, y1: int, tile_w: int, tile_h: int, fx: int = 10, fy: int = 10, seam_ov: int = 0) -> None:
    tw = max(1, x1 - x0)
    th = max(1, y1 - y0)
    t = patch.resize((tile_w, tile_h), Image.Resampling.LANCZOS)
    buf = Image.new("RGB", (tw, th))
    step_x = max(8, tile_w - seam_ov)
    step_y = max(8, tile_h - seam_ov)
    cy = 0
    while cy < th:
        cx = 0
        while cx < tw:
            if seam_ov > 0 and (cx > 0 or cy > 0):
                m = edge_fade_mask(tile_w, tile_h, left=seam_ov if cx > 0 else 0, top=seam_ov if cy > 0 else 0)
                buf.paste(t, (cx, cy), m)
            else:
                buf.paste(t, (cx, cy))
            cx += step_x
        cy += step_y
    paste_feathered(canvas, buf, x0, y0, fx, fy)


def fill_road_junction(canvas: Image.Image, sand_patch: Image.Image, x0: int, y0: int, x1: int, y1: int, feather: int = 10) -> None:
    tw = max(8, x1 - x0)
    th = max(8, y1 - y0)
    p = sand_patch.resize((tw, th), Image.Resampling.LANCZOS)
    paste_feathered(canvas, p, x0, y0, feather, feather)


def chroma_cutout(img: Image.Image, bg_color: tuple, tol: float = 34.0, feather: float = 16.0) -> Image.Image:
    """Create RGBA image making pixels close to bg_color transparent (for lamps/trees/planters)."""
    rgba = img.convert("RGBA")
    data = list(rgba.get_flattened_data()) if hasattr(rgba, "get_flattened_data") else list(rgba.getdata())
    br, bg, bb = bg_color
    out = []
    for r, g, b, a in data:
        dist = math.sqrt((r - br) ** 2 + (g - bg) ** 2 + (b - bb) ** 2)
        if dist <= tol:
            out.append((r, g, b, 0))
        elif dist < tol + feather:
            na = int(round(255 * (dist - tol) / feather))
            out.append((r, g, b, na))
        else:
            out.append((r, g, b, 255))
    rgba.putdata(out)
    return rgba


def sample_border_median_rgb(img: Image.Image) -> tuple:
    w, h = img.size
    samples = []
    for x in range(0, w, max(1, w // 12)):
        samples.append(img.getpixel((x, 1)))
        samples.append(img.getpixel((x, h - 2)))
    for y in range(0, h, max(1, h // 12)):
        samples.append(img.getpixel((1, y)))
        samples.append(img.getpixel((w - 2, y)))
    rs = sorted(p[0] for p in samples)
    gs = sorted(p[1] for p in samples)
    bs = sorted(p[2] for p in samples)
    mid = len(samples) // 2
    return (rs[mid], gs[mid], bs[mid])


def stamp_rgba_cutout(canvas: Image.Image, src: Image.Image, x: int, y: int, w: int, h: int, bg_tol: float = 32.0, bg_feather: float = 16.0) -> None:
    cut = src.resize((w, h), Image.Resampling.LANCZOS)
    bg = sample_border_median_rgb(cut)
    rgba = chroma_cutout(cut, bg, tol=bg_tol, feather=bg_feather)
    canvas.paste(rgba, (int(round(x)), int(round(y))), rgba)


def draw_h_road(canvas, h_strip, x0_t, x1_t, y_top_t, h_t, tx, ty):
    # Slightly pad perpendicular axis so organic scalloped grassy borders frame the 2-tile road
    pad_y = int(round(0.45 * ty))
    x0 = int(round(x0_t * tx))
    x1 = int(round(x1_t * tx))
    y0 = int(round(y_top_t * ty)) - pad_y
    h_out = int(round(h_t * ty)) + pad_y * 2
    tile_h_strip(canvas, h_strip, x0, y0, x1, h_out, feather_x=int(tx * 0.6), feather_y=int(ty * 0.35))


def draw_v_road(canvas, v_strip, x_left_t, w_t, y0_t, y1_t, tx, ty):
    pad_x = int(round(0.45 * tx))
    x0 = int(round(x_left_t * tx)) - pad_x
    w_out = int(round(w_t * tx)) + pad_x * 2
    y0 = int(round(y0_t * ty))
    y1 = int(round(y1_t * ty))
    tile_v_strip(canvas, v_strip, x0, y0, w_out, y1, feather_x=int(tx * 0.35), feather_y=int(ty * 0.6))


def smooth_junction(canvas, sand, x_t, y_t, w_t, h_t, tx, ty):
    x0 = int(round((x_t + 0.08) * tx))
    y0 = int(round((y_t + 0.08) * ty))
    x1 = int(round((x_t + w_t - 0.08) * tx))
    y1 = int(round((y_t + h_t - 0.08) * ty))
    fill_road_junction(canvas, sand, x0, y0, x1, y1, feather=max(8, int(min(tx, ty) * 0.38)))


# ---------------------------------------------------------------------------
# Per-map builders
# ---------------------------------------------------------------------------

def patch_station_path() -> None:
    path = os.path.join(OUT_DIR, "station_path.png")
    orig = Image.open(os.path.join(ORIG_DIR, "station_path.png")).convert("RGB")
    img = Image.open(path).convert("RGB")
    tx, ty = img.width / 96.0, img.height / 58.0
    stone_tex = ncrop(orig, (0.08, 0.12, 0.30, 0.25))
    stone_edge = ncrop(orig, (0.08, 0.25, 0.30, 0.30))
    # East Cargo Depot pad (x=57..70, y=20..26) & South Park Plaza (x=38..59, y=34..41)
    for x0, y0, x1, y1 in [(57, 20, 70, 26), (38, 34, 59, 41)]:
        tile_2d_patch(img, stone_tex, int(x0 * tx), int(y0 * ty), int(x1 * tx), int((y1 - 0.8) * ty), int(6.0 * tx), int(3.2 * ty), fx=6, fy=6, seam_ov=10)
        tile_h_strip(img, stone_edge, int(x0 * tx), int((y1 - 1.0) * ty), int(x1 * tx), int(1.15 * ty), feather_x=6, feather_y=4)
    # Rustic split-rail fence framing NW Station Master yard (x=17..27, y=17..25, south gate 20..23)
    yard_orig = Image.open(os.path.join(ORIG_DIR, "cottage_yard.png")).convert("RGB")
    _draw_fence_box(img, yard_orig, 17, 17, 27, 25, tx, ty, gap=(20, 23, "south"))
    img.save(path, optimize=True)
    print(f"patched station_path plazas & yard -> {path} ({img.width}x{img.height})")


def _draw_stone_plaza(canvas: Image.Image, stone_tex: Image.Image, stone_edge: Image.Image, x0_t: int, y0_t: int, x1_t: int, y1_t: int, tx: float, ty: float) -> None:
    tile_2d_patch(canvas, stone_tex, int(x0_t * tx), int(y0_t * ty), int(x1_t * tx), int((y1_t - 0.7) * ty), int(5.0 * tx), int(2.8 * ty), fx=6, fy=6, seam_ov=8)
    tile_h_strip(canvas, stone_edge, int(x0_t * tx), int((y1_t - 0.95) * ty), int(x1_t * tx), int(1.1 * ty), feather_x=6, feather_y=4)


def _draw_fence_box(canvas: Image.Image, yard_orig: Image.Image, x0_t: int, y0_t: int, x1_t: int, y1_t: int, tx: float, ty: float, gap=None) -> None:
    # Extract crisp horizontal & vertical split-rail fence strips from original cottage_yard
    fh = ncrop(yard_orig, (0.220, 0.132, 0.365, 0.168))
    fv = ncrop(yard_orig, (0.197, 0.175, 0.214, 0.310))
    gs, ge, side = gap if gap is not None else (-1, -1, "")
    # North rail
    if side == "north" and gs >= 0:
        stamp_rgba_cutout_h(canvas, fh, x0_t * tx, y0_t * ty, (gs - x0_t) * tx, 1.05 * ty)
        stamp_rgba_cutout_h(canvas, fh, (ge + 1) * tx, y0_t * ty, (x1_t + 1 - ge - 1) * tx, 1.05 * ty)
    else:
        stamp_rgba_cutout_h(canvas, fh, x0_t * tx, y0_t * ty, (x1_t + 1 - x0_t) * tx, 1.05 * ty)
    # South rail
    if side == "south" and gs >= 0:
        stamp_rgba_cutout_h(canvas, fh, x0_t * tx, y1_t * ty, (gs - x0_t) * tx, 1.05 * ty)
        stamp_rgba_cutout_h(canvas, fh, (ge + 1) * tx, y1_t * ty, (x1_t + 1 - ge - 1) * tx, 1.05 * ty)
    else:
        stamp_rgba_cutout_h(canvas, fh, x0_t * tx, y1_t * ty, (x1_t + 1 - x0_t) * tx, 1.05 * ty)
    # West rail
    if side == "west" and gs >= 0:
        stamp_rgba_cutout_v(canvas, fv, x0_t * tx, (y0_t + 0.5) * ty, 0.9 * tx, (gs - y0_t - 0.5) * ty)
        stamp_rgba_cutout_v(canvas, fv, x0_t * tx, (ge + 1) * ty, 0.9 * tx, (y1_t - ge) * ty)
    else:
        stamp_rgba_cutout_v(canvas, fv, x0_t * tx, (y0_t + 0.5) * ty, 0.9 * tx, (y1_t - y0_t) * ty)
    # East rail
    stamp_rgba_cutout_v(canvas, fv, x1_t * tx, (y0_t + 0.5) * ty, 0.9 * tx, (y1_t - y0_t) * ty)


def stamp_rgba_cutout_h(canvas: Image.Image, strip: Image.Image, x0: float, y0: float, total_w: float, h_out: float) -> None:
    tw = int(round(total_w))
    th = max(12, int(round(h_out)))
    if tw <= 8:
        return
    ratio = th / strip.height
    tile_w = max(24, int(round(strip.width * ratio)))
    bg = sample_border_median_rgb(strip)
    tile = chroma_cutout(strip.resize((tile_w, th), Image.Resampling.LANCZOS), bg, tol=30, feather=14)
    cx = 0
    while cx < tw:
        rem = min(tile_w, tw - cx)
        seg = tile.crop((0, 0, rem, th)) if rem < tile_w else tile
        canvas.paste(seg, (int(round(x0)) + cx, int(round(y0))), seg)
        cx += tile_w


def stamp_rgba_cutout_v(canvas: Image.Image, strip: Image.Image, x0: float, y0: float, w_out: float, total_h: float) -> None:
    th = int(round(total_h))
    tw = max(10, int(round(w_out)))
    if th <= 8:
        return
    ratio = tw / strip.width
    tile_h = max(24, int(round(strip.height * ratio)))
    bg = sample_border_median_rgb(strip)
    tile = chroma_cutout(strip.resize((tw, tile_h), Image.Resampling.LANCZOS), bg, tol=30, feather=14)
    cy = 0
    while cy < th:
        rem = min(tile_h, th - cy)
        seg = tile.crop((0, 0, tw, rem)) if rem < tile_h else tile
        canvas.paste(seg, (int(round(x0)), int(round(y0)) + cy), seg)
        cy += tile_h


def patch_stream_valley() -> None:
    path = os.path.join(OUT_DIR, "stream_valley.png")
    orig = Image.open(os.path.join(ORIG_DIR, "stream_valley.png")).convert("RGB")
    stn_orig = Image.open(os.path.join(ORIG_DIR, "station_path.png")).convert("RGB")
    yard_orig = Image.open(os.path.join(ORIG_DIR, "cottage_yard.png")).convert("RGB")
    img = Image.open(path).convert("RGB")
    tx, ty = img.width / 106.0, img.height / 64.0
    # Crisp center bridge + top/bottom railings from original
    br = ncrop(orig, (0.422, 0.415, 0.553, 0.585))
    bw = int(round(5.2 * tx))
    bh = int(round(4.1 * ty))
    br_rs = br.resize((bw, bh), Image.Resampling.LANCZOS)
    bx = int(round(49.9 * tx))
    by = int(round(49.95 * ty))
    paste_feathered(img, br_rs, bx, by, fx=10, fy=10)
    h_sand = ncrop(orig, (0.14, 0.46, 0.28, 0.54))
    paste_feathered(img, h_sand.resize((int(round(1.6 * tx)), int(round(1.9 * ty))), Image.Resampling.LANCZOS), int(round(48.6 * tx)), int(round(51.05 * ty)), 8, 6)
    paste_feathered(img, h_sand.resize((int(round(1.6 * tx)), int(round(1.9 * ty))), Image.Resampling.LANCZOS), int(round(54.8 * tx)), int(round(51.05 * ty)), 8, 6)
    # Grounded stone pads & fenced riverside cottage yards
    stone_tex = ncrop(stn_orig, (0.08, 0.12, 0.30, 0.25))
    stone_edge = ncrop(stn_orig, (0.08, 0.25, 0.30, 0.30))
    _draw_stone_plaza(img, stone_tex, stone_edge, 28, 42, 39, 49, tx, ty)
    _draw_stone_plaza(img, stone_tex, stone_edge, 68, 42, 79, 49, tx, ty)
    _draw_fence_box(img, yard_orig, 20, 17, 35, 25, tx, ty, gap=(27, 30, "south"))
    _draw_fence_box(img, yard_orig, 67, 17, 81, 25, tx, ty, gap=(73, 76, "south"))
    img.save(path, optimize=True)
    print(f"patched stream_valley bridge + courtyards -> {path} ({img.width}x{img.height})")


def synth_cottage_yard() -> None:
    spec = SPECS["cottage_yard"]
    orig = Image.open(os.path.join(ORIG_DIR, "cottage_yard.png")).convert("RGB")
    out_w, out_h = spec["out"]
    tx, ty = out_w / spec["new"][0], out_h / spec["new"][1]

    grass_patches = [
        ncrop(orig, (0.05, 0.62, 0.34, 0.90)),
        ncrop(orig, (0.82, 0.62, 0.96, 0.88)),
        ncrop(orig, (0.80, 0.08, 0.95, 0.34)),
        ncrop(orig, (0.06, 0.14, 0.18, 0.33)),
    ]
    h_road = ncrop(orig, (0.80, 0.340, 0.96, 0.460))
    v_road = ncrop(orig, (0.365, 0.70, 0.422, 0.94))
    sand = ncrop(orig, (0.382, 0.72, 0.405, 0.88))

    canvas = quilt_bg(out_w, out_h, grass_patches, seed=101, scale=0.92, overlap=0.38)
    # Main cross-roads
    draw_h_road(canvas, h_road, 0, 148, 36, 2, tx, ty)
    draw_v_road(canvas, v_road, 70, 2, 0, 36, tx, ty)
    draw_v_road(canvas, v_road, 67, 2, 38, 80, tx, ty)
    # Outer estate loop trails
    draw_h_road(canvas, h_road, 96, 135, 16, 2, tx, ty)
    draw_v_road(canvas, v_road, 96, 2, 16, 36, tx, ty)
    draw_v_road(canvas, v_road, 133, 2, 16, 36, tx, ty)
    draw_h_road(canvas, h_road, 14, 45, 14, 2, tx, ty)
    draw_v_road(canvas, v_road, 14, 2, 14, 36, tx, ty)
    draw_h_road(canvas, h_road, 16, 67, 54, 2, tx, ty)
    draw_v_road(canvas, v_road, 16, 2, 38, 56, tx, ty)
    draw_h_road(canvas, h_road, 70, 132, 56, 2, tx, ty)
    draw_v_road(canvas, v_road, 130, 2, 38, 58, tx, ty)

    for jx, jy, jw, jh in [
        (96, 16, 2, 2), (133, 16, 2, 2), (96, 36, 2, 2), (133, 36, 2, 2),
        (14, 14, 2, 2), (14, 36, 2, 2), (16, 36, 2, 2), (16, 54, 2, 2),
        (67, 54, 2, 2), (70, 56, 2, 2), (130, 56, 2, 2), (130, 36, 2, 2),
    ]:
        smooth_junction(canvas, sand, jx, jy, jw, jh, tx, ty)

    # Outer streetlamps (matching DecorLayer positions)
    lamp = ncrop(orig, (0.174, 0.270, 0.201, 0.368))
    lw = int(round(1.4 * tx))
    lh = int(round(2.8 * ty))
    for lx in [18, 34, 108, 126]:
        stamp_rgba_cutout(canvas, lamp, (lx - 0.2) * tx, 33.4 * ty, lw, lh, bg_tol=28, bg_feather=14)

    # Estate courtyards, stone terraces & split-rail fences
    stn_orig = Image.open(os.path.join(ORIG_DIR, "station_path.png")).convert("RGB")
    stone_tex = ncrop(stn_orig, (0.08, 0.12, 0.30, 0.25))
    stone_edge = ncrop(stn_orig, (0.08, 0.25, 0.30, 0.30))
    _draw_stone_plaza(canvas, stone_tex, stone_edge, 108, 19, 123, 25, tx, ty)
    _draw_stone_plaza(canvas, stone_tex, stone_edge, 28, 44, 43, 51, tx, ty)
    _draw_fence_box(canvas, orig, 100, 19, 130, 33, tx, ty, gap=(113, 117, "south"))
    _draw_fence_box(canvas, orig, 19, 18, 41, 31, tx, ty, gap=(29, 32, "south"))
    _draw_fence_box(canvas, orig, 98, 44, 127, 54, tx, ty, gap=(48, 51, "west"))

    blend_clean_center(canvas, orig, spec, trim_t=2.0, fade_t=2.5)
    stamp_corners(canvas, orig, frac_x=0.11, frac_y=0.17, scale=1.05)

    out_path = os.path.join(OUT_DIR, "cottage_yard.png")
    canvas.save(out_path, optimize=True)
    print(f"synthesized cottage_yard -> {out_path} ({out_w}x{out_h})")


def synth_windmill_market() -> None:
    spec = SPECS["windmill_market"]
    orig = Image.open(os.path.join(ORIG_DIR, "windmill_market.png")).convert("RGB")
    out_w, out_h = spec["out"]
    tx, ty = out_w / spec["new"][0], out_h / spec["new"][1]

    grass_patches = [
        ncrop(orig, (0.05, 0.09, 0.28, 0.36)),
        ncrop(orig, (0.06, 0.62, 0.28, 0.90)),
        ncrop(orig, (0.74, 0.10, 0.95, 0.39)),
    ]
    h_road = ncrop(orig, (0.04, 0.435, 0.28, 0.565))
    v_road = ncrop(orig, (0.335, 0.04, 0.415, 0.29))
    sand = ncrop(orig, (0.355, 0.08, 0.395, 0.24))

    canvas = quilt_bg(out_w, out_h, grass_patches, seed=202, scale=1.0, overlap=0.38)
    # Main roads + outer village loop
    draw_h_road(canvas, h_road, 0, 47, 31, 2, tx, ty)
    draw_v_road(canvas, v_road, 47, 2, 0, 29, tx, ty)
    draw_h_road(canvas, h_road, 61, 106, 31, 2, tx, ty)
    draw_h_road(canvas, h_road, 14, 93, 14, 2, tx, ty)
    draw_h_road(canvas, h_road, 14, 93, 52, 2, tx, ty)
    draw_v_road(canvas, v_road, 14, 2, 14, 54, tx, ty)
    draw_v_road(canvas, v_road, 91, 2, 14, 54, tx, ty)
    for jx, jy in [(14, 14), (91, 14), (14, 52), (91, 52), (14, 31), (91, 31), (47, 14)]:
        smooth_junction(canvas, sand, jx, jy, 2, 2, tx, ty)

    # Expanded golden wheat fields with authentic fence + flowerbed header
    wheat_fence = ncrop(orig, (0.728, 0.618, 0.916, 0.720))
    wheat_rows = ncrop(orig, (0.728, 0.720, 0.916, 0.880))
    for fx0, fy0, fx1, fy1 in [(64, 43, 88, 51), (36, 45, 58, 51)]:
        tile_h_strip(canvas, wheat_fence, int(fx0 * tx), int(fy0 * ty), int(fx1 * tx), int(2.2 * ty), feather_x=10, feather_y=6)
        tile_2d_patch(canvas, wheat_rows, int(fx0 * tx), int((fy0 + 2.0) * ty), int(fx1 * tx), int(fy1 * ty), int(7.5 * tx), int(3.8 * ty), fx=6, fy=6, seam_ov=6)

    # Outer brass lamps (use clean grass-background vintage lamp from cottage_yard to avoid plaza stone sliver)
    yard_orig = Image.open(os.path.join(ORIG_DIR, "cottage_yard.png")).convert("RGB")
    lamp = ncrop(yard_orig, (0.174, 0.270, 0.201, 0.368))
    for lx in [16, 89]:
        stamp_rgba_cutout(canvas, lamp, (lx - 0.15) * tx, 28.4 * ty, int(1.3 * tx), int(2.8 * ty), bg_tol=28, bg_feather=14)

    # SW Commons stone plaza under MarketSouthPavilion
    stn_orig = Image.open(os.path.join(ORIG_DIR, "station_path.png")).convert("RGB")
    stone_tex = ncrop(stn_orig, (0.08, 0.12, 0.30, 0.25))
    stone_edge = ncrop(stn_orig, (0.08, 0.25, 0.30, 0.30))
    _draw_stone_plaza(canvas, stone_tex, stone_edge, 19, 42, 30, 49, tx, ty)

    blend_clean_center(canvas, orig, spec, trim_t=2.0, fade_t=2.4)
    stamp_corners(canvas, orig, frac_x=0.13, frac_y=0.18, scale=1.05)

    out_path = os.path.join(OUT_DIR, "windmill_market.png")
    canvas.save(out_path, optimize=True)
    print(f"synthesized windmill_market -> {out_path} ({out_w}x{out_h})")


def _build_pond(canvas, orig, x0_t, y0_t, x1_t, y1_t, tx, ty, with_vbridge_x=None):
    # Inner water rect is [x0_t, x1_t] x [y0_t, y1_t]; mossy banks sit 1 tile outside
    x0, y0 = int(round(x0_t * tx)), int(round(y0_t * ty))
    x1, y1 = int(round(x1_t * tx)), int(round(y1_t * ty))
    pad_x, pad_y = int(round(tx * 0.9)), int(round(ty * 0.9))

    water_p = ncrop(orig, (0.50, 0.44, 0.69, 0.57))
    water_p2 = ncrop(orig, (0.34, 0.72, 0.66, 0.85))
    bank_top = ncrop(orig, (0.35, 0.375, 0.62, 0.435))
    bank_bot = ncrop(orig, (0.35, 0.855, 0.62, 0.915))
    bank_l = ncrop(orig, (0.215, 0.69, 0.262, 0.83))
    bank_r = ncrop(orig, (0.700, 0.43, 0.752, 0.58))

    # Quilt water interior
    w_buf = quilt_bg(x1 - x0, y1 - y0, [water_p, water_p2], seed=x0_t * 31 + y0_t, scale=1.0, overlap=0.35, allow_hflip=True)
    paste_feathered(canvas, w_buf, x0, y0, fx=8, fy=8)

    # Banks
    tile_h_strip(canvas, bank_top, x0, y0 - pad_y, x1, int(pad_y * 1.45), feather_x=10, feather_y=6)
    tile_h_strip(canvas, bank_bot, x0, y1 - int(pad_y * 0.45), x1, int(pad_y * 1.45), feather_x=10, feather_y=6)
    tile_v_strip(canvas, bank_l, x0 - pad_x, y0, int(pad_x * 1.4), y1, feather_x=6, feather_y=10)
    tile_v_strip(canvas, bank_r, x1 - int(pad_x * 0.4), y0, int(pad_x * 1.4), y1, feather_x=6, feather_y=10)

    # Rounded bank corners from original lake corners
    cw, ch = int(round(pad_x * 2.4)), int(round(pad_y * 2.4))
    for box_n, px, py in [
        ((0.215, 0.365, 0.295, 0.465), x0 - int(pad_x * 0.85), y0 - int(pad_y * 0.85)),
        ((0.675, 0.365, 0.755, 0.465), x1 - int(cw - pad_x * 0.85), y0 - int(pad_y * 0.85)),
        ((0.215, 0.815, 0.295, 0.915), x0 - int(pad_x * 0.85), y1 - int(ch - pad_y * 0.85)),
        ((0.675, 0.815, 0.755, 0.915), x1 - int(cw - pad_x * 0.85), y1 - int(ch - pad_y * 0.85)),
    ]:
        paste_feathered(canvas, ncrop(orig, box_n).resize((cw, ch), Image.Resampling.LANCZOS), px, py, fx=8, fy=8)

    if with_vbridge_x is not None:
        # Rotate the real horizontal wooden pier section 90 deg for the vertical footbridge
        pier_h = ncrop(orig, (0.28, 0.562, 0.445, 0.688))
        pier_v = pier_h.rotate(90, expand=True)
        bx0 = int(round((with_vbridge_x - 0.55) * tx))
        bw = int(round(3.1 * tx))
        tile_v_strip(canvas, pier_v, bx0, y0 - pad_y, bw, y1 + pad_y, feather_x=6, feather_y=8)


def synth_mirror_lake() -> None:
    spec = SPECS["mirror_lake"]
    orig = Image.open(os.path.join(ORIG_DIR, "mirror_lake.png")).convert("RGB")
    out_w, out_h = spec["out"]
    tx, ty = out_w / spec["new"][0], out_h / spec["new"][1]

    grass_patches = [
        ncrop(orig, (0.04, 0.08, 0.33, 0.24)),
        ncrop(orig, (0.50, 0.08, 0.92, 0.25)),
        ncrop(orig, (0.03, 0.36, 0.13, 0.86)),
        ncrop(orig, (0.86, 0.62, 0.97, 0.88)),
    ]
    h_road = ncrop(orig, (0.85, 0.435, 0.98, 0.575))
    v_road = ncrop(orig, (0.355, 0.03, 0.435, 0.26))
    sand = ncrop(orig, (0.380, 0.06, 0.415, 0.22))

    canvas = quilt_bg(out_w, out_h, grass_patches, seed=303, scale=1.0, overlap=0.38)
    # Roads
    draw_v_road(canvas, v_road, 48, 2, 0, 28, tx, ty)
    draw_h_road(canvas, h_road, 66, 106, 31, 2, tx, ty)
    draw_h_road(canvas, h_road, 16, 91, 12, 2, tx, ty)
    draw_h_road(canvas, h_road, 16, 91, 54, 2, tx, ty)
    draw_v_road(canvas, v_road, 16, 2, 12, 56, tx, ty)
    draw_v_road(canvas, v_road, 89, 2, 12, 56, tx, ty)
    for jx, jy in [(16, 12), (89, 12), (16, 54), (89, 54), (48, 12), (89, 31)]:
        smooth_junction(canvas, sand, jx, jy, 2, 2, tx, ty)

    # Outer West Lily Pond (with vertical footbridge at x=16..17) & SE Lotus Cove
    _build_pond(canvas, orig, 10, 35, 23, 46, tx, ty, with_vbridge_x=16)
    _build_pond(canvas, orig, 72, 42, 87, 52, tx, ty, with_vbridge_x=None)

    # Stone lakeside terraces beneath west pond pavilion & SE lotus pavilion
    stn_orig = Image.open(os.path.join(ORIG_DIR, "station_path.png")).convert("RGB")
    stone_tex = ncrop(stn_orig, (0.08, 0.12, 0.30, 0.25))
    stone_edge = ncrop(stn_orig, (0.08, 0.25, 0.30, 0.30))
    _draw_stone_plaza(canvas, stone_tex, stone_edge, 24, 28, 34, 35, tx, ty)
    _draw_stone_plaza(canvas, stone_tex, stone_edge, 73, 35, 86, 41, tx, ty)

    blend_clean_center(canvas, orig, spec, trim_t=2.0, fade_t=2.4)
    stamp_corners(canvas, orig, frac_x=0.14, frac_y=0.18, scale=1.05)

    out_path = os.path.join(OUT_DIR, "mirror_lake.png")
    canvas.save(out_path, optimize=True)
    print(f"synthesized mirror_lake -> {out_path} ({out_w}x{out_h})")


def synth_whispering_woods() -> None:
    spec = SPECS["whispering_woods"]
    orig = Image.open(os.path.join(ORIG_DIR, "whispering_woods.png")).convert("RGB")
    out_w, out_h = spec["out"]
    tx, ty = out_w / spec["new"][0], out_h / spec["new"][1]

    wood_patches = [
        ncrop(orig, (0.07, 0.11, 0.22, 0.39)),
        ncrop(orig, (0.28, 0.29, 0.39, 0.44)),
        ncrop(orig, (0.07, 0.62, 0.42, 0.87)),
        ncrop(orig, (0.58, 0.11, 0.90, 0.40)),
        ncrop(orig, (0.62, 0.62, 0.92, 0.87)),
    ]
    h_board = ncrop(orig, (0.62, 0.456, 0.83, 0.544))
    v_board = ncrop(orig, (0.470, 0.04, 0.530, 0.28))
    h_dirt = ncrop(orig, (0.85, 0.435, 0.98, 0.565))
    v_dirt = ncrop(orig, (0.488, 0.74, 0.568, 0.96))
    sand = ncrop(orig, (0.505, 0.78, 0.548, 0.92))
    flagstone = ncrop(orig, (0.415, 0.37, 0.605, 0.588))

    canvas = quilt_bg(out_w, out_h, wood_patches, seed=404, scale=1.0, overlap=0.38)
    # Dirt approach extensions
    draw_v_road(canvas, v_dirt, 50, 2, 37, 64, tx, ty)
    draw_h_road(canvas, h_dirt, 62, 100, 31, 2, tx, ty)

    # Outer boardwalk loops & north boardwalk extension
    def hbw(x0, x1, y0):
        tile_h_strip(canvas, h_board, int(x0 * tx), int(y0 * ty), int(x1 * tx), int(2.1 * ty), feather_x=6, feather_y=4)

    def vbw(x0, y0, y1):
        tile_v_strip(canvas, v_board, int(x0 * tx), int(y0 * ty), int(2.1 * tx), int(y1 * ty), feather_x=4, feather_y=6)

    vbw(49, 0, 29)
    hbw(14, 49, 14)
    hbw(14, 51, 49)
    vbw(14, 14, 51)
    hbw(38, 41, 31)
    hbw(51, 87, 14)
    hbw(51, 87, 49)
    vbw(85, 14, 51)
    vbw(74, 16, 49)

    # Outer mossy flagstone clearings
    paste_feathered(canvas, flagstone.resize((int(6.2 * tx), int(5.2 * ty)), Image.Resampling.LANCZOS), int(11.9 * tx), int(28.9 * ty), 8, 8)
    paste_feathered(canvas, flagstone.resize((int(6.2 * tx), int(5.2 * ty)), Image.Resampling.LANCZOS), int(81.9 * tx), int(28.9 * ty), 8, 8)

    blend_clean_center(canvas, orig, spec, trim_t=2.0, fade_t=2.4)
    # Softly blended woodland mossy corners (no boxy dark bush squares)
    stamp_corners(canvas, orig, frac_x=0.14, frac_y=0.16, scale=1.05)

    out_path = os.path.join(OUT_DIR, "whispering_woods.png")
    canvas.save(out_path, optimize=True)
    print(f"synthesized whispering_woods -> {out_path} ({out_w}x{out_h})")


def synth_starlight_hill() -> None:
    spec = SPECS["starlight_hill"]
    orig = Image.open(os.path.join(ORIG_DIR, "starlight_hill.png")).convert("RGB")
    out_w, out_h = spec["out"]
    tx, ty = out_w / spec["new"][0], out_h / spec["new"][1]

    meadow_patches = [
        ncrop(orig, (0.08, 0.14, 0.30, 0.45)),
        ncrop(orig, (0.08, 0.62, 0.44, 0.90)),
        ncrop(orig, (0.60, 0.58, 0.90, 0.88)),
        ncrop(orig, (0.70, 0.08, 0.80, 0.32)),
    ]
    h_road = ncrop(orig, (0.04, 0.480, 0.30, 0.608))
    v_road = ncrop(orig, (0.468, 0.62, 0.556, 0.92))
    sand = ncrop(orig, (0.490, 0.66, 0.532, 0.88))
    stone = ncrop(orig, (0.560, 0.185, 0.672, 0.280))
    stone_edge = ncrop(orig, (0.355, 0.452, 0.455, 0.498))

    canvas = quilt_bg(out_w, out_h, meadow_patches, seed=505, scale=1.0, overlap=0.38)
    draw_h_road(canvas, h_road, 0, 52, 29, 2, tx, ty)
    draw_v_road(canvas, v_road, 49, 2.5, 29, 58, tx, ty)
    draw_v_road(canvas, v_road, 62, 2, 0, 29, tx, ty)
    # Overlook spurs (clean continuous eastern ridge path, no disconnected stub road)
    draw_v_road(canvas, v_road, 13, 2, 16, 29, tx, ty)
    draw_v_road(canvas, v_road, 80, 2, 16, 34, tx, ty)
    draw_h_road(canvas, h_road, 64, 82, 14, 2, tx, ty)
    for jx, jy in [(13, 28), (80, 14), (62, 14)]:
        smooth_junction(canvas, sand, jx, jy, 2, 2, tx, ty)

    # West & East stone overlooks
    for ox0, oy0, ox1, oy1 in [(10, 10, 19, 16), (76, 34, 87, 41)]:
        tile_2d_patch(canvas, stone, int(ox0 * tx), int(oy0 * ty), int(ox1 * tx), int((oy1 - 0.8) * ty), int(4.5 * tx), int(3.0 * ty), fx=6, fy=6, seam_ov=10)
        tile_h_strip(canvas, stone_edge, int(ox0 * tx), int((oy1 - 1.0) * ty), int(ox1 * tx), int(1.2 * ty), feather_x=6, feather_y=4)

    blend_clean_center(canvas, orig, spec, trim_t=2.0, fade_t=2.4)
    stamp_corners(canvas, orig, frac_x=0.14, frac_y=0.18, scale=1.05)

    out_path = os.path.join(OUT_DIR, "starlight_hill.png")
    canvas.save(out_path, optimize=True)
    print(f"synthesized starlight_hill -> {out_path} ({out_w}x{out_h})")


def synth_tiny_city() -> None:
    spec = SPECS["tiny_city"]
    orig = Image.open(os.path.join(ORIG_DIR, "tiny_city.png")).convert("RGB")
    out_w, out_h = spec["out"]
    tx, ty = out_w / spec["new"][0], out_h / spec["new"][1]

    pave_patches = [
        ncrop(orig, (0.12, 0.60, 0.42, 0.69)),
        ncrop(orig, (0.58, 0.60, 0.88, 0.69)),
        ncrop(orig, (0.17, 0.78, 0.39, 0.89)),
        ncrop(orig, (0.61, 0.78, 0.83, 0.89)),
    ]
    h_asph = ncrop(orig, (0.04, 0.452, 0.24, 0.594))
    z_cross = ncrop(orig, (0.248, 0.452, 0.305, 0.594))
    v_asph = ncrop(orig, (0.470, 0.61, 0.530, 0.84))
    asph_solid = ncrop(orig, (0.482, 0.63, 0.518, 0.78))

    canvas = quilt_bg(out_w, out_h, pave_patches, seed=606, scale=1.0, overlap=0.25, allow_hflip=True)

    # Lush green town parks across north civic square & bottom garden border (eliminates beige desert)
    yard_orig = Image.open(os.path.join(ORIG_DIR, "cottage_yard.png")).convert("RGB")
    park_grass = [
        ncrop(yard_orig, (0.05, 0.62, 0.34, 0.90)),
        ncrop(yard_orig, (0.82, 0.62, 0.96, 0.88)),
    ]
    for px0, py0, px1, py1 in [(2, 2, 46, 17), (53, 2, 98, 17), (2, 52, 98, 57)]:
        gp = quilt_bg(int((px1 - px0) * tx), int((py1 - py0) * ty), park_grass, seed=px0 * 17 + py0, scale=0.85, overlap=0.38)
        paste_feathered(canvas, gp, int(px0 * tx), int(py0 * ty), fx=10, fy=10)
        dr = ImageDraw.Draw(canvas)
        dr.rectangle([int(px0 * tx), int(py0 * ty), int(px1 * tx), int(py1 * ty)], outline=(145, 136, 120), width=4)

    # Full-width east-west avenue (y=28..31) & vertical street (x=49..51, y=6..52)
    tile_h_strip(canvas, h_asph, 0, int(28 * ty), out_w, int(3.0 * ty), feather_x=4, feather_y=2)
    tile_v_strip(canvas, v_asph, int(49 * tx), int(6 * ty), int(2.1 * tx), int(52 * ty), feather_x=2, feather_y=4)
    paste_feathered(canvas, asph_solid.resize((int(2.4 * tx), int(3.0 * ty)), Image.Resampling.LANCZOS), int(48.8 * tx), int(28.0 * ty), 4, 2)
    for cx in [16, 41, 58, 83]:
        paste_feathered(canvas, z_cross.resize((int(2.0 * tx), int(3.0 * ty)), Image.Resampling.LANCZOS), int(cx * tx), int(28.0 * ty), 2, 2)

    # Extract the 4 authentic hand-painted shops from original tiny_city.png
    shop_brick_a = ncrop(orig, (0.092, 0.068, 0.270, 0.335))
    shop_slate_a = ncrop(orig, (0.305, 0.068, 0.456, 0.335))
    shop_brick_b = ncrop(orig, (0.542, 0.068, 0.720, 0.335))
    shop_slate_b = ncrop(orig, (0.752, 0.068, 0.906, 0.335))

    def place_shop(bx, by, bw, tan):
        src = (shop_slate_a if bx % 2 == 0 else shop_slate_b) if tan else (shop_brick_a if bx % 2 == 0 else shop_brick_b)
        sh = int(round(5.8 * ty))
        sw = int(round((bw + 0.5) * tx))
        paste_feathered(canvas, src.resize((sw, sh), Image.Resampling.LANCZOS), (bx - 0.25) * tx, (by - 0.7) * ty, 6, 6)

    # Extended main-street wing shops (y=20)
    for bx, bw, tan in [(9, 6, False), (17, 5, True), (24, 6, False), (70, 6, False), (78, 5, True), (85, 6, False)]:
        place_shop(bx, 20, bw, tan)
    # Complete southern block street (8 harmonious shops matching the north boulevard)
    for bx, bw, tan in [(10, 6, True), (22, 5, False), (30, 6, True), (38, 5, False), (56, 6, False), (64, 5, True), (73, 5, True), (84, 6, False)]:
        place_shop(bx, 43, bw, tan)

    # Planters, lamps, and mixed green + golden park trees
    planter = ncrop(orig, (0.130, 0.715, 0.215, 0.785))
    lamp = ncrop(orig, (0.228, 0.355, 0.268, 0.448))
    tree_gold = ncrop(orig, (0.070, 0.630, 0.118, 0.760))
    tree_green = ncrop(orig, (0.876, 0.622, 0.934, 0.762))
    for px in [12, 24, 38, 56, 70, 82]:
        stamp_rgba_cutout(canvas, planter, px * tx, 9.7 * ty, int(3.0 * tx), int(1.6 * ty), bg_tol=26, bg_feather=12)
        stamp_rgba_cutout(canvas, planter, px * tx, 36.7 * ty, int(3.0 * tx), int(1.6 * ty), bg_tol=26, bg_feather=12)
    for lx in [15, 29, 71, 85]:
        stamp_rgba_cutout(canvas, lamp, (lx - 0.2) * tx, 25.0 * ty, int(1.4 * tx), int(2.6 * ty), bg_tol=24, bg_feather=12)
        stamp_rgba_cutout(canvas, lamp, (lx - 0.2) * tx, 38.6 * ty, int(1.4 * tx), int(2.6 * ty), bg_tol=24, bg_feather=12)
    def _stamp_city_tree(crop_img: Image.Image, dx: float, dy: float, tw: int, th: int) -> None:
        rs = crop_img.resize((tw, th), Image.Resampling.LANCZOS).convert("RGBA")
        px = rs.load()
        # Flood-fill from outer border removing light beige sidewalk & stone mortar pixels
        from collections import deque
        vis = [[False] * tw for _ in range(th)]
        q = deque()
        for x in range(tw):
            q.append((x, 0))
            q.append((x, th - 1))
        for y in range(th):
            q.append((0, y))
            q.append((tw - 1, y))
        def is_pave(r, g, b):
            # Sidewalk is warm pale beige/cream/stone gray; foliage is saturated green/gold; trunk is dark brown
            return (r > 180 and g > 155 and b > 125 and (r - b) < 85) or (r > 205 and g > 190 and b > 165)
        while q:
            cx, cy = q.popleft()
            if cx < 0 or cy < 0 or cx >= tw or cy >= th or vis[cy][cx]:
                continue
            vis[cy][cx] = True
            r, g, b, a = px[cx, cy]
            if is_pave(r, g, b):
                px[cx, cy] = (r, g, b, 0)
                q.append((cx + 1, cy))
                q.append((cx - 1, cy))
                q.append((cx, cy + 1))
                q.append((cx, cy - 1))
        canvas.paste(rs, (int(round(dx)), int(round(dy))), rs)

    for idx_t, trx in enumerate([6, 20, 32, 46, 53, 66, 79, 93]):
        tr_top = tree_green if idx_t % 2 == 0 else tree_gold
        tr_bot = tree_gold if idx_t % 2 == 0 else tree_green
        _stamp_city_tree(tr_top, (trx - 0.4) * tx, 11.4 * ty, int(1.9 * tx), int(2.9 * ty))
        _stamp_city_tree(tr_bot, (trx - 0.4) * tx, 51.4 * ty, int(1.9 * tx), int(2.9 * ty))

    blend_clean_center(canvas, orig, spec, trim_t=1.0, fade_t=1.2)
    # Keep the outer vertical asphalt street crisp above and below the center seam
    tile_v_strip(canvas, v_asph, int(49 * tx), int(6 * ty), int(2.1 * tx), int(18.5 * ty), feather_x=2, feather_y=4)
    tile_v_strip(canvas, v_asph, int(49 * tx), int(38.0 * ty), int(2.1 * tx), int(52 * ty), feather_x=2, feather_y=4)
    stamp_corners(canvas, orig, frac_x=0.10, frac_y=0.18, scale=1.05)

    out_path = os.path.join(OUT_DIR, "tiny_city.png")
    canvas.save(out_path, optimize=True)
    print(f"synthesized tiny_city -> {out_path} ({out_w}x{out_h})")


def synth_tiny_ski() -> None:
    spec = SPECS["tiny_ski"]
    orig = Image.open(os.path.join(ORIG_DIR, "tiny_ski.png")).convert("RGB")
    out_w, out_h = spec["out"]
    tx, ty = out_w / spec["new"][0], out_h / spec["new"][1]

    snow_patches = [
        ncrop(orig, (0.65, 0.36, 0.96, 0.56)),
        ncrop(orig, (0.65, 0.67, 0.96, 0.78)),
        ncrop(orig, (0.18, 0.60, 0.28, 0.88)),
        ncrop(orig, (0.18, 0.30, 0.28, 0.48)),
    ]
    canvas = quilt_bg(out_w, out_h, snow_patches, seed=707, scale=1.1, overlap=0.38, allow_hflip=True)

    # Clean alpine mountain horizon (excluding corner pine trees) tiled across full width
    mtns = ncrop(orig, (0.12, 0.0, 0.80, 0.088))
    tile_h_strip(canvas, mtns, 0, 0, out_w, int(5.2 * ty), feather_x=24, feather_y=12)

    # Grand central corduroy piste (x=46..54, y=7..63) + 2 jumps
    piste_top = ncrop(orig, (0.392, 0.14, 0.608, 0.46))
    piste_bot = ncrop(orig, (0.392, 0.62, 0.608, 0.90))
    piste_w = int(8.2 * tx)
    px0 = int(45.9 * tx)
    tile_v_strip(canvas, piste_top, px0, int(7 * ty), piste_w, int(35 * ty), feather_x=10, feather_y=10)
    tile_v_strip(canvas, piste_bot, px0, int(34 * ty), piste_w, int(63 * ty), feather_x=10, feather_y=10)
    jump = ncrop(orig, (0.392, 0.515, 0.608, 0.595))
    for jy in [23.6, 43.6]:
        paste_feathered(canvas, jump.resize((piste_w, int(2.8 * ty)), Image.Resampling.LANCZOS), px0, jy * ty, 8, 10)

    # Safety nets & snow-laden pines flanking full piste (verified from grid_ski.png)
    net_red = ncrop(orig, (0.344, 0.188, 0.380, 0.232))
    net_blue = ncrop(orig, (0.594, 0.188, 0.629, 0.232))
    pine = ncrop(orig, (0.640, 0.045, 0.684, 0.120))
    for y in range(6, 61, 3):
        stamp_rgba_cutout(canvas, net_red, 44.3 * tx, (y - 0.35) * ty, int(1.6 * tx), int(1.8 * ty), bg_tol=26, bg_feather=12)
        stamp_rgba_cutout(canvas, net_blue, 54.0 * tx, (y - 0.35) * ty, int(1.6 * tx), int(1.8 * ty), bg_tol=26, bg_feather=12)
        stamp_rgba_cutout(canvas, pine, 42.1 * tx, (y - 1.1) * ty, int(2.1 * tx), int(2.7 * ty), bg_tol=32, bg_feather=14)
        stamp_rgba_cutout(canvas, pine, 55.8 * tx, (y - 1.1) * ty, int(2.1 * tx), int(2.7 * ty), bg_tol=32, bg_feather=14)

    # Organic alpine pine groves flanking slopes (matching build_world_scenes.gd)
    organic_pines = [
        (5, 11), (8, 13), (11, 10), (19, 12), (22, 15), (25, 11),
        (6, 23), (10, 26), (14, 21), (24, 27), (29, 23), (32, 26),
        (8, 34), (12, 31), (27, 36), (31, 39),
        (7, 48), (11, 51), (15, 47), (21, 50), (32, 49),
        (62, 12), (67, 10), (71, 14), (79, 11), (84, 15), (91, 12), (94, 16),
        (64, 24), (69, 21), (73, 27), (85, 22), (90, 26), (94, 24),
        (65, 38), (70, 35), (84, 39), (89, 36), (93, 41),
        (63, 49), (68, 46), (77, 50), (88, 48), (92, 52),
        (10, 62), (20, 63), (75, 62), (88, 63),
    ]
    rng_ski = random.Random(777)
    for x, y in organic_pines:
        sc = rng_ski.uniform(0.90, 1.25)
        pw = int(round(2.1 * sc * tx))
        ph = int(round(2.7 * sc * ty))
        stamp_rgba_cutout(canvas, pine, (x - 0.6) * tx, (y - 1.2 * sc) * ty, pw, ph, bg_tol=32, bg_feather=14)

    # West gondola lift tower, continuous black cable & bottom pole (x=37, y=6..60)
    tower_top = ncrop(orig, (0.148, 0.105, 0.184, 0.165))
    pole_bot = ncrop(orig, (0.155, 0.800, 0.175, 0.860))
    draw = ImageDraw.Draw(canvas)
    cx = int(round(37.0 * tx))
    draw.rectangle([cx - 2, int(7 * ty), cx + 2, int(60 * ty)], fill=(58, 66, 82))
    draw.line([(cx - 3, int(7 * ty)), (cx - 3, int(60 * ty))], fill=(185, 200, 220), width=1)
    stamp_rgba_cutout(canvas, tower_top, (37.0 - 0.85) * tx, 5.8 * ty, int(1.7 * tx), int(2.0 * ty), bg_tol=26, bg_feather=12)
    stamp_rgba_cutout(canvas, pole_bot, (37.0 - 0.45) * tx, 58.6 * ty, int(0.9 * tx), int(2.0 * ty), bg_tol=26, bg_feather=12)

    # Corner snow-pine vignettes
    stamp_corners(canvas, orig, frac_x=0.11, frac_y=0.14, scale=1.15)

    out_path = os.path.join(OUT_DIR, "tiny_ski.png")
    canvas.save(out_path, optimize=True)
    print(f"synthesized tiny_ski -> {out_path} ({out_w}x{out_h})")


def synth_cottage_interior() -> None:
    spec = SPECS["cottage_interior"]
    orig = Image.open(os.path.join(ORIG_DIR, "cottage_interior.png")).convert("RGB")
    out_w, out_h = spec["out"]
    tx, ty = out_w / spec["new"][0], out_h / spec["new"][1]

    # Honey-oak floorboards tiled seamlessly
    floor_strip = ncrop(orig, (0.08, 0.30, 0.92, 0.86))
    canvas = Image.new("RGB", (out_w, out_h), (190, 128, 64))
    tile_2d_patch(canvas, floor_strip, 0, int(1.8 * ty), out_w, out_h, int(15.5 * tx), int(7.5 * ty), fx=0, fy=0, seam_ov=8)

    # Top wall (plaster + chestnut wainscoting)
    wall_top = ncrop(orig, (0.40, 0.0, 0.60, 0.148))
    tile_h_strip(canvas, wall_top, 0, 0, out_w, int(2.05 * ty), feather_x=6, feather_y=2)

    # 6 sunlit windows + warm golden rays on floorboards at x=6, 13, 20, 27, 34, 41
    win_ray = ncrop(orig, (0.205, 0.0, 0.365, 0.30))
    win_w = int(round(3.1 * tx))
    win_h = int(round(4.1 * ty))
    win_rs = win_ray.resize((win_w, win_h), Image.Resampling.LANCZOS)
    win_mask = edge_fade_mask(win_w, win_h, left=14, right=14, bottom=28)
    for wx in [6, 13, 20, 27, 34, 41]:
        canvas.paste(win_rs, (int(round((wx - 0.55) * tx)), 0), win_mask)

    # Left, right (open sunroom threshold y=16..19), and bottom (open front door x=23..25) oak beams
    wall_l = ncrop(orig, (0.0, 0.16, 0.055, 0.86))
    wall_r = ncrop(orig, (0.945, 0.16, 1.0, 0.45))
    wall_b = ncrop(orig, (0.06, 0.922, 0.44, 1.0))
    wt = int(round(1.0 * tx))
    wb = int(round(1.0 * ty))
    tile_v_strip(canvas, wall_l, 0, int(1.9 * ty), wt, out_h, feather_x=0, feather_y=6)
    tile_v_strip(canvas, wall_r, out_w - wt, int(1.9 * ty), wt, int(16.0 * ty), feather_x=0, feather_y=6)
    tile_v_strip(canvas, wall_r, out_w - wt, int(19.0 * ty), wt, out_h, feather_x=0, feather_y=6)
    tile_h_strip(canvas, wall_b, wt, out_h - wb, int(23.0 * tx), wb, feather_x=6, feather_y=0)
    tile_h_strip(canvas, wall_b, int(25.0 * tx), out_h - wb, out_w - wt, wb, feather_x=6, feather_y=0)

    # Interior dark-oak partition walls dividing manor into 6 cozy rooms (matching build_world_scenes.gd)
    for vx in [16, 31]:
        tile_v_strip(canvas, wall_l, int(vx * tx), int(1.9 * ty), wt, int(8.0 * ty), feather_x=2, feather_y=3)
        tile_v_strip(canvas, wall_l, int(vx * tx), int(13.0 * ty), wt, int(22.0 * ty), feather_x=2, feather_y=3)
        tile_v_strip(canvas, wall_l, int(vx * tx), int(27.0 * ty), wt, int(33.0 * ty), feather_x=2, feather_y=3)
    for hx0, hx1 in [(1, 7), (11, 16), (17, 21), (27, 31), (32, 37), (41, 47)]:
        tile_h_strip(canvas, wall_b, int(hx0 * tx), int(15.0 * ty), int(hx1 * tx), wb, feather_x=3, feather_y=2)

    out_path = os.path.join(OUT_DIR, "cottage_interior.png")
    canvas.save(out_path, optimize=True)
    print(f"synthesized cottage_interior -> {out_path} ({out_w}x{out_h})")


def synth_mine() -> None:
    spec = SPECS["mine"]
    orig = Image.open(os.path.join(ORIG_DIR, "mine.png")).convert("RGB")
    out_w, out_h = spec["out"]
    tx, ty = out_w / spec["new"][0], out_h / spec["new"][1]

    floor_patches = [
        ncrop(orig, (0.10, 0.12, 0.56, 0.58)),
        ncrop(orig, (0.44, 0.36, 0.90, 0.86)),
        ncrop(orig, (0.12, 0.44, 0.58, 0.88)),
    ]
    canvas = quilt_bg(out_w, out_h, floor_patches, seed=909, scale=0.95, overlap=0.38, allow_hflip=True)

    # 1-tile rough perimeter rock walls with timber supports & turquoise crystal glints
    wall_t = ncrop(orig, (0.08, 0.0, 0.92, 0.062))
    wall_b = ncrop(orig, (0.08, 0.935, 0.44, 1.0))
    wall_l = ncrop(orig, (0.0, 0.08, 0.044, 0.90))
    wall_r = ncrop(orig, (0.956, 0.08, 1.0, 0.90))
    steps = ncrop(orig, (0.452, 0.930, 0.548, 1.0))

    wt = int(round(1.0 * tx))
    ht = int(round(1.0 * ty))
    tile_h_strip(canvas, wall_t, 0, 0, out_w, int(ht * 1.18), feather_x=8, feather_y=4)
    tile_h_strip(canvas, wall_b, 0, out_h - int(ht * 1.12), int(32.5 * tx), int(ht * 1.12), feather_x=8, feather_y=4)
    tile_h_strip(canvas, wall_b, int(35.5 * tx), out_h - int(ht * 1.12), out_w, int(ht * 1.12), feather_x=8, feather_y=4)
    tile_v_strip(canvas, wall_l, 0, 0, int(wt * 1.10), out_h, feather_x=4, feather_y=8)
    tile_v_strip(canvas, wall_r, out_w - int(wt * 1.10), 0, int(wt * 1.10), out_h, feather_x=4, feather_y=8)
    paste_feathered(canvas, steps.resize((int(3.2 * tx), int(ht * 1.15)), Image.Resampling.LANCZOS), int(32.4 * tx), out_h - int(ht * 1.15), 4, 2)

    out_path = os.path.join(OUT_DIR, "mine.png")
    canvas.save(out_path, optimize=True)
    print(f"synthesized mine -> {out_path} ({out_w}x{out_h})")


BUILDERS = {
    "station_path": patch_station_path,
    "stream_valley": patch_stream_valley,
    "cottage_yard": synth_cottage_yard,
    "windmill_market": synth_windmill_market,
    "mirror_lake": synth_mirror_lake,
    "whispering_woods": synth_whispering_woods,
    "starlight_hill": synth_starlight_hill,
    "tiny_city": synth_tiny_city,
    "tiny_ski": synth_tiny_ski,
    "cottage_interior": synth_cottage_interior,
    "mine": synth_mine,
}


def main():
    targets = sys.argv[1:] if len(sys.argv) > 1 else list(BUILDERS.keys())
    for sid in targets:
        BUILDERS[sid]()


if __name__ == "__main__":
    main()
