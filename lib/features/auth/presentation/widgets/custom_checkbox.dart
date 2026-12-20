import 'package:flutter/material.dart';

/// Чекбокс согласия из Фигмы (`1050:2970` / `1050:2975`):
/// 24x24, r=10, заливка `#F7D6E3` / `#371727`, обводка `#DC3978`, жирная галочка `#505050` / `#FFFFFF`.
class CustomCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const CustomCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const pink = Color(0xFFDC3978);

    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: value
              ? (isDark ? const Color(0xFF371727) : const Color(0xFFF7D6E3))
              : (isDark ? Colors.black : Colors.white),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: value ? pink : const Color(0xFF808080),
            width: 1.0,
          ),
        ),
        child: value
            ? CustomPaint(
                painter: _FigmaCheckPainter(
                  color: isDark ? Colors.white : const Color(0xFF505050),
                ),
              )
            : null,
      ),
    );
  }
}

class _FigmaCheckPainter extends CustomPainter {
  const _FigmaCheckPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(size.width * 0.22, size.height * 0.54)
      ..lineTo(size.width * 0.44, size.height * 0.74)
      ..lineTo(size.width * 0.78, size.height * 0.26);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_FigmaCheckPainter oldDelegate) =>
      oldDelegate.color != color;
}
