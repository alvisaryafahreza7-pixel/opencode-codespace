# my-render
- Platform: Oracle Cloud Always Free — Ampere A1 (ARM64)
- Spesifikasi: 1 OCPU / 6 GB RAM (kuota bersama my-build: total 2 OCPU / 12 GB)
- Peran: render Blender (CPU Cycles) + ffmpeg
- Status: belum dibuat — menunggu VM dibuat & akses SSH
- URL: (diisi setelah VM aktif)
- Catatan: Blender Linux ARM64 memakai community build (Snowblaze/blender-linux-arm64), bukan build resmi. Taruh .blend di /srv/render/in, hasil di /srv/render/out. Script: vps/setup-render.sh. Jangan simpan password/token di file ini.
