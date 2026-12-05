import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

/// Figma-inspired Liquid Glass surface with backdrop frost, -45 deg specular rim,
/// and subtle internal refraction sheen.
class LiquidGlass extends StatelessWidget {
  const LiquidGlass({
    super.key,
    required this.borderRadius,
    required this.fillColor,
    required this.child,
    this.frostBlur = 20.0,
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
    final highlightTop = Colors.white.withValues(alpha: isDark ? 0.24 : 0.72);
    final highlightBottom = Colors.white.withValues(alpha: isDark ? 0.10 : 0.35);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: boxShadow,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: frostBlur, sigmaY: frostBlur),
          child: CustomPaint(
            foregroundPainter: _LiquidGlassRimPainter(
              borderRadius: borderRadius,
              topColor: highlightTop,
              bottomColor: highlightBottom,
              midColor: Colors.white.withValues(alpha: isDark ? 0.04 : 0.14),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: borderRadius,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: isDark ? 0.08 : 0.22),
                    Colors.transparent,
                    Colors.white.withValues(alpha: isDark ? 0.03 : 0.08),
                  ],
                  stops: const [0.0, 0.45, 1.0],
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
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
