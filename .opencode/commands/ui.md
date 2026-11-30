---
description: Audit, perbaiki, lalu jalankan UI/frontend — pakai skill impeccable + frontend-design dan UI kit lokal
---
Kerjakan UI untuk: $ARGUMENTS

Workflow wajib (Bahasa Indonesia, ringkas):

1. **Tentukan target**: path file/folder dari `$ARGUMENTS`. Kalau kosong, **tanya pakai teks biasa** (jangan pakai tool pilihan — UI-nya nggak muncul saat app di background).
2. **Baca dulu**: `grep`/`glob` file `.html`, `.css`, `.js`, `.tsx` di target. Pahami struktur sebelum mengubah.
3. **Audit** — muat & ikuti skill `impeccable`: cek hierarchy, layout, tipografi, warna, motion, aksesibilitas, responsive, edge case. Tampilkan temuan **ranked** sebelum mengubah.
4. **Perbaiki** — muat & ikuti skill `frontend-design` untuk arah visual yang disengaja (bukan templated). Pakai ulang komponen dari `/root/projects/workspace/ui-kit/components.css` + `components.js` kalau cocok (copy class-nya, jangan link CDN).
5. **Jalankan** — kalau target bisa dibuka di browser, mulai server lokal di folder target:
   `python3 -m http.server <PORT> --bind 127.0.0.1` (pilih PORT kosong), lalu kasih link `http://127.0.0.1:<PORT>` ke user.
6. **Lapor**: daftar perubahan (file + apa yang diubah), temuan yang sudah diperbaiki vs belum, dan link server kalau ada.

Catatan:
- Saya **nggak bisa melihat layar langsung** (Playwright/chromium belum terpasang) — validasi berdasarkan kode, bukan screenshot. Jangan klaim sudah cek visual.
- HP RAM mepet: jangan install browser/framework tanpa izin.
- Jangan hapus file user; simpan perubahan inkremental dengan `edit`.
