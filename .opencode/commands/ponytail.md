---
description: Pangkas kode target sependek mungkin lewat review/audit dulu, tanpa mengubah perilaku.
---

LOKASI REPO (portable): semua path `/root/projects/repo-video/...` di bawah adalah contoh di HP ini. Jika folder itu tidak ada (mis. di Termux), cari folder `repo-video/` di `$HOME` atau workspace dengan `glob`/`ls`, lalu pakai path hasil pencarian itu untuk setiap referensi. Kalau tidak ketemu, katakan repo belum tersedia — jangan mengarang isi.


Target kamu adalah: `$ARGUMENTS`.

Jika `$ARGUMENTS` kosong, pakai perubahan yang belum di-commit (atau file yang sedang disebut user). Jika tetap tidak jelas, tanyakan targetnya — jangan menebak.

Baca dulu aturan ini dengan tool baca biasa (BUKAN tool `skill()`, yang tidak tersedia di sesi ini):
`/root/projects/repo-video/ponytail/skills/ponytail/SKILL.md`
Terapkan prinsip "lazy senior dev"-nya: kode terbaik adalah kode yang tidak ditulis; selesaikan masalah lengkap dengan tambahan kode paling sedikit, dan akhiri jawaban dengan singkatan apa yang tidak kamu kerjakan/cek serta risikonya.

Utamakan review/audit sebelum menyunting:
- Pahami kode target dan pemanggilnya (`grep`/`glob`/`read` biasa). Petakan semua yang terkena: caller, test, fixture, config, export.
- Cari bug, risiko (keamanan/hilang data), kode yang bisa dihapus, helper yang sudah ada di repo, dan opsi/config yang tidak dipakai. Setiap temuan harus punya contoh kasus konkret.
- Bila target berupa perubahan atau repo utuh, baca juga dengan tool baca biasa:
  `/root/projects/repo-video/ponytail/skills/ponytail-review/SKILL.md`
  `/root/projects/repo-video/ponytail/skills/ponytail-audit/SKILL.md`
  lalu laporkan temuannya dalam Bahasa Indonesia singkat, dikelompokkan: Wajib diperbaiki / Sebaiknya diperbaiki / Bisa.
- Jika yang diminta hanya review atau audit: cukup laporkan temuan, jangan ubah kode.

Memangkas kode:
- Ambil opsi pertama yang benar-benar bekerja: apakah kode itu perlu ada? apakah repo sudah punya helper/pola yang sama (pakai itu)? apakah stdlib atau fitur platform sudah cukup? apakah dependency yang terpasang sudah cukup (jangan install apa pun)? bisakah jadi satu baris? Kalau tidak, tulis kode minimum yang bekerja.
- Hapus lebih baik daripada tambah. Jangan buat abstraksi, wrapper, opsi, config, boilerplate, atau kode "nanti" yang tidak diminta. Pertahankan error handling dan validasi yang ada. Jangan pernah memangkas validasi di batas kepercayaan, keamanan, atau penanganan error yang mencegah hilang data.
- JANGAN mengubah perilaku dan JANGAN menebak: pangkas hanya bila kamu bisa membuktikan dari kode dan test bahwa hasilnya identik, termasuk edge case (kosong, nol, elemen terakhir, zona waktu). Bila ragu, jangan ubah — sebut sebagai "tidak dicek" beserta alasannya.
- Setelah menyunting, jalankan test yang relevan bila tersedia.

Laporan (singkat, Bahasa Indonesia):
- Sebut jumlah baris sebelum dan sesudah untuk tiap file yang disunting, misalnya `sebelum: 120 baris → sesudah: 87 baris (-33)`.
- Sebutkan apa yang tidak dikerjakan/tidak dicek dan risiko yang masih ada.
- Jangan tampilkan token, kredensial, atau rahasia apa pun.

Batasan: pakai tool baca/cari/edit yang sudah ada; jangan memanggil tool `skill()`, jangan menjalankan npm, install, atau plugin apa pun.
