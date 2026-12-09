import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Proportional responsive helper calibrated to the 440x956 Figma frame.
/// All sizes, paddings, radii, and font sizes scale by the device-to-Figma
/// ratio with lower and upper safety bounds so compact phones stay legible
/// and large devices never bloat.
class AppResponsive {
  static const double designWidth = 440.0;
  static const double designHeight = 956.0;

  static const double minLayoutScale = 0.72;
  static const double maxLayoutScale = 1.12;
  static const double minTextScale = 0.78;
  static const double maxTextScale = 1.14;

  final double screenWidth;
  final double screenHeight;
  final double widthScale;
  final double heightScale;
  final double scale;
  final double textScale;

  AppResponsive._({
    required this.screenWidth,
    required this.screenHeight,
    required this.widthScale,
    required this.heightScale,
    required this.scale,
    required this.textScale,
  });

  factory AppResponsive(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final width = size.width;
    final height = size.height;

    final isPhoneFormFactor = width < 600;
    final wScale = isPhoneFormFactor
        ? (width / designWidth).clamp(minLayoutScale, maxLayoutScale)
        : 1.0;
    final hScale = isPhoneFormFactor
        ? (height / designHeight).clamp(minLayoutScale, maxLayoutScale)
        : (height < 640 ? 0.85 : 1.0);
    final rawUniform = isPhoneFormFactor
        ? math.min(width / designWidth, height / designHeight)
        : (height < 640 ? 0.85 : 1.0);
    final uniformScale = isPhoneFormFactor
        ? rawUniform.clamp(minLayoutScale, maxLayoutScale)
        : rawUniform;
    final fontScale = isPhoneFormFactor
        ? rawUniform.clamp(minTextScale, maxTextScale)
        : rawUniform;

    return AppResponsive._(
      screenWidth: width,
      screenHeight: height,
      widthScale: wScale,
      heightScale: hScale,
      scale: uniformScale,
      textScale: fontScale,
    );
  }

  bool get isTablet => screenWidth >= 600;

  bool get isWide => screenWidth >= 820;

  double _clamp(double value, double? min, double? max) {
    var result = value;
    if (min != null) result = math.max(result, min);
    if (max != null) result = math.min(result, max);
    return result;
  }

  double x(double value, {double? min, double? max}) =>
      _clamp(value * widthScale, min, max);

  double y(double value, {double? min, double? max}) =>
      _clamp(value * scale, min, max);

  double s(double value, {double? min, double? max}) =>
      _clamp(value * scale, min, max);

  double f(double value, {double? min, double? max}) =>
      _clamp(value * textScale, min, max);
}
