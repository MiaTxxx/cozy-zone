#!/usr/bin/env python3
"""Generate 5 tall overworld tree sprites and 7 tool-action VFX/debris sprites
for Cozy Zone using gpt-image-2.6 + crisp_quantize_rgba warm-outline pipeline.
"""

from __future__ import annotations

import base64
import io
import json
import math
import time
import urllib.request
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
API_URL = "https://hub.linux.do/v1/images/generations"
API_KEY = "ah-b7c7c879bd1ba913dc25a4507450977949bb1dc44b299fbc5b4f2bbf5e8ba965"
MODEL = "gpt-image-2.6"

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
    for attempt in range(2):
        try:
            req = urllib.request.Request(
                API_URL,
                data=json.dumps(payload).encode("utf-8"),
                headers={
                    "Content-Type": "application/json",
                    "Authorization": f"Bearer {API_KEY}",
                },
            )
            with urllib.request.urlopen(req, timeout=110) as resp:
                data = json.loads(resp.read().decode("utf-8"))
            raw = base64.b64decode(data["data"][0]["b64_json"])
            img = Image.open(io.BytesIO(raw)).convert("RGBA")
            img.save(cache_file, "PNG")
            return img
        except Exception as e:
            last_err = e
            if attempt == 0:
                time.sleep(1.5)
    raise RuntimeError(f"Failed to generate {key}: {last_err}")


def apply_warm_outline(canvas: Image.Image) -> Image.Image:
    tw, th = canvas.size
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


def crisp_quantize_rgba(
    img: Image.Image,
    target_size: tuple[int, int],
    colors: int = 28,
    pad: int = 2,
    add_outline: bool = True,
    anchor_bottom: bool = False,
) -> Image.Image:
    """Convert high-res RGBA illustration/pixel-art into clean, non-noisy low-res pixel art."""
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

    bg = Image.new("RGBA", img.size, (180, 155, 135, 255))
    comp = Image.alpha_composite(bg, img).convert("RGB")
    small_rgb = comp.resize((nw, nh), Image.Resampling.BOX)
    small_a = img.getchannel("A").resize((nw, nh), Image.Resampling.BOX).point(lambda v: 255 if v >= 115 else 0)

    quant_rgb = small_rgb.quantize(colors=colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")
    small = Image.merge("RGBA", (*quant_rgb.split(), small_a))

    canvas = Image.new("RGBA", (tw, th), (0, 0, 0, 0))
    ox = (tw - nw) // 2
    oy = (th - pad - nh) if anchor_bottom else ((th - nh) // 2)
    canvas.paste(small, (ox, oy), small)

    if add_outline:
        apply_warm_outline(canvas)
    return canvas


def build_procedural_fallback(asset_id: str, target_size: tuple[int, int]) -> Image.Image:
    tw, th = target_size
    img = Image.new("RGBA", (tw, th), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    if asset_id == "tall_pine":
        cx = tw // 2
        d.rectangle([cx - 9, th - 46, cx + 9, th - 3], fill=(122, 82, 56, 255))
        d.rectangle([cx - 5, th - 44, cx + 2, th - 4], fill=(148, 102, 70, 255))
        tiers = [
            (th - 34, 46, 36, (45, 95, 62, 255), (68, 128, 82, 255)),
            (th - 62, 42, 34, (52, 108, 68, 255), (78, 144, 92, 255)),
            (th - 92, 36, 32, (62, 124, 76, 255), (92, 160, 104, 255)),
            (th - 122, 28, 30, (74, 142, 86, 255), (108, 178, 118, 255)),
            (th - 150, 19, 28, (88, 158, 98, 255), (126, 196, 134, 255)),
        ]
        for base_y, half_w, h_tier, dark_c, hi_c in tiers:
            poly = [(cx, base_y - h_tier), (cx - half_w, base_y), (cx + half_w, base_y)]
            d.polygon(poly, fill=dark_c)
            poly_hi = [(cx, base_y - h_tier + 2), (cx - half_w + 8, base_y - 4), (cx + 4, base_y - 4)]
            d.polygon(poly_hi, fill=hi_c)
        return apply_warm_outline(img)

    if asset_id in ("tall_oak", "tall_broadleaf", "tall_cherry"):
        cx = tw // 2
        trunk_w = 13 if asset_id == "tall_oak" else 11
        d.rectangle([cx - trunk_w, th - 58, cx + trunk_w, th - 3], fill=(126, 84, 58, 255))
        d.rectangle([cx - trunk_w + 4, th - 56, cx + 3, th - 4], fill=(154, 108, 76, 255))
        d.polygon([(cx - trunk_w - 6, th - 3), (cx - trunk_w, th - 14), (cx + trunk_w, th - 14), (cx + trunk_w + 6, th - 3)], fill=(116, 76, 52, 255))
        if asset_id == "tall_cherry":
            c_dark = (224, 132, 164, 255)
            c_mid = (246, 168, 194, 255)
            c_hi = (255, 212, 226, 255)
        elif asset_id == "tall_broadleaf":
            c_dark = (54, 116, 68, 255)
            c_mid = (82, 152, 88, 255)
            c_hi = (122, 188, 112, 255)
        else:
            c_dark = (68, 124, 66, 255)
            c_mid = (98, 162, 84, 255)
            c_hi = (142, 198, 108, 255)
        clusters = [
            (cx - 26, th - 76, 28, 24),
            (cx + 26, th - 74, 28, 24),
            (cx, th - 68, 34, 26),
            (cx - 22, th - 104, 30, 26),
            (cx + 22, th - 102, 30, 26),
            (cx, th - 122, 34, 28),
        ]
        for bx, by, rx, ry in clusters:
            d.ellipse([bx - rx, by - ry, bx + rx, by + ry], fill=c_dark)
        for bx, by, rx, ry in clusters:
            d.ellipse([bx - rx + 4, by - ry + 2, bx + rx - 4, by + ry - 6], fill=c_mid)
        for bx, by, rx, ry in clusters[2:]:
            d.ellipse([bx - rx // 2, by - ry + 4, bx + rx // 2, by - 2], fill=c_hi)
        return apply_warm_outline(img)

    if asset_id == "tall_cypress":
        cx = tw // 2
        d.rectangle([cx - 6, th - 36, cx + 6, th - 3], fill=(120, 80, 56, 255))
        d.polygon([(cx, 8), (cx - 26, th - 30), (cx + 26, th - 30)], fill=(48, 104, 68, 255))
        d.ellipse([cx - 24, th - 58, cx + 24, th - 26], fill=(48, 104, 68, 255))
        d.polygon([(cx - 2, 14), (cx - 18, th - 36), (cx + 8, th - 36)], fill=(76, 142, 88, 255))
        d.ellipse([cx - 12, 24, cx + 6, th - 60], fill=(104, 174, 110, 255))
        return apply_warm_outline(img)

    if asset_id == "branch_twig":
        d.line([(2, 12), (12, 5)], fill=(138, 92, 58, 255), width=2)
        d.line([(7, 8), (11, 11)], fill=(138, 92, 58, 255), width=1)
        d.ellipse([9, 2, 14, 6], fill=(118, 186, 94, 255))
        d.ellipse([10, 9, 14, 13], fill=(96, 162, 78, 255))
        return apply_warm_outline(img)

    if asset_id == "leaf_cluster":
        d.ellipse([3, 4, 10, 11], fill=(208, 236, 186, 255))
        d.ellipse([6, 2, 13, 9], fill=(230, 248, 212, 255))
        d.ellipse([5, 7, 12, 13], fill=(186, 222, 164, 255))
        return apply_warm_outline(img)

    if asset_id == "wood_chip":
        d.polygon([(3, 4), (9, 3), (10, 8), (4, 9)], fill=(218, 170, 114, 255))
        d.polygon([(4, 6), (8, 5), (9, 8), (5, 8)], fill=(186, 136, 84, 255))
        return apply_warm_outline(img)

    if asset_id == "log_piece":
        d.rounded_rectangle([2, 5, 13, 12], radius=3, fill=(142, 92, 58, 255))
        d.ellipse([10, 5, 14, 12], fill=(224, 184, 132, 255))
        d.point((12, 8), fill=(162, 112, 72, 255))
        return apply_warm_outline(img)

    if asset_id == "stone_chip":
        d.polygon([(3, 5), (7, 2), (10, 6), (8, 9), (4, 9)], fill=(166, 174, 182, 255))
        d.polygon([(4, 5), (7, 3), (8, 6)], fill=(206, 214, 222, 255))
        return apply_warm_outline(img)

    if asset_id == "dirt_clod":
        d.polygon([(3, 6), (6, 3), (9, 5), (9, 9), (4, 9)], fill=(148, 100, 66, 255))
        d.polygon([(4, 5), (7, 4), (8, 6)], fill=(182, 128, 88, 255))
        return apply_warm_outline(img)

    if asset_id == "bobber_float":
        d.ellipse([3, 3, 9, 9], fill=(232, 74, 68, 255))
        d.chord([3, 3, 9, 9], start=0, end=180, fill=(246, 242, 232, 255))
        d.line([(6, 1), (6, 3)], fill=(238, 210, 110, 255), width=1)
        return apply_warm_outline(img)

    return img


def main() -> None:
    tree_specs = {
        "tall_pine": {
            "prompt": (
                "Top-down 3/4 RPG pixel-art tree sprite, very tall towering evergreen pine spruce tree, "
                "sturdy visible brown trunk at bottom, five lush layered dark-emerald and forest-green boughs tapering up, "
                "clean dark-brown outline, cozy Fields of Mistria pastel pixel art style, "
                "isolated on pure transparent background, NO ground grass, NO cast shadow, no text"
            ),
            "target_size": (112, 192),
            "colors": 28,
            "pad": 2,
            "anchor_bottom": True,
        },
        "tall_oak": {
            "prompt": (
                "Top-down 3/4 RPG pixel-art tree sprite, tall majestic ancient oak tree, "
                "thick sturdy gnarled brown trunk and roots visible at bottom, huge lush layered leafy green canopy, "
                "clean dark-brown outline, cozy Fields of Mistria pastel pixel art style, "
                "isolated on pure transparent background, NO ground grass, NO cast shadow, no text"
            ),
            "target_size": (128, 176),
            "colors": 28,
            "pad": 2,
            "anchor_bottom": True,
        },
        "tall_cypress": {
            "prompt": (
                "Top-down 3/4 RPG pixel-art tree sprite, tall slender upright cypress fir tree, "
                "neat brown trunk at bottom, narrow flame-shaped lush deep-teal and sage-green foliage, "
                "clean dark-brown outline, cozy Fields of Mistria pastel pixel art style, "
                "isolated on pure transparent background, NO ground grass, NO cast shadow, no text"
            ),
            "target_size": (80, 176),
            "colors": 24,
            "pad": 2,
            "anchor_bottom": True,
        },
        "tall_broadleaf": {
            "prompt": (
                "Top-down 3/4 RPG pixel-art tree sprite, tall lush woodland broadleaf maple tree, "
                "clear warm brown trunk at bottom, rich rounded emerald-sage layered canopy with sunlit leaf highlights, "
                "clean dark-brown outline, cozy Fields of Mistria pastel pixel art style, "
                "isolated on pure transparent background, NO ground grass, NO cast shadow, no text"
            ),
            "target_size": (120, 176),
            "colors": 28,
            "pad": 2,
            "anchor_bottom": True,
        },
        "tall_cherry": {
            "prompt": (
                "Top-down 3/4 RPG pixel-art tree sprite, tall blooming sakura cherry blossom tree, "
                "sturdy dark-brown trunk visible at bottom, voluminous fluffy layered pastel-pink and rose blossom canopy, "
                "clean dark-brown outline, cozy Fields of Mistria pastel pixel art style, "
                "isolated on pure transparent background, NO ground grass, NO cast shadow, no text"
            ),
            "target_size": (128, 176),
            "colors": 28,
            "pad": 2,
            "anchor_bottom": True,
        },
    }

    vfx_specs = {
        "branch_twig": {
            "prompt": (
                "2D RPG pixel-art single small broken tree twig branch with 2 tiny leaves, "
                "warm brown wood, clean dark-brown pixel outline, centered, transparent background, no text"
            ),
            "target_size": (16, 16),
            "colors": 14,
            "pad": 1,
            "anchor_bottom": False,
        },
        "leaf_cluster": {
            "prompt": (
                "2D RPG pixel-art tiny cluster of 3 pale mint-white soft pastel tree leaves, "
                "bright neutral-light tint suitable for color modulation, clean outline, centered, transparent background, no text"
            ),
            "target_size": (16, 16),
            "colors": 12,
            "pad": 1,
            "anchor_bottom": False,
        },
        "wood_chip": {
            "prompt": (
                "2D RPG pixel-art single small flying wood splinter chip from axe chopping, "
                "light golden tan wood grain, clean dark-brown outline, centered, transparent background, no text"
            ),
            "target_size": (12, 12),
            "colors": 10,
            "pad": 1,
            "anchor_bottom": False,
        },
        "log_piece": {
            "prompt": (
                "2D RPG pixel-art cute small cut firewood timber log piece showing bark and pale wood ring end, "
                "clean dark-brown pixel outline, centered, transparent background, no text"
            ),
            "target_size": (16, 16),
            "colors": 14,
            "pad": 1,
            "anchor_bottom": False,
        },
        "stone_chip": {
            "prompt": (
                "2D RPG pixel-art single jagged grey rock stone shard fragment from pickaxe mining, "
                "clean dark outline, centered, transparent background, no text"
            ),
            "target_size": (12, 12),
            "colors": 10,
            "pad": 1,
            "anchor_bottom": False,
        },
        "dirt_clod": {
            "prompt": (
                "2D RPG pixel-art single small warm-brown soil dirt clod lump from shovel digging, "
                "clean dark-brown outline, centered, transparent background, no text"
            ),
            "target_size": (12, 12),
            "colors": 10,
            "pad": 1,
            "anchor_bottom": False,
        },
        "bobber_float": {
            "prompt": (
                "2D RPG pixel-art cute classic red-and-cream round fishing bobber float, "
                "clean dark-brown pixel outline, centered, transparent background, no text"
            ),
            "target_size": (12, 12),
            "colors": 12,
            "pad": 1,
            "anchor_bottom": False,
        },
    }

    tree_out_dir = ROOT / "assets" / "sprites" / "props" / "tall"
    vfx_out_dir = ROOT / "assets" / "sprites" / "vfx" / "tools"
    tree_out_dir.mkdir(parents=True, exist_ok=True)
    vfx_out_dir.mkdir(parents=True, exist_ok=True)

    all_specs = {}
    for k, v in tree_specs.items():
        all_specs[k] = (v, tree_out_dir)
    for k, v in vfx_specs.items():
        all_specs[k] = (v, vfx_out_dir)

    raw_results: dict[str, Image.Image | None] = {}
    with ThreadPoolExecutor(max_workers=6) as pool:
        futs = {
            pool.submit(call_image_api, asset_id, spec["prompt"], "1024x1024", True): asset_id
            for asset_id, (spec, _) in all_specs.items()
        }
        for fut in as_completed(futs):
            asset_id = futs[fut]
            try:
                raw_results[asset_id] = fut.result()
                print(f"[API OK] {asset_id}", flush=True)
            except Exception as err:
                raw_results[asset_id] = None
                print(f"[API FALLBACK] {asset_id} -> procedural ({err})", flush=True)

    for asset_id, (spec, out_dir) in all_specs.items():
        raw_img = raw_results.get(asset_id)
        if raw_img is not None:
            final_img = crisp_quantize_rgba(
                raw_img,
                spec["target_size"],
                colors=spec["colors"],
                pad=spec["pad"],
                add_outline=True,
                anchor_bottom=spec["anchor_bottom"],
            )
        else:
            final_img = build_procedural_fallback(asset_id, spec["target_size"])

        out_path = out_dir / f"{asset_id}.png"
        final_img.save(out_path, "PNG")
        print(f"Saved {out_path.relative_to(ROOT)} -> {final_img.size} mode={final_img.mode}", flush=True)


if __name__ == "__main__":
    main()
