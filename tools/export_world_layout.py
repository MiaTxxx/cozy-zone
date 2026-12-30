"""Export authored world anchors without running the scene generator."""
import argparse
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUTPUT = ROOT / "resources/world_layout_baseline.json"


def build_manifest():
    maps = []
    for path in sorted((ROOT / "scenes/world").glob("*.tscn")):
        text = path.read_text(encoding="utf-8")
        widths = re.search(r"^map_width_tiles = (\d+)", text, re.M)
        if not widths:
            continue
        scene = re.search(r'^scene_id = "([^"]+)"', text, re.M)
        entry = {
            "scene": scene[1] if scene else path.stem,
            "file": path.relative_to(ROOT).as_posix(),
            "size_tiles": [int(widths[1]), int(re.search(r"^map_height_tiles = (\d+)", text, re.M)[1])],
            "portals": [], "spawns": [], "fixed_objects": [],
        }
        for match in re.finditer(r'^\[node name="([^"]+)"([^\n]*)\]\n([^\[]*)', text, re.M):
            name, header, body = match.groups()
            position = re.search(r"^position = Vector2\(([^)]+)\)", body, re.M)
            if not position:
                continue
            item = {"name": name, "position": [float(v.strip()) for v in position[1].split(",")]}
            if 'parent="Portals"' in header:
                for key in ("target_scene_id", "target_spawn_name"):
                    value = re.search(r'^' + key + r' = "([^"]+)"', body, re.M)
                    item[key] = value[1] if value else None
                entry["portals"].append(item)
            elif 'parent="Spawns"' in header:
                entry["spawns"].append(item)
            elif 'parent="YSortRoot"' in header and name != "Player":
                entry["fixed_objects"].append(item)
        maps.append(entry)
    return {"schema_version": 1, "note": "Authored world-pixel anchors. Mine exit and progress-dependent facilities are generated at runtime.", "maps": maps}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    data = build_manifest()
    rendered = json.dumps(data, ensure_ascii=False, indent=2) + "\n"
    if args.check:
        if not OUTPUT.exists() or OUTPUT.read_text(encoding="utf-8") != rendered:
            raise SystemExit("World layout baseline differs. Run python tools/export_world_layout.py")
    else:
        OUTPUT.write_text(rendered, encoding="utf-8", newline="\n")
    print("World layout baseline:", len(data["maps"]), "maps,", sum(len(m["portals"]) for m in data["maps"]), "authored portals")


if __name__ == "__main__":
    main()
