#!/usr/bin/env python3
"""Regenerate the 5 placed machines and 4 artisan products with the
gpt-image-2.6 + crisp_quantize_rgba warm-outline pixel pipeline.
"""

from __future__ import annotations

import sys
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))
from generate_tall_trees_and_fx import call_image_api, crisp_quantize_rgba  # noqa: E402

COMMON = (
    "single object, centered, isolated on pure transparent background, no ground, "
    "no cast shadow, no text, no border, cozy Fields of Mistria and Stardew Valley "
    "pixel art style, thick clean dark-brown outline, flat cel-shaded warm pastel colors"
)

SPECS = {
    "machine_furnace_v2": {
        "prompt": (
            "Top-down 3/4 RPG pixel-art sprite of a sturdy square stone furnace, "
            "flat grey stone block body, arched dark fire mouth glowing warm orange, "
            "short square iron chimney on top, tiny iron handle, " + COMMON
        ),
        "target": (32, 32), "colors": 30, "pad": 2, "anchor_bottom": True,
        "out": "assets/sprites/props/machines/furnace.png",
    },
    "machine_keg": {
        "prompt": (
            "Top-down 3/4 RPG pixel-art sprite of a cozy wooden brewing keg barrel, "
            "rounded oak staves, two dark iron hoops, small wooden bung and tap on top, "
            + COMMON
        ),
        "target": (16, 16), "colors": 24, "pad": 1, "anchor_bottom": True,
        "out": "assets/sprites/props/machines/keg.png",
    },
    "machine_preserves_jar": {
        "prompt": (
            "Top-down 3/4 RPG pixel-art sprite of a glass preserving jar filled with pink fruit jam, "
            "cream cloth lid tied with twine, tiny strawberry label, " + COMMON
        ),
        "target": (16, 16), "colors": 24, "pad": 1, "anchor_bottom": True,
        "out": "assets/sprites/props/machines/preserves_jar.png",
    },
    "machine_scarecrow_v4": {
        "prompt": (
            "RPG pixel-art item sprite of a cute classic straw scarecrow standing on a wooden cross, "
            "cream burlap sack head with black stitched X eyes and a stitched smile, wide conical straw hat with a red band, "
            "patched blue shirt and brown trousers hanging from the crossbar, yellow straw tufts at sleeves and hem, "
            "front view, full body, warm friendly face, strong readable silhouette, "
            "no golden armor, no metal body, no robot, " + COMMON
        ),
        "target": (32, 40), "colors": 32, "pad": 2, "anchor_bottom": True,
        "out": "assets/sprites/props/machines/scarecrow.png",
    },
    "product_iron_bar": {
        "prompt": (
            "Top-down RPG pixel-art item sprite of a single shiny grey iron metal ingot bar, "
            "beveled trapezoid shape with soft highlight, " + COMMON
        ),
        "target": (16, 16), "colors": 20, "pad": 1, "anchor_bottom": False,
        "out": "assets/sprites/items/iron_bar.png",
    },
    "product_gold_bar": {
        "prompt": (
            "Top-down RPG pixel-art item sprite of a single shiny golden ingot bar, "
            "beveled trapezoid shape with warm highlight, " + COMMON
        ),
        "target": (16, 16), "colors": 20, "pad": 1, "anchor_bottom": False,
        "out": "assets/sprites/items/gold_bar.png",
    },
    "product_wine": {
        "prompt": (
            "Top-down RPG pixel-art item sprite of a single rustic wine bottle, "
            "dark green glass, cork stopper, cream label with tiny red grape, " + COMMON
        ),
        "target": (16, 16), "colors": 20, "pad": 1, "anchor_bottom": False,
        "out": "assets/sprites/items/wine.png",
    },
    "product_jelly": {
        "prompt": (
            "Top-down RPG pixel-art item sprite of a small glass jar of strawberry jam, "
            "bright pink-red jelly, cream cloth lid, tiny wooden spoon, " + COMMON
        ),
        "target": (16, 16), "colors": 22, "pad": 1, "anchor_bottom": False,
        "out": "assets/sprites/items/jelly.png",
    },
}


def build_sprinkler() -> None:
    """Hand-tuned 32x24 brass T-bar sprinkler; AI kept reading it as a spider."""
    w, h = 32, 24
    canvas = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(canvas)
    O = (70, 48, 34, 255)
    ST = (148, 154, 164, 255)
    SH = (208, 214, 222, 255)
    SD = (96, 102, 112, 255)
    BR = (206, 156, 66, 255)
    BH = (250, 214, 128, 255)
    BD = (132, 88, 40, 255)
    WA = (96, 184, 240, 255)
    WH = (220, 246, 255, 255)
    d.rounded_rectangle([7, 19, 25, 23], radius=2, fill=ST, outline=O)
    d.rectangle([9, 19, 23, 20], fill=SH)
    d.rectangle([8, 22, 24, 23], fill=SD)
    d.rectangle([14, 10, 18, 19], fill=BR, outline=O)
    d.rectangle([15, 11, 16, 18], fill=BH)
    d.rectangle([17, 12, 17, 18], fill=BD)
    d.rectangle([12, 8, 20, 11], fill=BR, outline=O)
    d.rectangle([13, 8, 19, 9], fill=BH)
    d.rectangle([13, 10, 19, 10], fill=BD)
    d.rectangle([4, 11, 28, 14], fill=BR, outline=O)
    d.rectangle([5, 11, 27, 11], fill=BH)
    d.rectangle([5, 13, 27, 13], fill=BD)
    for x0 in (2, 26):
        d.rectangle([x0, 9, x0 + 4, 15], fill=BR, outline=O)
        d.rectangle([x0 + 1, 9, x0 + 3, 10], fill=BH)
        d.rectangle([x0 + 1, 13, x0 + 3, 14], fill=BD)
        d.rectangle([x0 + 2, 9, x0 + 2, 9], fill=O)
    for x0 in (10, 20):
        d.rectangle([x0, 8, x0 + 2, 10], fill=BR, outline=O)
        d.rectangle([x0 + 1, 7, x0 + 1, 8], fill=BH)
    d.rectangle([15, 15, 17, 16], fill=(206, 76, 60, 255))
    d.point((16, 15), fill=(252, 168, 138, 255))
    for x, y in [(1, 8), (0, 7), (0, 6), (1, 5), (2, 4), (3, 3), (4, 2),
                 (30, 8), (31, 7), (31, 6), (30, 5), (29, 4), (28, 3), (27, 2),
                 (13, 6), (13, 5), (13, 4), (13, 3), (16, 2), (15, 1)]:
        d.point((x, y), fill=WA)
    for x, y in [(1, 6), (30, 6), (13, 3), (15, 1)]:
        d.point((x, y), fill=WH)
    out = ROOT / "assets/sprites/props/machines/sprinkler.png"
    out.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(out, "PNG")
    print(f"Saved {out.relative_to(ROOT)} -> {canvas.size} (hand-tuned)", flush=True)


def main() -> None:
    raw = {}
    with ThreadPoolExecutor(max_workers=6) as pool:
        futs = {pool.submit(call_image_api, key, spec["prompt"], "1024x1024", True): key for key, spec in SPECS.items()}
        for fut in as_completed(futs):
            key = futs[fut]
            try:
                raw[key] = fut.result()
                print(f"[API OK] {key}", flush=True)
            except Exception as err:
                raw[key] = None
                print(f"[API FAIL] {key}: {err}", flush=True)

    for key, spec in SPECS.items():
        out_path = ROOT / spec["out"]
        out_path.parent.mkdir(parents=True, exist_ok=True)
        img = raw.get(key)
        if img is None:
            print(f"[SKIP] {key} (keeping existing asset)", flush=True)
            continue
        final = crisp_quantize_rgba(
            img,
            spec["target"],
            colors=spec["colors"],
            pad=spec["pad"],
            add_outline=True,
            anchor_bottom=spec["anchor_bottom"],
        )
        final.save(out_path, "PNG")
        print(f"Saved {out_path.relative_to(ROOT)} -> {final.size}", flush=True)
    build_sprinkler()


if __name__ == "__main__":
    main()
