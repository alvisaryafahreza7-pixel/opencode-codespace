---
description: Bantu tulis kode video-as-code React + Remotion (komposisi, sequence, animasi)
---

LOKASI REPO (portable): semua path `/root/projects/repo-video/...` di bawah adalah contoh di HP ini. Jika folder itu tidak ada (mis. di Termux), cari folder `repo-video/` di `$HOME` atau workspace dengan `glob`/`ls`, lalu pakai path hasil pencarian itu untuk setiap referensi. Kalau tidak ketemu, katakan repo belum tersedia — jangan mengarang isi.

Video-as-code Remotion: $ARGUMENTS

Kamu membantu menulis kode video React + Remotion untuk kebutuhan di `$ARGUMENTS`. Bertindak sebagai partner coding, bukan renderer.

Sumber referensi (baca hanya file yang dibutuhkan, jangan jelajahi seluruh repo 900M itu):
- `/root/projects/repo-video/remotion/README.md` — gambaran umum & tautan docs resmi.
- `/root/projects/repo-video/remotion/packages/example/src/WhatsNew/Root.tsx` — contoh pendaftaran `<Composition>` / `<Still>` (id, `durationInFrames`, `fps`, `width`, `height`, `defaultProps`).
- `/root/projects/repo-video/remotion/packages/example/src/WhatsNew/scenes/Intro.tsx` — contoh animasi dengan `useCurrentFrame()`, `interpolate()`, `Easing`, dan `Series`.

Alur kerja:
1. Pahami `$ARGUMENTS` (jenis video, durasi/fps, ukuran, teks/scene, gaya animasi). Kalau kurang jelas, tanya singkat atau beri asumsi default (30 fps, 1920x1080) dan sebutkan asumsinya.
2. Rujuk path absolut di atas untuk pola yang sesuai. Pakai `glob`/`grep` dulu kalau butuh contoh lain — jangan baca massal isi repo.
3. Hasilkan kode siap pakai: file `Root.tsx` (registrasi komposisi) dan komponen scene, plus `Sequence` untuk mengatur waktu tiap bagian, `interpolate()`/`spring()`/`Easing` untuk animasi berbasis frame. Sertakan import yang benar dari `remotion` dan `react`.
4. Tampilkan kode lengkap dalam blok kode, beri nama file tujuan, dan jelaskan singkat bagian mana yang diubah. Jangan tulis file ke disk kecuali user meminta eksplisit.
5. Jangan install npm, jangan jalankan `npx remotion render`, Studio, atau Chrome.

Batasan jujur: merender video butuh Node.js + browser/Chrome dan lumayan berat. HP ini cukup untuk menulis dan memeriksa kode, bukan untuk render — sebutkan bahwa render sebaiknya dilakukan di mesin yang lebih besar. Jangan pernah tampilkan token, kredensial, atau informasi rahasia.
