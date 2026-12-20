# PocketBase schema «Гуляй Город» (0.43.3)

## Файлы
- `pb_schema/gulyai_gorod_collections.json` — экспорт схемы 18 коллекций и 26 индексов.
- `pb_data/data.db` — готовая локальная база SQLite (`integrity_check: ok`).
- `pb_hooks/` — модульные серверные маршруты `/api/gulyai/*`:
  - `lib/helpers.js` — авторизация, роли, гаверсинусы, валидация, хеширование
  - `auth.pb.js` — `/auth/code`, `/auth/confirm-code`, `/auth/register`, `/auth/reset`
  - `profile.pb.js` — `/profile/update`, `/profile/password`
  - `progress.pb.js` — `/progress/start`, `/progress/check-in`
  - `discounts.pb.js` — `/discounts/save`, `/discounts/submit`, `/discounts/moderate`
  - `qr.pb.js` — `/qr/issue`, `/qr/redeem`
  - `admin.pb.js` — `/admin/balance-adjust`, `/admin/users/block`

## Запуск локально

Linux:
```bash
./scripts/setup-pocketbase.sh
# или вручную, если pocketbase уже скачан:
./pocketbase serve --dir=./pb_data --hooksDir=./pb_hooks
```

Windows:
```powershell
.\pocketbase.exe serve --dir=.\pb_data --hooksDir=.\pb_hooks
```

Админка откроется на `http://127.0.0.1:8090/_/`.
