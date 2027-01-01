# Building Veyra

Export templates are not included in this repository. To build a release binary, install Godot 4.8 and the matching export templates, then follow these steps.

## Prerequisites
- Godot Engine 4.8 (stable).
- Export templates for 4.8 installed (Editor -> Manage Export Templates -> Download and Install).
- The project opens without errors (run `godot --headless --path . res://tests/ui_test.tscn` to confirm).

## Export from the editor
1. Open the project in Godot.
2. Go to Project -> Export.
3. Select "Windows Desktop" or "Linux/X11".
4. Click "Export Project" and choose an output folder.
5. The binary and embedded PCK are written to the chosen path.

## Export from the command line
```sh
# Windows
godot --headless --path . --export-release "Windows Desktop" builds/veyra_windows.exe

# Linux
godot --headless --path . --export-release "Linux/X11" builds/veyra_linux.x86_64
```

## Headless tests
```sh
godot --headless --path . res://tests/script_check.tscn
godot --headless --path . res://tests/smoke_test.tscn
godot --headless --path . res://tests/ui_test.tscn
```

## Screenshots
```sh
godot --path . --display-driver headless --rendering-driver opengl3 --resolution 1280x720 res://tools/screenshots.tscn
```
Screenshots are written to `docs/screenshots/`.

## Trailer
```sh
bash tools/build_trailer.sh
```
The trailer is written to `builds/trailer.mp4` and is not committed; attach it to a GitHub Release.

## Official release builds

Official downloadable builds are built by GitHub Actions in `.github/workflows/release.yml`.
The workflow runs on tag pushes matching `v*` and on manual dispatch.
It exports the Linux and Windows presets on an Ubuntu runner, zips both files, and attaches them to the GitHub release for that tag.
Download the latest build from the Releases page: https://github.com/black98686-a11y/veyra/releases
