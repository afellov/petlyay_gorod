import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_motion.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/liquid_glass.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';

const _pink = Color(0xFFDC3978);

class TasksTabs extends StatelessWidget {
  const TasksTabs({
    super.key,
    required this.r,
    required this.showMissions,
    required this.onSelect,
  });

  final AppResponsive r;
  final bool showMissions;
  final ValueChanged<bool> onSelect;

  @override
  Widget build(BuildContext context) => BackdropGroup(
    child: Row(
      children: [
        Expanded(
          child: _GlassTaskTab(
            label: 'Маршруты',
            r: r,
            selected: !showMissions,
            onTap: () => onSelect(false),
          ),
        ),
        SizedBox(width: r.x(12)),
        Expanded(
          child: _GlassTaskTab(
            label: 'Миссии',
            r: r,
            selected: showMissions,
            onTap: () => onSelect(true),
          ),
        ),
      ],
    ),
  );
}

class _GlassTaskTab extends StatelessWidget {
  const _GlassTaskTab({
    required this.label,
    required this.r,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final AppResponsive r;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final fillColor = visuals.dark
        ? (selected
              ? visuals.pill.withValues(alpha: .70)
              : const Color(0xFF2F2930).withValues(alpha: .70))
        : (selected
              ? visuals.pill.withValues(alpha: .70)
              : Colors.white.withValues(alpha: .80));

    return PressScale(
      onTap: onTap,
      pressedScale: 0.96,
      child: LiquidGlass(
        borderRadius: BorderRadius.circular(r.s(50)),
        fillColor: fillColor,
        frostBlur: 5.0,
        refraction: false,
        child: SizedBox(
          height: r.y(40),
          child: Center(
            child: AnimatedDefaultTextStyle(
              duration: AppMotion.tabSwitch,
              curve: AppMotion.enter,
              style: TextStyle(
                fontFamily: 'Arial',
                fontWeight: FontWeight.w700,
                fontSize: r.f(17),
                height: 22 / 17,
                color: selected ? _pink : visuals.heading,
              ),
              child: Text(label),
            ),
          ),
        ),
      ),
    );
  }
}
