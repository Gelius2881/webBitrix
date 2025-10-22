ARG PHP_VERSION=8.2
FROM php:${PHP_VERSION}-apache

# Установка системных пакетов
RUN apt-get update && apt-get install -y \
    libpng-dev \
    libjpeg-dev \
    libfreetype6-dev \
    libzip-dev \
    libxml2-dev \
    libldap2-dev \
    default-mysql-client \
    libonig-dev \
    libcurl4-openssl-dev \
    && rm -rf /var/lib/apt/lists/*

# Настройка расширений PHP
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) \
        gd \
        mysqli \
        pdo_mysql \
        opcache \
        zip \
        xml \
        ldap \
        bcmath \
        sockets \
        mbstring \
        curl \
        exif

# Включение модулей Apache
RUN a2enmod rewrite headers

# Создание виртуального хоста
RUN echo '<VirtualHost *:80>\n\
    ServerName ${APACHE_DOMAIN}\n\
    DocumentRoot /var/www/html\n\
    <Directory "/var/www/html">\n\
        Options Indexes FollowSymLinks\n\
        AllowOverride All\n\
        Require all granted\n\
    </Directory>\n\
    ErrorLog /var/log/apache2/error.log\n\
    CustomLog /var/log/apache2/access.log combined\n\
</VirtualHost>' > /etc/apache2/sites-available/000-default.conf

WORKDIR /var/www/html
