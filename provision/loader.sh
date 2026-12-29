#!/bin/bash
set -euo pipefail
cd /tmp
#csv file creation
python3 gen_data.py
#postgres loader
sudo -u postgres psql -d clinic -f load_postgres.sql
#redis loader
python3 load_redis.py | redis-cli
#mongodb loader
bash /tmp/load_mongodb.sh