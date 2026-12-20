import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/events/data/event_data.dart';

const _pink = AppVisuals.accent;

class EventsSection extends StatelessWidget {
  const EventsSection({
    super.key,
    required this.r,
    required this.gridMode,
    this.onShowAll,
    this.onOpenEvent,
  });

  final AppResponsive r;
  final bool gridMode;
  final VoidCallback? onShowAll;
  final ValueChanged<int>? onOpenEvent;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(r.x(5), 0, r.x(15), 0),
          child: SizedBox(
            height: r.y(54),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'АФИША',
                    style: TextStyle(
                      fontFamily: 'UNCAGE',
                      fontSize: r.f(22, min: 17, max: 26),
                      height: 1.05,
                      letterSpacing: r.f(0.66, min: 0.45, max: 0.85),
                      color: visuals.heading,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                PressScale(
                  onTap: onShowAll,
                  pressedScale: 0.95,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: r.y(4)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Смотреть все',
                          style: TextStyle(
                            fontFamily: 'Arial',
                            color: _pink,
                            fontSize: r.f(12, min: 10, max: 14),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: r.x(4)),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: r.s(8, min: 7, max: 10),
                          color: _pink,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: r.y(4)),
        if (gridMode)
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 12.0;
              final cols = constraints.maxWidth >= 260.0 ? 2 : 1;
              final cardWidth =
                  (constraints.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (var i = 0; i < homeEvents.length; i++)
                    _EventCard(
                      r: r,
                      event: homeEvents[i],
                      width: cardWidth,
                      onTap: () => onOpenEvent != null
                          ? onOpenEvent!(i)
                          : onShowAll?.call(),
                    ),
                ],
              );
            },
          )
        else
          SizedBox(
            height: r.s(208),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: homeEvents.length,
              separatorBuilder: (_, _) => SizedBox(width: r.x(12)),
              itemBuilder: (context, i) => RepaintBoundary(
                child: _EventCard(
                  r: r,
                  event: homeEvents[i],
                  width: r.screenWidth <= 480 ? r.s(166.33) : 186.0,
                  onTap: () => onOpenEvent != null
                      ? onOpenEvent!(i)
                      : onShowAll?.call(),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.r,
    required this.event,
    required this.width,
    this.onTap,
  });

  final AppResponsive r;
  final EventData event;
  final double width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return PressScale(
      onTap: onTap,
      pressedScale: 0.97,
      child: SizedBox(
        width: width,
        height: r.s(200),
        child: Container(
          decoration: BoxDecoration(
            color: visuals.card,
            borderRadius: BorderRadius.circular(r.s(15, min: 11, max: 19)),
            boxShadow: [
              BoxShadow(
                color: visuals.dark
                    ? Colors.white.withValues(alpha: 0.16)
                    : visuals.shadow,
                blurRadius: 4,
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Image.asset(
                    event.asset,
                    width: double.infinity,
                    height: r.s(121.85),
                    cacheWidth: 540,
                    gaplessPlayback: true,
                    fit: BoxFit.cover,
                  ),
                  Positioned(
                    left: r.s(6.54),
                    top: r.s(6.47),
                    child: Container(
                      constraints: BoxConstraints(minWidth: r.s(33.86)),
                      height: r.s(39.15),
                      padding: EdgeInsets.symmetric(horizontal: r.s(4)),
                      decoration: BoxDecoration(
                        color: visuals.card,
                        borderRadius: BorderRadius.circular(r.s(8)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            event.day,
                            textHeightBehavior: const TextHeightBehavior(
                              applyHeightToFirstAscent: false,
                              applyHeightToLastDescent: false,
                            ),
                            style: TextStyle(
                              color: _pink,
                              fontFamily: 'Russo One',
                              fontSize: r.f(17, min: 14, max: 21),
                              height: 1.0,
                            ),
                          ),
                          SizedBox(height: r.s(2)),
                          Text(
                            event.month,
                            textHeightBehavior: const TextHeightBehavior(
                              applyHeightToFirstAscent: false,
                              applyHeightToLastDescent: false,
                            ),
                            style: TextStyle(
                              fontFamily: 'Arial',
                              fontSize: r.f(10, min: 8.5, max: 12),
                              height: 1.0,
                              fontWeight: FontWeight.w700,
                              color: visuals.heading,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: r.s(12.33),
                    top: r.s(115),
                    child: Container(
                      constraints: BoxConstraints(minWidth: r.s(51)),
                      height: r.s(14, min: 12, max: 18),
                      padding: EdgeInsets.symmetric(horizontal: r.s(8)),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: visuals.pill,
                        borderRadius: BorderRadius.circular(r.s(50)),
                      ),
                      child: Text(
                        event.kind,
                        textHeightBehavior: const TextHeightBehavior(
                          applyHeightToFirstAscent: false,
                          applyHeightToLastDescent: false,
                        ),
                        style: TextStyle(
                          fontFamily: 'Arial',
                          color: _pink,
                          fontSize: r.f(10, min: 8.5, max: 12),
                          height: 1.0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    r.s(12.54),
                    r.s(9.37),
                    r.s(2),
                    r.s(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Arial',
                          fontSize: r.f(14, min: 11.5, max: 17),
                          height: 16 / 14,
                          fontWeight: FontWeight.w700,
                          color: visuals.heading,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          SvgPicture.asset(
                            AppAssets.mapPin,
                            width: r.s(12, min: 10, max: 15),
                            height: r.s(12, min: 10, max: 15),
                          ),
                          SizedBox(width: r.x(6)),
                          Expanded(
                            child: Text(
                              event.place,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Arial',
                                fontSize: r.f(8, min: 7.5, max: 10.5),
                                fontWeight: FontWeight.w700,
                                color: visuals.dark
                                    ? visuals.heading
                                    : Colors.black.withValues(alpha: 0.80),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
