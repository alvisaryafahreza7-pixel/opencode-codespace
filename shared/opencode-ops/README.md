# OpenCode Ops

Dua hal yang dirapikan di sini:

1. **On-device (HP ini)** — alat untuk melihat beban server, memori, cache, dan plugin. Tidak ada yang mematikan sesi yang sedang berjalan.
2. **VPS** — paket instalasi OpenCode server di VPS Ubuntu/Debian, hanya mendengar di loopback, plus panduan akses aman dan migrasi.

## Isi

```
opencode-ops/
├── bin/
│   ├── oc-status.sh      # laporan beban server di HP (read-only)
│   └── oc-export-db.sh   # backup database sesi secara konsisten
└── vps/
    ├── install.sh        # installer VPS (root, Ubuntu/Debian)
    └── README.md         # langkah deploy + akses + migrasi
```

## On-device: fakta dari HP ini

- Server berjalan sebagai `opencode2 serve --hostname 127.0.0.1 --port 4098`.
- `opencode2 service status` menunjukkan **stopped** — jadi ini bukan background service biasa, melainkan proses `serve` milik app. Karena itu `opencode service stop` **tidak** mematikan server ini.
- Server memakai sekitar **300 MB RAM**; saat idle beban CPU rendah.
- Plugin `@hueyexe/opencode-ensemble` terpasang, tetapi tidak ada tim/subagent yang aktif.
- Cache OpenCode sekitar **794 MB** (makan storage, bukan baterai).
- `warming` tidak aktif (default `false`), jadi tidak ada request model periodik dari fitur itu.

## Yang benar-benar menghemat baterai di HP

1. **Tutup app** saat tidak dipakai — proses `serve` ikut berhenti. Ini satu-satunya cara efektif untuk benar-benar mematikan server on-device.
2. **Hindari build/install besar dan file watcher** di HP; itu yang membuat CPU dan swap bekerja keras.
3. **Satu sesi aktif** pada satu waktu; tutup tab/sesi yang sudah selesai.
4. **Jangan paksa matikan battery optimization** kecuali memang butuh sesi tetap hidup — itu menambah konsumsi.
5. **Jangan hapus cache** hanya untuk menghemat baterai; cache 794 MB itu mempercepat start dan justru menghemat kerja ulang.

Jalankan pemeriksaan kapan saja:

```sh
bash /root/projects/opencode-ops/bin/oc-status.sh
```

## Pindah ke VPS

Lihat `vps/README.md`. Ringkasnya:

```sh
# di VPS, sebagai root
sudo bash install.sh
```

Lalu dari laptop/HP, buka tunnel:

```sh
ssh -N -L 4096:127.0.0.1:4096 root@IP_VPS
```

dan jalankan client:

```sh
OPENCODE_PASSWORD='...' opencode --server http://127.0.0.1:4096
```

Server VPS sengaja **tidak** membuka port ke internet. Akses lewat SSH tunnel, atau Tailscale + firewall jika memang perlu langsung dari HP.
