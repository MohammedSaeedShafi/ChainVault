#!/bin/bash
set -e
# load the passwords and flags from /root/lab.env
source /root/lab.env

# Create a  backup user for dumping the database with the shared password
sudo -u postgres psql -c "CREATE ROLE backup_user WITH LOGIN PASSWORD '$SHARED_PASSWORD';"

# Let the user reads the data,but not change it
sudo -u postgres psql -c "GRANT pg_read_all_data TO backup_user;"

# The path of backup script  created
BACKUP_SCRIPT=/srv/backup/backup.sh

echo '#!/bin/bash' > "$BACKUP_SCRIPT"
echo "export PGPASSWORD=$SHARED_PASSWORD" >> "$BACKUP_SCRIPT"
echo 'pg_dump -h localhost -U backup_user clinic >/srv/backup/clinic_dump.sql'>> "$BACKUP_SCRIPT"
chmod 755 "$BACKUP_SCRIPT"
