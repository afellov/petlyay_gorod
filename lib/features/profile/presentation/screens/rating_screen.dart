import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_motion.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';

const _pink = Color(0xFFDC3978);

class RatingScreen extends StatefulWidget {
  const RatingScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  static const _rows = <_RatingRowData>[
    _RatingRowData(
      rank: 4,
      name: 'НЕ ПОМНЮ ИМЯ',
      xp: '1850 XP',
      avatarAsset: AppAssets.ratingRow4,
      gapAfter: 12.79,
    ),
    _RatingRowData(
      rank: 5,
      name: 'МИСТЕР БИСТ',
      xp: '1700 XP',
      avatarAsset: AppAssets.ratingRow5,
      gapAfter: 12.78,
    ),
    _RatingRowData(
      rank: 6,
      name: 'ЕГОР КРИД',
      xp: '980 XP',
      avatarAsset: AppAssets.ratingRow6,
      gapAfter: 12.79,
    ),
    _RatingRowData(
      rank: 7,
      name: 'ИГОРЬ СИНЯК',
      xp: '950 XP',
      avatarAsset: AppAssets.ratingRow7,
      gapAfter: 11.99,
    ),
    _RatingRowData(
      rank: 8,
      name: 'УРАЛЬСКИЕ ПЕЛЬМЕНИ',
      xp: '850 XP',
      avatarAsset: AppAssets.ratingRow8,
      gapAfter: 0,
    ),
  ];

  static const _currentUserRow = _RatingRowData(
    rank: 35,
    name: 'NAME',
    xp: '70 XP',
    avatarAsset: AppAssets.profileAvatarSample,
    isCurrentUser: true,
    gapAfter: 0,
  );

  final ScrollController _scrollController = ScrollController();
  bool _showScrolledUserRow = false;
  double _scrollThreshold = 70.0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) return;
    final offset = _scrollController.offset;
    final nextShow = _showScrolledUserRow
        ? offset >= _scrollThreshold - 14.0
        : offset >= _scrollThreshold;
    if (nextShow != _showScrolledUserRow) {
      setState(() => _showScrolledUserRow = nextShow);
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final navClearance = BottomNavClearance.of(context);

    return Scaffold(
      backgroundColor: visuals.page,
      body: Stack(
        children: [
          const AppPageBackground(),
          Column(
            children: [
              const CustomAppBar(title: 'РЕЙТИНГ'),
              Expanded(
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: SideRailInset(
                    child: LayoutBuilder(
                    builder: (context, constraints) {
                      final availW = constraints.maxWidth;
                      final availH = constraints.maxHeight;
                      final isLandscape = CustomBottomNavBar.isLandscapeDock(
                        context,
                      );
                      final frameW = math.min(
                        availW,
                        isLandscape ? 800.0 : 520.0,
                      );
                      final viewportH = math.max(0.0, availH - navClearance);
                      final sx = isLandscape ? 1.0 : frameW / 440.0;
                      final rawSy = viewportH / 730.0;
                      final sy = isLandscape
                          ? 0.92
                          : math.max(rawSy, sx * 0.90);
                      final u = isLandscape ? sy : math.min(sx, sy);

                      // В портрете (Figma) все 8 мест + закреплённая 35-я строка на экране.
                      // В landscape / низком экране плашка 35 появляется снизу только после прокрутки до списка мест.
                      final pinImmediately = !isLandscape && viewportH >= 480.0;
                      _scrollThreshold = 76.0 * sy;
                      final userRowVisible =
                          pinImmediately || _showScrolledUserRow;

                      final rowH = 59.68 * sy;
                      final pinnedBottomGap = pinImmediately
                          ? 18.64 * sy
                          : 12.0;
                      final pinnedBottomPad = navClearance + pinnedBottomGap;
                      final scrollBottomPad = pinnedBottomPad + rowH + 14.0 * sy;
                      final frameLeft = (availW - frameW) * 0.5;

                      return Stack(
                        children: [
                          SingleChildScrollView(
                            controller: _scrollController,
                            padding: EdgeInsets.only(bottom: scrollBottomPad),
                            child: Center(
                              child: SizedBox(
                                width: frameW,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    SizedBox(
                                      height: 290.14 * sy,
                                      child: _TopThreeSection(
                                        frameW: frameW,
                                        sx: sx,
                                        sy: sy,
                                        u: u,
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 31.0 * sx,
                                      ),
                                      child: Column(
                                        children: [
                                          for (final row in _rows) ...[
                                            _RatingListTile(
                                              sx: sx,
                                              u: u,
                                              item: row,
                                              height: rowH,
                                            ),
                                            if (row.gapAfter > 0)
                                              SizedBox(
                                                height: row.gapAfter * sy,
                                              ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: frameLeft + 20.0 * sx,
                            top: 12.0 * sy,
                            child: _BackBox(u: u, onTap: widget.onBack),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: pinnedBottomPad,
                            child: IgnorePointer(
                              ignoring: !userRowVisible,
                              child: AnimatedSlide(
                                duration: pinImmediately
                                    ? Duration.zero
                                    : AppMotion.overlayIn,
                                curve: AppMotion.standard,
                                offset: userRowVisible
                                    ? Offset.zero
                                    : const Offset(0, 0.35),
                                child: AnimatedOpacity(
                                  key: const ValueKey('rating_floating_user_row'),
                                  duration: pinImmediately
                                      ? Duration.zero
                                      : AppMotion.quick,
                                  opacity: userRowVisible ? 1.0 : 0.0,
                                  child: Center(
                                    child: SizedBox(
                                      width: frameW,
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 31.0 * sx,
                                        ),
                                        child: _RatingListTile(
                                          sx: sx,
                                          u: u,
                                          item: _currentUserRow,
                                          height: rowH,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TopThreeSection extends StatelessWidget {
  const _TopThreeSection({
    required this.frameW,
    required this.sx,
    required this.sy,
    required this.u,
  });

  final double frameW;
  final double sx;
  final double sy;
  final double u;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final sideCenter1 = (frameW - 148.71 * u) / 2;
    final podiumInset = frameW > 540.0 ? frameW * 0.14 : 26.0 * sx;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Место 2 (слева)
        Positioned(
          left: podiumInset,
          top: 66.0 * sy,
          child: _TopPodium(
            sx: sx,
            sy: sy,
            u: u,
            rank: 2,
            name: 'СОБАЧКА',
            xp: '1950 XP',
            avatarAsset: AppAssets.ratingTop2Dog,
            avatarSize: 92.0 * u,
            ringSize: 102.0 * u,
            badgeSize: 22.31 * u,
            badgeTopOffset: -10.84 * u,
            badgeFontSize: 16.0 * u,
            badgeColor: const Color(0xFFD9D9D9),
            badgeTextColor: visuals.dark
                ? const Color(0xFF313131)
                : Colors.black,
            nameTopOffset: 102.0 * u + 12.0 * sy,
            xpTopOffset: 102.0 * u + 37.73 * sy,
          ),
        ),
        // Место 1 (центр)
        Positioned(
          left: sideCenter1,
          top: 43.08 * sy,
          child: _TopPodium(
            sx: sx,
            sy: sy,
            u: u,
            rank: 1,
            name: 'КОТ',
            xp: '2450 XP',
            avatarAsset: AppAssets.ratingTop1Cat,
            avatarSize: 139.41 * u,
            ringSize: 148.71 * u,
            badgeSize: 29.74 * u,
            badgeTopOffset: -10.22 * u,
            badgeFontSize: 24.0 * u,
            badgeColor: const Color(0xFFF7D6E3),
            badgeTextColor: _pink,
            nameTopOffset: 148.71 * u + 22.3 * sy,
            xpTopOffset: 148.71 * u + 53.9 * sy,
            isFirst: true,
          ),
        ),
        // Место 3 (справа)
        Positioned(
          right: podiumInset,
          top: 66.0 * sy,
          child: _TopPodium(
            sx: sx,
            sy: sy,
            u: u,
            rank: 3,
            name: 'КОТИК',
            xp: '1900 XP',
            avatarAsset: AppAssets.ratingTop3Kitty,
            avatarSize: 92.0 * u,
            ringSize: 102.0 * u,
            badgeSize: 22.31 * u,
            badgeTopOffset: -10.84 * u,
            badgeFontSize: 16.0 * u,
            badgeColor: const Color(0xFFFFCE09),
            badgeTextColor: const Color(0xFF674F00),
            nameTopOffset: 102.0 * u + 12.0 * sy,
            xpTopOffset: 102.0 * u + 37.73 * sy,
          ),
        ),
      ],
    );
  }
}

class _BackBox extends StatelessWidget {
  const _BackBox({required this.u, required this.onTap});

  final double u;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return PressScale(
      onTap: onTap,
      pressedScale: 0.92,
      child: Container(
        width: 32.0 * u,
        height: 32.0 * u,
        decoration: BoxDecoration(
          color: visuals.dark ? const Color(0xFF362C38) : Colors.white,
          borderRadius: BorderRadius.circular(5.0 * u),
          boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 4)],
        ),
        alignment: const Alignment(-0.12, 0),
        child: CustomPaint(
          size: Size(11.23 * u, 16.84 * u),
          painter: _ChevronPainter(
            color: visuals.heading,
            strokeWidth: 2.0 * u,
            left: true,
          ),
        ),
      ),
    );
  }
}

class _TopPodium extends StatelessWidget {
  const _TopPodium({
    required this.sx,
    required this.sy,
    required this.u,
    required this.rank,
    required this.name,
    required this.xp,
    required this.avatarAsset,
    required this.avatarSize,
    required this.ringSize,
    required this.badgeSize,
    required this.badgeTopOffset,
    required this.badgeFontSize,
    required this.badgeColor,
    required this.badgeTextColor,
    required this.nameTopOffset,
    required this.xpTopOffset,
    this.isFirst = false,
  });

  final double sx;
  final double sy;
  final double u;
  final int rank;
  final String name;
  final String xp;
  final String avatarAsset;
  final double avatarSize;
  final double ringSize;
  final double badgeSize;
  final double badgeTopOffset;
  final double badgeFontSize;
  final Color badgeColor;
  final Color badgeTextColor;
  final double nameTopOffset;
  final double xpTopOffset;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final xpHeight = 22.0 * u;

    return SizedBox(
      width: ringSize,
      height: xpTopOffset + xpHeight,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: 0,
            child: SizedBox(
              width: ringSize,
              height: ringSize,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: Size(ringSize, ringSize),
                    painter: _RingPainter(
                      color: visuals.heading,
                      dashed: isFirst,
                      strokeWidth: (isFirst ? 2.0 : 1.0) * u,
                      u: u,
                    ),
                  ),
                  Container(
                    width: avatarSize,
                    height: avatarSize,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Color(0x40000000), blurRadius: 4),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset(
                      avatarAsset,
                      fit: BoxFit.cover,
                      cacheWidth: 320,
                      gaplessPlayback: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: badgeTopOffset,
            child: Container(
              width: badgeSize,
              height: badgeSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: badgeColor,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$rank',
                textAlign: TextAlign.center,
                textHeightBehavior: const TextHeightBehavior(
                  applyHeightToFirstAscent: false,
                  applyHeightToLastDescent: false,
                ),
                style: TextStyle(
                  fontFamily: 'Arial',
                  fontSize: badgeFontSize,
                  height: 1.0,
                  fontWeight: FontWeight.w700,
                  color: badgeTextColor,
                ),
              ),
            ),
          ),
          Positioned(
            top: nameTopOffset,
            left: -8 * sx,
            right: -8 * sx,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                name,
                textAlign: TextAlign.center,
                textHeightBehavior: const TextHeightBehavior(
                  applyHeightToFirstAscent: false,
                  applyHeightToLastDescent: false,
                ),
                style: TextStyle(
                  fontFamily: 'UNCAGE',
                  fontSize: (isFirst ? 32.0 : 20.0) * u,
                  height: 1.0,
                  fontWeight: FontWeight.w700,
                  color: visuals.heading,
                ),
              ),
            ),
          ),
          Positioned(
            top: xpTopOffset,
            left: -8 * sx,
            right: -8 * sx,
            child: Text(
              xp,
              textAlign: TextAlign.center,
              textHeightBehavior: const TextHeightBehavior(
                applyHeightToFirstAscent: false,
                applyHeightToLastDescent: false,
              ),
              style: TextStyle(
                fontFamily: 'Arial',
                fontSize: (isFirst ? 18.0 : 14.0) * u,
                height: 1.05,
                fontWeight: FontWeight.w700,
                color: _pink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingListTile extends StatelessWidget {
  const _RatingListTile({
    required this.sx,
    required this.u,
    required this.item,
    required this.height,
  });

  final double sx;
  final double u;
  final _RatingRowData item;
  final double height;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final shadow = item.isCurrentUser
        ? [
            BoxShadow(
              color: _pink.withValues(alpha: 0.50),
              blurRadius: 6,
              spreadRadius: 2,
            ),
          ]
        : visuals.cardShadow;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(10.0 * u),
        boxShadow: shadow,
      ),
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Positioned(
            left: 14.0 * sx,
            width: 34.0 * sx,
            child: Text(
              '${item.rank}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Arial',
                fontSize: 20.0 * u,
                fontWeight: FontWeight.w700,
                color: visuals.heading,
              ),
            ),
          ),
          Positioned(
            left: 61.37 * sx,
            child: Container(
              width: 43.27 * u,
              height: 43.27 * u,
              decoration: const BoxDecoration(shape: BoxShape.circle),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                item.avatarAsset,
                fit: BoxFit.cover,
                cacheWidth: 180,
                gaplessPlayback: true,
              ),
            ),
          ),
          Positioned(
            left: 128.0 * sx,
            right: 42.0 * sx,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: item.name,
                        style: TextStyle(
                          fontFamily: 'UNCAGE',
                          fontSize: 16.0 * u,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                          color: visuals.heading,
                        ),
                      ),
                      if (item.isCurrentUser)
                        TextSpan(
                          text: ' (ВЫ)',
                          style: TextStyle(
                            fontFamily: 'UNCAGE',
                            fontSize: 16.0 * u,
                            height: 1.15,
                            fontWeight: FontWeight.w700,
                            color: _pink,
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(height: 2.0 * u),
                Text(
                  item.xp,
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: 14.0 * u,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    color: _pink,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 26.8 * sx,
            child: CustomPaint(
              size: Size(10.3 * u, 15.45 * u),
              painter: _ChevronPainter(
                color: visuals.heading,
                strokeWidth: 1.5 * u,
                left: false,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  const _ChevronPainter({
    required this.color,
    required this.strokeWidth,
    required this.left,
  });

  final Color color;
  final double strokeWidth;
  final bool left;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path();
    if (left) {
      path.moveTo(size.width * 0.85, size.height * 0.1);
      path.lineTo(size.width * 0.15, size.height * 0.5);
      path.lineTo(size.width * 0.85, size.height * 0.9);
    } else {
      path.moveTo(size.width * 0.15, size.height * 0.1);
      path.lineTo(size.width * 0.85, size.height * 0.5);
      path.lineTo(size.width * 0.15, size.height * 0.9);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ChevronPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.left != left;
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.color,
    required this.dashed,
    required this.strokeWidth,
    required this.u,
  });

  final Color color;
  final bool dashed;
  final double strokeWidth;
  final double u;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = dashed ? StrokeCap.round : StrokeCap.butt
      ..style = PaintingStyle.stroke;

    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final center = Offset(size.width / 2, size.height / 2);
    if (!dashed) {
      canvas.drawCircle(center, radius, paint);
      return;
    }

    const periodPx = 20.0;
    final circumference = 2 * math.pi * radius;
    final dashCount = math.max(12, (circumference / (periodPx * u)).round());
    final sweep = (2 * math.pi) / dashCount;
    final dashArc = ((10.0 * u - strokeWidth * 0.5) / radius).clamp(
      sweep * 0.25,
      sweep * 0.52,
    );
    final startBase = -math.pi / 2 + (sweep - dashArc) / 2;
    for (var i = 0; i < dashCount; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startBase + i * sweep,
        dashArc,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.dashed != dashed ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.u != u;
}

class _RatingRowData {
  const _RatingRowData({
    required this.rank,
    required this.name,
    required this.xp,
    required this.avatarAsset,
    required this.gapAfter,
    this.isCurrentUser = false,
  });

  final int rank;
  final String name;
  final String xp;
  final String avatarAsset;
  final double gapAfter;
  final bool isCurrentUser;
}
