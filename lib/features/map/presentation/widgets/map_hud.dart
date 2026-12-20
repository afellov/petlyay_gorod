import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/location/user_location_service.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';

/// Bottom map HUD containing live location pill, optional walk simulation badge,
/// and follow-camera indicator without forcing parent rebuilds.
class MapBottomHud extends StatelessWidget {
  const MapBottomHud({
    super.key,
    required this.r,
    required this.locating,
    required this.following,
    required this.sourceState,
    required this.onLocateMe,
    this.onResetSimulation,
  });

  final AppResponsive r;
  final bool locating;
  final bool following;
  final LocationSourceState sourceState;
  final VoidCallback onLocateMe;
  final VoidCallback? onResetSimulation;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final bgColor = visuals.dark
        ? const Color(0xFF141826).withValues(alpha: 0.88)
        : visuals.card.withValues(alpha: 0.94);
    final fgColor = visuals.dark ? Colors.white : visuals.heading;
    final borderColor = following
        ? AppVisuals.accent.withValues(alpha: 0.72)
        : fgColor.withValues(alpha: 0.14);

    return RepaintBoundary(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (sourceState == LocationSourceState.simulatedWalk &&
              onResetSimulation != null)
            PressScale(
              onTap: onResetSimulation,
              child: Container(
                height: r.y(36),
                padding: EdgeInsets.symmetric(horizontal: r.x(12)),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(r.s(18)),
                  border: Border.all(
                    color: AppVisuals.accent.withValues(alpha: 0.55),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.directions_walk_rounded,
                      size: r.s(16),
                      color: AppVisuals.accent,
                    ),
                    SizedBox(width: r.x(5)),
                    Text(
                      'Сброс GPS',
                      style: TextStyle(
                        fontFamily: 'Arial',
                        fontSize: r.f(12),
                        fontWeight: FontWeight.w700,
                        color: fgColor,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            const SizedBox.shrink(),
          Semantics(
            button: true,
            label: 'Моё местоположение',
            child: PressScale(
              onTap: onLocateMe,
              child: Container(
                key: const Key('map_location_button'),
                height: r.y(40),
                padding: EdgeInsets.symmetric(horizontal: r.x(14)),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(r.s(20)),
                  border: Border.all(color: borderColor, width: following ? 1.5 : 1),
                  boxShadow: [
                    BoxShadow(
                      color: visuals.shadow,
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (locating)
                      SizedBox(
                        width: r.s(16),
                        height: r.s(16),
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppVisuals.accent,
                        ),
                      )
                    else
                      Icon(
                        following
                            ? Icons.gps_fixed_rounded
                            : Icons.my_location_rounded,
                        size: r.s(18),
                        color: AppVisuals.accent,
                      ),
                    SizedBox(width: r.x(6)),
                    Text(
                      'Моё местоположение',
                      style: TextStyle(
                        fontFamily: 'Arial',
                        fontSize: r.f(13),
                        fontWeight: FontWeight.w700,
                        color: fgColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
