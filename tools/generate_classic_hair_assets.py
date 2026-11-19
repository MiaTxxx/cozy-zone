#!/usr/bin/env python3
"""Generate 10 Classic ("绘本大头风") Hairstyle Variants (5 boy + 5 girl, keeping original boy/girl as curlyhair):
- 30 directional base sprites (down, up, right; left mirrored from right) + 10 portraits = 40 AI images
- Reuses hub.linux.do / gpt-image-2.6 pipeline from tools/rebuild_cozy_art.py
- Downscales with BOX area-averaging + 20/32-color MEDIANCUT quantization + warm 1px outline
- Synthesizes full 384x512 (8-frame Stardew walk + 4-frame breathing idle) sheets using generate_stardew_ui_and_walk.py
"""

from __future__ import annotations

import base64
import io
import json
import sys
import time
import urllib.request
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))

from rebuild_cozy_art import (  # noqa: E402
    API_KEY,
    API_URL,
    MODEL,
    OUTLINE_DARK,
    crisp_quantize_opaque,
    crisp_quantize_rgba,
)
from generate_stardew_ui_and_walk import (  # noqa: E402
    _make_front_back_walk_frame,
    _make_idle_frame,
    _make_side_walk_frame,
    _sample_character_palette,
    _strip_outer_outline,
)

CHAR_DIR = ROOT / "assets" / "sprites" / "characters"
CACHE_DIR = ROOT / "tools" / "_raw_cache" / "classic_hair"
CW, CH = 48, 64

HAIR_SPECS: dict[str, dict[str, dict[str, str]]] = {
    "boy": {
        "bowlhair": {
            "sprite_hair": "smooth rounded mushroom bowl-cut warm brown hair with neat straight blunt bangs across forehead",
            "back_hair": "smooth rounded mushroom bowl-cut warm brown hair covering the back of the head evenly",
            "portrait_hair": "smooth rounded mushroom bowl-cut warm dark-brown hair with neat straight blunt bangs",
        },
        "shorthair": {
            "sprite_hair": "very short neat cropped dark-brown hair with tidy side-parted bangs, ears clearly visible, compact trim silhouette",
            "back_hair": "very short neat cropped dark-brown hair with clean tapered nape and ears visible",
            "portrait_hair": "very short neat cropped warm dark-brown hair with tidy side-parted bangs",
        },
        "mophair": {
            "sprite_hair": "extra-fluffy thick shaggy mop-top warm brown hair with soft heavy bangs over eyebrows, big cozy cloud-like hair volume",
            "back_hair": "extra-fluffy thick shaggy mop-top warm brown hair with wide cozy voluminous silhouette",
            "portrait_hair": "extra-fluffy thick shaggy mop-top warm dark-brown hair with soft bangs over eyebrows",
        },
        "spikeyhair": {
            "sprite_hair": "energetic spiky dark-brown hair with sharp pointed upward tufts sticking out around crown and spiky bangs",
            "back_hair": "energetic spiky dark-brown hair with sharp pointed tufts radiating around the crown",
            "portrait_hair": "energetic spiky warm dark-brown hair with sharp pointed tufts and choppy bangs",
        },
        "longhair": {
            "sprite_hair": "long flowing silky warm dark-brown hair reaching past shoulders down the back, parted softly framing face",
            "back_hair": "long flowing silky warm dark-brown hair cascading down past shoulders over the upper back",
            "portrait_hair": "long flowing silky warm dark-brown hair draping softly past shoulders framing face",
        },
    },
    "girl": {
        "bowlhair": {
            "sprite_hair": "smooth rounded mushroom bob bowl-cut chestnut-brown hair with neat straight blunt bangs and a tiny pink hairclip",
            "back_hair": "smooth rounded mushroom bob bowl-cut chestnut-brown hair with even chin-length hem",
            "portrait_hair": "smooth rounded mushroom bob bowl-cut chestnut-brown hair with neat blunt bangs and tiny pink hairclip",
        },
        "shorthair": {
            "sprite_hair": "short neat pixie-cut chestnut-brown hair with airy side-swept bangs and a tiny pink hairclip, ears peeking out",
            "back_hair": "short neat pixie-cut chestnut-brown hair with clean cropped nape",
            "portrait_hair": "short neat pixie-cut chestnut-brown hair with airy side-swept bangs and tiny pink hairclip",
        },
        "mophair": {
            "sprite_hair": "extra-fluffy thick shaggy mop-top chestnut-brown hair with soft wispy bangs over eyebrows and big cozy fluffy hair volume",
            "back_hair": "extra-fluffy thick shaggy mop-top chestnut-brown hair with big soft fluffy cloud silhouette",
            "portrait_hair": "extra-fluffy thick shaggy mop-top chestnut-brown hair with soft bangs and big cozy hair volume",
        },
        "spikeyhair": {
            "sprite_hair": "lively spiky short chestnut-brown hair with playful pointed tufts sticking out around the crown and choppy bangs",
            "back_hair": "lively spiky short chestnut-brown hair with playful pointed tufts around the crown",
            "portrait_hair": "lively spiky short chestnut-brown hair with playful pointed tufts and energetic choppy bangs",
        },
        "longhair": {
            "sprite_hair": "very long flowing silky chestnut-brown hair cascading down to waist with soft side bangs and a cute pink ribbon",
            "back_hair": "very long flowing silky chestnut-brown hair cascading down to the waist with a cute pink ribbon bow",
            "portrait_hair": "very long flowing silky chestnut-brown hair cascading past shoulders with soft bangs and cute pink ribbon",
        },
    },
}


def call_cached_api(key: str, prompt: str, transparent: bool = True) -> Image.Image:
    CACHE_DIR.mkdir(parents=True, exist_ok=True)
    cache_file = CACHE_DIR / f"{key}.png"
    if cache_file.exists():
        return Image.open(cache_file).convert("RGBA")

    payload: dict = {
        "model": MODEL,
        "prompt": prompt,
        "n": 1,
        "size": "1024x1024",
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
            with urllib.request.urlopen(req, timeout=150) as resp:
                data = json.loads(resp.read().decode("utf-8"))
            raw = base64.b64decode(data["data"][0]["b64_json"])
            img = Image.open(io.BytesIO(raw)).convert("RGBA")
            img.save(cache_file, "PNG")
            return img
        except Exception as e:
            last_err = e
            print(f"[retry {attempt + 1}/4] {key}: {e}", flush=True)
            time.sleep(2.5 * (attempt + 1))
    raise RuntimeError(f"Failed to generate {key}: {last_err}")


def build_jobs() -> dict[str, dict]:
    jobs: dict[str, dict] = {}
    for gender, hairs in HAIR_SPECS.items():
        for hair_id, desc in hairs.items():
            prefix = f"classic_{gender}_{hair_id}"
            if gender == "boy":
                jobs[f"{prefix}_portrait"] = {
                    "transparent": False,
                    "prompt": (
                        "Fields of Mistria and Stardew Valley style anime pixel art character portrait bust, "
                        f"handsome gentle young country boy, {desc['portrait_hair']}, expressive warm brown eyes, "
                        "soft smile, sky-blue collared shirt under olive-green overalls, clean bold dark-brown lineart, "
                        "flat cel-shaded pastel colors on solid warm cream-sage background, centered, no text"
                    ),
                }
                jobs[f"{prefix}_down"] = {
                    "transparent": True,
                    "prompt": (
                        "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character facing directly forward (front view), "
                        f"young boy with {desc['sprite_hair']}, large clear dark eyes, sky-blue shirt, olive overalls, brown boots, "
                        "clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
                    ),
                }
                jobs[f"{prefix}_up"] = {
                    "transparent": True,
                    "prompt": (
                        "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character facing directly away (back view), "
                        f"showing back of {desc['back_hair']}, sky-blue sleeves, back of olive overalls, brown boots, "
                        "clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
                    ),
                }
                jobs[f"{prefix}_right"] = {
                    "transparent": True,
                    "prompt": (
                        "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character walking/facing right (side profile view), "
                        f"young boy with {desc['sprite_hair']}, one clear eye, sky-blue sleeve, olive overalls, brown boots, "
                        "clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
                    ),
                }
            else:
                jobs[f"{prefix}_portrait"] = {
                    "transparent": False,
                    "prompt": (
                        "Fields of Mistria and Stardew Valley style anime pixel art character portrait bust, "
                        f"sweet cheerful young country girl, {desc['portrait_hair']}, sparkling warm brown eyes, "
                        "gentle smile, coral-rose dress with cream pinafore apron, clean bold dark-brown lineart, "
                        "flat cel-shaded pastel colors on solid soft peach-cream background, centered, no text"
                    ),
                }
                jobs[f"{prefix}_down"] = {
                    "transparent": True,
                    "prompt": (
                        "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character facing directly forward (front view), "
                        f"young girl with {desc['sprite_hair']}, large clear dark eyes, coral-pink dress with white apron, brown boots, "
                        "clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
                    ),
                }
                jobs[f"{prefix}_up"] = {
                    "transparent": True,
                    "prompt": (
                        "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character facing directly away (back view), "
                        f"showing back of {desc['back_hair']}, coral-pink dress and white apron ties, brown boots, "
                        "clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
                    ),
                }
                jobs[f"{prefix}_right"] = {
                    "transparent": True,
                    "prompt": (
                        "2-head-tall cute chibi RPG overworld sprite, simple big-headed pixel character facing right (side profile view), "
                        f"young girl with {desc['sprite_hair']}, one clear eye, coral-pink dress with white apron, brown boots, "
                        "clean bold dark-brown outline, flat simple colors, isolated on transparent background, full body, no text"
                    ),
                }
    return jobs


def save_portrait(raw: Image.Image, out_path: Path) -> None:
    port = crisp_quantize_opaque(raw, (128, 128), colors=32)
    ppx = port.load()
    for i in range(128):
        for b in range(3):
            col = OUTLINE_DARK if b == 0 else (162, 108, 68, 255)
            ppx[i, b] = col
            ppx[i, 127 - b] = col
            ppx[b, i] = col
            ppx[127 - b, i] = col
    port.save(out_path, "PNG")


def synthesize_full_sheet(
    c_down: Image.Image,
    c_up: Image.Image,
    c_left: Image.Image,
    c_right: Image.Image,
    gender: str,
) -> Image.Image:
    skirt = (gender == "girl")
    leg_y = 53 if skirt else 50
    neck_y = 37 if skirt else 36

    full_sheet = Image.new("RGBA", (CW * 8, CH * 8), (0, 0, 0, 0))
    directions = [("down", c_down), ("up", c_up), ("left", c_left), ("right", c_right)]

    for row_idx, (dir_name, base_cell) in enumerate(directions):
        core = _strip_outer_outline(base_cell)
        pal = _sample_character_palette(core, leg_y)

        for col in range(4):
            idle_f = _make_idle_frame(base_cell, core, neck_y, leg_y, col)
            full_sheet.paste(idle_f, (col * CW, row_idx * CH))

        for col in range(8):
            if dir_name in ("left", "right"):
                wf = _make_side_walk_frame(core, dir_name, neck_y, leg_y, skirt, pal, col)
            else:
                wf = _make_front_back_walk_frame(core, neck_y, leg_y, col)
            full_sheet.paste(wf, (col * CW, (row_idx + 4) * CH))

    return full_sheet


def main() -> None:
    jobs = build_jobs()
    print(f"Starting {len(jobs)} AI image generation jobs via {MODEL}...", flush=True)
    raw_results: dict[str, Image.Image] = {}
    done = 0
    with ThreadPoolExecutor(max_workers=5) as pool:
        futs = {
            pool.submit(call_cached_api, key, spec["prompt"], spec["transparent"]): key
            for key, spec in jobs.items()
        }
        for fut in as_completed(futs):
            k = futs[fut]
            raw_results[k] = fut.result()
            done += 1
            print(f"[{done}/{len(jobs)}] Ready: {k}", flush=True)

    CHAR_DIR.mkdir(parents=True, exist_ok=True)
    for gender, hairs in HAIR_SPECS.items():
        for hair_id in hairs.keys():
            prefix = f"classic_{gender}_{hair_id}"
            save_portrait(raw_results[f"{prefix}_portrait"], CHAR_DIR / f"{prefix}_portrait.png")

            c_down = crisp_quantize_rgba(raw_results[f"{prefix}_down"], (CW, CH), colors=20, pad=2, add_outline=True, anchor_bottom=True)
            c_up = crisp_quantize_rgba(raw_results[f"{prefix}_up"], (CW, CH), colors=20, pad=2, add_outline=True, anchor_bottom=True)
            c_right = crisp_quantize_rgba(raw_results[f"{prefix}_right"], (CW, CH), colors=20, pad=2, add_outline=True, anchor_bottom=True)
            c_left = c_right.transpose(Image.Transpose.FLIP_LEFT_RIGHT)

            full_sheet = synthesize_full_sheet(c_down, c_up, c_left, c_right, gender)
            out_path = CHAR_DIR / f"{prefix}_full_sheet.png"
            full_sheet.save(out_path, "PNG")
            print(f"Saved {out_path.name} (384x512) & {prefix}_portrait.png (128x128)", flush=True)

    print("All 10 classic hairstyle sheets and 10 portraits generated!", flush=True)


if __name__ == "__main__":
    main()
