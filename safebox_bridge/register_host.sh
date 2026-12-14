#!/usr/bin/env bash
set -euo pipefail
EXT_ID="${1:?Usage: register_host.sh <extension-id> [bridge-path]}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BRIDGE="$(realpath "${2:-$SCRIPT_DIR/safebox_bridge}")"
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