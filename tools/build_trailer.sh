#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SHOTS="$ROOT/docs/screenshots"
OUT="$ROOT/builds/trailer.mp4"
mkdir -p "$ROOT/builds"

LIST="$ROOT/builds/_shots.txt"
: > "$LIST"
for f in 01_title_screen 02_pause_menu 03_settings 04_save_slots 05_world_village 06_dungeon_sea_cave 07_boss_crown_spire 08_credits; do
  echo "file '$SHOTS/$f.png'" >> "$LIST"
  echo "duration 6.25" >> "$LIST"
done
echo "file '$SHOTS/08_credits.png'" >> "$LIST"

ffmpeg -y \
  -f concat -safe 0 -i "$LIST" \
  -stream_loop -1 -t 25 -i "$ROOT/assets/audio/music/title.wav" \
  -stream_loop -1 -t 25 -i "$ROOT/assets/audio/music/boss.wav" \
  -filter_complex "
    [1:a]asetpts=PTS-STARTPTS[a1];
    [2:a]asetpts=PTS-STARTPTS[a2];
    [a1][a2]concat=n=2:v=0:a=1[a]
  " \
  -map 0:v -map "[a]" \
  -c:v libx264 -pix_fmt yuv420p -r 30 \
  -c:a aac -b:a 128k \
  -shortest "$OUT"

rm -f "$LIST"
echo "Trailer written to $OUT"
