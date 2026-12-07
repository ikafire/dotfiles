#!/bin/bash
set -euo pipefail

# nvm + Node.js (required for claude)
export NVM_DIR="$HOME/.nvm"
if [ ! -d "$NVM_DIR" ]; then
    echo "==> Installing nvm..."
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/HEAD/install.sh | bash
fi
# Load nvm so subsequent commands can use it
# shellcheck source=/dev/null
[ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh"
if ! command -v node &>/dev/null; then
    echo "==> Installing Node.js LTS..."
    nvm install --lts
fi

# Claude Code
if ! command -v claude &>/dev/null; then
    echo "==> Installing Claude Code..."
    npm install -g @anthropic-ai/claude-code
fi

# OpenSpec
if ! command -v openspec &>/dev/null; then
    echo "==> Installing OpenSpec..."
    npm install -g @fission-ai/openspec@latest
fi

# herdr (AI coding agent multiplexer)
if ! command -v herdr &>/dev/null && [ ! -x "$HOME/.local/bin/herdr" ]; then
    echo "==> Installing herdr..."
    curl -fsSL https://herdr.dev/install.sh | sh
fi

# herdr Claude Code integration — install.sh only drops the binary, so the
# SessionStart hook in ~/.claude/settings.json needs this to exist.
# Resolve the path directly: ~/.local/bin may not be on PATH during first apply.
HERDR_BIN="$(command -v herdr || echo "$HOME/.local/bin/herdr")"
if [ -x "$HERDR_BIN" ]; then
    if "$HERDR_BIN" integration status 2>/dev/null | grep -q "^claude: current"; then
        echo "==> herdr Claude Code integration already current."
    else
        echo "==> Installing herdr Claude Code integration..."
        "$HERDR_BIN" integration install claude
    fi
else
    echo "==> Skipping herdr integration: herdr not found."
fi

echo "==> Agent setup done!"
