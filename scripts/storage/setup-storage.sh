#!/bin/bash

set -euo pipefail
export PATH="$PATH:/usr/sbin:/sbin"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
DISK="$PROJECT_DIR/build/storage/storage.raw"

fail() {
    echo "[ERROR] $1" >&2
    exit 1
}

command -v blkid >/dev/null || fail "Missing blkid"

if [[ -e "$DISK" || -L "$DISK" ]]; then
    echo "Existing disk image found."
    [[ -f "$DISK" && ! -L "$DISK" && -r "$DISK" ]] ||
        fail "A readable file expected at $DISK"
    case "$(stat -c %s -- "$DISK")" in
        64000000|67108864) ;;
        *) fail "File size is incorrect." ;;
    esac
    TYPE=$(blkid -p -s TYPE -o value "$DISK") ||
        fail "incorrect file system."
    [[ "$TYPE" == ext4 ]] || fail "Expected ext4, found $TYPE"
    e2fsck -fn "$DISK" || fail "Read-only filesystem check failed."
else
    for script in create-disk.sh prepare-disk.sh; do
        [[ -s "$SCRIPT_DIR/$script" ]] || fail "Missing or empty script: $script"
        bash -n "$SCRIPT_DIR/$script"
    done
    bash "$SCRIPT_DIR/create-disk.sh"
    bash "$SCRIPT_DIR/prepare-disk.sh"
fi

LABEL=$(blkid -p -s LABEL -o value "$DISK") || fail "Cannot read filesystem label."
[[ "$LABEL" == CHAINVAULT ]] || fail "Expected CHAINVAULT, found $LABEL"
echo "ChainVault ext4 image ready: $DISK"
