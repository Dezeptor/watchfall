# Watchfall API guide

**Check your websites' TLS grade automatically, every time you deploy.**

With Watchfall Pro, your build pipeline (GitHub Actions, GitLab CI, Jenkins, or any other) can ask Watchfall to scan a website and **stop the deployment if the grade drops below the level you choose**, for example below A.

---

## Quick start: three steps

**1. Create an API key in Watchfall.**
Go to **Settings → API access → API keys**. Give the key a name that says where it is used, for example `GitHub Actions`, choose how long it stays valid, and click **Create API key**.
Watchfall shows the key **only once**. Copy it now.

**2. Save the key as a secret in your pipeline.**
Store it under the name `WF_API_KEY` in your pipeline's secret store. In GitHub, that is **Settings → Secrets and variables → Actions → New repository secret**.

**3. Add the script below to your pipeline.**
Change the three lines at the top: your Watchfall address, the website to check and the lowest grade you accept.

That's it. From now on, every run scans the site and fails if the grade is too low, and shows why.

---

## The script

Save this as `check-tls.sh` in your project. It needs `bash`, `curl` and `jq`, which most build machines already have.

```bash
#!/usr/bin/env bash
set -euo pipefail

# ---- Change these three lines ------------------------------------------
WF=https://watchfall.example.com      # your Watchfall address
HOST=www.example.com                  # the website to check
MIN_GRADE=A                           # lowest grade that passes
# -------------------------------------------------------------------------
# WF_API_KEY comes from your pipeline's secret store.

ORDER="A+ A A- B C D E F T M"         # grades, best to worst
rank() { local i=0; for g in $ORDER; do [ "$g" = "$1" ] && { echo $i; return; }; i=$((i+1)); done; echo 99; }
[ "$(rank "$MIN_GRADE")" -lt 99 ] || { echo "Unknown MIN_GRADE: $MIN_GRADE"; exit 1; }

AUTH="Authorization: Bearer $WF_API_KEY"

# api METHOD PATH [JSON]: calls Watchfall; BODY is the answer, CODE the HTTP status.
api() {
  local resp
  if [ $# -ge 3 ]; then
    resp=$(curl -sS -w '\n%{http_code}' -X "$1" "$WF$2" -H "$AUTH" -H "Content-Type: application/json" -d "$3")
  else
    resp=$(curl -sS -w '\n%{http_code}' -X "$1" "$WF$2" -H "$AUTH")
  fi
  CODE=${resp##*$'\n'}
  BODY=${resp%$'\n'*}
}
# need STATUS...: stops with Watchfall's message unless the answer had one of these statuses.
need() {
  local ok
  for ok in "$@"; do [ "$CODE" = "$ok" ] && return 0; done
  echo "Watchfall answered HTTP $CODE: $(jq -r '.error // empty' <<<"$BODY" 2>/dev/null || true)" >&2
  exit 1
}

# 1. Start a scan (or use the one that is already running for this site).
api POST /api/scan/trigger "$(jq -nc --arg h "$HOST" '{hostname: $h, severity: "MEDIUM"}')"
need 202 409
SCAN_ID=$(jq -er '.scanId // .scan.scanId' <<<"$BODY")

# 2. Wait until it is finished (at most 30 minutes).
for _ in $(seq 1 60); do
  api GET /api/scans
  need 200
  STATUS=$(jq -r --arg id "$SCAN_ID" '.scans[] | select(.scanId == $id) | .status' <<<"$BODY")
  [ "$STATUS" != "running" ] && break
  sleep 30
done
[ "$STATUS" = "running" ] && { echo "Scan still running after 30 minutes"; exit 1; }
[ "$STATUS" = "completed" ] || { echo "Scan ended as: $STATUS"; exit 1; }

# 3. Read the grade and compare it with the minimum.
api GET "/api/grade/$HOST"
need 200
GRADE=$(jq -r '.grade' <<<"$BODY")
echo "$HOST: grade $GRADE (minimum $MIN_GRADE)"
if [ "$(rank "$GRADE")" -gt "$(rank "$MIN_GRADE")" ]; then
  # 4. Too low: show the reasons and fail the build.
  api GET "/api/report/$HOST/severity/MEDIUM"
  need 200
  jq -r '.findings[] | "\(.severity) \(.id): \(.finding)"' <<<"$BODY"
  exit 1
fi
```

### In GitHub Actions

Add a step like this to your workflow:

```yaml
- name: Check TLS grade
  run: bash check-tls.sh
  env:
    WF_API_KEY: ${{ secrets.WF_API_KEY }}
```

Other CI systems work the same way: run `bash check-tls.sh` with `WF_API_KEY` set from their secret store.

### What the script does

1. **Starts a scan** of your website. If Watchfall is already scanning it, for example a scheduled scan, the script waits for that one instead.
2. **Waits** until the scan is finished, checking every 30 seconds. Most scans take one to a few minutes.
3. **Reads the grade** and compares it with your minimum.
4. **If the grade is too low**, it prints the findings that caused it and fails the build. Otherwise the build continues.

If Watchfall refuses a request, the script stops with Watchfall's own message, for example:
- `Watchfall answered HTTP 401: Invalid or expired API key`
- `Watchfall answered HTTP 503: API access is currently disabled by the administrator`

---

## Good to know about API keys

- **A key can only do what this guide shows:** start scans and read the scan list, grades, findings and certificate expiry. It cannot sign in to the dashboard, change settings or see anything else.
- **Shown once.** Watchfall stores only a fingerprint of the key, so nobody can display it again, not even an admin. If you lose a key, revoke it and create a new one.
- **Validity:** 90 days, 1 year or no expiry, chosen when you create the key.
- **Limits:** up to 20 keys, and up to 120 scans per hour per key.
- **Revoking** a key under **Settings → API access** stops it immediately. The list shows when each key was last used.
- **Keys belong to Watchfall, not to a person.** Deleting the admin who created a key, or making them a regular user, does **not** revoke it.
- **Backups:** restoring a backup brings back the keys it contained, including ones you revoked after it was made. Watchfall reminds you after a restore; check the key list then.
- **Pro only.** The API is part of Watchfall Pro and is on unless an admin switched it off under **Settings → API access → Enable REST API**.
- **Network:** the build machine must be able to reach your Watchfall. Use HTTPS when it goes over the internet (see the [install guide](install-docker.md#https--reverse-proxy)).

---

## If something goes wrong

| Message | What it means | What to do |
|---|---|---|
| `401` Invalid or expired API key | The key is wrong, revoked or expired | Create a new key and update the secret |
| `503` API access is currently disabled by the administrator | The API is switched off | An admin ticks **Settings → API access → Enable REST API** |
| `503` The REST API is part of Watchfall Pro | This installation runs the Free edition | Add a Pro licence under **Settings → Licence** |
| `429` Too many … | Too many wrong keys from the same address, or more than 120 scans with this key in an hour | Wait; the `Retry-After` header says how many seconds. Keys that worked in the last 15 minutes keep working |
| `400` Invalid hostname … | The address is not valid, or it is an internal address that may not be scanned | Check `HOST`; internal networks must be allowed under **Settings → Scanner → Allowed internal networks** |
| `404` No report found | The site has never been scanned | Run the script again; it starts a scan first |
| Scan ended as: failed | The scan could not finish | Open the site in Watchfall to see why, e.g. the site was not reachable |

---

## Reference

All requests send the key in the header `Authorization: Bearer <your key>`.

To try a request by hand in a terminal, first set your address and key, then copy the examples:

```bash
WF=https://watchfall.example.com      # your Watchfall address
WF_API_KEY=wfk_...                    # your key
curl -sS -H "Authorization: Bearer $WF_API_KEY" "$WF/api/grade/www.example.com"
```

| What | Request | Answer |
|---|---|---|
| Start a scan | `POST /api/scan/trigger` with `{"hostname": "www.example.com", "severity": "MEDIUM"}` | `202` with the scan and its `scanId`; `409` with the already running scan under `scan` |
| Scan list | `GET /api/scans` | `{"scans": [...]}`; a scan's `status` is `running`, then `completed`, `failed` or `cancelled` |
| Latest grade | `GET /api/grade/<hostname>` | `{"hostname", "grade", "reportId", "scannedAt"}`; `404` if never scanned |
| Findings | `GET /api/report/<hostname>/severity/<level>` | The grade plus `findings` at or above `level`; each has `id`, `severity` and `finding` |
| Certificate days left | `GET /api/cert/<hostname>/days-left` | `{"hostname", "daysLeft", "expired", "checkedAt"}`; `daysLeft` is negative when expired |
| Certificate expiry date | `GET /api/cert/<hostname>/expiry-date` | `{"hostname", "expires", "expired", "checkedAt"}` |

## Certificate expiry for monitoring tools

Watchfall answers from the certificate it saw at the site's latest scan (`checkedAt` says when that scan ran); it does not contact the site for this. Scan the site regularly, for example with a schedule, so the answer stays fresh. `404` means Watchfall has no certificate for that hostname yet.

```bash
# Days left, as JSON
curl -sS -H "Authorization: Bearer $WF_API_KEY" "$WF/api/cert/www.example.com/days-left"

# Fail when fewer than 14 days are left: the answer is 422 (curl -f makes the command fail)
curl -sSf -H "Authorization: Bearer $WF_API_KEY" "$WF/api/cert/www.example.com/days-left?minDays=14"

# Only the number, e.g. 69: handy for Uptime Kuma, Home Assistant or a shell script
curl -sS -H "Authorization: Bearer $WF_API_KEY" "$WF/api/cert/www.example.com/days-left?format=text"

# The expiry date only, e.g. 2027-02-10T08:08:00.000Z
curl -sS -H "Authorization: Bearer $WF_API_KEY" "$WF/api/cert/www.example.com/expiry-date?format=text"
```

- `minDays` works on `days-left` only, from 0 to 3650. An expired certificate always fails it. With `minDays` the JSON answer also has `"minDays"` and `"ok"`.
- `format=text` gives only the value; status codes stay the same, and errors are still JSON.

- `severity` / `level`: `LOW`, `MEDIUM`, `HIGH` or `CRITICAL`, the lowest finding level that is kept or shown.
- Grades from best to worst: `A+`, `A`, `A-`, `B`, `C`, `D`, `E`, `F`, then `T` (certificate not trusted), `M` (certificate name does not match) and `NO TLS` (no secure connection possible: Watchfall reached the server, but it only offers encryption that modern browsers refuse, such as 3DES, or it does not speak TLS on this port). `N/A` means no grade could be read. The script above fails the build for `NO TLS` and `N/A`, like for any grade below your minimum.
- Every endpoint with all details is in the interactive documentation of your own Watchfall: `https://<your-watchfall>/api/docs`.

### Alternative: sign in as a user instead of a key

A pipeline can also sign in like a person. Create a separate **regular user** for it (not an admin), with a long random password and without two-factor authentication. Sign in once in the browser to set the final password. Then replace the `AUTH=` line in the script with:

```bash
TOKEN=$(jq -n --arg u "$WF_USER" --arg p "$WF_PASSWORD" '{username: $u, password: $p}' \
  | curl -sSf -X POST "$WF/api/auth/login" -H "Content-Type: application/json" -d @- \
  | jq -er '.token')
AUTH="Authorization: Bearer $TOKEN"
```

This does not work while **Require 2FA for all users** is ticked, because the API sign-in cannot answer a 2FA code. Keep in mind that this password then also opens the dashboard, without a second factor. An API key is simpler and safer: it can only do the pipeline functions.

---

Only scan systems you own or are authorised to test (Watchfall Licence Terms).
