#!/usr/bin/env bash
#
# make_extension_icons.sh — generate browser-extension icons from a source PNG
#
# SYNOPSIS
#   make_extension_icons.sh [-s <source.png>] [-o <outdir>] [-h|--help]
#
# DESCRIPTION
#   Reads a single source PNG (default: safebox/assets/icons/app_icon.png),
#   scales it to the standard browser-extension icon sizes (16, 48 and 128
#   pixels) with high-quality resampling, preserves aspect ratio
#   (letterboxed onto a transparent square canvas) and writes the results
#   to the output directory as icon16.png, icon48.png and icon128.png.
#
#   The output directory is created if it does not exist.
#
# OPTIONS
#   -s, --source <path>   Source PNG image.
#                         Default: ../safebox/assets/icons/app_icon.png
#                         (relative to the script directory).
#   -o, --outdir <path>   Output directory for icon16/48/128.png.
#                         Default: ../browser_extension/icons
#                         (relative to the script directory).
#   -h, --help            Show this help and exit.
#
# REQUIREMENTS
#   ImageMagick (`magick` or `convert`). Install with:
#     Debian/Ubuntu: sudo apt install imagemagick
#     macOS:         brew install imagemagick
#     Fedora:        sudo dnf install ImageMagick
#
# EXIT CODES
#   0   Success.
#   1   Bad arguments, missing source file, or ImageMagick not installed.
#
# EXAMPLES
#   ./tools/make_extension_icons.sh
#       Generate icons using the default source and output paths.
#
#   ./tools/make_extension_icons.sh -s ./logo.png -o ./ext/icons
#       Generate icons from a custom source into a custom directory.
#
set -euo pipefail

print_help() {
  sed -n '2,/^set -euo/p' "${BASH_SOURCE[0]}" \
    | sed -e 's/^# \{0,1\}//' -e '/^set -euo/d'
}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="$SCRIPT_DIR/../safebox/assets/icons/app_icon.png"
OUT_DIR="$SCRIPT_DIR/../browser_extension/icons"

while [[ $# -gt 0 ]]; do
  case "$1" in
    -s|--source)
      [[ $# -ge 2 ]] || { echo "ERROR: Missing value for $1" >&2; exit 1; }
      SOURCE="$2"; shift 2 ;;
    -o|--outdir)
      [[ $# -ge 2 ]] || { echo "ERROR: Missing value for $1" >&2; exit 1; }
      OUT_DIR="$2"; shift 2 ;;
    -h|--help)
      print_help; exit 0 ;;
    *)
      echo "ERROR: Unknown argument: $1 (use --help)" >&2; exit 1 ;;
  esac
done

if [[ ! -f "$SOURCE" ]]; then
  echo "ERROR: Source not found: $SOURCE" >&2
  exit 1
fi

# Pick an ImageMagick binary (v7 `magick` preferred, v6 `convert` fallback).
if command -v magick >/dev/null 2>&1; then
  IM=(magick)
elif command -v convert >/dev/null 2>&1; then
  IM=(convert)
else
  echo "ERROR: ImageMagick not found (need 'magick' or 'convert')." >&2
  exit 1
fi

mkdir -p "$OUT_DIR"

for size in 16 48 128; do
  out="$OUT_DIR/icon${size}.png"
  "${IM[@]}" "$SOURCE" \
    -filter Lanczos \
    -resize "${size}x${size}" \
    -background none \
    -gravity center \
    -extent "${size}x${size}" \
    "$out"
  echo "OK $out"
done