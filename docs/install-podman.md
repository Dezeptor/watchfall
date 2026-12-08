# Install Watchfall with rootless Podman (SteamOS and other Linux)

Watchfall runs the same three containers as with Docker (database, app, scanner) as **systemd user services** of your own user, with rootless Podman. Nothing privileged, no container-engine socket, and nothing to install on read-only systems like SteamOS (Podman and its Quadlet generator are built in). The web UI listens on this machine only (`http://localhost:3000`).

## Install (one time)

1. Download this repository (or at least `scripts/watchfall-podman.sh` and the `docs/podman/` folder, keeping that layout) and open a normal terminal in its folder.
2. Install the newest release:

   ```bash
   ./scripts/watchfall-podman.sh install
   ```

   To install a specific release instead, add its number from the [release notes](https://github.com/Dezeptor/watchfall/releases), e.g. `install 1.2.3`.

   This downloads the images from GitHub's container registry (`ghcr.io/dezeptor/watchfall`), creates `~/.config/watchfall/db.env` and `app.env` with generated passwords (private to you, never printed), creates the scanner token as a Podman secret, and installs the services. Nothing starts yet.
3. Start it: `./scripts/watchfall-podman.sh start`, then open http://localhost:3000 and create the admin account.

Watchfall runs **on demand**: it does not start at boot, so scheduled scans and e-mails only run while it is started.

## Everyday use

| Task | Command |
|---|---|
| Start / stop | `./scripts/watchfall-podman.sh start` / `stop` |
| Status | `./scripts/watchfall-podman.sh status` |
| Logs | `journalctl --user -u watchfall-app -n 100` |
| Update | download the new release of this repository, then `./scripts/watchfall-podman.sh update` (the newest release; the service files come from this folder) |
| Go back | download the older release of this repository, then `./scripts/watchfall-podman.sh update <its number>` |
| Remove (keeps your data) | `./scripts/watchfall-podman.sh uninstall` |

Old images stay on disk for going back offline; remove unused ones with `podman image prune`.

## Settings

Admins set "Max simultaneous scans" and "Allowed internal networks" in Settings; to scan devices on your home network, add its range (e.g. `192.168.1.0/24`). To offer the web UI on your network instead of this machine only, change `PublishPort` in `docs/podman/watchfall-app.container` before installing (trusted networks only, ideally behind HTTPS).

**HTTPS / reverse proxy:** by default Watchfall is reachable on this machine only (`127.0.0.1:3000`). To offer it over HTTPS, keep it that way and run a reverse proxy on this machine in front of `127.0.0.1:3000` (for example Caddy: `watchfall.example.com` / `reverse_proxy 127.0.0.1:3000`). Then add `TRUST_PROXY=1` and `PUBLIC_BASE_URL=https://watchfall.example.com` to `~/.config/watchfall/app.env` and restart (`./scripts/watchfall-podman.sh stop`, then `start`). Watchfall then marks the sign-in cookie HTTPS-only and asks browsers to keep using HTTPS for that host name (on every port), so use a host name of its own for Watchfall (`HSTS_MAX_AGE=0` switches that off). More examples (nginx, Cloudflare Tunnel): [Install with Docker → HTTPS / reverse proxy](install-docker.md#https--reverse-proxy).

**Update notice (optional):** off by default. An admin can tick Settings → Updates → "Check for updates once a day"; Watchfall then asks GitHub once a day for the newest release. Nothing about your installation is sent.

## Backup

As an admin, open **Settings → Backup** and click **Create backup**. Enter your password (and your 2FA code if you use 2FA), then choose a passphrase of at least 12 characters and type it twice. Your browser downloads one file, `watchfall-backup-<version>-<date>.wfbackup`.

- **What is in it:** users (including their 2FA), settings (including the e-mail password), schedules, certificate monitors, statistics, your licence and all reports.
- **What is not in it:** the folder `~/.config/watchfall/` (generated passwords and the scanner token). Keep a copy of it separately and privately.
- **It is sensitive:** the file contains every user's password hash and 2FA secret, the e-mail (SMTP) password and your licence with the installation ID. Anyone who has the file and the passphrase can read them.
- **Keep it safe:** use a strong passphrase that you use nowhere else. Store the file and the passphrase in separate places. Nobody can recover a forgotten passphrase, and without it the backup cannot be opened.
- **While it runs:** avoid starting scans or deleting reports. If a report changes during the backup, the backup stops (nothing is saved) and you can simply try again. Closing the dialog cancels it.
- Very large installations: backups are limited to 2 GB of content (and the database part to 256 MB). The browser holds the whole download in memory before saving it, so backups of several GB may fail in the browser. If yours is refused as too large, first delete old reports (Settings → Reports keeps fewer per host). Raising the limit (`BACKUP_MAX_BYTES=<bytes>` in `~/.config/watchfall/app.env`, then `./scripts/watchfall-podman.sh stop` and `start`; at most 64 GB) only helps if your browser can handle a file that big; otherwise use the last-resort copy below.

**Last resort (complete copy of everything):** stop Watchfall (`./scripts/watchfall-podman.sh stop`) and back up the `watchfall_db_data`, `watchfall_reports` and `watchfall_app_data` volumes (`podman volume export`) and the folder `~/.config/watchfall/` (keep it private).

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
- **`~/.config/watchfall/` is not changed.** If the backup came from a server with a larger `BACKUP_MAX_BYTES`, set the same value in `~/.config/watchfall/app.env` first (then `./scripts/watchfall-podman.sh stop` and `start`).
- **Disk space:** during a restore the backup is on disk about three times (upload, check, unpacked reports). Make sure there is enough free space.
- **If the reports could not all be put in place:** the data is restored, and the message says some reports may be missing. The Logs page (Settings → Logs) names two folders in the reports volume (`.restore-staging-…` with the restored reports, `.restore-old-…` with the previous ones); move the files by hand or ask for support.

### Moving to a new machine

1. Install the **same or a newer** Watchfall version on the new machine (this guide); it creates its own `~/.config/watchfall/`.
2. Open it and create the first admin (any name; it is replaced by the backup's users).
3. Restore the backup as above. Your licence comes along (it is tied to the installation ID, which comes from the backup), so stop using the old machine.

**Note:** scheduled scans that were due while the backup was "in the drawer" start right away after the restore (like after any downtime). If you do not want that, pause them under Schedules right after signing in.

## Forgot the admin password

"Forgot password?" works when Settings → Email is set up and the account has an e-mail address; another admin can also reset it under Users. If nobody can sign in, set a temporary password in the database while Watchfall runs. In a **bash** terminal (replace `admin` with the username):

```bash
podman exec -it watchfall-db psql -U watchfall -d watchfall -c "SELECT id, username, email, role FROM users ORDER BY id;"

WF_HASH=""
read -rs -p "Temporary password: " WF_PW; echo
[ -n "$WF_PW" ] || { echo "Empty password - stop here."; unset WF_PW; }
[ -n "$WF_PW" ] && WF_HASH=$(printf '%s' "$WF_PW" | podman exec -i watchfall-app node -e "let s='';process.stdin.on('data',(d)=>{s+=d}).on('end',()=>require('bcrypt').hash(s,10).then((h)=>console.log(h)))")
unset WF_PW
case "$WF_HASH" in
'$2b$'*) podman exec -i watchfall-db psql -U watchfall -d watchfall <<SQL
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
