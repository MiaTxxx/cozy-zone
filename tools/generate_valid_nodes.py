#!/usr/bin/env python3
"""Generate resources/valid_nodes.json: which gather/chest/flower ids each scene
may legitimately produce. The dedicated server validates incoming ids against
this table so a modified client cannot invent nodes to mint items.

Run from the project root after editing world scenes:
    python tools/generate_valid_nodes.py
"""
import glob
import json
import os
import re

SCENES = sorted(glob.glob("scenes/world/*.tscn"))
OUT = "resources/valid_nodes.json"


def blocks(text):
    return re.split(r"\n(?=\[node )", text)


def main() -> None:
    table = {}
    for path in SCENES:
        scene_id = os.path.splitext(os.path.basename(path))[0]
        text = open(path, encoding="utf-8", errors="ignore").read()
        gather, flowers, chests = [], [], []
        kinds = {}  # kind -> reward_item set (export value, default "wood")
        for block in blocks(text):
            name_m = re.search(r'^\[node name="([^"]+)"', block, re.M)
            if not name_m:
                continue
            name = name_m.group(1)
            nid = re.search(r'^node_id = "([^"]*)"', block, re.M)
            kind = re.search(r'^kind = "([^"]*)"', block, re.M)
            fid = re.search(r'^flower_id = "([^"]*)"', block, re.M)
            if fid:
                flowers.append(fid.group(1))
            if kind:
                ident = nid.group(1) if nid and nid.group(1) else "gather_" + name
                if kind.group(1) == "chest":
                    # Chests settle through req_chest_open; leaving their ids in
                    # the gather list would let a client mint their loot with a
                    # plain gather call.
                    chests.append(ident)
                else:
                    gather.append(ident)
                rm = re.search(r'^reward_item = "([^"]*)"', block, re.M)
                kinds.setdefault(kind.group(1), set()).add(
                    rm.group(1) if rm and rm.group(1) else "wood")
        if gather or flowers or chests:
            table[scene_id] = {
                "gather": sorted(set(gather)),
                "chests": sorted(set(chests)),
                "flowers": sorted(set(flowers)),
                "kinds": {k: sorted(v) for k, v in sorted(kinds.items())},
            }
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8", newline="\n") as f:
        json.dump(table, f, ensure_ascii=False, indent="\t", sort_keys=True)
        f.write("\n")
    total_gather = sum(len(v["gather"]) for v in table.values())
    total_flowers = sum(len(v["flowers"]) for v in table.values())
    total_kinds = sum(len(v["kinds"]) for v in table.values())
    print("scenes=%d gather_ids=%d flower_ids=%d kinds=%d -> %s"
          % (len(table), total_gather, total_flowers, total_kinds, OUT))


if __name__ == "__main__":
    main()
