# User Documentation

This document explains how to use the Inception project as an end user or
administrator

## 1. What Services Are Provided ?

The stack is made up of three containers working together:

- **NGINX** — the entry point for all web traffic. It serves the site over
  HTTPS using port 443, and forwards requests to WordPress using FastCGI.
- **WordPress** — the website and content management system (CMS) itself. This
  is what visitors see, and it also provides the admin panel.
- **MariaDB** — the database that stores all WordPress content (posts, pages,
  users, settings). It is not directly accessible from outside the stack.

## 2. Starting and Stopping the Project

All commands below are run from the root of the repository, where the
`Makefile` is located.

### Start the project

```bash
make
```

This builds the images (if needed) and starts all three containers in the
background. The first run may take a minute or two while images are built.

### Stop the project

```bash
make down
```

This stops and removes the containers, but **saves your data**, All data will be saved in the next run.

### Full cleanup (removes data)

```bash
make fclean
```

This removes containers, images, networks, **and** the persistent volumes
(database and WordPress files). Only use this if you want to start completely
fresh.

### Restart the project

```bash
make re
```

This stops everything, rebuilds the images, and starts the stack again.

## 3. Accessing the Website and Admin Panel

Once the project is running:

- **Website:** `https://oaitlhaj.42.fr`

  > The site is served over HTTPS only. Your browser may show a warning because
  > the certificate is self-signed This is expected. Click "Advanced" → "Proceed to site" to continue.

- **Admin panel:** `https://oaitlhaj.42.fr/wp-admin`

Log in to the admin panel using the WordPress administrator account created
during setup (see section 4 for where those credentials live).

From the dashboard you can:

- Create and edit posts/pages
- Manage users and permissions
- Install themes and plugins
- Upload media
- Configure site settings

## 4. Locating and Managing Credentials

All sensitive values (passwords, DB names, admin username, etc.) are stored in
a `.env` file at the project root — **this file is never committed to Git**.

Typical values you'll find there:

| Variable                              | What it's for                        |
| ------------------------------------- | ------------------------------------ |
| `DOMAIN_NAME`                         | The URL used to reach the site       |
| `MYSQL_DATABASE`                      | Name of the WordPress database       |
| `MYSQL_USER` / `MYSQL_PASSWORD`       | Regular DB user used by WordPress    |
| `MYSQL_ROOT_PASSWORD`                 | MariaDB root password                |
| `WP_ADMIN_USER` / `WP_ADMIN_PASSWORD` | WordPress administrator account      |
| `WP_USER` / `WP_USER_PASSWORD`        | A regular (non-admin) WordPress user |

To view or change these values, open the `.env` file with any text editor. If
you lose track of your admin password, it can be reset from this file before
rebuilding the stack (`make re`), or manually via WP-CLI inside the WordPress
container (see DEV_DOC.md for container access commands).

**Never share your `.env` file** — treat it the same way you'd treat a
password.

## 5. Checking That Services Are Running Correctly

### Check container status

```bash
docker ps
```

You should see three containers listed and all with a status of `Up`:

```
nginx
wordpress
mariadb
```

### Confirm the site is reachable

Open `https://oaitlhaj.42.fr` in a browser. If the WordPress homepage loads,
the whole chain (NGINX → WordPress → MariaDB) is working correctly.

### Check individual service health (check logs)

```bash
docker logs nginx
docker logs wordpress
docker logs mariadb
```

### If something isn't working

1. Confirm all three containers are `Up` (`docker ps`).
2. Check the logs of the failing container (`docker logs <container_name>`).
3. Try a restart: `make re`.
