# Veyra Devlog

## Stage 0 - Setup (Day 1)
- Initialized Godot 4 project structure.
- Created project.godot with autoloads: GameInput, GameSettings, AudioDirector, SceneFlow.
- Built terrain streamer, world layout, day/night cycle, beacon, player, camera rig.
- Created smoke test, script check, anim check, streaming test.
- Added VeyraTheme, VeyraHud, VeyraPauseMenu, main menu.

## Stage 1 - Polish (Day 2-3)
- Fixed player.tscn transforms (13-value Transform3D -> 12-value).
- Fixed test_level.tscn ext_resource ordering.
- Rewrote terrain streamer with StaticBody3D chunks, trimesh collision, terrain shader material.
- Fixed chunk positioning (index transposition bug).
- Wired weather system to day/night fog via weather_changed signal.
- Wired world map panel to HUD, toggled with M key.
- Added compass label to HUD showing cardinal direction from camera yaw.
- Smoke test: 53 passed, 0 failed.
- Script check: 36 scripts, 0 failed.
- Streaming test: 3 passed, 0 failed.
- Anim check: PASS.
- Pushed docs, game_input, hud, world_map, main_world, terrain_streamer, build_scenes, player.tscn, test_level.tscn.

## Stage 2 - World (Day 4-7)
- Terrain streamer: real chunked streaming with fixed positioning, material, collision.
- Weather system: added to world scene, wired to day/night fog.
- World map: wired to HUD, toggled with M key, shows player/beacons/villages.
- Compass: added to HUD, updated from camera yaw.
- Player.tscn: all transforms fixed to 12 values.
- Test level: ext_resource ordering fixed.
- Docs: DEVLOG.md and ROADMAP.md updated.

## Stage 2 - Remaining (Day 8-10)
- Need to finish: 5 beacons (only 1 exists), 3 villages (0 exist), world map real (stub), compass real (stub).
- Next: villages, docks, bridges, boats, fast travel multi-beacon.
