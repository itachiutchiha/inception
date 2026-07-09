#!/bin/bash
set -e

# Wait for MariaDB to be fully ready
# while ! mysqladmin ping -h"mariadb" --silent; do
#     echo "Waiting for MariaDB..."
#     sleep 2
# done

while ! mysqladmin ping -h"mariadb" -u"${MYSQL_USER}" -p"${MYSQL_PASSWORD}" --silent; do
    echo "Waiting for MariaDB..."
    sleep 2
done

# mkdir -p /var/www/html/
# cd /var/www/html/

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

# 3. Check installation state safely (temporarily disable set -e for this check)
set +e
wp core is-installed --allow-root
IS_INSTALLED=$?
set -e

if [ $IS_INSTALLED -ne 0 ]; then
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
# mkdir -p /run/php/



echo "Starting PHP-FPM..."
exec php-fpm7.4 -F

