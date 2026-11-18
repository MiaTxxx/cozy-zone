"""Redraw the horizontal / vertical fence tiles so they tile seamlessly.

The original (4,3)/(5,3) art stopped at the tile edges, so a run of fence tiles
rendered as isolated posts with gaps. This redraws exactly those two 32px tiles
with a full-width rail + centred post, leaving the rest of the atlas untouched.

Run: python tools/upgrade_fences.py
"""
from pathlib import Path

from PIL import Image

TILESET = Path("assets/tilesets/pastoral_tileset.png")
TILE = 32
OUTLINE = (62, 43, 38, 255)
WOOD = (146, 97, 58, 255)
WOOD_DARK = (104, 66, 40, 255)
WOOD_LIGHT = (184, 132, 84, 255)
SHADOW = (58, 48, 40, 110)


def _post(px, x0: int, x1: int, y0: int, y1: int) -> None:
    for y in range(y0, y1):
        for x in range(x0, x1):
            if x in (x0, x1 - 1) or y in (y0, y1 - 1):
                px[x, y] = OUTLINE
            elif y == y0 + 1:
                px[x, y] = WOOD_LIGHT
            elif x == x1 - 2:
                px[x, y] = WOOD_DARK
            else:
                px[x, y] = WOOD


def _rail_h(px, y0: int) -> None:
    for y in range(y0, y0 + 4):
        for x in range(TILE):
            if y in (y0, y0 + 3):
                px[x, y] = OUTLINE
            elif y == y0 + 1:
                px[x, y] = WOOD_LIGHT
            else:
                px[x, y] = WOOD


def _rail_v(px, x0: int) -> None:
    for x in range(x0, x0 + 4):
        for y in range(TILE):
            if x in (x0, x0 + 3):
                px[x, y] = OUTLINE
            elif x == x0 + 1:
                px[x, y] = WOOD_LIGHT
            else:
                px[x, y] = WOOD


def horizontal_tile() -> Image.Image:
    img = Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0))
    px = img.load()
    for y in range(28, 31):  # ground contact shadow
        for x in range(TILE):
            px[x, y] = SHADOW
    _rail_h(px, 9)
    _rail_h(px, 19)
    _post(px, 12, 20, 5, 31)
    return img


def vertical_tile() -> Image.Image:
    img = Image.new("RGBA", (TILE, TILE), (0, 0, 0, 0))
    px = img.load()
    _rail_v(px, 9)
    _rail_v(px, 19)
    _post(px, 12, 20, 12, 20)  # centre boss where the rails cross
    return img


def main() -> None:
    atlas = Image.open(TILESET).convert("RGBA")
    atlas.paste(horizontal_tile(), (4 * TILE, 3 * TILE))
    atlas.paste(vertical_tile(), (5 * TILE, 3 * TILE))
    atlas.save(TILESET)
    print("redrew fence tiles (4,3) and (5,3) in", TILESET)


if __name__ == "__main__":
    main()
