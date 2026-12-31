# Veyra: The Sunken Crown

Veyra: The Sunken Crown is a third-person action-adventure game built with Godot 4.
You play a lantern bearer who explores a drowned kingdom, rekindles ancient beacons,
and uncovers the mystery of the Sunken Crown.

## Story

The kingdom of Veyra sank beneath the waves long ago. Its beacons went dark and its
people scattered across three coastal villages. You arrive as a lantern bearer with
one task: rekindle the beacons, push back the fog, and climb the Crown Spire to
raise the Sunken Crown before the drowned kingdom is lost forever.

## Controls

### Keyboard
- Move: WASD
- Camera: Mouse
- Attack: Left mouse button
- Block: Right mouse button
- Dodge: Space
- Interact: E
- Lantern: F
- Pause: Esc
- Map: M

### Gamepad
- Move: Left stick
- Camera: Right stick
- Attack: (face button)
- Block: (shoulder button)
- Dodge: (face button)
- Interact: (face button)
- Lantern: (face button)
- Pause: Start
- Map: (button)

## Install and run

### Windows
1. Download the release zip from the GitHub Releases page.
2. Extract it.
3. Run `veyra_windows.exe`.

### Linux
1. Download the release zip from the GitHub Releases page.
2. Extract it.
3. Run `./veyra_linux.x86_64`.

## Run the headless tests
```sh
godot --headless --path . res://tests/script_check.tscn
godot --headless --path . res://tests/smoke_test.tscn
godot --headless --path . res://tests/ui_test.tscn
```

## Screenshots

![Title screen](docs/screenshots/01_title_screen.png)
![Village](docs/screenshots/05_world_village.png)
![Boss arena](docs/screenshots/07_boss_crown_spire.png)

## Credits

See [CREDITS.md](CREDITS.md) for full asset credits and licences.

## License

Code, scenes, shaders and docs are released under the MIT license. See [LICENSE](LICENSE).
Third-party assets are used under their own licences (CC0 1.0 where noted).
