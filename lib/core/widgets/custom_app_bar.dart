import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_theme_controller.dart';
import 'package:walk_city/core/theme/app_visuals.dart';

class CustomAppBar extends StatelessWidget {
  const CustomAppBar({
    super.key,
    required this.title,
    this.showUnreadDot = false,
  });

  final String title;
  final bool showUnreadDot;

  void _showNotificationsSheet(BuildContext context) {
    final visuals = AppVisuals.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: visuals.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'УВЕДОМЛЕНИЯ',
                style: TextStyle(
                  fontFamily: 'UNCAGE',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: visuals.heading,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: visuals.pill,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      color: AppVisuals.accent,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Новая «Легенда дня» уже доступна на главном экране!',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: visuals.heading,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final visuals = AppVisuals.of(context);
    final foreground = visuals.heading;
    final topInset = MediaQuery.paddingOf(context).top;
    final r = AppResponsive(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: visuals.card,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
              blurRadius: 15,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: topInset),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: SizedBox(
                  height: r.y(54),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: r.x(64)),
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'UNCAGE',
                              fontSize: r.f(22, min: 18),
                              fontWeight: FontWeight.w700,
                              letterSpacing: r.f(0.66),
                              color: foreground,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: r.x(14),
                        child: IconButton(
                          tooltip: isDark
                              ? 'Включить светлую тему'
                              : 'Включить тёмную тему',
                          onPressed: AppThemeController.instance.toggle,
                          icon: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 240),
                            transitionBuilder: (child, anim) =>
                                ScaleTransition(scale: anim, child: child),
                            child: SvgPicture.asset(
                              isDark ? AppAssets.sun : AppAssets.moon,
                              key: ValueKey(isDark),
                              width: r.s(28),
                              height: r.s(28),
                              colorFilter: ColorFilter.mode(
                                foreground,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: r.x(14),
                        child: Semantics(
                          label: 'Уведомления',
                          button: true,
                          child: IconButton(
                            tooltip: 'Уведомления',
                            onPressed: () => _showNotificationsSheet(context),
                            icon: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                SvgPicture.asset(
                                  AppAssets.bell,
                                  width: r.s(28),
                                  height: r.s(28),
                                  colorFilter: ColorFilter.mode(
                                    foreground,
                                    BlendMode.srcIn,
                                  ),
                                ),
                                if (showUnreadDot)
                                  Positioned(
                                    right: r.x(1),
                                    top: 0,
                                    child: DecoratedBox(
                                      decoration: const BoxDecoration(
                                        color: AppVisuals.accent,
                                        shape: BoxShape.circle,
                                      ),
                                      child: SizedBox(
                                        width: r.s(10),
                                        height: r.s(10),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
