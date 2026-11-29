#!/bin/bash
# Satu folder proyek, dipakai banyak server — TANPA salinan lokal.
# Pilih backend lewat environment:
#   SHARED_TYPE=nfs   SHARED_NFS_HOST=10.x.x.x  SHARED_NFS_EXPORT=/export/projects
#   SHARED_TYPE=rclone SHARED_REMOTE=r2:projects
#   (tanpa SHARED_TYPE = nggak ngapa-apa; fallback ke sync-projects.sh)
set -eu
MNT=/root/projects
TYPE="${SHARED_TYPE:-off}"

if [ "$TYPE" = "off" ]; then
  echo "SHARED_TYPE belum diset — pakai fallback Git: bash scripts/sync-projects.sh"
  exit 0
fi

case "$TYPE" in
  nfs)
    command -v mount.nfs >/dev/null 2>&1 || {
      sudo apt-get update -qq && sudo apt-get install -y -qq nfs-common
    }
    sudo mkdir -p "$MNT"
    sudo mount -t nfs "${SHARED_NFS_HOST}:${SHARED_NFS_EXPORT}" "$MNT"
    ;;
  rclone)
    command -v rclone >/dev/null 2>&1 || sudo apt-get install -y -qq rclone
    mkdir -p "$HOME/.config/rclone" "$MNT"
    # Credential harus sudah ada di ~/.config/rclone/rclone.conf (jangan di-commit).
    rclone mount "${SHARED_REMOTE}" "$MNT" --daemon --allow-other \
      --vfs-cache-mode writes --dir-cache-time 10s
    ;;
  *)
    echo "SHARED_TYPE_UNKNOWN: $TYPE (pilih nfs|rclone|off)"
    exit 1
    ;;
esac

echo "=== mount aktif ==="
df -h "$MNT" | tail -1
ls "$MNT" | head -10
