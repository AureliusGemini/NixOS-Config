#!/usr/bin/env bash
set -euo pipefail

CONFIG_DIR="${HOME}/nixos-config"
cd "$CONFIG_DIR"

# Detect host label: nixos-wsl -> wsl, nixos -> desktop (fallback to hostname)
RAW_HOST="$(hostname)"
case "$RAW_HOST" in
    nixos-wsl) HOST="wsl" ;;
    nixos)     HOST="desktop" ;;
    *)
        if grep -q "WSL" /proc/version 2>/dev/null; then
            HOST="wsl"
        else
            HOST="$RAW_HOST"
        fi
        ;;
esac

TIMESTAMP="$(date '+%Y%m%d-%H%M%S')"
OUT_FILE="${1:-${HOST}-${TIMESTAMP}.xml}"

echo "📦 Packing ${CONFIG_DIR} -> ${OUT_FILE}..."

if command -v repomix >/dev/null 2>&1; then
    repomix --output "$OUT_FILE" --ignore "*.lock,result,result-*,repomix*,*.xml" .
else
    echo "ℹ️ repomix not found in PATH, running via nix run..."
    nix run nixpkgs#repomix -- --output "$OUT_FILE" --ignore "*.lock,result,result-*,repomix*,*.xml" .
fi

echo "✅ Done: ${CONFIG_DIR}/${OUT_FILE}"
