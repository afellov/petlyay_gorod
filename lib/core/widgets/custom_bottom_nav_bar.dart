import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_motion.dart';
import 'package:walk_city/core/widgets/liquid_glass.dart';
import 'package:walk_city/core/widgets/nav_bar/nav_bar_backdrops.dart';
import 'package:walk_city/core/widgets/nav_bar/nav_bar_item.dart';

/// Provides the vertical and side clearance occupied by [CustomBottomNavBar]
/// so scrollable screens stop cleanly above the portrait bar or leave safe
/// breathing room in landscape vertical-rail mode.
class BottomNavClearance extends InheritedWidget {
  const BottomNavClearance({
    super.key,
    required this.pillTopFromBottom,
    this.leftRailClearance = 0.0,
    this.rightRailClearance = 0.0,
    super.child = const SizedBox.shrink(),
  });

  final double pillTopFromBottom;
  final double leftRailClearance;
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

  static double leftOf(BuildContext context) =>
      maybeOf(context)?.leftRailClearance ?? 0.0;

  static double rightOf(BuildContext context) =>
      maybeOf(context)?.rightRailClearance ?? 0.0;

  @override
  bool updateShouldNotify(BottomNavClearance oldWidget) =>
      pillTopFromBottom != oldWidget.pillTopFromBottom ||
      leftRailClearance != oldWidget.leftRailClearance ||
      rightRailClearance != oldWidget.rightRailClearance;
}

/// Плавно сдвигает контент экрана от левой или правой вертикальной панели
/// навигации в альбомной ориентации, оставляя фон и AppBar во всю ширину.
class SideRailInset extends StatelessWidget {
  const SideRailInset({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final left = BottomNavClearance.leftOf(context);
    final right = BottomNavClearance.rightOf(context);
    return AnimatedPadding(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.only(left: left, right: right),
      child: child,
    );
  }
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
  static const double kVerticalRailWidth = 66.0;
  static const double kLandscapeSideFade = 44.0;

  /// Remembers whether the landscape vertical rail is snapped to the right
  /// (default) or left screen edge across screen rebuilds and theme toggles.
  static final ValueNotifier<bool> dockOnRightNotifier =
      ValueNotifier<bool>(true);

  /// True on landscape screens (phones rotated sideways, tablets, foldables)
  /// where the nav bar switches to the vertical side rail.
  static bool isLandscapeDock(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return size.width > size.height && size.width >= 480.0;
  }

  static double barHeightFor(AppResponsive r) => r.y(64, min: 56, max: 72);
  static double bottomGapFor(AppResponsive r) => r.y(18, min: 12, max: 24);
  static double edgePaddingFor(AppResponsive r) =>
      r.screenWidth <= 500 ? r.x(16, min: 12, max: 24) : 16.0;

  static double clearanceHeight(
    BuildContext context,
    double systemBottomInset, {
    AppResponsive? r,
  }) {
    if (isLandscapeDock(context)) {
      return systemBottomInset + 16.0;
    }
    final resp = r ?? AppResponsive(context);
    return systemBottomInset + bottomGapFor(resp) + barHeightFor(resp);
  }

  static double sideRailWidth(BuildContext context) {
    if (!isLandscapeDock(context)) return 0.0;
    return kVerticalRailWidth + 24.0;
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

enum _RailDragAxis { none, vertical, horizontal }

class _CustomBottomNavBarState extends State<CustomBottomNavBar>
    with TickerProviderStateMixin {
  static const _items = <NavItemData>[
    NavItemData('Главная', 'assets/vectors/nav_home.svg'),
    NavItemData('Задания', 'assets/vectors/nav_tasks.svg'),
    NavItemData('Карта', 'assets/vectors/nav_map.svg'),
    NavItemData('Магазин', 'assets/vectors/nav_shop.svg'),
    NavItemData('Профиль', 'assets/vectors/nav_profile.svg'),
  ];

  static const SpringDescription _pillSpring = SpringDescription(
    mass: 1.0,
    stiffness: 360.0,
    damping: 26.0,
  );

  static const SpringDescription _dockSpring = SpringDescription(
    mass: 1.0,
    stiffness: 320.0,
    damping: 28.0,
  );

  late final AnimationController _slideController;
  late final AnimationController _dragSwellController;
  late final AnimationController _popController;
  late final AnimationController _dockFractionController;
  late final ValueNotifier<double> _overscrollNotifier;
  late final ValueNotifier<double> _dragStretchNotifier;
  late final ValueNotifier<int> _popTargetNotifier;

  int? _activePointer;
  Offset? _downLocalPos;
  Offset? _downGlobalPos;
  double _lastGlobalX = 0.0;
  double _lastPrimaryAxisCoord = 0.0;
  bool _hasDragged = false;
  _RailDragAxis _dragAxis = _RailDragAxis.none;
  int _lastHapticIndex = 0;
  bool _draggingDock = false;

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

    _dockFractionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
      value: CustomBottomNavBar.dockOnRightNotifier.value ? 1.0 : 0.0,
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

  void _snapDockToSide(bool onRight, {double velocity = 0.0}) {
    CustomBottomNavBar.dockOnRightNotifier.value = onRight;
    final target = onRight ? 1.0 : 0.0;
    final simulation = SpringSimulation(
      _dockSpring,
      _dockFractionController.value,
      target,
      velocity,
    );
    _dockFractionController.animateWith(simulation);
  }

  void _toggleDockSide() {
    HapticFeedback.selectionClick();
    _snapDockToSide(_dockFractionController.value < 0.5);
  }

  double _rubberBand(double over) {
    const limit = 0.48;
    return (over * limit) / (over.abs() + limit);
  }

  double _posFromCoord(double coord, double slotExtent, double outerInset) {
    final maxIdx = (_items.length - 1).toDouble();
    final raw = (coord - outerInset) / slotExtent - 0.5;
    if (raw < 0.0) return _rubberBand(raw);
    if (raw > maxIdx) return maxIdx + _rubberBand(raw - maxIdx);
    return raw;
  }

  void _onPointerDown(
    PointerDownEvent event, {
    required bool vertical,
  }) {
    if (_activePointer != null) return;
    _activePointer = event.pointer;
    _downLocalPos = event.localPosition;
    _downGlobalPos = event.position;
    _lastGlobalX = event.position.dx;
    _lastPrimaryAxisCoord = vertical
        ? event.localPosition.dy
        : event.localPosition.dx;
    _hasDragged = false;
    _dragAxis = _RailDragAxis.none;
    _slideController.stop();
    if (!vertical) {
      _dragSwellController.forward();
    }
  }

  void _onPointerMove(
    PointerMoveEvent event, {
    required bool vertical,
    required double slotExtent,
    required double outerInset,
    required double crossSpan,
    double dockTravel = 1.0,
  }) {
    if (event.pointer != _activePointer) return;

    if (!vertical) {
      final start = _downLocalPos;
      if (!_hasDragged && start != null) {
        if ((event.localPosition - start).distance > 6.0) {
          _hasDragged = true;
        } else {
          return;
        }
      }
      final dyOutside =
          event.localPosition.dy < -56.0 ||
          event.localPosition.dy > crossSpan + 56.0;
      if (dyOutside) {
        _finishPointer(
          event.pointer,
          vertical: false,
          slotExtent: slotExtent,
          outerInset: outerInset,
          cancelled: true,
        );
        return;
      }
      final dx = event.localPosition.dx - _lastPrimaryAxisCoord;
      _lastPrimaryAxisCoord = event.localPosition.dx;
      _scrubPill(event.localPosition.dx, dx, slotExtent, outerInset);
      return;
    }

    // В вертикальном режиме: горизонтальный свайп двигает саму панель к краям,
    // вертикальный свайп листает пункты меню.
    final gStart = _downGlobalPos;
    if (_dragAxis == _RailDragAxis.none && gStart != null) {
      final d = event.position - gStart;
      if (d.distance < 7.0) return;
      if (d.dx.abs() > d.dy.abs() * 1.25 && d.dx.abs() > 10.0) {
        _dragAxis = _RailDragAxis.horizontal;
        _hasDragged = true;
        _dockFractionController.stop();
        if (mounted) setState(() => _draggingDock = true);
      } else {
        _dragAxis = _RailDragAxis.vertical;
        _hasDragged = true;
        _dragSwellController.forward();
      }
    }

    if (_dragAxis == _RailDragAxis.horizontal) {
      final dx = event.position.dx - _lastGlobalX;
      _lastGlobalX = event.position.dx;
      final next =
          (_dockFractionController.value + dx / math.max(1.0, dockTravel))
              .clamp(0.0, 1.0);
      _dockFractionController.value = next;
      return;
    }

    final dxOutside =
        event.localPosition.dx < -56.0 ||
        event.localPosition.dx > crossSpan + 56.0;
    if (dxOutside) {
      _finishPointer(
        event.pointer,
        vertical: true,
        slotExtent: slotExtent,
        outerInset: outerInset,
        cancelled: true,
      );
      return;
    }

    final dy = event.localPosition.dy - _lastPrimaryAxisCoord;
    _lastPrimaryAxisCoord = event.localPosition.dy;
    _scrubPill(event.localPosition.dy, dy, slotExtent, outerInset);
  }

  void _scrubPill(
    double coord,
    double delta,
    double slotExtent,
    double outerInset,
  ) {
    final nextPos = _posFromCoord(coord, slotExtent, outerInset);
    _slideController.value = nextPos;

    final instantStretch = (delta.abs() / 14.0).clamp(0.0, 1.0);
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
    int pointer, {
    required bool vertical,
    required double slotExtent,
    required double outerInset,
    bool cancelled = false,
  }) {
    if (pointer != _activePointer) return;
    final wasDrag = _hasDragged;
    final axis = _dragAxis;
    final downPos = _downLocalPos;
    _activePointer = null;
    _downLocalPos = null;
    _downGlobalPos = null;
    _hasDragged = false;
    _dragAxis = _RailDragAxis.none;

    if (vertical && axis == _RailDragAxis.horizontal) {
      if (mounted) setState(() => _draggingDock = false);
      final snapRight = _dockFractionController.value >= 0.5;
      HapticFeedback.selectionClick();
      _snapDockToSide(snapRight);
      return;
    }

    final int targetIndex;
    if (cancelled) {
      targetIndex = _slideController.value.round().clamp(0, _items.length - 1);
    } else if (!wasDrag && downPos != null) {
      final coord = vertical ? downPos.dy : downPos.dx;
      targetIndex = ((coord - outerInset) / slotExtent).floor().clamp(
        0,
        _items.length - 1,
      );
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
    _dockFractionController.dispose();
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

    final islandFill = isDark
        ? const Color(0xFF1F1B20).withValues(alpha: 0.72)
        : Colors.white.withValues(alpha: 0.80);
    final inactiveColor = isDark
        ? const Color(0xFFE8E3E6)
        : const Color(0xFF4B4B4B);

    if (!isLandscape) {
      final bottomInset = mediaPadding.bottom;
      final barHeight = CustomBottomNavBar.barHeightFor(r);
      final bottomMargin = bottomInset + CustomBottomNavBar.bottomGapFor(r);
      final edgePadding = CustomBottomNavBar.edgePaddingFor(r);
      final leftSafe = mediaPadding.left + edgePadding;
      final rightSafe = mediaPadding.right + edgePadding;
      final topFadeExtra = r.y(CustomBottomNavBar.kTopBlurFadeExtra);
      final totalHeight = topFadeExtra + barHeight + bottomMargin;

      return SizedBox(
        height: totalHeight,
        child: Stack(
          children: [
            const Positioned.fill(child: NavBackdrop()),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  leftSafe,
                  topFadeExtra,
                  rightSafe,
                  bottomMargin,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: CustomBottomNavBar.kMaxBarWidth,
                  ),
                  child: SizedBox(
                    height: barHeight,
                    width: double.infinity,
                    child: _buildHorizontalPill(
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

    // Альбомная ориентация: вертикальная пилюля сбоку у правого/левого края,
    // сверху полукруглая дугообразная полосочка по контуру, сзади боковое размытие.
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenW = constraints.maxWidth;
        final availH = constraints.maxHeight;
        const railWidth = CustomBottomNavBar.kVerticalRailWidth;
        const edgeGap = 14.0;
        const handleZoneH = 20.0;

        final bottomMargin = math.max(8.0, mediaPadding.bottom + 8.0);
        final availRailH = math.max(210.0, availH - handleZoneH - bottomMargin - 10.0);
        final railHeight = availRailH.clamp(210.0, 344.0);
        final railTop = math.max(
          handleZoneH + 4.0,
          (availH - bottomMargin - railHeight) * 0.5 + handleZoneH * 0.35,
        );

        final leftSafe = mediaPadding.left + edgeGap;
        final rightSafe = mediaPadding.right + edgeGap;
        final minLeft = leftSafe;
        final maxLeft = math.max(minLeft, screenW - rightSafe - railWidth);
        final travel = math.max(1.0, maxLeft - minLeft);

        final arcHandle = GestureDetector(
          key: const ValueKey('nav_dock_handle'),
          behavior: HitTestBehavior.opaque,
          onTap: _toggleDockSide,
          onHorizontalDragStart: (_) {
            _dockFractionController.stop();
            setState(() => _draggingDock = true);
          },
          onHorizontalDragUpdate: (details) {
            final next =
                (_dockFractionController.value + details.delta.dx / travel)
                    .clamp(0.0, 1.0);
            _dockFractionController.value = next;
          },
          onHorizontalDragEnd: (details) {
            setState(() => _draggingDock = false);
            final vx = details.velocity.pixelsPerSecond.dx;
            final bool snapRight;
            if (vx.abs() > 220) {
              snapRight = vx > 0;
            } else {
              snapRight = _dockFractionController.value >= 0.5;
            }
            HapticFeedback.selectionClick();
            _snapDockToSide(snapRight, velocity: vx / travel);
          },
          onHorizontalDragCancel: () {
            setState(() => _draggingDock = false);
            _snapDockToSide(_dockFractionController.value >= 0.5);
          },
          child: SizedBox(
            width: railWidth + 24.0,
            height: 28.0,
            child: CustomPaint(
              painter: ArcDragHandlePainter(
                railWidth: railWidth,
                color: _draggingDock
                    ? AppNavColors.active
                    : (isDark
                          ? Colors.white.withValues(alpha: 0.48)
                          : Colors.black.withValues(alpha: 0.30)),
                shadowColor: isDark
                    ? Colors.black.withValues(alpha: 0.45)
                    : Colors.white.withValues(alpha: 0.70),
                active: _draggingDock,
              ),
            ),
          ),
        );

        final railPill = SizedBox(
          width: railWidth,
          height: railHeight,
          child: _buildVerticalPill(
            r: r,
            islandFill: islandFill,
            inactiveColor: inactiveColor,
            dockTravel: travel,
          ),
        );

        return AnimatedBuilder(
          animation: _dockFractionController,
          builder: (context, _) {
            final frac = _dockFractionController.value.clamp(0.0, 1.0);
            final railLeft = minLeft + travel * frac;
            final railRight = railLeft + railWidth;
            final isSettled =
                !_draggingDock && (frac <= 0.02 || frac >= 0.98);
            const settleFadeExt = 84.0;
            final bdLeft = frac >= 0.5
                ? math.max(0.0, railLeft - settleFadeExt)
                : 0.0;
            final bdRight = frac >= 0.5
                ? screenW
                : math.min(screenW, railRight + settleFadeExt);
            final bdWidth = math.max(0.0, bdRight - bdLeft);

            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: bdLeft,
                  top: 0,
                  width: bdWidth,
                  bottom: 0,
                  child: AnimatedOpacity(
                    opacity: isSettled ? 1.0 : 0.0,
                    duration: isSettled ? AppMotion.expand : AppMotion.quick,
                    curve: AppMotion.standard,
                    child: SideRailBackdrop(dockFraction: frac),
                  ),
                ),
                Positioned(
                  left: railLeft,
                  top: railTop,
                  child: railPill,
                ),
                Positioned(
                  left: railLeft - 12.0,
                  top: railTop - 13.0,
                  child: arcHandle,
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildHorizontalPill({
    required AppResponsive r,
    required Color islandFill,
    required Color inactiveColor,
  }) {
    final pillRadius = BorderRadius.circular(r.s(35));
    final staticActivePill = DecoratedBox(
      decoration: BoxDecoration(
        color: AppNavColors.active.withValues(alpha: 0.20),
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

        final glassIsland = Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (e) => _onPointerDown(e, vertical: false),
          onPointerMove: (e) => _onPointerMove(
            e,
            vertical: false,
            slotExtent: slotWidth,
            outerInset: outerInset,
            crossSpan: constraints.maxHeight,
          ),
          onPointerUp: (e) => _finishPointer(
            e.pointer,
            vertical: false,
            slotExtent: slotWidth,
            outerInset: outerInset,
          ),
          onPointerCancel: (e) => _finishPointer(
            e.pointer,
            vertical: false,
            slotExtent: slotWidth,
            outerInset: outerInset,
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
              frostBlur: 10.0,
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
                        vertical: false,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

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

  Widget _buildVerticalPill({
    required AppResponsive r,
    required Color islandFill,
    required Color inactiveColor,
    required double dockTravel,
  }) {
    final pillRadius = BorderRadius.circular(35.0);
    final staticActivePill = DecoratedBox(
      decoration: BoxDecoration(
        color: AppNavColors.active.withValues(alpha: 0.20),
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
        const outerInsetY = 4.0;
        const pillInsetX = 3.0;
        final trackHeight = constraints.maxHeight - outerInsetY * 2;
        final slotHeight = trackHeight / _items.length;
        final basePillWidth = constraints.maxWidth - pillInsetX * 2;

        final glassIsland = Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (e) => _onPointerDown(e, vertical: true),
          onPointerMove: (e) => _onPointerMove(
            e,
            vertical: true,
            slotExtent: slotHeight,
            outerInset: outerInsetY,
            crossSpan: constraints.maxWidth,
            dockTravel: dockTravel,
          ),
          onPointerUp: (e) => _finishPointer(
            e.pointer,
            vertical: true,
            slotExtent: slotHeight,
            outerInset: outerInsetY,
          ),
          onPointerCancel: (e) => _finishPointer(
            e.pointer,
            vertical: true,
            slotExtent: slotHeight,
            outerInset: outerInsetY,
            cancelled: true,
          ),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragStart: (_) {},
            onVerticalDragUpdate: (_) {},
            onVerticalDragEnd: (_) {},
            onHorizontalDragStart: (_) {},
            onHorizontalDragUpdate: (_) {},
            onHorizontalDragEnd: (_) {},
            child: LiquidGlass(
              borderRadius: BorderRadius.circular(50.0),
              fillColor: islandFill,
              frostBlur: 10.0,
              refraction: true,
              boxShadow: const [
                BoxShadow(
                  color: Color(0x28000000),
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

                              final stretchY =
                                  (1.0 +
                                          0.08 * swell +
                                          0.16 *
                                              math.max(velFactor, dragStretch))
                                      .clamp(1.0, 1.24);
                              final stretchX =
                                  (1.0 +
                                          0.04 * swell -
                                          0.05 *
                                              math.max(velFactor, dragStretch))
                                      .clamp(0.93, 1.05);

                              final pillHeight = slotHeight * stretchY;
                              final pillWidth = basePillWidth * stretchX;

                              final rawCenter =
                                  outerInsetY + (pos + 0.5) * slotHeight;
                              final center = rawCenter.clamp(
                                outerInsetY + pillHeight * 0.5,
                                constraints.maxHeight -
                                    outerInsetY -
                                    pillHeight * 0.5,
                              );
                              final pillTop = center - pillHeight * 0.5;
                              final pillLeft =
                                  (constraints.maxWidth - pillWidth) * 0.5;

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
                    padding: const EdgeInsets.symmetric(vertical: outerInsetY),
                    child: Column(
                      children: _buildNavChildren(
                        r: r,
                        inactiveColor: inactiveColor,
                        vertical: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        return AnimatedBuilder(
          animation: _overscrollNotifier,
          child: glassIsland,
          builder: (context, child) {
            final over = _overscrollNotifier.value;
            if (over == 0.0) return child!;
            final shiftY = (over * 18.0).clamp(-14.0, 14.0);
            final scaleY = 1.0 + (over.abs() * 0.06).clamp(0.0, 0.04);
            final scaleX = 1.0 - (over.abs() * 0.03).clamp(0.0, 0.02);
            return Transform.translate(
              offset: Offset(0, shiftY),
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
    required bool vertical,
  }) {
    final itemAnimation = Listenable.merge([
      _slideController,
      _popController,
      _popTargetNotifier,
    ]);

    return [
      for (var index = 0; index < _items.length; index++)
        Expanded(
          child: NavItem(
            index: index,
            data: _items[index],
            selected: widget.currentIndex == index,
            animation: itemAnimation,
            slideController: _slideController,
            popController: _popController,
            popTargetNotifier: _popTargetNotifier,
            inactiveColor: inactiveColor,
            boxSize: vertical ? 22.0 : r.s(26, min: 21, max: 30),
            iconSize: vertical ? 19.0 : r.s(20, min: 17, max: 24),
            labelGap: vertical ? 2.0 : r.y(2, min: 1.5, max: 3),
            fontSize: vertical ? 8.8 : r.f(10, min: 8.5, max: 12),
          ),
        ),
    ];
  }
}
