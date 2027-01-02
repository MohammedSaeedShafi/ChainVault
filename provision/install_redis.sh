#!/bin/bash

#Update the system
sudo apt update

#Install Redis
sudo DEBIAN_FRONTEND=noninteractive apt install redis-server -y

#Version check
redis-server --version
redis-cli --version

#Enable and start the redis server
sudo systemctl enable redis-server
sudo systemctl start redis-server

#Modify the redis.conf file
sudo sed -i 's/^bind 127.0.0.1 -::1/#bind 127.0.0.1 -::1/' /etc/redis/redis.conf
sudo sed -i 's/^protected-mode yes/protected-mode no/' /etc/redis/redis.conf

#mem_tuning 
redis_conf=/etc/redis/redis.conf
echo "maxmemory 128MB" >> "$redis_conf"

if ! grep -q "maxmemory 128MB" "$redis_conf";
then echo "redis max memory is not specified:mem_tuning"
exit 1 
fi
#Restart Redis
sudo systemctl restart redis-server
