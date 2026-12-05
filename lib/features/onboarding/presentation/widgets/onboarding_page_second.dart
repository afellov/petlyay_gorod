import 'package:flutter/material.dart';
import 'package:walk_city/features/onboarding/presentation/widgets/onboarding_card.dart';
import 'package:walk_city/features/onboarding/presentation/widgets/onboarding_description.dart';
import 'package:walk_city/features/onboarding/presentation/widgets/onboarding_title.dart';

// ? добавить еще лапки и позади карточек какую то херь

class OnboardingPageSecond extends StatelessWidget {
  const OnboardingPageSecond({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final compact = MediaQuery.sizeOf(context).height < 720;

    return Stack(
      children: [
        Positioned(
          top: 5,
          right: -35,
          child: SizedBox(
            height: 205,
            width: 231,
            child: Opacity(
              opacity: isDark ? 0.75 : 1.0,
              child: Image.asset(
                'assets/images/onboarding/halftone_bg.png',
                fit: BoxFit.contain,
                color: isDark ? const Color(0xFFDC3978) : null,
                colorBlendMode: isDark ? BlendMode.srcIn : null,
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 55,
          child: Opacity(
            opacity: isDark ? 0.90 : 0.30,
            child: Image.asset(
              'assets/images/onboarding/halftone_bg2.png',
              fit: BoxFit.cover,
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: 25,
              vertical: compact ? 14 : 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OnboardingTitle(
                  mainText: "город\n",
                  pinkText: "ждёт тебя",
                  isCentered: false,
                ),
                SizedBox(height: compact ? 8 : 12),
                OnboardingDescription(
                  text: "Пройди путь и стань частью городского сообщества",
                  fontSize: compact ? 17 : 20,
                  fontWeight: FontWeight.w500,
                  textAlign: TextAlign.start,
                ),
                SizedBox(height: compact ? 20 : 32),
                const OnboardingCard(
                  iconPath: "assets/images/onboarding/mapPinArea.png",
                  title: "Исследуй город",
                  desc: "Открывай новые места Новокузнецка",
                ),
                SizedBox(height: compact ? 14 : 22),
                const OnboardingCard(
                  iconPath: "assets/images/onboarding/notepad.png",
                  title: "Выполняй задания",
                  desc: "Решай загадки, находи подсказки и получай баллы",
                ),
                SizedBox(height: compact ? 14 : 22),
                const OnboardingCard(
                  iconPath: "assets/images/onboarding/gift.png",
                  title: "Получай награды",
                  desc: "Обменивай баллы на скидки, мерч и крутые призы",
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
