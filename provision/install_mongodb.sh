#!/bin/bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
#updates the current package lists
apt-get update
apt-get install -y --no-install-recommends curl gnupg2 gpgv ca-certificates lsb-release
cd /tmp
#install percona helper package
curl -fsSLO https://repo.percona.com/apt/percona-release_latest.generic_all.deb
dpkg -i percona-release_latest.generic_all.deb
percona-release enable psmdb-80 release
apt-get update
#installs mongodb
apt-get -o Acquire::Retries=5 install -y percona-server-mongodb-server=8.0.40-17.trixie percona-server-mongodb-mongos=8.0.40-17.trixie percona-server-mongodb=8.0.40-17.trixie
#edited the configuration file to allow connections from any address
sed -i "s/^  bindIp: 127.0.0.1/  bindIp: 0.0.0.0/" /etc/mongod.conf
grep -q "  bindIp: 0.0.0.0" /etc/mongod.conf || { echo "  bindIp: 0.0.0.0 bindIP failed";
exit 1;}
#starts mongodb after every reboot and restarts
systemctl enable mongod
systemctl restart mongod