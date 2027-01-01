#!/bin/bash
set -e
source /root/lab.env

#This script connects from the server's own address and with a shared password
ADDRESS=$(hostname -I | awk '{print $1}')
ANSWER=$(redis-cli -h "$ADDRESS" -a "$SHARED_PASSWORD" PING) || true

if [ "$ANSWER" = "PONG" ]; then
  echo "PASS"
else
  echo "FAIL"
fi
