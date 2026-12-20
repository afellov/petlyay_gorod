import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';

const _darkTaskSurface = Color(0xFF462134);
const _mapAssetLight = 'assets/images/tasks/route_map.png';
const _mapAssetDark = 'assets/images/tasks/route_map_dark.png';

class RandomMarkersBanner extends StatelessWidget {
  const RandomMarkersBanner({super.key, required this.r, this.onFindMarkers});

  final AppResponsive r;
  final VoidCallback? onFindMarkers;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;

    return RepaintBoundary(
      child: Container(
        width: double.infinity,
        height: r.y(152),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: visuals.card,
          borderRadius: BorderRadius.circular(r.s(20)),
          boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 4)],
        ),
        child: LayoutBuilder(
          builder: (context, bounds) {
            final textWidth = (bounds.maxWidth * 0.54).clamp(0.0, r.x(191));
            return Stack(
              children: [
                Positioned(
                  right: -r.x(1.7),
                  top: -r.y(1),
                  width: r.x(211.7),
                  height: r.y(153.3),
                  child: IgnorePointer(
                    child: Image.asset(
                      AppAssets.bannerSplatter,
                      fit: BoxFit.cover,
                      cacheWidth: 640,
                      gaplessPlayback: true,
                    ),
                  ),
                ),
                Positioned(
                  right: r.x(11),
                  top: r.y(11),
                  bottom: r.y(11),
                  width: r.x(126),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(r.s(11)),
                    child: Image.asset(
                      isDark ? _mapAssetDark : _mapAssetLight,
                      fit: BoxFit.cover,
                      cacheWidth: 420,
                      gaplessPlayback: true,
                      errorBuilder: (_, _, _) => const _MapArtworkPlaceholder(),
                    ),
                  ),
                ),
                Positioned(
                  left: r.x(14),
                  top: r.y(18),
                  right: r.x(140),
                  child: Text(
                    'Случайные метки',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: r.f(20),
                      height: 22 / 20,
                      fontWeight: FontWeight.w700,
                      color: visuals.heading,
                    ),
                  ),
                ),
                Positioned(
                  left: r.x(14),
                  top: r.y(52),
                  width: textWidth,
                  child: Text(
                    'Ищите случайные метки на карте города и получайте награды за каждую пройденную точку!',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: r.f(12),
                      height: 16 / 12,
                      color: isDark
                          ? const Color(0xFFE8E3E6)
                          : const Color(0xFF4C4C4C),
                    ),
                  ),
                ),
                Positioned(
                  left: r.x(12),
                  bottom: r.y(12),
                  child: PressScale(
                    onTap: onFindMarkers,
                    pressedScale: 0.96,
                    child: Container(
                      width: r.x(143),
                      height: r.y(28),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isDark
                            ? _darkTaskSurface
                            : const Color(0xFFE56999),
                        borderRadius: BorderRadius.circular(r.s(50)),
                      ),
                      child: Text(
                        'Искать метки',
                        style: TextStyle(
                          fontFamily: 'Russo One',
                          fontSize: r.f(12),
                          height: 22 / 12,
                          color: isDark ? const Color(0xFFE8D6DD) : Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MapArtworkPlaceholder extends StatelessWidget {
  const _MapArtworkPlaceholder();
  @override
  Widget build(BuildContext context) => const CustomPaint(
    painter: _MapArtworkPainter(),
    child: SizedBox.expand(),
  );
}

class _MapArtworkPainter extends CustomPainter {
  const _MapArtworkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(bounds, Paint()..color = const Color(0xFFF5E4E8));
    final street = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = 4;
    final blocks = [
      const Color(0xFFD7CDD7),
      const Color(0xFFE6D6D9),
      const Color(0xFFCDC1CE),
      const Color(0xFFD5DDBB),
    ];
    for (var column = -2; column < 9; column++) {
      for (var row = -2; row < 9; row++) {
        final rect = Rect.fromLTWH(
          column * 23.0 + (row.isEven ? 9 : 0),
          row * 21.0,
          19,
          17,
        );
        canvas.drawRect(
          rect,
          Paint()..color = blocks[(column.abs() + row.abs()) % blocks.length],
        );
      }
    }
    for (var x = -size.height; x < size.width + size.height; x += 24) {
      canvas.drawLine(
        Offset(x.toDouble(), 0),
        Offset(x + size.height, size.height),
        street,
      );
    }
    final river = Path()
      ..moveTo(size.width * .38, size.height)
      ..cubicTo(
        size.width * .65,
        size.height * .73,
        size.width * .67,
        size.height * .61,
        size.width,
        size.height * .5,
      );
    canvas.drawPath(
      river,
      Paint()
        ..color = const Color(0xFFF2EBCD)
        ..strokeWidth = 26
        ..style = PaintingStyle.stroke,
    );
    canvas.drawPath(
      river,
      Paint()
        ..color = const Color(0xFF91B3D5)
        ..strokeWidth = 19
        ..style = PaintingStyle.stroke,
    );
    final points = [
      Offset(size.width * .75, size.height * .18),
      Offset(size.width * .36, size.height * .51),
      Offset(size.width * .79, size.height * .79),
    ];
    final route = Path()
      ..moveTo(points[0].dx, points[0].dy)
      ..quadraticBezierTo(
        size.width * .78,
        size.height * .4,
        points[1].dx,
        points[1].dy,
      )
      ..quadraticBezierTo(
        size.width * .35,
        size.height * .83,
        points[2].dx,
        points[2].dy,
      );
    final metrics = route.computeMetrics();
    final dash = Paint()
      ..color = const Color(0xFFD84980)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    for (final metric in metrics) {
      for (double d = 0; d < metric.length; d += 8) {
        canvas.drawPath(
          metric.extractPath(d, (d + 4).clamp(0, metric.length)),
          dash,
        );
      }
    }
    for (final point in points) {
      canvas.drawCircle(point, 12, Paint()..color = const Color(0xFFD84980));
      canvas.drawCircle(point, 5, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _MapArtworkPainter oldDelegate) => false;
}
