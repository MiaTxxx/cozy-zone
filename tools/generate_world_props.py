#!/usr/bin/env python3
"""Generate 4 world landmark props for Cozy Zone's 7-map valley network:
- windmill.png (160x192 RGBA)
- market_stall.png (128x96 RGBA)
- wood_pavilion.png (128x128 RGBA)
- stone_lantern.png (48x64 RGBA)

Uses the Cozy Pixel Art quantization + warm outline + ground shadow pipeline,
with automatic fallback to crisp procedural pixel art if the image API is unreachable.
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
    # Max 2 retries (up to 3 total attempts or 2 attempts; keep fast & resilient)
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
            with urllib.request.urlopen(req, timeout=90) as resp:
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


def build_procedural_prop(prop_id: str) -> Image.Image:
    """Deterministic Fields-of-Mistria style procedural pixel landmark fallback."""
    WOOD_D = (122, 78, 50, 255)
    WOOD_M = (168, 114, 72, 255)
    WOOD_L = (204, 152, 102, 255)
    CREAM_L = (242, 228, 202, 255)
    CREAM_S = (218, 198, 168, 255)
    STONE_D = (132, 128, 124, 255)
    STONE_M = (168, 162, 156, 255)
    STONE_L = (198, 192, 184, 255)
    ROOF_D = (176, 86, 62, 255)
    ROOF_M = (208, 108, 76, 255)
    ROOF_L = (230, 134, 96, 255)
    SAIL_L = (248, 238, 218, 255)
    SAIL_S = (224, 208, 182, 255)

    if prop_id == "windmill":
        img = Image.new("RGBA", (160, 192), (0, 0, 0, 0))
        d = ImageDraw.Draw(img)
        cx = 80
        # Stone foundation (y = 140..182)
        d.polygon([(cx - 34, 182), (cx + 34, 182), (cx + 28, 140), (cx - 28, 140)], fill=STONE_M)
        for row_y in range(144, 180, 8):
            d.line([(cx - 30, row_y), (cx + 30, row_y)], fill=STONE_D, width=1)
            for bx in range(cx - 24 + (row_y % 16) // 2, cx + 26, 12):
                d.rectangle([bx, row_y + 1, bx + 6, row_y + 6], fill=STONE_L)
        # Tapered cream & timber tower (y = 66..142)
        d.polygon([(cx - 27, 142), (cx + 27, 142), (cx + 20, 68), (cx - 20, 68)], fill=CREAM_L)
        d.polygon([(cx + 8, 142), (cx + 27, 142), (cx + 20, 68), (cx + 6, 68)], fill=CREAM_S)
        # Timber beams
        d.line([(cx - 26, 140), (cx - 19, 68)], fill=WOOD_D, width=3)
        d.line([(cx + 26, 140), (cx + 19, 68)], fill=WOOD_D, width=3)
        d.rectangle([cx - 24, 104, cx + 24, 108], fill=WOOD_M)
        # Conical terracotta roof cap (y = 32..70)
        d.polygon([(cx - 26, 70), (cx + 26, 70), (cx + 6, 34), (cx - 6, 34)], fill=ROOF_M)
        d.polygon([(cx - 22, 68), (cx - 2, 68), (cx - 2, 36)], fill=ROOF_L)
        d.polygon([(cx + 4, 68), (cx + 25, 68), (cx + 6, 35)], fill=ROOF_D)
        for ry in range(42, 68, 7):
            hw = int(6 + (ry - 34) * 0.56)
            d.line([(cx - hw, ry), (cx + hw, ry)], fill=ROOF_D, width=1)
        # Arched wooden door & cozy window
        d.rounded_rectangle([cx - 9, 152, cx + 9, 182], radius=8, fill=WOOD_D)
        d.rounded_rectangle([cx - 7, 155, cx + 7, 181], radius=6, fill=WOOD_M)
        d.ellipse([cx + 3, 168, cx + 5, 170], fill=(246, 214, 122, 255))
        d.rectangle([cx - 7, 114, cx + 7, 128], fill=WOOD_D)
        d.rectangle([cx - 5, 116, cx + 5, 126], fill=(252, 224, 142, 255))
        d.line([(cx, 115), (cx, 127)], fill=WOOD_D, width=1)
        d.line([(cx - 6, 121), (cx + 6, 121)], fill=WOOD_D, width=1)
        # 4 diagonal wooden sails centered around hub (cx, 66)
        hub_x, hub_y = cx, 66
        for deg in (42, 132, 222, 312):
            rad = math.radians(deg)
            ux, uy = math.cos(rad), math.sin(rad)
            px_v, py_v = -uy, ux
            # Sail lattice rectangle from r=10 to r=56
            p1 = (hub_x + ux * 10 + px_v * 3, hub_y + uy * 10 + py_v * 3)
            p2 = (hub_x + ux * 56 + px_v * 3, hub_y + uy * 56 + py_v * 3)
            p3 = (hub_x + ux * 56 + px_v * 15, hub_y + uy * 56 + py_v * 15)
            p4 = (hub_x + ux * 14 + px_v * 15, hub_y + uy * 14 + py_v * 15)
            d.polygon([p1, p2, p3, p4], fill=SAIL_L)
            d.line([p1, p2, p3, p4, p1], fill=WOOD_M, width=2)
            for r_step in (22, 34, 46):
                q1 = (hub_x + ux * r_step + px_v * 3, hub_y + uy * r_step + py_v * 3)
                q2 = (hub_x + ux * r_step + px_v * 15, hub_y + uy * r_step + py_v * 15)
                d.line([q1, q2], fill=SAIL_S, width=1)
            arm_end = (hub_x + ux * 58, hub_y + uy * 58)
            d.line([(hub_x, hub_y), arm_end], fill=WOOD_D, width=3)
        d.ellipse([hub_x - 6, hub_y - 6, hub_x + 6, hub_y + 6], fill=WOOD_D)
        d.ellipse([hub_x - 3, hub_y - 3, hub_x + 3, hub_y + 3], fill=WOOD_L)
        apply_warm_outline(img)
        return add_ground_shadow(img, 112, 18)

    if prop_id == "market_stall":
        img = Image.new("RGBA", (128, 96), (0, 0, 0, 0))
        d = ImageDraw.Draw(img)
        # Back & front wooden posts
        for x_post in (18, 106):
            d.rectangle([x_post, 26, x_post + 4, 86], fill=WOOD_D)
            d.rectangle([x_post + 1, 26, x_post + 2, 86], fill=WOOD_M)
        # Wooden counter body (y = 54..86)
        d.rectangle([16, 54, 112, 86], fill=WOOD_M)
        d.rectangle([16, 54, 112, 60], fill=WOOD_L)
        for px_x in range(24, 110, 10):
            d.line([(px_x, 60), (px_x, 86)], fill=WOOD_D, width=1)
        # Produce & flower baskets on counter (y = 44..56)
        baskets = [
            (24, [(232, 92, 82, 255), (246, 122, 98, 255)]),    # Red apples
            (48, [(244, 196, 78, 255), (252, 222, 116, 255)]),  # Lemons / pears
            (72, [(132, 192, 98, 255), (164, 216, 122, 255)]),  # Fresh greens
            (94, [(246, 148, 178, 255), (254, 222, 132, 255)]), # Flower bouquet
        ]
        for bx, cols in baskets:
            d.rectangle([bx, 48, bx + 16, 55], fill=WOOD_D)
            d.rectangle([bx + 1, 49, bx + 15, 54], fill=WOOD_L)
            for gx in range(bx + 2, bx + 14, 4):
                d.ellipse([gx, 43, gx + 5, 49], fill=cols[(gx // 4) % 2])
        # Red-and-white scalloped striped awning (y = 14..38)
        ROOF_RED = (214, 88, 76, 255)
        ROOF_RED_D = (182, 68, 58, 255)
        AWN_CREAM = (248, 238, 222, 255)
        AWN_CREAM_D = (224, 210, 190, 255)
        for idx, sx in enumerate(range(12, 112, 10)):
            is_red = (idx % 2 == 0)
            top_c = ROOF_RED if is_red else AWN_CREAM
            bot_c = ROOF_RED_D if is_red else AWN_CREAM_D
            d.polygon([(sx + 2, 14), (sx + 11, 14), (sx + 10, 32), (sx, 32)], fill=top_c)
            d.ellipse([sx, 28, sx + 10, 38], fill=bot_c)
        d.rectangle([14, 12, 114, 15], fill=WOOD_D)
        apply_warm_outline(img)
        return add_ground_shadow(img, 108, 14)

    if prop_id == "wood_pavilion":
        img = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
        d = ImageDraw.Draw(img)
        cx = 64
        # Octagonal stone & wood platform base (y = 92..118)
        d.polygon([(20, 104), (36, 94), (92, 94), (108, 104), (104, 118), (24, 118)], fill=STONE_M)
        d.polygon([(24, 102), (38, 95), (90, 95), (104, 102), (96, 110), (32, 110)], fill=WOOD_L)
        d.rectangle([50, 108, 78, 119], fill=STONE_L)
        d.line([(50, 113), (78, 113)], fill=STONE_D, width=1)
        # Back railings & wooden pillars
        for px_x in (26, 44, 84, 100):
            d.rectangle([px_x, 50, px_x + 5, 104], fill=WOOD_D)
            d.rectangle([px_x + 1, 50, px_x + 3, 104], fill=WOOD_M)
        # Side wooden balustrades (leaving center steps open)
        d.rectangle([26, 88, 50, 93], fill=WOOD_M)
        d.rectangle([78, 88, 104, 93], fill=WOOD_M)
        for rx in list(range(30, 49, 5)) + list(range(80, 102, 5)):
            d.rectangle([rx, 92, rx + 2, 103], fill=WOOD_D)
        # Warm hanging lantern under center eaves
        d.line([(cx, 50), (cx, 58)], fill=WOOD_D, width=2)
        d.rectangle([cx - 4, 58, cx + 4, 66], fill=(254, 224, 132, 255))
        d.rectangle([cx - 5, 57, cx + 5, 59], fill=WOOD_D)
        # Double-tier octagonal terracotta roof (y = 14..54)
        d.polygon([(12, 52), (cx - 18, 30), (cx + 18, 30), (116, 52), (102, 56), (26, 56)], fill=ROOF_M)
        d.polygon([(14, 51), (cx - 18, 30), (cx, 30), (cx - 8, 54), (26, 55)], fill=ROOF_L)
        d.polygon([(cx + 6, 30), (cx + 18, 30), (115, 51), (102, 55), (cx + 10, 54)], fill=ROOF_D)
        # Upper tier cap
        d.polygon([(36, 32), (cx, 15), (92, 32), (82, 35), (46, 35)], fill=ROOF_M)
        d.polygon([(38, 31), (cx, 15), (cx, 34), (46, 34)], fill=ROOF_L)
        # Golden finial ornament
        d.ellipse([cx - 3, 10, cx + 3, 16], fill=(242, 198, 92, 255))
        apply_warm_outline(img)
        return add_ground_shadow(img, 106, 16)

    # stone_lantern (48x64)
    img = Image.new("RGBA", (48, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    cx = 24
    MOSS_L = (128, 178, 96, 255)
    MOSS_D = (96, 144, 72, 255)
    GLOW_C = (255, 232, 148, 255)
    GLOW_W = (248, 192, 92, 255)
    # Pedestal & column
    d.rectangle([cx - 10, 50, cx + 10, 57], fill=STONE_D)
    d.rectangle([cx - 8, 48, cx + 8, 53], fill=STONE_M)
    d.rectangle([cx - 4, 34, cx + 4, 49], fill=STONE_M)
    d.rectangle([cx - 3, 34, cx, 49], fill=STONE_L)
    # Mid platform & glowing firebox
    d.rectangle([cx - 9, 31, cx + 9, 35], fill=STONE_D)
    d.rectangle([cx - 7, 20, cx + 7, 31], fill=STONE_M)
    d.rectangle([cx - 4, 22, cx + 4, 29], fill=GLOW_W)
    d.rectangle([cx - 2, 23, cx + 2, 28], fill=GLOW_C)
    # Pagoda cap roof + moss patches
    d.polygon([(cx - 13, 21), (cx, 11), (cx + 13, 21)], fill=STONE_M)
    d.polygon([(cx - 12, 20), (cx, 11), (cx, 20)], fill=STONE_L)
    d.ellipse([cx - 3, 7, cx + 3, 12], fill=STONE_L)
    # Cozy green moss tufts on roof & base
    d.rectangle([cx - 9, 17, cx - 3, 20], fill=MOSS_L)
    d.rectangle([cx + 3, 18, cx + 8, 20], fill=MOSS_D)
    d.rectangle([cx - 9, 51, cx - 4, 54], fill=MOSS_L)
    apply_warm_outline(img)
    return add_ground_shadow(img, 32, 8)


def main() -> None:
    specs = {
        "windmill": {
            "prompt": (
                "Top-down 3/4 RPG overworld building sprite, charming pastoral countryside windmill, "
                "cobblestone base, cream timber-framed tower, warm terracotta conical roof, four wooden lattice sails, "
                "arched wooden door, clean bold dark-brown outline, flat cel-shaded pastel colors like Fields of Mistria, "
                "isolated on transparent background, no ground grass, no text"
            ),
            "target_size": (160, 192),
            "colors": 32,
            "pad": 3,
            "shadow": (112, 18),
        },
        "market_stall": {
            "prompt": (
                "Top-down 3/4 RPG overworld prop sprite, cute cozy wooden countryside market stall booth, "
                "scalloped coral-red and cream-white striped fabric awning, honey wood counter with woven baskets "
                "of apples, lemons, greens and flowers, clean bold dark-brown outline, flat cel-shaded colors, "
                "isolated on transparent background, no ground grass, no text"
            ),
            "target_size": (128, 96),
            "colors": 28,
            "pad": 3,
            "shadow": (108, 14),
        },
        "wood_pavilion": {
            "prompt": (
                "Top-down 3/4 RPG overworld building sprite, cozy warm wooden octagonal scenic gazebo pavilion, "
                "warm terracotta tiled roof, wooden pillars and railings, stone steps, small warm hanging lantern, "
                "clean bold dark-brown outline, flat cel-shaded warm colors like Fields of Mistria, "
                "isolated on transparent background, no ground grass, no text"
            ),
            "target_size": (128, 128),
            "colors": 28,
            "pad": 3,
            "shadow": (106, 16),
        },
        "stone_lantern": {
            "prompt": (
                "Top-down 3/4 RPG overworld prop sprite, cute mossy stone forest lantern with warm amber light glowing inside, "
                "carved grey stone pedestal and cap with soft green moss, clean bold dark-brown outline, flat cel-shaded colors, "
                "isolated on transparent background, no ground grass, no text"
            ),
            "target_size": (48, 64),
            "colors": 20,
            "pad": 2,
            "shadow": (32, 8),
        },
    }

    out_dir = ROOT / "assets" / "sprites" / "props"
    out_dir.mkdir(parents=True, exist_ok=True)

    raw_results: dict[str, Image.Image | None] = {}
    with ThreadPoolExecutor(max_workers=4) as pool:
        futs = {
            pool.submit(call_image_api, prop_id, spec["prompt"], "1024x1024", True): prop_id
            for prop_id, spec in specs.items()
        }
        for fut in as_completed(futs):
            prop_id = futs[fut]
            try:
                raw_results[prop_id] = fut.result()
                print(f"[API OK] {prop_id}", flush=True)
            except Exception as err:
                raw_results[prop_id] = None
                print(f"[API FALLBACK] {prop_id} -> using procedural pixel prop ({err})", flush=True)

    for prop_id, spec in specs.items():
        raw_img = raw_results.get(prop_id)
        if raw_img is not None:
            quant = crisp_quantize_rgba(
                raw_img,
                spec["target_size"],
                colors=spec["colors"],
                pad=spec["pad"],
                add_outline=True,
                anchor_bottom=True,
            )
            sw, sh = spec["shadow"]
            final_img = add_ground_shadow(quant, sw, sh)
        else:
            final_img = build_procedural_prop(prop_id)

        out_path = out_dir / f"{prop_id}.png"
        final_img.save(out_path, "PNG")
        print(f"Saved {out_path.relative_to(ROOT)} -> {final_img.size} mode={final_img.mode}", flush=True)


if __name__ == "__main__":
    main()
