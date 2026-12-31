# Veyra: The Sunken Crown - Roadmap

Build window: 2026-12-30 (stage 0) to 2027-03-01 (final submission).
One stage per session group. Each stage must end with: everything pushed, docs/DEVLOG.md updated, CI green, the game runnable from a clean clone.

Legend: [x] done, [~] in progress, [ ] not started.

## Stage 0 - Setup and first playable slice (2026-12-30)

- [x] Public repository `veyra` with project.godot, folder layout (`scenes/`, `scripts/`, `assets/`, `audio/`, `ui/`, `docs/`), icon, README.md, CREDITS.md, LICENSE.
- [x] Main menu scene: title, Begin Journey, Settings (volumes, sensitivity, invert Y, fullscreen), How to play, Quit; live 3D backdrop.
- [x] First playable 3D scene: Emberlight Shore island, procedural terrain with PBR blending, forest/village/trail camp, Aurel's Lantern beacon (unlit -> kindled with flame, light, sky beam), third-person lantern-bearer, terrain collision.
- [x] Third-person lantern-bearer: WASD/left stick movement, mouse/right stick look, jump, sprint, KayKit animations, camera spring arm.
- [x] Day/night sky: sun, moon, stars, fog, ambient, exposure, clock in HUD, hold-to-hasten.
- [x] `scripts/fetch_assets.sh` downloads the first 12 CC0 packs, used in the scene.
- [x] `.github/workflows/ci.yml`: Godot 4.8 headless import + `--check-only` over all scripts + smoke test (56 checks).
- [x] Roadmap (this file), design doc, devlog, credits, real rendered screenshots in `docs/screenshots/`.

## Stage 1 - Player controller polish + animation

- [x] Refined movement feel: acceleration/deceleration curves, turn-in-place, slope handling, step-up, stamina for sprint.
- [x] Dodge roll with i-frames and cooldown (KayKit Dodge_Forward).
- [x] Animation: KayKit rigged character used; no new pack fetched. AnimationTree made real with blend spaces and state machine.
- [x] Camera: shoulder offset, sprint FOV kick, spring-arm collision pull-in, gamepad sensitivity separate.
- [x] Lantern: pendulum swing, light radius grows at night, warm flicker with reduced-flashing option.
- [x] Accessibility options: camera shake, motion blur, UI scale, reduced flashing.
- [x] Test level: scenes/world/test_level.tscn (slope, step, ledge, roll gap) with player instance.
- [x] CI: regenerate world scene before import.

## Stage 2 - Open world terrain, biomes, villages, streaming, weather

- [~] Chunked terrain streaming: TerrainStreamer stub added (chunk loading/unloading around player).
- [~] Five biomes: biome_at and biome_height_mod added to WorldLayout (meadow, autumn forest, ash ridge, salt flats, sunken shore).
- [ ] Village props, bridges, roads, boats.
- [~] Weather system: WeatherSystem cycles clear/overcast/rain/fog and exposes fog density and rain intensity.
- [~] World map UI: WorldMapPanel stub added.
- [~] Fast travel: fast_travel_to_beacon added to main_world.gd.

## Stage 3 - Combat, enemies, AI

- [ ] Melee combo system (light/heavy, dodge, block), hitboxes, hit-stop, damage numbers.
- [ ] Lantern Arts v1: Flameburst projectile.
- [ ] Enemy families (Drowned, Saltbound, Tide-Choir, beasts) with navigation, senses, day/night behaviour.
- [ ] Enemy spawn management per region and time of day; loot drops.
- [ ] Combat audio and VFX; health/stamina HUD bars.

## Stage 4 - NPCs, dialogue, quests

- [ ] Data-driven dialogue system with branching, conditions and voice-back text.
- [ ] Quest system (main + side + faction) with journal UI and tracker.
- [ ] Wick-Keepers village NPCs with schedules (day/night), Saltbound camps, Tide-Choir shrines.
- [ ] At least 6 side quests and 10 secrets across the regions.

## Stage 5 - Dungeons, bosses, loot

- [ ] One dungeon per region (cave, crypt, wreck, floating ruin, sea-cave underworld).
- [ ] Five bosses: Drowned Warden, Thornbound Colossus, Lampwraith's Shade, Storm-Torn Leviathan, Crown of Tides.
- [ ] Loot tables, chests, relics, keys; boss arenas and phase music hooks.
- [ ] Ending sequence after the fifth beacon.

## Stage 6 - Inventory, crafting, skills

- [ ] Inventory and equipment UI, item database, pickups in the world.
- [ ] Crafting at campfires/workbenches: lantern upgrades, potions, gear.
- [ ] Skill tree (Flame / Glimmer / Wanderer) and Lantern Arts upgrades.
- [ ] Ember Shard currency and Keeper vendors.

## Stage 7 - Music, sound effects, ambient audio

- [ ] Original adaptive soundtrack (exploration, tension, night, beacon-kindling motif, five boss themes, ending).
- [ ] Full SFX pass: combat, UI, movement surfaces, beacon, doors, pickups.
- [ ] Regional ambient beds (sea, wind, forest birds, cave, storm) with day/night mixing.
- [ ] Audio settings (already in place) verified, mix pass.

## Stage 8 - UI, menus, save/load, settings, gamepad and touch

- [ ] Pause menu -> full in-game menu tabs; updated title screen for the full game.
- [ ] Save/load with 3 slots, autosave at beacons, region/time restore.
- [ ] Full settings (graphics quality, key rebinding, audio, camera).
- [ ] Complete gamepad navigation everywhere; touch controls overlay for mobile (virtual stick, look area, jump/interact buttons).
- [ ] Accessibility: subtitles for barks, colour-blind-safe markers, text size.

## Stage 9 - Export builds (Windows + Linux) to Releases, screenshots, trailer, README, final polish

- [ ] Export presets for Windows (x86_64) and Linux (x86_64), icon, version info.
- [ ] GitHub Actions release workflow; attach builds to a GitHub Release (tags v0.9 / v1.0).
- [ ] Final screenshot set, trailer video (60-90 s), final README with GIFs and download links.
- [ ] Bug-fix and balance pass, performance pass, final DEVLOG and submission notes (deadline 2027-03-01).
