#!/bin/bash
set -e

# Install the NFS server
apt install -y nfs-kernel-server

# create the backup folder
mkdir -p /srv/backup

echo "hello from the backup folder" > /srv/backup/test.txt

# share the folder with everyone
if ! grep -q "/srv/backup" /etc/exports; then 
echo  "/srv/backup *(ro,sync,no_subtree_check)" >>  /etc/exports 
fi
exportfs -ra


