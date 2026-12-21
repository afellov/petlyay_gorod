import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/evraz/evraz_data.dart';

/// Плавающая карточка точки маршрута ЕВРАЗ.
class EvrazSpotDetailCard extends StatelessWidget {
  const EvrazSpotDetailCard({
    super.key,
    required this.waypoint,
    required this.routeActive,
    required this.onClose,
    this.onCheckPoint,
  });

  final EvrazWaypoint waypoint;
  final bool routeActive;
  final VoidCallback onClose;
  final VoidCallback? onCheckPoint;

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive(context);
    final visuals = AppVisuals.of(context);

    return RepaintBoundary(
      child: Container(
        width: r.x(257).clamp(210.0, 280.0),
        decoration: BoxDecoration(
          color: visuals.card,
          borderRadius: BorderRadius.circular(r.s(19.27)),
          boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 10)],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(r.s(15)),
                  child: SizedBox(
                    height: r.y(157),
                    width: double.infinity,
                    child: Image.asset(
                      waypoint.photo,
                      fit: BoxFit.cover,
                      cacheWidth: 840,
                      gaplessPlayback: true,
                      errorBuilder: (_, _, _) =>
                          const ColoredBox(color: Color(0xFFF0E2E7)),
                    ),
                  ),
                ),
                Positioned(
                  top: r.y(8),
                  right: r.x(8),
                  child: GestureDetector(
                    onTap: onClose,
                    child: Container(
                      width: r.s(26),
                      height: r.s(26),
                      decoration: BoxDecoration(
                        color: visuals.card.withValues(alpha: 0.90),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        size: r.s(15),
                        color: visuals.heading,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                r.x(15),
                r.y(14),
                r.x(15),
                r.y(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    waypoint.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: r.f(18),
                      height: 21 / 18,
                      fontWeight: FontWeight.w700,
                      color: visuals.heading,
                    ),
                  ),
                  SizedBox(height: r.y(10)),
                  Row(
                    children: [
                      SvgPicture.asset(
                        AppAssets.mapPin,
                        width: r.s(16),
                        height: r.s(16),
                      ),
                      SizedBox(width: r.x(8)),
                      Expanded(
                        child: Text(
                          waypoint.place,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Arial',
                            fontSize: r.f(14),
                            color: visuals.heading,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (routeActive && onCheckPoint != null) ...[
                    SizedBox(height: r.y(14)),
                    SizedBox(
                      width: double.infinity,
                      height: r.y(30),
                      child: PressScale(
                        onTap: onCheckPoint,
                        pressedScale: 0.96,
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: EvrazColors.red,
                            borderRadius: BorderRadius.circular(r.s(15)),
                          ),
                          child: Text(
                            'Отметить точку',
                            style: TextStyle(
                              fontFamily: 'Russo One',
                              fontSize: r.f(11),
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Свёрнутая панель активного маршрута (спящий феникс).
class EvrazSleepingPhoenixDock extends StatelessWidget {
  const EvrazSleepingPhoenixDock({super.key, required this.onExpand});

  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive(context);
    final visuals = AppVisuals.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        IgnorePointer(
          child: Image.asset(
            AppAssets.evrazPhoenixSleeping,
            width: r.x(221).clamp(160.0, 240.0),
            height: r.y(94).clamp(68.0, 108.0),
            fit: BoxFit.contain,
            cacheWidth: 640,
            gaplessPlayback: true,
          ),
        ),
        const Spacer(),
        PressScale(
          onTap: onExpand,
          pressedScale: 0.92,
          child: Container(
            width: r.s(52),
            height: r.s(52),
            decoration: BoxDecoration(
              color: visuals.card,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 8)],
            ),
            child: Icon(
              Icons.keyboard_arrow_up,
              color: visuals.heading,
              size: r.s(26),
            ),
          ),
        ),
      ],
    );
  }
}

/// Стоящий феникс — метка маршрута ЕВРАЗ на карте в обычном состоянии.
class EvrazPhoenixMapPin extends StatelessWidget {
  const EvrazPhoenixMapPin({super.key, this.size});

  final Size? size;

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive(context);
    final w = size?.width ?? r.x(118);
    final h = size?.height ?? r.y(148);
    return Image.asset(
      AppAssets.evrazPhoenixFlying,
      width: w,
      height: h,
      fit: BoxFit.contain,
      cacheWidth: 420,
      gaplessPlayback: true,
    );
  }
}

/// Оранжевый маркер маршрута ЕВРАЗ.
class EvrazOrangeMarker extends StatelessWidget {
  const EvrazOrangeMarker({super.key, this.selected = false});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final size = selected ? 34.0 : 21.0;
    return Center(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: EvrazColors.orange,
          border: Border.all(
            color: EvrazColors.red,
            width: selected ? 2.6 : 1.8,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.white.withValues(alpha: selected ? 0.90 : 0.72),
              blurRadius: selected ? 14 : 9,
              spreadRadius: selected ? 3 : 1,
            ),
          ],
        ),
      ),
    );
  }
}
