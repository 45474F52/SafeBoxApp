#!/usr/bin/env bash
#
# generate_licenses_md.sh — render a Markdown third-party license document
#                           from a JSON file
#
# SYNOPSIS
#   generate_licenses_md.sh [-i <in.json>] [-o <out.md>] [-s <section>] [-h|--help]
#
# DESCRIPTION
#   Reads the JSON produced by generate_licenses.sh / generate_licenses.ps1
#   and emits a Markdown document grouped by unique license text.
#   License type is detected heuristically from the text (MIT, Apache-2.0,
#   BSD-2/3-Clause, MPL-2.0, Zlib, Unlicense, Other).
#
# OPTIONS
#   -i, --input <path>   Input JSON.
#                        Default: assets/files/third_party_licenses.json
#   -o, --output <path>  Output Markdown file.
#                        Default: THIRD_PARTY_LICENSES.md
#   -s, --section <name> Optional section title (e.g. subproject name).
#                        When set, H1 becomes "Third-Party Licenses — <name>".
#   -h, --help           Show this help and exit.
#
# REQUIREMENTS
#   python3 (used for JSON parsing).
#
# EXIT CODES
#   0   Success.
#   1   Missing input, python3, or other error.
#
# EXAMPLES
#   cd ../safebox
#   ../tools/generate_licenses_md.sh -s safebox
#
set -euo pipefail

print_help() {
  sed -n '2,/^set -euo/p' "${BASH_SOURCE[0]}" \
    | sed -e 's/^# \{0,1\}//' -e '/^set -euo/d'
}

INPUT_JSON='assets/files/third_party_licenses.json'
OUTPUT_MD='THIRD_PARTY_LICENSES.md'
SECTION=''

while [[ $# -gt 0 ]]; do
  case "$1" in
    -i|--input)
      [[ $# -ge 2 ]] || { echo "ERROR: Missing value for $1" >&2; exit 1; }
      INPUT_JSON="$2"; shift 2 ;;
    -o|--output)
      [[ $# -ge 2 ]] || { echo "ERROR: Missing value for $1" >&2; exit 1; }
      OUTPUT_MD="$2"; shift 2 ;;
    -s|--section)
      [[ $# -ge 2 ]] || { echo "ERROR: Missing value for $1" >&2; exit 1; }
      SECTION="$2"; shift 2 ;;
    -h|--help)
      print_help; exit 0 ;;
    *)
      echo "ERROR: Unknown argument: $1 (use --help)" >&2; exit 1 ;;
  esac
done

if [[ ! -f "$INPUT_JSON" ]]; then
  echo "ERROR: Input not found: $INPUT_JSON" >&2
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "ERROR: python3 not found in PATH (required for JSON parsing)." >&2
  exit 1
fi

python3 - "$INPUT_JSON" "$OUTPUT_MD" "$SECTION" <<'PY'
import json, re, sys
from pathlib import Path

in_json, out_md, section = sys.argv[1], sys.argv[2], sys.argv[3]
entries = json.loads(Path(in_json).read_text(encoding='utf-8'))

def normalize(s):
    if s is None:
        return ''
    return re.sub(r'\s+', ' ', s.replace('\r\n', '\n')).strip()

def detect(text):
    t = (text or '').lower()
    if not t:
        return 'Unknown'
    if 'apache license' in t and 'version 2.0' in t:
        return 'Apache-2.0'
    if 'mozilla public license' in t and 'version 2.0' in t:
        return 'MPL-2.0'
    if 'permission is hereby granted, free of charge' in t:
        return 'MIT'
    if 'redistribution and use in source and binary forms' in t:
        return 'BSD-3-Clause' if 'neither the name' in t else 'BSD-2-Clause'
    if 'this software is provided' in t and 'as-is' in t:
        return 'Zlib'
    if 'the unlicense' in t:
        return 'Unlicense'
    return 'Other'

by_text = {}
raw_text = {}
for e in entries:
    pkg  = e.get('package') or '<unknown>'
    text = e.get('license') or ''
    norm = normalize(text)
    if norm not in by_text:
        by_text[norm] = []
        raw_text[norm] = text.strip()
    by_text[norm].append(pkg)

name_counts = {}
names_by_text = {}
for norm in by_text:
    detected = detect(raw_text[norm])
    c = name_counts.get(detected, 0)
    name_counts[detected] = c + 1
    names_by_text[norm] = detected if c == 0 else f"{detected} ({c + 1})"

groups = sorted(
    by_text.items(),
    key=lambda kv: (names_by_text[kv[0]], sorted(kv[1])[0]),
)

title = f'Third-Party Licenses — {section}' if section else 'Third-Party Licenses'
buf = []
buf.append(f'# {title}')
buf.append('')
buf.append('SafeBox includes the third-party packages listed below. '
           'Each license text is reproduced verbatim in the corresponding section. '
           'This file is generated and must not be edited by hand.')
buf.append('')
buf.append('## Summary')
buf.append('')
buf.append('| License | Packages |')
buf.append('|---------|----------|')
for norm, pkgs in groups:
    buf.append(f'| {names_by_text[norm]} | {len(pkgs)} |')
buf.append('')
buf.append('## License Texts')
buf.append('')
for norm, pkgs in groups:
    buf.append(f'### {names_by_text[norm]}')
    buf.append('')
    joined = ', '.join(f'`{p}`' for p in sorted(pkgs))
    buf.append(f'**Packages:** {joined}')
    buf.append('')
    buf.append('````text')
    buf.append(raw_text[norm])
    buf.append('````')
    buf.append('')

out_path = Path(out_md)
out_path.parent.mkdir(parents=True, exist_ok=True)
out_path.write_text('\n'.join(buf) + '\n', encoding='utf-8')
print(f"Wrote {out_md} ({len(entries)} packages, {len(groups)} unique license texts)")
PY