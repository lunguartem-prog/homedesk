# Builds dist\HomeDesk-<version>-arm64-v8a.apk, signed with the HomeDesk release key.
# Requires: setup.sh done once, new-signing-key.ps1 done once, bridge generated (gen-bridge.ps1).
# -BuildNumber: raise it for every update you want to install over an older APK of the same version.
param([int]$BuildNumber = 0)
$ErrorActionPreference = 'Stop'

$keyDir = "$env:USERPROFILE\.homedesk\android-signing"
$keystore = "$keyDir\homedesk-release.p12"
if (-not (Test-Path $keystore)) { throw "Signing key not found: $keystore (restore your backup or run new-signing-key.ps1)" }

$client = (Resolve-Path "$PSScriptRoot\..\..\client").Path
if (git -C $client status --porcelain --untracked-files=no) {
    throw 'The client repository has uncommitted changes; the Android build uses the committed state.'
}

$password = Import-Clixml "$keyDir\password.xml"
$env:HD_KEY_PASS = [Net.NetworkCredential]::new('', $password).Password
$env:HD_KEYSTORE = $keystore
$env:HD_BUILD_NUMBER = if ($BuildNumber) { "$BuildNumber" } else { '' }
$env:WSLENV = 'HD_KEY_PASS/u:HD_KEYSTORE/p:HD_BUILD_NUMBER/u'
try {
    $script = '/mnt/' + $PSScriptRoot.Substring(0, 1).ToLower() + $PSScriptRoot.Substring(2).Replace('\', '/') + '/build.sh'
    wsl.exe -d Ubuntu-24.04 -u root -- bash $script
    if ($LASTEXITCODE -ne 0) { throw "build failed with exit code $LASTEXITCODE" }
} finally {
    Remove-Item Env:HD_KEY_PASS, Env:HD_KEYSTORE, Env:HD_BUILD_NUMBER, Env:WSLENV -ErrorAction SilentlyContinue
}
