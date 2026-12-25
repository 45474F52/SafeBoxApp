#!/usr/bin/env bash
#
# check_unused_packages.sh — find packages declared in pubspec.yaml that
#                             are not imported anywhere in lib/
#
# SYNOPSIS
#   check_unused_packages.sh [-t name:pubspec:lib ...] [-k pkg ...] [-h|--help]
#
# DESCRIPTION
#   Scans one or more pubspec.yaml files, extracts package names from the
#   dependencies and dev_dependencies sections, then searches all
#   non-generated .dart files under the corresponding lib/ directories for
#   `package:<name>/` imports.
#
#   A package is reported as "possibly unused" when no import is found and it
#   is not listed in the always-keep set (code generators, build tools,
#   lint/test packages, SDK packages, etc.).
#
#   By default the script analyses the safebox and safebox_bridge projects
#   located next to the tools/ directory:
#     - SafeBoxApp/safebox
#     - SafeBoxApp/safebox_bridge
#
# OPTIONS
#   -t, --target <name:pubspec:lib>
#       Add a project target. May be repeated. Each value has three
#       colon-separated parts: display name, path to pubspec.yaml, path
#       to lib/. When -t is given, the default targets are NOT used.
#
#   -k, --keep <pkg>
#       Additional package name to always treat as used. May be repeated.
#
#   -h, --help
#       Show this help and exit.
#
# EXIT CODES
#   0   Success (even if unused packages are found).
#   1   Bad arguments, or a required file/directory is missing.
#
# EXAMPLES
#   ./check_unused_packages.sh
#       Analyse safebox and safebox_bridge with default paths.
#
#   ./check_unused_packages.sh -t "app:../safebox/pubspec.yaml:../safebox/lib"
#       Analyse a single project.
#
#   ./check_unused_packages.sh \
#       -t "safebox:../safebox/pubspec.yaml:../safebox/lib" \
#       -t "bridge:../safebox_bridge/pubspec.yaml:../safebox_bridge/lib" \
#       -k riverpod_generator
#
set -euo pipefail

print_help() {
  sed -n '2,/^set -euo/p' "${BASH_SOURCE[0]}" \
    | sed -e 's/^# \{0,1\}//' -e '/^set -euo/d'
}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# SCRIPT_DIR = SafeBoxApp/tools, so its parent is SafeBoxApp
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# ---------- Parse args ----------
declare -a TARGETS=()
declare -a EXTRA_KEEP=()
USE_DEFAULT_TARGETS=1

while [[ $# -gt 0 ]]; do
  case "$1" in
    -t|--target)
      [[ $# -ge 2 ]] || { echo "ERROR: Missing value for $1" >&2; exit 1; }
      TARGETS+=("$2"); USE_DEFAULT_TARGETS=0; shift 2 ;;
    -k|--keep)
      [[ $# -ge 2 ]] || { echo "ERROR: Missing value for $1" >&2; exit 1; }
      EXTRA_KEEP+=("$2"); shift 2 ;;
    -h|--help)
      print_help; exit 0 ;;
    *)
      echo "ERROR: Unknown argument: $1 (use --help)" >&2; exit 1 ;;
  esac
done

if [[ $USE_DEFAULT_TARGETS -eq 1 ]]; then
  TARGETS+=("safebox:$ROOT/safebox/pubspec.yaml:$ROOT/safebox/lib")
  TARGETS+=("safebox_bridge:$ROOT/safebox_bridge/pubspec.yaml:$ROOT/safebox_bridge/lib")
fi

# ---------- Packages that must never be reported as unused ----------
DEFAULT_KEEP=(
  build_runner freezed json_serializable
  flutter_launcher_icons flutter_native_splash yaml
  flutter_test flutter_lints flutter_localizations
  flutter local_auth_android local_auth_platform_interface
)

is_kept() {
  local pkg="$1"
  local k
  for k in "${DEFAULT_KEEP[@]}" "${EXTRA_KEEP[@]:-}"; do
    [[ -n "$k" && "$k" == "$pkg" ]] && return 0
  done
  return 1
}

# ---------- Extract package names from a pubspec.yaml ----------
# Uses perl (not awk) so it works identically on Linux and macOS/BSD.
extract_packages() {
  local pubspec="$1"
  perl -ne '
    BEGIN { $in_sec = 0; $sec_indent = -1 }
    next if /^\s*$/;
    next if /^\s*#/;
    if (/^(\s*)(dependencies|dev_dependencies)\s*:\s*$/) {
      $in_sec = 1; $sec_indent = length($1); next;
    }
    if ($in_sec) {
      /^(\s*)/; my $indent = length($1);
      if ($indent <= $sec_indent) { $in_sec = 0; next; }
      if (/^\s+([A-Za-z0-9_]+)\s*:/) {
        my $pkg = $1;
        next if $pkg eq "sdk";
        if (!$seen{$pkg}++) { print "$pkg\n"; }
      }
    }
  ' "$pubspec"
}

# ---------- List .dart files under lib/, excluding generated ones ----------
list_dart_files() {
  local libdir="$1"
  find "$libdir" -type f -name '*.dart' \
    ! -name '*.g.dart' \
    ! -name '*.freezed.dart' \
    ! -name '*.gr.dart' \
    ! -name '*.mocks.dart' \
    ! -name '*.config.dart' \
    ! -path '*/.dart_tool/*' \
    ! -path '*/build/*' \
    ! -path '*/.idea/*' \
    ! -path '*/.widget_preview/*'
}

# ---------- Main loop ----------
for spec in "${TARGETS[@]}"; do
  IFS=':' read -r name pubspec libdir <<< "$spec"

  echo "=================================================="
  echo "Project: $name"
  echo "=================================================="

  if [[ ! -f "$pubspec" ]]; then
    echo "WARNING: pubspec not found: $pubspec (skipped)" >&2
    continue
  fi
  if [[ ! -d "$libdir" ]]; then
    echo "WARNING: lib directory not found: $libdir (skipped)" >&2
    continue
  fi

  # Read extracted packages into an array (bash 3.2-compatible: no mapfile)
  PACKAGES=()
  while IFS= read -r pkg; do
    [[ -n "$pkg" ]] && PACKAGES+=("$pkg")
  done < <(extract_packages "$pubspec")

  if [[ ${#PACKAGES[@]} -eq 0 ]]; then
    echo "WARNING: No packages extracted from $pubspec" >&2
    continue
  fi

  echo "Packages in pubspec.yaml: ${#PACKAGES[@]}"

  DART_FILES=()
  while IFS= read -r f; do
    [[ -n "$f" ]] && DART_FILES+=("$f")
  done < <(list_dart_files "$libdir")

  echo ".dart files to analyse:   ${#DART_FILES[@]}"
  echo ""

  USED=()
  UNUSED=()
  KEPT=()

  for pkg in "${PACKAGES[@]}"; do
    if is_kept "$pkg"; then
      KEPT+=("$pkg")
      continue
    fi

    if [[ ${#DART_FILES[@]} -gt 0 ]] && \
       grep -qF "package:${pkg}/" "${DART_FILES[@]}" 2>/dev/null; then
      USED+=("$pkg")
    else
      UNUSED+=("$pkg")
    fi
  done

  echo "===== Used (${#USED[@]}) ====="
  if [[ ${#USED[@]} -eq 0 ]]; then
    echo "  (none)"
  else
    printf '%s\n' "${USED[@]}" | sort | sed 's/^/  + /'
  fi
  echo ""

  echo "===== Kept by rule (code generators, etc.) (${#KEPT[@]}) ====="
  if [[ ${#KEPT[@]} -eq 0 ]]; then
    echo "  (none)"
  else
    printf '%s\n' "${KEPT[@]}" | sort | sed 's/^/  ~ /'
  fi
  echo ""

  echo "===== Possibly unused (${#UNUSED[@]}) ====="
  if [[ ${#UNUSED[@]} -eq 0 ]]; then
    echo "  (none)"
  else
    printf '%s\n' "${UNUSED[@]}" | sort | sed 's/^/  ? /'
  fi
  echo ""
done