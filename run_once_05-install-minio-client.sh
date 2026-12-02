#!/bin/bash
set -euo pipefail

# MinIO Client (mc) — reads/writes the company MinIO (bws3), e.g. bidder/ivt TQL lists.
# Kept out of run_once_01 so adding it does not re-run the sudo/apt steps there.
# Installed to ~/.local/bin (on PATH via dot_zshrc) and guarded by that exact path,
# because `command -v mc` would also match Midnight Commander if it ever gets installed.
#
# Source: GitHub release assets, pinned and sha256-verified. dl.min.io/client/mc/ returns
# 410 Gone since MinIO moved its own downloads to the AIStor channel.
MC_VERSION="RELEASE.2025-08-13T08-35-41Z"
MC_BIN="$HOME/.local/bin/mc"
if [ ! -x "$MC_BIN" ]; then
    echo "==> Installing MinIO Client (mc) ${MC_VERSION}..."
    case "$(uname -m)" in
        x86_64) MC_ARCH=amd64 ;;
        aarch64 | arm64) MC_ARCH=arm64 ;;
        *) echo "Unsupported architecture for mc: $(uname -m)" >&2; exit 1 ;;
    esac
    MC_ASSET="mc.linux-${MC_ARCH}.${MC_VERSION}"
    MC_URL="https://github.com/minio/mc/releases/download/${MC_VERSION}/${MC_ASSET}"
    MC_TMP="$(mktemp -d)"
    trap 'rm -rf "$MC_TMP"' EXIT
    curl -fsSL "$MC_URL" -o "$MC_TMP/mc"
    curl -fsSL "${MC_URL}.sha256sum" -o "$MC_TMP/mc.sha256sum"
    EXPECTED="$(cut -d' ' -f1 "$MC_TMP/mc.sha256sum")"
    ACTUAL="$(sha256sum "$MC_TMP/mc" | cut -d' ' -f1)"
    if [ "$EXPECTED" != "$ACTUAL" ]; then
        echo "mc checksum mismatch: expected $EXPECTED, got $ACTUAL" >&2
        exit 1
    fi
    mkdir -p "$HOME/.local/bin"
    install -m 0755 "$MC_TMP/mc" "$MC_BIN"
fi

echo "==> Done! Configure credentials with: mc alias set <alias> <url> (prompts for keys)"
