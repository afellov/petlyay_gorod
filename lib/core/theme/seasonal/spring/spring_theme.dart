import 'package:walk_city/core/theme/seasonal/app_season.dart';
import 'package:walk_city/core/theme/seasonal/seasonal_theme_config.dart';

/// Заготовка для весенней темы (например, лепестки, зелень, светлый блик).
class SpringSeasonalTheme extends SeasonalNavDecoration {
  const SpringSeasonalTheme();

  @override
  AppSeason get season => AppSeason.spring;

  @override
  String get displayName => 'Весна';
}
