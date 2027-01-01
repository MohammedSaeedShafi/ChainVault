#!/bin/bash
set -euo pipefail
#loading the file
set -a
source /root/lab.env
set +a
mongo_conf=/etc/mongod.conf
#creation of user and enabling authorization
mongosh --quiet --eval 'db.getSiblingDB("admin").createUser({
  user: "backup_user",pwd:process.env.SHARED_PASSWORD,
  roles:[{role: "readAnyDatabase",db:"admin"}]})'
echo "security:
    authorization: enabled" >> "$mongo_conf"
#checking authorization is enabled
if ! grep -q "authorization: enabled" "$mongo_conf";
then echo "mongodb authorization failed:protect_mongodb"
exit 1
fi
systemctl restart mongod
#waits for mongodb to answer
for i in $(seq 1 30); do
  mongosh --quiet --eval 'db.runCommand({ping:1})' >/dev/null 2>&1 && break
  sleep 1
done
#if any error occurs then exit
mongosh --quiet --eval 'db.runCommand({ping:1})' >/dev/null 2>&1||{ echo "Mongodb didn't started"; exit 1;}

#check the authorization is enabled for the mongodb after restart
if 
mongosh --quiet --eval 'db.adminCommand({ listDatabases: 1 })' >/dev/null 2>&1; then
	echo "authorization is not active"
exit 1 
fi