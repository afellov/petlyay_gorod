import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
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
    this.rightRailClearance = 0.0,
    super.child = const SizedBox.shrink(),
  });

  final double pillTopFromBottom;
  final double rightRailClearance;

  static BottomNavClearance? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BottomNavClearance>();

  static double of(BuildContext context) {
    final scope = maybeOf(context);
    if (scope != null) return scope.pillTopFromBottom;
    final r = AppResponsive(context);
    return CustomBottomNavBar.clearanceHeight(
      context,
      MediaQuery.paddingOf(context).bottom,
      r: r,
    );
  }

  static double rightOf(BuildContext context) =>
      maybeOf(context)?.rightRailClearance ?? 0.0;

  @override
  bool updateShouldNotify(BottomNavClearance oldWidget) =>
      pillTopFromBottom != oldWidget.pillTopFromBottom ||
      rightRailClearance != oldWidget.rightRailClearance;
}

class CustomBottomNavBar extends StatefulWidget {
  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  /// Figma metrics (`Главная светлая` / `Задания/Маршруты`, 440x956):
  /// - Menu pill: 408x64, left/right 16 px, corner radius 50
  /// - Active indicator: 84x58, Y=3, corner radius 35, fill #DC3978 20%
  /// - System Home Indicator: 34 px
  /// - Gap from system navigation bar to menu bottom: 18 px (922 - 904)
  static const double kMaxBarWidth = 408.0;
  static const double kTopBlurFadeExtra = 28.0;

  /// True on landscape screens (tablets, foldables / Duo, horizontally stretched windows)
  /// where the floating bottom pill docks to the bottom-right corner.
  static bool isLandscapeDock(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return size.width > size.height && size.width >= 480.0;
  }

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
    with TickerProviderStateMixin {
  static const _items = <_NavItemData>[
    _NavItemData('Главная', 'assets/vectors/nav_home.svg'),
    _NavItemData('Задания', 'assets/vectors/nav_tasks.svg'),
    _NavItemData('Карта', 'assets/vectors/nav_map.svg'),
    _NavItemData('Магазин', 'assets/vectors/nav_shop.svg'),
    _NavItemData('Профиль', 'assets/vectors/nav_profile.svg'),
  ];

  // Elastic liquid spring (smooth, zero stutter).
  static const SpringDescription _pillSpring = SpringDescription(
    mass: 1.0,
    stiffness: 360.0,
    damping: 26.0,
  );

  late final AnimationController _slideController;
  late final AnimationController _dragSwellController;
  late final AnimationController _popController;
  late final ValueNotifier<double> _overscrollNotifier;
  late final ValueNotifier<double> _dragStretchNotifier;
  late final ValueNotifier<int> _popTargetNotifier;

  int? _activePointer;
  Offset? _downLocalPos;
  double _lastLocalX = 0.0;
  bool _hasDragged = false;
  int _lastHapticIndex = 0;

  @override
  void initState() {
    super.initState();
    _lastHapticIndex = widget.currentIndex;
    _overscrollNotifier = ValueNotifier<double>(0.0);
    _dragStretchNotifier = ValueNotifier<double>(0.0);
    _popTargetNotifier = ValueNotifier<int>(widget.currentIndex);

    _slideController = AnimationController.unbounded(
      vsync: this,
      value: widget.currentIndex.toDouble(),
    )..addListener(_syncOverscroll);

    _dragSwellController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
      reverseDuration: const Duration(milliseconds: 220),
    );

    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      value: 1.0,
    );
  }

  void _syncOverscroll() {
    final v = _slideController.value;
    final maxIdx = (_items.length - 1).toDouble();
    final nextOver = v < 0.0
        ? v
        : v > maxIdx
        ? v - maxIdx
        : 0.0;
    if ((_overscrollNotifier.value - nextOver).abs() > 0.0005) {
      _overscrollNotifier.value = nextOver;
    } else if (nextOver == 0.0 && _overscrollNotifier.value != 0.0) {
      _overscrollNotifier.value = 0.0;
    }
  }

  @override
  void didUpdateWidget(covariant CustomBottomNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex &&
        _activePointer == null) {
      _lastHapticIndex = widget.currentIndex;
      _animateTo(widget.currentIndex.toDouble(), popIndex: widget.currentIndex);
    }
  }

  void _animateTo(
    double target, {
    double velocity = 0.0,
    required int popIndex,
  }) {
    _popTargetNotifier.value = popIndex;
    _popController.forward(from: 0.0);
    _dragStretchNotifier.value = 0.0;
    _dragSwellController.reverse();
    final simulation = SpringSimulation(
      _pillSpring,
      _slideController.value,
      target,
      velocity,
    );
    _slideController.animateWith(simulation);
  }

  double _rubberBand(double over) {
    // Asymptotic rubber-band curve: never locks up or drifts when pulling past edges.
    const limit = 0.48;
    return (over * limit) / (over.abs() + limit);
  }

  double _posFromLocalX(double localX, double slotWidth, double outerInset) {
    final maxIdx = (_items.length - 1).toDouble();
    final raw = (localX - outerInset) / slotWidth - 0.5;
    if (raw < 0.0) {
      return _rubberBand(raw);
    }
    if (raw > maxIdx) {
      return maxIdx + _rubberBand(raw - maxIdx);
    }
    return raw;
  }

  void _onPointerDown(
    PointerDownEvent event,
    double slotWidth,
    double outerInset,
  ) {
    if (_activePointer != null) return;
    _activePointer = event.pointer;
    _downLocalPos = event.localPosition;
    _lastLocalX = event.localPosition.dx;
    _hasDragged = false;
    _slideController.stop();
    _dragSwellController.forward();
  }

  void _onPointerMove(
    PointerMoveEvent event,
    double slotWidth,
    double outerInset,
    double barHeight,
  ) {
    if (event.pointer != _activePointer) return;

    final start = _downLocalPos;
    if (!_hasDragged && start != null) {
      if ((event.localPosition - start).distance > 6.0) {
        _hasDragged = true;
      } else {
        return;
      }
    }

    // If the finger drifts far above/below the menu bar, smoothly release
    // instead of letting the pill stay stuck in drag mode.
    final dyOutside = event.localPosition.dy < -56.0 ||
        event.localPosition.dy > barHeight + 56.0;
    if (dyOutside) {
      _finishPointer(event.pointer, slotWidth, outerInset, cancelled: true);
      return;
    }

    final dx = event.localPosition.dx - _lastLocalX;
    _lastLocalX = event.localPosition.dx;

    final nextPos = _posFromLocalX(
      event.localPosition.dx,
      slotWidth,
      outerInset,
    );
    _slideController.value = nextPos;

    final instantStretch = (dx.abs() / 14.0).clamp(0.0, 1.0);
    _dragStretchNotifier.value =
        _dragStretchNotifier.value * 0.60 + instantStretch * 0.40;

    final hovered = nextPos.round().clamp(0, _items.length - 1);
    if (hovered != _lastHapticIndex) {
      _lastHapticIndex = hovered;
      _popTargetNotifier.value = hovered;
      _popController.forward(from: 0.0);
      HapticFeedback.selectionClick();
    }
  }

  void _finishPointer(
    int pointer,
    double slotWidth,
    double outerInset, {
    bool cancelled = false,
  }) {
    if (pointer != _activePointer) return;
    final wasDrag = _hasDragged;
    final downPos = _downLocalPos;
    _activePointer = null;
    _downLocalPos = null;
    _hasDragged = false;

    final int targetIndex;
    if (cancelled) {
      targetIndex = _slideController.value.round().clamp(0, _items.length - 1);
    } else if (!wasDrag && downPos != null) {
      targetIndex = ((downPos.dx - outerInset) / slotWidth)
          .floor()
          .clamp(0, _items.length - 1);
    } else {
      targetIndex = _slideController.value.round().clamp(0, _items.length - 1);
    }

    _lastHapticIndex = targetIndex;
    _animateTo(targetIndex.toDouble(), popIndex: targetIndex);
    if (targetIndex != widget.currentIndex) {
      widget.onTap(targetIndex);
    }
  }

  @override
  void dispose() {
    _slideController.removeListener(_syncOverscroll);
    _slideController.dispose();
    _dragSwellController.dispose();
    _popController.dispose();
    _overscrollNotifier.dispose();
    _dragStretchNotifier.dispose();
    _popTargetNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLandscape = CustomBottomNavBar.isLandscapeDock(context);
    final mediaPadding = MediaQuery.paddingOf(context);

    // Exact Figma island fill colors: #FFFFFF 80% (light), #1F1B20 70% (dark).
    final islandFill = isDark
        ? const Color(0xFF1F1B20).withValues(alpha: 0.70)
        : Colors.white.withValues(alpha: 0.80);
    final inactiveColor = isDark
        ? const Color(0xFFE8E3E6)
        : const Color(0xFF4B4B4B);

    final bottomInset = mediaPadding.bottom;
    final barHeight = CustomBottomNavBar.barHeightFor(r);
    final bottomMargin = bottomInset + CustomBottomNavBar.bottomGapFor(r);
    final edgePadding = CustomBottomNavBar.edgePaddingFor(r);
    final rightMargin = mediaPadding.right + edgePadding;
    final topFadeExtra = r.y(CustomBottomNavBar.kTopBlurFadeExtra);
    final totalHeight = topFadeExtra + barHeight + bottomMargin;

    return SizedBox(
      height: totalHeight,
      child: Stack(
        children: [
          const Positioned.fill(child: _NavBackdrop()),
          Align(
            alignment: isLandscape
                ? Alignment.bottomRight
                : Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                edgePadding,
                topFadeExtra,
                rightMargin,
                bottomMargin,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: CustomBottomNavBar.kMaxBarWidth,
                ),
                child: SizedBox(
                  height: barHeight,
                  width: double.infinity,
                  child: _buildInteractivePill(
                    r: r,
                    islandFill: islandFill,
                    inactiveColor: inactiveColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInteractivePill({
    required AppResponsive r,
    required Color islandFill,
    required Color inactiveColor,
  }) {
    final pillRadius = BorderRadius.circular(r.s(35));
    // Exact Figma active pill: #DC3978 20%, corner radius 35, no glow.
    final staticActivePill = DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.active.withValues(alpha: 0.20),
        borderRadius: pillRadius,
      ),
    );

    final pillAnimation = Listenable.merge([
      _slideController,
      _dragSwellController,
      _dragStretchNotifier,
    ]);

    return LayoutBuilder(
      builder: (context, constraints) {
        final outerInset = r.x(3);
        final pillInsetY = r.y(3);
        final trackWidth = constraints.maxWidth - outerInset * 2;
        final slotWidth = trackWidth / _items.length;
        final basePillHeight = constraints.maxHeight - pillInsetY * 2;

        // Direct Listener eliminates GestureArena touch-slop freeze and guarantees
        // clean release even when the finger leaves the menu bounds.
        final glassIsland = Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (e) => _onPointerDown(e, slotWidth, outerInset),
          onPointerMove: (e) => _onPointerMove(
            e,
            slotWidth,
            outerInset,
            constraints.maxHeight,
          ),
          onPointerUp: (e) => _finishPointer(e.pointer, slotWidth, outerInset),
          onPointerCancel: (e) => _finishPointer(
            e.pointer,
            slotWidth,
            outerInset,
            cancelled: true,
          ),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (_) {},
            onHorizontalDragUpdate: (_) {},
            onHorizontalDragEnd: (_) {},
            child: LiquidGlass(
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
                      child: IgnorePointer(
                        child: RepaintBoundary(
                          child: AnimatedBuilder(
                            animation: pillAnimation,
                            child: staticActivePill,
                            builder: (context, child) {
                              final pos = _slideController.value.clamp(
                                0.0,
                                (_items.length - 1).toDouble(),
                              );
                              final velocity = _slideController.isAnimating
                                  ? _slideController.velocity
                                  : 0.0;
                              final velFactor = (velocity.abs() / 14.0).clamp(
                                0.0,
                                1.0,
                              );
                              final swell = Curves.easeOutCubic.transform(
                                _dragSwellController.value,
                              );
                              final dragStretch = _dragStretchNotifier.value;

                              // Liquid pull stretch while dragging or flinging.
                              final stretchX =
                                  (1.0 +
                                          0.08 * swell +
                                          0.16 *
                                              math.max(velFactor, dragStretch))
                                      .clamp(1.0, 1.24);
                              final stretchY =
                                  (1.0 +
                                          0.04 * swell -
                                          0.05 *
                                              math.max(velFactor, dragStretch))
                                      .clamp(0.93, 1.05);

                              final pillWidth = slotWidth * stretchX;
                              final pillHeight = basePillHeight * stretchY;

                              final rawCenter =
                                  outerInset + (pos + 0.5) * slotWidth;
                              final center = rawCenter.clamp(
                                outerInset + pillWidth * 0.5,
                                constraints.maxWidth -
                                    outerInset -
                                    pillWidth * 0.5,
                              );
                              final pillLeft = center - pillWidth * 0.5;
                              final pillTop =
                                  (constraints.maxHeight - pillHeight) * 0.5;

                              return Stack(
                                children: [
                                  Positioned(
                                    left: pillLeft,
                                    top: pillTop,
                                    width: pillWidth,
                                    height: pillHeight,
                                    child: child!,
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: outerInset),
                    child: Row(
                      children: _buildNavChildren(
                        r: r,
                        inactiveColor: inactiveColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        // Whole-island rubber-band pull when dragging past left/right edges.
        return AnimatedBuilder(
          animation: _overscrollNotifier,
          child: glassIsland,
          builder: (context, child) {
            final over = _overscrollNotifier.value;
            if (over == 0.0) return child!;
            final shiftX = (over * 22.0).clamp(-16.0, 16.0);
            final scaleX = 1.0 + (over.abs() * 0.07).clamp(0.0, 0.05);
            final scaleY = 1.0 - (over.abs() * 0.035).clamp(0.0, 0.025);
            return Transform.translate(
              offset: Offset(shiftX, 0),
              child: Transform.scale(
                scaleX: scaleX,
                scaleY: scaleY,
                child: child,
              ),
            );
          },
        );
      },
    );
  }

  List<Widget> _buildNavChildren({
    required AppResponsive r,
    required Color inactiveColor,
  }) {
    final itemAnimation = Listenable.merge([
      _slideController,
      _popController,
      _popTargetNotifier,
    ]);

    return [
      for (var index = 0; index < _items.length; index++)
        Expanded(
          child: _NavItem(
            index: index,
            data: _items[index],
            selected: widget.currentIndex == index,
            animation: itemAnimation,
            slideController: _slideController,
            popController: _popController,
            popTargetNotifier: _popTargetNotifier,
            inactiveColor: inactiveColor,
            boxSize: r.s(26, min: 21, max: 30),
            iconSize: r.s(20, min: 17, max: 24),
            labelGap: r.y(2, min: 1.5, max: 3),
            fontSize: r.f(10, min: 8.5, max: 12),
          ),
        ),
    ];
  }
}

class _NavBackdrop extends StatelessWidget {
  const _NavBackdrop();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fadeBase = isDark ? const Color(0xFF151216) : Colors.white;

    return IgnorePointer(
      child: RepaintBoundary(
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
                    fadeBase.withValues(alpha: 0.08),
                    fadeBase.withValues(alpha: 0.34),
                    fadeBase.withValues(alpha: 0.66),
                    fadeBase.withValues(alpha: isDark ? 0.86 : 0.82),
                  ],
                  stops: const [0.0, 0.22, 0.50, 0.78, 1.0],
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
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.index,
    required this.data,
    required this.selected,
    required this.animation,
    required this.slideController,
    required this.popController,
    required this.popTargetNotifier,
    required this.inactiveColor,
    required this.boxSize,
    required this.iconSize,
    required this.labelGap,
    required this.fontSize,
  });

  final int index;
  final _NavItemData data;
  final bool selected;
  final Listenable animation;
  final AnimationController slideController;
  final AnimationController popController;
  final ValueNotifier<int> popTargetNotifier;
  final Color inactiveColor;
  final double boxSize;
  final double iconSize;
  final double labelGap;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: true,
      selected: selected,
      label: data.label,
      child: SizedBox.expand(
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: animation,
            builder: (context, _) {
              final proximity =
                  (1.0 - (slideController.value - index).abs()).clamp(0.0, 1.0);
              final color =
                  Color.lerp(inactiveColor, AppColors.active, proximity) ??
                  (selected ? AppColors.active : inactiveColor);
              final isPopping = popTargetNotifier.value == index;
              final popScale = isPopping
                  ? 1.0 + 0.10 * math.sin(popController.value * math.pi)
                  : 1.0;

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Transform.scale(
                    scale: popScale,
                    child: SizedBox(
                      width: boxSize,
                      height: boxSize,
                      child: Center(
                        child: SvgPicture.asset(
                          data.asset,
                          width: iconSize,
                          height: iconSize,
                          colorFilter: ColorFilter.mode(
                            color,
                            BlendMode.srcIn,
                          ),
                        ),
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