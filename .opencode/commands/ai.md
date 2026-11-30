---
description: Mode AI — subagent (1 tugas, hemat) atau multiagent (tim, max 8) lewat argumen
---
Jalankan mode AI untuk: $ARGUMENTS

Aturan (lihat AGENTS.md):
- Kalau $ARGUMENTS diawali **"subagent" / "satu" / "ringan"** → MODE SUBAGENT:
  - Pakai tool `subagent` (bukan `team_*`). Pecah jadi unit-task; tiap agent dapat SATU tugas. Jumlah nggak dibatasi. Tipe `explore` (baca/cari) atau `general` (multi-langkah). Lead rangkum hasilnya.
- Kalau $ARGUMENTS diawali **"multiagent" / "tim" / "team"** → MODE MULTIAGENT:
  - Pakai tool `team_*`. Pecah jadi task atomic, task board urutan `PLAN → WORK → CHECKED → MERGED` pakai `depends_on`.
  - Spawn max 8 teammate, tiap `team_spawn` bawa `claim_task` (1 agent = 1 tugas). Peran: scout, api-dev, qa, reviewer (+ docs/tester/security kalau perlu).
  - Koordinasi `team_message`/`team_broadcast`, jangan poll. Tutup: `team_shutdown` → `team_merge` → verifikasi → `team_cleanup`.
- Kalau nggak ada prefiks mode, **default ke subagent** (hemat RAM HP ini), dan sebut di jawaban: "Pakai mode subagent. Mau paksa tim? bilang `ai tim ...`".
- Jangan jalankan 2 tim multiagent barengan. Ringkasan akhir sebut jumlah agent & hasilnya.
