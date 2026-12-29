#!/bin/bash
set -e
source /root/lab.env
#Checks for the table if already exists or not, then create the table and insert the flag and give access to clinic_user
sudo -u postgres psql -d clinic -c "CREATE TABLE IF NOT EXISTS secrets(name text, flag text);
INSERT INTO secrets VALUES('flag', '$FLAG_POSTGRES');
GRANT SELECT ON secrets TO clinic_user;"
