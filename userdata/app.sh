#!/bin/bash
set -e
export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y software-properties-common curl unzip git

# ---------------------------------------------------------------------------
# PHP 8.3 from Ondrej's PPA (the standard source for PHP on Ubuntu)
# ---------------------------------------------------------------------------
add-apt-repository ppa:ondrej/php -y
apt-get update -y

apt-get install -y \
  php8.3-fpm \
  php8.3-mysql \
  php8.3-xml \
  php8.3-mbstring \
  php8.3-bcmath \
  php8.3-zip \
  php8.3-gd \
  php8.3-curl \
  php8.3-memcached \
  php8.3-opcache \
  php8.3-intl \
  php8.3-redis \
  php8.3-sodium \
  php8.3-tokenizer \
  php8.3-cli

# ---------------------------------------------------------------------------
# Composer 2 (required by Laravel 12)
# ---------------------------------------------------------------------------
curl -sS https://getcomposer.org/installer | php8.3 -- --install-dir=/usr/local/bin --filename=composer
chmod +x /usr/local/bin/composer

# ---------------------------------------------------------------------------
# Configure PHP-FPM 8.3 pool — listen on TCP for Nginx proxy
# ---------------------------------------------------------------------------
PHP_FPM_POOL="/etc/php/8.3/fpm/pool.d/www.conf"

sed -i 's|^listen = .*|listen = 0.0.0.0:9000|'               "$PHP_FPM_POOL"
sed -i 's|^;listen.allowed_clients|;listen.allowed_clients|'  "$PHP_FPM_POOL"
sed -i 's|^user = www-data|user = www-data|'                  "$PHP_FPM_POOL"
sed -i 's|^group = www-data|group = www-data|'                "$PHP_FPM_POOL"
sed -i 's|^pm = .*|pm = ondemand|'                            "$PHP_FPM_POOL"
sed -i 's|^pm.max_children = .*|pm.max_children = 20|'        "$PHP_FPM_POOL"

# Remove localhost-only restriction so Nginx can connect from another host
sed -i '/^listen.allowed_clients/d' "$PHP_FPM_POOL"

# ---------------------------------------------------------------------------
# PHP runtime tuning for Laravel 12
# ---------------------------------------------------------------------------
cat > /etc/php/8.3/fpm/conf.d/99-laravel.ini <<'PHPINI'
memory_limit            = 256M
upload_max_filesize     = 64M
post_max_size           = 64M
max_execution_time      = 300
max_input_time          = 300
date.timezone           = UTC
expose_php              = Off

opcache.enable                  = 1
opcache.memory_consumption      = 256
opcache.interned_strings_buffer = 16
opcache.max_accelerated_files   = 20000
opcache.revalidate_freq         = 0
opcache.validate_timestamps     = 0
opcache.save_comments           = 1

realpath_cache_size = 4096K
realpath_cache_ttl  = 600
PHPINI

# ---------------------------------------------------------------------------
# Web root — Ansible deploys the Laravel app here
# ---------------------------------------------------------------------------
mkdir -p /var/www/html/storage/logs
mkdir -p /var/www/html/bootstrap/cache
chown -R www-data:www-data /var/www/html
chmod -R 755 /var/www/html
chmod -R 775 /var/www/html/storage /var/www/html/bootstrap/cache

systemctl enable php8.3-fpm
systemctl start  php8.3-fpm
