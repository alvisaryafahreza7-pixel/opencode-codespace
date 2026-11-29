#!/bin/bash
# ATURAN: setelah kerja di server mana pun, jalankan script ini SEBELUM meninggalkan server.
# Semua perubahan lokal di-commit & di-push ke GitHub (satu sumber kebenaran).
# File sensitif & artefak dilewati. Jangan pernah commit token/.env.
set -u
BASE=/root/projects
HERE="$(cd "$(dirname "$0")" && pwd)"
M="$HERE/repos.txt"
STAMP=$(date '+%Y-%m-%d %H:%M')
done_n=0; skip_n=0; fail_n=0

while IFS='|' read -r rel url; do
  [ -z "${rel:-}" ] && continue
  d="$BASE/$rel"
  [ -d "$d/.git" ] || continue

  # Hanya repo milik sendiri yang bisa di-push.
  case "$url" in
    *alvisaryafahreza7-pixel/*) ;;
    *) continue ;;
  esac

  # Kecualikan nested repo & artefak dari git ADD (lokal, tidak di-commit).
  X="$d/.git/info/exclude"
  grep -q '^# auto-push' "$X" 2>/dev/null || {
    printf '\n# auto-push exclusions\n*.tar.gz\n*.zip\n*.apk\nnode_modules/\n' >> "$X"
    find "$d" -mindepth 1 -maxdepth 3 -name .git -type d | sed "s|$d/||; s|/.git$||" | while read -r n; do echo "$n/" >> "$X"; done
  }

  # Tolak commit kalau ada file sensitif di status.
  SENS=$(git -C "$d" status --porcelain | grep -Ei '\.env|\.token|secret|credential|server-password|tunnel-url|auth/|api[_-]?key' || true)
  if [ -n "$SENS" ]; then
    echo "SKIP $rel — ada file sensitif:"
    echo "$SENS" | head -3
    skip_n=$((skip_n+1)); continue
  fi

  CHANGES=$(git -C "$d" status --porcelain | wc -l)
  if [ "$CHANGES" -eq 0 ]; then continue; fi

  git -C "$d" add -A || { echo "FAIL add $rel"; fail_n=$((fail_n+1)); continue; }
  if git -C "$d" diff --cached --quiet; then continue; fi
  git -C "$d" commit -q -m "auto-sync: $STAMP" || { echo "FAIL commit $rel"; fail_n=$((fail_n+1)); continue; }
  if git -C "$d" push -q 2>/dev/null; then
    echo "PUSH $rel ($CHANGES file)"
    done_n=$((done_n+1))
  else
    echo "PUSH-GAGAL $rel (otentikasi git? jalankan push dari HP sekali)"
    fail_n=$((fail_n+1))
  fi
done < "$M"

echo "=== auto-push: push=$done_n skip=$skip_n gagal=$fail_n ==="
