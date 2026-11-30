---
description: Baca semua media (gambar/PDF) di folder Download
---
Cari semua file media di /sdcard/Download beserta subfoldernya, tampilkan daftarnya (nama file + ukuran), lalu baca isinya.

!`find /sdcard/Download -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.gif' -o -iname '*.bmp' -o -iname '*.pdf' \) -printf '%p  (%k KB)\n' 2>/dev/null | sort | head -60`

Setelah daftar muncul:
- Baca setiap file gambar pakai tool `read` dan jelaskan isinya singkat dalam Bahasa Indonesia.
- Untuk PDF, baca juga dan rangkas isinya.
- Kalau file-nya lebih dari 10, bacalah 10 dulu lalu tanya mau lanjut atau tidak.
- Jangan pernah tampilkan isi file yang sensitif (credential, token, password).
