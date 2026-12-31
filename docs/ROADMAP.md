# Veyra Roadmap

## Stage 0 - Setup
- [x] Project structure
- [x] Terrain streamer
- [x] Day/night cycle
- [x] Beacon system
- [x] Player controller
- [x] Camera rig
- [x] HUD
- [x] Smoke tests

## Stage 1 - Polish
- [x] Player transforms fixed
- [x] Test level ordering fixed
- [x] Terrain streamer rewrite
- [x] Weather system wired
- [x] World map wired
- [x] Compass added
- [x] All headless checks green

## Stage 2 - World (Done)
- [x] Terrain streaming (real chunked)
- [x] Weather cycle visible
- [x] Day/night sky runs
- [x] 5 beacons
- [x] 3 villages with wells
- [x] World map real
- [x] Compass real
- [x] Fast travel at kindled beacons
- [x] Docks, bridges, boats

## Stage 3 - Combat (Done)
- [x] Melee combat
- [x] Flameburst
- [x] 3 enemy types
- [x] Health, damage, death, respawn
- [x] Loot drops

## Stage 4 - NPCs, Dialogue, Quests (Done)
- [x] 12 NPCs
- [x] Dialogue system
- [x] 10 quests
- [x] Story beats
- [x] Faction choice
- [x] Quest/dialogue tests

## Stage 5 - Drowned Kingdom Depths (Done)
- [x] Sea cave dungeon
- [x] Sunken ruin dungeon
- [x] Bosses (Tide Caller, Crown Warden, 5 guardians)
- [x] Drop tables + rarity
- [x] Dungeon chests
- [x] New materials (pearl, relic, tideglass)
- [x] Beacon ritual
- [x] Dungeon/boss/loot tests

## Stage 6 - Inventory, Equipment, Crafting, Skills, Save/Load (Done)
- [x] Inventory grid
- [x] Equipment slots
- [x] Crafting recipes
- [x] Skill tree
- [x] Save/load slots
- [x] Stage 6 tests

## Stage 7 - Final Ascent and Endgame (Done)
- [x] Crown Spire
- [x] Final encounters
- [x] Crown Warden final (4 phases)
- [x] Dawn ritual ending
- [x] Post-game state
- [x] Secrets (5)
- [x] Stage 7 tests

## Stage 8 - Sound and Performance (Done)
- [x] Generated music, SFX and ambience
- [x] Mixer buses and settings
- [x] Ambience layers
- [x] Audio hooks
- [x] Debug readout and budgets
- [x] Audio and performance tests

## Stage 9 - UI, Menus and Settings (Done)
- [x] Title screen with dark sea, island silhouettes, lit lantern, title, menu entries
- [x] Main menu and pause menu with keyboard/gamepad nav and back action
- [x] Save slot screen (3 slots: play time, last beacon, coins)
- [x] Settings screen with Audio/Video/Controls tabs
- [x] HUD polish: lantern fuel, beacon progress, quest tracker, coins, damage flash
- [x] Loading screen and credits screen
- [x] ui_test headless test

## Stage 10 - Release Package, Screenshots, Trailer and README (Done)
- [x] Export presets (Windows Desktop, Linux/X11)
- [x] docs/BUILD.md build steps
- [x] Screenshot script and PNGs in docs/screenshots/
- [x] Trailer script and 50s MP4 (attached to Release v0.10)
- [x] README.md with controls, install, tests, credits, license
- [x] ui_test checks README screenshots exist

## Stage 11 - Content Growth (In Progress)
- [x] Round 1: Ashfall Reach region, Cinderhold village, Ember Vault dungeon, Cinder Warden boss
- [x] Round 1: 4 quests, 6 secrets, 2 enemy variants, ashfall_test
- [ ] More regions beyond the starting island
- [ ] New quests, bosses and secrets
- [ ] Expanded dialogue and NPC content
- [ ] Content rounds until March

## Stage 11 - Content Growth Round 2 (Done)
- [x] Close Ashfall gap (main_world placement, fast travel UI, walk-in path)
- [x] Glass Fen region (biome, weather, terrain, safe path)
- [x] Reedwater village (5 NPCs, shop, fast travel)
- [x] 5 quests (main_fen + 4 side, one faction-dependent)
- [x] Mirror Hollow dungeon (4 rooms, rising water, lily loot)
- [x] Fen Widow boss (3 phases, stagger, unique drop, music cue)
- [x] 6 secrets (secret_12..secret_17)
- [x] 2 marsh enemy variants
- [x] fen_test (21 passed); all existing tests green

## Stage 12 - Content Growth Round 3 (Done)
- [x] Frostfall Shelf region (biome 7, weather, terrain, safe path from Glass Fen)
- [x] Hearthstone village (5 NPCs, shop, fast travel)
- [x] 4 side quests (one solvable two ways, recorded in save data)
- [x] Icebound Vault dungeon (4 rooms, cracking ice, falling icicles, cold loot)
- [x] Hoarfrost Chorister boss (3 phases, stagger, unique drop, music cue)
- [x] 6 secrets (secret_18..secret_23)
- [x] 2 ice enemy variants (FrostCrawler, IceWisp)
- [x] round3_test (26 passed); all existing tests green

## Stage 13 - Content Growth Round 4 (Done)
- [x] Drowned Market region (biome 8, weather, terrain, safe path from Frostfall Shelf)
- [x] Saltgate village (5 NPCs, shop, fast travel)
- [x] 4 side quests (one needs the tide timer)
- [x] Tide Vault dungeon (4 rooms, rising water, hidden side room, pearl-and-driftwood loot)
- [x] Harbour Serpent boss (3 phases, stagger, unique drop, music cue)
- [x] 6 secrets (secret_24..secret_29)
- [x] 2 sunken enemy variants (BarnacleCrawler, SaltWisp)
- [x] round4_test (27 passed); all existing tests green

## Stage 14 - Content Growth Round 5 (Done)
- [x] Thunder Steppe region (biome 9, weather, terrain, safe path from Drowned Market)
- [x] Windcall Camp village (5 NPCs, shop, fast travel)
- [x] 4 side quests (one needs the storm lightning window)
- [x] Storm Cathedral dungeon (4 rooms, lightning rod puzzle, wind-push hazard, storm-glass loot)
- [x] Storm Herald boss (3 phases, stagger, unique drop, music cue)
- [x] 6 secrets (secret_30..secret_35)
- [x] 2 steppe enemy variants (ThunderCrawler, GaleWisp)
- [x] round5_test (28 passed); all existing tests green

## Stage 15 - Content Growth Round 6 (Done)
- [x] Sunken Crown Spire region (biome 10, weather, terrain, safe path from Thunder Steppe)
- [x] Spire Beacon Puzzle dungeon (4 rooms, 4 corner beacons, crown unlocks when all lit)
- [x] Spire Crown Warden boss (4 phases, stagger, unique drop spire_crown, music cue, lantern drain)
- [x] 4 side quests (one needs the beacon puzzle)
- [x] 6 secrets (secret_36..secret_41)
- [x] 2 spire enemy variants (SpireCrawler, SpireWisp)
- [x] round6_test (29 passed); all existing tests green

## Stage 16 - Content Growth Round 7 (Done)
- [x] Wired Sunken Crown Spire into main world (main_world.tscn, build_scenes.gd, SPIRE_PATH, fast travel point)
- [x] Lantern Rest village (5 NPCs, shop, fast travel)
- [x] 3 new side quests (side_spire_lantern, side_spire_crown, side_spire_depths)
- [x] 2 new enemy variants (SpireGuard, TideWraith) with drop tables and respawn rules
- [x] 6 secrets (secret_42..secret_47)
- [x] round7_test (20 passed); all existing tests green

## Stage 17 - Content Growth Round 8 (Endgame) (Done)
- [x] Finale quest line "main_finale" (3 stages: open gate, defeat Last Warden, choose ending)
- [x] Two endings (restore, release) both write epilogue text
- [x] Locked finale gate requiring all six regions cleared
- [x] Glass Deep dungeon (4 rooms, light-and-mirror puzzle, falling-shard hazard, spire-glass loot)
- [x] Last Warden boss (4 phases, stagger, unique drop last_warden_crest, music cue)
- [x] 2 new enemy variants (ShardCrawler, GlassWisp) with drop tables and respawn rules
- [x] 4 secrets (secret_48..secret_51)
- [x] Game-plus flag in save data (old saves load with flag defaulting to false)
- [x] round8_test (50 passed); all existing tests green

## Stage 18 - Content Growth Round 9 (The Lantern Orchard) (Done)
- [x] Lantern Orchard region (biome 11, weather, terrain, safe path from Sunken Crown Spire, lantern fruit trees)
- [x] Placed in main_world.tscn via build_scenes.gd and runtime ensure in main_world.gd
- [x] Fruitmere village (5 NPCs, shop, branching dialogue, fast travel point on world map)
- [x] 4 side quests (side_orchard_fruit, side_orchard_lamps, side_orchard_cider, side_orchard_favour)
- [x] Orchard Vault dungeon (4 rooms, falling lantern-fruit hazard, lanternfruit loot)
- [x] Orchard Keeper boss (3 phases, stagger window, unique drop orchard_heart, music cue, lantern drain)
- [x] 6 secrets (secret_52..secret_57)
- [x] 2 orchard enemy variants (BriarCrawler, OrchardWisp) with drop tables and respawn rules
- [x] New material lanternfruit
- [x] round9_test (56 passed); all existing tests green

## Stage 19 - Content Growth Round 10 (The Saltwind Terraces) (Done)
- [x] Saltwind Terraces region (biome 12, weather, terrain, safe path from Lantern Orchard, terraced salt pans, wind tide)
- [x] Placed in main_world.tscn via build_scenes.gd and runtime ensure in main_world.gd
- [x] Brinewatch village (5 NPCs, shop, branching dialogue, fast travel point on world map)
- [x] 4 side quests (side_terrace_gust, side_terrace_salt, side_terrace_glass, side_terrace_favour)
- [x] Brine Kiln dungeon (4 rooms, shifting gust tide hazard, saltglass loot)
- [x] Saltwind Matron boss (3 phases, stagger window, unique drop saltglass_heart, music cue, lantern drain)
- [x] 6 secrets (secret_58..secret_63)
- [x] 2 terrace enemy variants (SaltglassCrawler, SaltwindWisp) with drop tables and respawn rules
- [x] New material saltglass and unique drop saltglass_heart
- [x] round10_test (70 passed); all existing tests green
