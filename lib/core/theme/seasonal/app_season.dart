import 'package:flutter/foundation.dart';

/// Доступные сезонные и праздничные оформления приложения.
///
/// Чтобы быстро переключить тему (в том числе через тернарный оператор):
/// ```dart
/// SeasonalThemeController.instance.setSeason(
///   isWinterMode ? AppSeason.winter : AppSeason.regular,
/// );
/// ```
enum AppSeason {
  /// Обычная тема приложения (без сезонного декора).
  regular,

  /// Зимняя тема (иней, снежная шапка, снегопад).
  winter,

  /// Весенняя тема (заготовка для нового дизайна).
  spring,

  /// Летняя тема (заготовка для нового дизайна).
  summer,

  /// Осенняя тема (заготовка для нового дизайна).
  autumn,

  /// Праздничная тема (заготовка: Новый год, День города и т.д.).
  holiday,
}

/// Единый контроллер активного сезонного оформления.
class SeasonalThemeController extends ValueNotifier<AppSeason> {
  SeasonalThemeController._() : super(kDefaultSeason);

  static final SeasonalThemeController instance = SeasonalThemeController._();

  /// Быстрый переключатель по умолчанию через тернарный оператор.
  /// Поменяйте `enableWinter` на `false`, чтобы вернуть обычную тему.
  static const bool enableWinter = true;
  static const AppSeason kDefaultSeason =
      enableWinter ? AppSeason.winter : AppSeason.regular;

  bool get isWinter => value == AppSeason.winter;
  bool get isRegular => value == AppSeason.regular;

  void setSeason(AppSeason season) {
    if (value != season) {
      value = season;
    }
  }

  /// Переключает между зимней и обычной темой через тернарный оператор.
  void toggleWinter() {
    value = value == AppSeason.winter ? AppSeason.regular : AppSeason.winter;
  }
}
