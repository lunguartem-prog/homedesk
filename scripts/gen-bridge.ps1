# Generates the Rust<->Dart bridge (flutter_rust_bridge 1.80.1).
# Same steps as client\.github\workflows\bridge.yml: Flutter 3.22.3 with extended_text 13.
# pubspec.yaml and pubspec.lock are restored afterwards.
# Re-run after changing client\src\flutter_ffi.rs or after updating from upstream.
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\env.ps1" -FlutterVersion 3.22.3
$client = (Resolve-Path "$PSScriptRoot\..\client").Path

$files = "$client\flutter\pubspec.yaml", "$client\flutter\pubspec.lock"
$backup = @{}
foreach ($f in $files) { $backup[$f] = [IO.File]::ReadAllBytes($f) }

Push-Location $client
try {
    $yaml = [IO.File]::ReadAllText($files[0])
    [IO.File]::WriteAllText($files[0], $yaml.Replace('extended_text: 14.0.0', 'extended_text: 13.0.0'))
    git apply .github/patches/flutter_3.22_bridge_pubspec.lock.diff
    if ($LASTEXITCODE -ne 0) { throw 'pubspec.lock patch failed' }

    Push-Location flutter
    try {
        flutter pub get --enforce-lockfile
        if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed' }
    } finally { Pop-Location }

    flutter_rust_bridge_codegen --rust-input ./src/flutter_ffi.rs `
        --dart-output ./flutter/lib/generated_bridge.dart `
        --c-output ./flutter/macos/Runner/bridge_generated.h `
        --llvm-path "$HD\llvm"
    if ($LASTEXITCODE -ne 0) { throw 'bridge generation failed' }
} finally {
    foreach ($f in $files) { [IO.File]::WriteAllBytes($f, $backup[$f]) }
    Pop-Location
}
Write-Output 'Bridge generated.'
