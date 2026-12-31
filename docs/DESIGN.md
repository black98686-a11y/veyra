# Veyra: The Sunken Crown - Design Document

Status: living document, started in stage 0 (2026-12-30). Every design choice below is original to this project. The game takes only broad genre inspiration (open-world fantasy adventure, lantern light against darkness) from films, series and games. No names, art, music or plot points are copied.

## 1. One-line pitch

A drowned kingdom's light is returning. You are the last lantern-bearer, and you must restore five lost beacons across floating island ruins, villages and a sea-cave underworld before the tide that swallowed Veyra finishes the job.

## 2. Pillars

1. **Light is the mechanic.** The lantern is not decoration. It is your compass, your warmth and (from S3/S6) your weapon. Beacons are the big milestones; every kindled beacon literally brightens the world.
2. **A world worth walking.** Big, readable landmarks, real vistas, day/night and weather, and a horizon that always shows you something to walk toward. Secrets reward leaving the trail.
3. **Warm fantasy, not grimdark.** Kenney and KayKit's toy-like colours are embraced: deep-sea blues, mossy greens and autumn gold against dark water. The mood is "hopeful adventure at dusk".
4. **Readable, robust systems.** Static-typed GDScript, small focused scripts, automated headless checks. Every session must leave `main` playable.

## 3. Story and world

**Veyra** was a kingdom of five beacons. Each beacon held a "crown-light": a shard of the Sunken Crown, the lamp that kept the sea at peace. When the old keepers stopped tending the lights, the sea rose in one night. The coastal kingdom drowned, the survivors scattered to the last high places, and the land itself started to forget its colours.

Years later, small lights are flickering back on. You wake at a camp on **Emberlight Shore** with a small hand lantern shaped like a crown and a note from a lamp-keeper who is no longer there. Five beacons are waiting.

### 3.1 The five beacons (the campaign spine)

| # | Beacon | Region | Biome and mood | Boss ("Warden") | Stage |
| --- | --- | --- | --- | --- | --- |
| 1 | **Aurel's Lantern** | Emberlight Shore (starter island) | Autumn meadows, one village, a beacon hill above the sea. Golden dusk, first night. | The Drowned Warden (a rusted gatekeeper in the tower's shadow) | S0 (tower + kindling done), boss in S5 |
| 2 | **Mirelle's Lantern** | The Verdant Steps (floating island ruins) | Floating cliff islands, rope bridges, waterfalls, a sky-forest. | The Thornbound Colossus | S2 / S5 |
| 3 | **Corvin's Lantern** | Hollowmere (sunken town) | Half-drowned village and graveyard in permanent mist; the darkest region. | The Lamplighter's Shade | S2 / S5 |
| 4 | **Sable's Lantern** | Glassreach (storm cliffs) | Sea stacks, shipwrecks, storms and lightning; the biggest verticality. | The Storm-Torn Leviathan | S2 / S5 |
| 5 | **Veyra's Heart** | Undertide Grotto (sea-cave underworld) | Bioluminescent sea caves, air pockets, underground rivers, the drowned throne. | The Crown of Tides (final boss) | S5 |

Kindling a beacon does three things: it changes the region's sky and palette (colour returns), it unlocks a **Lantern Art** (a new ability), and it opens the road to the next region. Finishing all five restores the Sunken Crown and rolls the ending.

### 3.2 Factions

- **The Wick-Keepers** - the old order of lamp-keepers, now a handful of stubborn villagers. Friendly. They give the main quest, side quests, crafting recipes and lore. Their symbol is a crown-shaped lantern.
- **The Saltbound** - wreckers and raiders who profit from the dark. They hold ruined beacons to ransom and ambush the roads. Antagonists in open world encounters (S3, S4).
- **The Tide-Choir** - a cult that believes the drowned crown should stay drowned. They guard the sea caves and the way to Veyra's Heart. Enemy faction and lore source.

### 3.3 Named places on Emberlight Shore (stage 0 island)

- **Emberlight** - the village on the south-east terrace: cottages, windmill, fountain, market stalls, a cart, lantern posts. Home of the last Wick-Keepers on the island.
- **Aurel's Hill** - the 13 m plateau north of the village where the first tower stands; ruin walls circle it.
- **The Lantern Trail** - the dirt trail from the southern camp through the village and up to the beacon.
- **The Waker's Camp** - the spawn rise with tents, a campfire, a log seat and a sign pointing up the trail.
- **The Sunken Sea** - the ocean all around, named for what it holds.

## 4. The lantern-bearer

- Visual: KayKit `Rogue_Hooded` (hood, cape-less body) at 0.52 scale (about 1.2 m, chibi-heroic), plus a hand-built hand lantern: dark metal frame, glass cage, glowing ember core, and a real `OmniLight3D`.
- Movement (stage 0): walk 4.4 m/s, sprint 7.4 m/s, jump ~6.9 m/s with coyote time (0.12 s) and input buffering (0.14 s), camera-relative steering, smooth turn towards the movement direction. Animation states cross-fade between idle/walk/run/jump/land at 0.06-0.20 s blends.
- Third-person camera: mouse look, right stick, spring arm with collision, smooth follow at 8.0 spring speed, FOV 68 degrees.
- Lantern: flicker on the light energy, brighters at night (`GameSettings.mouse_sensitivity` is not used here; see `player.gd` `set_lantern_for_night()`).
- Controls: InputMap actions registered in `GameInput_ready() at runtime, with action-event bindings for keyboard + gamepad (joypad buttons A = jump, B = back, X = interact, Y= jump, LB = sprint, RB = sprint, Back = time skip, Start = pause); full mapping is in the How to play panel.

### Verified (build machine, 2026-12-30)

- `godot --headless --path . --import` exit 0, 810 assets imported (about 30 s first run).
- `godot --headless --path . res://tests/script_check.tscn  25 scripts, 0 failed` (also checked that a deliberately broken script makes it exit 1).
- `godot --headless --path . res://tests/smoke_test.tscn -> `56 passed, 0 failed`, exit 0; terrain build about 1.2 s headless; player walked 3.92 m in 55 physics frames, sprint 3.58 m vs walk 1.87 m per 30 frames, jump rise 1.16 m.
- Rendering: no display or GPU on the build machine. Screenshots were produced with the real renderer under Xvfb + Mesa 25.2 llvmpipe (OpenGL ES 3.2, Compatibility render, 1280x720) via `tools/menu_shot.tscn` and `tools/screenshot_tour.tscn`. All 7 PNGs in `docs/screenshots/` were inspected visually (menu layout, terrain blending, village, HUD, night kindling, stars, sky beam).
- Not verified: Forward+ rendering on a real GPU (the Compatibility renderer was used for the shots), GitHub Actions runs (no API access from the build machine), real gamepad hardware, audio output (headless).

### Notes and decisions from tuning

- Night visuals: raised night sky/ambient values and moon energy so the world stays readable without the lantern; star quads made smaller and dimmer after they read as white squares.
- Removed the castle-kit "ground" tiles around the beacon: in the engine's Compatibility renderer their colormap read as flat mint sheets.
- Beacon glow eases in at 0.75 per second; sky beam and light fade in together.
- `--check-only --script <file>` cannot resolve autoload singletons, so CI uses `tests/script_check.tscn` (compiles every script inside a real SceneTree) instead.

### Blockers / risks

- The build machine has no git write credentials for GitHub (connected-app file commits only, which cannot carry multi-MB binaries), so the PNG screenshots are committed by the "Render screenshots" CI job instead of by hand. If that job fails on GitHub, run the two `tools/*.tscn` scenes locally and commit the PNGs.
- Software rendering for the screenshot tour takes about 6-7 minutes; fine for CI but slow for iteration.
- No physical gamepad or audio device was available to test input/audio by hand.

### Next session (Stage 1 - player controller polish + animation)

1. Movement feel pass (accel curves, slope handling, step-up, turn-in-place, dodge roll) and an AnimationTree with blend spaces; add dodge/interact animations from the KayKit set.
2. Lantern: pendulum swing, light radius tied to night, light-up interactables along the trail.
3. Camera polish (shoulder offset, sprint FOV kick, collision recovery) and accessibility toggles.
4. Extend `tests/smoke_test.gd` for dodge, slope walking and camera collision.
