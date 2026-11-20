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
        gather, flowers, chests, facilities, plots = [], [], [], [], []
        kinds = {}  # kind -> reward_item set (export value, default "wood")
        kinds_by_id = {}  # node id -> its real kind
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
            # Farm plots are a separate entity type; the server validates the
            # plot id too, otherwise a client plants in invented ids (and every
            # non-market id counts as greenhouse, so any season grows there).
            pl = re.search(r'^plot_id = "([^"]*)"', block, re.M)
            if pl:
                plots.append(pl.group(1))
            # A node may rely on the script default (kind = "forage") instead of
            # overriding it in the scene; the client still sees "forage", so the
            # table must contain it or the server refuses the harvest.
            kind_name = kind.group(1) if kind else ("forage" if nid else "")
            if kind_name:
                ident = nid.group(1) if nid and nid.group(1) else "gather_" + name
                if kind_name == "chest":
                    # Chests settle through req_chest_open; leaving their ids in
                    # the gather list would let a client mint their loot with a
                    # plain gather call.
                    chests.append(ident)
                elif kind_name == "facility":
                    # Facilities are interactables, not harvestables.
                    facilities.append(ident)
                else:
                    gather.append(ident)
                rm = re.search(r'^reward_item = "([^"]*)"', block, re.M)
                kinds.setdefault(kind_name, set()).add(
                    rm.group(1) if rm and rm.group(1) else "wood")
                kinds_by_id[ident] = kind_name
        if gather or flowers or chests or facilities or plots:
            table[scene_id] = {
                "gather": sorted(set(gather)),
                "chests": sorted(set(chests)),
                "flowers": sorted(set(flowers)),
                "facilities": sorted(set(facilities)),
                "kinds": {k: sorted(v) for k, v in sorted(kinds.items())},
                "kinds_by_id": dict(sorted(kinds_by_id.items())),
                "plots": sorted(set(plots)),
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
