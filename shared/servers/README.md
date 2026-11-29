# Server Registry — satu server = satu file

Workspace bersama ada di GitHub (repo `opencode-codespace`). Tiap server hanya **boleh menulis file-nya sendiri** di folder ini — jangan edit file server lain (cegah conflict, sesuai prinsip satu agen = satu tugas).

Format tiap file: platform, peran, URL akses, status, catatan sinkron.

Aturan:
- Setelah selesai kerja → `bash scripts/push-all.sh` (atau dari HP `bash scripts/push-from-phone.sh`)
- Server baru → `bash scripts/sync-projects.sh`
- Jangan simpan password/token di sini — pakai Secrets / file lokal masing-masing server.

Daftar server: `my-phone`, `my-codespace`, `my-altare`.
