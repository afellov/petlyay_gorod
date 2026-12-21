import 'package:flutter/material.dart';

class SocialButton extends StatelessWidget {
  final String iconPath;
  final VoidCallback? onTap;
  final Color borderColor;

  const SocialButton({
    super.key,
    required this.iconPath,
    this.onTap,
    this.borderColor = Colors.grey,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      button: true,
      enabled: enabled,
      label: enabled ? 'Вход через VK' : 'Вход через VK пока недоступен',
      child: Opacity(
        opacity: enabled ? 1 : 0.38,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          child: Ink(
            height: 60,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2D2D2D) : const Color(0xFFD9D9D9),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor, width: 1),
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(20),
              child: Center(
                child: Image.asset(
                  iconPath,
                  width: 30,
                  height: 30,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
