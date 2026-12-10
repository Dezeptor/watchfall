# Changelog

All notable changes to Watchfall. Each release section becomes the release notes on https://github.com/Dezeptor/watchfall/releases (the release workflow copies the section whose heading matches the version tag). Write for customers: what changed for them, in plain language.

## [Unreleased]

## [1.20.0] - 2026-12-10

### New
- **Ready for the new Pro plans by number of hostnames:** Watchfall now understands Pro licences for a set number of hostnames (Pro 25, Pro 100, Pro 250) next to Unlimited. Settings → Licence shows how many of them are in use and offers an **Upgrade** button; an upgrade during the year costs only the difference. When the limit is reached, every hostname you already have keeps being scanned and new ones are refused with a short message, as in the Free edition. Your current Pro licence keeps working without any limit until it is renewed. Licences for a set number of hostnames need this version or newer.

## [1.19.0] - 2026-12-07

### Changed
- **Vulnerabilities page (Pro) shows what needs action first:** only hosts with known vulnerabilities are listed, most urgent first, each as one line you can unfold that shows both its actively exploited and possible counts. The top shows how many hosts are affected and a short explanation of the labels: **Actively exploited** (attackers use it now) and **Possible** (the version is affected, no known attacks), and severity from Critical to Low (how bad it is, score 0–10). Each vulnerability is on its own line with its severity, score and a short description. With more than 5 such hosts they start folded, and you can filter ("All hosts" with the number of hosts; "Actively exploited" and "Possible" with the number of vulnerabilities, the same numbers as the dashboard tile; a host with both kinds is under both) and search by host name. All other hosts are summed up in one line ("42 hosts without known vulnerabilities") with a Show button for a short, scrolling list. With no findings at all, the page says so in a green box.
- **A tidier Settings page:** a menu on the left groups the pages (General, Scanning, Alerts, Access, System) and shows one page at a time, with a search box that also finds words inside the pages (for example "discord", "2fa" or "cidr"). It opens on a new **Overview** that lists what needs attention, such as e-mail not set up, no backup in the last 7 days, an update available, the licence ending soon, a chat channel whose last message failed, or errors in the logs. A dot in the menu marks the same pages. **Users** and **Logs** moved from the side menu into Settings (Access › Users, System › Logs; the Logs page now also holds "Keep logs for"). A bar with Discard and Save appears when you change something. Some pages have clearer names: Chat notifications, Two-factor login and Password rules. On phones the menu becomes a "Page" list.
- **Running scans on the dashboard:** with many scans queued, the card shows three and scrolls instead of growing down the page. Scans that are running come first, then the queue, and the card's header shows how many are active and how many are queued.

## [1.18.1] - 2026-12-06

### Fixed
- **Chat alerts use your time format:** times in Discord, Slack and Teams messages now follow the date and time formats in Settings (for example 24 hours) and the server's time zone, as the e-mails do. Before, the times were in UTC and Discord added its own time in each reader's format (for example 9:31 PM).
- **Scans that stop partway now count as failed:** when testssl.sh gives up in the middle of a scan (for example "repeated TCP connect problems (connect timeout), giving up" because the server stopped answering), the scan is now shown as **Scan failed** with that reason, instead of a finished report with the grade N/A. The host keeps its last real grade, Statistics and the grade change list record nothing for that scan, and "scan failed" alerts are sent as for other failed scans.

## [1.18.0] - 2026-12-06

### New
- **Chat alerts (Pro):** Watchfall can now post its alerts to Discord, Slack, Microsoft Teams, or any address as a general webhook (for Home Assistant, n8n, ntfy and the like), as well as e-mailing them. Add a channel under Settings → Notifications: paste the channel's webhook link, choose what it should send (a grade got worse or better, a certificate expires soon, a new actively exploited vulnerability, Discovery found new names, a schedule round finished, a scan failed) and click "Send test message". Each channel shows whether its last message got through. Messages are short, with the Watchfall logo, a coloured edge, the grade change or days left in large text with coloured squares (a coloured grade box in Teams), and a link to the report or to Watchfall when the public address is set; the full report is never sent. At most 30 messages per channel an hour (more are joined into one), and a failed message is tried again three times. Links are stored encrypted, never shown again and not included in backups (paste them again after a restore). A general webhook can reach a machine on your own network only when its address is in Settings → Scanner → Allowed internal networks. Only admins can see and change the channels.
- **Certificate monitoring: "expires today":** on a certificate's last day (less than 24 hours left), Watchfall now sends a critical alert, "expires today", by e-mail and chat, even when the monitor's alert steps are set lower. Before, no alert was sent on the last day.

## [1.17.0] - 2026-12-05

Hostname discovery finds the sites under your domains, and Statistics shows every grade change with its time.

### New
- **Grades that got better (Statistics, Pro):** next to "Grades that got worse", a list of every scan in the last 30 days that got a higher grade than the scan before, with the old and new grade and when, newest first.
- **Hostname discovery (Pro):** a new Discovery page in the menu. Add the domains you own ("Add root domain"), and Watchfall looks once a day for hostnames under them that it does not scan yet: in public certificate logs, in certificates it already scanned, and among common names such as www or mail, or read all names from Cloudflare with a read-only token, including those behind a wildcard certificate (the token is stored encrypted, never shown again and not included in backups). Every name is checked in DNS only; the sites themselves are not contacted. Each domain gets a card with what was found: tick the new names and click "Add selected" to scan them, hide the ones you do not care about (and show them again later), or let Watchfall add new names automatically (up to 50 per domain a day). The card also says which names were skipped and why, warns when a wildcard certificate hides names, and offers "Paste names" to copy the names from your DNS provider's page or a DNS export file. "Check now" looks again at once, and you can get an e-mail when new names turn up. Up to 50 domains with up to 2,000 names each; shared domains such as co.uk or github.io cannot be added. Only admins can change anything; other users can see the results.

### Fixed
- **Statistics:** "Grades that got worse" and "Grades that got better" now list every grade change of the last 30 days with its day and time, compared with the scan right before it. A host that dropped in the morning and was fixed in the afternoon shows in both lists. Before, only the latest scan day was compared with the day before, so changes within one day were lost. Changes are recorded from this version on. The "Grades got worse" tile counts the hosts with a drop.
- **Statistics:** "Top Scanned Hostnames" no longer lists deleted hostnames, which could take places from the hosts you still have.

## [1.16.0] - 2026-12-04

Easier certificate monitoring, and certificate expiry for your own tools through the API.

### New
- **Easier certificate monitoring:** pick a scanned hostname from a list when you add a Cert Monitor, add monitors for several hostnames at once (with search and Select all), or start one from a hostname's Actions menu on the dashboard ("Monitor certificate"). In the Free edition the dialog shows how many of the 5 monitors are left.
- **Certificate expiry in the API (Pro):** two new API calls give the days left (`/api/cert/<hostname>/days-left`) or the expiry date (`/api/cert/<hostname>/expiry-date`) of a site's certificate, from Watchfall's latest scan of it. Add `?minDays=14` to make the call fail when fewer days are left, or `?format=text` to get only the plain value, for tools such as Uptime Kuma or Home Assistant. They work with API keys; see the API guide.

### Improved
- The alert e-mail field of a Cert Monitor now accepts only e-mail addresses (up to 20, separated by commas).

### Fixed
- The "NO TLS" label under the dashboard's grade chart no longer breaks over two lines.

## [1.15.0] - 2026-12-03

A clearer view of certificate expiry, and an honest result for sites that offer no secure connection.

### New
- **Certificates card on the dashboard:** the 5 certificates that expire soonest, from your Cert Monitor hosts and your scanned hostnames, each with "N days left" and a coloured bar of the days left (a full bar is 90 days or more). The colour follows the host's Cert Monitor alert thresholds (amber at the warning threshold, red at the critical one; 25 and 10 days for scanned hosts without a monitor). The "Show dates" switch shows the exact expiry dates (remembered in your browser); "All certificates" opens Cert Monitor.

### Improved
- **Cert Monitor page:** one list sorted by days left, most urgent first, with the same days-left text and bar per hostname, and columns for the expiry date and the alert thresholds.
- **No secure connection is no longer hidden as N/A:** when Watchfall reaches a server but no encrypted connection is possible (for example a server that only offers outdated 3DES encryption, which modern browsers refuse), the result is now **NO TLS**, shown in red, counted as failing and as the worst result in statistics, e-mails and "grades that got worse". The report explains why. The dashboard and existing reports show it straight away; Statistics, "grades that got worse" and e-mails count it from the next scan of that site. N/A remains for scans without a result, for example when the site could not be reached at all.
- **About page:** the Engine card is tidier, and the vulnerability data notices (CISA KEV, NVD) have their own card.
- The README on GitHub shows screenshots of the dashboard, a scan report, statistics and vulnerabilities, and says how to buy Pro.
- The Privacy Policy says where its current version is published in the same words as watchfall.com (no change in content).

## [1.14.0] - 2026-12-01

Watchfall Pro can now be bought online.

### New
- **Buy Pro / Renew Pro button** in Settings → Licence: opens the Watchfall shop in a new tab with your installation ID filled in, so you never type it. After payment the licence file arrives by e-mail; install it on the same page. The button shows in the Free edition and while a renewal is due, and is hidden while Pro runs normally (the yearly subscription renews by itself).

### Changed
- **Privacy Policy, version 1.1 (valid from 1 December 2026):** names the merchant of record that sells Watchfall Pro, Polar Software, Inc. (USA), and says that the Buy Pro button fills in your installation ID.

## [1.13.0] - 2026-11-30

### New
- **Schedules for several hostnames (Pro):** a schedule can now scan all your hostnames, or the ones you pick from a list with a search box, instead of just one. "All hostnames" always includes the sites you added since (up to 500 sites per round; any more are listed as skipped). These schedules run daily, weekly, monthly or once, not hourly. Each run scans every site, using your setting for how many scans run at once, and the form shows roughly how long that takes. The Schedules page shows the progress of a running round and, afterwards, how many sites have an A or better, got worse or failed, with a list of every result that links to its report. You can choose to get **one summary e-mail after each round** (off unless you tick it): always, only when a site is at or below a grade you choose, or only when a site got worse or a scan failed. It lists what needs attention first, and which certificates end within 30 days. Schedules for one hostname work exactly as before. Backups include the round results.

## [1.12.1] - 2026-11-29

### Improved
- Watchfall accepts Pro licences issued by the Watchfall shop (a second signing key), in preparation for online sales. Existing licences keep working.
- The install guides no longer name a fixed version: the Podman commands `install` and `update` take the newest release by default, so the guides are never out of date.

## [1.12.0] - 2026-11-28

### New
- **API keys (Pro):** build pipelines no longer need a user account. An admin creates a named API key under Settings → API access, chooses how long it is valid (90 days, 1 year or no expiry) and copies it into the pipeline's secrets; Watchfall shows the key only once. A key can only start scans and read grades, findings and the scan list, nothing else. Up to 20 keys; the list shows when each one was last used, and a key can be revoked at any time. A key keeps working when the admin who created it is deleted; revoke keys you no longer want. One key can start up to 120 scans an hour. The API guide now uses a key in its example script, which also prints Watchfall's own message when a call is refused. Backups include the keys (only in a form that cannot be turned back into the key). Restoring a backup brings back the keys it contained, also ones revoked after the backup was made: the restore dialog says how many keys were restored, so you can revoke those again under Settings → API access.

### Improved
- The API guide (`docs/api.md`) is rewritten to be easier to follow: a three-step quick start, a ready-made script, and what to do for each error message.
- The API documentation page (`/api/docs`) no longer remembers a pasted token or key in the browser.

## [1.11.3] - 2026-11-27

### New
- **API guide:** `docs/api.md` in the public repository explains the Pro REST API for build pipelines: signing in, starting a scan, reading the grade and findings, and a ready-made script that fails a build below a minimum grade.

## [1.11.2] - 2026-11-27

### Improved
- In the Free edition, Settings → Licence and the About page have a "Get Watchfall Pro" button that opens the pricing page on watchfall.com.
- The README's edition table now lists the Pro Vulnerabilities check, and links to the pricing page.
- The Docker install guide explains why dashboards such as Portainer or Dockhand show the stack as "partial": the setup container `watchfall-setup` stops after its work, on purpose.

## [1.11.1] - 2026-11-27

First public release (1.11.0 was built but not released, so its notes are included here): install files, documentation and release notes are at https://github.com/Dezeptor/watchfall, and the images can be downloaded without a login. Pro licences are not sold yet; the Free edition is complete and free to use.

### Changed
- **Licence Terms and Privacy Policy, version 1.0 (valid from 24 November 2026):** the final texts. They name the licensor (Kim Sjeltoft, trading as hikyard, CVR 46942922), sell Pro through the merchant of record identified at checkout, explain that vulnerability findings can contain false positives or false negatives, and set retention periods. Existing installations are not asked to accept them again. The About page names the licensor too.

### New
- **Source code of open-source components:** each release now comes with a download, `watchfall-<version>-gpl-source.tar.gz`, that holds the exact source code of the GPL and LGPL components in the Watchfall images (for example bash, busybox and testssl.sh), with the build recipes used. Each image also contains the list of its components in machine-readable form (`/usr/share/doc/watchfall/third-party-components.json`), and its third-party notices now include the acknowledgements the OpenSSL licence requires.

## [1.10.0] - 2026-11-24

### New
- **Statistics (Pro):** the Statistics page shows much more:
  - **Hosts per grade:** click a grade in Grade Distribution to see which hosts have it; each host opens its latest report.
  - **Grades that got worse:** hosts whose grade dropped in the last 30 days, with the old and new grade, plus a tile at the top of the page.
  - **Not scanned lately:** hosts with no scan for 30 days or more, each with a "Scan now" button, plus a tile.
  - **Score over time:** a chart of the average score per day over the last 7, 30 or 90 days, with a table view.
  - **Certificates expiring:** how many certificates have expired or end within 7, 30 or 90 days; click a count to see which.
  - **Software overview:** the software versions the Vulnerabilities check found, how many hosts run each one and whether they are possibly affected or actively exploited.
- **API:** `GET /api/statistics` returns the new fields `gradeChanges`, `scoreTrend`, `today` and `certExpiry` (see the API reference).

### Changed
- Grades T (certificate not trusted) and M (certificate name does not match) now count as worse than F and as 0 points in the average score. Before, these hosts were left out, which made the average look better than it was.
- The "Average Score" box leaves out hosts whose reports were deleted and notes that it counts the hosts scanned in each period.
- "Refresh" on the Statistics page also reloads the vulnerability data.

## [1.9.0] - 2026-11-23

### New
- **Vulnerabilities (Pro):** many servers say which software and version they run, for example "Server: Apache/2.4.49". Watchfall now recognises Apache HTTP Server, Apache Tomcat, nginx, Microsoft IIS, PHP and OpenSSL in the replies a scan already gets (no extra traffic) and compares the version with a list of known vulnerabilities from NVD and CISA's Known Exploited Vulnerabilities catalogue. Results are "possibly affected", based on the reported version only, and never change the TLS grade; vulnerabilities attackers are known to use are tagged "Actively exploited". You see them on the new Vulnerabilities page, in a dashboard tile and column, in each report, and in Pro HTML exports and report e-mails. "About known vulnerabilities" on that page explains the check. In the Free edition the page shows what the feature does.
- **Vulnerability list:** a signed copy of the list comes with every Watchfall version. In Pro, admins can let Watchfall download the newest list from GitHub after each start and once a day (Settings → Vulnerability list, off by default); the download sends no scan data or results. While the download is on, "Update now" fetches the list right away.
- **Vulnerability alerts (Pro, on by default):** after a scan finds an actively exploited vulnerability that was not reported for that host before, Watchfall e-mails the default recipient set under Settings → Email. Each vulnerability is reported once per host. The switch is under Settings → Vulnerability list.
- **How scanning works:** a short explanation of what a scan checks, where it runs and what happens with your data, opened from the dashboard and the About page.
- **Licence terms:** when you create the first admin account, you accept the Watchfall Licence Terms with a tick box; the terms are linked and can be read in Watchfall at `/terms`. After this update, and whenever a release brings new terms, admins are asked once to accept them before they can continue; one acceptance covers the installation. Until then, API or CI/CD calls made with an admin account are refused too; regular users and scheduled scans keep working. The About page shows which version was accepted, when and by whom. The acceptance is stored only in your installation; nothing is sent to us.
- **Third-party licences inside the images:** both images now contain `/usr/share/doc/watchfall/` with the licence terms, the source-code offer for GPL components, a list of every third-party component with its version, licence and a link to its source code, and the full licence texts. See `docs/gpl-source-offer.md` for how to read it.

### Improved
- Saving the settings keeps you on the Settings page, with a "Settings saved." confirmation.
- In the Free edition, a refused new hostname, user or certificate monitor (over the Free limits) is now noted on the Logs page.
- Backups now include the history of sent vulnerability alerts, so a restored installation does not send them again.
- The About page names the company behind Watchfall, Hikyard, and links in the licence terms are clickable.
- The dashboard's five summary tiles fit in one row on wide screens, and the browser no longer fills the hostname search with saved logins.

### Fixed
- Log entries written at the same moment could overwrite each other on the Logs page; now none are lost.

### Changed
- The images now come from GitHub's container registry, `ghcr.io/dezeptor/watchfall`, instead of Docker Hub. To update an existing installation, use the new `docker-compose.yml` (or change the three image lines to `ghcr.io/dezeptor/watchfall:...`), then `docker compose pull && docker compose up -d`. Your data stays as it is. Podman installs: get the new `scripts/watchfall-podman.sh`, then run `update`.

## [1.8.1] - 2026-11-12

### Improved
- On phones and tablets the menu is now a slim top bar with a menu button; the page starts right under it.

## [1.8.0] - 2026-11-12

### New
- **Encrypted backup:** admins can download a backup of everything in Watchfall (users and their 2FA, settings, schedules, certificate monitors, statistics, the licence and all reports) under Settings → Backup. The file is protected with a passphrase you choose. It contains every user's password hash and 2FA secret, the e-mail password and your licence, so use a strong passphrase you use nowhere else and keep it apart from the file; the passphrase cannot be recovered. Available in Free and Pro.
- **Restore a backup:** admins can restore a backup under Settings → Backup → Restore backup. It replaces all data of this Watchfall (users, settings, schedules, certificate monitors, statistics, the licence and all reports) with the backup's, after checking the whole file first: a wrong passphrase or a damaged file changes nothing. Backups from the same or an older Watchfall version can be restored. Running scans are cancelled, and everyone must sign in again afterwards. To move Watchfall to a new server: install the same or a newer version there, create an admin, then restore the backup; the licence comes along. Available in Free and Pro.
- **Update notice (optional, off by default):** admins can let Watchfall check once a day whether a newer release exists (Settings → Updates). It asks GitHub for the latest Watchfall release; nothing about your installation is sent. A banner then shows the new version with a link to its release notes.

### Improved
- Releases, install files and release notes are prepared for publication at https://github.com/Dezeptor/watchfall (public from 1.11.1).
- The sign-in cookie is HTTPS-only automatically when Watchfall is reached over HTTPS (e.g. behind Traefik); standard security headers; HTTPS guide.
- **Install with just `docker-compose.yml`:** passwords and keys are created automatically on the first start, so no `.env` file, no `secrets/` folder and no commands are needed: download the file, optionally adjust the settings at its top, run `docker compose up -d`, create the admin. It also works when pasted into Portainer, Synology or Unraid. Users now stay signed in after a restart even without your own `JWT_SECRET`. Updating from 1.7.x: replace `docker-compose.yml` and keep your `.env`; the settings listed in `docker-compose.yml` still come from it (database, 2FA and the usual settings keep working), anything else in it no longer reaches Watchfall, and the `secrets/` folder is no longer used. 2FA no longer depends on the database password: the key is saved at the first start. Database and app now restart automatically after a reboot; an optional `TZ` setting sets the time zone. The new `docker-compose.yml` needs Watchfall 1.8.0 or newer. A small setup container, `watchfall-setup`, runs at each start and then stops; "Exited (0)" is normal, and the stopped container is safe to delete.

## [1.7.1] - 2026-11-06

### Improved
- Removed an unused library and updated the scheduler library; the build no longer shows warnings about outdated packages.

## [1.7.0] - 2026-11-06

### New
- **ARM 64-bit support:** the images now run on Intel/AMD and 64-bit ARM servers, for example a Raspberry Pi 4/5 with a 64-bit OS (verified on a Raspberry Pi 4).

### Improved
- Newer base images, including testssl.sh 3.2.5.

## [1.6.0] - 2026-11-06

### New
- Sign in with your **username or e-mail address**.
- Reports show **how long the scan took**, and offer a "Download raw report" link instead of the raw JSON at the bottom.

### Improved
- There is always at least one admin, even if two admins change roles at the same moment.
- The certificate check also runs shortly after Watchfall starts.
- Error messages no longer show internal technical details.
- Dates follow your date-format setting everywhere, including "once" schedules, right after saving.

## [1.5.0] - 2026-11-04

### New
- **Install from Docker Hub:** `docker compose up -d` downloads ready-made images; choose the version with `WATCHFALL_VERSION`. Rootless Podman install and update scripts download releases too.
- **Free and Pro editions:** Free covers manual scans, reports, certificate monitors and all security features (5 hostnames, 5 certificate monitors, 1 admin + 1 user). A Pro licence (Settings → Licence, checked offline) adds scheduled scans, statistics and weekly e-mails, the CI/CD endpoints and higher limits. Nothing is ever deleted when a licence ends; admins are reminded before it expires.

### Fixed
- The DD-MM-YYYY date format can now be saved and is used everywhere.

## [1.4.0] - 2026-10-30

First release published as Docker images.

### New
- New dark design for the dashboard, report page and exports.
- Schedule cards with pause and "run now", local-time schedules and a 2FA code screen at sign-in.

### Fixed
- Grades are taken directly from testssl.sh's overall grade, including its caps.
