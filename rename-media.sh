#!/usr/bin/env bash
# Rename every image/video in each folder to a sequential 6-digit name
# (000000, 000001, ... 999999). Numbering restarts in every folder, the
# extension is kept (lower-cased), and files are ordered by their current name.
#
# Usage: ./rename-media.sh [-n] [directory]
#   -n          dry run: only print what would be renamed
#   directory   default: the folder this script lives in
# Hidden folders (.git, ...) and hidden files are skipped.

set -euo pipefail

DRY_RUN=0
if [[ "${1:-}" == "-n" ]]; then
    DRY_RUN=1
    shift
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="${1:-$SCRIPT_DIR}"

if [[ ! -d "$TARGET_DIR" ]]; then
    echo "Directory not found: $TARGET_DIR" >&2
    exit 1
fi

MEDIA_EXT='jpg|jpeg|png|webp|gif|svg|bmp|tif|tiff|avif|heic|jxl|mp4|mkv|webm|mov|avi|m4v'

total=0

rename_dir() {
    local dir="$1"
    local -a files=()
    local f

    while IFS= read -r -d '' f; do
        files+=("$f")
    done < <(find "$dir" -maxdepth 1 -type f ! -name '.*' -regextype posix-extended \
                -iregex ".*\.($MEDIA_EXT)" -print0 | LC_ALL=C sort -z)

    (( ${#files[@]} == 0 )) && return 0
    if (( ${#files[@]} > 1000000 )); then
        echo "Too many files in $dir (${#files[@]} > 1000000)" >&2
        exit 1
    fi

    # Work out the new names; keep only the files whose name actually changes.
    local -a src=() dst=()
    local i=0 name ext new
    for f in "${files[@]}"; do
        name="${f##*/}"
        ext="${name##*.}"
        new="$(printf '%06d' "$i").${ext,,}"
        if [[ "$name" != "$new" ]]; then
            src+=("$f")
            dst+=("$dir/$new")
        fi
        i=$((i + 1))
    done

    (( ${#src[@]} == 0 )) && { echo "[ok]   $dir: already numbered (${#files[@]} files)"; return 0; }

    if (( DRY_RUN )); then
        for i in "${!src[@]}"; do
            echo "${src[$i]#"$dir/"}  ->  ${dst[$i]#"$dir/"}"
        done
        echo "[dry]  $dir: ${#src[@]} of ${#files[@]} files would be renamed"
        total=$((total + ${#src[@]}))
        return 0
    fi

    # Two passes through unique temporary names so no file is ever overwritten,
    # even when an old name equals another file's new name.
    local tag=".rename-tmp-$$"
    for i in "${!src[@]}"; do
        mv -n -- "${src[$i]}" "$dir/$tag-$i"
    done
    for i in "${!src[@]}"; do
        if [[ -e "${dst[$i]}" ]]; then
            echo "Refusing to overwrite ${dst[$i]} (left as $dir/$tag-$i)" >&2
            exit 1
        fi
        mv -n -- "$dir/$tag-$i" "${dst[$i]}"
    done

    echo "[ok]   $dir: renamed ${#src[@]} of ${#files[@]} files"
    total=$((total + ${#src[@]}))
}

while IFS= read -r -d '' d; do
    rename_dir "$d"
done < <(find "$TARGET_DIR" -type d -name '.*' ! -path "$TARGET_DIR" -prune -o -type d -print0 | LC_ALL=C sort -z)

if (( DRY_RUN )); then
    echo "Dry run: $total files would be renamed."
else
    echo "Done: $total files renamed."
fi
