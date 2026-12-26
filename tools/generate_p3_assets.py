#!/usr/bin/env python3
"""Generate pixel-art assets for Milestone P3 (pure Python + Pillow, no numpy)."""
import math
import os
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def save_img(img: Image.Image, rel_path: str) -> None:
    out = os.path.join(ROOT, rel_path)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    img.save(out)


def draw_fish(rel_path: str, body_col, belly_col, fin_col, eye_col=(24, 24, 30, 255), legendary=False, elongated=False) -> None:
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    out = (36, 26, 24, 255)
    if elongated:
        # Sleek eel / sturgeon silhouette
        pts = [(2, 9), (4, 7), (7, 6), (10, 7), (13, 6), (14, 8), (13, 10), (10, 10), (7, 9), (4, 11), (2, 10)]
        d.polygon(pts, fill=out)
        d.line([(3, 8), (7, 7), (10, 8), (13, 8)], fill=body_col, width=2)
        d.line([(4, 9), (10, 9)], fill=belly_col, width=1)
        d.polygon([(12, 6), (15, 5), (15, 11), (12, 10)], fill=fin_col)
        d.point([(4, 8)], fill=eye_col)
    else:
        # Classic cozy plump fish facing left
        d.polygon([(11, 8), (15, 4), (15, 12)], fill=out)
        d.polygon([(12, 8), (14, 5), (14, 11)], fill=fin_col)
        # Dorsal & pelvic fins
        d.polygon([(6, 5), (9, 2), (11, 5)], fill=out)
        d.polygon([(7, 5), (9, 3), (10, 5)], fill=fin_col)
        d.polygon([(7, 10), (9, 13), (10, 10)], fill=fin_col)
        # Body outline + fill
        d.ellipse([2, 4, 13, 12], fill=out)
        d.ellipse([3, 5, 12, 11], fill=body_col)
        d.chord([3, 6, 12, 11], 0, 180, fill=belly_col)
        # Scale highlights
        hi = tuple(min(255, c + 42) for c in body_col[:3]) + (255,)
        d.line([(5, 6), (8, 6)], fill=hi)
        d.point([(7, 8), (9, 7)], fill=hi)
        # Eye & gill
        d.point([(5, 7)], fill=(255, 255, 255, 255))
        d.point([(4, 7)], fill=eye_col)
        d.line([(7, 7), (7, 9)], fill=fin_col)
    if legendary:
        # Golden crown / aura glint
        gold = (252, 214, 62, 255)
        gold_hi = (255, 250, 200, 255)
        for p in [(4, 2), (5, 3), (6, 1), (7, 3), (8, 2), (5, 4), (6, 4), (7, 4)]:
            d.point(p, fill=gold)
        d.point([(6, 2), (1, 5), (14, 2)], fill=gold_hi)
    save_img(img, rel_path)


def generate_fish_and_bait() -> None:
    specs = [
        ("river_carp", (196, 146, 92, 255), (236, 214, 174, 255), (164, 102, 54, 255), False, False),
        ("sunfish", (236, 178, 52, 255), (252, 232, 144, 255), (214, 108, 42, 255), False, False),
        ("catfish", (96, 108, 122, 255), (168, 176, 184, 255), (68, 76, 88, 255), False, True),
        ("salmon", (214, 108, 96, 255), (242, 198, 182, 255), (108, 142, 124, 255), False, False),
        ("rainbow_trout", (112, 176, 168, 255), (236, 164, 178, 255), (84, 132, 148, 255), False, False),
        ("lake_bass", (78, 138, 78, 255), (206, 224, 184, 255), (54, 98, 54, 255), False, False),
        ("bullhead", (128, 114, 92, 255), (202, 190, 166, 255), (88, 76, 58, 255), False, False),
        ("sturgeon", (102, 118, 136, 255), (192, 206, 218, 255), (72, 86, 104, 255), False, True),
        ("walleye", (176, 152, 74, 255), (232, 222, 168, 255), (124, 104, 46, 255), False, False),
        ("midnight_carp", (68, 74, 138, 255), (128, 140, 212, 255), (96, 64, 164, 255), False, False),
        ("golden_koi", (246, 142, 46, 255), (254, 240, 204, 255), (252, 196, 68, 255), False, False),
        ("ghostfish", (196, 228, 244, 235), (240, 250, 255, 235), (146, 196, 228, 220), False, False),
        ("ice_pip", (94, 198, 238, 255), (208, 244, 255, 255), (58, 142, 204, 255), False, False),
        ("lava_eel", (218, 62, 36, 255), (252, 178, 64, 255), (156, 32, 24, 255), False, True),
        ("legend_spring_king", (48, 172, 128, 255), (196, 246, 184, 255), (246, 198, 56, 255), True, False),
        ("legend_crimson_fin", (206, 46, 62, 255), (252, 182, 154, 255), (252, 206, 68, 255), True, False),
        ("legend_autumn_emperor", (222, 114, 34, 255), (252, 226, 156, 255), (168, 48, 36, 255), True, False),
        ("legend_glacier_leviathan", (68, 152, 236, 255), (218, 244, 255, 255), (196, 222, 255, 255), True, True),
    ]
    for fid, body, belly, fin, leg, elong in specs:
        draw_fish(f"assets/sprites/items/{fid}.png", body, belly, fin, legendary=leg, elongated=elong)

    # Bait pouch
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([3, 3, 12, 13], radius=2, fill=(56, 28, 32, 255))
    d.rounded_rectangle([4, 4, 11, 12], radius=1, fill=(214, 92, 124, 255))
    d.line([(5, 7), (7, 6), (9, 8), (10, 10)], fill=(252, 194, 206, 255), width=2)
    d.line([(4, 4), (11, 4)], fill=(246, 148, 174, 255))
    save_img(img, "assets/sprites/items/bait.png")


def draw_ore(rel_path: str, base, mid, hi, glint=None) -> None:
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    out = (38, 28, 26, 255)
    d.polygon([(3, 11), (4, 6), (8, 3), (12, 5), (13, 10), (10, 13), (5, 13)], fill=out)
    d.polygon([(4, 10), (5, 6), (8, 4), (11, 6), (12, 10), (9, 12), (6, 12)], fill=base)
    d.polygon([(5, 7), (8, 5), (10, 7), (9, 10), (6, 10)], fill=mid)
    d.line([(6, 6), (9, 6)], fill=hi)
    d.point([(6, 7), (10, 8)], fill=hi)
    if glint:
        d.rectangle([8, 7, 9, 8], fill=glint)
    save_img(img, rel_path)


def draw_bar(rel_path: str, dark, mid, hi) -> None:
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    out = (40, 28, 22, 255)
    d.polygon([(2, 10), (5, 5), (13, 5), (14, 10), (11, 12), (3, 12)], fill=out)
    d.polygon([(3, 10), (5, 6), (12, 6), (13, 10)], fill=hi)
    d.polygon([(3, 10), (13, 10), (11, 11), (4, 11)], fill=dark)
    d.line([(5, 7), (11, 7)], fill=mid)
    d.line([(6, 6), (9, 6)], fill=(255, 252, 232, 255))
    save_img(img, rel_path)


def draw_ring(rel_path: str, band_dark, band_hi, gem_col, gem_hi) -> None:
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([3, 5, 12, 14], outline=(42, 28, 20, 255), width=3)
    d.ellipse([3, 5, 12, 14], outline=band_dark, width=2)
    d.arc([3, 5, 12, 14], 180, 350, fill=band_hi, width=1)
    # Gem crown
    d.rectangle([6, 2, 9, 6], fill=(42, 28, 20, 255))
    d.rectangle([7, 3, 8, 5], fill=gem_col)
    d.point([(7, 3)], fill=gem_hi)
    save_img(img, rel_path)


def draw_boots(rel_path: str, dark, mid, hi, sole) -> None:
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    out = (38, 24, 20, 255)
    # Pair of cozy boots
    for ox in [0, 5]:
        d.polygon([(2 + ox, 4), (7 + ox, 4), (7 + ox, 10), (9 + ox, 11), (9 + ox, 13), (2 + ox, 13)], fill=out)
        d.rectangle([3 + ox, 5, 6 + ox, 11], fill=mid)
        d.rectangle([3 + ox, 10, 8 + ox, 12], fill=dark)
        d.line([(3 + ox, 5), (5 + ox, 5)], fill=hi)
        d.line([(2 + ox, 13), (9 + ox, 13)], fill=sole)
    save_img(img, rel_path)


def generate_mining_and_equip() -> None:
    draw_ore("assets/sprites/items/copper_ore.png", (142, 74, 38, 255), (204, 112, 56, 255), (242, 168, 104, 255), (255, 212, 148, 255))
    draw_ore("assets/sprites/items/coal.png", (34, 36, 42, 255), (58, 60, 70, 255), (96, 102, 116, 255))
    draw_ore("assets/sprites/items/iridium_ore.png", (76, 44, 126, 255), (144, 82, 214, 255), (214, 162, 252, 255), (255, 232, 255, 255))
    draw_bar("assets/sprites/items/copper_bar.png", (142, 68, 32, 255), (212, 118, 56, 255), (246, 168, 98, 255))
    draw_bar("assets/sprites/items/iridium_bar.png", (82, 42, 136, 255), (154, 88, 224, 255), (222, 168, 252, 255))

    # Geode
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([2, 3, 13, 13], fill=(46, 36, 30, 255))
    d.ellipse([3, 4, 12, 12], fill=(124, 108, 94, 255))
    d.arc([3, 4, 12, 12], 190, 350, fill=(168, 150, 132, 255))
    d.line([(6, 6), (8, 9), (10, 7)], fill=(198, 224, 248, 255))
    save_img(img, "assets/sprites/items/geode.png")

    # Omni Geode
    img2 = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    d2 = ImageDraw.Draw(img2)
    d2.ellipse([2, 3, 13, 13], fill=(38, 28, 42, 255))
    d2.ellipse([3, 4, 12, 12], fill=(96, 86, 112, 255))
    d2.point([(6, 6), (7, 6)], fill=(252, 104, 124, 255))
    d2.point([(9, 7), (10, 7)], fill=(92, 232, 164, 255))
    d2.point([(7, 9), (8, 9)], fill=(98, 188, 252, 255))
    d2.point([(8, 5)], fill=(252, 232, 104, 255))
    save_img(img2, "assets/sprites/items/omni_geode.png")

    # Rings & Boots
    draw_ring("assets/sprites/items/glow_ring.png", (184, 146, 56, 255), (252, 232, 134, 255), (254, 246, 164, 255), (255, 255, 255, 255))
    draw_ring("assets/sprites/items/magnet_ring.png", (112, 122, 142, 255), (196, 206, 224, 255), (218, 66, 66, 255), (255, 164, 164, 255))
    draw_ring("assets/sprites/items/ruby_ring.png", (196, 148, 44, 255), (252, 214, 96, 255), (222, 42, 68, 255), (255, 152, 168, 255))
    draw_ring("assets/sprites/items/vampire_ring.png", (62, 46, 68, 255), (138, 106, 154, 255), (168, 28, 72, 255), (252, 98, 134, 255))
    draw_boots("assets/sprites/items/leather_boots.png", (98, 58, 30, 255), (146, 92, 48, 255), (192, 132, 76, 255), (62, 36, 20, 255))
    draw_boots("assets/sprites/items/space_boots.png", (76, 46, 128, 255), (128, 78, 198, 255), (196, 152, 252, 255), (42, 26, 72, 255))


def draw_crop_stages(crop_id: str, fruit_col, fruit_hi, leaf_col=(68, 156, 64, 255), tall=False, shape="round") -> None:
    leaf_hi = tuple(min(255, c + 36) for c in leaf_col[:3]) + (255,)
    outline = (42, 32, 24, 255)

    # Stage 0: 64x48 seed bed overlay (centered dead on 64x48 SoilSprite)
    s0 = Image.new("RGBA", (64, 48), (0, 0, 0, 0))
    ds0 = ImageDraw.Draw(s0)
    seed_col = (218, 186, 124, 255)
    for px, py in [(24, 24), (32, 22), (40, 25), (28, 28), (36, 28), (22, 29)]:
        ds0.rectangle([px - 1, py - 1, px + 1, py + 1], fill=(82, 54, 34, 255))
        ds0.point([(px, py), (px + 1, py)], fill=seed_col)
    save_img(s0, f"assets/sprites/crops/{crop_id}_seed0.png")

    # Stages 1..5: 32x32 sprites rooted near y=30
    for st in range(1, 6):
        img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
        d = ImageDraw.Draw(img)
        if st == 1:
            d.rectangle([15, 25, 16, 30], fill=leaf_col)
            d.ellipse([12, 23, 15, 26], fill=leaf_hi)
            d.ellipse([16, 23, 19, 26], fill=leaf_col)
        elif st == 2:
            d.rectangle([14, 21, 17, 30], fill=leaf_col)
            d.ellipse([9, 19, 15, 25], fill=leaf_col)
            d.ellipse([16, 18, 22, 24], fill=leaf_hi)
            d.ellipse([12, 16, 18, 22], fill=leaf_hi)
        elif st == 3:
            top = 12 if tall else 15
            d.rectangle([14, top + 4, 17, 30], fill=leaf_col)
            d.ellipse([8, top + 3, 16, 24], fill=leaf_col)
            d.ellipse([16, top + 2, 24, 24], fill=leaf_col)
            d.ellipse([11, top, 21, top + 10], fill=leaf_hi)
            if shape == "round":
                d.ellipse([14, top + 6, 18, top + 10], fill=(168, 206, 134, 255))
        elif st == 4:
            top = 9 if tall else 13
            d.rectangle([13, top + 5, 18, 30], fill=leaf_col)
            d.ellipse([6, top + 4, 17, 26], fill=leaf_col)
            d.ellipse([15, top + 3, 26, 26], fill=leaf_col)
            d.ellipse([10, top, 22, top + 11], fill=leaf_hi)
            d.ellipse([12, top + 7, 19, top + 14], fill=fruit_col)
            d.point([(14, top + 8)], fill=fruit_hi)
        else:
            # Stage 5: lush ripe crop
            top = 6 if tall else 11
            d.ellipse([5, top + 5, 27, 30], fill=outline)
            d.ellipse([6, top + 6, 26, 29], fill=leaf_col)
            d.ellipse([8, top + 2, 24, 22], fill=leaf_hi)
            if shape == "corn":
                d.ellipse([11, 5, 20, 22], fill=outline)
                d.ellipse([12, 6, 19, 21], fill=fruit_col)
                d.line([(14, 8), (14, 19)], fill=fruit_hi, width=2)
                d.polygon([(8, 26), (12, 15), (14, 26)], fill=leaf_col)
                d.polygon([(24, 26), (20, 15), (18, 26)], fill=leaf_hi)
            elif shape == "berries":
                for bx, by in [(10, 14), (16, 12), (21, 16), (13, 20), (19, 22)]:
                    d.ellipse([bx - 3, by - 3, bx + 3, by + 3], fill=outline)
                    d.ellipse([bx - 2, by - 2, bx + 2, by + 2], fill=fruit_col)
                    d.point([(bx - 1, by - 1)], fill=fruit_hi)
            elif shape == "melon":
                d.ellipse([7, 10, 25, 28], fill=outline)
                d.ellipse([8, 11, 24, 27], fill=fruit_col)
                d.arc([9, 12, 23, 26], 200, 330, fill=fruit_hi, width=2)
                d.line([(16, 8), (16, 12)], fill=(96, 156, 62, 255), width=2)
            elif shape == "oval":
                d.ellipse([9, 9, 23, 27], fill=outline)
                d.ellipse([10, 10, 22, 26], fill=fruit_col)
                d.line([(12, 12), (12, 20)], fill=fruit_hi, width=2)
                d.polygon([(13, 10), (16, 6), (19, 10)], fill=leaf_hi)
            else:
                d.ellipse([9, 11, 23, 26], fill=outline)
                d.ellipse([10, 12, 22, 25], fill=fruit_col)
                d.ellipse([12, 14, 16, 18], fill=fruit_hi)
                d.polygon([(12, 11), (16, 7), (20, 11)], fill=leaf_hi)
        save_img(img, f"assets/sprites/crops/{crop_id}_{st:02d}.png")


def generate_crops() -> None:
    specs = [
        ("strawberry", (222, 46, 68, 255), (255, 134, 146, 255), (62, 148, 62, 255), False, "berries"),
        ("garlic", (236, 224, 214, 255), (255, 252, 246, 255), (84, 158, 72, 255), False, "round"),
        ("blueberry", (58, 96, 214, 255), (144, 184, 252, 255), (56, 138, 68, 255), False, "berries"),
        ("melon", (242, 166, 168, 255), (255, 214, 208, 255), (62, 146, 64, 255), False, "melon"),
        ("tomato", (222, 52, 42, 255), (255, 138, 114, 255), (58, 146, 56, 255), True, "berries"),
        ("corn", (248, 206, 58, 255), (255, 244, 156, 255), (78, 164, 62, 255), True, "corn"),
        ("cranberry", (184, 34, 64, 255), (242, 108, 132, 255), (62, 128, 64, 255), False, "berries"),
        ("eggplant", (102, 46, 152, 255), (176, 114, 226, 255), (68, 144, 62, 255), True, "oval"),
        ("yam", (174, 88, 56, 255), (224, 142, 102, 255), (72, 148, 58, 255), False, "oval"),
    ]
    for cid, fc, fh, lc, tall, sh in specs:
        draw_crop_stages(cid, fc, fh, lc, tall, sh)


def generate_machines_and_artisan() -> None:
    def mk_machine(name, body_col, top_col, accent_col):
        img = Image.new("RGBA", (24, 32), (0, 0, 0, 0))
        d = ImageDraw.Draw(img)
        d.ellipse([3, 27, 20, 31], fill=(28, 18, 12, 76))
        d.rounded_rectangle([3, 7, 20, 29], radius=2, fill=(46, 28, 18, 255))
        d.rounded_rectangle([4, 8, 19, 28], radius=1, fill=body_col)
        d.rectangle([4, 8, 19, 13], fill=top_col)
        d.line([(5, 8), (18, 8)], fill=tuple(min(255, c + 40) for c in top_col[:3]) + (255,))
        d.rectangle([8, 16, 15, 23], fill=accent_col)
        d.rectangle([9, 17, 14, 22], fill=tuple(min(255, c + 36) for c in accent_col[:3]) + (255,))
        save_img(img, f"assets/sprites/props/machines/{name}.png")

    mk_machine("mayo_machine", (176, 162, 132, 255), (222, 208, 178, 255), (242, 212, 92, 255))
    mk_machine("cheese_press", (142, 92, 52, 255), (188, 132, 78, 255), (244, 198, 66, 255))
    mk_machine("loom", (152, 102, 58, 255), (196, 142, 92, 255), (236, 232, 220, 255))
    mk_machine("bee_house", (178, 118, 52, 255), (224, 168, 82, 255), (68, 42, 24, 255))
    mk_machine("seed_maker", (118, 82, 48, 255), (96, 156, 78, 255), (196, 146, 84, 255))
    mk_machine("quality_sprinkler", (96, 116, 136, 255), (224, 186, 72, 255), (92, 208, 252, 255))

    # Artisan goods (16x16)
    def jar_icon(name, fill, hi, lid=(196, 158, 104, 255)):
        img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
        d = ImageDraw.Draw(img)
        d.rounded_rectangle([3, 4, 12, 14], radius=2, fill=(46, 30, 22, 255))
        d.rounded_rectangle([4, 5, 11, 13], radius=1, fill=fill)
        d.rectangle([4, 2, 11, 5], fill=lid)
        d.line([(5, 6), (5, 11)], fill=hi)
        save_img(img, f"assets/sprites/items/{name}.png")

    jar_icon("mayonnaise", (246, 240, 214, 255), (255, 255, 244, 255), (218, 102, 82, 255))
    jar_icon("wild_honey", (236, 168, 42, 255), (255, 228, 118, 255), (146, 92, 44, 255))

    # Cheese wedge
    ch = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    dc = ImageDraw.Draw(ch)
    dc.polygon([(2, 12), (8, 4), (14, 12)], fill=(58, 38, 20, 255))
    dc.polygon([(3, 11), (8, 5), (13, 11)], fill=(248, 202, 62, 255))
    dc.point([(7, 9), (10, 10), (8, 7)], fill=(214, 154, 34, 255))
    save_img(ch, "assets/sprites/items/cheese.png")

    # Cloth bolt
    cl = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    dl = ImageDraw.Draw(cl)
    dl.rounded_rectangle([2, 4, 13, 12], radius=2, fill=(48, 34, 28, 255))
    dl.rounded_rectangle([3, 5, 12, 11], radius=1, fill=(238, 228, 214, 255))
    dl.line([(3, 8), (12, 8)], fill=(196, 128, 128, 255))
    dl.line([(6, 5), (6, 11)], fill=(255, 252, 246, 255))
    save_img(cl, "assets/sprites/items/cloth.png")


def generate_buff_meals() -> None:
    def meal_base(name, bowl_col, liquid_col, top_col, accent_col):
        img = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
        d = ImageDraw.Draw(img)
        for p in [(9, 4), (10, 5), (14, 3), (14, 5)]:
            d.point(p, fill=(252, 246, 232, 190))
        d.ellipse([3, 9, 20, 21], fill=(48, 30, 22, 255))
        d.ellipse([4, 10, 19, 20], fill=bowl_col)
        d.ellipse([5, 10, 18, 16], fill=liquid_col)
        d.ellipse([7, 11, 16, 14], fill=top_col)
        d.rectangle([10, 12, 13, 13], fill=accent_col)
        save_img(img, f"assets/ui/{name}.png")

    meal_base("meal_triple_espresso", (236, 226, 210, 255), (72, 42, 26, 255), (118, 72, 44, 255), (218, 178, 128, 255))
    meal_base("meal_spicy_eel", (64, 58, 72, 255), (208, 68, 38, 255), (242, 128, 56, 255), (252, 226, 112, 255))
    meal_base("meal_seafoam_pudding", (188, 224, 238, 255), (72, 168, 188, 255), (148, 224, 238, 255), (248, 252, 255, 255))
    meal_base("meal_miners_treat", (212, 178, 134, 255), (138, 92, 52, 255), (222, 178, 108, 255), (252, 238, 174, 255))


def generate_enemy_strips() -> None:
    # Bat strip (64x16, 4 frames)
    bat = Image.new("RGBA", (64, 16), (0, 0, 0, 0))
    db = ImageDraw.Draw(bat)
    for f in range(4):
        ox = f * 16
        wy = 4 if f % 2 == 0 else 9
        body_y = 7 if f in [0, 3] else 6
        db.polygon([(ox + 1, wy), (ox + 6, body_y), (ox + 5, body_y + 4)], fill=(78, 42, 104, 255))
        db.polygon([(ox + 15, wy), (ox + 10, body_y), (ox + 11, body_y + 4)], fill=(78, 42, 104, 255))
        db.ellipse([ox + 5, body_y - 2, ox + 11, body_y + 4], fill=(42, 24, 58, 255))
        db.ellipse([ox + 6, body_y - 1, ox + 10, body_y + 3], fill=(108, 62, 142, 255))
        db.point([(ox + 7, body_y), (ox + 9, body_y)], fill=(252, 92, 82, 255))
    save_img(bat, "assets/sprites/characters/bat_strip4.png")

    # Rock Crab strip (64x16, 4 frames)
    crab = Image.new("RGBA", (64, 16), (0, 0, 0, 0))
    dc = ImageDraw.Draw(crab)
    for f in range(4):
        ox = f * 16
        dy = -1 if f % 2 == 1 else 0
        # Legs
        for lx in [4, 6, 10, 12]:
            dc.line([(ox + lx, 11), (ox + lx + (-1 if lx < 8 else 1), 14 + dy)], fill=(64, 48, 42, 255))
        # Armored stone shell
        dc.ellipse([ox + 3, 4 + dy, ox + 13, 12 + dy], fill=(48, 44, 42, 255))
        dc.ellipse([ox + 4, 5 + dy, ox + 12, 11 + dy], fill=(122, 118, 112, 255))
        dc.arc([ox + 4, 5 + dy, ox + 12, 11 + dy], 180, 350, fill=(176, 172, 166, 255))
        dc.point([(ox + 6, 10 + dy), (ox + 10, 10 + dy)], fill=(252, 186, 62, 255))
    save_img(crab, "assets/sprites/characters/rock_crab_strip4.png")

    # Ghost strip (64x16, 4 frames)
    gh = Image.new("RGBA", (64, 16), (0, 0, 0, 0))
    dg = ImageDraw.Draw(gh)
    for f in range(4):
        ox = f * 16
        dy = int(round(math.sin(f * math.pi * 0.5)))
        dg.ellipse([ox + 4, 2 + dy, ox + 12, 11 + dy], fill=(168, 224, 246, 200))
        dg.polygon([(ox + 4, 7 + dy), (ox + 12, 7 + dy), (ox + 13, 14 + dy), (ox + 9, 12 + dy), (ox + 6, 14 + dy), (ox + 3, 13 + dy)], fill=(142, 206, 236, 185))
        dg.ellipse([ox + 6, 4 + dy, ox + 10, 8 + dy], fill=(226, 248, 255, 220))
        dg.rectangle([ox + 6, 6 + dy, ox + 7, 7 + dy], fill=(38, 62, 92, 240))
        dg.rectangle([ox + 9, 6 + dy, ox + 10, 7 + dy], fill=(38, 62, 92, 240))
    save_img(gh, "assets/sprites/characters/ghost_strip4.png")


def main() -> None:
    generate_fish_and_bait()
    generate_mining_and_equip()
    generate_crops()
    generate_machines_and_artisan()
    generate_buff_meals()
    generate_enemy_strips()
    print("P3 assets generated successfully!")


if __name__ == "__main__":
    main()
