#!/bin/bash
set -e
export DEBIAN_FRONTEND=noninteractive

# Template variables injected by Terraform templatefile():
#   ${db_root_password}  ${db_name}  ${db_user}  ${db_password}

apt-get update -y
apt-get install -y mysql-server

# Ubuntu 24.04 ships MySQL 8.0; it starts automatically after install
systemctl enable mysql
systemctl start  mysql

# Secure installation and create app database + user
mysql -u root <<SQL
ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY '${db_root_password}';
DELETE FROM mysql.user WHERE User='';
DELETE FROM mysql.user WHERE User='root' AND Host NOT IN ('localhost','127.0.0.1','::1');
DROP DATABASE IF EXISTS test;
DELETE FROM mysql.db WHERE Db='test' OR Db='test\\_%';
FLUSH PRIVILEGES;

CREATE DATABASE IF NOT EXISTS \`${db_name}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '${db_user}'@'%' IDENTIFIED BY '${db_password}';
GRANT ALL PRIVILEGES ON \`${db_name}\`.* TO '${db_user}'@'%';
FLUSH PRIVILEGES;
SQL

# Allow connections from the private subnet
sed -i 's|^bind-address.*|bind-address = 0.0.0.0|' /etc/mysql/mysql.conf.d/mysqld.cnf

# Performance and charset tuning
cat >> /etc/mysql/mysql.conf.d/mysqld.cnf <<'MYCNF'
max_connections         = 200
innodb_buffer_pool_size = 256M
slow_query_log          = 1
slow_query_log_file     = /var/log/mysql/slow.log
long_query_time         = 2
character-set-server    = utf8mb4
collation-server        = utf8mb4_unicode_ci
MYCNF

systemctl restart mysql
