#!/bin/bash
set -euo pipefail

# GrowX 後台（gymmgr）MCP server，Streamable HTTP，user scope。
# Token 不寫進設定：header 留 ${GYMMGR_TOKEN}，Claude Code 連線時從環境變數展開。
# 值填在 ~/.config/secrets/envs（chezmoi 的 create_ 檔，只建一次、不覆蓋）。
if ! command -v claude &>/dev/null; then
    echo "==> Skipping gymmgr MCP registration: claude CLI not found."
elif claude mcp get gymmgr >/dev/null 2>&1; then
    echo "==> Claude Code MCP server 'gymmgr' already configured."
else
    echo "==> Registering gymmgr MCP server in Claude Code (user scope)..."
    # Single quotes on purpose: ${GYMMGR_TOKEN} must reach the config unexpanded.
    # shellcheck disable=SC2016
    claude mcp add-json --scope user gymmgr \
        '{"type":"http","url":"https://gym.local.bridgewell.com/mcp","headers":{"Authorization":"Bearer ${GYMMGR_TOKEN}"}}'
fi

if [ -f "$HOME/.config/secrets/envs" ] && ! grep -q '^export GYMMGR_TOKEN="..*"' "$HOME/.config/secrets/envs"; then
    echo "==> GYMMGR_TOKEN is empty: fill it in ~/.config/secrets/envs, then restart the shell and Claude Code."
fi
