# my-altare
- Platform: Altare sandbox "nexa" (Ubuntu 24.04, 4 GB RAM, 125% CPU, 40 GB disk, Stockholm)
- SSH: `ssh root@se-sto07.tryaltare.ai -p 25650`
- URL: `https://t-9mvp6efr.go.altare.global`
- User OpenCode: `opencode` — password disimpan di `/root/.opencode/server-password` (JANGAN ditulis di file ini)
- Peran: server OpenCode cadangan / control plane, bukan mesin render/build berat
- Status: pernah AKTIF & terverifikasi `/api/info` 200. Sejak 20 Nov 2026 Altare kena **outage platform-wide** (App Runtime + Sandboxes down) → sering 502 / SSH timeout. Cek `https://status.altare.gg/api/status`.

## Topologi yang dipakai

- OpenCode dijalankan **langsung** (bukan `opencode serve --service`, yang pernah hang):
  - listen `127.0.0.1:4096`
  - password: `/root/.opencode/server-password`
- Tunnel: `altr tunnel run t-9mvp6efr --to 4096 -q` → URL stabil `t-9mvp6efr.go.altare.global`
  - jangan pakai `altr tunnel 4096 -q` (bikin URL baru)
- Supervisor: `/root/.opencode/supervisor.sh` (tiap 20 detik cek service + tunnel, restart bila mati, restart tunnel setelah 3× gagal)
  - dijalankan dengan `setsid -f bash /root/.opencode/supervisor.sh`
- Keepalive lama `/root/.opencode/keepalive.sh` hanya ping tiap 25 detik (tidak merestart)
- Sumber kebenaran: `/root/.opencode/permanent.env`, `server-password`, `tunnel-url`

## Catatan operasional

- Gejala hang: proses `opencode serve --service` hidup tapi API timeout / 000 → restart langsung dengan `opencode serve --hostname 127.0.0.1 --port 4096`.
- Gejala 502: tunnel stale → jalankan ulang `altr tunnel run t-9mvp6efr --to 4096 -q`.
- Pernah ada 404 `LocationNotFoundError` karena session reference ke `/root/projects`, direktori itu sudah dibuat.
- `altr tunnel ls` bisa minta verifikasi email akun Altare, tapi tunnel yang sudah jalan tetap berfungsi.
- Jangan simpan password/token di registry ini — pakai file lokal server.

## Recovery cepat

Dari mesin Altare:

```bash
export PATH=/usr/local/bin:/root/.opencode/bin:$PATH
setsid -f bash /root/.opencode/supervisor.sh >/root/.opencode/supervisor.out 2>&1 </dev/null

# cek lokal
curl -sS -u "opencode:$(cat /root/.opencode/server-password)" \
  http://127.0.0.1:4096/api/info

# cek publik
curl -k -sS -u "opencode:$(cat /root/.opencode/server-password)" \
  https://t-9mvp6efr.go.altare.global/api/info
```

Kalau SSH timeout dari HP/Codespace, besar kemungkinan outage Altare — tunggu insiden selesai, jangan reinstall.
