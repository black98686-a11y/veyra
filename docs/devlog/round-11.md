# Veyra Devlog Round 11

## Stage 20 - Content Growth Round 11 (Starfall Rise) (Done)
- Added region 13 "Starfall Rise": a high observatory plateau north of the map, with broken star mirrors and a star beam that sweeps the courtyard on a timer. Biome 13, weather weight, terrain patch (STARFALL_RISE_CENTER/HEIGHT/RADIUS), safe path from the Hollow Observatory. Placed in main_world.tscn via tools/build_scenes.gd and runtime ensure in main_world.gd.
- Added village "Mirrorhold" with five NPCs (Warden Star, Smith Prism, Lens-Maker Luma, Herbalist Nebula, Elder Comet) with branching dialogue, plus a fast travel point that unlocks on first arrival and shows on the world map.
- Added dungeon "The Orrery Deep": four rooms (Entrance, MirrorHall, BeamGallery, BossRoom), turning mirror beam hazard, a lens that must be turned to open the way to the boss, starfall loot table.
- Added boss "The Starfall Warden": three phases, mirror beam attacks in phase 2, star shard volley in phase 3, stagger window, unique drop starfall_core, 300 coins, music cue from the existing boss track, lantern drain.
- Added two enemy variants MirrorWisp (floats and fires a short beam, drops starfall_glass) and LensCrawler (crawls fast and charges, drops mirror_shard) with respawn rules, wired into audio hooks via the base Enemy class.
- Added six secrets (secret_64..secret_69) with story fragments feeding the epilogue bonus.
- Added new materials starfall_glass and mirror_shard (items.json, loot tables, inventory and quest material lists).
- Added quests side_cracked_lens (existing) and main_starfall ("The Fallen Observatory", 3 stages: enter Orrery Deep, defeat the Starfall Warden, report to Elder Nebula; reward 150 coins and 1 relic).
- Added dialogue nodes for the new NPCs in data/dialogue/starfall.json only.
- Split data/quests.json and data/dialogue.json into per-group files under data/quests/ and data/dialogue/ (11 quest files, 10 dialogue files), with folder-merge loading and single-file fallback.
- Split docs/DEVLOG.md, docs/ROADMAP.md and docs/STORY.md into small index plus part files (each under 8000 bytes).
- Added tests/round11_test.gd (30 passed): region, village, dungeon, boss load and phases run, quest data, secret count, new material, dialogue keys, enemy scripts, world map fast travel, save/load round trip with all nine regions unlocked.
- All existing tests green (script_check 163, smoke 52, secrets 140, round10 70, round11 30).
