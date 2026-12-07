#!/bin/bash
set -euo pipefail

# WSL only: make xdg-open hand http/https/HTML to ~/.local/bin/winopen, which opens
# them with the Windows default browser. With a WSLg display, xdg-open uses the
# x-scheme-handler (e.g. a Linux Chrome inside WSL) and never looks at $BROWSER.
# `after_` so winopen.desktop is already in ~/.local/share/applications.
# Only touches these three entries; other handlers in ~/.config/mimeapps.list
# (e.g. Claude Code's claude-cli) are left alone.
if ! grep -qi microsoft /proc/sys/kernel/osrelease 2>/dev/null; then
    echo "==> Skipping winopen registration: not running under WSL."
elif ! command -v xdg-mime &>/dev/null; then
    echo "==> Skipping winopen registration: xdg-mime not found (apt install xdg-utils)."
else
    for type in x-scheme-handler/http x-scheme-handler/https text/html; do
        if [ "$(xdg-mime query default "$type")" = "winopen.desktop" ]; then
            echo "==> $type already opens with winopen."
        else
            echo "==> Registering winopen for $type..."
            xdg-mime default winopen.desktop "$type"
        fi
    done
fi
