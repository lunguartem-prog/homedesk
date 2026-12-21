# Starts the built client for a while and records where its processes connect and which names
# they resolve, then closes only the processes it saw come from dist\HomeDesk.
param([int]$Seconds = 90)
$ErrorActionPreference = 'Stop'
$dist = (Resolve-Path "$PSScriptRoot\..\dist\HomeDesk").Path
$exe = "$dist\HomeDesk.exe"

function Get-HomeDesk { Get-Process HomeDesk -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $exe } }
if (Get-HomeDesk) { throw 'HomeDesk is already running; close it first.' }

$dnsBefore = @(Get-DnsClientCache | Select-Object -ExpandProperty Entry -Unique)
Start-Process $exe -WorkingDirectory $dist
$seen = @{}
$deadline = (Get-Date).AddSeconds($Seconds)
while ((Get-Date) -lt $deadline) {
    $ids = @(Get-HomeDesk | Select-Object -ExpandProperty Id)
    if ($ids) {
        Get-NetTCPConnection -ErrorAction SilentlyContinue | Where-Object { $ids -contains $_.OwningProcess } | ForEach-Object {
            $seen["TCP $($_.State) $($_.LocalAddress):$($_.LocalPort) -> $($_.RemoteAddress):$($_.RemotePort)"] = 1
        }
        Get-NetUDPEndpoint -ErrorAction SilentlyContinue | Where-Object { $ids -contains $_.OwningProcess } | ForEach-Object {
            $seen["UDP $($_.LocalAddress):$($_.LocalPort)"] = 1
        }
    }
    Start-Sleep -Milliseconds 500
}

$procs = @(Get-HomeDesk)
"Processes after $Seconds s: $($procs.Count)"
$procs | ForEach-Object { "  pid $($_.Id), window: '$($_.MainWindowTitle)'" }
'--- sockets seen'
$seen.Keys | Sort-Object
'--- names newly present in the system DNS cache (all programs, not only HomeDesk)'
Get-DnsClientCache | Select-Object -ExpandProperty Entry -Unique | Where-Object { $dnsBefore -notcontains $_ } | Sort-Object
$procs | Stop-Process
