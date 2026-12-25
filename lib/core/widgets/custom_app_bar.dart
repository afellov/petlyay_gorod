import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_motion.dart';
import 'package:walk_city/core/theme/app_theme_controller.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';

/// Marks that a single persistent [CustomAppBar] is already mounted at the
/// shell level ([MainScreen]), so individual screens skip rendering duplicates.
class SharedAppBarScope extends InheritedWidget {
  const SharedAppBarScope({
    super.key,
    required this.hosted,
    required super.child,
  });

  final bool hosted;

  static bool isHosted(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<SharedAppBarScope>();
    return scope?.hosted ?? false;
  }

  @override
  bool updateShouldNotify(SharedAppBarScope oldWidget) =>
      hosted != oldWidget.hosted;
}

class CustomAppBar extends StatelessWidget {
  const CustomAppBar({
    super.key,
    required this.title,
    this.showUnreadDot = false,
    this.hosted = false,
  });

  final String title;
  final bool showUnreadDot;
  final bool hosted;

  static double heightFor(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final topInset = MediaQuery.paddingOf(context).top;
    final r = AppResponsive(context);
    final isLandscape = size.width > size.height && size.width >= 480.0;
    if (isLandscape) {
      return topInset > 0 ? topInset + 46.0 : 50.0;
    }
    return topInset > 0
        ? math.max(
            r.y(110, min: 84, max: 124),
            topInset + r.y(48, min: 40, max: 56),
          )
        : r.y(60, min: 52, max: 68);
  }

  static void showNotificationsSheet(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final r = AppResponsive(context);
    final size = MediaQuery.sizeOf(context);
    final mediaPadding = MediaQuery.paddingOf(context);
    final topInset = mediaPadding.top;
    final isLandscape = size.width > size.height && size.width >= 480.0;
    final dockOnRight =
        isLandscape ? CustomBottomNavBar.dockOnRightNotifier.value : true;
    final sidePad = r.screenWidth <= 500
        ? r.x(16, min: 12, max: 22)
        : (r.screenWidth * 0.04).clamp(16.0, 36.0);
    final topAnchor = isLandscape
        ? math.max(12.0, topInset + 10.0)
        : topInset + r.y(52, min: 44, max: 62);
    final sideRailClear = isLandscape
        ? CustomBottomNavBar.kVerticalRailWidth + 26.0
        : 0.0;
    final sheetWidth = math.min(
      r.x(348, min: 270, max: 380),
      r.screenWidth - (isLandscape ? sideRailClear + 32.0 : sidePad * 2),
    );
    final double? leftOffset = isLandscape && !dockOnRight
        ? sideRailClear + mediaPadding.left
        : null;
    final double? rightOffset = isLandscape && !dockOnRight
        ? null
        : (isLandscape ? sideRailClear + mediaPadding.right : sidePad);
    final Alignment originAlignment =
        isLandscape && !dockOnRight ? Alignment.topLeft : Alignment.topRight;

    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Закрыть уведомления',
      barrierColor: Colors.black.withValues(alpha: 0.22),
      transitionDuration: AppMotion.dialogIn,
      pageBuilder: (dialogCtx, animation, secondaryAnimation) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => Navigator.of(dialogCtx).pop(),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: const SizedBox.expand(),
              ),
            ),
          ),
          Positioned(
            top: topAnchor,
            left: leftOffset,
            right: rightOffset,
            width: sheetWidth,
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: EdgeInsets.all(r.s(16, min: 12, max: 20)),
                decoration: BoxDecoration(
                  color: visuals.card,
                  borderRadius: BorderRadius.circular(r.s(20, min: 14, max: 24)),
                  border: Border.all(
                    color: visuals.dark
                        ? Colors.white.withValues(alpha: 0.08)
                        : const Color(0xFFDC3978).withValues(alpha: 0.14),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: visuals.dark ? 0.45 : 0.16),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'УВЕДОМЛЕНИЯ',
                            style: TextStyle(
                              fontFamily: 'UNCAGE',
                              fontSize: r.f(17, min: 14, max: 20),
                              fontWeight: FontWeight.w700,
                              color: visuals.heading,
                            ),
                          ),
                        ),
                        PressScale(
                          onTap: () => Navigator.of(dialogCtx).pop(),
                          child: Container(
                            width: r.s(26),
                            height: r.s(26),
                            decoration: BoxDecoration(
                              color: visuals.pill,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close_rounded,
                              size: r.s(15),
                              color: AppVisuals.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: r.y(10)),
                    StaggeredEntrance(
                      delay: const Duration(milliseconds: 25),
                      offset: const Offset(0, 6),
                      child: Container(
                        padding: EdgeInsets.all(r.s(12)),
                        decoration: BoxDecoration(
                          color: visuals.pill,
                          borderRadius: BorderRadius.circular(r.s(14)),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.auto_awesome_rounded,
                              color: AppVisuals.accent,
                              size: r.s(18),
                            ),
                            SizedBox(width: r.x(10)),
                            Expanded(
                              child: Text(
                                'Новая «Легенда дня» уже доступна на главном экране!',
                                style: TextStyle(
                                  fontFamily: 'Arial',
                                  fontSize: r.f(12.5, min: 11, max: 14),
                                  fontWeight: FontWeight.w700,
                                  color: visuals.heading,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: r.y(8)),
                    StaggeredEntrance(
                      delay: const Duration(milliseconds: 55),
                      offset: const Offset(0, 6),
                      child: Container(
                        padding: EdgeInsets.all(r.s(12)),
                        decoration: BoxDecoration(
                          color: visuals.dark
                              ? Colors.white.withValues(alpha: 0.04)
                              : const Color(0xFFF8F4F6),
                          borderRadius: BorderRadius.circular(r.s(14)),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.event_available_rounded,
                              color: AppVisuals.accent,
                              size: r.s(18),
                            ),
                            SizedBox(width: r.x(10)),
                            Expanded(
                              child: Text(
                                'Скоро лекция «История Сибири в деталях» — 24 мая',
                                style: TextStyle(
                                  fontFamily: 'Arial',
                                  fontSize: r.f(12, min: 10.5, max: 13.5),
                                  color: visuals.body,
                                ),
                              ),
                            ),
                          ],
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
      transitionBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: AppMotion.enter,
          reverseCurve: AppMotion.exit,
        );
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
            reverseCurve: const Interval(0.25, 1.0, curve: Curves.easeIn),
          ),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.86, end: 1.0).animate(curved),
            alignment: originAlignment,
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!hosted && SharedAppBarScope.isHosted(context)) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final visuals = AppVisuals.of(context);
    final foreground = visuals.heading;
    final mediaPadding = MediaQuery.paddingOf(context);
    final topInset = mediaPadding.top;
    final leftSafe = mediaPadding.left;
    final rightSafe = mediaPadding.right;
    final r = AppResponsive(context);

    // Exact Figma proportions on 440x956:
    // - Total bar height: 110 px (with status bar 62 px -> 48 px area below;
    //   scaled proportionally to the user's screen via r.y(110) and at least
    //   topInset + r.y(48) so it never clips under taller status bars).
    // - Icons: 32x32 at x=22 (left) and right=22, 13 px above bar bottom.
    // - Title: UNCAGE 22 bold, 8 px above bar bottom (visibly lower than icons).
    final isLandscape =
        r.screenWidth > r.screenHeight && r.screenWidth >= 480.0;
    final totalHeight = heightFor(context);
    final sideIconInset = r.screenWidth <= 500
        ? r.x(22, min: 16, max: 28)
        : (r.screenWidth * 0.04).clamp(22.0, 36.0);
    final barButtonOffset = (sideIconInset - 8.0).clamp(6.0, 36.0);
    final iconSize = r.s(32, min: 24, max: isLandscape ? 28 : 36);
    final iconBottom = isLandscape ? 7.0 : r.y(13, min: 9, max: 18);
    final titleBottom = isLandscape ? 6.0 : r.y(8, min: 5, max: 12);
    final titleFontSize = r.f(22, min: 17, max: isLandscape ? 20 : 26);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: visuals.card,
          border: isDark
              ? Border(
                  bottom: BorderSide(
                    color: Colors.white.withValues(alpha: 0.06),
                    width: 0.5,
                  ),
                )
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.10),
              blurRadius: 15,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: SizedBox(
          height: totalHeight,
          width: double.infinity,
          child: Padding(
            padding: EdgeInsets.only(top: topInset),
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Positioned(
                  left: leftSafe + r.x(64),
                  right: rightSafe + r.x(64),
                  bottom: titleBottom,
                  height: r.y(30),
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: AppMotion.enter,
                      switchOutCurve: AppMotion.exit,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.22),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: Text(
                        title,
                        key: ValueKey<String>(title),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'UNCAGE',
                          fontSize: titleFontSize,
                          height: 1.05,
                          fontWeight: FontWeight.w700,
                          letterSpacing: r.f(0.66),
                          color: foreground,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: leftSafe + barButtonOffset,
                  bottom: (iconBottom - 8.0).clamp(0.0, 24.0),
                  child: Builder(
                    builder: (buttonCtx) => IconButton(
                      padding: const EdgeInsets.all(8),
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      tooltip: isDark
                          ? 'Включить светлую тему'
                          : 'Включить тёмную тему',
                      onPressed: () {
                        final box =
                            buttonCtx.findRenderObject() as RenderBox?;
                        final origin = box?.localToGlobal(
                          box.size.center(Offset.zero),
                        );
                        ThemeRevealHost.trigger(
                          buttonCtx,
                          origin,
                          AppThemeController.instance.toggle,
                        );
                      },
                      icon: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        switchInCurve: Curves.easeOutCubic,
                        child: SvgPicture.asset(
                          isDark ? AppAssets.sun : AppAssets.moon,
                          key: ValueKey(isDark),
                          width: iconSize,
                          height: iconSize,
                          colorFilter: ColorFilter.mode(
                            foreground,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: rightSafe + barButtonOffset,
                  bottom: (iconBottom - 8.0).clamp(0.0, 24.0),
                  child: Semantics(
                    label: 'Уведомления',
                    button: true,
                    child: IconButton(
                      padding: const EdgeInsets.all(8),
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      tooltip: 'Уведомления',
                      onPressed: () => showNotificationsSheet(context),
                      icon: SizedBox(
                        width: iconSize,
                        height: iconSize,
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            SvgPicture.asset(
                              AppAssets.bell,
                              width: iconSize * 0.82,
                              height: iconSize * 0.88,
                              colorFilter: ColorFilter.mode(
                                foreground,
                                BlendMode.srcIn,
                              ),
                            ),
                            if (showUnreadDot)
                              Positioned(
                                right: r.x(1.5),
                                top: r.y(1.5),
                                child: DecoratedBox(
                                  decoration: const BoxDecoration(
                                    color: AppVisuals.accent,
                                    shape: BoxShape.circle,
                                  ),
                                  child: SizedBox(
                                    width: r.s(10.5),
                                    height: r.s(10.5),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Мягкое размытие и затемнение верхнего края контента под [CustomAppBar]
/// по макету Figma (`фон размытие`, BACKGROUND_BLUR 4.8).
class TopEdgeBlur extends StatelessWidget {
  const TopEdgeBlur({super.key, this.height});

  final double? height;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final r = AppResponsive(context);
    final h = height ?? r.y(64);

    return IgnorePointer(
      child: RepaintBoundary(
        child: SizedBox(
          height: h,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 2.8, sigmaY: 2.8),
                  child: const SizedBox.expand(),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      visuals.page.withValues(alpha: 0.65),
                      visuals.page.withValues(alpha: 0.25),
                      visuals.page.withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 0.55, 1.0],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
