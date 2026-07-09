#!/bin/bash
set -e
# always create this directory — needed for socket file
mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld
# Initialize MariaDB data directory if not already done
if [ ! -d "/var/lib/mysql/${MYSQL_DATABASE}" ]; then

    echo "/var/lib/mysql/${MYSQL_DATABASE}";
    echo "ENTER the FIRST TIME"

    # mysql_install_db --user=mysql --datadir=/var/lib/mysql

# Start mysqld temporarily to set up users/db
mysqld_safe --skip-networking &

# sleep 5

# you can use instead of sleep 5 second and it best than sleep 5 second
until mysqladmin ping --silent; do sleep 1; done


# mysql -u root << EOSQL
#     CREATE DATABASE IF NOT EXISTS ${MYSQL_DATABASE};
#     CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
#     GRANT ALL PRIVILEGES ON ${MYSQL_DATABASE}.* TO '${MYSQL_USER}'@'%';
#     ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
# EOSQL
    # FLUSH PRIVILEGES;

mysql -u root << EOSQL
    CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
    CREATE USER IF NOT EXISTS \`${MYSQL_USER}\`@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
    GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO \`${MYSQL_USER}\`@'%';
    ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
EOSQL

mysqladmin -u root -p${MYSQL_ROOT_PASSWORD} shutdown
fi

# Run mysqld in the FOREGROUND as PID 1 (required by Inception rules)
# exec mysqld --user=mysql

echo "$@"
exec "$@"




#     echo "2"
#     mysqld_safe --skip-networking &
#     MYSQL_PID=$!
    
#     sleep 10

#     echo "3"
#     mysql -e "CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;"
#     echo "3.0"

#     mysql -e "CREATE USER IF NOT EXISTS \`${MYSQL_USER}\`@'%' IDENTIFIED BY '${MYSQL_USER_PASSWORD}';"
#     echo "3.10"

#     mysql -e "GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO \`${MYSQL_USER}\`@'%';"
#     echo "3.1"

#     mysql -e "ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';"
#     echo "3.2"

#     mysql -u root -p"${MYSQL_ROOT_PASSWORD}" -e "FLUSH PRIVILEGES;"
#     echo "4"
#     mysqladmin -u root -p"${MYSQL_ROOT_PASSWORD}" shutdown
#     echo "4.5"
#     wait $MYSQL_PID


# exec mysqld_safe