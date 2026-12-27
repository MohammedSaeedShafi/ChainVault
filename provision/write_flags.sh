#!/bin/bash
set -e
# write the flag values from lab.env into /tmp/flags.txt
source /root/lab.env
echo "$FLAG_REDIS" > /tmp/flags.txt
echo "$FLAG_POSTGRES" >> /tmp/flags.txt
echo "$FLAG_MONGO" >> /tmp/flags.txt
echo "$DISK_MARKER" >> /tmp/flags.txt
