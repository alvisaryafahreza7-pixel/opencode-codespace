#!/bin/bash
# Dipanggil otomatis oleh devcontainer postStartCommand.
# Pastikan dependency + binary opencode ada, lalu jalankan server di background.
set -u
cd /workspaces/opencode-codespace || exit 1

# npm install gagalpun jangan menghentikan lifecycle berikutnya.
npm install >/tmp/npm-install.log 2>&1 || true

# index.js otomatis install opencode kalau belum ada (butuh network sekali).
# PORT wajib 4096 supaya cocok dengan forwardPorts di devcontainer.
export PORT=4096
nohup node index.js >/tmp/opencode-server.log 2>&1 &

sleep 3
echo "=== opencode server log ==="
tail -20 /tmp/opencode-server.log 2>/dev/null || true
echo "=== health ==="
curl -s -o /dev/null -w 'localhost:4096 -> %{http_code}\n' http://127.0.0.1:4096/ || true
