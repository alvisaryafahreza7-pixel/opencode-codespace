#!/usr/bin/env bash
# Installer OpenCode server untuk VPS Ubuntu/Debian.
# - User khusus (default: oc)
# - Hanya mendengar di 127.0.0.1 (akses lewat SSH tunnel / Tailscale + firewall)
# - Dijalankan sebagai systemd service
set -euo pipefail

PORT="${OPENCODE_PORT:-4096}"
OC_USER="${OPENCODE_USER:-oc}"
OC_HOME="/home/$OC_USER"
ENV_FILE="/etc/opencode-vps.env"
UNIT="/etc/systemd/system/opencode.service"

die() { echo "ERROR: $*" >&2; exit 1; }

[ "$(id -u)" -eq 0 ] || die "Jalankan sebagai root: sudo bash install.sh"
case "$PORT" in
  ''|*[!0-9]*) die "OPENCODE_PORT harus angka 1-65535" ;;
esac
[ "$PORT" -ge 1 ] && [ "$PORT" -le 65535 ] || die "OPENCODE_PORT harus 1-65535"
command -v systemctl >/dev/null 2>&1 || die "systemd tidak tersedia di VPS ini"

echo "[1/5] Memeriksa dependensi..."
missing=()
for c in curl tar unzip; do
  command -v "$c" >/dev/null 2>&1 || missing+=("$c")
done
command -v openssl >/dev/null 2>&1 || missing+=("openssl")
if [ "${#missing[@]}" -gt 0 ]; then
  apt-get update
  apt-get install -y ca-certificates "${missing[@]}"
fi

echo "[2/5] Menyiapkan user $OC_USER..."
if ! id "$OC_USER" >/dev/null 2>&1; then
  useradd -m -s /bin/bash "$OC_USER"
fi
mkdir -p "$OC_HOME/projects"
chown -R "$OC_USER:$OC_USER" "$OC_HOME/projects"

as_user() {
  if command -v runuser >/dev/null 2>&1; then
    runuser -u "$OC_USER" -- env HOME="$OC_HOME" USER="$OC_USER" LOGNAME="$OC_USER" bash -lc "$1"
  else
    su -l -s /bin/bash -c "$1" "$OC_USER"
  fi
}

if ! as_user 'command -v opencode' >/dev/null 2>&1; then
  echo "[3/5] Menginstall OpenCode untuk user $OC_USER..."
  as_user 'curl -fsSL https://opencode.ai/v2/install | bash'
else
  echo "[3/5] OpenCode sudah terpasang."
fi

OC_BIN="$(as_user 'command -v opencode' 2>/dev/null | tail -n1 || true)"
if [ -z "$OC_BIN" ]; then
  OC_BIN="$(find "$OC_HOME" -maxdepth 5 -type f -name opencode -perm -u+x 2>/dev/null | head -n1 || true)"
fi
[ -n "$OC_BIN" ] || die "Binary opencode tidak ditemukan setelah instalasi"
[ -x "$OC_BIN" ] || die "Binary tidak executable: $OC_BIN"

echo "[4/5] Menyiapkan password dan systemd..."
if [ ! -s "$ENV_FILE" ]; then
  umask 077
  printf 'OPENCODE_PASSWORD=%s\n' "$(openssl rand -hex 24)" > "$ENV_FILE"
fi
chmod 600 "$ENV_FILE"

if [ -f "$UNIT" ]; then
  cp "$UNIT" "$UNIT.bak.$(date +%s)"
fi

cat > "$UNIT" <<UNIT_EOF
[Unit]
Description=OpenCode server (loopback only)
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=$OC_USER
Group=$OC_USER
Environment=HOME=$OC_HOME
Environment=PATH=$OC_HOME/.local/bin:/usr/local/bin:/usr/bin:/bin
EnvironmentFile=$ENV_FILE
WorkingDirectory=$OC_HOME/projects
ExecStart=$OC_BIN serve --hostname 127.0.0.1 --port $PORT
Restart=on-failure
RestartSec=3

[Install]
WantedBy=multi-user.target
UNIT_EOF

systemctl daemon-reload
systemctl enable opencode.service >/dev/null
systemctl restart opencode.service

echo "[5/5] Memeriksa service..."
sleep 1
if systemctl is-active --quiet opencode.service; then
  echo "  Service aktif."
else
  echo "  Service TIDAK aktif. Cek: journalctl -u opencode -n 50 --no-pager" >&2
fi

PASS="$(sed -n 's/^OPENCODE_PASSWORD=//p' "$ENV_FILE")"
API_OK=0
for _ in 1 2 3 4 5 6 7 8 9 10; do
  if curl -fsS --max-time 5 -u "opencode:$PASS" "http://127.0.0.1:$PORT/api/info" >/dev/null 2>&1; then
    API_OK=1
    break
  fi
  sleep 1
done
if [ "$API_OK" -eq 1 ]; then
  echo "  API lokal merespons dengan baik."
else
  echo "  API lokal belum merespons. Cek log: journalctl -u opencode -n 50 --no-pager" >&2
fi

ACCESS_USER="${SUDO_USER:-root}"
cat <<EOF

Selesai.

  Server   : http://127.0.0.1:$PORT (hanya dari dalam VPS)
  Password : sudo cat $ENV_FILE
  Log      : journalctl -u opencode -f

Akses aman dari laptop/PC:

  ssh -N -L $PORT:127.0.0.1:$PORT $ACCESS_USER@IP_VPS

Lalu di terminal lain:

  OPENCODE_PASSWORD='<password>' opencode --server http://127.0.0.1:$PORT

Web UI: buka http://127.0.0.1:$PORT di browser, user "opencode",
password dari file di atas.
EOF
