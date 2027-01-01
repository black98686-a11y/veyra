# Veyra Devlog Archive 3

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
