# Updates the installed HomeDesk from dist\HomeDesk, keeping the device ID and settings.
# Must run elevated. Backs up configuration and the installed program first, then writes
# backup\<time>\report.txt. The backup holds the device's private key: do not share it.
param(
    # Profile of the person who uses HomeDesk (elevation may run under another account).
    [Parameter(Mandatory)][string]$UserProfilePath
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot\..").Path
$new = "$root\dist\HomeDesk"
$install = "$env:ProgramFiles\HomeDesk"
$backup = "$root\backup\$(Get-Date -Format 'yyyyMMdd-HHmmss')"
New-Item -ItemType Directory -Force $backup | Out-Null
$report = "$backup\report.txt"
function Log($text) { Add-Content -Path $report -Value $text -Encoding UTF8 }

$profiles = @{
    user    = "$UserProfilePath\AppData\Roaming\HomeDesk\config"
    service = "$env:SystemRoot\ServiceProfiles\LocalService\AppData\Roaming\HomeDesk\config"
}

# Hashes of the identity and password lines only; the values themselves are never printed.
function Get-Identity($dir) {
    $file = "$dir\HomeDesk.toml"
    if (-not (Test-Path $file)) { return $null }
    $text = [IO.File]::ReadAllText($file)
    $result = [ordered]@{}
    foreach ($name in 'enc_id', 'password', 'salt', 'key_pair') {
        $m = [regex]::Match($text, "(?ms)^$name\s*=\s*(\[.*?^\]|[^\r\n]*)")
        $result[$name] = if ($m.Success) { $m.Value } else { '' }
    }
    $result
}

function Get-DeviceId {
    $out = "$backup\id.tmp"
    $p = Start-Process "$install\HomeDesk.exe" -ArgumentList '--get-id' -RedirectStandardOutput $out -PassThru -WindowStyle Hidden
    if (-not $p.WaitForExit(30000)) { $p.Kill(); return '' }
    $id = ([IO.File]::ReadAllText($out)).Trim()
    Remove-Item $out
    $id
}

try {
    if (-not (Test-Path "$install\HomeDesk.exe")) { throw "HomeDesk is not installed in $install" }
    if (-not (Test-Path "$new\HomeDesk.exe")) { throw "No new build in $new" }

    $idBefore = Get-DeviceId
    Log "id before: $idBefore"

    $identityBefore = @{}
    foreach ($name in $profiles.Keys) {
        if (Test-Path $profiles[$name]) {
            Copy-Item $profiles[$name] "$backup\config-$name" -Recurse
            $identityBefore[$name] = Get-Identity $profiles[$name]
            Log "backed up $name config: $((Get-ChildItem $profiles[$name] -File).Name -join ', ')"
        } else { Log "no $name config at $($profiles[$name])" }
    }
    Copy-Item $install "$backup\program" -Recurse
    Log 'backed up installed program'

    $p = Start-Process "$new\HomeDesk.exe" -ArgumentList '--update' -WorkingDirectory $new -PassThru
    if (-not $p.WaitForExit(180000)) { throw '--update did not finish within 180 s' }
    Log "--update exit code: $($p.ExitCode)"

    $deadline = (Get-Date).AddSeconds(60)
    while ((Get-Service HomeDesk).Status -ne 'Running' -and (Get-Date) -lt $deadline) { Start-Sleep 2 }
    Start-Sleep 20
    $svc = Get-CimInstance Win32_Service -Filter "Name='HomeDesk'"
    Log "service: $($svc.State), start mode $($svc.StartMode), account $($svc.StartName)"

    foreach ($file in 'librustdesk.dll', 'HomeDesk.exe') {
        $same = (Get-FileHash "$new\$file").Hash -eq (Get-FileHash "$install\$file").Hash
        Log "installed $file matches new build: $same"
    }

    $idAfter = Get-DeviceId
    Log "id after: $idAfter"
    Log "id preserved: $($idBefore -ne '' -and $idBefore -eq $idAfter)"
    foreach ($name in $identityBefore.Keys) {
        if ($null -eq $identityBefore[$name]) { continue }
        $after = Get-Identity $profiles[$name]
        foreach ($field in $identityBefore[$name].Keys) {
            Log "$name $field unchanged: $($identityBefore[$name][$field] -ceq $after[$field])"
        }
        foreach ($file in 'HomeDesk2.toml', 'HomeDesk_local.toml') {
            $old = "$backup\config-$name\$file"
            if (Test-Path $old) {
                # Setting names present before and missing now (values are not printed).
                $keys = { param($f) Get-Content $f | ForEach-Object { if ($_ -match "^\s*'?([\w\-]+)'?\s*=") { $Matches[1] } } }
                $lost = @(& $keys $old | Where-Object { (& $keys "$($profiles[$name])\$file") -notcontains $_ })
                Log "$name $file settings lost: $(if ($lost) { $lost -join ', ' } else { 'none' })"
            }
        }
    }

    Get-CimInstance Win32_Process -Filter "Name='HomeDesk.exe'" | ForEach-Object {
        Log "process $($_.ProcessId), session $($_.SessionId): $($_.CommandLine)"
    }
    Get-NetFirewallRule -DisplayName '*HomeDesk*' -ErrorAction SilentlyContinue | ForEach-Object {
        Log "firewall: $($_.DisplayName), $($_.Direction), $($_.Action), enabled $($_.Enabled)"
    }

    $logRoots = "$env:SystemRoot\ServiceProfiles\LocalService\AppData\Roaming\HomeDesk\log", "$UserProfilePath\AppData\Roaming\HomeDesk\log"
    Get-ChildItem $logRoots -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object { $_.LastWriteTime -gt (Get-Date).AddMinutes(-3) } | ForEach-Object {
            Log "--- $($_.FullName)"
            Get-Content $_.FullName -Tail 400 -Encoding UTF8 |
                Select-String -Pattern 'ERROR|WARN|register|rendezvous mediator of|start udp|start tcp|NAT|key' |
                Select-Object -Last 25 | ForEach-Object { Log $_.Line }
        }
    Log 'DONE'
} catch {
    Log "FAILED: $_"
    exit 1
}
