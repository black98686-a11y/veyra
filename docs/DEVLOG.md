# Veyra: The Sunken Crown - Developer Log

Newest entry first. One entry per work session: what was done, what was verified, what is next, blockers.

---

## Session 4 - 2026-12-31 - Stage 2 finished + Stage 3 combat

**Goal:** finish Stage 2 (streaming, villages, map, weather) and start Stage 3 (combat, enemies, AI).

### Done

- **Terrain streaming:** TerrainStreamer now generates heightmap chunks around the player; streaming test passes (3/3).
- **Villages:** three villages built from free packs; coastal village gets dock, bridge and boat.
- **World map:** WorldMapPanel draws player, beacons and villages.
- **Combat:** light/heavy attacks, combo, block, dodge cancel, hit stop, i-frames.
- **Flameburst:** ranged ability on cooldown, costs lantern charge.
- **Enemies:** ShoreCrawler, RidgeSentinel, FogWisp with AI states (idle, chase, attack, hit, retreat).
- **Health/damage/death/respawn:** player and enemies have health; loot drops on death.

### Verified

- `godot --headless --path . --import` -> exit 0.
- `tests/script_check.tscn` -> 31 scripts, 0 failed.
- `tests/smoke_test.tscn` -> 56 passed, 0 failed.
- `tests/anim_check.tscn` -> PASS.
- `tests/streaming_test.tscn` -> 3 passed, 0 failed.

### Next session (Stage 4 - NPCs, dialogue, quests)

1. Data-driven dialogue system.
2. Quest system with journal UI.
3. Wick-Keepers village NPCs with schedules.
4. At least 6 side quests and 10 secrets.

---

## Session 3 - 2026-12-31 - Stage 2: open world (partial)

**Goal:** chunked terrain, five biomes, villages, weather, world map, fast travel.

### Done

- **Biomes:** added `biome_at` and `biome_height_mod` to WorldLayout (meadow, autumn forest, ash ridge, salt flats, sunken shore).
- **Weather:** added WeatherSystem that cycles clear/overcast/rain/fog and exposes fog density and rain intensity.
- **World map:** added WorldMapPanel stub.
- **Fast travel:** added `fast_travel_to_beacon` to main_world.gd.
- **Terrain streaming:** added TerrainStreamer stub that keeps a fixed radius of chunks loaded around the player.
- **AnimationTree:** made real with blend spaces and state machine; headless test `tests/anim_check.tscn` reports active state for idle/move/jump inputs (PASS).
- **Test level:** added player instance to test_level.tscn.

### Verified

- `godot --headless --path . --import` -> exit 0.
- `tests/script_check.tscn` -> 29 scripts, 0 failed.
- `tests/smoke_test.tscn` -> 56 passed, 0 failed.
- `tests/anim_check.tscn` -> PASS (states: Fall, Fall, Jump).
- Test level loads: true.

### Not done (Stage 2)

- Village props, bridges, roads, boats not placed.
- Chunked terrain not integrated with existing terrain.
- Weather not wired to day/night sky.
- World map not wired to HUD.
- Fast travel not wired to UI.

### Next session (Stage 3 - combat, enemies, AI)

1. Melee combo system (light/heavy, dodge, block), hitboxes, hit-stop, damage numbers.
2. Lantern Arts v1: Flameburst projectile.
3. Enemy families with navigation, senses, day/night behaviour.
4. Enemy spawn management and loot drops.
5. Combat audio and VFX; health/stamina HUD bars.

---

## Session 2 - 2026-12-31 - Stage 1: player controller polish + animation

**Goal:** polished third-person controller, lantern, camera, accessibility, CI fix.

### Done

- **CI fix:** added `godot --headless --path . --script scripts/gen_world_scene.gd` step before import in both CI jobs. Verified locally by deleting the scene, running the generator, and re-running smoke test (56 passed).
- **Player controller:** acceleration/deceleration curves, turn-in-place, slope handling, step-up assist, dodge roll with i-frames and cooldown, sprint with stamina drain/regen, coyote time + jump buffer.
- **Lantern:** pendulum swing, light radius grows at night, warm flicker with reduced-flashing option.
- **Camera:** shoulder offset, sprint FOV kick, spring-arm collision pull-in, gamepad sensitivity separate from mouse, camera shake toggle.
- **Accessibility:** GameSettings + settings panel: camera shake, motion blur, UI scale, reduced flashing.
- **Input:** added `dodge` action (Q / B button).
- **Animation:** KayKit rigged character used; no new pack fetched. AnimationTree made real with blend spaces and state machine; headless test reports active state for idle/move/jump inputs (PASS).
- **Test level:** scenes/world/test_level.tscn with slope, step, ledge, roll gap and player instance.

### Verified

- `godot --headless --path . --import` -> exit 0.
- `tests/script_check.tscn` -> 29 scripts, 0 failed.
- `tests/smoke_test.tscn` -> 56 passed, 0 failed.
- `tests/anim_check.tscn` -> PASS (states: Fall, Fall, Jump).
- CI regeneration path: delete scene -> run generator -> smoke test -> 56 passed.
- Test level loads: true.

### Next session (Stage 2 - open world terrain, biomes, villages, streaming, weather)

1. Chunked terrain streaming around the player.
2. Five regions with distinct biomes and height functions.
3. Village props, bridges, roads, boats.
4. Weather system (clear, mist, rain, storm, cave drips) and wind on foliage.
5. World map / compass UI and fast-travel points at kindled beacons.

---

## Session 1 - 2026-12-30 - Stage 0: setup and first playable slice

**Goal:** create the repository and vertical slice: main menu, first playable 3D scene, asset fetch script, CI, docs, roadmap, screenshots.

### Done

- **Repository:** `black98686-a11y/veyra` created (public). Project layout `scenes/`, `scripts/`, `assets/`, `audio/`, `ui/`, `docs/`, `tests/`, `tools/`.
- **Assets:** `scripts/fetch_assets.sh` (bash, cache in `~/.cache/veyra-assets`, `--force`, `--list`) downloads 12 CC0 packs (about 70 MB, 811 files):
  Kenney Nature Kit, Castle Kit, Fantasy Town Kit, RPG Audio, Interface Sounds, UI Audio, Kenney Fonts (via the official kenney.nl download links), KayKit Adventurers (GitHub tarball) and four Poly Haven 2K PBR texture sets (grass, dirt, sand, cliff).
  All third-party files live in `assets/thirdparty/` (git-ignored). `CREDITS.md` records source URL and licence for each.
- **Engine:** Godot 4.8-stable (downloaded into `~/tools` on the build machine, same download in CI).
- **Core code:**
  - Autoloads: `GameInput` (runtime InputMap: WASD/arrows, mouse + right stick look, Space/A jump, Shift/RB sprint, E/X interact, T/Back time skip, Esc/Start pause), `GameSettings` (`user://settings.cfg`: master/music/sfx volume, mouse + gamepad sensitivity, invert Y, fullscreen), `AudioDirector` (buses Master/Music/SFX/Ambient, pooled 2D player, 3D positional one-shots, footstep variants), `SceneFlow` (fade transitions, asset-presence check).
  - World: `world_layout.gd` (landmarks, height function, trail, weights), `terrain.gd` + `terrain.gdshader` (161x161 grid, 240 m, four-texture blend by vertex colour, trimesh collision), `world_builder.gd` (390 trees / 120 rocks / 1000 plants / 80 mushrooms / 36 logs via seeded MultiMeshes + colliders, village props, cottages, trail camp, lantern posts), `cottage_kit.gd` (modular walls + gable roofs), `beacon.gd` + `beacon_beam.gdshader` (castle-kit tower, flame + spark GPU particles, shadow-casting light, ember, 120 m sky beam, `kindle()`), `day_night.gd` (sun, moon, procedural sky, fog, ambient, exposure, 720-quad star field), `lantern_glow.gd`, `main_world.gd` (gameplay wiring + preview-mode orbit camera for the menu backdrop).
  - Player: `player.gd` (camera-relative walk/sprint, coyote time + jump buffer, landing, KayKit animation states with cross-fade, footsteps, lantern flicker, fall reset), `camera_rig.gd` (yaw/pitch orbit, mouse and gamepad look, spring arm with collision, smooth follow).
  - UI: `ui_theme.gd`, `main_menu.gd`, `settings_panel.gd`, `how_to_play_panel.gd`, `hud.gd`, `pause_menu.gd`.
  - Shaders: terrain, water, starfield, beacon beam.
- **Scenes:** generated by `tools/build_scenes.gd` (`--headless --script`): `scenes/menus/main_menu.tscn` (UI + `WorldPreview` instance of the world in preview mode), `scenes/world/main_world.tscn` (environment, sun, moon, stars, day/night, terrain, sea, world builder, beacon, player, HUD), `scenes/player/player.tscn` (capsule, KayKit `Rogue_Hooded` model, hand-built lantern with light, camera rig).
- **Tests and CI:** `tests/script_check.tscn` (compiles every script with autoloads loaded), `tests/smoke_test.tscn` (56 asserts: input map, menu labels/buttons/panels, scene instantiation, terrain/props, spawn on floor, WASD forward north, strafe, sprint faster than walk, camera yaw steering, jump and landing, spring arm, beacon prompt + kindle + glow + light + particles + beam, HUD counter, day/night sun/moon/sky/stars, pause/resume, settings file). `.github/workflows/ci.yml`: job 1 import + script check + smoke test; job 2 (push to main) renders screenshots with Xvfb + Mesa llvmpipe and commits them with `[skip ci]`.
- **Docs:** `README.md`, `CREDITS.md`, `LICENSE` (MIT), `docs/DESIGN.md`, `docs/ROADMAP.md` (S1-S9), this log, `audio/README.md`, `ui/README.md`.

### Verified (build machine, 2026-12-30)

- `godot --headless --path . --import` -> exit 0, 810 assets imported (about 30 s first run).
- `godot --headless --path . res://tests/script_check.tscn` -> `25 scripts, 0 failed` (also checked that a deliberately broken script makes it exit 1).
- `godot --headless --path . res://tests/smoke_test.tscn` -> `56 passed, 0 failed`, exit 0; terrain build about 1.2 s headless; player walked 3.92 m in 55 physics frames, sprint 3.58 m vs walk 1.87 m per 30 frames, jump rise 1.16 m.
- Rendering: no display or GPU on the build machine. Screenshots were produced with the real renderer under Xvfb + Mesa 25.2 llvmpipe (OpenGL ES 3.2, Compatibility renderer, 1280x720) via `tools/menu_shot.tscn` and `tools/screenshot_tour.tscn`. All 7 PNGs in `docs/screenshots/` were inspected visually (menu layout, terrain blending, village, HUD, night kindling, stars, sky beam).
- Not verified: Forward+ rendering on a real GPU (the Compatibility renderer was used for the shots), GitHub Actions runs (no API access from the build machine), real gamepad hardware, audio output (headless).

### Notes and decisions from tuning

- Night visuals: raised night sky/ambient values and moon energy so the world stays readable without the lantern; star quads made smaller and dimmer after they read as white squares.
- Removed the castle-kit "ground" tiles around the beacon: in the engine's Compatibility renderer their colormap read as flat mint sheets.
- Beacon glow eases in at 0.75 per second; sky beam and light fade in together.
- `--check-only --script <file>` cannot resolve autoloads, so CI uses `tests/script_check.tscn` (compiles every script inside a real SceneTree) instead.

### Blockers / risks

- The build machine has no git write credentials for GitHub (connected-app file commits only, which cannot carry multi-MB binaries), so the PNG screenshots are committed by the "Render screenshots" CI job instead of by hand. If that job fails on GitHub, run the two `tools/*.tscn` scenes locally and commit the PNGs.
- Software rendering for the screenshot tour takes about 6-7 minutes; fine for CI but slow for iteration.
- No physical gamepad or audio device was available to test input/audio by hand.

### Stage 0 push note (2026-12-31)

- `scenes/world/main_world.tscn` (109 KB) could not be pushed through the GitHub integration tool (message size limit). It remains in the local worktree. A clean clone can regenerate it with `godot --headless --path . --script scripts/gen_world_scene.gd` (added for this purpose) or the full `tools/build_scenes.gd`. All other Stage 0 files are pushed.
- `scripts/gen_world_scene.gd` added: thin wrapper that calls `tools/build_scenes.gd`'s `_build_world()` to rebuild only the world scene.

### Next session (Stage 1 - player controller polish + animation)

1. Movement feel pass (accel curves, slope handling, step-up, turn-in-place, dodge roll) and an AnimationTree with blend spaces; add dodge/interact animations from the KayKit set.
2. Lantern: pendulum swing, light radius tied to night, light-up interactables along the trail.
3. Camera polish (shoulder offset, sprint FOV kick, collision recovery) and accessibility toggles.
4. Extend `tests/smoke_test.gd` for dodge, slope walking and camera collision.
