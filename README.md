# HomeDesk

Удалённый рабочий стол для Windows и Android со своим сервером. Это изменённая сборка
[RustDesk](https://github.com/rustdesk/rustdesk) 1.5.5.

HomeDesk не связан с проектом RustDesk и компанией Purslane Tech Pte. Ltd. и не поддерживается ими.

*HomeDesk is a modified build of RustDesk 1.5.5 (AGPL-3.0) for Windows x64 and Android arm64 with its own
rendezvous/relay server preconfigured. It is not affiliated with or endorsed by RustDesk or Purslane Tech.*

| Windows | Android |
|---|---|
| ![Главное окно](docs/screenshots/windows-main.png) | ![Главный экран](docs/screenshots/android-main.png) |

ID на снимках заменены вымышленными. Ещё снимки: [настройки](docs/screenshots/android-settings.png),
[сервер и ключ](docs/screenshots/android-server.png).

## Чем отличается от RustDesk

- Название HomeDesk, отдельные служба, конфигурация и идентификатор пакета `ru.mlungu.homedesk`; ссылки `homedesk://`
  на Android.
- По умолчанию заданы сервер `38.135.122.195` и его публичный ключ
  `DAFqDZg6wtmP+iUDg9jZoLwr6U8TAMR+fDK0CkeZ2Yc=`. Их можно заменить в настройках сети.
- Отключены официальные автообновления и отправка сведений об устройстве на API-сервер.
- Русский язык по умолчанию.
- Не поставляются: драйвер виртуального монитора, драйвер принтера, `WindowInjection.dll` (один из способов режима
  приватности).

Ядро удалённого доступа и протокол не изменялись. Исходный код: submodule [client](client) (ветка `homedesk`), те же
изменения патчами лежат в [patches](patches).

## Что проверено

См. [docs/STATUS.md](docs/STATUS.md). Коротко: сборки запускаются и настроены на свой сервер; полный набор функций
RustDesk в этих сборках отдельно не проверялся.

## Прежде чем пользоваться

- Встроенный сервер личный. Он работает без гарантий доступности, скорости и срока жизни. Ретрансляция ограничена
  5 Мбит/с на сеанс и 10 Мбит/с на всех пользователей, сервер может быть отключён. Для постоянного использования разверните [свой](docs/SERVER.md).
- Удалённый доступ даёт полный контроль над устройством. Не сообщайте ID и пароль тем, кто просит их по телефону или в
  переписке.
- Сборки не подписаны платным сертификатом: Windows SmartScreen и Play Защита предупредят о неизвестном издателе.
- Обновления автоматически не приходят, в том числе исправления безопасности.
- Что видит сервер и что сохраняется: [docs/PRIVACY.md](docs/PRIVACY.md).

## Выпущенные сборки

**1.5.5, сборка 2** (21 декабря 2026): собственные логотип и значки, уведомления о лицензиях в «О программе».
Установщики и соответствующие им исходники (все зависимости, FFmpeg, кодеки, `desugar_jdk_libs`) — в
[выпуске v1.5.5-2](https://github.com/lunguartem-prog/homedesk/releases/tag/v1.5.5-2); метка форка `homedesk-1.5.5-2`.
Обе сборки ставятся поверх прежней 1.5.5.

Прежняя сборка 1.5.5: [выпуск v1.5.5](https://github.com/lunguartem-prog/homedesk/releases/tag/v1.5.5), метки
`homedesk-1.5.5-windows` и `homedesk-1.5.5-android`.

## Сборка

- [Windows x64](docs/BUILD.md)
- [Android arm64-v8a](docs/ANDROID.md)

Клонировать с подмодулями: `git clone --recursive <адрес этого репозитория>`.

## Лицензии

HomeDesk распространяется по [GNU AGPL v3](LICENSE), как и RustDesk. Авторские права и перечень изменений:
[NOTICE.md](NOTICE.md). Сторонние компоненты: [THIRD-PARTY.md](THIRD-PARTY.md). Полный архив соответствующих исходников
каждой выпущенной версии прикладывается к выпуску на GitHub.
