# Сборка Android arm64-v8a

Сборка идёт в WSL (Ubuntu 24.04). Нужно около 30 ГБ. Сначала выполните пункты 3–6 из [BUILD.md](BUILD.md): мост
Rust ↔ Dart берётся из каталога `client`. Android SDK и NDK распространяются по
[лицензии Android SDK](https://developer.android.com/studio/terms); запуск `setup.sh` означает согласие с ней.

Ниже `<репозиторий>` — путь к репозиторию внутри WSL, например `/mnt/d/src/homedesk`.

## Один раз

```powershell
wsl --install Ubuntu-24.04
wsl -d Ubuntu-24.04 -u root -- bash <репозиторий>/scripts/android/setup.sh
powershell -ExecutionPolicy Bypass -File scripts\android\new-signing-key.ps1
```

Ключ подписи создаётся в `%USERPROFILE%\.homedesk\android-signing`, вне репозитория. Сохраните копию ключа и пароля
(`scripts\android\show-signing-password.ps1`): без них нельзя обновить установленное приложение.

## Сборка

```powershell
powershell -ExecutionPolicy Bypass -File scripts\android\build.ps1
```

Собирается закоммиченное состояние `client`. Результат: `dist\HomeDesk-1.5.5-arm64-v8a.apk`. Чтобы новая сборка той же
версии ставилась поверх, увеличьте номер: `-BuildNumber 74`.

Ваша подпись отличается от подписи опубликованных APK: поверх них свою сборку поставить нельзя.

## Проверка в эмуляторе

```powershell
wsl -d Ubuntu-24.04 -u root -- bash <репозиторий>/scripts/android/emulator-setup.sh
wsl -d Ubuntu-24.04 -u root -- bash <репозиторий>/scripts/android/smoke-test.sh /root/smoke
```

## Установка на телефон

Откройте APK на телефоне и разрешите установку из этого источника. Чтобы управлять телефоном, на экране «Демонстрация
экрана» включите запись экрана и службу «HomeDesk Input» и задайте пароль.
