# Downloads the portable build tools (Rust, Flutter, vcpkg) into D:\DevTools\homedesk.
# Official sources only; archives are checked against published SHA-256 before use.
# Visual Studio Build Tools and LLVM are installed with winget, see docs\BUILD.md.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
. "$PSScriptRoot\env.ps1"

$dl = "$HD\downloads"
New-Item -ItemType Directory -Force $dl, $env:TEMP, $env:VCPKG_DOWNLOADS, $env:VCPKG_DEFAULT_BINARY_CACHE | Out-Null

function Get-Verified($Url, $Path, $Sha256) {
    if (-not (Test-Path $Path)) {
        & curl.exe -sSfL --retry 3 -o $Path $Url
        if ($LASTEXITCODE -ne 0) { throw "download failed: $Url" }
    }
    $got = (Get-FileHash $Path -Algorithm SHA256).Hash
    if ($got -ne $Sha256) { Remove-Item $Path; throw "SHA-256 mismatch for $Url (got $got)" }
}

function Test-Native($What) { if ($LASTEXITCODE -ne 0) { throw "$What failed ($LASTEXITCODE)" } }

# --- Rust 1.75 ---
if (-not (Test-Path "$env:CARGO_HOME\bin\cargo.exe")) {
    $base = 'https://static.rust-lang.org/rustup/dist/x86_64-pc-windows-msvc'
    $sum = "$dl\rustup-init.sha256"
    & curl.exe -sSfL -o $sum "$base/rustup-init.exe.sha256"; Test-Native 'rustup checksum'
    $expected = ((Get-Content $sum -Raw).Trim() -split '\s+')[0]
    Get-Verified "$base/rustup-init.exe" "$dl\rustup-init.exe" $expected
    & "$dl\rustup-init.exe" -y --no-modify-path --profile minimal --default-toolchain 1.75-x86_64-pc-windows-msvc -c rustfmt
    Test-Native 'rustup-init'
}
Write-Output 'Rust: ready'

# --- Flutter (build + bridge generation) ---
$flutter = @{
    '3.24.5' = 'b8a7485acd3c6fb23a76b7ac09f89e8d93d62fbff7147c6f5f8c5686d949eeac'
    '3.22.3' = 'fd7e3e4f4484a8608866bdb12d82051d34f525f80710e87ecae84f5104fc264d'
}
foreach ($v in $flutter.Keys) {
    $dest = "$HD\flutter-$v"
    if (Test-Path "$dest\bin\flutter.bat") { Write-Output "Flutter ${v}: ready"; continue }
    $zip = "$dl\flutter_windows_$v-stable.zip"
    Get-Verified "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_$v-stable.zip" $zip $flutter[$v]
    $stage = "$HD\stage-$v"
    New-Item -ItemType Directory -Force $stage | Out-Null
    & "$env:SystemRoot\System32\tar.exe" -xf $zip -C $stage; Test-Native "unpack Flutter $v"
    Move-Item "$stage\flutter" $dest
    Remove-Item $stage
    Write-Output "Flutter ${v}: ready"
}

# --- vcpkg, pinned to the commit used by the RustDesk CI ---
$commit = '9e593bb18ea69cc5095e012465dcd675a822ed0d'
if (-not (Test-Path "$env:VCPKG_ROOT\.git")) {
    & git clone -q -c core.longpaths=true https://github.com/microsoft/vcpkg.git $env:VCPKG_ROOT; Test-Native 'clone vcpkg'
}
& git -C $env:VCPKG_ROOT checkout -q $commit; Test-Native 'checkout vcpkg'
if (-not (Test-Path "$env:VCPKG_ROOT\vcpkg.exe")) {
    & "$env:VCPKG_ROOT\bootstrap-vcpkg.bat" -disableMetrics; Test-Native 'bootstrap vcpkg'
}
Write-Output 'vcpkg: ready'

# --- Flutter 3.24.5 adjustments, same as the RustDesk CI ---
$sdk = "$HD\flutter-3.24.5"
$marker = "$sdk\.homedesk-prepared"
if (-not (Test-Path $marker)) {
    & "$sdk\bin\flutter.bat" config --no-analytics --enable-windows-desktop; Test-Native 'flutter config'
    & "$sdk\bin\flutter.bat" precache --windows; Test-Native 'flutter precache'

    # Engine rebuilt by the RustDesk project (workaround for flutter/flutter#155685).
    $zip = "$dl\windows-x64-release.zip"
    Get-Verified 'https://github.com/rustdesk/engine/releases/download/main/windows-x64-release.zip' $zip 'ec8cabf36ee4ff24c8d98de25b00e70781eb03876265aee84d0fe554a110036e'
    $stage = "$HD\stage-engine"
    New-Item -ItemType Directory -Force $stage | Out-Null
    & "$env:SystemRoot\System32\tar.exe" -xf $zip -C $stage; Test-Native 'unpack engine'
    Copy-Item "$stage\*" "$sdk\bin\cache\artifacts\engine\windows-x64-release\" -Recurse -Force
    Remove-Item $stage -Recurse -Force

    # DropdownMenu filter patch shipped with the RustDesk sources.
    $patch = (Resolve-Path "$PSScriptRoot\..\client\.github\patches\flutter_3.24.4_dropdown_menu_enableFilter.diff").Path
    & git -C $sdk apply $patch; Test-Native 'patch Flutter SDK'

    New-Item -ItemType File $marker | Out-Null
}
Write-Output 'Flutter 3.24.5: engine and patch applied'
