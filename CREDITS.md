# Credits and licences

**Veyra: The Sunken Crown** uses only free assets. Every third-party asset is **CC0 1.0 Universal (public domain dedication)** - free for any use, no attribution required. Credits are given here with thanks.

All third-party files are downloaded by [`scripts/fetch_assets.sh`](scripts/fetch_assets.sh) into `assets/thirdparty/` (git-ignored). Nothing is copied from films, series, games or other media; the world, story and names are original.

## Third-party assets (all CC0 1.0)

| Asset pack | Author | Licence | Source URL | Downloaded to | Used for |
| --- | --- | --- | --- | --- | --- |
| Nature Kit (3D, 329 models) | Kenney (kenney.nl) | CC0 1.0 | https://kenney.nl/assets/nature-kit | `assets/thirdparty/kenney_nature_kit/models/gltf_format/` | Trees (autumn, green, pine), rocks, cliffs stones, grass, bushes, flowers, mushrooms, logs, stumps, tents, campfire, sign |
| Castle Kit (3D) | Kenney (kenney.nl) | CC0 1.0 | https://kenney.nl/assets/castle-kit | `assets/thirdparty/kenney_castle_kit/models/glb_format/` | Aurel's Lantern tower pieces, pennant flags, ruin walls, pillars, boulders |
| Fantasy Town Kit (3D) | Kenney (kenney.nl) | CC0 1.0 | https://kenney.nl/assets/fantasy-town-kit | `assets/thirdparty/kenney_fantasy_town_kit/models/glb_format/` | Modular cottage walls and roofs, windmill, fountain, market stalls, cart, lantern posts, fences, town trees |
| RPG Audio (50+ sounds) | Kenney (kenney.nl) | CC0 1.0 | https://kenney.nl/assets/rpg-audio | `assets/thirdparty/kenney_rpg_audio/Audio/` | Footsteps (`footstep00`-`footstep09`), jump / land cloth sounds |
| Interface Sounds | Kenney (kenney.nl) | CC0 1.0 | https://kenney.nl/assets/interface-sounds | `assets/thirdparty/kenney_interface_sounds/Audio/` | Beacon chime and hum (`confirmation_004`, `bong_001`), menu confirm / back |
| UI Audio | Kenney (kenney.nl) | CC0 1.0 | https://kenney.nl/assets/ui-audio | `assets/thirdparty/kenney_ui_audio/Audio/` | Button hover and click sounds |
| Kenney Fonts | Kenney (kenney.nl) | CC0 1.0 | https://kenney.nl/assets/kenney-fonts | `assets/thirdparty/kenney_fonts/Fonts/` | UI font "Kenney Mini Square" (titles) and "Kenney Mini" (body) |
| Adventurers Character Pack 1.0 | Kay Lousberg (kaylousberg.com) / KayKit | CC0 1.0 | https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0 | `assets/thirdparty/kaykit_adventurers/Characters/gltf/` | The lantern-bearer: `Rogue_Hooded.glb` body meshes and its 76 animations (Idle, Walking, Running, Jump...) |
| Poly Haven texture `leafy_grass` (2K) | Poly Haven (polyhaven.com) | CC0 1.0 | https://polyhaven.com/a/leafy_grass | `assets/thirdparty/polyhaven/leafy_grass/` | Terrain grass albedo, normal, roughness (diffuse, nor_gl, rough 2K JPG) |
| Poly Haven texture `forest_ground_04` (2K) | Poly Haven (polyhaven.com) | CC0 1.0 | https://polyhaven.com/a/forest_ground_04 | `assets/thirdparty/polyhaven/forest_ground_04/` | Terrain dirt / trail material |
| Poly Haven texture `coast_sand_01` (2K) | Poly Haven (polyhaven.com) | CC0 1.0 | https://polyhaven.com/a/coast_sand_01 | `assets/thirdparty/polyhaven/coast_sand_01/` | Terrain sand / shoreline material |
| Poly Haven texture `cliff_side` (2K) | Poly Haven (polyhaven.com) | CC0 1.0 | https://polyhaven.com/a/cliff_side | `assets/thirdparty/polyhaven/cliff_side/` | Terrain rock / slope material |

### Notes on asset licences

- Kenney packs: each zip contains `License.txt` stating CC0 1.0 (https://creativecommons.org/publicdomain/zero/1.0/).
- KayKit Adventurers: the pack's `LICENSE.txt` (kept at `assets/thirdparty/kaykit_adventurers/LICENSE.txt`) states CC0 1.0.
- Poly Haven: all assets are CC0 1.0 (https://polyhaven.com/license).

## Engine and tools

| Tool | Licence | Use |
| --- | --- | --- |
| Godot Engine 4.8-stable | MIT | Game engine (https://godotengine.org/license) |
| Mesa 25.2 (llvmpipe) + Xvfb on Ubuntu | MIT / various free licences | Software rendering used only to produce the screenshots in `docs/screenshots/` |

## Original work (this repository)

The following were made for Veyra and are released under the MIT licence (see `LICENSE`):

- All GDScript code under `scripts/`, `tools/` and `tests/`.
- All scenes under `scenes/` and `tools/`.
- Shaders under `assets/shaders/` (terrain blending, sea, star field, beacon sky beam).
- `icon.svg`.
- `docs/DESIGN.md`, `docs/ROADMAP.md`, `docs/DEVLOG.md`, `README.md` and all names, places and story elements of the world of Veyra.
- The procedural terrain shape, village layout, cottage assembly (`scripts/world/cottage_kit.gd`) and the hand lantern model (built from primitives in `tools/build_scenes.gd`).

## Adding assets in later stages

Every new third-party asset must be:

1. Free: CC0, MIT or CC-BY (CC-BY needs a credit line here).
2. Recorded in the table above with author, licence, source URL and where it is used.
3. Downloaded by `scripts/fetch_assets.sh` (never committed, never padded).

## Stage 8 - Generated audio

- All music, sound effects and ambience loops under `assets/audio/` are generated by `tools/gen_audio.py` (standard library Python only). They are original work released under the MIT licence (see `LICENSE`).
