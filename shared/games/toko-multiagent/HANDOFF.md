# Serah terima — Toko Bareng Agent

## Tugas SATU untuk sesi berikutnya
Lanjutkan simulasi toko **1 hari** dari state sekarang. Jangan kerjakan tugas lain kecuali user meminta.

## Cara (1 perintah)
Ketik `/toko lanjut`, atau ikuti skill `toko-bersama`:
1. `cd /root/projects/games/toko-multiagent && python3 sim.py status`
2. Spawn 2 subagent (kasir + stocker) dengan prompt dari `roles/*.md` + state terbaru — 1 agent = 1 tugas.
3. Gabung JSON → `python3 sim.py apply '<json>'` → lapor singkat.

## State terakhir (Hari 3)
- Kas 799 | Reputasi 64/100 | belum bangkrut
- Stok: roti 6, susu 5, kopi 3, telur 4, snack 6
- Harga: roti 11, susu 15, kopi 19, telur 10, snack 9
- Riwayat: H1 +501 (kas580), H2 +474 (kas799)

## Kalau user minta variasi (tetap 1 tugas per sesi)
- `/toko simulasi N` → fast-forward N hari (belum diimplementasi, tambahkan dulu kalau diminta)
- `/toko upgrade` → tambah peran/event (mulai dari 1 perubahan saja)
- `/toko reset` → ulang dari Hari 1
