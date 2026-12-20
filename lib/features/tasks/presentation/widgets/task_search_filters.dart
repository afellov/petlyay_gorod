import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';

const _pink = Color(0xFFDC3978);

class TaskSearchFilters extends StatelessWidget {
  const TaskSearchFilters({
    super.key,
    required this.r,
    required this.searchOpen,
    required this.nearbyOnly,
    required this.fastOnly,
    required this.onToggleSearch,
    required this.onResetFilters,
    required this.onToggleNearby,
    required this.onToggleFast,
  });

  final AppResponsive r;
  final bool searchOpen;
  final bool nearbyOnly;
  final bool fastOnly;
  final VoidCallback onToggleSearch;
  final VoidCallback onResetFilters;
  final VoidCallback onToggleNearby;
  final VoidCallback onToggleFast;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final hasFilters = nearbyOnly || fastOnly;
    return Row(
      children: [
        PressScale(
          onTap: onToggleSearch,
          pressedScale: 0.94,
          child: _FilterBox(
            width: r.x(50),
            height: r.y(40),
            radius: r.s(15),
            highlighted: searchOpen,
            child: SvgPicture.asset(
              AppAssets.search,
              width: r.s(24),
              colorFilter: ColorFilter.mode(
                searchOpen ? _pink : visuals.heading,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
        SizedBox(width: r.x(12)),
        PressScale(
          onTap: onResetFilters,
          pressedScale: 0.94,
          child: _FilterBox(
            width: r.x(50),
            height: r.y(40),
            radius: r.s(15),
            highlighted: hasFilters,
            child: SvgPicture.asset(
              AppAssets.filter,
              width: r.s(24),
              colorFilter: ColorFilter.mode(
                hasFilters ? _pink : visuals.heading,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
        SizedBox(width: r.x(12)),
        PressScale(
          onTap: onToggleNearby,
          pressedScale: 0.95,
          child: _FilterBox(
            width: r.x(88),
            height: r.y(32),
            radius: r.s(10),
            highlighted: nearbyOnly,
            child: Text(
              'Рядом',
              style: TextStyle(
                fontFamily: 'Arial',
                fontSize: r.f(14),
                height: 16 / 14,
                fontWeight: FontWeight.w700,
                color: nearbyOnly ? _pink : visuals.heading,
              ),
            ),
          ),
        ),
        SizedBox(width: r.x(12)),
        PressScale(
          onTap: onToggleFast,
          pressedScale: 0.95,
          child: _FilterBox(
            width: r.x(99),
            height: r.y(32),
            radius: r.s(10),
            highlighted: fastOnly,
            child: Text(
              'До 30 мин',
              style: TextStyle(
                fontFamily: 'Arial',
                fontSize: r.f(14),
                height: 16 / 14,
                fontWeight: FontWeight.w700,
                color: fastOnly ? _pink : visuals.heading,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterBox extends StatelessWidget {
  const _FilterBox({
    required this.width,
    required this.height,
    required this.radius,
    required this.child,
    this.highlighted = false,
  });

  final double width, height, radius;
  final Widget child;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: highlighted
            ? (visuals.dark
                  ? visuals.pill.withValues(alpha: .70)
                  : const Color(0xFFFCEAF1).withValues(alpha: .80))
            : (visuals.dark
                  ? AppVisuals.darkBase.withValues(alpha: .70)
                  : Colors.white.withValues(alpha: .80)),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 4)],
      ),
      child: child,
    );
  }
}
