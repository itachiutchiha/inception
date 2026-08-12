#!/bin/bash
set -e
# always create this directory — needed for socket file
mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld
 
# Initialize MariaDB data directory if not already done
if [ ! -d "/var/lib/mysql/${MYSQL_DATABASE}" ]; then

    echo "/var/lib/mysql/${MYSQL_DATABASE}";
    echo "ENTER the FIRST TIME"

# Start mysqld temporarily to set up users/db
mysqld_safe --skip-networking &


# you can use instead of sleep 5 second and it best than sleep 5 second
until mysqladmin ping --silent; do sleep 1; done

mysql -u root << EOF
    CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
    CREATE USER IF NOT EXISTS \`${MYSQL_USER}\`@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
    GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO \`${MYSQL_USER}\`@'%';
    ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
EOF

mysqladmin -u root -p${MYSQL_ROOT_PASSWORD} shutdown
fi
  
# Run mysqld in the FOREGROUND as PID 1 (required by Inception rules)
# exec mysqld --user=mysql
exec "$@"
