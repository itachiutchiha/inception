# Developer Documentation

This document describes how to set up, build, and work with the Inception
project as a developer.

## 1. Environment Setup From Scratch

### Prerequisites

- A Linux environment (native or VM)
  on a Virtual Machine.
- **Docker** and **Docker Compose** installed.
- `make`.
- Root/sudo access (needed to edit `/etc/hosts` and to run Docker).

### Clone the repository

```bash
git clone <repo-url> inception
cd inception
```

### Configure the domain name

Add an entry to your machine's hosts file so `<login>.42.fr` resolves to your
own machine:

```bash
echo "127.0.0.1 <login>.42.fr" | sudo tee -a /etc/hosts
```

### Create the `.env` file

Create the environment file (there is an example in the root):

```bash
cp .env.example .env
```

Edit .env and replace all placeholder values with your actual credentials.

### Configuration files

The relevant configuration lives under `srcs/requirements/<service>/conf/`:

- `nginx/conf/` — NGINX server block, SSL certificate configuration.
- `mariadb/conf/` — MariaDB server configuration.
- `wordpress/conf/` — PHP-FPM pool configuration.

Each service also has its own `Dockerfile` under
`srcs/requirements/<service>/Dockerfile`, and an entrypoint/setup script under
`tools/` that runs on container start (creates the DB, installs WordPress via WP-CLI).

## 2. Build and Launch the project

The `Makefile` at the project root wraps Docker Compose commands.

docker Compose itself is defined in `srcs/docker-compose.yml`.

```makefile
# build and start the containers
make

# Stop and remove containers/networks
make down

# Stop and remove containers/networks/volumes
make clean

# Stop and Full clean including host data
make fclean

# Rebuild from scratch
make re
```

### if you want to use docker compose directly :

change folder to srcs folder where docker-compose.yml define

```bash
cd srcs
```

and then you can run docker compose commands :

```bash
# build and start the containers
docker compose -up --build -d

# Stop and remove containers/networks
docker compose -f down

# Stop and remove containers/networks/volumes
docker compose  down --volumes

# Stop and Full clean including host data
docker compose down --rmi all
```

NOTE: you can run this commands from anyplace in the project you just need to add `-f <location of docker-compose.yml>`

_Example_ : `docker compose -f srcs/docker-compose.yml -up --build -d`

## 3. Managing Containers and Volumes

### Container Management commands

```bash
# List running containers
docker ps

# List all containers (including stopped)
docker ps -a

# Inspect a container's configuration
docker inspect nginx

# Execute a shell inside a container
docker exec -it nginx /bin/bash
docker exec -it wordpress /bin/bash
docker exec -it mariadb /bin/bash

# Restart a single service
docker restart nginx

# View real-time logs for a service
docker logs -f nginx
```

### Inspecting the network

```bash
# List networks
docker network ls

# Inspect a incpetion network
docker network inspect srcs_inception
```

All three containers should be attached to the same custom bridge network,
allowing them to reach each other by service name .

## 4. Data Storage and Persistence

Persistent data is stored using **Docker named volumes**, bind-mounted to a
fixed location on the host, as required by the project subject:

```
/home/<login>/data/
├── wp/     # WordPress files (wp-content, uploads, themes, plugins)
└── db/       # MariaDB data directory (databases, tables)
```

These paths are declared in `srcs/docker-compose.yml` under the `volumes:`
section, and mounted into the containers at:

- `wordpress` volume → `/var/www/html` inside the `wordpress` container.
- `mariadb` volume → `/var/lib/mysql` inside the `mariadb` container.

### Why this matters

- Running `make down` **does not** delete these host directories — your data
  survives container restarts and rebuilds.
- Running `make fclean` (or `docker compose down -v`) **does** remove the
  volumes, permanently deleting the database and WordPress files. Only do this
  intentionally.
- Because the data lives on the host filesystem (not inside the container's
  writable layer), rebuilding an image never touches existing content — a
  fresh `wordpress` container will simply reconnect to the same
  `/home/<login>/data/wp` files and `mariadb` database.

### Inspecting volumes directly

```bash
# List Docker volumes
docker volume ls

# Inspect a specific volume
docker volume inspect <volume_name>

# Manually check contents on the host
ls -la /home/$HOME/data/wp
ls -la /home/$HOME/data/db
```
