# Veyra: The Sunken Crown

**An open-world fantasy action-adventure built in Godot 4 with GDScript.**
A drowned kingdom's light is returning. You are the last lantern-bearer. Restore the five lost beacons across floating island ruins, villages and a sea-cave underworld.

> Stage 0 (setup) is complete: the title screen and the first playable area, **Emberlight Shore**, are in this repository.
> Built by Ibtasham (`black98686-a11y`) with Freebuff.

![Main menu](docs/screenshots/00_main_menu.png)

## Quick start (from a clean clone)

Requirements: **Godot 4.8-stable** (standard build, not .NET), `bash`, `curl`, `unzip`, `python3`.

```bash
git clone https://github.com/black98686-a11y/veyra.git
cd veyra

# 1. Download the free CC0 asset packs (about 70 MB, written to assets/thirdparty/)
bash scripts/fetch_assets.sh

# 2a. Play from the editor: open project.godot in Godot 4.8 and press F5
# 2b. Or run from the command line:
godot --path . --import      # first time only: imports the fetched models, textures, audio
godot --path .
```

The third-party assets are **not** stored in git (they are big binaries and all of them are free downloads).
`scripts/fetch_assets.sh` fetches them again at any time; everything else is committed.

## What you can play in stage 0

- **Main menu** with a live 3D backdrop of Emberlight Shore at sunset: *Begin Journey*, *Settings* (volumes, mouse/gamepad sensitivity, invert Y, fullscreen), *How to play*, *Quit*. Works with mouse and gamepad.
- **Emberlight Shore**, a 240 m island: procedural terrain with four blended PBR ground materials (Poly Haven grass, dirt, sand, cliff rock), a 390-tree forest of Kenney Nature Kit autumn/green/pine trees, 120 rocks, 1000 undergrowth plants, mushrooms, logs.
- **A village** built from the Kenney Fantasy Town Kit: modular cottages, a windmill, fountain, market stalls, a cart, fences and flickering lantern posts.
- **A trail camp** where you wake, with campfire, tents and a sign, and lantern posts along the dirt trail to the village and the beacon hill.
- **Aurel's Lantern**, the first beacon: a 14 m castle-kit tower on the highest plateau, lit by the player. When kindled it gets a flame (GPU particles), a warm shadow-casting light, embers and a 120 m sky beam.
- **The lantern-bearer**: an animated hooded character (KayKit Adventurers) with a hand-built lantern (ember core + light). Walk, sprint, jump, land; camera-relative movement.
- **Third-person camera**: mouse look, gamepad right stick, spring arm with collision.
- **Day/night sky**: sun, moon, stars, procedural sky, fog, ambient light and exposure all follow a 24 hour clock. Hold `T` (or gamepad *Back*) to hasten time.
- **HUD**: current quest, beacon counter, clock with time of day, context prompt, toast messages and a pause menu (*Resume*, *Settings*, *Return to menu*, *Quit*).

### Controls

| Action | Keyboard + mouse | Gamepad (Xbox style) |
| --- | --- | --- |
| Move | `W A S D` or arrow keys | Left stick |
| Sprint | `Shift` | Right bumper / L3 |
| Jump | `Space` | `A` |
| Look | Mouse | Right stick |
| Kindle beacon | `E` (or `F`) | `X` |
| Hasten time | Hold `T` | Back / Share |
| Pause | `Esc` | Start |

## Checks

```bash
godot --headless --path . --import                        # import fetched assets
godot --headless --path . res://tests/script_check.tscn  # compiles every GDScript (autoloads available)
godot --headless --path . res://tests/smoke_test.tscn     # 56 automated checks, exit code 0/1
```

GitHub Actions (`.github/workflows/ci.yml`) runs the same import, the script compile check and the smoke test on each push. A second job renders the screenshots in `docs/screenshots/` on a real renderer (Xvfb + Mesa llvmpipe) and commits them when they change.

To render the screenshots locally on a machine with a display (or under `xvfb-run`):

```bash
godot --path . --rendering-driver opengl3 --resolution 1280x720 res://tools/menu_shot.tscn
godot --path . --rendering-driver opengl3 --resolution 1280x720 res://tools/screenshot_tour.tscn
```

| Screenshot | What it shows |
| --- | --- |
| `docs/screenshots/00_main_menu.png` | Title screen over the live Emberlight Shore backdrop |
| `docs/screenshots/01_spawn_emberlight_shore.png` | Spawn rise: trail, village, beacon hill, HUD |
| `docs/screenshots/02_village_square.png` | Emberlight village: cottages, fountain, stalls |
| `docs/screenshots/03_beacon_dusk_unlit.png` | Aurel's Lantern at dusk, prompt `[E] Kindle Aurel's Lantern` |
| `docs/screenshots/04_beacon_night_kindled.png` | The same spot after kindling, at night |
| `docs/screenshots/05_beacon_night_wide.png` | Wide night view of the burning beacon and its sky beam |
| `docs/screenshots/06_trail_forest_morning.png` | Walking the Lantern Trail with the lit beacon behind |

## Project layout

```
project.godot            Godot 4.8 project (Forward+ renderer)
icon.svg                 Project icon
scenes/
  menus/main_menu.tscn   Title screen (UI over a live world preview)
  world/main_world.tscn  Emberlight Shore: environment, terrain, sea, props, beacon, player, HUD
  player/player.tscn     Lantern-bearer character + camera rig
scripts/
  autoload/              GameInput, GameSettings, AudioDirector, SceneFlow
  player/                player.gd (controller), camera_rig.gd (third-person camera)
  world/                 world_layout.gd, terrain.gd, world_builder.gd, cottage_kit.gd,
                         beacon.gd, day_night.gd, lantern_glow.gd, main_world.gd
  ui/                    ui_theme.gd, main_menu.gd, hud.gd, pause_menu.gd,
                         settings_panel.gd, how_to_play_panel.gd
  fetch_assets.sh        Downloads every third-party asset (CC0)
assets/
  shaders/               terrain, water, starfield, beacon beam
  thirdparty/            (git-ignored) fetched packs
audio/, ui/              Reserved for stage 7/8 self-made audio and UI scenes
docs/                    DESIGN.md, ROADMAP.md, DEVLOG.md, screenshots/
tests/                   Headless smoke test + GDScript compile check
tools/                   build_scenes.gd (regenerates scenes/), screenshot_tour.*
```

## Documentation

- [docs/DESIGN.md](docs/DESIGN.md) - world, story, beacons, factions, systems, art direction
- [docs/ROADMAP.md](docs/ROADMAP.md) - stages S1 to S9 through 2027-03-01
- [docs/DEVLOG.md](docs/DEVLOG.md) - per-session progress, decisions, blockers
- [CREDITS.md](CREDITS.md) - every asset, its author, source URL and licence (all CC0)

## Licence

Game code and original content: MIT (see `LICENSE`). Third-party assets: CC0 1.0 (see `CREDITS.md`).
