#!/bin/bash
set -euo pipefail
cd /tmp
#csv file creation
python3 gen_data.py
#postgres loader
sudo -u postgres psql -d clinic --set ON_ERROR_STOP=1 -f load_postgres.sql
#redis loader
python3 load_redis.py | redis-cli
number=$(redis-cli dbsize)
if [ "$number" -eq 0 ] ; then echo "redis_loading_failed"
exit 1
fi

#mongodb loader
bash /tmp/load_mongodb.sh
