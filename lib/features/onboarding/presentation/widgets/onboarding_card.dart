import 'package:flutter/material.dart';

class OnboardingCard extends StatelessWidget {
  final String iconPath;
  final String title;
  final String desc;

  const OnboardingCard({
    super.key,
    required this.iconPath,
    required this.title,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final compact = MediaQuery.sizeOf(context).width < 360;
    final bgColor = isDark ? Colors.black : Colors.white;
    final borderColor = isDark ? Colors.white : Colors.black;
    final titleColor = isDark ? Colors.white : Colors.black;
    final descColor = isDark
        ? Colors.white.withValues(alpha: 0.90)
        : Colors.black.withValues(alpha: 0.80);

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(color: borderColor, width: 1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: compact ? 14 : 18,
          horizontal: compact ? 12 : 16,
        ),
        child: Row(
          children: [
            Image.asset(
              iconPath,
              width: compact ? 52 : 64,
              height: compact ? 52 : 64,
              fit: BoxFit.contain,
            ),
            SizedBox(width: compact ? 14 : 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Bebas Neue Cyrillic',
                      color: titleColor,
                      fontSize: compact ? 22 : 26,
                      fontWeight: FontWeight.w400,
                      height: 1.02,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    desc,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      color: descColor,
                      fontSize: compact ? 14 : 16,
                      fontWeight: FontWeight.w700,
                      height: 1.18,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
