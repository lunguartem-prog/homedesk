# Сборка Windows x64

Основа: RustDesk 1.5.5, `hbb_common` `4aa4ed2`. Нужно около 30 ГБ. Инструменты по умолчанию ставятся в
`D:\DevTools\homedesk`; другой каталог задаётся переменной окружения `HOMEDESK_TOOLS`. Команды выполняются в PowerShell
из корня репозитория.

## Один раз

1. Включите режим разработчика Windows.
2. Поставьте Build Tools 2022 и LLVM 15.0.6:

```powershell
$tools = 'D:\DevTools\homedesk'
winget install --id Microsoft.VisualStudio.2022.BuildTools --exact --override "--passive --wait --norestart --installPath $tools\vs --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"
winget install --id LLVM.LLVM --version 15.0.6 --exact --override "/S /D=$tools\llvm"
```

3. Получите исходники (нужны Git и Python 3):

```powershell
git submodule update --init --recursive
```

4. Поставьте Rust 1.75, Flutter 3.24.5 и 3.22.3, vcpkg:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\setup-tools.ps1
```

5. Генератор моста и библиотеки кодеков (в одной сессии):

```powershell
. .\scripts\env.ps1
cargo install cargo-expand --version 1.0.95 --locked
cargo install flutter_rust_bridge_codegen --version 1.80.1 --features uuid --locked
Push-Location client; vcpkg install --triplet x64-windows-static --x-install-root="$env:VCPKG_ROOT\installed"; Pop-Location
```

6. Мост Rust ↔ Dart:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\gen-bridge.ps1
```

## Сборка

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build.ps1
powershell -ExecutionPolicy Bypass -File scripts\build-installer.ps1
```

Результат: `dist\HomeDesk\` и `dist\HomeDesk-1.5.5-x64-install.exe`.

После смены имени программы удалите `client\flutter\build\windows`, иначе CMake сообщит `No target "rustdesk"`.

Уже установленную копию обновляет `scripts\update-installed.ps1 -UserProfilePath $env:USERPROFILE` (нужны права
администратора). Резервная копия, которую он делает в `backup\`, содержит закрытый ключ устройства: не передавайте её.
