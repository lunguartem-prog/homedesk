# Сторонние компоненты

Полные тексты и уведомления:

- [licenses/THIRD-PARTY-windows.txt](licenses/THIRD-PARTY-windows.txt)
- [licenses/THIRD-PARTY-android.txt](licenses/THIRD-PARTY-android.txt)

Тексты типовых лицензий лежат в [licenses](licenses). Они же применяются к пакетам, в архиве которых нет своего файла
лицензии (лицензия и репозиторий такого пакета указаны в списке).

## Основные компоненты

| Компонент | Где | Лицензия |
|---|---|---|
| FFmpeg 7.1.1 | Windows | **GPL 2.0 или новее** (собран с `--enable-gpl`) |
| FFmpeg 7.1.1 | Android | LGPL 2.1 или новее |
| libvpx, libaom, libyuv, Opus | обе | BSD (libaom также с патентной лицензией AOM) |
| libjpeg-turbo | обе | IJG, BSD-3-Clause, zlib |
| Intel Media SDK dispatcher, AMD AMF, заголовки NVIDIA | Windows | BSD / MIT |
| Flutter engine и пакеты Dart | обе | в основном BSD-3-Clause, MIT, Apache-2.0 |
| `contextmenu` (Dart) | обе | EUPL 1.2 |
| `dbus` (Dart), `webm` (Rust) | | MPL 2.0 |
| `webpki-roots` | обе | CDLA-Permissive-2.0 |
| Крейты Rust (около 480 Windows, 390 Android) | обе | в основном MIT / Apache-2.0 |
| AndroidX, Kotlin, XXPermissions, AndroidSVG, rustls-platform-verifier | Android | Apache-2.0, MIT |
| protobuf-javalite | Android | BSD-3-Clause |
| `desugar_jdk_libs` | Android | GPL 2.0 с исключением Classpath |
| libc++ (NDK) | Android | Apache-2.0 с исключением LLVM |
| Шрифт Material Icons | обе | Apache-2.0 |

This software is based in part on the work of the Independent JPEG Group.

Flutter engine для Windows взят готовой сборкой из [rustdesk/engine](https://github.com/rustdesk/engine), как в
официальной сборке RustDesk; контрольная сумма проверяется скриптом `scripts/setup-tools.ps1`.

## Компоненты без явной лицензии

У этих компонентов из организации RustDesk в их репозиториях нет файла или объявления лицензии. Они входят в открытый
проект RustDesk под AGPL-3.0, но отдельного разрешения для них не опубликовано:

- `hbb_common` (подмодуль клиента);
- `hwcodec`, `default_net`, `impersonate-system` (крейты Rust);
- `flutter_gpu_texture_renderer` (в файле LICENSE осталась заготовка «TODO»).
