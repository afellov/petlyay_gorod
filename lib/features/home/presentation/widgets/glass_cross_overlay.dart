import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';

enum CrossVariant { topLeft, bottomRight }

class CrossSpec {
  const CrossSpec({
    required this.cx,
    required this.cy,
    required this.degrees,
    required this.armLengthRatio,
    required this.barThicknessRatio,
  });

  final double cx;
  final double cy;
  final double degrees;
  final double armLengthRatio;
  final double barThicknessRatio;

  Path buildPath(Size size) {
    final centerX = cx * size.width;
    final centerY = cy * size.height;
    final halfLen = (armLengthRatio * size.width) / 2;
    final halfThick = (barThicknessRatio * size.width) / 2;
    final rad = degrees * math.pi / 180.0;
    final cosA = math.cos(rad);
    final sinA = math.sin(rad);

    final local = <Offset>[
      Offset(-halfThick, -halfLen),
      Offset(halfThick, -halfLen),
      Offset(halfThick, -halfThick),
      Offset(halfLen, -halfThick),
      Offset(halfLen, halfThick),
      Offset(halfThick, halfThick),
      Offset(halfThick, halfLen),
      Offset(-halfThick, halfLen),
      Offset(-halfThick, halfThick),
      Offset(-halfLen, halfThick),
      Offset(-halfLen, -halfThick),
      Offset(-halfThick, -halfThick),
    ];

    final path = Path();
    for (var i = 0; i < local.length; i++) {
      final p = local[i];
      final rx = centerX + p.dx * cosA - p.dy * sinA;
      final ry = centerY + p.dx * sinA + p.dy * cosA;
      if (i == 0) {
        path.moveTo(rx, ry);
      } else {
        path.lineTo(rx, ry);
      }
    }
    path.close();
    return path;
  }
}

class _CrossPathCache {
  static final _entries = <({Size size, List<CrossSpec> specs, List<Path> paths})>[];

  static List<Path> resolve(Size size, List<CrossSpec> specs) {
    for (final entry in _entries) {
      if (entry.size == size && identical(entry.specs, specs)) {
        return entry.paths;
      }
    }
    final paths = <Path>[
      for (final spec in specs) spec.buildPath(size),
    ];
    if (_entries.length >= 8) {
      _entries.removeAt(0);
    }
    _entries.add((size: size, specs: specs, paths: paths));
    return paths;
  }
}

class _CrossGlassPainter extends CustomPainter {
  const _CrossGlassPainter({
    required this.specs,
    required this.isDark,
    required this.scale,
  });

  final List<CrossSpec> specs;
  final bool isDark;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final paths = _CrossPathCache.resolve(size, specs);
    for (final path in paths) {
      final rect = path.getBounds();

      final bodyPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFFFCFE3).withValues(alpha: isDark ? 0.34 : 0.42),
            const Color(0xFFDC3978).withValues(alpha: isDark ? 0.40 : 0.38),
            const Color(0xFFA82055).withValues(alpha: isDark ? 0.46 : 0.44),
          ],
          stops: const [0.0, 0.52, 1.0],
        ).createShader(rect);
      canvas.drawPath(path, bodyPaint);

      final rimPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (1.15 * scale).clamp(0.9, 1.5)
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: isDark ? 0.38 : 0.56),
            const Color(0xFFFFA8CC).withValues(alpha: 0.24),
            const Color(0xFFDC3978).withValues(alpha: 0.36),
          ],
          stops: const [0.0, 0.48, 1.0],
        ).createShader(rect);
      canvas.drawPath(path, rimPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CrossGlassPainter oldDelegate) =>
      oldDelegate.specs != specs ||
      oldDelegate.isDark != isDark ||
      oldDelegate.scale != scale;
}

class _CrossClipper extends CustomClipper<Path> {
  const _CrossClipper({required this.specs});

  final List<CrossSpec> specs;

  @override
  Path getClip(Size size) {
    final combined = Path();
    for (final p in _CrossPathCache.resolve(size, specs)) {
      combined.addPath(p, Offset.zero);
    }
    return combined;
  }

  @override
  bool shouldReclip(covariant _CrossClipper oldClipper) =>
      oldClipper.specs != specs;
}

class GlassCrossOverlay extends StatelessWidget {
  const GlassCrossOverlay({
    super.key,
    required this.r,
    required this.variant,
  });

  final AppResponsive r;
  final CrossVariant variant;

  static const _topLeftSpecs = <CrossSpec>[
    CrossSpec(
      cx: 0.5881,
      cy: 0.4931,
      degrees: -29.5,
      armLengthRatio: 0.4646,
      barThicknessRatio: 0.1383,
    ),
    CrossSpec(
      cx: 0.2324,
      cy: 0.4347,
      degrees: 36.0,
      armLengthRatio: 0.2895,
      barThicknessRatio: 0.0860,
    ),
  ];

  static const _bottomRightSpecs = <CrossSpec>[
    CrossSpec(
      cx: 0.4167,
      cy: 0.4972,
      degrees: -29.5,
      armLengthRatio: 0.4791,
      barThicknessRatio: 0.1427,
    ),
    CrossSpec(
      cx: 0.7837,
      cy: 0.5562,
      degrees: 36.0,
      armLengthRatio: 0.2986,
      barThicknessRatio: 0.0887,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final specs = variant == CrossVariant.topLeft
        ? _topLeftSpecs
        : _bottomRightSpecs;

    return IgnorePointer(
      child: RepaintBoundary(
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipPath(
              clipper: _CrossClipper(specs: specs),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 7.0, sigmaY: 7.0),
                child: const SizedBox.expand(),
              ),
            ),
            CustomPaint(
              painter: _CrossGlassPainter(
                specs: specs,
                isDark: isDark,
                scale: r.scale,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
