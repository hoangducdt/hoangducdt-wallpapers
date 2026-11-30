#!/usr/bin/env bash
# Copy every .mlw file found under the Downloads folder (including subfolders)
# into "Live Wallpapers". Existing files are never overwritten, and a .mlw whose
# .mp4 is already in "Live Wallpapers" is skipped.
#
# Usage: ./copy-mlw.sh [source-dir]   (default: your Downloads folder)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST_DIR="$SCRIPT_DIR/Live Wallpapers"
SRC_DIR="${1:-$(xdg-user-dir DOWNLOAD 2>/dev/null || echo "$HOME/Downloads")}"

if [[ ! -d "$SRC_DIR" ]]; then
    echo "Source folder not found: $SRC_DIR" >&2
    exit 1
fi
mkdir -p "$DEST_DIR"

copied=0 skipped=0
while IFS= read -r -d '' src; do
    name="${src##*/}"
    base="${name%.*}"
    if [[ -e "$DEST_DIR/$name" ]]; then
        echo "[skip] $name (already in Live Wallpapers)"
        skipped=$((skipped + 1))
    elif [[ -e "$DEST_DIR/$base.mp4" ]]; then
        echo "[skip] $name ($base.mp4 already exists)"
        skipped=$((skipped + 1))
    else
        cp -n -- "$src" "$DEST_DIR/$name"
        echo "[copy] $name"
        copied=$((copied + 1))
    fi
done < <(find "$SRC_DIR" -type f -iname '*.mlw' -print0 | LC_ALL=C sort -z)

echo
echo "Copied: $copied  Skipped: $skipped  ->  $DEST_DIR"
