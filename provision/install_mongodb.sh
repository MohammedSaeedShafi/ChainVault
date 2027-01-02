#!/bin/bash
set -euo pipefail
source /root/lab.env
export DEBIAN_FRONTEND=noninteractive
#updates the current package lists
apt-get update
apt-get install -y --no-install-recommends curl gnupg2 gpgv ca-certificates lsb-release
cd /tmp
#install percona helper package
curl -fsSLO https://repo.percona.com/apt/percona-release_latest.generic_all.deb
dpkg -i percona-release_latest.generic_all.deb
percona-release enable psmdb-80 release
apt-get update
#installs mongodb
apt-get -o Acquire::Retries=5 install -y percona-server-mongodb-server=8.0.40-17.trixie percona-server-mongodb-mongos=8.0.40-17.trixie percona-server-mongodb=8.0.40-17.trixie
#edited the configuration file to allow connections from any address
sed -i "s/^  bindIp: 127.0.0.1/  bindIp: 0.0.0.0/" /etc/mongod.conf
grep -q "  bindIp: 0.0.0.0" /etc/mongod.conf || { echo "  bindIp: 0.0.0.0 bindIP failed";
exit 1;}
#mem_tuning
mongo_conf=/etc/mongod.conf
sed -i '/^  dbPath:/a\  wiredTiger:\n    engineConfig:\n      cacheSizeGB: 0.5' "$mongo_conf"
if ! grep -q "cacheSizeGB: 0.5" "$mongo_conf";
then echo "mongodb cacheSizeGB not specified:mem_tuning"
exit 1 
fi

#starts mongodb after every reboot and restarts
systemctl enable mongod
systemctl restart mongod
#waits for mongodb to answer
for i in $(seq 1 30); do
  mongosh --quiet --eval 'db.runCommand({ping:1})' >/dev/null 2>&1 && break
  sleep 1
done
#if any error occurs then exit
mongosh --quiet --eval 'db.runCommand({ping:1})' >/dev/null 2>&1||{ echo "Mongodb didn't started"; exit 1;}
#flag insertion
mongosh --quiet --eval "db.getSiblingDB('chainvault').secrets.updateOne({name:'flag'},{\$set:{value:'${FLAG_MONGO}'}},{upsert:true})"