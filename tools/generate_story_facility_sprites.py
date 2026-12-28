#!/usr/bin/env python3
"""Generate crisp pixel-art sprites (transparent RGBA PNG, pastoral oak outlines)
for all 17 Cozy Zone story public facilities and their branch variants under
assets/sprites/props/story/, replacing temporary ColorRect placeholders."""

import os
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, "assets", "sprites", "props", "story")
OUTLINE = (58, 36, 22, 255)
WOOD_DARK = (112, 70, 38, 255)
WOOD_MID = (158, 106, 58, 255)
WOOD_LIGHT = (206, 152, 88, 255)
WOOD_NEW = (224, 178, 108, 255)
CREAM = (248, 238, 212, 255)
CREAM_SHADE = (222, 206, 176, 255)
STONE_DARK = (96, 104, 114, 255)
STONE_MID = (138, 146, 154, 255)
STONE_LIGHT = (182, 188, 194, 255)
WATER_DEEP = (68, 134, 182, 255)
WATER_LIGHT = (134, 202, 232, 255)
RED_CLOTH = (194, 72, 66, 255)
RED_LIGHT = (228, 118, 108, 255)
LEAF_DARK = (54, 112, 58, 255)
LEAF_MID = (88, 158, 76, 255)
LEAF_LIGHT = (136, 198, 104, 255)
GOLD = (240, 196, 78, 255)
GOLD_SHADE = (196, 146, 48, 255)
COPPER = (212, 126, 68, 255)
BLUE_AWNING = (84, 128, 168, 255)
BLUE_AWNING_LT = (128, 170, 204, 255)
TERRACOTTA = (186, 98, 62, 255)


def new_img(w, h):
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    return img, ImageDraw.Draw(img)


def save(img, name):
    os.makedirs(OUT_DIR, exist_ok=True)
    path = os.path.join(OUT_DIR, name)
    img.save(path, "PNG")


def rect_outlined(d, box, fill, outline=OUTLINE):
    d.rectangle(box, fill=fill, outline=outline)


def make_all():
    # 1. bench_wood_patch.png (24x10)
    im, d = new_img(24, 10)
    rect_outlined(d, [1, 2, 22, 8], WOOD_NEW)
    d.line([2, 3, 21, 3], fill=(244, 208, 142, 255))
    d.rectangle([9, 3, 14, 7], fill=WOOD_LIGHT, outline=WOOD_DARK)
    for x in (4, 19):
        d.point((x, 5), fill=OUTLINE)
    save(im, "bench_wood_patch.png")

    # 2. bench_mei_cushion.png (24x10)
    im, d = new_img(24, 10)
    rect_outlined(d, [1, 1, 22, 8], RED_CLOTH)
    d.rectangle([2, 2, 21, 4], fill=RED_LIGHT)
    for x in (5, 11, 17):
        d.point((x, 4), fill=CREAM)
        d.point((x + 1, 5), fill=GOLD)
        d.point((x - 1, 5), fill=CREAM)
    save(im, "bench_mei_cushion.png")

    # 3. communal_table_stage1.png (48x26)
    im, d = new_img(48, 26)
    for lx in (6, 39):
        rect_outlined(d, [lx, 14, lx + 3, 23], WOOD_DARK)
    rect_outlined(d, [3, 6, 44, 16], WOOD_MID)
    d.line([4, 7, 43, 7], fill=WOOD_LIGHT)
    # Basket with veggies
    rect_outlined(d, [10, 3, 22, 11], WOOD_LIGHT)
    d.ellipse([12, 4, 16, 8], fill=COPPER)
    d.ellipse([16, 4, 20, 8], fill=LEAF_MID)
    # Menu paper
    rect_outlined(d, [28, 8, 37, 14], CREAM)
    d.line([30, 10, 35, 10], fill=WOOD_DARK)
    d.line([30, 12, 34, 12], fill=WOOD_DARK)
    save(im, "communal_table_stage1.png")

    # 4. communal_table_stage2.png (48x26)
    im, d = new_img(48, 26)
    for lx in (6, 39):
        rect_outlined(d, [lx, 15, lx + 3, 24], WOOD_DARK)
    rect_outlined(d, [2, 6, 45, 17], WOOD_MID)
    rect_outlined(d, [7, 7, 40, 16], CREAM)
    d.line([8, 8, 39, 8], fill=(255, 252, 240, 255))
    d.rectangle([8, 14, 39, 15], fill=CREAM_SHADE)
    # Soup pot in center
    rect_outlined(d, [20, 4, 27, 11], TERRACOTTA)
    d.rectangle([21, 5, 26, 7], fill=GOLD)
    d.point((22, 2), fill=(255, 255, 255, 190))
    d.point((25, 1), fill=(255, 255, 255, 190))
    # Bowls
    for bx in (11, 32):
        rect_outlined(d, [bx, 9, bx + 4, 13], CREAM_SHADE)
        d.line([bx + 1, 10, bx + 3, 10], fill=RED_CLOTH)
    save(im, "communal_table_stage2.png")

    # 5. table_tea_corner.png (16x14)
    im, d = new_img(16, 14)
    rect_outlined(d, [3, 5, 10, 11], TERRACOTTA)
    d.rectangle([4, 6, 9, 8], fill=COPPER)
    d.line([5, 3, 8, 3], fill=OUTLINE)
    d.point((6, 4), fill=TERRACOTTA)
    d.point((11, 7), fill=OUTLINE)
    rect_outlined(d, [11, 9, 14, 12], CREAM)
    d.point((6, 1), fill=(255, 255, 255, 180))
    save(im, "table_tea_corner.png")

    # 6. table_seed_swap.png (16x14)
    im, d = new_img(16, 14)
    rect_outlined(d, [1, 4, 14, 12], WOOD_MID)
    d.line([7, 5, 7, 11], fill=WOOD_DARK)
    rect_outlined(d, [3, 2, 6, 8], CREAM)
    d.point((4, 5), fill=LEAF_MID)
    rect_outlined(d, [9, 2, 12, 8], (238, 214, 168, 255))
    d.point((10, 5), fill=COPPER)
    save(im, "table_seed_swap.png")

    # 7. mei_guest_chair.png (14x18)
    im, d = new_img(14, 18)
    rect_outlined(d, [2, 2, 11, 10], WOOD_MID)
    d.rectangle([3, 3, 10, 5], fill=WOOD_LIGHT)
    rect_outlined(d, [1, 9, 12, 12], RED_CLOTH)
    rect_outlined(d, [2, 12, 4, 16], WOOD_DARK)
    rect_outlined(d, [9, 12, 11, 16], WOOD_DARK)
    save(im, "mei_guest_chair.png")

    # 8. hall_porch_restored.png (64x18)
    im, d = new_img(64, 18)
    rect_outlined(d, [2, 6, 61, 15], WOOD_MID)
    d.line([3, 7, 60, 7], fill=WOOD_LIGHT)
    d.line([3, 11, 60, 11], fill=WOOD_DARK)
    # Flower garland posts
    for px in (4, 56):
        rect_outlined(d, [px, 1, px + 3, 14], WOOD_DARK)
        d.ellipse([px - 1, 0, px + 4, 5], fill=LEAF_MID, outline=OUTLINE)
        d.point((px + 1, 2), fill=GOLD)
    save(im, "hall_porch_restored.png")

    # 9. hall_shared_album.png (22x22)
    im, d = new_img(22, 22)
    d.line([6, 15, 4, 20], fill=WOOD_DARK, width=2)
    d.line([15, 15, 17, 20], fill=WOOD_DARK, width=2)
    rect_outlined(d, [2, 3, 19, 16], WOOD_MID)
    rect_outlined(d, [4, 5, 17, 14], CREAM)
    d.rectangle([5, 6, 10, 10], fill=BLUE_AWNING_LT)
    d.rectangle([5, 10, 10, 13], fill=LEAF_MID)
    d.rectangle([12, 6, 16, 9], fill=GOLD)
    d.line([12, 11, 16, 11], fill=WOOD_DARK)
    d.line([12, 13, 15, 13], fill=WOOD_DARK)
    save(im, "hall_shared_album.png")

    # 10. summer_temp_awning.png (36x20)
    im, d = new_img(36, 20)
    for px in (3, 31):
        rect_outlined(d, [px, 6, px + 2, 18], WOOD_DARK)
    rect_outlined(d, [1, 2, 34, 11], BLUE_AWNING)
    for sx in range(4, 34, 8):
        d.rectangle([sx, 3, sx + 3, 10], fill=BLUE_AWNING_LT)
    save(im, "summer_temp_awning.png")

    # 11. summer_eaves_repaired.png (36x20)
    im, d = new_img(36, 20)
    for px in (3, 31):
        rect_outlined(d, [px, 7, px + 2, 18], WOOD_DARK)
    rect_outlined(d, [1, 2, 34, 10], TERRACOTTA)
    for y in (4, 7):
        d.line([2, y, 33, y], fill=WOOD_DARK)
    d.line([2, 3, 33, 3], fill=WOOD_NEW)
    save(im, "summer_eaves_repaired.png")

    # 12. summer_plank_walkway.png (48x12)
    im, d = new_img(48, 12)
    rect_outlined(d, [1, 2, 46, 9], WOOD_MID)
    for x in range(6, 44, 6):
        d.line([x, 3, x, 8], fill=WOOD_DARK)
        d.point((x - 2, 4), fill=WOOD_LIGHT)
    save(im, "summer_plank_walkway.png")

    # 13. summer_drainage_stone.png (48x12)
    im, d = new_img(48, 12)
    rect_outlined(d, [1, 1, 46, 10], STONE_MID)
    d.rectangle([2, 3, 45, 8], fill=WATER_DEEP)
    for x in range(5, 42, 9):
        d.line([x, 5, x + 4, 5], fill=WATER_LIGHT)
        d.line([x, 1, x, 2], fill=STONE_LIGHT)
    save(im, "summer_drainage_stone.png")

    # 14. station_pickup_cubbies.png (24x22)
    im, d = new_img(24, 22)
    rect_outlined(d, [2, 3, 21, 20], WOOD_MID)
    d.line([3, 4, 20, 4], fill=WOOD_LIGHT)
    for gy in (6, 12):
        for gx in (4, 10, 16):
            rect_outlined(d, [gx, gy, gx + 4, gy + 4], WOOD_DARK)
            if (gx + gy) % 4 == 0:
                d.rectangle([gx + 1, gy + 1, gx + 3, gy + 3], fill=CREAM)
    # Little red flag on right
    d.line([21, 1, 21, 6], fill=OUTLINE)
    d.rectangle([18, 1, 21, 3], fill=RED_CLOTH)
    save(im, "station_pickup_cubbies.png")

    # 15. zhoubo_duty_sign_rest.png (20x20)
    im, d = new_img(20, 20)
    rect_outlined(d, [8, 12, 11, 18], WOOD_DARK)
    rect_outlined(d, [2, 3, 17, 13], GOLD)
    d.rectangle([3, 4, 16, 6], fill=(255, 228, 132, 255))
    d.rectangle([5, 8, 14, 10], fill=CREAM)
    d.line([6, 9, 13, 9], fill=WOOD_DARK)
    save(im, "zhoubo_duty_sign_rest.png")

    # 16. trial_train_banner.png (42x18)
    im, d = new_img(42, 18)
    for px in (2, 38):
        rect_outlined(d, [px, 1, px + 1, 16], WOOD_DARK)
    rect_outlined(d, [3, 3, 38, 11], RED_CLOTH)
    d.rectangle([4, 4, 37, 6], fill=RED_LIGHT)
    d.rectangle([8, 6, 33, 9], fill=CREAM)
    for lx in (6, 15, 26, 35):
        d.ellipse([lx - 1, 11, lx + 1, 13], fill=GOLD)
    save(im, "trial_train_banner.png")

    # 17. florist_bed_blue_bell.png & florist_bed_sunset_daisy.png (32x18)
    for fname, petal, center in [
        ("florist_bed_blue_bell.png", (112, 168, 240, 255), (214, 236, 255, 255)),
        ("florist_bed_sunset_daisy.png", (242, 144, 72, 255), (255, 232, 118, 255)),
    ]:
        im, d = new_img(32, 18)
        rect_outlined(d, [1, 4, 30, 16], WOOD_MID)
        d.rectangle([3, 6, 28, 14], fill=(104, 68, 42, 255))
        for fx, fy in [(6, 9), (12, 8), (18, 10), (24, 8), (10, 12), (22, 12)]:
            d.ellipse([fx - 2, fy - 2, fx + 2, fy + 2], fill=LEAF_MID)
            d.ellipse([fx - 1, fy - 3, fx + 1, fy], fill=petal)
            d.point((fx, fy - 1), fill=center)
        save(im, fname)

    # 18. river_fish_board.png (22x22)
    im, d = new_img(22, 22)
    rect_outlined(d, [9, 13, 12, 20], WOOD_DARK)
    rect_outlined(d, [2, 3, 19, 14], WOOD_MID)
    rect_outlined(d, [4, 5, 17, 12], (52, 74, 88, 255))
    d.ellipse([7, 7, 14, 10], fill=WATER_LIGHT)
    d.polygon([(13, 8), (16, 6), (16, 11)], fill=WATER_LIGHT)
    d.point((8, 8), fill=OUTLINE)
    save(im, "river_fish_board.png")

    # 19. gulu_mushroom_stall.png (30x24)
    im, d = new_img(30, 24)
    rect_outlined(d, [4, 11, 25, 22], WOOD_MID)
    d.rectangle([6, 13, 23, 16], fill=WOOD_LIGHT)
    # Spotted mushroom canopy
    d.pieslice([1, 1, 28, 18], 180, 360, fill=RED_CLOTH, outline=OUTLINE)
    for sx, sy in [(8, 6), (15, 4), (21, 7)]:
        d.ellipse([sx - 1, sy - 1, sx + 1, sy + 1], fill=CREAM)
    # Little mushrooms on counter
    for mx in (9, 15, 20):
        d.rectangle([mx, 12, mx + 2, 13], fill=CREAM)
        d.ellipse([mx - 1, 9, mx + 3, 12], fill=WATER_LIGHT if mx == 15 else RED_LIGHT)
    save(im, "gulu_mushroom_stall.png")

    # 20. mine_safety_signs_neat.png & mine_safety_signs_arrow.png (24x20)
    for fname, arrow in [("mine_safety_signs_neat.png", False), ("mine_safety_signs_arrow.png", True)]:
        im, d = new_img(24, 20)
        rect_outlined(d, [10, 10, 13, 18], WOOD_DARK)
        rect_outlined(d, [2, 2, 21, 11], GOLD)
        d.line([3, 3, 20, 3], fill=(255, 234, 148, 255))
        if arrow:
            d.line([5, 6, 16, 6], fill=OUTLINE, width=2)
            d.polygon([(14, 3), (19, 6), (14, 9)], fill=OUTLINE)
        else:
            d.line([5, 5, 18, 5], fill=OUTLINE)
            d.line([5, 8, 15, 8], fill=OUTLINE)
        save(im, fname)

    # 21. ski_soup_hut.png (32x24)
    im, d = new_img(32, 24)
    rect_outlined(d, [3, 10, 28, 22], WOOD_MID)
    d.polygon([(1, 11), (15, 2), (30, 11)], fill=WOOD_DARK, outline=OUTLINE)
    d.line([3, 10, 15, 3], fill=CREAM)
    d.line([15, 3, 28, 10], fill=CREAM)
    # Hot soup cauldron
    rect_outlined(d, [11, 12, 20, 19], STONE_DARK)
    d.ellipse([12, 12, 19, 15], fill=COPPER)
    d.point((14, 9), fill=(255, 255, 255, 210))
    d.point((17, 7), fill=(255, 255, 255, 210))
    save(im, "ski_soup_hut.png")

    # 22. ski_gentle_flags.png (32x20)
    im, d = new_img(32, 20)
    for px, col in [(6, BLUE_AWNING_LT), (24, RED_LIGHT)]:
        d.line([px, 2, px, 18], fill=WOOD_DARK, width=2)
        d.polygon([(px + 1, 2), (px + 7, 5), (px + 1, 9)], fill=col, outline=OUTLINE)
    save(im, "ski_gentle_flags.png")

    # 23. aduan_hammer_display.png (18x18)
    im, d = new_img(18, 18)
    rect_outlined(d, [2, 10, 15, 16], WOOD_MID)
    d.line([5, 11, 13, 5], fill=WOOD_LIGHT, width=2)
    rect_outlined(d, [10, 2, 16, 7], COPPER)
    d.point((12, 3), fill=GOLD)
    save(im, "aduan_hammer_display.png")

    # 24. market_producer_sign.png (32x22)
    im, d = new_img(32, 22)
    for px in (6, 24):
        rect_outlined(d, [px, 12, px + 2, 20], WOOD_DARK)
    rect_outlined(d, [2, 2, 29, 13], WOOD_MID)
    rect_outlined(d, [4, 4, 27, 11], CREAM)
    for y, x2 in [(6, 24), (8, 20), (10, 22)]:
        d.line([6, y, x2, y], fill=WOOD_DARK)
    save(im, "market_producer_sign.png")

    print(f"Generated {len(os.listdir(OUT_DIR))} story facility sprites -> {OUT_DIR}")


if __name__ == "__main__":
    make_all()
