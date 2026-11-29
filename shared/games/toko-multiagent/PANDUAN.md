# 🏪 Toko Bareng Agent — mini simulasi multiagent

Sistem toko yang dijalankan tim **subagent OpenCode** berperan (kasir + stocker). Lead/mesin = `sim.py`, pemilik = user yang nonton di chat.

## Struktur
- `sim.py` — mesin simulasi (init | status | apply '<json>' | reset)
- `state.json` — state toko (kas, reputasi, stok, harga, riwayat)
- `roles/kasir.md` — prompt peran kasir (harga + promo)
- `roles/stocker.md` — prompt peran stocker (restock)
- Skill `toko-bersama` + command `/toko` — cara pakai di OpenCode

## Cara main
1. `/toko mulai` → reset state, spawn 2 subagent (kasir + stocker), ambil keputusan H1, `sim.py apply`, laporkan hasil.
2. `/toko lanjut` → pakai sesi subagent yang sama (`sessionID`) dengan state terbaru, ulangi satu hari.
3. `/toko status` → lihat state tanpa jalanin hari.
4. `/toko reset` → mulai dari hari 1, kas 200.

## Aturan tim
- Satu subagent = satu tugas (kasir cuma harga/promo, stocker cuma beli).
- Subagent pakai model gratis (config `agents.general` di `opencode.json`).
- Keluaran subagent **wajib JSON murni** supaya bisa digabung dan di-`apply`.
- Lead yang menggabungkan JSON + menjalankan `sim.py` + bikin laporan singkat.
- Bangkrut kalau kas < 0. Target: kas 1000 atau reputasi 100.
