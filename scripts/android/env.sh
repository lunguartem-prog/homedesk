# Sourced by the Android scripts (inside WSL). Everything lives under /root/homedesk,
# inside the distribution's disk on D:\DevTools\homedesk\wsl.
HD_ROOT=/root/homedesk
HD_TOOLS=$HD_ROOT/tools
HD_DL=$HD_ROOT/downloads
export FLUTTER_VERSION=3.24.5
export RUST_VERSION=1.75
export NDK_REVISION=28.2.13676358   # r28c
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
export ANDROID_HOME=$HD_TOOLS/android-sdk
export ANDROID_SDK_ROOT=$ANDROID_HOME
export ANDROID_NDK_HOME=$ANDROID_HOME/ndk/$NDK_REVISION
export ANDROID_NDK_ROOT=$ANDROID_NDK_HOME
export RUSTUP_HOME=$HD_TOOLS/rustup
export CARGO_HOME=$HD_TOOLS/cargo
export VCPKG_ROOT=$HD_TOOLS/vcpkg
export VCPKG_DISABLE_METRICS=1
export FLUTTER_SUPPRESS_ANALYTICS=true
export DART_SUPPRESS_ANALYTICS=true
# Windows PATH entries are dropped so that only the Linux tools are used.
export PATH=$HD_TOOLS/flutter/bin:$CARGO_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$JAVA_HOME/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
