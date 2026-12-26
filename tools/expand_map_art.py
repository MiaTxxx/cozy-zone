#!/usr/bin/env python3
"""Slice expanded Godot tile-layout blueprints into overlapping panels for
image-generator outpainting, then seamlessly stitch generated panels back into
final high-res assets/maps/<scene_id>.png textures.

Usage:
    python tools/expand_map_art.py slice [scene_id ...]
    python tools/expand_map_art.py stitch [scene_id ...]
"""
import glob
import json
import math
import os
import sys
from PIL import Image

LAYOUT_DIR = "tools/_preview/maps/layout"
ORIG_DIR = "tools/_orig_maps"
PANELS_DIR = "tools/_map_panels"
OUT_DIR = "assets/maps"

OVERLAP_FRAC = 0.20

MAP_SPECS = {
    "station_path": {
        "new": (96, 58), "old": (36, 22), "off": (30, 18),
        "out": (3072, 1856), "grid": (2, 2), "center_blend": True,
    },
    "stream_valley": {
        "new": (106, 64), "old": (40, 24), "off": (33, 20),
        "out": (3392, 2048), "grid": (2, 2), "center_blend": True,
    },
    "cottage_yard": {
        "new": (148, 80), "old": (56, 30), "off": (46, 25),
        "out": (3848, 2080), "grid": (3, 2), "center_blend": True,
    },
    "whispering_woods": {
        "new": (100, 64), "old": (38, 24), "off": (31, 20),
        "out": (3200, 2048), "grid": (2, 2), "center_blend": True,
    },
    "starlight_hill": {
        "new": (100, 58), "old": (38, 22), "off": (31, 18),
        "out": (3200, 1856), "grid": (2, 2), "center_blend": True,
    },
    "mirror_lake": {
        "new": (106, 64), "old": (40, 24), "off": (33, 20),
        "out": (3392, 2048), "grid": (2, 2), "center_blend": True,
    },
    "windmill_market": {
        "new": (106, 64), "old": (40, 24), "off": (33, 20),
        "out": (3392, 2048), "grid": (2, 2), "center_blend": True,
    },
    "tiny_city": {
        "new": (100, 58), "old": (38, 22), "off": (31, 18),
        "out": (3200, 1856), "grid": (2, 2), "center_blend": True,
    },
    "tiny_ski": {
        "new": (100, 68), "old": (38, 26), "off": (31, 21),
        "out": (3200, 2176), "grid": (2, 2), "center_blend": False,
    },
    "cottage_interior": {
        "new": (48, 34), "old": (18, 13), "off": (15, 11),
        "out": (2304, 1632), "grid": (2, 2), "center_blend": False,
    },
    "mine": {
        "new": (68, 48), "old": (26, 18), "off": (21, 15),
        "out": (2720, 1920), "grid": (2, 2), "center_blend": False,
    },
}


def compute_spans(total: int, count: int, overlap_frac: float):
    """Return list of (start, end) pixel intervals covering [0, total]."""
    base = total / count
    pad = base * overlap_frac * 0.5
    spans = []
    for i in range(count):
        s = 0 if i == 0 else int(round(i * base - pad))
        e = total if i == count - 1 else int(round((i + 1) * base + pad))
        s = max(0, min(s, total))
        e = max(s + 1, min(e, total))
        spans.append((s, e))
    return spans


def slice_scene(scene_id: str) -> None:
    spec = MAP_SPECS[scene_id]
    src_path = os.path.join(LAYOUT_DIR, f"{scene_id}.png")
    if not os.path.exists(src_path):
        raise FileNotFoundError(f"Missing layout PNG: {src_path}")
    img = Image.open(src_path).convert("RGB")
    lw, lh = img.size
    cols, rows = spec["grid"]
    out_w, out_h = spec["out"]

    bp_dir = os.path.join(PANELS_DIR, scene_id, "blueprints")
    gen_dir = os.path.join(PANELS_DIR, scene_id, "generated")
    os.makedirs(bp_dir, exist_ok=True)
    os.makedirs(gen_dir, exist_ok=True)

    lx_spans = compute_spans(lw, cols, OVERLAP_FRAC)
    ly_spans = compute_spans(lh, rows, OVERLAP_FRAC)
    ox_spans = compute_spans(out_w, cols, OVERLAP_FRAC)
    oy_spans = compute_spans(out_h, rows, OVERLAP_FRAC)

    panels = []
    for r in range(rows):
        for c in range(cols):
            lx0, lx1 = lx_spans[c]
            ly0, ly1 = ly_spans[r]
            ox0, ox1 = ox_spans[c]
            oy0, oy1 = oy_spans[r]
            crop = img.crop((lx0, ly0, lx1, ly1))
            name = f"p_{r}_{c}.png"
            crop.save(os.path.join(bp_dir, name))
            panels.append({
                "name": name,
                "row": r,
                "col": c,
                "layout_rect": [lx0, ly0, lx1, ly1],
                "out_rect": [ox0, oy0, ox1, oy1],
                "aspect": round((ox1 - ox0) / (oy1 - oy0), 3),
                "inner_edges": {
                    "left": c > 0,
                    "right": c < cols - 1,
                    "top": r > 0,
                    "bottom": r < rows - 1,
                },
            })
    manifest = {
        "scene_id": scene_id,
        "layout_size": [lw, lh],
        "out_size": [out_w, out_h],
        "grid": [cols, rows],
        "panels": panels,
    }
    with open(os.path.join(PANELS_DIR, scene_id, "manifest.json"), "w", encoding="utf-8") as f:
        json.dump(manifest, f, indent=2)
    print(f"sliced {scene_id}: layout={lw}x{lh} -> {len(panels)} panels ({cols}x{rows})")


def _cosine_ramp(length: int) -> list:
    if length <= 1:
        return [1.0] * max(1, length)
    return [0.5 - 0.5 * math.cos(math.pi * i / (length - 1)) for i in range(length)]


def _find_generated_panel(gen_dir: str, stem: str) -> str:
    for ext in (".png", ".jpg", ".jpeg", ".webp"):
        p = os.path.join(gen_dir, stem + ext)
        if os.path.exists(p):
            return p
    matches = glob.glob(os.path.join(gen_dir, stem + ".*"))
    if matches:
        return matches[0]
    raise FileNotFoundError(f"Missing generated panel for {stem} in {gen_dir}")


def _mean_rgb(img: Image.Image, box=None):
    sub = img.crop(box) if box else img
    small = sub.resize((64, 64), Image.Resampling.BILINEAR)
    px = list(small.get_flattened_data()) if hasattr(small, "get_flattened_data") else list(small.getdata())
    n = max(1, len(px))
    return [sum(p[i] for p in px) / n for i in range(3)]


def _match_tone_gentle(panel: Image.Image, target_mean, strength: float = 0.45) -> Image.Image:
    pm = _mean_rgb(panel)
    gains = []
    for i in range(3):
        ratio = target_mean[i] / max(15.0, pm[i])
        ratio = max(0.84, min(1.18, ratio))
        gains.append(1.0 + (ratio - 1.0) * strength)
    r, g, b = panel.split()
    r = r.point(lambda v: max(0, min(255, int(round(v * gains[0])))))
    g = g.point(lambda v: max(0, min(255, int(round(v * gains[1])))))
    b = b.point(lambda v: max(0, min(255, int(round(v * gains[2])))))
    return Image.merge("RGB", (r, g, b))


def stitch_scene(scene_id: str) -> None:
    spec = MAP_SPECS[scene_id]
    manifest_path = os.path.join(PANELS_DIR, scene_id, "manifest.json")
    if not os.path.exists(manifest_path):
        raise FileNotFoundError(f"Missing manifest: {manifest_path}")
    with open(manifest_path, "r", encoding="utf-8") as f:
        manifest = json.load(f)

    out_w, out_h = manifest["out_size"]
    cols, rows = manifest["grid"]
    gen_dir = os.path.join(PANELS_DIR, scene_id, "generated")
    orig_path = os.path.join(ORIG_DIR, f"{scene_id}.png")
    orig_img = Image.open(orig_path).convert("RGB")
    ow, oh = orig_img.size
    # Sample interior of original to avoid dark corner vignette bias
    ref_mean = _mean_rgb(orig_img, (int(ow * 0.15), int(oh * 0.15), int(ow * 0.85), int(oh * 0.85)))

    # Pure-PIL feather stitching (no numpy dependency required)
    # Draw panels onto an RGBA canvas in order; inner edges of later panels
    # blend smoothly via separable cosine alpha masks.
    canvas = Image.new("RGB", (out_w, out_h), (0, 0, 0))
    ov_x = max(16, int(round((out_w / cols) * OVERLAP_FRAC * 0.90)))
    ov_y = max(16, int(round((out_h / rows) * OVERLAP_FRAC * 0.90)))

    def _build_mask(pw: int, ph: int, edges: dict) -> Image.Image:
        # For painter's-order compositing: panels drawn left-to-right, top-to-bottom.
        # Feather ONLY left (if col > 0) and top (if row > 0) inner edges so each
        # newly laid panel smoothly dissolves over the already-placed neighbors!
        wx = [1.0] * pw
        wy = [1.0] * ph
        if edges["left"]:
            ramp = _cosine_ramp(min(ov_x, pw))
            for i, v in enumerate(ramp):
                wx[i] = v
        if edges["top"]:
            ramp = _cosine_ramp(min(ov_y, ph))
            for i, v in enumerate(ramp):
                wy[i] = v
        bx = bytes(max(0, min(255, int(round(v * 255)))) for v in wx)
        row_img = Image.frombytes("L", (pw, 1), bx).resize((pw, ph), Image.Resampling.NEAREST)
        if not edges["top"]:
            return row_img
        from PIL import ImageChops
        by = bytes(max(0, min(255, int(round(v * 255)))) for v in wy)
        col_img = Image.frombytes("L", (1, ph), by).resize((pw, ph), Image.Resampling.NEAREST)
        return ImageChops.multiply(row_img, col_img)

    ordered = sorted(manifest["panels"], key=lambda p: (p["row"], p["col"]))
    for pinfo in ordered:
        stem = os.path.splitext(pinfo["name"])[0]
        p_path = _find_generated_panel(gen_dir, stem)
        ox0, oy0, ox1, oy1 = pinfo["out_rect"]
        pw, ph = ox1 - ox0, oy1 - oy0
        panel = Image.open(p_path).convert("RGB").resize((pw, ph), Image.Resampling.LANCZOS)
        if spec["center_blend"] and scene_id not in ("tiny_city",):
            panel = _match_tone_gentle(panel, ref_mean, strength=0.45)
        mask = _build_mask(pw, ph, pinfo["inner_edges"])
        canvas.paste(panel, (ox0, oy0), mask)

    if spec["center_blend"]:
        nw, nh = spec["new"]
        old_w, old_h = spec["old"]
        off_x, off_y = spec["off"]
        tx = out_w / nw
        ty = out_h / nh
        trim_t = 2.0
        if scene_id == "tiny_city":
            trim_t = 1.2
        cx0 = int(round(ow * (trim_t / old_w)))
        cy0 = int(round(oh * (trim_t / old_h)))
        cx1 = int(round(ow * ((old_w - trim_t) / old_w)))
        cy1 = int(round(oh * ((old_h - trim_t) / old_h)))
        dx0 = int(round((off_x + trim_t) * tx))
        dy0 = int(round((off_y + trim_t) * ty))
        dx1 = int(round((off_x + old_w - trim_t) * tx))
        dy1 = int(round((off_y + old_h - trim_t) * ty))
        center_crop = orig_img.crop((cx0, cy0, cx1, cy1)).resize((dx1 - dx0, dy1 - dy0), Image.Resampling.LANCZOS)

        cw, ch = dx1 - dx0, dy1 - dy0
        fade = max(24, int(round(2.4 * min(tx, ty))))
        fade = min(fade, cw // 4, ch // 4)
        mx = [1.0] * cw
        my = [1.0] * ch
        ramp = _cosine_ramp(fade)
        for i, v in enumerate(ramp):
            mx[i] = v
            mx[cw - 1 - i] = v
            my[i] = v
            my[ch - 1 - i] = v
        from PIL import ImageChops
        bx = bytes(max(0, min(255, int(round(v * 255)))) for v in mx)
        by = bytes(max(0, min(255, int(round(v * 255)))) for v in my)
        rx = Image.frombytes("L", (cw, 1), bx).resize((cw, ch), Image.Resampling.NEAREST)
        ry = Image.frombytes("L", (1, ch), by).resize((cw, ch), Image.Resampling.NEAREST)
        cmask = ImageChops.multiply(rx, ry)
        canvas.paste(center_crop, (dx0, dy0), cmask)

    out_img = canvas

    os.makedirs(OUT_DIR, exist_ok=True)
    out_path = os.path.join(OUT_DIR, f"{scene_id}.png")
    out_img.save(out_path, optimize=True)
    print(f"stitched {scene_id} -> {out_path} ({out_w}x{out_h})")


def main() -> None:
    if len(sys.argv) < 2 or sys.argv[1] not in ("slice", "stitch"):
        print("Usage: python tools/expand_map_art.py <slice|stitch> [scene_id ...]")
        sys.exit(1)
    cmd = sys.argv[1]
    targets = sys.argv[2:] if len(sys.argv) > 2 else list(MAP_SPECS.keys())
    os.makedirs(PANELS_DIR, exist_ok=True)
    ignore = os.path.join(PANELS_DIR, ".gdignore")
    if not os.path.exists(ignore):
        open(ignore, "w").close()
    for sid in targets:
        if cmd == "slice":
            slice_scene(sid)
        else:
            stitch_scene(sid)


if __name__ == "__main__":
    main()
