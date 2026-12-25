import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Shared interactive snow state:
/// - Emits a lightweight burst of falling snowflakes on tap via [shake].
/// - Gradually accumulates back to 1.0 when idle, then stops its [Ticker].
class WinterSnowController extends ChangeNotifier {
  WinterSnowController({this.initialLevel = 0.85}) : _snowLevel = initialLevel;

  final double initialLevel;
  double _snowLevel;
  double get snowLevel => _snowLevel;

  final List<SpillParticle> _particles = [];
  List<SpillParticle> get particles => _particles;

  final math.Random _rng = math.Random();
  Ticker? _ticker;
  TickerProvider? _vsync;
  Duration _lastElapsed = Duration.zero;
  double _notifyAccum = 0.0;

  static const double kAccumulateSeconds = 14.0;
  static const int _maxParticles = 20;

  void attachTicker(TickerProvider vsync) {
    _vsync = vsync;
    _ensureTickerRunning();
  }

  void _ensureTickerRunning() {
    final vsync = _vsync;
    if (vsync == null) return;
    _ticker ??= vsync.createTicker(_onTick);
    if (!_ticker!.isActive) {
      _lastElapsed = Duration.zero;
      _ticker!.start();
    }
  }

  void _onTick(Duration elapsed) {
    final rawDt = _lastElapsed == Duration.zero
        ? 0.008
        : (elapsed - _lastElapsed).inMicroseconds / 1e6;
    _lastElapsed = elapsed;
    final dt = rawDt.clamp(0.0, 0.04);

    if (_snowLevel < 1.0) {
      _snowLevel = math.min(1.0, _snowLevel + dt / kAccumulateSeconds);
    }

    if (_particles.isNotEmpty) {
      final drag = (1.0 - dt * 1.4).clamp(0.86, 1.0);
      for (int i = _particles.length - 1; i >= 0; i--) {
        final p = _particles[i];
        p.age += dt;
        if (p.age >= p.maxLife) {
          _particles.removeAt(i);
          continue;
        }
        p.vy += 125.0 * dt;
        p.vx *= drag;
        p.x += p.vx * dt;
        p.y += p.vy * dt;
      }
      _notifyAccum = 0.0;
      notifyListeners();
      return;
    }

    if (_snowLevel < 1.0) {
      _notifyAccum += dt;
      if (_notifyAccum >= 0.12 || _snowLevel >= 1.0) {
        _notifyAccum = 0.0;
        notifyListeners();
      }
    } else if (_ticker?.isActive ?? false) {
      _ticker!.stop();
    }
  }

  /// Lowers the snow drift and releases a light cascade of falling snowflakes.
  void shake({double tapXFraction = 0.5, required double barWidth}) {
    final shedAmount = math.max(0.18, _snowLevel * 0.42);
    final count = (6 + (shedAmount * 10)).round().clamp(6, 12);
    final usableW = math.max(40.0, barWidth - 36.0);
    final tapX = 18.0 + tapXFraction.clamp(0.0, 1.0) * usableW;

    if (_particles.length + count > _maxParticles) {
      final drop = (_particles.length + count) - _maxParticles;
      _particles.removeRange(0, math.min(drop, _particles.length));
    }

    for (int i = 0; i < count; i++) {
      final px = (tapX + (_rng.nextDouble() - 0.5) * usableW * 0.7)
          .clamp(12.0, math.max(14.0, barWidth - 12.0))
          .toDouble();
      _particles.add(
        SpillParticle(
          x: px,
          y: -2.0 - _rng.nextDouble() * 4.0,
          vx: (_rng.nextDouble() - 0.5) * 40.0,
          vy: 16.0 + _rng.nextDouble() * 28.0,
          radius: 1.5 + _rng.nextDouble() * 1.8,
          maxLife: 0.65 + _rng.nextDouble() * 0.40,
        ),
      );
    }

    _snowLevel = (_snowLevel - shedAmount).clamp(0.10, 1.0);
    _ensureTickerRunning();
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }
}

class SpillParticle {
  SpillParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.radius,
    required this.maxLife,
  });

  double x;
  double y;
  double vx;
  double vy;
  final double radius;
  final double maxLife;
  double age = 0.0;

  double get opacity => (1.0 - (age / maxLife)).clamp(0.0, 1.0);
}

/// Wavy snow drift resting along the top edge of the rounded glass nav bar.
/// Repaints directly via [CustomPainter.repaint] inside an isolated [RepaintBoundary].
class SnowCapWidget extends StatelessWidget {
  const SnowCapWidget({
    super.key,
    required this.borderRadius,
    required this.controller,
    this.capHeight = 14.0,
    this.horizontalInset = 30.0,
  });

  final double borderRadius;
  final WinterSnowController controller;
  final double capHeight;
  final double horizontalInset;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          willChange: true,
          painter: _SnowCapPainter(
            controller: controller,
            isDark: isDark,
            horizontalInset: horizontalInset,
          ),
          child: SizedBox(height: capHeight, width: double.infinity),
        ),
      ),
    );
  }
}

class _SnowCapPainter extends CustomPainter {
  _SnowCapPainter({
    required this.controller,
    required this.isDark,
    required this.horizontalInset,
  }) : super(repaint: controller);

  final WinterSnowController controller;
  final bool isDark;
  final double horizontalInset;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= horizontalInset * 2 || h <= 0) return;

    final level = controller.snowLevel;
    if (level > 0.01) {
      final eased = Curves.easeOutCubic.transform(level.clamp(0.0, 1.0));
      final driftH = h * (0.16 + 0.84 * eased);
      final topY = h - driftH;
      final startX = horizontalInset;
      final endX = w - horizontalInset;
      final span = endX - startX;

      final path = Path()
        ..moveTo(startX, h)
        ..cubicTo(
          startX + span * 0.05,
          topY + driftH * 0.28,
          startX + span * 0.12,
          topY + driftH * 0.18,
          startX + span * 0.20,
          topY + driftH * 0.42,
        )
        ..cubicTo(
          startX + span * 0.28,
          topY + driftH * 0.62,
          startX + span * 0.34,
          topY + driftH * 0.08,
          startX + span * 0.44,
          topY + driftH * 0.14,
        )
        ..cubicTo(
          startX + span * 0.53,
          topY + driftH * 0.20,
          startX + span * 0.58,
          topY + driftH * 0.50,
          startX + span * 0.67,
          topY + driftH * 0.32,
        )
        ..cubicTo(
          startX + span * 0.76,
          topY + driftH * 0.14,
          startX + span * 0.83,
          topY + driftH * 0.08,
          startX + span * 0.90,
          topY + driftH * 0.30,
        )
        ..cubicTo(
          startX + span * 0.95,
          topY + driftH * 0.46,
          startX + span * 0.98,
          topY + driftH * 0.54,
          endX,
          h,
        )
        ..close();

      final snowPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? const [
                  Color(0xFFF6FBFF),
                  Color(0xFFD8ECFF),
                  Color(0xFFA9D0F5),
                ]
              : const [
                  Color(0xFFFFFFFF),
                  Color(0xFFEAF4FF),
                  Color(0xFFC8E3FA),
                ],
          stops: const [0.0, 0.56, 1.0],
        ).createShader(Rect.fromLTWH(0, topY, w, driftH));
      canvas.drawPath(path, snowPaint);

      if (!isDark) {
        final softEdge = Paint()
          ..color = const Color(0xFF9AC5EB).withValues(alpha: 0.42)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7
          ..strokeJoin = StrokeJoin.round;
        canvas.drawPath(path, softEdge);
      }
    }

    // Lightweight cascading snowflakes released on tab switch.
    final particles = controller.particles;
    if (particles.isNotEmpty) {
      final baseColor = isDark
          ? const Color(0xFFF2F9FF)
          : const Color(0xFF9AC5EB);
      final pPaint = Paint()..style = PaintingStyle.fill;
      for (final p in particles) {
        final a = p.opacity * (isDark ? 0.92 : 0.78);
        if (a <= 0.02) continue;
        pPaint.color = baseColor.withValues(alpha: a);
        canvas.drawCircle(Offset(p.x, h + p.y), p.radius, pPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_SnowCapPainter oldDelegate) =>
      oldDelegate.isDark != isDark ||
      oldDelegate.horizontalInset != horizontalInset ||
      oldDelegate.controller != controller;
}

/// Crisp lacy hoarfrost tucked into the outer corners of the glass pill.
///
/// Gradually freezes inward from the outer edges when mounted or when the theme
/// changes, using lightweight [FadeTransition] + [ClipRect] (NO heavy `ShaderMask`
/// or `saveLayer` overhead).
class FrostEdgeOverlay extends StatefulWidget {
  const FrostEdgeOverlay({
    super.key,
    this.vertical = false,
    this.opacity,
    this.freezeDuration = const Duration(milliseconds: 2200),
  });

  final bool vertical;
  final double? opacity;
  final Duration freezeDuration;

  @override
  State<FrostEdgeOverlay> createState() => _FrostEdgeOverlayState();
}

class _FrostEdgeOverlayState extends State<FrostEdgeOverlay>
    with SingleTickerProviderStateMixin {
  static bool _playedHorizontal = false;
  static bool _playedVertical = false;

  AnimationController? _freezeCtrl;
  Animation<double>? _eased;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    final alreadyPlayed = widget.vertical ? _playedVertical : _playedHorizontal;
    if (alreadyPlayed) {
      _done = true;
      return;
    }
    final ctrl = AnimationController(
      vsync: this,
      duration: widget.freezeDuration,
    );
    _freezeCtrl = ctrl;
    _eased = CurvedAnimation(parent: ctrl, curve: Curves.easeOutCubic);
    ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        if (widget.vertical) {
          _playedVertical = true;
        } else {
          _playedHorizontal = true;
        }
        setState(() => _done = true);
      }
    });
    ctrl.forward();
  }

  @override
  void dispose() {
    _freezeCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final targetOpacity = (widget.opacity ?? (isDark ? 0.88 : 1.0)).clamp(
      0.0,
      1.0,
    );
    final assetPath = widget.vertical
        ? (isDark
              ? 'assets/images/navigation/frost_overlay_vertical.png'
              : 'assets/images/navigation/frost_overlay_vertical_light.png')
        : (isDark
              ? 'assets/images/navigation/frost_overlay.png'
              : 'assets/images/navigation/frost_overlay_light.png');

    final image = Image.asset(
      assetPath,
      fit: BoxFit.fill,
      gaplessPlayback: true,
      opacity: AlwaysStoppedAnimation<double>(targetOpacity),
      errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
    );

    // Once the one-shot freeze-in completes, render the static image directly
    // with NO FadeTransition layer above BackdropFilter (eliminates CanvasKit flicker).
    if (_done || _eased == null) {
      return IgnorePointer(child: image);
    }

    return IgnorePointer(
      child: FadeTransition(
        opacity: _eased!,
        child: image,
      ),
    );
  }
}

/// Lightweight falling snow dots floating smoothly around the bottom nav area.
/// Uses a single batched [Canvas.drawPoints] call for minimal GPU overhead.
class BottomSnowfall extends StatefulWidget {
  const BottomSnowfall({
    super.key,
    this.flakeCount = 18,
  });

  final int flakeCount;

  @override
  State<BottomSnowfall> createState() => _BottomSnowfallState();
}

class _BottomSnowfallState extends State<BottomSnowfall>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_SnowFlake> _flakes;

  @override
  void initState() {
    super.initState();
    final rng = math.Random(42);
    _flakes = List<_SnowFlake>.generate(widget.flakeCount, (_) {
      return _SnowFlake(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        speed: 0.14 + rng.nextDouble() * 0.24,
        drift: 0.014 + rng.nextDouble() * 0.022,
        phase: rng.nextDouble() * math.pi * 2.0,
      );
    });
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          willChange: true,
          painter: _SnowfallPainter(
            animation: _controller,
            flakes: _flakes,
            isDark: isDark,
          ),
        ),
      ),
    );
  }
}

class _SnowFlake {
  const _SnowFlake({
    required this.x,
    required this.y,
    required this.speed,
    required this.drift,
    required this.phase,
  });

  final double x;
  final double y;
  final double speed;
  final double drift;
  final double phase;
}

class _SnowfallPainter extends CustomPainter {
  _SnowfallPainter({
    required this.animation,
    required this.flakes,
    required this.isDark,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final List<_SnowFlake> flakes;
  final bool isDark;
  final List<Offset> _points = [];

  @override
  void paint(Canvas canvas, Size size) {
    final progress = animation.value;
    _points.clear();
    final w = size.width;
    final h = size.height;

    for (final f in flakes) {
      final yNorm = (f.y + progress * f.speed * 3.0) % 1.0;
      if (yNorm < 0.08) continue;
      final sway = math.sin(progress * math.pi * 2.0 + f.phase) * f.drift;
      final xNorm = (f.x + sway) % 1.0;
      _points.add(Offset(xNorm * w, yNorm * h));
    }

    if (_points.isEmpty) return;
    final paint = Paint()
      ..color = isDark
          ? const Color(0x99EAF5FF)
          : const Color(0x709AC7F0)
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    canvas.drawPoints(PointMode.points, _points, paint);
  }

  @override
  bool shouldRepaint(_SnowfallPainter oldDelegate) =>
      oldDelegate.isDark != isDark || oldDelegate.animation != animation;
}
