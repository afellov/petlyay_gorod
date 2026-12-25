# Контекст проекта «Гуляй Город» (`petlyay_gorod`)

Краткая сводка для вставки в начало нового чата.

## Где всё лежит
- **Репозиторий:** `/home/kuku/Storage/Documents/GitHub/petlyay_gorod`
- **Стек:** Flutter (Android / Web Chrome), PocketBase (`0.43.3`)
- **Макет Figma:** https://www.figma.com/design/aRISuie3nrMQhGyXb2CHM0/%D0%93%D0%A3%D0%9B%D0%AF-%D0%93%D0%9E%D0%A0%D0%9E
- **Тестовый телефон:** POCO F6 (`24069PC21G`, ADB serial `2149e087`, package `com.example.walk_city`)
- **Предыдущий основной чат:** «Продолжение Верстки Магазина из Figma» (`c223bfe8-984c-4672-bb27-09a2d54ddf76`)

## Как запускать
### 1. Сборка и установка на POCO F6 (без регистрации / онбординга)
```bash
cd /home/kuku/Storage/Documents/GitHub/petlyay_gorod
flutter analyze lib
flutter build apk --release --dart-define=SKIP_AUTH=true
adb -s 2149e087 install -r build/app/outputs/flutter-apk/app-release.apk
adb -s 2149e087 shell monkey -p com.example.walk_city -c android.intent.category.LAUNCHER 1
```
Флаг `--dart-define=SKIP_AUTH=true` обрабатывается в `lib/core/network/pb_client.dart` и сразу открывает `MainScreen` под тестовым профилем (`Алексей Петров`, `1250` баллов).

### 2. Запуск в Chrome (для проверки адаптивности и вёрстки)
```bash
cd /home/kuku/Storage/Documents/GitHub/petlyay_gorod
flutter run -d chrome --dart-define=SKIP_AUTH=true --web-port=8085
```
*Примечание: не запускай `flutter build apk --release` одновременно с `flutter run -d chrome` — возникает конфликт `GeneratedPluginRegistrant.java`.*

### 3. Локальный сервер PocketBase (если нужна реальная регистрация/API)
Актуальная БД (18 коллекций) уже в `pb_data/data.db`. Старые файлы в `pb_migrations/` применять нельзя — запускать с пустой папкой миграций:
```bash
mkdir -p /home/kuku/Storage/Documents/GitHub/petlyay_gorod/.local/empty_migrations
cd /home/kuku/Storage/Documents/GitHub/petlyay_gorod
./.tools/pocketbase/pocketbase serve --http=0.0.0.0:8090 --dir=./pb_data --hooksDir=./pb_hooks --migrationsDir=./.local/empty_migrations
```
Проброс порта на телефон (если подключён по USB):
```bash
adb -s 2149e087 reverse tcp:8090 tcp:8090
curl -sS http://127.0.0.1:8090/api/health
```
Приложение по умолчанию стучится на `http://127.0.0.1:8090` (`lib/core/network/pb_client.dart`).

## Ключевые файлы интерфейса
- `lib/core/widgets/liquid_glass.dart` — эффект жидкого стекла (честный `frostBlur`, без урезания `* 0.28`).
- `lib/core/widgets/custom_bottom_nav_bar.dart` — нижнее меню (портрет) и перетаскиваемая боковая панель (landscape):
  - Иконки без текстовых подписей (`Semantics` сохранены).
  - По Figma: светлая заливка `#FFFFFF` @ `0.80`, тёмная `#1F1B20` @ `0.70`, `frostBlur: 18.0`, тень `Color(0x40000000)` (`offset: (0, 1)`, `blur: 9.4`, `spread: 1`).
  - Отступы активной плашки: портрет — `3px` сверху/снизу, `4px` слева/справа; landscape — `4px` сверху/снизу, `3px` слева/справа, круглая плашка концентрична рамке панели (`R_inner = R_outer - 3`).
- `assets/vectors/nav_{home,tasks,map,shop,profile}.svg` — все 5 иконок нормализованы в единый `viewBox="0 0 24 24"` (верх `y=2`, низ `y=22`).
- `lib/core/widgets/custom_app_bar.dart` — верхний бар и `showNotificationsSheet` (в landscape открывается строго со стороны боковой панели с колокольчиком).
- `lib/features/profile/presentation/screens/profile_screen.dart` — профиль и `_RepeatingPawTrail`:
  - `SafeArea` вынесен внутрь прокрутки, чтобы фон с лапками шёл до краёв экрана.
  - Используются нерастянутые обрезанные группы лапок из Figma без зеркалирования (`assets/images/profile/paw_band_left_{light,dark}.png`, `paw_band_right_{light,dark}.png`), симметрично от краёв аватарки (`±64px` от центра).
- `lib/features/profile/presentation/screens/favorites_gallery_screen.dart` — «Понравившееся» (фильтры «Все / Места / Задания» поднимаются к стрелке «Назад», отступ до сетки `24px`).
- `assets/images/game/cat/cat_{idle,walk,jump}.png` — спрайты кота для пиксельной мини-игры по Новокузнецку (без серёжек, с треугольными вырезами на ушах).

## Известные заметки
- В `lib/main.dart:34` есть опечатка в ключе `SharedPreferences`: `'onboarding_completedcd /home/...'` — можно почистить при возврате к регистрации.
- После изменений в профиле (лапки) проверяли в Chrome (`http://localhost:8085`); финальный APK с самым последним выравниванием лапок на POCO F6 ещё не пересобирали.
