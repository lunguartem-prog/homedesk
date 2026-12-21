# Builds the HomeDesk Windows x64 client. Output: dist\HomeDesk\
# Prerequisites: setup-tools.ps1, vcpkg libraries and gen-bridge.ps1 (see docs\BUILD.md).
# The default server address and public key are in client\src\homedesk.rs.
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\env.ps1"
$root = (Resolve-Path "$PSScriptRoot\..").Path
$client = "$root\client"

# Flutter rewrites pubspec.lock quoting during the build; keep the committed file.
$lock = "$client\flutter\pubspec.lock"
$lockBytes = [IO.File]::ReadAllBytes($lock)

# Licence texts shown by About > Licences (not committed in the client).
$bundle = "$client\flutter\assets\licenses.txt"
$texts = "$root\LICENSE", "$root\licenses\THIRD-PARTY-windows.txt" | ForEach-Object { [IO.File]::ReadAllText($_) }
[IO.File]::WriteAllText($bundle, ($texts -join "`n`n"))

Push-Location "$client\flutter"
try {
    flutter pub get --enforce-lockfile
    if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed' }
} finally { Pop-Location }

Push-Location $client
try {
    # Same feature set as the official x64 build. The portable packer is skipped for now.
    python build.py --portable --flutter --skip-portable-pack --hwcodec --vram
    if ($LASTEXITCODE -ne 0) { throw 'build failed' }
} finally {
    Pop-Location
    [IO.File]::WriteAllBytes($lock, $lockBytes)
    Remove-Item $bundle -ErrorAction SilentlyContinue
}

# No usbmmidd (virtual display) and no printer driver: they are never downloaded here.
$release = "$client\flutter\build\windows\x64\runner\Release"
$dist = "$root\dist\HomeDesk"
# Empty the folder instead of removing it: an open Explorer window keeps the folder itself locked.
New-Item -ItemType Directory -Force $dist | Out-Null
Get-ChildItem $dist -Force | Remove-Item -Recurse -Force
Copy-Item "$release\*" $dist -Recurse
Copy-Item "$client\LICENCE" "$dist\LICENCE.txt"
Copy-Item "$root\NOTICE.md" "$dist\NOTICE.txt"
Copy-Item "$root\licenses\THIRD-PARTY-windows.txt" $dist
Write-Output "Built: $dist"
