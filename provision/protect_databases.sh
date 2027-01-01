#!/bin/bash
set -e
source /root/lab.env

#Set a password for the redis from SHARED_PASSWORD
redis_conf=/etc/redis/redis.conf
echo "requirepass $SHARED_PASSWORD" >> "$redis_conf"

#System restart
sudo systemctl restart redis-server
