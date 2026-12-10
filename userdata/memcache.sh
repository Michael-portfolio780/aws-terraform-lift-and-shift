#!/bin/bash
set -e
export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y memcached

# Listen on all interfaces inside the private subnet
# (Security group restricts access to the app server only)
sed -i 's|^-l .*|-l 0.0.0.0|'      /etc/memcached.conf
sed -i 's|^-m .*|-m 256|'          /etc/memcached.conf
sed -i 's|^-c .*|-c 1024|'         /etc/memcached.conf

systemctl enable memcached
systemctl start  memcached
