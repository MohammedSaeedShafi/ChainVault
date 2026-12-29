#!/bin/bash
 #check1

if [ -f /srv/backup/backup.sh ]; then
  echo "PASS: SCRIPT EXISTS"
else
  echo "FAIL: SCRIPT MISSING"
fi



#check2

if grep -q "PGPASSWORD" /srv/backup/backup.sh; then
  echo "PASS: PASSWORD IN SCRIPT"
else
  echo "FAIL: PASSWORD NOT IN SCRIPT"
fi




#check3

rm -f /srv/backup/clinic_dump.sql
bash /srv/backup/backup.sh
if [ -s /srv/backup/clinic_dump.sql ]; then
  echo "PASS: DUMP CREATED"
else
  echo "FAIL: DUMP FAILS"
fi
