# my-build
- Platform: Oracle Cloud Always Free — Ampere A1 (ARM64)
- Spesifikasi: 1 OCPU / 6 GB RAM (kuota bersama my-render: total 2 OCPU / 12 GB)
- Peran: build APK (JDK 17 + Android SDK + Gradle)
- Status: belum dibuat — menunggu VM dibuat & akses SSH
- URL: (diisi setelah VM aktif)
- Catatan: SDK build-tools bawaan Google x86_64, diganti ARM64 via Commit451/android-arm-build-tools; AGP 9.x butuh android.aapt2FromMavenOverride. Keystore di /root/.android/keystore (JANGAN di-commit). Script: vps/setup-build.sh. Jangan simpan password/token di file ini.
