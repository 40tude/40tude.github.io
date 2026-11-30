#!/usr/bin/env bash
# Local Jekyll build/serve for 40tude.fr, run inside WSL (Ubuntu).
# Usage, from PowerShell at the repository root:
#   wsl -d Ubuntu-26.04 -- bash tools/local/jekyll-local.sh <command>
# Commands:
#   install  bundle install (gems in ~/.gems, outside OneDrive)
#   sync     copy the working copy into ~/40tude_src (changed files only)
#   build    sync + production build into ~/40tude_site (like GitHub Actions)
#   serve    sync + jekyll serve on http://localhost:4848 with live reload,
#            the working copy is re-synced every 2 s
#   clean    delete ~/40tude_src and ~/40tude_site
# See _notes/exploitation.md, section "Build local (WSL)".
#
# Why a copy: reading the repo through /mnt/c (OneDrive) is slow (build
# ~140 s, mostly I/O wait) and file changes made from Windows do not raise
# inotify events in WSL. Jekyll runs on a copy in the Linux filesystem
# instead, and rsync only copies what changed.

set -euo pipefail

# Windows repo = folder holding this script, two levels up
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SRC="$HOME/40tude_src"
SITE="$HOME/40tude_site"
PORT=4848          # 4000 is reserved by Windows (WinError 10013)
LR_PORT=35729      # live reload websocket

export BUNDLE_PATH="$HOME/.gems"
export BUNDLE_APP_CONFIG="$HOME/.bundle"

CONFIG="_config.yml,tools/local/_config.local.yml"

sync_src() {
    # Excluded paths are also protected from --delete (Jekyll cache in $SRC)
    rsync -a --delete \
        --exclude='.git/' \
        --exclude='_site/' \
        --exclude='.jekyll-cache/' \
        --exclude='.jekyll-metadata' \
        --exclude='.sass-cache/' \
        --exclude='raw_assets/' \
        --exclude='temp/' \
        --exclude='scrap_book/' \
        --exclude='/_notes/' \
        --exclude='/.vscode/' \
        --exclude='/.claude/' \
        --exclude='/.crossnote/' \
        --exclude='node_modules/' \
        --exclude='.venv/' \
        --exclude='target/' \
        --exclude='Debug/' \
        "$REPO/" "$SRC/"
}

cmd="${1:-}"
case "$cmd" in
    install)
        cd "$REPO"
        bundle install --jobs 8
        ;;
    sync)
        time sync_src
        ;;
    build)
        echo "Sync $REPO -> $SRC"
        time sync_src
        cd "$SRC"
        JEKYLL_ENV=production bundle exec jekyll build \
            --config "$CONFIG" --destination "$SITE"
        echo "Site built in $SITE"
        ;;
    serve)
        echo "Sync $REPO -> $SRC"
        sync_src
        # Background loop: push Windows edits into the copy every 2 s
        ( while sleep 2; do sync_src || true; done ) &
        SYNC_PID=$!
        trap 'kill $SYNC_PID 2>/dev/null || true' EXIT INT TERM
        cd "$SRC"
        bundle exec jekyll serve \
            --config "$CONFIG" --destination "$SITE" \
            --port "$PORT" --livereload --livereload-port "$LR_PORT"
        ;;
    clean)
        rm -rf "$SRC" "$SITE"
        echo "Removed $SRC and $SITE"
        ;;
    *)
        echo "Usage: bash tools/local/jekyll-local.sh {install|sync|build|serve|clean}" >&2
        exit 1
        ;;
esac
