# Deploy OpenCode di VPS

Panduan ini memasang OpenCode server di VPS Ubuntu/Debian sebagai systemd service,
dengan user khusus dan hanya mendengar di `127.0.0.1`. Tidak ada port yang dibuka
ke internet; akses lewat SSH tunnel (atau Tailscale + firewall).

## Prasyarat

- VPS Ubuntu 22.04/24.04 atau Debian 12 (arsitektur x64/arm64).
- Akses root/sudo lewat SSH.
- `install.sh` sudah di-upload ke VPS, misalnya:

```sh
scp opencode-ops/vps/install.sh user@IP_VPS:/tmp/
```

## 1. Install

```sh
ssh user@IP_VPS
sudo bash /tmp/install.sh
```

Yang dilakukan installer:

- Memasang dependensi dasar (`curl`, `tar`, `unzip`, `openssl`) bila belum ada.
- Membuat user `oc` dan folder `/home/oc/projects`.
- Menginstall OpenCode untuk user tersebut lewat installer resmi.
- Membuat password acak di `/etc/opencode-vps.env` (mode `600`).
- Membuat systemd unit `opencode.service` dengan `--hostname 127.0.0.1 --port 4096`.
- Menjalankan dan mengaktifkan service saat boot.

Ubah port/user bila perlu:

```sh
sudo OPENCODE_PORT=5000 OPENCODE_USER=oc bash /tmp/install.sh
```

## 2. Ambil password

```sh
sudo cat /etc/opencode-vps.env
```

Jangan tampilkan output ini di tempat publik.

## 3. Akses aman lewat SSH tunnel

Di laptop/PC:

```sh
ssh -N -L 4096:127.0.0.1:4096 user@IP_VPS
```

Biarkan terminal itu terbuka. Di terminal lain:

```sh
OPENCODE_PASSWORD='<password>' opencode --server http://127.0.0.1:4096
```

Web UI juga tersedia di `http://127.0.0.1:4096`; browser akan meminta Basic auth
dengan user `opencode` dan password tadi.

Tes API:

```sh
curl -u opencode:'<password>' http://127.0.0.1:4096/api/info
```

## 4. Tailscale (opsional)

Tailscale berguna kalau ingin tetap privat tapi diakses dari jaringan berbeda.

**Cara paling aman:** server tetap `127.0.0.1`, lalu SSH tunnel di atas Tailscale:

```sh
ssh -N -L 4096:127.0.0.1:4096 user@nama-vps.tailnet.ts.net
```

**Akses langsung dari HP:** server harus mendengar di interface Tailscale, dan
firewall wajib membatasi hanya subnet Tailscale.

1. Install Tailscale di VPS dan HP, login ke tailnet yang sama.
2. Ubah `--hostname 127.0.0.1` menjadi `--hostname 0.0.0.0` di
   `/etc/systemd/system/opencode.service`.
3. Buka port hanya untuk Tailscale:

```sh
sudo ufw allow from 100.64.0.0/10 to any port 4096 proto tcp
sudo systemctl daemon-reload
sudo systemctl restart opencode
```

4. Di app HP, isi server address `http://100.x.y.z:4096` dan password dari
   `/etc/opencode-vps.env`.

Jangan buka port 4096 ke `0.0.0.0/0`. Password tetap wajib.

## 5. Migrasi riwayat sesi dari HP

Database sesi di HP ada di `/root/.oc-opencode2/data/opencode/opencode.db`.
Di VPS, OpenCode memakai lokasi default `~oc/.local/share/opencode/opencode.db`.

**Di HP:**

```sh
bash /root/projects/opencode-ops/bin/oc-export-db.sh
```

Perintah ini membuat backup konsisten (SQLite backup API) dan mode `600`.
Lalu kirim ke VPS:

```sh
scp ~/opencode-backup-*.db user@IP_VPS:/tmp/
```

**Di VPS:**

```sh
sudo systemctl stop opencode
sudo install -d -o oc -g oc -m 700 /home/oc/.local/share/opencode
sudo install -o oc -g oc -m 600 /tmp/opencode-backup-*.db /home/oc/.local/share/opencode/opencode.db
sudo rm -f /home/oc/.local/share/opencode/opencode.db-wal /home/oc/.local/share/opencode/opencode.db-shm
sudo systemctl start opencode
```

Catatan:

- Backup berisi riwayat percakapan; jangan di-commit dan hapus dari `/tmp` setelah selesai.
- Pastikan versi OpenCode di VPS sama atau lebih baru dari HP. Database bisa dimigrasikan
  otomatis, tapi tetap backup dulu.
- Kalau tidak ingin memindahkan riwayat, lewati bagian ini.

## 6. Operasional

```sh
systemctl status opencode --no-pager
journalctl -u opencode -f
sudo systemctl restart opencode
```

Update OpenCode:

```sh
sudo -u oc -H bash -lc 'curl -fsSL https://opencode.ai/v2/install | bash'
sudo systemctl restart opencode
```

## 7. Uninstall

```sh
sudo systemctl disable --now opencode
sudo rm -f /etc/systemd/system/opencode.service /etc/opencode-vps.env
sudo systemctl daemon-reload
```

Data di `/home/oc` tidak dihapus. Hapus manual kalau memang tidak diperlukan:

```sh
sudo rm -rf /home/oc
sudo userdel oc
```

## Keamanan

- Server hanya loopback; jangan mengganti ke `0.0.0.0` tanpa firewall.
- `cors` bukan pengganti autentikasi.
- Gunakan SSH key, bukan password SSH.
- Jalankan sebagai user khusus (`oc`), bukan root.
- OpenCode bisa menjalankan shell; perlakukan VPS ini sebagai mesin kerja, bukan
  tempat menyimpan kredensial lain.
