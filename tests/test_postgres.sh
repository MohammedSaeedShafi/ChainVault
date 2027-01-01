#!/bin/bash
set -e
source /root/lab.env
#The test script connects as backup_user with a shared password

ADDRESS=$(hostname -I | awk '{print $1}')
ANSWER=$(PGPASSWORD="$SHARED_PASSWORD" psql -h "$ADDRESS" -U backup_user -d clinic -w -tAc "SELECT 1") || true

if [ "$ANSWER" = "1" ]; then
  echo "PASS"
else
  echo "FAIL"
fi
