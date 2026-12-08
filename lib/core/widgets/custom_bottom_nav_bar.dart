import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/widgets/liquid_glass.dart';

/// Provides the exact vertical height occupied by the floating bottom nav pill
/// (excluding the top blur fade) so scrollable screens can stop cleanly at
/// 14 px above the pill without double-counting [Scaffold.extendBody] padding.
class BottomNavClearance extends InheritedWidget {
  const BottomNavClearance({
    super.key,
    required this.pillTopFromBottom,
    required super.child,
  });

  final double pillTopFromBottom;

  static double of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<BottomNavClearance>();
    if (scope != null) return scope.pillTopFromBottom;
    final r = AppResponsive(context);
    return CustomBottomNavBar.clearanceHeight(
      context,
      MediaQuery.paddingOf(context).bottom,
      r: r,
    );
  }

  @override
  bool updateShouldNotify(BottomNavClearance oldWidget) =>
      pillTopFromBottom != oldWidget.pillTopFromBottom;
}

class CustomBottomNavBar extends StatefulWidget {
  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  /// Figma metrics (`Главная светлая`, 440x956):
  /// - Menu pill: 408x64, left/right 16 px
  /// - System Home Indicator: 34 px
  /// - Gap from system navigation bar to menu bottom: 18 px (922 - 904)
  static const double kMaxBarWidth = 408.0;
  static const double kTopBlurFadeExtra = 28.0;

  static double barHeightFor(AppResponsive r) =>
      r.y(64, min: 56, max: 72);
  static double bottomGapFor(AppResponsive r) =>
      r.y(18, min: 12, max: 24);
  static double edgePaddingFor(AppResponsive r) =>
      r.screenWidth <= 500 ? r.x(16, min: 12, max: 24) : 16.0;

  static double clearanceHeight(
    BuildContext context,
    double systemBottomInset, {
    AppResponsive? r,
  }) {
    final resp = r ?? AppResponsive(context);
    return systemBottomInset + bottomGapFor(resp) + barHeightFor(resp);
  }

  static double totalHeight(
    BuildContext context,
    double systemBottomInset, {
    AppResponsive? r,
  }) {
    final resp = r ?? AppResponsive(context);
    return resp.y(kTopBlurFadeExtra) +
        clearanceHeight(context, systemBottomInset, r: resp);
  }

  @override
  State<CustomBottomNavBar> createState() => _CustomBottomNavBarState();
}

class _CustomBottomNavBarState extends State<CustomBottomNavBar>
    with SingleTickerProviderStateMixin {
  static const _items = <_NavItemData>[
    _NavItemData('Главная', 'assets/vectors/nav_home.svg'),
    _NavItemData('Задания', 'assets/vectors/nav_tasks.svg'),
    _NavItemData('Карта', 'assets/vectors/nav_map.svg'),
    _NavItemData('Магазин', 'assets/vectors/nav_shop.svg'),
    _NavItemData('Профиль', 'assets/vectors/nav_profile.svg'),
  ];

  // Smooth, unhurried pill glide without elastic stretch distortion.
  static const Curve _lottiePillCurve = Curves.easeInOutCubic;

  late final AnimationController _controller;
  late double _fromIndex;
  late double _toIndex;

  @override
  void initState() {
    super.initState();
    _fromIndex = widget.currentIndex.toDouble();
    _toIndex = widget.currentIndex.toDouble();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      value: 1.0,
    );
  }

  @override
  void didUpdateWidget(covariant CustomBottomNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      final curvedT = _lottiePillCurve.transform(_controller.value);
      _fromIndex = lerpDouble(_fromIndex, _toIndex, curvedT) ?? _toIndex;
      _toIndex = widget.currentIndex.toDouble();
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final islandFill = isDark
        ? const Color(0xFF1F1B20).withValues(alpha: 0.70)
        : Colors.white.withValues(alpha: 0.80);
    final inactiveColor = isDark
        ? const Color(0xFFE8E3E6)
        : const Color(0xFF4B4B4B);

    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final barHeight = CustomBottomNavBar.barHeightFor(r);
    final bottomMargin = bottomInset + CustomBottomNavBar.bottomGapFor(r);
    final edgePadding = CustomBottomNavBar.edgePaddingFor(r);
    final topFadeExtra = r.y(CustomBottomNavBar.kTopBlurFadeExtra);
    final totalHeight = topFadeExtra + barHeight + bottomMargin;

    return SizedBox(
      height: totalHeight,
      child: Stack(
        children: [
          const Positioned.fill(child: _NavBackdrop()),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                edgePadding,
                topFadeExtra,
                edgePadding,
                bottomMargin,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: CustomBottomNavBar.kMaxBarWidth,
                ),
                child: SizedBox(
                  height: barHeight,
                  width: double.infinity,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final outerInset = r.x(3);
                      final pillInsetY = r.y(3);
                      final pillHeight = barHeight - pillInsetY * 2;
                      final trackWidth = constraints.maxWidth - outerInset * 2;
                      final slotWidth = trackWidth / _items.length;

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
                            if (widget.currentIndex >= 0 &&
                                widget.currentIndex < _items.length)
                              Positioned.fill(
                                child: RepaintBoundary(
                                  child: AnimatedBuilder(
                                    animation: _controller,
                                    builder: (context, child) {
                                      final t = _controller.value;
                                      final curved = _lottiePillCurve.transform(
                                        t,
                                      );
                                      final posIndex = lerpDouble(
                                        _fromIndex,
                                        _toIndex,
                                        curved,
                                      )!;
                                      final pillWidth = slotWidth;
                                      final pillLeft =
                                          (outerInset + posIndex * slotWidth)
                                              .clamp(
                                                1.0,
                                                constraints.maxWidth -
                                                    pillWidth -
                                                    1.0,
                                              );

                                      return Stack(
                                        children: [
                                          Positioned(
                                            left: pillLeft,
                                            top: pillInsetY,
                                            width: pillWidth,
                                            height: pillHeight,
                                            child: child!,
                                          ),
                                        ],
                                      );
                                    },
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            AppColors.active.withValues(
                                              alpha: 0.24,
                                            ),
                                            AppColors.active.withValues(
                                              alpha: 0.15,
                                            ),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          r.s(35),
                                        ),
                                        border: Border.all(
                                          color: Colors.white.withValues(
                                            alpha: isDark ? 0.12 : 0.35,
                                          ),
                                          width: 0.8,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            Padding(
                              padding: EdgeInsets.symmetric(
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
                                        selected: widget.currentIndex == index,
                                        inactiveColor: inactiveColor,
                                        boxSize: r.s(26, min: 21, max: 30),
                                        iconSize: r.s(20, min: 17, max: 24),
                                        labelGap: r.y(2, min: 1.5, max: 3),
                                        fontSize: r.f(10, min: 8.5, max: 12),
                                        onTap: () => widget.onTap(index),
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
          ),
        ],
      ),
    );
  }
}

class _NavBackdrop extends StatelessWidget {
  const _NavBackdrop();

  // Gradual 3-band blur progression preserving seamless edge fade at high FPS.
  static const _sigmas = <double>[0.8, 2.2, 4.2];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fadeBase = isDark ? const Color(0xFF151216) : Colors.white;
    final bandCount = _sigmas.length;

    return IgnorePointer(
      child: RepaintBoundary(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final height = constraints.maxHeight;
            return Stack(
              fit: StackFit.expand,
              children: [
                // Keep top 14% completely blur-free, then step up smoothly
                // across 6 progressive bands matching Figma Progressive Blur.
                for (var band = 0; band < bandCount; band++)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: height * (0.14 + 0.86 * band / bandCount),
                    height: height * (0.86 / bandCount) + 1.0,
                    child: ClipRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(
                          sigmaX: _sigmas[band],
                          sigmaY: _sigmas[band],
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
                        fadeBase.withValues(alpha: 0.03),
                        fadeBase.withValues(alpha: 0.16),
                        fadeBase.withValues(alpha: 0.40),
                        fadeBase.withValues(alpha: isDark ? 0.68 : 0.62),
                      ],
                      stops: const [0.0, 0.18, 0.45, 0.75, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: AppResponsive(context).y(84),
                  child: ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (rect) => const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.white],
                      stops: [0.0, 0.35],
                    ).createShader(rect),
                    child: Opacity(
                      opacity: isDark ? 0.38 : 0.68,
                      child: Image.asset(
                        'assets/images/navigation/nav_decoration.png',
                        repeat: ImageRepeat.repeatX,
                        alignment: Alignment.bottomCenter,
                      ),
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
  const _NavItem({
    required this.data,
    required this.selected,
    required this.inactiveColor,
    required this.boxSize,
    required this.iconSize,
    required this.labelGap,
    required this.fontSize,
    required this.onTap,
  });

  final _NavItemData data;
  final bool selected;
  final Color inactiveColor;
  final double boxSize;
  final double iconSize;
  final double labelGap;
  final double fontSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final targetColor = selected ? AppColors.active : inactiveColor;

    return Semantics(
      button: true,
      enabled: true,
      selected: selected,
      label: data.label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox.expand(
          child: TweenAnimationBuilder<Color?>(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeInOutCubic,
            tween: ColorTween(end: targetColor),
            builder: (context, animatedColor, _) {
              final color = animatedColor ?? targetColor;
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: boxSize,
                    height: boxSize,
                    child: Center(
                      child: SvgPicture.asset(
                        data.asset,
                        width: iconSize,
                        height: iconSize,
                        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                      ),
                    ),
                  ),
                  SizedBox(height: labelGap),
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
              );
            },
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
