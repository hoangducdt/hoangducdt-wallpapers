#!/usr/bin/env bash
# Convert every .mlw file (MyLiveWallpapers) under a directory into .mp4,
# then delete the original .mlw once the decrypted video has been verified.
#
# Usage: ./mlw2mp4.sh [directory]   (default: the folder this script lives in)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="${1:-$SCRIPT_DIR}"

if [[ ! -d "$TARGET_DIR" ]]; then
    echo "Directory not found: $TARGET_DIR" >&2
    exit 1
fi

# Use system Python if it has 'cryptography'; otherwise build a private venv.
PYTHON=python3
if ! "$PYTHON" -c "import cryptography" 2>/dev/null; then
    VENV="${XDG_CACHE_HOME:-$HOME/.cache}/mlw2mp4-venv"
    if [[ ! -x "$VENV/bin/python" ]] || ! "$VENV/bin/python" -c "import cryptography" 2>/dev/null; then
        echo "Installing 'cryptography' into $VENV ..."
        python3 -m venv "$VENV"
        "$VENV/bin/pip" install -q cryptography
    fi
    PYTHON="$VENV/bin/python"
fi

"$PYTHON" -I - "$TARGET_DIR" <<'PY'
import os
import sys
from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes

KEY = bytes.fromhex("d27e154628ae2ba6ab4b9775165ff737")


def convert(path):
    with open(path, "rb") as f:
        data = f.read()
    root_idx = data.find(b"Root\x00")
    if root_idx == -1:
        return "root marker not found"
    null_idx = data.find(b"\x00", root_idx + 5)
    if null_idx == -1:
        return "end of the filename not found"
    offset = null_idx + 13
    iv = data[offset:offset + 12]
    ct = data[offset + 16:-16]
    tag = data[-16:]

    dec = Cipher(algorithms.AES(KEY), modes.GCM(iv, tag)).decryptor()
    try:
        video = dec.update(ct) + dec.finalize()
    except Exception:
        return "authentication tag mismatch (file corrupt or unsupported)"

    out = os.path.splitext(path)[0] + ".mp4"
    tmp = out + ".part"
    with open(tmp, "wb") as f:
        f.write(video)
    os.replace(tmp, out)
    os.remove(path)
    return None


ok = failed = 0
for dirpath, dirnames, filenames in os.walk(sys.argv[1]):
    dirnames[:] = [d for d in dirnames if d != ".git"]
    for name in sorted(filenames):
        if not name.lower().endswith(".mlw"):
            continue
        path = os.path.join(dirpath, name)
        err = convert(path)
        if err:
            print(f"[fail] {name}: {err} (original kept)")
            failed += 1
        else:
            print(f"[ok]   {os.path.splitext(name)[0]}.mp4")
            ok += 1

print(f"\nConverted: {ok}  Failed: {failed}")
sys.exit(1 if failed else 0)
PY
