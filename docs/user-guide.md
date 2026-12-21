# Watchfall user guide

This guide explains what each page in Watchfall does and how to use it. For installing and updating Watchfall, see [install-docker.md](install-docker.md) or [install-podman.md](install-podman.md). For build pipelines, see [api.md](api.md).

Features marked **(Pro)** need a Pro licence. In the Free edition those pages show a short note instead. Settings and data are kept, so everything works again when a licence is added.

- [Users and roles](#users-and-roles)
- [Dashboard](#dashboard)
- [Reports](#reports)
- [Cert Monitor](#cert-monitor)
- [Discovery (Pro)](#discovery-pro)
- [Vulnerabilities (Pro)](#vulnerabilities-pro)
- [Compliance (Pro)](#compliance-pro)
- [Scheduled scans (Pro)](#scheduled-scans-pro)
- [Statistics (Pro)](#statistics-pro)
- [Grading system](#grading-system)
- [Settings](#settings)
- [Chat notifications (Pro)](#chat-notifications-pro)

## Users and roles

Watchfall has two roles:

- **User:** can scan, read reports, manage their own schedules, see statistics and the Vulnerabilities page, and change their own password and display settings.
- **Admin:** can do everything a user can, plus manage users, delete hostnames, change the shared settings (e-mail, scanner, security, reports, logo, chat notifications, licence), make backups, manage Discovery, decide on vulnerability findings and their deadlines, and choose compliance checklists and alerts.

The Free edition allows 1 admin and 1 user. Pro has no limit.

Only scan servers you own or have permission to test. A scan makes many connections over a few minutes, and a firewall or security team may notice it.

## Dashboard

The Dashboard is the start page. It shows:

- **The scan box** at the top: enter one or more hostnames, separated by commas, and start a scan. Watchfall scans port 443.
- **Summary tiles and charts:** how many hosts you have, the grade distribution and the certificates that expire soon.
- **Running scans:** scans in progress. Scans over the simultaneous limit wait in a queue and start by themselves.
- **Hostnames:** every scanned host with its latest grade. Open a host to see its report, scan it again or (admins) delete it.

The Free edition keeps up to 5 hostnames at a time. Pro has a limit set by your licence.

## Reports

A report shows the result of one scan: the grade and why, the score parts, the certificate, the TLS protocols the server offers, and the findings (for example about ciphers and known TLS flaws). With Pro, the report also shows the software the server reveals (for example Apache or PHP versions) and its known vulnerabilities.

From a report you can:

- **Pick an older report** of the same host in the **Report** list.
- **Export → Email:** send it by e-mail. Users can send to registered users and the default recipient. Admins can send to any address.
- **Export → HTML:** download it as a file.
- **Scan again** to get a fresh result.

Each hostname keeps its latest reports. The number is set under Settings → Reports.

## Cert Monitor

Cert Monitor warns you before a certificate expires.

1. Click **+ Add Host**, then pick a scanned hostname or type any other. **Add several** adds many at once.
2. Set the **Warning** and **Critical** days (25 and 10 by default).
3. Optional: enter alert e-mail addresses. Without them, alerts go to the default recipient under Settings → Email.

Watchfall checks every monitor once a day at 08:00 server time. While a certificate is within the warning or critical days, it sends an e-mail every day. An expired certificate shows on the Dashboard but gets no e-mail.

With more than 5 monitors, a search field appears next to **+ Add Host**. Type part of a hostname, certificate name or issuer to show only the monitors that match.

The Free edition allows 5 monitors. Pro has no limit.

## Discovery (Pro)

Discovery finds hostnames under your domains that Watchfall does not scan yet, so forgotten sites get checked too. It looks once a day. Admins set it up; everyone can see the results.

1. Click **Add root domain** and enter a domain you own, such as `example.com`.
2. Choose where to look:
   - **Public sources:** public certificate logs, names in your scanned certificates and common names. Watchfall sends only the domain name to the certificate log search (crt.sh).
   - **Read all names from my DNS provider:** for Cloudflare, a read-only API token with only *Zone → DNS → Read* for that domain. The token is stored encrypted and never shown again.
3. Choose what happens with new names:
   - **Let me choose:** new names appear in the Found list and you tick the ones to add.
   - **Add automatically:** new names go straight into your hostname list, up to 50 a day per root domain. Names hosted elsewhere (for example a shop or mail provider) are never added automatically.
4. Optional: an e-mail when new names are found.

**Other DNS providers:** after adding the root domain, use its **Paste names** button. Copy everything from the provider's DNS page and paste it; a DNS export file works too. Watchfall picks out the names under the domain.

Every name found is checked in DNS, and the hosts are not contacted while looking. Names you add, or that are added automatically, are then scanned like any other hostname.

### New certificates

Every certificate for a name under your domain is listed in the public certificate logs. Discovery already reads those logs once a day, so Watchfall can tell you when a certificate is made that you may not know about: a sign that someone else got one for your domain, or that a team set up a site without telling you. It sends no extra requests for this.

Open a root domain's **Certificates issued** tab to see the certificates of the last 90 days, newest first. Each one shows when it appeared in the logs, its names, the issuer and why it is flagged:

- **New issuer:** a certificate authority your domain has not used in the last 12 months (a certificate from it that is still valid counts as use, so a yearly renewal is not flagged).
- **New name:** a name that was never in an earlier certificate.
- **New wildcard:** a wildcard name, such as `*.example.com`, that is new.
- **Renewal:** none of these; this is normal.

The list always shows every certificate; the alert setting below only decides which ones send an alert. Tick **Show only the ones to review** to hide the rest. Each certificate's options button (⋯) has **Details** and **Monitor**. **Details** shows the dates the certificate is valid, all its names and a link to its entry on crt.sh (a free public service that is often busy). **Monitor** opens **Add Cert Monitor** with the certificate's names ticked, to be warned before it expires (wildcard names cannot be monitored; a certificate whose names all have a monitor shows **Monitored**).

If you or your provider ordered a flagged certificate, an admin clicks **This is expected**. If it was flagged for its issuer, that issuer becomes expected for the domain and is not flagged again. The domain's **Edit** form lists the expected issuers: the ones you marked (with **Remove**, to be alerted about that issuer again) and the ones learned from the last 12 months. If you did not order it, check with whoever runs the site, or with your certificate provider.

Under **Edit → Alert on new certificates**, choose:

- **Only unusual** (the default): an alert for a new issuer, new name or new wildcard.
- **All new certificates:** renewals too.
- **Off:** the list still fills, without alerts.

Alerts go by the root domain's e-mail when it is on, in the Watchfall e-mail design, and to chat channels that chose **Unusual new certificate**. The first time Watchfall reads a domain's certificates (after the update, or for a new root domain), it only learns what is normal: certificates that already exist are never alerted or marked for review. A certificate that names only the root domain itself (`example.com` and nothing under it) is not found by the log search. Certificates show up in the logs within hours, and Watchfall checks once a day, so an alert can come up to about a day after a certificate was made. This needs the public sources on.

## Vulnerabilities (Pro)

Many servers say which software and version they run, for example `Server: Apache/2.4.49`. Watchfall recognises Apache HTTP Server, Apache Tomcat, nginx, Microsoft IIS, PHP and OpenSSL, and compares the versions with a list of known vulnerabilities. The list combines NVD and CISA's catalogue of known exploited vulnerabilities (KEV). Watchfall uses the replies the scan already gets and sends no extra traffic. Findings never change the TLS grade.

A finding means "possibly affected", not proof. Linux distributions often fix problems without changing the version number, so check your vendor's security notices.

### The page

- **Tiles:** open findings, overdue, due within 7 days, accepted (with the date the next acceptance ends) and not affected. Click a tile to filter: **Overdue** and **Due within 7 days** show only those findings, in the By vulnerability view, unfolded with their hosts; **Accepted** and **Not affected** open their tab. Click the tile again, or **Show all**, to see every open finding.
- **By host:** every host by risk, with its software, versions and top vulnerabilities.
- **By vulnerability:** each vulnerability once, with the hosts it affects and the version that fixes it.
- **Tabs:** Open, Accepted and Not affected.
- **Labels:** how long a finding has been open and its deadline, for example "Open 12 days · 5 days overdue" (red) or "Open 3 days · 4 days left" (yellow in its last 7 days, the due day included).

**Actively exploited** means attackers are known to use the vulnerability. Fix these first. **Version hidden** means the server names the software but hides the version, so it cannot be checked.

**Likelihood:** the chance that attackers use a vulnerability in the next 30 days, for example "Likelihood 94%" (the highest values read "over 99%": it is a chance, never a certainty). It comes from [EPSS by FIRST.org](https://www.first.org/epss/) and is updated every day with the vulnerability list. From 10% the label is highlighted: few vulnerabilities ever get that high, so these are worth fixing first even when they are not (yet) known to be exploited. In **By vulnerability**, choose **Most likely first** (the default: actively exploited ones first, then by likelihood) or **By score**. The likelihood is shown once the list in use has it; until the first list with likelihoods arrives, the labels and the order choice are not shown.

**Hide your versions:** when a server shows its versions, the report's software card has a tip with the settings that hide them, and so does the host's card on this page when it has findings:

| Software | Setting |
|---|---|
| Apache HTTP Server | `ServerTokens Prod` and `ServerSignature Off` (also hides the OpenSSL version) |
| nginx | `server_tokens off` |
| PHP | `expose_php = Off` in php.ini |
| Microsoft IIS 10 or newer | `removeServerHeader="true"` under request filtering |
| Apache Tomcat | `xpoweredBy="false"` and a server name without a version on the Connector |

Attackers use version numbers to pick known holes, so hiding them helps, but it doesn't fix a vulnerability: keep updating. Once the versions are hidden, Watchfall can no longer check them and shows **Version hidden**.

### Decisions on a finding (admins)

Click **Decide…** on a finding and choose:

- **Accept risk until a date:** at most 12 months ahead. The finding is open again the day after, with an alert when the deadline alert is on.
- **Not affected:** for a false positive, for example when your vendor has backported the fix. If the server later reports a different version, the finding is checked again.

Both need a reason. Watchfall stores who decided and when, and writes it to the log. Decided findings leave the open counts on the page and on the Dashboard. On the Accepted and Not affected tabs, admins can **Edit** or **Reopen** a decision. Users can see the decisions but not change them.

When the latest scan no longer shows a finding (for example after an update), its decision leaves the tabs at once. It is kept in the background for 30 days, so if one scan simply missed the version, the decision applies again. After 30 days without the finding, the decision is deleted.

### Deadlines (admins)

Click **Deadlines** to set how many days a finding may stay open, counted from the day Watchfall first saw it:

| Kind | Default |
|---|---|
| Actively exploited | 7 days |
| Critical | 7 days |
| High | 30 days |
| Medium | 90 days |
| Low or unknown | 180 days |

Each can be 1 to 365 days. Accepted and not-affected findings have no deadline. If a finding is missing from one scan (for example because the server hid its version once), it keeps its count for 30 days.

**Use the "Actively exploited" deadline when the likelihood is over 10%** (off by default; the percent can be 1 to 100): findings that attackers are likely to use get the shorter deadline of actively exploited ones (never a longer one than their own). When you switch it on, some findings may become overdue at once and be alerted. The likelihood changes every day, so the deadline can too: a finding whose likelihood rises above the percent can become overdue at once, and it returns to its normal deadline when the likelihood falls again. A finding that changes deadline this way can be alerted again for its new deadline.

With the **alert** switched on (the default), Watchfall checks once a day at 08:00 server time. It sends one e-mail to the default recipient listing findings that just went overdue and acceptances that just ended. Each finding is reported once. Chat channels can get the same alert (see [Chat notifications](#chat-notifications-pro)).

### Alerts and the list

- **New actively exploited finding:** an e-mail to the default recipient after a scan, once per vulnerability and host. Switch it off under Settings → Vulnerability list.
- **The list itself:** a copy comes with every Watchfall version. Admins can switch on a daily download from GitHub under Settings → Vulnerability list. Every list is signed and checked before it is used. The download sends only the Watchfall version.

Hiding version numbers in response headers is good practice, but it does not fix a vulnerability. Update the software, or confirm with your vendor that the fix is included.

## Compliance (Pro)

The Compliance page checks each host's latest scan against a checklist. It needs no extra scanning: scan a host again to see a fix reflected.

The checklists are based on Mozilla's server-side TLS guidelines and the TLS parts of PCI DSS:

| Item | Mozilla Intermediate | Mozilla Modern | PCI DSS |
|---|---|---|---|
| TLS 1.0 and 1.1 are off (SSL too) | ✓ | ✓ | ✓ |
| TLS 1.2 or newer is on | ✓ | | ✓ |
| TLS 1.3 is on | | ✓ | |
| Only TLS 1.3 (TLS 1.2 is off) | | ✓ | |
| No weak ciphers (NULL, anonymous, export, DES, RC4, 3DES, IDEA) | ✓ | ✓ | ✓ |
| No old CBC ciphers (part of "No weak ciphers") | ✓ | ✓ | |
| Forward secrecy on every cipher | ✓ | ✓ | |
| HSTS is set, with a max-age of at least 180 days | ✓ | ✓ | |
| Certificate valid, more than 30 days left | ✓ | ✓ | ✓ |
| Strong key (RSA 2048 or more, ECDSA 256 or more) | ✓ | ✓ | ✓ |
| Certificate chain complete | ✓ | ✓ | ✓ |
| No known TLS vulnerabilities (Heartbleed, ROBOT and the rest) | ✓ | ✓ | ✓ |

The Mozilla checklists follow Mozilla's cipher rules strictly: only AES-GCM and ChaCha20 ciphers with forward secrecy. Many servers that grade A still offer a few older ciphers, so expect some hosts to fail "No weak ciphers" or "Forward secrecy" at first; the hint says which ciphers to remove. PCI DSS allows them.

- **Tiles:** how many hosts were checked, passed and failed, how many have **No result** (no TLS result, no text log, or a check that is incomplete), and the item that fails on most hosts.
- **Hosts:** each host's grade, checklist and result: **Pass**, for example **2 of 9 failed**, **Check incomplete** (the report lacked a result, so the host does not pass), **No TLS result** (the scan ran but could not make a TLS connection, for example to a server that only offers very old ciphers; the full report shows why) or **Not checked yet** (the latest scan has no text log). Type part of a hostname in the filter box to show only matching hosts; **Show only failing** hides the rest. Click a host name to open its latest report. **Show** opens the host's checklist below the table; **Hide ✕** on that box closes it again. The **ⓘ** next to a checklist choice says what each checklist checks.
- **Show** lists every item with ✓ or ✗, what was found and how to fix it. HSTS applies only to web servers; on other services it is marked "does not apply" and not counted.
- **On the dashboard:** a host that fails its checklist gets a small red **✕ Compliance** mark after its name in the Hostnames table. Point at it to see, for example, "Fails 2 of 9 checks (Mozilla Intermediate)"; click it to open the Compliance page with that host's checks shown. Hosts that pass, show **Check incomplete**, **No TLS result** or **Not checked yet** get no mark.
- **Default checklist** (admins): the checklist every host uses unless it has its own. In a host's **Show** view, admins can choose **Checklist for this host**, or **Use the default** again.
- **Checklists** (admins): your own checklists, for example for a customer or an auditor with their own rules. **Copy** a built-in checklist or click **New checklist**, then choose:
  - which checks count;
  - how many days the certificate must have left (1 to 365);
  - **Cipher rules**: **Strict (Mozilla)** fails old CBC ciphers and ciphers without forward secrecy; **Lenient (PCI DSS)** fails only clearly weak ciphers;
  - **Lowest grade allowed** (optional), for example "At least A": a lower grade fails.

  Your own checklists appear in the default and per-host choices. Built-in checklists cannot be changed. Deleting one of your own moves the hosts that used it back to the default checklist (and the default back to Mozilla Intermediate if it was the default). You can have up to 20, and they are included in backups.
- **Alerts:** after every scan, Watchfall checks the new result against the host's checklist and tells you when a host **stops passing**, that is, when it passed before and now fails.
  - **E-mail when a host stops passing its checklist** (on by default) sends an e-mail to the **default recipient** set under Settings → Email. It names the checks that failed and how to fix them.
  - **Also e-mail when it passes again** (off by default) also e-mails you when a failing host passes again.
  - **Chat:** tick **A host stopped passing its checklist** for a channel under Settings → Chat notifications. Tick **A host passes its checklist again** too if the channel should also hear when a host passes again (off by default; the e-mail switches don't affect chat).

  Only admins can change the switches. If e-mail is not set up, the page says so and no alert e-mails are sent. A host's first check, a scan with **No TLS result** or **Check incomplete**, and choosing or editing a checklist never send an alert; the next scan under the same checklist is compared. A host's last result is kept even when no scans run for a while (for example after a restore), so the next scan is compared with it. At most 20 alert e-mails are sent per hour.
- **Export** (everyone): downloads what the table shows. If the filter or **Show only failing** is on, only those hosts are exported.
  - **PDF report**: a report in Watchfall's dark design, for an audit folder or a customer. Page 1 is a summary: the pass rate, the totals and the checks that fail on most hosts, each with how to fix it. Then come all hosts, worst first, one line each, and each failing host's failed checks as a short table of what was found and how to fix it. Times are in your browser's time zone. A very large report lists at most 1,000 hosts and the failed checks of at most 200 of them, and says how many more there are.
  - **CSV (spreadsheet)**: one row per host and check (host, checklist, the host's result, grade, scan time in UTC, check, result, detail and how to fix it), to sort and filter in a spreadsheet. It has every exported host, with no limit.
- **Export → Choose hosts…:** tick boxes appear in the table. Tick the hosts you want, then click **Export PDF** or **Export CSV** in the bar above the table. Your ticks stay while you change the filter, so you can collect hosts from several searches. **Cancel** hides the boxes again.
- **One host:** open a host's details and use its own **Export** button. The file name includes the host.

A pass means these checks passed on the latest scan. It is a helpful check, not a certification.

## Scheduled scans (Pro)

Schedules scan hosts for you: once, hourly, daily, weekly or monthly. Click **+ New Schedule**, choose what to scan, when, and who gets an e-mail.

- **One hostname:** optionally e-mail the result, always or only when the grade is at or below a chosen grade.
- **Several hostnames or all hostnames:** runs as a round, at most once a day. "All hostnames" includes hosts added later. A round covers at most 500 hosts. Optionally send one summary e-mail per round: after every round, when a host is at or below a grade, or when a host got worse or a scan failed.

Users manage their own schedules. Admins see and manage everyone's.

## Statistics (Pro)

Statistics show the grade distribution, grades that got worse or better, score over time, hosts not scanned lately, expiring certificates, failed scans, the most scanned hosts and the software your hosts reveal. Statistics are recorded after every scan, also in Free, so the history is there when you add a licence.

Admins can switch on a weekly summary e-mail under Settings → Reports.

## Grading system

The grade is the one testssl.sh calculates, following the SSL Labs server rating guide:

- **Score** = protocol support × 30% + key exchange × 30% + cipher strength × 40%.
- **Caps** can lower the grade whatever the score. For example, offering TLS 1.0 or 1.1 caps it at B, and offering SSLv2 caps it at F. The report lists the reasons.
- **M** (name mismatch) and **T** (not trusted, for example self-signed or expired) replace the letter.
- **NO TLS** means Watchfall reached the host on port 443 but could not set up a secure connection with it.

The Grading system page in Watchfall shows the full scale.

## Settings

Settings apply to all users. Pages marked "admin" can only be changed by admins. Use the search box at the top to find a setting.

- **Date & time, Appearance:** date and time formats, site title and subtitle. The logo can only be changed by admins.
- **Reports (admin):** reports kept per hostname, and the weekly statistics e-mail (Pro).
- **Scanner (admin):** simultaneous scans (Pro), recent scans shown, and **allowed internal networks**. Private and internal addresses are blocked unless listed here. Some addresses, such as localhost, always stay blocked.
- **Vulnerability list (admin, Pro):** the list in use, the daily download, and the e-mail for new actively exploited findings.
- **Email (admin):** the SMTP server, the From address and the **default recipient**, which gets most alerts. Gmail needs an app password; Microsoft 365 needs authenticated SMTP switched on for the mailbox. Use **Send test email** to check it.
- **Chat notifications (admin, Pro):** see below.
- **Users (admin):** create users, set roles and e-mail addresses, and reset passwords. A user without an e-mail address cannot reset their own password from the login page.
- **Two-factor login, Password rules (admin):** require 2FA for everyone and set password rules. Everyone can set up their own 2FA from the account menu.
- **API access (admin, Pro):** switch the REST API on or off and manage the API keys for build pipelines. A key is shown once, when it is created. See [api.md](api.md).
- **Backup (admin):** download one encrypted file with all users, settings, schedules, monitors, statistics, the licence and reports, or restore one. The server configuration is not included, so keep a copy of it separately. Keep the file and its passphrase in separate places; the passphrase cannot be recovered. A restore replaces all data, and everyone must sign in again.
- **Updates (admin):** check GitHub once a day for a newer Watchfall release (off by default).
- **Logs (admin):** application events, warnings and errors.
- **Licence (admin):** the edition, the installation ID, and buying, renewing or installing a licence.

## Chat notifications (Pro)

Watchfall can post its alerts to chat channels as well as (not instead of) the e-mails. Go to **Settings → Chat notifications → Add channel**.

1. **Choose the type** and get its webhook link:
   - **Discord:** a channel's webhook. In Discord: Channel settings → Integrations → Webhooks → New webhook → Copy webhook URL.
   - **Slack:** an incoming webhook. Create a Slack app with Incoming Webhooks and copy its webhook URL (`https://hooks.slack.com/…`).
   - **Microsoft Teams:** a Workflows webhook. In Teams: Workflows → "Post to a channel when a webhook request is received" → copy the link.
   - **General webhook:** any `https://` address that accepts JSON, for example a Home Assistant or n8n webhook. An internal address works only when it is in Settings → Scanner → Allowed internal networks; there `http://` is allowed too.
2. **Give the channel a name.** It is only shown in Watchfall.
3. **Paste the link.** It is stored encrypted and never shown again. When you edit a channel, leave the field empty to keep the saved link.
4. **Choose what it should send:**
   - A grade got worse, or got better
   - A host stopped passing its checklist, or passes it again (Compliance; see [Compliance](#compliance-pro))
   - A certificate expires soon (warning and critical, using each Cert Monitor's days)
   - New actively exploited vulnerability
   - A vulnerability is overdue or an accepted risk ended (once a day at 08:00)
   - Discovery found new names
   - Unusual new certificate (Discovery; follows each root domain's **Alert on new certificates**, see [New certificates](#new-certificates))
   - A schedule round finished
   - A scan failed
5. **Save channel**, then use **Send test message** to check it.

A channel posts at most 30 messages an hour; more alerts are joined into one message. A failed message is tried again 3 times over 10 minutes, then shown on the channel and in Logs. Webhook links are not included in backups: after a restore, paste each link again.
