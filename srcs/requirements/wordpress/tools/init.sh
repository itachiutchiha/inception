#!/bin/bash
set -e

mkdir -p /run/php
 
while ! mysqladmin ping -h"mariadb" -u"${MYSQL_USER}" -p"${MYSQL_PASSWORD}" --silent; do
    echo "Waiting for MariaDB..."
    sleep 2
done

# 1. Check if WordPress core files are missing
if [ ! -f wp-load.php ]; then
    echo "Downloading WordPress..."
    wp core download --allow-root
fi
 
# # 2. Check if configuration is missing
if [ ! -f wp-config.php ]; then
    echo "Creating WordPress configuration..."
    wp config create \
        --dbname="${MYSQL_DATABASE}" \
        --dbuser="${MYSQL_USER}" \
        --dbpass="${MYSQL_PASSWORD}" \
        --dbhost=mariadb \
        --allow-root
fi
 
if ! wp core is-installed --allow-root ; then
    echo "Installing WordPress core..."
    wp core install \
        --url="${DOMAIN_NAME}" \
        --title="${WP_TITLE}" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --allow-root


    echo "Creating secondary user..."
    wp user create \
        "${WP_USER}" "${WP_USER_EMAIL}" \
        --user_pass="${WP_USER_PASSWORD}" \
        --role=author \
        --allow-root
    
    wp theme install astra --activate --allow-root
fi
  

# Crucial fix for Inception: Ensure ownership and PHP runtime directories exist
echo "Setting permissions..."
chown -R www-data:www-data /var/www/html

echo "Starting PHP-FPM..."
exec php-fpm7.4 -F

