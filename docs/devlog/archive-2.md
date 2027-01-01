# Veyra Devlog Archive 2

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
