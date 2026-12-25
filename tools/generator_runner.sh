#!/usr/bin/env bash
#
# generator_runner.sh — generate THIRD_PARTY_LICENSES.md for safebox
#                       and safebox_bridge
#
# SYNOPSIS
#   generator_runner.sh [-r <root>] [-o <out.md>] [-s <subproject> ...] [-h|--help]
#
# DESCRIPTION
#   Orchestrates the license generation pipeline for every Dart/Flutter
#   subproject under SafeBoxApp:
#     1. For each subproject, runs generate_licenses.sh to produce a JSON
#        file with collected license texts.
#     2. Runs generate_licenses_md.sh to render a Markdown section.
#     3. Concatenates the sections into a single SafeBoxApp/THIRD_PARTY_LICENSES.md.
#
#   JSON output location:
#     - For Flutter subprojects that have an assets/ directory (e.g. safebox),
#       the JSON is written to <subproject>/assets/files/third_party_licenses.json
#       so it can be bundled with the app.
#     - For plain Dart subprojects without assets (e.g. safebox_bridge), the
#       JSON is written to a temporary file and removed after rendering.
#
# OPTIONS
#   -r, --root <dir>         Root directory containing the subprojects.
#                            Default: parent of this script directory
#                            (i.e. SafeBoxApp).
#   -o, --out <path>         Output Markdown file.
#                            Default: <root>/THIRD_PARTY_LICENSES.md
#   -s, --subproject <name>  Subproject folder name under root. May be
#                            repeated. Default: safebox, safebox_bridge.
#   -h, --help               Show this help and exit.
#
# REQUIREMENTS
#   bash, dart in PATH, python3 (for JSON parsing).
#
# EXIT CODES
#   0   Success.
#   1   Bad arguments, missing dart/python3, or a generation step failed.
#
# EXAMPLES
#   ./tools/generator_runner.sh
#       Regenerate the license document for both subprojects.
#
set -euo pipefail

print_help() {
  sed -n '2,/^set -euo/p' "${BASH_SOURCE[0]}" \
    | sed -e 's/^# \{0,1\}//' -e '/^set -euo/d'
}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
MD_OUT=''
declare -a SUBPROJECTS=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    -r|--root)
      [[ $# -ge 2 ]] || { echo "❌ Missing value for $1" >&2; exit 1; }
      ROOT="$2"; shift 2 ;;
    -o|--out)
      [[ $# -ge 2 ]] || { echo "❌ Missing value for $1" >&2; exit 1; }
      MD_OUT="$2"; shift 2 ;;
    -s|--subproject)
      [[ $# -ge 2 ]] || { echo "❌ Missing value for $1" >&2; exit 1; }
      SUBPROJECTS+=("$2"); shift 2 ;;
    -h|--help)
      print_help; exit 0 ;;
    *)
      echo "❌ Unknown argument: $1 (use --help)" >&2; exit 1 ;;
  esac
done

if [[ ${#SUBPROJECTS[@]} -eq 0 ]]; then
  SUBPROJECTS=(safebox safebox_bridge)
fi

if [[ -z "$MD_OUT" ]]; then
  MD_OUT="$ROOT/THIRD_PARTY_LICENSES.md"
fi

command -v dart >/dev/null 2>&1 || { echo "❌ dart not found in PATH." >&2; exit 1; }

GEN_JSON="$SCRIPT_DIR/generate_licenses.sh"
GEN_MD="$SCRIPT_DIR/generate_licenses_md.sh"
[[ -f "$GEN_JSON" ]] || { echo "❌ Not found: $GEN_JSON" >&2; exit 1; }
[[ -f "$GEN_MD"   ]] || { echo "❌ Not found: $GEN_MD"   >&2; exit 1; }

mkdir -p "$(dirname "$MD_OUT")"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

SECTIONS=()

for sub in "${SUBPROJECTS[@]}"; do
  subdir="$ROOT/$sub"
  if [[ ! -d "$subdir" ]]; then
    echo "⚠️  Subproject not found: $subdir (skipped)" >&2
    continue
  fi
  if [[ ! -f "$subdir/pubspec.yaml" ]]; then
    echo "⚠️  pubspec.yaml not found in $subdir (skipped)" >&2
    continue
  fi

  echo "==> Processing $sub"

  # Flutter subprojects (with assets/ directory) get the JSON inside the
  # project so it can be bundled. Plain Dart subprojects use a temp file.
  if [[ -d "$subdir/assets" ]]; then
    json_out="$subdir/assets/files/third_party_licenses.json"
    remove_json_after=0
  else
    json_out="$TMP_DIR/third_party_licenses.$sub.json"
    remove_json_after=1
  fi

  echo "==>   Generating JSON for $sub -> $json_out"
  ( cd "$subdir" && "$GEN_JSON" -o "$json_out" ) \
    || { echo "❌ generate_licenses.sh failed for $sub" >&2; exit 1; }

  if [[ ! -f "$json_out" ]]; then
    echo "❌ Expected output missing: $json_out" >&2
    exit 1
  fi

  tmp_md="$TMP_DIR/$sub.md"
  echo "==>   Rendering Markdown for $sub"
  ( cd "$subdir" && "$GEN_MD" -i "$json_out" -o "$tmp_md" -s "$sub" ) \
    || { echo "❌ generate_licenses_md.sh failed for $sub" >&2; exit 1; }

  if [[ ! -f "$tmp_md" ]]; then
    echo "❌ Expected output missing: $tmp_md" >&2
    exit 1
  fi
  SECTIONS+=("$tmp_md")

  if [[ $remove_json_after -eq 1 && -f "$json_out" ]]; then
    rm -f "$json_out"
  fi
done

if [[ ${#SECTIONS[@]} -eq 0 ]]; then
  echo "❌ No subprojects processed; nothing to write to $MD_OUT" >&2
  exit 1
fi

: > "$MD_OUT"
first=1
for f in "${SECTIONS[@]}"; do
  if [[ $first -eq 0 ]]; then printf '\n\n' >> "$MD_OUT"; fi
  cat "$f" >> "$MD_OUT"
  first=0
done

echo "Done. -> $MD_OUT"