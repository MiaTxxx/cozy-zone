"""Run with Python 3 and Godot on PATH, or set GODOT to the console executable."""

import json
import os
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = "world.market-v2.json"


def fixture(index):
    plots = {
        f"free_windmill_market_{x}_10": {"scene_id": "windmill_market", "x": x * 32, "y": 240}
        for x in range(4, 48)
    }
    return {
        "version": 8, "current_year": 1, "current_day": 3, "current_season": "spring",
        "tilled_plots": plots,
        "farm_plots": {key: {"days": i, "watered": True} for i, key in enumerate(plots)},
        "greenhouse_plots": list(plots),
        "plot_fertilizers": dict.fromkeys(plots, "basic"),
        "placed_machines": [
            {"scene_id": "windmill_market", "x": 768, "y": 312, "uid": "machine_1", "timer": 19},
            {"scene_id": "cottage_yard", "x": 768, "y": 312, "uid": "machine_2"},
        ],
        "extension": {"owner": index},
    }


def run(folders, code):
    result = subprocess.run(
        [os.environ.get("GODOT", "godot"), "--headless", "--path", str(ROOT),
         "-s", "res://tools/migrate_market_worlds.gd", "--", *map(str, folders)],
        capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=180,
    )
    assert result.returncode == code and "SCRIPT ERROR" not in result.stderr, (result.stdout, result.stderr)


def main():
    with tempfile.TemporaryDirectory() as temp:
        folders = [Path(temp) / str(i) for i in range(32)]
        for i, folder in enumerate(folders):
            folder.mkdir()
            (folder / "world.json").write_text(json.dumps(fixture(i)), encoding="utf-8")
        run(folders, 0)
        for i, folder in enumerate(folders):
            original = fixture(i)
            assert (folder / "world.json").read_bytes() == json.dumps(original).encode()
            data = json.loads((folder / OUTPUT).read_text(encoding="utf-8"))
            assert data["extension"] == original["extension"]
            assert data["map_layout_version"] == 2
            assert len(data["tilled_plots"]) == len(original["tilled_plots"])
            assert set(data["tilled_plots"]) == set(data["farm_plots"]) == set(data["plot_fertilizers"])
            assert len(data["greenhouse_plots"]) == len(original["greenhouse_plots"])
            for n, key in enumerate(data["greenhouse_plots"]):
                assert data["farm_plots"][key] == {"days": n, "watered": True}
                assert data["plot_fertilizers"][key] == "basic"
            machine, private = data["placed_machines"]
            assert machine["timer"] == 19 and machine["uid"] == "machine_1"
            assert private == original["placed_machines"][1]
            used = set()
            for entry in [machine, *data["tilled_plots"].values()]:
                pos = entry["x"], entry["y"]
                assert abs(pos[0] - 760) >= 24 and abs(pos[1] - 236) >= 28
                assert pos not in used
                used.add(pos)
        bad = Path(temp) / "bad"
        bad.mkdir()
        (bad / "world.json").write_text('{"version":99}', encoding="utf-8")
        saved = (folders[0] / OUTPUT).read_bytes()
        run([folders[0], bad], 1)
        assert not (bad / OUTPUT).exists() and saved == (folders[0] / OUTPUT).read_bytes()
        again = Path(temp) / "again"
        again.mkdir()
        (again / "world.json").write_bytes(saved)
        run([again], 0)
        assert json.loads((again / OUTPUT).read_bytes()) == json.loads(saved)
        print("32 worlds migrated, originals preserved, repeat and refusal checks passed")


if __name__ == "__main__":
    main()
