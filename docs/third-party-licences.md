# Third-party software and licences

Watchfall's own code is proprietary, commercial software (see the licence of the Watchfall distribution). The published container images also contain other people's software, summarised here with their licences.

**The exact list is inside each image:** `/usr/share/doc/watchfall/THIRD-PARTY-NOTICES.md` names every component with its version, licence and source link, and `/usr/share/doc/watchfall/licenses/` holds the full licence texts. The list is generated from the image when it is built, and the build fails if a licence text is missing. How to read it: see [gpl-source-offer.md](gpl-source-offer.md).

## Overview

| Component | Where | Licence | Notes |
|---|---|---|---|
| testssl.sh 3.2 | scanner image (`/home/testssl`) | **GPL-2.0** | Separate program; Watchfall starts it as a command and reads its report files. Source: https://github.com/testssl/testssl.sh |
| OpenSSL 1.0.2 "bad" build (`openssl.Linux.x86_64`) | scanner image, x86-64 only | OpenSSL / SSLeay licence | Bundled by testssl.sh to test old ciphers; not used on arm64. Source: https://github.com/testssl/openssl-1.0.2.bad |
| Node.js 26 | app and scanner images | MIT (plus licences of its bundled components, in Node's own `LICENSE`) | From the official `node:26-alpine` image. |
| Alpine Linux packages | both images | mixed: GPL-2.0, GPL-3.0 (bash, coreutils, readline in the scanner image), LGPL-2.1, LGPL-3.0, MIT, BSD, Apache-2.0, MPL-2.0, … | Source for every package: https://gitlab.alpinelinux.org/alpine/aports at the commit named in the image's list. |
| npm packages | app image (`/app/node_modules`) | MIT, ISC, BSD-2-Clause, BSD-3-Clause, Apache-2.0, MIT-0, Zlib (part of `pako`'s "MIT AND Zlib") | All permissive. |
| Mona Sans, JetBrains Mono (fonts) | app image (`public/fonts/`, and the fixed-weight files of the `@fontsource/mona-sans` and `@fontsource/jetbrains-mono` npm packages embedded in Compliance PDF reports) | SIL Open Font License 1.1 | Licence files ship next to the fonts and in the npm packages. The OFL allows embedding the fonts in documents. |
| PostgreSQL 16 | `postgres:16-alpine`, pulled by the customer from Docker Hub's official image | PostgreSQL licence | Not part of Watchfall's images. |
| NVD vulnerability data (CVE API 2.0) | vulnerability list (`lib/vuln-data/vuln-list.json`, Pro "Vulnerabilities") | US government data, public domain in the US (NVD terms of use) | Required notice, shown on the About page and in the API docs: "This product uses data from the NVD API but is not endorsed or certified by the NVD." Source: https://nvd.nist.gov/developers/terms-of-use. See [vulnerability-list.md](vulnerability-list.md). |
| CISA Known Exploited Vulnerabilities (KEV) catalog | same vulnerability list (`kev`, `kevDateAdded`) | CC0 1.0 per the catalog's data page (to be confirmed, see below) | Credited on the About page ("Known exploited vulnerabilities: CISA KEV catalog."). Source: https://www.cisa.gov/known-exploited-vulnerabilities-catalog |
| EPSS (Exploit Prediction Scoring System) by FIRST.org | the v2 vulnerability list (`epss`, `sources.epss.scoreDate`), fetched by the daily list Action from `api.first.org` | Free to use for anyone, also in products; FIRST asks for appropriate attribution where possible (EPSS FAQ; owner OK 2026-12-15) | Credited on the About page ("Exploit likelihood: EPSS by FIRST.org."), in the Vulnerabilities page legend (with a link to https://www.first.org/epss/), in the likelihood label's tooltip and in the user guide. Source: https://www.first.org/epss/ |

**Vulnerability data (for the lawyer to check):** what is certain: NVD data is produced by NIST, a US government agency, and the NVD terms of use ask products that use the NVD API to show the notice above; Watchfall shows it and does not use the NVD name to suggest endorsement. To check: (1) whether the NVD data, which includes CVE descriptions written by CVE Numbering Authorities, may be redistributed commercially worldwide without further terms (the CVE List itself is published under the CVE Program's terms of use); (2) whether the CISA KEV catalog is published under CC0 1.0 (as stated on its GitHub/data page) or only as US public domain, and whether any attribution is required; (3) whether the CVSS scores (FIRST's CVSS specification) need their own credit.

**Licence texts:** the standard texts in `docs/public/licenses/` come from the SPDX licence list, version 3.27.0 (https://github.com/spdx/license-list-data). When a new component brings a licence without a text there, the image build stops and names it; add the text from the same SPDX version.

**npm note:** `@scarf/scarf` (pulled in by `swagger-ui-dist`) reports installs only from an npm install script. Watchfall always installs with install scripts disabled (`--ignore-scripts`, in the Dockerfile and `scripts/npm-install.sh`), so it never runs.

## What this means (summary, not legal advice)

- **Watchfall's own code does not become GPL.** The GPL programs (testssl.sh, bash, coreutils, busybox, …) are separate programs in the same image ("aggregation"); Watchfall runs testssl.sh as a command and talks to nothing inside it.
- **Handing out the images is distributing GPL software.** Recipients get the licence texts inside the images, a link to the exact source of every component, a **source bundle attached to each release** (`watchfall-<version>-gpl-source.tar.gz`: Alpine's recipe and checksum-verified sources for every GPL/LGPL package, and testssl.sh as found in the image), and a written offer for the source (3 years): see [gpl-source-offer.md](gpl-source-offer.md). We host that source ourselves, as GPL-3.0 needs equivalent download access (owner's choice 2026-11-24, replacing the links-only choice of 2026-11-15; built by `scripts/source-bundle.sh`, see [releasing.md](releasing.md)).
- **OpenSSL 1.0.2 acknowledgements:** the OpenSSL/SSLeay licence requires them; they are in each image's `THIRD-PARTY-NOTICES.md` and in `gpl-source-offer.md`.
