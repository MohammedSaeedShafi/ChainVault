#!/bin/bash
set -e
#Redis should be accessible from outside the network, not just from inside.

ADDRESS=$(hostname -I | awk '{print $1}')
ANSWER=$(redis-cli -h "$ADDRESS" PING) || true

if [ "$ANSWER" = "PONG" ]; then
  echo "PASS"
else
  echo "FAIL"
fi
