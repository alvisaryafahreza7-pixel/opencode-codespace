#!/usr/bin/env bash
# Auto-heal Codespace: pastikan state Available, port 4096 public, dan server HTTP 200.
# Dipanggil tiap 5 menit oleh scripts/watchdog.sh di HP.
# Password TIDAK ditulis di sini — diambil dari env atau file rahasia lokal.
set -uo pipefail
NAME=opencode-server-gx66r7w6r9jwfwgjx
LOG=${LOG:-/root/projects/scripts/keepalive.log}
PW=${OPENCODE_CODESPACE_PASSWORD:-$(cat /root/.opencode_codespace_password 2>/dev/null || echo)}
TS=$(date '+%F %T')
log() { printf '[%s] %s\n' "$TS" "$*" >> "$LOG"; }

log "watchdog tick (pid $$)"

state=$(gh api "/user/codespaces/$NAME" --jq '.state' 2>/dev/null || echo unknown)
if [ "$state" != "Available" ]; then
  log "state=$state -> start"
  gh api -X POST "/user/codespaces/$NAME/start" >/dev/null 2>&1 || log "gagal kirim start"
  for i in $(seq 1 18); do
    sleep 5
    state=$(gh api "/user/codespaces/$NAME" --jq '.state' 2>/dev/null || echo unknown)
    [ "$state" = "Available" ] && break
  done
fi
log "state=$state"

vis=$(gh codespace ports -c "$NAME" 2>/dev/null | awk '$2 == 4096 {print $3}')
if [ "$vis" != "public" ]; then
  if gh codespace ports visibility 4096:public -c "$NAME" >/dev/null 2>&1; then
    log "port 4096 -> public"
  else
    log "gagal set port public"
  fi
fi

if [ -z "$PW" ]; then
  log "password tidak tersedia — healthcheck HTTP dilewati"
else
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 15 \
    -u "opencode:$PW" "https://$NAME-4096.app.github.dev/api/info" 2>/dev/null || echo 000)
  if [ "$code" != "200" ]; then
    log "server HTTP $code -> jalankan start-server.sh"
    gh codespace ssh -c "$NAME" -- 'bash /workspaces/opencode-codespace/scripts/start-server.sh' \
      >/dev/null 2>&1 || log "gagal start server via ssh"
  else
    log "server OK (200)"
  fi
fi
