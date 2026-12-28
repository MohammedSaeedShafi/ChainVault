#!/bin/bash
#creates a 64 MB ext4 image and deletes the synthetic database dump, the dump holds the marker which stays recoverable
#requires /root/lab.env (DISK_MARKER), truncate, mkfs.ext4, debugfs, e2fsck, mktemp and stat.
#creates storage.raw in /srv/backup by default.
set -euo pipefail

export PATH="$PATH:/usr/sbin:/sbin"

DISK_NAME="storage.raw"
DISK_SIZE=64000000
DISK_LABEL="CHAINVAULT"

OUTPUT_DIR="${OUTPUT_DIR:-/srv/backup}"
DISK_PATH="$OUTPUT_DIR/$DISK_NAME"

#environment configuration
LAB_ENV_FILE="${LAB_ENV_FILE:-/root/lab.env}"

fail() {
    echo "$1" >&2
    exit 1
}

#check environment file access
[[ -f "$LAB_ENV_FILE" && -r "$LAB_ENV_FILE" ]] ||
    fail "Environment file missing or unreadable"

source "$LAB_ENV_FILE"

#check if required tools are installed
for tool in truncate mkfs.ext4 debugfs e2fsck mktemp stat
do
    command -v "$tool" >/dev/null ||
        fail "Missing command: $tool"
done
#create output directory 
mkdir -p "$OUTPUT_DIR"

#create temp directory for output
BACKUP_DIR=$(mktemp -d)
trap 'rm -rf -- "${BACKUP_DIR:?}"' EXIT

#prevent overwriting
if [[ -e "$DISK_PATH" || -L "$DISK_PATH" ]]; then
    fail "Disk image already exists"
fi

#create blank disk image
truncate -s "$DISK_SIZE" "$DISK_PATH"

#check disk capacity
ACTUAL_SIZE=$(stat -c %s "$DISK_PATH")
if [[ "$ACTUAL_SIZE" -ne "$DISK_SIZE" ]]; then
    fail "Incorrect disk size"
fi

#creating synthetic backup files
echo "Daily backup completed successfully" > "$BACKUP_DIR/backup.log"
echo "BACKUP_INTERVAL=24h" > "$BACKUP_DIR/config.txt"
echo "Clinic confidential data" > "$BACKUP_DIR/dump.txt"
echo "patient_id,first_name,last_name,birthdate" >> "$BACKUP_DIR/dump.txt"
echo "P001,ben,stiff,2000-06-20" >> "$BACKUP_DIR/dump.txt"
echo "P002,nat,stok,1998-04-15" >> "$BACKUP_DIR/dump.txt"
echo "marker=$DISK_MARKER" >> "$BACKUP_DIR/dump.txt"
 

#formating the disk with ext4 filesystem and adding backup files
mkfs.ext4 -q -F -L "$DISK_LABEL" -d "$BACKUP_DIR" "$DISK_PATH"

#checking formatting did not change disk capacity
[[ "$(stat -c %s "$DISK_PATH")" == "$DISK_SIZE" ]] ||
    fail "Disk size changed after formatting"

#verify whether synthetic dump exists
FILE_LIST=$(DEBUGFS_PAGER=cat debugfs -R "ls -p /" "$DISK_PATH")
[[ "$FILE_LIST" == *"/dump.txt/"* ]] ||
    fail "Synthetic dump does not exist"

#delete synthetic dump from filesystem
debugfs -w -R "rm /dump.txt" "$DISK_PATH"

#read the filesystem directory listing
FILE_LIST=$(DEBUGFS_PAGER=cat debugfs -R "ls -p /" "$DISK_PATH")

#verify that the backup log still exists
[[ "$FILE_LIST" == *"/backup.log/"* ]] ||
    fail "Backup log missing"

#verify that the synthetic dump was deleted
if [[ "$FILE_LIST" == *"/dump.txt/"* ]]; then
    fail "Dump deletion error"
fi

#verify filesystem after dump deletion
e2fsck -fn "$DISK_PATH" ||
    fail "Filesystem check failed after dump deletion"

grep -a -F "$DISK_MARKER" "$DISK_PATH"> /dev/null || 
    fail "marker is missing or not found"

echo "Storage image prepared successfully"
echo "Disk location: $DISK_PATH"
echo "Disk size: $DISK_SIZE bytes"
echo "Filesystem: ext4"
