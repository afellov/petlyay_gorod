import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/tasks/data/task_routes.dart';

const _pink = Color(0xFFDC3978);

class RoutePreviewCard extends StatelessWidget {
  const RoutePreviewCard({
    super.key,
    required this.route,
    required this.r,
    required this.favorite,
    required this.onToggleFavorite,
    this.onStart,
  });

  final RoutePreview route;
  final AppResponsive r;
  final bool favorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;

    return RepaintBoundary(
      child: Container(
        width: double.infinity,
        height: r.y(163),
        padding: EdgeInsets.fromLTRB(r.x(8), r.y(10), r.x(16), r.y(10)),
        decoration: BoxDecoration(
          color: visuals.card,
          borderRadius: BorderRadius.circular(r.s(15)),
          boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 4)],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(r.s(10)),
              child: SizedBox(
                width: r.x(142),
                height: r.y(143),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: route.asset == null
                          ? const ColoredBox(
                              color: Color(0xFFF0E2E7),
                              child: Center(
                                child: Icon(
                                  Icons.directions_walk,
                                  color: Color(0xFF665A60),
                                  size: 38,
                                ),
                              ),
                            )
                          : Image.asset(
                              route.asset!,
                              fit: BoxFit.cover,
                              cacheWidth: 480,
                              gaplessPlayback: true,
                              errorBuilder: (_, _, _) => const ColoredBox(
                                color: Color(0xFFF0E2E7),
                                child: Center(
                                  child: Icon(
                                    Icons.directions_walk,
                                    color: Color(0xFF665A60),
                                    size: 38,
                                  ),
                                ),
                              ),
                            ),
                    ),
                    if (route.venue != null)
                      Positioned(
                        left: r.x(4),
                        top: r.y(4),
                        child: Container(
                          height: r.y(17),
                          constraints: BoxConstraints(
                            minWidth: r.x(route.venue == 'бардак' ? 64 : 85),
                          ),
                          padding: EdgeInsets.symmetric(horizontal: r.x(6)),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: visuals.card,
                            borderRadius: BorderRadius.circular(r.s(10)),
                          ),
                          child: Text(
                            route.venue!,
                            style: TextStyle(
                              fontFamily: 'UNCAGE',
                              fontSize: r.f(11),
                              height: 1.0,
                              color: visuals.heading,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(width: r.x(14)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: r.y(2)),
                  Row(
                    children: [
                      SizedBox(width: r.x(4)),
                      Container(
                        width: r.s(4),
                        height: r.s(4),
                        decoration: BoxDecoration(
                          color: route.difficultyColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: r.x(6)),
                      Expanded(
                        child: Text(
                          route.difficulty,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Arial',
                            fontSize: r.f(12),
                            height: 14 / 12,
                            color: route.difficultyColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      for (var idx = 0; idx < route.rewards.length; idx++)
                        Padding(
                          padding: EdgeInsets.only(
                            left: idx == 0 ? 0 : r.x(6),
                          ),
                          child: Container(
                            width: r.x(58),
                            height: r.y(17),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: visuals.pill,
                              borderRadius: BorderRadius.circular(r.s(50)),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                route.rewards[idx],
                                maxLines: 1,
                                style: TextStyle(
                                  fontFamily: 'Arial',
                                  color: _pink,
                                  fontSize: r.f(12),
                                  height: 1.0,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: r.y(10)),
                  Text(
                    route.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: r.f(14),
                      height: 16 / 14,
                      fontWeight: FontWeight.w700,
                      color: visuals.heading,
                    ),
                  ),
                  SizedBox(height: r.y(8)),
                  Expanded(
                    child: Text(
                      route.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Arial',
                        fontSize: r.f(11),
                        height: 16 / 11,
                        color: isDark
                            ? const Color(0xFFE8E3E6)
                            : Colors.black.withValues(alpha: 0.80),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: PressScale(
                          onTap: onStart,
                          pressedScale: 0.96,
                          child: Container(
                            height: r.y(30),
                            padding: EdgeInsets.symmetric(horizontal: r.x(8)),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _pink,
                              borderRadius: BorderRadius.circular(r.s(16)),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Начать маршрут',
                                style: TextStyle(
                                  fontFamily: 'Russo One',
                                  fontSize: r.f(12),
                                  height: 14 / 12,
                                  color: isDark
                                      ? const Color(0xFFE8E3E6)
                                      : Colors.white,
                                  shadows: const [
                                    Shadow(
                                      color: Color(0x40000000),
                                      blurRadius: 11.7,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: r.x(28)),
                      PressScale(
                        onTap: onToggleFavorite,
                        pressedScale: 0.90,
                        child: Container(
                          width: r.s(30),
                          height: r.s(30),
                          decoration: BoxDecoration(
                            color: visuals.pill,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            favorite ? Icons.favorite : Icons.favorite_border,
                            color: favorite
                                ? _pink
                                : const Color(0xFFE56999),
                            size: r.s(17),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
