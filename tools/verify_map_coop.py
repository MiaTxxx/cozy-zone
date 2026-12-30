"""Two production Godot WebSocket clients against a Go server with legacy data.

Run with GODOT set to the console executable. No public server or real save is
used. Reports, source fixtures and process logs stay under .godot/map-coop/.
"""
import json
import os
from pathlib import Path
import socket
import subprocess
import time

ROOT = Path(__file__).resolve().parents[1]
UIDS = {"A": "cafecafe000011112222333344445555", "B": "deadbeef000011112222333344445555"}
TOKENS = {"A": "a" * 64, "B": "b" * 64}


def write(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    temp = path.with_suffix(path.suffix + ".tmp")
    temp.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")
    # Windows clients can hold command.json open for a frame while polling.
    # Keep the handoff atomic and only retry the short sharing conflict.
    for attempt in range(21):
        try:
            temp.replace(path)
            return
        except PermissionError:
            if os.name != "nt" or attempt == 20:
                raise
            time.sleep(.025)


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def wait_file(path, processes, timeout=30):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        if path.exists():
            return read(path)
        for process in processes:
            if process.poll() is not None:
                raise AssertionError(f"Process exited before report {path.name}, code {process.returncode}")
        time.sleep(.1)
    raise AssertionError(f"Report timed out: {path}")


def fixture(save):
    write(save / "world.json", {"current_year": 2, "current_season": "autumn", "current_day": 9,
          "clock_minutes": 660, "current_weather": "sunny", "mine_deepest": 22,
          "public_facilities": {"communal_table_stage": 2, "communal_table_fixture": "both", "summer_both_repaired": True}})
    write(save / "social.json", {"friends": {UIDS["A"]: [UIDS["B"]], UIDS["B"]: [UIDS["A"]]}})
    for role, uid in UIDS.items():
        other = UIDS["B" if role == "A" else "A"]
        write(save / "players" / f"{uid}.json", {
            "player_uid": uid, "auth_token": TOKENS[role], "player_name": "旧档" + role,
            "player_gender": "girl" if role == "A" else "boy", "player_outfit_style": "classic", "player_hair_style": "curlyhair",
            "current_scene_id": "cottage_yard", "current_farm_owner_uid": uid, "mine_floor": 1,
            "coins": 1234 if role == "A" else 2345, "energy": 270, "max_energy": 270, "health": 100, "max_health": 100, "fullness": 100,
            "inventory": {"wood": 93 if role == "A" else 47, "carrot_seed": 15},
            "skills": {"farming": 21, "mining": 31, "fishing": 0, "foraging": 0, "combat": 0},
            "personal_story_flags": {"intro_seen": True, "secret_stamp_2": True, "secret_stamp_12" if role == "A" else "secret_stamp_13": True},
            "owned_tools": ["seed", "water", "harvest"], "unlocked_recipes": ["fried_egg"],
            "greenhouse_plots": ["free_cottage_yard_10_34"], "greenhouse_bonus_slots": 12,
        })
        write(save / "farms" / f"{uid}.json", {
            "owner_uid": uid, "access": {"mode": "open_friends", "permanent_passes": [other]},
            "friend_perms": {other: {"can_visit": True, "can_water": role == "A", "can_harvest": False,
                                      "can_plant": False, "can_decorate": False, "allow_offline": True}},
            "farm_plots": {"yard_plot_carrot": {"crop": "carrot", "stage": 1, "growth": .5, "watered": False, "planted_by": uid},
                           "free_cottage_yard_10_34": {"crop": "cabbage", "stage": 2, "growth": .25, "watered": True, "planted_by": uid}},
            "tilled_plots": {"free_cottage_yard_10_34": {"scene_id": "cottage_yard", "x": 320, "y": 816}},
            "plot_fertilizers": {"free_cottage_yard_10_34": "quality_fertilizer"},
            "placed_machines": [{"uid": "legacy_sprinkler_" + role, "machine_id": "sprinkler", "scene_id": "cottage_yard", "x": 704, "y": 888, "days_left": 2}],
            "farmhouse_level": 3, "farm_buildings": {"greenhouse": True},
        })


def main():
    godot = os.environ.get("GODOT", "godot")
    output = ROOT / ".godot" / "map-coop" / time.strftime("%Y%m%d-%H%M%S")
    save = output / "server-data"
    control = output / "control"
    control.mkdir(parents=True)
    fixture(save)
    originals = {p.relative_to(save).as_posix(): read(p) for p in save.rglob("*.json")}
    write(output / "legacy-fixtures.json", originals)
    with socket.socket() as probe:
        probe.bind(("127.0.0.1", 0))
        port = probe.getsockname()[1]
    executable = output / "cozyzone-server.exe"
    subprocess.run(["go", "build", "-o", str(executable), "./cmd/cozyzone-server"], cwd=ROOT / "server/go", check=True)
    handles = []
    processes = []
    checks = []
    server = None
    clients = {}
    seq = 0

    def log(name):
        handle = (output / name).open("w", encoding="utf-8")
        handles.append(handle)
        return handle

    def start_server(index):
        process = subprocess.Popen([str(executable), "-port", str(port), "-save-dir", str(save)],
                                   stdout=log(f"server-{index}.log"), stderr=subprocess.STDOUT)
        processes.append(process)
        for _ in range(100):
            try:
                with socket.create_connection(("127.0.0.1", port), .2):
                    return process
            except OSError:
                time.sleep(.1)
        raise AssertionError("Go server did not start")

    def start_client(role, index):
        env = dict(os.environ, APPDATA=str(output / ("profile-" + role)))
        process = subprocess.Popen([godot, "--headless", "--path", str(ROOT), "--audio-driver", "Dummy",
                                    "-s", "res://tools/map_coop_client.gd", "--", "--control=" + str(control),
                                    "--role=" + role, "--uid=" + UIDS[role], "--token=" + TOKENS[role],
                                    f"--host=ws://127.0.0.1:{port}"], cwd=ROOT, env=env,
                                   stdout=log(f"client-{role}-{index}.log"), stderr=subprocess.STDOUT)
        processes.append(process)
        clients[role] = process

    def phase(name, a=None, b=None, allow_exit=False):
        nonlocal seq
        seq += 1
        write(control / "command.json", {"seq": seq, "A": a or {}, "B": b or {}})
        reports = {role: wait_file(control / f"{role}-{seq}.json", [] if allow_exit else [process], 45)
                   for role, process in clients.items()}
        for role, report in reports.items():
            assert not report["failures"], (name, role, report["failures"])
        checks.append(name)
        print("PASS", name, flush=True)
        return reports

    def same_zone(name, count=1):
        reports = phase(name)
        assert all(report["remote_count"] == count for report in reports.values()), (name, reports)
        return reports

    try:
        server = start_server(1)
        for role in UIDS:
            start_client(role, 1)
        for role in UIDS:
            ready = wait_file(control / f"{role}-0.json", [clients[role]])
            assert ready["connected"] and not ready["failures"], ready
        doors = {"market_mill": "SecretDoor2", "market_bakery": "BakeryDoor",
                 "market_smithy": "SmithDoor", "market_seeds": "SeedsDoor"}
        for scene in ["station_path", "stream_valley", "windmill_market", "market_mill", "market_bakery", "market_smithy", "market_seeds", "whispering_woods", "mirror_lake", "starlight_hill", "tiny_city", "mine", "tiny_ski"]:
            entry = {"action": "scene", "scene": scene}
            if scene in doors:
                entry.update(action="door", key=doors[scene])
            phase("enter " + scene, entry, entry)
            same_zone("avatars in " + scene)
            moved = phase("move in " + scene, {"action": "move"}, {"action": "move"})
            observed = same_zone("movement relay in " + scene)
            for role, other in [("A", "B"), ("B", "A")]:
                peer = next(p for p in observed[role]["peers"] if p["uid"] == UIDS[other])
                assert abs(peer["x"] - moved[other]["x"]) < 2 and abs(peer["y"] - moved[other]["y"]) < 2, (scene, peer, moved[other])
            if scene == "market_bakery":
                taste = phase("independent bakery choices", {"action": "taste"}, {"action": "taste"})
                assert taste["A"]["taste"] == "crust" and taste["B"]["taste"] == "soup"
            if scene == "market_seeds":
                plants = phase("personal nursery visit", a={"action": "plant"})
                assert plants["A"]["planted"] and not plants["B"]["planted"]
            if scene in doors:
                leave = {"action": "door", "key": "ExitDoor", "scene": "windmill_market"}
                phase("walk out of " + scene, leave, leave)
                same_zone("friends meet outside " + scene)
        phase("visit A's legacy farm", {"action": "visit", "owner": UIDS["A"]}, {"action": "visit", "owner": UIDS["A"]})
        farm_reports = same_zone("owner and visitor share the yard")
        assert all(r["owner"] == UIDS["A"] and r["fertilizers"].get("free_cottage_yard_10_34") == "quality_fertilizer" for r in farm_reports.values())
        phase("visitor waters legacy crop", b={"action": "water", "owner": UIDS["A"]})
        reports = phase("watering reaches both clients")
        assert all(r["plots"]["yard_plot_carrot"]["watered"] for r in reports.values())
        assert reports["A"]["swings"] == ["water"] and not reports["B"]["swings"], reports
        checks.append("visitor's watering animation plays once on the owner's screen")
        phase("private interior transition", {"action": "scene", "scene": "cottage_interior"}, {"action": "scene", "scene": "cottage_interior"})
        same_zone("visitor visible inside the house")
        phase("owner disconnects", {"action": "disconnect"})
        reports = phase("disconnect removes remote avatar")
        assert reports["B"]["remote_count"] == 0
        phase("owner reconnects", {"action": "reconnect"})
        phase("return to public station", {"action": "scene", "scene": "station_path"}, {"action": "scene", "scene": "station_path"})
        same_zone("reconnected avatars meet")
        phase("disconnect before server restart", {"action": "disconnect"}, {"action": "disconnect"})
        time.sleep(.5)
        server.terminate()
        server.wait(10)
        # Advance only the isolated fixture clock into the evening visiting window.
        world = read(save / "world.json")
        world["clock_minutes"] = 1200
        write(save / "world.json", world)
        server = start_server(2)
        phase("reconnect after Go restart", {"action": "reconnect"}, {"action": "reconnect"})
        phase("restore farm after restart", {"action": "visit", "owner": UIDS["A"]}, {"action": "visit", "owner": UIDS["A"]})
        reports = same_zone("legacy farm survives restart")
        assert all(r["plots"]["yard_plot_carrot"]["watered"] for r in reports.values())
        lane = {"action": "scene", "scene": "windmill_market", "spawn": "FromXing"}
        phase("meet outside the florist's house", lane, lane)
        front = {"action": "door", "scene": "mei_home", "key": "MeiDoor"}
        phase("walk across cherry lane and enter grandma's", front, front)
        same_zone("both players in the same house")
        tea = phase("independent tea recipes", {"action": "tea"}, {"action": "tea"})
        assert tea["A"]["tea"] == "spoon" and tea["B"]["tea"] == "petals"
        for room, key in [("windmill_market", None), ("market_smithy", "SmithDoor"), ("smith_loft", "LoftStairs")]:
            step = {"action": "door" if key else "scene", "scene": room, "key": key}
            phase("evening visit " + room, step, step)
            same_zone("evening avatars in " + room)
        ribbons = phase("independent ribbon choices", {"action": "ribbon"}, {"action": "ribbon"})
        assert ribbons["A"]["ribbon"] == "gold" and ribbons["B"]["ribbon"] == "blue"
        phase("finish clients", {"action": "quit"}, {"action": "quit"}, allow_exit=True)
        for role, process in clients.items():
            assert process.wait(10) == 0, (role, "client exit code")
            text = (output / f"client-{role}-1.log").read_text(encoding="utf-8", errors="replace")
            assert not any(marker in text for marker in ["SCRIPT ERROR:", "ERROR:", "instances were leaked", "ObjectDB instances leaked", "resources still in use"]), (role, "client lifecycle log", text[-1000:])
        time.sleep(.5)
        for role, uid in UIDS.items():
            record = read(save / "players" / f"{uid}.json")
            old = originals[f"players/{uid}.json"]
            for field in ["coins", "inventory", "greenhouse_plots", "greenhouse_bonus_slots", "personal_story_flags"]:
                assert record[field] == old[field], (role, field, record[field], old[field])
            assert record["story_events"]["family_tea"]["choice"] == ("spoon" if role == "A" else "petals")
            assert record["story_events"]["loft_ribbon"]["choice"] == ("gold" if role == "A" else "blue")
            assert ("shop_seedling" in record["story_events"]) == (role == "A")
            assert record["story_events"]["bakery_first_taste"]["choice"] == ("crust" if role == "A" else "soup")
            farm = read(save / "farms" / f"{uid}.json")
            old_farm = originals[f"farms/{uid}.json"]
            for field in ["owner_uid", "tilled_plots", "plot_fertilizers", "placed_machines", "farmhouse_level", "farm_buildings", "friend_perms"]:
                assert farm[field] == old_farm[field], (role, field)
            expected_plots = json.loads(json.dumps(old_farm["farm_plots"]))
            if role == "A":
                expected_plots["yard_plot_carrot"]["watered"] = True
            assert farm["farm_plots"] == expected_plots, (role, "crop state")
        checks.append("legacy assets, permissions and personal progress preserved")
        write(output / "result.json", {"ok": True, "checks": checks, "transport": "Go WebSocket + two Godot processes", "synthetic_legacy_fixtures": True})
        print(f"Map co-op checks={len(checks)} failures=0\n{output}", flush=True)
    except Exception as error:
        write(output / "result.json", {"ok": False, "checks": checks, "error": repr(error)})
        raise
    finally:
        for process in reversed(processes):
            if process.poll() is None:
                process.terminate()
                try:
                    process.wait(10)
                except subprocess.TimeoutExpired:
                    process.kill()
        for handle in handles:
            handle.close()


if __name__ == "__main__":
    main()
