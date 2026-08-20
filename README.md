*This project has been created as part of the 42 curriculum by oaitlhaj*

#inception

## Description

Inception is a system administration project focused on building a small, secure, and fully containerized web infrastructure using Docker and Docker Compose.

The main goal of the project is to learn how to create and manage Docker containers, configure services, establish communication between them, and ensure persistent data storage.

### The infrastructure consists of three main services: 

* __Nginx:__ web server and HTTPS entry point.
* __Wordpress:__ content management system.
* __MariaDB:__ database used by WordPress.

Each service runs in its own container and communicates with the others through a dedicated Docker network. Persistent data is stored using Docker volumes, while NGINX is configured to provide secure HTTPS access using TLS.

**Main Design Choices**
 
* Service separation: each container has one job — Nginx terminates TLS, WordPress runs the site via PHP-FPM, MariaDB stores the data.
* Minimal exposure: Nginx is the only container that publishes a port; WordPress and MariaDB stay reachable only from inside the Docker network.
* Hands-off configuration: a startup script in the WordPress container drives WP-CLI to install and configure the site, so no setup happens through a browser.
* Data durability: WordPress files and the database live in named volumes, so they're untouched by rebuilding or removing containers.

**Virtual Machines vs Containers**
 
* Virtual Machines: each instance ships a full guest OS and kernel, giving strong isolation at the cost of slow boot times and heavy resource use.
* Containers: processes are isolated while sharing the host kernel, making them fast to start and cheap to run.

**Secrets vs Environment Variables**
 
* Environment Variables: passed into the container as plain text, readable by anyone with access to `docker inspect` or the container's process list.
* Secrets: delivered as files mounted at runtime, kept out of the environment and image layers entirely.

**Docker Network vs Host Network**
 
* Docker Network: an isolated virtual network where containers resolve each other by name; nothing is reachable from outside unless a port is explicitly published.
* Host Network: the container uses the host's network directly, so there's no isolation and no need for port mapping.

**Docker Volumes vs Bind Mounts**
 
* Docker Volumes: storage that Docker creates and manages itself, decoupled from any specific host path and easy to move between containers.
* Bind Mounts: a direct link between a host folder and a container path, so the container sees exactly what's on the host.


## Instructions

### Prerequisites

Make sure the following tools are installed on your system:
* Docker
* Docker Compose

### Installation
Clone the repository

Create the required .env file and configure the environment variables and credentials.

Then, build and start the infrastructure using:
```
make
```
Or directly with Docker Compose:
```
docker compose -f srcs/docker-compose.yml up --build -d
```

### Execution
Once the containers are running, check their status with:
```
docker ps
```
You should see 3 container (nginx, wordpress, mariadb) running

The website can then be accessed through:
```
https://oaitlhaj.42.fr or https://localhost
```
To stop the infrastructure (Stopping and removing containers/networks) :
```
make down
```
To stop the infrastructure (Removing containers, networks, and  Docker volumes)
```
make clean
```
To stop the infrastructure (Removing containers, networks, Docker volumes, images, and Removing physical data folders from the host system) :
```
make fclean
```
To restart the infrastructure from scratch (make fclean + make)
```
make re
```

## Resources

This section contains the main documentation and references used to understand and implement the project.

### Documentation & References

* [Docker Documentation](https://docs.docker.com/) Official documentation for Docker, containers, images, volumes, networks, and Dockerfiles.

* [Docker Compose Documentation](https://docs.docker.com/compose/) Documentation for defining and managing multi-container applications.

* [Nginx Documentation](https://nginx.org/en/docs/) Reference for configuring NGINX, virtual hosts, reverse proxying, and HTTPS.

* [MariaDB Documentation](https://mariadb.com/docs/) Documentation for MariaDB configuration, databases, users, and authentication.

* [WordPress Documentation](https://wordpress.org/documentation/) Documentation for WordPress installation, configuration, and administration.

### AI Usage

AI tools were used as a learning and assistance resource throughout the project. They were mainly used to:

* Understand Docker concepts such as containers, images, networks, and volumes.
* Explain how Docker Compose services communicate with each other.
* Understand and troubleshoot NGINX, MariaDB, and WordPress configurations.
* Investigate errors encountered during development and deployment.
* Clarify TLS/SSL, certificates, and HTTPS configuration.
* Review shell scripts and Dockerfiles and identify potential configuration problems.
* Improve the structure and wording of the project documentation, including this README.

The AI was used to understand concepts, troubleshoot problems, and review solutions, while the final configuration and implementation were tested and adapted manually as part of the project.