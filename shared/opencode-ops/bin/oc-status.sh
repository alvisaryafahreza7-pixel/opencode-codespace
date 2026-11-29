#!/usr/bin/env bash
# Status ringan OpenCode on-device. Read-only: tidak menghentikan proses apa pun.
set -euo pipefail

OC_ROOT="${OPENCODE_HOME:-/root/.oc-opencode2}"
DATA_DIR="$OC_ROOT/data/opencode"
CACHE_DIR="$OC_ROOT/cache"
CONFIG_DIR="$OC_ROOT/config/opencode"

line() { printf '%s\n' "------------------------------------------------------------"; }

echo "OpenCode status — $(date '+%Y-%m-%d %H:%M:%S')"
line

echo "Server"
if pgrep -x opencode2 >/dev/null 2>&1; then
  ps -eo pid,etime,rss,args 2>/dev/null \
    | awk '$4 ~ /opencode2$/ && $5 == "serve" {printf "  PID %-7s uptime %-10s RSS %.0f MB\n         %s\n", $1, $2, $3/1024, substr($0, index($0,$4))}'
else
  echo "  Tidak ada proses 'opencode2 serve' yang terlihat."
fi

echo
echo "Memori"
free -h 2>/dev/null | sed 's/^/  /'

echo
echo "Proses paling banyak memori"
ps -eo pid,rss,pmem,comm --sort=-rss 2>/dev/null \
  | head -8 \
  | awk 'NR==1 {print "  " $0; next} {printf "  %-7s %8.0f MB  %5s%%  %s\n", $1, $2/1024, $3, $4}'

echo
echo "Penyimpanan OpenCode"
for d in "$DATA_DIR" "$CACHE_DIR"; do
  [ -e "$d" ] && du -sh "$d" 2>/dev/null | sed 's/^/  /'
done
df -h / 2>/dev/null | sed 's/^/  /'

echo
echo "Konfigurasi"
if [ -f "$CONFIG_DIR/opencode.json" ]; then
  sed 's/^/  /' "$CONFIG_DIR/opencode.json"
else
  echo "  (tidak ada opencode.json)"
fi

echo
echo "Plugin terpasang"
if [ -f "$CONFIG_DIR/opencode.json" ]; then
  python3 - "$CONFIG_DIR/opencode.json" <<'PY' 2>/dev/null || echo "  (gagal membaca daftar plugin)"
import json, sys
try:
    cfg = json.load(open(sys.argv[1], encoding="utf-8"))
    plugins = cfg.get("plugins") or []
    if plugins:
        for p in plugins:
            print(f"  - {p}")
    else:
        print("  (tidak ada plugin)")
except Exception as exc:
    print(f"  (gagal membaca: {exc})")
PY
else
  echo "  (tidak ada konfigurasi)"
fi

echo
echo "Saran"
echo "  - Tutup app untuk benar-benar menghentikan server on-device."
echo "  - Hindari build/install besar dan watcher di HP."
echo "  - Jangan hapus cache hanya demi baterai; cache mempercepat start."
line
