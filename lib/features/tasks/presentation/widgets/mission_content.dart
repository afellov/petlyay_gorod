import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';

const _pink = Color(0xFFDC3978);

abstract final class MissionArtwork {
  static const cat = 'assets/images/tasks/mission_cat.png';
  static const surf = 'assets/images/tasks/mission_surf.png';
  static const bardak = 'assets/images/tasks/mission_bardak.png';
  static const cardHalftone = 'assets/images/tasks/mission_card_halftone.png';
}

class MissionBanner extends StatelessWidget {
  const MissionBanner({super.key, required this.r, this.onSpendPoints});
  final AppResponsive r;
  final VoidCallback? onSpendPoints;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;

    return Container(
      height: r.y(152),
      clipBehavior: Clip.antiAlias,
      decoration: _decoration(context, r.s(20)),
      child: LayoutBuilder(
        builder: (context, bounds) {
          return Stack(
            children: [
              Positioned(
                right: -r.x(1.7),
                top: -r.y(1),
                width: r.x(211.7),
                height: r.y(153.3),
                child: IgnorePointer(
                  child: Image.asset(
                    AppAssets.bannerSplatter,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                right: r.x(11),
                top: r.y(13),
                width: r.x(152),
                height: r.y(127),
                child: Image.asset(MissionArtwork.cat, fit: BoxFit.contain),
              ),
              Positioned(
                top: r.y(18),
                left: r.x(14),
                right: r.x(14),
                child: Text(
                  'Хотите потратить баллы?',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: r.f(20),
                    height: 22 / 20,
                    fontWeight: FontWeight.w700,
                    color: visuals.heading,
                  ),
                ),
              ),
              Positioned(
                top: r.y(52),
                left: r.x(14),
                width: (bounds.maxWidth * .49).clamp(0, r.x(191)),
                child: Text(
                  'Обменивайте накопленные баллы на бонусы, скидки или подарки.',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: r.f(12),
                    height: 16 / 12,
                    color: isDark
                        ? const Color(0xFFE8E3E6)
                        : const Color(0xFF4C4C4C),
                  ),
                ),
              ),
              Positioned(
                bottom: r.y(12),
                left: r.x(12),
                child: PressScale(
                  onTap: onSpendPoints,
                  pressedScale: 0.96,
                  child: Container(
                    width: r.x(143),
                    height: r.y(28),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF462134)
                          : const Color(0xFFE56999),
                      borderRadius: BorderRadius.circular(r.s(50)),
                    ),
                    child: Text(
                      'Потратить баллы',
                      style: TextStyle(
                        fontFamily: 'Russo One',
                        fontSize: r.f(12),
                        height: 22 / 12,
                        color: isDark ? const Color(0xFFE8E3E6) : Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class MissionList extends StatelessWidget {
  const MissionList({
    super.key,
    required this.r,
    this.missions = defaultMissions,
    this.onOpenMap,
  });
  final AppResponsive r;
  final List<MissionPreview> missions;
  final VoidCallback? onOpenMap;
  @override
  Widget build(BuildContext context) {
    if (missions.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: r.y(24)),
        child: Center(
          child: Text(
            'По выбранным фильтрам миссий нет',
            style: TextStyle(
              fontFamily: 'Arial',
              fontSize: r.f(14),
              color: AppVisuals.of(context).muted,
            ),
          ),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = r.y(12);
        final twoCols = constraints.maxWidth >= 720.0;
        final cardWidth = twoCols
            ? (constraints.maxWidth - gap) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < missions.length; i++)
              SizedBox(
                width: cardWidth,
                child: StaggeredEntrance(
                  delay: Duration(milliseconds: i * 45),
                  child: MissionCard(
                    mission: missions[i],
                    r: r,
                    onOpenMap: onOpenMap,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class MissionCard extends StatelessWidget {
  const MissionCard({
    super.key,
    required this.mission,
    required this.r,
    this.onOpenMap,
  });
  final MissionPreview mission;
  final AppResponsive r;
  final VoidCallback? onOpenMap;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;

    return Container(
      width: double.infinity,
      height: r.y(154),
      clipBehavior: Clip.antiAlias,
      decoration: _decoration(context, r.s(10), missionCard: true),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: r.x(35),
            child: IgnorePointer(
              child: Image.asset(
                MissionArtwork.cardHalftone,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(r.x(8), r.y(7), r.x(12), r.y(7)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: r.x(188),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(r.s(8)),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          mission.asset,
                          fit: BoxFit.cover,
                        ),
                        Positioned(
                          left: r.x(5),
                          top: r.y(7),
                          child: _Badge(
                            mission.venue,
                            minWidth: r.x(
                              mission.venue == 'бардак' ? 68 : 85,
                            ),
                            radius: r.s(10),
                            foreground: visuals.heading,
                            background: visuals.card,
                            fontFamily: 'UNCAGE',
                            fontSize: mission.venue == 'бардак' ? 12 : 10,
                            r: r,
                          ),
                        ),
                        Positioned(
                          right: r.x(10),
                          top: r.y(7),
                          child: _Badge(
                            mission.reward,
                            minWidth: r.x(51),
                            radius: r.s(50),
                            foreground: _pink,
                            r: r,
                            background: visuals.pill,
                            fontFamily: 'Arial',
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: r.x(12)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: r.y(5)),
                      Padding(
                        padding: EdgeInsets.only(left: r.x(2)),
                        child: Text(
                          mission.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Arial',
                            fontWeight: FontWeight.w700,
                            fontSize: r.f(16),
                            height: 16 / 16,
                            color: visuals.heading,
                          ),
                        ),
                      ),
                      SizedBox(height: r.y(6)),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(left: r.x(2)),
                          child: Text(
                            mission.description,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Arial',
                              fontSize: r.f(12),
                              height: 16 / 12,
                              color: isDark
                                  ? const Color(0xFFE8E3E6)
                                  : Colors.black.withValues(alpha: 0.80),
                            ),
                          ),
                        ),
                      ),
                      PressScale(
                        onTap: onOpenMap,
                        pressedScale: 0.96,
                        child: Container(
                          height: r.y(30),
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(horizontal: r.x(8)),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _pink,
                            borderRadius: BorderRadius.circular(r.s(15)),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Посмотреть на карте',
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
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(
    this.label, {
    required this.foreground,
    required this.r,
    required this.minWidth,
    required this.radius,
    required this.background,
    this.fontFamily = 'UNCAGE',
    this.fontSize = 10,
  });
  final String label;
  final Color foreground, background;
  final AppResponsive r;
  final double minWidth, radius;
  final String fontFamily;
  final double fontSize;
  @override
  Widget build(BuildContext context) => Container(
    height: r.y(17),
    constraints: BoxConstraints(minWidth: minWidth),
    padding: EdgeInsets.symmetric(horizontal: r.x(6)),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(radius),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontFamily: fontFamily,
        fontSize: r.f(fontSize),
        height: 1.0,
        fontWeight: FontWeight.w700,
        color: foreground,
      ),
    ),
  );
}

BoxDecoration _decoration(
  BuildContext context,
  double radius, {
  bool missionCard = false,
}) => BoxDecoration(
  color: missionCard
      ? (Theme.of(context).brightness == Brightness.dark
            ? AppVisuals.darkBase
            : Colors.white)
      : AppVisuals.of(context).card,
  borderRadius: BorderRadius.circular(radius),
  boxShadow: [BoxShadow(color: AppVisuals.of(context).shadow, blurRadius: 4)],
);

class MissionPreview {
  const MissionPreview({
    required this.venue,
    required this.reward,
    required this.title,
    required this.description,
    required this.asset,
  });
  final String venue, reward, title, description, asset;
}

const defaultMissions = <MissionPreview>[
  MissionPreview(
    venue: 'surf coffee',
    reward: '+70 Б.',
    title: 'Купите кофе в Surf Coffee',
    description:
        'Купите любое кофе в Surf coffee и получите за это вознаграждение',
    asset: MissionArtwork.surf,
  ),
  MissionPreview(
    venue: 'бардак',
    reward: '+90 Б.',
    title: 'Купите любое блюдо от 300руб.',
    description:
        'Купите любое блюдо в “Бардак” и получите за это вознаграждение',
    asset: MissionArtwork.bardak,
  ),
];