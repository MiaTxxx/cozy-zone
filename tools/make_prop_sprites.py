"""Generate the two missing 16px facility props (mailbox + quest board).

Run: python tools/make_prop_sprites.py
Deterministic; safe to re-run.
"""
from pathlib import Path

from PIL import Image

OUT = Path("assets/sprites/props")
OUTLINE = (62, 43, 38, 255)
WOOD = (146, 96, 58, 255)
WOOD_DARK = (110, 70, 42, 255)
WOOD_LIGHT = (176, 124, 78, 255)
RED = (196, 62, 58, 255)
RED_DARK = (150, 44, 44, 255)
PAPER = (244, 232, 205, 255)
METAL = (120, 126, 128, 255)


def mailbox() -> Image.Image:
    img = Image.new("RGBA", (16, 20), (0, 0, 0, 0))
    px = img.load()
    # Post
    for y in range(8, 20):
        px[7, y] = OUTLINE
        px[8, y] = WOOD
        px[9, y] = WOOD_DARK
    # Box body
    for y in range(3, 10):
        for x in range(3, 13):
            edge = x in (3, 12) or y in (3, 9)
            px[x, y] = OUTLINE if edge else RED
    # Rounded top
    for x in range(4, 12):
        px[x, 2] = OUTLINE
    for x in range(5, 11):
        px[x, 1] = OUTLINE if x in (5, 10) else RED_DARK
    # Door seam + handle
    for y in range(4, 9):
        px[3, y] = OUTLINE
    px[11, 6] = METAL
    px[12, 5] = RED_DARK
    px[12, 6] = RED_DARK
    return img


def quest_board() -> Image.Image:
    img = Image.new("RGBA", (20, 20), (0, 0, 0, 0))
    px = img.load()
    # Legs
    for y in range(12, 20):
        for x in (3, 4, 15, 16):
            px[x, y] = OUTLINE
        px[4, y] = WOOD_DARK
        px[15, y] = WOOD_DARK
    # Board frame
    for y in range(2, 13):
        for x in range(1, 19):
            edge = x in (1, 18) or y in (2, 12)
            px[x, y] = OUTLINE if edge else WOOD
    # Plank seams
    for y in (5, 8, 11):
        for x in range(2, 17):
            px[x, y] = WOOD_DARK
    # Pinned notes
    for (nx, ny) in ((4, 4), (9, 3), (12, 7)):
        for y in range(ny, ny + 3):
            for x in range(nx, nx + 3):
                px[x, y] = PAPER
        px[nx + 1, ny] = RED_DARK
    # Roof lip
    for x in range(0, 20):
        px[x, 1] = OUTLINE
    for x in range(1, 19):
        px[x, 0] = WOOD_LIGHT
    return img


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    mailbox().save(OUT / "mailbox.png")
    quest_board().save(OUT / "quest_board.png")
    print("wrote", OUT / "mailbox.png", OUT / "quest_board.png")


if __name__ == "__main__":
    main()
