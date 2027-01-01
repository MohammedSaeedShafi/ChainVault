#!/bin/bash
set -e
source /root/lab.env

#Set a password for the redis from SHARED_PASSWORD
redis_conf=/etc/redis/redis.conf
echo "requirepass $SHARED_PASSWORD" >> "$redis_conf"

#removes the access to the clinic database and adds protection to the database, deletes the no-password rule and add the password rule
sudo sed -i '/clinic_user/d' /etc/postgresql/17/main/pg_hba.conf 
echo "host clinic backup_user 0.0.0.0/0 scram-sha-256" | sudo tee -a /etc/postgresql/17/main/pg_hba.conf

#Postgresql restart
sudo systemctl restart postgresql

#Redis server restart
sudo systemctl restart redis-server
