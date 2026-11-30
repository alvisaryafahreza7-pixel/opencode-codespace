---
description: Checkpoint sesi — simpan, simpan-lanjut, list, baca & lanjut dari checkpoint
---
Kelola checkpoint sesi: $ARGUMENTS

Semua file checkpoint ada di `/root/projects/` dengan prefiks `ringkasan`. Format isi (Bahasa Indonesia, padat):

```md
# Ringkasan Sesi — <tanggal>

## Objective
## Requirements
## Decisions
## Work State
### Selesai / ### Aktif / ### Blocked
## Files Penting
## Context Teknis   (JANGAN tulis token/password — cukup sebut "tersimpan di config")
## Next Move        (3–5 langkah konkret)
```

## MODE (pilih dari $ARGUMENTS)

### 1. `list` / `daftar`
- Cari semua file `/root/projects/ringkasan*.md` pakai `glob`.
- Tampilkan tabel: nama file, ukuran, tanggal modifikasi.
- Kalau nggak ada: "Belum ada checkpoint."

### 2. `simpan` (tanpa nama) atau `ringkas`
- Tulis/timpa `/root/projects/ringkasan-sesi.md` (file utama).
- Konfirmasi: "Checkpoint utama tersimpan."

### 3. `simpan <nama>`
- Contoh: `/checkpoint simpan harian` → `/root/projects/ringkasan-harian.md`
- Contoh: `/checkpoint simpan 2026-11-24` → `/root/projects/ringkasan-2026-11-24.md`
- Nama dibersihkan: lowercase, spasi → `-`, tanpa karakter aneh.
- Kalau file sudah ada → **timpa**, tapi sebut di konfirmasi: "Checkpoint <nama> ditimpa (versi lama terhapus)."
- Konfirmasi: "Checkpoint <nama> tersimpan di <path>."

### 4. `baca` / `lanjut` (tanpa nama)
- Baca `/root/projects/ringkasan-sesi.md`.
- Kalau nggak ada, cek apakah ada checkpoint lain → kalau ada, sebut daftarnya & tanya mau baca yang mana. Kalau nggak ada sama sekali: "Belum ada checkpoint — jalankan `/checkpoint simpan` dulu."

### 5. `baca <nama>` / `lanjut <nama>`
- Baca `/root/projects/ringkasan-<nama>.md`.
- Kalau nggak ada: "Checkpoint <nama> nggak ada. Yang tersedia: <daftar>."

### 6. `simpan-lanjut` / `ringkas-lanjut`
- Jalankan mode 2 (`simpan`) dulu — tulis/timpa checkpoint utama.
- Lanjut **tanpa jeda** ke mode 4 (`baca`), lalu jalankan `Next Move` paling atas sesuai aturan "SETELAH BACA".
- Konfirmasi akhir gabungan (maks 5 baris): "Checkpoint utama tersimpan. Terbaca. Terakhir: <Objective>. Siap lanjut dari: <Next Move pertama>." Lalu langsung kerjakan Next Move itu.

## SETELAH BACA
- Konfirmasi singkat (maks 5 baris): "Checkpoint <nama> terbaca. Terakhir: <Objective>. Siap lanjut dari: <Next Move pertama>."
- **Langsung kerjakan Next Move paling atas.** Jangan nanya ulang yang sudah ada di ringkasan.
- Cek dulu kondisi aktual (misal `opencode2 mcp list` / status plugin) sebelum keputusan — sesi bisa restart.
- Jangan tampilkan kredensial/token.
- Jawab Bahasa Indonesia, ringkas.

## DEFAULT
Kalau $ARGUMENTS kosong atau nggak dikenali → anggap sebagai `baca`.
