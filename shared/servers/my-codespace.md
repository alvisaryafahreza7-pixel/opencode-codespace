# my-codespace
- Platform: GitHub Codespace (repo `opencode-codespace`)
- Nama aktif: `opencode-server-gx66r7w6r9jwfwgjx` (nama lama `opencode-server-wvxx5gjx56rw2v67w` sudah tidak dipakai)
- URL permanen: `https://opencode-server-gx66r7w6r9jwfwgjx-4096.app.github.dev`
- Web UI: `https://opencode-server-gx66r7w6r9jwfwgjx.github.dev`
- Port: 4096 (**public**) | Idle timeout: 30 menit | 2 core / 8 GB RAM / 32 GB disk
- User: `opencode` — password disimpan di `~/.opencode/server-password` (JANGAN ditulis di file ini)
- Peran: **otak utama** — OpenCode, agent, skill, sinkronisasi. Altare jadi cadangan.

## Auto-start & auto-heal

- `postStartCommand` di `.devcontainer/devcontainer.json` menjalankan `bash scripts/start-server.sh`.
- GitHub Actions `codespace-keepalive.yml` tiap 15 menit: cek state → start bila Shutdown → set port 4096 public → ping. (Butuh secret `CODESPACE_TOKEN` dengan scope `codespace`; token OAuth bisa expire → perbarui bila 401.)
- Watchdog lokal di HP: `/root/projects/scripts/watchdog.sh` tiap 5 menit memanggil `keepalive.sh` (cadangan karena jadwal Actions bisa delay berjam-jam).
- Tunnel Cloudflare opsional: `~/.opencode/ensure-codespace.sh` dari `~/.bashrc` menjaga `opencode serve --port 4096` + `cloudflared`, URL ditulis ke `~/.opencode/tunnel-url`. URL quick tunnel berubah tiap restart — pakai URL `app.github.dev` di atas untuk yang stabil.

## Recovery cepat

```bash
gh api -X POST /user/codespaces/opencode-server-gx66r7w6r9jwfwgjx/start
gh codespace ports visibility 4096:public -c opencode-server-gx66r7w6r9jwfwgjx
gh codespace ssh -c opencode-server-gx66r7w6r9jwfwgjx -- \
  'bash /workspaces/opencode-codespace/scripts/start-server.sh'
```

Cek: `curl -u opencode:<password> https://opencode-server-gx66r7w6r9jwfwgjx-4096.app.github.dev/api/info`
