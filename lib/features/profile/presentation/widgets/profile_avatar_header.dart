import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';

class ProfileAvatarHeader extends StatelessWidget {
  final String name;
  final String username;
  final String? avatarUrl;

  const ProfileAvatarHeader({
    super.key,
    required this.name,
    required this.username,
    this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final r = AppResponsive(context);
    return Column(
      children: [
        Container(
          width: r.s(150),
          height: r.s(150),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: colors.outline, width: 2),
            color: colors.surfaceContainerHighest,
            image: avatarUrl != null
                ? DecorationImage(
                    image: NetworkImage(avatarUrl!),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: avatarUrl == null
              ? Icon(Icons.person, size: r.s(78), color: colors.onSurfaceVariant)
              : null,
        ),
        SizedBox(height: r.y(12)),
        Container(
          constraints: BoxConstraints(minWidth: r.x(73)),
          height: r.y(17),
          padding: EdgeInsets.symmetric(horizontal: r.x(10)),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(r.s(15)),
          ),
          child: Text(
            '@$username',
            style: TextStyle(
              fontFamily: 'UNCAGE',
              fontSize: r.f(9),
              height: 1.0,
              fontWeight: FontWeight.w700,
              letterSpacing: r.f(0.27),
            ),
          ),
        ),
        SizedBox(height: r.y(12)),
        Text(
          name.toUpperCase(),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'UNCAGE',
            fontSize: r.f(40),
            height: 1.0,
            fontWeight: FontWeight.w700,
            color: colors.primary,
            letterSpacing: r.f(1.2),
          ),
        ),
      ],
    );
  }
}
