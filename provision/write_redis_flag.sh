#!/bin/bash
set -e
source /root/lab.env
redis-cli SET doctor_room "$FLAG_REDIS"
