# Уведомления об авторских правах

## Основа

**RustDesk 1.5.5** (коммит `c8fcee5`), Copyright © Purslane Tech Pte. Ltd. и участники проекта RustDesk.
Лицензия GNU Affero General Public License v3.0, текст в [LICENSE](LICENSE).
Подмодуль `libs/hbb_common`: коммит `4aa4ed2`.

## Изменения HomeDesk

Изменения сделаны 11 декабря 2026 года и распространяются по той же лицензии AGPL-3.0.

| Что изменено | Файлы |
|---|---|
| Название, сервер и ключ по умолчанию, отключение обновлений и регистрации устройства | `src/homedesk.rs` (новый), `src/common.rs`, `src/lib.rs`, `src/flutter_ffi.rs` |
| Имя и свойства программы Windows и установщика | `flutter/windows/CMakeLists.txt`, `flutter/windows/runner/Runner.rc`, `libs/portable/Cargo.toml` |
| Убран флажок установки принтера | `flutter/lib/desktop/pages/install_page.dart` |
| Идентификатор пакета, название и ссылки Android | `flutter/android/app/build.gradle`, `AndroidManifest.xml`, `BootReceiver.kt`, `MainService.kt`, `strings.xml` |

Программа предоставляется **без каких-либо гарантий**, см. разделы 15 и 16 лицензии.

Сборка Windows сделана из коммита с меткой `homedesk-1.5.5-windows`, сборка Android — `homedesk-1.5.5-android`
(добавляет изменения только для Android).

## Название и значки

Значки и логотип в сборках 1.5.5 принадлежат проекту RustDesk. Лицензия AGPL не передаёт прав на товарные знаки.
Название RustDesk используется только для указания происхождения программы.

## Сервер

Используется неизменённый [rustdesk-server 1.1.16](https://github.com/rustdesk/rustdesk-server/tree/1.1.16), AGPL-3.0.
