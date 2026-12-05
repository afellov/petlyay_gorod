import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/layout/app_responsive.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const _items = <_NavItemData>[
    _NavItemData('Главная', 'assets/vectors/nav_home.svg'),
    _NavItemData('Задания', 'assets/vectors/nav_tasks.svg'),
    _NavItemData('Карта', 'assets/vectors/nav_map.svg'),
    _NavItemData('Магазин', 'assets/vectors/nav_shop.svg'),
    _NavItemData('Профиль', 'assets/vectors/nav_profile.svg'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final islandFill = isDark
        ? const Color(0xFF1F1B20).withValues(alpha: 0.85)
        : Colors.white.withValues(alpha: 0.88);
    final inactiveColor = isDark
        ? const Color(0xFFE8E3E6)
        : const Color(0xFF4B4B4B);

    final r = AppResponsive(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final barHeight = r.y(64).clamp(54.0, 66.0);
    final bottomMargin = math.max(bottomInset, r.y(18));
    final totalHeight = r.y(6) + barHeight + bottomMargin;

    return SizedBox(
      height: totalHeight,
      child: Stack(
        children: [
          const Positioned.fill(child: _NavBackdrop()),
          Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  r.x(16),
                  r.y(5),
                  r.x(16),
                  bottomMargin,
                ),
                child: SizedBox(
                  height: barHeight,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final horizontalInner = r.x(6);
                      final slotWidth =
                          (constraints.maxWidth - horizontalInner * 2) /
                          _items.length;
                      final activeWidth = math.min(
                        r.x(84),
                        slotWidth - r.x(2),
                      );
                      final activeLeft =
                          horizontalInner +
                          slotWidth * currentIndex +
                          (slotWidth - activeWidth) / 2;
                      final pillHeight = barHeight - r.y(6);

                      return DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(r.s(50)),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x25000000),
                              offset: Offset(0, 1),
                              blurRadius: 9.4,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(r.s(50)),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                            child: ColoredBox(
                              color: islandFill,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  if (currentIndex >= 0 &&
                                      currentIndex < _items.length)
                                    AnimatedPositioned(
                                      duration: const Duration(
                                        milliseconds: 280,
                                      ),
                                      curve: Curves.easeOutCubic,
                                      left: activeLeft,
                                      top: r.y(3),
                                      width: activeWidth,
                                      height: pillHeight,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: AppColors.active.withValues(
                                            alpha: .20,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            r.s(35),
                                          ),
                                        ),
                                      ),
                                    ),
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: horizontalInner,
                                    ),
                                    child: Row(
                                      children: [
                                        for (
                                          var index = 0;
                                          index < _items.length;
                                          index++
                                        )
                                          Expanded(
                                            child: _NavItem(
                                              data: _items[index],
                                              selected: currentIndex == index,
                                              inactiveColor: inactiveColor,
                                              iconSize: r.s(24),
                                              fontSize: r.f(10, min: 9),
                                              gap: r.y(3),
                                              onTap: () => onTap(index),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavBackdrop extends StatelessWidget {
  const _NavBackdrop();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fadeBase = isDark ? const Color(0xFF1F1A20) : Colors.white;

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  fadeBase.withValues(alpha: 0.0),
                  fadeBase.withValues(alpha: 0.55),
                  fadeBase.withValues(alpha: 0.85),
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 76,
            child: Opacity(
              opacity: isDark ? 0.45 : 0.75,
              child: Image.asset(
                'assets/images/navigation/nav_decoration.png',
                fit: BoxFit.cover,
                alignment: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final _NavItemData data;
  final bool selected;
  final Color inactiveColor;
  final double iconSize;
  final double fontSize;
  final double gap;
  final VoidCallback onTap;

  const _NavItem({
    required this.data,
    required this.selected,
    required this.inactiveColor,
    required this.iconSize,
    required this.fontSize,
    required this.gap,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.active : inactiveColor;

    return Semantics(
      button: true,
      enabled: true,
      selected: selected,
      label: data.label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox.expand(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: selected ? 1.08 : 1.0,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                child: SizedBox(
                  width: iconSize,
                  height: iconSize,
                  child: Center(
                    child: SvgPicture.asset(
                      data.asset,
                      width: iconSize,
                      height: iconSize,
                      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                    ),
                  ),
                ),
              ),
              SizedBox(height: gap),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: TextStyle(
                  fontFamily: 'Arial',
                  fontSize: fontSize,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
                child: Text(
                  data.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  final String label;
  final String asset;

  const _NavItemData(this.label, this.asset);
}

abstract final class AppColors {
  static const active = Color(0xFFDC3978);
}
