#!/bin/bash

set -euo pipefail

export PATH="$PATH:/usr/sbin:/sbin"

DISK_PATH="${DISK_PATH:-/srv/backup/storage.raw}"
LAB_ENV_FILE="${LAB_ENV_FILE:-/root/lab.env}"

source "$LAB_ENV_FILE"

#check whether the disk image exists
if [[ ! -f "$DISK_PATH" ]]; then
    echo "FAIL"
    exit 1
fi
#read the filesystem directory
FILE_LIST=$(DEBUGFS_PAGER=cat debugfs -R "ls -p /" "$DISK_PATH")

#check whether the synthetic dump was deleted
if [[ "$FILE_LIST" == *"/dump.txt/"* ]]; then
    echo "FAIL"
    exit 1
fi

#check whether the filesystem listing is valid
if [[ "$FILE_LIST" != *"/backup.log/"* ]]; then
    echo "FAIL"
    exit 1
fi

if ! grep -a -F -- "$DISK_MARKER" "$DISK_PATH" >/dev/null; then
    echo "FAIL"
    exit 1
fi

if ! grep -a -F -- "$SHARED_PASSWORD" "$DISK_PATH" >/dev/null; then
    echo "FAIL"
    exit 1
fi

#all filesystem checks passed
echo "PASS"
exit 0