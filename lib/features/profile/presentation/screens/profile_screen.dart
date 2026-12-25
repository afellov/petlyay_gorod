import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/state/app_progress_controller.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/mini_game/screens/cat_city_game_screen.dart';
import 'package:walk_city/features/mini_game/sprites/cat_sprites.dart';

const _pink = Color(0xFFDC3978);

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    this.onShowRating,
    this.onEditData,
    this.onShowQr,
    this.onShowFavorites,
    this.onSupport,
    this.onOpenGame,
  });

  final VoidCallback? onShowRating;
  final VoidCallback? onEditData;
  final VoidCallback? onShowQr;
  final VoidCallback? onShowFavorites;
  final VoidCallback? onSupport;
  final VoidCallback? onOpenGame;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final r = AppResponsive(context);
    final isLandscape = CustomBottomNavBar.isLandscapeDock(context);
    final sideActions = isLandscape
        ? 29.0
        : (r.screenWidth <= 500 ? r.x(29) : 29.0);
    final sideMid = isLandscape
        ? 25.0
        : (r.screenWidth <= 500 ? r.x(25) : 25.0);
    final sideRating = isLandscape
        ? 24.0
        : (r.screenWidth <= 500 ? r.x(24) : 24.0);
    final headerGap = isLandscape ? 12.0 : r.y(12);
    final actionsToStatsGap = isLandscape ? 26.0 : r.y(32);
    final statsToFavGap = isLandscape ? 12.0 : r.y(12);
    final favToRatingGap = isLandscape ? 22.0 : r.y(24);
    final maxColW = isLandscape ? 860.0 : 520.0;

    return Scaffold(
      backgroundColor: visuals.page,
      body: Stack(
        children: [
          const AppPageBackground(),
          Column(
            children: [
              const CustomAppBar(title: 'ПРОФИЛЬ'),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    bottom: BottomNavClearance.of(context) + r.y(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _ProfileHeader(r: r, isLandscape: isLandscape),
                      SizedBox(height: headerGap),
                      SafeArea(
                        top: false,
                        bottom: false,
                        child: Center(
                          child: SideRailInset(
                            child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: maxColW),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: sideActions,
                                  ),
                                  child: _ActionButtonsRow(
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
                                    onShowQr: () {
                                      if (onShowQr != null) {
                                        onShowQr!();
                                      } else {
                                        GlassToast.show(
                                          context,
                                          message: 'Ваш QR-код профиля',
                                          icon: Icons.qr_code_2_rounded,
                                        );
                                      }
                                    },
                                    onSupport: () {
                                      if (onSupport != null) {
                                        onSupport!();
                                      } else {
                                        GlassToast.show(
                                          context,
                                          message: 'Чат поддержки',
                                          icon: Icons.chat_bubble_outline_rounded,
                                        );
                                      }
                                    },
                                  ),
                                ),
                                SizedBox(height: actionsToStatsGap),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: sideMid,
                                  ),
                                  child: _StatsCard(r: r),
                                ),
                                SizedBox(height: statsToFavGap),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: sideMid,
                                  ),
                                  child: _FavoritesCard(
                                    r: r,
                                    onTap: () {
                                      if (onShowFavorites != null) {
                                        onShowFavorites!();
                                      } else {
                                        GlassToast.show(
                                          context,
                                          message: 'Мои понравившиеся маршруты',
                                          icon: Icons.favorite_rounded,
                                        );
                                      }
                                    },
                                  ),
                                ),
                                SizedBox(height: favToRatingGap),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: sideRating,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(
                                          left: r.x(11),
                                          right: r.x(12),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Text(
                                              'Рейтинг',
                                              style: TextStyle(
                                                fontFamily: 'Arial',
                                                fontSize: r.f(17),
                                                height: 16 / 17,
                                                fontWeight: FontWeight.w700,
                                                color: visuals.heading,
                                              ),
                                            ),
                                            Flexible(
                                              child: PressScale(
                                                onTap: onShowRating,
                                                pressedScale: 0.96,
                                                child: FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  alignment:
                                                      Alignment.centerRight,
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Text(
                                                        'Смотреть весь рейтинг',
                                                        style: TextStyle(
                                                          fontFamily: 'Arial',
                                                          fontSize: r.f(12),
                                                          height: 16 / 12,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: _pink,
                                                        ),
                                                      ),
                                                      SizedBox(width: r.x(3)),
                                                      Icon(
                                                        Icons
                                                            .chevron_right_rounded,
                                                        size: r.s(14),
                                                        color: _pink,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: r.y(14)),
                                      _RatingSummaryCard(
                                        r: r,
                                        onTap: onShowRating,
                                      ),
                                      SizedBox(height: r.y(14)),
                                      _GameEntryBanner(
                                        r: r,
                                        onTap: onOpenGame ??
                                            () => Navigator.of(context).push(
                                              MaterialPageRoute<void>(
                                                builder: (_) =>
                                                    const CatCityGameScreen(),
                                              ),
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      ),
                    ],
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
  const _ProfileHeader({required this.r, required this.isLandscape});

  final AppResponsive r;
  final bool isLandscape;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;
    final avatarSize = isLandscape
        ? 124.0
        : r.s(150, min: 120, max: 164);
    final topPad = isLandscape ? 14.0 : r.y(24);
    final minH = isLandscape ? 216.0 : r.y(248);

    final leftRail = BottomNavClearance.leftOf(context);
    final rightRail = BottomNavClearance.rightOf(context);

    return RepaintBoundary(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minH),
        child: LayoutBuilder(
        builder: (context, constraints) {
          final fullW = constraints.maxWidth;
          final avatarCenterX = leftRail + (fullW - leftRail - rightRail) * 0.5;
          final avatarCenterY = topPad + avatarSize * 0.5;
          final glowScale = avatarSize / 150.0;

          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: _RepeatingPawTrail(
                    width: fullW,
                    avatarCenterX: avatarCenterX,
                    avatarCenterY: avatarCenterY,
                    isDark: isDark,
                  ),
                ),
              ),
                SideRailInset(
                  child: Padding(
                    padding: EdgeInsets.only(top: topPad),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: avatarSize,
                        height: avatarSize,
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            Positioned(
                              left: -89.0 * glowScale,
                              top: -32.0 * glowScale,
                              width: 304.4 * glowScale,
                              height: 237.1 * glowScale,
                              child: IgnorePointer(
                                child: Image.asset(
                                  AppAssets.profileAvatarGlowOuter,
                                  fit: BoxFit.fill,
                                  cacheWidth: 720,
                                  gaplessPlayback: true,
                                ),
                              ),
                            ),
                            Positioned(
                              left: -9.9 * glowScale,
                              top: -17.8 * glowScale,
                              width: 183.1 * glowScale,
                              height: 183.1 * glowScale,
                              child: IgnorePointer(
                                child: Image.asset(
                                  AppAssets.profileAvatarGlowInner,
                                  fit: BoxFit.fill,
                                  cacheWidth: 540,
                                  gaplessPlayback: true,
                                ),
                              ),
                            ),
                            Container(
                              width: avatarSize,
                              height: avatarSize,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: visuals.card,
                                border: Border.all(
                                  color: Colors.black,
                                  width: 1,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.asset(
                                AppAssets.profileAvatarSample,
                                fit: BoxFit.cover,
                                cacheWidth: 420,
                                gaplessPlayback: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: isLandscape ? 8.0 : r.y(12)),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            constraints: BoxConstraints(minWidth: r.x(73)),
                            height: r.y(15),
                            padding: EdgeInsets.symmetric(
                              horizontal: r.x(10),
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF371727)
                                  : const Color(0xFFF7D6E3),
                              borderRadius: BorderRadius.circular(r.s(15)),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '@username',
                              style: TextStyle(
                                fontFamily: 'UNCAGE',
                                fontSize: r.f(9),
                                height: 1.0,
                                fontWeight: FontWeight.w700,
                                letterSpacing: r.f(0.27),
                                color: isDark
                                    ? _pink
                                    : const Color(0xFF3E2E34),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: isLandscape ? 7.0 : r.y(10)),
                      Text(
                        'NAME',
                        textHeightBehavior: const TextHeightBehavior(
                          applyHeightToFirstAscent: false,
                          applyHeightToLastDescent: false,
                        ),
                        style: TextStyle(
                          fontFamily: 'UNCAGE',
                          fontSize: isLandscape ? 34.0 : r.f(40),
                          height: 1.0,
                          fontWeight: FontWeight.w700,
                          letterSpacing: r.f(1.2),
                          color: _pink,
                        ),
                      ),
                      ],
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
    final gap = r.x(12);
    return Row(
      children: [
        Expanded(
          child: _ActionTile(
            r: r,
            iconAsset: AppAssets.profileActionCamera,
            label: 'Изменить фото',
            onTap: onChangePhoto,
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: _ActionTile(
            r: r,
            iconAsset: AppAssets.profileActionEdit,
            label: 'Изменить данные',
            onTap: onEditData,
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: _ActionTile(
            r: r,
            iconAsset: AppAssets.profileActionQr,
            label: 'Qr-код',
            onTap: onShowQr,
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: _ActionTile(
            r: r,
            iconAsset: AppAssets.profileActionSupport,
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
    required this.iconAsset,
    required this.label,
    required this.onTap,
  });

  final AppResponsive r;
  final String iconAsset;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return PressScale(
      onTap: onTap,
      pressedScale: 0.94,
      child: Container(
        height: r.y(64),
        padding: EdgeInsets.fromLTRB(r.x(3), r.y(7), r.x(3), r.y(6)),
        decoration: BoxDecoration(
          color: visuals.card,
          borderRadius: BorderRadius.circular(r.s(15)),
          boxShadow: visuals.cardShadow,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              iconAsset,
              width: r.s(32),
              height: r.s(32),
              colorFilter: ColorFilter.mode(visuals.heading, BlendMode.srcIn),
            ),
            SizedBox(height: r.y(2)),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Arial',
                  fontSize: r.f(7.5),
                  fontWeight: FontWeight.w700,
                  letterSpacing: r.f(0.21),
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
    const dividerColor = Color(0xFF9E9E9E);

    return ListenableBuilder(
      listenable: AppProgressController.instance,
      builder: (context, _) {
        final progress = AppProgressController.instance;
        final km = (progress.walkedMeters / 1000.0).round();
        return Container(
          height: r.y(42),
          decoration: BoxDecoration(
            color: visuals.card,
            borderRadius: BorderRadius.circular(r.s(10)),
            boxShadow: visuals.cardShadow,
          ),
          child: Row(
            children: [
              Expanded(
                child: _StatItem(
                  r: r,
                  iconAsset: AppAssets.profileStatTasks,
                  iconSize: 20,
                  value: '${progress.completedRoutesCount}',
                  subtitle: 'заданий',
                ),
              ),
              Container(width: 0.5, height: r.y(42), color: dividerColor),
              Expanded(
                child: _StatItem(
                  r: r,
                  iconAsset: AppAssets.profileStatRoute,
                  iconSize: 20,
                  value: '$kmкм',
                  subtitle: 'пройдено',
                ),
              ),
              Container(width: 0.5, height: r.y(42), color: dividerColor),
              Expanded(
                child: _StatItem(
                  r: r,
                  iconAsset: AppAssets.profileStatShop,
                  iconSize: 17,
                  value: '${progress.purchasesCount}',
                  subtitle: 'покупки',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.r,
    required this.iconAsset,
    required this.iconSize,
    required this.value,
    required this.subtitle,
  });

  final AppResponsive r;
  final String iconAsset;
  final double iconSize;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: r.x(8)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            iconAsset,
            width: r.s(iconSize),
            height: r.s(iconSize),
          ),
          SizedBox(width: r.x(10)),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: r.f(14),
                      height: 12 / 14,
                      fontWeight: FontWeight.w700,
                      color: visuals.heading,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: r.f(10),
                      height: 12 / 10,
                      fontWeight: FontWeight.w700,
                      color: visuals.heading,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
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
    final isDark = visuals.dark;

    return PressScale(
      onTap: onTap,
      pressedScale: 0.98,
      child: Container(
        height: r.y(64),
        padding: EdgeInsets.fromLTRB(r.x(4), r.y(4), r.x(15), r.y(4)),
        decoration: BoxDecoration(
          color: visuals.card,
          borderRadius: BorderRadius.circular(r.s(10)),
          boxShadow: visuals.cardShadow,
        ),
        child: Row(
          children: [
            SizedBox(
              width: r.x(87),
              height: r.y(56),
              child: Image.asset(
                isDark
                    ? AppAssets.profileFavGroupDark
                    : AppAssets.profileFavGroupLight,
                fit: BoxFit.contain,
                cacheWidth: 320,
                gaplessPlayback: true,
              ),
            ),
            SizedBox(width: r.x(19)),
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
              size: r.s(16),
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
    final isDark = visuals.dark;
    final leftBoxBg = isDark
        ? const Color(0xFF371727)
        : const Color(0xFFFBEBF1);

    return PressScale(
      onTap: onTap,
      pressedScale: 0.985,
      child: Container(
        height: r.y(146),
        padding: EdgeInsets.fromLTRB(r.x(9), r.y(9), r.x(14), r.y(9)),
        decoration: BoxDecoration(
          color: visuals.card,
          borderRadius: BorderRadius.circular(r.s(10)),
          boxShadow: visuals.cardShadow,
        ),
        child: Row(
          children: [
            Container(
              width: r.x(121),
              height: r.y(128),
              padding: EdgeInsets.symmetric(
                horizontal: r.x(13),
                vertical: r.y(7),
              ),
              decoration: BoxDecoration(
                color: leftBoxBg,
                borderRadius: BorderRadius.circular(r.s(8)),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Ваше место',
                      style: TextStyle(
                        fontFamily: 'Arial',
                        fontSize: r.f(12),
                        height: 16 / 12,
                        fontWeight: FontWeight.w700,
                        color: _pink,
                      ),
                    ),
                    SizedBox(height: r.y(3)),
                    ListenableBuilder(
                      listenable: AppProgressController.instance,
                      builder: (context, _) {
                        final progress = AppProgressController.instance;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: '${progress.rankPlace}',
                                    style: TextStyle(
                                      fontFamily: 'Arial',
                                      fontSize: r.f(22),
                                      height: 16 / 22,
                                      fontWeight: FontWeight.w700,
                                      color: _pink,
                                    ),
                                  ),
                                  TextSpan(
                                    text: ' место',
                                    style: TextStyle(
                                      fontFamily: 'Arial',
                                      fontSize: r.f(12),
                                      height: 16 / 12,
                                      fontWeight: FontWeight.w700,
                                      color: _pink,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: r.y(6)),
                              child: Container(
                                height: 1,
                                width: r.x(89),
                                color: _pink,
                              ),
                            ),
                            Text(
                              'Ваш опыт',
                              style: TextStyle(
                                fontFamily: 'Arial',
                                fontSize: r.f(12),
                                height: 16 / 12,
                                fontWeight: FontWeight.w700,
                                color: _pink,
                              ),
                            ),
                            SizedBox(height: r.y(4)),
                            Text(
                              '${progress.xp} ХР',
                              style: TextStyle(
                                fontFamily: 'Arial',
                                fontSize: r.f(12),
                                height: 16 / 12,
                                fontWeight: FontWeight.w700,
                                color: _pink,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: r.x(12)),
            Container(
              width: 1,
              height: r.y(75.7),
              color: const Color(0xFF9E9E9E),
            ),
            SizedBox(width: r.x(24)),
            Expanded(
              child: Image.asset(
                isDark
                    ? AppAssets.profilePodiumDark
                    : AppAssets.profilePodiumLight,
                height: r.y(122),
                fit: BoxFit.contain,
                cacheWidth: 640,
                gaplessPlayback: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameEntryBanner extends StatelessWidget {
  const _GameEntryBanner({required this.r, required this.onTap});

  final AppResponsive r;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;
    return PressScale(
      onTap: onTap,
      pressedScale: 0.985,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: r.x(12), vertical: r.y(10)),
        decoration: BoxDecoration(
          color: visuals.card,
          borderRadius: BorderRadius.circular(r.s(12)),
          border: Border.all(color: _pink.withValues(alpha: isDark ? 0.36 : 0.24)),
          boxShadow: visuals.cardShadow,
        ),
        child: Row(
          children: [
            Container(
              width: r.s(44),
              height: r.s(44),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF281622) : const Color(0xFFFDF0F5),
                borderRadius: BorderRadius.circular(r.s(10)),
              ),
              alignment: Alignment.center,
              child: const SizedBox(
                width: 28,
                height: 32,
                child: CustomPaint(painter: _CatIconPainter()),
              ),
            ),
            SizedBox(width: r.x(12)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Кот и тайны Новокузнецка',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: r.f(14, min: 12, max: 16),
                      fontWeight: FontWeight.w700,
                      color: visuals.heading,
                    ),
                  ),
                  SizedBox(height: r.y(2)),
                  Text(
                    'Ящики, кассиры, QR-бонусы • 3 локации',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: r.f(11.5, min: 10, max: 13),
                      color: visuals.muted,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: r.x(8)),
            Container(
              padding: EdgeInsets.symmetric(horizontal: r.x(12), vertical: r.y(7)),
              decoration: BoxDecoration(
                color: _pink,
                borderRadius: BorderRadius.circular(r.s(20)),
              ),
              child: Text(
                'Играть',
                style: TextStyle(
                  fontFamily: 'Arial',
                  fontSize: r.f(12, min: 10.5, max: 13.5),
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CatIconPainter extends CustomPainter {
  const _CatIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = (size.height / 20.0).floorToDouble().clamp(1.0, 2.0);
    drawPixelMatrix(
      canvas: canvas,
      rows: CatSprites.idle0,
      palette: CatSprites.catPalette,
      x: (size.width - 18 * s) * 0.5,
      y: (size.height - 20 * s) * 0.5,
      pixelSize: s,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Renders the exact complete 3-paw Figma groups (pink left, dark/light right)
/// at their exact native Figma size and positions relative to the avatar, and
/// repeats them cleanly left and right (NO mirroring, NO scaling, NO clipped
/// half-paws) until both screen edges are filled.
class _RepeatingPawTrail extends StatelessWidget {
  const _RepeatingPawTrail({
    required this.width,
    required this.avatarCenterX,
    required this.avatarCenterY,
    required this.isDark,
  });

  final double width;
  final double avatarCenterX;
  final double avatarCenterY;
  final bool isDark;

  // Exact dimensions of clean unclipped Figma paw groups (@2x -> logical):
  // Left pink 3-paw:   x=18..312,  y=316..514 -> 147x99  at centerLeft + 9,   centerTop + 158
  // Right dark 2-paw:  x=646..830, y=298..522 -> 92x112  at centerLeft + 323, centerTop + 149
  static const double _leftW = 147.0;
  static const double _leftH = 99.0;
  static const double _leftStep = 148.0;
  static const double _rightW = 92.0;
  static const double _rightH = 112.0;
  static const double _rightStep = 104.0;

  @override
  Widget build(BuildContext context) {
    final leftBandAsset = isDark
        ? AppAssets.profilePawBandLeftDark
        : AppAssets.profilePawBandLeftLight;
    final rightBandAsset = isDark
        ? AppAssets.profilePawBandRightDark
        : AppAssets.profilePawBandRightLight;

    final centerLeft = avatarCenterX - 220.0;
    final centerTop = avatarCenterY - 209.0;
    final leftBaseX = centerLeft + 9.0;
    final leftTop = centerTop + 158.0;
    final rightBaseX = avatarCenterX + 64.0;
    final rightTop = centerTop + 149.0;

    final children = <Widget>[];

    // Repeat complete pink 3-paw group leftward to x <= -_leftW (no mirroring).
    for (var i = 0; ; i++) {
      final tileLeft = leftBaseX - i * _leftStep;
      if (tileLeft + _leftW <= 0) break;
      children.add(
        Positioned(
          left: tileLeft,
          top: leftTop,
          width: _leftW,
          height: _leftH,
          child: Image.asset(
            leftBandAsset,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.high,
            gaplessPlayback: true,
          ),
        ),
      );
    }

    // Repeat complete dark/light 3-paw group rightward to x >= width (no mirroring).
    for (var i = 0; ; i++) {
      final tileLeft = rightBaseX + i * _rightStep;
      if (tileLeft >= width) break;
      children.add(
        Positioned(
          left: tileLeft,
          top: rightTop,
          width: _rightW,
          height: _rightH,
          child: Image.asset(
            rightBandAsset,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.high,
            gaplessPlayback: true,
          ),
        ),
      );
    }

    return Stack(clipBehavior: Clip.none, children: children);
  }
}
