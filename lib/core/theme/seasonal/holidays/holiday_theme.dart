import 'package:walk_city/core/theme/seasonal/app_season.dart';
import 'package:walk_city/core/theme/seasonal/seasonal_theme_config.dart';

/// Заготовка для праздничных тем (Новый год, День города, фестивали и т.д.).
/// При необходимости можно завести подпапки: `holidays/new_year/`, `holidays/city_day/`.
class HolidaySeasonalTheme extends SeasonalNavDecoration {
  const HolidaySeasonalTheme();

  @override
  AppSeason get season => AppSeason.holiday;

  @override
  String get displayName => 'Праздник';
}
