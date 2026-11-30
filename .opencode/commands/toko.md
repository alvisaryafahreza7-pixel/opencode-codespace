---
description: Main/lanjutkan simulasi "toko bareng agent" — tim subagent kasir + stocker jalanin toko, lead jalankan mesin
---
Jalankan skill **toko-bersama** untuk perintah: $ARGUMENTS

- `mulai` → `python3 sim.py init`, spawn 2 subagent (kasir + stocker), jalankan Hari 1.
- `lanjut` → pakai state terbaru + kirim follow-up ke sesi subagent yang sama kalau masih ada `sessionID`, jalankan 1 hari.
- `status` → cuma tampilkan `python3 sim.py status`.
- `reset` → `python3 sim.py init` lalu laporkan state awal.

Kerjakan sesuai SKILL.md (`~/.config/opencode/skills/toko-bersama/SKILL.md`), pakai prompt peran di `/root/projects/games/toko-multiagent/roles/`, dan lapor hasilnya singkat Bahasa Indonesia.
