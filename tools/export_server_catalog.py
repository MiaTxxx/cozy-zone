#!/usr/bin/env python3
"""Export shared game catalog (crops, items, sell prices, festivals, valid nodes)
from scripts/autoload/game_state.gd & resources/valid_nodes.json into server/data/catalog.json
so the Go dedicated server stays 100% in sync with the Godot client."""

import json
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GS_PATH = os.path.join(ROOT, "scripts", "autoload", "game_state.gd")
VALID_NODES_PATH = os.path.join(ROOT, "resources", "valid_nodes.json")
OUT_PATH = os.path.join(ROOT, "server", "data", "catalog.json")


def extract_gd_block(src: str, const_name: str) -> str:
    m = re.search(rf"const\s+{const_name}\s*(?::\s*\w+)?\s*:?=\s*\{{(.*?)\n\}}", src, re.S)
    if not m:
        raise RuntimeError(f"Could not find const {const_name} in game_state.gd")
    return "{" + m.group(1) + "\n}"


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
        "default_inventory": default_inv,
        "festivals": festivals,
        "valid_nodes": valid_nodes,
    }
    os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
    with open(OUT_PATH, "w", encoding="utf-8") as f:
        json.dump(catalog, f, ensure_ascii=False, indent=2)
    print(
        f"Exported catalog -> {OUT_PATH} "
        f"(crops={len(crops)}, items={len(item_names)}, prices={len(sell_prices)}, festivals={len(festivals)})"
    )


if __name__ == "__main__":
    main()
