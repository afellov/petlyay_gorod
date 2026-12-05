import 'package:flutter/material.dart';

class AuthTitle extends StatelessWidget {
  final String pinkText;
  final String blackText;
  final double fontSize;
  final bool isAllBlack; // Новый параметр

  const AuthTitle({
    super.key,
    required this.pinkText,
    required this.blackText,
    this.fontSize = 40, // По умолчанию false (как было раньше)
    this.isAllBlack = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? Colors.white : Colors.black;
    final pinkColor = isAllBlack ? baseColor : const Color(0xFFDC3978);
    final trimmedPink = pinkText.trim();

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text.rich(
        textAlign: TextAlign.center,
        TextSpan(
          style: TextStyle(
            fontFamily: 'UNCAGE',
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
          ),
          children: [
            if (trimmedPink.isNotEmpty)
              TextSpan(
                text: "${trimmedPink.toUpperCase()} ",
                style: TextStyle(color: pinkColor),
              ),
            TextSpan(
              text: blackText.toUpperCase(),
              style: TextStyle(color: baseColor),
            ),
          ],
        ),
      ),
    );
  }
}
