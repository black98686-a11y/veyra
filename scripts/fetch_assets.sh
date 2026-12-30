#!/usr/bin/env bash
# Veyra: The Sunken Crown - downloads the free (CC0) third-party asset packs.
#
# Usage:
#   bash scripts/fetch_assets.sh            # download what is missing (safe to re-run)
#   bash scripts/fetch_assets.sh --force    # ignore cache and download everything again
#   bash scripts/fetch_assets.sh --list     # show what will be fetched, then exit
#
# Everything is written under assets/thirdparty/ (git-ignored). All packs are CC0 1.0.
# See CREDITS.md for source URLs and licences. Needs: bash, curl, unzip, tar, python3.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEST="${VEYRA_ASSET_DIR:-$ROOT/assets/thirdparty}"
CACHE="${VEYRA_CACHE_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/veyra-assets}"
UA="Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Safari/537.36"
FORCE=0
LIST_ONLY=0

for arg in "$@"; do
  case "$arg" in
    --force) FORCE=1 ;;
    --list) LIST_ONLY=1 ;;
    -h|--help)
      sed -n '2,11p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *) echo "Unknown option: $arg (try --help)" >&2; exit 2 ;;
  esac
done

log() { printf '[fetch] %s\n' "$*"; }

KENNEY_PACKS=(
  "nature-kit:kenney_nature_kit:models/gltf_format:Models/GLTF format"
  "castle-kit:kenney_castle_kit:models/glb_format:Models/GLB format"
  "fantasy-town-kit:kenney_fantasy_town_kit:models/glb_format:Models/GLB format"
  "rpg-audio:kenney_rpg_audio:Audio:Audio"
  "interface-sounds:kenney_interface_sounds:Audio:Audio"
  "ui-audio:kenney_ui_audio:Audio:Audio"
  "kenney-fonts:kenney_fonts:Fonts:Fonts"
)

# Poly Haven CC0 PBR textures (2K JPG): asset|file|url
POLYHAVEN=(
  "leafy_grass|leafy_grass_diff_2k.jpg|https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/leafy_grass/leafy_grass_diff_2k.jpg"
  "leafy_grass|leafy_grass_nor_gl_2k.jpg|https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/leafy_grass/leafy_grass_nor_gl_2k.jpg"
  "leafy_grass|leafy_grass_rough_2k.jpg|https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/leafy_grass/leafy_grass_rough_2k.jpg"
  "coast_sand_01|coast_sand_01_diff_2k.jpg|https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/coast_sand_01/coast_sand_01_diff_2k.jpg"
  "coast_sand_01|coast_sand_01_nor_gl_2k.jpg|https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/coast_sand_01/coast_sand_01_nor_gl_2k.jpg"
  "coast_sand_01|coast_sand_01_rough_2k.jpg|https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/coast_sand_01/coast_sand_01_rough_2k.jpg"
  "cliff_side|cliff_side_diff_2k.jpg|https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/cliff_side/cliff_side_diff_2k.jpg"
  "cliff_side|cliff_side_nor_gl_2k.jpg|https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/cliff_side/cliff_side_nor_gl_2k.jpg"
  "cliff_side|cliff_side_rough_2k.jpg|https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/cliff_side/cliff_side_rough_2k.jpg"
  "forest_ground_04|forest_ground_04_diff_2k.jpg|https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/forest_ground_04/forest_ground_04_diff_2k.jpg"
  "forest_ground_04|forest_ground_04_nor_gl_2k.jpg|https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/forest_ground_04/forest_ground_04_nor_gl_2k.jpg"
  "forest_ground_04|forest_ground_04_rough_2k.jpg|https://dl.polyhaven.org/file/ph-assets/Textures/jpg/2k/forest_ground_04/forest_ground_04_rough_2k.jpg"
)

KAYKIT_URL="https://codeload.github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0/tar.gz/refs/heads/main"

if [[ $LIST_ONLY -eq 1 ]]; then
  echo "Kenney (CC0):"
  for entry in "${KENNEY_PACKS[@]}"; do
    IFS=':' read -r slug name sub src <<<"$entry"
    echo "  $slug -> assets/thirdparty/$name/$sub"
  done
  echo "KayKit Adventurers Character Pack (CC0):"
  echo "  -> assets/thirdparty/kaykit_adventurers/Characters/gltf"
  echo "Poly Haven textures (CC0):"
  for entry in "${POLYHAVEN[@]}"; do
    IFS='|' read -r asset file url <<<"$entry"
    echo "  $asset/$file"
  done
  exit 0
fi

mkdir -p "$CACHE" "$DEST"

download() { # url out
  local url="$1" out="$2"
  if [[ $FORCE -eq 0 && -s "$out" ]]; then
    log "cached $(basename "$out")"
    return 0
  fi
  log "GET $(basename "$out")"
  curl -fsSL --retry 3 --retry-delay 2 -A "$UA" -o "$out.part" "$url"
  mv "$out.part" "$out"
}

json_url() { # read a .url field without caring about escaped slashes
  python3 -c 'import json,sys; print(json.load(sys.stdin).get("url",""))'
}

kenney_zip() { # slug -> path of the pack zip (cached)
  local slug="$1"
  local zip="$CACHE/kenney_${slug}.zip"
  if [[ $FORCE -eq 0 && -s "$zip" ]]; then
    log "cached kenney_${slug}.zip"
    echo "$zip"
    return 0
  fi
  local jar="$CACHE/cookies_${slug}.txt" page="$CACHE/page_${slug}.html"
  curl -fsSL -A "$UA" -c "$jar" -o "$page" "https://kenney.nl/assets/${slug}"
  local id
  id="$(grep -oE "data-download-id='[^']*'" "$page" | head -n1 | cut -d"'" -f2 || true)"
  if [[ -z "$id" ]]; then
    echo "Kenney pack '$slug': download id not found on the asset page." >&2
    return 1
  fi
  local link
  link="$(curl -fsSL -A "$UA" -b "$jar" -e "https://kenney.nl/assets/${slug}" -H 'Accept: application/json' "https://kenney.nl/download-link/${id}" | json_url)"
  if [[ -z "$link" ]]; then
    echo "Kenney pack '$slug': download link was not returned." >&2
    return 1
  fi
  log "GET kenney_${slug}.zip"
  curl -fsSL --retry 3 --retry-delay 2 -A "$UA" -b "$jar" -e "https://kenney.nl/assets/${slug}" -o "$zip.part" "$link"
  mv "$zip.part" "$zip"
  echo "$zip"
}

fetch_kenney() { # slug name dest_sub source_prefix
  local slug="$1" name="$2" sub="$3" src="$4"
  local target="$DEST/$name/$sub"
  if [[ $FORCE -eq 0 && -d "$target" && -n "$(ls -A "$target" 2>/dev/null)" ]]; then
    log "ok $name/$sub"
    return 0
  fi
  local zip tmp
  zip="$(kenney_zip "$slug" | tail -n1)"
  tmp="$(mktemp -d)"
  unzip -q -o "$zip" "${src}/*" -d "$tmp"
  rm -rf "$target"
  mkdir -p "$(dirname "$target")"
  mv "$tmp/$src" "$target"
  rm -rf "$tmp"
  log "unpacked $name/$sub"
}

fetch_kaykit() {
  local target="$DEST/kaykit_adventurers"
  if [[ $FORCE -eq 0 && -d "$target/Characters/gltf" && -n "$(ls -A "$target/Characters/gltf" 2>/dev/null)" ]]; then
    log "ok kaykit_adventurers"
    return 0
  fi
  local tgz="$CACHE/kaykit_adventurers.tar.gz"
  download "$KAYKIT_URL" "$tgz"
  local tmp
  tmp="$(mktemp -d)"
  tar -xzf "$tgz" -C "$tmp" --wildcards '*/addons/kaykit_character_pack_adventures/Characters/gltf/*' '*/addons/kaykit_character_pack_adventures/LICENSE.txt'
  rm -rf "$target"
  mkdir -p "$target"
  local base
  base="$(find "$tmp" -maxdepth 1 -mindepth 1 -type d | head -n1)"
  cp -r "$base/addons/kaykit_character_pack_adventures/Characters" "$target/Characters"
  cp "$base/addons/kaykit_character_pack_adventures/LICENSE.txt" "$target/LICENSE.txt"
  rm -rf "$tmp"
  log "unpacked kaykit_adventurers"
}

fetch_polyhaven() {
  local asset="$1" file="$2" url="$3"
  local dir="$DEST/polyhaven/$asset"
  if [[ $FORCE -eq 0 && -s "$dir/$file" ]]; then
    log "ok polyhaven/$asset/$file"
    return 0
  fi
  mkdir -p "$dir"
  download "$url" "$dir/$file"
}

log "asset root: $DEST"
log "cache: $CACHE"

for entry in "${KENNEY_PACKS[@]}"; do
  IFS=':' read -r slug name sub src <<<"$entry"
  fetch_kenney "$slug" "$name" "$sub" "$src"
done

fetch_kaykit

for entry in "${POLYHAVEN[@]}"; do
  IFS='|' read -r asset file url <<<"$entry"
  fetch_polyhaven "$asset" "$file" "$url"
done

touch "$DEST/.fetched"
log "done. third-party asset size: $(du -sh "$DEST" | cut -f1)"
