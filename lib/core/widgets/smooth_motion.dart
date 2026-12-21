import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:walk_city/core/theme/app_motion.dart';

/// Smooth deceleration curve for responsive UI transitions (180–260 ms).
const kFluidCurve = AppMotion.enter;

/// Fast-out, slow-in transition curve.
const kFigmaSmoothCurve = AppMotion.standard;

/// Smooth elastic-edge scroll physics with a gentle overscroll limit.
/// Never hits a hard wall or steals scroll momentum on mobile touchscreens.
class CappedBouncingScrollPhysics extends BouncingScrollPhysics {
  const CappedBouncingScrollPhysics({
    this.maxOverscroll = 56.0,
    super.parent,
  });

  final double maxOverscroll;

  @override
  CappedBouncingScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return CappedBouncingScrollPhysics(
      maxOverscroll: maxOverscroll,
      parent: buildParent(ancestor),
    );
  }

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    if (!position.outOfRange) {
      return offset;
    }
    final overscrollPastStart = math.max(
      position.minScrollExtent - position.pixels,
      0.0,
    );
    final overscrollPastEnd = math.max(
      position.pixels - position.maxScrollExtent,
      0.0,
    );
    final overscrollPast = math.max(overscrollPastStart, overscrollPastEnd);
    final easing = (overscrollPastStart > 0.0 && offset < 0.0) ||
        (overscrollPastEnd > 0.0 && offset > 0.0);

    if (easing) {
      return offset;
    }
    // Smooth asymptotic resistance: approaches maxOverscroll without locking up.
    final ratio = (overscrollPast / maxOverscroll).clamp(0.0, 1.0);
    final friction = (1.0 - ratio) * (1.0 - ratio) * 0.45;
    return offset * friction;
  }
}

/// Natural clamped scroll physics with wave overscroll indicator & mascot
/// interactions (replaces bouncing off the screen edges).
class FluidScrollBehavior extends ScrollBehavior {
  const FluidScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const <PointerDeviceKind>{
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const ClampingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      );

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    if (details.direction != AxisDirection.down &&
        details.direction != AxisDirection.up) {
      return child;
    }
    return CatWaveOverscrollShell(child: child);
  }
}

/// Перехватывает скролл и натяжение у границ, слегка деформируя и растягивая
/// элементы списка без ухода в пустоту и без посторонних наложений.
class CatWaveOverscrollShell extends StatefulWidget {
  const CatWaveOverscrollShell({
    super.key,
    required this.child,
    this.onRefresh,
  });

  final Widget child;
  final Future<void> Function()? onRefresh;

  @override
  State<CatWaveOverscrollShell> createState() => _CatWaveOverscrollShellState();
}

class _StretchState {
  const _StretchState({
    this.topPull = 0.0,
    this.bottomPull = 0.0,
  });

  final double topPull;
  final double bottomPull;
}

class _CatWaveOverscrollShellState extends State<CatWaveOverscrollShell>
    with SingleTickerProviderStateMixin {
  static const double _maxPull = 110.0;

  late final AnimationController _releaseController;
  late final ValueNotifier<_StretchState> _stretchNotifier;
  double _topPull = 0.0;
  double _bottomPull = 0.0;
  double _releaseStartTop = 0.0;
  double _releaseStartBottom = 0.0;
  Timer? _decayTimer;

  @override
  void initState() {
    super.initState();
    _stretchNotifier = ValueNotifier<_StretchState>(const _StretchState());

    _releaseController = AnimationController(
      vsync: this,
      duration: AppMotion.expand,
    )..addListener(() {
        final t = AppMotion.enter.transform(_releaseController.value);
        _topPull = _releaseStartTop * (1.0 - t);
        _bottomPull = _releaseStartBottom * (1.0 - t);
        _emitStretch();
      });
  }

  void _emitStretch() {
    if (!mounted) return;
    _stretchNotifier.value = _StretchState(
      topPull: _topPull,
      bottomPull: _bottomPull,
    );
  }

  @override
  void dispose() {
    _decayTimer?.cancel();
    _releaseController.dispose();
    _stretchNotifier.dispose();
    super.dispose();
  }

  void _scheduleDecay() {
    _decayTimer?.cancel();
    _decayTimer = Timer(const Duration(milliseconds: 90), () {
      if (mounted && (_topPull > 0.5 || _bottomPull > 0.5)) {
        _handlePointerRelease();
      }
    });
  }

  void _handlePointerRelease() {
    _decayTimer?.cancel();
    if (_topPull > 0.0 || _bottomPull > 0.0) {
      _releaseStartTop = _topPull;
      _releaseStartBottom = _bottomPull;
      _releaseController.forward(from: 0.0);
    }
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0) return false;

    if (notification is OverscrollNotification) {
      _decayTimer?.cancel();
      _releaseController.stop();
      if (notification.overscroll < 0) {
        final delta = -notification.overscroll * 0.52;
        _topPull = (_topPull + delta).clamp(0.0, _maxPull);
        _bottomPull = 0.0;
        _emitStretch();
      } else if (notification.overscroll > 0) {
        final delta = notification.overscroll * 0.52;
        _bottomPull = (_bottomPull + delta).clamp(0.0, _maxPull);
        _topPull = 0.0;
        _emitStretch();
      }

      if (notification.dragDetails == null) {
        _scheduleDecay();
      }
    } else if (notification is ScrollUpdateNotification) {
      // Keep in-bounds scrolling 100% pass-through (zero Transform invalidation).
      if (_topPull > 0 || _bottomPull > 0) {
        final absDelta = (notification.scrollDelta ?? 0.0).abs();
        _topPull = math.max(0.0, _topPull - absDelta * 0.8);
        _bottomPull = math.max(0.0, _bottomPull - absDelta * 0.8);
        _emitStretch();
      }
    } else if (notification is ScrollEndNotification) {
      _handlePointerRelease();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final cachedChild = RepaintBoundary(child: widget.child);

    return Listener(
      onPointerUp: (_) => _handlePointerRelease(),
      onPointerCancel: (_) => _handlePointerRelease(),
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScrollNotification,
        child: ValueListenableBuilder<_StretchState>(
          valueListenable: _stretchNotifier,
          child: cachedChild,
          builder: (context, state, child) {
            final topProgress = (state.topPull / _maxPull).clamp(0.0, 1.0);
            final bottomProgress = (state.bottomPull / _maxPull).clamp(
              0.0,
              1.0,
            );
            final edgeStretch = math.max(topProgress, bottomProgress);
            if (edgeStretch <= 0.002) {
              return child!;
            }

            final scaleY = 1.0 + edgeStretch * 0.022;
            final scaleX = 1.0 - edgeStretch * 0.006;
            final stretchAlignment = topProgress > 0.005
                ? Alignment.topCenter
                : Alignment.bottomCenter;

            return ClipRect(
              child: Transform(
                alignment: stretchAlignment,
                transform: Matrix4.diagonal3Values(scaleX, scaleY, 1.0),
                child: child,
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Instant, zero-delay tactile press wrapper that cancels cleanly if the user
/// begins dragging a scrollable parent.
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.975,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _scale;
  Offset? _downPos;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.pressDown,
      reverseDuration: AppMotion.pressRelease,
    );
    _updateTween();
  }

  @override
  void didUpdateWidget(covariant PressScale oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pressedScale != widget.pressedScale) {
      _updateTween();
    }
  }

  void _updateTween() {
    _scale = Tween<double>(begin: 1.0, end: widget.pressedScale).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeOutCubic,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildAnimated(Widget child) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: widget.onTap != null
          ? (e) {
              _downPos = e.position;
              _controller.forward();
            }
          : null,
      onPointerMove: widget.onTap != null
          ? (e) {
              final start = _downPos;
              if (start != null && (e.position - start).distanceSquared > 64) {
                _downPos = null;
                _controller.reverse();
              }
            }
          : null,
      onPointerUp: widget.onTap != null
          ? (_) {
              _downPos = null;
              _controller.reverse();
            }
          : null,
      onPointerCancel: widget.onTap != null
          ? (_) {
              _downPos = null;
              _controller.reverse();
            }
          : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: ScaleTransition(scale: _scale, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _buildAnimated(widget.child);
}

/// Smoothly expands or collapses a single optional subtree WITHOUT slicing
/// card shadows at rest or shearing content mid-collapse.
class FluidCollapsible extends StatefulWidget {
  const FluidCollapsible({
    super.key,
    required this.visible,
    required this.child,
    this.duration = AppMotion.expand,
    this.reverseDuration = AppMotion.collapse,
    this.alignment = Alignment.topCenter,
    this.slideOffset = Offset.zero,
  });

  final bool visible;
  final Widget child;
  final Duration duration;
  final Duration reverseDuration;
  final AlignmentGeometry alignment;
  final Offset slideOffset;

  @override
  State<FluidCollapsible> createState() => _FluidCollapsibleState();
}

class _FluidCollapsibleState extends State<FluidCollapsible>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _sizeFactor;
  late final Animation<double> _opacity;
  Widget? _retainedChild;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      reverseDuration: widget.reverseDuration,
      value: widget.visible ? 1.0 : 0.0,
    )..addStatusListener(_onStatus);

    _sizeFactor = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.92, curve: AppMotion.enter),
      reverseCurve: const Interval(0.0, 0.78, curve: Cubic(0.35, 0.0, 0.20, 1.0)),
    );
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.20, 0.86, curve: Curves.easeOutCubic),
      // When reversing (1.0 -> 0.0), dissolve content BEFORE size collapses.
      reverseCurve: const Interval(0.52, 1.0, curve: Curves.easeInCubic),
    );
    if (widget.visible) {
      _retainedChild = widget.child;
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && !widget.visible && mounted) {
      setState(() => _retainedChild = null);
    } else if (status == AnimationStatus.completed && mounted) {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(covariant FluidCollapsible oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible) {
      _retainedChild = widget.child;
      if (!oldWidget.visible || _controller.status == AnimationStatus.reverse) {
        _controller.forward();
      }
    } else if (oldWidget.visible ||
        _controller.status == AnimationStatus.forward) {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_onStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = _retainedChild;
    if (content == null) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: _controller,
      child: FadeTransition(opacity: _opacity, child: content),
      builder: (context, child) {
        final t = _sizeFactor.value.clamp(0.0, 1.0);
        final settledOpen =
            widget.visible && !_controller.isAnimating && t >= 0.999;
        if (settledOpen) {
          return child!;
        }
        final dx = widget.slideOffset.dx * (1.0 - t);
        final dy = widget.slideOffset.dy * (1.0 - t);
        final shifted = (dx == 0.0 && dy == 0.0)
            ? child!
            : Transform.translate(offset: Offset(dx, dy), child: child);

        return ClipRect(
          clipper: const _HorizontalBleedClipper(bleed: 14.0),
          child: Align(
            alignment: widget.alignment,
            heightFactor: t,
            child: shifted,
          ),
        );
      },
    );
  }
}

class _HorizontalBleedClipper extends CustomClipper<Rect> {
  const _HorizontalBleedClipper({this.bleed = 14.0});

  final double bleed;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
        -bleed,
        -2.0,
        size.width + bleed,
        size.height + 2.0,
      );

  @override
  bool shouldReclip(_HorizontalBleedClipper oldClipper) =>
      oldClipper.bleed != bleed;
}

/// Keeps HUDs, floating docks, banners, and popovers mounted while animating out
/// so elements never pop out abruptly on state changes.
class FluidPresence extends StatefulWidget {
  const FluidPresence({
    super.key,
    required this.visible,
    required this.child,
    this.slideOffset = const Offset(0, 14.0),
    this.scaleBegin = 0.94,
    this.duration = AppMotion.overlayIn,
    this.reverseDuration = AppMotion.overlayOut,
  });

  final bool visible;
  final Widget child;
  final Offset slideOffset;
  final double scaleBegin;
  final Duration duration;
  final Duration reverseDuration;

  @override
  State<FluidPresence> createState() => _FluidPresenceState();
}

class _FluidPresenceState extends State<FluidPresence>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _motion;
  late final Animation<double> _opacity;
  Widget? _retainedChild;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      reverseDuration: widget.reverseDuration,
      value: widget.visible ? 1.0 : 0.0,
    )..addStatusListener(_onStatus);

    _motion = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.enter,
      reverseCurve: AppMotion.exit,
    );
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.72, curve: Curves.easeOut),
      reverseCurve: const Interval(0.0, 0.85, curve: Curves.easeOut),
    );
    if (widget.visible) {
      _retainedChild = widget.child;
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && !widget.visible && mounted) {
      setState(() => _retainedChild = null);
    }
  }

  @override
  void didUpdateWidget(covariant FluidPresence oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible) {
      _retainedChild = widget.child;
      if (!oldWidget.visible) {
        _controller.forward();
      }
    } else if (oldWidget.visible) {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_onStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = _retainedChild;
    if (content == null) return const SizedBox.shrink();

    return IgnorePointer(
      ignoring: !widget.visible,
      child: AnimatedBuilder(
        animation: _controller,
        child: FadeTransition(opacity: _opacity, child: content),
        builder: (context, child) {
          final t = _motion.value;
          final dx = widget.slideOffset.dx * (1.0 - t);
          final dy = widget.slideOffset.dy * (1.0 - t);
          final scale = ui.lerpDouble(widget.scaleBegin, 1.0, t)!;
          return Transform.translate(
            offset: Offset(dx, dy),
            child: Transform.scale(scale: scale, child: child),
          );
        },
      ),
    );
  }
}

/// Non-overlapping screen-arrival switcher for segmented tabs & category filters.
class SharedAxisSwitcher extends StatefulWidget {
  const SharedAxisSwitcher({
    super.key,
    required this.axisIndex,
    required this.child,
    this.duration = AppMotion.tabSwitch,
  });

  final int axisIndex;
  final Widget child;
  final Duration duration;

  @override
  State<SharedAxisSwitcher> createState() => _SharedAxisSwitcherState();
}

class _SharedAxisSwitcherState extends State<SharedAxisSwitcher>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Widget? _outgoingChild;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: 1.0,
    )..addStatusListener(_onStatus);
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed &&
        _outgoingChild != null &&
        mounted) {
      setState(() => _outgoingChild = null);
    }
  }

  @override
  void didUpdateWidget(covariant SharedAxisSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.axisIndex != widget.axisIndex ||
        oldWidget.child.key != widget.child.key) {
      _outgoingChild = oldWidget.child;
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_onStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: widget.duration,
      curve: AppMotion.emphasized,
      alignment: Alignment.topCenter,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value.clamp(0.0, 1.0);
          final settled = !_controller.isAnimating && t >= 0.995;
          final outgoing = _outgoingChild;

          if (settled || outgoing == null) {
            return widget.child;
          }

          final exitT = (t / 0.72).clamp(0.0, 1.0);
          final exitAlpha =
              (1.0 - Curves.easeOutCubic.transform(exitT)).clamp(0.0, 1.0);
          final enterT = Curves.easeOutCubic.transform((t / 0.90).clamp(0.0, 1.0));
          final enterAlpha = enterT.clamp(0.0, 1.0);
          final enterDy = 8.0 * (1.0 - enterT);

          return Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              if (exitAlpha > 0.002)
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: IgnorePointer(
                    child: FadeTransition(
                      opacity: AlwaysStoppedAnimation<double>(exitAlpha),
                      child: outgoing,
                    ),
                  ),
                ),
              Transform.translate(
                offset: Offset(0.0, enterDy),
                child: FadeTransition(
                  opacity: AlwaysStoppedAnimation<double>(enterAlpha),
                  child: widget.child,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Synchronized expand/collapse switcher that lays out both states at full
/// width on a single timeline so neither expands jerkily nor squishes text
/// when collapsing.
class SmoothExpandSwitcher extends StatefulWidget {
  const SmoothExpandSwitcher({
    super.key,
    required this.expanded,
    required this.collapsedChild,
    required this.expandedChild,
    this.duration = AppMotion.expand,
    this.reverseDuration = AppMotion.collapse,
  });

  final bool expanded;
  final Widget collapsedChild;
  final Widget expandedChild;
  final Duration duration;
  final Duration reverseDuration;

  @override
  State<SmoothExpandSwitcher> createState() => _SmoothExpandSwitcherState();
}

class _SmoothExpandSwitcherState extends State<SmoothExpandSwitcher>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late bool _expanding;

  @override
  void initState() {
    super.initState();
    _expanding = widget.expanded;
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      reverseDuration: widget.reverseDuration,
      value: widget.expanded ? 1.0 : 0.0,
    )..addStatusListener((status) {
        if ((status == AnimationStatus.completed ||
                status == AnimationStatus.dismissed) &&
            mounted) {
          setState(() {});
        }
      });
  }

  @override
  void didUpdateWidget(covariant SmoothExpandSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expanded != widget.expanded) {
      _expanding = widget.expanded;
      if (widget.expanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value.clamp(0.0, 1.0);
          final settledCollapsed = !_controller.isAnimating && t <= 0.001;
          final settledExpanded = !_controller.isAnimating && t >= 0.999;

          if (settledCollapsed) return widget.collapsedChild;
          if (settledExpanded) return widget.expandedChild;

          final double heightT;
          final double collapsedAlpha;
          final double expandedAlpha;
          final double collapsedDy;
          final double expandedDy;

          if (_expanding) {
            heightT = Curves.easeOutCubic.transform(
              ((t - 0.04) / 0.96).clamp(0.0, 1.0),
            );
            final outT = (t / 0.24).clamp(0.0, 1.0);
            collapsedAlpha = (1.0 - Curves.easeOut.transform(outT)).clamp(0.0, 1.0);
            collapsedDy = -4.0 * outT;

            final inFadeT = ((t - 0.18) / 0.62).clamp(0.0, 1.0);
            expandedAlpha = Curves.easeOutCubic.transform(inFadeT).clamp(0.0, 1.0);
            final inMoveT = AppMotion.enter.transform(
              ((t - 0.08) / 0.92).clamp(0.0, 1.0),
            );
            expandedDy = 10.0 * (1.0 - inMoveT);
          } else {
            // u progresses from 0.0 (fully expanded) to 1.0 (fully collapsed).
            final u = 1.0 - t;
            // Dissolve expanded details cleanly before shrinking across paragraphs,
            // while bringing collapsed summary in smoothly so the card never goes blank.
            final outT = (u / 0.44).clamp(0.0, 1.0);
            expandedAlpha = (1.0 - Curves.easeOutCubic.transform(outT)).clamp(0.0, 1.0);
            expandedDy = -4.0 * Curves.easeOut.transform(outT);

            final collapseCurveT = ((u - 0.04) / 0.92).clamp(0.0, 1.0);
            heightT = (1.0 - Curves.easeInOutCubic.transform(collapseCurveT))
                .clamp(0.0, 1.0);

            final inT = ((u - 0.28) / 0.56).clamp(0.0, 1.0);
            final easedIn = Curves.easeOutCubic.transform(inT);
            collapsedAlpha = easedIn.clamp(0.0, 1.0);
            collapsedDy = 4.0 * (1.0 - easedIn);
          }

          return _MorphExpandBox(
            heightProgress: heightT,
            expandedActive: widget.expanded,
            collapsedChild: IgnorePointer(
              ignoring: widget.expanded || collapsedAlpha < 0.05,
              child: Transform.translate(
                offset: Offset(0, collapsedDy),
                child: FadeTransition(
                  opacity: AlwaysStoppedAnimation<double>(collapsedAlpha),
                  child: widget.collapsedChild,
                ),
              ),
            ),
            expandedChild: IgnorePointer(
              ignoring: !widget.expanded || expandedAlpha < 0.05,
              child: Transform.translate(
                offset: Offset(0, expandedDy),
                child: FadeTransition(
                  opacity: AlwaysStoppedAnimation<double>(expandedAlpha),
                  child: widget.expandedChild,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MorphExpandBox extends MultiChildRenderObjectWidget {
  _MorphExpandBox({
    required this.heightProgress,
    required this.expandedActive,
    required Widget collapsedChild,
    required Widget expandedChild,
  }) : super(children: [collapsedChild, expandedChild]);

  final double heightProgress;
  final bool expandedActive;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMorphExpandBox(
        heightProgress: heightProgress,
        expandedActive: expandedActive,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderMorphExpandBox renderObject,
  ) {
    renderObject
      ..heightProgress = heightProgress
      ..expandedActive = expandedActive;
  }
}

class _MorphParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderMorphExpandBox extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _MorphParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _MorphParentData> {
  _RenderMorphExpandBox({
    required double heightProgress,
    required bool expandedActive,
  })  : _heightProgress = heightProgress,
        _expandedActive = expandedActive;

  double _heightProgress;
  set heightProgress(double value) {
    if (_heightProgress == value) return;
    _heightProgress = value;
    markNeedsLayout();
  }

  bool _expandedActive;
  set expandedActive(bool value) {
    if (_expandedActive == value) return;
    _expandedActive = value;
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _MorphParentData) {
      child.parentData = _MorphParentData();
    }
  }

  @override
  void performLayout() {
    final collapsed = firstChild!;
    final expanded = childAfter(collapsed)!;
    final childConstraints = constraints.copyWith(
      minHeight: 0.0,
      maxHeight: double.infinity,
    );
    collapsed.layout(childConstraints, parentUsesSize: true);
    expanded.layout(childConstraints, parentUsesSize: true);

    (collapsed.parentData as _MorphParentData).offset = Offset.zero;
    (expanded.parentData as _MorphParentData).offset = Offset.zero;

    final h0 = collapsed.size.height;
    final h1 = expanded.size.height;
    final w = math.max(collapsed.size.width, expanded.size.width);
    final h = ui.lerpDouble(h0, h1, _heightProgress) ?? h0;
    size = constraints.constrain(Size(w, h));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final active = _expandedActive ? lastChild : firstChild;
    if (active == null) return false;
    final parentData = active.parentData as _MorphParentData;
    return result.addWithPaintOffset(
      offset: parentData.offset,
      position: position,
      hitTest: (result, transformed) =>
          active.hitTest(result, position: transformed),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final clipRect = Rect.fromLTRB(
      -12.0,
      -4.0,
      size.width + 12.0,
      size.height + 6.0,
    );
    context.pushClipRect(
      needsCompositing,
      offset,
      clipRect,
      (context, offset) => defaultPaint(context, offset),
    );
  }
}

/// Telegram-style subtle slide + fade transition for Navigator routes.
/// Underlying route remains 100% opaque so luminance never flashes.
class FluidPageTransitionsBuilder extends PageTransitionsBuilder {
  const FluidPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final enterCurved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    final exitCurved = CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    final enterSlide = Tween<Offset>(
      begin: const Offset(0.08, 0.0),
      end: Offset.zero,
    ).animate(enterCurved);

    final secondarySlide = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-0.04, 0.0),
    ).animate(exitCurved);

    return SlideTransition(
      position: secondarySlide,
      child: SlideTransition(
        position: enterSlide,
        child: FadeTransition(opacity: enterCurved, child: child),
      ),
    );
  }
}

/// Keeps bottom-bar tabs mounted in fixed Stack order and transitions without
/// any luminance flash or overlapping full-screen horizontal push.
class FluidTabStack extends StatefulWidget {
  const FluidTabStack({
    super.key,
    required this.index,
    required this.children,
    this.duration = AppMotion.tabSwitch,
  });

  final int index;
  final List<Widget> children;
  final Duration duration;

  @override
  State<FluidTabStack> createState() => _FluidTabStackState();
}

class _FluidTabStackState extends State<FluidTabStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late int _prevIndex;
  late int _targetIndex;
  late List<GlobalKey> _slotKeys;

  @override
  void initState() {
    super.initState();
    _prevIndex = widget.index;
    _targetIndex = widget.index;
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: 1.0,
    );
    _slotKeys = List<GlobalKey>.generate(
      widget.children.length,
      (_) => GlobalKey(),
    );
  }

  @override
  void didUpdateWidget(covariant FluidTabStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.children.length != _slotKeys.length) {
      _slotKeys = List<GlobalKey>.generate(
        widget.children.length,
        (i) => i < _slotKeys.length ? _slotKeys[i] : GlobalKey(),
      );
    }
    if (oldWidget.index != widget.index && widget.index != _targetIndex) {
      final settledPrev = _controller.value >= 0.45 ? _targetIndex : _prevIndex;
      _prevIndex = settledPrev == widget.index ? oldWidget.index : settledPrev;
      _targetIndex = widget.index;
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
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value.clamp(0.0, 1.0);
        final isSettled = (1.0 - t).abs() < 0.002 && !_controller.isAnimating;
        final topAnimatedIndex = math.max(_prevIndex, _targetIndex);

        return Stack(
          fit: StackFit.expand,
          children: [
            for (var i = 0; i < widget.children.length; i++)
              _TabSlot(
                key: ValueKey<int>(i),
                active: i == _targetIndex,
                outgoing:
                    !isSettled && i == _prevIndex && _prevIndex != _targetIndex,
                isTopLayer: i == topAnimatedIndex,
                progress: t,
                isSettled: isSettled,
                child: RepaintBoundary(
                  key: _slotKeys[i],
                  child: widget.children[i],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _TabSlot extends StatelessWidget {
  const _TabSlot({
    super.key,
    required this.active,
    required this.outgoing,
    required this.isTopLayer,
    required this.progress,
    required this.isSettled,
    required this.child,
  });

  final bool active;
  final bool outgoing;
  final bool isTopLayer;
  final double progress;
  final bool isSettled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final visible = isSettled ? active : (active || outgoing);
    final animateTopLayer = !isSettled && visible && isTopLayer;

    Widget slotBody = child;
    if (animateTopLayer) {
      final eased = Curves.easeOutCubic.transform(progress);
      // Lower layer stays 100% opaque underneath -> zero blank strobe flash.
      // Only the upper Stack layer fades/glides in or out.
      final opacity = active ? eased : (1.0 - eased);
      final dy = active ? 10.0 * (1.0 - eased) : 8.0 * eased;
      slotBody = Transform.translate(
        offset: Offset(0.0, dy),
        child: FadeTransition(
          opacity: AlwaysStoppedAnimation<double>(opacity.clamp(0.0, 1.0)),
          child: child,
        ),
      );
    }

    return Offstage(
      offstage: !visible,
      child: TickerMode(
        enabled: visible && active,
        child: IgnorePointer(
          ignoring: !active,
          child: slotBody,
        ),
      ),
    );
  }
}

/// Telegram-style overlay transition with subtle directional glide + fade over
/// a 100% opaque underlying screen (zero white/dark flash).
class FluidOverlaySwitcher extends StatefulWidget {
  const FluidOverlaySwitcher({
    super.key,
    required this.child,
    this.depths = const <Key, int>{},
    this.duration = AppMotion.overlayIn,
  });

  final Widget child;
  final Map<Key, int> depths;
  final Duration duration;

  @override
  State<FluidOverlaySwitcher> createState() => _FluidOverlaySwitcherState();
}

class _FluidOverlaySwitcherState extends State<FluidOverlaySwitcher>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Widget? _underChild;
  Widget? _topChild;
  bool _isPop = false;

  static int _depthFor(Widget node, Map<Key, int> depths) {
    final key = node.key;
    if (key == const ValueKey('overlay_none')) return 0;
    if (key != null && depths.containsKey(key)) return depths[key]!;
    return 1;
  }

  static bool _isNone(Widget? node) =>
      node == null || node.key == const ValueKey('overlay_none');

  @override
  void initState() {
    super.initState();
    _topChild = widget.child;
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: 1.0,
    )..addStatusListener(_onStatus);
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      setState(() {
        _underChild = null;
        _topChild = widget.child;
      });
    }
  }

  @override
  void didUpdateWidget(covariant FluidOverlaySwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.child.key == widget.child.key) {
      if (_controller.isAnimating && _isPop) {
        if (!_isNone(_topChild) &&
            !_isNone(widget.child) &&
            _topChild!.key == widget.child.key) {
          _topChild = widget.child;
        }
      } else {
        _topChild = widget.child;
      }
      return;
    }

    final oldDepth = _depthFor(oldWidget.child, widget.depths);
    final newDepth = _depthFor(widget.child, widget.depths);
    _isPop = newDepth < oldDepth;

    if (_isPop) {
      _underChild = widget.child;
      _topChild = oldWidget.child;
    } else {
      _underChild = oldWidget.child;
      _topChild = widget.child;
    }

    _controller.duration =
        _isPop ? AppMotion.overlayOut : widget.duration;
    _controller.forward(from: 0.0);
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_onStatus);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value.clamp(0.0, 1.0);
        final settled = !_controller.isAnimating && t >= 0.995;

        if (settled) {
          if (_isNone(widget.child)) return widget.child;
          return RepaintBoundary(child: widget.child);
        }

        final under = _underChild;
        final top = _topChild;
        final eased = Curves.easeOutCubic.transform(t);
        final progress = _isPop ? (1.0 - eased) : eased;

        // Subtle Telegram depth: underlying stays 100% opaque (never flashes),
        // gently drifting -4% with soft dim scrim; top glides 8% + fades cleanly.
        final underDx = -0.04 * progress;
        final scrimAlpha = 0.08 * progress;
        final topDx = 0.08 * (1.0 - progress);
        final topAlpha = progress.clamp(0.0, 1.0);

        return Stack(
          fit: StackFit.expand,
          children: [
            if (!_isNone(under))
              IgnorePointer(
                ignoring: !_isPop,
                child: FractionalTranslation(
                  translation: Offset(underDx, 0.0),
                  child: RepaintBoundary(child: under),
                ),
              ),
            if (scrimAlpha > 0.002)
              IgnorePointer(
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: scrimAlpha),
                ),
              ),
            if (!_isNone(top) && topAlpha > 0.002)
              IgnorePointer(
                ignoring: _isPop,
                child: FractionalTranslation(
                  translation: Offset(topDx, 0.0),
                  child: FadeTransition(
                    opacity: AlwaysStoppedAnimation<double>(topAlpha),
                    child: RepaintBoundary(child: top),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Smooth entrance animation for list cards and popover rows.
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = AppMotion.expand,
    this.offset = const Offset(0, 10),
    this.curve = AppMotion.enter,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset offset;
  final Curve curve;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final curved = CurvedAnimation(parent: _controller, curve: widget.curve);
    _opacity = curved;
    _slide = Tween<Offset>(begin: widget.offset, end: Offset.zero).animate(curved);

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      _delayTimer = Timer(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) =>
          Transform.translate(offset: _slide.value, child: child),
      child: FadeTransition(opacity: _opacity, child: widget.child),
    );
  }
}

/// Floating frosted-glass toast overlay replacing harsh system SnackBars.
class GlassToast {
  static OverlayEntry? _activeEntry;

  static void show(
    BuildContext context, {
    required String message,
    IconData icon = Icons.check_circle_rounded,
    Duration duration = const Duration(milliseconds: 2200),
  }) {
    _activeEntry?.remove();
    _activeEntry = null;

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      return;
    }

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _GlassToastWidget(
        message: message,
        icon: icon,
        duration: duration,
        onDismissed: () {
          if (_activeEntry == entry) _activeEntry = null;
          if (entry.mounted) entry.remove();
        },
      ),
    );
    _activeEntry = entry;
    overlay.insert(entry);
  }
}

class _GlassToastWidget extends StatefulWidget {
  const _GlassToastWidget({
    required this.message,
    required this.icon,
    required this.duration,
    required this.onDismissed,
  });

  final String message;
  final IconData icon;
  final Duration duration;
  final VoidCallback onDismissed;

  @override
  State<_GlassToastWidget> createState() => _GlassToastWidgetState();
}

class _GlassToastWidgetState extends State<_GlassToastWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.toastIn,
      reverseDuration: AppMotion.toastOut,
    );
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.72, curve: Curves.easeOut),
      reverseCurve: AppMotion.exit,
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -0.32),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: AppMotion.enter,
      reverseCurve: AppMotion.exit,
    ));

    _controller.forward();
    _hideTimer = Timer(widget.duration, _dismiss);
  }

  Future<void> _dismiss() async {
    _hideTimer?.cancel();
    if (!mounted || _controller.status == AnimationStatus.reverse) return;
    await _controller.reverse();
    if (mounted) widget.onDismissed();
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topPad = MediaQuery.paddingOf(context).top;

    return Positioned(
      top: topPad + 16,
      left: 20,
      right: 20,
      child: Center(
        heightFactor: 1.0,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragEnd: (details) {
            if ((details.primaryVelocity ?? 0) < -120) {
              _dismiss();
            }
          },
          child: SlideTransition(
            position: _slide,
            child: FadeTransition(
              opacity: _opacity,
              child: Material(
                color: Colors.transparent,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(50),
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: (isDark ? const Color(0xFF281822) : Colors.white)
                            .withValues(alpha: isDark ? 0.86 : 0.90),
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(
                          color: const Color(0xFFDC3978).withValues(alpha: 0.35),
                          width: 1.0,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x28000000),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.icon,
                            size: 18,
                            color: const Color(0xFFDC3978),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              widget.message,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Arial',
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? const Color(0xFFE8E3E6)
                                    : const Color(0xFF2F2F2F),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Interactive drag-to-dismiss bottom sheet dialog with velocity handoff and
/// spring snap-back when dragged downward and released early.
Future<T?> showFluidModalSheet<T>({
  required BuildContext context,
  required Widget Function(BuildContext dialogContext) builder,
  String barrierLabel = 'Закрыть окно',
  double barrierAlpha = 0.42,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: barrierLabel,
    barrierColor: Colors.black.withValues(alpha: barrierAlpha),
    transitionDuration: AppMotion.sheetIn,
    pageBuilder: (sheetCtx, _, _) => _FluidDraggableSheetHost(
      onDismiss: () => Navigator.of(sheetCtx).maybePop(),
      child: builder(sheetCtx),
    ),
    transitionBuilder: (_, animation, _, child) {
      final slide = Tween<Offset>(
        begin: const Offset(0, 1.0),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: animation,
        curve: AppMotion.enter,
        reverseCurve: AppMotion.exit,
      ));
      return SlideTransition(position: slide, child: child);
    },
  );
}

class _FluidDraggableSheetHost extends StatefulWidget {
  const _FluidDraggableSheetHost({
    required this.onDismiss,
    required this.child,
  });

  final VoidCallback onDismiss;
  final Widget child;

  @override
  State<_FluidDraggableSheetHost> createState() =>
      _FluidDraggableSheetHostState();
}

class _FluidDraggableSheetHostState extends State<_FluidDraggableSheetHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dragOffset;
  bool _dismissing = false;

  @override
  void initState() {
    super.initState();
    _dragOffset = AnimationController.unbounded(vsync: this, value: 0.0);
  }

  @override
  void dispose() {
    _dragOffset.dispose();
    super.dispose();
  }

  void _onDragStart(DragStartDetails _) {
    if (_dismissing) return;
    _dragOffset.stop();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_dismissing) return;
    final next = _dragOffset.value + details.delta.dy;
    // Slight resistance above resting point (negative offset)
    _dragOffset.value = next < 0.0 ? next * 0.22 : next;
  }

  void _onDragEnd(DragEndDetails details) {
    if (_dismissing) return;
    final vy = details.velocity.pixelsPerSecond.dy;
    if (_dragOffset.value > 84.0 || vy > 520.0) {
      _dismissing = true;
      widget.onDismiss();
      return;
    }
    final simulation = SpringSimulation(
      AppMotion.spatialFast,
      _dragOffset.value,
      0.0,
      vy,
    );
    _dragOffset.animateWith(simulation);
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: GestureDetector(
        onVerticalDragStart: _onDragStart,
        onVerticalDragUpdate: _onDragUpdate,
        onVerticalDragEnd: _onDragEnd,
        child: AnimatedBuilder(
          animation: _dragOffset,
          child: widget.child,
          builder: (context, child) {
            final dy = _dragOffset.value;
            if (dy == 0.0) return child!;
            return Transform.translate(offset: Offset(0, dy), child: child);
          },
        ),
      ),
    );
  }
}

/// Circular wave theme transition radiating smoothly from the tapped theme icon.
/// Captures a lightweight snapshot of the previous theme and clips an expanding
/// circular hole from [origin] over the newly themed live UI at 60/120fps.
class ThemeRevealHost extends StatefulWidget {
  const ThemeRevealHost({
    super.key,
    required this.child,
  });

  final Widget child;

  static Future<void> trigger(
    BuildContext context,
    Offset? origin,
    Future<void> Function() applyThemeChange,
  ) async {
    final state = context.findAncestorStateOfType<_ThemeRevealHostState>();
    if (state == null) {
      await applyThemeChange();
      return;
    }
    await state._triggerReveal(origin, applyThemeChange);
  }

  @override
  State<ThemeRevealHost> createState() => _ThemeRevealHostState();
}

class _ThemeRevealHostState extends State<ThemeRevealHost>
    with SingleTickerProviderStateMixin {
  final GlobalKey _boundaryKey = GlobalKey();
  late final AnimationController _controller;
  late final Animation<double> _progress;

  ui.Image? _oldSnapshot;
  Offset _origin = Offset.zero;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.themeWave,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _clearSnapshot();
        }
      });
    _progress = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.emphasized,
    );
  }

  void _clearSnapshot() {
    final img = _oldSnapshot;
    _oldSnapshot = null;
    _busy = false;
    if (mounted) {
      setState(() {});
    }
    img?.dispose();
  }

  Future<void> _triggerReveal(
    Offset? globalOrigin,
    Future<void> Function() applyThemeChange,
  ) async {
    if (_busy) {
      await applyThemeChange();
      return;
    }

    final boundary =
        _boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null || !boundary.hasSize) {
      await applyThemeChange();
      return;
    }

    _busy = true;
    ui.Image? snapshot;
    try {
      // 1.0x capture is 2-4x faster on mobile GPU and looks identical during a 420ms wave.
      snapshot = await boundary.toImage(pixelRatio: 1.0);
    } catch (_) {
      snapshot = null;
    }

    if (snapshot == null || !mounted) {
      snapshot?.dispose();
      _busy = false;
      await applyThemeChange();
      return;
    }

    final size = boundary.size;
    final localOrigin = globalOrigin != null
        ? boundary.globalToLocal(globalOrigin)
        : size.topLeft(const Offset(36, 56));

    _controller.value = 0.0;
    setState(() {
      _oldSnapshot?.dispose();
      _oldSnapshot = snapshot;
      _origin = localOrigin;
    });

    await applyThemeChange();
    if (!mounted) {
      _clearSnapshot();
      return;
    }

    // Let the new theme finish its single rebuild frame while still covered by
    // the snapshot, then run the wave smoothly without dropping the first frames.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) {
      _clearSnapshot();
      return;
    }

    await _controller.forward(from: 0.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    _oldSnapshot?.dispose();
    _oldSnapshot = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _oldSnapshot;
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          key: _boundaryKey,
          child: widget.child,
        ),
        if (snapshot != null)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _progress,
                  builder: (context, _) => CustomPaint(
                    painter: _ThemeWavePainter(
                      snapshot: snapshot,
                      origin: _origin,
                      progress: _progress.value,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ThemeWavePainter extends CustomPainter {
  const _ThemeWavePainter({
    required this.snapshot,
    required this.origin,
    required this.progress,
  });

  final ui.Image snapshot;
  final Offset origin;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final maxDx = math.max(origin.dx, size.width - origin.dx);
    final maxDy = math.max(origin.dy, size.height - origin.dy);
    final maxRadius = math.sqrt(maxDx * maxDx + maxDy * maxDy) + 8.0;
    final radius = maxRadius * progress;

    final fullRect = Offset.zero & size;
    // PathFillType.evenOdd avoids expensive CPU boolean Path.combine every frame.
    final clipPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(fullRect)
      ..addOval(Rect.fromCircle(center: origin, radius: radius));

    canvas.save();
    canvas.clipPath(clipPath);
    final src = Rect.fromLTWH(
      0,
      0,
      snapshot.width.toDouble(),
      snapshot.height.toDouble(),
    );
    canvas.drawImageRect(
      snapshot,
      src,
      fullRect,
      Paint()..filterQuality = FilterQuality.low,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ThemeWavePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.origin != origin ||
      oldDelegate.snapshot != snapshot;
}