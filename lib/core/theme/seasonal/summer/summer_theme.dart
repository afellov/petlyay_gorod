import 'package:walk_city/core/theme/seasonal/app_season.dart';
import 'package:walk_city/core/theme/seasonal/seasonal_theme_config.dart';

/// Заготовка для летней темы (например, солнечные блики, тёплый оттенок).
class SummerSeasonalTheme extends SeasonalNavDecoration {
  const SummerSeasonalTheme();

  @override
  AppSeason get season => AppSeason.summer;

  @override
  String get displayName => 'Лето';
}
