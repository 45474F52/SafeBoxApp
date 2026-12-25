#!/usr/bin/env bash
#
# generate_licenses.sh — collect third-party license texts for a
#                        Dart/Flutter project into JSON
#
# SYNOPSIS
#   generate_licenses.sh [-o <out.json>] [-h|--help]
#
# DESCRIPTION
#   Reads .dart_tool/package_config.json, walks every resolved package, finds
#   LICENSE / COPYING / UNLICENSE files in the package root, concatenates
#   their contents and writes a JSON array of objects:
#     { "package": "<name>", "license": "<text>" }
#
#   Flutter SDK packages (paths containing /flutter/packages/ or
#   /bin/cache/pkg/, and sky_engine) are skipped because Flutter registers
#   their licenses itself.
#
#   Must be run from the project root (the directory containing pubspec.yaml
#   and .dart_tool/package_config.json).
#
# OPTIONS
#   -o, --out <path>   Output JSON path.
#                      Default: assets/files/third_party_licenses.json
#   -h, --help         Show this help and exit.
#
# REQUIREMENTS
#   python3 (used for JSON parsing).
#
# EXIT CODES
#   0   Success.
#   1   Missing package_config.json, python3, or other error.
#
# EXAMPLES
#   cd ../safebox
#   ../tools/generate_licenses.sh
#
set -euo pipefail

print_help() {
  sed -n '2,/^set -euo/p' "${BASH_SOURCE[0]}" \
    | sed -e 's/^# \{0,1\}//' -e '/^set -euo/d'
}

OUT_FILE='assets/files/third_party_licenses.json'

while [[ $# -gt 0 ]]; do
  case "$1" in
    -o|--out)
      [[ $# -ge 2 ]] || { echo "❌ Missing value for $1" >&2; exit 1; }
      OUT_FILE="$2"; shift 2 ;;
    -h|--help)
      print_help; exit 0 ;;
    *)
      echo "❌ Unknown argument: $1 (use --help)" >&2; exit 1 ;;
  esac
done

if [[ ! -f .dart_tool/package_config.json ]]; then
  echo "❌ package_config.json not found. Run 'flutter pub get'." >&2
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "❌ python3 not found in PATH (required for JSON parsing)." >&2
  exit 1
fi

python3 - "$OUT_FILE" <<'PY'
import json, os, sys
from pathlib import Path

out_file = sys.argv[1]
cfg_path = Path('.dart_tool/package_config.json')
cfg = json.loads(cfg_path.read_text(encoding='utf-8'))

entries = []
for pkg in cfg.get('packages', []):
    name = pkg['name']
    root_uri = pkg['rootUri']
    if root_uri.startswith('file://'):
        root = Path(root_uri[len('file://'):])
    else:
        root = (cfg_path.parent / root_uri).resolve()
    sroot = str(root).replace('\\', '/')

    if ('/flutter/packages/' in sroot or
        '/bin/cache/pkg/' in sroot or
        name == 'sky_engine'):
        continue
    if not root.is_dir():
        continue

    lic_files = sorted(
        f for f in root.iterdir()
        if f.is_file() and (
            f.name.upper().startswith('LICENSE') or
            f.name.upper().startswith('COPYING') or
            f.name.upper() == 'UNLICENSE'
        )
    )
    if not lic_files:
        continue

    text = '\n\n'.join(f.read_text(encoding='utf-8', errors='replace') for f in lic_files)
    entries.append({'package': name, 'license': text})

entries.sort(key=lambda e: e['package'])
out_path = Path(out_file)
out_path.parent.mkdir(parents=True, exist_ok=True)
out_path.write_text(
    json.dumps(entries, ensure_ascii=False, indent=2) + '\n',
    encoding='utf-8',
)
print(f"Written {len(entries)} licenses -> {out_file}")
PY