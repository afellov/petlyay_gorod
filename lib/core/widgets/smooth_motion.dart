import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Smooth deceleration curve for responsive UI transitions (180–320 ms).
const kFluidCurve = Curves.easeOutCubic;

/// Fast-out, slow-in transition curve.
const kFigmaSmoothCurve = Curves.fastOutSlowIn;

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

/// Natural elastic-edge scroll physics with capped overscroll and full touch,
/// mouse, and trackpad support.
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
      const CappedBouncingScrollPhysics(
        maxOverscroll: 56.0,
        parent: AlwaysScrollableScrollPhysics(),
      );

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
      duration: const Duration(milliseconds: 90),
      reverseDuration: const Duration(milliseconds: 180),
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

/// Smooth height & cross-fade morph inside an isolated [RepaintBoundary].
class SmoothExpandSwitcher extends StatelessWidget {
  const SmoothExpandSwitcher({
    super.key,
    required this.expanded,
    required this.collapsedChild,
    required this.expandedChild,
    this.duration = const Duration(milliseconds: 340),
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
        reverseDuration: const Duration(milliseconds: 300),
        firstCurve: Curves.easeOutCubic,
        secondCurve: Curves.easeOutCubic,
        sizeCurve: Curves.easeInOutCubicEmphasized,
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

/// Smooth fade + gentle vertical settle transition for MaterialPageRoute.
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
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final slide = Tween<Offset>(
      begin: const Offset(0.0, 0.025),
      end: Offset.zero,
    ).animate(curved);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(position: slide, child: child),
    );
  }
}

/// Keeps bottom-bar tabs permanently mounted with a smooth directional slide + cross-fade.
class FluidTabStack extends StatefulWidget {
  const FluidTabStack({
    super.key,
    required this.index,
    required this.children,
    this.duration = const Duration(milliseconds: 300),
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
  int _direction = 1;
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
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void didUpdateWidget(covariant FluidTabStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _previousIndex = oldWidget.index;
      _direction = widget.index >= oldWidget.index ? 1 : -1;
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
            direction: _direction,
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
    required this.direction,
    required this.curved,
    required this.child,
  });

  final bool active;
  final bool previous;
  final bool animating;
  final int direction;
  final Animation<double> curved;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final visible = active || previous;
    final Animation<double> opacity = active
        ? (animating ? curved : kAlwaysCompleteAnimation)
        : (previous ? ReverseAnimation(curved) : kAlwaysDismissedAnimation);

    final Animation<Offset> offset = active && animating
        ? Tween<Offset>(
            begin: Offset(0.03 * direction, 0.0),
            end: Offset.zero,
          ).animate(curved)
        : previous && animating
        ? Tween<Offset>(
            begin: Offset.zero,
            end: Offset(-0.02 * direction, 0.0),
          ).animate(curved)
        : const AlwaysStoppedAnimation<Offset>(Offset.zero);

    return Offstage(
      offstage: !visible,
      child: TickerMode(
        enabled: active,
        child: IgnorePointer(
          ignoring: !active,
          child: SlideTransition(
            position: offset,
            child: FadeTransition(
              opacity: opacity,
              child: RepaintBoundary(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// Smooth, natural transition for subviews layered inside MainScreen.
class FluidOverlaySwitcher extends StatelessWidget {
  const FluidOverlaySwitcher({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 300),
  });

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      reverseDuration: const Duration(milliseconds: 250),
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
          begin: const Offset(0.04, 0.0),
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

/// Smooth entrance animation for list cards and popover rows.
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 280),
    this.offset = const Offset(0, 14),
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
      duration: const Duration(milliseconds: 220),
      reverseDuration: const Duration(milliseconds: 170),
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
      duration: const Duration(milliseconds: 440),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _clearSnapshot();
        }
      });
    _progress = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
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