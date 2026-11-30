---
description: Terapkan kosakata desain Impeccable (polish/bolder/critique/audit) ke UI — repo skill ini mendukung OpenCode, dipakai langsung tanpa npx install
---

LOKASI REPO (portable): semua path `/root/projects/repo-video/...` di bawah adalah contoh di HP ini. Jika folder itu tidak ada (mis. di Termux), cari folder `repo-video/` di `$HOME` atau workspace dengan `glob`/`ls`, lalu pakai path hasil pencarian itu untuk setiap referensi. Kalau tidak ketemu, katakan repo belum tersedia — jangan mengarang isi.

Jalankan Impeccable untuk: $ARGUMENTS

Command ini self-contained. **Jangan panggil tool `skill()`** (tidak tersedia di sini) dan **jangan install/npx/Docker**. Baca file repo berikut langsung dengan tool `read`:

- SKILL.md (wajib): `/root/projects/repo-video/impeccable/.agents/skills/impeccable/SKILL.md` — baca bagian **Setup** dan **Commands**, lalu ikuti prinsip inti, mode, routing, dan aturannya.
- Direktori referensi: `/root/projects/repo-video/impeccable/.agents/skills/impeccable/reference/`

Aturan kerja:

1. Tentukan sub-command dari `$ARGUMENTS` dan baca **hanya referensi yang relevan**, dengan pemetaan ini:
   - `polish` → `reference/polish.md` (perbaikan akhir, preserve identitas yang ada)
   - `bolder` → `reference/bolder.md` (amplifikasi bagian yang diminta, sisanya tak berubah)
   - `critique` → `reference/critique.md` + `reference/critique-rubric.md` (review UX dua penilaian, skor, temuan prioritas)
   - `audit` → `reference/audit.md` (cek teknis a11y/perf/theming/responsive, skor 0–4 per dimensi); untuk iOS/Android/adaptive baca `reference/audit.native.md`
   - Permintaan desain umum/tanpa sub-command jelas → ikuti **Routing** di SKILL.md (baca `reference/routing.md` bila perlu menu).
2. Segera sebelum menyunting UI apa pun, baca `reference/craft-floor.md` (kualitas minimum, larangan absolut, refleks). Jangan dibaca untuk pekerjaan rencana/review saja.
3. Setup/context: SKILL.md meminta menjalankan launcher `<skill-base-dir>/scripts/impeccable context` sekali per sesi. Boleh dicoba sekali bila tersedia; **pada penolakan/kegagalan pertama jangan ulangi** — sampaikan dulu "Context loading did not run; I'll read the existing project context directly.", lalu baca `PRODUCT.md` dan `DESIGN.md` yang sudah ada tanpa mengarang konteks, tetap lanjutkan langkah 2 dan kerjakan dengan tool yang ada.
4. Terapkan ke UI/file yang disebut user: periksa dulu kode dan tampilan/target yang ada, lalu hasilkan **perubahan kode konkret** untuk `polish`/`bolder`, atau **review tertulis konkret** (temuan + lokasi + severity + rekomendasi) untuk `critique`/`audit`. Jika konsepnya salah, katakan terus terang dan sarankan arah lain alih-alih menyelundupkan desain baru.
5. Verifikasi dengan membaca hasil/edit yang dibuat dan mengecek state yang relevan; gunakan screenshot/headless browser hanya bila tersedia dan hentikan setelah selesai.
6. Batasan: ubah **hanya file/target yang diminta user** — jangan menulis `PRODUCT.md`, `DESIGN.md`, snapshot, atau file lain di luar scope. Jangan menampilkan token/kredensial atau data sensitif. Jawab singkat dalam Bahasa Indonesia.
