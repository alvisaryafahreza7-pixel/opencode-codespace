#!/usr/bin/env bash
# Pasang OpenCode server (opencode serve) di Ubuntu 24.04 — Oracle Ampere A1 / x86 juga boleh.
# Jalankan sebagai root di VM. Hasil: http://127.0.0.1:4096 + systemd service.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

echo "== apt =="
apt-get update -qq
apt-get install -y -qq ca-certificates curl git jq openssl

echo "== user opencode =="
id opencode >/dev/null 2>&1 || useradd -m -s /bin/bash opencode

echo "== install OpenCode =="
if [ ! -x /home/opencode/.opencode/bin/opencode ]; then
  su - opencode -c 'curl -fsSL https://opencode.ai/v2/install | bash -s -- --no-modify-path'
fi
BIN=/home/opencode/.opencode/bin/opencode
"$BIN" --version

echo "== password =="
mkdir -p /etc/opencode
ENVFILE=/etc/opencode/server.env
if [ -s "$ENVFILE" ]; then
  PW=$(sed -n 's/^OPENCODE_SERVER_PASSWORD=//p' "$ENVFILE" | head -n1)
else
  PW=${OPENCODE_PASSWORD:-$(openssl rand -base64 24 | tr -d '/+=')}
  cat > "$ENVFILE" <<EOF
OPENCODE_SERVER_USERNAME=opencode
OPENCODE_SERVER_PASSWORD=$PW
EOF
  chmod 600 "$ENVFILE"
fi
[ -n "$PW" ] || { echo "password kosong"; exit 1; }

echo "== systemd service =="
HERE=$(cd "$(dirname "$0")" && pwd)
cp "$HERE/opencode.service" /etc/systemd/system/opencode.service
systemctl daemon-reload
systemctl enable --now opencode
for i in $(seq 1 20); do
  if curl -sf -m 3 -u "opencode:$PW" http://127.0.0.1:4096/api/info >/dev/null; then
    echo "server UP setelah ${i}x"
    break
  fi
  sleep 2
done

echo "== opsional HTTPS via Caddy =="
if [ -n "${DOMAIN:-}" ]; then
  apt-get install -y -qq debian-keyring debian-archive-keyring apt-transport-https
  curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg
  curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' > /etc/apt/sources.list.d/caddy-stable.list
  apt-get update -qq && apt-get install -y -qq caddy
  sed "s/oc.example.com/${DOMAIN}/" "$HERE/Caddyfile" > /etc/caddy/Caddyfile
  systemctl reload caddy
  echo "HTTPS: https://$DOMAIN"
fi

echo "SELESAI"
echo "URL  : http://127.0.0.1:4096"
echo "user : opencode"
echo "pass : $PW"
echo "Simpan password ini di HP — jangan commit ke Git."
