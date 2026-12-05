import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/widgets/liquid_glass.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';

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
        ? const Color(0xFF1F1B20).withValues(alpha: 0.70)
        : Colors.white.withValues(alpha: 0.80);
    final inactiveColor = isDark
        ? const Color(0xFFE8E3E6)
        : const Color(0xFF4B4B4B);

    final r = AppResponsive(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final barHeight = r.y(64).clamp(56.0, 64.0);
    final bottomMargin = math.max(bottomInset, r.y(16));
    final horizontalPad = r.screenWidth <= 500
        ? r.x(16)
        : ((r.screenWidth - math.min(r.screenWidth * 0.76, 660.0)) / 2).clamp(
            16.0,
            double.infinity,
          );
    final totalHeight = r.y(6) + barHeight + bottomMargin;

    return SizedBox(
      height: totalHeight,
      child: Stack(
        children: [
          const Positioned.fill(child: _NavBackdrop()),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                r.y(5),
                horizontalPad,
                bottomMargin,
              ),
              child: SizedBox(
                height: barHeight,
                width: double.infinity,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const outerInset = 3.0;
                    final slotWidth =
                        (constraints.maxWidth - outerInset * 2) / _items.length;
                    final pillLeft = outerInset + slotWidth * currentIndex;
                    final pillHeight = barHeight - 6.0;

                    return LiquidGlass(
                      borderRadius: BorderRadius.circular(r.s(50)),
                      fillColor: islandFill,
                      frostBlur: 14.0,
                      refraction: true,
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x20000000),
                          offset: Offset(0, 1),
                          blurRadius: 9.4,
                          spreadRadius: 1,
                        ),
                      ],
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (currentIndex >= 0 && currentIndex < _items.length)
                            AnimatedPositioned(
                              duration: const Duration(milliseconds: 300),
                              curve: kFluidCurve,
                              left: pillLeft,
                              top: 3.0,
                              width: slotWidth,
                              height: pillHeight,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: AppColors.active.withValues(
                                    alpha: 0.20,
                                  ),
                                  borderRadius: BorderRadius.circular(r.s(35)),
                                ),
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: outerInset,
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
                                      iconSize: r.s(20),
                                      fontSize: r.f(10, min: 9),
                                      gap: r.y(2),
                                      onTap: () => onTap(index),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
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
    final fadeBase = isDark ? const Color(0xFF151216) : Colors.white;
    const bandCount = 8;

    return IgnorePointer(
      child: RepaintBoundary(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final height = constraints.maxHeight;
            return Stack(
              fit: StackFit.expand,
              children: [
                for (var band = 0; band < bandCount; band++)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: height * band / bandCount,
                    height: height / bandCount + 1,
                    child: ClipRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(
                          sigmaX: 4.8 * (band + 0.5) / bandCount,
                          sigmaY: 4.8 * (band + 0.5) / bandCount,
                        ),
                        child: const ColoredBox(color: Colors.transparent),
                      ),
                    ),
                  ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        fadeBase.withValues(alpha: 0.0),
                        fadeBase.withValues(alpha: 0.36),
                        fadeBase.withValues(alpha: 0.65),
                      ],
                      stops: const [0.0, 0.55, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 84,
                  child: Opacity(
                    opacity: isDark ? 0.38 : 0.68,
                    child: Image.asset(
                      'assets/images/navigation/nav_decoration.png',
                      repeat: ImageRepeat.repeatX,
                      alignment: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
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
              SizedBox(
                width: 24,
                height: 24,
                child: Center(
                  child: SvgPicture.asset(
                    data.asset,
                    width: iconSize,
                    height: iconSize,
                    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                  ),
                ),
              ),
              SizedBox(height: gap),
              Text(
                data.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Arial',
                  fontSize: fontSize,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                  color: color,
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
