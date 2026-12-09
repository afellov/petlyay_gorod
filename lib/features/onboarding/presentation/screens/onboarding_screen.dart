import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/auth/presentation/screens/login_screen.dart';
import 'package:walk_city/features/onboarding/presentation/widgets/onboarding_button.dart';
import 'package:walk_city/features/onboarding/presentation/widgets/onboarding_page_first.dart';
import 'package:walk_city/features/onboarding/presentation/widgets/onboarding_page_second.dart';
import 'package:walk_city/features/onboarding/presentation/widgets/onboarding_page_third.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController(keepPage: false);

  final List<Widget> _pages = [
    const OnboardingPageFirst(),
    const OnboardingPageSecond(),
    const OnboardingPageThird(),
  ];

  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final r = AppResponsive(context);

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.white,
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (int index) {
                setState(() {
                  _currentPage = index;
                });
              },
              scrollDirection: Axis.horizontal,
              children: _pages,
            ),
          ),

          SizedBox(height: r.y(10)),

          SafeArea(
            top: false,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_pages.length, (index) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      curve: kFluidCurve,
                      margin: EdgeInsets.symmetric(horizontal: r.s(3)),
                      height: r.s(12),
                      width: _currentPage == index ? r.s(22) : r.s(12),
                      decoration: BoxDecoration(
                        color: _currentPage == index
                            ? const Color(0xFFDC3978)
                            : const Color(0xFFC4C4C4),
                        borderRadius: BorderRadius.circular(100),
                      ),
                    );
                  }),
                ),

                SizedBox(height: r.y(20)),

                OnboardingButton(
                  text: _currentPage == _pages.length - 1 ? "НАЧАТЬ" : "ДАЛЕЕ",
                  onTap: () async {
                    if (_currentPage < _pages.length - 1) {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 520),
                        curve: kFluidCurve,
                      );
                    } else {
                      final preferences = await SharedPreferences.getInstance();
                      await preferences.setBool('onboarding_completed', true);
                      if (!mounted) return;
                      Navigator.of(this.context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (_) => false,
                      );
                    }
                  },
                ),

                SizedBox(height: r.y(22)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose(); //удаляем контроллер который уже не используется
    super.dispose();
  }
}
