#!/bin/bash
# SINKRONISASI PROYEK — jalankan di server MANAPUN supaya folder & skill identik.
# Prinsip: Git = satu sumber kebenaran. Tidak ada salinan manual antar server.
#   bash /workspaces/opencode-codespace/scripts/sync-projects.sh
set -u
BASE=/root/projects
HERE="$(cd "$(dirname "$0")" && pwd)"
MANIFEST="$HERE/repos.txt"
mkdir -p "$BASE"
ok=0; skip=0; fail=0

while IFS='|' read -r rel url; do
  [ -z "${rel:-}" ] && continue
  d="$BASE/$rel"
  if [ -d "$d/.git" ]; then
    if git -C "$d" pull --ff-only >/dev/null 2>&1; then
      ok=$((ok+1))
    else
      echo "SKIP $rel (pull gagal — ada perubahan lokal?)"
      skip=$((skip+1))
    fi
  else
    mkdir -p "$(dirname "$d")"
    if git clone --depth 1 "$url" "$d" >/dev/null 2>&1; then
      echo "CLONE $rel"
      ok=$((ok+1))
    else
      echo "FAIL $rel ($url)"
      fail=$((fail+1))
    fi
  fi
done < "$MANIFEST"

echo "=== hasil: pull/clone=$ok skip=$skip gagal=$fail ==="
SKILLS="${HOME}/.config/opencode/skills"
if [ -d "$SKILLS" ]; then
  n=0; bad=0
  for l in $(find "$SKILLS" -type l); do
    if [ -f "$l/SKILL.md" ]; then n=$((n+1)); else echo "SKILL RUSAK: $l"; bad=$((bad+1)); fi
  done
  echo "skill aktif (symlink valid)=$n rusak=$bad"
else
  echo "PERINGATAN: ~/.config/opencode/skills belum ada — salin dulu dari HP/server lain."
fi
