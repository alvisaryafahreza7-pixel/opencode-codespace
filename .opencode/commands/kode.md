---
description: Analisis kode — review bug / jelasin kode (pilih lewat argumen)
---
Analisis kode: $ARGUMENTS

Aturan command ini:
- Kalau $ARGUMENTS mengandung **"review" / "cek" / "bug"** → MODE REVIEW:
  - Review kode untuk bug, edge case, dan test yang missing.
  - Jawab singkat Bahasa Indonesia. Sebut file + nomor baris, urutkan dari yang paling parah.
- Kalau $ARGUMENTS mengandung **"jelasin" / "explain" / "apa" / "cara kerja"** → MODE JELASIN:
  - Jelasin kode dengan bahasa sederhana, alur langsar, contoh kalau perlu. Bahasa Indonesia, singkat.
- Kalau nggak jelas modenya, tanya singkat: "Mau di-review atau dijelasin?"
- Jangan ubah file apapun di kedua mode — ini read-only.
