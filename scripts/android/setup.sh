#!/usr/bin/env bash
# Android build environment inside the WSL distribution "Ubuntu-24.04" (stored on D:).
# Run as root:  wsl -d Ubuntu-24.04 -u root -- bash /mnt/d/Projects/HomeDesk/scripts/android/setup.sh
# Versions follow client/.github/workflows/flutter-build.yml. Downloads are checksum-verified.
# Running it means you accept the Android SDK licence: https://developer.android.com/studio/terms
set -euo pipefail
source "$(dirname "$(readlink -f "$0")")/env.sh"
mkdir -p "$HD_TOOLS" "$HD_DL"

echo "== apt packages"
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq --no-install-recommends \
    ca-certificates curl git unzip zip xz-utils tar rsync file python3 \
    clang cmake g++ gcc-multilib g++-multilib libc6-dev libclang-dev llvm-dev libssl-dev \
    nasm ninja-build pkg-config make autoconf automake libtool openjdk-17-jdk-headless >/dev/null

verify() { # file algorithm expected
    echo "$3  $1" | "${2}sum" -c --quiet - || { rm -f "$1"; echo "checksum mismatch: $1" >&2; exit 1; }
}

echo "== Android command line tools"
if [ ! -x "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" ]; then
    repo=https://dl.google.com/android/repository
    curl -sSfL -o "$HD_DL/repository.xml" "$repo/repository2-3.xml"
    read -r name sha1 < <(python3 - "$HD_DL/repository.xml" <<'EOF'
import sys, xml.etree.ElementTree as ET
for p in ET.parse(sys.argv[1]).getroot().iter('remotePackage'):
    if p.get('path') == 'cmdline-tools;latest':
        for a in p.iter('archive'):
            if a.findtext('host-os') == 'linux':
                c = a.find('complete')
                print(c.findtext('url'), c.findtext('checksum'))
EOF
    )
    curl -sSfL -o "$HD_DL/$name" "$repo/$name"
    verify "$HD_DL/$name" sha1 "$sha1"
    mkdir -p "$ANDROID_HOME/cmdline-tools"
    unzip -q -o "$HD_DL/$name" -d "$ANDROID_HOME/cmdline-tools"
    mv "$ANDROID_HOME/cmdline-tools/cmdline-tools" "$ANDROID_HOME/cmdline-tools/latest"
fi

echo "== Android SDK and NDK"
# "android" is Google's replacement for sdkmanager. It reports usage statistics unless told not to.
"$ANDROID_HOME/cmdline-tools/latest/bin/android" --no-metrics --sdk="$ANDROID_HOME" sdk install \
    platform-tools platforms/android-36 build-tools/35.0.0 "ndk/$NDK_REVISION" >/dev/null

echo "== Flutter $FLUTTER_VERSION"
if [ ! -x "$HD_TOOLS/flutter/bin/flutter" ]; then
    base=https://storage.googleapis.com/flutter_infra_release/releases
    curl -sSfL -o "$HD_DL/releases_linux.json" "$base/releases_linux.json"
    read -r archive sha256 < <(python3 - "$HD_DL/releases_linux.json" "$FLUTTER_VERSION" <<'EOF'
import json, sys
for r in json.load(open(sys.argv[1]))['releases']:
    if r['version'] == sys.argv[2] and r['channel'] == 'stable':
        print(r['archive'], r['sha256']); break
EOF
    )
    curl -sSfL -o "$HD_DL/flutter.tar.xz" "$base/$archive"
    verify "$HD_DL/flutter.tar.xz" sha256 "$sha256"
    tar -xf "$HD_DL/flutter.tar.xz" -C "$HD_TOOLS"
    git config --global --add safe.directory "$HD_TOOLS/flutter"
    flutter config --no-analytics >/dev/null
fi
# The Windows checkout of the patch has CRLF line endings.
PROJECT=$(dirname "$(dirname "$(dirname "$(readlink -f "$0")")")")
tr -d '\r' < "$PROJECT"/client/.github/patches/flutter_3.24.4_dropdown_menu_enableFilter.diff > "$HD_DL/dropdown.diff"
if ! git -C "$HD_TOOLS/flutter" apply --reverse --check "$HD_DL/dropdown.diff" 2>/dev/null; then
    git -C "$HD_TOOLS/flutter" apply "$HD_DL/dropdown.diff"
fi
flutter precache --android >/dev/null

echo "== Rust $RUST_VERSION and cargo-ndk"
if [ ! -x "$CARGO_HOME/bin/cargo" ]; then
    base=https://static.rust-lang.org/rustup/dist/x86_64-unknown-linux-gnu
    curl -sSfL -o "$HD_DL/rustup-init" "$base/rustup-init"
    verify "$HD_DL/rustup-init" sha256 "$(curl -sSfL "$base/rustup-init.sha256" | awk '{print $1}')"
    chmod +x "$HD_DL/rustup-init"
    "$HD_DL/rustup-init" -y -q --no-modify-path --profile minimal --default-toolchain "$RUST_VERSION" -c rustfmt
fi
rustup target add aarch64-linux-android
command -v cargo-ndk >/dev/null || cargo install cargo-ndk --version 3.1.2 --locked

echo "== vcpkg"
if [ ! -d "$VCPKG_ROOT/.git" ]; then
    git clone -q https://github.com/microsoft/vcpkg.git "$VCPKG_ROOT"
fi
git -C "$VCPKG_ROOT" checkout -q 9e593bb18ea69cc5095e012465dcd675a822ed0d
[ -x "$VCPKG_ROOT/vcpkg" ] || "$VCPKG_ROOT/bootstrap-vcpkg.sh" -disableMetrics
echo "== done"
