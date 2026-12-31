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

## Stage 2 - Finished (Day 8-12)
- 5 beacons placed across the island; kindling tracks count and updates spawn point.
- 3 villages built with houses, fences, wells, market stalls, paths, lantern posts; coastal village has dock, bridge, boat.
- World map shows player, 5 beacons, 3 villages; fast travel only at kindled beacons.
- Compass shows cardinal direction from camera yaw.
- Weather cycle and day/night sky run with fog density.
- Terrain streaming test: 3 passed, no gaps.
- Smoke test: 52 passed, 0 failed.

## Stage 3 - Combat (Started Day 13)
- Melee: light/heavy, 3-hit combo, block, dodge cancel, hit stop, i-frames on roll.
- Flameburst: cooldown, lantern charge cost, lights enemies.
- Enemies: ShoreCrawler (charge), RidgeSentinel (guard/block), FogWisp (circle/fire).
- Health, damage, death, respawn at last kindled beacon, loot drops.
