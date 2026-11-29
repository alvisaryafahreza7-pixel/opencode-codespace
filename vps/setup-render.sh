#!/usr/bin/env bash
# Setup server render — Ubuntu 24.04 ARM64 (Oracle Ampere A1, 1 OCPU / 6 GB)
# Blender resmi tidak merilis build Linux ARM64, jadi pakai community build (CPU Cycles).
set -euo pipefail
[ "$(uname -m)" = "aarch64" ] || { echo "Script ini hanya untuk ARM64 (aarch64)"; exit 1; }
export DEBIAN_FRONTEND=noninteractive

echo "== apt =="
apt-get update
apt-get install -y --no-install-recommends ca-certificates curl git jq unzip xz-utils ffmpeg python3

echo "== Blender ARM64 (community build, CPU Cycles) =="
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
asset=$(curl -fsSL https://api.github.com/repos/Snowblaze/blender-linux-arm64/releases/latest \
  | jq -r '.assets[] | select(.name | test("arm64\\.deb$")) | .browser_download_url' | head -n 1)
[ -n "$asset" ] || { echo "Asset Blender ARM64 tidak ditemukan"; exit 1; }
curl -fsSL --retry 3 -o "$tmp/blender.deb" "$asset"
apt-get install -y "$tmp/blender.deb"
blender --version | head -n 2

echo "== folder antrean render =="
mkdir -p /srv/render/in /srv/render/out /srv/render/done
cat > /usr/local/bin/render-queue <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
in=/srv/render/in; out=/srv/render/out; done=/srv/render/done
mkdir -p "$in" "$out" "$done"
while true; do
  found=0
  for f in "$in"/*.blend; do
    [ -e "$f" ] || continue
    found=1
    name=$(basename "$f" .blend)
    echo "[render] $name $(date -Is)"
    if blender -b "$f" -o "$out/${name}_" -F PNG -a; then
      mv "$f" "$done/"
    else
      echo "[render] GAGAL $name" >&2
      mv "$f" "$done/"
    fi
  done
  [ "$found" -eq 1 ] || sleep 10
done
EOF
chmod +x /usr/local/bin/render-queue

cat > /etc/systemd/system/render-queue.service <<'EOF'
[Unit]
Description=Blender render queue (ARM64 CPU)
After=network-online.target

[Service]
Type=simple
ExecStart=/usr/local/bin/render-queue
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now render-queue

echo "SELESAI. Taruh file .blend di /srv/render/in, hasil PNG di /srv/render/out"
echo "Cek: systemctl status render-queue"
