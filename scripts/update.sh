#!/usr/bin/env bash
set -euo pipefail

CONFIG_DIR="${HOME}/nixos-config"
cd "$CONFIG_DIR"

MODE="switch"         # switch | test | boot | build
FLAKE_TARGET="auto"   # nixos-wsl | nixos | auto
UPGRADE=false
PULL=false
PUSH=true

POSITIONAL=()
while [[ $# -gt 0 ]]; do
    case "$1" in
        -p|--pull)
            PULL=true
            shift
            ;;
        -u|--upgrade)
            UPGRADE=true
            shift
            ;;
        --no-push)
            PUSH=false
            shift
            ;;
        -h|--help)
            cat <<EOF
Usage: update.sh [OPTIONS] [MODE] [HOST] [UPGRADE]

Options:
  -p, --pull       Stash local changes, pull --rebase from GitHub, and pop before building
  -u, --upgrade    Run 'nix flake update' before building
      --no-push    Commit locally without pushing to GitHub
  -h, --help       Show this help message

Positional Arguments:
  MODE             switch (default) | test | boot | build
  HOST             auto (default) | nixos-wsl | nixos
  UPGRADE          true | false (legacy positional alternative to --upgrade)
EOF
            exit 0
            ;;
        *)
            POSITIONAL+=("$1")
            shift
            ;;
    esac
done

# Restore positional arguments for backward compatibility
MODE="${POSITIONAL[0]:-$MODE}"
FLAKE_TARGET="${POSITIONAL[1]:-$FLAKE_TARGET}"
if [[ "${POSITIONAL[2]:-false}" == "true" ]]; then
    UPGRADE=true
fi

NIX_OPTS=(--option download-attempts 10 --option connect-timeout 20)

# Auto-detect target host if not specified
if [ -z "$FLAKE_TARGET" ] || [ "$FLAKE_TARGET" = "auto" ]; then
    if grep -q "WSL" /proc/version 2>/dev/null; then
        FLAKE_TARGET="nixos-wsl"
    else
        FLAKE_TARGET="nixos"
    fi
fi

# OPTIONAL PULL FROM GITHUB (only when -p / --pull is passed)
if [ "$PULL" = true ]; then
    echo "🔄 Syncing Git working tree..."
    STASHED=false
    if ! git diff-index --quiet HEAD -- 2>/dev/null; then
        echo "📦 Stashing local unstaged changes to pull clean remote..."
        git stash push -m "update.sh auto-stash $(date '+%Y-%m-%d %H:%M:%S')"
        STASHED=true
    fi

    echo "🔄 Pulling remote updates..."
    git pull --rebase || echo "⚠️ Git pull failed or no remote configured, continuing..."

    if [ "$STASHED" = true ]; then
        echo "📦 Restoring local changes from stash..."
        git stash pop || echo "⚠️ Conflict while popping stash. Please review manually."
    fi
fi

if [ "$UPGRADE" = true ]; then
    echo "⬆️ Updating flake inputs..."
    nix flake update "${NIX_OPTS[@]}"
fi

# Notify Git about untracked files so Nix Flakes can read them,
# without committing before the build succeeds.
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git add -N . || true
fi

echo "🚀 Rebuilding configuration ($FLAKE_TARGET) with mode: $MODE..."
if command -v nh >/dev/null 2>&1; then
    NH_ARGS=(os "$MODE" "$CONFIG_DIR" --hostname "$FLAKE_TARGET")
    if [ -t 0 ] && [ -t 1 ]; then
        NH_ARGS+=(--ask)
    fi
    nh "${NH_ARGS[@]}" -- "${NIX_OPTS[@]}"
else
    echo "ℹ️ nh not found, falling back to nixos-rebuild..."
    sudo nixos-rebuild "$MODE" --flake ".#${FLAKE_TARGET}" "${NIX_OPTS[@]}"
fi

# INTERACTIVE GIT COMMIT & PUSH (only runs if the rebuild succeeded)
if ! git diff-index --quiet HEAD -- 2>/dev/null || [ -n "$(git status --porcelain)" ]; then
    echo "📝 Configuration applied successfully. Uncommitted changes detected."
    git status -s

    if [ -t 0 ]; then
        read -rp "Enter commit message (Press Enter for auto-timestamp): " USER_COMMIT_MSG
    else
        USER_COMMIT_MSG=""
    fi

    TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")
    COMMIT_MSG="${USER_COMMIT_MSG:-system auto-update: ${TIMESTAMP} ($FLAKE_TARGET)}"

    echo "➕ Saving approved configuration to Git history..."
    git add -A
    git commit -m "$COMMIT_MSG"
else
    echo "ℹ️ Working tree clean, nothing new to commit."
fi

if [ "$PUSH" = true ]; then
    # Push if there are unpushed commits or we just committed
    if [ -n "$(git log @{u}..HEAD 2>/dev/null)" ]; then
        echo "☁️ Pushing commits to GitHub..."
        git push || echo "⚠️ Git push failed (offline or remote ahead). Run 'git push' manually later."
    else
        echo "ℹ️ Remote is already up to date."
    fi
fi

echo "🎉 ✅ Update and deployment complete!"