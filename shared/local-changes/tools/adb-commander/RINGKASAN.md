# ADB Commander — Ringkasan

## Fungsi
Mengubah HP Android jadi "workstation ADB" sendiri tanpa laptop/kabel. Memakai **Shizuku** untuk akses shell privileged (`shell` user), tanpa root.

Fitur utama: deteksi IP/port/pairing code wireless debugging, 28+ perintah ADB siap salin, App Manager (launch/kill/clear data/ekstrak APK/uninstall), Device Info, logcat live, screenshot & screen record, App Inspector (9 seksi), Process Monitor (CPU/RAM per proses), Intent Sender.

Min SDK 26 (Android 8.0), target SDK 36. Ada tier Free/Pro (Pro = pembelian sekali bayar via Stripe); sebagian aksi privileged terkunci Pro.

## Syarat Shizuku
- **Android 11+**: tidak butuh PC. Pasang Shizuku dari Play Store → buka → tap "Start via Wireless Debugging" → buka ADB Commander → izinkan prompt.
- **Android 10 ke bawah**: butuh PC sekali (USB) → `adb shell sh /sdcard/shizuku/start.sh`, lalu cabut kabel. Harus diulang setelah reboot.
- Tanpa Shizuku, App Inspector dan beberapa fungsi dasar tetap jalan, tapi aksi privileged tidak.

## Pasang manual di HP
1. Tap file `ADB-Commander-1.0.0.apk` di `/sdcard/Download/OpenCode` lewat file manager.
2. Izinkan "Install from unknown sources" untuk file manager itu bila diminta.
3. Pasang Shizuku, jalankan sesuai langkah di atas, lalu buka ADB Commander dan beri izin.
4. (Opsional) aktifkan Wireless Debugging di Developer Options bila Shizuku belum jalan.

## Catatan baterai
Shizuku jauh lebih ringan daripada Termux/proot: tanpa emulator Linux, tanpa layer glibc, tanpa daemon tambahan — cukup satu layanan shell sistem. Lebih hemat RAM/CPU dan lebih minim sikap wake-lock, jadi aman untuk harian. Tidak perlu menyalakan Termux/bridge sama sekali.

## Catatan file
Repo di-clone hemat (shallow + blobless + sparse): hanya README.md, app/, build.gradle.kts, settings.gradle.kts. Repo ini tidak punya file LICENSE. APK tidak di-install dari sesi ini (proot tidak punya akses install).
