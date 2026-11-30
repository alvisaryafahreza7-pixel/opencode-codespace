---
description: Cari skill dari SEMUA repo yang tersimpan di HP, lalu pakai skill itu tanpa perlu daftarin satu-satu
---
Cari skill OpenCode untuk kebutuhan: $ARGUMENTS

Aturan wajib:
- Repo skill ada di `/root/projects/` (terutama `skills/`, `repo-top/`, `repo-video/`). Total ratusan file `SKILL.md` — **jangan baca semua**.
- Cari dengan `grep` cepat pada baris `description:` di semua `SKILL.md`:
  `grep -ril "$ARGUMENTS" /root/projects --include=SKILL.md | head -20`
  Kalau kosong, coba kata kunci Bahasa Inggris yang lebih umum (1x), lalu laporkan jujur kalau tetap nggak ketemu.
- Tampilkan maksimal **5 kandidat**: nama skill (dari frontmatter `name`), 1 baris deskripsi, dan path `SKILL.md`-nya. Tanya user mana yang dipakai kalau lebih dari 1 relevan, atau langsung pilih yang paling pas kalau jelas.
- Setelah dipilih, **baca file `SKILL.md` itu penuh** lalu ikuti instruksinya persis untuk tugas `$ARGUMENTS`.
- Jangan mengubah/menghapus skill tanpa diminta. Jangan install/clone apa pun.
- Jawab singkat Bahasa Indonesia.
