import 'package:flutter/material.dart';

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  final double height;
  final double fontSize;
  final bool softMuted;

  const AppButton({
    super.key,
    required this.text,
    required this.onTap,
    this.height = 76,
    this.fontSize = 26,
    this.softMuted = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = softMuted
        ? (isDark ? const Color(0xFF371727) : const Color(0xFFF7D6E3))
        : Theme.of(context).colorScheme.primary;
    final fgColor = softMuted
        ? const Color(0xFFDC3978)
        : Theme.of(context).colorScheme.onPrimary;

    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(50),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(50),
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Center(
              child: Text(
                text,
                style: TextStyle(
                  fontFamily: 'Russo One',
                  fontSize: fontSize,
                  color: fgColor,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
