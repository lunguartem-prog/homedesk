#!/usr/bin/env bash
# Starts the emulator (emulator-setup.sh), installs dist/*arm64-v8a.apk, launches it and saves a
# screenshot and the logcat to the folder given as $1.
#   wsl -d Ubuntu-24.04 -u root -- bash /mnt/d/Projects/HomeDesk/scripts/android/smoke-test.sh /mnt/d/DevTools/homedesk/smoke
set -uo pipefail
HERE=$(dirname "$(readlink -f "$0")")
source "$HERE/env.sh"
OUT=${1:?output folder}
mkdir -p "$OUT"
APK=$(ls "$(dirname "$(dirname "$HERE")")"/dist/*arm64-v8a.apk | tail -n 1)
PKG=ru.mlungu.homedesk

"$ANDROID_HOME/emulator/emulator" -avd homedesk -no-window -no-audio -no-boot-anim -no-snapshot \
    -wipe-data -no-metrics -gpu swiftshader_indirect -memory 4096 > "$OUT/emulator.log" 2>&1 &
emulator=$!
trap 'adb emu kill >/dev/null 2>&1; wait $emulator' EXIT

timeout 300 adb wait-for-device || { echo "emulator did not appear"; tail -n 15 "$OUT/emulator.log"; exit 1; }
for _ in $(seq 150); do
    [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ] && break
    sleep 2
done
echo "booted: $(adb shell getprop sys.boot_completed | tr -d '\r'), ABIs: $(adb shell getprop ro.product.cpu.abilist | tr -d '\r')"
sleep 20
adb install "$APK" || exit 1
adb logcat -c
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
sleep 60
echo "process id: $(adb shell pidof "$PKG" | tr -d '\r')"
adb exec-out screencap -p > "$OUT/screen.png"
adb logcat -d > "$OUT/logcat.txt"
echo "crash lines: $(grep -cE 'FATAL EXCEPTION|UnsatisfiedLinkError|panicked at|Fatal signal' "$OUT/logcat.txt")"
grep -E 'FATAL EXCEPTION|UnsatisfiedLinkError|panicked at|Fatal signal' "$OUT/logcat.txt" | head -n 10
! grep -qE 'FATAL EXCEPTION|UnsatisfiedLinkError|panicked at|Fatal signal' "$OUT/logcat.txt"
