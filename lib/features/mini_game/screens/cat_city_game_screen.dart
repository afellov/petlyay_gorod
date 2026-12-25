import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/mini_game/data/venues.dart';
import 'package:walk_city/features/mini_game/state/game_controller.dart';
import 'package:walk_city/features/mini_game/widgets/pixel_props.dart';
import 'package:walk_city/features/mini_game/widgets/qr_modal.dart';
import 'package:walk_city/features/mini_game/widgets/virtual_joystick.dart';
import 'package:walk_city/features/mini_game/widgets/world_overlay.dart';

const _pink = Color(0xFFDC3978);
const _cardShadow = [BoxShadow(color: Color(0x40000000), blurRadius: 4)];

class CatCityGameScreen extends StatefulWidget {
  const CatCityGameScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<CatCityGameScreen> createState() => _CatCityGameScreenState();
}

class _CatCityGameScreenState extends State<CatCityGameScreen>
    with SingleTickerProviderStateMixin {
  late final CatGameController _ctrl;
  late final Ticker _ticker;
  final FocusNode _focus = FocusNode();
  Duration _last = Duration.zero;
  bool _leftKey = false;
  bool _rightKey = false;

  @override
  void initState() {
    super.initState();
    _ctrl = CatGameController();
    _ticker = createTicker((elapsed) {
      if (_last == Duration.zero) {
        _last = elapsed;
        return;
      }
      final dt = (elapsed - _last).inMicroseconds / 1000000.0;
      _last = elapsed;
      _ctrl.step(dt);
    })..start();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    final isDown = e is KeyDownEvent || e is KeyRepeatEvent;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.arrowLeft || k == LogicalKeyboardKey.keyA) {
      _leftKey = isDown;
      _ctrl.keyDir = (_rightKey ? 1.0 : 0.0) - (_leftKey ? 1.0 : 0.0);
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.keyD) {
      _rightKey = isDown;
      _ctrl.keyDir = (_rightKey ? 1.0 : 0.0) - (_leftKey ? 1.0 : 0.0);
      return KeyEventResult.handled;
    }
    if (e is KeyDownEvent &&
        (k == LogicalKeyboardKey.space ||
            k == LogicalKeyboardKey.arrowUp ||
            k == LogicalKeyboardKey.keyW)) {
      _ctrl.jump();
      return KeyEventResult.handled;
    }
    if (e is KeyDownEvent &&
        (k == LogicalKeyboardKey.keyE || k == LogicalKeyboardKey.enter)) {
      _ctrl.interact();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _focus.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  void _close() {
    if (widget.onBack != null) {
      widget.onBack!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  Widget _buildGameWorld(AppVisuals visuals) {
    return LayoutBuilder(
      builder: (context, viewport) {
        final viewW = viewport.maxWidth;
        final viewH = viewport.maxHeight;
        const worldAspect = 16.0 / 9.0;
        final worldW = math.max(viewW, viewH * worldAspect);
        final worldH = viewH;

        return ListenableBuilder(
          listenable: _ctrl,
          builder: (context, _) {
            final roadAsset =
                (visuals.dark && _ctrl.venue.roadNightAsset != null)
                ? _ctrl.venue.roadNightAsset!
                : _ctrl.venue.roadAsset;
            final maxScroll = math.max(0.0, worldW - viewW);
            final targetScroll = (_ctrl.catX * worldW - viewW * 0.5).clamp(
              0.0,
              maxScroll,
            );

            final moving = _ctrl.vx.abs() > 0.02;
            final catAsset = !_ctrl.onGround
                ? 'assets/images/game/cat/cat_jump.png'
                : moving
                ? 'assets/images/game/cat/cat_walk.png'
                : 'assets/images/game/cat/cat_idle.png';
            final catH = worldH * (_ctrl.isInside ? 0.175 : 0.155);
            final bob = _ctrl.onGround
                ? (moving
                      ? math.sin(_ctrl.elapsed * 16).abs() * -3.5
                      : math.sin(_ctrl.elapsed * 3.0) * -1.2)
                : 0.0;
            final tilt = moving ? (_ctrl.facingRight ? 0.05 : -0.05) : 0.0;
            final catLeft = _ctrl.catX * worldW - catH * 0.36;
            final footY = (_ctrl.floorY + _ctrl.catYOffset) * worldH;

            return ClipRect(
              child: Transform.translate(
                offset: Offset(-targetScroll, 0),
                child: OverflowBox(
                  alignment: Alignment.topLeft,
                  minWidth: worldW,
                  maxWidth: worldW,
                  minHeight: worldH,
                  maxHeight: worldH,
                  child: SizedBox(
                    width: worldW,
                    height: worldH,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (d) => _ctrl.tapWorldObject(
                        d.localPosition.dx / worldW,
                        d.localPosition.dy / worldH,
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            _ctrl.isInside
                                ? _ctrl.venue.interiorAsset
                                : roadAsset,
                            fit: BoxFit.fill,
                            filterQuality: FilterQuality.medium,
                            gaplessPlayback: true,
                          ),
                          if (_ctrl.isInside)
                            AnimatedFurnitureLayer(
                              objects: _ctrl.venue.objects,
                              openedIds: _ctrl.openedIds,
                              openAnim: _ctrl.openAnim,
                              shakeAnim: _ctrl.shakeAnim,
                              elapsed: _ctrl.elapsed,
                              worldWidth: worldW,
                              worldHeight: worldH,
                              onTapObject: _ctrl.interactWith,
                            ),
                          Positioned(
                            left: _ctrl.catX * worldW - catH * 0.24,
                            top: _ctrl.floorY * worldH - 4,
                            child: Container(
                              width: catH * 0.48,
                              height: 8,
                              decoration: BoxDecoration(
                                color: const Color(0x70000000),
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          ),
                          Positioned(
                            left: catLeft,
                            top: footY - catH + bob,
                            height: catH,
                            child: IgnorePointer(
                              child: Transform(
                                alignment: Alignment.bottomCenter,
                                transform: Matrix4.identity()
                                  ..rotateZ(tilt)
                                  ..scaleByDouble(
                                    (_ctrl.facingRight ? 1.0 : -1.0) *
                                        _ctrl.squashX,
                                    _ctrl.squashY,
                                    1.0,
                                    1.0,
                                  ),
                                child: Image.asset(
                                  catAsset,
                                  height: catH,
                                  fit: BoxFit.contain,
                                  gaplessPlayback: true,
                                  filterQuality: FilterQuality.high,
                                ),
                              ),
                            ),
                          ),
                          for (var i = 0; i < _ctrl.poppingCoins.length; i++)
                            if (!_ctrl.poppingCoins[i].collected)
                              Positioned(
                                left: _ctrl.poppingCoins[i].xFrac * worldW - 18,
                                top: _ctrl.poppingCoins[i].yFrac * worldH - 18,
                                child: Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.identity()
                                    ..scaleByDouble(
                                      math
                                          .cos(_ctrl.elapsed * 6 + i)
                                          .abs()
                                          .clamp(0.28, 1.0),
                                      1.0,
                                      1.0,
                                      1.0,
                                    ),
                                  child: Image.asset(
                                    'assets/images/game/props/coin.png',
                                    width: 36,
                                    height: 36,
                                  ),
                                ),
                              ),
                          IgnorePointer(
                            child: CustomPaint(
                              painter: WorldOverlayPainter(controller: _ctrl),
                            ),
                          ),
                          for (final p in _ctrl.pickups)
                            Positioned(
                              left: p.startX * worldW - 18,
                              top: (p.startY - p.progress * 0.16) * worldH - 18,
                              child: Opacity(
                                opacity: (1.0 - p.progress).clamp(0.0, 1.0),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: visuals.card,
                                    border: Border.all(
                                      color: p.color,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Icon(
                                    p.icon,
                                    color: p.color,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildHeaderRow(AppVisuals visuals, AppResponsive r) {
    return ListenableBuilder(
      listenable: _ctrl,
      builder: (context, _) => Row(
        children: [
          _BackButton(r: r, onPressed: _close),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: visuals.card.withValues(alpha: 0.90),
              borderRadius: BorderRadius.circular(r.s(5)),
              boxShadow: _cardShadow,
            ),
            child: Text(
              _ctrl.venue.name,
              style: TextStyle(
                fontFamily: 'UNCAGE',
                fontSize: r.s(13),
                color: visuals.heading,
              ),
            ),
          ),
          const Spacer(),
          for (final id in _ctrl.inventory)
            Container(
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: visuals.card,
                borderRadius: BorderRadius.circular(r.s(5)),
                boxShadow: _cardShadow,
                border: Border.all(color: kItems[id]!.color, width: 1.4),
              ),
              child: Icon(kItems[id]!.icon, size: 15, color: kItems[id]!.color),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: visuals.card,
              borderRadius: BorderRadius.circular(r.s(5)),
              boxShadow: _cardShadow,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/game/props/coin.png',
                  width: 16,
                  height: 16,
                ),
                const SizedBox(width: 5),
                Text(
                  '${_ctrl.totalScore}',
                  style: TextStyle(
                    fontFamily: 'UNCAGE',
                    color: visuals.heading,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(AppVisuals visuals) {
    return ListenableBuilder(
      listenable: _ctrl,
      builder: (context, _) {
        final prompt = _ctrl.actionPrompt;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (prompt != null) ...[
              _BigIconActionBtn(
                icon: Icons.touch_app_rounded,
                primary: true,
                visuals: visuals,
                onTap: _ctrl.interact,
              ),
              const SizedBox(width: 12),
            ],
            _BigIconActionBtn(
              icon: Icons.arrow_upward_rounded,
              primary: false,
              visuals: visuals,
              onTap: _ctrl.jump,
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final bottomClearance = BottomNavClearance.of(context);
    final r = AppResponsive(context);
    final isLandscape = CustomBottomNavBar.isLandscapeDock(context);

    final gameContent = isLandscape
        // LANDSCAPE: Full game inside system SafeArea + SideRailInset,
        // with joystick, action buttons & header overlaid directly on the game.
        ? SafeArea(
            child: SideRailInset(
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: _cardShadow,
                    border: Border.all(
                      color: _pink.withValues(alpha: visuals.dark ? 0.55 : 0.38),
                      width: 1.5,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.5),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _buildGameWorld(visuals),
                        Positioned(
                          top: 10,
                          left: 12,
                          right: 12,
                          child: _buildHeaderRow(visuals, r),
                        ),
                        Positioned(
                          left: 16,
                          bottom: 14,
                          child: VirtualJoystick(onChanged: _ctrl.setJoystick),
                        ),
                        Positioned(
                          right: 16,
                          bottom: 18,
                          child: _buildActionButtons(visuals),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          )
        // PORTRAIT: Distinct top & bottom #DC3978 borders separating game
        // frame cleanly from Back Arrow above and Joystick below.
        : Column(
            children: [
              const CustomAppBar(title: 'ИГРА'),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: _buildHeaderRow(visuals, r),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: Column(
                  children: [
                    const _GameFrameAccentLine(),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: _cardShadow,
                            border: Border.all(
                              color: _pink.withValues(
                                alpha: visuals.dark ? 0.55 : 0.38,
                              ),
                              width: 1.5,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12.5),
                            child: _buildGameWorld(visuals),
                          ),
                        ),
                      ),
                    ),
                    const _GameFrameAccentLine(),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  0,
                  20,
                  bottomClearance + 14,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    VirtualJoystick(onChanged: _ctrl.setJoystick),
                    _buildActionButtons(visuals),
                  ],
                ),
              ),
            ],
          );

    return Scaffold(
      backgroundColor: visuals.page,
      body: Focus(
        focusNode: _focus,
        autofocus: true,
        onKeyEvent: _onKey,
        child: Stack(
          children: [
            gameContent,
            ListenableBuilder(
              listenable: _ctrl,
              builder: (context, _) {
                final qr = _ctrl.activeQr;
                if (qr == null) return const SizedBox.shrink();
                return QrModal(
                  object: qr,
                  onClaim: _ctrl.claimQr,
                  onClose: _ctrl.closeQr,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.r, required this.onPressed});

  final AppResponsive r;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final size = r.s(32);
    return PressScale(
      onTap: onPressed,
      pressedScale: 0.92,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: visuals.card,
          borderRadius: BorderRadius.circular(r.s(5)),
          boxShadow: _cardShadow,
        ),
        child: Icon(
          Icons.chevron_left,
          size: r.s(22),
          color: visuals.heading,
        ),
      ),
    );
  }
}

class _GameFrameAccentLine extends StatelessWidget {
  const _GameFrameAccentLine();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: _pink,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Container(
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: LinearGradient(
                  colors: [
                    _pink.withValues(alpha: 0.75),
                    _pink.withValues(alpha: 0.25),
                    _pink.withValues(alpha: 0.75),
                  ],
                ),
              ),
            ),
          ),
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: _pink,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

class _BigIconActionBtn extends StatelessWidget {
  const _BigIconActionBtn({
    required this.icon,
    required this.primary,
    required this.visuals,
    required this.onTap,
  });

  final IconData icon;
  final bool primary;
  final AppVisuals visuals;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      pressedScale: 0.90,
      child: Container(
        width: 68,
        height: 68,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: primary ? _pink : visuals.card,
          boxShadow: _cardShadow,
        ),
        child: Icon(
          icon,
          color: primary ? Colors.white : visuals.heading,
          size: 32,
        ),
      ),
    );
  }
}
