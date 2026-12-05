import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:walk_city/core/theme/app_assets.dart';

class AppVisuals {
  const AppVisuals._(this.dark);
  final bool dark;

  static AppVisuals of(BuildContext context) =>
      AppVisuals._(Theme.of(context).brightness == Brightness.dark);

  static const accent = Color(0xFFDC3978);
  static const darkBase = Color(0xFF1F1A20);
  static const darkPage = Color(0xFF363039);
  static const backgroundOpacity = .75;

  Color get accentText => dark ? const Color(0xFFFF8DB9) : accent;
  Color get page => dark ? darkPage : Colors.white;
  Color get card => dark ? darkBase : Colors.white;
  Color get heading => dark ? const Color(0xFFE8E3E6) : Colors.black;
  Color get body => dark ? const Color(0xFFE8E3E6) : const Color(0xFF525252);
  Color get muted => dark ? const Color(0xFFDBD6D9) : const Color(0xFF525252);
  Color get pill => dark ? const Color(0xFF4D2639) : const Color(0xFFF7D6E3);
  Color get reward => dark ? const Color(0xFF462134) : const Color(0xFFF7D6E3);
  Color get shadow => Colors.black.withValues(alpha: dark ? .32 : .25);
  String get background =>
      dark ? AppAssets.backgroundDark : AppAssets.backgroundLight;
}

class AppPageBackground extends StatelessWidget {
  const AppPageBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);

    return Positioned.fill(
      child: IgnorePointer(
        child: ColoredBox(
          color: visuals.page,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;
              final elementScale = math
                  .min(width / 440.0, height / 956.0)
                  .clamp(0.68, 1.05);
              final heightRatio = (height / 956.0).clamp(0.60, 1.25);

              return Opacity(
                opacity: visuals.dark ? 0.65 : AppVisuals.backgroundOpacity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      height: height * 0.615,
                      child: Opacity(
                        opacity: visuals.dark ? 0.60 : 0.72,
                        child: Image.asset(
                          AppAssets.bgGrungeTop,
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: height * 0.50,
                      child: Opacity(
                        opacity: visuals.dark ? 0.60 : 0.72,
                        child: Image.asset(
                          AppAssets.bgGrungeBottom,
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      top: 132 * heightRatio,
                      width: 98 * elementScale,
                      height: 486 * elementScale,
                      child: Image.asset(
                        AppAssets.bgSplatterLeft,
                        fit: BoxFit.fill,
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 363 * heightRatio,
                      width: 99 * elementScale,
                      height: 486 * elementScale,
                      child: Image.asset(
                        AppAssets.bgSplatterRight,
                        fit: BoxFit.fill,
                      ),
                    ),
                    Positioned(
                      left: 0,
                      top: 0,
                      width: 267 * elementScale,
                      height: 164 * elementScale,
                      child: Image.asset(
                        AppAssets.bgGridTopLeft,
                        fit: BoxFit.contain,
                        alignment: Alignment.topLeft,
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      width: 192 * elementScale,
                      height: 344 * elementScale,
                      child: Image.asset(
                        AppAssets.bgHalftoneTopRight,
                        fit: BoxFit.contain,
                        alignment: Alignment.topRight,
                      ),
                    ),
                    Positioned(
                      left: 0,
                      bottom: 0,
                      width: 203 * elementScale,
                      height: 329 * elementScale,
                      child: Image.asset(
                        AppAssets.bgHalftoneBottomLeft,
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomLeft,
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      width: 258 * elementScale,
                      height: 189 * elementScale,
                      child: Image.asset(
                        AppAssets.bgGridBottomRight,
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomRight,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
