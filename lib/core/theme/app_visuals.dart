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
  // Composite dark screen color matching Figma dark frames (#000000 + 40% #363039).
  static const darkPage = Color(0xFF151216);
  static const backgroundOpacity = .40;

  Color get accentText => dark ? const Color(0xFFFF8DB9) : accent;
  Color get page => dark ? darkPage : Colors.white;
  Color get card => dark ? darkBase : Colors.white;
  Color get heading => dark ? const Color(0xFFE8E3E6) : Colors.black;
  Color get body => dark ? const Color(0xFFE8E3E6) : const Color(0xFF525252);
  Color get muted => dark ? const Color(0xFFDBD6D9) : const Color(0xFF525252);
  Color get pill => dark ? const Color(0xFF371727) : const Color(0xFFF7D6E3);
  Color get reward => dark ? const Color(0xFF462134) : const Color(0xFFF7D6E3);
  Color get shadow =>
      (dark ? Colors.white : Colors.black).withValues(alpha: .25);
  List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: shadow,
          offset: Offset.zero,
          blurRadius: 4,
          spreadRadius: 0,
        ),
      ];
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
        child: RepaintBoundary(
          child: ColoredBox(
            color: visuals.page,
            child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;
              final edgeScale = math
                  .min(width / 440.0, height / 956.0)
                  .clamp(0.70, 1.10);
              final grungeScale = (height * 0.58 / 588.0).clamp(0.65, 1.05);
              final topTileW = 433.0 * grungeScale;
              final topTileH = 588.0 * grungeScale;
              final topTiles = math.max(1, (width / topTileW).ceil());

              final bottomScale = (height * 0.48 / 478.0).clamp(0.65, 1.05);
              final bottomTileW = 432.0 * bottomScale;
              final bottomTileH = 478.0 * bottomScale;
              final bottomTiles = math.max(1, (width / bottomTileW).ceil());

              final baseAlpha = visuals.dark
                  ? 0.40
                  : AppVisuals.backgroundOpacity;
              final grungeAlpha = baseAlpha * (visuals.dark ? 0.55 : 0.70);
              final baseOpacity = AlwaysStoppedAnimation<double>(baseAlpha);
              final grungeOpacity = AlwaysStoppedAnimation<double>(grungeAlpha);

              // Apply opacity directly on each Image shader to avoid nested
              // Opacity saveLayer() GPU stalls during theme/tab transitions.
              return Stack(
                fit: StackFit.expand,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: topTileH,
                    child: ClipRect(
                      child: OverflowBox(
                        maxWidth: double.infinity,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < topTiles; i++)
                              Transform.flip(
                                flipX: i.isOdd,
                                child: SizedBox(
                                  width: topTileW,
                                  height: topTileH,
                                  child: Image.asset(
                                    AppAssets.bgGrungeTop,
                                    fit: BoxFit.contain,
                                    opacity: grungeOpacity,
                                    cacheWidth: 512,
                                    gaplessPlayback: true,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: bottomTileH,
                    child: ClipRect(
                      child: OverflowBox(
                        maxWidth: double.infinity,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < bottomTiles; i++)
                              Transform.flip(
                                flipX: i.isOdd,
                                child: SizedBox(
                                  width: bottomTileW,
                                  height: bottomTileH,
                                  child: Image.asset(
                                    AppAssets.bgGrungeBottom,
                                    fit: BoxFit.contain,
                                    opacity: grungeOpacity,
                                    cacheWidth: 512,
                                    gaplessPlayback: true,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: ((height - 486 * edgeScale) * 0.28).clamp(
                      0.0,
                      height,
                    ),
                    width: 98 * edgeScale,
                    height: 486 * edgeScale,
                    child: Image.asset(
                      AppAssets.bgSplatterLeft,
                      fit: BoxFit.contain,
                      alignment: Alignment.centerLeft,
                      opacity: baseOpacity,
                      cacheWidth: 256,
                      gaplessPlayback: true,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: ((height - 486 * edgeScale) * 0.72).clamp(
                      0.0,
                      height,
                    ),
                    width: 99 * edgeScale,
                    height: 486 * edgeScale,
                    child: Image.asset(
                      AppAssets.bgSplatterRight,
                      fit: BoxFit.contain,
                      alignment: Alignment.centerRight,
                      opacity: baseOpacity,
                      cacheWidth: 256,
                      gaplessPlayback: true,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    width: 267 * edgeScale,
                    height: 164 * edgeScale,
                    child: Image.asset(
                      AppAssets.bgGridTopLeft,
                      fit: BoxFit.contain,
                      alignment: Alignment.topLeft,
                      opacity: baseOpacity,
                      cacheWidth: 384,
                      gaplessPlayback: true,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    width: 192 * edgeScale,
                    height: 344 * edgeScale,
                    child: Image.asset(
                      AppAssets.bgHalftoneTopRight,
                      fit: BoxFit.contain,
                      alignment: Alignment.topRight,
                      opacity: baseOpacity,
                      cacheWidth: 320,
                      gaplessPlayback: true,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    bottom: 0,
                    width: 203 * edgeScale,
                    height: 329 * edgeScale,
                    child: Image.asset(
                      AppAssets.bgHalftoneBottomLeft,
                      fit: BoxFit.contain,
                      alignment: Alignment.bottomLeft,
                      opacity: baseOpacity,
                      cacheWidth: 320,
                      gaplessPlayback: true,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    width: 258 * edgeScale,
                    height: 189 * edgeScale,
                    child: Image.asset(
                      AppAssets.bgGridBottomRight,
                      fit: BoxFit.contain,
                      alignment: Alignment.bottomRight,
                      opacity: baseOpacity,
                      cacheWidth: 384,
                      gaplessPlayback: true,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: 174 * edgeScale,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              visuals.page.withValues(alpha: 0.44),
                              visuals.page.withValues(alpha: 0.16),
                              visuals.page.withValues(alpha: 0.0),
                            ],
                            stops: const [0.0, 0.55, 1.0],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ),
    );
  }
}