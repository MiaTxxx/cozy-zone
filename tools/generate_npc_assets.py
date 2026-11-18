#!/usr/bin/env python3
"""Generate 4 Villager NPC pixel sprite sheets (192x256, 4x4 of 48x64) and portraits (128x128).

Reuses the Cozy Zone pixel art quantization & warm-outline pipeline from rebuild_cozy_art.py,
with automatic deterministic procedural pixel-art fallback if the image generation API fails
after 2 attempts or times out.
"""

from __future__ import annotations

import base64
import io
import json
import time
import urllib.request
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
OUT_DIR = ROOT / "assets" / "sprites" / "characters"
CACHE_DIR = ROOT / "tools" / "_raw_cache"

API_URL = "https://hub.linux.do/v1/images/generations"
API_KEY = "ah-b7c7c879bd1ba913dc25a4507450977949bb1dc44b299fbc5b4f2bbf5e8ba965"
MODEL = "gpt-image-2.6"

OUTLINE_DARK = (62, 43, 38, 255)
FRAME_WOOD = (162, 108, 68, 255)
CW, CH = 48, 64

NPC_SPECS: dict[str, dict] = {
    "station_master": {
        "title": "老站长·周伯",
        "portrait_prompt": (
            "Fields of Mistria and Stardew Valley style anime pixel art character portrait bust, "
            "kindly elderly countryside train station master grandpa, neat navy-blue station master cap with gold badge, "
            "fluffy white mustache and short neatly trimmed white beard, warm crinkly smiling eyes, "
            "warm walnut-brown tweed waistcoat vest over cream collared shirt and brass pocket watch chain, "
            "clean bold dark-brown lineart, flat cel-shaded pastel colors on solid warm cream-oat background, centered, no text"
        ),
        "down_prompt": (
            "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character facing directly forward (front view), "
            "kindly elderly station master grandpa wearing navy-blue station cap with gold badge, white beard and mustache, "
            "warm brown tweed vest over cream shirt, dark navy trousers, brown boots, "
            "clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
        ),
        "up_prompt": (
            "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character facing directly away (back view), "
            "showing back of navy-blue station cap and silver-white hair, warm brown tweed vest with cream sleeves, "
            "dark navy trousers, brown boots, "
            "clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
        ),
        "right_prompt": (
            "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character facing right (side profile view), "
            "kindly elderly station master grandpa wearing navy-blue cap, white mustache and beard, one warm dark eye, "
            "brown tweed vest over cream sleeve, navy trousers, brown boots, "
            "clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
        ),
        "palette": {
            "bg": (236, 226, 206, 255),
            "skin": (244, 206, 178, 255),
            "skin_shade": (222, 178, 148, 255),
            "hair": (236, 238, 242, 255),
            "hair_shade": (196, 202, 212, 255),
            "hat": (46, 68, 108, 255),
            "hat_trim": (230, 186, 86, 255),
            "top": (142, 96, 64, 255),
            "sleeve": (244, 236, 220, 255),
            "accent": (230, 186, 86, 255),
            "pants": (54, 68, 92, 255),
            "boots": (92, 58, 42, 255),
            "has_beard": True,
            "hat_style": "cap",
        },
    },
    "painter": {
        "title": "写生画师·沈墨",
        "portrait_prompt": (
            "Fields of Mistria and Stardew Valley style anime pixel art character portrait bust, "
            "gentle artistic young man landscape painter, soft dark ink-brown tousled hair under a cream-beige artist beret, "
            "calm expressive warm amber-brown eyes, soft warm smile, sage-green linen artist smock over ivory shirt "
            "with a leather sketchbook strap across chest, clean bold dark-brown lineart, "
            "flat cel-shaded pastel colors on solid soft mint-cream background, centered, no text"
        ),
        "down_prompt": (
            "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character facing directly forward (front view), "
            "gentle young male painter wearing cream-white artist beret, dark brown hair, large clear dark eyes, "
            "sage-green artist smock coat, brown leather satchel strap across chest, tan trousers, brown boots, "
            "clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
        ),
        "up_prompt": (
            "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character facing directly away (back view), "
            "showing cream-white beret on dark brown hair, sage-green artist smock with wooden sketch portfolio strapped on back, "
            "tan trousers, brown boots, "
            "clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
        ),
        "right_prompt": (
            "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character facing right (side profile view), "
            "young male painter with cream beret, dark brown hair, one clear eye, sage-green smock, sketch satchel at side, "
            "tan trousers, brown boots, "
            "clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
        ),
        "palette": {
            "bg": (224, 238, 224, 255),
            "skin": (248, 214, 188, 255),
            "skin_shade": (226, 186, 158, 255),
            "hair": (76, 62, 58, 255),
            "hair_shade": (56, 44, 42, 255),
            "hat": (238, 228, 204, 255),
            "hat_trim": (166, 132, 96, 255),
            "top": (118, 158, 122, 255),
            "sleeve": (134, 174, 136, 255),
            "accent": (152, 102, 66, 255),
            "pants": (176, 152, 120, 255),
            "boots": (96, 64, 46, 255),
            "has_beard": False,
            "hat_style": "beret",
        },
    },
    "florist": {
        "title": "花匠少女·杏儿",
        "portrait_prompt": (
            "Fields of Mistria and Stardew Valley style anime pixel art character portrait bust, "
            "cheerful energetic young florist girl with honey-chestnut twin braids, wide woven straw sun hat with pink wildflower ribbon, "
            "bright sparkling olive-green eyes, sunny smile, butter-yellow gardening apron over cream puff-sleeve blouse and leaf kerchief, "
            "clean bold dark-brown lineart, flat cel-shaded pastel colors on solid warm buttercup-cream background, centered, no text"
        ),
        "down_prompt": (
            "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character facing directly forward (front view), "
            "cheerful young florist girl wearing straw sun hat with pink ribbon, twin honey-brown braids, large clear eyes, "
            "butter-yellow gardening apron over cream blouse and soft green skirt, brown gardening boots, "
            "clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
        ),
        "up_prompt": (
            "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character facing directly away (back view), "
            "showing back of woven straw sun hat with pink ribbon tails, twin honey-brown braids, cream sleeves and yellow apron ties "
            "over soft green skirt, brown boots, "
            "clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
        ),
        "right_prompt": (
            "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character facing right (side profile view), "
            "cheerful young florist girl with straw sun hat, honey-brown braid, one clear eye, butter-yellow apron over cream blouse, "
            "brown boots, clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
        ),
        "palette": {
            "bg": (248, 238, 210, 255),
            "skin": (250, 216, 190, 255),
            "skin_shade": (230, 190, 162, 255),
            "hair": (168, 112, 68, 255),
            "hair_shade": (136, 86, 50, 255),
            "hat": (232, 198, 128, 255),
            "hat_trim": (234, 132, 148, 255),
            "top": (244, 208, 104, 255),
            "sleeve": (250, 244, 228, 255),
            "accent": (126, 178, 116, 255),
            "pants": (118, 166, 110, 255),
            "boots": (112, 74, 48, 255),
            "has_beard": False,
            "hat_style": "straw",
            "braids": True,
        },
    },
    "grandma": {
        "title": "茶点奶奶·梅婶",
        "portrait_prompt": (
            "Fields of Mistria and Stardew Valley style anime pixel art character portrait bust, "
            "warm gentle elderly countryside baker grandma, silver-gray hair in a neat cozy bun, round gold-rim spectacles, "
            "kind smiling eyes and rosy cheeks, warm jujube-burgundy knitted shawl over soft cream baker apron, "
            "clean bold dark-brown lineart, flat cel-shaded pastel colors on solid soft peach-rose background, centered, no text"
        ),
        "down_prompt": (
            "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character facing directly forward (front view), "
            "sweet elderly grandma with neat silver hair bun, round glasses, warm smile, "
            "warm jujube-red knitted shawl and white baking apron over plum-brown dress, brown shoes, "
            "clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
        ),
        "up_prompt": (
            "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character facing directly away (back view), "
            "showing neat silver hair bun, warm jujube-red knitted shawl draped over shoulders, white apron bow over plum skirt, "
            "brown shoes, clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
        ),
        "right_prompt": (
            "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character facing right (side profile view), "
            "sweet elderly grandma with silver hair bun, round glasses, one kind eye, jujube-red shawl and white baking apron, "
            "brown shoes, clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
        ),
        "palette": {
            "bg": (246, 226, 220, 255),
            "skin": (246, 210, 186, 255),
            "skin_shade": (224, 184, 158, 255),
            "hair": (218, 220, 228, 255),
            "hair_shade": (180, 184, 196, 255),
            "hat": (218, 220, 228, 255),
            "hat_trim": (168, 68, 76, 255),
            "top": (248, 244, 236, 255),
            "sleeve": (168, 68, 76, 255),
            "accent": (168, 68, 76, 255),
            "pants": (118, 76, 82, 255),
            "boots": (92, 58, 46, 255),
            "has_beard": False,
            "hat_style": "bun",
        },
    },
}


def call_image_api(key: str, prompt: str, size: str = "1024x1024", transparent: bool = True) -> Image.Image:
    CACHE_DIR.mkdir(parents=True, exist_ok=True)
    cache_file = CACHE_DIR / f"{key}.png"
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
            with urllib.request.urlopen(req, timeout=90) as resp:
                data = json.loads(resp.read().decode("utf-8"))
            raw = base64.b64decode(data["data"][0]["b64_json"])
            img = Image.open(io.BytesIO(raw)).convert("RGBA")
            img.save(cache_file, "PNG")
            return img
        except Exception as e:
            last_err = e
            if attempt == 0:
                time.sleep(2.0)
    raise RuntimeError(f"API failed after 2 attempts for {key}: {last_err}")


def add_pixel_outline(canvas: Image.Image) -> Image.Image:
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


def add_wood_frame(port: Image.Image) -> Image.Image:
    ppx = port.load()
    w, h = port.size
    for i in range(w):
        for b in range(3):
            col = OUTLINE_DARK if b == 0 else FRAME_WOOD
            ppx[i, b] = col
            ppx[i, h - 1 - b] = col
    for j in range(h):
        for b in range(3):
            col = OUTLINE_DARK if b == 0 else FRAME_WOOD
            ppx[b, j] = col
            ppx[w - 1 - b, j] = col
    return port


def crisp_quantize_rgba(
    img: Image.Image,
    target_size: tuple[int, int],
    colors: int = 20,
    pad: int = 2,
    add_outline: bool = True,
    anchor_bottom: bool = True,
) -> Image.Image:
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
        add_pixel_outline(canvas)
    return canvas


def crisp_quantize_opaque(img: Image.Image, target_size: tuple[int, int], colors: int = 32) -> Image.Image:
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


def _draw_procedural_pose(npc_id: str, direction: str) -> Image.Image:
    pal = NPC_SPECS[npc_id]["palette"]
    img = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    # Legs & boots (y: 50..60)
    if direction in ("down", "up"):
        d.rectangle([17, 49, 22, 56], fill=pal["pants"])
        d.rectangle([25, 49, 30, 56], fill=pal["pants"])
        d.rectangle([16, 57, 22, 60], fill=pal["boots"])
        d.rectangle([25, 57, 31, 60], fill=pal["boots"])
    else:
        d.rectangle([20, 49, 27, 56], fill=pal["pants"])
        d.rectangle([20, 57, 29, 60], fill=pal["boots"])

    # Torso & sleeves (y: 34..50)
    if direction in ("down", "up"):
        d.rectangle([13, 35, 16, 46], fill=pal["sleeve"])
        d.rectangle([31, 35, 34, 46], fill=pal["sleeve"])
        d.rectangle([16, 34, 31, 50], fill=pal["top"])
        if npc_id == "grandma":
            d.rectangle([14, 34, 33, 41], fill=pal["accent"])
            if direction == "down":
                d.rectangle([18, 40, 29, 50], fill=pal["top"])
        elif npc_id == "painter":
            d.line([17, 35, 29, 48], fill=pal["accent"], width=2)
        elif npc_id == "station_master" and direction == "down":
            d.rectangle([22, 35, 25, 48], fill=pal["sleeve"])
            d.point([(21, 41), (26, 41), (21, 45)], fill=pal["accent"])
        elif npc_id == "florist" and direction == "down":
            d.rectangle([16, 45, 31, 50], fill=pal["accent"])
    else:
        d.rectangle([18, 34, 29, 50], fill=pal["top"])
        d.rectangle([21, 36, 26, 46], fill=pal["sleeve"])

    # Head (y: 14..33)
    d.ellipse([13, 14, 34, 33], fill=pal["skin"])
    if direction == "up":
        d.ellipse([13, 13, 34, 32], fill=pal["hair"])
    elif direction == "down":
        d.pieslice([13, 12, 34, 26], 180, 360, fill=pal["hair"])
        d.rectangle([20, 23, 21, 26], fill=OUTLINE_DARK)
        d.rectangle([26, 23, 27, 26], fill=OUTLINE_DARK)
        d.point([(18, 27), (29, 27)], fill=(238, 156, 148, 255))
        if pal.get("has_beard"):
            d.rectangle([17, 28, 30, 33], fill=pal["hair"])
        if pal.get("braids"):
            d.rectangle([12, 24, 15, 35], fill=pal["hair"])
            d.rectangle([32, 24, 35, 35], fill=pal["hair"])
    else:
        d.pieslice([13, 12, 32, 31], 110, 340, fill=pal["hair"])
        d.rectangle([28, 23, 29, 26], fill=OUTLINE_DARK)
        if pal.get("has_beard"):
            d.rectangle([26, 28, 33, 33], fill=pal["hair"])

    # Headwear
    hat_style = pal.get("hat_style", "cap")
    if hat_style == "cap":
        d.rectangle([13, 10, 34, 16], fill=pal["hat"])
        d.rectangle([15, 16, 35 if direction == "right" else 32, 18], fill=OUTLINE_DARK)
        d.rectangle([22, 12, 25, 14], fill=pal["hat_trim"])
    elif hat_style == "beret":
        d.ellipse([12, 9, 33, 18], fill=pal["hat"])
    elif hat_style == "straw":
        d.ellipse([8, 12, 39, 19], fill=pal["hat"])
        d.ellipse([14, 8, 33, 16], fill=pal["hat"])
        d.rectangle([15, 14, 32, 15], fill=pal["hat_trim"])
    elif hat_style == "bun":
        d.ellipse([18, 7, 29, 15], fill=pal["hair"])
        d.rectangle([19, 14, 28, 15], fill=pal["hat_trim"])

    return add_pixel_outline(img)


def build_procedural_npc_sheet(npc_id: str) -> Image.Image:
    c_down = _draw_procedural_pose(npc_id, "down")
    c_up = _draw_procedural_pose(npc_id, "up")
    c_right = _draw_procedural_pose(npc_id, "right")
    c_left = c_right.transpose(Image.Transpose.FLIP_LEFT_RIGHT)

    sheet = Image.new("RGBA", (CW * 4, CH * 4), (0, 0, 0, 0))
    for r_idx, pose in enumerate((c_down, c_up, c_left, c_right)):
        for c_idx in range(4):
            frame = make_walk_frame(pose, c_idx)
            sheet.paste(frame, (c_idx * CW, r_idx * CH))
    return sheet


def build_procedural_npc_portrait(npc_id: str) -> Image.Image:
    pal = NPC_SPECS[npc_id]["palette"]
    port = Image.new("RGBA", (128, 128), pal["bg"])
    bust = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
    d = ImageDraw.Draw(bust)

    # Shoulders & outfit
    d.rounded_rectangle([24, 82, 104, 126], radius=16, fill=pal["top"])
    d.rectangle([48, 82, 80, 126], fill=pal["sleeve"])
    if npc_id == "grandma":
        d.rounded_rectangle([22, 82, 106, 106], radius=12, fill=pal["accent"])
    elif npc_id == "painter":
        d.line([38, 84, 82, 124], fill=pal["accent"], width=6)

    # Neck & face
    d.rectangle([54, 70, 74, 88], fill=pal["skin_shade"])
    d.ellipse([36, 28, 92, 82], fill=pal["skin"])
    d.pieslice([34, 24, 94, 58], 180, 360, fill=pal["hair"])

    # Eyes, blush, smile
    d.rectangle([49, 52, 54, 59], fill=OUTLINE_DARK)
    d.rectangle([74, 52, 79, 59], fill=OUTLINE_DARK)
    d.point([(50, 53), (75, 53)], fill=(255, 255, 255, 255))
    d.ellipse([42, 60, 49, 65], fill=(240, 162, 152, 255))
    d.ellipse([79, 60, 86, 65], fill=(240, 162, 152, 255))
    d.arc([56, 60, 72, 70], 15, 165, fill=OUTLINE_DARK, width=2)

    if pal.get("has_beard"):
        d.rounded_rectangle([44, 64, 84, 84], radius=8, fill=pal["hair"])
        d.arc([56, 64, 72, 72], 15, 165, fill=OUTLINE_DARK, width=2)
    if pal.get("braids"):
        d.rounded_rectangle([30, 54, 40, 96], radius=4, fill=pal["hair"])
        d.rounded_rectangle([88, 54, 98, 96], radius=4, fill=pal["hair"])

    hat_style = pal.get("hat_style", "cap")
    if hat_style == "cap":
        d.rounded_rectangle([34, 16, 94, 34], radius=6, fill=pal["hat"])
        d.rectangle([38, 32, 90, 36], fill=OUTLINE_DARK)
        d.rectangle([58, 21, 70, 28], fill=pal["hat_trim"])
    elif hat_style == "beret":
        d.ellipse([30, 14, 92, 38], fill=pal["hat"])
    elif hat_style == "straw":
        d.ellipse([16, 22, 112, 42], fill=pal["hat"])
        d.ellipse([36, 12, 92, 34], fill=pal["hat"])
        d.rectangle([38, 29, 90, 33], fill=pal["hat_trim"])
    elif hat_style == "bun":
        d.ellipse([48, 10, 80, 30], fill=pal["hair"])
        d.rectangle([50, 27, 78, 30], fill=pal["hat_trim"])

    add_pixel_outline(bust)
    port.alpha_composite(bust)
    return add_wood_frame(port)


def generate_single_npc(npc_id: str, spec: dict) -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    sheet_path = OUT_DIR / f"{npc_id}_sheet.png"
    portrait_path = OUT_DIR / f"{npc_id}_portrait.png"

    # 1. Portrait (128x128)
    try:
        raw_port = call_image_api(f"{npc_id}_portrait", spec["portrait_prompt"], "1024x1024", transparent=False)
        port = crisp_quantize_opaque(raw_port, (128, 128), colors=32)
        add_wood_frame(port)
        mode_port = "API"
    except Exception as err:
        print(f"[Fallback] {npc_id}_portrait using procedural generator ({err})", flush=True)
        port = build_procedural_npc_portrait(npc_id)
        mode_port = "Procedural"
    port.save(portrait_path, "PNG")

    # 2. Sprite sheet (192x256)
    try:
        raw_down = call_image_api(f"{npc_id}_down", spec["down_prompt"], "1024x1024", transparent=True)
        raw_up = call_image_api(f"{npc_id}_up", spec["up_prompt"], "1024x1024", transparent=True)
        raw_right = call_image_api(f"{npc_id}_right", spec["right_prompt"], "1024x1024", transparent=True)

        c_down = crisp_quantize_rgba(raw_down, (CW, CH), colors=20, pad=2, add_outline=True, anchor_bottom=True)
        c_up = crisp_quantize_rgba(raw_up, (CW, CH), colors=20, pad=2, add_outline=True, anchor_bottom=True)
        c_right = crisp_quantize_rgba(raw_right, (CW, CH), colors=20, pad=2, add_outline=True, anchor_bottom=True)
        c_left = c_right.transpose(Image.Transpose.FLIP_LEFT_RIGHT)

        sheet = Image.new("RGBA", (CW * 4, CH * 4), (0, 0, 0, 0))
        for r_idx, pose in enumerate((c_down, c_up, c_left, c_right)):
            for c_idx in range(4):
                frame = make_walk_frame(pose, c_idx)
                sheet.paste(frame, (c_idx * CW, r_idx * CH))
        mode_sheet = "API"
    except Exception as err:
        print(f"[Fallback] {npc_id}_sheet using procedural generator ({err})", flush=True)
        sheet = build_procedural_npc_sheet(npc_id)
        mode_sheet = "Procedural"
    sheet.save(sheet_path, "PNG")
    print(f"Saved {npc_id}: sheet={sheet.size} ({mode_sheet}), portrait={port.size} ({mode_port})", flush=True)


def main() -> None:
    with ThreadPoolExecutor(max_workers=4) as pool:
        futs = {
            pool.submit(generate_single_npc, npc_id, spec): npc_id
            for npc_id, spec in NPC_SPECS.items()
        }
        for fut in as_completed(futs):
            fut.result()
    print("All 8 villager NPC textures generated successfully!", flush=True)


if __name__ == "__main__":
    main()
