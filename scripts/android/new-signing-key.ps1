# Creates the Android release signing key. Run once; it never overwrites an existing key.
# The key lives outside the project, readable only by this Windows account and SYSTEM.
# The password file is encrypted with Windows DPAPI: it works only for this account on this PC,
# so back up the key AND the password (show-signing-password.ps1) somewhere else.
$ErrorActionPreference = 'Stop'
$keyDir = "$env:USERPROFILE\.homedesk\android-signing"
$keystore = "$keyDir\homedesk-release.p12"
if (Test-Path $keystore) { throw "Key already exists: $keystore" }

New-Item -ItemType Directory -Force $keyDir | Out-Null
icacls.exe $keyDir /inheritance:r /grant:r "$($env:USERDOMAIN)\$($env:USERNAME):(OI)(CI)F" '*S-1-5-18:(OI)(CI)F' | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'could not restrict access to the key folder' }

$alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789'
$rng = [Security.Cryptography.RandomNumberGenerator]::Create()
$byte = [byte[]]::new(1)
$chars = [Text.StringBuilder]::new()
while ($chars.Length -lt 32) {
    $rng.GetBytes($byte)
    # skip the tail of the byte range so that every character is equally likely
    if ($byte[0] -lt 256 - (256 % $alphabet.Length)) { [void]$chars.Append($alphabet[$byte[0] % $alphabet.Length]) }
}
$env:HD_KEY_PASS = $chars.ToString()
$env:WSLENV = 'HD_KEY_PASS/u'
try {
    ConvertTo-SecureString $env:HD_KEY_PASS -AsPlainText -Force | Export-Clixml "$keyDir\password.xml"
    $target = '/mnt/' + $keystore.Substring(0, 1).ToLower() + $keystore.Substring(2).Replace('\', '/')
    $keytool = '/usr/lib/jvm/java-17-openjdk-amd64/bin/keytool'
    wsl.exe -d Ubuntu-24.04 -u root -- $keytool -genkeypair -keystore $target -storetype PKCS12 -alias homedesk `
        -keyalg RSA -keysize 4096 -validity 10950 -dname 'CN=HomeDesk' '-storepass:env' HD_KEY_PASS
    if ($LASTEXITCODE -ne 0) { throw 'keytool failed' }
    wsl.exe -d Ubuntu-24.04 -u root -- $keytool -list -v -keystore $target -alias homedesk '-storepass:env' HD_KEY_PASS |
        Select-String 'SHA256:|Valid from'
} finally {
    Remove-Item Env:HD_KEY_PASS, Env:WSLENV -ErrorAction SilentlyContinue
}
Write-Output "Signing key created: $keystore"
