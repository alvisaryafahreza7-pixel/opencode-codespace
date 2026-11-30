# my-altare
- Platform: Altare Sandbox — Ubuntu 24.04 (Stockholm), 4 GB / 125% CPU / 40 GB
- Nama server: `nexa` (id `e375895f-4b93-4f9d-aba8-19e6a07e14e4`)
- SSH: `ssh root@se-sto07.tryaltare.ai -p 25650`
- URL: `https://t-9mvp6efr.go.altare.global`
- Peran: server OpenCode cadangan / render & build ringan
- Status: AKTIF. Supervisor `/root/.opencode/supervisor.sh` menjaga `opencode serve` + tunnel `t-9mvp6efr`.
- Password server: disimpan di `/root/.opencode/server-password` (JANGAN ditulis di file ini)
- Kalau mati: SSH lalu jalankan `bash /root/.opencode/supervisor.sh`
