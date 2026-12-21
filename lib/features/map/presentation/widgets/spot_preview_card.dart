import 'package:flutter/material.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/features/map/data/map_spots.dart';
import 'package:walk_city/features/map/domain/walking_route.dart';

class SpotPreviewCard extends StatelessWidget {
  const SpotPreviewCard({
    super.key,
    required this.spot,
    required this.distanceLabel,
    required this.etaLabel,
    required this.routeActive,
    required this.routeLoading,
    required this.completedPoints,
    this.activeRoute,
    required this.onClose,
    required this.onStart,
    required this.onStop,
    required this.onCheckPoint,
  });

  final MapSpot spot;
  final String distanceLabel;
  final String etaLabel;
  final bool routeActive;
  final bool routeLoading;
  final int completedPoints;
  final WalkingRoute? activeRoute;
  final VoidCallback onClose;
  final VoidCallback onStart;
  final VoidCallback onStop;
  final VoidCallback onCheckPoint;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final total = spot.totalStops;
    final progress = total == 0 ? 0.0 : (completedPoints / total).clamp(0.0, 1.0);
    final pct = (progress * 100).round();

    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: visuals.card,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 10)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _Pill(text: spot.xp),
                      if (spot.pointsValue > 0) _Pill(text: spot.points),
                      _Pill(text: '$distanceLabel · $etaLabel', neutral: true),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: onClose,
                  child: Icon(
                    Icons.close_rounded,
                    color: visuals.muted,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              spot.title,
              style: TextStyle(
                fontFamily: 'UNCAGE',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: visuals.heading,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              spot.subtitle,
              style: TextStyle(fontSize: 12, color: visuals.body),
            ),
            const SizedBox(height: 10),
            if (!routeActive)
              SizedBox(
                width: double.infinity,
                height: 36,
                child: ElevatedButton(
                  onPressed: onStart,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppVisuals.accent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    routeLoading ? 'Прокладываем путь…' : 'Построить маршрут',
                    style: const TextStyle(
                      fontFamily: 'Russo One',
                      fontSize: 13,
                    ),
                  ),
                ),
              )
            else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Пройдено $completedPoints/$total точек',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: visuals.heading,
                    ),
                  ),
                  Text(
                    '$pct%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppVisuals.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  backgroundColor: visuals.pill,
                  valueColor: const AlwaysStoppedAnimation(AppVisuals.accent),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 34,
                      child: ElevatedButton(
                        onPressed: onCheckPoint,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppVisuals.accent,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: const StadiumBorder(),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            completedPoints + 1 >= total
                                ? 'Завершить'
                                : 'Отметить точку',
                            style: const TextStyle(
                              fontFamily: 'Russo One',
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 34,
                    child: OutlinedButton(
                      onPressed: onStop,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppVisuals.accent,
                        side: const BorderSide(color: AppVisuals.accent),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text(
                        'Остановить',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, this.neutral = false});

  final String text;
  final bool neutral;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: neutral ? visuals.page : visuals.pill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: neutral ? visuals.heading : visuals.accentText,
        ),
      ),
    );
  }
}
