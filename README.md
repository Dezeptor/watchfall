# Watchfall

**TLS security & certificate monitoring — see weaknesses before they become failures.**

Watchfall is a self-hosted dashboard that scans your websites' TLS/SSL configuration with [testssl.sh](https://testssl.sh), grades them (A+ … F), watches certificate expiry, keeps the history and e-mails you when something needs attention. It runs on your own server with Docker Compose or rootless Podman, on Intel/AMD and 64-bit ARM (e.g. Raspberry Pi 4/5).

This repository contains everything you need to **install and run** Watchfall, plus the release notes. The images are on GitHub's container registry: [`ghcr.io/dezeptor/watchfall`](https://github.com/users/Dezeptor/packages/container/package/watchfall).

![Watchfall dashboard: hostnames with their grades, grade distribution and certificate expiry](docs/screenshots/dashboard.png)

<details>
<summary><b>More screenshots:</b> scan report, statistics, vulnerabilities</summary>

**Scan report:** the grade, the score breakdown, the certificate, the findings and the protocols.

![Watchfall scan report for one hostname with grade A+](docs/screenshots/report.png)

**Statistics (Pro):** grades across all hosts, expiring certificates and the software your hosts reveal.

![Watchfall statistics page](docs/screenshots/statistics.png)

**Vulnerabilities (Pro):** known vulnerabilities of the server software your hosts report.

![Watchfall vulnerabilities page](docs/screenshots/vulnerabilities.png)

</details>

## Editions

| | Free | Pro (yearly licence per installation) |
|---|---|---|
| Manual scans, reports, report e-mail | ✓ | ✓ |
| Certificate expiry monitors | 5 | unlimited |
| Hostnames | 5 at a time | by plan (25, 100, 250 or unlimited) |
| Users | 1 admin + 1 user | unlimited |
| Scheduled scans with e-mails | | ✓ |
| Statistics and weekly summary e-mail | | ✓ |
| Vulnerabilities: known vulnerabilities (NVD, CISA KEV) of the server software your hosts report, with e-mail alerts for actively exploited ones | | ✓ |
| CI/CD pipeline endpoints ([API guide](docs/api.md)) | | ✓ |
| Security: 2FA, password policy, login protection | ✓ | ✓ |

Pro licences are checked offline; Watchfall never contacts us. Nothing is deleted when a licence ends. Pricing and buying: [watchfall.com/pricing](https://watchfall.com/pricing), or **Settings → Licence → Buy Pro** in Watchfall.

Website: [watchfall.com](https://watchfall.com) · Contact: [contact@watchfall.com](mailto:contact@watchfall.com)

## Install

**Docker Compose in three steps:** download [`docker-compose.yml`](docker-compose.yml) into an empty folder, optionally adjust the settings at its top, and run `docker compose up -d`. Then open `http://<server>:3000` and create the admin account. No `.env` file, no passwords to make up: Watchfall creates them on the first start. Also works when pasted into Portainer, Synology Container Manager or Unraid.

- **Docker Compose (details, HTTPS, upgrades, backup):** [docs/install-docker.md](docs/install-docker.md)
- **Rootless Podman** (e.g. SteamOS / any Linux): [docs/install-podman.md](docs/install-podman.md)

Run Watchfall behind HTTPS when it is reachable by others.

## Using Watchfall

The [user guide](docs/user-guide.md) explains each page: Dashboard, reports, Cert Monitor, Discovery, Vulnerabilities (decisions and deadlines), scheduled scans, statistics, settings and chat notifications.

## API (Pro)

Check TLS grades from your build pipelines: [docs/api.md](docs/api.md) shows how to sign in, start a scan, read the grade and fail a build below a minimum grade.

## Releases and updates

See [Releases](https://github.com/Dezeptor/watchfall/releases) and [CHANGELOG.md](CHANGELOG.md). Admins can let Watchfall check for new releases once a day (Settings → Updates, off by default).

## Licence

Watchfall is commercial software: see [LICENSE.md](LICENSE.md). It includes third-party software under its own licences, including testssl.sh (GPL-2.0): see [docs/third-party-licences.md](docs/third-party-licences.md) and the [source code offer](docs/gpl-source-offer.md).

This repository holds the installation files and documentation only; Watchfall's source code is not public.
