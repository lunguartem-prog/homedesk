# Copies the signing key password to the clipboard so you can save it in your password manager,
# next to a copy of homedesk-release.p12. Run it yourself, in your own PowerShell window.
$ErrorActionPreference = 'Stop'
$keyDir = "$env:USERPROFILE\.homedesk\android-signing"
$password = Import-Clixml "$keyDir\password.xml"
Set-Clipboard ([Net.NetworkCredential]::new('', $password).Password)
Write-Output 'Пароль ключа подписи скопирован в буфер обмена. Сохраните его в менеджере паролей.'
Write-Output "Вместе с паролем сохраните файл: $keyDir\homedesk-release.p12"
Read-Host 'Нажмите Enter, чтобы очистить буфер обмена' | Out-Null
Set-Clipboard ' '
