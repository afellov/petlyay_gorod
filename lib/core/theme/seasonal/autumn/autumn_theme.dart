import 'package:walk_city/core/theme/seasonal/app_season.dart';
import 'package:walk_city/core/theme/seasonal/seasonal_theme_config.dart';

/// Заготовка для осенней темы (например, падающие листья, янтарный иней/дымка).
class AutumnSeasonalTheme extends SeasonalNavDecoration {
  const AutumnSeasonalTheme();

  @override
  AppSeason get season => AppSeason.autumn;

  @override
  String get displayName => 'Осень';
}
