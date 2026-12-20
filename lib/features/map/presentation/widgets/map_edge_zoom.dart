import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:walk_city/core/theme/app_visuals.dart';

enum EdgeZoomSide { left, right }

/// Invisible edge vertical zoom strip capturing vertical drag with zero slop
/// so the underlying map never pans during edge zoom gestures.
class HiddenSideZoomStrip extends StatefulWidget {
  const HiddenSideZoomStrip({
    super.key,
    required this.onStart,
    required this.onDelta,
    required this.onEnd,
  });

  final ValueChanged<double> onStart;
  final void Function(double dyPixels, double normalizedY) onDelta;
  final ValueChanged<double> onEnd;

  @override
  State<HiddenSideZoomStrip> createState() => _HiddenSideZoomStripState();
}

class _HiddenSideZoomStripState extends State<HiddenSideZoomStrip> {
  int? _pointerId;
  double _lastDy = 0;
  VelocityTracker? _velocityTracker;

  double _normalizedY(Offset local) {
    final h = context.size?.height ?? 1.0;
    return (local.dy / math.max(1.0, h)).clamp(0.0, 1.0);
  }

  void _onDown(PointerDownEvent event) {
    _pointerId = event.pointer;
    _lastDy = event.localPosition.dy;
    _velocityTracker = VelocityTracker.withKind(event.kind)
      ..addPosition(event.timeStamp, event.localPosition);
    widget.onStart(_normalizedY(event.localPosition));
  }

  void _onMove(PointerMoveEvent event) {
    if (event.pointer != _pointerId) return;
    final dy = event.localPosition.dy - _lastDy;
    _lastDy = event.localPosition.dy;
    _velocityTracker?.addPosition(event.timeStamp, event.localPosition);
    if (dy.abs() < 0.05) return;
    widget.onDelta(dy, _normalizedY(event.localPosition));
  }

  void _onFinish(int pointer) {
    if (pointer != _pointerId) return;
    final vy = _velocityTracker?.getVelocity().pixelsPerSecond.dy ?? 0;
    _pointerId = null;
    _velocityTracker = null;
    widget.onEnd(vy);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _onDown,
      onPointerMove: _onMove,
      onPointerUp: (e) => _onFinish(e.pointer),
      onPointerCancel: (e) => _onFinish(e.pointer),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragStart: (_) {},
        onVerticalDragUpdate: (_) {},
        onVerticalDragEnd: (_) {},
        onHorizontalDragStart: (_) {},
        child: const SizedBox.expand(),
      ),
    );
  }
}

/// Tactile notched rotary dial bars along the active screen edge during zoom.
class EdgeZoomReelBars extends StatelessWidget {
  const EdgeZoomReelBars({
    super.key,
    required this.side,
    required this.activeSideNotifier,
    required this.zoomNotifier,
    required this.pointerYNotifier,
  });

  final EdgeZoomSide side;
  final ValueNotifier<EdgeZoomSide?> activeSideNotifier;
  final ValueNotifier<double> zoomNotifier;
  final ValueNotifier<double> pointerYNotifier;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return IgnorePointer(
      child: ValueListenableBuilder<EdgeZoomSide?>(
        valueListenable: activeSideNotifier,
        builder: (context, activeSide, _) {
          final isActive = activeSide == side;
          return AnimatedOpacity(
            opacity: isActive ? 1.0 : 0.0,
            duration: Duration(milliseconds: isActive ? 90 : 220),
            curve: Curves.easeOutCubic,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _EdgeZoomReelPainter(
                  side: side,
                  dark: visuals.dark,
                  zoomNotifier: zoomNotifier,
                  pointerYNotifier: pointerYNotifier,
                ),
                child: const SizedBox.expand(),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EdgeZoomReelPainter extends CustomPainter {
  _EdgeZoomReelPainter({
    required this.side,
    required this.dark,
    required this.zoomNotifier,
    required this.pointerYNotifier,
  }) : super(repaint: Listenable.merge([zoomNotifier, pointerYNotifier]));

  final EdgeZoomSide side;
  final bool dark;
  final ValueNotifier<double> zoomNotifier;
  final ValueNotifier<double> pointerYNotifier;

  @override
  void paint(Canvas canvas, Size size) {
    const step = 6.5;
    final reelHeight = (size.height * 0.48).clamp(160.0, 260.0);
    final halfReel = reelHeight * 0.5;
    final focusY = (pointerYNotifier.value * size.height).clamp(
      halfReel + 6.0,
      math.max(halfReel + 6.0, size.height - halfReel - 6.0),
    );
    final topBound = focusY - halfReel;
    final bottomBound = focusY + halfReel;

    final scrollPx = zoomNotifier.value * 92.0;
    final phase = scrollPx % step;
    final baseIndex = (scrollPx / step).floor();
    final startIdx = ((topBound - phase) / step).floor();
    final endIdx = ((bottomBound - phase) / step).ceil();

    final baseColor = dark ? Colors.white : const Color(0xFF1D1D22);
    final isLeft = side == EdgeZoomSide.left;
    const edgePad = 7.0;

    for (var i = startIdx; i <= endIdx; i++) {
      final y = (i * step) + phase;
      if (y < topBound || y > bottomBound) continue;

      final dist = (y - focusY).abs();
      final edgeFade = (1.0 - (dist / halfReel)).clamp(0.0, 1.0);
      final envelope = Curves.easeOut.transform(edgeFade);
      if (envelope <= 0.02) continue;

      final focusWeight = (1.0 - (dist / 38.0)).clamp(0.0, 1.0);
      final notchIndex = i - baseIndex;
      final isMajor = notchIndex % 5 == 0;

      final barWidth =
          (isMajor ? 9.5 : 5.0) + focusWeight * (isMajor ? 7.5 : 5.5);
      final barHeight = isMajor ? 1.8 : 1.25;
      final alpha =
          ((isMajor ? 0.55 : 0.30) + focusWeight * 0.45) * envelope;

      final color = Color.lerp(
        baseColor,
        AppVisuals.accent,
        focusWeight * 0.9,
      )!.withValues(alpha: alpha.clamp(0.0, 1.0));

      final left = isLeft ? edgePad : size.width - edgePad - barWidth;
      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, y - barHeight * 0.5, barWidth, barHeight),
        const Radius.circular(1.5),
      );
      canvas.drawRRect(rrect, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_EdgeZoomReelPainter oldDelegate) =>
      oldDelegate.side != side || oldDelegate.dark != dark;
}
