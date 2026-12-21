# Install Watchfall with Docker Compose

Watchfall runs as three containers: the database (`watchfall-db`, PostgreSQL 16), the web app (`watchfall-app`) and the scanner (`watchfall-scanner`, testssl.sh), plus a small setup container (`watchfall-setup`) that runs once at each start. The images are downloaded from GitHub's container registry (`ghcr.io/dezeptor/watchfall`); nothing is built on your server. It runs on Intel/AMD and 64-bit ARM servers (e.g. a Raspberry Pi 4/5 with a 64-bit OS).

**Security by design:** no container gets access to the Docker socket; app and scanner run as non-root users with read-only filesystems and no Linux capabilities; the database is not published to your network; the scanner only gets a shared token, never your passwords. Passwords and keys are created on your server at the first start and are never shown.

## Requirements

- Docker with Compose v2 (`docker compose version`), or a stack UI that uses it (Portainer, Synology Container Manager, Unraid's Compose plugin, ...).
- If your user is not in the `docker` group, put `sudo` in front of every `docker` command below.

## First install

1. **Make a folder** and put `docker-compose.yml` from this repository in it. Nothing else is needed: no `.env` file, no passwords to make up.
2. **Optional: adjust the settings** at the top of `docker-compose.yml` (the block marked "Your settings"): for example your address for password-reset e-mails (`PUBLIC_BASE_URL`) or the reverse proxy setting (`TRUST_PROXY`). The defaults work for a first try. To use another port than 3000, see the comment at the app's `ports:` line.
3. **Start:** `docker compose up -d`. A small setup container, `watchfall-setup`, runs first: it prepares the data volumes, creates the database password and the scanner token, and stops. It then shows as **Exited (0), which is normal**. Dashboards such as Portainer or Dockhand may therefore show the Watchfall stack as *partial* or "3 of 4 running": that is expected, as long as `watchfall-app`, `watchfall-db` and `watchfall-scanner` are running. The setup container stops on purpose, so the extra rights it needs to prepare the volumes are not kept running. The stopped `watchfall-setup` container is **safe to delete** (`docker rm watchfall-setup`, or *Remove* in Portainer): it holds no data, and it is created again at the next `docker compose up -d`. Never delete the `watchfall_*` volumes: they hold your data and keys.
4. Open `http://<server>:3000` and **create the first admin account** right away (until then, anyone who reaches the page can create it). You accept the [Watchfall Licence Terms](../LICENSE.md) here with a tick box; the acceptance is stored in your installation only. When an update brings new terms (and once after updating from a version before this step existed), admins are asked to accept them before they can continue; one acceptance covers the installation. Until then, API calls made with an admin account are refused too; regular users and scheduled scans keep working.

When Watchfall is reachable by others, run it **behind HTTPS**; see [HTTPS / reverse proxy](#https--reverse-proxy) below.

**Stack UIs (Portainer, Synology, Unraid, ...):** create a new stack, paste the content of `docker-compose.yml` and deploy it. Settings can be changed in the pasted text, or in the UI's environment-variable fields with the names from the table below.

### Where the passwords and keys are kept

Watchfall creates them itself, at the first start, and never shows them:

- the database password and the scanner token (by `watchfall-setup`, in the volumes `watchfall_db_secret`, `watchfall_scanner_secret` and `watchfall_app_secret`);
- the sign-in key (so you stay signed in after a restart) and the 2FA key (by the app, in `watchfall_app_data`).

They are included when you copy the volumes (see [Backup](#backup)). They are **not** in the backup file from Settings → Backup, and they do not need to be: a new server makes its own, and a restore moves the 2FA of all users over to the new server's key.

> **Never delete the `watchfall_*` volumes** (and do not use `docker compose down -v`): they hold your data, your reports and the generated passwords. Without the secret volumes Watchfall can no longer open its own database. To move to a new server, use Settings → Backup instead (see [Moving to a new server](#moving-to-a-new-server)).

### What is in `docker-compose.yml`

- **`watchfall-db`** (PostgreSQL): reachable only by the app, over an internal network; it is not published to your network. For admin access: `docker exec -it watchfall-db psql -U watchfall watchfall`.
- **`watchfall-scanner`** (testssl.sh): read-only, no Linux capabilities, no privilege escalation, at most 512 processes, 2 CPUs and 2 GB of memory (scans use a 1 GB temporary folder within that). Its only volume is its token, read-only. It can reach the internet (to scan) and the app, but not the database. It gets 30 seconds to stop running scans cleanly.
- **`watchfall-setup`**: runs once at every `docker compose up`, then stops (see [First install](#first-install)). It hands old data volumes to the app's non-root user (uid 1000) when needed and creates the database password and scanner token if missing. It has no network and only the rights it needs for that.
- **`watchfall-app`** (the web UI): runs as a non-root user with a read-only filesystem and no Linux capabilities, so `PORT` must be 1024 or higher. It keeps its own data (settings, scan state, debug logs, keys) in `watchfall_app_data`.
- **Networks:** `frontend` (the published port and all of the app's outgoing connections: e-mail, chat alerts, the update check, Discovery and the vulnerability list), `backend` (app ↔ database only), `scan_control` (app ↔ scanner only) and `scan_egress` (scanner → the hosts it scans). Only `frontend` and `scan_egress` reach outside.
- **Developers:** `docker-compose.build.yml` builds the images from source instead of pulling them.

### Advanced: an optional `.env` file

Every setting can also be put in a file `.env` next to `docker-compose.yml` (one `NAME=value` per line, `chmod 600 .env`); a value there overrides the default in `docker-compose.yml`. That way you can replace `docker-compose.yml` with a newer one without editing it again. Installs from 1.7.x and earlier already have such a file; it keeps working. To update, replace `docker-compose.yml` and run `docker compose pull && docker compose up -d` (see [Upgrade](#upgrade)).

## Settings

Set them in the settings block at the top of `docker-compose.yml`, in your stack UI, or in `.env`.

| Variable | Example | Meaning |
|---|---|---|
| `WATCHFALL_VERSION` | the release of this file | Release to run. `docker-compose.yml` of each release already names that release; set it only to run another one. |
| `PORT` | `3000` | Port of the web UI (1024 or higher). |
| `PUBLIC_BASE_URL` | `https://watchfall.example.com` | Needed for password-reset e-mails. |
| `TRUST_PROXY` | `1` | Behind a reverse proxy: the number of proxies in front of Watchfall (one nginx = `1`; Cloudflare proxy + nginx = `2`), or the proxy's address / network (e.g. `172.18.0.0/16`, recommended for Traefik). See [HTTPS / reverse proxy](#https--reverse-proxy). |
| `COOKIE_SECURE` | `auto` | `auto` (default): the sign-in cookie is HTTPS-only whenever Watchfall is reached over HTTPS. `always`: HTTPS-only even if Watchfall cannot tell (then signing in over plain `http://` no longer works). |
| `HSTS_MAX_AGE` | `15552000` | Over HTTPS, how long (seconds) browsers should insist on HTTPS for this host name. Default 180 days; `0` = do not send it; at most 2 years. |
| `SCAN_TIMEOUT_MINUTES` | `30` | Stops scans that run too long. |
| `BACKUP_MAX_BYTES` | | Size limit of a backup from Settings → Backup (default 2 GB). See [Backup](#backup). |
| `TZ` | `Europe/Berlin` | Time zone for schedules and e-mails. Empty: the container default (UTC). |

Only in `.env` (or the stack UI), for special cases:

| Variable | Meaning |
|---|---|
| `POSTGRES_DB`, `POSTGRES_USER`, `DB_NAME`, `DB_USER`, `DB_HOST`, `DB_PORT` | Database name, user and host (default `watchfall`, `watchfall`, `db`, `5432`). Change them only before the first start. |
| `POSTGRES_PASSWORD`, `DB_PASSWORD` | Your own database password instead of the generated one (both the same; no spaces at the start or end). Installs from 1.7.x and earlier have them in `.env`; keep them there. Changing them later does not change the database's password by itself; see [Changing the database password](#changing-the-database-password). |
| `JWT_SECRET` | Your own sign-in key instead of the generated one. |
| `TOTP_ENCRYPTION_KEY` | Your own 2FA key. Keep it once set: changing it makes existing 2FA unreadable. See [2FA after updating from 1.7.x](#2fa-after-updating-from-17x). |
| `REPORTS_DIR`, `REPORTS_VOLUME` | Where reports are stored (default `/reports`, `watchfall_reports`). |
| `UPDATE_CHECK_URL`, `TESTSSL_SEVERITY`, `NODE_ENV` | Rarely needed; see the documentation. |

## HTTPS / reverse proxy

Watchfall itself speaks plain HTTP. For access from other machines, put a reverse proxy in front that handles HTTPS. Why it matters:

- Only over HTTPS does Watchfall mark the sign-in cookie as HTTPS-only (`Secure`) and tell browsers to keep using HTTPS (`Strict-Transport-Security`, 180 days by default, see `HSTS_MAX_AGE`).
- Set `TRUST_PROXY` (see [Settings](#settings)). Watchfall then sees the visitor's real address (for the sign-in limits) and that the visitor used HTTPS. The value is the number of proxies in front of Watchfall: `1` for one nginx or Caddy, `2` for Cloudflare's proxy in front of your nginx (only if nginx accepts traffic from Cloudflare alone). For Traefik, use its network instead (see below).
- Set `PUBLIC_BASE_URL=https://watchfall.example.com` (your address) for password-reset links.
- With `TRUST_PROXY` set, **only the proxy may reach Watchfall's port**. Otherwise anyone who reaches the port directly could pretend to be another address and get round the sign-in limits. The Caddy and nginx examples below (proxy on the same server) do this by publishing the port on `127.0.0.1` only; for Traefik, see the note there.
- **Use a host name of its own for Watchfall** (e.g. `watchfall.example.com`). Browsers apply the "keep using HTTPS" rule to every port of that host name, so other plain-HTTP services on the same name would stop opening. To switch it off, set `HSTS_MAX_AGE=0` (browsers that already saw it keep it until it expires).

After changing a setting (in `docker-compose.yml` or `.env`), run `docker compose up -d`.

### Traefik

If Traefik already runs in Docker with an external network (here `traefik`), an entrypoint `websecure` (port 443) and a certificate resolver (here `letsencrypt`), create `docker-compose.override.yml` next to `docker-compose.yml`. Compose reads it automatically; leave `docker-compose.yml` unchanged so updates stay easy.

```yaml
services:
  app:
    # Reachable only through Traefik: drop the published port.
    # (An override cannot simply leave out "ports"; "!reset" removes it.
    # Needs Docker Compose v2.24 or newer: docker compose version.)
    ports: !reset []
    networks:
      - traefik
    labels:
      - traefik.enable=true
      - traefik.docker.network=traefik
      - traefik.http.routers.watchfall.rule=Host(`watchfall.example.com`)
      - traefik.http.routers.watchfall.entrypoints=websecure
      - traefik.http.routers.watchfall.tls.certresolver=letsencrypt
      - traefik.http.services.watchfall.loadbalancer.server.port=${PORT:-3000}

networks:
  traefik:
    external: true
```

Use your own host name, network, entrypoint and resolver names. The app keeps its other networks; `traefik.docker.network` tells Traefik which one to use. Check with `docker compose config` that the `app` service has no `ports` left.

**`TRUST_PROXY` for Traefik: use the network, not `1`.** With `TRUST_PROXY=1`, Watchfall trusts whoever connects to it directly. Behind Traefik that includes every other container on the shared `traefik` network, and Watchfall's own scanner container; any of them could send a made-up visitor address and get round the sign-in limits. So set `TRUST_PROXY` to the `traefik` network's address range instead. Find it with:

```bash
docker network inspect traefik --format '{{(index .IPAM.Config 0).Subnet}}'
```

and use the result as `TRUST_PROXY`, e.g. `TRUST_PROXY=172.18.0.0/16`. Then only connections from that network count as a proxy. Stricter still: give Traefik a fixed address on that network (`ipv4_address` in Traefik's own compose file) and set `TRUST_PROXY` to that one address, e.g. `TRUST_PROXY=172.18.0.2`. (A container's address can change after a restart unless it is fixed, so do not use Traefik's current address without fixing it.) The more containers share the `traefik` network, the more this matters. Then set `PUBLIC_BASE_URL` and run `docker compose up -d`.

### Caddy

Caddy gets certificates by itself. If it runs on the same server (not in Docker), a `Caddyfile` with two lines is enough:

```
watchfall.example.com
reverse_proxy 127.0.0.1:3000
```

Use your `PORT` instead of `3000`. To keep the port off your network, publish it on `127.0.0.1` only, in `docker-compose.override.yml`:

```yaml
services:
  app:
    ports: !override
      - "127.0.0.1:${PORT:-3000}:${PORT:-3000}"
```

### nginx

On the same server, with a certificate you already have (e.g. from certbot), and the `127.0.0.1` override above:

```nginx
server {
    listen 80;
    server_name watchfall.example.com;
    return 301 https://$host$request_uri;
}

server {
    listen 443 ssl;
    server_name watchfall.example.com;
    ssl_certificate     /etc/letsencrypt/live/watchfall.example.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/watchfall.example.com/privkey.pem;

    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_set_header Host              $host;
        proxy_set_header X-Forwarded-For   $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

The first block sends visitors who type `http://` to the HTTPS address. `X-Forwarded-Proto` is what tells Watchfall the visitor used HTTPS.

### Cloudflare Tunnel

With Cloudflare Tunnel, `cloudflared` on your server connects out to Cloudflare, and visitors reach Watchfall at `https://watchfall.example.com` without any open port on your router. Point the tunnel's public hostname at `http://localhost:3000` (your `PORT`; with `cloudflared` in Docker, use `http://watchfall-app:3000` on a shared network instead), set `TRUST_PROXY=1` and `PUBLIC_BASE_URL`, and publish the port on `127.0.0.1` only (override above) or not at all. With `cloudflared` in Docker on a shared network, the Traefik note applies: set `TRUST_PROXY` to that network's range instead of `1`.

### Check it

Open `https://watchfall.example.com`, sign in, and look at the cookie `token` in the browser's developer tools: it should be marked Secure. Only if your setup cannot pass on that the visitor used HTTPS, set `COOKIE_SECURE=always`.

## Upgrade

1. Wait until no scans are running.
2. Replace `docker-compose.yml` with the one from the new release (copy your changes to the settings block over, or keep them in `.env`). If you set `WATCHFALL_VERSION` in `.env` or your stack UI, set it to the new release there.
3. `docker compose pull && docker compose up -d`

Scans that were running show as "interrupted"; start them again. **Going back:** use the previous release's `docker-compose.yml` (or set the previous version) and run `docker compose up -d`.

### Updating from 1.7.x or earlier

Your install has a `.env` file and a `secrets/` folder. From 1.8.0 on, Watchfall creates its passwords and keys itself, but your existing ones keep working:

1. Wait until no scans are running.
2. Replace `docker-compose.yml` with the new one. **Keep `.env`**: the settings listed in `docker-compose.yml` (database, sign-in key, 2FA key, port, proxy, e-mail address, time zone and the others in the tables above) still come from your `.env`. Anything else in `.env` no longer reaches Watchfall. If `.env` contains `WATCHFALL_VERSION`, set it to the new release or remove that line.
3. `docker compose pull && docker compose up -d`
4. Sign in and check that everything is there.

Everything else stays: data, reports, users, 2FA. The `secrets/` folder is no longer used; the new scanner token is created automatically. You can delete `secrets/` once the new version runs fine (keep it as long as you might go back to 1.7.x, which needs it). **Going back to 1.7.x** needs the old `docker-compose.yml` as well (the new one only works with 1.8.0 or newer).

### 2FA after updating from 1.7.x

Nothing to do in most cases. If `.env` has no `TOTP_ENCRYPTION_KEY`, Watchfall 1.7.x worked out the 2FA key from the database user and password. At the first start of the new version, Watchfall finds that key, checks that it reads your users' 2FA, and saves it in its data volume. From then on 2FA no longer depends on the database password.

**If the log or the Logs page (Settings → Logs) says "2FA key missing":** Watchfall found 2FA set up for some users but no key that can read it, so it refuses 2FA sign-ins and setups instead of guessing. Either set `TOTP_ENCRYPTION_KEY` in `.env` to the key the old version used (for 1.7.x without that variable: `<DB_PASSWORD>:<DB_USER>:watchfall-totp-v1` with your own values, or `<DB_PASSWORD>::watchfall-totp-v1` if your old `.env` had no `DB_USER`) and run `docker compose up -d`; or, as an admin, turn 2FA off for the affected users under Settings → Users and let them set it up again.

On new installs (and older ones where nobody used 2FA yet) Watchfall creates its own 2FA key. A key created by the new version is not known to 1.7.x: after going back to 1.7.x, users who set up 2FA after the update use a backup code or have an admin turn their 2FA off.

### Changing the database password

The database password is only set when the database is first created. Changing `POSTGRES_PASSWORD` later does not change it. To change it for real:

1. In the Watchfall folder: `docker exec -it watchfall-db psql -U watchfall -d watchfall -c '\password watchfall'` (use your `POSTGRES_USER`/`POSTGRES_DB` if you changed them) and type the new password twice.
2. Put the same password in `.env` (create it if needed, `chmod 600 .env`) as two lines, `POSTGRES_PASSWORD=<new password>` and `DB_PASSWORD=<new password>`, then run `docker compose up -d`.

### Sign everyone out

To end all sessions (for example after a lost laptop), create a new sign-in key: `docker exec watchfall-app rm /app-data/.secrets/jwt_secret && docker compose restart app`. Everyone signs in again. (If you set `JWT_SECRET` in `.env`, change it there instead and run `docker compose up -d`.)

## Backup

As an admin, open **Settings → Backup** and click **Create backup**. Enter your password (and your 2FA code if you use 2FA), then choose a passphrase of at least 12 characters and type it twice. Your browser downloads one file, `watchfall-backup-<version>-<date>.wfbackup`.

- **What is in it:** users (including their 2FA), settings (including the e-mail password), schedules, certificate monitors, statistics, your licence and all reports.
- **What is not in it:** the passwords and keys Watchfall created for this server (database password, scanner token, sign-in and 2FA keys) and your `.env` file, if you have one (keep a private copy of it). A restore does not need them; see [Moving to a new server](#moving-to-a-new-server).
- **It is sensitive:** the file contains every user's password hash and 2FA secret, the e-mail (SMTP) password and your licence with the installation ID. Anyone who has the file and the passphrase can read them.
- **Keep it safe:** use a strong passphrase that you use nowhere else. Store the file and the passphrase in separate places. Nobody can recover a forgotten passphrase, and without it the backup cannot be opened.
- **While it runs:** avoid starting scans or deleting reports. If a report changes during the backup, the backup stops (nothing is saved) and you can simply try again. Closing the dialog cancels it.
- Very large installations: backups are limited to 2 GB of content (and the database part to 256 MB). The browser holds the whole download in memory before saving it, so backups of several GB may fail in the browser. If yours is refused as too large, first delete old reports (Settings → Reports keeps fewer per host). Raising the limit (`BACKUP_MAX_BYTES=<bytes>` in `.env`, then `docker compose up -d`; at most 64 GB) only helps if your browser can handle a file that big; otherwise use the last-resort copy below.

**Last resort (complete copy of everything):** stop Watchfall (`docker compose down`) and back up the volumes `watchfall_db_data`, `watchfall_reports` (your `REPORTS_VOLUME`), `watchfall_app_data`, `watchfall_db_secret`, `watchfall_scanner_secret` and `watchfall_app_secret`, plus `docker-compose.yml` and `.env` if you have one. Keep the copy private: it contains the passwords and keys.

## Restore

**A restore replaces ALL data in this Watchfall** — users, settings, schedules, certificate monitors, statistics, the licence and all reports — with the data from the backup. Create a backup of the current data first if you may need it.

1. As an admin, open **Settings → Backup** and click **Restore backup…**.
2. Choose the `.wfbackup` file, enter the backup's passphrase, your current password (and your 2FA code if you use 2FA), and type `RESTORE`.
3. Click **Restore**. The page shows the upload progress, then "Checking backup…", then "Restoring…". When it is done you are taken to the sign-in page.
4. Sign in with an account **from the backup** (your current account is replaced).

- **Nothing changes until the backup is checked:** a wrong passphrase or a damaged file is refused, and Watchfall stays exactly as it was.
- **Versions:** you can restore backups made by the same or an older Watchfall version. A backup from a newer version is refused; update Watchfall first.
- **While it restores:** everyone sees "Watchfall is being restored. Please wait a moment." Running and queued scans are cancelled. Scheduled scans, certificate checks and e-mails pause and continue afterwards.
- **Afterwards:** everyone must sign in again. 2FA keeps working (it is moved over to this server's key). A user whose 2FA could not be included in the backup signs in with a backup code, or an admin turns their 2FA off.
- **This server's passwords and keys (and `.env`, if you have one) are not changed.** If the backup came from a server with a larger `BACKUP_MAX_BYTES`, set the same value here first (then `docker compose up -d`).
- **Disk space:** during a restore the backup is on disk about three times (upload, check, unpacked reports). Make sure there is enough free space.
- **Behind a reverse proxy:** the file is uploaded in pieces of 16 MB, so the proxy's upload limit must allow at least that (e.g. nginx `client_max_body_size 20m;`). If the proxy cuts the connection while restoring, the restore still finishes; the page waits and then shows the sign-in page.
- **If the reports could not all be put in place:** the data is restored, and the message says some reports may be missing. The Logs page (Settings → Logs) names two folders in the reports volume (`.restore-staging-…` with the restored reports, `.restore-old-…` with the previous ones); move the files by hand or ask for support.

### Moving to a new server

1. Install the **same or a newer** Watchfall version on the new server (this guide). Nothing extra is needed: the new server creates its own passwords and keys. Copy only the settings you changed (settings block or `.env`).
2. Open it and create the first admin (any name; it is replaced by the backup's users).
3. Restore the backup as above. Your licence comes along (it is tied to the installation ID, which comes from the backup), so stop using the old server.

**Note:** scheduled scans that were due while the backup was "in the drawer" start right away after the restore (like after any downtime). If you do not want that, pause them under Schedules right after signing in.

## Scanning devices on your own network

Internal addresses (private ranges, localhost) are blocked unless an admin adds the network under Settings → Allowed internal networks, e.g. `192.168.1.0/24`.

## Update notice (optional)

Off by default. An admin can tick Settings → Updates → "Check for updates once a day": Watchfall then asks GitHub once a day for the newest Watchfall release and shows a notice. Nothing about your installation is sent.

## Forgot the admin password

"Forgot password?" works when Settings → Email is set up and the account has an e-mail address; another admin can also reset it under Users. If nobody can sign in, set a temporary password in the database while Watchfall runs. In a **bash** terminal, in the Watchfall folder (replace `watchfall` with your `POSTGRES_USER`/`POSTGRES_DB` if you changed them, and `admin` with the username):

```bash
docker exec -it watchfall-db psql -U watchfall -d watchfall -c "SELECT id, username, email, role FROM users ORDER BY id;"

WF_HASH=""
read -rs -p "Temporary password: " WF_PW; echo
[ -n "$WF_PW" ] || { echo "Empty password - stop here."; unset WF_PW; }
[ -n "$WF_PW" ] && WF_HASH=$(printf '%s' "$WF_PW" | docker exec -i watchfall-app node -e "let s='';process.stdin.on('data',(d)=>{s+=d}).on('end',()=>require('bcrypt').hash(s,10).then((h)=>console.log(h)))")
unset WF_PW
case "$WF_HASH" in
'$2b$'*) docker exec -i watchfall-db psql -U watchfall -d watchfall <<SQL
\set hash '$WF_HASH'
\set name 'admin'
UPDATE users SET password_hash = :'hash', must_change_password = true, token_version = token_version + 1, updated_at = NOW() WHERE username = :'name';
SQL
;;
*) echo "No hash - nothing changed." ;;
esac
unset WF_HASH
```

It must print `UPDATE 1`. Then sign in with the username and the temporary password; Watchfall asks for a new password straight away.
