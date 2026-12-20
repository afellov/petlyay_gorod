import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:walk_city/core/theme/app_motion.dart';

Future<void> showPinkAlert(
  BuildContext context, {
  required String message,
  String buttonText = 'Понятно',
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: AppMotion.dialogIn,
    pageBuilder: (_, _, _) =>
        PinkAlertDialog(message: message, buttonText: buttonText),
    transitionBuilder: (context, animation, _, child) {
      final scale = Tween<double>(begin: 0.90, end: 1.0).animate(
        CurvedAnimation(
          parent: animation,
          curve: AppMotion.enter,
          reverseCurve: AppMotion.exit,
        ),
      );
      final opacity = CurvedAnimation(
        parent: animation,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
        reverseCurve: const Interval(0.25, 1.0, curve: Curves.easeIn),
      );
      return FadeTransition(
        opacity: opacity,
        child: ScaleTransition(scale: scale, child: child),
      );
    },
  );
}

/// Модальное окно ошибки из секции «Взаимодействия» (Фигма 1050:2980 / 3043):
/// фон с размытием 12 и 20% тонированием, карточка 360x261 r=32 `#F7D6E3`/`#371727`
/// с рамкой `1px #DC3978` без тени, точечный полутон позади кружка `!`,
/// текст Bebas Neue Cyrillic 20px и кнопка «Понятно» 296x47.
class PinkAlertDialog extends StatelessWidget {
  const PinkAlertDialog({
    super.key,
    required this.message,
    this.buttonText = 'Понятно',
  });

  final String message;
  final String buttonText;

  static const Color _pink = Color(0xFFDC3978);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardFill = isDark ? const Color(0xFF371727) : const Color(0xFFF7D6E3);

    return Material(
      type: MaterialType.transparency,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 12,
            sigmaY: 12,
            tileMode: TileMode.mirror,
          ),
          child: ColoredBox(
            color: (isDark ? Colors.black : Colors.white).withValues(
              alpha: 0.20,
            ),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).maybePop(),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: GestureDetector(
                    onTap: () {},
                    child: Container(
                      width: 360,
                      constraints: const BoxConstraints(minHeight: 261),
                      padding: const EdgeInsets.fromLTRB(32, 11, 32, 24),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(color: _pink, width: 1.0),
                        color: cardFill,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 104,
                            height: 106,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Positioned.fill(
                                  child: Image.asset(
                                    'assets/images/auth/alert_halftone.png',
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, _, _) =>
                                        const SizedBox.shrink(),
                                  ),
                                ),
                                CustomPaint(
                                  size: const Size(72, 72),
                                  painter: _WarningCirclePainter(
                                    fillColor: cardFill,
                                    accentColor: _pink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            message,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Bebas Neue Cyrillic',
                              fontSize: 20,
                              height: 1.05,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          const SizedBox(height: 30),
                          SizedBox(
                            width: 296,
                            height: 47,
                            child: ElevatedButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _pink,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: const StadiumBorder(),
                              ),
                              child: Text(
                                buttonText,
                                style: const TextStyle(
                                  fontFamily: 'Russo One',
                                  fontSize: 18,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WarningCirclePainter extends CustomPainter {
  const _WarningCirclePainter({
    required this.fillColor,
    required this.accentColor,
  });

  final Color fillColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 72.0;
    final center = Offset(36 * s, 36 * s);
    final radius = 27 * s;

    canvas.drawCircle(center, radius, Paint()..color = fillColor);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0 * s,
    );

    final bangPaint = Paint()..color = accentColor;
    final bar = Path()
      ..moveTo(40 * s, 18 * s)
      ..cubicTo(
        37.1423 * s,
        27.7546 * s,
        36.2112 * s,
        33.2268 * s,
        36 * s,
        43 * s,
      )
      ..cubicTo(
        35.7359 * s,
        33.2196 * s,
        34.8008 * s,
        27.7466 * s,
        32 * s,
        18 * s,
      )
      ..cubicTo(
        35.0309 * s,
        16.7734 * s,
        36.7709 * s,
        16.7238 * s,
        40 * s,
        18 * s,
      )
      ..close();
    canvas.drawPath(bar, bangPaint);
    canvas.drawPath(
      bar,
      Paint()
        ..color = accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0 * s,
    );

    canvas.drawCircle(Offset(36 * s, 50.375 * s), 3.375 * s, bangPaint);
  }

  @override
  bool shouldRepaint(_WarningCirclePainter oldDelegate) =>
      oldDelegate.fillColor != fillColor ||
      oldDelegate.accentColor != accentColor;
}
