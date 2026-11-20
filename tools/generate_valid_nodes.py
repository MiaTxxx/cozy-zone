#!/usr/bin/env python3
"""Generate resources/valid_nodes.json: which gather/chest/flower ids each scene
may legitimately produce. The dedicated server validates incoming ids against
this table so a modified client cannot invent nodes to mint items.

Ids are resolved the way the engine resolves them at runtime: the node block in
the world scene wins, then the root block of an instanced sub-scene, then the
attached script's `@export` default. Missing a script default (e.g. farm_plot.gd
defaults `plot_id` to "yard_plot_carrot") silently drops a real id from the
table, and the server then refuses that node for everyone.

Run from the project root after editing world scenes:
    python tools/generate_valid_nodes.py
"""
import glob
import json
import os
import re

SCENES = sorted(glob.glob("scenes/world/*.tscn"))
OUT = "resources/valid_nodes.json"

# Identity properties the server keys ids on. `variant` is listed so a node whose
# identity is set by a variant-only block still resolves its kind/ids.
ID_KEYS = ("node_id", "kind", "plot_id", "flower_id", "reward_item", "variant")

# .tscn strings escape their contents ("\\n", "\\\"", ...); stripping quotes with
# [^"]* would silently truncate an id at the first escaped quote.
_HEADER = re.compile(r'^\[node name="((?:[^"\\]|\\.)*)"([^\]]*)\]', re.M)
_EXT_RESOURCE = re.compile(
    r'^\[ext_resource type="([^"]*)" path="((?:[^"\\]|\\.)*)" id="([^"]+)"\]', re.M)
_INSTANCE = re.compile(r'\binstance=ExtResource\("([^"]+)"\)')
_SCRIPT_REF = re.compile(r'^script = ExtResource\("([^"]+)"\)', re.M)
_STRING_PROP = re.compile(r'^([A-Za-z_]\w*) = "((?:[^"\\]|\\.)*)"$', re.M)
_SCRIPT_DEFAULT = re.compile(
    r'^@export(?:_[a-z_]+)?\s+var\s+([A-Za-z_]\w*)\s*:\s*String\s*=\s*'
    r'"((?:[^"\\]|\\.)*)"', re.M)
_ESCAPE = re.compile(r'\\(.)')
_UNESCAPE = {"n": "\n", "t": "\t", "r": "\r", '"': '"', "\\": "\\"}

_scene_cache = {}
_script_cache = {}


def unescape(raw: str) -> str:
    return _ESCAPE.sub(lambda m: _UNESCAPE.get(m.group(1), m.group(1)), raw)


def blocks(text: str):
    return [b for b in re.split(r"\n(?=\[node )", text)
            if b.lstrip().startswith("[node ")]


def parse_node(block: str):
    header = _HEADER.match(block)
    if not header:
        return None
    inst = _INSTANCE.search(header.group(2))
    script = _SCRIPT_REF.search(block)
    return {
        "name": unescape(header.group(1)),
        "props": {k: unescape(v) for k, v in _STRING_PROP.findall(block)},
        "instance": inst.group(1) if inst else None,
        "script": script.group(1) if script else None,
    }


def scene_data(path: str):
    if path not in _scene_cache:
        text = open(path, encoding="utf-8", errors="ignore").read()
        ext = {}
        for kind, ref, ident in _EXT_RESOURCE.findall(text):
            ext[ident] = (kind, ref[len("res://"):] if ref.startswith("res://") else ref)
        _scene_cache[path] = (ext, [n for n in map(parse_node, blocks(text)) if n])
    return _scene_cache[path]


def script_defaults(script_path: str) -> dict:
    if script_path not in _script_cache:
        if not script_path or not os.path.exists(script_path):
            _script_cache[script_path] = {}
        else:
            text = open(script_path, encoding="utf-8", errors="ignore").read()
            _script_cache[script_path] = {
                name: unescape(value) for name, value in _SCRIPT_DEFAULT.findall(text)}
    return _script_cache[script_path]


def effective_node(path: str, node: dict, depth: int = 0):
    """(props, script) as the engine builds them for this node."""
    props = {}
    script_path = None
    if node["instance"]:
        ext, _nodes = scene_data(path)
        kind, sub_path = ext.get(node["instance"], ("", ""))
        if kind != "PackedScene" or not sub_path or not os.path.exists(sub_path):
            raise SystemExit("%s: node '%s' instances a missing/unreadable scene (%s)"
                             % (path, node["name"], node["instance"]))
        if depth > 8:
            raise SystemExit("%s: instanced-sub-scene chain too deep at '%s'"
                             % (path, node["name"]))
        _ext, sub_nodes = scene_data(sub_path)
        if sub_nodes:
            props, script_path = effective_node(sub_path, sub_nodes[0], depth + 1)
        # A sub-scene must not hide ids on its children: the table is keyed by
        # world-scene nodes, so those ids would never reach it.
        for child in sub_nodes[1:]:
            for key in ID_KEYS:
                if key in child["props"]:
                    raise SystemExit(
                        "%s -> %s: child node '%s' sets %s; the generator only "
                        "expands the instanced root. Hoist it into the world scene "
                        "or extend effective_node()." % (path, sub_path, child["name"], key))
    props.update(node["props"])
    if node["script"]:
        _ext, _nodes = scene_data(path)
        _kind, script_path = _ext.get(node["script"], ("", script_path))
    return props, script_path


def resolve(path: str, node: dict) -> dict:
    props, script_path = effective_node(path, node)
    defaults = script_defaults(script_path)
    out = {}
    for key in ID_KEYS:
        if key in props:
            out[key] = props[key]
        elif key in defaults:
            out[key] = defaults[key]
    return out


def main() -> None:
    table = {}
    for path in SCENES:
        scene_id = os.path.splitext(os.path.basename(path))[0]
        gather, flowers, chests, facilities, plots = [], [], [], [], []
        kinds = {}  # kind -> reward_item set (export value, default "wood")
        kinds_by_id = {}  # node id -> its real kind
        seen = {}  # id -> node name, to catch two nodes sharing one id
        for node in scene_data(path)[1]:
            ids = resolve(path, node)
            name = node["name"]
            if "plot_id" in ids:
                ident, bucket = ids["plot_id"], plots
            elif "flower_id" in ids:
                ident, bucket = ids["flower_id"], flowers
            elif "kind" in ids:
                ident = ids.get("node_id") or "gather_" + name
                kind_name = ids["kind"]
                if kind_name == "chest":
                    # Chests settle through req_chest_open; leaving their ids in
                    # the gather list would let a client mint their loot with a
                    # plain gather call.
                    bucket = chests
                elif kind_name == "facility":
                    # Facilities are interactables, not harvestables.
                    bucket = facilities
                else:
                    bucket = gather
                kinds.setdefault(kind_name, set()).add(ids.get("reward_item") or "wood")
                kinds_by_id[ident] = kind_name
            else:
                continue
            if not ident:
                raise SystemExit("%s: node '%s' resolves to an empty id" % (path, name))
            if seen.setdefault(ident, name) != name:
                # Two nodes on one id share the server's per-id bookkeeping, so
                # one harvest would block or pay the other.
                raise SystemExit("%s: nodes '%s' and '%s' both use id '%s'"
                                 % (path, seen[ident], name, ident))
            bucket.append(ident)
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
