# Universe · Discord Rich Presence

В приложении Discord открой настройки отображения активности и разреши показ активности. В [Discord Developer Portal](https://discord.com/developers/applications) выбери приложение Universe. Скопируй его публичный Application ID из General Information.

В Universe OS → Друзья включи Discord RPC. Найди файл `atlas/universe-presence.json` в папке данных Universe. Для отдельного экземпляра папка называется `atlas_ИМЯ`.

Из папки `presence` с установленными Node.js и npm выполни команды, подставив ID и полный путь к файлу.

```powershell
npm ci --ignore-scripts
node bridge.mjs APPLICATION_ID "C:\путь\atlas\universe-presence.json"
```

Мост читает локальный файл с показателями и передаёт в настольный Discord только доход в час и процент заполнения рюкзака. Повторное нажатие Discord RPC выключает передачу. Через 40 секунд без свежих данных мост очищает статус при следующей проверке. Для остановки нажми Ctrl+C.
