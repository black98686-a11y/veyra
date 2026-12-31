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

## Stage 4 - NPCs, Dialogue, Quests (Day 14-20)
- 12 NPCs across 3 villages with names, roles, backstories in docs/STORY.md.
- Dialogue system with JSON data, branching, conditions, speech box UI with speaker, typed text, choices, skip/back, keyboard+gamepad.
- Quest system: 10 quests (2 main story unlocking beacons, 8 side), stages, objectives, journal, on-screen tracker, rewards.
- Story beats: opening (1st beacon), middle (3rd), closing (5th) via HUD + dialogue.
- Faction choice (Crown vs Shore) recorded in save data.
- Headless tests: quest_test, dialogue_test.

## Stage 5 - Drowned Kingdom Depths (Day 21-28)
- Sea cave dungeon: water, tide timing, air pockets, boss room.
- Sunken ruin dungeon: collapsing floors, dark puzzle room, boss room.
- Bosses: Tide Caller (sea cave), Crown Warden (sunken ruin), plus Beacon Guardian at each beacon.
- Each boss has 2-3 attack patterns with stagger window and health bar.
- Loot: drop tables per enemy/boss, item rarity weights, chests with unique rewards.
- New materials: pearl, relic, tideglass (dungeon-only).
- Beacon ritual: hold lantern, defend wave while light builds, then kindle.
- Headless tests: dungeon_load_test, boss_test, loot_test.

## Stage 6 - Inventory, Equipment, Crafting, Skills, Save/Load (Day 29-40)
- Inventory: 24-slot grid, stacking, sorting, descriptions. Coins, fuel, materials.
- Equipment: lantern, cloak, charm slots with stat changes and compare text.
- Crafting: recipe book (8 recipes), timed workbench, missing material report.
- Skills: 6-skill tree (2 branches), skill points, unlock and use.
- Save/load: 3 slots, autosave, safe load of corrupt/old files.
- Tests: inventory_test, crafting_test, skills_test, save_test.

## Stage 7 - Final Ascent and Endgame (Day 41-50)
- Crown Spire final area with three rings, wind, crumbling edges.
- Final Crown Warden with four phases, arena hazards, lantern drain.
- Dawn ritual ending, epilogue screen, fall/respawn on loss.
- Post-game state stored in save; Crown Raised mark on menu.
- Five secrets near beacons with story fragments and epilogue bonus.
- Tests: endgame_test, boss_phase_test, secrets_test.

## Stage 8 - Sound and Performance (Day 51-60)
- Generated 8 music tracks, 28 sound effects and 5 ambience loops with tools/gen_audio.py.
- AudioDirector now uses Music, SFX, Ambient and UI buses; settings save volumes; mute key toggles Master.
- Ambience layers follow weather and area.
- Audio hooks added to combat, beacons, quests, dialogue, pickups and boss phases.
- Debug FPS/frame-time readout behind F3; terrain chunk budget remains 25 chunks.
- Performance: busy village peak chunks 25, frame 0.038 ms; boss arena frame 0.038 ms.
- Tests: audio_test (123 passed), perf_test (3 passed).

## Stage 9 - UI, Menus and Settings (Done)
- Title screen with dark sea backdrop, floating islands, lit lantern, title, New Game/Continue/Settings/Credits/Quit, title music.
- Main menu and pause menu with keyboard/gamepad navigation, focus highlight, working back action.
- Save slot screen: 3 slots showing play time, last beacon kindled, coins. New Game picks slot, Continue loads newest slot.
- Settings screen with Audio/Video/Controls tabs. Audio volumes + live test sound. Video fullscreen/vsync/resolution/brightness. Controls keyboard remap + gamepad display. All settings save to config and restore.
- HUD polish: lantern fuel bar, beacon progress, quest tracker, coin count, damage flash, one visual style, readable at 1280x720.
- Loading screen for area changes and credits screen listing CREDITS.md credits.
- Headless ui_test added (35 passed). Existing tests green (script_check 81, smoke 52).

## Stage 10 - Release Package, Screenshots, Trailer and README (Done)
- Export presets added for Windows Desktop and Linux/X11 (export_presets.cfg); docs/BUILD.md documents build steps (templates not present on this machine, so no binary built here).
- Screenshot script tools/screenshots.gd plus tools/screenshots.tscn generate PNGs into docs/screenshots/.
- Trailer script tools/build_trailer.sh builds a 50s MP4 from screenshots and title/boss themes; MP4 kept out of repo (builds/trailer.mp4), attached to GitHub Release v0.10.
- README.md added with game description, story, controls, install/run, tests, credits and license; 3 screenshots inline.
- ui_test extended to check README-named screenshots exist.

## Stage 11 - Content Growth (Planned)
- Add more regions beyond the starting island.
- Add new quests, bosses and secrets.
- Expand dialogue and NPC content.
- Run content rounds until March.

## Stage 11 - Content Growth Round 1 (Done)
- Added region "The Ashfall Reach": burnt highland north of the map, grey ash ground, dead black trees, ember wind, lava cleft, ruined watchtower. Terrain patch via WorldLayout (ASHFALL_CENTER, height plateau), biome 5, weather weight, safe path from third village.
- Added village "Cinderhold" with four NPCs (Warden Ash, Smith Cinder, Herbalist Ember, Elder Hearth), one shop keeper, and a fast travel point that unlocks on first arrival.
- Added four quests: main_ash (main-adjacent), side_ember, side_watchtower, side_ash_glass.
- Added dungeon "The Ember Vault": four rooms (Entrance, FireChamber, TimedGate, BossRoom), fire hazard, timed gate, ember loot table.
- Added boss "The Cinder Warden": three phases, stagger window, boss track cue, unique drop ash_crown.
- Added six secrets (secret_6..secret_11) with story fragments feeding epilogue bonus.
- Added enemy types AshCrawler and EmberWisp with drop tables and respawn rules.
- Added headless test ashfall_test (16 passed); all existing tests green (script_check 89, smoke 52, ui 38, secrets 24).

## Stage 11 - Content Growth Round 2 (Glass Fen) (Done)
- Closed Ashfall gap: Ashfall Reach + Cinderhold placed in scenes/world/main_world.tscn via tools/build_scenes.gd (regenerated), runtime ensure in main_world.gd; Cinderhold fast travel point on world map UI; walk-in from nearest old region via safe path.
- Added region "The Glass Fen": marsh of shallow mirror water, reed beds, floating lantern-lilies, thin mist bridges, south of map. Biome 6, weather weight, terrain patch (GLASSFEN_CENTER/GLASSFEN_HEIGHT/GLASSFEN_RADIUS), safe path. WorldLayout constants added.
- Added village "Reedwater" with five NPCs (Warden Reed, Lily Keeper shop, Fen Herbalist, Mist Fisher, Elder Reed) with longer dialogue trees; fast travel point unlocks on first arrival.
- Added five quests: main_fen (main-adjacent) + side_lily, side_fen_herb, side_fen_fish, side_fen_faction (faction-dependent).
- Added dungeon "The Mirror Hollow": four rooms (Entrance, MirrorChamber, RisingWater, BossRoom), rising-water hazard, lily loot table.
- Added boss "The Fen Widow": three phases, stagger window, unique drop fen_crown, music cue from existing boss track.
- Added six secrets (secret_12..secret_17) with story fragments for epilogue.
- Added enemy variants FenStalker and MistLurker with drop tables and respawn rules.
- Added headless test fen_test (21 passed): loads region, village, dungeon, boss; checks quest data and secret count; checks both new fast travel points on world map. All existing tests green.

## Stage 12 - Content Growth Round 3 (Frostfall Shelf) (Done)
- Added region "The Frostfall Shelf": high frozen coastline east of the map, blue ice cliffs, frozen waterfall, snow drifts, half-sunk ice-breaker wreck, thin cracking ice. Biome 7, weather weight, terrain patch (FROSTFALL_CENTER/HEIGHT/RADIUS), safe path from the Glass Fen.
- Added village "Hearthstone" with five NPCs (Warden Frost, Smith Ice shop keeper, Herbalist Snow, Fisher Aurora, Elder Glacier) with longer branching dialogue, plus a fast travel point that unlocks on first arrival.
- Added four side quests: side_frost_ice, side_frost_herb, side_frost_fish, side_frost_choice (solvable two ways: free the trapped fisher or take the ice shard, recorded in save data via quest_branches).
- Added dungeon "The Icebound Vault": four rooms (Entrance, IceChamber, CrackingFloor, BossRoom), cracking-ice floors, falling-icicle hazard, cold loot table.
- Added boss "The Hoarfrost Chorister": three phases, stagger window, unique drop frost_crown, music cue from existing boss track.
- Added six secrets (secret_18..secret_23) with story fragments feeding epilogue bonus.
- Added enemy variants FrostCrawler and IceWisp with drop tables and respawn rules.
- Closed gaps: new enemy and boss scenes inherit audio hooks via base classes; save and fast travel checked in all three new regions. Added round3_test (26 passed): region, village, dungeon, boss, quest data, secret count, fast travel on world map, save/load round trip with all three regions unlocked. All existing tests green (script_check 103, smoke 52, ui 38, secrets 48, ashfall 16, fen 21, quest 5, dungeon_load 4, boss 6).

## Stage 13 - Content Growth Round 4 (Drowned Market) (Done)
- Added region "The Drowned Market": half-sunk city district on the coast, broken arcades, shrines, tidal canal, rising/falling water on a timer, safe roofs. Biome 8, weather weight, terrain patch (DROWNED_CENTER/HEIGHT/RADIUS), safe path from the Frostfall Shelf. Placed in main_world.tscn and streaming via build_scenes.gd.
- Added village "Saltgate" with five NPCs (Warden Salt, Smith Tide shop, Herbalist Drift, Fisher Canal, Elder Market) with branching dialogue, plus a fast travel point that unlocks on first arrival and shows on the world map.
- Added four side quests: side_drowned_tide (needs the tide timer to be solved), side_drowned_shrine, side_drowned_canal, side_drowned_market.
- Added dungeon "The Tide Vault": four rooms (Entrance, CanalChamber, RisingWater, BossRoom), rising water hazard, hidden side room, pearl-and-driftwood loot table.
- Added boss "The Harbour Serpent": three phases, stagger window, unique drop serpent_crown, music cue from existing boss track.
- Added six secrets (secret_24..secret_29) with story fragments feeding epilogue bonus.
- Added enemy variants BarnacleCrawler and SaltWisp with drop tables and respawn rules.
- Wired new enemies and boss into audio hooks via base classes. Added round4_test (27 passed): region, village, dungeon, boss, quest data, secret count, fast travel on world map, save/load round trip with all four regions unlocked. All existing tests green (script_check 110, smoke 52, ui 38, secrets 60, ashfall 16, fen 21, round3 26, quest 5, dungeon_load 4, boss 6).

## Stage 14 - Content Growth Round 5 (Thunder Steppe) (Done)
- Added region "The Thunder Steppe": wind-swept grass steppe under a permanent electric storm, dry lightning, wind-bent grass, standing stones, storm-scarred crater, half-buried shrine. Biome 9, weather weight, terrain patch (THUNDER_CENTER/HEIGHT/RADIUS), safe path from the Drowned Market. Placed in main_world.tscn and streaming via build_scenes.gd.
- Added village "Windcall Camp" with five NPCs (Warden Gale, Smith Bolt shop, Herbalist Spark, Fisher Thunder, Elder Steppe) with branching dialogue, plus a fast travel point that unlocks on first arrival and shows on the world map.
- Added four side quests: side_thunder_storm (needs the storm lightning window), side_thunder_stones, side_thunder_glass, side_thunder_camp.
- Added dungeon "The Storm Cathedral": four rooms (Entrance, RodChamber, WindGallery, BossRoom), lightning rod puzzle, wind-push hazard, storm-glass loot table.
- Added boss "The Storm Herald": three phases, stagger window, unique drop storm_crown, music cue from existing tracks.
- Added six secrets (secret_30..secret_35) with story fragments feeding the epilogue bonus.
- Added enemy variants ThunderCrawler and GaleWisp with drop tables and respawn rules.
- Wired new enemies and boss into audio hooks via base classes. Added round5_test (28 passed): region, village, dungeon, boss load, quest data, secret count, fast travel on world map, save/load round trip with all five regions unlocked. All existing tests green (script_check 117, smoke 52, ui 38, secrets 72, save 12, ashfall 16, fen 21, round3 26, quest 5, dungeon_load 4, boss 6, round4 27).

## Stage 15 - Content Growth Round 6 (Sunken Crown Spire) (Done)
- Added region "The Sunken Crown Spire": drowned spire rising from the sea, beacon puzzle at its crown, safe path from the Thunder Steppe. Biome 10, weather weight, terrain patch (SPIRE_CENTER/HEIGHT/RADIUS), placed in main_world and streaming via build_scenes.
- Added beacon puzzle dungeon "Spire Beacon Puzzle": four rooms (Entrance, BeaconChamber, CrownRoom, BossRoom), four corner beacons, crown unlocks when all lit.
- Added boss "The Spire Crown Warden": four phases, stagger window, unique drop spire_crown, music cue from existing boss track, lantern drain.
- Added four side quests: side_spire_beacon (beacon puzzle), side_spire_tide, side_spire_glass, side_spire_camp.
- Added six secrets (secret_36..secret_41) with story fragments feeding epilogue bonus.
- Added enemy variants SpireCrawler and SpireWisp with drop tables and respawn rules.
- Added round6_test (29 passed): region, beacon puzzle, boss load and phases, quest data, secret count, enemy scripts, save/load round trip with all six regions unlocked. All existing tests green (script_check 123, smoke 52, secrets 84, save 12, round6 29).

## Stage 16 - Content Growth Round 7 (Sunken Crown Spire Full Loop) (Done)
- Wired the Sunken Crown Spire into the main world: placed in scenes/world/main_world.tscn, regenerated with tools/build_scenes.gd, added safe path from the Thunder Steppe (SPIRE_PATH), fast travel point on the world map (SPIRE_CENTER).
- Added village "Lantern Rest" at the spire base with five NPCs (Warden Spire, Smith Lantern, Herbalist Tide, Fisher Deep, Elder Lantern) with branching dialogue, one shop keeper, and a fast travel point that unlocks on first arrival.
- Added three new side quests at the spire: side_spire_lantern (beacon puzzle), side_spire_crown, side_spire_depths.
- Added two new enemy variants for the spire (SpireGuard, TideWraith) with drop tables and respawn rules, wired into audio hooks via base Enemy class. Added spire_crawler and spire_wisp drop tables to loot_tables.json.
- Added six secrets (secret_42..secret_47) with story fragments feeding the epilogue bonus.
- Added tests/round7_test.gd (20 passed): spire loads, village loads, fast travel on world map, quest data present, secret count, enemy scripts, save/load round trip with all six regions unlocked. All existing tests green (script_check 127, smoke 52, round6 29, round5 28, round4 27, round3 26, secrets 90, save 12).

## Stage 17 - Content Growth Round 8 (Endgame) (Done)
- Added finale quest line "main_finale" with three stages: open the gate at the Spire top, defeat the Last Warden in the Glass Deep, and choose the fate of the crown. Two endings (restore and release) both write to epilogue text.
- Added locked finale gate at the Spire top that requires all six regions cleared; gate locks/unlocks tested.
- Added dungeon "The Glass Deep" under the spire: four rooms (Entrance, MirrorChamber, ShardHall, BossRoom), light-and-mirror puzzle, falling-shard hazard, spire-glass loot table.
- Added boss "The Last Warden": four phases, stagger window, unique drop last_warden_crest, music cue from existing boss track.
- Added two new enemy variants for the Glass Deep (ShardCrawler, GlassWisp) with drop tables and respawn rules, wired into audio hooks via base Enemy class.
- Added four secrets (secret_48..secret_51) with story fragments feeding the epilogue.
- Added game-plus flag to save data: after an ending, the world opens again with enemies stronger and a marker on the world map; old saves load with the flag defaulting to false.
- Added tests/round8_test.gd (50 passed): finale quest data, gate lock and unlock, both endings, Glass Deep and Last Warden load, secret count, game-plus save/load round trip. All existing tests green (script_check 133, smoke 52, round7 20, round6 29, round5 28, round4 27, round3 26, secrets 96, save 12).

## Stage 18 - Content Growth Round 9 (The Lantern Orchard) (Done)
- Added region "The Lantern Orchard": a drowned orchard of lantern fruit trees north-east of the Sunken Crown Spire, with flooded rows, glowing fruit, and a safe path from the spire (ORCHARD_PATH). Biome 11, weather weight, terrain patch (ORCHARD_CENTER/HEIGHT/RADIUS). Placed in scenes/world/main_world.tscn via tools/build_scenes.gd and runtime ensure in main_world.gd.
- Added village "Fruitmere" with five NPCs (Warden Bramble, Smith Cider shop keeper, Herbalist Blossom, Forager Pip, Elder Root) with branching dialogue, plus a fast travel point that unlocks on first arrival and shows on the world map.
- Added four side quests: side_orchard_fruit (needs the falling-fruit hazard cover), side_orchard_lamps, side_orchard_cider, side_orchard_favour.
- Added dungeon "The Orchard Vault": four rooms (Entrance, PressRoom, FruitHall, BossRoom), falling lantern-fruit hazard, lanternfruit loot table.
- Added boss "The Orchard Keeper": three phases, stagger window, unique drop orchard_heart, music cue from the existing boss track, lantern drain.
- Added six secrets (secret_52..secret_57) with story fragments feeding the epilogue bonus.
- Added new material lanternfruit (items.json, loot tables, inventory and quest material lists).
- Added enemy variants BriarCrawler and OrchardWisp with drop tables and respawn rules, wired into audio hooks via the base Enemy class.
- Added tests/round9_test.gd (56 passed): region, village, dungeon, boss load and phases run, quest data, secret count, new material, enemy scripts, world map fast travel, save/load round trip with all seven regions unlocked. All existing tests green (script_check 141, smoke 52, save 12, secrets 116, round3 26, round4 27, round5 28, round6 29, round7 20, round8 50).

## Stage 19 - Content Growth Round 10 (The Saltwind Terraces) (Done)
- Added region "The Saltwind Terraces": a terraced salt garden at the east edge of the map, with salt pans and a wind tide that rises and falls on a timer, plus a safe path from the Lantern Orchard (TERRACE_PATH). Biome 12, weather weight, terrain patch (TERRACE_CENTER/HEIGHT/RADIUS). Placed in scenes/world/main_world.tscn via tools/build_scenes.gd and runtime ensure in main_world.gd.
- Added village "Brinewatch" with five NPCs (Warden Brine, Smith Flux shop keeper, Herbalist Sage, Wind-Reader Oona, Elder Crag) with branching dialogue, plus a fast travel point that unlocks on first arrival and shows on the world map.
- Added four side quests: side_terrace_gust (needs shelter from the gust tide hazard), side_terrace_salt, side_terrace_glass, side_terrace_favour.
- Added dungeon "The Brine Kiln": four rooms (Entrance, SaltHall, GustGallery, BossRoom), shifting gust tide hazard, saltglass loot table.
- Added boss "The Saltwind Matron": three phases, stagger window, unique drop saltglass_heart, music cue from the existing boss track, lantern drain.
- Added six secrets (secret_58..secret_63) with story fragments feeding the epilogue bonus.
- Added new material saltglass and the unique drop saltglass_heart (items.json, loot tables, inventory and quest material lists).
- Added enemy variants SaltglassCrawler and SaltwindWisp with drop tables terrace_crawler and terrace_wisp and respawn rules, wired into audio hooks via the base Enemy class.
- Added tests/round10_test.gd (70 passed): region, village, dungeon, boss load and phases run, quest data, secret count, new material, dialogue keys, enemy scripts, world map fast travel, save/load round trip with all eight regions unlocked. All existing tests green (script_check 148, smoke 52, save 12, secrets 128, round3 26, round4 27, round5 28, round6 29, round7 20, round8 50, round9 56).
