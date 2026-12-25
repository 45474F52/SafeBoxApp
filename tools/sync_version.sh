#!/usr/bin/env bash
#
# sync_version.sh — synchronize a single project version from VERSION file
#
# SYNOPSIS
#   sync_version.sh [-h|--help]
#
# DESCRIPTION
#   Reads the version from VERSION file in the project root and writes it
#   into every subproject:
#     - safebox/pubspec.yaml            -> version: field
#     - safebox_bridge/pubspec.yaml     -> version: field
#     - browser_extension/manifest.json -> "version" field
#
#   The version in VERSION file must match:
#     major.minor.patch[+build | -prerelease]
#   e.g. 1.0.0, 1.2.3+45, 2.0.0-beta.1
#
#   The script is idempotent: if a file already contains the same version,
#   it is not rewritten. Missing files are skipped with a warning and are
#   not treated as an error.
#
# OPTIONS
#   -h, --help    Show this help and exit.
#
# EXIT CODES
#   0   Success.
#   1   VERSION file is missing or contains an invalid version.
#
# EXAMPLES
#   ./tools/sync_version.sh
#       Sync the version across all subprojects.
#
set -euo pipefail

print_help() {
  sed -n '2,/^set -euo/p' "${BASH_SOURCE[0]}" \
    | sed -e 's/^# \{0,1\}//' -e '/^set -euo/d'
}

case "${1:-}" in
  -h|--help)
    print_help
    exit 0
    ;;
  "")
    ;;
  *)
    echo "ERROR: Unknown argument: $1 (use --help)" >&2
    exit 1
    ;;
esac

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION_FILE="$ROOT/VERSION"

if [[ ! -f "$VERSION_FILE" ]]; then
  echo "ERROR: Not found: $VERSION_FILE" >&2
  exit 1
fi

VERSION="$(tr -d '[:space:]' < "$VERSION_FILE")"

if [[ ! "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+([+-].+)?$ ]]; then
  echo "ERROR: Invalid version in VERSION file: '$VERSION'" >&2
  exit 1
fi

echo "Syncing version: $VERSION"

# Updates the `version: x.y.z` line in pubspec.yaml
update_pubspec() {
  local file="$1"
  if [[ ! -f "$file" ]]; then
    echo "  Skipped (not found): $file"
    return
  fi
  local before after
  before="$(cat "$file")"
  if grep -qE '^version:[[:space:]]*[^[:space:]]+' "$file"; then
    after="$(sed -E "s|^version:[[:space:]]*[^[:space:]]+|version: ${VERSION}|" "$file")"
  else
    after="${before}"$'\n'"version: ${VERSION}"$'\n'
  fi
  if [[ "$before" == "$after" ]]; then
    echo "  = $file (unchanged)"
  else
    printf '%s' "$after" > "$file"
    echo "  + $file"
  fi
}

# Updates the "version" field in manifest.json
# Uses perl so that the JSON insertion works on both GNU sed and BSD sed.
update_manifest() {
  local file="$1"
  if [[ ! -f "$file" ]]; then
    echo "  Skipped (not found): $file"
    return
  fi
  local before after
  before="$(cat "$file")"
  after="$(VERSION="$VERSION" perl -0777 -pe '
    my $v = $ENV{VERSION};
    if (/"version"\s*:\s*"[^"]*"/) {
      s/"version"\s*:\s*"[^"]*"/"version": "$v"/;
    } else {
      s/\{/{\n  "version": "$v",/;
    }
  ' "$file")"
  if [[ "$before" == "$after" ]]; then
    echo "  = $file (unchanged)"
  else
    printf '%s' "$after" > "$file"
    echo "  + $file"
  fi
}

update_pubspec "$ROOT/safebox/pubspec.yaml"
update_pubspec "$ROOT/safebox_bridge/pubspec.yaml"
update_manifest "$ROOT/browser_extension/manifest.json"

echo "Done."