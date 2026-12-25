# Сезонные и праздничные темы (`lib/core/theme/seasonal`)

Модульная архитектура для быстрого переключения и добавления новых визуальных тем (обычная, зима, весна, лето, осень, праздники или любой кастомный дизайн).

## Структура папок

```text
lib/core/theme/seasonal/
├── app_season.dart              # Enum AppSeason + SeasonalThemeController (быстрый переключатель)
├── seasonal_theme_config.dart   # Базовый интерфейс SeasonalNavDecoration + resolveSeasonalTheme()
├── seasonal_themes.dart         # Общий barrel-экспорт
├── README.md                    # Эта инструкция
├── default/
│   └── default_theme.dart       # Обычная тема (чистое LiquidGlass без декора)
├── winter/
│   ├── winter_theme.dart        # Зимняя тема (реализация SeasonalNavDecoration)
│   └── winter_frost_overlay.dart# Иней, снежная шапка, осыпание и снегопад
├── spring/
│   └── spring_theme.dart        # Заготовка под весну
├── summer/
│   └── summer_theme.dart        # Заготовка под лето
├── autumn/
│   └── autumn_theme.dart        # Заготовка под осень
└── holidays/
    └── holiday_theme.dart       # Заготовка под праздники (Новый год, День города и т.д.)
```

## Как переключить тему (в том числе через тернарный оператор)

1. **Глобально по умолчанию** в `app_season.dart`:
   ```dart
   static const bool enableWinter = true; // false -> обычная тема
   static const AppSeason kDefaultSeason =
       enableWinter ? AppSeason.winter : AppSeason.regular;
   ```
2. **В рантайме** из любого виджета или экрана настроек:
   ```dart
   SeasonalThemeController.instance.setSeason(
     isWinter ? AppSeason.winter : AppSeason.regular,
   );
   // или просто:
   SeasonalThemeController.instance.toggleWinter();
   ```

## Как добавить свою новую тему

1. Создайте папку `lib/core/theme/seasonal/<my_theme>/` и положите туда все виджеты/анимации новой темы.
2. Создайте класс `<MyTheme> extends SeasonalNavDecoration` и переопределите нужные слои:
   - `buildPillOverlay` — эффект внутри стеклянной пилюли (иней, блик, лепестки и т.п.),
   - `buildTopCap` — декор поверх верхнего края нижнего меню (сугроб, гирлянда и т.п.),
   - `buildAmbientBackdrop` — фоновый слой вокруг меню (снегопад, листья, конфетти),
   - `createEffectController` / `onNavTap` — интерактивные эффекты при нажатии.
3. Добавьте новое значение в `enum AppSeason` (`app_season.dart`) и ветку в `resolveSeasonalTheme()` (`seasonal_theme_config.dart`).
4. При необходимости добавьте экспорт в `seasonal_themes.dart`.
