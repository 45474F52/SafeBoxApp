#!/usr/bin/env bash
#
# register_host.sh — register the SafeBox native messaging host for
#                    Chrome / Chromium
#
# SYNOPSIS
#   register_host.sh <extension-id> [bridge-path] [-h|--help]
#
# DESCRIPTION
#   Writes the native messaging host manifest (com.safebox.bridge.json) into
#   the Chrome and Chromium NativeMessagingHosts directories of the current
#   user, pointing at the bridge executable.
#
#   The manifest allows the given Chrome extension ID to connect to the
#   bridge over stdio.
#
#   The bridge path defaults to ../safebox_bridge/build relative to this
#   script (i.e. SafeBoxApp/safebox_bridge/build when the script lives in
#   SafeBoxApp/tools).
#
# ARGUMENTS
#   <extension-id>    Chrome extension ID (32 lowercase letters a-p). Required.
#   [bridge-path]     Path to the bridge executable. Default:
#                     ../safebox_bridge/build relative to this script.
#
# OPTIONS
#   -h, --help        Show this help and exit.
#
# EXIT CODES
#   0   Success.
#   1   Bad arguments, missing bridge, or invalid extension ID.
#
# EXAMPLES
#   ./tools/register_host.sh abcdefghijklmnopabcdefghijklmnop
#       Register the host using the default bridge path.
#
#   ./tools/register_host.sh abcdefghijklmnopabcdefghijklmnop ../safebox_bridge/build/safebox_bridge
#       Register the host with an explicit bridge path.
#
set -euo pipefail

print_help() {
  sed -n '2,/^set -euo/p' "${BASH_SOURCE[0]}" \
    | sed -e 's/^# \{0,1\}//' -e '/^set -euo/d'
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  print_help
  exit 0
fi

EXT_ID="${1:?Usage: register_host.sh <extension-id> [bridge-path]}"
if [[ ! "$EXT_ID" =~ ^[a-p]{32}$ ]]; then
  echo "ERROR: Invalid Chrome extension ID: '$EXT_ID' (expected 32 chars a-p)." >&2
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BRIDGE="${2:-$SCRIPT_DIR/../safebox_bridge/build/safebox_bridge}"

if [[ ! -e "$BRIDGE" ]]; then
  echo "ERROR: Bridge not found: $BRIDGE" >&2
  exit 1
fi
BRIDGE="$(perl -MCwd -e 'print Cwd::abs_path($ARGV[0])' "$BRIDGE")"

chmod +x "$BRIDGE"

read -r -d '' MANIFEST <<EOF || true
{
  "name": "com.safebox.bridge",
  "description": "SafeBox Autofill Bridge",
  "path": "$BRIDGE",
  "type": "stdio",
  "allowed_origins": ["chrome-extension://$EXT_ID/"]
}
EOF

if [[ "$(uname)" == "Darwin" ]]; then
  DIRS=(
    "$HOME/Library/Application Support/Google/Chrome/NativeMessagingHosts"
    "$HOME/Library/Application Support/Chromium/NativeMessagingHosts"
  )
else
  DIRS=(
    "$HOME/.config/google-chrome/NativeMessagingHosts"
    "$HOME/.config/chromium/NativeMessagingHosts"
  )
fi

for d in "${DIRS[@]}"; do
  mkdir -p "$d"
  printf '%s\n' "$MANIFEST" > "$d/com.safebox.bridge.json"
  echo "Registered: $d/com.safebox.bridge.json"
done