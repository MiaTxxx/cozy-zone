#!/usr/bin/env python3
"""Generate cohesive pixel-art sprites for Cozy Zone Milestone P4 (Living Valley).
Pure Python + Pillow (no numpy).
"""
import os
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ITEMS_DIR = os.path.join(ROOT, "assets", "sprites", "items")
FURN_DIR = os.path.join(ROOT, "assets", "sprites", "interior", "furniture")
PROPS_DIR = os.path.join(ROOT, "assets", "sprites", "props")

os.makedirs(ITEMS_DIR, exist_ok=True)
os.makedirs(FURN_DIR, exist_ok=True)
os.makedirs(PROPS_DIR, exist_ok=True)


def outline_px(img: Image.Image, color=(42, 28, 22, 255)) -> Image.Image:
    w, h = img.size
    src = img.load()
    out = img.copy()
    dst = out.load()
    for y in range(h):
        for x in range(w):
            if src[x, y][3] == 0:
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h and src[nx, ny][3] > 20:
                        dst[x, y] = color
                        break
    return out


def make_flower_bouquet():
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Wrapping paper cone
    d.polygon([(10, 18), (22, 18), (18, 29), (14, 29)], fill=(242, 224, 186, 255))
    d.polygon([(12, 18), (20, 18), (17, 28), (15, 28)], fill=(228, 200, 156, 255))
    # Green leaves & stems
    d.ellipse([6, 10, 14, 19], fill=(58, 134, 62, 255))
    d.ellipse([18, 10, 26, 19], fill=(58, 134, 62, 255))
    d.ellipse([12, 12, 20, 20], fill=(82, 168, 76, 255))
    # Blossoms (pink, red, gold, white)
    flowers = [
        (10, 8, (238, 86, 114, 255), (255, 166, 182, 255)),
        (21, 9, (246, 118, 146, 255), (255, 198, 210, 255)),
        (15, 6, (226, 54, 78, 255), (255, 134, 148, 255)),
        (15, 12, (252, 210, 82, 255), (255, 244, 178, 255)),
        (8, 13, (250, 246, 232, 255), (255, 224, 104, 255)),
        (22, 14, (194, 126, 236, 255), (236, 198, 255, 255)),
    ]
    for fx, fy, col, hi in flowers:
        d.ellipse([fx - 3, fy - 3, fx + 3, fy + 3], fill=col)
        d.ellipse([fx - 1, fy - 1, fx + 1, fy + 1], fill=hi)
    # Ribbon bow
    d.rectangle([12, 20, 20, 22], fill=(224, 58, 88, 255))
    d.polygon([(12, 20), (8, 18), (9, 24)], fill=(238, 86, 112, 255))
    d.polygon([(20, 20), (24, 18), (23, 24)], fill=(238, 86, 112, 255))
    d.rectangle([14, 22, 15, 26], fill=(208, 46, 76, 255))
    d.rectangle([17, 22, 18, 26], fill=(208, 46, 76, 255))
    img = outline_px(img, (48, 28, 32, 255))
    img.save(os.path.join(ITEMS_DIR, "flower_bouquet.png"))


def make_starlight_ring():
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Soft glow aura
    d.ellipse([7, 4, 25, 22], fill=(170, 226, 255, 65))
    # Gold ring band
    d.ellipse([8, 12, 24, 28], outline=(232, 184, 56, 255), width=4)
    d.ellipse([9, 13, 23, 27], outline=(255, 234, 132, 255), width=1)
    # Inner hole clear
    d.ellipse([12, 16, 20, 24], fill=(0, 0, 0, 0))
    # Prongs
    d.rectangle([12, 9, 14, 14], fill=(224, 178, 52, 255))
    d.rectangle([18, 9, 20, 14], fill=(224, 178, 52, 255))
    # Starlight gem
    d.polygon([(16, 4), (21, 9), (16, 14), (11, 9)], fill=(120, 214, 255, 255))
    d.polygon([(16, 5), (19, 9), (16, 11), (13, 9)], fill=(214, 248, 255, 255))
    d.point((15, 7), fill=(255, 255, 255, 255))
    d.point((22, 5), fill=(255, 246, 178, 255))
    d.point((9, 6), fill=(255, 246, 178, 255))
    img = outline_px(img, (44, 34, 28, 255))
    img.save(os.path.join(ITEMS_DIR, "starlight_ring.png"))


def make_hot_cocoa():
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Steam wisps
    d.line([(12, 3), (11, 6), (13, 9)], fill=(244, 240, 236, 200), width=2)
    d.line([(18, 2), (19, 6), (17, 9)], fill=(244, 240, 236, 200), width=2)
    # Handle
    d.ellipse([20, 14, 27, 23], outline=(212, 74, 72, 255), width=3)
    # Mug body
    d.rounded_rectangle([7, 11, 22, 27], radius=3, fill=(214, 68, 66, 255))
    d.rectangle([8, 12, 11, 25], fill=(240, 108, 102, 255))
    # Cream stripe / snowflake motif
    d.rectangle([7, 19, 22, 21], fill=(246, 234, 208, 255))
    d.rectangle([13, 17, 16, 23], fill=(255, 248, 232, 255))
    # Cocoa top & marshmallows
    d.ellipse([7, 9, 22, 15], fill=(104, 58, 36, 255))
    d.rectangle([10, 10, 13, 13], fill=(252, 248, 240, 255))
    d.rectangle([15, 11, 18, 13], fill=(252, 248, 240, 255))
    d.rectangle([13, 9, 15, 11], fill=(252, 248, 240, 255))
    img = outline_px(img, (48, 26, 24, 255))
    img.save(os.path.join(ITEMS_DIR, "hot_cocoa.png"))


def make_festival_trophy():
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Base
    d.rectangle([9, 24, 23, 28], fill=(108, 66, 38, 255))
    d.rectangle([11, 22, 21, 25], fill=(142, 88, 50, 255))
    d.rectangle([13, 25, 19, 27], fill=(238, 198, 72, 255))
    # Stem
    d.rectangle([14, 17, 18, 23], fill=(218, 164, 42, 255))
    d.rectangle([15, 17, 16, 23], fill=(255, 224, 106, 255))
    # Handles
    d.arc([4, 7, 12, 16], 90, 270, fill=(224, 170, 44, 255), width=2)
    d.arc([20, 7, 28, 16], 270, 90, fill=(224, 170, 44, 255), width=2)
    # Cup
    d.polygon([(8, 6), (24, 6), (20, 18), (12, 18)], fill=(238, 184, 52, 255))
    d.polygon([(10, 7), (15, 7), (14, 17), (12, 17)], fill=(255, 228, 124, 255))
    d.rectangle([8, 5, 24, 7], fill=(255, 232, 134, 255))
    # Red star emblem
    d.ellipse([14, 9, 18, 13], fill=(218, 58, 72, 255))
    d.point((15, 10), fill=(255, 198, 206, 255))
    img = outline_px(img, (48, 32, 20, 255))
    img.save(os.path.join(ITEMS_DIR, "festival_trophy.png"))


def make_decor_bookshelf():
    img = Image.new("RGBA", (32, 40), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Oak frame
    d.rectangle([2, 2, 29, 37], fill=(138, 86, 48, 255))
    d.rectangle([4, 4, 27, 35], fill=(78, 48, 28, 255))
    d.rectangle([1, 1, 30, 4], fill=(166, 106, 62, 255))
    d.rectangle([2, 35, 29, 38], fill=(116, 70, 38, 255))
    # 3 shelves
    for sy in (14, 24):
        d.rectangle([3, sy, 28, sy + 2], fill=(154, 98, 54, 255))
    # Colorful books
    book_colors = [
        (198, 62, 62, 255), (66, 134, 192, 255), (76, 158, 84, 255),
        (228, 178, 62, 255), (156, 86, 186, 255), (222, 124, 62, 255),
    ]
    idx = 0
    for top, bot in ((6, 13), (17, 23), (27, 34)):
        x = 5
        while x < 25:
            bw = 3 if (idx % 3 != 1) else 4
            if x + bw > 27:
                break
            top_off = (idx % 2)
            col = book_colors[idx % len(book_colors)]
            d.rectangle([x, top + top_off, x + bw - 1, bot], fill=col)
            d.rectangle([x, top + top_off + 2, x + bw - 1, top + top_off + 2], fill=(248, 238, 196, 255))
            x += bw + 1
            idx += 1
    img = outline_px(img, (44, 26, 18, 255))
    img.save(os.path.join(FURN_DIR, "decor_bookshelf.png"))


def make_decor_plant_fern():
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Lush fronds
    fronds = [
        [(16, 18), (6, 10), (10, 6), (15, 13)],
        [(16, 18), (26, 10), (22, 6), (17, 13)],
        [(16, 18), (4, 16), (7, 12), (14, 16)],
        [(16, 18), (28, 16), (25, 12), (18, 16)],
        [(16, 17), (12, 3), (16, 2), (20, 4)],
    ]
    for i, poly in enumerate(fronds):
        col = (62, 148, 72, 255) if i % 2 == 0 else (84, 178, 86, 255)
        d.polygon(poly, fill=col)
    d.ellipse([10, 12, 22, 20], fill=(48, 124, 58, 255))
    # Terracotta pot
    d.polygon([(9, 19), (23, 19), (20, 29), (12, 29)], fill=(192, 102, 64, 255))
    d.rectangle([8, 17, 24, 20], fill=(214, 118, 74, 255))
    d.rectangle([10, 20, 13, 28], fill=(224, 136, 92, 255))
    img = outline_px(img, (44, 28, 22, 255))
    img.save(os.path.join(FURN_DIR, "decor_plant_fern.png"))


def make_decor_fireplace():
    img = Image.new("RGBA", (32, 40), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Stone chimney
    d.rectangle([8, 1, 23, 12], fill=(128, 126, 124, 255))
    d.rectangle([10, 3, 14, 6], fill=(154, 150, 148, 255))
    d.rectangle([16, 7, 21, 10], fill=(112, 110, 108, 255))
    # Mantel
    d.rectangle([2, 11, 29, 15], fill=(154, 96, 52, 255))
    d.rectangle([3, 12, 28, 13], fill=(184, 122, 70, 255))
    # Stone body
    d.rectangle([4, 15, 27, 36], fill=(122, 118, 116, 255))
    for bx, by in ((6, 18), (22, 18), (5, 25), (21, 25), (6, 31), (22, 31)):
        d.rectangle([bx, by, bx + 4, by + 3], fill=(148, 144, 140, 255))
    # Hearth opening
    d.rounded_rectangle([9, 20, 22, 34], radius=3, fill=(36, 26, 24, 255))
    # Logs
    d.rectangle([11, 30, 20, 33], fill=(112, 66, 36, 255))
    # Warm glow & fire
    d.ellipse([10, 22, 21, 32], fill=(236, 102, 32, 255))
    d.polygon([(12, 31), (16, 21), (20, 31)], fill=(252, 178, 56, 255))
    d.polygon([(14, 31), (16, 25), (18, 31)], fill=(255, 242, 146, 255))
    # Base slab
    d.rectangle([2, 35, 29, 38], fill=(96, 94, 92, 255))
    img = outline_px(img, (40, 28, 22, 255))
    img.save(os.path.join(FURN_DIR, "decor_fireplace.png"))


def make_decor_plush_bear():
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Ears
    d.ellipse([8, 4, 14, 10], fill=(184, 126, 78, 255))
    d.ellipse([18, 4, 24, 10], fill=(184, 126, 78, 255))
    d.ellipse([10, 6, 13, 9], fill=(224, 180, 134, 255))
    d.ellipse([19, 6, 22, 9], fill=(224, 180, 134, 255))
    # Body & limbs
    d.ellipse([8, 15, 24, 28], fill=(184, 126, 78, 255))
    d.ellipse([11, 18, 21, 26], fill=(224, 184, 140, 255))
    d.ellipse([5, 17, 11, 23], fill=(172, 114, 68, 255))
    d.ellipse([21, 17, 27, 23], fill=(172, 114, 68, 255))
    d.ellipse([7, 24, 14, 29], fill=(166, 108, 64, 255))
    d.ellipse([18, 24, 25, 29], fill=(166, 108, 64, 255))
    # Head
    d.ellipse([9, 7, 23, 19], fill=(196, 136, 86, 255))
    d.ellipse([12, 12, 20, 18], fill=(236, 198, 156, 255))
    # Eyes & nose
    d.rectangle([12, 11, 13, 12], fill=(42, 28, 22, 255))
    d.rectangle([19, 11, 20, 12], fill=(42, 28, 22, 255))
    d.rectangle([15, 13, 17, 15], fill=(64, 38, 28, 255))
    # Red bow
    d.rectangle([13, 17, 19, 19], fill=(224, 66, 78, 255))
    img = outline_px(img, (48, 30, 20, 255))
    img.save(os.path.join(FURN_DIR, "decor_plush_bear.png"))


def make_decor_lamp_warm():
    img = Image.new("RGBA", (32, 40), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Soft glow
    d.ellipse([4, 2, 28, 22], fill=(255, 232, 156, 70))
    # Brass base & pole
    d.ellipse([10, 32, 22, 37], fill=(198, 158, 68, 255))
    d.rectangle([15, 15, 17, 34], fill=(214, 174, 80, 255))
    # Warm shade
    d.polygon([(10, 4), (22, 4), (26, 16), (6, 16)], fill=(252, 226, 162, 255))
    d.polygon([(11, 5), (17, 5), (14, 15), (8, 15)], fill=(255, 246, 214, 255))
    d.rectangle([6, 15, 26, 17], fill=(224, 172, 92, 255))
    d.rectangle([10, 3, 22, 5], fill=(224, 172, 92, 255))
    img = outline_px(img, (54, 36, 22, 255))
    img.save(os.path.join(FURN_DIR, "decor_lamp_warm.png"))


def make_decor_rug_floral():
    img = Image.new("RGBA", (40, 28), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Fringe
    for x in range(3, 38, 3):
        d.line([(x, 1), (x, 26)], fill=(238, 222, 190, 255), width=1)
    # Main rug
    d.rounded_rectangle([3, 3, 36, 24], radius=2, fill=(182, 82, 88, 255))
    d.rectangle([5, 5, 34, 22], outline=(244, 208, 134, 255), width=1)
    d.rectangle([8, 8, 31, 19], fill=(228, 192, 164, 255))
    # Center flower diamond
    d.polygon([(20, 9), (26, 13), (20, 18), (14, 13)], fill=(122, 168, 104, 255))
    d.ellipse([17, 11, 23, 16], fill=(244, 112, 128, 255))
    d.ellipse([19, 12, 21, 14], fill=(255, 232, 124, 255))
    # Corner rosettes
    for cx, cy in ((10, 10), (29, 10), (10, 17), (29, 17)):
        d.rectangle([cx, cy, cx + 1, cy + 1], fill=(238, 194, 86, 255))
    img = outline_px(img, (54, 28, 28, 255))
    img.save(os.path.join(FURN_DIR, "decor_rug_floral.png"))


def make_decor_painting_valley():
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Frame
    d.rectangle([3, 5, 28, 26], fill=(146, 94, 48, 255))
    d.rectangle([5, 7, 26, 24], fill=(198, 152, 74, 255))
    # Canvas sky
    d.rectangle([6, 8, 25, 23], fill=(128, 196, 240, 255))
    # Sun & cloud
    d.ellipse([19, 9, 23, 13], fill=(255, 234, 122, 255))
    d.rectangle([8, 10, 13, 12], fill=(248, 250, 255, 255))
    # Hills & river
    d.polygon([(6, 17), (14, 13), (25, 18), (25, 23), (6, 23)], fill=(86, 164, 84, 255))
    d.polygon([(6, 19), (19, 15), (25, 20), (25, 23), (6, 23)], fill=(66, 136, 72, 255))
    d.polygon([(13, 23), (15, 17), (18, 17), (19, 23)], fill=(96, 178, 232, 255))
    img = outline_px(img, (48, 30, 20, 255))
    img.save(os.path.join(FURN_DIR, "decor_painting_valley.png"))


def make_decor_aquarium():
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Wooden stand
    d.rectangle([3, 22, 28, 29], fill=(126, 78, 44, 255))
    d.rectangle([5, 24, 26, 27], fill=(154, 98, 56, 255))
    # Glass tank
    d.rectangle([4, 6, 27, 22], fill=(84, 178, 222, 255))
    d.rectangle([5, 7, 26, 9], fill=(142, 218, 246, 255))
    # Sand & plants
    d.rectangle([5, 19, 26, 21], fill=(228, 202, 142, 255))
    d.line([(8, 19), (7, 13)], fill=(54, 156, 86, 255), width=2)
    d.line([(23, 19), (24, 12)], fill=(54, 156, 86, 255), width=2)
    # Coral & tiny fish
    d.ellipse([19, 16, 22, 19], fill=(238, 108, 118, 255))
    d.ellipse([10, 12, 15, 15], fill=(252, 154, 62, 255))
    d.polygon([(15, 13), (17, 11), (17, 15)], fill=(252, 154, 62, 255))
    d.point((11, 13), fill=(36, 28, 24, 255))
    # Tank rim & glare
    d.rectangle([3, 5, 28, 7], fill=(72, 68, 72, 255))
    d.line([(6, 9), (6, 16)], fill=(224, 248, 255, 190), width=1)
    img = outline_px(img, (38, 30, 28, 255))
    img.save(os.path.join(FURN_DIR, "decor_aquarium.png"))


def make_festival_banner():
    img = Image.new("RGBA", (64, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Rope curve
    pts = [(2, 4), (16, 8), (32, 10), (48, 8), (62, 4)]
    d.line(pts, fill=(104, 68, 38, 255), width=2)
    colors = [
        (238, 86, 102, 255), (252, 204, 72, 255), (92, 186, 118, 255),
        (96, 174, 238, 255), (236, 124, 178, 255), (252, 156, 68, 255),
    ]
    for i in range(6):
        x = 6 + i * 9
        y = 7 + (2 if i in (2, 3) else (1 if i in (1, 4) else 0))
        d.polygon([(x, y), (x + 7, y), (x + 3, y + 10)], fill=colors[i])
        d.point((x + 3, y + 2), fill=(255, 248, 224, 255))
    # Tiny glowing lantern center
    d.ellipse([28, 12, 36, 20], fill=(255, 206, 92, 255))
    d.rectangle([30, 11, 34, 13], fill=(134, 62, 36, 255))
    d.rectangle([30, 19, 34, 21], fill=(134, 62, 36, 255))
    img = outline_px(img, (48, 30, 24, 255))
    img.save(os.path.join(PROPS_DIR, "festival_banner.png"))


def main():
    make_flower_bouquet()
    make_starlight_ring()
    make_hot_cocoa()
    make_festival_trophy()
    make_decor_bookshelf()
    make_decor_plant_fern()
    make_decor_fireplace()
    make_decor_plush_bear()
    make_decor_lamp_warm()
    make_decor_rug_floral()
    make_decor_painting_valley()
    make_decor_aquarium()
    make_festival_banner()
    print("Generated 13 P4 pixel-art assets successfully.")


if __name__ == "__main__":
    main()
