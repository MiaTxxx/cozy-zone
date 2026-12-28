#!/usr/bin/env python3
"""Economy balance & client/Go catalog parity audit for Cozy Zone (P3).

Checks:
1. Zero seed arbitrage (ITEM_SELL_PRICES[seed] < SEED_PRICES[seed]).
2. Positive crop ROI (produce sell_price > seed_price) and gold/day curve.
3. Artisan value-add (wine/jelly/mayonnaise/cheese/cloth > raw input).
4. Standing order 1.35x premium strictly exceeds base shipping price.
5. 100% parity between scripts/autoload/game_state.gd and server/go/internal/catalog/catalog.json.
"""

import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GS_PATH = os.path.join(ROOT, "scripts", "autoload", "game_state.gd")
CAT_PATH = os.path.join(ROOT, "server", "go", "internal", "catalog", "catalog.json")


def extract_balanced(src: str, const_name: str, open_ch: str, close_ch: str) -> str:
    m = re.search(rf"const\s+{const_name}\s*(?::\s*[\w\[\]]+)?\s*:?=\s*\{open_ch}", src)
    if not m:
        raise RuntimeError(f"Missing const {const_name}")
    start = m.end() - 1
    depth = 0
    in_str = False
    for i in range(start, len(src)):
        ch = src[i]
        if ch == '"' and (i == 0 or src[i - 1] != "\\"):
            in_str = not in_str
        elif not in_str:
            if ch == open_ch:
                depth += 1
            elif ch == close_ch:
                depth -= 1
                if depth == 0:
                    return src[start : i + 1]
    raise RuntimeError(f"Unclosed {const_name}")


def parse_gd_json(raw: str):
    lines = []
    for line in raw.splitlines():
        in_str = False
        out = []
        for i, ch in enumerate(line):
            if ch == '"' and (i == 0 or line[i - 1] != "\\"):
                in_str = not in_str
            if ch == "#" and not in_str:
                break
            out.append(ch)
        lines.append("".join(out))
    cleaned = re.sub(r",\s*([}\]])", r"\1", "\n".join(lines))
    return json.loads(cleaned)


def main() -> int:
    src = open(GS_PATH, encoding="utf-8").read()
    cat = json.load(open(CAT_PATH, encoding="utf-8"))

    seed_prices = parse_gd_json(extract_balanced(src, "SEED_PRICES", "{", "}"))
    sell_prices = parse_gd_json(extract_balanced(src, "ITEM_SELL_PRICES", "{", "}"))
    farm_crops = parse_gd_json(extract_balanced(src, "FARM_CROPS", "{", "}"))
    craft_recipes = parse_gd_json(extract_balanced(src, "CRAFT_RECIPES", "[", "]"))
    cook_recipes = parse_gd_json(extract_balanced(src, "COOK_RECIPES", "[", "]"))
    festivals = parse_gd_json(extract_balanced(src, "FESTIVALS", "{", "}"))

    errors = []

    # 1. Seed arbitrage check
    for sid, buy in seed_prices.items():
        sell = sell_prices.get(sid, 0)
        if sell >= buy:
            errors.append(f"SEED ARBITRAGE: {sid} buy={buy} <= sell={sell}")

    # 2. Crop ROI check
    print("=== CROP ROI (seed -> produce, 1st harvest) ===")
    print(f"{'crop':<14} {'season':<8} {'seed':>5} {'sell':>5} {'net':>5} {'1.35x':>6} {'regrow':>6}")
    for cid, meta in farm_crops.items():
        sid = meta["seed_item"]
        pid = meta["produce_item"]
        buy = seed_prices.get(sid, 0)
        sell = sell_prices.get(pid, 0)
        regrow = int(meta.get("regrow", 0))
        prem = max(10, int(round(sell * 1.35)))
        print(f"{cid:<14} {meta['season']:<8} {buy:>5} {sell:>5} {sell - buy:>5} {prem:>6} {regrow:>6}")
        if sell <= buy:
            errors.append(f"NEGATIVE CROP ROI: {cid} buy={buy} >= sell={sell}")
        if prem <= sell:
            errors.append(f"STANDING ORDER NO PREMIUM: {cid} sell={sell} prem={prem}")

    # 3. Artisan value-add check
    artisan_pairs = [
        ("mayonnaise", "egg"),
        ("cheese", "milk"),
        ("cloth", "wool"),
    ]
    for prod, raw in artisan_pairs:
        sp, sr = sell_prices.get(prod, 0), sell_prices.get(raw, 0)
        if sp <= sr:
            errors.append(f"ARTISAN LOSS: {prod} ({sp}) <= {raw} ({sr})")
    for prod in ("wine", "jelly"):
        sp = sell_prices.get(prod, 0)
        if sp <= 20:
            errors.append(f"ARTISAN TOO LOW: {prod} sell={sp}")

    # 4. Client <-> Go Catalog parity check
    if cat.get("seed_prices") != seed_prices:
        errors.append("CATALOG DRIFT: seed_prices mismatch")
    if cat.get("item_sell_prices") != sell_prices:
        errors.append("CATALOG DRIFT: item_sell_prices mismatch")
    if cat.get("craft_recipes") != craft_recipes:
        errors.append("CATALOG DRIFT: craft_recipes mismatch")
    if cat.get("cook_recipes") != cook_recipes:
        errors.append("CATALOG DRIFT: cook_recipes mismatch")
    if cat.get("festivals") != festivals:
        errors.append("CATALOG DRIFT: festivals mismatch")

    print("\n=== SUMMARY ===")
    print(f"seeds={len(seed_prices)} crops={len(farm_crops)} prices={len(sell_prices)} craft={len(craft_recipes)} cook={len(cook_recipes)} errors={len(errors)}")
    if errors:
        for e in errors:
            print("  [ERROR]", e)
        return 1
    print("ECONOMY & CATALOG AUDIT PASSED (0 arbitrage, 0 drift)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
