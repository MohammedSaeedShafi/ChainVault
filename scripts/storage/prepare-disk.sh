#!/bin/bash

set -euo pipefail

#to export utility tools for automation
export PATH="$PATH:/usr/sbin:/sbin"

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
DISK_PATH="$PROJECT_DIR/build/storage/storage.raw"

#error handling function(reusable)
fail() {
    echo "$1" >&2
    exit 1
}

#check for utility tools
for tool in stat cmp mkfs.ext4 blkid e2fsck
do 
    command -v "$tool" >/dev/null ||
    fail "Missing command : $tool"
done

#check disk image created
if [ ! -f "$DISK_PATH" ]; then
    fail "Disk image not found"
fi 

#verify disk size
#the first disk was created using QEMU 64M. new disk uses decimal 64 MB. Both sizes are accepted for backward compatibility.
SIZE=$(stat -c %s -- "$DISK_PATH")
if [ "$SIZE" -ne 64000000 ] && [ "$SIZE" -ne 67108864 ]; then
    fail "Incorrect disk size"
fi 

cmp -s -n "$SIZE" -- "$DISK_PATH" /dev/zero ||
    fail "Image contains data/could not read. Unable to format"
#formatting disk image
mkfs.ext4 -q -F -L CHAINVAULT "$DISK_PATH"

#verify created filesystem
TYPE=$(blkid -p -s TYPE -o value "$DISK_PATH") ||
    fail "cannot identify filesystem"
[[ "$TYPE" == ext4 ]] ||
    fail "expected filetype not found"

#verify disk capacity after formatting
[[ "$(stat -c %s -- "$DISK_PATH")" == "$SIZE" ]] ||
    fail "size changed"

#verify filesystem consistency
e2fsck -fn "$DISK_PATH" ||
    fail "filesystem consistency check failed"

echo "verified ext4 filesystem in $DISK_PATH"
