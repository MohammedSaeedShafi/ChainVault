#!/bin/bash
set -e
mkdir -p  /mnt/test
mount -t nfs localhost:/srv/backup /mnt/test
# check that the backup file can be read
if grep -q "hello from the backup folder" /mnt/test/test.txt; then
  echo "PASS"
else
  echo "FAIL"
  umount /mnt/test
  exit 1
fi
umount /mnt/test
