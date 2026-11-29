#!/bin/bash
# Isi CODESPACE_NAME + CODESPACE_TOKEN dan jalankan workflow keep-alive.
# Pemakaian:
#   bash scripts/setup-codespace.sh          # first time (butuh approve browser sekali)
#   bash scripts/setup-codespace.sh refresh  # refresh secret setelah token gh berganti
set -u
MODE="${1:-full}"
REPO=alvisaryafahreza7-pixel/opencode-codespace

echo "=== 1. Cek scope codespace ==="
if ! gh auth status 2>&1 | grep -q 'codespace'; then
  echo "Belum ada — minta sekali (approve browser wajib dari GitHub):"
  gh auth refresh -h github.com -s codespace
else
  echo "Scope codespace sudah ada ✅"
fi

echo "=== 2. Ambil nama Codespace ==="
NAME=""
if [ "$MODE" = "refresh" ]; then
  NAME=$(gh variable get CODESPACE_NAME --repo "$REPO" 2>/dev/null || true)
else
  NAME="${CODESPACE_NAME:-}"
  [ -z "$NAME" ] && NAME=$(gh codespace list --json name --jq '.[0].name' 2>/dev/null || true)
fi
if [ -z "$NAME" ]; then
  echo "Nama Codespace tidak ketemu. Di terminal Codespace jalankan: echo \$CODESPACE_NAME"
  exit 1
fi
echo "CODESPACE_NAME = $NAME"

echo "=== 3. Simpan variable + secret dari token gh terbaru ==="
gh variable set CODESPACE_NAME --repo "$REPO" --body "$NAME"
gh secret set CODESPACE_TOKEN --repo "$REPO" --body "$(gh auth token)"

echo "=== 4. Jalankan workflow keep-alive ==="
gh workflow run codespace-keepalive.yml --repo "$REPO"
sleep 5
gh run list --repo "$REPO" --workflow codespace-keepalive.yml --limit 1

echo "=== SELESAI ==="
echo "Log: https://github.com/$REPO/actions/workflows/codespace-keepalive.yml"
echo "Token gh bersifat expiring — jalankan 'bash scripts/setup-codespace.sh refresh' setelah token berganti."
