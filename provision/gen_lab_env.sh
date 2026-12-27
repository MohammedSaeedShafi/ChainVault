#!/bin/bash
set -e

# create random passwords and flags and saves them in lab.env
LAB_ENV_FILE=/root/lab.env
SHARED_PASS=$(openssl rand -hex 10)
echo "SHARED_PASSWORD=$SHARED_PASS"> "$LAB_ENV_FILE"
echo "FLAG_REDIS=$(openssl rand -hex 10)" >> "$LAB_ENV_FILE"
echo "FLAG_POSTGRES=$(openssl rand -hex 10)" >> "$LAB_ENV_FILE"
echo "FLAG_MONGO=$(openssl rand -hex 10)" >> "$LAB_ENV_FILE"
echo "DISK_MARKER=$(openssl rand -hex 10)" >> "$LAB_ENV_FILE"
chmod 600 "$LAB_ENV_FILE"
