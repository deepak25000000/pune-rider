# PUNE//RIDER — Deccan Streets (v0.2.1 alpha)

A Linux-first, offline-capable, open-source arcade motorcycle game made entirely with Godot 4 and original procedural geometry. No proprietary assets, paid APIs, accounts or runtime subscriptions. Target: affordable laptops and browsers.

## Play from source (no installation of additional tools)

1. Unzip the archive to your home directory, e.g. `~/PuneRider_v0.2.1`.
2. In Godot Project Manager, click **Import**, select `project.godot` in the extracted folder, then **Import & Edit**.
3. Keep **Compatibility** renderer. Press **F5** to run the main scene. It starts on the street with the first delivery active.
4. Hold W or Up to accelerate, A/D to steer, S/Down to brake/reverse. Follow the gold minimap marker; stop or slow below 25 km/h inside a gold ring to collect or deliver.

| Key | Function |
|---|---|
| W A S D / arrows | Accelerate, steer, brake/reverse |
| M | Next delivery |
| G | Garage; purchase and select bikes |
| T | North Sprint time trial with personal-best ghost |
| N / L | Toggle monsoon / night |
| C | First-person / chase camera |
| R | Return to central garage |
| J | Experimental LAN riding (native only) |
| B | Toggle synthesized engine sound |
| P / Esc | Pause or resume |
| H | Help |

Stop at the central intersection to refuel and repair for free. The controls also have on-screen buttons. Save data is stored in `user://pune_rider_v2.json`. Web browser saves depend on browser storage policy. No analytics, ads or personal data collection are built in.

## Linux validation

Godot 4.3+ standard edition (development target: 4.8 shown in the user's screenshot), Python 3, Bash. The native executable can be launched by its full path; there is no need to add it to PATH. If `godot` is not a terminal command, locate your downloaded executable and substitute its full path below.

```bash
cd ~/PuneRider_v0.2.1
GODOT_BIN="$HOME/Downloads/YOUR_GODOT_EXECUTABLE" bash tools/check.sh
```

If Godot is available as `godot`, run `bash tools/check.sh`. The check script runs the Python tests, imports resources and launches an isolated headless test of the mission transitions, garage, streaming and time trial. The marker `PUNE_RIDER_SMOKE_OK` must appear. Report `build/import.log`, `build/parser.log` and `build/smoke.log` if a failure occurs. The engine was not available in the authoring environment, so the headless Godot checks and actual riding playtest are pending.

## Export / publish with zero budget

From Godot, install **Editor > Manage Export Templates** for your exact editor version (free). The supplied presets are Linux x86_64 and single-threaded Web. Open Project > Export, choose a preset, and export; or use `GODOT_BIN=/path/to/godot bash tools/build.sh` after validating the project. The build script produces `build/PuneRider-linux.zip` and `build/PuneRider-web.zip`. The Web ZIP has index.html at its root. Test the web build using `python3 -m http.server 8000 --directory build/web`, then navigate to http://localhost:8000. Do not double-click the exported HTML to test Godot Web builds.

For public release create a free itch.io project, choose HTML as the game kind, upload the web ZIP, mark it playable in the browser, and include a link to the exact matching public source revision and licence notices. No paid domain or app-store registration is needed. Native LAN is not available in the browser. Build artifacts are not included in the source ZIP because the matching Godot executable/templates could not be run here.

## Architecture

- `scripts/game.gd`: arcade controller, bike visuals, economy, tasks, camera, HUD, save, audio, replay.
- `scripts/city.gd`: deterministic 64 m chunks, geometry, roads, scenery, fictional districts.
- `scripts/minimap.gd`, `rain.gd`: inexpensive 2D overlays.
- `scripts/lan.gd`: experimental native pose sharing over a trusted local network.
- `data/missions.json`: editable mission definitions.
- `tools/osm_to_world.py`: offline conversion of OSM XML into projected road/building data. The current renderer does **not** consume the converted data; real-map integration is a future milestone.
- `tests/`: Python converter validation. `tools/check.sh` also invokes the Godot integration smoke test.

See `docs/ROADMAP.md`, `docs/TEST_PLAN.md`, `docs/RELEASE.md`, and `CREDITS.md` for completion gates and limitations.

## v0.2.1 parser hotfix

Renamed the custom `sign()` helper to `add_signboard()` in all scripts, avoiding the GDScript global math function. Added explicit numeric types in two loop calculations, renamed an inner LAN avatar variable, added regression checks, and included a public-repository-only Linux GitHub Actions workflow using Godot 4.5.1. Local Godot 4.8 and CI runs remain pending. No engine reinstall is required.
