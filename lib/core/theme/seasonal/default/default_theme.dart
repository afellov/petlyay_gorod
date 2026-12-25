import 'package:walk_city/core/theme/seasonal/app_season.dart';
import 'package:walk_city/core/theme/seasonal/seasonal_theme_config.dart';

/// Обычная тема приложения — чистое `LiquidGlass` без сезонного декора.
class DefaultSeasonalTheme extends SeasonalNavDecoration {
  const DefaultSeasonalTheme();

  @override
  AppSeason get season => AppSeason.regular;

  @override
  String get displayName => 'Обычная';
}
