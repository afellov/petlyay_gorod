import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';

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
    final r = AppResponsive(context);
    final bgColor = isDark ? Colors.black : Colors.white;
    final borderColor = isDark ? Colors.white : Colors.black;
    final titleColor = isDark ? Colors.white : Colors.black;
    final descColor = isDark
        ? Colors.white.withValues(alpha: 0.90)
        : Colors.black.withValues(alpha: 0.80);

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: r.y(108)),
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(color: borderColor, width: 1),
          borderRadius: BorderRadius.circular(r.s(20)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: r.y(16),
            horizontal: r.x(18),
          ),
          child: Row(
            children: [
              Image.asset(
                iconPath,
                width: r.s(64),
                height: r.s(64),
                fit: BoxFit.contain,
              ),
              SizedBox(width: r.x(18)),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: 'Bebas Neue Cyrillic',
                        color: titleColor,
                        fontSize: r.f(26, min: 20),
                        fontWeight: FontWeight.w400,
                        height: 1.02,
                      ),
                    ),
                    SizedBox(height: r.y(6)),
                    Text(
                      desc,
                      style: TextStyle(
                        fontFamily: 'Arial',
                        color: descColor,
                        fontSize: r.f(16, min: 13),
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
      ),
    );
  }
}
