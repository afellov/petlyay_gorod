import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/features/onboarding/presentation/widgets/onboarding_card.dart';
import 'package:walk_city/features/onboarding/presentation/widgets/onboarding_description.dart';
import 'package:walk_city/features/onboarding/presentation/widgets/onboarding_title.dart';

class OnboardingPageSecond extends StatelessWidget {
  const OnboardingPageSecond({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final r = AppResponsive(context);

    return Stack(
      children: [
        Positioned(
          top: r.y(5),
          right: -r.x(35),
          child: SizedBox(
            height: r.y(205),
            width: r.x(231),
            child: Image.asset(
              'assets/images/onboarding/halftone_bg.png',
              fit: BoxFit.contain,
              opacity: AlwaysStoppedAnimation<double>(isDark ? 0.75 : 1.0),
              cacheWidth: 640,
              gaplessPlayback: true,
              color: isDark ? const Color(0xFFDC3978) : null,
              colorBlendMode: isDark ? BlendMode.srcIn : null,
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: r.y(55),
          child: Image.asset(
            'assets/images/onboarding/halftone_bg2.png',
            fit: BoxFit.cover,
            opacity: AlwaysStoppedAnimation<double>(isDark ? 0.90 : 0.30),
            cacheWidth: 800,
            gaplessPlayback: true,
          ),
        ),
        SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: r.x(25),
                  vertical: r.y(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OnboardingTitle(
                      mainText: "город\n",
                      pinkText: "ждёт тебя",
                      isCentered: false,
                    ),
                    SizedBox(height: r.y(12)),
                    const OnboardingDescription(
                      text: "Пройди путь и стань частью городского сообщества",
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      textAlign: TextAlign.start,
                    ),
                    SizedBox(height: r.y(30)),
                    const OnboardingCard(
                      iconPath: "assets/images/onboarding/mapPinArea.png",
                      title: "Исследуй город",
                      desc: "Открывай новые места Новокузнецка",
                    ),
                    SizedBox(height: r.y(20)),
                    const OnboardingCard(
                      iconPath: "assets/images/onboarding/notepad.png",
                      title: "Выполняй задания",
                      desc: "Решай загадки, находи подсказки и получай баллы",
                    ),
                    SizedBox(height: r.y(20)),
                    const OnboardingCard(
                      iconPath: "assets/images/onboarding/gift.png",
                      title: "Получай награды",
                      desc: "Обменивай баллы на скидки, мерч и крутые призы",
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
