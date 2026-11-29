# Menjalankan OpenCode di GitHub Codespace

Tujuan: **semua proses berat jalan di cloud**, HP cuma jadi klien → hemat baterai.

## 1. Siapkan Codespace
- Push repo ini ke GitHub (branch `main`).
- Buka repo → **Code → Codespaces → Create codespace on main**.
- `.devcontainer/devcontainer.json` otomatis: Node 22 + GitHub CLI, `npm install`, dan **port 4096 di-forward**.

## 2. Jalankan server
```sh
npm start                 # = node index.js → opencode serve di port 4096
```
Password diambil dari env `OPENCODE_SERVER_PASSWORD` / `OPENCODE_PASSWORD`, atau dibuat sekali dan disimpan di `~/.opencode/server-password`. Jangan pakai placeholder.

## 3. Hubungkan dari HP
- CLI: `opencode --server http://localhost:4096` (port-forward Codespace meneruskan ke HP).
- Atau buka URL forward `https://<codespace>-4096.app.github.dev` di browser HP (butuh password).
- **Jangan** expose port ke publik tanpa password kuat + HTTPS.

## 4. Data / SQLite
- OpenCode menyimpan sesi & state di **SQLite**. Lihat path-nya: `opencode debug paths db`.
- Di Codespace, arahkan ke dalam workspace agar ikut tersimpan:
  `export OPENCODE_DB=/workspaces/opencode-codespace/data/opencode.db`
- `data/` sudah masuk `.gitignore` (jangan commit DB / token / password).
- Codespace yang dihapus = data lokal hilang. Simpan yang penting lewat **Git** atau export DB.

## 5. Sinkron file HP ↔ Codespace
HP **tidak bisa** dibaca langsung oleh Codespace. Pilih satu:
- **Git (paling gampang)**: `gh` sudah ada di HP → commit & push dari HP, Codespace `git pull`.
- **Cloud storage** (R2/Drive) untuk aset/data besar.
- **Tailscale** (advanced): dua sisi join tailnet yang sama + file-server di HP.

## 6. Auto keep-alive (opsional)
`.github/workflows/codespace-keepalive.yml` jalan tiap 20 menit dan **menyalakan ulang** Codespace kalau berhenti karena idle.

Yang perlu kamu isi di repo GitHub (Settings → Secrets and variables → Actions):
- **Variables** → `CODESPACE_NAME` = nama Codespace (dari URL `https://github.com/codespaces/...`)
- **Secrets** → `CODESPACE_TOKEN` = Personal Access Token dengan scope **`codespace`**

Catatan jujur:
- Workflow cuma bisa **start ulang** yang sudah stopped; GitHub bisa menghentikan lagi setelah timeout idle berikutnya — ini bukan jaminan "selalu hidup".
- Paling aman tetap: atur **idle timeout Codespace** lebih panjang di Settings akun GitHub kamu.
- Jangan commit PAT; pakai Secrets.
- Token `gh` bersifat **expiring** tetapi auto-refresh di HP. Secret `CODESPACE_TOKEN` adalah snapshot, jadi **jalankan ulang** setelah token berganti:
  ```sh
  bash scripts/setup-codespace.sh refresh
  ```
  (scope sudah tersimpan → nggak perlu approve browser lagi)

## 7. Proyek "shared" antar server (tanpa duplikat manual)
Codespace **tidak bisa berbagi folder fisik** antar VM. Sumber kebenarannya adalah **Git**:
- `scripts/repos.txt` = daftar `path|url` semua repo proyek
- `scripts/sync-projects.sh` = bikin/update `/root/projects` + cek skill otomatis

Di server mana pun (Codespace / VPS / HP), jalankan:
```sh
bash scripts/sync-projects.sh
```
Script akan `git clone --depth 1` kalau folder belum ada, `git pull --ff-only` kalau sudah ada,
lalu verifikasi symlink skill di `~/.config/opencode/skills`.

Catatan: di Codespace, `/root` butuh izin -> sekali jalankan
`sudo chmod o+x /root && sudo chown -R vscode:vscode /root/projects`.
Perubahan kode **wajib di-push** supaya server lain bisa menarik — jangan simpan hanya di satu server.

## 8. Shared folder SEJATI (1 salinan, banyak server)
Kalau goal-nya **benar-benar nggak ada salinan lokal**, Git clone nggak cukup — harus mount filesystem bersama:
- `SHARED_TYPE=nfs` → NFS (EFS / VPS + Tailscale). Paling enak untuk file kecil & git.
- `SHARED_TYPE=rclone` → object storage (R2/S3/GDrive) via rclone mount. Murah, tapi file kecil lebih lambat.

Jalankan: `bash scripts/mount-shared.sh`
Kredensial **jangan pernah di-commit** — taruh di rclone.conf / Secrets.
Tanpa `SHARED_TYPE`, script diam dan fallback ke `scripts/sync-projects.sh`.

Pilih backend:
| Butuh | Pilih |
|---|---|
| Kode + git + banyak agent | **NFS** (EFS / VPS + Tailscale) |
| Aset, DB, arsip murah | **rclone / R2** |
| Cuma sinkron kode, boleh ada working copy | Git + `sync-projects.sh` (sudah jalan) |

## 9. Aturan Auto-Push (wajib setiap selesai kerja)
Supaya HP bisa jadi klien tipis, **semua perubahan harus naik ke GitHub** sebelum meninggalkan server:
```sh
# di server mana pun:
bash scripts/push-all.sh

# dari HP (token gh dipinjam sebentar, lalu dihapus):
bash scripts/push-from-phone.sh
```
Script:
- hanya mem-push repo milik sendiri (`alvisaryafahreza7-pixel/*`)
- melewati file sensitif (`.env`, token, `secret`, `server-password`) & artefak (`*.tar.gz`, `*.zip`, `*.apk`, nested repo)
- commit message: `auto-sync: <tanggal>`

Setelah push sukses, HP boleh dihapus folder proyeknya — tinggal browser ke URL Codespace.

## 10. Catatan biar hemat & aman
- Matikan server/service lokal di HP kalau sudah pakai Codespace.
- Codespace berhenti saat idle → buka lagi atau pakai GitHub Actions heartbeat kalau perlu selalu hidup.
- Free tier: 2-core / 8GB RAM — cukup untuk server + beberapa subagent, tapi jangan jalankan 2 tim multiagent bareng.
- API key masuk **GitHub Secrets** / environment, jangan pernah ditulis ke repo.
- Config `opencode.json` sudah memblokir pembacaan `*.env` — pertahankan.
