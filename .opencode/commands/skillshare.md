---
description: Audit dan rapikan command/skill OpenCode lokal dengan kerangka "satu sumber kebenaran" ala skillshare (baca saja kecuali diminta)
---

LOKASI REPO (portable): semua path `/root/projects/repo-video/...` di bawah adalah contoh di HP ini. Jika folder itu tidak ada (mis. di Termux), cari folder `repo-video/` di `$HOME` atau workspace dengan `glob`/`ls`, lalu pakai path hasil pencarian itu untuk setiap referensi. Kalau tidak ketemu, katakan repo belum tersedia — jangan mengarang isi.

Kerjakan untuk `$ARGUMENTS` memakai kerangka **skillshare** dari repo `/root/projects/repo-video/skillshare/` sebagai referensi, tanpa menginstall atau menjalankan CLI-nya (jangan jalankan `install.sh`, `skillshare sync`, atau perintah install apa pun).

**Prinsip yang dipakai:** satu sumber kebenaran untuk skills/agents/MCP/hooks — aturan ditulis sekali, lalu disebarkan/dipakai ulang, bukan disalin ke banyak tempat; audit dulu sebelum memakai; simpan sumber di Git supaya mudah dibawa ke mesin lain. **Jujur soal batasnya:** target sync resmi skillshare adalah Claude Code, Codex, Pi dan sejenisnya, **bukan OpenCode**. Jadi pakai prinsipnya sebagai *kerangka kelola*, bukan sinkronisasi otomatis, dan jangan pernah mengklaim OpenCode tersinkron otomatis.

**Arti `$ARGUMENTS`:**
- Kosong → audit seluruh isi `/root/projects/.opencode/commands/` dan `/root/projects/.opencode/skills/` (bila ada).
- Nama file/path → audit hanya target itu.
- `review <ref|path>` → review kode memakai pola `skillshare-code-review` (lima pass di bawah).
- Mengandung `fix` → terapkan perbaikan yang disetujui; tanpa itu, **baca saja**.

**Langkah audit (baca saja secara default):**
1. **Daftar:** `glob` semua `*.md` di `/root/projects/.opencode/commands/` dan `SKILL.md` di `/root/projects/.opencode/skills/` (lewati kalau folder tidak ada). Tampilkan nama, jumlah, dan baris `description:` dari frontmatter masing-masing.
2. **Cek duplikat & deskripsi kabur:** temukan command/skill dengan tugas yang tumpang tindih, deskripsi terlalu umum/ambiguitas trigger, frontmatter tidak sesuai format (mis. `description:` bukan satu baris, `$ARGUMENTS` tidak pernah dipakai), atau instruksi yang saling bertentangan.
3. **Cek sumber kebenaran tunggal:** kalau satu aturan diulang di beberapa file, usulkan satu file induk yang jadi acuan + referensi dari file lain, bukan salinan; tunjuk persis path:line-nya.
4. **Review kode (opsional, pola `skillshare-code-review`):** jalankan lima pass terpisah — **Correctness** (bug nyata), **Rules** (langgar `AGENTS.md`/aturan repo), **Spec** (yang diminta belum/terlewat), **Consumers** (semua pemakai konsep/konfigurasi yang berubah), **Cleanup** (duplikasi helper, kompleksitas, perbaikan khusus yang seharusnya di mekanisme umum). Verifikasi tiap temuan dengan membaca kode sendiri: `CONFIRMED` (skenario benar-benar terjadi), `PLAUSIBLE` (butuh kondisi yang tak bisa dicek, sebutkan), atau `Dropped` (jangan dilaporkan, cukup dihitung). Jangan pernah melaporkan temuan yang belum diverifikasi sebagai fakta.
5. **Lapor:** ringkas per kategori dengan `path:line`, satu kalimat klaim, dan saran konkret; pisahkan pass, jangan gabungkan peringkat lintas pass. Tulis "Perbaikan diusulkan, belum diterapkan" bila tanpa `fix`. Akhiri dengan temuan paling parah per kategori atau "bersih".

**Aturan:** Jangan menulis file selain yang diminta pengguna (command ini hanya membuat `skillshare.md`; jangan mengubah command/skill lain tanpa permintaan eksplisit `fix`). Jangan menampilkan token, kredensial, atau data sensitif. Jangan commit/push/komen GitHub tanpa diminta. Jawab singkat dalam Bahasa Indonesia.
