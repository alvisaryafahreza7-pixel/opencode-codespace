#!/bin/bash
# Dari HP: satu perintah -> commit+push semua perubahan di Codespace ke GitHub.
# Token gh dipinjam sebentar, dipakai untuk git push, lalu dihapus lagi.
set -eu
C="${CODESPACE:-opencode-server-qv664pg64w5639g79}"
TOKEN=$(gh auth token)
gh codespace ssh -c "$C" -- "printf 'https://x-access-token:${TOKEN}@github.com\n' > ~/.git-credentials && chmod 600 ~/.git-credentials && git config --global credential.helper store && cd /workspaces/opencode-codespace && git pull --ff-only >/dev/null 2>&1 || true; bash scripts/push-all.sh; rc=\$?; rm -f ~/.git-credentials; git config --global --unset credential.helper 2>/dev/null || true; exit \$rc"
