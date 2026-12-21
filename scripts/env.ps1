# Build environment for HomeDesk. Dot-source it:  . .\scripts\env.ps1
# Changes only the current PowerShell session; nothing is written to the system.
param(
    # Flutter used by the session: 3.24.5 builds the app, 3.22.3 only generates the Rust<->Dart bridge.
    [string]$FlutterVersion = '3.24.5'
)

# Tool folder; set HOMEDESK_TOOLS to use another one.
$HD = if ($env:HOMEDESK_TOOLS) { $env:HOMEDESK_TOOLS } else { 'D:\DevTools\homedesk' }

$env:RUSTUP_HOME = "$HD\rustup"
$env:CARGO_HOME = "$HD\cargo"
$env:LIBCLANG_PATH = "$HD\llvm\bin"
$env:VCPKG_ROOT = "$HD\vcpkg"
$env:VCPKG_DOWNLOADS = "$HD\vcpkg-downloads"
$env:VCPKG_DEFAULT_BINARY_CACHE = "$HD\vcpkg-cache"
$env:VCPKG_DEFAULT_HOST_TRIPLET = 'x64-windows-static'
$env:PUB_CACHE = "$HD\pub-cache-$FlutterVersion"
$env:PIP_CACHE_DIR = "$HD\pip-cache"
$env:TEMP = "$HD\tmp"
$env:TMP = "$HD\tmp"

# No telemetry from the build tools.
$env:VCPKG_DISABLE_METRICS = '1'
$env:FLUTTER_SUPPRESS_ANALYTICS = 'true'
$env:DART_SUPPRESS_ANALYTICS = 'true'

$env:PATH = "$HD\flutter-$FlutterVersion\bin;$env:CARGO_HOME\bin;$HD\llvm\bin;$env:VCPKG_ROOT;$env:PATH"
