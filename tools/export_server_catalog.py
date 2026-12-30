#!/usr/bin/env python3
"""Export shared game catalog (crops, items, sell prices, festivals, valid nodes)
from scripts/autoload/game_state.gd & resources/valid_nodes.json into server/data/catalog.json
so the Go dedicated server stays 100% in sync with the Godot client."""

import json
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GS_PATH = os.path.join(ROOT, "scripts", "autoload", "game_state.gd")
STORY_CATALOG_PATH = os.path.join(ROOT, "scripts", "utils", "story_event_catalog.gd")
VALID_NODES_PATH = os.path.join(ROOT, "resources", "valid_nodes.json")
OUT_PATH = os.path.join(ROOT, "server", "data", "catalog.json")


def extract_gd_block(src: str, const_name: str) -> str:
    m = re.search(rf"const\s+{const_name}\s*(?::\s*[\w\[\]]+)?\s*:?=\s*\{{", src)
    if not m:
        raise RuntimeError(f"Could not find const {const_name} in source")
    start = m.end() - 1
    depth = 0
    in_str = False
    i = start
    while i < len(src):
        ch = src[i]
        if ch == '"' and (i == 0 or src[i - 1] != "\\"):
            in_str = not in_str
        elif not in_str:
            if ch == "{":
                depth += 1
            elif ch == "}":
                depth -= 1
                if depth == 0:
                    return src[start : i + 1]
        i += 1
    raise RuntimeError(f"Unclosed dict for const {const_name}")


def extract_gd_array(src: str, const_name: str) -> str:
    m = re.search(rf"const\s+{const_name}\s*(?::\s*[\w\[\]]+)?\s*:?=\s*\[", src)
    if not m:
        raise RuntimeError(f"Could not find array const {const_name} in source")
    start = m.end() - 1
    depth = 0
    in_str = False
    i = start
    while i < len(src):
        ch = src[i]
        if ch == '"' and (i == 0 or src[i - 1] != "\\"):
            in_str = not in_str
        elif not in_str:
            if ch == "[":
                depth += 1
            elif ch == "]":
                depth -= 1
                if depth == 0:
                    return src[start : i + 1]
        i += 1
    raise RuntimeError(f"Unclosed array for const {const_name}")


def gd_dict_to_py(text: str):
    # Strip inline comments outside quotes and trailing commas
    lines = []
    for line in text.splitlines():
        in_str = False
        out = []
        i = 0
        while i < len(line):
            ch = line[i]
            if ch == '"' and (i == 0 or line[i - 1] != "\\"):
                in_str = not in_str
            if ch == "#" and not in_str:
                break
            out.append(ch)
            i += 1
        lines.append("".join(out))
    cleaned = "\n".join(lines)
    cleaned = re.sub(r",\s*([}\]])", r"\1", cleaned)
    return json.loads(cleaned)


def main():
    src = open(GS_PATH, encoding="utf-8").read()
    crops = gd_dict_to_py(extract_gd_block(src, "FARM_CROPS"))
    item_names = gd_dict_to_py(extract_gd_block(src, "ITEM_NAMES"))
    sell_prices = gd_dict_to_py(extract_gd_block(src, "ITEM_SELL_PRICES"))
    default_inv = gd_dict_to_py(extract_gd_block(src, "DEFAULT_INVENTORY"))
    festivals = gd_dict_to_py(extract_gd_block(src, "FESTIVALS"))
    seed_prices = gd_dict_to_py(extract_gd_block(src, "SEED_PRICES"))
    tool_purchase_prices = gd_dict_to_py(extract_gd_block(src, "TOOL_PURCHASE_PRICES"))
    tool_upgrade_coins = gd_dict_to_py(extract_gd_array(src, "TOOL_UPGRADE_COINS"))
    tool_upgrade_ores = gd_dict_to_py(extract_gd_array(src, "TOOL_UPGRADE_ORES"))
    tool_upgrade_ore_count = gd_dict_to_py(extract_gd_array(src, "TOOL_UPGRADE_ORE_COUNT"))
    craft_recipes = gd_dict_to_py(extract_gd_array(src, "CRAFT_RECIPES"))
    cook_recipes = gd_dict_to_py(extract_gd_array(src, "COOK_RECIPES"))
    story_src = open(STORY_CATALOG_PATH, encoding="utf-8").read()
    valid_story_events = sorted(set(re.findall(r'^\t"([a-z0-9_]+)":\s*\{', story_src, re.M)))
    # Optional map stories live outside the chapter quest catalog.
    world_dir = os.path.join(ROOT, "scripts", "world")
    with open(os.path.join(world_dir, "valley_journal.gd"), encoding="utf-8") as file:
        notes = re.findall(r'^\t(\d+): \[', file.read(), re.M)
    with open(os.path.join(world_dir, "seasonal_sightings.gd"), encoding="utf-8") as file:
        regions = re.findall(r'^\t"([a-z_]+)": \{', file.read(), re.M)
    if not notes or not regions:
        raise ValueError("Missing valley notes or seasonal sightings")
    valid_story_events.extend(f"valley_note_{index}" for index in notes)
    valid_story_events.extend(f"sighting_{region}_{season}" for region in regions
                              for season in ("spring", "summer", "autumn", "winter"))
    valid_story_events.extend(["station_late_delivery", "bakery_first_taste", "loft_ribbon", "shop_seedling", "family_tea", "family_return"])
    valid_story_events.sort()
    valid_nodes = json.load(open(VALID_NODES_PATH, encoding="utf-8"))

    catalog = {
        "protocol_version": 1,
        "farm_max_stage": 4,
        "clock_start_minutes": 360,
        "clock_end_minutes": 1560,
        "days_per_season": 28,
        "seasons": ["spring", "summer", "autumn", "winter"],
        "farm_crops": crops,
        "item_names": item_names,
        "item_sell_prices": sell_prices,
        "seed_prices": seed_prices,
        "tool_purchase_prices": tool_purchase_prices,
        "tool_upgrade_coins": tool_upgrade_coins,
        "tool_upgrade_ores": tool_upgrade_ores,
        "tool_upgrade_ore_count": tool_upgrade_ore_count,
        "craft_recipes": craft_recipes,
        "cook_recipes": cook_recipes,
        "valid_story_events": valid_story_events,
        "default_inventory": default_inv,
        "festivals": festivals,
        "valid_nodes": valid_nodes,
    }
    os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
    with open(OUT_PATH, "w", encoding="utf-8") as f:
        json.dump(catalog, f, ensure_ascii=False, indent=2)
    print(
        f"Exported catalog -> {OUT_PATH} "
        f"(crops={len(crops)}, items={len(item_names)}, prices={len(sell_prices)}, "
        f"seeds={len(seed_prices)}, craft={len(craft_recipes)}, cook={len(cook_recipes)}, "
        f"story_events={len(valid_story_events)}, festivals={len(festivals)})"
    )


if __name__ == "__main__":
    main()
