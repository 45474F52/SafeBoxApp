#!/usr/bin/env sh

set -eu

PROJECT_ROOT="${1:-$(pwd)}"
MD_OUT="${2:-$PROJECT_ROOT/../THIRD_PARTY_LICENSES.md}"

fail() {
    printf 'ERROR: %s\n' "$1" >&2
    exit 1
}

step() {
    printf '==> %s\n' "$1"
}

command -v dart >/dev/null 2>&1 || fail 'dart not found in PATH.'

cd "$PROJECT_ROOT" || fail "Cannot cd to '$PROJECT_ROOT'"

[ -f pubspec.yaml ] || fail "pubspec.yaml not found in '$PROJECT_ROOT'."

SCRIPTS_DIR="$PROJECT_ROOT/scripts"
[ -d "$SCRIPTS_DIR" ] || SCRIPTS_DIR="$PROJECT_ROOT"

JSON_SCRIPT="$SCRIPTS_DIR/generate_licenses_json.dart"
MD_SCRIPT="$SCRIPTS_DIR/generate_third_party_licenses_md.dart"

[ -f "$JSON_SCRIPT" ] || fail "Not found: $JSON_SCRIPT"
[ -f "$MD_SCRIPT" ]   || fail "Not found: $MD_SCRIPT"

# --- 1: JSON ------------------------------------------------------------
step 'Generating third_party_licenses.json'
dart run "$JSON_SCRIPT" || fail "generate_licenses_json.dart failed."

JSON_OUT="$PROJECT_ROOT/assets/files/third_party_licenses.json"
[ -f "$JSON_OUT" ] || fail "Expected output missing: $JSON_OUT"

# --- 2: Markdown --------------------------------------------------------
step 'Generating THIRD_PARTY_LICENSES.md'
mkdir -p "$(dirname "$MD_OUT")"
dart run "$MD_SCRIPT" "$JSON_OUT" "$MD_OUT" || fail "generate_third_party_licenses_md.dart failed."

[ -f "$MD_OUT" ] || fail "Expected output missing: $MD_OUT"

printf 'Done.\n'