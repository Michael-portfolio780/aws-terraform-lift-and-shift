#!/bin/bash
set -e
export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y nginx

# ---------------------------------------------------------------------------
# Virtual host — Laravel 12 with PHP-FPM on the app server (TCP proxy)
# ${app_private_ip} is substituted by Terraform's templatefile()
# ---------------------------------------------------------------------------
cat > /etc/nginx/sites-available/laravel.conf <<NGINX
upstream php_fpm {
    server ${app_private_ip}:9000;
    keepalive 16;
}

server {
    listen 80 default_server;
    server_name _;

    root /var/www/html/public;
    index index.php;

    charset utf-8;
    client_max_body_size 64M;

    add_header X-Frame-Options           "SAMEORIGIN"    always;
    add_header X-Content-Type-Options    "nosniff"       always;
    add_header X-XSS-Protection          "1; mode=block" always;
    add_header Referrer-Policy           "strict-origin-when-cross-origin" always;

    location / {
        try_files \$uri \$uri/ /index.php?\$query_string;
    }

    location ~ \.php\$ {
        fastcgi_pass            php_fpm;
        fastcgi_index           index.php;
        fastcgi_param           SCRIPT_FILENAME /var/www/html/public\$fastcgi_script_name;
        fastcgi_param           DOCUMENT_ROOT   /var/www/html/public;
        include                 fastcgi_params;
        fastcgi_read_timeout    300;
        fastcgi_connect_timeout 60;
        fastcgi_send_timeout    300;
        fastcgi_buffer_size     128k;
        fastcgi_buffers         8 128k;
    }

    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot|map|webp)\$ {
        expires     365d;
        add_header  Cache-Control "public, immutable";
        log_not_found off;
        access_log  off;
    }

    location /health {
        access_log off;
        return 200 "OK\n";
        add_header Content-Type text/plain;
    }

    location ~ /\. {
        deny all;
    }

    error_log  /var/log/nginx/laravel_error.log;
    access_log /var/log/nginx/laravel_access.log;
}
NGINX

ln -sf /etc/nginx/sites-available/laravel.conf /etc/nginx/sites-enabled/laravel.conf
rm -f /etc/nginx/sites-enabled/default

nginx -t

systemctl enable nginx
systemctl start  nginx
