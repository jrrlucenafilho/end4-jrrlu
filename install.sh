#!/usr/bin/env bash
set -euo pipefail

CONFIG_NAME="end4-jrrlu"
REPO_URL="${END4_JRRLU_REPO:-https://github.com/jrrlucenafilho/end4-jrrlu.git}"
QS_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/quickshell"
TARGET="$QS_DIR/$CONFIG_NAME"

mkdir -p "$QS_DIR"

if [ -d "$TARGET/.git" ]; then
    echo "$TARGET already exists, updating it..."
    git -C "$TARGET" pull --ff-only
elif [ -e "$TARGET" ]; then
    echo "Error: $TARGET already exists but is not a git repository." >&2
    exit 1
else
    git clone "$REPO_URL" "$TARGET"
fi

killall qs 2>/dev/null || true
qs -c "$CONFIG_NAME" >/dev/null 2>&1 &
disown
