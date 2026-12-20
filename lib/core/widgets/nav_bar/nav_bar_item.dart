import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class NavItem extends StatelessWidget {
  const NavItem({
    super.key,
    required this.index,
    required this.data,
    required this.selected,
    required this.animation,
    required this.slideController,
    required this.popController,
    required this.popTargetNotifier,
    required this.inactiveColor,
    required this.boxSize,
    required this.iconSize,
    required this.labelGap,
    required this.fontSize,
  });

  final int index;
  final NavItemData data;
  final bool selected;
  final Listenable animation;
  final AnimationController slideController;
  final AnimationController popController;
  final ValueNotifier<int> popTargetNotifier;
  final Color inactiveColor;
  final double boxSize;
  final double iconSize;
  final double labelGap;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: true,
      selected: selected,
      label: data.label,
      child: SizedBox.expand(
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: animation,
            builder: (context, _) {
              final proximity =
                  (1.0 - (slideController.value - index).abs()).clamp(0.0, 1.0);
              final color =
                  Color.lerp(inactiveColor, AppNavColors.active, proximity) ??
                  (selected ? AppNavColors.active : inactiveColor);
              final isPopping = popTargetNotifier.value == index;
              final popScale = isPopping
                  ? 1.0 + 0.10 * math.sin(popController.value * math.pi)
                  : 1.0;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Transform.scale(
                      scale: popScale,
                      child: SizedBox(
                        width: boxSize,
                        height: boxSize,
                        child: Center(
                          child: SvgPicture.asset(
                            data.asset,
                            width: iconSize,
                            height: iconSize,
                            colorFilter: ColorFilter.mode(
                              color,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: labelGap),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        data.label,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Arial',
                          fontSize: fontSize,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class NavItemData {
  const NavItemData(this.label, this.asset);

  final String label;
  final String asset;
}

abstract final class AppNavColors {
  static const active = Color(0xFFDC3978);
}
