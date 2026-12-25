#!/usr/bin/env bash
#
# generate_licenses.sh — collect third-party license texts from all
#                        SafeBox subprojects into one JSON
#
# SYNOPSIS
#   generate_licenses.sh [-r <root>] [-s <subproject> ...] [-o <out.json>] [-h|--help]
#
# DESCRIPTION
#   Walks every Dart/Flutter subproject under ProjectRoot (default: the
#   parent of this script directory, i.e. SafeBoxApp), reads its
#   .dart_tool/package_config.json, collects LICENSE / COPYING / UNLICENSE
#   files from each resolved package root, and writes a single JSON array:
#
#     [ { "package": "<name>", "license": "<text>" }, ... ]
#
#   Packages are deduplicated by package name; if the same package is
#   resolved in more than one subproject, the first occurrence wins.
#
#   Flutter SDK packages (paths containing /flutter/packages/ or
#   /bin/cache/pkg/, and sky_engine) are skipped.
#
#   The output is written to safebox/assets/files/third_party_licenses.json
#   by default, regardless of the current working directory.
#
# OPTIONS
#   -r, --root <dir>         Root directory containing the subprojects.
#                            Default: parent of this script directory
#                            (i.e. SafeBoxApp).
#   -s, --subproject <name>  Subproject folder name under root. May be
#                            repeated. Default: safebox, safebox_bridge.
#                            Subprojects without pubspec.yaml or without
#                            .dart_tool/package_config.json are skipped
#                            with a warning.
#   -o, --out <path>         Output JSON path.
#                            Default: <root>/safebox/assets/files/third_party_licenses.json
#   -h, --help               Show this help and exit.
#
# REQUIREMENTS
#   python3 (used for JSON parsing).
#
# EXIT CODES
#   0   Success.
#   1   Bad arguments, no subprojects with package_config.json, or other error.
#
# EXAMPLES
#   ./tools/generate_licenses.sh
#       Collect licenses from safebox and safebox_bridge into
#       safebox/assets/files/third_party_licenses.json.
#
#   ./tools/generate_licenses.sh -s safebox -o /tmp/lic.json
#
set -euo pipefail

print_help() {
  sed -n '2,/^set -euo/p' "${BASH_SOURCE[0]}" \
    | sed -e 's/^# \{0,1\}//' -e '/^set -euo/d'
}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
OUT_FILE=''
declare -a SUBPROJECTS=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    -r|--root)
      [[ $# -ge 2 ]] || { echo "ERROR: Missing value for $1" >&2; exit 1; }
      ROOT="$2"; shift 2 ;;
    -s|--subproject)
      [[ $# -ge 2 ]] || { echo "ERROR: Missing value for $1" >&2; exit 1; }
      SUBPROJECTS+=("$2"); shift 2 ;;
    -o|--out)
      [[ $# -ge 2 ]] || { echo "ERROR: Missing value for $1" >&2; exit 1; }
      OUT_FILE="$2"; shift 2 ;;
    -h|--help)
      print_help; exit 0 ;;
    *)
      echo "ERROR: Unknown argument: $1 (use --help)" >&2; exit 1 ;;
  esac
done

if [[ ${#SUBPROJECTS[@]} -eq 0 ]]; then
  SUBPROJECTS=(safebox safebox_bridge)
fi

if [[ -z "$OUT_FILE" ]]; then
  OUT_FILE="$ROOT/safebox/assets/files/third_party_licenses.json"
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "ERROR: python3 not found in PATH (required for JSON parsing)." >&2
  exit 1
fi

python3 - "$ROOT" "$OUT_FILE" "${SUBPROJECTS[@]}" <<'PY'
import json, sys
from pathlib import Path

root = Path(sys.argv[1])
out_file = Path(sys.argv[2])
subprojects = sys.argv[3:]

by_name = {}
scanned = 0

for sub in subprojects:
    subdir = root / sub
    if not subdir.is_dir():
        print(f"WARNING: subproject not found: {subdir} (skipped)", file=sys.stderr)
        continue
    if not (subdir / 'pubspec.yaml').is_file():
        print(f"WARNING: pubspec.yaml not found in {subdir} (skipped)", file=sys.stderr)
        continue
    cfg_path = subdir / '.dart_tool' / 'package_config.json'
    if not cfg_path.is_file():
        print(f"WARNING: package_config.json not found in {subdir}; "
              f"run 'flutter pub get' (skipped)", file=sys.stderr)
        continue

    print(f"Scanning {sub}")
    cfg = json.loads(cfg_path.read_text(encoding='utf-8'))

    for pkg in cfg.get('packages', []):
        name = pkg['name']
        root_uri = pkg['rootUri']
        if root_uri.startswith('file://'):
            pkg_root = Path(root_uri[len('file://'):])
        else:
            pkg_root = (cfg_path.parent / root_uri).resolve()
        sroot = str(pkg_root).replace('\\', '/')

        if ('/flutter/packages/' in sroot or
            '/bin/cache/pkg/' in sroot or
            name == 'sky_engine'):
            continue
        if not pkg_root.is_dir():
            continue

        lic_files = sorted(
            f for f in pkg_root.iterdir()
            if f.is_file() and (
                f.name.upper().startswith('LICENSE') or
                f.name.upper().startswith('COPYING') or
                f.name.upper() == 'UNLICENSE'
            )
        )
        if not lic_files:
            continue

        text = '\n\n'.join(
            f.read_text(encoding='utf-8', errors='replace') for f in lic_files
        )
        if name not in by_name:
            by_name[name] = text

    scanned += 1

if scanned == 0:
    print("ERROR: No subprojects with package_config.json were found.", file=sys.stderr)
    sys.exit(1)

entries = [{'package': k, 'license': by_name[k]} for k in sorted(by_name)]
out_file.parent.mkdir(parents=True, exist_ok=True)
out_file.write_text(
    json.dumps(entries, ensure_ascii=False, indent=2) + '\n',
    encoding='utf-8',
)
print(f"Written {len(entries)} licenses from {scanned} subproject(s) -> {out_file}")
PY