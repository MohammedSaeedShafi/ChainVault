#!/bin/bash
set -e
source /root/lab.env
ADDRESS=$(hostname -I | awk '{print $1}')
#checking address
if mongosh --quiet --host "$ADDRESS" --eval 'db.adminCommand({ listDatabases: 1 })' >/dev/null 2>&1; then 
echo "FAIL:without credentials :access allowed"
else 
echo "PASS:without credentials :access refused"
fi

#authentication enabled or not
if mongosh --quiet --host "$ADDRESS" -u backup_user -p "$SHARED_PASSWORD" --authenticationDatabase admin --eval 'db.adminCommand({ listDatabases: 1 })' >/dev/null 2>&1; then
echo "PASS:authentication succeed"
else
echo "FAIL:authentication failed"
fi
