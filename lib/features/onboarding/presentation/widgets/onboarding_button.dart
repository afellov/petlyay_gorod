import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';

class OnboardingButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const OnboardingButton({super.key, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: r.x(37)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Material(
            type: MaterialType.transparency,
            child: Ink(
              decoration: BoxDecoration(
                color: const Color(0xFFDC3978),
                borderRadius: BorderRadius.circular(r.s(50)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 4,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(r.s(50)),
                child: SizedBox(
                  height: r.y(74),
                  width: double.infinity,
                  child: Center(
                    child: Text(
                      text,
                      style: TextStyle(
                        fontFamily: 'Russo One',
                        fontSize: r.f(26, min: 18),
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
