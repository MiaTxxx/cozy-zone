# Repository Guidelines

## Project Structure

Cozy Zone starts at `scenes/ui/title_screen.tscn`. Pair scenes in `scenes/` with GDScript in the corresponding `scripts/` subdirectory (`entities/`, `ui/`, `world/`, or `net/`). Shared managers such as `GameState` and `SaveManager` live in `scripts/autoload/`.

Store art, maps, fonts, and audio in `assets/`. Themes, shaders, and the valid node list belong in `resources/`. The Go WebSocket server lives in `server/go/`. Use `tools/` for generators and Godot tests, `deploy/` for server deployment, and `docs/` for the GitHub Pages site.

## Build and Development

Run Godot 4.7.2 commands from the repository root.

- `godot --headless --path . --import` imports assets on a fresh checkout.
- `godot --path .` launches the game.
- `godot --headless --path . --export-release "Windows Desktop" build/windows/CozyZone.exe` builds the Windows client. Install matching export templates and create `build/windows/` first.

Run these commands from `server/go/` with Go 1.24 or newer.

- `go run ./cmd/cozyzone-server -save-dir ../../build/server-data` starts the server on TCP port 7778 with saves under the ignored `build/` directory.
- `go build ./...` checks that all server packages compile.

## Coding Style and Naming

Indent GDScript with tabs. Use `snake_case` for files, functions, and variables, `PascalCase` for classes and autoloads, and `UPPER_SNAKE_CASE` for constants. Prefer typed parameters and return values. Format changed Go files with `gofmt`.

## Testing

Run `godot --headless --path . -s res://tools/verify_game.gd` for core regressions. Substitute `verify_hybrid_mp.gd` for multiplayer rules or `playtest_scene_targets.gd` for map accessibility. These standalone `SceneTree` scripts exit with zero on success.

Name Godot checks `verify_*.gd` and scenario tests `playtest_*.gd`. Add Go tests as `TestXxx` functions in `*_test.go` files and run `go test ./...` from `server/go/`. Add a regression case for each bug fix. No numeric coverage threshold is configured.

## World and Catalog Changes

When changing facilities, update both `scenes/world/` and `tools/build_world_scenes.gd`. Run `python tools/generate_valid_nodes.py` after changing interaction IDs. For node list or economy changes, run `python tools/export_server_catalog.py`, then copy `server/data/catalog.json` to `server/go/internal/catalog/catalog.json` before rebuilding the server.

## Commits and Pull Requests

Recent commits often use scoped subjects such as `feat(server): add farm permissions` or `chore(website): refresh screenshots`. Keep each commit focused. In pull requests, describe the player-visible changes, link relevant issues, list checks run, and include screenshots for visual changes.
