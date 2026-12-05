import 'package:flutter/material.dart';
import 'package:walk_city/features/onboarding/presentation/widgets/onboarding_description.dart';
// Проверь свои пути к импортам!
import 'package:walk_city/features/onboarding/presentation/widgets/onboarding_title.dart';

class OnboardingPageThird extends StatelessWidget {
  const OnboardingPageThird({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? Colors.black : Colors.white;
    final compact = MediaQuery.sizeOf(context).height < 680;

    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            isDark
                ? 'assets/images/onboarding/cat_final_dark.png'
                : 'assets/images/onboarding/cat_final.png',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 120,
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
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 37),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: compact ? 24 : 56),
                OnboardingTitle(mainText: "ГОТОВЫ\n", pinkText: "НАЧАТЬ?"),
                SizedBox(height: compact ? 12 : 20),
                OnboardingDescription(
                  text: "Твой путь по Новокузнецку начинается прямо сейчас",
                  fontSize: compact ? 16 : 18,
                  fontWeight: FontWeight.w500,
                  textAlign: TextAlign.start,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
