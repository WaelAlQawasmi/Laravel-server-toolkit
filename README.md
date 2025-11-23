# Laravel Server Toolkit

This repository contains two maintenance scripts for a Laravel server:

- `health.sh` — runs system checks (CPU, memory, disk, php-fpm, mysql) and sends an email alert when issues are found.
- `deployment.sh` — pulls the latest code, installs dependencies, runs migrations, and caches config/routes.

This README explains how to set them up, run the health check automatically every 10 minutes using cron, and safely trigger deployment.

## Prerequisites

- A Linux server (Ubuntu/Debian examples below).
- `git`, `php`, `composer`, and `mail` utility (e.g. `mailutils`) installed.
- `systemd` services for `php-fpm` (e.g. `php8.2-fpm`) and `mysql` (or `mariadb`) configured as expected by `health.sh`.

Install common packages (Debian/Ubuntu):

```bash
sudo apt update
sudo apt install -y git php-cli php-xml php-mbstring composer mailutils
```

Adjust package names for your distribution and PHP version.

## Make scripts executable

From the repository root run:

```bash
chmod +x ./health.sh ./deployment.sh
```

If you move the scripts into a different directory, update any paths used by them.

## Health check: run every 10 minutes with cron

To run `health.sh` every 10 minutes and keep a log, add a cron entry for the user that should run the checks (usually `root`):

1. Edit the crontab:

```bash
sudo crontab -e
```

2. Add this line (replace the path if the repo is elsewhere):

```cron
*/10 * * * * /bin/bash /mnt/c/Users/WAEL/Laravel-server-toolkit/health.sh >> /var/log/health-check.log 2>&1
```

This will run the script every 10 minutes. The script uses the `mail` command to send alerts; ensure your server can send mail (SMTP or local MTA configured).

View recent output with:

```bash
tail -n 200 /var/log/health-check.log
```

## Deployment: trigger manually or via webhook

The `deployment.sh` script is intended to be run when you want to deploy the latest `main` branch to the server. There are three common ways to trigger it:

1) Manual (SSH) — recommended for security

```bash
ssh user@your-server
sudo /bin/bash /mnt/c/Users/WAEL/Laravel-server-toolkit/deployment.sh
```

2) Simple remote trigger (HTTP webhook)

If you want to allow remote triggers (e.g., from GitHub/GitLab), create a small, authenticated webhook receiver on the server that validates a secret token and executes the deployment script. Example implementation outline:

- A small HTTPS endpoint (PHP, Node, or simple CGI) that:
  - verifies an `Authorization` header or HMAC signature
  - runs `sudo -u deployuser /bin/bash /mnt/c/Users/WAEL/Laravel-server-toolkit/deployment.sh >> /var/log/deploy.log 2>&1 &`

Important security notes:
- Never expose an unauthenticated endpoint that runs shell scripts.
- Restrict access via firewall (allow only specific IPs), require TLS, and require a strong secret.
- Prefer using deployment keys, CI/CD runners, or a dedicated service that performs the deployment over SSH.

3) Run via systemd socket/ service

You can make a more robust trigger with a small systemd service which can be started remotely (e.g., via SSH) or by a webhook that places a file in a watched directory. This lets you control permissions tightly.

Example curl command to call a properly secured webhook (illustrative only):

```bash
curl -X POST -H "Authorization: Bearer YOUR_SECRET_TOKEN" https://your-server.example.com/deploy
```

## Suggested sudoers entry (use with caution)

If the webhook runs as the `www-data` user and needs to execute the deployment as `deployuser`, add a minimal sudoers rule to allow only this script without a password. Edit with `sudo visudo` and add:

```text
www-data ALL=(deployuser) NOPASSWD: /bin/bash /mnt/c/Users/WAEL/Laravel-server-toolkit/deployment.sh
```

Only use this if you understand the risk. Make the script and its containing directory writable only by trusted accounts.

## Quick checks and notes

- Test health script manually:

```bash
/bin/bash /mnt/c/Users/WAEL/Laravel-server-toolkit/health.sh
```

- Test deployment script manually (from a safe account):

```bash
/bin/bash /mnt/c/Users/WAEL/Laravel-server-toolkit/deployment.sh
```

- Review `deployment.sh` for accuracy. I noticed a possible typo in the script near the end where it runs `php artisan view:` which likely should be `php artisan view:cache`. Edit the script before using it in production if needed.

## Logging

- Health check cron example stores logs at `/var/log/health-check.log`.
- Deployment example appends to `/var/log/deploy.log` in the script itself. Ensure log rotation is configured for these files (e.g., add to `/etc/logrotate.d/`).

## Final remarks

Use the cron approach for periodic local health checks. For deployments, prefer manual SSH or a secure CI/CD webhook; avoid exposing an unauthenticated endpoint that runs shell scripts. If you want, I can:

- Add a minimal secure webhook receiver (PHP) that validates a token and invokes `deployment.sh`.
- Fix the suspected typo in `deployment.sh` and add a small test script.

Tell me which of those you'd like and I'll implement it.
