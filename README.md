# PTatlas

PTatlas — версия [Atlas BSS](https://github.com/Chris12089/atlasbss/tree/26d5db83ab654ea656c5052dda47d56ad00fe4bd) с новым интерфейсом для Roblox Luau. В обновлении от 28 декабря 2026 года добавлены домашняя страница, компактное меню, поиск по настройкам, управление курсором и анимации.

![Главная страница PTatlas](preview/PTatlas-Home-UI.png)

[Вкладка Farming](preview/PTatlas-Events-UI.png) · [Поиск](preview/PTatlas-Search-UI.png) · [Компактный режим](preview/PTatlas-Compact-UI.png)

Превью построены по элементам интерфейса с тестовыми данными. Значки на превью взяты из [Lucide](preview/LICENSE-lucide). Шрифты и значки в игре могут отличаться.

## Версия 1.0

[Готовая сборка](PTatlas.lua) · [Код загрузчика](loader.lua) · [Страница релиза](https://github.com/nikita1235531/PTatlas/releases/tag/v1.0)

```lua
loadstring(game:HttpGet("https://github.com/nikita1235531/PTatlas/releases/download/v1.0/PTatlas.lua"))()
```

Команда загружает и выполняет код релиза v1.0. Проверьте исходники перед запуском. Проект требует клиентских функций, которые отсутствуют в стандартном Lua и обычном LocalScript Roblox Studio. Использование сторонней автоматизации может привести к блокировке игрового аккаунта.

В исходном проекте по умолчанию включено внешнее подключение WebSocket. При подключении сервису передаётся числовой идентификатор игрока. Настройка доступна в **Settings → Enable Websocket**.

## Управление

| Действие | Управление |
| --- | --- |
| Открыть поиск | Ctrl+K или Ctrl+F |
| Выбрать результат | ↑ и ↓, Tab и Shift+Tab |
| Открыть найденную настройку | Enter |
| Выйти из поиска | Esc |
| Переключить курсор между меню и камерой при Shift Lock | F8 |
| Показать или скрыть окно | Клавиша точки с запятой |
| Уменьшить движение | Settings → User Interface → Reduce Motion |

Поиск понимает названия разделов, ключи настроек и некоторые русские запросы, например `фарм ростки`, `рюкзак` и `эффекты`. Системная настройка уменьшения движения Roblox также отключает переходы. Для сенсорного управления включите **Mobile Toggle Button**.

## Сборка

Для сборки использованы Lune 0.11.2 и darklua 0.19.0. Для проверки поиска нужен Luau CLI. Выполните в корне проекта

```sh
luau tests/ui_search.luau
lune run .vscode/build.luau
luau-compile --null dist/script.luau dist/dev.luau
```

Основная сборка записывается в `dist/script.luau`, сборка для разработки — в `dist/dev.luau`. В этом выпуске `PTatlas.lua` совпадает с основной сборкой. Исходники интерфейса находятся в `src/library/`, схема вкладок — в `src/ui_schema/`. [Векторный знак PTatlas](assets/PTatlas.svg) также реализован средствами Luau в `src/library/elements/logo.luau`.

Проверены компиляция и поведение интерфейса на тестовых данных. В клиенте Roblox версия не проверялась.

## Лицензия

Основано на Atlas BSS, © 2026 Chris12089, коммит `26d5db83ab654ea656c5052dda47d56ad00fe4bd`. Изменения PTatlas распространяются вместе с исходным кодом на условиях [AGPL-3.0-only](LICENSE).
