"""Import the complete Cozy Zone asset set from all four user-provided asset sources.

Reads only the four fixed paths in C:/Users/admin/Desktop/素材; no runtime dependency.
Re-runnable: every output is deterministically overwritten in place.
"""

from __future__ import annotations

import io
import struct
import sys
import zipfile
import zlib
from pathlib import Path

from PIL import Image

SOURCE_ZIP = Path(r"C:/Users/admin/Desktop/素材/Sunnyside_World_ASSET_PACK_V2.1.zip")
SOURCE_ASEPRITE = Path(
    r"C:/Users/admin/Desktop/素材/sunnyside_world_chatacter_anim_human_v1.0.aseprite"
)
SOURCE_CITY_ZIP = Path(r"C:/Users/admin/Desktop/素材/kenney_tiny-city.zip")
SOURCE_SKI_ZIP = Path(r"C:/Users/admin/Desktop/素材/kenney_tiny-ski.zip")

ASSET_ROOT = "Sunnyside_World_ASSET_PACK_V2.1/Sunnyside_World_Assets/"
PROJECT_ROOT = Path(__file__).resolve().parent.parent

ALL_CROPS = (
    "carrot",
    "cabbage",
    "pumpkin",
    "sunflower",
    "beetroot",
    "cauliflower",
    "kale",
    "parsnip",
    "potato",
    "radish",
    "wheat",
)

# Straight 1:1 copies from Sunnyside ZIP: zip member -> project path
COPY_MAP: list[tuple[str, str]] = []
for _crop in ALL_CROPS:
    for _stage in range(6):
        COPY_MAP.append(
            (
                f"Elements/Crops/{_crop}_{_stage:02d}.png",
                f"assets/sprites/crops/{_crop}_{_stage:02d}.png",
            )
        )

COPY_MAP += [
    # Soil states
    ("Elements/Crops/soil_00.png", "assets/sprites/farm/soil.png"),
    ("Elements/Crops/soil_01.png", "assets/sprites/farm/soil_planted.png"),
    ("Elements/Crops/soil_03.png", "assets/sprites/farm/soil_wet.png"),
    ("Elements/Crops/soil_04.png", "assets/sprites/farm/soil_wet_alt.png"),
    # Produce icons
    ("Elements/Crops/egg.png", "assets/sprites/items/egg.png"),
    ("Elements/Crops/milk.png", "assets/sprites/items/milk.png"),
    ("Elements/Crops/fish.png", "assets/sprites/items/fish.png"),
    ("Elements/Crops/wood.png", "assets/sprites/items/wood.png"),
    ("Elements/Crops/rock.png", "assets/sprites/items/rock.png"),
    # Animals
    ("Elements/Animals/spr_deco_chicken_01_strip4.png", "assets/sprites/animals/chicken.png"),
    ("Elements/Animals/spr_deco_cow_strip4.png", "assets/sprites/animals/cow.png"),
    ("Elements/Animals/spr_deco_sheep_01_strip4.png", "assets/sprites/animals/sheep.png"),
    ("Elements/Animals/spr_deco_duck_01_strip4.png", "assets/sprites/animals/duck.png"),
    ("Elements/Animals/spr_deco_pig_01_strip4.png", "assets/sprites/animals/pig.png"),
    ("Elements/Animals/spr_deco_bird_01_strip4.png", "assets/sprites/animals/bird.png"),
    ("Elements/Animals/spr_deco_blinking_strip12.png", "assets/sprites/animals/blinking.png"),
    # Boat & windmill sails
    ("Elements/Other/spr_deco_coracle_land.png", "assets/sprites/props/sunnyside/coracle_land.png"),
    ("Elements/Other/spr_deco_coracle_strip4.png", "assets/sprites/props/sunnyside/coracle_water_strip4.png"),
    (
        "Elements/Other/spr_deco_windmill_withshadow_strip9.png",
        "assets/sprites/props/sunnyside/windmill_sails_strip9.png",
    ),
    # Plants
    ("Elements/Plants/spr_deco_mushroom_blue_01_strip4.png", "assets/sprites/plants/mushroom_blue_01.png"),
    ("Elements/Plants/spr_deco_mushroom_blue_02_strip4.png", "assets/sprites/plants/mushroom_blue_02.png"),
    ("Elements/Plants/spr_deco_mushroom_blue_03_strip4.png", "assets/sprites/plants/mushroom_blue_03.png"),
    ("Elements/Plants/spr_deco_mushroom_red_01_strip4.png", "assets/sprites/plants/mushroom_red_01.png"),
    ("Elements/Plants/spr_deco_tree_01_strip4.png", "assets/sprites/plants/tree_01_strip4.png"),
    ("Elements/Plants/spr_deco_tree_02_strip4.png", "assets/sprites/plants/tree_02_strip4.png"),
    # VFX
    ("Elements/VFX/Chimney Smoke/chimneysmoke_01_strip30.png", "assets/sprites/vfx/chimney_smoke_01_strip30.png"),
    ("Elements/VFX/Chimney Smoke/chimneysmoke_02_strip30.png", "assets/sprites/vfx/chimney_smoke_02_strip30.png"),
    ("Elements/VFX/Fire/spr_deco_fire_01_strip4.png", "assets/sprites/vfx/fire_01_strip4.png"),
    ("Elements/VFX/Fire/spr_deco_fire_02_strip4.png", "assets/sprites/vfx/fire_02_strip4.png"),
    ("Elements/VFX/Glint/spr_deco_glint_01_strip6.png", "assets/sprites/vfx/glint_01_strip6.png"),
    ("Elements/VFX/Glint/spr_deco_glint_02_strip4.png", "assets/sprites/vfx/glint_02_strip4.png"),
    # Tools & UI icons
    ("Elements/Crops/seeds_generic.png", "assets/ui/tools/seed.png"),
    ("UI/basket.png", "assets/ui/tools/harvest.png"),
    ("UI/axe.png", "assets/ui/tools/axe.png"),
    ("UI/pickaxe.png", "assets/ui/tools/pickaxe.png"),
    ("UI/shovel.png", "assets/ui/tools/shovel.png"),
    ("UI/hammer.png", "assets/ui/tools/hammer.png"),
    ("UI/rod.png", "assets/ui/tools/rod.png"),
    ("UI/sword.png", "assets/ui/tools/sword.png"),
    ("UI/plant.png", "assets/ui/tools/plant.png"),
    ("UI/search.png", "assets/ui/tools/search.png"),
    ("UI/sandtimer.png", "assets/ui/tools/sandtimer.png"),
    ("UI/stopwatch.png", "assets/ui/tools/stopwatch.png"),
    # Sunnyside UI chrome
    ("UI/itemdisc_01.png", "assets/ui/sunnyside/itemdisc_01.png"),
    ("UI/itemdisc_02.png", "assets/ui/sunnyside/itemdisc_02.png"),
    ("UI/confirm.png", "assets/ui/sunnyside/confirm.png"),
    ("UI/cancel.png", "assets/ui/sunnyside/cancel.png"),
    ("UI/indicator.png", "assets/ui/sunnyside/indicator.png"),
    ("UI/arrow_left.png", "assets/ui/sunnyside/arrow_left.png"),
    ("UI/arrow_right.png", "assets/ui/sunnyside/arrow_right.png"),
    ("UI/arrow_up.png", "assets/ui/sunnyside/arrow_up.png"),
    # Goblin (spr_idle_strip9.png is 768x64 = 8 frames of 96x64)
    ("Characters/Goblin/PNG/spr_idle_strip9.png", "assets/sprites/characters/goblin_idle_strip8.png"),
    ("Characters/Goblin/PNG/spr_walk_strip8.png", "assets/sprites/characters/goblin_walk_strip8.png"),
    ("Characters/Goblin/PNG/spr_dig_strip13.png", "assets/sprites/characters/goblin_dig_strip13.png"),
    # Skeleton
    ("Characters/Skeleton/PNG/skeleton_idle_strip6.png", "assets/sprites/characters/skeleton_idle_strip6.png"),
    ("Characters/Skeleton/PNG/skeleton_walk_strip8.png", "assets/sprites/characters/skeleton_walk_strip8.png"),
    ("Characters/Skeleton/PNG/skeleton_attack_strip7.png", "assets/sprites/characters/skeleton_attack_strip7.png"),
    ("Characters/Skeleton/PNG/skeleton_hurt_strip7.png", "assets/sprites/characters/skeleton_hurt_strip7.png"),
]

for _idx in range(7):
    COPY_MAP.append((f"UI/greenbar_{_idx:02d}.png", f"assets/ui/sunnyside/bars/greenbar_{_idx:02d}.png"))
    COPY_MAP.append((f"UI/redbar_{_idx:02d}.png", f"assets/ui/sunnyside/bars/redbar_{_idx:02d}.png"))
for _idx in range(6):
    COPY_MAP.append((f"UI/bluebar_{_idx:02d}.png", f"assets/ui/sunnyside/bars/bluebar_{_idx:02d}.png"))
for _expr in ("love", "chat", "working", "alerted", "confused", "stress", "attack"):
    COPY_MAP.append((f"UI/expression_{_expr}.png", f"assets/ui/sunnyside/emotes/expression_{_expr}.png"))
for _idx in range(1, 5):
    COPY_MAP.append((f"UI/happiness_{_idx:02d}.png", f"assets/ui/sunnyside/emotes/happiness_{_idx:02d}.png"))

SUNNYSIDE_16PX_CROPS: list[tuple[tuple[int, int, int, int], str]] = [
    # Props & veins
    ((592, 288, 624, 304), "assets/sprites/props/sunnyside/anvil.png"),
    ((624, 272, 656, 304), "assets/sprites/props/sunnyside/furnace.png"),
    ((592, 272, 624, 288), "assets/sprites/props/sunnyside/water_trough.png"),
    ((640, 304, 672, 352), "assets/sprites/props/sunnyside/well_roofed.png"),
    ((592, 336, 624, 368), "assets/sprites/props/sunnyside/campfire_ring.png"),
    ((704, 288, 736, 352), "assets/sprites/props/sunnyside/hero_statue.png"),
    ((720, 32, 768, 80), "assets/sprites/props/sunnyside/mine_entrance.png"),
    ((704, 96, 720, 128), "assets/sprites/props/sunnyside/minecart.png"),
    ((576, 480, 592, 496), "assets/sprites/props/sunnyside/chest_closed.png"),
    ((608, 480, 624, 496), "assets/sprites/props/sunnyside/chest_open.png"),
    ((496, 80, 512, 96), "assets/sprites/props/sunnyside/tree_stump.png"),
    ((784, 48, 816, 80), "assets/sprites/props/sunnyside/apple_bush.png"),
    ((784, 336, 816, 368), "assets/sprites/props/sunnyside/vein_stone.png"),
    ((784, 368, 816, 400), "assets/sprites/props/sunnyside/vein_iron.png"),
    ((784, 400, 816, 432), "assets/sprites/props/sunnyside/vein_crystal.png"),
    ((784, 432, 816, 464), "assets/sprites/props/sunnyside/vein_gold.png"),
    ((960, 304, 992, 320), "assets/sprites/props/sunnyside/crab_strip2.png"),
    ((816, 96, 848, 128), "assets/sprites/props/sunnyside/tree_spruce.png"),
    ((832, 64, 848, 96), "assets/sprites/props/sunnyside/tree_sapling.png"),
    ((816, 336, 848, 368), "assets/sprites/props/sunnyside/boulder_med.png"),
    ((848, 336, 880, 368), "assets/sprites/props/sunnyside/rubble_stone.png"),
    ((816, 368, 848, 400), "assets/sprites/props/sunnyside/iron_boulder.png"),
    ((848, 368, 880, 400), "assets/sprites/props/sunnyside/iron_rubble.png"),
    ((464, 80, 480, 96), "assets/sprites/props/sunnyside/stone_ruin_pillar.png"),
    ((784, 16, 816, 48), "assets/sprites/props/sunnyside/round_shrub.png"),
    ((464, 16, 480, 32), "assets/sprites/props/sunnyside/bramble_bush.png"),
    # Item icons
    ((640, 480, 656, 496), "assets/sprites/items/gold_coins.png"),
    ((880, 384, 896, 400), "assets/sprites/items/iron_ore.png"),
    ((880, 416, 896, 432), "assets/sprites/items/crystal_gem.png"),
    ((880, 448, 896, 464), "assets/sprites/items/gold_ore.png"),
    ((544, 48, 560, 64), "assets/sprites/items/fried_egg.png"),
    ((800, 160, 816, 176), "assets/sprites/items/wool.png"),
    ((928, 304, 944, 320), "assets/sprites/items/starfish.png"),
    ((944, 304, 960, 320), "assets/sprites/items/seashell.png"),
    # Interior furniture & building materials
    ((624, 528, 640, 560), "assets/sprites/interior/bed_red.png"),
    ((672, 528, 704, 560), "assets/sprites/interior/bookshelf.png"),
    ((736, 528, 752, 560), "assets/sprites/interior/wardrobe.png"),
    ((640, 560, 688, 608), "assets/sprites/interior/rug_crimson.png"),
    ((800, 560, 832, 608), "assets/sprites/interior/dining_table.png"),
    ((800, 528, 816, 560), "assets/sprites/interior/wood_chair.png"),
    ((816, 512, 832, 528), "assets/sprites/interior/potted_sunflower.png"),
    ((864, 528, 880, 544), "assets/sprites/interior/wall_painting.png"),
    ((592, 400, 608, 416), "assets/sprites/interior/floor_wood.png"),
    ((608, 400, 640, 432), "assets/sprites/interior/wall_wood_window.png"),
    ((576, 400, 608, 432), "assets/sprites/interior/wall_wood_plain.png"),
]
# Sunnyside animation canvases are 96x64; the character lives in a fixed window so
# head/feet never jitter between frames (no per-frame bbox recentering).
FRAME_RECT = (24, 2, 72, 50)
FRAME_W = FRAME_RECT[2] - FRAME_RECT[0]
FRAME_H = FRAME_RECT[3] - FRAME_RECT[1]

PORTRAIT_SIZE = 128
PORTRAIT_INNER = 120
PORTRAIT_BG = (250, 242, 226, 255)  # #FAF2E2
PORTRAIT_BORDER = (122, 78, 50, 255)  # #7A4E32
PORTRAIT_BORDER_W = 3

WATER_FRAME_INDEX = 1


def fail(message: str) -> None:
    print(f"import_sunnyside_assets: {message}", file=sys.stderr)
    sys.exit(1)


def read_member(archive: zipfile.ZipFile, member: str) -> bytes:
    path = ASSET_ROOT + member
    try:
        return archive.read(path)
    except KeyError:
        fail(f"missing archive member: {path}")


def load_layer(archive: zipfile.ZipFile, member: str) -> Image.Image:
    data = read_member(archive, member)
    try:
        image = Image.open(io.BytesIO(data))
        image.load()
    except OSError as exc:
        fail(f"cannot decode {ASSET_ROOT + member}: {exc}")
    return image.convert("RGBA")


def strip_frames(image: Image.Image, frame_count: int, member: str) -> list[Image.Image]:
    if image.width % frame_count != 0:
        fail(
            f"{member}: width {image.width} not divisible by {frame_count} frames"
        )
    frame_w = image.width // frame_count
    return [
        image.crop((i * frame_w, 0, (i + 1) * frame_w, image.height))
        for i in range(frame_count)
    ]


def write_png(image: Image.Image, rel_path: str) -> None:
    out_path = PROJECT_ROOT / rel_path
    out_path.parent.mkdir(parents=True, exist_ok=True)
    image.save(out_path, format="PNG", optimize=False)
    print(f"  {rel_path}  {image.width}x{image.height}  {image.mode}")


def copy_rgba(archive: zipfile.ZipFile, member: str, rel_path: str) -> None:
    data = read_member(archive, member)
    try:
        image = Image.open(io.BytesIO(data))
        image.load()
    except OSError as exc:
        fail(f"cannot decode {ASSET_ROOT + member}: {exc}")
    if image.mode != "RGBA":
        fail(f"{ASSET_ROOT + member}: expected RGBA source, got {image.mode}")
    out_path = PROJECT_ROOT / rel_path
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_bytes(data)
    print(f"  {rel_path}  {image.width}x{image.height}  {image.mode}")


def build_farmer_strip(
    archive: zipfile.ZipFile, layers: list[str], frame_count: int, rel_path: str
) -> None:
    frames_per_layer = [
        strip_frames(load_layer(archive, member), frame_count, member)
        for member in layers
    ]
    out = Image.new("RGBA", (FRAME_W * frame_count, FRAME_H), (0, 0, 0, 0))
    for i in range(frame_count):
        frame = Image.new("RGBA", (FRAME_W, FRAME_H), (0, 0, 0, 0))
        for frames in frames_per_layer:
            frame.alpha_composite(frames[i].crop(FRAME_RECT))
        out.paste(frame, (i * FRAME_W, 0))
    write_png(out, rel_path)


def build_water_icon(archive: zipfile.ZipFile) -> None:
    member = "Characters/Human/WATERING/tools_watering_strip5.png"
    frames = strip_frames(load_layer(archive, member), 5, member)
    union = None
    for frame in frames:
        box = frame.getbbox()
        if box is None:
            continue
        if union is None:
            union = list(box)
        else:
            union = [
                min(union[0], box[0]),
                min(union[1], box[1]),
                max(union[2], box[2]),
                max(union[3], box[3]),
            ]
    if union is None:
        fail(f"{ASSET_ROOT + member}: no opaque pixels in watering tool strip")
    icon = frames[WATER_FRAME_INDEX].crop(tuple(union))
    write_png(icon, "assets/ui/tools/water.png")


def make_portrait_frame(inner_img: Image.Image) -> Image.Image:
    portrait = Image.new("RGBA", (PORTRAIT_SIZE, PORTRAIT_SIZE), PORTRAIT_BG)
    border = PORTRAIT_SIZE - 1
    for offset in range(PORTRAIT_BORDER_W):
        color = PORTRAIT_BORDER
        portrait.paste(color, (offset, offset, PORTRAIT_SIZE - offset, offset + 1))
        portrait.paste(
            color, (offset, border - offset, PORTRAIT_SIZE - offset, border - offset + 1)
        )
        portrait.paste(color, (offset, offset, offset + 1, PORTRAIT_SIZE - offset))
        portrait.paste(
            color, (border - offset, offset, border - offset + 1, PORTRAIT_SIZE - offset)
        )
    ox = (PORTRAIT_SIZE - inner_img.width) // 2
    oy = (PORTRAIT_SIZE - inner_img.height) // 2
    portrait.alpha_composite(inner_img, (ox, oy))
    return portrait


def build_portrait(farmer_idle: Image.Image) -> None:
    first_frame = farmer_idle.crop((0, 0, FRAME_W, FRAME_H))
    big = first_frame.resize((PORTRAIT_INNER, PORTRAIT_INNER), Image.NEAREST)
    write_png(make_portrait_frame(big), "assets/sprites/characters/farmer_portrait.png")


def build_portrait_from_96x64(strip_img: Image.Image, rel_path: str) -> None:
    first_window = strip_img.crop(FRAME_RECT)
    big = first_window.resize((PORTRAIT_INNER, PORTRAIT_INNER), Image.NEAREST)
    write_png(make_portrait_frame(big), rel_path)


def build_portrait_from_16x16(tile_img: Image.Image, rel_path: str) -> None:
    big = tile_img.crop((0, 0, 16, 16)).resize((80, 80), Image.NEAREST)
    write_png(make_portrait_frame(big), rel_path)


def build_full_canvas_strip(
    archive: zipfile.ZipFile, layers: list[str], frame_count: int, rel_path: str
) -> Image.Image:
    frames_per_layer = [
        strip_frames(load_layer(archive, member), frame_count, member)
        for member in layers
    ]
    w = 96 * frame_count
    out = Image.new("RGBA", (w, 64), (0, 0, 0, 0))
    for i in range(frame_count):
        frame = Image.new("RGBA", (96, 64), (0, 0, 0, 0))
        for frames in frames_per_layer:
            frame.alpha_composite(frames[i])
        out.paste(frame, (i * 96, 0))
    write_png(out, rel_path)
    return out


def build_shipping_crate(archive: zipfile.ZipFile) -> None:
    base = load_layer(archive, "Elements/Crops/crate_base.png")
    top = load_layer(archive, "Elements/Crops/crate_top.png")
    out = Image.new("RGBA", (16, 22), (0, 0, 0, 0))
    out.paste(base, (0, 6))
    out.alpha_composite(top, (0, 0))
    write_png(out, "assets/sprites/farm/shipping_crate.png")


def build_mushroom_icons(archive: zipfile.ZipFile) -> None:
    blue = load_layer(archive, "Elements/Plants/spr_deco_mushroom_blue_01_strip4.png")
    red = load_layer(archive, "Elements/Plants/spr_deco_mushroom_red_01_strip4.png")
    write_png(blue.crop((0, 0, 16, 16)), "assets/sprites/items/mushroom_blue.png")
    write_png(red.crop((0, 0, 16, 16)), "assets/sprites/items/mushroom_red.png")


def build_tileset_crops(archive: zipfile.ZipFile) -> None:
    ts16 = load_layer(archive, "Tileset/spr_tileset_sunnysideworld_16px.png")
    for rect, rel_path in SUNNYSIDE_16PX_CROPS:
        write_png(ts16.crop(rect), rel_path)

    apple_bush = ts16.crop((784, 48, 816, 80))
    write_png(apple_bush.resize((16, 16), Image.NEAREST), "assets/sprites/items/apple_berry.png")

    # Stitch 64x32 sunnyside_interior.png tileset
    floor_wood = ts16.crop((592, 400, 608, 416))
    wall_plain = ts16.crop((576, 400, 608, 432))
    wall_win = ts16.crop((608, 400, 640, 432))
    interior_ts = Image.new("RGBA", (64, 32), (0, 0, 0, 0))
    interior_ts.paste(floor_wood, (0, 0))
    interior_ts.paste(floor_wood, (0, 16))
    interior_ts.paste(wall_plain.crop((0, 0, 16, 32)), (16, 0))
    interior_ts.paste(wall_win.crop((0, 0, 16, 32)), (32, 0))
    interior_ts.paste(wall_win.crop((16, 0, 32, 32)), (48, 0))
    write_png(interior_ts, "assets/tilesets/sunnyside_interior.png")

    ts_forest = load_layer(archive, "Tileset/spr_tileset_sunnysideworld_forest_32px.png")
    write_png(ts_forest.crop((80, 49, 112, 82)), "assets/sprites/props/sunnyside/forest_oak.png")


def build_ui_9slice_and_banners(archive: zipfile.ZipFile) -> None:
    parts = (
        ("tl", 0, 0),
        ("tc", 3, 0),
        ("tr", 6, 0),
        ("lc", 0, 3),
        ("c", 3, 3),
        ("rc", 6, 3),
        ("bl", 0, 6),
        ("bc", 3, 6),
        ("br", 6, 6),
    )
    for prefix in ("lt", "dt", "w"):
        box = Image.new("RGBA", (9, 9), (0, 0, 0, 0))
        for suffix, px, py in parts:
            tile = load_layer(archive, f"UI/9slice_box_white/{prefix}_box_9slice_{suffix}.png")
            box.paste(tile, (px, py))
        write_png(box, f"assets/ui/sunnyside/{prefix}_box_9slice.png")

    banner = Image.new("RGBA", (24, 13), (0, 0, 0, 0))
    banner.paste(load_layer(archive, "UI/label_left.png"), (0, 0))
    banner.paste(load_layer(archive, "UI/label_middle.png"), (4, 0))
    banner.paste(load_layer(archive, "UI/label_right.png"), (20, 0))
    write_png(banner, "assets/ui/sunnyside/label_banner.png")


def build_artisans_and_action_strips(archive: zipfile.ZipFile) -> None:
    # Blacksmith (spikeyhair)
    bs_idle = build_full_canvas_strip(
        archive,
        [
            "Characters/Human/IDLE/base_idle_strip9.png",
            "Characters/Human/IDLE/spikeyhair_idle_strip9.png",
        ],
        9,
        "assets/sprites/characters/blacksmith_idle.png",
    )
    build_full_canvas_strip(
        archive,
        [
            "Characters/Human/HAMMERING/base_hamering_strip23.png",
            "Characters/Human/HAMMERING/spikeyhair_hamering_strip23.png",
            "Characters/Human/HAMMERING/tools_hamering_strip23.png",
        ],
        23,
        "assets/sprites/characters/blacksmith_hammering.png",
    )
    build_portrait_from_96x64(bs_idle, "assets/sprites/characters/blacksmith_portrait.png")

    # Angler (bowlhair)
    ang_idle = build_full_canvas_strip(
        archive,
        [
            "Characters/Human/IDLE/base_idle_strip9.png",
            "Characters/Human/IDLE/bowlhair_idle_strip9.png",
        ],
        9,
        "assets/sprites/characters/angler_idle.png",
    )
    build_full_canvas_strip(
        archive,
        [
            "Characters/Human/CASTING/base_casting_strip15.png",
            "Characters/Human/CASTING/bowlhair_casting_strip15.png",
            "Characters/Human/CASTING/tools_casting_strip15.png",
        ],
        15,
        "assets/sprites/characters/angler_casting.png",
    )
    build_full_canvas_strip(
        archive,
        [
            "Characters/Human/CAUGHT/base_caught_strip10.png",
            "Characters/Human/CAUGHT/bowlhair_caught_strip10.png",
            "Characters/Human/CAUGHT/tools_caught_strip10.png",
        ],
        10,
        "assets/sprites/characters/angler_caught.png",
    )
    build_portrait_from_96x64(ang_idle, "assets/sprites/characters/angler_portrait.png")

    # Lumberjack (mophair)
    lum_idle = build_full_canvas_strip(
        archive,
        [
            "Characters/Human/IDLE/base_idle_strip9.png",
            "Characters/Human/IDLE/mophair_idle_strip9.png",
        ],
        9,
        "assets/sprites/characters/lumberjack_idle.png",
    )
    build_full_canvas_strip(
        archive,
        [
            "Characters/Human/AXE/base_axe_strip10.png",
            "Characters/Human/AXE/mophair_axe_strip10.png",
            "Characters/Human/AXE/tools_axe_strip10.png",
        ],
        10,
        "assets/sprites/characters/lumberjack_axe.png",
    )
    build_portrait_from_96x64(lum_idle, "assets/sprites/characters/lumberjack_portrait.png")

    # Player action burst strips (base + shorthair + tools)
    action_specs = (
        ("AXE", "axe", 10, "action_axe_strip10.png"),
        ("MINING", "mining", 10, "action_mining_strip10.png"),
        ("DIG", "dig", 13, "action_dig_strip13.png"),
        ("CASTING", "casting", 15, "action_casting_strip15.png"),
        ("CAUGHT", "caught", 10, "action_caught_strip10.png"),
        ("HAMMERING", "hamering", 23, "action_hammer_strip23.png"),
        ("ATTACK", "attack", 10, "action_sword_strip10.png"),
        ("WATERING", "watering", 5, "action_watering_strip5.png"),
    )
    for folder, stem, count, out_name in action_specs:
        build_full_canvas_strip(
            archive,
            [
                f"Characters/Human/{folder}/base_{stem}_strip{count}.png",
                f"Characters/Human/{folder}/shorthair_{stem}_strip{count}.png",
                f"Characters/Human/{folder}/tools_{stem}_strip{count}.png",
            ],
            count,
            f"assets/sprites/characters/{out_name}",
        )

    # Goblin & Skeleton portraits
    goblin_idle = load_layer(archive, "Characters/Goblin/PNG/spr_idle_strip9.png")
    build_portrait_from_96x64(goblin_idle, "assets/sprites/characters/goblin_portrait.png")
    skel_idle = load_layer(archive, "Characters/Skeleton/PNG/skeleton_idle_strip6.png")
    build_portrait_from_96x64(skel_idle, "assets/sprites/characters/skeleton_portrait.png")


def build_aseprite_character_sheets(ase_path: Path) -> None:
    data = ase_path.read_bytes()
    _, magic, frames, width, height, color_depth = struct.unpack_from("<IHHHHH", data, 0)
    if magic != 0xA5E0 or color_depth != 32:
        fail(f"{ase_path}: unexpected Aseprite header magic={hex(magic)} depth={color_depth}")

    offset = 128
    cels: dict[tuple[int, int], tuple[str, Image.Image | int]] = {}
    for f_idx in range(frames):
        f_bytes, f_magic, old_chunks, _, _, new_chunks = struct.unpack_from(
            "<IHHH2sI", data, offset
        )
        if f_magic != 0xF1FA:
            fail(f"{ase_path}: bad frame magic at frame {f_idx}")
        num_chunks = new_chunks if new_chunks != 0 else old_chunks
        c_off = offset + 16
        for _ in range(num_chunks):
            c_size, c_type = struct.unpack_from("<IH", data, c_off)
            payload = data[c_off + 6 : c_off + c_size]
            if c_type == 0x2005:
                layer_idx, x, y, _, cel_type, _ = struct.unpack_from("<HhhBHh", payload, 0)
                if cel_type == 2:
                    cw, ch = struct.unpack_from("<HH", payload, 16)
                    raw = zlib.decompress(payload[20:])
                    img = Image.frombytes("RGBA", (cw, ch), raw)
                    canvas = Image.new("RGBA", (width, height), (0, 0, 0, 0))
                    canvas.paste(img, (x, y))
                    cels[(f_idx, layer_idx)] = ("img", canvas)
                elif cel_type == 1:
                    linked_frame = struct.unpack_from("<H", payload, 16)[0]
                    cels[(f_idx, layer_idx)] = ("link", linked_frame)
                elif cel_type == 0:
                    cw, ch = struct.unpack_from("<HH", payload, 16)
                    raw = payload[20 : 20 + cw * ch * 4]
                    img = Image.frombytes("RGBA", (cw, ch), raw)
                    canvas = Image.new("RGBA", (width, height), (0, 0, 0, 0))
                    canvas.paste(img, (x, y))
                    cels[(f_idx, layer_idx)] = ("img", canvas)
            c_off += c_size
        offset += f_bytes

    def resolve_cel(frame_i: int, layer_i: int) -> Image.Image | None:
        seen: set[int] = set()
        cur = frame_i
        while (cur, layer_i) in cels and cur not in seen:
            seen.add(cur)
            kind, val = cels[(cur, layer_i)]
            if kind == "img":
                assert isinstance(val, Image.Image)
                return val
            assert isinstance(val, int)
            cur = val
        return None

    def bbox_top(img: Image.Image) -> int:
        box = img.getbbox()
        return box[1] if box is not None else 0

    base_layer = 4
    hair_layers = (
        ("bowlhair", 8),
        ("shorthair", 9),
        ("mophair", 10),
        ("spikeyhair", 11),
        ("curlyhair", 12),
        ("longhair", 13),
    )
    row_specs = (
        # (row_index, source_frames, idle_ref_frame, flip_horizontal)
        (0, (28, 30, 32, 34), 0, False),    # down: alternating contact/R-up/contact/L-up
        (1, (52, 54, 56, 58), 12, False),   # up
        (2, (36, 38, 40, 42), 4, True),     # left (flipped SE)
        (3, (36, 38, 40, 42), 4, False),    # right (SE)
    )
    full_idle_specs = (
        (0, (0, 1, 2, 3), 0, False),        # idle down
        (1, (12, 13, 14, 15), 12, False),   # idle up
        (2, (4, 5, 6, 7), 4, True),         # idle left
        (3, (4, 5, 6, 7), 4, False),        # idle right
    )
    full_walk_specs = (
        (4, (27, 28, 29, 30, 31, 32, 33, 34), 0, False),   # walk down 8f
        (5, (51, 52, 53, 54, 55, 56, 57, 58), 12, False),  # walk up 8f
        (6, (35, 36, 37, 38, 39, 40, 41, 42), 4, True),    # walk left 8f
        (7, (35, 36, 37, 38, 39, 40, 41, 42), 4, False),   # walk right 8f
    )

    def render_cell(f_num: int, hair_layer: int, idle_ref: int, idle_top: int, hair_idle: Image.Image, flip_h: bool) -> tuple[Image.Image, Image.Image]:
        base_img = resolve_cel(f_num, base_layer)
        if base_img is None:
            fail(f"{ase_path}: missing base cel at frame {f_num}")
        hair_img = resolve_cel(f_num, hair_layer)
        if hair_img is None:
            dy = bbox_top(base_img) - idle_top
            shifted = Image.new("RGBA", (width, height), (0, 0, 0, 0))
            shifted.paste(hair_idle, (0, dy))
            hair_img = shifted
        comp = Image.new("RGBA", (width, height), (0, 0, 0, 0))
        comp.alpha_composite(base_img)
        comp.alpha_composite(hair_img)
        full_comp = comp.copy()
        if flip_h:
            comp = comp.transpose(Image.FLIP_LEFT_RIGHT)
        cropped = comp.crop((38, 19, 58, 40)).resize((48, 50), Image.NEAREST)
        cell = Image.new("RGBA", (48, 64), (0, 0, 0, 0))
        cell.paste(cropped, (0, 13))
        return cell, full_comp

    for hair_name, hair_layer in hair_layers:
        sheet = Image.new("RGBA", (192, 256), (0, 0, 0, 0))
        full_sheet = Image.new("RGBA", (384, 512), (0, 0, 0, 0))
        down_idle_full: Image.Image | None = None
        for row_idx, src_frames, idle_ref, flip_h in row_specs:
            base_idle = resolve_cel(idle_ref, base_layer)
            hair_idle = resolve_cel(idle_ref, hair_layer)
            if base_idle is None or hair_idle is None:
                fail(f"{ase_path}: missing idle cel for {hair_name} at frame {idle_ref}")
            idle_top = bbox_top(base_idle)
            for col_idx, f_num in enumerate(src_frames):
                cell, _ = render_cell(f_num, hair_layer, idle_ref, idle_top, hair_idle, flip_h)
                sheet.paste(cell, (col_idx * 48, row_idx * 64))

        for row_idx, src_frames, idle_ref, flip_h in full_idle_specs + full_walk_specs:
            base_idle = resolve_cel(idle_ref, base_layer)
            hair_idle = resolve_cel(idle_ref, hair_layer)
            assert base_idle is not None and hair_idle is not None
            idle_top = bbox_top(base_idle)
            for col_idx, f_num in enumerate(src_frames):
                cell, full_comp = render_cell(f_num, hair_layer, idle_ref, idle_top, hair_idle, flip_h)
                if row_idx == 0 and col_idx == 0:
                    down_idle_full = full_comp
                full_sheet.paste(cell, (col_idx * 48, row_idx * 64))

        write_png(sheet, f"assets/sprites/characters/sunnyside_{hair_name}_sheet.png")
        write_png(full_sheet, f"assets/sprites/characters/sunnyside_{hair_name}_full_sheet.png")
        assert down_idle_full is not None
        build_portrait_from_96x64(
            down_idle_full, f"assets/sprites/characters/sunnyside_{hair_name}_portrait.png"
        )

def build_kenney_city_and_ski() -> None:
    with zipfile.ZipFile(SOURCE_CITY_ZIP) as city_zip:
        try:
            raw_city = city_zip.read("Tilemap/tilemap_packed.png")
        except KeyError:
            fail(f"{SOURCE_CITY_ZIP}: missing Tilemap/tilemap_packed.png")
        city_ts = Image.open(io.BytesIO(raw_city)).convert("RGBA")
        write_png(city_ts, "assets/tilesets/kenney_tiny_city.png")
        city_crops = (
            ((32, 144, 64, 176), "assets/sprites/city/city_van.png"),
            ((64, 144, 96, 176), "assets/sprites/city/city_truck.png"),
            ((0, 144, 16, 160), "assets/sprites/city/city_grocer.png"),
            ((0, 160, 16, 176), "assets/sprites/city/city_boy.png"),
            ((16, 160, 32, 176), "assets/sprites/city/city_courier.png"),
        )
        for rect, rel_path in city_crops:
            write_png(city_ts.crop(rect), rel_path)
        build_portrait_from_16x16(
            city_ts.crop((0, 144, 16, 160)), "assets/sprites/city/city_grocer_portrait.png"
        )
        build_portrait_from_16x16(
            city_ts.crop((16, 160, 32, 176)), "assets/sprites/city/city_courier_portrait.png"
        )

    with zipfile.ZipFile(SOURCE_SKI_ZIP) as ski_zip:
        try:
            raw_ski = ski_zip.read("Tilemap/tilemap_packed.png")
        except KeyError:
            fail(f"{SOURCE_SKI_ZIP}: missing Tilemap/tilemap_packed.png")
        ski_ts = Image.open(io.BytesIO(raw_ski)).convert("RGBA")
        write_png(ski_ts, "assets/tilesets/kenney_tiny_ski.png")
        ski_crops = (
            ((112, 64, 144, 96), "assets/sprites/ski/ski_gondola.png"),
            ((96, 96, 144, 112), "assets/sprites/ski/ski_yeti_strip3.png"),
            ((160, 80, 192, 96), "assets/sprites/ski/ski_skier_green_strip2.png"),
            ((160, 96, 192, 112), "assets/sprites/ski/ski_skier_pink_strip2.png"),
            ((144, 80, 160, 96), "assets/sprites/ski/ski_snowman.png"),
            ((176, 48, 192, 64), "assets/sprites/ski/ski_lodge.png"),
            ((128, 16, 144, 32), "assets/sprites/ski/ski_flag_red.png"),
            ((144, 16, 160, 32), "assets/sprites/ski/ski_flag_blue.png"),
            ((160, 16, 192, 32), "assets/sprites/ski/ski_banner_start.png"),
            ((160, 32, 192, 48), "assets/sprites/ski/ski_banner_finish.png"),
            ((0, 112, 192, 176), "assets/sprites/ski/ski_font_atlas.png"),
        )
        for rect, rel_path in ski_crops:
            write_png(ski_ts.crop(rect), rel_path)
        build_portrait_from_16x16(
            ski_ts.crop((96, 96, 112, 112)), "assets/sprites/ski/ski_yeti_portrait.png"
        )


def main() -> None:
    for src in (SOURCE_ZIP, SOURCE_ASEPRITE, SOURCE_CITY_ZIP, SOURCE_SKI_ZIP):
        if not src.is_file():
            fail(f"source file not found: {src}")

    print(f"Importing from {SOURCE_ZIP}")
    with zipfile.ZipFile(SOURCE_ZIP) as archive:
        print("Straight copies:")
        for member, rel_path in COPY_MAP:
            copy_rgba(archive, member, rel_path)

        print("Crate, mushroom icons, tileset slices & UI panels:")
        build_shipping_crate(archive)
        build_mushroom_icons(archive)
        build_tileset_crops(archive)
        build_ui_9slice_and_banners(archive)

        print("Farmer animations:")
        build_farmer_strip(
            archive,
            [
                "Characters/Human/IDLE/base_idle_strip9.png",
                "Characters/Human/IDLE/curlyhair_idle_strip9.png",
            ],
            9,
            "assets/sprites/characters/farmer_idle.png",
        )
        build_farmer_strip(
            archive,
            [
                "Characters/Human/WATERING/base_watering_strip5.png",
                "Characters/Human/WATERING/curlyhair_watering_strip5.png",
                "Characters/Human/WATERING/tools_watering_strip5.png",
            ],
            5,
            "assets/sprites/characters/farmer_watering.png",
        )

        print("Artisans, action strips, Goblin & Skeleton:")
        build_artisans_and_action_strips(archive)

        print("Tool icon & farmer portrait:")
        build_water_icon(archive)
        farmer_idle = Image.open(
            PROJECT_ROOT / "assets/sprites/characters/farmer_idle.png"
        ).convert("RGBA")
        build_portrait(farmer_idle)

    print(f"Parsing Aseprite sheets from {SOURCE_ASEPRITE}")
    build_aseprite_character_sheets(SOURCE_ASEPRITE)

    print("Importing Kenney Tiny City & Tiny Ski:")
    build_kenney_city_and_ski()

    print("Done.")

if __name__ == "__main__":
    main()
