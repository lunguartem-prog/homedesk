# Packs dist\HomeDesk into a single installer EXE with the RustDesk self-extracting packer.
# Run build.ps1 first. A name ending in "install.exe" makes it open the installation window.
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\env.ps1"
$root = (Resolve-Path "$PSScriptRoot\..").Path
$client = "$root\client"
$dist = "$root\dist\HomeDesk"
if (-not (Test-Path "$dist\HomeDesk.exe")) { throw 'Run build.ps1 first.' }

$venv = "$HD\venv"
if (-not (Test-Path "$venv\Scripts\python.exe")) {
    python -m venv $venv
    if ($LASTEXITCODE -ne 0) { throw 'venv failed' }
    & "$venv\Scripts\python.exe" -m pip install -q -r "$client\libs\portable\requirements.txt"
    if ($LASTEXITCODE -ne 0) { throw 'pip install failed' }
}

Push-Location "$client\libs\portable"
try {
    & "$venv\Scripts\python.exe" generate.py -f $dist -o . -e "$dist\HomeDesk.exe"
    if ($LASTEXITCODE -ne 0) { throw 'packing failed' }
} finally { Pop-Location }

$version = [regex]::Match((Get-Content "$client\Cargo.toml" -Raw), '(?m)^version = "([^"]+)"').Groups[1].Value
$setup = "$root\dist\HomeDesk-$version-x64-install.exe"
Copy-Item "$client\target\release\rustdesk-portable-packer.exe" $setup -Force
$hash = (Get-FileHash $setup -Algorithm SHA256).Hash
Write-Output "Installer: $setup"
Write-Output "SHA-256:   $hash"
