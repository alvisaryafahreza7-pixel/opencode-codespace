#!/usr/bin/env bash
# Backup database sesi OpenCode secara konsisten (SQLite backup API).
# Peringatan: file hasil berisi riwayat percakapan. Simpan privat, jangan di-commit.
set -euo pipefail

SRC="${OPENCODE_DB:-/root/.oc-opencode2/data/opencode/opencode.db}"
OUT="${1:-$HOME/opencode-backup-$(date +%Y%m%d-%H%M%S).db}"

if [ ! -f "$SRC" ]; then
  echo "Database tidak ditemukan: $SRC" >&2
  exit 1
fi

python3 - "$SRC" "$OUT" <<'PY'
import sqlite3
import sys

src, dst = sys.argv[1], sys.argv[2]
source = sqlite3.connect(f"file:{src}?mode=ro", uri=True)
target = sqlite3.connect(dst)
try:
    source.backup(target)
finally:
    target.close()
    source.close()
PY

chmod 600 "$OUT"
echo "Backup selesai: $OUT"
echo "Ukuran: $(du -h "$OUT" | cut -f1)"
echo "Peringatan: file ini berisi riwayat sesi. Jangan di-commit atau dibagikan."
