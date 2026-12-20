import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/evraz/evraz_data.dart';

/// Трёхполосная лента «ЕВРАЗ» с логотипом (как Frame 33 в Фигме: 278x59).
class EvrazRibbonBadge extends StatelessWidget {
  const EvrazRibbonBadge({super.key, this.scale = 1.0});

  final double scale;

  @override
  Widget build(BuildContext context) {
    final isDark = AppVisuals.of(context).dark;
    final w = 278.0 * scale;
    final h = 59.0 * scale;

    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 47.0 * scale,
            top: 0,
            width: 192.0 * scale,
            height: 32.0 * scale,
            child: const ColoredBox(color: EvrazColors.yellow),
          ),
          Positioned(
            left: 0,
            top: 10.0 * scale,
            width: 278.0 * scale,
            height: 31.0 * scale,
            child: const ColoredBox(color: EvrazColors.orange),
          ),
          Positioned(
            left: 12.0 * scale,
            top: 31.0 * scale,
            width: 193.0 * scale,
            height: 28.0 * scale,
            child: const ColoredBox(color: EvrazColors.red),
          ),
          Positioned(
            left: 32.0 * scale,
            top: 18.0 * scale,
            width: 156.0 * scale,
            height: 24.4 * scale,
            child: Image.asset(
              isDark ? AppAssets.evrazLogoDark : AppAssets.evrazLogoLight,
              fit: BoxFit.contain,
              cacheWidth: 480,
              gaplessPlayback: true,
            ),
          ),
        ],
      ),
    );
  }
}

/// Партнёрская карточка маршрута «Металлургический код» на экране «Задания».
class EvrazTaskCard extends StatelessWidget {
  const EvrazTaskCard({
    super.key,
    required this.r,
    required this.onStart,
  });

  final AppResponsive r;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;
    final ribbonScale = r.scale;

    return RepaintBoundary(
      child: Padding(
        padding: EdgeInsets.only(top: r.y(16)),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              height: r.y(163),
              padding: EdgeInsets.fromLTRB(r.x(8), r.y(10), r.x(14), r.y(10)),
              decoration: BoxDecoration(
                color: visuals.card,
                borderRadius: BorderRadius.circular(r.s(15)),
                boxShadow: [
                  BoxShadow(color: visuals.shadow, blurRadius: 4),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: r.x(142),
                    height: r.y(143),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(r.s(10)),
                      border: Border.all(color: EvrazColors.orange, width: 1),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset(
                      AppAssets.evrazTaskThumb,
                      fit: BoxFit.cover,
                      cacheWidth: 480,
                      gaplessPlayback: true,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                  SizedBox(width: r.x(14)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            SizedBox(width: r.x(4)),
                            Container(
                              width: r.s(4),
                              height: r.s(4),
                              decoration: const BoxDecoration(
                                color: Color(0xFFD98200),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const Spacer(),
                            EvrazRewardPill(r: r, text: '+100 XP'),
                            SizedBox(width: r.x(6)),
                            EvrazRewardPill(r: r, text: '+150 Б.'),
                          ],
                        ),
                        SizedBox(height: r.y(7)),
                        Text(
                          'Металлургический код',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Arial',
                            fontSize: r.f(14),
                            height: 16 / 14,
                            fontWeight: FontWeight.w700,
                            color: visuals.heading,
                          ),
                        ),
                        SizedBox(height: r.y(6)),
                        Expanded(
                          child: Text(
                            'Пройди маршрут по достопримечательностям Евраза',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Arial',
                              fontSize: r.f(11),
                              height: 15 / 11,
                              color: isDark
                                  ? const Color(0xFFE8E3E6)
                                  : Colors.black.withValues(alpha: 0.80),
                            ),
                          ),
                        ),
                        PressScale(
                          onTap: onStart,
                          pressedScale: 0.96,
                          child: Container(
                            width: double.infinity,
                            height: r.y(30),
                            padding: EdgeInsets.symmetric(horizontal: r.x(8)),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: EvrazColors.red,
                              borderRadius: BorderRadius.circular(r.s(16)),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Начать маршрут',
                                style: TextStyle(
                                  fontFamily: 'Russo One',
                                  fontSize: r.f(12),
                                  height: 14 / 12,
                                  color: isDark
                                      ? const Color(0xFFE8E3E6)
                                      : Colors.white,
                                  shadows: const [
                                    Shadow(
                                      color: Color(0x40000000),
                                      blurRadius: 11.7,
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
                ],
              ),
            ),
            Positioned(
              left: -r.x(13),
              top: -r.y(16),
              child: IgnorePointer(
                child: EvrazRibbonBadge(scale: ribbonScale),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EvrazRewardPill extends StatelessWidget {
  const EvrazRewardPill({super.key, required this.r, required this.text});

  final AppResponsive r;
  final String text;

  @override
  Widget build(BuildContext context) {
    final isDark = AppVisuals.of(context).dark;
    return Container(
      width: r.x(58),
      height: r.y(24),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: EvrazColors.lilacPill,
        borderRadius: BorderRadius.circular(r.s(50)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: r.x(4)),
          child: Text(
            text,
            maxLines: 1,
            style: TextStyle(
              fontFamily: 'Arial',
              fontSize: r.f(12),
              height: 1.0,
              fontWeight: FontWeight.w700,
              color: isDark ? const Color(0xFFE8E3E6) : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
