# Watchfall API guide

Watchfall Pro has a REST API, so your build and deployment pipelines (CI/CD) can check TLS grades automatically. For example, a pipeline can scan a website after each deployment and stop if the grade drops below A.

This guide covers the three pipeline endpoints. Every endpoint, with request and response details, is in the interactive documentation of your own installation: `https://<your-watchfall>/api/docs` (the machine-readable OpenAPI file is at `/api/openapi.json`).

## Before you start

- **Edition:** the API is part of **Watchfall Pro**. In the Free edition the pipeline endpoints and the API documentation answer `503`.
- **On or off:** in Pro the API is on unless an admin switched it off under **Settings → API access → Enable REST API**. While it is off, the API answers `503 "API access is currently disabled by the administrator"`; the dashboard keeps working.
- **A user for the pipeline:** create a separate **regular user** (not an admin) under **Users**, for example `ci-pipeline`, with a long random password and **without two-factor authentication**, and store its name and password in your pipeline's secret store. A regular user can start scans and read reports, which is all a pipeline needs. Sign in as that user once in the browser: if Watchfall asks for a new password (a temporary one set by an admin), set the final one there, because the API refuses accounts that still have to change their password.
- **Two-factor authentication:** the API sign-in cannot answer a 2FA code. If **Settings → Security → Require 2FA for all users** is ticked, a pipeline account cannot use the API.
- **Reachable address:** the pipeline must be able to reach your Watchfall over the network. Use HTTPS when it travels over the internet (see the [install guide](install-docker.md#https--reverse-proxy)).

## Sign in

The API uses the same sign-in as the dashboard. Sign in once per pipeline run and send the token you get back with every request. Building the request with `jq` keeps any special characters in the password intact:

```bash
WF=https://watchfall.example.com
TOKEN=$(jq -n --arg u "$WF_USER" --arg p "$WF_PASSWORD" '{username: $u, password: $p}' \
  | curl -sSf -X POST "$WF/api/auth/login" -H "Content-Type: application/json" -d @- \
  | jq -er '.token')
```

Then add `-H "Authorization: Bearer $TOKEN"` to each call. The token is valid for 7 days, but a fresh sign-in per run is simplest. After repeated wrong passwords, sign-in is blocked for a while (`429`), as on the sign-in page.

## The pipeline endpoints

### Start a scan: `POST /api/scan/trigger`

```bash
curl -sS -X POST "$WF/api/scan/trigger" \
  -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
  -d '{"hostname":"www.example.com","severity":"MEDIUM"}'
```

- `hostname`: the host to scan (the same rules as in the dashboard; internal addresses only if an admin allowed their network under **Settings → Scanner → Allowed internal networks**).
- `severity`: the lowest finding level the report keeps: `LOW`, `MEDIUM`, `HIGH` or `CRITICAL`.
- Watchfall answers `202` with the scan, including its `scanId` and `"status": "running"`. If a scan of that host is already running (for example a scheduled one), it answers `409`, and the answer contains that scan under `scan`, so your pipeline can simply wait for it.

A scan usually takes one to a few minutes. Poll the scan list until its status is no longer `running`:

```bash
curl -sSf "$WF/api/scans" -H "Authorization: Bearer $TOKEN" \
  | jq -r --arg id "$SCAN_ID" '.scans[] | select(.scanId == $id) | .status'
```

Then the status is `completed`, `failed` or `cancelled`. While a scan waits for a free slot it stays `running`.

### Read the grade: `GET /api/grade/<hostname>`

```bash
curl -sSf "$WF/api/grade/www.example.com" -H "Authorization: Bearer $TOKEN"
```

```json
{ "hostname": "www.example.com", "grade": "A+", "reportId": "…", "scannedAt": "2026-11-27T08:00:00.000Z" }
```

The grade of the most recent report for that host. `404` if the host has never been scanned. Grades from best to worst: `A+`, `A`, `A-`, `B`, `C`, `D`, `E`, `F`; `T` (certificate not trusted) and `M` (certificate name does not match) count as worse than `F`. `N/A` means no grade could be read from the report.

### Read the findings: `GET /api/report/<hostname>/severity/<level>`

```bash
curl -sSf "$WF/api/report/www.example.com/severity/MEDIUM" -H "Authorization: Bearer $TOKEN"
```

The latest report's grade plus every finding at or above `level` (`LOW`, `MEDIUM`, `HIGH` or `CRITICAL`) in `findings`; each finding has `id`, `severity` and `finding`. Useful to print the reasons when a pipeline fails.

## Example: fail the build below A

A shell script for any CI system (needs `bash`, `curl` and `jq`). It signs in, scans, waits and fails when the grade is worse than the one you allow, printing the reason.

```bash
#!/usr/bin/env bash
set -euo pipefail
WF=https://watchfall.example.com      # your Watchfall
HOST=www.example.com                  # the site to check
MIN_GRADE=A                           # lowest grade that passes
# WF_USER and WF_PASSWORD come from your pipeline's secret store.

ORDER="A+ A A- B C D E F T M"         # best to worst
rank() { local i=0; for g in $ORDER; do [ "$g" = "$1" ] && { echo $i; return; }; i=$((i+1)); done; echo 99; }
[ "$(rank "$MIN_GRADE")" -lt 99 ] || { echo "Unknown MIN_GRADE: $MIN_GRADE"; exit 1; }

TOKEN=$(jq -n --arg u "$WF_USER" --arg p "$WF_PASSWORD" '{username: $u, password: $p}' \
  | curl -sSf -X POST "$WF/api/auth/login" -H "Content-Type: application/json" -d @- \
  | jq -er '.token')
AUTH="Authorization: Bearer $TOKEN"

# 202 = new scan; 409 = a scan of this host is already running (use that one).
SCAN_ID=$(curl -sS -X POST "$WF/api/scan/trigger" -H "$AUTH" -H "Content-Type: application/json" \
  -d "{\"hostname\":\"$HOST\",\"severity\":\"MEDIUM\"}" | jq -er '.scanId // .scan.scanId')

for _ in $(seq 1 60); do                 # wait up to 30 minutes
  STATUS=$(curl -sSf "$WF/api/scans" -H "$AUTH" \
    | jq -r --arg id "$SCAN_ID" '.scans[] | select(.scanId == $id) | .status')
  [ "$STATUS" != "running" ] && break
  sleep 30
done
[ "$STATUS" = "running" ] && { echo "Scan still running after 30 minutes"; exit 1; }
[ "$STATUS" = "completed" ] || { echo "Scan ended as: $STATUS"; exit 1; }

GRADE=$(curl -sSf "$WF/api/grade/$HOST" -H "$AUTH" | jq -r '.grade')
echo "$HOST: grade $GRADE (minimum $MIN_GRADE)"
if [ "$(rank "$GRADE")" -gt "$(rank "$MIN_GRADE")" ]; then
  curl -sSf "$WF/api/report/$HOST/severity/MEDIUM" -H "$AUTH" \
    | jq -r '.findings[] | "\(.severity) \(.id): \(.finding)"'
  exit 1
fi
```

In GitHub Actions, for example, save it as `check-tls.sh`, store `WF_USER` and `WF_PASSWORD` as repository secrets, and run it in a step like this:

```yaml
- run: bash check-tls.sh
  env:
    WF_USER: ${{ secrets.WF_USER }}
    WF_PASSWORD: ${{ secrets.WF_PASSWORD }}
```

## Answers you may see

| Status | Meaning |
|---|---|
| `400` | Invalid hostname or severity, or a host that may not be scanned (for example an internal address) |
| `401` | Not signed in, or the token expired: sign in again |
| `403` | Not allowed for this user; the account must still change its password or set up 2FA; or, for an **admin** account, new licence terms are not accepted yet (use a regular user) |
| `404` | No report for that host yet |
| `409` | A scan of that host is already running (the answer contains it) |
| `429` | Too many failed sign-ins: wait and try again |
| `503` | The API is off (Free edition, or switched off under Settings → API access) |

Only scan systems you own or are authorised to test (Watchfall Licence Terms).
