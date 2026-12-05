import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

/// Figma Liquid Glass surface matching exported Glass presets:
/// - Filter pills: refraction 0, depth 1, frost 15, light -45 deg 80%, no behind-node shadow.
/// - Navigation island: refraction 100, depth 100, dispersion 100, frost 46, light -45 deg 80%.
///
/// Drop shadow is rendered via [foregroundPainter] strictly outside [borderRadius]
/// AFTER [BackdropFilter] so dark shadows are never pulled inward by the blur.
class LiquidGlass extends StatelessWidget {
  const LiquidGlass({
    super.key,
    required this.borderRadius,
    required this.fillColor,
    required this.child,
    this.frostBlur = 14.0,
    this.refraction = true,
    this.boxShadow,
  });

  final BorderRadius borderRadius;
  final Color fillColor;
  final double frostBlur;
  final bool refraction;
  final List<BoxShadow>? boxShadow;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topRimAlpha = isDark
        ? (refraction ? 0.34 : 0.18)
        : (refraction ? 0.92 : 0.72);
    final bottomRimAlpha = isDark
        ? (refraction ? 0.16 : 0.08)
        : (refraction ? 0.60 : 0.35);
    final midRimAlpha = isDark
        ? 0.06
        : (refraction ? 0.12 : 0.08);
    final borderOutline = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);

    return CustomPaint(
      foregroundPainter: boxShadow != null && boxShadow!.isNotEmpty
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
            if (frostBlur > 0)
              Positioned.fill(
                child: RepaintBoundary(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: frostBlur,
                      sigmaY: frostBlur,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: fillColor,
                    borderRadius: borderRadius,
                  ),
                ),
              ),
            ),
            if (refraction)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: borderRadius,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: isDark ? 0.09 : 0.28),
                          Colors.transparent,
                          Colors.white.withValues(alpha: isDark ? 0.04 : 0.14),
                        ],
                        stops: const [0.0, 0.45, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _LiquidGlassRimPainter(
                    borderRadius: borderRadius,
                    topColor: Colors.white.withValues(alpha: topRimAlpha),
                    midColor: isDark
                        ? Colors.white.withValues(alpha: midRimAlpha)
                        : borderOutline,
                    bottomColor: Colors.white.withValues(alpha: bottomRimAlpha),
                    strokeWidth: refraction ? 1.5 : 1.0,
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

/// Draws drop shadow strictly OUTSIDE [borderRadius] AFTER backdrop blur,
/// eliminating dark inner vignette bleeding inside translucent glass.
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
    required this.strokeWidth,
  });

  final BorderRadius borderRadius;
  final Color topColor;
  final Color midColor;
  final Color bottomColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect).deflate(strokeWidth * 0.5);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [topColor, midColor, bottomColor],
        stops: const [0.0, 0.48, 1.0],
      ).createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(_LiquidGlassRimPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.topColor != topColor ||
      oldDelegate.bottomColor != bottomColor ||
      oldDelegate.strokeWidth != strokeWidth;
}
