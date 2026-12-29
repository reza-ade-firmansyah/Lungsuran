#!/usr/bin/env bash
# Membuat folder android/ (bila belum ada) dan menambah izin INTERNET.
# Jalankan satu kali dari mana saja: bash scripts/setup_android.sh
set -euo pipefail
cd "$(dirname "$0")/.."

if [ ! -d android ]; then
  flutter create --platforms=android --project-name lungsuran --org com.lungsuran .
fi

MANIFEST=android/app/src/main/AndroidManifest.xml

# APK rilis butuh izin INTERNET di manifest utama.
if ! grep -q 'android.permission.INTERNET' "$MANIFEST"; then
  sed -i '0,/<manifest[^>]*>/s//&\n    <uses-permission android:name="android.permission.INTERNET"\/>/' "$MANIFEST"
fi

sed -i 's/android:label="[^"]*"/android:label="Lungsuran"/' "$MANIFEST"
echo "Android siap. Isi .env lalu jalankan: flutter pub get && flutter build apk --release"
