# Ringkasan — android-storage-visualizer

Repo: https://github.com/RootDeveloperDS/android-storage-visualizer (clone hemat: `--depth 1 --filter=blob:none --sparse`).

## Fungsi
- Memindai seluruh `/storage` di perangkat Android lewat ADB (`du -ak /storage`), lalu menghasilkan treemap HTML interaktif `storage_visualisation.html` (Plotly).
- Memisahkan Internal Storage (`/storage/emulated/0`) dan SD fisik (`/storage/XXXX-XXXX`), dengan hover: ukuran MB/GB, porsi folder induk, porsi total, serta daftar 15 konsumen terbesar.
- File < 1 MB dikelompokkan sebagai "Small Files"; folder parent dibuang agar treemap tidak error.

## Prasyarat
- Python 3.8+ — tersedia di sesi ini (3.12.3).
- `adb` dari Android SDK Platform Tools — tidak tersedia di sesi ini.
- `uv` opsional (fallback ke pip) — tidak tersedia di sesi ini.
- USB debugging aktif, perangkat tersambung & di-otorisasi; dependensi: `pandas>=2.0.0`, `plotly>=5.15.0`.

## Pemakaian dari PC
1. Clone repo, sambungkan HP via USB, jalankan `start.bat` (Windows).
2. Script membuat `.venv`, memasang pandas + plotly via uv/pip, lalu `adb shell "du -ak /storage 2>/dev/null || true" > raw_storage.txt`.
3. Jalankan `python storage_analyser.py`; laporan `storage_visualisation.html` otomatis dibuka di browser.
4. Manual: letakkan `raw_storage.txt` di folder repo lalu jalankan `python storage_analyser.py`.

## Keterbatasan nyata di sesi proot HP ini
- `adb` tidak ada di PATH; ADB/bridge tidak dijalankan, jadi scan langsung tidak mungkin dari sini.
- `/storage/82AF-08F2` (SD fisik) tidak ter-bind di proot; yang terlihat hanya `/storage/emulated/0` dan `/sdcard`.
- `start.bat` adalah script Windows dan `os.system("start ...")` memerlukan `cmd`, tidak bisa di sini.
- pandas/plotly belum dipasang dan belum ada `raw_storage.txt`; tidak ada LICENSE, pyproject.toml, atau uv.lock di repo (isi: README.md, requirements.txt, storage_analyser.py, start.bat, .gitignore).
