#!/usr/bin/env bash
# Pengawas akun — cek portal sekolah dalam SATU koneksi (keep-alive), jauh lebih cepat.
# Pakai: pengawas-cek.sh        -> dashboard + jurnal 7 KAIH
#        pengawas-cek.sh all    -> + nilai, tahfidz, absensi, poin, tugas
set -euo pipefail

BASE="https://smpn-3-ampek-angkek.sch.id"
COOKIE="${COOKIE:-/tmp/opencode/scookies.txt}"
TMP=$(mktemp -d /tmp/opencode/satpam.XXXXXX)
trap 'rm -rf "$TMP"' EXIT

if [[ ! -f "$COOKIE" ]]; then
  echo "Cookie sesi tidak ada: $COOKIE — perlu login ulang." >&2
  exit 2
fi

urls=("$BASE/siswa/dashboard" "$BASE/siswa/kaih")
outs=("$TMP/dashboard.html" "$TMP/kaih.html")
if [[ "${1:-}" == "all" ]]; then
  for p in nilai tahfidz absensi poin tugas; do
    urls+=("$BASE/siswa/$p")
    outs+=("$TMP/$p.html")
  done
fi

# SATU curl untuk semua URL -> TLS handshake hanya sekali.
args=(-sS --compressed -b "$COOKIE" -w '%{http_code}\n')
for i in "${!urls[@]}"; do
  args+=(-o "${outs[$i]}" "${urls[$i]}")
done
curl "${args[@]}" > "$TMP/codes.txt"

python3 - "$TMP" "$outs" <<'PY'
import re, sys, pathlib
import html as H

tmp = pathlib.Path(sys.argv[1])
names = sys.argv[2].split()
codes = (tmp / "codes.txt").read_text().split()

def text(p):
    s = p.read_text(encoding="utf-8", errors="replace")
    s = re.sub(r"<script.*?</script>|<style.*?</style>", "", s, flags=re.S | re.I)
    s = re.sub(r"<[^>]+>", "\n", s)
    return [l.strip() for l in H.unescape(s).splitlines() if l.strip()]

print("HTTP:", " ".join(codes))

lines = text(tmp / "dashboard.html")
print("\n== DASHBOARD ==")
keys = ("Kelas ", "Wali kelas", "Absensi hari ini", "Duha", "Kehadiran bulan ini",
        "100%", "Rata-rata nilai", "Setoran tahfidz", "Poin bersih", "Assalamu'alaikum")
for i, l in enumerate(lines):
    if any(k in l for k in keys):
        print(" ".join(lines[i:i+2])[:140])

lines = text(tmp / "kaih.html")
print("\n== 7 KAIH ==")
for l in lines:
    if re.search(r"Terisi \d+ dari \d+ hari", l):
        print(l)
miss = []
for i, l in enumerate(lines):
    if "belum mengisi" in l:
        ctx = " ".join(lines[max(0, i-2):i+1])
        d = re.search(r"(\d{1,2}) November 2026", ctx)
        if d:
            miss.append(int(d.group(1)))
if miss:
    print("Belum diisi:", ", ".join(map(str, sorted(set(miss)))), "November 2026")
    print("Jumlah:", len(set(miss)), "hari")
else:
    print("Semua hari terisi.")

for name in ("nilai", "tahfidz", "absensi", "poin", "tugas"):
    p = tmp / f"{name}.html"
    if not p.exists():
        continue
    ls = text(p)
    print(f"\n== {name.upper()} ==")
    print(" | ".join(ls[4:14])[:400])
PY
