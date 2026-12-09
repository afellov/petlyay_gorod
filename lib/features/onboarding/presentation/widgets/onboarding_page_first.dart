import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/features/onboarding/presentation/widgets/onboarding_description.dart';
import 'package:walk_city/features/onboarding/presentation/widgets/onboarding_title.dart';

class OnboardingPageFirst extends StatelessWidget {
  const OnboardingPageFirst({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? Colors.black : Colors.white;
    final r = AppResponsive(context);

    return Column(
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                isDark
                    ? 'assets/images/onboarding/cat_hi_dark.png'
                    : 'assets/images/onboarding/cat_hi.png',
                fit: r.screenWidth > 520 ? BoxFit.contain : BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: r.y(70),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [bgColor.withValues(alpha: 0), bgColor],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: r.x(28)),
              child: Column(
                children: [
                  OnboardingTitle(
                    mainText: "Исследуй\n",
                    pinkText: "новокузнецк",
                    isCentered: true,
                  ),
                  SizedBox(height: r.y(16)),
                  const OnboardingDescription(
                    text:
                        "Проходи задания, открывай новые места и получай реальные призы",
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
