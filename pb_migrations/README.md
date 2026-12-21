# PocketBase migrations

Актуальная схема платформы «Гуляй Город» (PocketBase `0.43.3`, 18 коллекций, 26 индексов) уже находится в `pb_data/data.db` и продублирована экспортом в `pb_schema/gulyai_gorod_collections.json`.

Файлы `1770000000_initial_schema.js` и `1770000010_phone_auth_identity.js` относятся к старому черновику (`0.40.6`). Не запускайте их командой `migrate up` поверх готового `pb_data/data.db`.
