import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/evraz/evraz_data.dart';
import 'package:walk_city/features/evraz/presentation/widgets/evraz_task_card.dart';

/// Нижняя карточка маршрута «Металлургический код» на карте:
/// предпросмотр, активный прогресс и пауза «Продолжить».
class EvrazRouteSheet extends StatelessWidget {
  const EvrazRouteSheet({
    super.key,
    required this.routeActive,
    required this.routePaused,
    required this.completedPoints,
    required this.favorite,
    required this.onToggleFavorite,
    required this.onShare,
    required this.onClose,
    required this.onMinimize,
    required this.onStartOrResume,
    required this.onStop,
    required this.onCheckPoint,
  });

  final bool routeActive;
  final bool routePaused;
  final int completedPoints;
  final bool favorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback onShare;
  final VoidCallback onClose;
  final VoidCallback onMinimize;
  final VoidCallback onStartOrResume;
  final VoidCallback onStop;
  final VoidCallback onCheckPoint;

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive(context);
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;
    final total = evrazWaypoints.length;
    final clamped = completedPoints.clamp(0, total);
    final pct = ((clamped / total) * 100).round();

    if (!routeActive && !routePaused) {
      return _buildPreviewSheet(context, r, visuals, isDark);
    }
    if (routeActive) {
      return _buildActiveSheet(context, r, visuals, isDark, total, clamped, pct);
    }
    return _buildPausedSheet(context, r, visuals, isDark);
  }

  Widget _buildPreviewSheet(
    BuildContext context,
    AppResponsive r,
    AppVisuals visuals,
    bool isDark,
  ) {
    final isLandscape = r.screenWidth > r.screenHeight;
    final bannerH = isLandscape ? r.y(96) : r.y(143);

    return RepaintBoundary(
      child: Padding(
        padding: EdgeInsets.only(top: r.y(10)),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(r.x(8), r.y(12), r.x(8), r.y(12)),
              decoration: BoxDecoration(
                color: visuals.card,
                borderRadius: BorderRadius.circular(r.s(15)),
                boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 8)],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(r.s(10)),
                    child: SizedBox(
                      height: bannerH,
                      child: Image.asset(
                        AppAssets.evrazRouteBanner,
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                        cacheWidth: 960,
                        gaplessPlayback: true,
                      ),
                    ),
                  ),
                  SizedBox(height: r.y(14)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: r.x(4)),
                    child: Row(
                      children: [
                        SizedBox(width: r.x(4)),
                        Container(
                          width: r.s(4),
                          height: r.s(4),
                          decoration: const BoxDecoration(
                            color: EvrazColors.distanceText,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: r.x(6)),
                        Text(
                          '1 км',
                          style: TextStyle(
                            fontFamily: 'Arial',
                            fontSize: r.f(12),
                            fontWeight: FontWeight.w700,
                            color: EvrazColors.distanceText,
                          ),
                        ),
                        const Spacer(),
                        EvrazRewardPill(r: r, text: '+100 XP'),
                        SizedBox(width: r.x(6)),
                        EvrazRewardPill(r: r, text: '+150 Б.'),
                      ],
                    ),
                  ),
                  SizedBox(height: r.y(9)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: r.x(4)),
                    child: Text(
                      'Металлургический код',
                      style: TextStyle(
                        fontFamily: 'Arial',
                        fontSize: r.f(14),
                        fontWeight: FontWeight.w700,
                        color: visuals.heading,
                      ),
                    ),
                  ),
                  SizedBox(height: r.y(8)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: r.x(4)),
                    child: Text(
                      'Пройди маршрут по достопримечательностям Евраза',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Arial',
                        fontSize: r.f(11),
                        color: isDark
                            ? const Color(0xFFE8E3E6)
                            : Colors.black.withValues(alpha: 0.80),
                      ),
                    ),
                  ),
                  SizedBox(height: r.y(14)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: r.x(4)),
                    child: Row(
                      children: [
                        SizedBox(
                          width: r.x(226).clamp(160.0, 260.0),
                          height: r.y(30),
                          child: PressScale(
                            onTap: onStartOrResume,
                            pressedScale: 0.96,
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: EvrazColors.red,
                                borderRadius: BorderRadius.circular(r.s(16)),
                              ),
                              child: Text(
                                'Начать маршрут',
                                style: TextStyle(
                                  fontFamily: 'Russo One',
                                  fontSize: r.f(12),
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const Spacer(),
                        _CoralCircleAction(
                          r: r,
                          onTap: onToggleFavorite,
                          child: Icon(
                            favorite ? Icons.favorite : Icons.favorite_border,
                            color: Colors.white,
                            size: r.s(17),
                          ),
                        ),
                        SizedBox(width: r.x(6)),
                        _CoralCircleAction(
                          r: r,
                          onTap: onShare,
                          child: SvgPicture.asset(
                            AppAssets.share,
                            width: r.s(16),
                            height: r.s(16),
                            colorFilter: const ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: -r.x(7),
              top: -r.y(8),
              child: IgnorePointer(
                child: EvrazRibbonBadge(scale: r.scale),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveSheet(
    BuildContext context,
    AppResponsive r,
    AppVisuals visuals,
    bool isDark,
    int total,
    int clamped,
    int pct,
  ) {
    final compactScale = r.scale * (212 / 278);

    return RepaintBoundary(
      child: Padding(
        padding: EdgeInsets.only(top: r.y(51)),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(r.x(8), r.y(91), r.x(8), r.y(12)),
              decoration: BoxDecoration(
                color: visuals.card,
                borderRadius: BorderRadius.circular(r.s(15)),
                boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 8)],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: r.x(4)),
                    child: Text(
                      'Металлургический код',
                      style: TextStyle(
                        fontFamily: 'Arial',
                        fontSize: r.f(14),
                        fontWeight: FontWeight.w700,
                        color: visuals.heading,
                      ),
                    ),
                  ),
                  SizedBox(height: r.y(12)),
                  Container(
                    height: r.y(58),
                    padding: EdgeInsets.fromLTRB(
                      r.x(12),
                      r.y(6),
                      r.x(16),
                      r.y(12),
                    ),
                    decoration: BoxDecoration(
                      color: EvrazColors.amber,
                      borderRadius: BorderRadius.circular(r.s(15)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Пройдено $clamped/$total точек',
                              style: TextStyle(
                                fontFamily: 'Arial',
                                fontSize: r.f(14),
                                fontWeight: FontWeight.w700,
                                color: EvrazColors.red,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '$pct%',
                              style: TextStyle(
                                fontFamily: 'Arial',
                                fontSize: r.f(14),
                                fontWeight: FontWeight.w700,
                                color: EvrazColors.red,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(r.s(50)),
                          child: SizedBox(
                            height: r.y(12),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ColoredBox(
                                  color: isDark
                                      ? const Color(0xFF1F1A20)
                                      : Colors.white,
                                ),
                                FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: (clamped / total).clamp(0.0, 1.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: EvrazColors.progressRed,
                                      borderRadius: BorderRadius.circular(
                                        r.s(50),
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
                  ),
                  SizedBox(height: r.y(12)),
                  Row(
                    children: [
                      SizedBox(
                        width: r.x(116),
                        height: r.y(30),
                        child: PressScale(
                          onTap: onStop,
                          pressedScale: 0.96,
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: EvrazColors.coral,
                              borderRadius: BorderRadius.circular(r.s(16)),
                            ),
                            child: Text(
                              'Остановить',
                              style: TextStyle(
                                fontFamily: 'Russo One',
                                fontSize: r.f(12),
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: r.x(170),
                        height: r.y(30),
                        child: PressScale(
                          onTap: onCheckPoint,
                          pressedScale: 0.96,
                          child: Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: EvrazColors.red,
                              borderRadius: BorderRadius.circular(r.s(16)),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Padding(
                                padding:
                                    EdgeInsets.symmetric(horizontal: r.x(8)),
                                child: Text(
                                  clamped >= total
                                      ? 'Маршрут пройден!'
                                      : 'Отметить точку',
                                  style: TextStyle(
                                    fontFamily: 'Russo One',
                                    fontSize: r.f(12),
                                    color: Colors.white,
                                  ),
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
            ),
            Positioned(
              left: r.x(14),
              top: -r.y(31),
              width: r.x(299).clamp(210.0, 320.0),
              height: r.y(109),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(r.s(7.6)),
                child: Image.asset(
                  AppAssets.evrazRouteBanner,
                  fit: BoxFit.cover,
                  cacheWidth: 960,
                  gaplessPlayback: true,
                ),
              ),
            ),
            Positioned(
              left: -r.x(1),
              top: -r.y(51),
              child: IgnorePointer(
                child: EvrazRibbonBadge(scale: compactScale),
              ),
            ),
            Positioned(
              right: r.x(8),
              top: r.y(10),
              child: GestureDetector(
                onTap: onMinimize,
                child: Container(
                  width: r.s(32),
                  height: r.s(32),
                  decoration: BoxDecoration(
                    color: visuals.card,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 4)],
                  ),
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    color: visuals.heading,
                    size: r.s(20),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPausedSheet(
    BuildContext context,
    AppResponsive r,
    AppVisuals visuals,
    bool isDark,
  ) {
    final compactScale = r.scale * (212 / 278);

    return RepaintBoundary(
      child: Padding(
        padding: EdgeInsets.only(top: r.y(35)),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(r.x(8), r.y(108), r.x(8), r.y(12)),
              decoration: BoxDecoration(
                color: visuals.card,
                borderRadius: BorderRadius.circular(r.s(15)),
                boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 8)],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: r.x(6)),
                    child: Text(
                      'Металлургический код',
                      style: TextStyle(
                        fontFamily: 'Arial',
                        fontSize: r.f(14),
                        fontWeight: FontWeight.w700,
                        color: visuals.heading,
                      ),
                    ),
                  ),
                  SizedBox(height: r.y(8)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: r.x(6)),
                    child: Text(
                      'Пройди маршрут по достопримечательностям Евраза',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Arial',
                        fontSize: r.f(11),
                        color: isDark
                            ? const Color(0xFFE8E3E6)
                            : Colors.black.withValues(alpha: 0.80),
                      ),
                    ),
                  ),
                  SizedBox(height: r.y(12)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: r.x(4)),
                    child: Row(
                      children: [
                        SizedBox(
                          width: r.x(226).clamp(160.0, 260.0),
                          height: r.y(30),
                          child: PressScale(
                            onTap: onStartOrResume,
                            pressedScale: 0.96,
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: EvrazColors.coral,
                                borderRadius: BorderRadius.circular(r.s(16)),
                              ),
                              child: Text(
                                'Продолжить',
                                style: TextStyle(
                                  fontFamily: 'Russo One',
                                  fontSize: r.f(12),
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const Spacer(),
                        _CoralCircleAction(
                          r: r,
                          onTap: onToggleFavorite,
                          child: Icon(
                            favorite ? Icons.favorite : Icons.favorite_border,
                            color: Colors.white,
                            size: r.s(17),
                          ),
                        ),
                        SizedBox(width: r.x(6)),
                        _CoralCircleAction(
                          r: r,
                          onTap: onShare,
                          child: SvgPicture.asset(
                            AppAssets.share,
                            width: r.s(16),
                            height: r.s(16),
                            colorFilter: const ColorFilter.mode(
                              Colors.white,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: r.x(14),
              top: -r.y(14),
              width: r.x(299).clamp(210.0, 320.0),
              height: r.y(109),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(r.s(7.6)),
                child: Image.asset(
                  AppAssets.evrazRouteBanner,
                  fit: BoxFit.cover,
                  cacheWidth: 960,
                  gaplessPlayback: true,
                ),
              ),
            ),
            Positioned(
              left: -r.x(1),
              top: -r.y(35),
              child: IgnorePointer(
                child: EvrazRibbonBadge(scale: compactScale),
              ),
            ),
            Positioned(
              right: r.x(8),
              top: r.y(8),
              child: GestureDetector(
                onTap: onClose,
                child: Container(
                  width: r.s(32),
                  height: r.s(32),
                  decoration: BoxDecoration(
                    color: visuals.card,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 4)],
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    color: visuals.heading,
                    size: r.s(18),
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

class _CoralCircleAction extends StatelessWidget {
  const _CoralCircleAction({
    required this.r,
    required this.onTap,
    required this.child,
  });

  final AppResponsive r;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      pressedScale: 0.92,
      child: Container(
        width: r.s(32),
        height: r.s(32),
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: EvrazColors.coral,
          shape: BoxShape.circle,
        ),
        child: child,
      ),
    );
  }
}
