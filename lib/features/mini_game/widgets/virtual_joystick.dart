import 'package:flutter/material.dart';

/// Minimal dark-glass analog joystick matching the WalkCity design language.
class VirtualJoystick extends StatefulWidget {
  const VirtualJoystick({
    super.key,
    required this.onChanged,
    this.size = 96,
  });

  final ValueChanged<double> onChanged;
  final double size;

  @override
  State<VirtualJoystick> createState() => _VirtualJoystickState();
}

class _VirtualJoystickState extends State<VirtualJoystick> {
  Offset _knob = Offset.zero;
  bool _active = false;

  void _update(Offset local) {
    final radius = widget.size * 0.5;
    final maxTravel = radius * 0.52;
    final delta = local - Offset(radius, radius);
    final dist = delta.distance;
    final clamped = dist > maxTravel ? delta * (maxTravel / dist) : delta;
    setState(() {
      _knob = clamped;
      _active = true;
    });
    widget.onChanged((clamped.dx / maxTravel).clamp(-1.0, 1.0));
  }

  void _reset() {
    setState(() {
      _knob = Offset.zero;
      _active = false;
    });
    widget.onChanged(0.0);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final knobSize = s * 0.44;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (d) => _update(d.localPosition),
      onPanUpdate: (d) => _update(d.localPosition),
      onPanEnd: (_) => _reset(),
      onPanCancel: _reset,
      child: Container(
        width: s,
        height: s,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xCC18121D),
          border: Border.all(
            color: _active ? const Color(0xFFDC3978) : const Color(0x2EFFFFFF),
            width: 1.5,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 8,
              child: Icon(
                Icons.chevron_left_rounded,
                size: 16,
                color: _knob.dx < -6 ? const Color(0xFFDC3978) : Colors.white24,
              ),
            ),
            Positioned(
              right: 8,
              child: Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: _knob.dx > 6 ? const Color(0xFFDC3978) : Colors.white24,
              ),
            ),
            AnimatedContainer(
              duration: _active ? Duration.zero : const Duration(milliseconds: 140),
              curve: Curves.easeOutCubic,
              transform: Matrix4.translationValues(_knob.dx, _knob.dy, 0),
              width: knobSize,
              height: knobSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _active ? const Color(0xFFDC3978) : const Color(0xFF2B2230),
                border: Border.all(
                  color: _active ? const Color(0xFFFF88B7) : Colors.white24,
                  width: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
