# Уведомления об авторских правах

## Основа

**RustDesk 1.5.5** (коммит `c8fcee5`), Copyright © Purslane Tech Pte. Ltd. и участники проекта RustDesk.
Лицензия GNU Affero General Public License v3.0, текст в [LICENSE](LICENSE).
Подмодуль `libs/hbb_common`: коммит `4aa4ed2`.

## Изменения HomeDesk

Изменения сделаны 11 и 21 декабря 2026 года и распространяются по той же лицензии AGPL-3.0.

| Что изменено | Файлы |
|---|---|
| Название, сервер и ключ по умолчанию, отключение обновлений и регистрации устройства | `src/homedesk.rs` (новый), `src/common.rs`, `src/lib.rs`, `src/flutter_ffi.rs` |
| Имя и свойства программы Windows и установщика | `flutter/windows/CMakeLists.txt`, `flutter/windows/runner/Runner.rc`, `libs/portable/Cargo.toml` |
| Убран флажок установки принтера | `flutter/lib/desktop/pages/install_page.dart` |
| 21.12.2026: уведомления о лицензиях в «О программе», ссылки на исходники и конфиденциальность HomeDesk | `flutter/lib/homedesk/about.dart` (новый), `desktop_setting_page.dart`, `install_page.dart`, `settings_page.dart` |
| 21.12.2026: собственные логотип и значки вместо значков RustDesk | `res/*.ico`, `res/*.png`, `flutter/assets/icon.svg`, `flutter/windows/runner/resources/app_icon.ico`, `flutter/android/app/src/main/res/` |
| Идентификатор пакета, название и ссылки Android | `flutter/android/app/build.gradle`, `AndroidManifest.xml`, `BootReceiver.kt`, `MainService.kt`, `strings.xml` |

Программа предоставляется **без каких-либо гарантий**, см. разделы 15 и 16 лицензии.

Текущий выпуск (1.5.5, сборка 2): обе платформы собраны из коммита с меткой `homedesk-1.5.5-2`.
Прежний выпуск: Windows — `homedesk-1.5.5-windows`, Android — `homedesk-1.5.5-android`.

## Название и значки

Логотип и значки HomeDesk (два портала) принадлежат автору HomeDesk. Они заменяют значки RustDesk начиная со сборки 2;
в прежнем выпуске использовались значки проекта RustDesk. Лицензия AGPL не передаёт прав на товарные знаки.
Название RustDesk используется только для указания происхождения программы.

Надпись в логотипе набрана шрифтом Manrope (SIL Open Font License 1.1) и переведена в кривые; сам шрифт в приложения
не входит.

## Сервер

Используется неизменённый [rustdesk-server 1.1.16](https://github.com/rustdesk/rustdesk-server/tree/1.1.16), AGPL-3.0.
