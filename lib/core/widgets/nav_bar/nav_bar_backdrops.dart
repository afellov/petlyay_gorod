import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';

class ArcDragHandlePainter extends CustomPainter {
  const ArcDragHandlePainter({
    required this.railWidth,
    required this.color,
    required this.shadowColor,
    required this.active,
  });

  final double railWidth;
  final Color color;
  final Color shadowColor;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = railWidth * 0.5 + 5.5;
    final center = Offset(size.width * 0.5, 13.0 + railWidth * 0.5);
    final sweep = active ? 0.92 : 0.72;
    final startAngle = -math.pi * 0.5 - sweep * 0.5;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final shadowPaint = Paint()
      ..color = shadowColor
      ..strokeWidth = active ? 6.0 : 5.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
    canvas.drawArc(rect, startAngle, sweep, false, shadowPaint);

    final arcPaint = Paint()
      ..color = color
      ..strokeWidth = active ? 4.5 : 3.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawArc(rect, startAngle, sweep, false, arcPaint);
  }

  @override
  bool shouldRepaint(ArcDragHandlePainter oldDelegate) =>
      oldDelegate.railWidth != railWidth ||
      oldDelegate.color != color ||
      oldDelegate.shadowColor != shadowColor ||
      oldDelegate.active != active;
}

class NavBackdrop extends StatelessWidget {
  const NavBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fadeBase = isDark ? const Color(0xFF151216) : Colors.white;

    return IgnorePointer(
      child: RepaintBoundary(
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    fadeBase.withValues(alpha: 0.0),
                    fadeBase.withValues(alpha: 0.14),
                    fadeBase.withValues(alpha: 0.44),
                    fadeBase.withValues(alpha: 0.74),
                    fadeBase.withValues(alpha: isDark ? 0.90 : 0.88),
                  ],
                  stops: const [0.0, 0.22, 0.50, 0.78, 1.0],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: AppResponsive(context).y(84),
              child: Image.asset(
                'assets/images/navigation/nav_decoration.png',
                repeat: ImageRepeat.repeatX,
                alignment: Alignment.bottomCenter,
                opacity: AlwaysStoppedAnimation<double>(isDark ? 0.45 : 0.72),
                cacheHeight: 256,
                gaplessPlayback: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SideRailBackdrop extends StatelessWidget {
  const SideRailBackdrop({super.key, required this.dockFraction});

  final double dockFraction;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fadeBase = isDark ? const Color(0xFF151216) : Colors.white;
    final onRight = dockFraction >= 0.5;
    final maxBgAlpha = isDark ? 0.72 : 0.70;

    return IgnorePointer(
      child: RepaintBoundary(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: onRight ? Alignment.centerLeft : Alignment.centerRight,
              end: onRight ? Alignment.centerRight : Alignment.centerLeft,
              colors: [
                fadeBase.withValues(alpha: 0.0),
                fadeBase.withValues(alpha: maxBgAlpha * 0.08),
                fadeBase.withValues(alpha: maxBgAlpha * 0.30),
                fadeBase.withValues(alpha: maxBgAlpha * 0.68),
                fadeBase.withValues(alpha: maxBgAlpha),
              ],
              stops: const [0.0, 0.24, 0.50, 0.78, 1.0],
            ),
          ),
        ),
      ),
    );
  }
}
