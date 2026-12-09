import 'package:flutter/material.dart';
import 'package:walk_city/features/auth/presentation/widgets/buttons/social_button.dart';

// Импортируй созданный SocialButton

class SocialButtonsRow extends StatelessWidget {
  const SocialButtonsRow({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.40)
        : Colors.black.withValues(alpha: 0.40);
    const icons = <String>[
      'assets/images/auth/vk_icon.png',
      'assets/images/auth/vk_icon.png',
      'assets/images/auth/vk_icon.png',
      'assets/images/auth/vk_icon.png',
    ];

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 346),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < icons.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(
              child: SocialButton(
                iconPath: icons[i],
                borderColor: borderColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
