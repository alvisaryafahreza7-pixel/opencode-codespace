#!/usr/bin/env bash
# Setup server build APK — Ubuntu 24.04 ARM64 (Oracle Ampere A1, 1 OCPU / 6 GB)
# Google hanya merilis Android SDK build-tools untuk linux-x86_64, jadi native
# binaries (aapt2/aidl/zipalign/split-select) diganti build ARM64 komunitas.
set -euo pipefail
[ "$(uname -m)" = "aarch64" ] || { echo "Script ini hanya untuk ARM64 (aarch64)"; exit 1; }
export DEBIAN_FRONTEND=noninteractive
ANDROID_HOME=${ANDROID_HOME:-/opt/android-sdk}
export ANDROID_HOME
BT=37.0.0

echo "== apt =="
apt-get update
apt-get install -y --no-install-recommends ca-certificates curl git jq unzip openssl openjdk-17-jdk-headless
java -version 2>&1 | head -n 1

echo "== Android command-line tools =="
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
zipname=$(curl -fsSL https://dl.google.com/android/repository/repository2-1.xml \
  | grep -o 'commandlinetools-linux-[0-9]*_latest.zip' | sort -V | tail -n 1)
[ -n "$zipname" ] || { echo "Gagal cari commandlinetools terbaru"; exit 1; }
curl -fsSL --retry 3 -o "$tmp/cmd.zip" "https://dl.google.com/android/repository/$zipname"
unzip -q "$tmp/cmd.zip" -d "$tmp/cmd"
rm -rf "$ANDROID_HOME/cmdline-tools/latest"
mv "$tmp/cmd/cmdline-tools" "$ANDROID_HOME/cmdline-tools/latest"

sdkmanager="$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager"
yes | "$sdkmanager" --licenses >/dev/null
"$sdkmanager" "platform-tools" "platforms;android-36" "build-tools;$BT"

echo "== ganti native build-tools ke ARM64 =="
curl -fsSL https://raw.githubusercontent.com/Commit451/android-arm-build-tools/main/install.sh \
  | bash -s -- --sdk "$ANDROID_HOME" --version "$BT"
"$ANDROID_HOME/build-tools/$BT/aapt2" version | head -n 1

echo "== override aapt2 untuk AGP 9.x =="
mkdir -p /root/.gradle
touch /root/.gradle/gradle.properties
grep -q '^android.aapt2FromMavenOverride=' /root/.gradle/gradle.properties || \
  echo "android.aapt2FromMavenOverride=$ANDROID_HOME/build-tools/$BT/aapt2" >> /root/.gradle/gradle.properties

echo "== keystore release (JANGAN di-commit) =="
mkdir -p /root/.android/keystore
if [ ! -f /root/.android/keystore/release.jks ]; then
  pass=$(openssl rand -base64 24 | tr -d '/+=')
  keytool -genkeypair -v -keystore /root/.android/keystore/release.jks \
    -alias release -keyalg RSA -keysize 2048 -validity 10000 \
    -storepass "$pass" -keypass "$pass" \
    -dname "CN=Android Build, OU=Build, O=Local, C=ID" >/dev/null
  printf 'storeFile=/root/.android/keystore/release.jks\nstorePassword=%s\nkeyAlias=release\nkeyPassword=%s\n' \
    "$pass" "$pass" > /root/.android/keystore/release.properties
  chmod 600 /root/.android/keystore/release.jks /root/.android/keystore/release.properties
fi

cat > /etc/profile.d/android.sh <<EOF
export ANDROID_HOME=$ANDROID_HOME
export PATH=\$ANDROID_HOME/cmdline-tools/latest/bin:\$ANDROID_HOME/platform-tools:\$PATH
EOF
chmod 644 /etc/profile.d/android.sh

echo "SELESAI. Build: cd project && ./gradlew :app:assembleRelease"
echo "Keystore: /root/.android/keystore/release.properties (rahasia — jangan masuk Git)"
