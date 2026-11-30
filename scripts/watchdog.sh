#!/usr/bin/env bash
# Watchdog lokal: jaga Codespace & Altare. Jalan tiap 5 menit.
set -uo pipefail
LOG=/root/projects/scripts/watchdog.log
PASSFILE=/root/.altare_pass
ALTARE_URL=https://t-9mvp6efr.go.altare.global

log() { printf '[%s] %s\n' "$(date '+%F %T')" "$*" >> "$LOG"; }

log "watchdog start (pid $$)"

while true; do
  # --- Codespace ---
  bash /root/projects/scripts/keepalive.sh >> "$LOG" 2>&1 || log "keepalive error"

  # --- Altare ---
  if [ -f "$PASSFILE" ]; then
    PW=$(cat "$PASSFILE")
    code=$(curl -s -o /dev/null -w '%{http_code}' -k -m 25 \
      -u "opencode:$PW" "$ALTARE_URL/api/info" 2>/dev/null || echo 000)
    if [ "$code" = "200" ] || [ "$code" = "401" ] || [ "$code" = "403" ]; then
      log "Altare OK ($code)"
    else
      log "Altare HTTP $code (supervisor di server akan restart tunnel)"
    fi
  fi

  sleep 300
done
