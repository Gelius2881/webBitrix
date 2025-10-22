#!/bin/bash

echo "Создание полной структуры проекта..."

# Основные папки
mkdir -p 1.box/{db,apache/sites-available,apache/logs,apache/conf-available,nginx/conf.d,nginx/logs,mysql/conf.d,adminer,nodejs}
mkdir -p 1.box/php/php-{74,80,81,82,83}
mkdir -p 2.www

# Создание конфига Apache
cat > 1.box/apache/sites-available/000-default.conf << 'EOF'
<VirtualHost *:80>
    ServerName ${APACHE_DOMAIN}
    DocumentRoot /var/www/html

    <Directory "/var/www/html">
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
        
        # Битрикс правила
        RewriteEngine On
        RewriteCond %{REQUEST_FILENAME} !-f
        RewriteCond %{REQUEST_FILENAME} !-l
        RewriteCond %{REQUEST_FILENAME} !-d
        RewriteRule ^(.*)$ /bitrix/urlrewrite.php [L]
    </Directory>

    # Логи
    ErrorLog /var/log/apache2/error.log
    CustomLog /var/log/apache2/access.log combined

    # Настройки для загрузки файлов
    LimitRequestBody 1073741824
</VirtualHost>
EOF

# Дополнительные конфиги Apache
cat > 1.box/apache/conf-available/bitrix.conf << 'EOF'
# Настройки для Bitrix
<IfModule mod_php8.c>
    php_value memory_limit 512M
    php_value max_execution_time 300
    php_value upload_max_filesize 64M
    php_value post_max_size 64M
</IfModule>

<IfModule mod_rewrite.c>
    RewriteEngine On
</IfModule>
EOF

# Конфиг Nginx
cat > 1.box/nginx/conf.d/default.conf << 'EOF'
upstream apache_backend {
    server apache:80;
}

server {
    listen 80;
    server_name localhost;
    
    root /var/www/html;
    index index.php index.html;
    
    client_max_body_size 100M;
    
    # Статика
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
        expires 30d;
        add_header Cache-Control "public, immutable";
        try_files $uri =404;
    }
    
    # PHP файлы
    location ~ \.php$ {
        proxy_pass http://apache_backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    
    # Все остальное
    location / {
        proxy_pass http://apache_backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
EOF

# Конфиг MySQL
cat > 1.box/mysql/conf.d/custom.cnf << 'EOF'
[mysqld]
character-set-server = utf8
collation-server = utf8_unicode_ci
max_connections = 100
max_allowed_packet = 64M
innodb_buffer_pool_size = 256M
innodb_log_file_size = 64M

[mysql]
default-character-set = utf8

[client]
default-character-set = utf8
EOF

# PHP настройки для всех версий
for version in 74 80 81 82 83; do
    cat > 1.box/php/php-${version}/custom.ini << EOF
memory_limit = 512M
max_execution_time = 300
max_input_time = 300
post_max_size = 64M
upload_max_filesize = 64M
display_errors = On
display_startup_errors = On
error_reporting = E_ALL
session.gc_maxlifetime = 3600
session.cookie_lifetime = 0
opcache.enable=1
opcache.memory_consumption=256
opcache.max_accelerated_files=20000
EOF
done

# .env файл
cat > .env << 'EOF'
PROJECT_NAME=bitrix
PHP_VERSION=82
APACHE_DOMAIN=localhost
MYSQL_ROOT_PASSWORD=root_password
MYSQL_DATABASE=bitrix
MYSQL_USER=bitrix_user
MYSQL_PASSWORD=user_password
NGINX_PORT=8080
ADMINER_PORT=8081
EOF

# Тестовый файл
echo "<?php phpinfo(); ?>" > 2.www/index.php

echo "Полная структура создана!"
echo "Все файлы Apache добавлены"
echo ""
echo "Для запуска выполните:"
echo "docker-compose up -d"
