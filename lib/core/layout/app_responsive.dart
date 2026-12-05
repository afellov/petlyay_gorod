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
    final widthScale = size.width / designWidth;
    final heightScale = size.height / designHeight;
    final scale = math.min(widthScale, heightScale).clamp(0.68, 1.0);
    return AppResponsive._(
      screenWidth: size.width,
      screenHeight: size.height,
      scale: scale,
    );
  }

  double x(double value) => value * scale;

  double y(double value) => value * scale;

  double s(double value) => value * scale;

  double f(double value, {double? min}) {
    final scaled = value * scale;
    if (min == null) return scaled;
    return math.max(scaled, min);
  }
}
