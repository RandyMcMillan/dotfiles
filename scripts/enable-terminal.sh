#!/usr/bin/env bash
set -euo pipefail

# 1. Register Terminal in the Developer Tools list
sudo spctl developer-mode enable-terminal

# 2. Open System Settings directly to Privacy & Security > Developer Tools
open "x-apple.systempreferences:com.apple.preference.security?Privacy_DevTools"

# 3. Bring System Settings to the foreground via AppleScript
osascript <<'EOF'
tell application "System Settings"
    activate
end tell
EOF

### printf "TRY:\n"
### printf "gh gist create scripts/enable-terminal.sh --public --desc \"Enable Terminal in macOS Developer Tools\"" && echo
