#!/usr/bin/env python3
"""Generate pixel-art sprites and UI icons for Milestone P2 (pure Python + Pillow)."""
import os
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def ensure_dir(path: str) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)


def make_retro_tv() -> str:
    """32x32 cozy wooden CRT TV with bunny-ear antennae, glowing teal screen, brass knobs."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    # Bunny-ear antennae
    ant_dark = (72, 68, 78, 255)
    ant_hi = (166, 170, 184, 255)
    d.line([(13, 10), (7, 2)], fill=ant_dark, width=1)
    d.line([(19, 10), (25, 2)], fill=ant_dark, width=1)
    d.point([(7, 2), (25, 2)], fill=ant_hi)
    d.rectangle([12, 9, 20, 11], fill=(58, 52, 62, 255))
    d.rectangle([13, 9, 19, 10], fill=(104, 96, 108, 255))

    # Wooden legs
    leg_dark = (68, 38, 22, 255)
    leg_mid = (118, 70, 38, 255)
    d.rectangle([6, 27, 9, 30], fill=leg_dark)
    d.rectangle([7, 27, 8, 29], fill=leg_mid)
    d.rectangle([22, 27, 25, 30], fill=leg_dark)
    d.rectangle([23, 27, 24, 29], fill=leg_mid)

    # Soft drop shadow under legs
    d.rectangle([4, 30, 27, 31], fill=(32, 20, 14, 72))

    # Outer wooden cabinet
    outline = (58, 32, 18, 255)
    wood_dark = (106, 58, 30, 255)
    wood_mid = (154, 92, 48, 255)
    wood_hi = (196, 128, 72, 255)
    d.rounded_rectangle([3, 11, 28, 28], radius=2, fill=outline)
    d.rounded_rectangle([4, 12, 27, 27], radius=1, fill=wood_mid)
    # Top highlight & bottom shade
    d.line([(5, 12), (26, 12)], fill=wood_hi)
    d.line([(5, 26), (26, 26)], fill=wood_dark)
    d.line([(4, 13), (4, 26)], fill=wood_hi)
    d.line([(27, 13), (27, 26)], fill=wood_dark)

    # CRT screen bezel
    d.rounded_rectangle([6, 14, 21, 24], radius=1, fill=(44, 36, 36, 255))
    d.rectangle([7, 15, 20, 23], fill=(44, 118, 126, 255))
    # Scanlines and soft glow gradient
    for y in range(15, 24):
        if y % 2 == 0:
            col = (58, 154, 162, 255) if y < 20 else (38, 124, 134, 255)
        else:
            col = (84, 194, 198, 255) if y < 19 else (52, 146, 154, 255)
        d.line([(7, y), (20, y)], fill=col)
    # Tiny screen glint & cozy landscape hint
    d.line([(8, 16), (11, 16)], fill=(198, 246, 242, 255))
    d.point([(8, 17)], fill=(198, 246, 242, 255))
    # Tiny sun & hills silhouette on CRT
    d.rectangle([16, 17, 17, 18], fill=(252, 232, 148, 255))
    d.polygon([(7, 23), (11, 20), (15, 23)], fill=(36, 98, 86, 255))
    d.polygon([(12, 23), (17, 21), (20, 23)], fill=(42, 112, 92, 255))

    # Right control panel
    d.rectangle([23, 14, 26, 24], fill=(78, 44, 24, 255))
    # Brass tuning knobs
    d.rectangle([23, 15, 25, 17], fill=(214, 172, 82, 255))
    d.point([(24, 16)], fill=(138, 98, 36, 255))
    d.rectangle([23, 19, 25, 21], fill=(214, 172, 82, 255))
    d.point([(24, 20)], fill=(138, 98, 36, 255))
    # Speaker grille slots
    d.line([(23, 23), (25, 23)], fill=(42, 24, 14, 255))
    # Power LED
    d.point([(25, 25)], fill=(120, 252, 148, 255))

    out = os.path.join(ROOT, "assets", "sprites", "interior", "retro_tv.png")
    ensure_dir(out)
    img.save(out)
    return out


def make_fertilizer_pouch(filename: str, body_dark, body_mid, body_hi, emblem_pts, emblem_col, emblem_hi) -> str:
    """16x16 fertilizer pouch item icon."""
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    outline = (48, 30, 22, 255)
    tie = (196, 152, 88, 255)
    tie_dark = (132, 92, 46, 255)

    # Top ruffled pouch mouth
    d.polygon([(5, 1), (11, 1), (10, 4), (6, 4)], fill=outline)
    d.polygon([(6, 2), (10, 2), (9, 4), (7, 4)], fill=body_hi)

    # Main pouch body
    d.rounded_rectangle([2, 4, 13, 14], radius=2, fill=outline)
    d.rounded_rectangle([3, 5, 12, 13], radius=1, fill=body_mid)
    # Highlights and bottom shade
    d.line([(4, 5), (11, 5)], fill=body_hi)
    d.line([(3, 6), (3, 12)], fill=body_hi)
    d.line([(4, 13), (11, 13)], fill=body_dark)
    d.line([(12, 6), (12, 12)], fill=body_dark)

    # Twine tie band
    d.line([(4, 4), (11, 4)], fill=tie)
    d.point([(5, 4), (10, 4)], fill=tie_dark)

    # Emblem
    for px, py in emblem_pts:
        d.point((px, py), fill=emblem_col)
    for px, py in emblem_hi:
        d.point((px, py), fill=emblem_hi[0] if isinstance(emblem_hi, tuple) else emblem_col)

    out = os.path.join(ROOT, "assets", "sprites", "items", filename)
    ensure_dir(out)
    img.save(out)
    return out


def make_fert_icons() -> list[str]:
    paths = []
    # speed_gro: rose-pink pouch with golden sparkle
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    _draw_pouch(d, (162, 54, 96, 255), (218, 92, 136, 255), (250, 152, 184, 255))
    # Golden sparkle / lightning boost
    for p in [(8, 6), (7, 7), (8, 7), (9, 7), (6, 8), (7, 8), (8, 8), (9, 8), (10, 8), (7, 9), (8, 9), (9, 9), (8, 10), (8, 11)]:
        d.point(p, fill=(252, 224, 92, 255))
    for p in [(8, 7), (8, 8), (7, 8)]:
        d.point(p, fill=(255, 250, 214, 255))
    out1 = os.path.join(ROOT, "assets", "sprites", "items", "speed_gro.png")
    ensure_dir(out1)
    img.save(out1)
    paths.append(out1)

    # retaining_soil: azure-blue pouch with water droplet
    img2 = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d2 = ImageDraw.Draw(img2)
    _draw_pouch(d2, (38, 92, 164, 255), (68, 146, 224, 255), (138, 202, 252, 255))
    for p in [(8, 6), (7, 7), (8, 7), (6, 8), (7, 8), (8, 8), (9, 8), (6, 9), (7, 9), (8, 9), (9, 9), (7, 10), (8, 10)]:
        d2.point(p, fill=(214, 244, 255, 255))
    for p in [(7, 8), (7, 9)]:
        d2.point(p, fill=(255, 255, 255, 255))
    out2 = os.path.join(ROOT, "assets", "sprites", "items", "retaining_soil.png")
    ensure_dir(out2)
    img2.save(out2)
    paths.append(out2)

    # quality_fertilizer: emerald pouch with golden star
    img3 = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d3 = ImageDraw.Draw(img3)
    _draw_pouch(d3, (34, 114, 64, 255), (62, 168, 96, 255), (124, 218, 142, 255))
    for p in [(8, 6), (7, 7), (8, 7), (9, 7), (5, 8), (6, 8), (7, 8), (8, 8), (9, 8), (10, 8), (6, 9), (7, 9), (8, 9), (9, 9), (6, 10), (7, 10), (9, 10), (10, 10), (6, 11), (10, 11)]:
        d3.point(p, fill=(252, 214, 68, 255))
    for p in [(8, 7), (8, 8), (7, 8)]:
        d3.point(p, fill=(255, 248, 200, 255))
    out3 = os.path.join(ROOT, "assets", "sprites", "items", "quality_fertilizer.png")
    ensure_dir(out3)
    img3.save(out3)
    paths.append(out3)
    return paths


def _draw_pouch(d: ImageDraw.ImageDraw, body_dark, body_mid, body_hi) -> None:
    outline = (46, 30, 22, 255)
    tie = (206, 166, 96, 255)
    d.polygon([(5, 1), (11, 1), (10, 4), (6, 4)], fill=outline)
    d.polygon([(6, 2), (10, 2), (9, 4), (7, 4)], fill=body_hi)
    d.rounded_rectangle([2, 4, 13, 14], radius=2, fill=outline)
    d.rounded_rectangle([3, 5, 12, 13], radius=1, fill=body_mid)
    d.line([(4, 5), (11, 5)], fill=body_hi)
    d.line([(3, 6), (3, 12)], fill=body_hi)
    d.line([(4, 13), (11, 13)], fill=body_dark)
    d.line([(12, 6), (12, 12)], fill=body_dark)
    d.line([(4, 4), (11, 4)], fill=tie)


def make_meal_pumpkin_soup() -> str:
    img = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Steam wisps
    for p in [(9, 4), (9, 5), (10, 6), (14, 3), (14, 4), (13, 5), (14, 6)]:
        d.point(p, fill=(250, 244, 232, 190))
    # Ceramic bowl
    d.ellipse([3, 10, 20, 21], fill=(56, 34, 24, 255))
    d.ellipse([4, 11, 19, 20], fill=(238, 226, 204, 255))
    d.ellipse([4, 14, 19, 20], fill=(198, 180, 152, 255))
    # Soup surface
    d.ellipse([5, 10, 18, 16], fill=(224, 118, 34, 255))
    d.ellipse([6, 11, 17, 15], fill=(246, 156, 52, 255))
    # Cream swirl & herb leaf
    d.arc([8, 11, 15, 15], 20, 240, fill=(255, 246, 222, 255), width=1)
    d.rectangle([11, 12, 12, 13], fill=(82, 156, 68, 255))
    d.point([(13, 12)], fill=(122, 194, 92, 255))
    # Rim highlight
    d.arc([4, 10, 19, 17], 190, 350, fill=(255, 252, 242, 255), width=1)
    out = os.path.join(ROOT, "assets", "ui", "meal_pumpkin_soup.png")
    ensure_dir(out)
    img.save(out)
    return out


def make_meal_glazed_carrot() -> str:
    img = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Warm wooden plate
    d.ellipse([2, 11, 21, 21], fill=(56, 34, 24, 255))
    d.ellipse([3, 12, 20, 20], fill=(236, 224, 200, 255))
    d.ellipse([5, 13, 18, 18], fill=(208, 190, 164, 255))
    # Two glazed roasted carrots crossed
    for pts in [
        [(6, 16), (8, 15), (10, 14), (12, 13), (14, 12), (16, 11)],
        [(8, 18), (10, 17), (12, 16), (14, 15), (16, 14), (17, 13)],
    ]:
        for x, y in pts:
            d.rectangle([x - 1, y - 1, x + 1, y + 1], fill=(78, 34, 18, 255))
        for x, y in pts:
            d.rectangle([x, y - 1, x + 1, y], fill=(236, 116, 36, 255))
            d.point((x, y), fill=(254, 182, 72, 255))
    # Honey glaze sparkle & green tops
    for p in [(16, 10), (17, 9), (18, 10), (18, 12), (19, 12), (19, 13)]:
        d.point(p, fill=(76, 158, 66, 255))
    d.point([(10, 13), (13, 15)], fill=(255, 246, 202, 255))
    out = os.path.join(ROOT, "assets", "ui", "meal_glazed_carrot.png")
    ensure_dir(out)
    img.save(out)
    return out


def make_meal_fish_chowder() -> str:
    img = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Steam wisps
    for p in [(8, 4), (8, 5), (9, 6), (15, 4), (15, 5), (14, 6)]:
        d.point(p, fill=(250, 244, 232, 190))
    # Deep sea-blue bowl
    d.ellipse([3, 10, 20, 21], fill=(40, 36, 54, 255))
    d.ellipse([4, 11, 19, 20], fill=(72, 112, 148, 255))
    d.ellipse([4, 14, 19, 20], fill=(52, 84, 118, 255))
    # Creamy chowder base
    d.ellipse([5, 10, 18, 16], fill=(224, 204, 164, 255))
    d.ellipse([6, 11, 17, 15], fill=(248, 236, 204, 255))
    # Potato & fish chunks + chives
    d.rectangle([8, 12, 9, 13], fill=(226, 192, 118, 255))
    d.rectangle([13, 12, 15, 13], fill=(242, 152, 132, 255))
    d.point([(11, 11), (12, 13), (10, 14), (15, 11)], fill=(66, 152, 74, 255))
    d.arc([4, 10, 19, 17], 190, 350, fill=(214, 232, 248, 255), width=1)
    out = os.path.join(ROOT, "assets", "ui", "meal_fish_chowder.png")
    ensure_dir(out)
    img.save(out)
    return out


def make_meal_sunflower_tart() -> str:
    img = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Crust edge
    d.ellipse([3, 7, 20, 20], fill=(64, 38, 22, 255))
    d.ellipse([4, 8, 19, 19], fill=(204, 142, 68, 255))
    d.ellipse([5, 9, 18, 18], fill=(228, 172, 92, 255))
    # Custard center
    d.ellipse([6, 10, 17, 17], fill=(248, 212, 92, 255))
    # Sunflower petal ring
    petals = [(11, 9), (12, 9), (15, 10), (16, 13), (15, 16), (12, 17), (11, 17), (8, 16), (7, 13), (8, 10)]
    for p in petals:
        d.rectangle([p[0] - 1, p[1] - 1, p[0] + 1, p[1] + 1], fill=(252, 196, 44, 255))
    # Toasted cocoa seed center
    d.ellipse([9, 11, 14, 16], fill=(104, 62, 34, 255))
    d.point([(10, 12), (13, 12), (11, 14), (13, 14)], fill=(156, 102, 58, 255))
    # Crisp glint
    d.point([(9, 9), (10, 9)], fill=(255, 250, 218, 255))
    out = os.path.join(ROOT, "assets", "ui", "meal_sunflower_tart.png")
    ensure_dir(out)
    img.save(out)
    return out


def main() -> None:
    created = [
        make_retro_tv(),
        *make_fert_icons(),
        make_meal_pumpkin_soup(),
        make_meal_glazed_carrot(),
        make_meal_fish_chowder(),
        make_meal_sunflower_tart(),
    ]
    for p in created:
        print("generated:", os.path.relpath(p, ROOT))


if __name__ == "__main__":
    main()
