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
        : (refraction ? 0.85 : 0.65);
    final bottomRimAlpha = isDark
        ? (refraction ? 0.16 : 0.08)
        : (refraction ? 0.50 : 0.30);
    final midRimAlpha = isDark
        ? 0.06
        : 0.08;
    final borderOutline = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.08);

    final effectiveBlur = frostBlur > 0
        ? frostBlur.clamp(0.0, 24.0)
        : 0.0;
    final backdropKey = BackdropGroup.of(context)?.backdropKey;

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
            if (effectiveBlur > 0)
              Positioned.fill(
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: effectiveBlur,
                    sigmaY: effectiveBlur,
                  ),
                  backdropGroupKey: backdropKey,
                  child: const ColoredBox(color: Colors.transparent),
                ),
              ),
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _LiquidGlassSurfacePainter(
                    borderRadius: borderRadius,
                    fillColor: fillColor,
                    isDark: isDark,
                    refraction: refraction,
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
    double maxExpand = 0.0;
    for (final s in shadows) {
      final expand =
          s.spreadRadius + s.blurSigma * 3.0 + s.offset.dx.abs() + s.offset.dy.abs();
      if (expand > maxExpand) maxExpand = expand;
    }
    final outsideClip = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(rect.inflate(maxExpand + 6.0))
      ..addRRect(rrect.deflate(0.8));

    canvas.save();
    canvas.clipPath(outsideClip);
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

class _LiquidGlassSurfacePainter extends CustomPainter {
  const _LiquidGlassSurfacePainter({
    required this.borderRadius,
    required this.fillColor,
    required this.isDark,
    required this.refraction,
    required this.topColor,
    required this.midColor,
    required this.bottomColor,
    required this.strokeWidth,
  });

  final BorderRadius borderRadius;
  final Color fillColor;
  final bool isDark;
  final bool refraction;
  final Color topColor;
  final Color midColor;
  final Color bottomColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final fillRRect = borderRadius.toRRect(rect);
    canvas.drawRRect(fillRRect, Paint()..color = fillColor);

    if (refraction && isDark) {
      final sheenPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.09),
            Colors.transparent,
            Colors.white.withValues(alpha: 0.04),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(rect);
      canvas.drawRRect(fillRRect, sheenPaint);
    }

    final rimRRect = fillRRect.deflate(strokeWidth * 0.5);
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = isDark ? strokeWidth : 1.0
      ..shader = isDark
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [topColor, midColor, bottomColor],
              stops: const [0.0, 0.48, 1.0],
            ).createShader(rect)
          : LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0.95),
                const Color(0xFF000000).withValues(alpha: 0.08),
              ],
            ).createShader(rect);
    canvas.drawRRect(rimRRect, rimPaint);
  }

  @override
  bool shouldRepaint(_LiquidGlassSurfacePainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.fillColor != fillColor ||
      oldDelegate.isDark != isDark ||
      oldDelegate.refraction != refraction ||
      oldDelegate.topColor != topColor ||
      oldDelegate.midColor != midColor ||
      oldDelegate.bottomColor != bottomColor ||
      oldDelegate.strokeWidth != strokeWidth;
}
