import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Smooth deceleration curve for responsive UI transitions (150–250 ms).
const kFluidCurve = Curves.easeOutCubic;

/// Fast-out, slow-in transition curve.
const kFigmaSmoothCurve = Curves.fastOutSlowIn;

/// Natural elastic-edge scroll physics with full touch, mouse, and trackpad support.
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
      const BouncingScrollPhysics();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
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
      duration: const Duration(milliseconds: 65),
      reverseDuration: const Duration(milliseconds: 140),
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

  @override
  Widget build(BuildContext context) {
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
        child: ScaleTransition(scale: _scale, child: widget.child),
      ),
    );
  }
}

/// Snappy 200ms height & cross-fade morph inside an isolated [RepaintBoundary].
class SmoothExpandSwitcher extends StatelessWidget {
  const SmoothExpandSwitcher({
    super.key,
    required this.expanded,
    required this.collapsedChild,
    required this.expandedChild,
    this.duration = const Duration(milliseconds: 300),
  });

  final bool expanded;
  final Widget collapsedChild;
  final Widget expandedChild;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedCrossFade(
        duration: duration,
        reverseDuration: const Duration(milliseconds: 260),
        firstCurve: Curves.easeOutCubic,
        secondCurve: Curves.easeInCubic,
        sizeCurve: Curves.easeInOutCubic,
        alignment: Alignment.topCenter,
        layoutBuilder: (topChild, topChildKey, bottomChild, bottomChildKey) =>
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                Positioned(
                  key: bottomChildKey,
                  left: 0,
                  right: 0,
                  top: 0,
                  child: bottomChild,
                ),
                KeyedSubtree(key: topChildKey, child: topChild),
              ],
            ),
        crossFadeState: expanded
            ? CrossFadeState.showSecond
            : CrossFadeState.showFirst,
        firstChild: collapsedChild,
        secondChild: expandedChild,
      ),
    );
  }
}

/// Fast fade transition for MaterialPageRoute.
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
    final fade = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(opacity: fade, child: child);
  }
}

/// Keeps bottom-bar tabs permanently mounted with a snappy 180ms cross-fade.
class FluidTabStack extends StatefulWidget {
  const FluidTabStack({
    super.key,
    required this.index,
    required this.children,
    this.duration = const Duration(milliseconds: 240),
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
  late final Animation<double> _curved;
  late int _previousIndex;
  bool _animating = false;

  @override
  void initState() {
    super.initState();
    _previousIndex = widget.index;
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: 1.0,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && _animating) {
          setState(() => _animating = false);
        }
      });
    _curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void didUpdateWidget(covariant FluidTabStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _previousIndex = oldWidget.index;
      _animating = true;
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
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          _TabSlot(
            key: ValueKey<int>(i),
            active: i == widget.index,
            previous: _animating && i == _previousIndex,
            animating: _animating,
            curved: _curved,
            child: widget.children[i],
          ),
      ],
    );
  }
}

class _TabSlot extends StatelessWidget {
  const _TabSlot({
    super.key,
    required this.active,
    required this.previous,
    required this.animating,
    required this.curved,
    required this.child,
  });

  final bool active;
  final bool previous;
  final bool animating;
  final Animation<double> curved;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final visible = active || previous;
    final Animation<double> opacity = active
        ? (animating ? curved : kAlwaysCompleteAnimation)
        : (previous ? ReverseAnimation(curved) : kAlwaysDismissedAnimation);

    // Tree depth is invariant across active / previous / idle so tab states
    // are preserved permanently without rebuilds or reloads.
    return Offstage(
      offstage: !visible,
      child: TickerMode(
        enabled: active,
        child: IgnorePointer(
          ignoring: !active,
          child: FadeTransition(
            opacity: opacity,
            child: RepaintBoundary(child: child),
          ),
        ),
      ),
    );
  }
}

/// Fast, natural transition (210ms) for subviews layered inside MainScreen.
class FluidOverlaySwitcher extends StatelessWidget {
  const FluidOverlaySwitcher({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 260),
  });

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      reverseDuration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (currentChild, previousChildren) => Stack(
        fit: StackFit.expand,
        children: [
          ...previousChildren,
          ?currentChild,
        ],
      ),
      transitionBuilder: (node, animation) {
        if (node.key == const ValueKey('overlay_none')) {
          return node;
        }
        final slide = Tween<Offset>(
          begin: const Offset(0.035, 0.0),
          end: Offset.zero,
        ).animate(animation);
        return SlideTransition(
          position: slide,
          child: FadeTransition(
            opacity: animation,
            child: RepaintBoundary(child: node),
          ),
        );
      },
      child: child,
    );
  }
}

/// Lightweight finite entrance animation for popover rows.
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 180),
    this.offset = const Offset(0, 8),
    this.curve = Curves.easeOutCubic,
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
      duration: const Duration(milliseconds: 190),
      reverseDuration: const Duration(milliseconds: 150),
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _opacity = curved;
    _slide = Tween<Offset>(
      begin: const Offset(0, -0.25),
      end: Offset.zero,
    ).animate(curved);

    _controller.forward();
    _hideTimer = Timer(widget.duration, () async {
      if (!mounted) return;
      await _controller.reverse();
      if (mounted) widget.onDismissed();
    });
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
      child: IgnorePointer(
        child: Center(
          child: SlideTransition(
            position: _slide,
            child: FadeTransition(
              opacity: _opacity,
              child: Material(
                color: Colors.transparent,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(50),
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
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

/// Instant theme switch wrapper without full-screen snapshot capture stalls.
class ThemeRevealHost extends StatelessWidget {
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
    await applyThemeChange();
  }

  @override
  Widget build(BuildContext context) => child;
}
