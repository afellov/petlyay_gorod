import 'package:flutter/widgets.dart';
import 'package:walk_city/core/theme/seasonal/app_season.dart';
import 'package:walk_city/core/theme/seasonal/seasonal_theme_config.dart';
import 'package:walk_city/core/theme/seasonal/winter/winter_frost_overlay.dart';

/// Зимняя тема приложения:
/// - морозный иней по углам (горизонтальные и вертикальные панели),
/// - снежная шапка сверху нижнего меню (с осыпанием при кликах),
/// - лёгкий снегопад вокруг меню и боковой панели.
class WinterSeasonalTheme extends SeasonalNavDecoration {
  const WinterSeasonalTheme();

  @override
  AppSeason get season => AppSeason.winter;

  @override
  String get displayName => 'Зима';

  @override
  ChangeNotifier? createEffectController(TickerProvider vsync) =>
      WinterSnowController()..attachTicker(vsync);

  @override
  void onNavTap(
    ChangeNotifier? controller, {
    required bool vertical,
    required double tapXFraction,
    required double barWidth,
  }) {
    if (controller is WinterSnowController) {
      controller.shake(tapXFraction: tapXFraction, barWidth: barWidth);
    }
  }

  @override
  Widget? buildPillOverlay(
    BuildContext context, {
    required bool vertical,
    double? opacity,
  }) => FrostEdgeOverlay(
    vertical: vertical,
    opacity: opacity,
  );

  @override
  Widget? buildTopCap(
    BuildContext context, {
    required double borderRadius,
    required ChangeNotifier? controller,
    double capHeight = 14.0,
    double horizontalInset = 30.0,
  }) {
    if (controller is! WinterSnowController) return null;
    return SnowCapWidget(
      borderRadius: borderRadius,
      controller: controller,
      capHeight: capHeight,
      horizontalInset: horizontalInset,
    );
  }

  @override
  Widget? buildAmbientBackdrop(
    BuildContext context, {
    required bool vertical,
    int particleCount = 18,
  }) => BottomSnowfall(
    flakeCount: vertical ? 16 : particleCount,
  );
}
