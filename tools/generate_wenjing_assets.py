"""Generate crisp pixel-art assets for Wenjing (文静):
- assets/sprites/characters/wenjing_sheet.png (192x256, 4x4 walk sheet)
- assets/ui/meal_milk_tea.png (32x32)
- assets/ui/items/wutong_bookmark.png (32x32)
- assets/ui/items/starlight_musicbox.png (32x32)
- assets/sprites/props/story/wenjing_wildflower_patch.png (36x22)
- assets/sprites/props/story/wenjing_starlight_lantern.png (20x36)
- assets/sprites/props/story/wenjing_memory_plaque.png (24x28)
"""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent


def ensure_dir(p: Path) -> Path:
    p.parent.mkdir(parents=True, exist_ok=True)
    return p


def build_wenjing_sheet() -> None:
    # 4 cols x 4 rows of 48x64 cells: down, up, left, right
    out = Image.new("RGBA", (192, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(out)

    # Palette (cute pastel cream-and-blush sundress, soft dark hair, blossom hairclip)
    OUTLINE = (58, 36, 30, 255)
    HAIR = (62, 42, 38, 255)
    HAIR_HI = (104, 72, 62, 255)
    SKIN = (255, 224, 198, 255)
    SKIN_SH = (238, 194, 166, 255)
    BLUSH = (250, 164, 168, 220)
    EYE = (52, 34, 34, 255)
    DRESS_TOP = (255, 244, 232, 255)
    DRESS_PINK = (248, 188, 198, 255)
    DRESS_SH = (224, 150, 166, 255)
    RIBBON = (218, 108, 128, 255)
    CLIP_PETAL = (255, 232, 238, 255)
    CLIP_CENTER = (250, 206, 98, 255)
    SHOE = (128, 78, 62, 255)

    def rect(cx, cy, x0, y0, x1, y1, color, ox=0, oy=0):
        d.rectangle([cx + x0 + ox, cy + y0 + oy, cx + x1 + ox, cy + y1 + oy], fill=color)

    def draw_char(col: int, row: int) -> None:
        ox = col * 48
        oy = row * 64
        # Walk bob and foot offset
        bob = -2 if col in (1, 3) else 0
        stride = -3 if col == 1 else (3 if col == 3 else 0)
        cx, cy = 24, 32 + bob

        # Soft ground shadow
        d.ellipse([ox + 13, oy + 54, ox + 35, oy + 61], fill=(40, 24, 20, 68))

        # Legs & shoes
        if row in (0, 1):
            lx = -5
            rx = 2
            l_off = max(0, -stride // 2) if col != 0 else 0
            r_off = max(0, stride // 2) if col != 0 else 0
            # Left leg + shoe
            rect(cx, cy, lx, 18, lx + 3, 24 - l_off, SKIN, ox, oy)
            rect(cx, cy, lx - 1, 24 - l_off, lx + 4, 27 - l_off, SHOE, ox, oy)
            # Right leg + shoe
            rect(cx, cy, rx, 18, rx + 3, 24 - r_off, SKIN, ox, oy)
            rect(cx, cy, rx - 1, 24 - r_off, rx + 4, 27 - r_off, SHOE, ox, oy)
        else:
            # Side view stride
            dir_s = -1 if row == 2 else 1
            rect(cx, cy, -2 - stride // 2, 18, 2 - stride // 2, 24, SKIN_SH, ox, oy)
            rect(cx, cy, -3 - stride // 2, 24, 3 - stride // 2, 27, SHOE, ox, oy)
            rect(cx, cy, -2 + stride // 2, 18, 2 + stride // 2, 24, SKIN, ox, oy)
            rect(cx, cy, -3 + stride // 2 + dir_s, 24, 3 + stride // 2 + dir_s, 27, SHOE, ox, oy)

        # Flowing skirt (bell shape)
        sway = -1 if col == 1 else (1 if col == 3 else 0)
        d.polygon(
            [
                (ox + cx - 8, oy + cy + 6),
                (ox + cx + 8, oy + cy + 6),
                (ox + cx + 13 + sway, oy + cy + 20),
                (ox + cx - 13 + sway, oy + cy + 20),
            ],
            fill=DRESS_PINK,
            outline=OUTLINE,
        )
        # Skirt pleats / hem highlight
        rect(cx, cy, -10 + sway, 17, 10 + sway, 19, DRESS_TOP, ox, oy)
        rect(cx, cy, -6 + sway, 10, -4 + sway, 17, DRESS_SH, ox, oy)
        rect(cx, cy, 4 + sway, 10, 6 + sway, 17, DRESS_SH, ox, oy)

        # Cream blouse torso
        d.rounded_rectangle([ox + cx - 7, oy + cy - 3, ox + cx + 7, oy + cy + 8], radius=2, fill=DRESS_TOP, outline=OUTLINE)
        # Waist ribbon
        rect(cx, cy, -6, 6, 6, 8, RIBBON, ox, oy)
        rect(cx, cy, -2, 5, 2, 9, RIBBON, ox, oy)

        # Arms
        if row in (0, 1):
            rect(cx, cy, -10, -1, -7, 8, SKIN, ox, oy)
            rect(cx, cy, 7, -1, 10, 8, SKIN, ox, oy)
            rect(cx, cy, -10, -2, -7, 2, DRESS_TOP, ox, oy)
            rect(cx, cy, 7, -2, 10, 2, DRESS_TOP, ox, oy)
        else:
            rect(cx, cy, -2, -1, 2, 8, SKIN, ox, oy)
            rect(cx, cy, -2, -2, 2, 2, DRESS_TOP, ox, oy)

        # Back hair flowing down shoulder
        d.rounded_rectangle([ox + cx - 13, oy + cy - 22, ox + cx + 13, oy + cy + 1], radius=6, fill=HAIR, outline=OUTLINE)
        # Hair highlight band
        rect(cx, cy, -9, -20, 9, -17, HAIR_HI, ox, oy)

        # Head / face
        if row == 1:
            # Facing up: full hair back with tiny ribbon & hairclip visible
            d.rounded_rectangle([ox + cx - 12, oy + cy - 21, ox + cx + 12, oy + cy - 1], radius=5, fill=HAIR, outline=OUTLINE)
            rect(cx, cy, -7, -18, 7, -15, HAIR_HI, ox, oy)
            rect(cx, cy, 4, -14, 8, -10, CLIP_PETAL, ox, oy)
            rect(cx, cy, 5, -13, 7, -11, CLIP_CENTER, ox, oy)
        elif row == 0:
            # Front view
            d.rounded_rectangle([ox + cx - 10, oy + cy - 17, ox + cx + 10, oy + cy - 1], radius=5, fill=SKIN, outline=OUTLINE)
            # Bangs
            d.rectangle([ox + cx - 11, oy + cy - 21, ox + cx + 11, oy + cy - 13], fill=HAIR)
            rect(cx, cy, -9, -13, -6, -11, HAIR, ox, oy)
            rect(cx, cy, -2, -13, 2, -11, HAIR, ox, oy)
            rect(cx, cy, 6, -13, 9, -11, HAIR, ox, oy)
            # Eyes & blush
            rect(cx, cy, -6, -10, -4, -7, EYE, ox, oy)
            rect(cx, cy, 4, -10, 6, -7, EYE, ox, oy)
            rect(cx, cy, -6, -10, -5, -9, (255, 255, 255, 255), ox, oy)
            rect(cx, cy, 4, -10, 5, -9, (255, 255, 255, 255), ox, oy)
            rect(cx, cy, -8, -6, -5, -4, BLUSH, ox, oy)
            rect(cx, cy, 5, -6, 8, -4, BLUSH, ox, oy)
            # Tiny smile
            rect(cx, cy, -2, -4, 2, -3, (198, 108, 104, 255), ox, oy)
            # Blossom hairclip on her left side (viewer's right)
            rect(cx, cy, 5, -18, 9, -14, CLIP_PETAL, ox, oy)
            rect(cx, cy, 6, -17, 8, -15, CLIP_CENTER, ox, oy)
        else:
            # Left (row=2) / Right (row=3)
            facing = -1 if row == 2 else 1
            d.rounded_rectangle([ox + cx - 9, oy + cy - 17, ox + cx + 9, oy + cy - 1], radius=5, fill=SKIN, outline=OUTLINE)
            # Hair cap behind head
            if facing == -1:
                d.rectangle([ox + cx - 2, oy + cy - 21, ox + cx + 11, oy + cy - 2], fill=HAIR)
                d.rectangle([ox + cx - 9, oy + cy - 21, ox + cx + 6, oy + cy - 14], fill=HAIR)
                rect(cx, cy, -6, -10, -4, -7, EYE, ox, oy)
                rect(cx, cy, -6, -10, -5, -9, (255, 255, 255, 255), ox, oy)
                rect(cx, cy, -7, -6, -4, -4, BLUSH, ox, oy)
                rect(cx, cy, 1, -18, 5, -14, CLIP_PETAL, ox, oy)
                rect(cx, cy, 2, -17, 4, -15, CLIP_CENTER, ox, oy)
            else:
                d.rectangle([ox + cx - 11, oy + cy - 21, ox + cx + 2, oy + cy - 2], fill=HAIR)
                d.rectangle([ox + cx - 6, oy + cy - 21, ox + cx + 9, oy + cy - 14], fill=HAIR)
                rect(cx, cy, 4, -10, 6, -7, EYE, ox, oy)
                rect(cx, cy, 5, -10, 6, -9, (255, 255, 255, 255), ox, oy)
                rect(cx, cy, 4, -6, 7, -4, BLUSH, ox, oy)
                rect(cx, cy, -5, -18, -1, -14, CLIP_PETAL, ox, oy)
                rect(cx, cy, -4, -17, -2, -15, CLIP_CENTER, ox, oy)

    for row in range(4):
        for col in range(4):
            draw_char(col, row)

    out.save(ensure_dir(ROOT / "assets/sprites/characters/wenjing_sheet.png"))
    print("saved wenjing_sheet.png", out.size)


def build_milk_tea_icon() -> None:
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    OUT = (72, 42, 28, 255)
    # Straw
    d.polygon([(17, 2), (21, 2), (18, 12), (14, 12)], fill=(238, 152, 168, 255), outline=OUT)
    # Cup body
    d.polygon([(8, 10), (24, 10), (21, 28), (11, 28)], fill=(242, 206, 162, 255), outline=OUT)
    # Milk foam cap
    d.rounded_rectangle([7, 8, 25, 13], radius=2, fill=(255, 248, 236, 255), outline=OUT)
    # Tea gradient band
    d.polygon([(10, 15), (22, 15), (20, 26), (12, 26)], fill=(208, 146, 98, 255))
    # Pearls (boba)
    for (px, py) in [(13, 24), (16, 25), (19, 24), (15, 22), (18, 22)]:
        d.ellipse([px - 1, py - 1, px + 1, py + 1], fill=(58, 34, 28, 255))
    # Tiny osmanthus petals on foam
    for (fx, fy) in [(11, 10), (14, 11), (20, 10)]:
        d.rectangle([fx, fy, fx + 1, fy + 1], fill=(250, 198, 72, 255))
    # Specular highlight
    d.line([(10, 14), (12, 24)], fill=(255, 242, 220, 180), width=1)
    im.save(ensure_dir(ROOT / "assets/ui/meal_milk_tea.png"))
    print("saved meal_milk_tea.png")


def build_wutong_bookmark_icon() -> None:
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    OUT = (78, 44, 22, 255)
    # Crimson silk ribbon at bottom
    d.polygon([(14, 21), (18, 21), (20, 30), (16, 27), (12, 30)], fill=(214, 86, 94, 255), outline=OUT)
    # Golden sycamore (wutong) leaf shape
    leaf = [(16, 4), (19, 10), (26, 9), (22, 15), (27, 19), (20, 21), (16, 24), (12, 21), (5, 19), (10, 15), (6, 9), (13, 10)]
    d.polygon(leaf, fill=(238, 174, 64, 255), outline=OUT)
    # Leaf veins
    d.line([(16, 7), (16, 22)], fill=(158, 92, 32, 255), width=1)
    d.line([(16, 15), (10, 11)], fill=(158, 92, 32, 255), width=1)
    d.line([(16, 15), (22, 11)], fill=(158, 92, 32, 255), width=1)
    d.line([(16, 18), (9, 18)], fill=(158, 92, 32, 255), width=1)
    d.line([(16, 18), (23, 18)], fill=(158, 92, 32, 255), width=1)
    # Tiny warm highlight
    d.rectangle([15, 6, 16, 9], fill=(255, 228, 146, 255))
    im.save(ensure_dir(ROOT / "assets/ui/items/wutong_bookmark.png"))
    print("saved wutong_bookmark.png")


def build_starlight_musicbox_icon() -> None:
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    OUT = (58, 36, 26, 255)
    # Open lid behind
    d.polygon([(6, 12), (24, 12), (27, 6), (9, 6)], fill=(138, 86, 56, 255), outline=OUT)
    d.polygon([(10, 11), (23, 11), (25, 7), (12, 7)], fill=(72, 78, 132, 255))
    # Tiny star inside lid
    d.rectangle([17, 8, 19, 10], fill=(255, 228, 118, 255))
    # Box body
    d.rounded_rectangle([6, 12, 25, 26], radius=2, fill=(176, 112, 68, 255), outline=OUT)
    d.rectangle([8, 14, 23, 18], fill=(214, 148, 92, 255))
    # Golden clasp & star emblem
    d.rectangle([14, 16, 17, 20], fill=(250, 208, 92, 255), outline=OUT)
    # Side winding key
    d.line([(25, 19), (29, 19)], fill=(238, 196, 86, 255), width=2)
    d.ellipse([27, 16, 30, 22], fill=(250, 214, 106, 255), outline=OUT)
    im.save(ensure_dir(ROOT / "assets/ui/items/starlight_musicbox.png"))
    print("saved starlight_musicbox.png")


def build_starlight_props() -> None:
    # 1. Wildflower patch (36x22)
    wf = Image.new("RGBA", (36, 22), (0, 0, 0, 0))
    d = ImageDraw.Draw(wf)
    d.ellipse([2, 10, 34, 21], fill=(64, 112, 62, 230))
    d.ellipse([5, 12, 31, 20], fill=(88, 142, 76, 255))
    flowers = [
        (8, 12, (255, 214, 226, 255)),
        (14, 9, (255, 246, 212, 255)),
        (20, 12, (196, 222, 255, 255)),
        (26, 10, (255, 196, 214, 255)),
        (12, 15, (255, 238, 146, 255)),
        (23, 15, (255, 248, 236, 255)),
    ]
    for (fx, fy, col) in flowers:
        d.ellipse([fx - 3, fy - 3, fx + 3, fy + 3], fill=col)
        d.rectangle([fx - 1, fy - 1, fx + 1, fy + 1], fill=(246, 192, 68, 255))
    wf.save(ensure_dir(ROOT / "assets/sprites/props/story/wenjing_wildflower_patch.png"))

    # 2. Warm starlight lantern post (20x36)
    lt = Image.new("RGBA", (20, 36), (0, 0, 0, 0))
    d = ImageDraw.Draw(lt)
    # Soft glow halo
    d.ellipse([0, 2, 19, 21], fill=(255, 224, 122, 68))
    d.ellipse([3, 5, 16, 18], fill=(255, 232, 148, 108))
    # Wooden post & base
    d.rectangle([8, 6, 11, 32], fill=(116, 76, 48, 255), outline=(58, 36, 24, 255))
    d.rounded_rectangle([5, 30, 14, 34], radius=1, fill=(142, 96, 62, 255), outline=(58, 36, 24, 255))
    # Crossbar
    d.rectangle([4, 6, 15, 8], fill=(116, 76, 48, 255), outline=(58, 36, 24, 255))
    # Glowing lantern
    d.rounded_rectangle([6, 9, 13, 17], radius=2, fill=(255, 230, 138, 255), outline=(72, 46, 28, 255))
    d.rectangle([8, 11, 11, 15], fill=(255, 250, 216, 255))
    lt.save(ensure_dir(ROOT / "assets/sprites/props/story/wenjing_starlight_lantern.png"))

    # 3. Keepsake wooden memory plaque (24x28)
    pq = Image.new("RGBA", (24, 28), (0, 0, 0, 0))
    d = ImageDraw.Draw(pq)
    d.ellipse([5, 21, 19, 27], fill=(40, 24, 20, 72))
    d.rectangle([10, 15, 13, 24], fill=(116, 76, 48, 255), outline=(58, 36, 24, 255))
    d.rounded_rectangle([3, 4, 20, 16], radius=2, fill=(214, 162, 108, 255), outline=(64, 38, 24, 255))
    d.rectangle([5, 6, 18, 14], fill=(246, 224, 188, 255))
    # Engraved golden star + tiny lines
    d.rectangle([10, 8, 13, 11], fill=(242, 188, 66, 255))
    d.line([(7, 13), (16, 13)], fill=(146, 98, 62, 255), width=1)
    pq.save(ensure_dir(ROOT / "assets/sprites/props/story/wenjing_memory_plaque.png"))
    print("saved 3 Starlight Hill props")


if __name__ == "__main__":
    build_wenjing_sheet()
    build_milk_tea_icon()
    build_wutong_bookmark_icon()
    build_starlight_musicbox_icon()
    build_starlight_props()
