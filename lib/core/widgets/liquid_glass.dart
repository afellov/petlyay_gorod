import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

/// Figma Liquid Glass surface with outer-only drop shadow (showShadowBehindNode: false),
/// isolated backdrop frost so animations stay smooth, and -45 deg specular rim.
class LiquidGlass extends StatelessWidget {
  const LiquidGlass({
    super.key,
    required this.borderRadius,
    required this.fillColor,
    required this.child,
    this.frostBlur = 6.0,
    this.boxShadow,
  });

  final BorderRadius borderRadius;
  final Color fillColor;
  final double frostBlur;
  final List<BoxShadow>? boxShadow;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final highlightTop = Colors.white.withValues(alpha: isDark ? 0.22 : 0.78);
    final highlightBottom = Colors.white.withValues(alpha: isDark ? 0.08 : 0.36);

    return CustomPaint(
      painter: boxShadow != null && boxShadow!.isNotEmpty
          ? _OuterShadowPainter(
              borderRadius: borderRadius,
              shadows: boxShadow!,
            )
          : null,
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: frostBlur > 0
                    ? BackdropFilter(
                        filter: ImageFilter.blur(
                          sigmaX: frostBlur,
                          sigmaY: frostBlur,
                        ),
                        child: const SizedBox.expand(),
                      )
                    : const SizedBox.expand(),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  foregroundPainter: _LiquidGlassRimPainter(
                    borderRadius: borderRadius,
                    topColor: highlightTop,
                    midColor: Colors.white.withValues(
                      alpha: isDark ? 0.04 : 0.16,
                    ),
                    bottomColor: highlightBottom,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: fillColor,
                      borderRadius: borderRadius,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: isDark ? 0.06 : 0.24),
                          Colors.transparent,
                          Colors.white.withValues(alpha: isDark ? 0.02 : 0.10),
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

/// Paints drop shadows strictly outside [borderRadius] so shadows never darken
/// translucent glass surfaces.
class _OuterShadowPainter extends CustomPainter {
  const _OuterShadowPainter({
    required this.borderRadius,
    required this.shadows,
  });

  final BorderRadius borderRadius;
  final List<BoxShadow> shadows;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect);
    final cutout = Path.combine(
      PathOperation.difference,
      Path()..addRect(rect.inflate(40)),
      Path()..addRRect(rrect),
    );
    canvas.save();
    canvas.clipPath(cutout);
    for (final s in shadows) {
      final paint = Paint()
        ..color = s.color
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s.blurSigma);
      canvas.drawRRect(rrect.shift(s.offset).inflate(s.spreadRadius), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OuterShadowPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.shadows != shadows;
}

class _LiquidGlassRimPainter extends CustomPainter {
  const _LiquidGlassRimPainter({
    required this.borderRadius,
    required this.topColor,
    required this.midColor,
    required this.bottomColor,
  });

  final BorderRadius borderRadius;
  final Color topColor;
  final Color midColor;
  final Color bottomColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect).deflate(0.6);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [topColor, midColor, bottomColor],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(_LiquidGlassRimPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.topColor != topColor ||
      oldDelegate.bottomColor != bottomColor;
}
