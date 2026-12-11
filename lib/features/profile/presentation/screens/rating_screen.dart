import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';

const _pink = Color(0xFFDC3978);

class RatingScreen extends StatelessWidget {
  const RatingScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  static const _rows = <_RatingRowData>[
    _RatingRowData(rank: 4, name: 'НЕ ПОМНЮ ИМЯ', xp: '1850 XP'),
    _RatingRowData(rank: 5, name: 'МИСТЕР БИСТ', xp: '1700 XP'),
    _RatingRowData(rank: 6, name: 'ЕГОР КРИД', xp: '980 XP'),
    _RatingRowData(rank: 7, name: 'ИГОРЬ СИНЯК', xp: '950 XP'),
    _RatingRowData(rank: 8, name: 'УРАЛЬСКИЕ ПЕЛЬМЕНИ', xp: '850 XP'),
    _RatingRowData(rank: 35, name: 'NAME', xp: '70 XP', isCurrentUser: true),
  ];

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final r = AppResponsive(context);
    final sidePad = r.screenWidth <= 500 ? r.x(16) : 16.0;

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
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      sidePad,
                      r.y(12),
                      sidePad,
                      BottomNavClearance.of(context) + r.y(16),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: _BackBox(r: r, onTap: onBack),
                            ),
                            SizedBox(height: r.y(10)),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                _TopPodium(
                                  r: r,
                                  rank: 2,
                                  name: 'СОБАЧКА',
                                  xp: '1950 XP',
                                  size: r.s(86),
                                  badgeColor: const Color(0xFFD9D9D9),
                                  badgeTextColor: Colors.black,
                                ),
                                _TopPodium(
                                  r: r,
                                  rank: 1,
                                  name: 'КОТ',
                                  xp: '2450 XP',
                                  size: r.s(122),
                                  badgeColor: const Color(0xFFF7B8D0),
                                  badgeTextColor: _pink,
                                  isFirst: true,
                                ),
                                _TopPodium(
                                  r: r,
                                  rank: 3,
                                  name: 'КОТИК',
                                  xp: '1900 XP',
                                  size: r.s(86),
                                  badgeColor: const Color(0xFFFFD000),
                                  badgeTextColor: Colors.black,
                                ),
                              ],
                            ),
                            SizedBox(height: r.y(22)),
                            for (var i = 0; i < _rows.length; i++) ...[
                              _RatingListTile(r: r, item: _rows[i]),
                              if (i < _rows.length - 1)
                                SizedBox(height: r.y(12)),
                            ],
                          ],
                        ),
                      ),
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

class _BackBox extends StatelessWidget {
  const _BackBox({required this.r, required this.onTap});

  final AppResponsive r;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return PressScale(
      onTap: onTap,
      pressedScale: 0.92,
      child: Container(
        width: r.s(32),
        height: r.s(32),
        decoration: BoxDecoration(
          color: visuals.card,
          borderRadius: BorderRadius.circular(r.s(6)),
          boxShadow: visuals.cardShadow,
        ),
        child: Icon(Icons.chevron_left, size: r.s(22), color: visuals.heading),
      ),
    );
  }
}

class _TopPodium extends StatelessWidget {
  const _TopPodium({
    required this.r,
    required this.rank,
    required this.name,
    required this.xp,
    required this.size,
    required this.badgeColor,
    required this.badgeTextColor,
    this.isFirst = false,
  });

  final AppResponsive r;
  final int rank;
  final String name;
  final String xp;
  final double size;
  final Color badgeColor;
  final Color badgeTextColor;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final badgeSize = isFirst ? r.s(26) : r.s(20);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            CustomPaint(
              painter: _RingPainter(
                color: visuals.heading.withValues(alpha: isFirst ? 0.85 : 0.45),
                dashed: isFirst,
                strokeWidth: isFirst ? 2.0 : 1.2,
              ),
              child: Container(
                width: size,
                height: size,
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: visuals.pill,
                  boxShadow: visuals.cardShadow,
                ),
                child: Icon(
                  Icons.pets_rounded,
                  size: size * 0.45,
                  color: _pink,
                ),
              ),
            ),
            Positioned(
              top: -badgeSize * 0.35,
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
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: isFirst ? r.f(14) : r.f(11),
                    fontWeight: FontWeight.w700,
                    color: badgeTextColor,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: r.y(8)),
        Text(
          name,
          style: TextStyle(
            fontFamily: 'UNCAGE',
            fontSize: isFirst ? r.f(22) : r.f(13),
            fontWeight: FontWeight.w700,
            color: visuals.heading,
          ),
        ),
        SizedBox(height: r.y(3)),
        Text(
          xp,
          style: TextStyle(
            fontFamily: 'Arial',
            fontSize: isFirst ? r.f(13) : r.f(11),
            fontWeight: FontWeight.w700,
            color: _pink,
          ),
        ),
      ],
    );
  }
}

class _RatingListTile extends StatelessWidget {
  const _RatingListTile({required this.r, required this.item});

  final AppResponsive r;
  final _RatingRowData item;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final bg = item.isCurrentUser
        ? (visuals.dark ? const Color(0xFF371727) : const Color(0xFFFCEAF1))
        : visuals.card;

    return Container(
      height: r.y(60),
      padding: EdgeInsets.symmetric(horizontal: r.x(14)),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(r.s(12)),
        boxShadow: visuals.cardShadow,
      ),
      child: Row(
        children: [
          SizedBox(
            width: r.x(28),
            child: Text(
              '${item.rank}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Arial',
                fontSize: r.f(16),
                fontWeight: FontWeight.w700,
                color: visuals.heading,
              ),
            ),
          ),
          SizedBox(width: r.x(10)),
          Container(
            width: r.s(40),
            height: r.s(40),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: visuals.pill,
            ),
            child: Icon(Icons.person_rounded, size: r.s(22), color: _pink),
          ),
          SizedBox(width: r.x(14)),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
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
                          fontSize: r.f(13),
                          fontWeight: FontWeight.w700,
                          color: visuals.heading,
                        ),
                      ),
                      if (item.isCurrentUser)
                        TextSpan(
                          text: ' (ВЫ)',
                          style: TextStyle(
                            fontFamily: 'UNCAGE',
                            fontSize: r.f(13),
                            fontWeight: FontWeight.w700,
                            color: _pink,
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(height: r.y(3)),
                Text(
                  item.xp,
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: r.f(11),
                    fontWeight: FontWeight.w700,
                    color: _pink,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, size: r.s(22), color: visuals.heading),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.color,
    required this.dashed,
    required this.strokeWidth,
  });

  final Color color;
  final bool dashed;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final radius = math.min(size.width, size.height) / 2;
    final center = Offset(size.width / 2, size.height / 2);
    if (!dashed) {
      canvas.drawCircle(center, radius, paint);
      return;
    }
    const dashCount = 28;
    const sweep = (2 * math.pi) / dashCount;
    for (var i = 0; i < dashCount; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * sweep,
        sweep * 0.55,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.dashed != dashed ||
      oldDelegate.strokeWidth != strokeWidth;
}

class _RatingRowData {
  const _RatingRowData({
    required this.rank,
    required this.name,
    required this.xp,
    this.isCurrentUser = false,
  });

  final int rank;
  final String name;
  final String xp;
  final bool isCurrentUser;
}