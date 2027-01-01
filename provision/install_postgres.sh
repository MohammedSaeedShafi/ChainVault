#!/bin/bash
#Update the system
sudo apt update

#Install postgresql.
sudo DEBIAN_FRONTEND=noninteractive apt install -y postgresql

#Enable postgresql start at boot
sudo systemctl enable postgresql

#Default PostgreSQL listen on local host, so we change it
sudo sed -i "s/^#listen_addresses = 'localhost'/listen_addresses = '*'/" /etc/postgresql/17/main/postgresql.conf

#Allows the clinic_user to connect to the database clinic as the user from any address without a password. This is only for the lab
if ! sudo grep -q "clinic_user" /etc/postgresql/17/main/pg_hba.conf; then echo "host clinic clinic_user 0.0.0.0/0 trust" | sudo tee -a /etc/postgresql/17/main/pg_hba.conf; fi

#Create new user
sudo -u postgres psql <<'EOF'
DO
$do$
BEGIN
IF NOT EXISTS (SELECT FROM pg_roles where rolname = 'clinic_user') THEN
CREATE USER clinic_user WITH LOGIN;
END IF;
END
$do$;
EOF

#Create the Database
if ! sudo -u postgres psql -tAc "SELECT 1 FROM pg_database where datname = 'clinic'" | grep -q 1; then
sudo -u postgres psql -c "CREATE DATABASE clinic OWNER clinic_user";
fi

#mem_tuning
conf=/etc/postgresql/17/main/conf.d/memory.conf
echo "shared_buffers = 128MB" >"$conf"
echo "max_connections =50" >>"$conf"

if ! grep -q "max_connections =50" "$conf";
then echo "pgsql max_connections not specified:mem_tuning"
exit 1 
fi
#Restart postgresql
sudo systemctl restart postgresql
