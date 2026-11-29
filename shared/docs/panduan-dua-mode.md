# Panduan: Dua Mode AI di HP Kamu

Ada **dua cara** menjalankan AI 작업 paralel. Keduanya sudah aktif & terpasang — tinggal pilih.

## 📊 Perbandingan cepat

| Aspek | `/subagent` | `/multiagent` |
|---|---|---|
| Tool yang dipakai | `subagent` (bawaan) | `team_*` (plugin ensemble) |
| Jumlah agent | **1** | **2–4** |
| Sesi/context | Ikut sesi aku (didapat sendiri) | Tiap agent punya **sesi + context window sendiri** |
| Task board | ❌ | ✅ (`plan → work → checked → merged`) |
| Pesan antar agen | ❌ | ✅ (`team_message`, `team_broadcast`) |
| Worktree isolasi | ❌ | ✅ (tiap builder punya branch sendiri) |
| Merge hasil | ❌ | ✅ (`team_merge`) |
| Boros RAM | ⭐ Hemat | ⭐⭐⭐ Berat |
| Cocok untuk | 1 tugas fokus, cepat | Tugas besarButuh riset + kode + tes + review |

## 🎯 Kapan pakai mana?

### Pakai `/subagent` kalau:
- Cari/baca satu file atau satu topik
- Review satu potong kode
- Riset cepat satu pertanyaan
- HP lagi mepet RAM atau internet lemot
- **Contoh**: `/subagent cari di repo ini di mana theme mode diatur`

### Pakai `/multiagent` kalau:
- Tugas besar yang bisa dipecah jadi beberapa bagian
- Butuh riset → implementasi → tes → review berurutan
- Mau hasil yang lebih matang dengan saling cek antar agent
- **Contoh**: `/multiagent bikin command /stats versi 2 dengan chart, tes, dan dokumentasi`

## 🔧 Cara pakai

Di **TUI** (terminal):
```
/subagent <task>
/multiagent <task>
```

Di **chat aplikasi** (seperti sekarang — slash command kadang nggak kebaca):
```
jalankan subagent: <task>
jalankan multiagent: <task>
```

## ⚠️ Catatan penting HP ini
- RAM tersedia cuma **~1GB** → jangan jalankan 2 tim multiagent barengan
- Tiap agent butuh context window sendiri = makin banyak agent, makin boros
- Mode `/multiagent` pakai plugin ensemble yang sudah terpasang di `opencode.json`
- Mode `/subagent` pakai agent bawaan: `explore` (baca/cari) dan `general` (multi-langkah)

## 🧭 Rekomendasi
Mulai dari `/subagent` untuk tugas harian. Naik ke `/multiagent` cuma kalau tugasnya beneran kompleks & kamu siap bayar RAM + token lebih.

---

Dibuat oleh tim `opencode-mobile-ui` — 2026-11-24.
