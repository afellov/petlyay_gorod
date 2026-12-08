import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_visuals.dart';

class ProfileActionButtons extends StatelessWidget {
  final VoidCallback onEditPhoto;
  final VoidCallback onEditData;
  final VoidCallback onQr;
  final VoidCallback onSupport;

  const ProfileActionButtons({
    super.key,
    required this.onEditPhoto,
    required this.onEditData,
    required this.onQr,
    required this.onSupport,
  });

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive(context);
    return Row(
      children: [
        Expanded(
          child: _item(
            context,
            r,
            Icons.add_a_photo_outlined,
            'Изменить фото',
            onEditPhoto,
          ),
        ),
        SizedBox(width: r.x(12)),
        Expanded(
          child: _item(
            context,
            r,
            Icons.edit_outlined,
            'Изменить данные',
            onEditData,
          ),
        ),
        SizedBox(width: r.x(12)),
        Expanded(
          child: _item(context, r, Icons.qr_code_2, 'QR-код', onQr),
        ),
        SizedBox(width: r.x(12)),
        Expanded(
          child: _item(
            context,
            r,
            Icons.chat_bubble_outline,
            'Поддержка',
            onSupport,
          ),
        ),
      ],
    );
  }

  Widget _item(
    BuildContext context,
    AppResponsive r,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(r.s(15)),
      child: Container(
        height: r.y(64),
        padding: EdgeInsets.symmetric(horizontal: r.x(2), vertical: r.y(6)),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(r.s(15)),
          border: Border.all(color: colors.outlineVariant),
          boxShadow: [
            BoxShadow(color: AppVisuals.of(context).shadow, blurRadius: 4),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: r.s(30), color: colors.onSurface),
            SizedBox(height: r.y(2)),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontFamily: 'Arial',
                fontWeight: FontWeight.w700,
                fontSize: r.f(7.5),
                height: 1.05,
                letterSpacing: r.f(0.21),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}
