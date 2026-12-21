import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_motion.dart';
import 'package:walk_city/core/theme/app_visuals.dart';

/// Экран загрузки / перехода к партнёрскому маршруту ЕВРАЗ.
class EvrazSplashOverlay extends StatefulWidget {
  const EvrazSplashOverlay({
    super.key,
    required this.isMapReady,
    required this.onSwitchToMap,
    required this.onFinished,
  });

  final ValueListenable<bool> isMapReady;
  final VoidCallback onSwitchToMap;
  final VoidCallback onFinished;

  @override
  State<EvrazSplashOverlay> createState() => _EvrazSplashOverlayState();
}

class _EvrazSplashOverlayState extends State<EvrazSplashOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _spinController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  late final AnimationController _fadeController = AnimationController(
    vsync: this,
    duration: AppMotion.overlayIn,
    reverseDuration: AppMotion.overlayOut,
  );

  Timer? _switchTimer;
  Timer? _finishTimer;
  bool _switched = false;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _fadeController.forward();
    _switchTimer = Timer(const Duration(milliseconds: 420), () {
      if (!mounted || _switched) return;
      _switched = true;
      widget.onSwitchToMap();
    });
    _finishTimer = Timer(const Duration(milliseconds: 1650), _closeIfReady);
    widget.isMapReady.addListener(_closeIfReady);
  }

  void _closeIfReady() {
    if (!mounted || _closing) return;
    if ((_finishTimer?.isActive ?? false)) return;
    _closing = true;
    _fadeController.reverse().whenComplete(() {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    widget.isMapReady.removeListener(_closeIfReady);
    _switchTimer?.cancel();
    _finishTimer?.cancel();
    _spinController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive(context);
    final isDark = AppVisuals.of(context).dark;
    final bg = isDark ? const Color(0xFF1F1A20) : Colors.white;
    final isLandscape = r.screenWidth > r.screenHeight;

    return Positioned.fill(
      child: FadeTransition(
        opacity: CurvedAnimation(
          parent: _fadeController,
          curve: AppMotion.enter,
          reverseCurve: AppMotion.exit,
        ),
        child: Material(
          color: bg,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                left: -r.x(169),
                top: r.y(246),
                width: r.x(338),
                height: r.y(725),
                child: IgnorePointer(
                  child: Image.asset(
                    AppAssets.evrazSplashSplatPink,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              Positioned(
                left: r.screenWidth - r.x(155),
                top: r.y(246),
                width: r.x(329),
                height: r.y(769),
                child: IgnorePointer(
                  child: Image.asset(
                    AppAssets.evrazSplashSplatOrange,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              if (isLandscape)
                Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: r.x(24),
                      vertical: 16,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                isDark
                                    ? AppAssets.evrazSplashLogoDark
                                    : AppAssets.evrazSplashLogoLight,
                                height: r.screenHeight * 0.28,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: 42,
                                height: 42,
                                child: AnimatedBuilder(
                                  animation: _spinController,
                                  builder: (context, _) => CustomPaint(
                                    painter: _EvrazLoaderPainter(
                                      progress: _spinController.value,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: Image.asset(
                            AppAssets.evrazCatPhoenixHug,
                            height: r.screenHeight * 0.82,
                            fit: BoxFit.contain,
                            cacheWidth: 960,
                            gaplessPlayback: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                Positioned(
                  left: r.x(20),
                  right: r.x(20),
                  top: r.y(81),
                  height: r.y(138),
                  child: Image.asset(
                    isDark
                        ? AppAssets.evrazSplashLogoDark
                        : AppAssets.evrazSplashLogoLight,
                    fit: BoxFit.contain,
                  ),
                ),
                Positioned(
                  left: -r.x(38),
                  right: -r.x(37),
                  top: r.y(239),
                  height: r.y(471),
                  child: Image.asset(
                    AppAssets.evrazCatPhoenixHug,
                    fit: BoxFit.contain,
                    cacheWidth: 960,
                    gaplessPlayback: true,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: r.y(760),
                  child: Center(
                    child: SizedBox(
                      width: r.s(43),
                      height: r.s(43),
                      child: AnimatedBuilder(
                        animation: _spinController,
                        builder: (context, _) => CustomPaint(
                          painter: _EvrazLoaderPainter(
                            progress: _spinController.value,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EvrazLoaderPainter extends CustomPainter {
  const _EvrazLoaderPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - 7) / 2;
    final start = progress * math.pi * 2 - math.pi / 2;
    const sweep = math.pi * 1.35;

    final track = Paint()
      ..color = AppVisuals.accent.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7.0;
    canvas.drawCircle(center, radius, track);

    final arc = Paint()
      ..color = AppVisuals.accent
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 7.0;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start,
      sweep,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_EvrazLoaderPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
