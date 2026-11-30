# Aturan Kerja Agent — Project /root/projects

## 🧩 Prinsip utama: SATU AGENT = SATU TUGAS

Setiap agent (baik subagent maupun teammate) **maksimal menerima SATU tugas yang jelas dan spesifik**.
Dilarang memberikan satu agent beberapa tugas sekaligus dengan alasan "biar sekalian" — itu yang bikin agent terbebani dan hasilnya jelek.

### Pembagian kerja wajib
-Sebelum spawn, **pecah dulu** pekerjaan besar jadi unit-task kecil yang saling independen.
-Tiap unit-task → **1 agent**.
-Tugas dibagi **rata**: jangan sampai 1 agent ngerjain 80% sementara agent lain nganggur.
-Kalau ada 5 unit-task → spawn 5 agent (masing-masing 1 tugas), bukan 1 agent dikasih 5 tugas.

## 🤖 MODE SUBAGENT — jumlah TIDAK dibatasi

- Pakai tool `subagent` (bawaan OpenCode).
- **Jumlah subagent tidak ada batasnya** — spawn sebanyak unit-task yang ada.
- Tiap subagent dapat **satu prompt, satu tugas, satu tujuan** yang self-contained (sebut file/path, batas perubahan, format output).
- Tipe: `explore` untuk baca/cari/riset (read-only), `general` untuk tugas multi-langkah.
- Subagent jalan paralel, tapi **tanpa task board, tanpa pesan antar agen, tanpa worktree**.
- Setelah semua selesai, lead yang merangkum hasilnya untuk user.

## 👥 MODE MULTIAGENT — dimaksimalkan

- Pakai tool `team_*` (plugin ensemble).
- **Jumlah teammate dimaksimalkan** sampai batas tim (default: **8 agent**). Bisa diubah lewat konfigurasi.
- Tiap teammate = **satu tugas** dari task board. Pakai `team_tasks_add` dengan task atomic, lalu `team_spawn` dengan `claim_task` agar tiap agent meng-claim tepat satu task.
- Task board wajib pakai urutan: `PLAN → WORK → CHECKED → MERGED`, dengan `depends_on` yang benar.
- Peran minimum saat tim penuh: `scout`, `api-dev`, `qa`, `reviewer`. Kelebihan agent diisi oleh peran tambahan sesuai task (mis. `docs`, `tester`, `security`).
- Koordinasi via `team_message` / `team_broadcast`. **Jangan poll `team_status` berulang** — tunggu pesan masuk.
- Tutup dengan `team_shutdown` → `team_merge` → verifikasi → `team_cleanup`.

## ⚖️ Ketentuan tambahan

- **Jangan ada agent yang nganggur** kalau masih ada task belum diambil. Kalau ada task sisa, spawn agent baru atau kirim `team_message` ke agent idle.
- **Jangan ada agent yang ngerjain tugas orang lain** kecuali agent itu memang selesai dan di-`force` oleh lead.
- Kalau satu tugas terlalu besar untuk satu agent → **pecah lagi** jadi 2+ sub-tugas, jangan dikasih ke satu agent doang.
- Ringkasan akhir ke user selalu sebut: berapa agent dipakai, tugas apa saja, dan hasil per-agent.

## ⚠️ Catatan HP (RAM mepet)
- HP ini RAM tersedia ~1GB. Mode subagent ringan → bebas spawn banyak.
- Mode multiagent berat → tetap maksimalkan sesuai aturan di atas, tapi kalau HP mulai ngelag / agent mati, kurangi jumlahnya dan beritahu user.
- Jangan jalankan 2 tim multiagent barengan.

## 🔎 Aturan cari info (cepat, tanpa disuruh)
- Untuk pertanyaan ringan yang butuh fakta dari luar (dokumentasi, berita, error, library, versi, dll): **langsung pakai Parallel MCP** (`tools.parallel.web_search`) tanpa tanya dulu. Pakai `tools.parallel.web_fetch`/`webfetch` kalau butuh isi URL tertentu.
- Untuk pertanyaan soal kode/project di HP ini: **pakai `grep`/`glob` dulu** (lokal, gratis, cepat), baru Parallel MCP kalau lokal nggak cukup.
- Jawab singkat, Bahasa Indonesia, sertakan sumber (URL) kalau dari web. Kalau nggak ketemu → bilang terus terang, jangan ngarang.
- Command `/cari` tersedia untuk dipanggil manual, tapi aturan ini berlaku otomatis juga.
- Jangan install MCP/skill search berat tambahan (Tavily/Exa/Brave MCP, dll) kalau tidak benar-benar dibutuhkan — Parallel MCP sudah cukup; nambah server = nambah beban konteks/RAM.

## ⚡ Optimasi Parallel MCP (default)
- **Batch query**: gabungkan 2-3 `search_queries` terkait dalam 1 `web_search`; jangan satu-satu kalau bisa sekaligus.
- **Search dulu, fetch seperlunya**: jawab dari excerpt kalau sudah cukup; `web_fetch` hanya untuk URL spesifik/kutipan persis/halaman yang perlu dibaca penuh.
- **Objective jelas**: isi `objective` singkat-spesifik supaya hasil relevan.
- **Mode hemat**: pakai `mode: "fast"` untuk lookup cepat; pakai `advanced` hanya saat butuh kualitas lebih tinggi.
- **Paralel aman**: panggilan search/fetch independen boleh paralel; jangan fetch semua hasil search secara default.

## 📦 Storage & task routing (OpenCode, Nov 2026)

- Repo skill: jangan `git clone` penuh — pakai `git clone --filter=blob:none --sparse` atau jalur `skillshare add`. Kepinggalin `git clone` penuh = boros storage.
- **Repo skill nggak boleh jadi pajangan**: daftarkan ke OpenCode via symlink folder skill (berisi `SKILL.md`) ke `/root/.oc-opencode2/config/opencode/skills/<nama>/` — storage nggak dobel. Sekarang 28 skill aktif (24 symlink + 4 folder asli), **dikelompokkan** di `~/.config/opencode/skills/{local,repo,docs,ui,coding,review,security,trading}/` — peta lengkap ada di `skills/manifest.txt`. Sisanya (~250 SKILL.md) dicari on-demand lewat command `/cari-skill` (greps description → baca file terpilih), jadi semua repo tetap kepake tanpa bengkak konteks.
- **Aturan Auto-Push (wajib)**: setelah selesai kerja di server mana pun, jalankan `bash scripts/push-all.sh` (di repo `opencode-codespace`) SEBELUM meninggalkan server — semua perubahan di-commit & di-push ke GitHub. Dari HP cukup `bash scripts/push-from-phone.sh` (token gh dipinjam sebentar, lalu dihapus). File sensitif (`.env`, token, secret, `server-password`) & artefak (`*.tar.gz`, `*.zip`, `*.apk`, nested repo) **tidak pernah** di-commit. GitHub = satu-satunya sumber kebenaran; HP boleh jadi klien tipis.
- `.opencodeignore` ada di `/root/projects/.opencodeignore` (node_modules/, .git/, dist/, build/, coverage/, `*.mp4`, `*.zip`, `*.bin`, `*.onnx`, dll).
- Task routing (di `/root/.oc-opencode2/config/opencode/opencode.json`): SEMUA model GRATIS di provider `opencode` (Nov 2026, saldo OpenRouter habis) — task berat → `opencode/deepseek-v4.1-flash-free` (agent `build`); task ringan → `opencode/hy4-flash-free` (subagent `general`). Model OpenRouter (sonnet/haiku) hanya dipakai lagi kalau saldo diisi.
- **Model subagent BUKAN hardcode**: nilai di `opencode.json` hanya default/fallback. Pilih model sesuai task — untuk mode tim pakai param `model` per `team_spawn` (bisa beda per teammate) dan bisa diganti tengah jalan via `team_message` + `model`.

## 🧠 4 Pilar Berpikir Komputasional (dipakai untuk task repo/skill)

Empat pilar berpikir komputasional (Wing / ISTE):
1. **Decomposition (Pemecahan)** — pecah masalah besar jadi bagian kecil.
2. **Pattern Recognition (Pengenalan Pola)** — cari pola/kesamaan yang berulang.
3. **Abstraction (Abstraksi)** — saring detail tak perlu, fokus ke inti.
4. **Algorithm Design (Desain Algoritma)** — susun langkah urut & jelas.

Penerapan di repo/skill:
- Decomposition: repo besar → pecah jadi sub-folder kecil (mis. `skills/`, `trader-*`).
- Pattern Recognition: semua repo skill punya pola sama → 1 folder skill per topik.
- Abstraction: ambil cuma yang perlu (sparse/blobless, `*.mp4`/`*.bin`/`*.onnx` di-ignore).
- Algorithm Design: `git clone --depth 1 --filter=blob:none --sparse` → `git sparse-checkout set --no-cone <pola>` → verifikasi path → ganti repo lama → cek ukuran.

## 🖥️ Multi-server (tambahan)
`shared/servers/` berisi **1 file per server**: `my-phone`, `my-codespace`, `my-altare`.
Aturan: server hanya menulis **file-nya sendiri** — jangan edit file server lain (cegah conflict).
Server baru → `bash scripts/sync-projects.sh`. Selesai kerja → `bash scripts/push-all.sh`.
Jangan pernah simpan password/token di registry server.

## Catatan server & otak agent (update 30 Nov 2026)

- **Codespace (otak utama)**: `opencode-server-gx66r7w6r9jwfwgjx`
  - URL stabil: `https://opencode-server-gx66r7w6r9jwfwgjx-4096.app.github.dev`
  - Auto-heal: GitHub Actions `codespace-keepalive.yml` + watchdog HP `scripts/watchdog.sh` → `scripts/keepalive.sh`
  - Password dibaca dari file lokal / secret, JANGAN ditulis di repo.
- **Altare (cadangan)**: server `nexa`, URL `https://t-9mvp6efr.go.altare.global`. Sejak 20 Nov 2026 ada outage platform-wide (App Runtime/Sandboxes). Detail recovery di `shared/servers/my-altare.md`.
- **Workflow tanpa server**: `.github/workflows/render-blender.yml` (render) dan `build-apk.yml` (build APK) — jalan di GitHub Actions, hasil sebagai artifact.
- **VM Oracle (rencana server permanen)**: `vps/create-free-vms.sh` + `vps/setup-opencode-server.sh` + `vps/opencode.service` + `vps/Caddyfile`.
- **Otak agent dari HP** sudah ikut ke repo: `.opencode/commands/*.md` dan `.opencode/scripts/pengawas-cek.sh`.
- Aturan emas tetap: credential/token/password tidak pernah di-commit; GitHub = satu-satunya sumber kebenaran.
