#!/usr/bin/env bash
# Optional: Android 14 emulator inside WSL for a smoke test of the APK (about 4 GB on D:).
# The x86_64 Google APIs image runs the arm64 APK through binary translation.
set -euo pipefail
source "$(dirname "$(readlink -f "$0")")/env.sh"
export DEBIAN_FRONTEND=noninteractive
apt-get install -y -qq --no-install-recommends libpulse0 libasound2t64 libnss3 libx11-6 libx11-xcb1 \
    libxkbfile1 libdbus-1-3 libgl1 libegl1 libxcomposite1 libxcursor1 libxi6 libxtst6 libxdamage1 \
    libxrandr2 libxkbcommon0 libdrm2 libgbm1 >/dev/null
/root/.android/bin/android-cli --no-metrics --sdk="$ANDROID_HOME" sdk install \
    emulator system-images/android-34/google_apis/x86_64 >/dev/null
echo no | avdmanager create avd --force -n homedesk -k 'system-images;android-34;google_apis;x86_64' -d pixel_6 >/dev/null
echo "== done"
