import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Proportional responsive helper calibrated to the 440x956 Figma frame.
class AppResponsive {
  static const double designWidth = 440.0;
  static const double designHeight = 956.0;

  final double screenWidth;
  final double screenHeight;
  final double scale;

  AppResponsive._({
    required this.screenWidth,
    required this.screenHeight,
    required this.scale,
  });

  factory AppResponsive(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final width = size.width;
    final height = size.height;

    // On mobile widths (< 480), scale proportionally from 440x956 Figma frame.
    // On tablet/desktop widths (>= 480), keep crisp 1.0 Figma scale while containers
    // expand to use the available viewport width.
    final rawScale = width < 480
        ? math.min(width / designWidth, height / designHeight)
        : (height < 640 ? 0.85 : 1.0);
    return AppResponsive._(
      screenWidth: width,
      screenHeight: height,
      scale: rawScale.clamp(0.68, 1.0),
    );
  }

  bool get isTablet => screenWidth >= 600;

  bool get isWide => screenWidth >= 820;

  double x(double value) => value * scale;

  double y(double value) => value * scale;

  double s(double value) => value * scale;

  double f(double value, {double? min}) {
    final scaled = value * scale;
    if (min == null) return scaled;
    return math.max(scaled, min);
  }
}
