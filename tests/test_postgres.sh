#!/bin/bash
set -e
#PostgreSQL should be accessed by clinic_user without a password into the clinic database

ADDRESS=$(hostname -I | awk '{print $1}')
ANSWER=$(psql -h "$ADDRESS" -U clinic_user -d clinic -w -tAc "SELECT 1") || true

if [ "$ANSWER" = "1" ]; then
  echo "PASS"
else
  echo "FAIL"
fi
