import 'package:flutter/material.dart';

class OnboardingTitle extends StatelessWidget {
  final String mainText;
  final String pinkText;
  final bool isCentered;

  OnboardingTitle({
    super.key,
    required String mainText,
    required String pinkText,
    this.isCentered = false,
  }) : mainText = mainText.toUpperCase(),
       pinkText = pinkText.toUpperCase();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final fontSize = screenWidth < 360 ? 34.0 : (screenWidth < 400 ? 42.0 : 48.0);

    return Text.rich(
      TextSpan(
        style: TextStyle(
          fontFamily: 'UNCAGE',
          fontSize: fontSize,
          height: 0.92,
          fontWeight: FontWeight.w700,
        ),
        children: [
          TextSpan(
            text: mainText,
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black,
              letterSpacing: 0.48,
            ),
          ),
          TextSpan(
            text: pinkText,
            style: const TextStyle(
              color: Color(0xFFDC3978),
              letterSpacing: 0.48,
            ),
          ),
        ],
      ),
      textAlign: isCentered ? TextAlign.center : TextAlign.start,
    );
  }
}
