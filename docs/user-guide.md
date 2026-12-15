# Watchfall user guide

This guide explains what each page in Watchfall does and how to use it. For installing and updating Watchfall, see [install-docker.md](install-docker.md) or [install-podman.md](install-podman.md). For build pipelines, see [api.md](api.md).

Features marked **(Pro)** need a Pro licence. In the Free edition those pages show a short note instead. Settings and data are kept, so everything works again when a licence is added.

- [Users and roles](#users-and-roles)
- [Dashboard](#dashboard)
- [Reports](#reports)
- [Cert Monitor](#cert-monitor)
- [Discovery (Pro)](#discovery-pro)
- [Vulnerabilities (Pro)](#vulnerabilities-pro)
- [Scheduled scans (Pro)](#scheduled-scans-pro)
- [Statistics (Pro)](#statistics-pro)
- [Grading system](#grading-system)
- [Settings](#settings)
- [Chat notifications (Pro)](#chat-notifications-pro)

## Users and roles

Watchfall has two roles:

- **User:** can scan, read reports, manage their own schedules, see statistics and the Vulnerabilities page, and change their own password and display settings.
- **Admin:** can do everything a user can, plus manage users, delete hostnames, change the shared settings (e-mail, scanner, security, reports, logo, chat notifications, licence), make backups, manage Discovery, and decide on vulnerability findings and their deadlines.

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

**Likelihood:** the chance that attackers use a vulnerability in the next 30 days, for example "Likelihood 94%". It comes from [EPSS by FIRST.org](https://www.first.org/epss/) and is updated every day with the vulnerability list. From 10% the label is highlighted: few vulnerabilities ever get that high, so these are worth fixing first even when they are not (yet) known to be exploited. In **By vulnerability**, choose **Most likely first** (the default: actively exploited ones first, then by likelihood) or **By score**. The likelihood is shown once the list in use has it; until the first list with likelihoods arrives, the labels and the order choice are not shown.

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
   - A certificate expires soon (warning and critical, using each Cert Monitor's days)
   - New actively exploited vulnerability
   - A vulnerability is overdue or an accepted risk ended (once a day at 08:00)
   - Discovery found new names
   - A schedule round finished
   - A scan failed
5. **Save channel**, then use **Send test message** to check it.

A channel posts at most 30 messages an hour; more alerts are joined into one message. A failed message is tried again 3 times over 10 minutes, then shown on the channel and in Logs. Webhook links are not included in backups: after a restore, paste each link again.
