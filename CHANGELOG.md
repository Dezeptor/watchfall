# Changelog

All notable changes to Watchfall. Each release section becomes the release notes on https://github.com/Dezeptor/watchfall/releases (the release workflow copies the section whose heading matches the version tag). Write for customers: what changed for them, in plain language.

## [Unreleased]

## [1.22.0] - 2026-12-21

Compliance checks against Mozilla, PCI DSS or your own checklists, with alerts, PDF and CSV reports and a mark on the dashboard; alerts for unusual new certificates; search on Cert Monitor; and tidier menus and lists.

### Changed
- **Row menus:** the "Actions" buttons on the dashboard's hostname and domain rows and in the Users list are now a compact options button (⋯), as in many other apps. The menus are the same; Delete now sits after a line. On Discovery's Certificates issued list, **Monitor** and **Details** sit in such a menu too.
- **Discovery lists:** a root domain's Found names, Hidden and Certificates issued lists show about five rows and scroll for the rest (as on Statistics), so a domain with a hundred names keeps a short card.
- **Vulnerabilities, By vulnerability:** a finding on more than five hosts lists them one per row in a scroll box of about five rows, so the next findings stay close below.
- **Discovery messages:** what happened after an action or a check ("Checking example.com…", "Saved …", errors) now shows as a pop-up, so it is seen wherever the page is scrolled to.

### Added
- **Compliance (Pro):** a new **Compliance** page checks each host's latest scan against a checklist, with no extra scanning: **Mozilla Intermediate** (the default), **Mozilla Modern** or **PCI DSS**. Tiles show how many hosts pass and fail and which item fails most; the host table shows each host's grade, checklist and result ("Pass" or "2 of 9 failed"), and **Show** lists every item with ✓ or ✗, what was found and how to fix it. The items are: TLS 1.0 and 1.1 off, TLS 1.2 or newer on, TLS 1.3 on (Modern), only TLS 1.3 (Modern), no weak ciphers (the Mozilla checklists also no old CBC ciphers), forward secrecy (the Mozilla checklists: on every cipher), HSTS of at least 180 days (web servers only), the certificate valid with more than 30 days left, a strong key, a complete certificate chain and no known TLS vulnerabilities. Admins choose the default checklist and can give a host its own. A pass is a helpful check, not a certification. Admins can also make **their own checklists** under **Checklists**: copy a built-in one or start new, pick the checks, the days a certificate must have left, strict or lenient cipher rules and an optional lowest grade (up to 20). A hostname filter, an ⓘ explanation of each checklist and a **Hide ✕** on the host's box make the page easier to use; a scan that could not make a TLS connection shows **No TLS result**. **Alerts:** when a host that passed its checklist fails it after a scan, Watchfall e-mails the default recipient (on by default; the e-mail lists the failed checks and how to fix them) and posts to chat channels that choose the new event **A host stopped passing its checklist** (existing channels keep their choices, so it starts off). An optional switch also e-mails when the host passes again, and chat channels can choose **A host passes its checklist again** (off by default). A host's first check and choosing or editing a checklist never send an alert. **Export:** the page's new **Export** menu downloads a **PDF report** in Watchfall's dark design (a summary page with the pass rate, the totals and the most common failures with how to fix them; then every host, worst first, one line each; then each failing host's failed checks as a table of check, what was found and how to fix it) or a **CSV** with one row per host and check; both follow the hostname filter and **Show only failing**. **Export → Choose hosts…** shows tick boxes to export just some hosts, and a host's details have their own **Export** for that one host. **Dashboard:** a host that fails its checklist gets a red **✕ Compliance** mark in the Hostnames table; pointing at it says how many checks failed and under which checklist, and clicking it opens that host's checks on the Compliance page. New endpoints `GET /api/compliance`, `GET /api/compliance/marks`, `GET`/`POST /api/compliance/export`, `PUT /api/compliance/default`, `PUT /api/compliance/hosts/{hostname}`, `POST`/`PUT`/`DELETE /api/compliance/checklists` and `PUT /api/compliance/alerts`; backups include the checklist choices, own checklists and the alert switches.
- **New certificate alerts (Pro):** Discovery now also watches the certificates issued for names under your root domains, from the public certificate logs it already reads once a day (no new requests). Each root domain has a **Certificates issued** tab with the last 90 days: when, which names, which issuer, and why a certificate is flagged (a new issuer not used in the last 12 months, a name never seen before, or a new wildcard; otherwise a renewal). **Details** shows a certificate's valid dates, all its names and its crt.sh entry; **Monitor** opens Add Cert Monitor with its names ticked. **This is expected** marks a certificate and, when it was flagged for its issuer, makes that issuer expected for the domain; the domain's Edit form lists the expected issuers and can remove them. **Alert on new certificates** (Only unusual by default, All, or Off) sends an alert by the root domain's e-mail, in the Watchfall e-mail design, and to chat channels that choose the new event **Unusual new certificate** (existing channels keep their choices, so it starts off). The first read of a domain's certificates only learns what is normal, so certificates that existed before the update are never alerted. New endpoints `GET /api/discovery/roots/{id}/certs`, `POST …/certs/{crtId}/expected` and `DELETE …/expected-issuers`; roots have the new field `certAlerts` (also in POST and PUT), `certsToReview` and `certsRead`. Backups include the certificate list and the expected issuers.
- **Search on Cert Monitor:** with more than 5 monitors, a search field next to **+ Add Host** filters the list as you type, by hostname, certificate name or issuer, and shows how many match.

### Fixed
- **Discovery and a busy certificate log search:** crt.sh, the free public certificate log search, is often overloaded. When it answers with a server error, times out or cannot be reached, Watchfall now asks again two more times, 30 seconds apart, before the check reports "The certificate log search answered with an error", and the check's 10 minutes of DNS lookups start only after that wait. "This root domain was checked a moment ago" after **Check now** is now a short pop-up instead of a line on the page.
- **Dashboard certificate dates:** a scanned hostname without a Cert Monitor now shows when its certificate expires in the Hostnames table too, as the Certificates card already did, instead of "—". It is not counted under "Expiring soon", because only monitored hostnames get expiry alerts, but an expired certificate is always shown in red, and a domain's summary row never hides an expired one.
- **Exploit likelihood (Pro):** a likelihood that would round to 100% now reads "over 99%", because EPSS is never a certainty.

## [1.21.0] - 2026-12-15

Vulnerability management: decide on findings, deadlines with alerts, the exploit likelihood (EPSS) and a view by vulnerability; a more modern look for grades and charts; and a new user guide.

### Fixed
- **Report e-mails in Gmail:** dates, IP addresses and host names are no longer turned into blue links, the grade is now a ring in the grade colour with the letter and the score inside (as on the report page; Outlook shows a square frame), the bars have their gradient, and the coloured dots in the Findings tiles sit level with their labels in tiles of equal width.
- **Tablet width:** the dashboard's hostname table (for example with the Pro Vulnerabilities column) could make the whole page scroll sideways. The table now scrolls inside its card instead.

### New
- **Exploit likelihood (Pro):** every vulnerability now shows how likely attackers are to use it in the next 30 days, for example "Likelihood 94%", from EPSS by FIRST.org (highlighted from 10%). It is on the Vulnerabilities page, in the report's software card, in HTML exports and in report e-mails. **By vulnerability** shows the actively exploited ones first and then the most likely (the default), or orders them by score; its filter for actively exploited and possible findings is now called **Exploited**. Under **Vulnerabilities → Deadlines**, admins can give findings over a chosen likelihood (10% by default) the shorter "Actively exploited" deadline; this option is off until switched on. The likelihood changes every day, so such a deadline can change too: a finding whose likelihood rises can become overdue at once, and it returns to its normal deadline when the likelihood falls again. The likelihoods come with the daily signed vulnerability list (a new list file; Watchfall makes no new connections), so they appear with the first list after the update. Older Watchfall versions keep receiving the list they know. `GET /api/vulnerabilities/summary`, `/by-cve` and the report's vulnerabilities answer have the new field `epss` (0–1 or `null`), the list info has `epssDate`, and the settings `vulnDeadlineEpss` and `vulnDeadlineEpssPercent` are new.
- **Hide your software versions (Pro):** when a server reveals the version of its software, the report's "Software and known vulnerabilities" card (also in HTML exports and report e-mails) and, for hosts with findings, the host's card on the Vulnerabilities page now show a short tip with the settings that hide it, for example `ServerTokens Prod` and `ServerSignature Off` for Apache, `server_tokens off` for nginx and `expose_php = Off` for PHP. Hiding the version makes it harder for attackers to pick a known vulnerability, but doesn't fix one, so keep updating.
- **User guide:** the new user guide (`docs/user-guide.md`) explains each page of Watchfall, from the Dashboard and Cert Monitor to Vulnerabilities, scheduled scans, settings and chat notifications.
- **Vulnerability deadlines (Pro):** every open finding now shows how long it has been open and how many days are left ("Open 12 days · 5 days overdue" in red, due within 7 days in yellow). The deadline counts from the day Watchfall first saw the finding: 7 days for actively exploited and critical vulnerabilities, 30 for high, 90 for medium and 180 for low, which admins can change under **Vulnerabilities → Deadlines**. New tiles at the top of the page show open findings, overdue, due within 7 days, accepted risks (with the next one to end) and not affected. Every morning at 8 Watchfall sends one e-mail to the default recipient, and to chat channels with the new "A vulnerability is overdue or an accepted risk ended" alert, for findings that just became overdue and accepted risks that just ended; each is sent once, and the alert can be switched off in the same dialog. A finding that one scan misses keeps its count for 30 days. On the first start after this update, actively exploited findings that were already e-mailed keep that older date, so some may show as overdue (and be alerted) right away; all other findings count from the first day after the update. Restoring a backup from before this update starts the counts again. The tiles are filters: click **Overdue** or **Due within 7 days** to see only those findings (By vulnerability, unfolded with their hosts), **Accepted** or **Not affected** to open that tab; click again to see everything.
- **Decisions on vulnerabilities (Pro):** an admin can now record what was decided about a finding (one vulnerability on one host), with "Decide…" next to it on the Vulnerabilities page. **Accept the risk until a date** (at most 12 months; the finding opens again the day after) or mark it **Not affected** (a false positive, for example a distribution that fixed it without changing the version number; it opens again if the server reveals a different version). A reason is always required, and the admin's username and the date are kept and logged. New tabs **Open / Accepted / Not affected** list them, with Edit and Reopen. A decision whose finding the latest scan no longer shows leaves the tabs at once; it is kept for 30 days (so it applies again if one scan just missed the finding) and then deleted. Decided findings no longer count on the page, the dashboard tile or the Vulnerabilities column. Decisions are included in backups and removed when a hostname is deleted. New endpoints `GET`/`PUT /api/vulnerabilities/decisions` and `DELETE /api/vulnerabilities/decisions/:hostname/:cve`.
- **Vulnerabilities by vulnerability (Pro):** the Vulnerabilities page has a second view, "By vulnerability", next to "By host". Each vulnerability is listed once with the software it affects, how many hosts have it, its severity and whether it is actively exploited. Unfold it for the description, the version that fixes it, a link to NVD and its hosts (each opens its latest report). Filter by likelihood and severity (a severity with nothing under the chosen likelihood is greyed out) or search for a CVE, product or host. The chosen view is remembered in the browser. New endpoint `GET /api/vulnerabilities/by-cve`.
- **Ring gauges on Statistics:** three rings at the top show at a glance the share of hosts graded A- or better, the share of certificates with more than 30 days left (with how many have expired or end within 30 days), and the share of scans that succeeded in the last 7 days (with how many did not finish). Watchfall now notes each finished scan for this and keeps the notes for 30 days, so the scans ring fills its 7 days from the update on. `GET /api/statistics` has the new fields `certHealth` and `scanOutcomes`.
- **The page stays after a reload:** reloading the browser on e.g. Statistics opens Statistics again (the page is kept in the address, such as `#statistics`). Clicking the logo opens the Dashboard.
- **Statistics lists:** "Grades that got worse" and "Grades that got better" show 5 rows at a time and scroll for the rest (up to the newest 100). "Top Scanned Hostnames" is now "Top 5 Scanned Hostnames".

### Changed
- **Chat notifications:** the channel type buttons (Discord, Slack, Microsoft Teams, General webhook) now show only the name; the user guide explains each type.
- **A more modern look for grades:** every grade box (host list, dashboard, Statistics, reports and the Grading system page) now has one shared style: rounded, with a soft gradient of the grade colour and a light glow. The bars of the grade distribution chart are rounded and glow too, a little more when you point at one. The score scale on the Grading system page is made of rounded segments, and "What the grades mean" now also explains NO TLS. On Statistics, "Score over time" is now a smooth line with a soft fill below it, and the grade bars glow in their colour ("NO TLS" stays on one line). The certificate day bars and score bars brighten towards their end and glow softly. The report's grade ring has the same look now: it brightens towards the grade colour and glows softly. Exported HTML reports show the glowing ring, NO TLS badge and bars too, and report e-mails a glowing grade badge and bars in mail apps that support it (Outlook shows the plain colours). Printed pages keep plain colours.
- **Licence terms version 1.1:** the terms now describe the Pro plans by number of hostnames, upgrades (pay only the difference) and downgrades (at renewal). Administrators are asked to accept the new version once after updating.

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
