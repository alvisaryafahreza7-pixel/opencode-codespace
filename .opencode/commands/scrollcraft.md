---
description: Buat atau review website scroll-driven premium memakai aturan scroll-craft dari repo lokal
---

LOKASI REPO (portable): semua path `/root/projects/repo-video/...` di bawah adalah contoh di HP ini. Jika folder itu tidak ada (mis. di Termux), cari folder `repo-video/` di `$HOME` atau workspace dengan `glob`/`ls`, lalu pakai path hasil pencarian itu untuk setiap referensi. Kalau tidak ketemu, katakan repo belum tersedia — jangan mengarang isi.

Scroll-craft: $ARGUMENTS

Command ini memakai repo `/root/projects/repo-video/scroll-craft/` yang sudah ada di HP ini. Jangan panggil tool `skill()` (tidak tersedia di sesi ini), jangan install package apa pun, dan jangan pernah menampilkan token, API key, atau kredensial.

## Langkah wajib
1. Baca dulu file absolut ini, bukan versi ringkas: `/root/projects/repo-video/scroll-craft/plugins/nateherk-design/skills/scroll-craft/SKILL.md`. Ikuti seluruh aturannya untuk permintaan $ARGUMENTS (membuat atau mereview website scroll-driven).
2. Baca referensi yang dibutuhkan dari folder yang sama, pakai path absolut juga: `references/hero-depth.md` (hero berlapis), `references/devices.md` (perangkat/scroll device), `references/worlds.md`, `references/uniqueness.md`, `references/feel.md`, `references/taste.md`, `references/template.html`, `references/assets.md`, `references/verify.md`, `references/approved-collection.md`. Sesuaikan dengan kebutuhan tugas; jangan menghafal pola satu contoh.
3. Perlakukan SKILL.md sebagai sumber kebenaran. Kalau instruksi di bawah berbenturan dengan SKILL.md, ikuti SKILL.md, dengan pengecualian khusus HP ini di bagian "Batasan HP" di bawah.

## Aturan inti yang harus dipegang
- **Variasi device:** pakai minimal 4 keluarga device berbeda, jangan dua device yang sama berurutan, dan maksimal dua adegan `scrub` (video termahal). Tiap section harus berbeda perilakunya; lima section yang identik itu satu section diulang lima kali.
- **World photographic:** dunia default-nya fotografi/realistik, bukan claymation/low-poly/diorama matte. Kecuali mereknya memang ilustratif secara sah, jangan pakai gaya clay.
- **Tanpa continuous chain:** jangan bangun satu penerbangan kamera tanpa potongan kecuali brief-nya memang eksplisit "satu perjalanan tanpa henti". Variasi device membuat transisi hilang dengan sendirinya tanpa rantai video yang mahal dan rapuh.
- **Hero berlapis:** rencanakan plane background, subjek, foreground, dan atmosfer yang bergerak independen sebelum membuat aset. Depth harus terlihat dari pemisahan, occlusions, dan perbedaan gerak yang terkendali; headline tetap terbaca dan adegan bercerita satu hal. Gunakan clean plate / alpha cutout asli, contact anchor bersama, tipografi di antara plane, koreografi scroll yang restrained. Saat reduced motion, kedalaman tetap ada secara statis.
- **Art-direct mobile:** komposisi mobile dirancang terpisah sejak awal (bukan hasil scale-down): clip portrait, tap target membesar, lerp sentuh, dan uji reduced motion. Mobile bukan sekadar pass terakhir.
- **Hindari AI slop:**
- Periksa dulu apakah user sudah punya aset nyata (foto, video, brand kit); aset nyata selalu menang.
  - Satu style preamble identik dipakai ulang verbatim untuk semua prompt jika generasi aset memang perlu.
  - Lihat setiap gambar yang dihasilkan sebelum dipakai; roll ulang frame buruk daripada mengirimnya.
  - Encode video untuk scrubbing (GOP rapat), bukan sekadar playback, dan tanpa audio.
  - Teks selalu markup asli (`<h1>`, `<p>`, tautan nyata, urutan baca benar), jangan pernah dipanggang ke dalam gambar.
  - Dilarang: eyebrow di semua section, `01 / 06` counter, panah/"scroll to explore", em dash di teks tampilan, copy center di semua act, statistik hasil karangan, `transition: all` atau animasi width/height/top/left, gradient text/neon glow/shadow tanpa offset, full-frame dark overlay untuk kontras, dan akhir yang fade-out jadi footer. Kontras diperbaiki dengan scrim hanya di bawah teks.
  - Satu signature move bespoke di halaman ini; engine tidak diedit, pakai JS di halaman yang digerakkan dari `--sc-p` dan atribut `data-sc-*` sendiri.
- **Struktur dan feeling dulu:** tulis BRIEF.md (8 topik, feeling curve satu baris per act, satu peak, "tell-someone" sentence) sebelum merencanakan act; tentukan grammar dan signature move, cek fingerprint gate, lalu baru susun score table device per beat. Dua act bersebelahan tidak boleh punya feeling sama; peak mendapat rentang scroll terbesar dan silence sebelum itu.
- **HTML/CSS nyata:** jika diminta membuat, tulis file HTML dan CSS sungguhan di workspace proyek (mulai dari `references/template.html`), bukan cuma deskripsi atau konfigurasi. Salin engine `engine/scrollcraft.js` dan `engine/scrollcraft.css` ke folder build bila tersedia; jangan edit engine-nya, cukup override token (`--sc-canvas`, `--sc-surface`, `--sc-ink`, `--sc-ink-soft`, `--sc-accent`, `--sc-accent-ink`, `--sc-font-display`, `--sc-font-text`) dan tulis markup sendiri. Jika diminta review, periksa file yang ada terhadap aturan di atas dan sebut temuan beserta path + nomor baris.

## Batasan HP ini (wajib)
- Tool `skill()` tidak ada; baca file SKILL.md dan referensinya langsung dengan tool baca file biasa.
- Tool browser/headless tidak tersedia di sesi ini. **Jangan klaim sudah verifikasi visual di browser.** Cukup sebutkan langkah verifikasi manual untuk user: buka file di browser HP, scroll perlahan dari atas ke bawah, cek tiap posisi (desktop/lebar HP dan reduced motion), pastikan video maju, teks kontras, tidak ada dead scroll, dan peak benar-benar paling menonjol.
- Jangan install apa pun (npm, pip, playwright, ffmpeg, dll.). Jika preflight/doctor butuh alat yang tidak ada, laporkan apa yang terlewat tanpa menginstalnya diam-diam.
- Jika aset perlu digenerate tapi kredensial tidak tersedia, jangan minta atau tampilkan kredensial; pakai aset yang sudah ada atau placeholder yang jelas, dan sebutkan keterbatasannya.
- Jangan menulis file selain yang diminta user (mis. file HTML/CSS yang diminta); jangan menyalin seluruh repo atau membuat filesample acakan.

## Ringkasan laporan
Sebut: grammar yang dipilih dan alasannya, signature move, hasil fingerprint gate, journey + feeling curve + peak, score table device per beat, file yang dibuat/di-review, dan langkah verifikasi manual yang harus dilakukan user. Jangan klaim verifikasi visual yang tidak bisa dilakukan di sini.
