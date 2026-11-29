#!/bin/bash
# Auto-start server OpenCode. Idempotent + retry (dipanggil postStart & postAttach).
set -u
cd /workspaces/opencode-codespace || exit 1
export PORT=4096
mkdir -p "$HOME/.opencode"
[ -s "$HOME/.opencode/server-password" ] || { printf 'opencode-30m' > "$HOME/.opencode/server-password"; chmod 600 "$HOME/.opencode/server-password"; }

for i in 1 2 3; do
  if curl -sf -o /dev/null --max-time 3 http://127.0.0.1:4096/; then echo "server sudah up (attempt $i)"; exit 0; fi
  pkill -f '^node index.js' 2>/dev/null || true
  pkill -f '^/home/vscode/.opencode/bin/opencode serve' 2>/dev/null || true
  nohup node index.js > /tmp/opencode-server.log 2>&1 &
  for j in $(seq 1 20); do
    sleep 2
    if curl -sf -o /dev/null --max-time 3 http://127.0.0.1:4096/; then echo "UP setelah attempt $i"; exit 0; fi
  done
  sleep 5
done
echo "GAGAL start server"; tail -20 /tmp/opencode-server.log; exit 1
