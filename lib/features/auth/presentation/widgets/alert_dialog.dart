import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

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
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (_, _, _) =>
        PinkAlertDialog(message: message, buttonText: buttonText),
    transitionBuilder: (context, animation, _, child) {
      final scale = Tween<double>(begin: 0.92, end: 1).animate(
        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
      );
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: ScaleTransition(scale: scale, child: child),
      );
    },
  );
}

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
    return Material(
      type: MaterialType.transparency,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 7,
            sigmaY: 7,
            tileMode: TileMode.mirror,
          ),
          child: ColoredBox(
            color: isDark ? const Color(0x44000000) : const Color(0x22FFFFFF),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).maybePop(),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: GestureDetector(
                    onTap: () {},
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: isDark
                                ? _pink.withValues(alpha: 0.75)
                                : const Color(0xFFF3B9D3),
                            width: 1.5,
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: isDark
                                ? const [Color(0xFF371727), Color(0xFF25121B)]
                                : const [Color(0xFFFCE3EF), Color(0xFFF7CEE2)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _pink.withValues(alpha: 0.28),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _pink.withValues(alpha: 0.14),
                                border: Border.all(
                                  color: _pink,
                                  width: 2.5,
                                ),
                              ),
                              child: const Icon(
                                Icons.info_outline_rounded,
                                color: _pink,
                                size: 40,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              message,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Bebas Neue Cyrillic',
                                fontSize: 21,
                                height: 1.15,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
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
                                    fontSize: 16,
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
      ),
    );
  }
}
