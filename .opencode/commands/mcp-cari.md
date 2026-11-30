---
description: Cari connector AnythingMCP di katalog lokal untuk sistem/usaha tertentu ($ARGUMENTS) dan kasih jalur pakainya di HP tanpa Docker
---

LOKASI REPO (portable): semua path `/root/projects/repo-video/...` di bawah adalah contoh di HP ini. Jika folder itu tidak ada (mis. di Termux), cari folder `repo-video/` di `$HOME` atau workspace dengan `glob`/`ls`, lalu pakai path hasil pencarian itu untuk setiap referensi. Kalau tidak ketemu, katakan repo belum tersedia — jangan mengarang isi.

Cari connector untuk sistem/usaha: $ARGUMENTS

Aturan command ini (self-contained, jalankan sendiri tanpa tanya dulu):

1. **Katalog lokal (path absolut)** — satu-satunya sumber yang dipakai:
   - `/root/projects/repo-video/anythingmcp/packages/backend/src/adapters/intl/` — direktori katalog connector berupa file `*.json`. Tiap file memuat `slug`, `name`, `description`, `instructions`, `requiredEnvVars`, dan `authType` (mis. `NONE`, `API_KEY`, `BEARER_TOKEN`, `OAUTH`).
   - Indeks yang mengimpor semua katalog: `/root/projects/repo-video/anythingmcp/packages/backend/src/adapters/catalog.ts`.
   - Subset connector tanpa kredensial: `/root/projects/repo-video/anythingmcp/packages/frontend/src/lib/demo-connectors.ts`.
2. **Cara cari** — pakai `grep`/`glob` di path absolut di atas, JANGAN baca seluruh repo, JANGAN jalankan Docker/npm/build. Cari `$ARGUMENTS` beserta alias/sinonimnya (huruf besar/kecil, nama produk, nama file JSON seperti `odoo-mcp.json`, `network-folder.json`, dll). Kalau ketemu, baca hanya file katalog `*.json` yang relevan untuk melihat `name`, `authType`, `requiredEnvVars`, dan `instructions`/URL API-nya.
3. **Laporan** — jawab singkat, Bahasa Indonesia, maksimal ~10 baris:
   - **Nama connector** (beserta `slug`-nya) hasil pencarian.
   - **Butuh kredensial?** sebutkan `authType`-nya dan apakah butuh API key / OAuth / token (atau `NONE` = tanpa kredensial). Sebutkan nama variabel env yang dibutuhkan, TAPI **jangan pernah tampilkan nilai/token/kredensial asli**.
   - **Jalur praktis di HP ini**: karena **Docker tidak tersedia di proot HP**, jangan menyarankan self-host Docker/AnythingMCP lokal. Berikan salah satu (atau keduanya, mana yang cocok):
     - akses langsung API sistem tersebut lewat `webfetch`/`curl` dari sini (pakai endpoint yang tertulis di `instructions` katalog, kredensial diisi oleh pengguna lewat variabel lingkungan, jangan ditulis di percakapan); atau
     - **MCP remote yang sudah tersedia** (endpoint `/mcp` milik sistem, mis. Odoo menyediakan MCP server sendiri) yang bisa dipanggil langsung tanpa Docker.
   - Sertakan path absolut katalog yang dipakai (minimal direktori `.../adapters/intl/` di atas).
4. **Kalau tidak ketemu** — katakan terus terang: "Connector untuk '$ARGUMENTS' tidak ada di katalog lokal `.../adapters/intl/`", lalu sebutkan 2–3 connector terdekat (mis. dari hasil `grep` nama/alias mirip) sebagai alternatif. Jangan mengarang connector.
