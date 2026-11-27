#!/usr/bin/bash
# Install and run Watchfall on rootless Podman (SteamOS and other Linux), on demand.
#
#   ./scripts/watchfall-podman.sh install [VERSION]  download images, create config + secret, install services
#   ./scripts/watchfall-podman.sh start              start Watchfall (http://localhost:3000)
#   ./scripts/watchfall-podman.sh stop               stop Watchfall
#   ./scripts/watchfall-podman.sh status             show whether it is running
#   ./scripts/watchfall-podman.sh update [VERSION]   download images and reinstall services
#   ./scripts/watchfall-podman.sh build              developers: build images from this folder instead
#   ./scripts/watchfall-podman.sh uninstall          remove services (keeps data, config and secret)
#
# VERSION is a released version such as 1.4.0; without it, the newest release is used.
# Images come from GitHub's container registry (ghcr.io/dezeptor/watchfall); no
# login is needed once the package is public.
#
# Uses only the user's own rootless Podman and systemd user services. Generated
# passwords are written to ~/.config/watchfall/*.env (mode 600) and never printed.
# The web UI listens on 127.0.0.1 only. See docs/deploy-podman-steamos.md.
set -euo pipefail
export PATH=/usr/bin:/bin
unset CONTAINER_HOST CONTAINER_CONNECTION CONTAINERS_CONF CONTAINERS_CONF_OVERRIDE DOCKER_HOST

REPO=$(cd "$(dirname "$0")/.." && pwd -P)
CONF="$HOME/.config/watchfall"
UNITS="$HOME/.config/containers/systemd"
URL=http://localhost:3000
IMAGES=ghcr.io/dezeptor/watchfall
DB_IMAGE=docker.io/library/postgres:16-alpine@sha256:721873c34ceb9f8d8fc265984940dc982404c105f19ad51be9fdc5970a6080ea

die() { echo "ERROR: $*" >&2; exit 1; }
rand() { od -An -tx1 -N"$1" /dev/urandom | tr -d ' \n'; }

require_rootless() {
  [ "$(podman info --format '{{.Host.Security.Rootless}}')" = "true" ] || die "Podman must run rootless"
}

warn_if_dirty() {
  if [ -n "$(git -C "$REPO" status --porcelain 2>/dev/null)" ]; then
    echo "NOTE: this folder has uncommitted changes; they will be included in the build."
  fi
}

pull_db_image() {
  podman image exists "$DB_IMAGE" || podman pull -q "$DB_IMAGE" >/dev/null
}

# The services always run localhost/watchfall-app:latest and localhost/watchfall-scanner:latest
# (Pull=never), so downloaded and self-built images are used the same way.
pull_images() {
  local version=$1 tag
  if [ "$version" = "latest" ]; then
    tag=latest
  elif [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    tag=$version
  else
    die "VERSION must look like 1.4.0 (got: $version)"
  fi
  echo "== Downloading Watchfall $version from ghcr.io"
  local part app_version scanner_version
  # Download both before switching either, so a failed download changes nothing.
  for part in app scanner; do
    podman pull -q "$IMAGES:$part-$tag" >/dev/null \
      || die "could not download $IMAGES:$part-$tag. Check the version and your internet connection"
  done
  app_version=$(image_version "$IMAGES:app-$tag")
  scanner_version=$(image_version "$IMAGES:scanner-$tag")
  [ "$app_version" = "$scanner_version" ] \
    || die "app ($app_version) and scanner ($scanner_version) images are different versions; nothing was changed, try again"
  pull_db_image
  for part in app scanner; do
    podman tag "$IMAGES:$part-$tag" "localhost/watchfall-$part:latest"
  done
  echo "== Installed Watchfall $app_version"
  for part in app scanner; do
    echo "   $part image: $(podman image inspect --format '{{.Digest}}' "$IMAGES:$part-$tag")"
  done
}

image_version() {
  local v
  v=$(podman image inspect --format '{{index .Labels "org.opencontainers.image.version"}}' "$1")
  [ -n "$v" ] && [ "$v" != "<no value>" ] && echo "$v" || echo "unknown"
}

build_images() {
  echo "== Building images (a few minutes the first time)"
  warn_if_dirty
  # Build both under a temporary tag first, so a failed build changes nothing.
  (cd "$REPO" && podman build -q -t localhost/watchfall-app:build -f Dockerfile . >/dev/null)
  (cd "$REPO" && podman build -q -t localhost/watchfall-scanner:build -f Dockerfile.scanner . >/dev/null)
  pull_db_image
  podman tag localhost/watchfall-app:build localhost/watchfall-app:latest
  podman tag localhost/watchfall-scanner:build localhost/watchfall-scanner:latest
}

install_units() {
  mkdir -p "$UNITS"
  cp -- "$REPO"/docs/podman/watchfall-* "$UNITS/"
  systemctl --user daemon-reload
}

restart_if_running() {
  if systemctl --user is-active --quiet watchfall-app.service; then
    systemctl --user restart watchfall-scanner.service watchfall-app.service
    echo "Updated and restarted."
  else
    echo "Updated. Start it when you need it."
  fi
}

write_config() {
  mkdir -p "$CONF"
  chmod 700 "$CONF"
  if [ -s "$CONF/db.env" ] && [ -s "$CONF/app.env" ]; then
    chmod 600 "$CONF/db.env" "$CONF/app.env"
    echo "== Keeping existing configuration in $CONF"
  else
    [ ! -e "$CONF/db.env" ] && [ ! -e "$CONF/app.env" ] \
      || die "incomplete configuration in $CONF (db.env/app.env); fix or remove it"
    # New passwords would not match an existing database (and would break existing 2FA).
    podman volume exists watchfall_db_data \
      && die "a database volume (watchfall_db_data) already exists but $CONF is missing; restore $CONF from backup or remove the volume"
    local db_password
    db_password=$(rand 24)
    (umask 077 && printf 'POSTGRES_DB=watchfall\nPOSTGRES_USER=watchfall\nPOSTGRES_PASSWORD=%s\n' "$db_password" > "$CONF/db.env.tmp" \
      && mv -- "$CONF/db.env.tmp" "$CONF/db.env")
    (umask 077 && printf 'DB_NAME=watchfall\nDB_USER=watchfall\nDB_PASSWORD=%s\nJWT_SECRET=%s\nTOTP_ENCRYPTION_KEY=%s\nPUBLIC_BASE_URL=%s\n' \
      "$db_password" "$(rand 32)" "$(rand 32)" "$URL" > "$CONF/app.env.tmp" && mv -- "$CONF/app.env.tmp" "$CONF/app.env")
    echo "== Created $CONF/db.env and app.env (generated passwords, private to you)"
  fi
  if ! podman secret exists watchfall_scanner_token; then
    rand 32 | podman secret create watchfall_scanner_token - >/dev/null
    echo "== Created the scanner token secret"
  fi
}

app_healthy() {
  podman exec watchfall-app node -e \
    "fetch('http://127.0.0.1:3000/api/health').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))" >/dev/null 2>&1
}

cmd_install() {
  pull_images "$1"
  write_config
  install_units
  echo
  echo "Installed. Start it with: $0 start"
}

cmd_start() {
  systemctl --user start watchfall-app.service || die "could not start; see: journalctl --user -u watchfall-app -n 50"
  for _ in $(seq 60); do
    if app_healthy; then
      echo "Watchfall is running: $URL"
      exit 0
    fi
    sleep 2
  done
  die "started, but the website did not answer within 2 minutes; see: journalctl --user -u watchfall-app -n 50"
}

cmd_stop() {
  systemctl --user stop watchfall-app.service watchfall-scanner.service watchfall-db.service \
    || die "could not stop cleanly; see: $0 status"
  echo "Watchfall stopped."
}

cmd_status() {
  for s in watchfall-app watchfall-scanner watchfall-db; do
    printf '%-20s %s\n' "$s" "$(systemctl --user is-active "$s.service" 2>/dev/null || true)"
  done
}

cmd_update() {
  pull_images "$1"
  install_units
  restart_if_running
}

cmd_build() {
  build_images
  install_units
  restart_if_running
}

cmd_uninstall() {
  systemctl --user stop watchfall-app.service watchfall-scanner.service watchfall-db.service 2>/dev/null || true
  rm -f -- "$UNITS"/watchfall-*.container "$UNITS"/watchfall-*.network "$UNITS"/watchfall-*.volume
  systemctl --user daemon-reload
  echo "Services removed. Kept: data volumes (watchfall_db_data, watchfall_reports, watchfall_app_data),"
  echo "$CONF and the podman secret watchfall_scanner_token. Delete those yourself to remove all data."
}

require_rootless
case "${1:-}" in
  install) cmd_install "${2:-latest}" ;;
  start) cmd_start ;;
  stop) cmd_stop ;;
  status) cmd_status ;;
  update) cmd_update "${2:-latest}" ;;
  build) cmd_build ;;
  uninstall) cmd_uninstall ;;
  *) echo "usage: $0 install [VERSION]|start|stop|status|update [VERSION]|build|uninstall" >&2; exit 2 ;;
esac
