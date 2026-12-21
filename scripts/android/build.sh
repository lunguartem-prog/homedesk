#!/usr/bin/env bash
# Builds the signed arm64-v8a release APK inside WSL. Started by build.ps1, which passes
# HD_KEYSTORE and HD_KEY_PASS (and optionally HD_BUILD_NUMBER) through the environment.
# Same steps as the Android job in client/.github/workflows/flutter-build.yml.
set -euo pipefail
HERE=$(dirname "$(readlink -f "$0")")
source "$HERE/env.sh"
: "${HD_KEYSTORE:?run build.ps1}" "${HD_KEY_PASS:?run build.ps1}"

PROJECT=$(dirname "$(dirname "$HERE")")
WIN=$PROJECT/client
SRC=$HD_ROOT/src
export CARGO_TARGET_DIR=$HD_ROOT/target

echo "== sources (committed state of the client repository)"
git config --global safe.directory '*'   # this distribution is only used for this build
[ -d "$SRC/.git" ] || git clone -q "$WIN" "$SRC"
git -C "$SRC" fetch -q origin
git -C "$SRC" checkout -q -f "$(git -C "$WIN" rev-parse HEAD)"
sub=$(git -C "$SRC" ls-tree HEAD libs/hbb_common | awk '{print $3}')
if [ ! -d "$SRC/libs/hbb_common/.git" ]; then
    git clone -q "$WIN/libs/hbb_common" "$SRC/libs/hbb_common"
fi
git -C "$SRC/libs/hbb_common" checkout -q -f "$sub"
# The Rust <-> Dart bridge is not committed; scripts/gen-bridge.ps1 creates it.
for f in src/bridge_generated.rs src/bridge_generated.io.rs \
    flutter/lib/generated_bridge.dart flutter/lib/generated_bridge.freezed.dart; do
    cmp -s "$WIN/$f" "$SRC/$f" || cp "$WIN/$f" "$SRC/$f"
done
git -C "$SRC" log -1 --format='   %h %s'
# Licence texts shown by About > Licences (not committed in the client).
cat "$PROJECT/LICENSE" "$PROJECT/licenses/THIRD-PARTY-android.txt" > "$SRC/flutter/assets/licenses.txt"

echo "== native dependencies (vcpkg, first run takes long)"
cd "$SRC"
./flutter/build_android_deps.sh arm64-v8a

echo "== Flutter packages"
(cd flutter && flutter pub get --enforce-lockfile)

echo "== Rust library"
# Cargo keeps the previous build date unless it sees a changed Cargo.toml.
touch Cargo.toml
bash flutter/ndk_arm64.sh
jni=flutter/android/app/src/main/jniLibs/arm64-v8a
mkdir -p "$jni"
cp "$CARGO_TARGET_DIR/aarch64-linux-android/release/liblibrustdesk.so" "$jni/librustdesk.so"
cp "$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/linux-x86_64/sysroot/usr/lib/aarch64-linux-android/libc++_shared.so" "$jni/"

echo "== APK"
mkdir -p /root/.gradle
echo 'org.gradle.jvmargs=-Xmx4g' > /root/.gradle/gradle.properties
# The keystore and its password exist inside WSL only while this runs (keystore in RAM).
tmp=$(mktemp -d /dev/shm/homedesk.XXXXXX)
trap 'rm -rf "$tmp" "$SRC/flutter/android/key.properties"' EXIT
cp "$HD_KEYSTORE" "$tmp/release.p12"
(
    umask 077
    printf 'storeFile=%s\nstorePassword=%s\nkeyAlias=homedesk\nkeyPassword=%s\n' \
        "$tmp/release.p12" "$HD_KEY_PASS" "$HD_KEY_PASS" > flutter/android/key.properties
)
number=()
[ -z "${HD_BUILD_NUMBER:-}" ] || number=(--build-number "$HD_BUILD_NUMBER")
(cd flutter && flutter build apk --release --target-platform android-arm64 --split-per-abi "${number[@]}")

version=$(sed -n 's/^version: *\([^+]*\).*/\1/p' flutter/pubspec.yaml)
out=$PROJECT/dist/HomeDesk-$version-arm64-v8a.apk
mkdir -p "$PROJECT/dist"
cp flutter/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk "$out"

echo "== check"
tools=$ANDROID_HOME/build-tools/35.0.0
"$tools/apksigner" verify --verbose --print-certs "$out" | grep -E '^Verifies|scheme|SHA-256'
"$tools/aapt2" dump badging "$out" | grep -E "^package|^application-label:|SdkVersion|^native-code"
"$tools/zipalign" -c -P 16 4 "$out" && echo "zip alignment (16 KB pages): ok"
unzip -l "$out" | awk '$4 ~ /^lib\// {print "   "$4}'
unzip -p "$out" lib/arm64-v8a/librustdesk.so > "$tmp/lib.so"
grep -qaF 'DAFqDZg6wtmP+iUDg9jZoLwr6U8TAMR+fDK0CkeZ2Yc=' "$tmp/lib.so" && echo "server key embedded: yes"
sha256sum "$out"
