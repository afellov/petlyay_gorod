import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';

const _pink = Color(0xFFDC3978);

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    this.onShowRating,
    this.onEditData,
  });

  final VoidCallback? onShowRating;
  final VoidCallback? onEditData;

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
              const CustomAppBar(title: 'ПРОФИЛЬ'),
              Expanded(
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      sidePad,
                      r.y(18),
                      sidePad,
                      BottomNavClearance.of(context) + r.y(18),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _ProfileHeader(r: r),
                            SizedBox(height: r.y(22)),
                            _ActionButtonsRow(
                              r: r,
                              onChangePhoto: () => GlassToast.show(
                                context,
                                message: 'Выбор фото профиля',
                                icon: Icons.add_a_photo_outlined,
                              ),
                              onEditData: () {
                                if (onEditData != null) {
                                  onEditData!();
                                } else {
                                  GlassToast.show(
                                    context,
                                    message: 'Редактирование данных',
                                    icon: Icons.edit_outlined,
                                  );
                                }
                              },
                              onShowQr: () => GlassToast.show(
                                context,
                                message: 'Ваш QR-код профиля',
                                icon: Icons.qr_code_2_rounded,
                              ),
                              onSupport: () => GlassToast.show(
                                context,
                                message: 'Чат поддержки',
                                icon: Icons.chat_bubble_outline_rounded,
                              ),
                            ),
                            SizedBox(height: r.y(20)),
                            _StatsCard(r: r),
                            SizedBox(height: r.y(16)),
                            _FavoritesCard(
                              r: r,
                              onTap: () => GlassToast.show(
                                context,
                                message: 'Мои понравившиеся маршруты',
                                icon: Icons.favorite_rounded,
                              ),
                            ),
                            SizedBox(height: r.y(24)),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Рейтинг',
                                  style: TextStyle(
                                    fontFamily: 'Arial',
                                    fontSize: r.f(18),
                                    fontWeight: FontWeight.w700,
                                    color: visuals.heading,
                                  ),
                                ),
                                PressScale(
                                  onTap: onShowRating,
                                  pressedScale: 0.96,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Смотреть весь рейтинг',
                                        style: TextStyle(
                                          fontFamily: 'Arial',
                                          fontSize: r.f(12),
                                          fontWeight: FontWeight.w700,
                                          color: _pink,
                                        ),
                                      ),
                                      SizedBox(width: r.x(3)),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        size: r.s(16),
                                        color: _pink,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: r.y(12)),
                            _RatingSummaryCard(
                              r: r,
                              onTap: onShowRating,
                            ),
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

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.r});

  final AppResponsive r;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final avatarSize = r.s(146, min: 120, max: 164);

    return Column(
      children: [
        Container(
          width: avatarSize,
          height: avatarSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: visuals.card,
            border: Border.all(
              color: visuals.dark
                  ? Colors.white.withValues(alpha: 0.14)
                  : Colors.black.withValues(alpha: 0.12),
              width: 1.5,
            ),
            boxShadow: visuals.cardShadow,
          ),
          clipBehavior: Clip.antiAlias,
          child: Icon(
            Icons.person_rounded,
            size: avatarSize * 0.56,
            color: _pink.withValues(alpha: 0.75),
          ),
        ),
        SizedBox(height: r.y(12)),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: r.x(12),
            vertical: r.y(3),
          ),
          decoration: BoxDecoration(
            color: visuals.pill,
            borderRadius: BorderRadius.circular(r.s(50)),
          ),
          child: Text(
            '@USERNAME',
            style: TextStyle(
              fontFamily: 'UNCAGE',
              fontSize: r.f(10),
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: visuals.dark ? _pink : const Color(0xFF4A4A4A),
            ),
          ),
        ),
        SizedBox(height: r.y(6)),
        Text(
          'NAME',
          style: TextStyle(
            fontFamily: 'UNCAGE',
            fontSize: r.f(32),
            height: 1.05,
            fontWeight: FontWeight.w700,
            color: _pink,
          ),
        ),
      ],
    );
  }
}

class _ActionButtonsRow extends StatelessWidget {
  const _ActionButtonsRow({
    required this.r,
    required this.onChangePhoto,
    required this.onEditData,
    required this.onShowQr,
    required this.onSupport,
  });

  final AppResponsive r;
  final VoidCallback onChangePhoto;
  final VoidCallback onEditData;
  final VoidCallback onShowQr;
  final VoidCallback onSupport;

  @override
  Widget build(BuildContext context) {
    final gap = r.x(10);
    return Row(
      children: [
        Expanded(
          child: _ActionTile(
            r: r,
            icon: Icons.add_a_photo_outlined,
            label: 'Изменить фото',
            onTap: onChangePhoto,
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: _ActionTile(
            r: r,
            icon: Icons.edit_outlined,
            label: 'Изменить данные',
            onTap: onEditData,
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: _ActionTile(
            r: r,
            icon: Icons.qr_code_2_rounded,
            label: 'Qr-код',
            onTap: onShowQr,
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: _ActionTile(
            r: r,
            icon: Icons.chat_bubble_outline_rounded,
            label: 'Поддержка',
            onTap: onSupport,
          ),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.r,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final AppResponsive r;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return PressScale(
      onTap: onTap,
      pressedScale: 0.94,
      child: Container(
        height: r.y(66),
        padding: EdgeInsets.symmetric(horizontal: r.x(4), vertical: r.y(8)),
        decoration: BoxDecoration(
          color: visuals.card,
          borderRadius: BorderRadius.circular(r.s(15)),
          boxShadow: visuals.cardShadow,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: r.s(24), color: visuals.heading),
            SizedBox(height: r.y(6)),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Arial',
                  fontSize: r.f(8.5),
                  fontWeight: FontWeight.w700,
                  color: visuals.heading,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.r});

  final AppResponsive r;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final dividerColor = visuals.heading.withValues(alpha: 0.14);

    return Container(
      height: r.y(52),
      padding: EdgeInsets.symmetric(horizontal: r.x(8)),
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(r.s(12)),
        boxShadow: visuals.cardShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatItem(
              r: r,
              icon: Icons.menu_book_rounded,
              value: '140',
              subtitle: 'заданий',
            ),
          ),
          Container(width: 1, height: r.y(28), color: dividerColor),
          Expanded(
            child: _StatItem(
              r: r,
              icon: Icons.route_rounded,
              value: '350км',
              subtitle: 'пройдено',
            ),
          ),
          Container(width: 1, height: r.y(28), color: dividerColor),
          Expanded(
            child: _StatItem(
              r: r,
              icon: Icons.shopping_bag_outlined,
              value: '3',
              subtitle: 'покупки',
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.r,
    required this.icon,
    required this.value,
    required this.subtitle,
  });

  final AppResponsive r;
  final IconData icon;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: r.s(18), color: _pink),
        SizedBox(width: r.x(8)),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: TextStyle(
                fontFamily: 'Arial',
                fontSize: r.f(13.5),
                height: 1.1,
                fontWeight: FontWeight.w700,
                color: visuals.heading,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontFamily: 'Arial',
                fontSize: r.f(9.5),
                height: 1.15,
                fontWeight: FontWeight.w700,
                color: visuals.muted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FavoritesCard extends StatelessWidget {
  const _FavoritesCard({required this.r, required this.onTap});

  final AppResponsive r;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return PressScale(
      onTap: onTap,
      pressedScale: 0.98,
      child: Container(
        height: r.y(66),
        padding: EdgeInsets.fromLTRB(r.x(10), r.y(8), r.x(14), r.y(8)),
        decoration: BoxDecoration(
          color: visuals.card,
          borderRadius: BorderRadius.circular(r.s(14)),
          boxShadow: visuals.cardShadow,
        ),
        child: Row(
          children: [
            Container(
              width: r.x(76),
              height: r.y(50),
              decoration: BoxDecoration(
                color: visuals.pill,
                borderRadius: BorderRadius.circular(r.s(10)),
              ),
              child: Icon(
                Icons.collections_bookmark_rounded,
                size: r.s(26),
                color: _pink,
              ),
            ),
            SizedBox(width: r.x(16)),
            Expanded(
              child: Text(
                'Мои понравившиеся',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Arial',
                  fontSize: r.f(16),
                  fontWeight: FontWeight.w700,
                  color: visuals.heading,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: r.s(20),
              color: _pink,
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingSummaryCard extends StatelessWidget {
  const _RatingSummaryCard({required this.r, this.onTap});

  final AppResponsive r;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final leftBoxBg = visuals.dark
        ? const Color(0xFF371727)
        : const Color(0xFFFCEAF1);

    return PressScale(
      onTap: onTap,
      pressedScale: 0.985,
      child: Container(
        padding: EdgeInsets.all(r.s(10)),
        decoration: BoxDecoration(
          color: visuals.card,
          borderRadius: BorderRadius.circular(r.s(15)),
          boxShadow: visuals.cardShadow,
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: r.x(122),
                padding: EdgeInsets.symmetric(
                  horizontal: r.x(12),
                  vertical: r.y(12),
                ),
                decoration: BoxDecoration(
                  color: leftBoxBg,
                  borderRadius: BorderRadius.circular(r.s(12)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Ваше место',
                      style: TextStyle(
                        fontFamily: 'Arial',
                        fontSize: r.f(11),
                        fontWeight: FontWeight.w700,
                        color: _pink,
                      ),
                    ),
                    SizedBox(height: r.y(4)),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '35 ',
                            style: TextStyle(
                              fontFamily: 'Arial',
                              fontSize: r.f(22),
                              fontWeight: FontWeight.w700,
                              color: _pink,
                            ),
                          ),
                          TextSpan(
                            text: 'место',
                            style: TextStyle(
                              fontFamily: 'Arial',
                              fontSize: r.f(12),
                              fontWeight: FontWeight.w700,
                              color: _pink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: r.y(10)),
                      child: Container(
                        height: 1,
                        width: r.x(84),
                        color: _pink.withValues(alpha: 0.45),
                      ),
                    ),
                    Text(
                      'Ваш опыт',
                      style: TextStyle(
                        fontFamily: 'Arial',
                        fontSize: r.f(11),
                        fontWeight: FontWeight.w700,
                        color: _pink,
                      ),
                    ),
                    SizedBox(height: r.y(4)),
                    Text(
                      '70 XP',
                      style: TextStyle(
                        fontFamily: 'Arial',
                        fontSize: r.f(13),
                        fontWeight: FontWeight.w700,
                        color: _pink,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: r.x(10),
                  vertical: r.y(14),
                ),
                child: Container(
                  width: 1,
                  color: visuals.heading.withValues(alpha: 0.18),
                ),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _PodiumItem(
                      r: r,
                      rank: 2,
                      name: 'СОБАЧКА',
                      xp: '1950 XP',
                      size: r.s(46),
                      badgeColor: const Color(0xFFD9D9D9),
                      badgeTextColor: Colors.black,
                    ),
                    _PodiumItem(
                      r: r,
                      rank: 1,
                      name: 'КОТ',
                      xp: '2450 XP',
                      size: r.s(64),
                      badgeColor: const Color(0xFFF7B8D0),
                      badgeTextColor: _pink,
                      isFirst: true,
                    ),
                    _PodiumItem(
                      r: r,
                      rank: 3,
                      name: 'КОТИК',
                      xp: '1900 XP',
                      size: r.s(46),
                      badgeColor: const Color(0xFFFFD000),
                      badgeTextColor: Colors.black,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PodiumItem extends StatelessWidget {
  const _PodiumItem({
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
    final badgeSize = isFirst ? r.s(18) : r.s(14);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            CustomPaint(
              painter: _DashedCirclePainter(
                color: visuals.heading.withValues(alpha: isFirst ? 0.8 : 0.45),
                strokeWidth: isFirst ? 1.5 : 1.0,
              ),
              child: Container(
                width: size,
                height: size,
                margin: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: visuals.pill,
                ),
                child: Icon(
                  Icons.pets_rounded,
                  size: size * 0.48,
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
                    fontSize: isFirst ? r.f(10) : r.f(8.5),
                    fontWeight: FontWeight.w700,
                    color: badgeTextColor,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: r.y(6)),
        Text(
          name,
          maxLines: 1,
          style: TextStyle(
            fontFamily: 'UNCAGE',
            fontSize: isFirst ? r.f(13) : r.f(9),
            fontWeight: FontWeight.w700,
            color: visuals.heading,
          ),
        ),
        SizedBox(height: r.y(2)),
        Text(
          xp,
          maxLines: 1,
          style: TextStyle(
            fontFamily: 'Arial',
            fontSize: isFirst ? r.f(9.5) : r.f(8),
            fontWeight: FontWeight.w700,
            color: _pink,
          ),
        ),
      ],
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  const _DashedCirclePainter({
    required this.color,
    required this.strokeWidth,
  });

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final radius = math.min(size.width, size.height) / 2;
    final center = Offset(size.width / 2, size.height / 2);
    const dashCount = 24;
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
  bool shouldRepaint(_DashedCirclePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}