import 'package:flutter/widgets.dart';
import 'package:walk_city/core/theme/seasonal/app_season.dart';
import 'package:walk_city/core/theme/seasonal/autumn/autumn_theme.dart';
import 'package:walk_city/core/theme/seasonal/default/default_theme.dart';
import 'package:walk_city/core/theme/seasonal/holidays/holiday_theme.dart';
import 'package:walk_city/core/theme/seasonal/spring/spring_theme.dart';
import 'package:walk_city/core/theme/seasonal/summer/summer_theme.dart';
import 'package:walk_city/core/theme/seasonal/winter/winter_theme.dart';

/// Базовый интерфейс декора навигации для сезонных и праздничных тем.
///
/// Чтобы добавить собственный новый дизайн:
/// 1. Создайте папку `lib/core/theme/seasonal/<name>/`.
/// 2. Реализуйте класс `extends SeasonalNavDecoration`.
/// 3. Добавьте значение в [AppSeason] и ветку в [resolveSeasonalTheme].
abstract class SeasonalNavDecoration {
  const SeasonalNavDecoration();

  AppSeason get season;

  /// Человекочитаемое название темы.
  String get displayName;

  /// Создаёт контроллер эффектов (например, накопления снега), если нужен.
  /// Вызывается один раз в `State.initState`.
  ChangeNotifier? createEffectController(TickerProvider vsync) => null;

  /// Реакция на нажатие по меню (например, стряхивание снега).
  void onNavTap(
    ChangeNotifier? controller, {
    required bool vertical,
    required double tapXFraction,
    required double barWidth,
  }) {}

  /// Оверлей внутри стеклянной пилюли (иней по углам, листья, лепестки и т.д.).
  Widget? buildPillOverlay(
    BuildContext context, {
    required bool vertical,
    double? opacity,
  }) => null;

  /// Декор поверх верхнего края горизонтального меню (например, снежная шапка).
  Widget? buildTopCap(
    BuildContext context, {
    required double borderRadius,
    required ChangeNotifier? controller,
    double capHeight = 14.0,
    double horizontalInset = 30.0,
  }) => null;

  /// Фоновый атмосферный слой вокруг меню (например, снегопад).
  Widget? buildAmbientBackdrop(
    BuildContext context, {
    required bool vertical,
    int particleCount = 18,
  }) => null;
}

/// Разрешает активную тему по [AppSeason].
SeasonalNavDecoration resolveSeasonalTheme(AppSeason season) {
  return switch (season) {
    AppSeason.regular => const DefaultSeasonalTheme(),
    AppSeason.winter => const WinterSeasonalTheme(),
    AppSeason.spring => const SpringSeasonalTheme(),
    AppSeason.summer => const SummerSeasonalTheme(),
    AppSeason.autumn => const AutumnSeasonalTheme(),
    AppSeason.holiday => const HolidaySeasonalTheme(),
  };
}
