import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/location/user_location_service.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/evraz/evraz_data.dart';
import 'package:walk_city/features/map/domain/walking_route.dart';

/// Compact live turn-by-turn navigation bar shown during an active walking route.
class RouteNavigationBanner extends StatelessWidget {
  const RouteNavigationBanner({
    super.key,
    required this.r,
    required this.route,
    required this.progress,
    required this.isEvraz,
    required this.isSimulatingWalk,
    required this.onToggleWalkSimulation,
    required this.onLocateUser,
  });

  final AppResponsive r;
  final WalkingRoute? route;
  final RouteSplitProgress? progress;
  final bool isEvraz;
  final bool isSimulatingWalk;
  final VoidCallback onToggleWalkSimulation;
  final VoidCallback onLocateUser;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final accent = isEvraz ? EvrazColors.orange : AppVisuals.accent;
    final activeStep = progress?.activeStep ??
        (route != null && route!.steps.isNotEmpty ? route!.steps.first : null);
    final remainingM = progress?.remainingMeters ?? route?.distanceMeters ?? 0;
    final remainingMin =
        ((progress?.remainingSeconds ?? route?.durationSeconds ?? 60) / 60)
            .ceil()
            .clamp(1, 999);
    final distLabel = UserLocationService.formatDistance(remainingM);

    return RepaintBoundary(
      child: Container(
        key: const Key('route_navigation_banner'),
        padding: EdgeInsets.symmetric(horizontal: r.x(12), vertical: r.y(10)),
        decoration: BoxDecoration(
          color: visuals.card.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(r.s(16)),
          border: Border.all(color: accent.withValues(alpha: 0.55), width: 1.4),
          boxShadow: [
            BoxShadow(
              color: visuals.shadow,
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: r.s(36),
              height: r.s(36),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(r.s(10)),
              ),
              child: Icon(
                activeStep?.icon ?? Icons.directions_walk_rounded,
                color: accent,
                size: r.s(20),
              ),
            ),
            SizedBox(width: r.x(10)),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activeStep?.instruction ?? 'Построение пешеходного маршрута…',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: r.f(13),
                      fontWeight: FontWeight.w700,
                      color: visuals.heading,
                    ),
                  ),
                  SizedBox(height: r.y(2)),
                  Text(
                    '$distLabel · ~$remainingMin мин пешком'
                    '${route?.fromStreetNetwork == true ? ' · по улицам' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: r.f(11),
                      color: visuals.muted,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: r.x(8)),
            PressScale(
              onTap: onLocateUser,
              child: Container(
                width: r.s(32),
                height: r.s(32),
                decoration: BoxDecoration(
                  color: visuals.page,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.my_location_rounded,
                  size: r.s(17),
                  color: accent,
                ),
              ),
            ),
            SizedBox(width: r.x(6)),
            Semantics(
              button: true,
              label: isSimulatingWalk
                  ? 'Остановить симуляцию ходьбы'
                  : 'Симулировать шаг по маршруту',
              child: PressScale(
                onTap: onToggleWalkSimulation,
                child: Container(
                  key: const Key('walk_simulation_toggle'),
                  height: r.y(32),
                  padding: EdgeInsets.symmetric(horizontal: r.x(10)),
                  decoration: BoxDecoration(
                    color: isSimulatingWalk ? accent : accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isSimulatingWalk
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: r.s(16),
                        color: isSimulatingWalk ? Colors.white : accent,
                      ),
                      SizedBox(width: r.x(3)),
                      Text(
                        isSimulatingWalk ? 'Стоп' : 'Идти',
                        style: TextStyle(
                          fontFamily: 'Arial',
                          fontSize: r.f(11),
                          fontWeight: FontWeight.w700,
                          color: isSimulatingWalk ? Colors.white : accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
