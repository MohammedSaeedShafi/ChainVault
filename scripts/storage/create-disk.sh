#!/bin/bash

set -euo pipefail

#SSD details
DISK_NAME="storage.raw"
DISK_SIZE=64000000
DISK_FORMAT="raw"

#Directories for reproducing in different devices

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
OUTPUT_DIR="$PROJECT_DIR/build/storage"
DISK_PATH="$OUTPUT_DIR/$DISK_NAME"

#Dependency check of qemu-img
if ! command -v qemu-img > /dev/null 2>&1; then
    echo "[ERROR] qemu-img not installed" >&2
    exit 1
fi 

#Output directory creation
mkdir -p "$OUTPUT_DIR"

#Temporary img creation
TEMP_DISK=$(mktemp "$OUTPUT_DIR/.storage.XXXXXX")
trap 'rm -f -- "$TEMP_DISK"' EXIT
echo "Creating virtual disk."
qemu-img create -f "$DISK_FORMAT" "$TEMP_DISK" "$DISK_SIZE"

#Verify disk size
ACTUAL_SIZE=$(stat -c %s "$TEMP_DISK")
if [ "$ACTUAL_SIZE" -ne "$DISK_SIZE" ]; then
    echo "DISK size verification failed" >&2
    exit 1
fi 

#change the verified temp disk name to the intended disk name
ln -T "$TEMP_DISK" "$DISK_PATH"

echo "Virtual disk created"

   

