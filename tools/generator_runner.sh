#!/usr/bin/env bash
#
# generator_runner.sh — generate THIRD_PARTY_LICENSES.md for the whole SafeBoxApp
#
# SYNOPSIS
#   generator_runner.sh [-r <root>] [-o <out.md>] [-s <subproject> ...] [-h|--help]
#
# DESCRIPTION
#   Runs the license generation pipeline once for all subprojects:
#     1. generate_licenses.sh collects license texts from every subproject
#        under SafeBoxApp into safebox/assets/files/third_party_licenses.json.
#     2. generate_licenses_md.sh renders that JSON into
#        SafeBoxApp/THIRD_PARTY_LICENSES.md.
#
#   Each step is implemented by a sibling script in this tools/ directory.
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
#   bash, python3 (for JSON parsing).
#
# EXIT CODES
#   0   Success.
#   1   Bad arguments, missing python3, or a generation step failed.
#
# EXAMPLES
#   ./tools/generator_runner.sh
#       Regenerate the license document for all subprojects.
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
      [[ $# -ge 2 ]] || { echo "ERROR: Missing value for $1" >&2; exit 1; }
      ROOT="$2"; shift 2 ;;
    -o|--out)
      [[ $# -ge 2 ]] || { echo "ERROR: Missing value for $1" >&2; exit 1; }
      MD_OUT="$2"; shift 2 ;;
    -s|--subproject)
      [[ $# -ge 2 ]] || { echo "ERROR: Missing value for $1" >&2; exit 1; }
      SUBPROJECTS+=("$2"); shift 2 ;;
    -h|--help)
      print_help; exit 0 ;;
    *)
      echo "ERROR: Unknown argument: $1 (use --help)" >&2; exit 1 ;;
  esac
done

if [[ ${#SUBPROJECTS[@]} -eq 0 ]]; then
  SUBPROJECTS=(safebox safebox_bridge)
fi

if [[ -z "$MD_OUT" ]]; then
  MD_OUT="$ROOT/THIRD_PARTY_LICENSES.md"
fi

GEN_JSON="$SCRIPT_DIR/generate_licenses.sh"
GEN_MD="$SCRIPT_DIR/generate_licenses_md.sh"
[[ -f "$GEN_JSON" ]] || { echo "ERROR: Not found: $GEN_JSON" >&2; exit 1; }
[[ -f "$GEN_MD"   ]] || { echo "ERROR: Not found: $GEN_MD"   >&2; exit 1; }

mkdir -p "$(dirname "$MD_OUT")"

JSON_OUT="$ROOT/safebox/assets/files/third_party_licenses.json"

echo "==> Collecting licenses from all subprojects"
"$GEN_JSON" -r "$ROOT" -o "$JSON_OUT" -s "${SUBPROJECTS[@]}" \
  || { echo "ERROR: generate_licenses.sh failed" >&2; exit 1; }

if [[ ! -f "$JSON_OUT" ]]; then
  echo "ERROR: Expected output missing: $JSON_OUT" >&2
  exit 1
fi

echo "==> Rendering $MD_OUT"
"$GEN_MD" -i "$JSON_OUT" -o "$MD_OUT" \
  || { echo "ERROR: generate_licenses_md.sh failed" >&2; exit 1; }

if [[ ! -f "$MD_OUT" ]]; then
  echo "ERROR: Expected output missing: $MD_OUT" >&2
  exit 1
fi

echo "Done. -> $MD_OUT"