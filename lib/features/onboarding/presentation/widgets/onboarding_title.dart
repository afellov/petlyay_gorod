import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';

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
    final r = AppResponsive(context);

    final baseStyle = TextStyle(
      fontFamily: 'UNCAGE',
      fontSize: r.f(44, min: 30),
      height: 0.96,
      fontWeight: FontWeight.w700,
      letterSpacing: r.f(0.44),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          isCentered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            mainText.trimRight(),
            maxLines: 1,
            style: baseStyle.copyWith(
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            pinkText.trim(),
            maxLines: 1,
            style: baseStyle.copyWith(
              color: const Color(0xFFDC3978),
            ),
          ),
        ),
      ],
    );
  }
}
