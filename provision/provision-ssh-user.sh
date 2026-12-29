#!/bin/bash
set -e

# load data from /root/lab.env
source /root/lab.env

# create a normal user with a home folder and a shell
useradd -m -s /bin/bash backup_user

# set the shared password for the backup user
echo "backup_user:$SHARED_PASSWORD" | chpasswd
