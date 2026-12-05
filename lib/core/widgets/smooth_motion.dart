import 'package:flutter/material.dart';

/// Apple/iOS-style fluid deceleration curve for non-template UI transitions.
const kFluidCurve = Cubic(0.16, 1.0, 0.3, 1.0);

/// Subtle tactile press wrapper with springy release and 60fps transform-only motion.
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.972,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap != null ? (_) => _setPressed(true) : null,
      onTapUp: widget.onTap != null ? (_) => _setPressed(false) : null,
      onTapCancel: widget.onTap != null ? () => _setPressed(false) : null,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: Duration(milliseconds: _pressed ? 90 : 240),
        curve: _pressed ? Curves.easeOut : kFluidCurve,
        child: widget.child,
      ),
    );
  }
}

/// Smooth dual-state reveal that smoothly morphs height, opacity, and subtle
/// vertical drift using [kFluidCurve].
class SmoothExpandSwitcher extends StatelessWidget {
  const SmoothExpandSwitcher({
    super.key,
    required this.expanded,
    required this.collapsedChild,
    required this.expandedChild,
    this.duration = const Duration(milliseconds: 340),
  });

  final bool expanded;
  final Widget collapsedChild;
  final Widget expandedChild;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return AnimatedCrossFade(
      duration: duration,
      reverseDuration: const Duration(milliseconds: 260),
      firstCurve: const Interval(0.0, 0.75, curve: Curves.easeOut),
      secondCurve: const Interval(0.15, 1.0, curve: kFluidCurve),
      sizeCurve: kFluidCurve,
      alignment: Alignment.topCenter,
      crossFadeState:
          expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      firstChild: collapsedChild,
      secondChild: expandedChild,
    );
  }
}
