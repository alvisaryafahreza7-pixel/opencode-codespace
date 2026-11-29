# Panduan Praktis Plugin opencode-ensemble (agent teams)

Sumber: `/tmp/ensemble/package/README.md` + `src/` (config.ts, index.ts, tools/*). Plugin = 14 tools. Disusun oleh `team-scout` (agent explore) via team `opencode-mobile-ui`.

## Alur kerja

1. **`team_create({ name, project_name? })`** — nama lowercase+hyphen 1-64 char, unik per proyek; pemanggil otomatis jadi lead (satu-satunya yang punya 14 tools).

2. **`team_tasks_add`** — tambah task INDEPENDEN dulu, catat ID hasil return, baru tambah task dependen:
   ```
   team_tasks_add({ tasks: [{ content, priority: "high|medium|low", depends_on: ["task_xxx"] }] })
   ```
   Aturan (`src/tools/team-tasks-add.ts`): ID tak dikenal → SELURUH batch ditolak sebelum insert; dependensi belum selesai → status "blocked", jadi "pending" setelah semua dep "completed"/cancelled; `depends_on` di-dedup; task baru hanya boleh bergantung task yang sudah ada (siklus tak mungkin 1 batch); batch atomic.

3. **`team_spawn({ name, agent: "build"|"explore"|"plan", prompt, model?, claim_task?, worktree: true|false, plan_approval: false|true })`** — spawn satu per satu. Agent read-only (explore/plan, atau permission readOnly milik host) OTOMATIS tanpa worktree + edit/bash di-deny. Worktree = branch isolasi sendiri, permission edit/bash hanya di worktree itu. `claim_task` auto-claim saat spawn. Gagal di prompt awal → rollback penuh.

4. **Koordinasi**: `team_message({ to: "lead"|"nama", text })` — maks 10KB; approve/reject hanya lead & hanya saat plan pending; `force: true` hanya lead (wake member yang sudah selesai); `model: "provider/model"` hanya lead (ganti model saat itu juga, text opsional). `team_broadcast({ text })` ke semua kecuali diri (10KB). `team_results({ from? })` WAJIB untuk ambil isi pesan lengkap (pesan ke lead terpotong saat dikirim). Task: `team_tasks_list`, `team_claim` (atomik, anti double-claim), `team_tasks_complete` (membuka dependen).

5. **Penutupan**: `team_results` → `team_shutdown({ member, force? })` → `team_merge({ member })` [squash-merge → perubahan UNSTAGED; menolak bila member belum shutdown atau ada perubahan lokal di file yang sama] → lead jalankan verifikasi → `team_cleanup`. `team_status` = snapshot; `team_view({ member, navigate })` — `navigate:true` HANYA bila user minta.

## Opsi config

Urutan: global `~/.config/opencode/ensemble.json` → project `.opencode/ensemble.json` (override per-key) → env var (override semua). Semua field opsional.

- `mergeOnCleanup=true`; `stallThresholdMs=300000`; `stallMinSteps=5`; `stallTokenThreshold=200`; `timeoutMs=1800000`; `rateLimitCapacity=10`; `dashboardPort=4747`; `dashboardHost=127.0.0.1`; `peerMessageLimit=5`; `peerMessageWindowMs=300000`
- Model: `defaultModel`, `modelPool[]`, `modelsByAgent{build:...}`, `modelAssignment "default|rotate|random"`, `promptForModels=false`. Urutan resolusi spawn: model eksplisit di `team_spawn` → `modelsByAgent` → rotasi/acak pool → `defaultModel` → model lead saat spawn → default OpenCode. Format `provider/model` (models.dev; Zen: `opencode/...`)
- `systemPromptTeamState "full|state-only|off"` (turunkan agar prefix-cache provider tak invalidasi tiap perubahan); `taskDepthLimit=0` (0=unlimited; root=depth 1); `taskDepthLimitOverflowAction "lead_resolve|user_resolve"` (alias snake_case `depth_limit` diterima)
- Env: `OPENCODE_ENSEMBLE_TIMEOUT`, `OPENCODE_ENSEMBLE_RATE_LIMIT`, `STALL_THRESHOLD_MS` (0 = nonaktif); `SPAWN_TIMEOUT_MS=120000`
- **PERMISSION WAJIB** (`opencode.json`): allow `external_directory "~/.local/share/opencode/worktree/**"` — tanpa ini terus-menerus muncul prompt persetujuan akses worktree

**Slash commands: TIDAK ADA.** Plugin hanya mendaftarkan 14 tools + hook (`tool.execute.before/after`, `experimental.chat.system.transform`, `experimental.session.compacting`, `shell.env`). Yang mendekati "command" hanya dashboard web http://localhost:4747.

## Tips

- Bentuk tim: **scout** = agent explore, `worktree:false`, model ringan, prompt "jangan edit file"; **builder** = agent build, worktree sendiri, `plan_approval:true` untuk perubahan berisiko (approve via `team_message` sebelum kode ditulis); **reviewer** = explore, `worktree:false`, spawn SETELAH merge, review diff saja. Alternatif: 2-3 builder paralel dengan slice independen + 1 reviewer.
- Mulai 2-3 teammate; spawn scout dulu, teruskan hasilnya sebagai konteks ke builder; prompt spesifik & self-contained (sebut file, batas perubahan, instruksi commit + kirim task-result).
- Jangan poll `team_status` berulang — tunggu pesan (state tim disuntik ke system prompt lead tiap turn, aman saat compaction).
- Ganti model tanpa respawn: `team_message({ to, model })`.
- Install skill companion: `npx skills@latest add hueyexe/opencode-ensemble --skill opencode-ensemble`.

## Peringatan

- Pesan maks 10KB UTF-8 (lebih = error "Message content exceeds 10KB limit"); pesan ke lead dipotong (system prompt max 500 char) → selalu `team_results`.
- Lead 14 tools; teammate hanya 6 tools kerja + 3 inspeksi (`team_results`/`status`/`view`); sub-agent TIDAK dapat team tools (diblokir, max depth 10).
- Batas otomatis: timeout 30 mnt, stall 5 mnt, rate limit 10 token/dtk, spawn circuit breaker 3 kegagalan berturut-turut.
- Runtime: Bun ≥1.0 atau Node ≥24 (`node:sqlite`); Node 20 error "Cannot find module 'node:sqlite'".
- v1 vs v2: preservasi model/agent lead best-effort di v1; variant model (`#variant`) hanya v2; env shell `ENSEMBLE_TEAM`/`ROLE`/`MEMBER`/`BRANCH` tidak disuntik di v2; navigate opt-in.
- Purge tim arsip 2 langkah: `team_cleanup({purge})` → preview + token + opsi approval persis → baru `confirm_purge:true` + `confirm_token`. Branch non-Ensemble memblokir purge.
- Plugin tanpa pin versi bisa tidak auto-update (cache, opencode#6774) → pin versi eksak.
- Hasil merge selalu unstaged — review dengan `git diff`; jangan ubah `dashboardHost` selain loopback.
